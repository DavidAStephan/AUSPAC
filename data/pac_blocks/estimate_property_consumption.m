function res = estimate_property_consumption()
%ESTIMATE_PROPERTY_CONSUMPTION  Layer A1 (2026-06-18). Estimate the property-income gap process
%   (rho_prop / alpha_prop_y / alpha_prop_ph / alpha_prop_i) and the consumption MPC (b_HtM_pr) on
%   ABS 5206 Household Income Account data, to replace the Layer-A0 placeholders.
%
%   Property income = ABS A2302916W "Total property income receivable" (interest + dividends + rent +
%   reinvested earnings; SA, current prices, $m). EXCLUDES gross-operating-surplus / imputed dwelling
%   rent (A2303373F) -- that housing component is already carried by ph_gap / wealth_gap (no double-count).
%
%   prop_gap = 100 * HP-gap( log( real property income ) ),  real = nominal / (p_C/100), p_C = A2303940R.
%   Regression 1 (MPC):  dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + b_HtM_pr*prop_gap(-1)
%   Regression 2 (proc): prop_gap = c + rho_prop*prop_gap(-1) + a_y*gdp_gap(-1) + a_ph*ph_gap(-1) + a_i*rate_gap(-1)
%
%   Run:  matlab -batch "cd data/pac_blocks; estimate_property_consumption"
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
root = auspac_root();
dr = fullfile(root, 'data');

% --- property income + consumption deflator (single-source-of-truth model-data CSV) ---
[yq_pr, prop] = get_series_yq('A2302916W');
[yq_pc, pC]   = get_series_yq('A2303940R');
kPr = ~isnan(prop); yq_pr = yq_pr(kPr); prop = prop(kPr);
kPc = ~isnan(pC);   yq_pc = yq_pc(kPc); pC   = pC(kPc);

% --- real consumption + GDP (abs_5206_vol.csv: C col 87, GDP col 124; housing-estimator convention) ---
[yqC, Cv] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 87);
[yqG, Gv] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 124);
kC = ~isnan(Cv); kG = ~isnan(Gv);

% --- house prices + mortgage rate ---
[yq_ph, phv] = load_macro_csv(fullfile(dr,'house_price_spliced.csv'), 'ph_spliced');
[yq_r,  rv ] = read_q_csv(fullfile(dr,'au_mortgage_rate_q.csv'));   % YYYYQn format

% --- align on common quarters ---
[keys, prC, pcC, Cc, Gc, phc, rc] = align_quarters(yq_pr,prop, yq_pc,pC, yqC(kC),Cv(kC), yqG(kG),Gv(kG), yq_ph,phv, yq_r,rv);

% --- gaps (percent) ---
prop_real = prC ./ (pcC/100);
[~, g ] = hp_filter(log(prop_real), 1600);   prop_gap = 100*g;
[~, gg] = hp_filter(log(Gc), 1600);          gdp_gap  = 100*gg;
[~, gp] = hp_filter(log(phc ./ (pcC/100)), 1600); ph_gap = 100*gp;
[~, gr] = hp_filter(rc, 1600);               rate_gap = gr;          % rate in %, HP-detrended

dlnC = 100*diff(log(Cc));  dlnG = 100*diff(log(Gc));
T = numel(dlnC);

% --- Reg 1: MPC ---
y  = dlnC(2:end);
X1 = [ones(T-1,1), dlnC(1:end-1), dlnG(2:end), prop_gap(2:end-1)];
R1 = ols_full(X1, y);
bH = R1.b(4);

% --- Reg 2: gap process ---
n  = numel(prop_gap);
yg = prop_gap(2:end);
X2 = [ones(n-1,1), prop_gap(1:end-1), gdp_gap(1:end-1), ph_gap(1:end-1), rate_gap(1:end-1)];
R2 = ols_full(X2, yg);

