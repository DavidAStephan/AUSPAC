function build_nonmining_investment_quarterly()
% build_nonmining_investment_quarterly.m
% MATLAB port of build_nonmining_investment_quarterly.py.
% Quarterly NON-MINING-MARKET non-dwelling business GFCF (chain-volume, $m) by
% Denton proportional-first-differences temporal disaggregation of the ABS
% 5204.0 Table 64 annual benchmark (SUM of 15 market-industry GFCF-CVM totals,
% excluding mining/public-services/ownership) using the ABS 5625.0 Table 7
% "Non-Mining, including Education and Health" capex column as the movement
% indicator. Output byte-identical to
% data/nonmining_investment_quarterly_cvm.csv (CRLF).

    ROOT = fileparts(fileparts(mfilename('fullpath')));
    ABS  = fullfile(ROOT, 'data', 'abs_rba');
    F_T64  = fullfile(ABS, 'abs_5204_gfcf_by_industry.xlsx');
    F_5625 = fullfile(ABS, 'abs_5625_07_volume_measures_seasonally_adjusted_capex.xlsx');
    OUT    = fullfile(ROOT, 'data', 'nonmining_investment_quarterly_cvm.csv');

    % Python 0-based -> MATLAB 1-based (+1)
    NM_MARKET_COLS = [6, 17, 22, 27, 32, 37, 42, 47, 53, 58, 63, 68, 73, 95, 100] + 1;
    MINING_COL     = 12 + 1;
    IND_NONMINING  = 41 + 1;   % 5625 T7 CVM-SA "Non-Mining, including Education and Health"

    % ---- load T64 benchmark ----
    c64 = readcell(F_T64, 'Sheet', 'Data1');
    hdr = c64(1, :);
    assert(contains(string(hdr{MINING_COL}), "Mining") && ...
           contains(string(hdr{MINING_COL}), "Gross fixed capital formation"), ...
           'T64 mining column layout changed');
    for k = 1:numel(NM_MARKET_COLS)
        cc = NM_MARKET_COLS(k);
        assert(contains(string(hdr{cc}), "Gross fixed capital formation: Chain volume"), ...
            sprintf('col %d=%s', cc-1, string(hdr{cc})));
        assert(~contains(string(hdr{cc}), "Mining") && ~contains(string(hdr{cc}), "Ownership"), ...
            sprintf('col %d unexpectedly Mining/Ownership', cc-1));
    end

    % bench_fy: FY -> SUM of 15 market-industry GFCF-CVM (only if all 15 present)
    bench_fy = containers.Map('KeyType','double','ValueType','double');
    nr = size(c64, 1);
    for i = 1:nr
        d = c64{i, 1};
        if ~isa(d, 'datetime')
            continue;
        end
        vals = zeros(1, numel(NM_MARKET_COLS));
        ok = true;
        for k = 1:numel(NM_MARKET_COLS)
            v = c64{i, NM_MARKET_COLS(k)};
            if isnumeric(v) && isscalar(v) && ~isa(v,'datetime')
                vals(k) = double(v);
            else
                ok = false;
                break;
            end
        end
        if ok
            bench_fy(fy_of(d)) = sum(vals);   % later dup FY overwrites (June-dated)
        end
    end

    % ---- load 5625 quarterly indicator (col 41, alone) ----
    c56 = readcell(F_5625, 'Sheet', 'Data1');
    h5  = c56(1, :);
    assert(contains(string(h5{IND_NONMINING}), "Non-Mining"), '5625 column layout changed');

    qdates = datetime.empty(0,1);
    x = [];
    nr5 = size(c56, 1);
    for i = 1:nr5
        d = c56{i, 1};
        v = c56{i, IND_NONMINING};
        if isa(d, 'datetime') && isnumeric(v) && isscalar(v) && ~isa(v,'datetime')
            qdates(end+1,1) = d; %#ok<AGROW>
            x(end+1,1)      = double(v); %#ok<AGROW>
        end
    end
    assert(all(x > 0), 'non-positive non-mining indicator quarter');

    x = x(:);
    n = numel(x);
    qfy = arrayfun(@fy_of, qdates);

    % complete FYs: all 4 indicator quarters present AND a benchmark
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
    fprintf(fid, 'date,nm_gfcf_cvm_q,indicator_q,fy,extrapolated\r\n');
    for t = 1:n
        yr = year(qdates(t));
        q  = floor((month(qdates(t)) - 1) / 3) + 1;
        qend_month = q * 3;                         % quarter-END month 03/06/09/12
        dstr = sprintf('%04d-%02d-01', yr, qend_month);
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

function s = pyfloat(v)
    % Replicate Python str(round(v, 3)): round half-to-even to 3 decimals,
    % then shortest representation (strip trailing zeros, keep >=1 decimal).
    rv = round_half_even(v, 3);
    s = sprintf('%.3f', rv);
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
        if mod(fl, 2) == 0
            rv = fl / f;
        else
            rv = (fl + 1) / f;
        end
    else
        rv = round(scaled) / f;
    end
end
