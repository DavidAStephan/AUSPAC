function build_mining_investment_quarterly()
% build_mining_investment_quarterly.m
% MATLAB port of build_mining_investment_quarterly.py.
% Quarterly mining GFCF (chain-volume, $m) by Denton proportional-first-
% differences temporal disaggregation of the ABS 5204.0 annual benchmark using
% the ABS 5625.0 quarterly capex survey as the movement indicator.
% Output byte-identical to data/mining_investment_quarterly_cvm.csv (CRLF).

    ROOT = fileparts(fileparts(mfilename('fullpath')));
    ABS  = fullfile(ROOT, 'data', 'abs_rba');
    F_BENCH = fullfile(ABS, 'abs_5204_gfcf_by_industry.xlsx');
    F_IND   = fullfile(ABS, 'abs_5625_07_volume_measures_seasonally_adjusted_capex.xlsx');
    % Python 0-based cols 12,40 -> MATLAB 1-based 13,41
    COL_BENCH = 13; COL_IND = 41;
    OUT = fullfile(ROOT, 'data', 'mining_investment_quarterly_cvm.csv');

    [bench_d, bench_v] = read_series(F_BENCH, COL_BENCH, 'Gross fixed capital formation: Chain volume');
    [ind_d,   ind_v]   = read_series(F_IND,   COL_IND,   'Mining');

    % bench_fy: FY -> annual GFCF (June-dated => fy_of == year); later dup overwrites
    bfy = arrayfun(@fy_of, bench_d);
    bench_fy = containers.Map('KeyType','double','ValueType','double');
    for i = 1:numel(bfy)
        bench_fy(bfy(i)) = bench_v(i);
    end

    qdates = ind_d;
    x = ind_v(:);
    n = numel(x);
    qfy = arrayfun(@fy_of, qdates);

    % complete FYs with all 4 indicator quarters present AND a benchmark
    ufys = unique(qfy);
    use_fy = [];
    for i = 1:numel(ufys)
        fy = ufys(i);
        if sum(qfy == fy) == 4 && isKey(bench_fy, fy)
            use_fy(end+1) = fy; %#ok<AGROW>
        end
    end
    use_fy = sort(use_fy);
    na = numel(use_fy);

    % constraint matrix C (na x n) and benchmark vector b
    C = zeros(na, n);
    b = zeros(na, 1);
    for a = 1:na
        fy = use_fy(a);
        C(a, qfy == fy) = 1.0;
        b(a) = bench_fy(fy);
    end

    % Denton PFD: min r'(D'D)r s.t. (C diag(x)) r = b ; y = x.*r
    D = zeros(n-1, n);
    for i = 1:n-1
        D(i, i)   = -1.0;
        D(i, i+1) =  1.0;
    end
    M = D.' * D;
    A = C .* x(:).';                 % C @ diag(x)
    KKT = [2*M, A.'; A, zeros(na, na)];
    rhs = [zeros(n,1); b];
    sol = KKT \ rhs;
    r = sol(1:n);
    y = x .* r;

    if ~all(isfinite(y)) || ~all(y > 0)
        error('non-finite/non-positive disaggregated series');
    end

    % write CSV (CRLF, Python csv.writer / str(round(_,3)) formatting)
    fid = fopen(OUT, 'w');
    fprintf(fid, 'date,mining_gfcf_cvm_q,indicator_5625_q,fy,extrapolated\r\n');
    for t = 1:n
        dstr = datestr(qdates(t), 'yyyy-mm-dd');
        extrap = ~any(use_fy == qfy(t));
        fprintf(fid, '%s,%s,%s,%d,%d\r\n', dstr, pyfloat(y(t)), pyfloat(x(t)), qfy(t), extrap);
    end
    fclose(fid);
end

function fy = fy_of(d)
    m = month(d);
    if m == 9 || m == 12
        fy = year(d) + 1;
    else
        fy = year(d);
    end
end

function [dates, vals] = read_series(path, col, want_desc)
    c = readcell(path, 'Sheet', 'Data1');
    desc = c{1, col};
    assert(contains(string(desc), want_desc), ...
        sprintf('col %d is %s, expected to contain %s', col, string(desc), want_desc));
    dates = datetime.empty(0,1);
    vals  = [];
    nr = size(c, 1);
    for i = 1:nr
        d = c{i, 1};
        v = c{i, col};
        if isa(d, 'datetime') && isnumeric(v) && isscalar(v) && ~isa(v,'datetime')
            dates(end+1,1) = d; %#ok<AGROW>
            vals(end+1,1)  = double(v); %#ok<AGROW>
        end
    end
end

function s = pyfloat(v)
    % Replicate Python str(round(v, 3)): round half-to-even to 3 decimals,
    % then shortest representation (strip trailing zeros, keep >=1 decimal).
    rv = round_half_even(v, 3);
    s = sprintf('%.3f', rv);
    % strip trailing zeros but keep at least one digit after '.'
    if contains(s, '.')
        s = regexprep(s, '0+$', '');
        if endsWith(s, '.')
            s = [s '0'];
        end
    end
end

function rv = round_half_even(v, nd)
    f = 10^nd;
    scaled = v * f;
    fl = floor(scaled);
    diff = scaled - fl;
    if abs(diff - 0.5) < 1e-9
        % exact half -> round to even
        if mod(fl, 2) == 0
            rv = fl / f;
        else
            rv = (fl + 1) / f;
        end
    else
        rv = round(scaled) / f;
    end
end
