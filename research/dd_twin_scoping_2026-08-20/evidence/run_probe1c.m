% run_probe1c.m — Probe 1c: AUSPAC-scale native-stack monolith.
% 671 params / 339 endo / 339 exo, SIX trend_component_models + SIX pac_models,
% runtime mint (pac.initialize + pac.update.expectation) for all six blocks.
% Judge by report tokens, never exit codes (§1.-66 teardown-segfault trap).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
try
    fprintf('=== PROBE1C: dynare compile + 6-block mint at scale ===\n');
    tic;
    dynare('scale', 'nopreprocessoroutput', 'notime');
    t = toc;
    fprintf('PROBE1C compile+mint wall time: %.1f s\n', t);
    % Verify all six mints produced finite h-vectors + GN corrections.
    blocks = {'c','ih','ibm','ibnm','nnm','pq'};
    ok = true;
    for i = 1:numel(blocks)
        pref = sprintf('h_pac_%s_', blocks{i});
        idx = find(startsWith(M_.param_names, pref));
        gn  = find(strcmp(M_.param_names, sprintf('pac_%s_pac_growth_neutrality_correction', blocks{i})));
        hv  = M_.params(idx);
        if isempty(idx) || any(~isfinite(hv))
            fprintf('PROBE1C block %s: h-vector MISSING/NONFINITE (n=%d)\n', blocks{i}, numel(idx)); ok = false;
        elseif isempty(gn) || ~isfinite(M_.params(gn))
            fprintf('PROBE1C block %s: GN correction MISSING/NONFINITE\n', blocks{i}); ok = false;
        else
            fprintf('PROBE1C block %s: h-vector n=%d, max|h|=%.6g, GN=%.6g\n', blocks{i}, numel(idx), max(abs(hv)), M_.params(gn));
        end
    end
    if ok
        fprintf('PROBE1C: ALL SIX MINTS PASS\n');
    else
        fprintf('PROBE1C: MINT CHECK FAILED\n');
    end
catch ME
    fprintf('PROBE1C: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
