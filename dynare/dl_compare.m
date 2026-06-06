% dl_compare.m — diff two scaled-IRF dumps (irf_base.mat vs irf_new.mat).
% Reports, per variable, the max abs difference over the full horizon, so a
% "reporting-only" edit can be proven: every CORE var diff ~ 1e-15, only the
% intended reported var(s) move.
fa = getenv('CMP_A'); if isempty(fa), fa = 'irf_base.mat'; end
fb = getenv('CMP_B'); if isempty(fb), fb = 'irf_new.mat'; end
A = load(fa);
B = load(fb);
fprintf('comparing %s (A) vs %s (B)\n', fa, fb);
fn = fieldnames(A);
rows = {};
for i = 1:numel(fn)
    f = fn{i};
    if ~isfield(B, f), continue; end
    d = max(abs(A.(f)(:) - B.(f)(:)));
    rows(end+1,:) = {strrep(f,'_eps_i',''), d}; %#ok<AGROW>
end
d = cell2mat(rows(:,2));
[~,ord] = sort(d,'descend');
fprintf('\n=== IRF diff (base vs new), sorted by max|Δ| over horizon ===\n');
nmoved = 0;
for k = 1:numel(ord)
    v = rows{ord(k),1}; dv = rows{ord(k),2};
    if dv > 1e-12
        fprintf('  MOVED  %-14s max|Δ| = %.3e\n', v, dv);
        nmoved = nmoved + 1;
    end
end
fprintf('  ... %d of %d eps_i IRFs moved (>1e-12); the rest are bit-identical (<1e-12).\n', nmoved, numel(ord));
fprintf('=== end compare ===\n');
