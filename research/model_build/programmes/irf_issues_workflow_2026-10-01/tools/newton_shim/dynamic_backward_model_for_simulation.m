function [r, J] = dynamic_backward_model_for_simulation(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp)
% IR0.3 tool 4 -- the NEWTON-UNMASKING SHIM, DIAGNOSIS ONLY (FINDINGS F6; memory feedback_dynare_aggregate_brackets_and_masked_newton).
% Dynare 7.0 arm64's backward_model.simul_nonlinear_model (line 148) calls this routine, which the release lacks, from its
% failure-reporting branch; the missing routine raises "Undefined function" and MASKS the real Newton failure message. This shim
% forwards one-to-one to backward_model.dynamic_model (identical argument list), so the failure report prints its residual table.
% ⚠ NEVER on a production path: add this folder only inside a diagnosis run (addpath(<this folder>)); it changes nothing on success.
if nargout > 1
    [r, J] = backward_model.dynamic_model(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp);
else
    r = backward_model.dynamic_model(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp);
end
end
