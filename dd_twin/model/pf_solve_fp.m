function [oo, d, fp] = pf_solve_fp(Tn, a, opt, binfo, tol, maxit)
% pf_solve_fp — a PF solve whose TERMINAL CONDITION is a fixed point of the model's own
% drift, iterated. Register §1.-81.
%
% ⚠⚠ WHY A FIXED POINT AND NOT ONE PASS. The terminal condition for host h is
% PE*_h = ec_h*g_h/(1-(1-ec_h)*beta), and g_h is MEASURED from that host's target drift on
% the solved path — but the solved path was produced under whatever terminal condition the
% previous pass used. One pass therefore measures the drift on a path distorted by the very
% assumption it is replacing. Measured at §1.-81: starting from §1.-80's PE = 0 the map's
% successive moves run 1.01, 0.314, 0.165, 0.0888, 0.0491, 0.0274, 0.0154, 0.00866 — a
% CONTRACTION OF MODULUS ~0.56, so the fixed point exists and one pass is nowhere near it
% (PE* for the wage host moves from 1.13e-2 after one pass toward 1.7e-2 and beyond). A
% modulus >= 1 would have refuted the whole construction; 0.56 costs iterations and nothing
% else, and the sequence is returned so that a non-converging case is visible rather than
% silently accepted.
%
% ⚠ AND IT IS PER RUN, NOT PER MODEL. A shocked solve's terminal condition must reflect
% ITS OWN residual drift. Imposing the no-shock baseline's PE* on the shocked run imposes
% the truncation error rather than measuring it, and LEG C would then be reading an
% artefact of the harness — the §1.-76 "a wall can fail for a reason that has nothing to do
% with what it tests" failure mode. Both runs get a terminal condition consistent with
% their own tail, which is what makes the horizon comparison fair.
%
% Each iteration warm-starts from the previous one, so after the first the Newton solve is
% two or three steps.

if nargin < 5 || isempty(tol),   tol = 1e-4; end
if nargin < 6 || isempty(maxit), maxit = 40; end

termPE = zeros(numel(a.ipe), 1);
fp = [];
oo = []; d = struct('ok', false);

for it = 1:maxit
    o = opt; o.termPE = termPE;
    if ~isempty(oo) && d.ok, o.guess = oo.endo_simul; end
    [oo, d] = pf_solve_twin(Tn, a, o);
    % §1.-116/-117 (applied here at P49, the class's 4th instance): a STALLED
    % Newton can be a FINISHED solve — d.ok is the STOPPING rule, d.relres the
    % CORRECTNESS test. Accept a stalled-but-correct inner solve instead of
    % discarding it; a solve that is neither ok nor correct still returns early.
    if ~d.ok && ~(isfield(d, 'relres') && d.relres < 1e-10), return; end
    [newPE, tblPE] = pf_termpe(binfo, oo.endo_simul, a.mlP, Tn);
    sc    = max(abs(oo.endo_simul(a.ipe, a.mlP+(1:Tn))), [], 2);
    fp(end+1) = max(abs(newPE - termPE) ./ max(sc, eps)); %#ok<AGROW>
    termPE = newPE;
    if fp(end) < tol, break; end
end

% the returned path must be the one solved AT the fixed point, not the one that produced it
o = opt; o.termPE = termPE; o.guess = oo.endo_simul;
[oo, d] = pf_solve_twin(Tn, a, o);
d.fp    = fp;
d.termPE = termPE;
% ⭐ S0.2 (2026-09-01, register §1.-245). The per-host CLASSIFICATION TABLE — including each
% host's normalised distance to pf_termpe's 0.45 wall — is returned so a CALLER can print the
% MARGIN beside the VERDICT. Trap 62: pf_termpe's REAL/NOMINAL call is BINARY, it narrates a
% mechanism when it flips, and on 2026-09-01 it narrated one its own numbers refuted. The
% margin existed all along in stdout; what was missing was a route into the report a reader
% actually reads. ⚠ REPORTING ONLY — nothing here is read by any solve.
d.termpe_tbl = tblPE;
end
