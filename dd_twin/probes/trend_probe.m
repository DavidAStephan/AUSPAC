% trend_probe — STEP (i) OF THE COMMON-TREND JOB: what the twin's trend growth rates are,
% and whether its forward baseline carries any trend at all. Register §1.-81 ITEM 3.
%
% ⚠ THIS PROBE MEASURES. IT DOES NOT FIX. Decision rule pre-registered at
% research/model_build/dd_twin_port/dd_twin_bgp_2026-08-21/DECISION_RULE_step_i.md, written before this ran and not
% edited after.
%
% WHY. `bgp_probe` returned verdict D — the twin has no common trend growth rate, the top
% three growth differentials against GDP within a factor 1.14 and of both signs — which
% forbade a single-block fix and scoped the common-trend job. Step (i) is the one every
% later step depends on: production declares `g_pop` = 0.35, `g_prod` = 0.40,
% `g_y` = g_prod + g_pop = 0.75 and `g_ib` = g_y = 0.75 (%/q, au_pac.mod:1192-1196, READ
% from model_object.json), and the twin declares none of them.
%
% ⚠⚠⚠ AND THERE IS A CLAIM TO TEST BEFORE ANY OF THAT, BECAUSE IT WOULD MOVE THE WHOLE
% DIAGNOSIS. `twin_baseline` builds the projection as `X0 = repmat(Xterm(last).data, T, 1)`
% — EVERY EXOGENOUS HELD AT ITS LAST HISTORICAL VALUE — and the twin's trend labour inputs
% AU_NSUP_L / AU_LSUP_L / AU_EFF_L / AU_UBAR are exogenous, as are AU_WDR_L and AU_PCOM_L.
% If that is what it does, the twin's baseline carries NO TREND GROWTH IN ANY EXOGENOUS
% DRIVER — no population, no efficiency, no world demand, no commodity price — and "the
% twin has no BGP" is UPSTREAM OF EVERY BLOCK: not that the blocks drift apart, but that
% nothing pulls them along a common trend. The prediction, stated before the run, is that
% all six measure EXACTLY 0.000e+00 on the projection.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME. Judge by the report's token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'trend_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'trend_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin TREND PROBE — step (i) of the common-trend job (§1.-81 ITEM 3, diagnostic)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_bgp_2026-08-21/DECISION_RULE_step_i.md\n\n');

% ---------------------------------------------------- production's own, READ not typed
PJ = jsondecode(fileread(fullfile(fileparts(root), 'dd_twin', 'ported', 'model_object.json')));
pv_ = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
g_pop_p = pv_('g_pop'); g_y_p = pv_('g_y'); g_ib_p = pv_('g_ib');
g_prod_p = g_y_p - g_pop_p;
frep('PRODUCTION''S OWN, read from dd_twin/ported/model_object.json (never typed):\n');
frep('  g_pop  = %.4f %%/q      (au_pac.mod:1192, calibrated)\n', g_pop_p);
frep('  g_prod = %.4f %%/q      (implied: g_y - g_pop)\n', g_prod_p);
frep('  g_y    = %.4f %%/q      (:1194, IMPOSED as g_prod + g_pop)\n', g_y_p);
frep('  g_ib   = %.4f %%/q      (:1196, IMPOSED as g_y — "business investment drift = BGP")\n\n', g_ib_p);

% ============================================ C1: DOES THE PROJECTION CARRY ANY TREND?
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
T_chk = 80;
[init, innov0, exon, last] = twin_baseline(T_chk);
% ⚠ AU_PCOM_L IS ENDOGENOUS IN THE JOINT MODEL (consumption_joint.mod:503), not exogenous,
% so it is not in `innov0` and is checked separately on the simulated path below. The first
% version of this probe listed it here and died on dseries/extract — recorded because the
% same mistake in a script that did not die would have silently measured nothing.
EXOTR = {'AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_UBAR','AU_WDR_L'};
frep('C1  DOES THE FORWARD BASELINE CARRY ANY EXOGENOUS TREND?\n');
frep('  PREDICTION, made before this ran: all six are EXACTLY 0.000e+00, because\n');
frep('  twin_baseline holds every exogenous at its last historical value.\n');
frep('  %-14s %-16s %-16s %s\n', 'driver', 'proj growth /q', 'hist growth /q', 'ratio proj/hist');
c1zero = true;
for i = 1:numel(EXOTR)
    nm = EXOTR{i};
    xp = innov0{nm}.data;
    gp = mean(diff(xp));                                   % these are LOG LEVELS (or pp for UBAR)
    xh = init{nm}.data; xh = xh(isfinite(xh));
    gh = mean(diff(xh));
    frep('  %-14s %-16.3e %-16.3e %.3f\n', nm, gp, gh, gp/max(abs(gh), eps)*sign(gh+eps));
    if abs(gp) > 1e-14, c1zero = false; end
