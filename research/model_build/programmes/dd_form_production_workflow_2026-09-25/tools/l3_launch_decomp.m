% l3_launch_decomp -- ROW L3: the no-shock u-gap hump at launch, decomposed. R0, T = 40, CWD auspac/model, the calibration of record.
% The market employment host, quarter by quarter (NOT cumulated -- each term's contribution to that quarter's dlog N_MKT):
%   dlog N_MKT = ecm*(N_TARGET(-1) - log N_MKT(-1)) + L1*dlog N_MKT(-1) + L2*DLN_N2 + L3*DLN_N2(-1) + pe_n_o + gn*diff(N_O(-1))
%                + hat_w*pe_n_hat + ygap_sr*YHAT_NM_DEM + dy*dlog YER + res
% plus the u-gap identity and the launch distances. The history quarter (Q0 = launch) is printed beside the projection.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'l3: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 40; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', ['l3_launch_decomp' getenv('L3_SUFFIX') '.txt']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'l3_launch_decomp | %s | R0 | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B);
rs = (lastB-3):(lastB+12);   % 4 history quarters then Q1..Q12
x = @(v) s0{v}(rs).data; lagv = @(z) [NaN; z(1:end-1)];
lab = [arrayfun(@(k) sprintf('H%d', k), -3:0, 'UniformOutput', false), arrayfun(@(k) sprintf('Q%d', k), 1:12, 'UniformOutput', false)];
fprintf(fid, '%-44s%s\n', '', sprintf(' %8s', lab{:}));
row = @(lbl, v) fprintf(fid, '  %-42s%s\n', lbl, sprintf(' %+8.4f', v));
lnN = log(x('AU_N_MKT')); dln = [NaN; diff(lnN)];
ecm = P('au_ecm_pac_n'); L1 = P('au_n_pac_L1'); L2 = P('au_n_pac_L2'); L3 = P('au_n_pac_L3'); gn = P('pac_n_component1_pac_growth_neutrality_correction');
hw = P('au_n_hat_w'); ys = P('au_n_ygap_sr'); dy = P('au_n_dy');
dlnY = [NaN; diff(log(x('AU_YER')))];
t1 = ecm*lagv(x('AU_N_TARGET') - lnN);
t2 = L1*[NaN; dln(1:end-1)]; t3 = L2*x('AU_DLN_N2') + L3*lagv(x('AU_DLN_N2'));
t4 = x('pe_n_o') + hw*x('pe_n_hat'); t5 = gn*[NaN; diff(x('AU_N_O'))]; t5 = [NaN; t5(1:end-1)];
t6 = ys*x('AU_YHAT_NM_DEM'); t7 = dy*dlnY; t8 = x('res_AU_N_MKT');
row('100*dlog N_MKT', 100*dln);
row('  ECM ecm*(N_TARGET - lnN)(-1)', 100*t1); row('  own lags', 100*(t2 + t3)); row('  PAC expectations', 100*t4);
row('  growth-neutrality', 100*t5); row('  ygap_sr*YHAT_NM_DEM', 100*t6); row(sprintf('  GDP growth dy*dlogYER (dy %.3f)', dy), 100*t7);
row('  residual res_AU_N_MKT (carried)', 100*t8); row('  SUM of terms', 100*(t1+t2+t3+t4+t5+t6+t7+t8));
row('100*dlog YER', 100*dlnY); row('AU_Y_GAP x100', 100*x('AU_Y_GAP'));
row('launch distance 100*(N_TARGET - lnN_MKT)', 100*(x('AU_N_TARGET') - lnN));
row('N_HAT x100', 100*x('AU_N_HAT')); row('100*(lnN_MKT - NSTAR_MKT_L)', 100*(lnN - x('AU_NSTAR_MKT_L')));
row('CPI inflation AU_PI_AU annualised', 4*x('AU_PI_AU')); row('AU_RW_L x100', 100*x('AU_RW_L')); row('AU_U_GAP', x('AU_U_GAP')); row('100*phi*LFP_GAP', 100*P('au_phi_lfp')*x('AU_LFP_GAP')); row('-100*N_LEVEL', -100*x('AU_N_LEVEL'));
fprintf(fid, '\nL3 LAUNCH DECOMP: DONE\n'); fprintf('l3 -> %s\n', out);
