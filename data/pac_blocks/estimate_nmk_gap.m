function res = estimate_nmk_gap(outfile)
%ESTIMATE_NMK_GAP  MATLAB port of estimate_nmk_gap.py (P4.0b non-market-public
%   utilisation-gap params). Reproduces results_nmk_gap.txt:
%   rho_nmk=0.2134 (t=2.5), beta_nmk raw -0.0449 (t=-0.6) => SET 0,
%   std(eps_nmk)=0.824, n=143.
%
%   Gap law (no constant): g_nmk = rho_nmk*g_nmk(-1) + beta_nmk*g_agg(-1) + eps
%   on HP(1600) gaps (x100) of log O+P+Q GVA and log total GVA at basic prices
%   (CVM SA, 1990Q1+). beta_nmk is zeroed when |t|<=2 (OLS-over-calibration);
%   std(eps_nmk) is numpy np.std(e) = POPULATION std => std(e,1), NOT ddof-k.
%   Plus the high-frequency dln_nmk ~ dln_g link (general-govt FCE, expect ~0).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_nmk_gap.matport.txt');
end
ABS = fullfile(auspac_root(), 'data', 'abs_rba');

gva = fullfile(ABS, 'abs_5206_industry_gva.xlsx');
[yq_p, vp] = load_abs_series(gva, 'Data1', {'Public administration and safety', 'Seasonally Adjusted'});
[yq_e, ve] = load_abs_series(gva, 'Data1', {'Education and training', 'Seasonally Adjusted'});
[yq_h, vh] = load_abs_series(gva, 'Data1', {'Health care and social assistance', 'Seasonally Adjusted'});
[yq_t, vt] = load_abs_series(gva, 'Data1', {'Gross value added at basic prices', 'Seasonally Adjusted'});
[yq_g, vg] = load_abs_series(fullfile(ABS, 'abs_5206_vol.xlsx'), 'Data1', ...
    {'General government', 'Final consumption expenditure', 'Seasonally Adjusted'}, ...
    {'National', 'State and local', 'Defence', 'Non-defence', 'Percentage', 'Trend', 'Contributions'});

[grid, vpc, vec, vhc, vtc] = align_quarters(yq_p, vp, yq_e, ve, yq_h, vh, yq_t, vt);
keep = grid >= 1990*4 + 1;                  % q >= (1990, 1)
grid = grid(keep);
nmk = vpc(keep) + vec(keep) + vhc(keep);
agg = vtc(keep);

[~, g] = hp_filter(log(nmk), 1600);  g_nmk = 100 * g;   % non-market utilisation gap (%)
[~, g] = hp_filter(log(agg), 1600);  g_agg = 100 * g;   % aggregate output gap proxy (%)

% ===== belief law: gap_nmk_t = rho_nmk*gap_nmk(-1) + beta_nmk*gap_agg(-1) + eps (no const) =====
R = ols_full([g_nmk(1:end-1), g_agg(1:end-1)], g_nmk(2:end));
rho_nmk = R.b(1); beta_nmk = R.b(2);
sd = std(R.e, 1);                           % np.std(e): POPULATION (ddof=0)

% write-back decision (OLS-over-calibration): zero an insignificant beta, keep rho verbatim
if abs(R.tstat(2)) > 2, beta_wb = beta_nmk; else, beta_wb = 0; end

cr = corrcoef(g_nmk, g_agg);
sd_nmk = std(g_nmk, 1); sd_agg = std(g_agg, 1);         % np.std: ddof=0

% ===== high-frequency G -> non-market link (justifies LEVELS/LR routing, expect ~0) =====
[tf, loc] = ismember(grid, yq_g);
gq = find(tf);
lnnmk = log(nmk(gq));
lng = log(vg(loc(gq)));
dnmk = 100 * diff(lnnmk); dg = 100 * diff(lng);
RG = ols_full([ones(numel(dnmk),1), dg], dnmk);

res = struct('rho_nmk', rho_nmk, 'beta_nmk_raw', beta_nmk, 'beta_nmk', beta_wb, ...
             'eps_nmk', sd, 'N', R.n, 'g_slope', RG.b(2));

L = {};
L{end+1} = 'Non-market-public utilisation-gap params (P4.0b, belief-regen phase)';
L{end+1} = '';
L{end+1} = sprintf('rho_nmk  = %.4f  (t=%.1f)   [non-market gap persistence]', rho_nmk, R.tstat(1));
if beta_wb == 0
    L{end+1} = sprintf('beta_nmk = %.4f  (raw %.4f, t=%.1f; SET 0 per OLS-over-calibration, near-acyclical)', ...
                       beta_wb, beta_nmk, R.tstat(2));
else
    L{end+1} = sprintf('beta_nmk = %.4f  (raw %.4f, t=%.1f)', beta_wb, beta_nmk, R.tstat(2));
end
L{end+1} = sprintf('std(eps_nmk) = %.3f   R2=%.3f  n=%d', sd, R.R2, R.n);
L{end+1} = sprintf('std(gap_nmk)=%.3f%% vs std(gap_agg)=%.3f%% (ratio %.2f); corr=%+.3f', ...
                   sd_nmk, sd_agg, sd_nmk/sd_agg, cr(1,2));
L{end+1} = sprintf('high-freq dln_nmk~dln_g slope=%.3f (t=%.1f) => G routing is LEVELS/LR not quarterly-gap', ...
                   RG.b(2), RG.tstat(2));
L{end+1} = 'data: ABS 5206 industry GVA CVM SA pubadm(O)/edu(P)/health(Q) cols 155/156/157, total col 161;';
L{end+1} = '      G = general-govt FCE CVM SA (A2304080V). w_nm_g=0.886118 (I-O) wired structurally, not here.';

write_results(outfile, L);
end
