% dp2_tier0 -- DP2.1 (R139, WORKFLOW_DEPLOYMENT_DECISIONS.md): Tier 0 of the mining-deduction re-weight on the backward model, no build.
% The deduction: AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(exp(q) - 1)) - w_nm_g*AU_G,
%   q = AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch)   (the slice argument, consumption_joint.mod AU_HH_YPOT)
% (a) epsilon = 100*dlog exp(AU_YSTAR_L) / 100*dq, deviation from the no-shock path, at Q20/Q100/Q200 on
%     THE MINING-CAPACITY ARM (named in PREREG_DP2 §0 before this ran): res_AU_IB_M shifted PERMANENTLY by +0.01 (kind 'level'), the
%     mining investment host's residual; it moves AU_QNM_CYC through time-to-build and AU_K through AU_KB, and no labour-supply object;
%     and on eps_tot_perm (res_AU_PCOM_BAR, the class-table impulse, READ) for comparison. A one-quarter +0.01 res_AU_IB_M is disclosed.
% (b) the no-shock slice argument q and the factor (1 - phi*(e^q - 1)) at Q1/Q40/Q200 (the nonlinear form amplifies when baseline q != 0).
% (c) eps_tot_perm consumption / YPOT / GDP at phi_fo_w_qn_m in {record 0.0826, au_phi_fo*eps_mining(Q100)}.
% THE RULE (fixed by the workflow and PREREG_DP2): phi_fo_w_qn_m := au_phi_fo * eps_mining, eps_mining = the mining arm's ratio at Q100,
% printed to 4 dp on the line 'RULE eps_mining(Q100) = x.xxxx' and substituted as a literal (READ, never typed).
% Run: matlab -batch "addpath('research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/tools'); dp2_tier0"  (CWD = repo root)
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_decisions_2026-09-28', 'evidence', 'dp2', 'tier0.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tk = regexp(ctab, 'ARM eps_tot_perm\s+kind=res\s+exo=\{res_AU_PCOM_BAR\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); timp = str2double(tk{1});
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dp2_tier0 | %s | model %s | eps_tot_perm impulse %.9g (class table)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), timp);
ip = @(n) find(strcmp(M_.param_names, n)); P0 = M_.params; pv = @(n) P0(ip(n));
rep('parameters: phi_fo_w_qn_m %.6f | au_phi_fo %.4f | au_ypot_qk %.4f | au_elsqmt_launch %.6f | w_nm_g %.4f\n', pv('phi_fo_w_qn_m'), ...
    pv('au_phi_fo'), pv('au_ypot_qk'), pv('au_elsqmt_launch'), pv('w_nm_g'));
