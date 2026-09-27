% dh5_tot_decomp -- DH5.1: why a PERMANENT +10 % commodity-price trend (eps_tot_perm, res_AU_PCOM_BAR, the class table's impulse)
% LOWERS household consumption in R0. Tier 0, no build. Three parts:
%  A. the consumption target's legs (AU_HH_TARGET, line-by-line) and the host's own short-run legs, deviations x100 at Q1..Q200;
%  B. the 30 largest |deviation| movers at Q1 and at Q20 over EVERY endogenous variable (dump everything: the fast-regime lesson);
%  C. channel switches (parameter overrides, one at a time): consumption peak/Q40/Q200, CPI y/y peak, GDP Q200.
repo = pwd; root = fullfile(repo, 'dd_twin');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh5', 'tot_decomp.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tk = regexp(ctab, 'ARM eps_tot_perm\s+kind=res\s+exo=\{res_AU_PCOM_BAR\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); imp = str2double(tk{1});
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dh5_tot_decomp | %s | model %s | eps_tot_perm impulse %.6g on res_AU_PCOM_BAR (class table)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), imp);
P0 = M_.params; ip = @(n) find(strcmp(M_.param_names, n)); H = 200; Q = [1 2 4 8 12 20 40 100 200];
[s, s0, rs] = runarm(P0, H, imp); d = @(v) s.(v)(rs).data - s0.(v)(rs).data; pv = @(n) P0(ip(n));
L1 = @(x) [0; x(1:end-1)];
rep('\n==== A. the consumption TARGET legs (deviation x100; the target enters the host lagged one quarter)\n');
rep('  %-44s%s\n', 'quarter', sprintf('%9s', strcat('Q', string(Q))));
agg = L1(d('AU_YH_INC_AGG'));
T = {'tau leg  au_c_tw_tau*TAU_PAYG_GAP', pv('au_c_tw_tau')*d('AU_TAU_PAYG_GAP'); 'AU_PV_YH (expected income ratio)', d('AU_PV_YH'); ...
     'anchor AU_HH_OCOR_L = log YPOT(-1)', d('AU_HH_OCOR_L'); 'rate leg  au_c_tw_i_live*I_GAP', pv('au_c_tw_i_live')*d('AU_I_GAP'); ...
     'inflation leg  au_c_tw_pi_live*PI_GAP', pv('au_c_tw_pi_live')*d('AU_PI_GAP'); ...
     'real-wage tilt beta_cl*(WT(-1) - AGG(-1))', pv('beta_cl')*(L1(d('AU_WT_H_REAL_GAP')) - agg); ...
     'transfer tilt beta_ct*(...)', pv('beta_ct')*(L1(d('AU_TR_H_REAL_GAP')) - L1(d('AU_TR_H_FISC')) - agg); ...
     'property tilt beta_cp*(PROP(-1) - AGG(-1))', pv('beta_cp')*(L1(d('AU_PROP_H_REAL_GAP')) - agg); ...
     'wealth tilt au_c_w*(WEALTH(-1) - AGG(-1))', pv('au_c_w')*(L1(d('AU_WEALTH_GAP')) - agg)};
tot = zeros(H, 1);
for k = 1:size(T, 1), tot = tot + T{k, 2}; rep('  %-44s%s\n', T{k, 1}, sprintf('%+9.4f', 100*T{k, 2}(Q))); end
rep('  %-44s%s\n', 'SUM', sprintf('%+9.4f', 100*tot(Q))); rep('  %-44s%s\n', 'AU_HH_TARGET (compiled)', sprintf('%+9.4f', 100*d('AU_HH_TARGET')'*0 + 100*subsref(d('AU_HH_TARGET'), struct('type','()','subs',{{Q}}))'));
lc = 100*(log(s.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data));
rep('  %-44s%s\n', 'consumption % dev', sprintf('%+9.4f', lc(Q)));
rep('  -- income components (deviation x100)\n');
for v = {'AU_WT_H_REAL_GAP','AU_WB_L','AU_PROP_H_REAL_GAP','AU_TR_H_REAL_GAP','AU_YH_INC_AGG','AU_YH_RATIO','AU_WEALTH_GAP','AU_Y_GAP','AU_U_GAP'}
    x = d(v{1}); rep('  %-44s%s\n', v{1}, sprintf('%+9.4f', 100*x(Q)));
