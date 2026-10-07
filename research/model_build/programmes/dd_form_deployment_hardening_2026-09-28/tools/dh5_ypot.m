% dh5_ypot -- DH5.1b: the income anchor AU_HH_YPOT on eps_tot_perm, R0, piece by piece (x100 log / % of YPOT), and the candidate
% resident trading gain TG = (1 - au_phi_fo)*AU_Q_M*(relative price of mining VA to consumer prices - its no-shock value), % of YPOT.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh5', 'ypot_decomp.txt');
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(n) M_.params(strcmp(M_.param_names, n)); H = 200; Q = [1 4 8 20 40 100 200];
[init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
X = innov0.data; j = strcmp(exon, 'res_AU_PCOM_BAR'); X(1, j) = X(1, j) + 0.1; s = simul_backward_model(init, H, dseries(X, last+1, exon));
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dh5_ypot | %s\n  %-46s%s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), 'quarter', sprintf('%9s', strcat('Q', string(Q))));
g = @(z, v) z.(v)(rs).data; qarg = @(z) g(z,'AU_QNM_CYC') - pv('au_ypot_qk')*(g(z,'AU_ELS_L') - g(z,'AU_QM_TREND') - pv('au_elsqmt_launch'));
yst = @(z) exp(g(z,'AU_YSTAR_L')); fac = @(z) 1 - pv('phi_fo_w_qn_m')*(exp(qarg(z)) - 1); gt = @(z) pv('w_nm_g')*g(z,'AU_G');
Y0 = g(s0,'AU_HH_YPOT'); r = @(v) rep('  %-46s%s\n', v{1}, sprintf('%+9.4f', v{2}(Q)));
r({'100 dlog YPOT', 100*(log(g(s,'AU_HH_YPOT')) - log(Y0))});
r({'  potential exp(YSTAR_L): 100 dlog', 100*(g(s,'AU_YSTAR_L') - g(s0,'AU_YSTAR_L'))});
r({'  mining slice factor: 100 dlog', 100*(log(fac(s)) - log(fac(s0)))});
r({'  q (slice argument) x100, dev', 100*(qarg(s) - qarg(s0))});
r({'  G term: -w_nm_g*dG, % of YPOT', -100*(gt(s) - gt(s0))./Y0});
r({'mining output Q_M: 100 dlog', 100*(log(g(s,'AU_Q_M')) - log(g(s0,'AU_Q_M')))});
r({'mining capacity QNM_CYC x100, dev', 100*(g(s,'AU_QNM_CYC') - g(s0,'AU_QNM_CYC'))});
pc = @(z) exp((g(z,'AU_P_C_L') + g(z,'AU_P_STAR_L') + g(z,'AU_PADJ_C'))/100); rpm = @(z) g(z,'AU_VN_M')./g(z,'AU_Q_M')./pc(z);
TG = (1 - pv('au_phi_fo'))*g(s,'AU_Q_M').*(rpm(s) - rpm(s0));
r({'relative price mining VA / CPI: 100 dlog', 100*(log(rpm(s)) - log(rpm(s0)))});
r({'candidate TG (resident), % of YPOT', 100*TG./Y0});
r({'  => 100 dlog (YPOT + TG) vs YPOT0', 100*(log(g(s,'AU_HH_YPOT') + TG) - log(Y0))});
r({'mining VA share of GDP, baseline %', 100*g(s0,'AU_VN_M')./g(s0,'AU_YEN')});
r({'consumption % dev', 100*(log(g(s,'AU_HH_COR')) - log(g(s0,'AU_HH_COR')))});
r({'GDP % dev', 100*(log(g(s,'AU_YER')) - log(g(s0,'AU_YER')))});
rep('  parameters: phi_fo_w_qn_m %.4f | au_phi_fo %.2f | au_ypot_qk %.4f | w_nm_g %.4f\n', pv('phi_fo_w_qn_m'), pv('au_phi_fo'), pv('au_ypot_qk'), pv('w_nm_g'));
