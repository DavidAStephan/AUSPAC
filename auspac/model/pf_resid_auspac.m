function d = pf_resid_auspac(oo, Tn, a)
% pf_resid_auspac — the stacked residual of a PF solve, measured BOTH ways. Register §1.-81.
%
% ⚠⚠ THE WHOLE POINT: AN ABSOLUTE RESIDUAL MEANS NOTHING WITHOUT THE SCALE OF THE
% EQUATION IT SITS IN. Dynare's convergence test (`sim1.m:151`) is the absolute ∞-norm,
% and on AUSPAC — cvm levels ~1e5, a nominal wage bill ~1.5e7, PAC auxiliaries ~1e-4,
% all in one Newton vector — that number is uninterpretable on its own. §1.-81 measured
% that the T=160 solve's "failure" was a residual of exactly ONE ULP of the offending
% equation's own scale. So this function returns:
%
%   d.absres  the ∞-norm Dynare actually tests            (what the wall sees)
%   d.relres  the worst residual RELATIVE to its own equation's scale, over ALL
%             equations and periods                        (what correctness means)
%
% and `d.relres` is the real assertion. A relative residual at ~1e-16 is double
% precision's floor and there is no accuracy left to recover; a relative residual of
% 1e-3 is a genuine model disagreement and no tolerance setting can excuse it.
%
% An equation's scale is taken as the largest absolute value, over t-1, t, t+1, of the
% endogenous variables that actually appear in it — read from the compiled model's own
% sparse Jacobian structure (`M_.dynamic_g1_sparse_rowval/colptr`), never guessed.

global M_ options_
ny = M_.endo_nbr;

y0 = oo.endo_simul(:, a.mlP);
if M_.maximum_lead > 0
    yT = oo.endo_simul(:, a.mlP+Tn+1);
else
    yT = NaN(ny, 1);
end
yy = oo.endo_simul(:, a.mlP+(1:Tn));

try
    res = perfect_foresight_problem(yy(:), y0, yT, oo.exo_simul, M_.params, ...
                                    oo.steady_state, Tn, M_, options_);
catch ME
    d = struct('absres', NaN, 'relres', NaN, 'eq', '<residual not computable>', ...
               'per', 0, 'nanflag', true, 'releq', '', 'relper', 0, 'msg', ME.message);
    return
end

R = reshape(res, ny, Tn);
d.nanflag = any(~isfinite(R(:)));
d.msg     = '';

Rw = R; Rw(~isfinite(Rw)) = Inf;
[d.absres, lin] = max(abs(Rw(:)));
[e, t] = ind2sub([ny Tn], lin);
d.eq  = a.eqname{e};
d.per = t;

% ---- the same residual field, divided by each equation's own scale ---------------
S = ones(ny, Tn);
Y = abs(oo.endo_simul);
for ee = 1:ny
    vs = a.eqvars{ee};
    if isempty(vs), continue; end
    v = Y(vs, :);
    m = max(v, [], 1);
    lo = m(1:end-2); mid = m(2:end-1); hi = m(3:end);
    S(ee, :) = max([lo; mid; hi], [], 1);
end
S(S == 0 | ~isfinite(S)) = 1;
RR = abs(Rw) ./ S;
[d.relres, lin2] = max(RR(:));
[e2, t2] = ind2sub([ny Tn], lin2);
d.releq  = a.eqname{e2};
d.relper = t2;
end
