function sp_k5_path(out)
% sp_k5_path -- ROW SP.K5 diagnostic: mining-investment PATH on the permanent commodity-price arm (R0), the record vs the AU estimate (EC 0.02, L1 0.30).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; T = 200; HS = load(fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_k', 'sp_k5_mining_H.mat'));
[~, ix] = ismember(HS.hn, M_.param_names); hof = @(ec, l1) HS.H(:, find(abs(HS.EC - ec) < 1e-9, 1), find(abs(HS.L1 - l1) < 1e-9, 1));
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
sz = str2double(regexp(ctab, '^ARM eps_tot_perm\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)', 'tokens', 'once', 'lineanchors'));
fid = fopen(out, 'w'); Q = [2 4 8 12 20 30 40 60 80 120 160 200];
fprintf(fid, 'SP.K5 mining investment AU_IB_M (%% dev) on eps_tot_perm (R0) at Q %s\n', mat2str(Q));
for v = {'record', NaN, NaN; 'AU estimate EC 0.02 L1 0.30', 0.02, 0.30}'
    M_.params = P0;
    if ~isnan(v{2}), M_.params(strcmp(M_.param_names, 'au_ecm_pac_mining')) = v{2}; M_.params(strcmp(M_.param_names, 'au_ib_m_pac_L1')) = v{3}; M_.params(ix) = hof(v{2}, v{3}); end
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T);
    X = innov0.data; ie = find(strcmp(exon, 'res_AU_PCOM_BAR'), 1); X(1, ie) = X(1, ie) + sz; s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
    dm = 100*(log(s1.AU_IB_M(r).data) - log(s0.AU_IB_M(r).data)); dy = 100*(log(s1.AU_YER(r).data) - log(s0.AU_YER(r).data));
    fprintf(fid, '%-30s IB_M %s\n%-30s GDP  %s\n', v{1}, sprintf('%7.2f', dm(Q)), '', sprintf('%7.2f', dy(Q)));
end
fprintf(fid, 'SP_K5 PATH: DONE\n'); fclose(fid); type(out);
end
