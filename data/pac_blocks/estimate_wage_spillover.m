function res = estimate_wage_spillover(outfile)
%ESTIMATE_WAGE_SPILLOVER  T2.5 (roadmap 2026-06-11, G8): does the mining
%   build-phase wage pressure spill into the AGGREGATE wage Phillips?
%       pi_w += kappa_spill * share_n_m * (100*(dln_ib_m - dln_k_m))
%   The same NEMIN pressure term that is SIGNIFICANT inside the mining-wage
%   satellite (theta_wm, t=2.85, T0.4) — at share_n_m=0.02 the aggregate
%   spillover is expected ~ 0 (PEER-A carries no economy-wide mining wage
%   channel either; the two-speed answer is a SATELLITE answer). Written
%   back verbatim either way — that IS the answer to G8.
%   Reduced-form test (the live Phillips is PV-based; pi_c/pv_u_gap are
%   model objects): pi_w on [lag, pi_au, u_gap(HP of urate, sign-flipped),
%   spill(-1)], demeaned %/q, 1994Q3-2024Q4.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_wage_spillover.matport.txt');
end
root = auspac_root();
SHARE_N_M = 0.02;

E = load(fullfile(root, 'archive', 'estimation_data.mat'));
pw = E.pi_w(:); pa = E.pi_au(:);
yq_e = (1994*4+3:1994*4+2+numel(pw))';

[yq_u, ur] = load_macro_csv(fullfile(root, 'data', 'extended_dataset.csv'), 'au_urate');
vu = ~isnan(ur);
ug = nan(size(ur));
[~, g] = hp_filter(ur(vu), 1600);
ug(vu) = g;                                   % unemployment-rate gap, pp

[yq_mi, miv] = load_macro_csv(fullfile(root, 'data', 'mining_investment_quarterly_cvm.csv'), ...
                              'mining_gfcf_cvm_q');
dib = [NaN; 100*diff(log(miv))];
S = load(fullfile(root, 'archive', 'supply_data_sector.mat'));
km = S.k_m_lvl(:);
yq_s = (1990*4+1) + (0:numel(km)-1)';
dkm = [NaN; 100*diff(km)];
[yq_p, dib2, dkm2] = align_quarters(yq_mi, dib, yq_s, dkm);
press = SHARE_N_M * (dib2 - dkm2);            % share-scaled pressure, pp (model form)

[keys, pwv, ugv, pav, prv] = align_quarters(yq_e, pw, yq_u, ug, yq_e, pa, yq_p, press);

y = pwv(2:end);
X = [pwv(1:end-1), pav(1:end-1), ugv(1:end-1), prv(1:end-1)];
R = ols_full(X, y);
kappa_spill = R.b(4);

res = struct('kappa_spill', kappa_spill, 't', R.tstat(4), 'N', R.n, 'R2', R.R2);

L = {};
L{end+1} = 'Aggregate wage spillover from mining build-phase pressure (T2.5 / G8)';
L{end+1} = 'pi_w on [lag, pi_au(-1), u_gap(-1), share_n_m*100*(dln_ib_m-dln_k_m)(-1)]; demeaned %/q';
L{end+1} = '';
L{end+1} = sprintf('   pi_w(-1)   = %+.4f (t=%+.2f)', R.b(1), R.tstat(1));
L{end+1} = sprintf('   pi_au(-1)  = %+.4f (t=%+.2f)', R.b(2), R.tstat(2));
L{end+1} = sprintf('   u_gap(-1)  = %+.4f (t=%+.2f)', R.b(3), R.tstat(3));
L{end+1} = sprintf('   kappa_spill= %+.4f (t=%+.2f)   [the G8 answer]', R.b(4), R.tstat(4));
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d', R.R2, R.dw, R.n);
L{end+1} = '';
L{end+1} = 'Verbatim writeback either way (roadmap): at share_n_m=0.02 the aggregate spillover';
L{end+1} = 'is expected ~0 — the two-speed wage story lives in the pi_w_m SATELLITE (theta_wm';
L{end+1} = 't=2.85), not the aggregate Phillips. PEER-A concurs (relative scalers, no channel).';

write_results(outfile, L);
end
