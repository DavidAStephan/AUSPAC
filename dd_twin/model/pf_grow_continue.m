function G = pf_grow_continue(Y, mlP, Tprev, Tn, mldP)
% pf_grow_continue — extend a converged T-horizon PF path to a longer horizon by its OWN
% measured growth, to seed the longer solve. Register §1.-81.
%
% ⚠⚠ WHY NOT JUST PAD WITH THE LAST COLUMN. Because `sim1.m` writes only
% `endogenousvariables(:, maximum_lag+(1:periods))` — THE TERMINAL COLUMN IS NEVER
% SOLVED. It is still whatever the caller put there, which for the twin is the LAUNCH
% level. §1.-80's horizon continuation padded the extra quarters with that column and so
% asked the solver to believe a level step of up to -97.6% in one quarter (measured:
% worst |log ratio| 3.7243, on AU_U) in a model written entirely in diff(log(.)).
%
% ⚠ AND IT WAS STILL NOT THE CAUSE. §1.-81 measured the T=160 solve failing at the same
% 1.863e-09 residual under this continuous guess, under §1.-80's pad, and under a flat
% guess — all three at the double-precision floor. §1.-80's conclusion that "the obstacle
% is not where Newton starts" is CORRECT and stands; only the code that tested it was
% defective. This function is here because a discontinuous guess is a defect whether or
% not it happens to be the binding one, not because fixing it fixed anything.
%
% The continuation: carry the last SOLVED column forward at the mean growth of the last
% 20 solved quarters — geometric where that tail is strictly positive, linear where it is
% not (gaps, growth rates and the PE states are legitimately signed). Continuous by
% construction. Growth is clamped to [0.95, 1.05] per quarter so a single ill-behaved
% series cannot make the guess explode over 80 further quarters; the clamp binds on a
% guess only, and the converged path still has to satisfy the same equations.

S  = Y(:, mlP+(1:Tprev));
ny = size(S, 1);
K  = min(20, Tprev);
G  = zeros(ny, mlP + Tn + mldP);
G(:, 1:mlP)         = Y(:, 1:mlP);
G(:, mlP+(1:Tprev)) = S;
nx = Tn + mldP - Tprev;
if nx <= 0, G = G(:, 1:mlP+Tn+mldP); return; end
for i = 1:ny
    tail = S(i, end-K+1:end);
    if all(tail > 1e-10)
        r = (tail(end)/tail(1))^(1/(K-1));
        if ~isfinite(r), r = 1; end
        r = min(max(r, 0.95), 1.05);
        G(i, mlP+Tprev+(1:nx)) = tail(end) * r.^(1:nx);
    else
        dd = (tail(end)-tail(1))/(K-1);
        if ~isfinite(dd), dd = 0; end
        G(i, mlP+Tprev+(1:nx)) = tail(end) + dd*(1:nx);
    end
end
end
