% ss_resid_names.m -- list the equations (by NAME) carrying a nonzero static residual at the
% steady_state_model point under the LIVE BGP drift (REGIME=1), so the SS-consistency fix is precise.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=1'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

n = M_.endo_nbr; exo0 = zeros(M_.exo_nbr,1);
[ys, ~, check1] = feval([M_.fname '.steadystate'], zeros(n,1), exo0, M_.params);
r = full(feval([M_.fname '.static_resid'], ys, exo0, M_.params));
if isfield(oo_,'dr') && isfield(oo_.dr,'ys') && ~isempty(oo_.dr.ys)
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'ss_resid_names', 'assert', false);   % C5: shared helper (non-fatal diagnostic); cross-check vs the steadystate() call above
end

% equation names from tags
eqname = repmat({''},numel(r),1);
if isfield(M_,'equations_tags')
    et = M_.equations_tags;
    for k=1:size(et,1), if strcmp(et{k,2},'name'), eqname{et{k,1}}=et{k,3}; end, end
end

fprintf('\n=========== STATIC RESIDUALS > 1e-6 at LIVE BGP-drift SS (REGIME=1) ===========\n');
fprintf('g_y=%.4f g_pop=%.4f  check1=%d  max|resid|=%.4e  (#>1e-6: %d)\n', ...
        M_.params(strcmp(M_.param_names,'g_y')), M_.params(strcmp(M_.param_names,'g_pop')), ...
        check1, max(abs(r)), sum(abs(r)>1e-6));
bad = find(abs(r)>1e-6);
[~,o] = sort(abs(r(bad)),'descend');
bad = bad(o);
for k=1:numel(bad)
    j = bad(k); nm = eqname{j}; if isempty(nm), nm=sprintf('eq#%d',j); end
    fprintf('   %-28s  resid=% .5f\n', nm, r(j));
end
fprintf('==============================================================================\n');
