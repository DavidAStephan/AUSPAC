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
% ⛔⛔ [superseded 2026-09-12, ledger row 7.5(ii)] THE PARAGRAPH THAT STOOD HERE SAID "AND IT IS
% PER RUN, NOT PER MODEL" — that a shocked solve gets its own PE* — AND THAT IS NOT THE DOCTRINE
% THE EXHIBITS RUN ON. `pf_exhibit_setup.m:134` is headed "PESTAR, derived once at 2T and HELD
% FIXED EVERYWHERE" (§1.-85/§1.-86): it derives PE* ONCE on the plain no-shock path and hands the
% SAME `S.fullb.termPE` to every shocked and unshocked solve in all three exhibits. So this file's
% header described one convention while every number the programme publishes was produced under
% the other. ⚠ A STALE JUSTIFICATION LIVING IN A SOLVER DECAYS EXACTLY LIKE PROSE AND NOTHING
% SWEEPS IT (shock_legs.m:19 carries the same lesson) — which is why this is recorded rather than
% quietly deleted.
%
% ⚖ THE LIVE DOCTRINE, and its ground. PE* IS DERIVED ONCE ON THE NO-SHOCK PATH AND HELD FIXED
% ACROSS THE SHOCKED AND UNSHOCKED RUNS OF AN EXHIBIT, because an exhibit's numbers are
% DIFFERENCES (shocked minus no-shock, the R9-P doctrine) and a difference of two paths solved
% under DIFFERENT terminal conditions is not a clean impulse response — the terminal-condition
% change contaminates the difference. `pf_exhibit_setup` comment at :19-20 says so in its own
% words: "shk changes no PESTAR input".
% ⚠ THE SUPERSEDED PARAGRAPH'S CONCERN IS REAL AND IS NOT DISMISSED: a shocked path whose own tail
% drift differs from the baseline's does carry a terminal-condition error under the held-fixed
% rule. That error is what LEG C measures (horizon insensitivity, T400 vs T600); it is bounded and
% reported, not assumed away. The two conventions trade one bias for another and the programme
% chose the one that keeps the DIFFERENCE clean.
% ⛔ THIS FUNCTION'S BEHAVIOUR IS UNCHANGED BY THIS EDIT. It still derives a fixed point for
% whatever path it is handed; it is the CALLERS that hold the result fixed. Only the header moved.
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
    [oo, d] = pf_solve_auspac(Tn, a, o);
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
[oo, d] = pf_solve_auspac(Tn, a, o);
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
