% pdrift -- ROW 11.26 M1 (scratch): the full 11.1m recipe (live target x share + real-wage leg, normalised CES, 10.2r, FIN) under the PERMANENT
% +10% commodity shock (W3's construction). Decompose the employment target's legs and the objects they read, Q20..Q200.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
mj = fullfile(root,'model','consumption_joint.mod'); src0 = fileread(mj);
try
db = dseries(fullfile(root,'data','dbase_updated.mat')); kb = log(db.AU_KB_NM.data); el = db.AU_ELS_L.data; ok = find(isfinite(kb) & isfinite(el)); x0 = kb(ok(end)) - el(ok(end));
al = str2double(regexp(src0, '(?m)^au_ces_alpha\s*=\s*([0-9.eE+-]+);', 'tokens', 'once')); sg = str2double(regexp(src0, '(?m)^au_ces_sigma\s*=\s*([0-9.eE+-]+);', 'tokens', 'once'));
xi = (sg-1)/sg; dgam = (1/xi)*log(al*exp(xi*x0)+1-al);
s = strrep(src0, 'log(AU_KB_NM)-AU_ELS_L)))', 'log(AU_KB_NM)-AU_ELS_L-au_ces_kl0)))+au_ces_dgam');
s = regexprep(s, '(?m)^parameters\n', sprintf('parameters\n\tau_ces_kl0\n\tau_ces_dgam\n'), 'once');
s = regexprep(s, '(?m)^model;', sprintf('au_ces_kl0 = %.16g;\nau_ces_dgam = %.16g;\nmodel;', x0, dgam), 'once');
fh = fopen(mj,'w'); fwrite(fh, s); fclose(fh);
cd(fullfile(root,'model')); T = 200; S = pf_exhibit_setup(T); m = S.mlP; ix = @(n) find(strcmp(M_.endo_names,n),1); P = @(n) M_.params(strcmp(M_.param_names,n));
b0 = S.fullb; b0.guess = S.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S.a, b0);
aP = S.a; ipc = find(strcmp(S.xnames,'res_AU_PCOM_BAR')); aP.Xall(1, ipc) = aP.Xall(1, ipc) + log(1.10);
b1 = S.fullb; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, aP, b1);
e = @(n) oo1.endo_simul(ix(n), m+(1:T)) - oo0.endo_simul(ix(n), m+(1:T)); em = @(n) oo1.endo_simul(ix(n), m-1+(1:T)) - oo0.endo_simul(ix(n), m-1+(1:T));
el2 = @(n) 100*(log(oo1.endo_simul(ix(n), m+(1:T))) - log(oo0.endo_simul(ix(n), m+(1:T))));
w = P('au_n_mkt_w'); demleg = w*em('AU_YHAT_NM_DEM')/P('au_w_qn_nm')*P('au_n_hat_y'); rwleg = w*P('au_n_rw')*em('AU_RW_L');
nh = e('AU_N_HAT');
q = [20 40 80 120 160 186 190 200];
L = {'100 N_HAT', 100*nh; '100 dN_HAT (growth)', 100*[0 diff(nh)]; '100 DEM leg (in)', 100*demleg; '100 RW leg (in)', 100*rwleg; '100 YHAT_NM_DEM', 100*e('AU_YHAT_NM_DEM'); '100 AU_RW_L', 100*e('AU_RW_L'); ...
     '100 Q_NM_DEM_L', 100*e('AU_Q_NM_DEM_L'); '100 QN_NM_L', 100*e('AU_QN_NM_L'); 'lnKB_NM %', el2('AU_KB_NM'); 'U_GAP', e('AU_U_GAP'); 'I_GAP', e('AU_I_GAP'); 'lnW %', el2('AU_W'); 'lnPQ_NM %', el2('AU_PQ_NM'); ...
     '100 PROD_TR', 100*e('AU_PROD_TR'); 'lnN %', el2('AU_N'); '100 PE_MCE_AU_N', 100*e('PE_MCE_AU_N'); 'lnYER %', el2('AU_YER')};
fprintf('PDRIFT auspac MCE (full recipe) permanent pcom +10%%, relres %.1e/%.1e  Q %s\n', d0.relres, d1.relres, mat2str(q));
for r = 1:size(L,1), x = L{r,2}; fprintf(['PDRIFT   %-22s' repmat(' %+10.6f',1,numel(q)) '\n'], L{r,1}, x(q)); end
catch ME, fprintf('PDRIFT ERROR %s\n', getReport(ME,'extended','hyperlinks','off')); end
fh = fopen(mj,'w'); fwrite(fh, src0); fclose(fh); fprintf('PDRIFT restored %d\n', strcmp(fileread(mj), src0));
