function [s1, X, info] = condition_path(init, H, innov0, exon, last, s0, legs, opts)
% ⚠ IR2.F2 PROTOTYPE (research scratch, shadows dd_twin/scenario/condition_path.m only when this folder is first on the path).
% Change: each inverted leg's impact derivative d = dvar/dres is MEASURED once (one probe solve per leg, at its first window quarter);
% the step is e/d where the unit step would not converge (|d - 1| >= 0.5: the diff(log) hosts, d = the variable's level), and the unit
% step otherwise (bit-identical to the production loop on every additive leg). A non-finite simulation now stops the loop (D1).
% condition_path -- THE R0 (backward) conditional-projection loop of the dd-form model (row DH2b, register §1.-671; R132). Its forward
% counterpart is condition_path_fwd.m (§1.-697); the LEG CONVENTION both obey is stated once, in condition_legs.m.
%
% A path imposed on an endogenous variable is achieved by inverting THAT variable's own additive residual, quarter by quarter, on the
% backward (R0) model. An exogenous level driver (e.g. AU_WDR_L) is set directly. Several legs are solved JOINTLY per quarter
% (Gauss-Seidel over the legs until every leg hits to 1e-12), so paths on interacting variables are exact together.
%
% ⚖ `opts.beliefs` -- DEFAULT 'partnered' (R132, 2026-09-28). The live residual's belief partner (dd_twin/belief_partner.m: res_AU_I_GAP ->
%   res_bs_i_gap, res_AU_S_GAP -> res_bs_s_gap) receives the SAME innovation inside the loop, which is how the certified IRF arms fire
%   (parity/shock_defs.m). Measured (DH2a, evidence/dh2/belief_conventions.txt): a partnered one-quarter +100 bp path equals the eps_i arm
%   exactly (C-EQ 0.0); 'naive' gives a GDP trough of -0.34 % instead of -0.54 % and almost no exchange-rate response, because the UIP
%   leg reads the belief state. 'naive' stays available as a sensitivity. Drivers with no partner (res_AU_G, res_AU_PCOM, AU_WDR_L, ...)
%   leave the insulated belief VAR alone under either convention -- a disclosed limit, not a choice (AU_G_GAP is a frozen state).
%
% INPUTS  init, H, innov0, exon, last  -- exactly twin_baseline(H)'s outputs;  s0 -- simul_backward_model(init, H, innov0)
%         legs(k).var     endogenous variable to condition (or the exogenous driver's own name)
%         legs(k).instr   the residual that carries it (or the exogenous driver itself)
%         legs(k).mode    'delta' (path is a deviation from s0) | 'level' (path is the level to hit)
%         legs(k).path    column of values, one per quarter of the window
%         legs(k).window  [q1 q2], quarters after launch (1 = the first projected quarter)
% OUTPUT  s1 the conditioned simulation; X the innovation matrix; info per leg: hit, iterations, S2 (hit < 1e-10), S3 (only the named
%         residual(s) moved, only inside the window), partner used.
if nargin < 8, opts = struct(); end
beliefs = 'partnered';
if isfield(opts, 'beliefs'), beliefs = opts.beliefs; end
assert(any(strcmp(beliefs, {'partnered', 'naive'})), 'condition_path: opts.beliefs must be ''partnered'' or ''naive''');
tol = 1e-12; maxit = 60;
rs = (last+1):(last+H); X = innov0.data; X0 = X; sim = @(X) simul_backward_model(init, H, dseries(X, last+1, exon));
L = numel(legs); tgt = cell(1, L);
G = condition_legs(legs, beliefs, exon);   % THE leg convention (instrument, exogenous driver, belief partner), shared with the forward loop
jl = [G.jl]; jp = {G.jp}; isexo = [G.isexo];
for k = 1:L
    w = G(k).w; v = G(k).v;
    if isexo(k)
        base = X(w, jl(k)); if strcmp(G(k).mode, 'delta'), X(w, jl(k)) = base + v; else, X(w, jl(k)) = v; end
    else
        t = s0.(G(k).var)(rs).data; if strcmp(G(k).mode, 'delta'), t(w) = t(w) + v; else, t(w) = v; end; tgt{k} = t;
    end
end
qs = unique(cell2mat(arrayfun(@(g) g.window(1):g.window(2), legs(~isexo), 'UniformOutput', false)));
its = 0; dk = ones(1, L); hp = 1e-4;
if any(~isexo)
    sb = sim(X); its = its + 1; assert(all(isfinite(sb.data(end-H+1:end, :)), 'all'), 'condition_path: the base simulation is not finite');
    for k = find(~isexo)
        q = legs(k).window(1); Xp = X; Xp(q, jl(k)) = Xp(q, jl(k)) + hp; if ~isempty(jp{k}), Xp(q, jp{k}) = Xp(q, jp{k}) + hp; end
        sp = sim(Xp); its = its + 1;
        d = (sp.(legs(k).var)(rs(q)).data - sb.(legs(k).var)(rs(q)).data) / hp;
        assert(isfinite(d) && abs(d) > 1e-8, 'condition_path: leg %d (%s via %s) has no impact derivative (%g)', k, legs(k).var, legs(k).instr, d);
        if abs(d - 1) >= 0.5, dk(k) = d; end
    end
end
for q = qs
    for it = 1:maxit
        s = sim(X); its = its + 1; worst = 0;
        for k = find(~isexo)
            if q < legs(k).window(1) || q > legs(k).window(2), continue, end
            e = tgt{k}(q) - s.(legs(k).var)(rs(q)).data; assert(isfinite(e), 'condition_path: leg %d is not finite in quarter %d', k, q);
            worst = max(worst, abs(e)); e = e / dk(k);
            X(q, jl(k)) = X(q, jl(k)) + e; if ~isempty(jp{k}), X(q, jp{k}) = X(q, jp{k}) + e; end
        end
        if worst < tol, break, end
    end
end
s1 = sim(X); dX = X - X0; allowed = [jl, jp{:}]; moved = find(any(dX ~= 0, 1));
info = struct('beliefs', beliefs, 'solves', its, 'step_divisor', dk, 'moved', {exon(moved)}, 'leg', struct('hit', {}, 'S2', {}, 'S3', {}, 'partner', {}));
inwin = false(size(X, 1), 1); for k = 1:L, inwin(legs(k).window(1):legs(k).window(2)) = true; end
S3 = isempty(setdiff(moved, allowed)) && all(all(dX(~inwin, :) == 0));
for k = 1:L
    w = legs(k).window(1):legs(k).window(2);
    if isexo(k), h = 0; else, h = max(abs(s1.(legs(k).var)(rs(w)).data - tgt{k}(w))); end
    pn = ''; if ~isempty(jp{k}), pn = exon{jp{k}}; end
    info.leg(k) = struct('hit', h, 'S2', h < 1e-10, 'S3', S3, 'partner', pn);
end
end
