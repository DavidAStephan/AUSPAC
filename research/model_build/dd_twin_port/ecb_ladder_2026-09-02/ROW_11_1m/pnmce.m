% pnmce -- why is the auspac's MCE monetary unemployment response 1/3 of R0's on the same GDP trough (Okun 0.11 vs 0.30; production 0.48/0.52)?
% Decompose the employment host diff(log AU_N) term by term, R0 (backward arm) vs MCE (PF, FIN on), eps_i 100bp.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
q = [2 4 6 8 10 12 16 20];
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(n) M_.params(strcmp(M_.param_names, n));
[initB, innov0B, exonB, lastB] = auspac_baseline(200); sim0 = simul_backward_model(initB, 200, innov0B);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i'),1));
[s1, ~] = shock_run_arm(sh, 0.25, innov0B, exonB, initB, 200, lastB);
rs = (lastB+1):(lastB+200); rsm = lastB:(lastB+199);
d = @(n) s1{n}(rs).data' - sim0{n}(rs).data'; dm = @(n) s1{n}(rsm).data' - sim0{n}(rsm).data';
lnN = 100*(log(s1{'AU_N'}(rs).data') - log(sim0{'AU_N'}(rs).data')); lnNm = [0 lnN(1:end-1)];
ecm = 100*P('au_ecm_pac_n')*(dm('AU_N_TARGET') - lnNm/100);
pe = 100*(d('pe_n_o') + P('au_n_hat_w')*d('pe_n_hat'));
ygs = 100*P('au_n_ygap_sr')*d('AU_YHAT_NM_DEM'); dy = 100*P('au_n_dy')*(100*(log(s1{'AU_YER'}(rs).data')-log(sim0{'AU_YER'}(rs).data')))/100;
pr = {'100 dlog N (level)', lnN; '100 N_TARGET', 100*d('AU_N_TARGET'); '100 N_HAT', 100*d('AU_N_HAT'); '100 YHAT_NM', 100*d('AU_YHAT_NM'); '100 YHAT_NM_DEM', 100*d('AU_YHAT_NM_DEM'); ...
      'U_GAP', d('AU_U_GAP'); 'cum ECM', cumsum(ecm); 'cum PE (VAR)', cumsum(pe); 'cum ygap_sr*DEM', cumsum(ygs); 'cum dy', cumsum(dy)};
fprintf('PNMCE R0 eps_i   Q %s\n', mat2str(q)); for r = 1:size(pr,1), x = pr{r,2}; fprintf(['PNMCE   %-20s' repmat(' %+8.4f',1,numel(q)) '\n'], pr{r,1}, x(q)); end
% MCE
S = pf_exhibit_setup(200); T = 200; m = S.mlP; ix = @(n) find(strcmp(M_.endo_names,n),1); P = @(n) M_.params(strcmp(M_.param_names, n));
b0 = S.fullb; b0.guess = S.ooT0.endo_simul; [oo0, ~] = pf_solve_auspac(T, S.a, b0);
b1 = S.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, S.a, b1);
e = @(n) oo1.endo_simul(ix(n), m+(1:T)) - oo0.endo_simul(ix(n), m+(1:T)); em = @(n) oo1.endo_simul(ix(n), m-1+(1:T)) - oo0.endo_simul(ix(n), m-1+(1:T));
lnN = 100*(log(oo1.endo_simul(ix('AU_N'), m+(1:T))) - log(oo0.endo_simul(ix('AU_N'), m+(1:T))));
lnNm = 100*(log(oo1.endo_simul(ix('AU_N'), m-1+(1:T))) - log(oo0.endo_simul(ix('AU_N'), m-1+(1:T))));
ecm = 100*P('au_ecm_pac_n')*(em('AU_N_TARGET') - lnNm/100); pe = 100*e('PE_MCE_AU_N'); ygs = 100*P('au_n_ygap_sr')*e('AU_YHAT_NM_DEM');
pr = {'100 dlog N (level)', lnN; '100 N_TARGET', 100*e('AU_N_TARGET'); '100 N_HAT', 100*e('AU_N_HAT'); '100 YHAT_NM', 100*e('AU_YHAT_NM'); '100 YHAT_NM_DEM', 100*e('AU_YHAT_NM_DEM'); ...
      'U_GAP', e('AU_U_GAP'); 'cum ECM', cumsum(ecm); 'cum PE (MCE)', cumsum(pe); 'cum ygap_sr*DEM', cumsum(ygs); '100 dlog YER', 100*(log(oo1.endo_simul(ix('AU_YER'), m+(1:T))) - log(oo0.endo_simul(ix('AU_YER'), m+(1:T))))};
fprintf('PNMCE MCE eps_i relres %.1e  Q %s\n', d1.relres, mat2str(q)); for r = 1:size(pr,1), x = pr{r,2}; fprintf(['PNMCE   %-20s' repmat(' %+8.4f',1,numel(q)) '\n'], pr{r,1}, x(q)); end
fprintf('PNMCE params au_ecm_pac_n %.4f au_n_hat_rho %.4f au_n_hat_y %.4f au_n_ygap_sr %.4f\n', P('au_ecm_pac_n'), P('au_n_hat_rho'), P('au_n_hat_y'), P('au_n_ygap_sr'));
