function emp_mce_quick(out, root)
% emp_mce_quick -- quick MCE check for R374 (principal 2026-10-29: "just do a var/mce solve"): one perfect-foresight no-shock solve and one
% +100 bp policy-rate arm (res_AU_I_GAP += 0.25 at Q1) on the tree at `root`; prints the employment chain Q1..Q16 as shock minus no-shock.
% Token 'EMP MCE QUICK: DONE'.
if nargin < 2 || isempty(root), root = '/Users/davidstephan/Documents/AUSPAC'; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = fullfile(root, 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'model')); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('EMP MCE QUICK | %s | consumption_joint.mod %s | %s\n', root, strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
T = 200; S0 = pf_exhibit_setup(T);
mlP = S0.mlP; b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
p('MCE no-shock: converged %d relres %.3e\n', d0.ok, d0.relres);
aa = S0.a; aa.ishk = find(strcmp(S0.xnames, 'res_AU_I_GAP')); assert(numel(aa.ishk) == 1 && S0.a.x2p(aa.ishk) > 0, 'res_AU_I_GAP not mapped');
aa.shock = 0.25; aa.shape = [1; zeros(T - 1, 1)];
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
[oo1, d1] = pf_solve_auspac(T, aa, b1);
p('MCE +100 bp: converged %d relres %.3e\n\n', d1.ok, d1.relres);
en = cellstr(M_.endo_names); cols = mlP + (1:16);
g = @(oo, v) oo.endo_simul(find(strcmp(en, v), 1), cols)';
d = @(v) g(oo1, v) - g(oo0, v); dl = @(v) 100*(log(g(oo1, v)) - log(g(oo0, v)));
row = @(nm, x) p('%-26s %s\n', nm, sprintf(' %+7.3f', x));
p('%-26s %s\n', 'quarter', sprintf(' %7d', 1:16));
row('policy rate gap pp ann', 4*d('AU_I_GAP'));
row('output gap pp', 100*d('AU_Y_GAP'));
row('market hours AU_L_MKT %', dl('AU_L_MKT'));
row('hours/worker AU_H_GAP %', 100*d('AU_H_GAP'));
row('market heads AU_N_MKT %', dl('AU_N_MKT'));
row('total employment AU_N %', dl('AU_N'));
row('unemployment gap pp', d('AU_U_GAP'));
row('L_HAT x100', 100*d('AU_L_HAT'));
du = d('AU_U_GAP'); [pk, ip] = max(du);
p('\nunemployment @Q4 %+.4f = %.0f %% of its 16-quarter peak %+.4f @Q%d\nEMP MCE QUICK: DONE\n', du(4), 100*du(4)/pk, pk, ip);
end