end
rep('  %-44s%s\n', 'log YPOT x100', sprintf('%+9.4f', 100*(log(s.AU_HH_YPOT(rs(Q)).data) - log(s0.AU_HH_YPOT(rs(Q)).data))));
rep('  %-44s%s\n', 'GDP % dev', sprintf('%+9.4f', 100*(log(s.AU_YER(rs(Q)).data) - log(s0.AU_YER(rs(Q)).data))));
rep('  %-44s%s\n', 'CPI level P_C_L dev (log x100 units)', sprintf('%+9.4f', d('AU_P_C_L')'*0 + subsref(d('AU_P_C_L'), struct('type','()','subs',{{Q}}))'));
rep('  %-44s%s\n', 'P_X_L - P_M_L dev (ToT, log x100)', sprintf('%+9.4f', subsref(d('AU_P_X_L') - d('AU_P_M_L'), struct('type','()','subs',{{Q}}))'));
rep('  %-44s%s\n', 'PCOM_L dev (x100)', sprintf('%+9.4f', 100*subsref(d('AU_PCOM_L'), struct('type','()','subs',{{Q}}))'));
rep('  %-44s%s\n', 'nominal GDP % dev', sprintf('%+9.4f', 100*(log(s.AU_YEN(rs(Q)).data) - log(s0.AU_YEN(rs(Q)).data))));
% ---- B. dump every variable
for qq = [1 20 200]
    D = zeros(M_.endo_nbr, 1); nm = M_.endo_names;
    for k = 1:M_.endo_nbr
        try, a = s.(nm{k})(rs(qq)).data; b = s0.(nm{k})(rs(qq)).data; D(k) = a - b; catch, D(k) = NaN; end
    end
    D(~isfinite(D)) = 0; [~, o] = sort(abs(D), 'descend');
    rep('\n==== B. the 30 largest |raw deviation| at Q%d (units as the variable)\n', qq);
    for k = o(1:30)', rep('  %-28s %+14.6f\n', nm{k}, D(k)); end
end
% ---- C. channel switches
sw = {{'record', {}}, {'beta_cp x2 (property tilt)', {'beta_cp', 2*pv('beta_cp')}}, ...
      {'phi_fo_w_qn_m = 0 (mining-cyc out of YPOT)', {'phi_fo_w_qn_m', 0}}, ...
      {'au_wage_mspill = 0 (mining wage spill)', {'au_wage_mspill', 0}}, ...
      {'au_food_omega = 0 (oil into food)', {'au_food_omega', 0}}, ...
      {'au_c_tw_i_live = 0 (rate leg in target)', {'au_c_tw_i_live', 0}}};
rep('\n==== C. channel switches (R0): consumption peak (Q1-200) / Q40 / Q200; CPI y/y peak; GDP Q200; policy rate Q40 (pp ann)\n');
for k = 1:numel(sw)
    Pv = P0; a = sw{k}{2}; if ~isempty(a) && ~isempty(ip(a{1})), Pv(ip(a{1})) = a{2}; elseif ~isempty(a), rep('  %-46s (parameter %s not found)\n', sw{k}{1}, a{1}); continue, end
    [sx, s0x, rsx] = runarm(Pv, H, imp);
    c = 100*(log(sx.AU_HH_COR(rsx).data) - log(s0x.AU_HH_COR(rsx).data)); [~, im] = max(abs(c));
    p = movsum(sx.AU_PI_AU(rsx).data - s0x.AU_PI_AU(rsx).data, [3 0]); [~, ip2] = max(abs(p(1:40)));
    g = 100*(log(sx.AU_YER(rsx).data) - log(s0x.AU_YER(rsx).data)); r = 4*(sx.AU_I_AU(rsx).data - s0x.AU_I_AU(rsx).data);
    rep('  %-46s C %+8.4f@Q%-3d %+8.4f %+8.4f | CPI %+7.4f@Q%-2d | GDP200 %+7.4f | rate40 %+7.4f\n', sw{k}{1}, c(im), im, c(40), c(200), p(ip2), ip2, g(200), r(40));
end
M_.params = P0; fprintf('dh5 -> %s\n', out);

function [s, s0, rs] = runarm(Pv, H, imp)
global M_ %#ok<GVMIS>
M_.params = Pv; [init, innov0, exon, last] = twin_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
X = innov0.data; j = find(strcmp(exon, 'res_AU_PCOM_BAR')); X(1, j) = X(1, j) + imp; s = simul_backward_model(init, H, dseries(X, last+1, exon));
end
