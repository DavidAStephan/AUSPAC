function G = condition_legs(legs, beliefs, cols)
% condition_legs -- THE ONE STATEMENT of the scenario tool's LEG CONVENTION (register §1.-697, 2026-09-29), shared by both
% conditioning loops: condition_path.m (R0, backward, quarter-by-quarter Gauss-Seidel) and condition_path_fwd.m (MCE/HY, forward,
% a whole-path Newton on the anticipated residual path). The two loops are different ALGORITHMS because a forward regime's agents
% see the whole path at once; what they must never differ on is WHAT a leg means. That lives here and only here:
%   * the instrument is a column of `cols` (the joint model's exogenous names, in the order of the innovation matrix);
%   * var == instrument makes the leg an EXOGENOUS DRIVER, set directly (no inversion, no belief partner);
%   * otherwise the instrument is a residual inverted to hit the variable's path, and under beliefs 'partnered' its belief
%     partner (dd_twin/belief_partner.m) receives the SAME innovation; under 'naive' it receives none;
%   * the path has one value per quarter of the window [q1 q2], quarters after launch;
%   * mode 'delta' = a deviation from the loop's own no-shock reference, 'level' = the level to hit.
% It carries NO default for `beliefs`: the caller passes the convention it resolved (condition_path.m owns the default, R132).
assert(any(strcmp(beliefs, {'partnered', 'naive'})), 'condition_legs: beliefs must be ''partnered'' or ''naive''');
L = numel(legs);
G = struct('var', {}, 'instr', {}, 'mode', {}, 'w', {}, 'v', {}, 'jl', {}, 'jp', {}, 'isexo', {});
for k = 1:L
    g = legs(k);
    assert(any(strcmp(g.mode, {'delta', 'level'})), 'condition_legs: leg %d mode must be ''delta'' or ''level''', k);
    jl = find(strcmp(cols, g.instr)); assert(~isempty(jl), 'condition_path: %s is not exogenous', g.instr);
    w = g.window(1):g.window(2); v = g.path(:); assert(numel(v) == numel(w), 'condition_path: leg %d path length ~= window', k);
    isexo = strcmp(g.var, g.instr); jp = [];
    if ~isexo
        p = belief_partner(g.instr); if strcmp(beliefs, 'partnered') && ~isempty(p), jp = find(strcmp(cols, p{1})); end
    end
    G(k) = struct('var', g.var, 'instr', g.instr, 'mode', g.mode, 'w', w, 'v', v, 'jl', jl, 'jp', jp, 'isexo', isexo);
end
end
