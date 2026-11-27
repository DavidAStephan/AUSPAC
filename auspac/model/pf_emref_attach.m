function a = pf_emref_attach(a, Tn, opt, Y)
% pf_emref_attach -- ROW EM (programme SW, register §1.-1206): the forward regimes' reference for the exchange-rate integral and the
% NFA-wealth term, on the FORWARD model's own no-shock path.
% The row's two gap-form references (X_AU_SPREF: the policy-rate spread over the world rate; X_AU_NFREF: NFA's shortfall from its anchor)
% are filled by auspac_baseline from the R0 all-terms-off pass, which IS the R0 no-shock path. It is NOT the MCE or HY no-shock path, and
% AU_SEI_L is an INTEGRAL: a reference that misses the forward path by a constant drifts without bound. MEASURED (light battery EML1,
% 2026-11-24): the MCE drive-off reference reached AU_U_GAP -6.12 pp at Q400 (record ABL1 +0.0006) and pf_termpe refused the terminal
% condition (AU_PQ_NM drift spread 0.406, AU_IB_M gap drift 1.226 of the wall).
% THE CONSTRUCTION, EXACT BY ALGEBRA: Y is the forward model's no-shock path with the two EM gates OFF (au_em_on = au_nfw_on = 0), solved
% with the caller's own solver and options. Writing Y's own spread and NFA shortfall into the map's X_AU_SPREF / X_AU_NFREF columns makes
% AU_SPR = AU_NFD_L = 0 along Y, so AU_SEI_L stays at its launch value 0 and Y is an exact no-shock solution of the EM-ON model too.
% A shocked solve then integrates the shock's own spread only ("net of its own no-shock path", the row's definition).
% Written into a.Xall AND a.Xbase, so every arm's copy and a surprise step's calendar shift (condition_path_surprise) carry it.
% Y given (pf_exhibit_setup: its EM-off step-5 path at 2T) => no solve here. A build without row EM => a is returned unchanged.
% ⚠ Exact at the horizon Y was solved at; a solve at a shorter horizon reads the first Tn quarters of Y and differs from Y near its own
% terminal -- the same terminal-indexed contamination pf_uref_auspac's reference carries (§1.-480), shared by no-shock and shocked solves.
global M_
jx = [find(strcmp(M_.exo_names, 'X_AU_SPREF'), 1), find(strcmp(M_.exo_names, 'X_AU_NFREF'), 1)];
if numel(jx) < 2, return; end
% the wage-slack reference first: pf_uref_auspac keys its cache on a.Xbase, which this call changes (its own path has EM off, so its
% value does not depend on the two columns)
if any(strcmp(M_.exo_names, 'X_AU_UREF')) && (~isfield(a, 'uref') || isempty(a.uref)), a.uref = pf_uref_auspac(a); end
if nargin < 4 || isempty(Y)
    ige = find(ismember(M_.param_names, {'au_em_on', 'au_nfw_on', 'au_ru_on', 'au_frs_on'}));   % ROW UF: the FR-BDF sum's gate too
    assert(numel(ige) >= 2, 'pf_emref_attach: au_em_on / au_nfw_on not both in the compiled model');   % ROW EU: au_ru_on too, when the row is built
    ge0 = M_.params(ige); M_.params(ige) = 0; restorer = onCleanup(@() emref_restore(ige, ge0));
    [oo, d] = pf_solve_ramp(Tn, a, opt);
    assert(~isfield(d, 'rampfail') && d.relres < 1e-10, 'pf_emref_attach: the EM-off no-shock solve failed its wall (relres %.3e)', d.relres);
    Y = oo.endo_simul;
    clear restorer
