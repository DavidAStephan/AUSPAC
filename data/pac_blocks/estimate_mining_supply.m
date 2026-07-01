function res = estimate_mining_supply(outfile)
%ESTIMATE_MINING_SUPPLY  MATLAB port of estimate_mining_supply.py (Phase-2
%   mining supply block). Reproduces results_mining_supply.txt:
%   rho_qm=+0.6274 (t=+10.52), psi_qm=+0.0199 (t=+0.94), N=173;
%   block [2] b1=+0.1321 b3=+0.3561 b0=+0.1873 N=151 (SUPERSEDED by
%   estimate_mining_investment_ecm — reproduce-only, NOT the live source);
%   delta_k_m = 0.0604/yr -> 0.0154/q (PIM median, n=65).
%
%   [1]/[2] are NO-CONSTANT regressions; [1]/[2] build their own commodity
%   HP-gaps on their own samples (HP is endpoint-dependent — never share one
%   comgap vector across samples). [3] is an annual PIM depreciation median
%   from market_sector_capital.csv + ABS 5204 col 13 (Python col 12, 0-based).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
addpath(fullfile(here, '..'));                     % get_series (consolidated model-data, single source of truth)
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_supply.matport.txt');
end
root = auspac_root();

% ---- quarterly mining VA (log), keeping the raw csv date strings for the header ----
T = readtable(fullfile(root, 'data', 'market_sector_gva_splits.csv'), ...
              'VariableNamingRule', 'preserve');
qmv = T.('q_mining');
if iscell(qmv), qmv = str2double(qmv); end
qmv = double(qmv);
d = T.('date');
keepnz = ~isnan(qmv);
qm_dates = d(keepnz);
lnQm = log(qmv(keepnz));
yq_qm = year(qm_dates)*4 + quarter(qm_dates);

% ---- commodity price AUD index (RBA i02 A$ index GRCPAIAD, quarterly-averaged) ----
%     migrated from load_commodity_quarterly(rba_i02_commodity.xlsx) -> get_series (consolidated,
%     already the monthly->quarterly mean of the A$ index); yq = year*4+quarter for the aligns below.
%     Drop the NaN-padded quarters (the consolidated CSV carries GRCPAIAD on the full quarterly grid)
%     so yq_c/cv hold only observed quarters, exactly as the raw quarterly-mean reader returned —
%     the downstream ismember(...,yq_c) must not latch onto empty commodity quarters.
[dc, cv] = get_series('GRCPAIAD');
cvkeep = ~isnan(cv);
cv   = cv(cvkeep);
yq_c = year(dc(cvkeep))*4 + quarter(dc(cvkeep));

% align mining VA quarters to commodity quarters
[tf, loc] = ismember(yq_qm, yq_c);
keep = find(tf);
lnQm_a = lnQm(keep);
lncom = log(cv(loc(keep)));

% ---- HP gaps on the common sample ----
[~, qmgap]  = hp_filter(lnQm_a, 1600);
[~, comgap] = hp_filter(lncom, 1600);

% ---- (1) mining utilisation gap: q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*comgap (no const) ----
res1 = ols_full([qmgap(1:end-1), comgap(2:end)], qmgap(2:end));

% ---- (2) mining investment commodity sensitivity (SUPERSEDED by the ECM; reproduce-only) ----
[yq_mi, miv] = load_macro_csv(fullfile(root, 'data', 'mining_investment_quarterly_cvm.csv'), ...
                              'mining_gfcf_cvm_q');
lnIb = log(miv);
[tfm, locm] = ismember(yq_mi, yq_c);
lnIb_a = lnIb(tfm);
lncom_mi = log(cv(locm(tfm)));
[~, comgap_mi] = hp_filter(lncom_mi, 1600);   % own-sample HP gap (endpoint-dependent)
dlnIb = diff(lnIb_a); dlncom = diff(lncom_mi);
y2 = dlnIb(3:end);
X2 = [dlnIb(2:end-1), dlncom(3:end), comgap_mi(2:end-2)];
res2 = ols_full(X2, y2);

