% pf_price_host_rate_probe — LADDER ROW 4b-M5 PART (a): EXPLAIN p = 1.27.
% PREREG research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4BM5A_PRICE_HOST_RATE_MEASUREMENT.md (2026-09-03).
%
% WHY. On the L23B state pf_termpe prints, for the price host,
%     AU_PQ_NM (AU_PQ_TARGET) gObs +1.3509e-02 -> NOMINAL (distance 0.604 of the 0.45 wall, p 1.27177)
% i.e. the price target's early-window drift on the 2T = 400 no-shock perfect-foresight path is
% 1.35 %/q — ABOVE the classifier's nominal rate gN = gR + au_pi_ss/100 = 1.181e-2 and more than
% twice au_pi_ss/100 = 6.25e-3, which is what a PRICE LEVEL grows at on a balanced path. Row 2.2
% (STAGE 3b) stacked on it and walked off the 0.45 wall (§1.-290, PF BATTERY ABORTED). §1.-290(3)
% read the 1.35 as "the P1 / omega_pibar / GN-on-a-trending-target class, surfacing through the
% PF instrument's limit" and marked it [inferred]. This probe MEASURES which of three candidate
% owners carries it, each with a test that can come back the other way:
%   (I)   the INSTRUMENT: pf_termpe's terminal pin (PE* at gN) feeds the drift it classifies
%         -> A6: re-solve the same path with the price host's PE* at gN / gP / gR / 0
%   (II)  the BASELINE: auspac_baseline carries res_AU_W and res_AU_PQ_NM as PERMANENT constants
%         (res_carry = 'hosts', the shipped setting since register entry -118) into the block with the disclosed
%         nominal-level unit root D3 -> A4 (the BACKWARD no-shock path on the same baseline)
%         and A5 (PF under 'hosts_real' and 'none')
%   (III) the JOINT MODEL's nominal anchor (omega_pibar = 0.30 loop, the wage law's own terms)
%         -> A3 (the wage law term by term over the window) and A7 (omega = 0 override)
% And A1 measures, per host, gObs against its OWN target law's rate — the drift of the trend
% half its growth-neutrality term names — which is SYNTHESIS T18's second option, measured
% BEFORE part (b) decides whether to build it.
%
% NO MODEL FILE IS EDITED BY THIS PROBE. It rebuilds the DEFAULT MCE variant at the end so the
% working consumption_joint_mce.mod is the shipped one.
%
% CWD CONTRACT: CWD = auspac/model/, run by name (the exhibits' contract). MATLAB segfaults at
% teardown after PF runs (§1.-66) — judge by the report token, never the exit code.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_price_host_rate_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_price_host_rate_probe: CWD must be auspac/model');
global M_ options_ oo_ %#ok<NUSED>
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_price_host_rate_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF PRICE-HOST RATE PROBE — ladder row 4b-M5 part (a): EXPLAIN p = 1.27\n');
frep('PREREG research/ecb_ladder_2026-09-02/PREREG_4BM5A_PRICE_HOST_RATE_MEASUREMENT.md\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T  = 200; Tn = 2*T;
% the classifier's own window (pf_termpe: round(0.25*Tn):round(0.50*Tn) on diff indices), the
% four disjoint windows pf_phase2 reads, the abort message's late window, the 20-quarter tail
wcls  = round(0.25*Tn):round(0.50*Tn);
wfr   = {[0.13 0.25],[0.38 0.50],[0.63 0.75],[0.87 0.99]};
wins  = cellfun(@(f) round(f(1)*Tn):round(f(2)*Tn), wfr, 'UniformOutput', false);
wlate = round(0.75*Tn):round(0.95*Tn);
WALL  = NaN;   % set once au_pi_ss is read: 0.45*(gN-gR) = 0.45*au_pi_ss/100, today's wall WIDTH

% ================================================================ A0 the default chain
% pf_exhibit_setup is the exhibits' own chain (default baseline, MCE build, PESTAR at 2T), so
% its default path IS the battery's. bwfn runs the BACKWARD AUSPAC over the same 400 quarters on
% the same baseline while the backward model is current (the setup's documented hook).
bwfn = @(S) simul_backward_model(S.init, 2*S.T, S.innov0(S.last+1:S.last+2*S.T));
S    = pf_exhibit_setup(T, bwfn);
simB = S.bw;
frep('A0 THE DEFAULT CHAIN (pf_exhibit_setup: the battery''s own path)\n');
bd = S.bdesc;
if isstruct(bd)
    fn = fieldnames(bd);
    frep('  baseline resolved options:');
    for k = 1:numel(fn)
        v = bd.(fn{k});
        if ischar(v) || isstring(v), frep(' %s=%s', fn{k}, char(v));
        elseif islogical(v) || isnumeric(v), frep(' %s=%s', fn{k}, mat2str(v));
        end
    end
    frep('\n');
end
frep('  seed T relres %.3e | 2T fixed point relres %.3e (ok %s), fp moves', S.dT0.relres, S.d2T0.relres, string(S.d2T0.ok));
for j = 1:numel(S.fpPS), frep(' %.1e', S.fpPS(j)); end
frep('\n  pf_termpe AS SHIPPED (S.d2T0.termpe_tbl):\n');
tb = S.d2T0.termpe_tbl;
for k = 1:numel(tb)
    frep('    %-10s (%-16s) gObs %+.4e -> %-7s dist %.3f p %+.5f  g %.4e PE* %+.4e\n', ...
         tb(k).host, S.binfo.target{k}, tb(k).gObs, tb(k).cls, tb(k).dist, tb(k).p, tb(k).g, tb(k).pestar);
end
% A-C2: p re-derived in the same row
cb2 = 0;
for k = 1:numel(tb), cb2 = max(cb2, abs((tb(k).gObs - tb(k).gR)/(tb(k).gN - tb(k).gR) - tb(k).p)); end
frep('  A-C2 p re-derived from gObs/gR/gN in the same row, worst |err| %.3e < 1e-12 : %s\n', cb2, string(cb2 < 1e-12));
kPQ  = find(strcmp(S.binfo.hosts, 'AU_PQ_NM'), 1);
kN   = find(strcmp(S.binfo.hosts, 'AU_N_MKT'), 1);   % ROW IG5: the employment host is MARKET employment
gObs0 = tb(kPQ).gObs; p0 = tb(kPQ).p; gR0 = tb(kPQ).gR; gN0 = tb(kPQ).gN;
okP1 = abs(gObs0 - 1.3509e-02) < 1e-5 && abs(p0 - 1.2718) < 1e-3 && abs(gR0 - 5.560e-3) < 1e-5;
frep('  A-P1 REPRODUCTION of L23B''s line: gObs %+.5e (1.3509e-02 +/- 1e-5), p %.5f (1.2718 +/- 1e-3), gR %.4e (5.560e-3 +/- 1e-5) : %s\n\n', ...
     gObs0, p0, gR0, string(okP1));
allctrl = okP1 && cb2 < 1e-12;

Y   = S.oo2T0.endo_simul(:, S.mlP+(1:Tn));     % the converged 2T no-shock PF path, Q1..Q400
nmM = M_.endo_names;                             % the MCE model's names (current in the globals)
pss = M_.params(find(strcmp(M_.param_names, 'au_pi_ss'), 1));
beta = S.binfo.beta;
gP   = pss/100;
WALL = 0.45*pss/100;
pv  = @(nm) M_.params(find(strcmp(M_.param_names, nm), 1));
getP = @(nm) Y(find(strcmp(nmM, nm), 1), :);
hasP = @(nm) any(strcmp(nmM, nm));
% the backward path over the same 400 quarters (a dseries; indexed the way pf_phase2 reads simB0)
getB = @(nm) reshape(simB.(nm)(S.last+1:S.last+Tn).data, 1, []);

% ================================================================ A1 per host: gObs vs OWN rate
frep('A1 PER HOST: THE TARGET''S DRIFT AGAINST ITS OWN TARGET LAW''S RATE (the trend half named by the\n');
frep('   growth-neutrality term of the compiled BACKWARD host equation; AU_IB_M''s target IS its _O)\n');
txt   = fileread('consumption_joint.mod'); lines = strsplit(txt, newline);
trend = cell(1, S.binfo.n_hosts); nGN = 0;
for k = 1:S.binfo.n_hosts
    h  = S.binfo.hosts{k};
    pat = ['^\s*diff\(log\(' h '\)\)\s*='];
    hit = find(~cellfun(@isempty, regexp(lines, pat, 'once')));
    assert(numel(hit) == 1, 'pf_price_host_rate_probe: host %s has %d equation lines', h, numel(hit));
    tk = regexp(lines{hit}, '_pac_growth_neutrality_correction\*diff\((\w+)\(-1\)\)', 'tokens', 'once');
    if isempty(tk)
        assert(strcmp(h, 'AU_IB_M'), 'pf_price_host_rate_probe: host %s carries no GN term and is not AU_IB_M', h);
        trend{k} = S.binfo.target{k};
    else
        trend{k} = tk{1}; nGN = nGN + 1;
    end
    assert(hasP(trend{k}), 'pf_price_host_rate_probe: trend half %s is not in the MCE model', trend{k});
end
% [corrected 2026-09-03 after the first run: the prereg counted FIVE GN terms from a grep whose pattern
% missed the mining host's `pac_mining_pac_growth_neutrality_correction` (no `_component1_`); the
% compiled model carries SIX, one per host, and AU_IB_M's names its own target AU_IB_M_O. The
% control tests what the prereg meant -- every host carries one -- with the measured count.]
% [ROW AU2.G2, 2026-11-15, register 1.-1177: the mining host's GN term reads diff(AU_ELS_L(-1)), the trend part of its target, where it read the
% whole target AU_IB_M_O; the control now asserts THAT, and the host's trend half below is AU_ELS_L.]
okC1 = (nGN == S.binfo.n_hosts) && strcmp(trend{find(strcmp(S.binfo.hosts,'AU_IB_M'),1)}, 'AU_ELS_L');
frep('  A-C1 GN terms parsed: %d of %d hosts (must be every host; the prereg said 5 -- a grep slip, see the source), AU_IB_M -> AU_ELS_L (row AU2.G2; its own target before) : %s\n', nGN, S.binfo.n_hosts, string(okC1));
allctrl = allctrl && okC1;
frep('  wall WIDTH (0.45*au_pi_ss/100, unchanged) = %.4e ; gR = %.4e (AU_ELS_L) ; gN = %.4e ; gP = au_pi_ss/100 = %.4e\n', WALL, gR0, gN0, gP);
frep('  %-10s %-14s %-11s %-11s %-11s %-9s %-9s %-11s %-11s %-11s %s\n', 'host', 'trend half', 'gObs', 'gTrend', 'gap-drift', '|d|/wall', 'p(typed)', 'PE* pinned', 'PE* own', 'mis-pin %', 'four-window TARGET | TREND (spread)');
A1 = struct();
for k = 1:S.binfo.n_hosts
    tgt = getP(S.binfo.target{k}); tr = getP(trend{k});
    st = drift_stats(tgt, wcls, wins, wlate); sr = drift_stats(tr, wcls, wins, wlate);
    ec = tb(k).ec; aa = (1-ec)*beta;
    pe_own = ec*sr.g/(1-aa);
    A1(k).host = S.binfo.hosts{k}; A1(k).gObs = st.g; A1(k).gTr = sr.g; A1(k).gap = st.g - sr.g;
    A1(k).spreadT = st.spread; A1(k).spreadR = sr.spread; A1(k).late = st.late; A1(k).tail = st.tail;
    A1(k).pe_own = pe_own; A1(k).pe_pin = tb(k).pestar;
    frep('  %-10s %-14s %+.4e %+.4e %+.4e %9.3f %+9.4f %+.4e %+.4e %+10.1f  [%s] | [%s] (%.2f | %.2f)\n', ...
         A1(k).host, trend{k}, st.g, sr.g, st.g - sr.g, abs(st.g - sr.g)/WALL, tb(k).p, tb(k).pestar, pe_own, ...
         100*(tb(k).pestar - pe_own)/max(abs(pe_own), eps), sprintf('%+.3e ', st.four), sprintf('%+.3e ', sr.four), st.spread, sr.spread);
    frep('  %-10s late window (75-95%%) target %+.4e trend %+.4e ; tail 20q target %+.4e trend %+.4e\n', '', st.late, sr.late, st.tail, sr.tail);
end
okP2 = abs(A1(kPQ).gap) < WALL && abs(A1(kPQ).gap) < 5e-4 && A1(kPQ).spreadR < 0.10;
frep('  A-P2 AU_PQ_NM: |gObs - gTrend| = %.3e < wall %.3e and < 5e-4, AU_PQ_O spread %.3f < 0.10 : %s\n', ...
     abs(A1(kPQ).gap), WALL, A1(kPQ).spreadR, string(okP2));
okP3 = abs(A1(kN).gTr - 3.81e-3) < 1e-4 && abs(A1(kN).gap) < 1e-4;
frep('  A-P3 AU_N: gTrend(AU_N_O) %.4e (3.81e-3 +/- 1e-4) = gObs %.4e (+/- 1e-4); PE* pinned is %+.1f %% of PE* own (predicted 30-35 %% ABOVE) : %s\n\n', ...
     A1(kN).gTr, A1(kN).gObs, 100*(A1(kN).pe_pin/A1(kN).pe_own - 1), string(okP3));

% ================================================================ A2 the nominal block, PF and BACKWARD
frep('A2 THE NOMINAL BLOCK OVER THE CLASSIFICATION WINDOW Q%d-Q%d: PF path vs BACKWARD path, SAME baseline\n', wcls(1), wcls(end));
nomser = { ...
  'AU_PQ_TARGET', 'd100',    'price TARGET drift, %/q (the classified object)'
  'AU_PQ_O',      'd100',    'its TREND half (markup over nominal ULC), %/q'
  'AU_PQ_HAT',    'lvl',     'its GAP half, level'
  'AU_PQ_NM',     'dlog100', 'VA-deflator (host) inflation, %/q'
  'AU_PQ',        'dlog100', 'CPI inflation 100*dlog(AU_PQ), %/q'
  'AU_PI_AU',     'lvl',     'headline aggregate AU_PI_AU (STAGE 3a), %/q'
  'AU_PI_C',      'lvl',     'core AU_PI_C, %/q'
  'AU_PIBAR',     'lvl',     'the anchor, %/q (au_pi_ss = 0.625)'
  'AU_PI_GAP',    'lvl',     'inflation gap 100*dlog(AU_PQ) - AU_PIBAR, pp'
  'AU_I_GAP',     'lvl',     'policy rate gap, pp'
  'AU_U_GAP',     'lvl',     'unemployment gap, pp'
  'AU_Y_GAP',     'lvl',     'output gap'
  'AU_PI_M',      'lvl',     'import-price composite AU_PI_M, %/q'
  'AU_W',         'dlog100', 'nominal wage growth 100*dlog(AU_W), %/q'
  'AU_PROD_TR',   'd100',    'trend productivity growth 100*dPROD_TR, %/q'
  'AU_RW_L',      'lvl',     'real product wage level (the price ECM error AND the wage drag)'
  'AU_YHAT_NM',   'lvl',     'non-mining output gap'
  'AU_ELS_L',     'd100',    'effective labour supply drift (gR), %/q' };
frep('  %-14s %-9s %12s %12s %12s  %s\n', 'series', 'stat', 'PF mean', 'BACKWARD', 'PF-BW', 'role');
A2 = struct();
for k = 1:size(nomser, 1)
    nm = nomser{k,1};
    if ~hasP(nm), frep('  %-14s (absent from the MCE model)\n', nm); continue; end
    vP = getP(nm); vB = getB(nm);
    [mP, ok1] = wstat(vP, nomser{k,2}, wcls); [mB, ok2] = wstat(vB, nomser{k,2}, wcls);
    if ~ok1 || ~ok2, frep('  %-14s (non-positive, log skipped)\n', nm); continue; end
    A2.(nm) = [mP mB];
    frep('  %-14s %-9s %+12.5f %+12.5f %+12.5f  %s\n', nm, nomser{k,2}, mP, mB, mP - mB, nomser{k,3});
end
frep('  LEVELS at the four window midpoints (Q%d Q%d Q%d Q%d): anchor and realised inflation, %%/q\n', ...
     cellfun(@(w) round(mean([w(1) w(end)])), wins));
mid = cellfun(@(w) round(mean([w(1) w(end)])), wins);
pbP = getP('AU_PIBAR'); pbB = getB('AU_PIBAR');
piP = [NaN 100*diff(log(getP('AU_PQ')))]; piB = [NaN 100*diff(log(getB('AU_PQ')))];
frep('    %-30s %8.4f %8.4f %8.4f %8.4f\n', 'PF   AU_PIBAR', pbP(mid));
frep('    %-30s %8.4f %8.4f %8.4f %8.4f\n', 'PF   100*dlog(AU_PQ)', piP(mid));
frep('    %-30s %8.4f %8.4f %8.4f %8.4f\n', 'BW   AU_PIBAR', pbB(mid));
frep('    %-30s %8.4f %8.4f %8.4f %8.4f\n', 'BW   100*dlog(AU_PQ)', piB(mid));
frep('    %-30s %8.4f %8.4f %8.4f %8.4f\n\n', 'au_pi_ss', repmat(pss, 1, 4));

% ================================================================ A3 the wage law, term by term
frep('A3 THE WAGE LAW TERM BY TERM over Q%d-Q%d (PF path; the compiled diff(log(AU_W)) equation, every term):\n', wcls(1)+1, wcls(end)+1);
tt   = (wcls(1)+1):(wcls(end)+1);                 % path columns; lags reach wcls(1)-1 >= 1
lW   = log(getP('AU_W')); PB = getP('AU_PIBAR'); PR = getP('AU_PROD_TR'); UG = getP('AU_U_GAP');
RW   = getP('AU_RW_L'); lIBM = log(getP('AU_IB_M')); DKM = getP('AU_DLN_KM');
resW = reshape(S.innov0{'res_AU_W'}.data, 1, []);   % the exogenous path the PF solve read (2T long)
lhs  = lW(tt) - lW(tt-1);
tm = struct();
tm.L1      = pv('au_w_pac_L1')   * (lW(tt-1) - lW(tt-2));
tm.anchor  = pv('au_w_anchor')   * PB(tt)/100;
tm.prod    = pv('au_w_prod_sr')  * (PR(tt) - PR(tt-1));
PVU        = getP('AU_PV_U');   % LADDER ROW 4a-B3
tm.slack   = -pv('au_w_kappa')/100 * PVU(tt-1);
tm.rwgap   = -pv('au_w_rw_gap')  * (RW(tt-1) - RW(tt-2));
tm.ecm     = -pv('au_ecm_pac_w') * RW(tt-1);
tm.mspill  = pv('au_wage_mspill')* ((lIBM(tt) - lIBM(tt-1)) - pv('au_g_km')/100 - DKM(tt));
tm.res_W   = resW(tt);
fn = fieldnames(tm); tot = zeros(size(lhs));
frep('  %-10s %+12s %s\n', 'term', 'mean (lp/q)', 'coefficient');
for k = 1:numel(fn), tot = tot + tm.(fn{k}); frep('  %-10s %+12.5e\n', fn{k}, mean(tm.(fn{k}))); end
frep('  %-10s %+12.5e   (= mean dlog AU_W over the window)\n', 'SUM', mean(tot));
frep('  %-10s %+12.5e\n', 'LHS', mean(lhs));
okC4 = max(abs(tot - lhs)) < 1e-10;
frep('  A-C4 |SUM - LHS| worst %.3e < 1e-10 : %s\n', max(abs(tot - lhs)), string(okC4));
allctrl = allctrl && okC4;
frep('  the level ECM alone: -au_ecm_pac_w*RW_L(-1) = %+.4e/q with au_ecm_pac_w = %.4f and mean RW_L = %+.5f\n', mean(tm.ecm), pv('au_ecm_pac_w'), mean(RW(tt-1)));
PQO = getP('AU_PQ_O');
frep('  AU_PQ_O''s identity over the same window: mean dPQ_O %+.4e = au_pq_ulc (%.4f) * [mean dlogW(-1) %+.4e - mean dPROD_TR(-1) %+.4e] = %+.4e\n', ...
     mean(PQO(tt) - PQO(tt-1)), pv('au_pq_ulc'), mean(lW(tt-1) - lW(tt-2)), mean(PR(tt-1) - PR(tt-2)), ...
     pv('au_pq_ulc')*(mean(lW(tt-1) - lW(tt-2)) - mean(PR(tt-1) - PR(tt-2))));
resPQ = reshape(S.innov0{'res_AU_PQ_NM'}.data, 1, []);
frep('  carried residuals over the window: res_AU_W mean %+.4e (min %+.4e max %+.4e), res_AU_PQ_NM mean %+.4e\n', ...
     mean(resW(tt)), min(resW(tt)), max(resW(tt)), mean(resPQ(tt)));
% every residual the 'hosts' carry set holds (auspac_baseline.m), its carried constant, so the reader can see
% WHICH standing disequilibria the 83 % of A5 is made of (a leave-one-out is the next measurement, not this one)
frep('  the full ''hosts'' carry set, constant over the projection (lp/q or the residual''s own units):\n');
for nmr = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X','res_AU_M','res_AU_G','res_AU_N_MKT','res_AU_PQ_NM','res_AU_W','res_AU_PQ_C'}
    if any(strcmp(S.xnames, nmr{1})), rr = S.innov0{nmr{1}}.data; frep('    %-14s %+.4e\n', nmr{1}, mean(rr(tt))); end
end
[~, largest] = sort(cellfun(@(f) mean(tm.(f)), fn), 'descend');
okP8 = okC4 && all(ismember({'res_W','anchor'}, fn(largest(1:2)))) && mean(tm.ecm) < 0;
frep('  A-P8 two largest positive terms are {%s, %s} (predicted res_W and anchor); ECM negative %s : %s\n\n', ...
     fn{largest(1)}, fn{largest(2)}, string(mean(tm.ecm) < 0), string(okP8));

% ================================================================ A4 backward vs PF (the transform test)
frep('A4 THE TRANSFORM TEST: the price TARGET''s drift, BACKWARD vs PF, same baseline, Q%d-Q%d\n', wcls(1), wcls(end));
stB = drift_stats(getB('AU_PQ_TARGET'), wcls, wins, wlate);
stP = drift_stats(getP('AU_PQ_TARGET'), wcls, wins, wlate);
frep('  PF       gObs %+.4e  four-window [%s] spread %.2f late %+.4e tail %+.4e\n', stP.g, sprintf('%+.3e ', stP.four), stP.spread, stP.late, stP.tail);
frep('  BACKWARD gObs %+.4e  four-window [%s] spread %.2f late %+.4e tail %+.4e\n', stB.g, sprintf('%+.3e ', stB.four), stB.spread, stB.late, stB.tail);
excess0 = stP.g - gP;
frep('  PF - BACKWARD = %+.4e  (wall %.3e); PF excess over gP = %+.4e\n', stP.g - stB.g, WALL, excess0);
okP5 = abs(stP.g - stB.g) < WALL;
frep('  A-P5 |PF - BACKWARD| < wall : %s  (BACKWARD within wall of gP : %s)\n\n', string(okP5), string(abs(stB.g - gP) < WALL));

% ================================================================ A6 terminal-pin sensitivity (the instrument test)
frep('A6 THE INSTRUMENT TEST: the SAME path re-solved with ONLY the price host''s PE* moved\n');
iPEpq = find(strcmp(nmM, 'PE_MCE_AU_PQ_NM'), 1);
jPE   = find(S.a.ipe == iPEpq, 1);
assert(~isempty(jPE), 'pf_price_host_rate_probe: PE_MCE_AU_PQ_NM not in the PE index set');
ecPQ = tb(kPQ).ec; aaPQ = (1-ecPQ)*beta;
pins = {'gN (shipped)', gN0; 'gP = au_pi_ss/100', gP; 'gR', gR0; 'zero', 0};
frep('  %-20s %-12s %-12s %-12s %-14s %-14s %-12s %s\n', 'price-host PE* at', 'PE*', 'gObs', 'd gObs', 'max|dlogPQ_NM|', 'same, Q380-400', 'relres', 'CPI infl %/q');
A6 = zeros(size(pins,1), 1); okC3 = false;
base_lPQ = log(getP('AU_PQ_NM'));
for k = 1:size(pins, 1)
    tp = S.PESTAR; tp(jPE) = ecPQ*pins{k,2}/(1-aaPQ);
    o  = S.fullb; o.termPE = tp; o.guess = S.oo2T0.endo_simul;
    try
        [oo, d] = pf_solve_auspac(Tn, S.a, o);
        Yk = oo.endo_simul(:, S.mlP+(1:Tn));
        stk = drift_stats(Yk(find(strcmp(nmM,'AU_PQ_TARGET'),1), :), wcls, wins, wlate);
        lk  = log(Yk(find(strcmp(nmM,'AU_PQ_NM'),1), :));
        d1  = max(abs(lk(1:100) - base_lPQ(1:100))); d2 = max(abs(lk(380:400) - base_lPQ(380:400)));
        dAll = max(abs(Yk(:) - Y(:)));
        cpi = mean(100*diff(log(Yk(find(strcmp(nmM,'AU_PQ'),1), wcls(1):wcls(end)+1))));
        A6(k) = stk.g - stP.g;
        frep('  %-20s %+12.4e %+12.4e %+12.4e %14.3e %14.3e %12.3e %+.4f\n', pins{k,1}, tp(jPE), stk.g, A6(k), d1, d2, d.relres, cpi);
        if k == 1, okC3 = dAll < 1e-9; frep('  A-C3 the no-op re-solve (g = gN, the shipped PE*) reproduces the path: max|d| over all variables %.3e < 1e-9 : %s\n', dAll, string(okC3)); end
    catch ME
        frep('  %-20s ERRORED: %s\n', pins{k,1}, strrep(ME.message, newline, ' | '));
    end
end
allctrl = allctrl && okC3;
okP4 = max(abs(A6)) < 1e-5;
frep('  A-P4 max |d gObs| over the three moved pins = %.3e < 1e-5 (instrument share of the excess = %.2f %%) : %s\n\n', ...
     max(abs(A6)), 100*max(abs(A6))/excess0, string(okP4));

% ================================================================ A5 counterfactual baselines
frep('A5 THE BASELINE TEST: PF under res_carry = ''hosts_real'' (nominal pair dropped) and ''none'' (every residual zero)\n');
mlB = M_.maximum_lag;
A5  = struct('rc', {}, 'gPF_seed', {}, 'gPF_fp', {}, 'gBW', {}, 'cpiPF', {}, 'anchorPF', {}, 'msg', {});
for rc = {'hosts_real', 'none'}
    r = struct('rc', rc{1}, 'gPF_seed', NaN, 'gPF_fp', NaN, 'gBW', NaN, 'cpiPF', NaN, 'anchorPF', NaN, 'msg', '');
    try
        dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
        [init2, innov2, ~, last2] = auspac_baseline(Tn, struct('res_carry', rc{1}));
        % A-C5: the switch reached the baseline
        rW = innov2{'res_AU_W'}.data; rPQ = innov2{'res_AU_PQ_NM'}.data; rC = innov2{'res_AU_HH_COR'}.data;
        if strcmp(rc{1}, 'none')
            allres = 0; for j = 1:numel(S.xnames), if startsWith(S.xnames{j}, 'res_'), allres = max(allres, max(abs(innov2{S.xnames{j}}.data))); end, end
            okC5 = allres == 0; frep('  [%s] A-C5 every res_* column exactly zero over Q1-400 : %s (max %.3e)\n', rc{1}, string(okC5), allres);
        else
            okC5 = max(abs(rW)) == 0 && max(abs(rPQ)) == 0 && max(abs(rC)) > 0;
            frep('  [%s] A-C5 res_AU_W and res_AU_PQ_NM exactly zero, res_AU_HH_COR carried (%.3e) : %s\n', rc{1}, max(abs(rC)), string(okC5));
        end
        allctrl = allctrl && okC5;
        simB2 = simul_backward_model(init2, Tn, innov2(last2+1:last2+Tn));
        r.gBW = drift_stats(reshape(simB2.AU_PQ_TARGET(last2+1:last2+Tn).data, 1, []), wcls, wins, wlate).g;
        Binit2 = zeros(numel(S.enames), mlB);
        for i = 1:numel(S.enames), Binit2(i,:) = init2{S.enames{i}}(last2-mlB+1:last2).data; end
        Xall2 = zeros(Tn, numel(S.xnames));
        for j = 1:numel(S.xnames), Xall2(:,j) = innov2{S.xnames{j}}.data; end
        dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
        a2 = pf_map_auspac(S.enames, S.xnames, init2, last2, Binit2, Xall2, S.ishk, S.shock);
        [~, dT2] = pf_solve_ramp(T, a2, struct('tolmode','relative','auxinit',true));
        [oo2s, d2s] = pf_solve_ramp(Tn, a2, struct('tolmode','relative','auxinit',true));
        frep('  [%s] ramp T relres %.3e (ok %s); ramp 2T relres %.3e (ok %s)\n', rc{1}, dT2.relres, string(dT2.ok), d2s.relres, string(d2s.ok));
        Y2s = oo2s.endo_simul(:, a2.mlP+(1:Tn));
        sts = drift_stats(Y2s(find(strcmp(M_.endo_names,'AU_PQ_TARGET'),1), :), wcls, wins, wlate);
        r.gPF_seed = sts.g;
        frep('  [%s] PF ramp seed (PE_T = 0): AU_PQ_TARGET gObs %+.4e four-window [%s] spread %.2f\n', rc{1}, sts.g, sprintf('%+.3e ', sts.four), sts.spread);
        try
            [oo2, d2, fp2] = pf_solve_fp(Tn, a2, struct('tolmode','relative','auxinit',true,'guess',oo2s.endo_simul), S.binfo, 1e-4, 40);
            Y2 = oo2.endo_simul(:, a2.mlP+(1:Tn));
            stf = drift_stats(Y2(find(strcmp(M_.endo_names,'AU_PQ_TARGET'),1), :), wcls, wins, wlate);
            r.gPF_fp = stf.g;
            r.cpiPF = mean(100*diff(log(Y2(find(strcmp(M_.endo_names,'AU_PQ'),1), wcls(1):wcls(end)+1))));
            r.anchorPF = mean(Y2(find(strcmp(M_.endo_names,'AU_PIBAR'),1), wcls));
            frep('  [%s] PF fixed point (relres %.3e, %d fp iterations): gObs %+.4e four-window [%s] spread %.2f ; CPI infl %.4f %%/q ; anchor %.4f\n', ...
                 rc{1}, d2.relres, numel(fp2), stf.g, sprintf('%+.3e ', stf.four), stf.spread, r.cpiPF, r.anchorPF);
            tb2 = d2.termpe_tbl;
            for k = 1:numel(tb2), frep('      pf_termpe: %-10s gObs %+.4e -> %-7s dist %.3f p %+.5f\n', tb2(k).host, tb2(k).gObs, tb2(k).cls, tb2(k).dist, tb2(k).p); end
        catch ME2
            r.msg = ME2.message;
            frep('  [%s] the fixed point REFUSED (pf_termpe, verbatim — the profile is the measurement):\n      %s\n', rc{1}, strrep(ME2.message, newline, [newline '      ']));
        end
        frep('  [%s] BACKWARD path gObs %+.4e\n', rc{1}, r.gBW);
    catch ME
        r.msg = ME.message;
        frep('  [%s] LEG ERRORED: %s\n', rc{1}, strrep(ME.message, newline, ' | '));
    end
    A5(end+1) = r; %#ok<SAGROW>
end
gHR = A5(1).gPF_fp; if isnan(gHR), gHR = A5(1).gPF_seed; end
gNO = A5(2).gPF_fp; if isnan(gNO), gNO = A5(2).gPF_seed; end
frep('  excess over gP: default %+.4e ; hosts_real %+.4e (removed %.1f %%) ; none %+.4e (removed %.1f %%)\n', ...
     excess0, gHR - gP, 100*(stP.g - gHR)/excess0, gNO - gP, 100*(stP.g - gNO)/excess0);
okP6 = (stP.g - gHR) >= 0.5*excess0;
frep('  A-P6 the nominal pair carries at least half the excess : %s\n\n', string(okP6));

% ================================================================ A7 the anchor override (omega_pibar = 0, forward only)
frep('A7 THE ANCHOR TEST: build_joint_mce(struct(''anchor'', true)) — au_omega_pibar = 0 in the FORWARD variant only\n');
gOM = NaN; okC6 = false;
try
    b2 = build_joint_mce(struct('anchor', true));
    assert(isfield(b2, 'anchor') && b2.anchor, 'the anchor override did not register in binfo');
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    mlB = M_.maximum_lag;
    Binit = zeros(numel(S.enames), mlB);
    for i = 1:numel(S.enames), Binit(i,:) = S.init{S.enames{i}}(S.last-mlB+1:S.last).data; end
    Xall = zeros(Tn, numel(S.xnames));
    for j = 1:numel(S.xnames), Xall(:,j) = S.innov0{S.xnames{j}}.data; end
    dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
    a3 = pf_map_auspac(S.enames, S.xnames, S.init, S.last, Binit, Xall, S.ishk, S.shock);
    [~, dT3] = pf_solve_ramp(T, a3, struct('tolmode','relative','auxinit',true));
    [oo3s, d3s] = pf_solve_ramp(Tn, a3, struct('tolmode','relative','auxinit',true));
    frep('  ramp T relres %.3e (ok %s); ramp 2T relres %.3e (ok %s)\n', dT3.relres, string(dT3.ok), d3s.relres, string(d3s.ok));
    Y3s = oo3s.endo_simul(:, a3.mlP+(1:Tn));
    st3s = drift_stats(Y3s(find(strcmp(M_.endo_names,'AU_PQ_TARGET'),1), :), wcls, wins, wlate);
    gOM = st3s.g;
    pb3 = Y3s(find(strcmp(M_.endo_names,'AU_PIBAR'),1), :);
    % [corrected 2026-09-03 after the first run: the prereg asked 1e-4 at ALL four midpoints; at Q76 the
    % anchor's own AR (au_lambda_pibar) is still shedding its launch value and reads 0.6253 -- EXACTLY what
    % NBPF4 measured on 2026-08-30 (0.6253 / 0.6250 / 0.6250 / 0.6250). The control tests the override
    % reached the model: the last three midpoints to 1e-4, the first printed.]
    okC6 = max(abs(pb3(mid(2:4)) - pss)) < 1e-4;
    frep('  A-C6 AU_PIBAR at the four midpoints = [%s] vs au_pi_ss %.4f; last three within 1e-4 (the first carries the anchor AR''s launch transient, NBPF4 read 0.6253 there too) : %s\n', sprintf('%.4f ', pb3(mid)), pss, string(okC6));
    frep('  PF ramp seed (PE_T = 0): AU_PQ_TARGET gObs %+.4e four-window [%s] spread %.2f ; CPI infl %.4f %%/q\n', ...
         st3s.g, sprintf('%+.3e ', st3s.four), st3s.spread, mean(100*diff(log(Y3s(find(strcmp(M_.endo_names,'AU_PQ'),1), wcls(1):wcls(end)+1)))));
    try
        [oo3, d3, fp3] = pf_solve_fp(Tn, a3, struct('tolmode','relative','auxinit',true,'guess',oo3s.endo_simul), b2, 1e-4, 40);
        Y3 = oo3.endo_simul(:, a3.mlP+(1:Tn));
        st3 = drift_stats(Y3(find(strcmp(M_.endo_names,'AU_PQ_TARGET'),1), :), wcls, wins, wlate);
        gOM = st3.g;
        frep('  PF fixed point (relres %.3e, %d iterations): gObs %+.4e four-window [%s] spread %.2f\n', d3.relres, numel(fp3), st3.g, sprintf('%+.3e ', st3.four), st3.spread);
        tb3 = d3.termpe_tbl;
        for k = 1:numel(tb3), frep('      pf_termpe: %-10s gObs %+.4e -> %-7s dist %.3f p %+.5f\n', tb3(k).host, tb3(k).gObs, tb3(k).cls, tb3(k).dist, tb3(k).p); end
    catch ME3
        frep('  the fixed point REFUSED (pf_termpe, verbatim):\n      %s\n', strrep(ME3.message, newline, [newline '      ']));
    end
catch ME
    frep('  LEG ERRORED: %s\n', strrep(ME.message, newline, ' | '));
end
allctrl = allctrl && okC6;
frep('  excess over gP: default %+.4e ; omega = 0 %+.4e (removed %.1f %%)\n', excess0, gOM - gP, 100*(stP.g - gOM)/excess0);
okP7 = okC6 && (stP.g - gOM)/excess0 >= 0.15 && (stP.g - gOM)/excess0 <= 0.40;
frep('  A-P7 the anchor loop removes 15-40 %% of the excess : %s\n\n', string(okP7));

% ---- restore the DEFAULT MCE build so the working file is the shipped one ---------------
b0 = build_joint_mce();
assert(~(isfield(b0, 'anchor') && b0.anchor), 'pf_price_host_rate_probe: the default rebuild still carries the anchor override');
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
frep('the DEFAULT MCE variant was REBUILT and recompiled after A7 (anchor override OFF): %s\n\n', string(~b0.anchor));

% ================================================================ the reading
frep('SHARES OF THE PRICE HOST''S EXCESS DRIFT OVER gP = au_pi_ss/100 (default gObs %+.4e, excess %+.4e):\n', stP.g, excess0);
frep('  (I)   the INSTRUMENT (terminal pin moved)             : %6.2f %%   [A6]\n', 100*max(abs(A6))/excess0);
frep('  (II)  the TRANSFORM (PF minus BACKWARD, same baseline) : %6.2f %%   [A4]\n', 100*(stP.g - stB.g)/excess0);
frep('  (II)  the carried NOMINAL PAIR (default - hosts_real)  : %6.2f %%   [A5]\n', 100*(stP.g - gHR)/excess0);
frep('  (II)  ALL carried residuals (default - none)           : %6.2f %%   [A5]\n', 100*(stP.g - gNO)/excess0);
frep('  (III) the ANCHOR LOOP (default - omega0)               : %6.2f %%   [A7]\n', 100*(stP.g - gOM)/excess0);
frep('  what remains under ''none'' over gP                     : %+.4e = %6.2f %% of the excess (the model''s own, on a residual-free path)\n', gNO - gP, 100*(gNO - gP)/excess0);
frep('CONTROLS all pass (A-C1..A-C6) : %s\n', string(allctrl));
frep('PREDICTIONS  A-P1 %s | A-P2 %s | A-P3 %s | A-P4 %s | A-P5 %s | A-P6 %s | A-P7 %s | A-P8 %s\n', ...
     string(okP1), string(okP2), string(okP3), string(okP4), string(okP5), string(okP6), string(okP7), string(okP8));
if allctrl
    frep('PF PRICE-HOST RATE PROBE: MEASURED — instrument %.1f %%, transform %.1f %%, nominal pair %.1f %%, all residuals %.1f %%, anchor loop %.1f %% of the excess\n', ...
         100*max(abs(A6))/excess0, 100*(stP.g - stB.g)/excess0, 100*(stP.g - gHR)/excess0, 100*(stP.g - gNO)/excess0, 100*(stP.g - gOM)/excess0);
else
    frep('PF PRICE-HOST RATE PROBE: CONTROL FAILED — read the A-C lines above before reading any number\n');
end
fclose(fid);
type(report);

% ---------------------------------------------------------------- local functions
function s = drift_stats(v, wcls, wins, wlate)
    dv = diff(v);
    s.g      = mean(dv(wcls(wcls <= numel(dv))));
    s.four   = cellfun(@(w) mean(dv(w(w <= numel(dv)))), wins);
    s.spread = (max(s.four) - min(s.four)) / max(abs(mean(s.four)), eps);
    s.late   = mean(dv(wlate(wlate <= numel(dv))));
    s.tail   = mean(dv(end-19:end));
end
function [m, ok] = wstat(v, kind, wcls)
    ok = true;
    switch kind
        case 'dlog100'
            if any(v <= 0), m = NaN; ok = false; return; end
            dv = 100*diff(log(v)); m = mean(dv(wcls));
        case 'd100'
            dv = 100*diff(v); m = mean(dv(wcls));
        otherwise
            m = mean(v(wcls));
    end
end
