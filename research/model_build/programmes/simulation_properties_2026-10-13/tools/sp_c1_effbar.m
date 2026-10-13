function sp_c1_effbar(clone_root, out)
% sp_c1_effbar -- SP.C SPCC1 kill diagnosis (R0, the v2+C2 clone): eps_eff_bar (permanent labour efficiency), the hours host term by term.
% Exact accounting (cumulated contributions to 100*dlog AU_L_MKT) plus the split: output gap, hours per worker, market heads, u gap,
% the hours target and its O and HAT parts. Token 'SP_C1 EFFBAR: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(clone_root, 'model')); addpath(clone_root); addpath(fullfile(clone_root, 'parity')); addpath(fullfile(clone_root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pv = @(n) M_.params(strcmp(M_.param_names, n)); T = 200;
ctab = fileread(fullfile(clone_root, 'probes', 'class_table_report.txt'));
sz = str2double(regexp(ctab, '^ARM eps_eff_bar\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)', 'tokens', 'once', 'lineanchors'));
ex = strtrim(strsplit(char(regexp(ctab, '^ARM eps_eff_bar\s+kind=\S+\s+exo=\{([^}]*)\}', 'tokens', 'once', 'lineanchors')), ','));
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0);
X = innov0.data; ie = find(strcmp(exon, 'AU_EFF_L'), 1); assert(~isempty(ie), 'AU_EFF_L is not exogenous'); X(:, ie) = X(:, ie) + 0.01; sz = 0.01; ex = {'AU_EFF_L level, permanent (the class table''s own arm)'};   % class_table_probe P0.4
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); r = (last+1):(last+T); rl = last:(last+T-1);
d = @(n, rr) s1.(n)(rr).data - s0.(n)(rr).data; dlg = @(n, rr) log(s1.(n)(rr).data) - log(s0.(n)(rr).data);
C.EC = 100*pv('au_ecm_pac_l')*(d('AU_L_TARGET', rl) - dlg('AU_L_MKT', rl));
C.L1 = 100*pv('au_l_pac_L1')*(dlg('AU_L_MKT', rl) - dlg('AU_L_MKT', rl-1));
C.L2 = 100*pv('au_l_pac_L2')*d('AU_DLN_L2', r); C.L3 = 100*pv('au_l_pac_L3')*d('AU_DLN_L2', rl);
C.pe_l_o = 100*d('pe_l_o', r); C.GN = 100*pv('pac_l_component1_pac_growth_neutrality_correction')*(d('AU_L_O', rl) - d('AU_L_O', rl-1));
C.pe_l_hat = 100*pv('au_l_hat_w')*d('pe_l_hat', r); C.ygap_sr = 100*pv('au_l_ygap_sr')*d('AU_YHAT_NM_DEM', r);
C.growth = 100*pv('au_l_dy')*(dlg('AU_Q_NM', r) - dlg('AU_Q_NM', rl));
f = fieldnames(C); tot = zeros(T,1); for k = 1:numel(f), tot = tot + C.(f{k}); end
Q = [1 2 4 6 8 12 16 20 40 100]; ql = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_C1 EFFBAR (R0, eps_eff_bar impulse %+.4g on {%s}) | %s\n%-14s%s\n', sz, strjoin(ex, '+'), char(datetime('now','Format','yyyy-MM-dd HH:mm')), 'cumulated', sprintf('%9s', ql{:}));
for k = 1:numel(f), c = cumsum(C.(f{k})); p('%-14s%s\n', f{k}, sprintf('%+9.4f', c(Q))); end
lev = 100*dlg('AU_L_MKT', r); rs_ = lev - cumsum(tot);
rows = {'L_MKT level', lev; 'residual', rs_; 'GVA mkt', 100*dlg('AU_Q_NM', r); 'GDP', 100*dlg('AU_YER', r); 'Y_GAP x100', 100*d('AU_Y_GAP', r); ...
        'H_GAP x100', 100*d('AU_H_GAP', r); 'heads mkt', 100*dlg('AU_N_MKT', r); 'u gap pp', d('AU_U_GAP', r); 'L_TARGET', 100*d('AU_L_TARGET', r); ...
        'L_O', 100*d('AU_L_O', r); 'L_HAT', 100*d('AU_L_HAT', r); 'trend mkt hrs', 100*d('AU_LSTAR_MKT_L', r)};
for k = 1:size(rows,1), p('%-14s%s\n', rows{k,1}, sprintf('%+9.4f', rows{k,2}(Q))); end
p('SP_C1 EFFBAR: DONE\n'); fclose(fid); type(out);
end
