% SCRATCH N1.3: MCE temporary-arm paths at T=400 (deviation from the no-shock path), same machinery as lr_probe's MCE column.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
global M_ options_ %#ok<NUSED>
T = 400; S0 = pf_exhibit_setup(T/2); CLS = shock_defs('class');
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));
b0 = S0.fullb; b0.guess = S0.oo2T0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
fprintf('BASE relres %.2e\n', d0.relres);
V = {'AU_YHAT_NM_DEM','AU_YHAT_NMK_DEM','AU_Y_GAP','AU_QM_GAP','AU_YHAT_DW_GAP','AU_IV_GAP','AU_K','AU_KB_NM','AU_HH_COR','AU_M','AU_RKB_GAP','AU_TAU_CIT_GAP','AU_B_G','AU_U_GAP','AU_I_GAP'};
for arm = {'eps_c','eps_tp','eps_s'}
    ix = find(strcmp({CLS.cert}, arm{1}) & strcmp({CLS.arm}, ''), 1); sh = CLS(ix);
    t = regexp(ctab, ['^ARM ' arm{1} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors');
    if strcmp(arm{1},'eps_tp'), sz = 0.25; else, sz = str2double(t{1}); end
    a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = sz; a.shape = [1; zeros(T-1,1)];
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
    fprintf('\n== %s (size %.4g) relres %.2e\n', arm{1}, sz, d1.relres);
    for v = V
        i = find(strcmp(M_.endo_names, v{1}), 1); if isempty(i), continue, end
        x1 = oo1.endo_simul(i, S0.a.mlP+(1:T)); x0 = oo0.endo_simul(i, S0.a.mlP+(1:T));
        if any(strcmp(v{1}, {'AU_K','AU_KB_NM','AU_HH_COR','AU_M'})), dx = 100*(log(x1)-log(x0)); u='%'; else, dx = x1-x0; u='raw'; end
        fprintf('  %-16s %-3s Q20 %+.2e Q100 %+.2e Q200 %+.2e Q300 %+.2e Q400 %+.2e\n', v{1}, u, dx(20), dx(100), dx(200), dx(300), dx(400));
    end
end
