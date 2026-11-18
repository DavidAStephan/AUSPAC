% dev_panel -- TIER D, Phase 2 (2026-11-05; research/model_build/programmes/dev_loop_2026-11-05/DESIGN.md §3): the class shocks in R0 AND MCE on the
% joint model in this tree, in ONE session, written as a CSV of per-leg peaks for dev_panel_diff.py. NOT SCOREABLE and NOT the class table: it reuses
% the class table's own pieces (the record report's normalised impulses, the shock table's kinds and decays, shock_legs.m's leg map, pf_exhibit_setup /
% pf_solve_auspac) at a SHORTER MCE horizon with no 2T ramp, terminal re-derivation or fallbacks, so its numbers are comparable ONLY with another
% dev_panel run at the same settings (run_dev.sh caches the record's). CWD = auspac/model, CALLED BY NAME.
% ENV: DEV_OUT (csv path, required), DEV_IMPULSES (the record class_table_report.txt the impulses are read from, required), DEV_REGIMES (R0 | R0,MCE;
% default R0,MCE), DEV_RT (R0 horizon, default 200), DEV_MT (MCE horizon, default 100), DEV_CERTS (comma list of shocks; default every class shock).
% DEV_PATHS (optional: a file the per-leg PATHS are appended to at a quarter grid). Token 'DEV PANEL: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'dev_panel: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = getenv('DEV_OUT'); impf = getenv('DEV_IMPULSES'); assert(~isempty(out) && isfile(impf), 'dev_panel: DEV_OUT and an existing DEV_IMPULSES are required');
regs = getenv('DEV_REGIMES'); if isempty(regs), regs = 'R0,MCE'; end; REGS = strsplit(regs, ',');
RT = str2double(getenv('DEV_RT')); if ~isfinite(RT), RT = 200; end
MT = str2double(getenv('DEV_MT')); if ~isfinite(MT), MT = 100; end
certsel = getenv('DEV_CERTS'); t00 = tic;
% ---- the arms: the record report's ARM lines (normalised impulses), decays from the shock table
txt = fileread(impf); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
assert(~isempty(tok), 'dev_panel: no ARM lines in %s', impf);
SD = shock_defs('class'); A = struct('cert', {}, 'arm', {}, 'kind', {}, 'exo', {}, 'imp', {}, 'decay', {});
for k = 1:numel(tok)
    t = tok{k}; arm = t{2}; if startsWith(arm, 'kind='), arm = ''; end
    if ~isempty(certsel) && ~any(strcmp(strsplit(certsel, ','), t{1})), continue, end
    j = find(strcmp({SD.cert}, t{1}) & strcmp({SD.arm}, arm), 1); dc = NaN; if ~isempty(j), dc = SD(j).decay; end
    A(end+1) = struct('cert', t{1}, 'arm', arm, 'kind', t{3}, 'exo', {strtrim(strsplit(t{4}, ','))}, 'imp', str2double(t{5}), 'decay', dc); %#ok<SAGROW>
end
% the three class shocks the report sizes without an ARM line, sized exactly as class_table_probe.m:132-145/:158/:177/:186 does (pin file, PARSED)
pintxt = fileread(fullfile(root, 'ported', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once');
assert(~isempty(tpq) && ~isempty(ttp), 'dev_panel: the cost-push / term-premium sizes did not parse from the pin file');
X3 = {'eps_tp', str2double(ttp{1}); 'eps_pQ_nm', str2double(tpq{1})/100; 'eps_eff_bar', 0.01};
for k = 1:size(X3, 1)
    if any(strcmp({A.cert}, X3{k, 1})) || (~isempty(certsel) && ~any(strcmp(strsplit(certsel, ','), X3{k, 1}))), continue, end
    j = find(strcmp({SD.cert}, X3{k, 1}), 1); assert(~isempty(j), 'dev_panel: %s is not in shock_defs(''class'')', X3{k, 1});
    A(end+1) = struct('cert', SD(j).cert, 'arm', SD(j).arm, 'kind', SD(j).kind, 'exo', {SD(j).exo}, 'imp', X3{k, 2}, 'decay', SD(j).decay); %#ok<SAGROW>
end
f = fopen(out, 'w'); fprintf(f, 'regime,cert,arm,leg,val,q,status\n');
shape = @(a, T) local_shape(a, T);
% ---- R0
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if any(strcmp(REGS, 'R0'))
    evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); rs = (last+1):(last+RT); s0 = auspac_simul_bw(init, RT, innov0, [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper, block-recursive fallback first
    LEGS = shock_legs(rs); W = min(160, RT);
    for k = 1:numel(A)
        ix = find(ismember(exon, A(k).exo)); if numel(ix) ~= numel(A(k).exo), fprintf(f, 'R0,%s,%s,,,,EXO-MISSING\n', A(k).cert, A(k).arm); continue, end
        X1 = innov0.data; X1(:, ix) = X1(:, ix) + A(k).imp * shape(A(k), size(X1, 1));
        try, s1 = auspac_simul_bw(init, RT, dseries(X1, last+1, exon), [2 9 0]); catch e, fprintf(f, 'R0,%s,%s,,,,FAILED %s\n', A(k).cert, A(k).arm, strrep(e.message, ',', ';')); continue, end
        local_write(f, 'R0', A(k), LEGS, s1, s0, W);
    end
    fprintf('dev_panel R0: %d arms, %.0f s\n', numel(A), toc(t00));
end
% ---- MCE (pf_exhibit_setup builds the MCE joint from THIS tree's joint; the backward model must be current when it is called)
if any(strcmp(REGS, 'MCE'))
    S0 = pf_exhibit_setup(MT); mlP = S0.mlP; D0 = dates('1900Q1'); rsF = D0:(D0+(MT-1));
    LEGSf = shock_legs(rsF); LEGSf(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rsF).data - b.AU_I10Y_GAP(rsF).data)};
    mk = @(oo) dseries(oo.endo_simul(:, mlP+(1:MT))', D0, M_.endo_names);
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(MT, S0.a, b0);
    assert(d0.ok && d0.relres < 1e-10, 'dev_panel: the MCE no-shock path did not converge (relres %.2e)', d0.relres);
    p0 = mk(oo0); W = round(0.8*MT);
    for k = 1:numel(A)
        a = S0.a; a.ishk = find(ismember(S0.xnames, A(k).exo));
        if numel(a.ishk) ~= numel(A(k).exo) || ~all(S0.a.x2p(a.ishk) > 0), fprintf(f, 'MCE,%s,%s,,,,EXO-NOT-MAPPED\n', A(k).cert, A(k).arm); continue, end
        a.shock = A(k).imp; a.shape = shape(A(k), MT);
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        [oo1, d1] = pf_solve_auspac(MT, a, b1);
        if ~(d1.ok && isfinite(d1.relres) && d1.relres < 1e-10), fprintf(f, 'MCE,%s,%s,,,,REFUSED relres %.1e\n', A(k).cert, A(k).arm, d1.relres); continue, end
        local_write(f, 'MCE', A(k), LEGSf, mk(oo1), p0, W);
    end
    fprintf('dev_panel MCE: T = %d, %.0f s cumulative\n', MT, toc(t00));
end
fclose(f); fprintf('DEV PANEL: DONE (%s; %.0f s)\n', out, toc(t00));

function s = local_shape(a, T)
switch a.kind
    case 'res',   s = [1; zeros(T-1, 1)];
    case 'level', s = ones(T, 1);
    case 'decay', s = a.decay .^ (0:T-1)';
    otherwise, error('dev_panel: unknown kind %s', a.kind);
end
end
function local_write(f, reg, a, LEGS, s1, s0, W)
for j = 1:size(LEGS, 1)
    if isempty(LEGS{j, 3}), continue, end
    try, x = LEGS{j, 3}(s1, s0); catch, continue, end
    x = x(:); if isempty(x) || ~all(isfinite(x(1:min(W, end)))), continue, end
    [~, q] = max(abs(x(1:min(W, end)))); fprintf(f, '%s,%s,%s,%s,%.6g,%d,ok\n', reg, a.cert, a.arm, LEGS{j, 1}, x(q), q);
    % DEV_PATHS=<file> (2026-11-11, second review N2): also append each leg's PATH at a fixed quarter grid, so a peak statistic's sign can be read against its path
    pf = getenv('DEV_PATHS');
    if ~isempty(pf)
        g = [1 2 3 4 6 8 12 16 20 24 32 40 60 80]; g = g(g <= numel(x)); fp = fopen(pf, 'a');
        fprintf(fp, '%-4s %-12s %-28s', reg, a.cert, LEGS{j, 1}); fprintf(fp, ' Q%d %+.4f', [g; x(g)']); fprintf(fp, '\n'); fclose(fp);
    end
end
end
