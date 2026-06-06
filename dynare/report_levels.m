function lvl = report_levels(ln_X, g_X, t0)
% report_levels -- reconstruct the reported BALANCED-GROWTH LEVEL from a Fix-C
% deviation-anchored accumulator path (ll->dd levels conversion, Phase-0 scaffold).
%
% In the conversion (see NEXT_PROJECT_levels_conversion_workplan.md sec.0/1.1) a live
% I(1) level law cumulates ONLY the stationary part of its growth companion:
%
%     ln_X(t) = ln_X(t-1) + (dln_X(t) - g_X)          % drift removed -> static residual
%                                                      %   exactly 0, eigenvalue modulus 1
%
% so the accumulator stored in the model is DRIFT-FREE (a free unit-root state). The
% reported balanced-growth level restores the deterministic drift OFFLINE:
%
%     ln_X_reported(t) = ln_X(t) + g_X * (t - t0)
%
% This keeps the steady state a genuine fixed point (never put g_X in the level law --
% that gives a -g_X static residual / singular Jacobian; proven FAIL in bg_test.mod).
%
% Inputs
%   ln_X : T-by-1 vector, or T-by-K matrix (one accumulator per column), of the Fix-C path.
%   g_X  : scalar, or 1-by-K row vector, balanced-growth drift -- SAME UNITS as ln_X
%          (the live model is PERCENT per quarter: g_y=0.75, g_prod=0.40, etc.).
%   t0   : optional base-period row index at which the restored drift is 0 (default 1).
%
% Output
%   lvl  : ln_X with the g_X*(t-t0) drift added back (same size as ln_X).
%
% Phase 0 has no dd accumulators yet; this is the canonical reconstruction utility the
% later phases call. It is a pure post-processing helper -- NOT part of the model -- so it
% has zero effect on the compiled model / Blanchard-Kahn solution.

    if nargin < 3 || isempty(t0), t0 = 1; end
    if ~isvector(g_X) && ~isscalar(g_X)
        error('report_levels:g_X', 'g_X must be a scalar or a 1-by-K row vector.');
    end

    [T, K] = size(ln_X);
    if T == 1 && K > 1          % accept a row vector as a single accumulator path
        ln_X = ln_X(:); [T, K] = size(ln_X);
    end

    tvec = (0:T-1).' - (t0 - 1);            % T-by-1 drift index, 0 at period t0
    drift = tvec * g_X(:).';                % T-by-K (scalar g_X broadcasts to all columns)
    if size(drift, 2) == 1 && K > 1
        drift = repmat(drift, 1, K);
    end
    if size(drift, 2) ~= K
        error('report_levels:shape', 'g_X length (%d) must be 1 or match columns of ln_X (%d).', numel(g_X), K);
    end

    lvl = ln_X + drift;
end
