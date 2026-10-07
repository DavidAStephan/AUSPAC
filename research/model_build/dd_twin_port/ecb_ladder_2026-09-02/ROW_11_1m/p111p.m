addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
cd(fullfile(root,'model')); T = 200; S = pf_exhibit_setup(T); m = S.mlP; ix = @(n) find(strcmp(M_.endo_names,n),1);
b0 = S.fullb; b0.guess = S.ooT0.endo_simul; [oo0, ~] = pf_solve_auspac(T, S.a, b0);
b1 = S.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, S.a, b1);
q = [8 20 40 80 120 160 190 200];
e = @(n) oo1.endo_simul(ix(n), m+(1:T)) - oo0.endo_simul(ix(n), m+(1:T)); el = @(n) 100*(log(oo1.endo_simul(ix(n), m+(1:T))) - log(oo0.endo_simul(ix(n), m+(1:T))));
L = {'100 YHAT_NM_DEM', 100*e('AU_YHAT_NM_DEM'); '100 Q_NM_DEM_L', 100*e('AU_Q_NM_DEM_L'); '100 QN_NM_L', 100*e('AU_QN_NM_L'); 'lnKB_NM %', el('AU_KB_NM'); 'lnN %', el('AU_N'); '100 N_HAT', 100*e('AU_N_HAT'); 'U_GAP', e('AU_U_GAP'); ...
     'lnC %', el('AU_HH_COR'); 'lnW %', el('AU_W'); 'lnPQ_NM %', el('AU_PQ_NM'); 'RW_L', e('AU_RW_L'); 'I_GAP', e('AU_I_GAP'); 'PV_U', e('AU_PV_U'); 'lnYER %', el('AU_YER')};
fprintf('P111P eps_i transitory, relres %.1e, Q %s\n', d1.relres, mat2str(q));
for r = 1:size(L,1), x = L{r,2}; fprintf(['P111P   %-16s' repmat(' %+9.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