end
sim0 = simul_backward_model(init, T_chk, innov0);
prr  = (last+1):(last+T_chk);
gpc  = mean(diff(sim0.AU_PCOM_L(prr).data));
gpch = mean(diff(init{'AU_PCOM_L'}.data(isfinite(init{'AU_PCOM_L'}.data))));
frep('  %-14s %-16.3e %-16.3e %s\n', 'AU_PCOM_L*', gpc, gpch, '(ENDOGENOUS — own AR law)');
frep('  * AU_PCOM_L is endogenous (:503), so it is not held flat; it follows its own law\n');
frep('    with res_AU_PCOM zeroed. Reported for completeness, not part of the C1 claim.\n');
frep('  ALL FIVE EXOGENOUS EXACTLY ZERO ON THE PROJECTION : %s\n', string(c1zero));
if c1zero
    frep('  ⚠⚠⚠ CONFIRMED. The twin''s projection has NO population growth, NO efficiency\n');
    frep('  growth, NO world demand growth and NO commodity price drift. Whatever growth the\n');
    frep('  baseline shows comes only from block-internal constants, the PAC growth-neutrality\n');
    frep('  terms and capital accumulation. "The twin has no BGP" is therefore UPSTREAM OF\n');
    frep('  EVERY BLOCK — nothing pulls the blocks along a common trend because there is no\n');
    frep('  trend in the projection to be pulled along. Step (i) is "give the projection its\n');
    frep('  trends", not merely "declare three parameters".\n');
else
    frep('  ⚠⚠ REFUTED — the twin does carry some exogenous trend, so the ITEM 3 diagnosis\n');
    frep('  must be RE-MADE before anything is built on it.\n');
end
frep('\n');

% ======================================================= C2: THE TREND RATES IN THE DATA
% ⚠ EACH HALF IS REPORTED SEPARATELY so instability is visible rather than averaged away.
% A calibrated long-run constant taken from an unstable series is a number with no content.
frep('C2  THE TREND RATES IN THE TWIN''S OWN DATA (%%/q; halves shown so instability is visible)\n');
SER = {'AU_YER','log'; 'AU_NSUP_L','lvl'; 'AU_LSUP_L','lvl'; 'AU_EFF_L','lvl'; ...
       'AU_UBAR','lvl'; 'AU_IB_NM','log'; 'AU_K','log'; 'AU_WDR_L','lvl'};
frep('  %-14s %-12s %-12s %-12s %s\n', 'series', 'full', '1st half', '2nd half', 'stable (|d|<0.1)');
G = struct();
for i = 1:size(SER,1)
    nm = SER{i,1};
    if ismember(nm, init.name), x = init{nm}.data; else, continue; end
    x = x(isfinite(x));
    if strcmp(SER{i,2}, 'log'), x = log(x); end
    n = numel(x); h = floor(n/2);
    gf = 100*mean(diff(x)); g1 = 100*mean(diff(x(1:h))); g2 = 100*mean(diff(x(h:end)));
    frep('  %-14s %-12.4f %-12.4f %-12.4f %s\n', nm, gf, g1, g2, string(abs(g2-g1) < 0.1));
    G.(nm) = gf;
end
% ⚠ THIS CONTROL WAS RESTATED, NOT WIDENED — sixth time in this migration. Its first
% version asserted that AU_UBAR, being a rate and "trend-stationary by construction", must
% drift at ~0. It measures -0.0326 pp/q, and THAT IS REAL: Australian unemployment fell
% from ~11%% in 1993 to ~4%%, so a NAIRU trend following it down is data, not a measurement
% artefact. The control was asserting something false about its own subject. What it was
% written to test is that the growth measurement reads a TREND and not noise, and there is
% a much better test of that available: the bridge builds AU_LSUP_L = AU_NSUP_L + HRS_TR
% (build_dbase.m:399), so the DIFFERENCE of their measured growths must reproduce the trend
% hours growth that data/supply_construction_report.txt reports INDEPENDENTLY, by regime,
% as -0.0338 / -0.1270 / -0.0567 %%/q.
dHRS = G.AU_LSUP_L - G.AU_NSUP_L;
ncOK = dHRS > -0.13 && dHRS < -0.03;
frep('\n  NEGATIVE CONTROL, RESTATED: AU_LSUP_L = AU_NSUP_L + HRS_TR (build_dbase.m:399), so\n');
frep('  g(LSUP) - g(NSUP) must reproduce the trend-hours growth that\n');
frep('  data/supply_construction_report.txt reports independently (-0.0338 / -0.1270 /\n');
frep('  -0.0567 %%/q by regime). measured %.4f %%/q, inside that range : %s\n', dHRS, string(ncOK));
frep('  ⚠ The FIRST version of this control asserted AU_UBAR drifts at ~0. It measures\n');
frep('  %.4f pp/q, and that is REAL — Australian unemployment fell from ~11%% to ~4%% over\n', G.AU_UBAR);
frep('  the sample, so a NAIRU trend following it down is data. Restated, not widened.\n\n');

