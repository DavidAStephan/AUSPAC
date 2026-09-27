function [s1, X, info] = condition_path(init, H, innov0, exon, last, s0, legs, opts)
% condition_path -- THE ONE COPY of the dd-form model's conditional-projection loop (row DH2b, register §1.-671; R132).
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
L = numel(legs); jl = zeros(1, L); jp = cell(1, L); isexo = false(1, L); tgt = cell(1, L);
for k = 1:L
    g = legs(k); jl(k) = find(strcmp(exon, g.instr)); assert(~isempty(jl(k)), 'condition_path: %s is not exogenous', g.instr);
    w = g.window(1):g.window(2); v = g.path(:); assert(numel(v) == numel(w), 'condition_path: leg %d path length ~= window', k);
    isexo(k) = strcmp(g.var, g.instr);
    if isexo(k)
        base = X(w, jl(k)); if strcmp(g.mode, 'delta'), X(w, jl(k)) = base + v; else, X(w, jl(k)) = v; end
    else
        t = s0.(g.var)(rs).data; if strcmp(g.mode, 'delta'), t(w) = t(w) + v; else, t(w) = v; end; tgt{k} = t;
        p = belief_partner(g.instr); if strcmp(beliefs, 'partnered') && ~isempty(p), jp{k} = find(strcmp(exon, p{1})); end
    end
end
qs = unique(cell2mat(arrayfun(@(g) g.window(1):g.window(2), legs(~isexo), 'UniformOutput', false)));
its = 0;
for q = qs
    for it = 1:maxit
        s = sim(X); its = its + 1; worst = 0;
        for k = find(~isexo)
            if q < legs(k).window(1) || q > legs(k).window(2), continue, end
            e = tgt{k}(q) - s.(legs(k).var)(rs(q)).data; worst = max(worst, abs(e));
            X(q, jl(k)) = X(q, jl(k)) + e; if ~isempty(jp{k}), X(q, jp{k}) = X(q, jp{k}) + e; end
        end
        if worst < tol, break, end
    end
end
s1 = sim(X); dX = X - X0; allowed = [jl, jp{:}]; moved = find(any(dX ~= 0, 1));
info = struct('beliefs', beliefs, 'solves', its, 'moved', {exon(moved)}, 'leg', struct('hit', {}, 'S2', {}, 'S3', {}, 'partner', {}));
inwin = false(size(X, 1), 1); for k = 1:L, inwin(legs(k).window(1):legs(k).window(2)) = true; end
S3 = isempty(setdiff(moved, allowed)) && all(all(dX(~inwin, :) == 0));
for k = 1:L
    w = legs(k).window(1):legs(k).window(2);
    if isexo(k), h = 0; else, h = max(abs(s1.(legs(k).var)(rs(w)).data - tgt{k}(w))); end
    pn = ''; if ~isempty(jp{k}), pn = exon{jp{k}}; end
    info.leg(k) = struct('hit', h, 'S2', h < 1e-10, 'S3', S3, 'partner', pn);
end
end
