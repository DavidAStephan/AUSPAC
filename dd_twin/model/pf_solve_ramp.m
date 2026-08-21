function [oo, d] = pf_solve_ramp(Tn, a, opt)
% pf_solve_ramp — a PF solve reached by a HORIZON RAMP: cold at a short horizon, then
% chained upward with pf_grow_continue. Register §1.-88 (the §1.-87 trend-flip
% execution session).
%
% ⚠ WHY THIS EXISTS, measured on the flip session's diagnostic: under the trend-ON
% default baseline a flat launch-level guess at T = 200 puts the stacked Newton
% OUTSIDE ITS BASIN — it DIVERGES (relative residual Inf at maxit 500), it is not
% merely slow, because the trended solution is ~2.7x the launch level by Q200 and
% sim1's pure Newton has no line search. The same cold guess at T = 50 converges in
% 7 iterations, and each grow-continued rung after it converges in 7-8 — measured
% clean to T = 400 at floor residuals. Under the old trend-OFF default the flat
% guess was near the (stationary) answer, which is why every §1.-80..86 cold solve
% worked; the flip changed the geometry, not the machinery.
%
% opt is applied at EVERY rung (tolmode/auxinit/termPE/shock travel with the path so
% each rung solves the same economics at a shorter truncation); opt.guess is ignored
% (the ramp supplies its own); opt.maxit, if set, applies to the FINAL rung only —
% that is what lets a negative control stop the finished solve early without killing
% the ramp that feeds it.

if nargin < 3, opt = struct(); end
rungs = unique([50:50:Tn, Tn]);
maxit_final = [];
if isfield(opt, 'maxit'), maxit_final = opt.maxit; opt = rmfield(opt, 'maxit'); end
if isfield(opt, 'guess'), opt = rmfield(opt, 'guess'); end

prev = []; prevT = 0;
oo = []; d = struct('ok', false);
for r = 1:numel(rungs)
    Th = rungs(r);
    o  = opt;
    if ~isempty(prev), o.guess = pf_grow_continue(prev, a.mlP, prevT, Th, a.mldP); end
    if Th == Tn && ~isempty(maxit_final), o.maxit = maxit_final; end
    [oo, d] = pf_solve_twin(Th, a, o);
    if ~d.ok
        d.rampfail = Th;   % which rung died — reported, never swallowed
        return
    end
    prev = oo.endo_simul; prevT = Th;
end
end