% ---- (3) mining depreciation rate from the capital account (annual PIM) ----
C = readtable(fullfile(root, 'data', 'market_sector_capital.csv'), 'VariableNamingRule', 'preserve');
kmv = C.('k_mining');
if iscell(kmv), kmv = str2double(kmv); end
kmv = double(kmv);
kyr = double(C.('year'));
kk = ~isnan(kmv);
Kyears = kyr(kk); Kvals = kmv(kk);

% Mining GFCF chain-volume, ABS 5204 Data1 col 13 (Series-ID A3347277V, Python row[12] 0-based).
% migrated from load_abs_xlsx_col(abs_5204_gfcf_by_industry.xlsx,'Data1',13) -> get_series; drop the
% NaN-padded quarters to recover the compacted (yq, value) vector the fixed-column reader returned.
[dgf, gfv] = get_series('A3347277V');
yq_gf = year(dgf)*4 + quarter(dgf);
gfkeep = ~isnan(gfv);
yq_gf = yq_gf(gfkeep);
gfv   = gfv(gfkeep);
GFyears = floor((yq_gf - 1) / 4);

yrs = intersect(Kyears, GFyears);
deltas = [];
for ii = 1:numel(yrs)
    y_ = yrs(ii);
    if any(Kyears == y_ - 1)
        Ky  = Kvals(Kyears == y_);
        Ky1 = Kvals(Kyears == y_ - 1);
        Gy  = gfv(GFyears == y_);
        dd  = (Gy(1) - (Ky(1) - Ky1(1))) / Ky1(1);
        if dd > 0 && dd < 0.25, deltas(end+1) = dd; end %#ok<AGROW>
    end
end
da = median(deltas);
dq = 1 - (1 - da)^0.25;

res = struct('rho_qm', res1.b(1), 'psi_qm', res1.b(2), 'N1', res1.n, ...
             'b1_ibm', res2.b(1), 'b3_ibm', res2.b(2), 'b0_ibm', res2.b(3), 'N2', res2.n, ...
             'delta_a', da, 'delta_q', dq, 'n_deltas', numel(deltas));

names1 = {'rho_qm', 'psi_qm'};
names2 = {'b1_ibm', 'b3_ibm(dpcom)', 'b0_ibm(comgap)'};

L = {};
L{end+1} = 'Mining supply block — AU estimates (estimate_mining_supply.py)';
L{end+1} = sprintf('common sample n=%d (%s .. %s)', numel(keep), ...
                   char(string(qm_dates(keep(1)), 'yyyy-MM-dd')), ...
                   char(string(qm_dates(keep(end)), 'yyyy-MM-dd')));
L{end+1} = '';
L{end+1} = '[1] utilisation gap  q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*comgap';
for j = 1:2
    L{end+1} = sprintf('    %-14s = %+.4f (t=%+.2f)', names1{j}, res1.b(j), res1.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('    R2=%.3f DW=%.2f N=%d  std(eps_qm)=%.4f', res1.R2, res1.dw, res1.n, res1.sd);   % std added 2026-06-11 (audit L8: eps_q_m shock-std provenance)
L{end+1} = '    NOTE: psi_qm insignificant (t<1) — mining VA ~ capacity; written back verbatim (OLS-over-calibration).';
L{end+1} = '';
L{end+1} = '[2] mining investment  dln_ib_m = b1*dln_ib_m(-1) + b3*dln_pcom + b0*comgap(-1)';
for j = 1:3
    L{end+1} = sprintf('    %-18s = %+.4f (t=%+.2f)', names2{j}, res2.b(j), res2.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('    R2=%.3f DW=%.2f N=%d', res2.R2, res2.dw, res2.n);
L{end+1} = '';
L{end+1} = sprintf('[3] delta_k_m = %.4f/yr -> %.4f/q  (PIM median, n=%d)', da, dq, numel(deltas));
L{end+1} = '';
L{end+1} = 'CALIBRATED (spec): kappa_qk_m=1, h_m=4, alpha_m=0.84, mining deflator alpha_pQm=1/rho_pQm=0.';

write_results(outfile, L);
end
