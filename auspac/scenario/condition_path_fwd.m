function [oo1, a1, info] = condition_path_fwd(F, legs, opts)
% condition_path_fwd -- the FORWARD-REGIME (MCE / HY) conditional-projection loop of the dd-form model (register §1.-697, 2026-09-29).
% Its backward counterpart is condition_path.m; the LEG CONVENTION both obey (instrument, exogenous driver, belief partner, window,
% delta/level) is stated once, in condition_legs.m.
%
% WHAT A CONDITIONED PATH MEANS IN A FORWARD REGIME. Everything in the perfect-foresight solve's exogenous matrix is known at t = 1
% (pf_solve_auspac.m:129-131), so a conditioned path is an ANNOUNCED, FULLY CREDIBLE path: agents see the whole residual path at the
% launch quarter and plan against it. That is the forward-guidance reading of a scenario (FR-BDF 2026 §6's "double shock" forces a
% rate path the same way; ECB-(RE)BASE Figs 5/7/9/11/13 announce at t = 1). A sequence of SURPRISES (each quarter's residual
% unknown until it happens) is a different experiment and is NOT built here.
%
% THE ALGORITHM. The R0 loop can go quarter by quarter because a backward model's quarter-q outcome does not depend on later
% residuals. In a forward regime it does, so the whole residual path is solved at once:
%   1. exogenous-driver legs are set directly on the innovation matrix a.Xall (window rows, instrument column);
%   2. the base path x_b is solved with those set and every residual path at zero;
%   3. the Jacobian J of the stacked conditioned deviations with respect to each (leg, quarter) residual is MEASURED by one
%      dated-impulse solve per column (the E3 forward-guidance idiom, pf_e2_e3.m:246), step = the leg's largest |path| value;
%   4. chord Newton: r = J \ (z - x_b), re-solved and corrected with the same J until every leg hits to opts.tol (<= 8 passes).
% The belief partner receives the same residual path as its live residual when opts.beliefs is 'partnered', as in the R0 loop.
%
% R9-P (register §1.-314): a forward regime publishes DIFFERENCES from its own no-shock path, never levels. So only mode 'delta' is
% accepted here: a 'level' target would need the forward no-shock level, which is not a publishable object.
%
% INPUTS  F.T (solve horizon), F.a (the regime's harness map, pf_map_auspac), F.oo0 (its no-shock solve), F.solve (@(a) -> [oo, d],
%         the regime's solver with its retry/fallback routes and the 1e-10 correctness wall), F.enames (forward endo names),
%         F.xnames (the backward exogenous names = the column order of a.Xall), F.mlP.
%         legs as condition_path.m (var, instr, mode, path, window); opts.beliefs REQUIRED ('partnered'|'naive'); opts.tol (1e-10).
% OUTPUT  oo1 the conditioned solve; a1 its map (a1.Xall the innovation matrix); info per leg: hit, S2 (hit < 1e-9), S3 (only the
%         named residuals, their partners and the driver columns moved, only inside their windows), partner; plus solves, passes,
%         the worst relres of every solve, and the Jacobian's condition number.
assert(isfield(opts, 'beliefs'), 'condition_path_fwd: opts.beliefs is required (the convention is resolved by the caller)');
tol = 1e-10; if isfield(opts, 'tol'), tol = opts.tol; end
G = condition_legs(legs, opts.beliefs, F.xnames);
assert(all(strcmp({G.mode}, 'delta')), ['condition_path_fwd: a forward regime accepts only mode ''delta'' -- its no-shock LEVEL is ' ...
       'not a publishable object (R9-P, register §1.-314)']);
a1 = F.a; X0 = a1.Xall; solves = 0; worstrel = 0;
for k = find([G.isexo]), a1.Xall(G(k).w, G(k).jl) = a1.Xall(G(k).w, G(k).jl) + G(k).v; end
en = find(~[G.isexo]);
iv = arrayfun(@(k) find(strcmp(F.enames, G(k).var), 1), en);
assert(numel(iv) == numel(en), 'condition_path_fwd: a conditioned variable is not an endogenous of the forward model');
idx = [];  for kk = 1:numel(en), idx = [idx; repmat(kk, numel(G(en(kk)).w), 1), G(en(kk)).w(:)]; end %#ok<AGROW>
z = cell2mat(arrayfun(@(k) G(k).v(:), en(:), 'UniformOutput', false));
dev = @(oo) cell2mat(arrayfun(@(kk) (oo.endo_simul(iv(kk), F.mlP + G(en(kk)).w) - F.oo0.endo_simul(iv(kk), F.mlP + G(en(kk)).w))', ...
                              (1:numel(en))', 'UniformOutput', false));
[oob, rr] = solve1(F, a1); solves = solves + 1; worstrel = max(worstrel, rr);
passes = 0; condJ = NaN;
if isempty(en)
    oo1 = oob;
else
    xb = dev(oob); n = size(idx, 1); J = zeros(n, n);
    for c = 1:n
        k = en(idx(c, 1)); h = max(abs(G(k).v)); if h == 0, h = 1e-2; end
        e = zeros(n, 1); e(c) = h;
        [ooc, rr] = solve1(F, applyr(a1, e, idx, en, G)); solves = solves + 1; worstrel = max(worstrel, rr);
        J(:, c) = (dev(ooc) - xb) / h;
    end
    condJ = cond(J); r = J \ (z - xb); abase = a1;
    for passes = 1:8
        a1 = applyr(abase, r, idx, en, G);
        [oo1, rr] = solve1(F, a1); solves = solves + 1; worstrel = max(worstrel, rr);
        err = z - dev(oo1);
        if max(abs(err)) < tol, break, end
        r = r + J \ err;
    end
end
% ---- per-leg report and the S3 test (moved columns and rows)
dX = a1.Xall - X0; moved = find(any(dX ~= 0, 1));
allowed = unique([G.jl, G.jp]); inwin = false(size(X0, 1), 1); for k = 1:numel(G), inwin(G(k).w) = true; end
S3 = isempty(setdiff(moved, allowed)) && all(all(dX(~inwin, :) == 0));
info = struct('beliefs', opts.beliefs, 'solves', solves, 'passes', passes, 'worst_relres', worstrel, 'condJ', condJ, ...
              'moved', {F.xnames(moved)}, 'leg', struct('hit', {}, 'S2', {}, 'S3', {}, 'partner', {}));
for k = 1:numel(G)
    if G(k).isexo, h = 0;
    else
        i = find(strcmp(F.enames, G(k).var), 1);
        h = max(abs((oo1.endo_simul(i, F.mlP + G(k).w) - F.oo0.endo_simul(i, F.mlP + G(k).w))' - G(k).v));
    end
    pn = ''; if ~isempty(G(k).jp), pn = F.xnames{G(k).jp}; end
    info.leg(k) = struct('hit', h, 'S2', h < 1e-9, 'S3', S3, 'partner', pn);
end
end

function [oo, relres] = solve1(F, a)
% one forward solve through the regime's own route; every solve must pass the 1e-10 correctness wall
[oo, d] = F.solve(a); relres = d.relres;
assert(relres < 1e-10, 'condition_path_fwd: a %s solve failed its correctness wall (relres %.3e)', F.regime, relres);
end

function a = applyr(a, r, idx, en, G)
% add the stacked residual path r to the innovation matrix: row = quarter, columns = the leg's instrument and its partner
for c = 1:size(idx, 1)
    k = en(idx(c, 1)); q = idx(c, 2); cols = [G(k).jl, G(k).jp];
    a.Xall(q, cols) = a.Xall(q, cols) + r(c);
end
end
