% pces -- ROW 11.25 M5 (scratch): NORMALISE the non-mining CES at the launch point (capital elasticity = alpha, production's convention)
% on the 11.1m share-weighted MCE build; potential level unchanged at launch. Then PF gates + eps_i paths.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
mj = fullfile(root,'model','consumption_joint.mod'); src0 = fileread(mj);
try
db = dseries(fullfile(root,'data','dbase_updated.mat'));
kb = log(db.AU_KB_NM.data); el = db.AU_ELS_L.data; ok = find(isfinite(kb) & isfinite(el)); x0 = kb(ok(end)) - el(ok(end));
al = str2double(regexp(src0, '(?m)^au_ces_alpha\s*=\s*([0-9.eE+-]+);', 'tokens', 'once')); sg = str2double(regexp(src0, '(?m)^au_ces_sigma\s*=\s*([0-9.eE+-]+);', 'tokens', 'once'));
xi = (sg-1)/sg; e0 = al*exp(xi*x0)/(al*exp(xi*x0)+1-al); dgam = (1/xi)*log(al*exp(xi*x0)+1-al);
fprintf('PCES launch x0 = log KB_NM - ELS_L = %.4f ; capital elasticity at launch %.4f (alpha %.2f) ; gamma shift %+.6f\n', x0, e0, al, dgam);
old = 'log(AU_KB_NM)-AU_ELS_L)))';
assert(count(src0, old) == 1, 'anchor count %d', count(src0, old));
new = sprintf('log(AU_KB_NM)-AU_ELS_L-au_ces_kl0)))+au_ces_dgam');
s = strrep(src0, old, new);
s = regexprep(s, '(?m)^parameters\n', sprintf('parameters\n\tau_ces_kl0\n\tau_ces_dgam\n'), 'once');
s = regexprep(s, '(?m)^model;', sprintf('au_ces_kl0 = %.16g;\nau_ces_dgam = %.16g;\nmodel;', x0, dgam), 'once');
fh = fopen(mj,'w'); fwrite(fh, s); fclose(fh);
cd(fullfile(root,'model')); pf_gates_auspac;
fprintf('PCES compiled N_HAT: %s\n', regexp(fileread(fullfile(root,'model','consumption_joint_mce.mod')), 'AU_N_HAT =[^;]*;', 'match', 'once'));
ix = @(n) find(strcmp(M_.endo_names,n),1); mlP = S.a.mlP; q = [4 8 12 20 40 80 120 200];
e = @(n) ooS.endo_simul(ix(n), mlP+(1:200)) - ooC.endo_simul(ix(n), mlP+(1:200)); el2 = @(n) 100*(log(ooS.endo_simul(ix(n), mlP+(1:200))) - log(ooC.endo_simul(ix(n), mlP+(1:200))));
L = {'U_GAP', e('AU_U_GAP'); 'lnYER %', el2('AU_YER'); 'lnKB_NM %', el2('AU_KB_NM'); '100 QN_NM_L', 100*e('AU_QN_NM_L'); '100 DEM', 100*e('AU_YHAT_NM_DEM'); 'I_GAP', e('AU_I_GAP'); 'lnW %', el2('AU_W'); 'lnC %', el2('AU_HH_COR')};
fprintf('PCES eps_i Q %s\n', mat2str(q)); for r = 1:size(L,1), x = L{r,2}; fprintf(['PCES   %-10s' repmat(' %+8.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
catch ME, fprintf('PCES ERROR %s\n', getReport(ME,'extended','hyperlinks','off')); end
fh = fopen(mj,'w'); fwrite(fh, src0); fclose(fh); fprintf('PCES restored %d\n', strcmp(fileread(mj), src0));