H = 200; Q = [1 4 8 20 40 100 200];
qarg = @(s, rs, P) s.AU_QNM_CYC(rs).data - P(ip('au_ypot_qk'))*(s.AU_ELS_L(rs).data - s.AU_QM_TREND(rs).data - P(ip('au_elsqmt_launch')));
[init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
jm = find(strcmp(exon, 'res_AU_IB_M')); jt = find(strcmp(exon, 'res_AU_PCOM_BAR'));
X = innov0.data; X(:, jm) = X(:, jm) + 0.01; sm = simul_backward_model(init, H, dseries(X, last+1, exon));
X = innov0.data; X(1, jm) = X(1, jm) + 0.01; s1 = simul_backward_model(init, H, dseries(X, last+1, exon));
X = innov0.data; X(1, jt) = X(1, jt) + timp; st = simul_backward_model(init, H, dseries(X, last+1, exon));
% ---- (a)
rep('\n==== (a) epsilon = 100 dlog Y* / 100 dq (deviation from the no-shock path)\n  %-58s%s\n', 'quarter', sprintf('%10s', strcat('Q', string(Q))));
A = {{'MINING-CAPACITY ARM: res_AU_IB_M +0.01 PERMANENT (decides)', sm}, {'disclosure: res_AU_IB_M +0.01 one quarter', s1}, {'eps_tot_perm (class impulse)', st}};
EPS = [];
for a = 1:numel(A)
    s = A{a}{2}; dy = 100*(s.AU_YSTAR_L(rs).data - s0.AU_YSTAR_L(rs).data); dq = 100*(qarg(s, rs, P0) - qarg(s0, rs, P0));
    dk = 100*(log(s.AU_K(rs).data) - log(s0.AU_K(rs).data)); dqm = 100*(log(s.AU_Q_M(rs).data) - log(s0.AU_Q_M(rs).data));
    e = dy./dq; if a == 1, EPS = e; end
    rep('  %s\n', A{a}{1});
    rep('    %-56s%s\n', '100 dq (slice argument)', sprintf('%+10.4f', dq(Q)));
    rep('    %-56s%s\n', '100 dlog Y*', sprintf('%+10.4f', dy(Q)));
    rep('    %-56s%s\n', 'epsilon = dlog Y*/dq', sprintf('%+10.4f', e(Q)));
    rep('    %-56s%s\n', '100 dlog AU_K', sprintf('%+10.4f', dk(Q)));
    rep('    %-56s%s\n', '100 dlog AU_Q_M', sprintf('%+10.4f', dqm(Q)));
end
epsm = round(EPS(100), 4);
rep('\nRULE eps_mining(Q100) = %.4f  -> phi_fo_w_qn_m := au_phi_fo * eps_mining = %.4f * %.4f = %.6f  (record %.6f)\n', ...
    epsm, pv('au_phi_fo'), epsm, pv('au_phi_fo')*epsm, pv('phi_fo_w_qn_m'));
% ---- (b)
q0 = qarg(s0, rs, P0);
rep('\n==== (b) the no-shock slice argument and factor (baseline drift)\n  %-40s%s\n', 'quarter', sprintf('%10s', strcat('Q', string(Q))));
rep('  %-40s%s\n', 'q (no-shock) x100', sprintf('%+10.4f', 100*q0(Q)));
rep('  %-40s%s\n', 'factor 1-phi*(e^q-1) at record', sprintf('%10.6f', 1 - pv('phi_fo_w_qn_m')*(exp(q0(Q)) - 1)));
rep('  %-40s%s\n', 'factor at the rule value', sprintf('%10.6f', 1 - pv('au_phi_fo')*epsm*(exp(q0(Q)) - 1)));
% ---- (c)
rep('\n==== (c) eps_tot_perm at phi_fo_w_qn_m in {record, rule}  (%% deviation from each case''s own no-shock path)\n  %-44s%s\n', 'quarter', sprintf('%10s', strcat('Q', string(Q))));
for v = [pv('phi_fo_w_qn_m'), pv('au_phi_fo')*epsm]
    M_.params = P0; M_.params(ip('phi_fo_w_qn_m')) = v;
    [init, innov0, exon, last] = auspac_baseline(H); b = simul_backward_model(init, H, innov0);
    X = innov0.data; X(1, jt) = X(1, jt) + timp; s = simul_backward_model(init, H, dseries(X, last+1, exon));
    rep('  phi_fo_w_qn_m = %.6f\n', v);
    rep('    %-42s%s\n', 'consumption AU_HH_COR %', sprintf('%+10.4f', 100*(log(s.AU_HH_COR(rs(Q)).data) - log(b.AU_HH_COR(rs(Q)).data))));
    rep('    %-42s%s\n', 'YPOT %', sprintf('%+10.4f', 100*(log(s.AU_HH_YPOT(rs(Q)).data) - log(b.AU_HH_YPOT(rs(Q)).data))));
    rep('    %-42s%s\n', 'GDP %', sprintf('%+10.4f', 100*(log(s.AU_YER(rs(Q)).data) - log(b.AU_YER(rs(Q)).data))));
    rep('    %-42s%s\n', 'no-shock YPOT level vs record case %', sprintf('%+10.4f', 100*(log(b.AU_HH_YPOT(rs(Q)).data) - log(s0.AU_HH_YPOT(rs(Q)).data))));
end
fprintf('dp2_tier0 -> %s\n', out);