end
ix = @(nm) find(strcmp(M_.endo_names, nm), 1);
iI = ix('AU_I_GAP'); iUS = ix('AU_I_US'); iBU = ix('AU_IBAR_US'); iNB = ix('AU_NFA_BAR'); iNG = ix('AU_NFA_GDP');
assert(numel([iI iUS iBU iNB iNG]) == 5, 'pf_emref_attach: a spread or NFA variable is not in the compiled model');
assert(size(Y, 2) >= a.mlP + Tn, 'pf_emref_attach: the path has %d columns, %d needed', size(Y, 2), a.mlP + Tn);
q = a.mlP + (1:Tn);
spr = (Y(iI, q) - (Y(iUS, q) - Y(iBU, q))).';
ieus = find(strcmp(M_.param_names, 'au_em_s'), 1);   % ROW EU (R475, register §1.-1208): the spread the row reads, the rule's rate AU_I_SYS at weight au_em_s
if ~isempty(ieus), eus = M_.params(ieus); spr = (eus*Y(ix('AU_I_SYS'), q) + (1 - eus)*Y(iI, q) - (Y(iUS, q) - Y(iBU, q))).'; end
nfd = (Y(iNB, q - 1) - Y(iNG, q - 1)).';   % AU_NFD_L reads NFA at t-1: column mlP is the launch state
cS = find(a.x2p == jx(1)); cN = find(a.x2p == jx(2));
assert(numel(cS) == 1 && numel(cN) == 1, 'pf_emref_attach: X_AU_SPREF / X_AU_NFREF are not mapped columns of the map');
for fld = {'Xall', 'Xbase'}
    if ~isfield(a, fld{1}) || isempty(a.(fld{1})), continue; end
    X = a.(fld{1}); n = size(X, 1); m = min(n, Tn);
    X(1:m, cS) = spr(1:m); X(1:m, cN) = nfd(1:m);
    if n > Tn, X(Tn+1:n, cS) = spr(Tn); X(Tn+1:n, cN) = nfd(Tn); end
    a.(fld{1}) = X;
end
jru = find(strcmp(M_.exo_names, 'X_AU_RUREF'), 1);   % ROW EU: the UIP increment's reference from the same path (Y has au_ru_on off)
if ~isempty(jru)
    cR = find(a.x2p == jru); assert(numel(cR) == 1, 'pf_emref_attach ROW EU: X_AU_RUREF is not a mapped column of the map'); rux = Y(ix('AU_RUX'), q).';
    for fld = {'Xall', 'Xbase'}
        if ~isfield(a, fld{1}) || isempty(a.(fld{1})), continue; end
        X = a.(fld{1}); n = size(X, 1); m = min(n, Tn); X(1:m, cR) = rux(1:m); if n > Tn, X(Tn+1:n, cR) = rux(Tn); end; a.(fld{1}) = X;
    end
    fprintf('pf_emref_attach ROW EU: X_AU_RUREF from the same path (Q1 %+.6f Q%d %+.6f)\n', rux(1), Tn, rux(Tn));
end
jfb = find(strcmp(M_.exo_names, 'X_AU_FRBREF'), 1);   % ROW UF (register §1.-1210): the sum's reference from the same path (Y has au_frs_on off)
if ~isempty(jfb)
    % The forward files net the reference inside the sum's FLOW (build_joint_mce ROW UF; netting the sum failed W1 and W3e at UF4), so this is
    % the path's own flow x(t) = (i - i*)(t) - (pi - pi*)(t+1), with pi the inflation gap to the target: the sum is then exactly zero along Y
    assert(any(strcmp(M_.param_names, 'au_frs_on')), 'pf_emref_attach ROW UF: X_AU_FRBREF without its gate au_frs_on');
    assert(size(Y, 2) >= a.mlP + Tn + 1, 'pf_emref_attach ROW UF: the path has no column after Q%d for the flow''s inflation lead', Tn);
    cB = find(a.x2p == jfb); assert(numel(cB) == 1, 'pf_emref_attach ROW UF: X_AU_FRBREF is not a mapped column of the map');
    frb = (Y(iI, q) - (Y(iUS, q) - Y(iBU, q)) - (Y(ix('AU_PI_GAP_TAR'), q + 1) - Y(ix('AU_PI_US_GAP'), q + 1))).';
    for fld = {'Xall', 'Xbase'}
        if ~isfield(a, fld{1}) || isempty(a.(fld{1})), continue; end
        X = a.(fld{1}); n = size(X, 1); m = min(n, Tn); X(1:m, cB) = frb(1:m); if n > Tn, X(Tn+1:n, cB) = frb(Tn); end; a.(fld{1}) = X;
    end
    fprintf('pf_emref_attach ROW UF: X_AU_FRBREF from the same path (Q1 %+.6f Q%d %+.6f)\n', frb(1), Tn, frb(Tn));
end
fprintf('pf_emref_attach ROW EM: X_AU_SPREF / X_AU_NFREF from the forward EM-off no-shock path over %d quarters (spread Q1 %+.4f Q%d %+.4f; NFA shortfall Q1 %+.4f Q%d %+.4f)\n', ...
        Tn, spr(1), Tn, spr(Tn), nfd(1), Tn, nfd(Tn));
end

function emref_restore(ige, ge0)
global M_
M_.params(ige) = ge0;
end
