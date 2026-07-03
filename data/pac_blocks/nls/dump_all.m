blocks = {'consumption','employment','housing'};
for k=1:3
    R = load(sprintf('results_%s_nls.mat', blocks{k}));
    fprintf('\n@@@ %s (range %s..%s, chi_hand=%.4f, hand R2=%.4f N=%d)\n', R.block, R.range{1}, R.range{2}, R.chi_hand, R.hand_R2, R.hand_N);
    fprintf('HAND: '); hn = R.hand_names{1};
    for j=1:numel(R.hand_b), fprintf('%s=%.4f(%.4f) ', hn{j}, R.hand_b(j), R.hand_se(j)); end; fprintf('\n');
    fprintf('IOLS: '); for j=1:numel(R.iols.est), fprintf('%s=%.4f ', R.iols.parnames{j}, R.iols.est(j)); end
    fprintf(' ssr_internal=%.4f\n', R.iols.ssr);
    fn = fieldnames(R.nls);
    for a=1:numel(fn)
        S = R.nls.(fn{a});
        if isfield(S,'error'), fprintf('NLS-%s: FAILED %s\n', fn{a}, S.error); continue; end
        fprintf('NLS-%s: ', fn{a});
        for j=1:numel(S.est), fprintf('%s=%.4f(%.4f) ', S.parnames{j}, S.est(j), S.se(j)); end
        fprintf(' R2=%.4f ssr=%.4f\n', S.R2, S.ssr);
    end
end
