function maxres = assert_ss_resid(M_, oo_, varargin)
%ASSERT_SS_RESID  Evaluate au_pac's (or any Dynare model's) static residuals at the SS Dynare's
% own solver actually used (oo_.dr.ys) and error/warn loudly if any residual exceeds tolerance.
%
% WHY THIS EXISTS (AUDIT_FINDINGS.md Finding 5, C5 fix, 2026-07-11): Dynare's own steady-state
% verification is globally DISABLED for au_pac.mod via `options_.steadystate.nocheck=1`
% (au_pac.mod, ~line 4196) -- the steady_state_model block returns SS-in-deviation-form objects
% Dynare's built-in symbolic checker cannot verify. This function is the replacement check.
% Prior to this fix, that replacement existed independently, duplicated with slightly different
% tolerances/messages, in only 5 of ~120 driver scripts (check_bk.m, check_bk_var.m,
% diag_ss_resid.m, ss_resid_names.m, repin_supp.m) -- the rest ran `dynare au_pac.mod` and
% trusted the (disabled) built-in check, i.e. trusted nothing. Factored out here so every driver
% gets the SAME check and it cannot drift or silently rot in one copy while being fixed in
% another.
%
% oo_.dr.ys (NOT oo_.steady_state, which stoch_simul never populates -- see the audit note
% originally in check_bk_var.m) is the steady state actually used by the solved decision rule.
%
% USAGE
%   maxres = assert_ss_resid(M_, oo_)                                  % tol=1e-6, fatal, label=M_.fname
%   maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'my-driver', 'assert', false)
%
% NAME/VALUE OPTIONS
%   'tol'     (default 1e-6)     -- max|static resid @ dr.ys| must be strictly below this.
%   'label'   (default M_.fname) -- prefix used in the printed/warning/error message.
%   'assert'  (default true)     -- if true, MATLAB `error()`s on failure (use in drivers that
%                                    should stop cleanly rather than silently propagate a broken
%                                    SS downstream, e.g. the forecast chain). If false, prints a
%                                    PASS/FAIL line and returns maxres for the CALLER to fold into
%                                    its own composite gate (use in check_bk.m-style scripts that
%                                    already aggregate multiple predicates into one gate_ok/assert).
%
% Requires a solved decision rule (oo_.dr.ys populated, i.e. `dynare <model>.mod ...` has already
% run in this session) and M_.fname's compiled +<model>/static_resid on the path.

p = inputParser;
p.addParameter('tol', 1e-6);
p.addParameter('label', '');
p.addParameter('assert', true);
p.parse(varargin{:});
tol      = p.Results.tol;
label    = p.Results.label;
do_assert = p.Results.assert;
if isempty(label), label = M_.fname; end

if ~(isfield(oo_,'dr') && isfield(oo_.dr,'ys') && ~isempty(oo_.dr.ys) && all(isfinite(oo_.dr.ys)))
    maxres = NaN;
    msg = sprintf('assert_ss_resid[%s]: oo_.dr.ys is empty/non-finite -- model not solved (dynare threw, or stoch_simul/resol never ran)', label);
    if do_assert, error('assert_ss_resid:nodr', '%s', msg); else, warning('assert_ss_resid:nodr', '%s', msg); end
    return
end

resid_fn = str2func([M_.fname '.static_resid']);
res = resid_fn(oo_.dr.ys, zeros(M_.exo_nbr,1), M_.params);
maxres = max(abs(res));

msg = sprintf('assert_ss_resid[%s]: max|static resid @ dr.ys| = %.3e  (tol %.1e)  [replaces the nocheck-disabled Dynare SS check]', ...
              label, maxres, tol);
if maxres < tol
    fprintf('%s  PASS\n', msg);
else
    if do_assert
        error('assert_ss_resid:tol', '%s  FAIL', msg);
    else
        warning('assert_ss_resid:tol', '%s  FAIL', msg);
    end
end
end
