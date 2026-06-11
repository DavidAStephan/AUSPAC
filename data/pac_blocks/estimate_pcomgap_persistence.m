function res = estimate_pcomgap_persistence(outfile)
%ESTIMATE_PCOMGAP_PERSISTENCE  T2.1 (roadmap 2026-06-11, G5): rho_pcomgap —
%   the ToT-gap accumulator persistence — becomes DATA, not a free choice.
%   The model state is pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom (the
%   stationary commodity level-gap every downstream coupling reads:
%   mining ECM, tb_gap, T0.1 fiscal, T0.2 GNI, T1.8 cash flow). The live
%   0.60 is the Architecture-B CALIBRATION (f5a2a68); the M9 mining ECM was
%   estimated conditional on it.
%   Primary estimate (the roadmap's literal instruction — "fit the
%   accumulator to the RBA ICP gap"): grid over rho_g, build the model
%   accumulator ar_accum(dln_pcom, rho_g) from the OBSERVED A$ ICP growth,
%   and pick the rho_g whose accumulator best fits (min SSR) the observed
%   ICP HP-gap. Diagnostics: plain AR(1) of the ICP gap; the implied
%   correlation and scale at the optimum.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_pcomgap_persistence.matport.txt');
end
root = auspac_root();

[~, cv] = load_commodity_quarterly(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'));
lc = log(cv);
dpc = 100 * diff(lc);                       % %/q
dpc = dpc - mean(dpc);                      % demeaned (the model flow is deviation-form)
[~, g] = hp_filter(lc, 1600);
icp_gap = 100 * g; icp_gap = icp_gap(2:end);   % pp, aligned to the diff sample

grid = 0.30:0.005:0.97;
ssr = nan(size(grid));
for i = 1:numel(grid)
    acc = ar_accum(dpc, grid(i));
    ssr(i) = sum((acc - icp_gap).^2);
end
[s0, i0] = min(ssr);
rho_fit = grid(i0);
acc0 = ar_accum(dpc, rho_fit);
cc = corrcoef(acc0, icp_gap); fitcorr = cc(1,2);
scale = (acc0' * icp_gap) / (acc0' * acc0);
% 95% band on the profile (1-param F bound, classical)
n = numel(icp_gap); dof = n - 1;
inset = ssr <= s0 * (1 + finv(0.95, 1, dof) / dof);
lo = grid(find(inset, 1, 'first')); hi = grid(find(inset, 1, 'last'));

Rar = ols_full(icp_gap(1:end-1), icp_gap(2:end));   % plain AR(1) diagnostic

res = struct('rho_pcomgap', rho_fit, 'ci', [lo hi], 'corr', fitcorr, ...
             'scale', scale, 'rho_ar1', Rar.b(1), 'N', n);

L = {};
L{end+1} = 'pcom_gap accumulator persistence (T2.1 / G5, roadmap 2026-06-11)';
L{end+1} = 'fit ar_accum(dln_pcom, rho) to the RBA A$ ICP HP-gap; rho grid 0.30..0.97 by SSR';
L{end+1} = '';
L{end+1} = sprintf('   rho_pcomgap (SSR fit) = %.3f   95%%-F band [%.3f, %.3f]   N=%d', rho_fit, lo, hi, n);
L{end+1} = sprintf('   fit: corr(acc, icp_gap)=%.3f   projection scale=%.3f (1 = level-consistent)', fitcorr, scale);
L{end+1} = sprintf('   plain AR(1) of the ICP gap = %.3f (t=%+.1f) [total persistence incl. the dln_pcom AR;', Rar.b(1), Rar.tstat(1));
L{end+1} = '    NOT the accumulator parameter — the model adds the dln_pcom AR(0.38) on top]';
L{end+1} = '';
L{end+1} = 'Live value 0.60 = Architecture-B calibration (f5a2a68). WRITEBACK: the SSR fit;';
L{end+1} = 'then the M9 mining ECM is RE-RUN JOINTLY under the new rho (RHO_PCOMGAP in';
L{end+1} = 'estimate_mining_investment_ecm.m — the regressor-consistency discipline), and';
L{end+1} = 'theta_ibm_cf re-mapped through s_rent_m (T1.8).';

write_results(outfile, L);
end
