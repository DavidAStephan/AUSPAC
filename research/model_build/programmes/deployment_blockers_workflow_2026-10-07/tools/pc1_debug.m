% pc1_debug -- ROW PC1 diagnosis of the failed C-CRED1 identity (c = 1 must reproduce the announced K = 4 run). PROBE-ONLY.
% Prints, for the announced run: which rows/columns of Xall moved (Uann's support), F.a.Xall vs F.a.Xbase, and for each problem k the
% instrument the c = 1 conditioning solves at quarter 1 against Uann(k), and the realised column's max difference from the announced path.
root = '/Users/davidstephan/Documents/AUSPAC/auspac';
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(fullfile(root,'parity')); addpath(fullfile(root,'model')); addpath(fullfile(root,'scenario')); addpath(fullfile(root,'probes'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS,NUSED>
[F, last] = fwd_setup('MCE', 200);
leg4 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25*ones(4,1), 'window', [1 4]);
[ooA, aA] = condition_path_fwd(F, leg4, struct('beliefs', 'partnered'));
U = aA.Xall - F.a.Xall; [rr, cc] = find(U ~= 0);
fprintf('Uann support: rows %s cols %s (%s)\n', mat2str(unique(rr)'), mat2str(unique(cc)'), strjoin(F.xnames(unique(cc)), ','));
fprintf('Uann values on those cols, rows 1..5:\n'); disp(U(1:5, unique(cc)));
fprintf('max|F.a.Xall - F.a.Xbase| = %.3e ; size Xall %s Xbase %s\n', max(abs(F.a.Xall(:) - F.a.Xbase(:))), mat2str(size(F.a.Xall)), mat2str(size(F.a.Xbase)));
fl = fieldnames(F.a); fprintf('F.a fields: %s\n', strjoin(fl', ', '));
[ooC, infC] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 1, 'Uann', U));
iI = find(strcmp(F.enames, 'AU_I_GAP')); iU = find(strcmp(F.enames, 'AU_U_GAP'));
for q = 1:8
    fprintf('Q%d: rate ann %+.6f c1 %+.6f | u ann %+.6f c1 %+.6f | max|col diff| %.3e\n', q, ooA.endo_simul(iI, F.mlP+q), ooC.endo_simul(iI, F.mlP+q), ...
        ooA.endo_simul(iU, F.mlP+q), ooC.endo_simul(iU, F.mlP+q), max(abs(ooA.endo_simul(:, F.mlP+q) - ooC.endo_simul(:, F.mlP+q))));
end
d2 = abs(ooA.endo_simul(:, F.mlP+2) - ooC.endo_simul(:, F.mlP+2)); [sv, si] = sort(d2, 'descend');
for j = 1:12, fprintf('Q2 diff %-28s %.3e (ann %+.5f)\n', F.enames{si(j)}, sv(j), ooA.endo_simul(si(j), F.mlP+2)); end
% exogenous read with a lag in the forward model
fprintf('max exo lag in M_: %d ; exo with lead/lag entries:\n', M_.maximum_exo_lag);
li = M_.lead_lag_incidence; % endogenous only; exogenous lags appear as aux variables
ax = M_.aux_vars; for j = 1:numel(ax), if isfield(ax(j), 'orig_index') && ax(j).type == 1 && ~isempty(ax(j).orig_index) && ax(j).orig_index > M_.endo_nbr, end, end
naux = numel(M_.aux_vars); typ = [M_.aux_vars.type]; fprintf('aux vars: %d ; types %s\n', naux, mat2str(unique(typ)));
for j = find(typ == 3), fprintf('  exo-lag aux: %s <- %s lag %d\n', M_.endo_names{M_.aux_vars(j).endo_index}, M_.exo_names{M_.aux_vars(j).orig_index}, M_.aux_vars(j).orig_lead_lag); end
iY = find(strcmp(F.enames, 'AU_YER'));
for q = [1 4 8 12 20 40 60 80 100 120 140 160 180 199]
    fprintf('PROFILE Q%-3d rel|dGDP| %.3e  |du| %.3e\n', q, abs(ooC.endo_simul(iY, F.mlP+q)/ooA.endo_simul(iY, F.mlP+q) - 1), abs(ooC.endo_simul(iU, F.mlP+q) - ooA.endo_simul(iU, F.mlP+q)));
end
% the control: the announced run itself re-solved on a horizon shifted by K-1 = 3 quarters (T+3), compared on the same calendar quarters
[F3] = fwd_setup('MCE', 203); [ooA3] = condition_path_fwd(F3, leg4, struct('beliefs', 'partnered'));
for q = [1 8 40 100 160]
    fprintf('CONTROL T=203 vs 200 Q%-3d rel|dGDP| %.3e |du| %.3e\n', q, abs(ooA3.endo_simul(iY, F.mlP+q)/ooA.endo_simul(iY, F.mlP+q) - 1), abs(ooA3.endo_simul(iU, F.mlP+q) - ooA.endo_simul(iU, F.mlP+q)));
end
