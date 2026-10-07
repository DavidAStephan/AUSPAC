addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
try
cd(fullfile(root,'model')); pf_gates_auspac;
mc = fileread(fullfile(root,'model','consumption_joint_mce.mod')); fprintf('P1125B %s | %s\n', regexp(mc, 'AU_N_HAT =[^;]*;', 'match', 'once'), regexp(mc, 'au_n_mkt_w = [^;]*;', 'match', 'once'));
ix = @(n) find(strcmp(M_.endo_names,n),1); mlP = S.a.mlP; q = [4 8 12 20 40 80 120 200];
e = @(n) ooS.endo_simul(ix(n), mlP+(1:200)) - ooC.endo_simul(ix(n), mlP+(1:200)); el = @(n) 100*(log(ooS.endo_simul(ix(n), mlP+(1:200))) - log(ooC.endo_simul(ix(n), mlP+(1:200))));
L = {'U_GAP', e('AU_U_GAP'); 'lnYER %', el('AU_YER'); 'lnKB_NM %', el('AU_KB_NM'); '100 DEM', 100*e('AU_YHAT_NM_DEM'); 'I_GAP', e('AU_I_GAP'); 'lnW %', el('AU_W'); 'PI_C', e('AU_PI_C'); 'lnC %', el('AU_HH_COR')};
fprintf('P1125B eps_i Q %s\n', mat2str(q)); for r = 1:size(L,1), x = L{r,2}; fprintf(['P1125B   %-10s' repmat(' %+8.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
catch ME, fprintf('P1125B ERROR %s\n', getReport(ME,'extended','hyperlinks','off')); end
