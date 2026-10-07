% dh1b_hump -- DH1b: decompose the no-shock u-gap hump (R0, live rebase calibration) by identity.
%   AU_U_GAP = 100(1-UBAR_EFF/100)(1-exp(AU_N_LEVEL - phi_lfp*AU_LFP_GAP)),  AU_N_LEVEL = log AU_N - AU_NSTAR_L,
%   AU_N = N_MKT + N_M + N_NMK + N_AG.  Prints each leg and the market host's launch distance to its target.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh1', 'hump_decomp.txt');
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare consumption_joint.mod nograph noclearall nopreprocessoroutput;
H = 200; [init, innov0, ~, last, desc] = auspac_baseline(H); s = simul_backward_model(init, H, innov0);
Q = [0 1 2 3 4 6 8 10 12 16 20 30 40]; rs = last + Q;           % Q0 = the launch quarter (history)
g = @(n) s.(n)(rs).data; p = @(n) M_.params(strcmp(M_.param_names, n));
phi = p('au_phi_lfp');
N = g('AU_N'); nstar = exp(g('AU_NSTAR_L'));
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
fprintf(fid, 'dh1b_hump | %s | res_carry %s | phi_lfp %.4f\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), desc.res_carry, phi);
fprintf(fid, '%-34s%s\n', 'quarter (Q0 = launch, history)', sprintf('%9s', strcat('Q', string(Q))));
row = @(nm, v) fprintf(fid, '%-34s%s\n', nm, sprintf('%+9.4f', v));
row('AU_U_GAP pp', g('AU_U_GAP'));
row('  100*AU_N_LEVEL (heads vs N*)', 100*g('AU_N_LEVEL'));
row('  100*phi*AU_LFP_GAP (particip.)', 100*phi*g('AU_LFP_GAP'));
row('AU_Y_GAP x100', 100*g('AU_Y_GAP'));
row('AU_YHAT_NM_DEM x100', 100*g('AU_YHAT_NM_DEM'));
row('AU_H_GAP x100 (hours, unread)', 100*g('AU_H_GAP'));
fprintf(fid, '-- heads by sector, %% of N* (sums to 100*(N/N*-1) = heads gap)\n');
for n = {'AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG'}
    v = g(n{1}); row(['  ' n{1} ' share-dev'], 100*(v ./ nstar - [v(1)/nstar(1)]*ones(size(v))) );
end
row('  100*(N/N* - 1)', 100*(N ./ nstar - 1));
fprintf(fid, '-- the market employment host (log points x100)\n');
row('  target - log N_MKT (ECM distance)', 100*(g('AU_N_TARGET') - log(g('AU_N_MKT'))));
row('  AU_N_O - log N_MKT', 100*(g('AU_N_O') - log(g('AU_N_MKT'))));
row('  100*dlog N_MKT', [NaN; 100*diff(log(g('AU_N_MKT')))]);
row('  100*dlog YER', [NaN; 100*diff(log(g('AU_YER')))]);
fprintf('dh1b -> %s\n', out);
