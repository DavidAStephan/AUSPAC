function sp_impc_gaps(out)
% sp_impc_gaps -- ROW SP.IMPC Tier 0 (PREREG_SP_IMPC.md; R341): each level-target host's EC gap TARGET - log(actual) on the launch history.
% Token 'SP_IMPC GAPS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_IMPC GAPS | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
[initB, ~, ~, lastB] = auspac_baseline(40);
H = {'business inv NM', 'AU_IB_NM_TARGET', 'AU_IB_NM', 'au_ecm_pac_binv', 'au_binv_tar_const';
     'consumption', 'AU_HH_TARGET', 'AU_HH_COR', 'au_ecm_pac_consumption', 'au_consumption_tar_const';
     'govt consumption', 'AU_G_O', 'AU_G', 'au_ecm_pac_g', 'au_fisc_tar_const';
     'dwellings', 'AU_IH_TARGET', 'AU_IH', 'au_ecm_pac_ih', 'au_dwl_tar_const';
     'market hours', 'AU_L_TARGET', 'AU_L_MKT', 'au_ecm_pac_l', 'au_hrs_tar_const';
     'imports', 'AU_M_O', 'AU_M', 'au_ecm_pac_m', 'au_imp_tar_const';
     'mining inv', 'AU_IB_M_O', 'AU_IB_M', 'au_ecm_pac_mining', 'au_mining_tar_const';
     'VA price NM', 'AU_PQ_TARGET', 'AU_PQ_NM', 'au_ecm_pac_pq', ''};
p('launch history ends %s\n%-16s %8s | %9s %9s %9s %9s %9s | %s\n', char(lastB), 'host', 'EC', 'full', 'last20', 'last8', 'launch', 'EC*launch', 'constant');
for k = 1:size(H, 1)
    try
        tg = initB{H{k, 2}}.data; ac = log(initB{H{k, 3}}.data); g = 100*(tg - ac); ok = find(isfinite(g));
        gl = g(ok); n = numel(gl); ec = Pv(H{k, 4}); cst = NaN; if ~isempty(H{k, 5}), cst = Pv(H{k, 5}); end
        p('%-16s %8.4f | %+9.3f %+9.3f %+9.3f %+9.3f %+9.3f | %s %+.4f (N %d, %s..%s)\n', H{k, 1}, ec, mean(gl), mean(gl(max(1, n-19):n)), mean(gl(max(1, n-7):n)), gl(end), ec*gl(end), ...
          H{k, 5}, cst, n, char(initB.dates(ok(1))), char(initB.dates(ok(end))));
    catch err
        p('%-16s FAILED: %s\n', H{k, 1}, strtok(err.message, newline));
    end
end
p('(gap = 100*(TARGET - log actual), per cent; "launch" = the last finite history quarter; EC*launch = the first quarter''s pull, %% of the level)\n');
p('SP_IMPC GAPS: DONE\n');
end
