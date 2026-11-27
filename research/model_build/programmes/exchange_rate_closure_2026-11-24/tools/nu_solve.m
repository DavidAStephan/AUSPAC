% nu_solve -- PROGRAMME SW, stage S8 (2026-11-26; ../stages/S8.md): the principal's experiment, a STRIPPED-DOWN FORWARD NOMINAL UIP, in the MCE
% regime. CWD = auspac/model of the DEV WORKSPACE, called by name, run by tools/nu_run.sh. A read: nothing under the live auspac/ is touched.
%   NU_MODE=nu       nu_run.sh hooks tools/nu_mce_patch.py into the workspace copy of pf_exhibit_setup (right after build_joint_mce), so the
%                    generated MCE model carries the forward UIP on the change of the nominal rate and no equilibrium real exchange rate.
%   NU_MODE=asbuilt  the MCE model of record (joint as live), for comparison at the same horizon and arms.
% ENV: NU_MODE, NU_T (horizon), NU_IMP (a class table report with ARM lines), NU_OUT, NU_Q (quarters printed),
%      NU_SHOCKS: a ';' list, sw_solve's form: <cert> (a kind=res or kind=level ARM of the class table) | perm:<exo>=<v> (every quarter) |
%      step:<exo>=<v> (Q1 only). Deviations from the variant's OWN no-shock path (R9-P). Token 'NU SOLVE: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nu_solve: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED,GVMIS>
mode = getenv('NU_MODE'); assert(any(strcmp(mode, {'nu', 'asbuilt', 'opt'})), 'nu_solve: NU_MODE must be nu, asbuilt or opt');   % opt: stage S9's option patches (S9_OPT)
T = str2double(getenv('NU_T')); assert(isfinite(T) && T >= 40, 'nu_solve: NU_T');
Q = str2double(strsplit(getenv('NU_Q'), ',')); Q = Q(Q <= T);
shocks = strsplit(getenv('NU_SHOCKS'), ';');
tok = regexp(fileread(getenv('NU_IMP')), '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
reg = getenv('NU_REGIME'); if isempty(reg), reg = 'MCE'; end; assert(any(strcmp(reg, {'MCE', 'HY'})), 'nu_solve: NU_REGIME must be MCE or HY');
t00 = tic;
if strcmp(reg, 'MCE')
    % MCE: pf_exhibit_setup (nu_run.sh's hooks patch the generated model in mode nu); its reference path is the gate-off 2T fixed-point path
    S = pf_exhibit_setup(T); a0 = S.a; mlP = S.mlP; Yref = S.oo2T0.endo_simul; nref = 2*T; xnamesB = S.xnames; lastL = S.last;
    solve = @(a, b) pf_solve_auspac(T, a, b); bbase = S.fullb; guess0 = S.ooT0.endo_simul;
else
    % HY: class_table_probe.m's own setup (:400-:430). The hybrid model is built here; in mode nu it is patched before the compile. The EM-off
    % reference path is solved here (gates off, restored) so its level spread can be read, then handed to pf_emref_attach.
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    enames = M_.endo_names; xnamesB = M_.exo_names;
    [initH, innov0H, exonH, lastL] = auspac_baseline(2*T);
    BinitH = zeros(numel(enames), M_.maximum_lag); for i = 1:numel(enames), BinitH(i, :) = initH{enames{i}}(lastL-M_.maximum_lag+1:lastL).data; end
    XallH = zeros(2*T, numel(xnamesB)); for j = 1:numel(xnamesB), XallH(:, j) = innov0H{xnamesB{j}}.data; end
    build_joint_mce(struct('mode', 'hybrid', 'fin', true));
    if ~strcmp(mode, 'asbuilt')
        [nust, nuout] = system([getenv('NU_PY') ' ' getenv('NU_MCE_PATCH') ' ' fullfile(pwd, 'consumption_joint_hyb.mod')]); fprintf('%s', nuout); assert(nust == 0, 'NU: the HY patch failed');
    end
    dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    a0 = pf_map_auspac(enames, xnamesB, initH, lastL, BinitH, XallH, find(strcmp(exonH, 'res_AU_I_GAP')), 0.25);
    if ~strcmp(mode, 'asbuilt') && ~strcmp(getenv('NU_ZERO_RES'), '0')
        jnu = find(a0.x2p == find(strcmp(M_.exo_names, 'res_AU_S_GAP'), 1)); assert(numel(jnu) == 1, 'NU: res_AU_S_GAP is not mapped');
        fprintf('NU: res_AU_S_GAP zeroed in the forward window (max |carried| %.3e)\n', max(abs(a0.Xall(:, jnu)))); a0.Xall(:, jnu) = 0; a0.Xbase(:, jnu) = 0;
    end
    bbase = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10); mlP = a0.mlP;
    ige = find(ismember(M_.param_names, {'au_em_on', 'au_nfw_on', 'au_ru_on'})); g0 = M_.params(ige); M_.params(ige) = 0;
    [ooY, dY] = pf_solve_ramp(T, a0, bbase); M_.params(ige) = g0;
    assert(~isfield(dY, 'rampfail') && dY.relres < 1e-10, 'nu_solve HY: the gate-off reference path failed (relres %.2e)', dY.relres);
    Yref = ooY.endo_simul; nref = T;
    a0 = pf_emref_attach(a0, T, [], Yref);
    solve = @(a, b) pf_solve_ramp(T, a, b); guess0 = Yref;
end
ix = @(nm) find(strcmp(M_.endo_names, nm), 1);
isNU = ~isempty(ix('AU_DE_L'));
assert(strcmp(mode, 'opt') || isNU == strcmp(mode, 'nu'), 'nu_solve: NU_MODE=%s but the compiled forward model carries the nominal UIP = %d', mode, isNU);
fprintf('nu_solve: setup done, %s, mode %s, T %d (%.0f s)\n', reg, mode, T, toc(t00));
isRN = ~isempty(ix('AU_PV_RN')); isR10 = ~isempty(ix('AU_PIE10'));   % stage S9's FR-BDF (C) and ECB-BASE (D) forward forms, gap form
if isNU || isRN || isR10
    % THE REFERENCE on the gate-off no-shock path, in the units the patched equation reads: S8/E the policy-rate LEVEL over the US rate; C the
    % ex-ante real spread (rate gap less the US gap, less next quarter's inflation-gap differential); D the real ten-year rate. pf_emref_attach
    % wrote the rule's GAP spread (row EM's definition), so the column is rewritten from the same path.
    qq = mlP + (1:nref);
    if isNU, spr = (Yref(ix('AU_I_AU'), qq) - Yref(ix('AU_I_US'), qq)).';
    elseif isRN, spr = (Yref(ix('AU_I_GAP'), qq) - (Yref(ix('AU_I_US'), qq) - Yref(ix('AU_IBAR_US'), qq)) - (Yref(ix('AU_PI_GAP_TAR'), qq + 1) - Yref(ix('AU_PI_US_GAP'), qq + 1))).';
    else, spr = (Yref(ix('AU_I10Y_GAP'), qq) - Yref(ix('AU_PIE10'), qq)).'; end
    cS = find(a0.x2p == find(strcmp(M_.exo_names, 'X_AU_SPREF'), 1)); assert(isscalar(cS), 'nu_solve: X_AU_SPREF is not a mapped column');
    for fld = {'Xall', 'Xbase'}
        X = a0.(fld{1}); n = size(X, 1); m = min(n, nref); X(1:m, cS) = spr(1:m); if n > nref, X(nref+1:n, cS) = spr(nref); end; a0.(fld{1}) = X;
    end
    fprintf('nu_solve: X_AU_SPREF = the reference of the gate-off path (Q1 %+.4f, QT %+.4f %%/q)\n', spr(1), spr(min(T, nref)));
end
D0 = dates('1900Q1'); rsF = D0:(D0+(T-1)); mk = @(oo) dseries(oo.endo_simul(:, mlP+(1:T))', D0, M_.endo_names); %#ok<NASGU>
b0 = bbase; b0.guess = guess0; t1 = tic; [oo0, d0] = solve(a0, b0);
assert(d0.ok && d0.relres < 1e-10, 'nu_solve: the no-shock path did not converge (relres %.2e)', d0.relres);
p0 = mk(oo0);
fid = fopen(getenv('NU_OUT'), 'w'); c0 = onCleanup(@() fclose(fid));
fprintf(fid, 'NU SOLVE | mode %s%s | %s | T %d | launch %s | stamp %s | no-shock relres %.2e termfp %g flat-fp %g (%.0f s)\n', mode, ternary(strcmp(mode, 'opt'), [' ' getenv('S9_OPT')], ''), reg, T, char(lastL), ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), d0.relres, fieldor(d0, 'termfp'), fieldor(d0, 'nflatfp'), toc(t1));
if isNU
    sp0 = p0.AU_SPR.data; de0 = p0.AU_DE_L.data;
    fprintf(fid, 'no-shock path: max |AU_SPR| Q1-Q%d %.2e, at QT %+.2e; max |AU_DE_L| %.2e (the reference is the own spread of the gate-off path)\n', ...
            T-10, max(abs(sp0(1:T-10))), sp0(T), max(abs(de0)));
end
fprintf(fid, 'Columns are deviations from the no-shock path. RER and nominal rate: %%, + = depreciation. Rates: pp a year. Levels: %%. NFA: %% of quarterly GDP.\n');
% the variables: label, function of a run's dseries, difference or log-difference
V = {'RER (S_GAP+S_BAR)',    @(s) s.AU_S_GAP.data + s.AU_S_BAR.data;
     'nominal rate AU_E_L',  @(s) s.AU_E_L.data;
     'policy rate i',        @(s) 4*s.AU_I_GAP.data;
     'spread i - i*',        @(s) 4*(s.AU_I_AU.data - s.AU_I_US.data);
     'real rate i-pi(+1)',   @(s) 4*(s.AU_I_GAP.data - [s.AU_PI_GAP_TAR.data(2:end); s.AU_PI_GAP_TAR.data(end)]);
     'inflation gap',        @(s) 4*s.AU_PI_GAP_TAR.data;
     'price level (CPI)',    @(s) 100*log(s.AU_PQ.data);
     'u gap',                @(s) s.AU_U_GAP.data;
     'GDP',                  @(s) 100*log(s.AU_YER.data);
     'consumption',          @(s) 100*log(s.AU_HH_COR.data);
     'business investment',  @(s) 100*log(s.AU_IB_NM.data);
     'exports',              @(s) 100*log(s.AU_X.data);
     'imports',              @(s) 100*log(s.AU_M.data);
     'NFA',                  @(s) s.AU_NFA_GDP.data};
W = (T-40):(T-10);   % the settled window, clear of the terminal quarters
for c = 1:numel(shocks)
    sp = strtrim(shocks{c}); a = a0;
    if startsWith(sp, 'perm:') || startsWith(sp, 'step:')
        nv = strsplit(sp(6:end), '='); a.ishk = find(strcmp(xnamesB, nv{1})); a.shock = str2double(nv{2});
        if startsWith(sp, 'perm:'), a.shape = ones(T, 1); else, a.shape = [1; zeros(T-1, 1)]; end
    else
        k = find(cellfun(@(t) strcmp(t{1}, sp) && any(strcmp(t{3}, {'res', 'level'})), tok), 1); assert(~isempty(k), 'nu_solve: no res/level ARM line for %s', sp);
        a.ishk = find(ismember(xnamesB, strtrim(strsplit(tok{k}{4}, ',')))); a.shock = str2double(tok{k}{5});
        if strcmp(tok{k}{3}, 'level'), a.shape = ones(T, 1); else, a.shape = [1; zeros(T-1, 1)]; end
    end
    a.ishk = a.ishk(:);
    assert(~isempty(a.ishk) && all(a0.x2p(a.ishk) > 0), 'nu_solve: %s does not map to the forward model', sp);
    b1 = bbase; b1.shock = true; b1.guess = oo0.endo_simul; t1 = tic;
    [oo1, d1] = solve(a, b1);
    ok = d1.ok && isfinite(d1.relres) && d1.relres < 1e-10 && ~isfield(d1, 'rampfail');
    fprintf(fid, '\n== %s | %s | relres %.2e termfp %g fpmv %.1e newton %g (%.0f s)\n', sp, ternary(ok, 'SOLVED', 'REFUSED'), d1.relres, ...
            fieldor(d1, 'termfp'), fieldor(d1, 'fpmv'), fieldor(d1, 'newton'), toc(t1));
    if ~ok, continue, end
    p1 = mk(oo1);
    qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
    fprintf(fid, '%-22s', 'variable'); fprintf(fid, ' %8s', qlab{:}); fprintf(fid, ' | %8s %8s\n', 'window', 'w-move');
    for v = 1:size(V, 1)
        d = V{v, 2}(p1) - V{v, 2}(p0);
        fprintf(fid, '%-22s', V{v, 1}); fprintf(fid, ' %+8.4f', d(Q)); fprintf(fid, ' | %+8.4f %+8.4f\n', mean(d(W)), d(W(end)) - d(W(1)));
    end
    du = p1.AU_U_GAP.data - p0.AU_U_GAP.data; cu = cumsum(du);
    fprintf(fid, '%-22s', 'SUM u gap'); fprintf(fid, ' %+8.4f', cu(Q)); fprintf(fid, '\n');
    if isNU
        ds = p1.AU_SPR.data - p0.AU_SPR.data; dde = p1.AU_DE_L.data - p0.AU_DE_L.data;
        fprintf(fid, 'UIP check: max |d(e)(t+1) - d(spread)(t)| over Q1-Q%d = %.2e %%; impact jump d(e)(Q1) %+.4f %%; sum of spread to QT %+.4f %%\n', ...
                T-1, max(abs(dde(2:T) - ds(1:T-1))), dde(1), sum(ds));
    end
end
fprintf(fid, 'NU SOLVE: DONE (%.0f s)\n', toc(t00)); disp('NU SOLVE: DONE');

function o = ternary(c, a, b)
if c, o = a; else, o = b; end
end

function v = fieldor(d, f)
% a solver diagnostic, NaN when this solver does not report it (pf_solve_ramp's d has no fixed-point fields)
if isfield(d, f) && isscalar(d.(f)), v = double(d.(f)); else, v = NaN; end
end
