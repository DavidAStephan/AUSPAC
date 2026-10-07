% r86p_decomp -- ROW R86p: the no-shock property-income gap decomposed exactly (R0, T = 200, the closed baseline of record).
% AU_PROP_H_REAL_GAP = log(AU_PROP_HR) - trend - launch + res, AU_PROP_HR = AU_PROPN / exp(P_C_level), AU_PROPN = exp(PROPADJ + (SH_DIST-sh0)/sh0)*VA_DIST
% => gap = PROPADJ + share term + [log VA_DIST - log P_VA]  (real distributable VA) + [log P_VA - P_C level] (the relative price) - trend - launch + res.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'r86p: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', 'r86p_decomp.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'r86p_decomp | %s | R0 | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B);
rs = lastB:(lastB+T); x = @(v) s0{v}(rs).data;   % element 1 = the launch quarter H0
Q = [1 2 5 21 41 101 161 201]; qlab = {'H0','Q1','Q4','Q20','Q40','Q100','Q160','Q200'};
fprintf(fid, '%-44s%s\n', '(changes since the launch quarter, x100)', sprintf(' %8s', qlab{:}));
sh0 = P('au_sh_dist0'); trend = x('AU_NSTAR_L') + x('AU_EFF_L') + x('AU_LSUP_L') - x('AU_NSUP_L');
c1v = x('AU_PROPADJ'); c2v = (x('AU_SH_DIST') - sh0)/sh0;
pc = (x('AU_P_C_L') + x('AU_P_STAR_L') + x('AU_PADJ_C'))/100;
vareal = log(x('AU_VA_DIST')) - pc - trend;   % distributable VA in consumption prices, per effective worker
d = @(v) 100*(v - v(1));
row = @(lbl, v) fprintf(fid, '  %-42s%s\n', lbl, sprintf(' %+8.3f', v(Q)));
row('gap AU_PROP_H_REAL_GAP x100 (level)', 100*x('AU_PROP_H_REAL_GAP'));
row('change: PROPADJ', d(c1v)); row('change: profit-share term (SH_DIST-sh0)/sh0', d(c2v)); row('change: real distributable VA per eff. worker', d(vareal));
row('change: residual res_AU_PROP_H', d(x('res_AU_PROP_H'))); row('SUM of changes', d(c1v) + d(c2v) + d(vareal) + d(x('res_AU_PROP_H'))); row('change: the gap', d(x('AU_PROP_H_REAL_GAP')));
row('AU_SH_DIST level (share)', x('AU_SH_DIST'));
fprintf(fid, '\nR86P DECOMP: DONE\n'); fprintf('r86p -> %s\n', out);
