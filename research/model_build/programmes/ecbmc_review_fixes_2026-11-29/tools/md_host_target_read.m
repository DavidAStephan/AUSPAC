% md_host_target_read -- READ (review 2026-11-30, expectation constants): target minus host on the R0 NO-SHOCK path, per PAC host, with the
% minted expectation constants (record) and with each constant scaled to model growth (const * g_model / g_minted; a what-if on a STALE launch calibration).
% CWD = auspac/model, called by name. Writes evidence/MD_host_target_read.txt. R0 only, T = 400.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fid = fopen(fullfile(root, '..', 'research', 'model_build', 'programmes', 'ecbmc_review_fixes_2026-11-29', 'evidence', 'MD_host_target_read.txt'), 'w');
pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
H = {'AU_HH_COR', 'AU_HH_TARGET', 'h_pac_consumption_component1_constant', 0.681; 'AU_IH', 'AU_IH_TARGET', 'h_pac_ih_component1_constant', 0.738; ...
     'AU_IB_NM', 'AU_IB_NM_TARGET', 'h_pac_binv_component1_constant', 0.745; 'AU_L_MKT', 'AU_L_TARGET', 'h_pac_l_component1_constant', 0.355; 'AU_IB_M', 'AU_IB_M_O', '', NaN};
g = [1 4 8 20 40 80 120 200 300 400]; gy = M_.params(strcmp(M_.param_names, 'au_g_y'));
pr('MD host-target read | R0 no-shock path, 100*(target - log host), percent | stamp %s | au_g_y %.6f\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), gy);
p0 = M_.params; lab = {'the record constants', 'consumption, dwelling and business-investment constants scaled to model growth (launch calibration STALE)'};
for pass = 1:2
    M_.params = p0;
    if pass == 2
        for k = 1:3, i = find(strcmp(M_.param_names, H{k, 3})); assert(numel(i) == 1); M_.params(i) = p0(i)*gy/H{k, 4}; pr('  %s %.6f -> %.6f\n', H{k, 3}, p0(i), M_.params(i)); end
    end
    [init, innov0, ~, last] = auspac_baseline(T); rs = (last+1):(last+T); s0 = auspac_simul_bw(init, T, innov0);
    pr('---- pass %d: %s\n', pass, lab{pass});
    pr('%-22s', 'quarter'); pr(' %8d', g); pr('\n');
    for k = 1:size(H, 1), x = 100*(s0{H{k, 2}}(rs).data - log(s0{H{k, 1}}(rs).data)); pr('%-22s', [H{k, 2} ' - host']); pr(' %+8.3f', x(g)); pr('\n'); end
    for v = {'AU_Y_GAP', 'AU_U_GAP'}, x = s0{v{1}}(rs).data; if strcmp(v{1}, 'AU_Y_GAP'), x = 100*x; end, pr('%-22s', v{1}); pr(' %+8.3f', x(g)); pr('\n'); end
end
pr('MD READ: DONE\n'); fclose(fid);
