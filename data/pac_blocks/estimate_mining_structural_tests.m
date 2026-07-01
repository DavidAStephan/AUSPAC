function res = estimate_mining_structural_tests(outfile)
%ESTIMATE_MINING_STRUCTURAL_TESTS  MATLAB port of
%   estimate_mining_structural_tests.py (audit batch 3: peer AU models levers
%   L1/L2/L3 — all REJECTED on AU data; kappa_qk_m's live 0.51 comes from
%   estimate_mining_capital_elasticity, NOT this script's 0.159). Reproduces
%   results_mining_structural_tests.txt: L3 kappa~0.159, L1 t=-0.76 INSIG,
%   L2 insufficient-TWI-history branch.
%
%   INTENTIONAL-BUG PRESERVATION (L2): the Python date check
%   `d[:2] in ('19','20') and d[4]=='-'` expects YYYY-MM-DD but
%   rba_f11_exchange.csv carries DD-Mmm-YYYY, so the TWI parse finds ZERO rows
%   and the n<30 fallback branch is what the committed file records. The port
%   replicates the same raw-string check — a "fixed" parser would DIVERGE.
%
%   L1 quirk preserved: real_i10 has NaN (au_pi NaN at 1993Q1) so the Python
%   takes the nan_to_num(nanmean) branch BEFORE the HP filter.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
addpath(fullfile(here, '..'));                    % data/ dir -> get_series.m (single source of truth)
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_structural_tests.matport.txt');
end
root = auspac_root();

% ================= L3: mining VA-capital elasticity (annual, FY) =================
TG = readtable(fullfile(root, 'data', 'market_sector_gva_splits.csv'), 'VariableNamingRule', 'preserve');
qmv = double(TG.('q_mining'));
gd = TG.('date');
kq = ~isnan(qmv);
gy = year(gd(kq)); gq = quarter(gd(kq)); gvals = qmv(kq);
gfy = gy + double(gq >= 3);                      % FY ending June: Q3/Q4 -> y+1
ufy = unique(gfy);
va_fy = []; fy_list = [];
for ii = 1:numel(ufy)
    sel_ = gfy == ufy(ii);
    if sum(sel_) == 4                            % complete FYs only
        va_fy(end+1) = sum(gvals(sel_)); fy_list(end+1) = ufy(ii); %#ok<AGROW>
    end
end
TC = readtable(fullfile(root, 'data', 'market_sector_capital.csv'), 'VariableNamingRule', 'preserve');
kmv = double(TC.('k_mining'));
kyr = double(TC.('year'));
kk = ~isnan(kmv);
fys = intersect(fy_list(:), kyr(kk));
fys = fys(:);
[~, lva] = ismember(fys, fy_list(:));  va_fy = va_fy(:); lnVA = log(va_fy(lva));
[~, lk]  = ismember(fys, kyr(kk));     ksub = kmv(kk);   lnK = log(ksub(lk));
lnK = lnK(:);
t = fys - fys(1);

% commodity FY means (monthly; keep FYs with >=10 months)
Tcom = readtable(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'), ...
                 'Sheet', 'Data', 'VariableNamingRule', 'preserve');
[cd_, cval] = coerce(Tcom{:,1}, Tcom{:,2});
cfy = year(cd_) + double(month(cd_) >= 7);
ufc = unique(cfy);
lncom_fy = containers.Map('KeyType', 'double', 'ValueType', 'double');
for ii = 1:numel(ufc)
    v = cval(cfy == ufc(ii));
    if numel(v) >= 10, lncom_fy(ufc(ii)) = log(mean(v)); end
end
have_com = arrayfun(@(f_) isKey(lncom_fy, f_), fys(:));
% (a) capital + trend (stdout-only in the Python; computed for parity)
Ra = ols_full([ones(numel(fys),1), lnK, t], lnVA);  %#ok<NASGU>
% (b) capital + trend + commodity (control utilisation) — kappa_hat source
m = have_com;
comv_fy = arrayfun(@(f_) lncom_fy(f_), fys(m));
Rb = ols_full([ones(sum(m),1), lnK(m), t(m), comv_fy(:)], lnVA(m));
kappa_hat = Rb.b(2);

% ================= L1: mining investment vs REAL LONG rate =================
[yq_mi, miv] = load_macro_csv(fullfile(root, 'data', 'mining_investment_quarterly_cvm.csv'), ...
                              'mining_gfcf_cvm_q');
lnIbm_all = log(miv);
[cdq_, comq] = get_series('GRCPAIAD');            % single source of truth (was load_commodity_quarterly of rba_i02_commodity.xlsx col 2)
km_ = ~isnan(comq); yq_com = year(cdq_(km_))*4 + quarter(cdq_(km_)); comq = comq(km_);  % (yq, vals) contract: qavg quarterly index, NaN dropped as coerce/qavg did
lncom_all = log(comq);
TE = readtable(fullfile(root, 'data', 'extended_dataset.csv'), 'VariableNamingRule', 'preserve');
yq_ext = year(TE.('date'))*4 + quarter(TE.('date'));
i10_all = double(TE.('au_i10'));
TD = readtable(fullfile(root, 'dataset.csv'), 'VariableNamingRule', 'preserve');
yq_ds = year(TD.('date'))*4 + quarter(TD.('date'));
pi_all = double(TD.('au_pi'));

keys = intersect(intersect(yq_mi, yq_com), intersect(yq_ext, yq_ds));   % values may be NaN
[~, l1] = ismember(keys, yq_mi);   lnIbm_a = lnIbm_all(l1);
[~, l2] = ismember(keys, yq_com);  lncom_a = lncom_all(l2);
[~, l3] = ismember(keys, yq_ext);  i10 = i10_all(l3);
[~, l4] = ismember(keys, yq_ds);   pi = pi_all(l4);
real_i10 = i10 - 4*pi;                            % crude real long rate (annualised)
if all(~isnan(real_i10))
    [~, rgap] = hp_filter(real_i10, 1600);
else                                              % np.nan_to_num(nan=nanmean) branch
    x = real_i10;
    x(isnan(x)) = mean(real_i10(~isnan(real_i10)));
    [~, rgap] = hp_filter(x, 1600);
end
dln_ibm = 100 * diff(lnIbm_a);
dln_pcom = 100 * diff(lncom_a);
[~, g_] = hp_filter(lnIbm_a, 1600);  ibm_gap = 100 * g_;
comgap = ar_accum(dln_pcom, 0.92);
T1 = numel(dln_ibm);
X1 = [ones(T1-2,1), comgap(2:T1-1), rgap(2:T1-1), ibm_gap(2:T1-1), dln_ibm(2:T1-1), dln_pcom(3:T1)];
RL1 = ols_full(X1, dln_ibm(3:T1));
t_rate = RL1.tstat(3);

% ================= L2: mining VA volume vs real TWI (must hit the n=0 fallback) =================
lines = readlines(fullfile(root, 'data', 'abs_rba', 'rba_f11_exchange.csv'));
if strlength(lines(1)) > 0 && double(char(extractBefore(lines(1)+" ", 2))) == 65279
    lines(1) = extractAfter(lines(1), 1);         % strip UTF-8 BOM char
end
hdr2 = split(lines(2), ',');
twi_col = find(contains(hdr2, 'Trade-weighted'), 1);
twi_n = 0;
for ii = 1:numel(lines)
    fields = split(lines(ii), ',');
    d = char(fields(1));
    % faithful Python check: len(d)>=7 and d[:2] in ('19','20') and d[4]=='-'
    if numel(d) >= 7 && (strcmp(d(1:2), '19') || strcmp(d(1:2), '20')) && d(5) == '-'
        v = str2double(fields(twi_col)); %#ok<NASGU>  % never reached on DD-Mmm-YYYY data
        twi_n = twi_n + 1;
    end
end
twi_t = NaN;                                      % insufficient history -> fallback branch
assert(twi_n < 30, 'L2: TWI parse unexpectedly succeeded (n=%d) — port would diverge from the committed file', twi_n);

res = struct('kappa_hat', kappa_hat, 't_rate', t_rate, 'twi_t', twi_t);

if abs(t_rate) > 1.96, sig1 = 'SIG'; else, sig1 = 'INSIG'; end

L = {};
L{end+1} = 'Mining structural tests (audit batch 3) — peer AU models levers tested on AU data';
L{end+1} = '';
L{end+1} = sprintf('L3 fixed factor: mining VA-capital elasticity kappa ~ %.3f (model kappa_qk_m=1.0).', kappa_hat);
L{end+1} = '   Directionally <1 (fixed factor) BUT fragile: spurious levels regression (DW=0.3-0.6),';
L{end+1} = '   wrong-signed commodity control, implausibly low vs the 0.84 capital share. NOT written back;';
L{end+1} = '   a reliable estimate needs a structured production function with the resource fixed factor.';
L{end+1} = sprintf(['L1 mining-inv real-long-rate term t=%+.2f (%s) -> rate-insensitive even to the long rate; ' ...
                    'sigma_ibm=0 stands (no Tobin''s-q rate channel).'], t_rate, sig1);
L{end+1} = ['L2 RER: insufficient TWI history in the F11 csv; reporting-only post-#1 + AU price-taker priors ' ...
            '=> b_xres=0 retained.'];
L{end+1} = '';
L{end+1} = ['VERDICT: the peer AU models structural commodity levers are LARGELY NOT SUPPORTED on AU data ' ...
            '(L1 rate-insensitive; L2 RER reporting-only/price-taker) or not reliably simple-estimable (L3). ' ...
            'The modest commodity IRF (#6) is the honest data-grounded magnitude; AU''s resource sector really is ' ...
            'commodity/supply-driven and rate/RER-insensitive. L3 (fixed factor) is the one item worth a future ' ...
            'structured re-estimation.'];

write_results(outfile, L);
end
