% ref_m2_switch -- referee run M2 (programme RW, 2026-12-07): COUNTERFACTUAL SOLVES of the MCE regime with ONE forward element at a time left in its
% backward (belief-VAR) form, for the 100 bp shock (eps_i) and the 10 per cent appreciation (eps_s). Runs ONLY on a scratch clone whose
% build_joint_mce.m carries the AUSPAC_REF_BACKWARD verb (patch_builder_clone.py); asserted below. dev_panel.m's idiom: pf_exhibit_setup(MT) (its
% own terminal condition per variant, derived at 2*MT), no-shock solve, shocked solves, every number a difference from the variant's own no-shock path.
% ENV: REF_OUT, REF_REPORT (class_table_report.txt, the normalised impulses), REF_VARIANTS (';' list; NONE = the model of record's MCE build),
% REF_MT (horizon, default 100), REF_TAG (output file tag). Token 'REF M2: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ref_m2: CWD must be auspac/model');
assert(~contains(pwd, '/Documents/AUSPAC/'), 'ref_m2: runs on the scratch clone only');
assert(contains(fileread('build_joint_mce.m'), 'AUSPAC_REF_BACKWARD'), 'ref_m2: the clone''s builder is not patched');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<GVMIS,NUSED>
outd = getenv('REF_OUT'); impf = getenv('REF_REPORT'); tag = getenv('REF_TAG'); if isempty(tag), tag = 'M2'; end
MT = str2double(getenv('REF_MT')); if ~isfinite(MT), MT = 100; end
VAR = strsplit(getenv('REF_VARIANTS'), ';'); assert(~isempty(VAR{1}), 'ref_m2: REF_VARIANTS');
txt = fileread(impf); SH = struct('cert', {}, 'exo', {}, 'imp', {});
for c = {'eps_i', 'eps_s'}
    tk = regexp(txt, ['(?m)^ARM ' c{1} '\s+kind=res\s+exo=\{([^}]*)\} impulse=(\S+)'], 'tokens', 'once'); assert(~isempty(tk), 'ref_m2: ARM %s', c{1});
    SH(end+1) = struct('cert', c{1}, 'exo', {strtrim(strsplit(tk{1}, ','))}, 'imp', str2double(tk{2})); %#ok<SAGROW>
end
KEEP = {'AU_U', 'AU_YER', 'AU_L_MKT', 'AU_N_MKT', 'AU_N', 'AU_L_TARGET', 'AU_L_O', 'AU_L_HAT', 'AU_Y_GAP', 'AU_YHAT_NM_DEM', 'AU_RW_L', 'AU_H_GAP', 'AU_HH_COR', 'AU_IB_NM', 'AU_IH', 'AU_IB_M', 'AU_X', 'AU_M', ...
        'AU_S_GAP', 'AU_I_GAP', 'AU_I10Y_GAP', 'AU_PI_AU', 'AU_PI_C', 'AU_PQ_NM', 'AU_LFP_GAP', 'PE_MCE_AU_L_MKT', 'PE_MCE_AU_HH_COR', 'PE_MCE_AU_IB_NM', 'PE_MCE_AU_IH', 'PE_MCE_AU_IB_M', 'PE_MCE_AU_PQ_NM'};
f = fopen(fullfile(outd, [tag '_switch.txt']), 'a'); rep = @(varargin) fprintf(f, varargin{:});
rep('REF M2 run %s | MT = %d | variants %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), MT, strjoin(VAR, ' ; '));
rep('%-28s %-6s | %-22s | %-18s %-18s %-20s | %8s %8s | %s\n', 'left backward', 'shock', 'u peak pp @Q', 'gdp trough % @Q', 'u Q1 Q2 Q4 Q8', 'hours(L_MKT) % Q1 Q2 Q4 Q8', 'relres0', 'relres1', 'secs');
D0 = dates('1900Q1'); rsF = D0:(D0+(MT-1));
for v = 1:numel(VAR)
    vn = VAR{v}; lst = vn; if strcmp(vn, 'NONE'), lst = ''; end
    setenv('AUSPAC_REF_BACKWARD', lst); t0 = tic;
    try
        evalc('S0 = pf_exhibit_setup(MT);'); mlP = S0.mlP; nm = M_.endo_names;
        b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; evalc('[oo0, d0] = pf_solve_auspac(MT, S0.a, b0);');
        assert(d0.ok && d0.relres < 1e-10, 'no-shock path did not converge (relres %.2e)', d0.relres);
        Y0 = oo0.endo_simul(:, mlP+(1:MT)); P = @(Y, n) Y(find(strcmp(nm, n), 1), :);
        npe = sum(startsWith(nm, 'PE_MCE_'));
        for s = 1:numel(SH)
            a = S0.a; a.ishk = find(ismember(S0.xnames, SH(s).exo)); assert(numel(a.ishk) == numel(SH(s).exo) && all(S0.a.x2p(a.ishk) > 0), 'exo not mapped');
            a.shock = SH(s).imp; a.shape = [1; zeros(MT-1, 1)];
            b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; evalc('[oo1, d1] = pf_solve_auspac(MT, a, b1);');
            if ~(d1.ok && isfinite(d1.relres) && d1.relres < 1e-10), rep('%-28s %-6s | REFUSED relres %.1e\n', vn, SH(s).cert, d1.relres); continue, end
            Y1 = oo1.endo_simul(:, mlP+(1:MT));
            dU = P(Y1, 'AU_U') - P(Y0, 'AU_U'); dY = 100*(log(P(Y1, 'AU_YER')) - log(P(Y0, 'AU_YER'))); dL = 100*(log(P(Y1, 'AU_L_MKT')) - log(P(Y0, 'AU_L_MKT')));
            W = round(0.8*MT); [~, qu] = max(abs(dU(1:W))); [~, qy] = max(abs(dY(1:W)));
            rep('%-28s %-6s | %+8.4f @Q%-3d (PE %d) | %+8.4f @Q%-3d | %+.3f %+.3f %+.3f %+.3f | %+.3f %+.3f %+.3f %+.3f | %8.1e %8.1e | %.0f\n', vn, SH(s).cert, dU(qu), qu, npe, dY(qy), qy, dU([1 2 4 8]), dL([1 2 4 8]), d0.relres, d1.relres, toc(t0));
            R = struct(); R.names = KEEP; R.Y0 = nan(numel(KEEP), MT); R.Y1 = R.Y0;
            for j = 1:numel(KEEP), ii = find(strcmp(nm, KEEP{j}), 1); if ~isempty(ii), R.Y0(j, :) = Y0(ii, :); R.Y1(j, :) = Y1(ii, :); end, end
            R.dU = dU; R.dY = dY; R.variant = vn; R.shock = SH(s).cert; R.MT = MT; %#ok<STRNU>
            save(fullfile(outd, 'mat', sprintf('%s_%s_%s_T%d.mat', tag, strrep(vn, ',', '+'), SH(s).cert, MT)), 'R');
        end
    catch e
        rep('%-28s FAILED: %s\n', vn, strrep(e.message, newline, ' '));
    end
    fprintf('REF M2 variant %s done, %.0f s\n', vn, toc(t0));
end
setenv('AUSPAC_REF_BACKWARD', '');
rep('REF M2: DONE (%s)\n\n', strjoin(VAR, ' ; ')); fclose(f); fprintf('REF M2: DONE\n');
