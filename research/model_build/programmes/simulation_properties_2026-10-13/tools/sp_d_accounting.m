function sp_d_accounting(out, arms, ecv)
% sp_d_accounting -- ROW SP.D Tier 0 (R0, the live record): EXACT accounting of the consumption host under eps_i, eps_g and eps_tot_perm.
% (A) the host: each term's deviation (shocked - no-shock), cumulated = its contribution to 100*dlog AU_HH_COR; identity residual printed.
% (B) the target: each term of AU_HH_TARGET's deviation (the long-run level consumption error-corrects to), by term.
% Token 'SP_D ACCOUNTING: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if nargin < 2 || isempty(arms), arms = {'eps_i', 'eps_g', 'eps_tot_perm'}; end
if nargin > 2 && ~isempty(ecv)   % SP.D2 / R219: the consumption EC at ecv WITH the h-vector re-minted there (sp_d_pacnls_H.mat), L1 at the record
    HS = load(fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_d', 'sp_d_pacnls_H.mat')); ie = find(abs(HS.EC - ecv) < 1e-9, 1); assert(~isempty(ie));
    [tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf)); M_.params(ix) = HS.H(:, ie, 2); M_.params(strcmp(M_.param_names, 'au_ecm_pac_consumption')) = ecv;
end
pv = @(n) M_.params(strcmp(M_.param_names, n)); T = 200;   % a SNAPSHOT, taken after any override above
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_D ACCOUNTING (R0) | EC %.4f | %s\n', pv('au_ecm_pac_consumption'), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0);
Q = [1 2 4 6 8 12 16 20 40 100 200]; ql = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
for a = arms
    sz = str2double(regexp(ctab, ['^ARM ' a{1} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
    ex = strtrim(strsplit(char(regexp(ctab, ['^ARM ' a{1} '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ','));
    X = innov0.data; for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end
    s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); r = (last+1):(last+T); rl = r - 1; rl2 = r - 2;
    d = @(n, rr) s1.(n)(rr).data - s0.(n)(rr).data; dlg = @(n, rr) log(s1.(n)(rr).data) - log(s0.(n)(rr).data);
    C = struct();
    C.expect_perm_income = d('pe_ocor', r);
    C.error_correction   = pv('au_ecm_pac_consumption')*(d('AU_HH_TARGET', rl) - dlg('AU_HH_COR', rl));
    C.momentum           = pv('au_hh_cor_pac_L1')*(dlg('AU_HH_COR', rl) - dlg('AU_HH_COR', rl2));
    C.output_gap_leg     = pv('b3_c')*d('AU_Y_GAP', r);
    C.wage_bill_growth   = pv('alpha_c_wb')*(d('AU_WB_L', rl) - d('AU_WB_L', rl2));
    C.debt_deposit_legs  = pv('au_c_dsr')*(d('AU_DSR_GAP', r) - d('AU_DSR_GAP', rl)) + pv('au_c_dep')*(d('AU_DEP_INC_GAP', r) - d('AU_DEP_INC_GAP', rl));
    C.transfer_leg       = pv('au_c_trwb')*(d('AU_TR_H_REAL_GAP', rl) - d('AU_TR_H_REAL_GAP', rl2));
    C.growth_neutrality  = pv('pac_consumption_component1_pac_growth_neutrality_correction')*(d('AU_HH_OCOR_L', rl) - d('AU_HH_OCOR_L', rl2));
    C.expect_rate_gap    = pv('au_c_tw_i')*d('pe_i_gap', r);
    C.expect_infl_gap    = pv('au_c_tw_pi')*d('pe_pi_gap', r);
    C.expect_income_ratio= pv('au_c_tw_yh')*d('pe_yh', r);
    C.expect_payroll_tax = pv('au_c_tw_tau')*d('pe_c_tau', r);
    f = fieldnames(C); tot = zeros(T,1);
    p('\n=== %s: (A) the host, CUMULATED contributions to 100*dlog consumption\n%-22s%s\n', a{1}, 'term', sprintf('%9s', ql{:}));
    for k = 1:numel(f), c = 100*cumsum(C.(f{k})); tot = tot + C.(f{k}); p('%-22s%s\n', f{k}, sprintf('%+9.3f', c(Q))); end
    lev = 100*dlg('AU_HH_COR', r); p('%-22s%s\n%-22s%s\n', 'consumption (level)', sprintf('%+9.3f', lev(Q)), 'identity residual', sprintf('%+9.1e', lev(Q) - 100*subsref(cumsum(tot), struct('type','()','subs',{{Q}}))));
    T_ = struct('perm_income', d('AU_HH_OCOR_L', r), 'income_ratio_PV', d('AU_PV_YH', r), 'payroll_tax', pv('au_c_tw_tau')*d('AU_TAU_PAYG_GAP', r), ...
        'real_rate_gap', pv('au_c_tw_i_live')*d('AU_I_GAP', r) + pv('au_c_tw_pi_live')*d('AU_PI_GAP', r), ...
        'labour_income', pv('beta_cl')*(d('AU_WT_H_REAL_GAP', rl) - d('AU_YH_INC_AGG', rl)), ...
        'transfer_income', pv('beta_ct')*(d('AU_TR_H_REAL_GAP', rl) - d('AU_TR_H_FISC', rl) - d('AU_YH_INC_AGG', rl)), ...
        'property_income', pv('beta_cp')*(d('AU_PROP_H_REAL_GAP', rl) - d('AU_YH_INC_AGG', rl)), 'wealth', pv('au_c_w')*(d('AU_WEALTH_GAP', rl) - d('AU_YH_INC_AGG', rl)));
    g = fieldnames(T_); tt = zeros(T,1);
    p('=== %s: (B) the target, by term (level deviation, x100)\n', a{1});
    for k = 1:numel(g), tt = tt + T_.(g{k}); p('%-22s%s\n', g{k}, sprintf('%+9.3f', 100*T_.(g{k})(Q))); end
    tg = 100*d('AU_HH_TARGET', r); p('%-22s%s\n%-22s%s\n', 'target (level)', sprintf('%+9.3f', tg(Q)), 'identity residual', sprintf('%+9.1e', tg(Q) - 100*tt(Q)));
end
p('\nSP_D ACCOUNTING: DONE\n'); fclose(fid); type(out);
end
