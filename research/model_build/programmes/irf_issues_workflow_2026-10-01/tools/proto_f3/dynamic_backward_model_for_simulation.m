function [r, J] = dynamic_backward_model_for_simulation(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp)
% ⚠ IR2.F3 PROTOTYPE (research scratch) -- a FAIL-LOUD Newton diagnostic for Dynare 7.0 arm64. The release's
% backward_model.simul_nonlinear_model calls this routine (which it lacks) ONLY from its Newton-failure branch, inside `catch Error`.
% The plain shim (tools/newton_shim) forwards to backward_model.dynamic_model, which lets the branch print its tables and then RETURN a
% truncated path (NaN from the failed period, no error) -- a semantics change that a NaN-blind caller reads as success (IR2.F1 D1).
% This version keeps production's semantics (the call THROWS) and makes the throw informative: the solver's own message (read from the
% caller's `Error`) and the eight equations with the largest |residual| at the Newton starting guess (Dynare evaluates r at y = y(-1) = the last good quarter) (names from the caller's `eqtags`).
r = backward_model.dynamic_model(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp);
msg = '<solver message not visible>'; names = {};
try, msg = evalin('caller', 'Error.message'); catch, end
try, names = evalin('caller', 'eqtags'); catch, end
[~, o] = sort(abs(r), 'descend', 'MissingPlacement', 'first'); o = o(1:min(8, numel(o))); parts = cell(1, numel(o));
for i = 1:numel(o)
    nm = int2str(o(i)); if numel(names) >= o(i) && ~isempty(names{o(i)}), nm = names{o(i)}; end
    parts{i} = sprintf('%s %.3g', nm, r(o(i)));
end
error('auspac:newton', 'AUSPAC NEWTON FAILURE: %s | largest residuals at the Newton starting guess (y = the previous quarter): %s', msg, strjoin(parts, ', '));
end