% ============================================ C3: THE TWO THEORY RELATIONS, IN THE DATA
frep('C3  THE TWO RELATIONS PRODUCTION IMPOSES, TESTED AGAINST THE TWIN''S OWN DATA\n');
g_pop_t  = G.AU_NSUP_L;                 % trend labour supply in heads, ex-NAIRU
g_prod_t = G.AU_EFF_L;                  % trend efficiency
g_y_t    = G.AU_YER;
g_ib_t   = G.AU_IB_NM;
frep('  twin data: g_pop %.4f, g_prod %.4f, g_y %.4f, g_ib %.4f (%%/q)\n', ...
     g_pop_t, g_prod_t, g_y_t, g_ib_t);
frep('  (i)  ACCOUNTING  g_y - (g_prod + g_pop) = %+.4f %%/q\n', g_y_t - (g_prod_t + g_pop_t));
frep('       an identity up to measurement; a large gap means the twin''s labour and output\n');
frep('       data are not mutually consistent, which would itself be the finding\n');
frep('  (ii) BGP         g_ib - g_y            = %+.4f %%/q\n', g_ib_t - g_y_t);
frep('       a RESTRICTION, not an identity — it need not hold in a finite sample. Reported,\n');
frep('       not required, and IMPOSED regardless per the coefficient policy.\n\n');

% =================================== C4: AGAINST PRODUCTION, THROUGH THE PRE-SET BANDS
frep('C4  AGAINST PRODUCTION''S CALIBRATION, through the thresholds fixed BEFORE the numbers\n');
frep('  rule: |gap| < 0.05 %%/q -> adopt PRODUCTION''s (not identified, comparability wins);\n');
frep('        |gap| > 0.15 %%/q -> DISCLOSED DISAGREEMENT, flagged, nothing adopted silently;\n');
frep('        in between       -> adopt the TWIN''s own, disclose the gap.\n');
frep('  %-10s %-12s %-12s %-11s %s\n', 'rate', 'twin data', 'production', 'gap', 'verdict');
NM = {'g_pop','g_prod','g_y','g_ib'};
TW = [g_pop_t, g_prod_t, g_y_t, g_ib_t];
PR = [g_pop_p, g_prod_p, g_y_p, g_ib_p];
verdicts = cell(1,4);
for i = 1:4
    d = TW(i) - PR(i);
    if abs(d) < 0.05,      v = 'adopt PRODUCTION';
    elseif abs(d) > 0.15,  v = 'DISCLOSED DISAGREEMENT — flag';
    else,                  v = 'adopt TWIN, disclose';
    end
    verdicts{i} = v;
    frep('  %-10s %-12.4f %-12.4f %-11.4f %s\n', NM{i}, TW(i), PR(i), d, v);
end
frep('\n  ⚠ Only g_pop and g_prod are free: g_y and g_ib are IMPOSED off them\n');
frep('  (g_y = g_prod + g_pop, g_ib = g_y), so their rows are diagnostics, not choices.\n\n');

% ------------------------------------------------------------------------ the outcome
frep('WHAT STEP (i) THEREFORE IS\n');
if c1zero
    frep('  NOT "declare three parameters". The projection has no trends at all, so step (i)\n');
    frep('  is to GIVE THE EXOGENOUS TRENDS THEIR DRIFT in twin_baseline — a change to the\n');
    frep('  object EVERY parity exercise and EVERY gate reads.\n');
    frep('  ⚠⚠ THAT IS A LOAD-BEARING, WIDE-BLAST-RADIUS CHANGE and it is NOT made in the\n');
    frep('  same pass as this measurement. It must be staged on its own with the before/after\n');
    frep('  published on the gate, the parity legs and the bgp_probe differentials — the\n');
    frep('  §1.-78 lesson, which cost a four-configuration sweep to recover an attribution\n');
    frep('  lost exactly this way.\n');
else
    frep('  the C1 prediction was refuted, so the ITEM 3 diagnosis is re-opened and step (i)\n');
    frep('  is not attempted until it is re-made.\n');
end
frep('  ⚠ NOTHING INERT SHIPS: no parameter is declared into the compiled model here. A\n');
frep('  parameter read by no equation is the Check-J failure mode this repo has hit three\n');
frep('  times, and the constants stay in the derivation layer until step (ii) wires them.\n');
frep('\nTREND PROBE: MEASURED\n');
fclose(fid);
fprintf('trend_probe: report written to %s\n', report);
type(report);