res = struct('b_HtM_pr',bH,'t_mpc',R1.tstat(4),'N',R1.n, ...
             'rho_prop',R2.b(2),'alpha_prop_y',R2.b(3),'alpha_prop_ph',R2.b(4),'alpha_prop_i',R2.b(5));

fprintf('\n=== Layer A1: property income -> consumption (ABS 5206, n=%d, %s..%s) ===\n', numel(keys), key2str(keys(1)), key2str(keys(end)));
fprintf('Reg 1 (MPC): dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + b_HtM_pr*prop_gap(-1)\n');
nm1={'const','rho(dln_c-1)','b_y(dln_gdp)','b_HtM_pr(prop_gap-1)'};
for j=1:4, fprintf('   %-22s = %+.4f (t=%+.2f)\n', nm1{j}, R1.b(j), R1.tstat(j)); end
fprintf('   R2=%.3f N=%d  =>  b_HtM_pr = %+.4f (t=%+.2f)\n', R1.R2, R1.n, bH, R1.tstat(4));
fprintf('\nReg 2 (gap process): prop_gap = c + rho_prop*lag + a_y*gdp_gap + a_ph*ph_gap + a_i*rate_gap (all -1)\n');
nm2={'const','rho_prop','alpha_prop_y','alpha_prop_ph','alpha_prop_i(rate)'};
for j=1:5, fprintf('   %-22s = %+.4f (t=%+.2f)\n', nm2{j}, R2.b(j), R2.tstat(j)); end
fprintf('   R2=%.3f DW=%.2f N=%d\n', R2.R2, R2.dw, R2.n);
fprintf('\n>>> MODEL MAP: rho_prop=%.3f alpha_prop_y=%.3f alpha_prop_ph=%.3f alpha_prop_i=%.3f b_HtM_pr=%.3f\n', ...
        R2.b(2), R2.b(3), R2.b(4), R2.b(5), bH);
end

% ---- local helpers ----
function [yq, v] = xlsx_series(file, sid)
    [~,~,raw] = xlsread(file, 'Data1');
    ids = string(raw(10, 2:end));
    col = find(ids == sid, 1);
    assert(~isempty(col), 'series %s not found in %s', sid, file);
    dat = raw(11:end, 1);
    rc  = raw(11:end, 1+col);
    m = numel(dat); yq = nan(m,1); v = nan(m,1);
    for i = 1:m
        v(i) = tonum(rc{i});
        yq(i) = date2yq(dat{i});
    end
    keep = ~isnan(yq) & ~isnan(v); yq = yq(keep); v = v(keep);
end

function q = date2yq(d)
    if isnumeric(d) && isscalar(d) && ~isnan(d)
        dv = datevec(d + datenum('1900-01-01') - 2); yy = dv(1); mo = dv(2);
    else
        s = char(string(d));
        tok = regexp(s, '^(\d{1,2})/(\d{1,2})/(\d{4})$', 'tokens', 'once');  % DAY/MM/YYYY (day-first)
        if ~isempty(tok), mo = str2double(tok{2}); yy = str2double(tok{3});
        else, q = NaN; return; end
    end
    q = yy*4 + floor((mo-1)/3) + 1;
end

function x = tonum(v)
    if isnumeric(v) && isscalar(v), x = v;
    elseif ischar(v) || isstring(v), x = str2double(v);
    else, x = NaN; end
end

function [yq, v] = read_q_csv(file)
    L = readlines(file); yq = []; v = [];
    for i = 2:numel(L)
        p = split(L(i), ',');
        if numel(p) < 2, continue; end
        tok = regexp(strtrim(p(1)), '^(\d{4})Q([1-4])$', 'tokens', 'once');
        if isempty(tok), continue; end
        yy = str2double(tok{1}); q = str2double(tok{2});
        yq(end+1,1) = yy*4 + q;            %#ok<AGROW>
        v(end+1,1)  = str2double(p(2));    %#ok<AGROW>
    end
end

function s = key2str(yq); s = sprintf('%dQ%d', floor((yq-1)/4), mod(yq-1,4)+1); end
