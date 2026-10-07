% p1125 -- ROW 11.25 M1 (scratch, 11.1m build): which feedback makes non-mining capital diverge after a TRANSITORY eps_i?
% Same PF exhibit, parameters switched one at a time (reference recomputed per config by pf_uref_auspac's cache key).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
cd(fullfile(root,'model')); T = 200; S = pf_exhibit_setup(T); m = S.mlP; ix = @(n) find(strcmp(M_.endo_names,n),1); pix = @(n) find(strcmp(M_.param_names,n),1);
P0 = M_.params;
cfgs = {'base', {}; 'taylor_u_r=0', {'au_taylor_u_r', 0}; 'nlive=0', {'au_nlive', 0}; 'n_ygap_sr=0', {'au_n_ygap_sr', 0}};
q = [8 20 40 80 120 160 200];
for c = 1:size(cfgs,1)
  M_.params = P0; kv = cfgs{c,2}; for k = 1:2:numel(kv), M_.params(pix(kv{k})) = kv{k+1}; end
  try
    b0 = S.fullb; b0.guess = S.ooT0.endo_simul; a = S.a; a.uref = []; [oo0, d0] = pf_solve_auspac(T, a, b0);
    b1 = S.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
    e = @(n) oo1.endo_simul(ix(n), m+(1:T)) - oo0.endo_simul(ix(n), m+(1:T)); el = @(n) 100*(log(oo1.endo_simul(ix(n), m+(1:T))) - log(oo0.endo_simul(ix(n), m+(1:T))));
    fprintf('P1125 %-14s relres %.1e/%.1e\n', cfgs{c,1}, d0.relres, d1.relres);
    L = {'lnKB_NM %', el('AU_KB_NM'); 'lnIB_NM %', el('AU_IB_NM'); '100 DEM gap', 100*e('AU_YHAT_NM_DEM'); 'U_GAP', e('AU_U_GAP'); 'I_GAP', e('AU_I_GAP'); 'lnYER %', el('AU_YER'); 'lnW %', el('AU_W')};
    for r = 1:size(L,1), x = L{r,2}; fprintf(['P1125     %-12s' repmat(' %+8.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
  catch ME, fprintf('P1125 %s ERROR %s\n', cfgs{c,1}, ME.message); end
end
M_.params = P0;
