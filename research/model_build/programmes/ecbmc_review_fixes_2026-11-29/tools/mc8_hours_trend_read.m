% mc8_hours_trend_read -- READ (register 1.-1226): does the market hours trend AU_L_O move on a government spending shock in R0, and through which leg?
% CWD = auspac/model, called by name. Writes evidence/MC8_hours_trend_read.txt. R0 only, T = 40.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 40; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, exon, last] = auspac_baseline(T); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0);
X = innov0.data; j = find(strcmp(exon, 'res_AU_G'), 1); assert(~isempty(j)); X(1, j) = X(1, j) + 0.043691935;   % the class table's eps_g impulse
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
d = @(v) s1{v}(rs).data - s0{v}(rs).data; dl = @(v) log(s1{v}(rs).data) - log(s0{v}(rs).data);
gn = M_.params(strcmp(M_.param_names, 'pac_l_component1_pac_growth_neutrality_correction'));
fid = fopen(fullfile(root, '..', 'research', 'model_build', 'programmes', 'ecbmc_review_fixes_2026-11-29', 'evidence', 'MC8_hours_trend_read.txt'), 'w');
pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
pr('MC8 hours trend read | R0, eps_g (res_AU_G +0.043691935), deviations from the no-shock path, x100 (percent) | stamp %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
pr('R0 growth-neutrality loading on diff(AU_L_O(-1)): %+.6f (the MCE loading of row MC7 was about -0.37)\n', gn);
V = {'AU_L_O', d('AU_L_O'); 'AU_LSTAR_MKT_L', d('AU_LSTAR_MKT_L'); 'AU_NSTAR_MKT_L', d('AU_NSTAR_MKT_L'); 'AU_NSTAR_L', d('AU_NSTAR_L'); 'AU_HRS_TR_L', d('AU_HRS_TR_L'); 'AU_HMKT_REL_L', d('AU_HMKT_REL_L'); ...
     'log AU_N_NMK', dl('AU_N_NMK'); 'log AU_N_M', dl('AU_N_M'); 'log AU_N_AG', dl('AU_N_AG'); 'log AU_L_MKT', dl('AU_L_MKT'); 'AU_U_GAP (pp)', d('AU_U_GAP')/100};
g = [1 2 3 4 6 8 12 16 20 30 40];
pr('%-18s', 'quarter'); pr(' %8d', g); pr('\n');
for k = 1:size(V, 1), pr('%-18s', V{k, 1}); pr(' %+8.4f', 100*V{k, 2}(g)); pr('\n'); end
pr('MC8 READ: DONE\n'); fclose(fid);
