function res = estimate_mining_investment_ecm(outfile)
%ESTIMATE_MINING_INVESTMENT_ECM  MATLAB port of estimate_mining_investment_ecm.py
%   (audit fix #6 + #8 residual; provenance fix 2026-06-05; M9 re-estimation
%   2026-06-11 under the model's rho_pcomgap=0.60). Produces
%   results_mining_investment_ecm.txt — the producer of record for the LIVE
%   au_pac.mod params b0_ibm/theta_ibm/sigma_ibm/b1_ibm/b3_ibm + eps_ib_m std.
%
%   Two ECM runs in pp gap-space (comgap = the MODEL's pcom_gap AR(rho_pcomgap)
%   accumulator of 100*dln_pcom, NOT an HP gap; the EC level is the HP gap of
%   log mining investment, per-sample — HP is endpoint-dependent so each run
%   rebuilds its own regressors):
%     (a) rate-diagnostic (with igap from dataset.csv; n=128 keys, N=125):
%         shows the domestic-rate term insignificant / absurd => sigma_ibm=0.
%     (b) restricted (no igap; n=154 keys, N=151): THE MODEL-USED RUN.
%   Recovery: b0_ibm=-a3, theta_ibm=-a1/a3, b1_ibm=b1, b3_ibm=b3.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_investment_ecm.matport.txt');
end
RHO_PCOMGAP = 0.745;      % model pcom_gap persistence (au_pac.mod rho_pcomgap). T2.1 2026-06-11: now
                          % ESTIMATED (estimate_pcomgap_persistence.m: SSR fit of the accumulator to the
                          % RBA A$ ICP HP-gap, 0.745 [0.695,0.785]) — was the Architecture-B calibration
                          % 0.60 (f5a2a68), before that 0.92. Joint re-run here under 0.745 (the M9
                          % regressor-consistency discipline: the ECM is always re-estimated on the
                          % accumulator the model actually feeds). 0.60-vintage loadings: b0=0.1291
                          % theta=0.8583 b1=0.0898 b3=0.0891; 0.92-vintage in git history.

root = auspac_root();

% ---- mining investment (log) ----
[yq_mi, miv] = load_macro_csv(fullfile(root, 'data', 'mining_investment_quarterly_cvm.csv'), ...
                              'mining_gfcf_cvm_q');
lnIbm_all = log(miv);

% ---- commodity AUD index (monthly -> quarterly avg, log) ----
[yq_c, cv] = load_commodity_quarterly(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'));
lncom_all = log(cv);

% ---- domestic policy-rate gap from dataset.csv (au_irate - au_irate_bar), pp ----
[yq_r1, irate] = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_irate');
[yq_r2, ibar]  = load_macro_csv(fullfile(root, 'dataset.csv'), 'au_irate_bar');
[yq_ig, irate_a, ibar_a] = align_quarters(yq_r1, irate, yq_r2, ibar);
igap_all = irate_a - ibar_a;

keys_full = intersect(yq_mi, yq_c);          % restricted-ECM sample (mining inv ∩ commodity)
keys_rate = intersect(keys_full, yq_ig);     % rate-diagnostic subsample (∩ dataset.csv)

% ---- (a) rate-diagnostic ECM (with igap) ----
rd = run_ecm(keys_rate, true);
a2_rd = rd.b(3); t_a2_rd = rd.tstat(3);
a3_rd = rd.b(4);
sigma_diag = a2_rd / a3_rd;
rate_present = abs(t_a2_rd) > 1.64;

% ---- (b) restricted ECM (no igap) — THE MODEL-USED RUN ----
rb = run_ecm(keys_full, false);
a1 = rb.b(2);                 % a1 comgap(-1)
a3 = rb.b(3); t_a3 = rb.tstat(3);
b1_hat = rb.b(4); b3_hat = rb.b(5);
ec_present = (a3 < 0) && (abs(t_a3) > 1.64);
b0_ibm = -a3; theta_ibm = -a1/a3; sigma_ibm = 0;

res = struct('b0_ibm', b0_ibm, 'theta_ibm', theta_ibm, 'sigma_ibm', sigma_ibm, ...
             'b1_ibm', b1_hat, 'b3_ibm', b3_hat, 'N_restricted', rb.n, 'N_rate', rd.n);

names_rd = {'const', 'a1 comgap(-1)', 'a2 igap(-1)', 'a3 ibm_gap(-1)', 'b1 dln_ibm(-1)', 'b3 dln_pcom'};
names_rb = {'const', 'a1 comgap(-1)', 'a3 ibm_gap(-1)', 'b1 dln_ibm(-1)', 'b3 dln_pcom'};

L = {};
L{end+1} = 'Mining-investment ECM re-estimation (audit #6; provenance fix 2026-06-05, model ECM form, pp)';
L{end+1} = 'The model uses the RESTRICTED ECM (b) below (rate term dropped => sigma_ibm=0).';
L{end+1} = '';
L{end+1} = sprintf('(a) RATE-DIAGNOSTIC ECM (with igap)  n=%d (%s..%s)', ...
                   numel(keys_rate), key2str(keys_rate(1)), key2str(keys_rate(end)));
for j = 1:numel(names_rd)
    L{end+1} = sprintf('    %-18s = %+.4f (t=%+.2f)', names_rd{j}, rd.b(j), rd.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('    R2=%.3f DW=%.2f N=%d', rd.R2, rd.dw, rd.n);
L{end+1} = sprintf(['    rate term significant: %s (a2 t=%+.2f); implied sigma_ibm=a2/a3=%+.2f ' ...
                    '(absurd/wrong-signed) => DROP => sigma_ibm=0'], ...
                   py_bool(rate_present), t_a2_rd, sigma_diag);
L{end+1} = '';
L{end+1} = sprintf('(b) RESTRICTED ECM (no igap; MODEL-USED RUN)  n=%d (%s..%s)', ...
                   numel(keys_full), key2str(keys_full(1)), key2str(keys_full(end)));
for j = 1:numel(names_rb)
    L{end+1} = sprintf('    %-18s = %+.4f (t=%+.2f)', names_rb{j}, rb.b(j), rb.tstat(j)); %#ok<AGROW>
end
L{end+1} = sprintf('    R2=%.3f DW=%.2f N=%d  std(eps_ibm)=%.4f', rb.R2, rb.dw, rb.n, rb.sd);
L{end+1} = sprintf('    level-EC (a3) significant&right-signed: %s (t=%+.2f)', py_bool(ec_present), t_a3);
L{end+1} = '';
L{end+1} = sprintf('=> b0_ibm=%.4f, theta_ibm=%.4f, sigma_ibm=%.1f, b1_ibm=%.4f, b3_ibm=%.4f  (b0*theta=%.4f)', ...
                   b0_ibm, theta_ibm, sigma_ibm, b1_hat, b3_hat, b0_ibm*theta_ibm);
L{end+1} = '   T2.1 joint re-run vintage (2026-06-11): comgap regressor = AR(0.745) accumulator, matching the';
L{end+1} = '   ESTIMATED model rho_pcomgap (estimate_pcomgap_persistence.m; was the 0.60 Architecture-B cal).';
L{end+1} = '   0.60-vintage: 0.1291/0.8583/0/0.0898/0.0891; 0.92-vintage in git history. std(eps_ibm) = eps_ib_m';
L{end+1} = '   shock std (audit L8). theta maps to the live theta_ibm_cf = theta/(1-s_rent_m) (T1.8).';

write_results(outfile, L);

    function R = run_ecm(keys, with_rate)
    % Build pp-scaled regressors over `keys` and run the ECM (model-consistent
    % comgap accumulator). Indexing mirrors the Python exactly: level series
    % length T+1, diffs length T, y = dln_ibm(3:T), lagged regressors (2:T-1),
    % contemporaneous dln_pcom(3:T).
    [tfm, locm] = ismember(keys, yq_mi);  assert(all(tfm));
    [tfc, locc] = ismember(keys, yq_c);   assert(all(tfc));
    lnIbm_a = lnIbm_all(locm);
    lncom_a = lncom_all(locc);
    dln_ibm  = 100 * diff(lnIbm_a);              % pp
    dln_pcom = 100 * diff(lncom_a);              % pp
    [~, g_] = hp_filter(lnIbm_a, 1600);
    ibm_gap = 100 * g_;                          % pp investment deviation (the EC 'level')
    comgap = ar_accum(dln_pcom, RHO_PCOMGAP);    % model pcom_gap accumulator, zero IC
    T = numel(dln_ibm);
    y = dln_ibm(3:T);
    cols = [ones(T-2, 1), comgap(2:T-1)];
    if with_rate
        [tfi, loci] = ismember(keys, yq_ig);  assert(all(tfi));
        igap = igap_all(loci);
        igap = igap(2:end);                      % align to diff length (pp)
        cols = [cols, igap(2:T-1)];
    end
    cols = [cols, ibm_gap(2:T-1), dln_ibm(2:T-1), dln_pcom(3:T)];
    R = ols_full(cols, y);
    end
end

function s = key2str(yq)
% Python tuple repr of a quarter key: (year, quarter)
s = sprintf('(%d, %d)', floor((yq-1)/4), mod(yq-1, 4) + 1);
end

function s = py_bool(tf)
if tf, s = 'True'; else, s = 'False'; end
end
