function [r, J] = dynamic_backward_model_for_simulation(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp)
% dynamic_backward_model_for_simulation -- the FAIL-LOUD Newton diagnostic for Dynare 7.0 arm64 (R182, register §1.-726; IR4.5).
% The release's +backward_model/simul_nonlinear_model.m (line 148) calls this routine, which the release LACKS, only from its Newton-
% failure branch, inside `catch Error`. Without it every backward Newton failure surfaces as "Undefined function
% dynamic_backward_model_for_simulation" and the real cause is lost (F6). A plain forwarding shim is WORSE: the branch then completes
% and the simulation RETURNS a path that is NaN from the failed quarter, with no error (IR2.F3; a NaN-blind max() wall then passes).
% This routine keeps the THROW and makes it informative: the solver's own message (the caller's `Error`) and the eight equations with the
% largest |residual| at Newton's starting guess (y = the previous quarter, which is what the branch evaluates; names from the caller's
% `eqtags`). Each evalin is guarded, so a renamed variable in a future release degrades the message, never the throw.
% Put on the path by auspac/parity/auspac_simul_bw.m (R180). Inert on success: Dynare calls it only after Newton has failed.
r = backward_model.dynamic_model(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp);
J = [];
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
