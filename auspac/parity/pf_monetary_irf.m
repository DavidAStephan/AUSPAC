% pf_monetary_irf — §6.2: THE MONETARY 100bp IRF, AUSPAC-PF vs CERTIFIED ll-R1/R2.
% Register §1.-86 (stage 1(a) of the roadmap), unblocked by §1.-85's
% `PF PHASE-2 PROBE: PASS`. Decision rule PRE-REGISTERED in
% research/model_build/dd_twin_port/dd_twin_pf_parity_2026-08-21/DECISION_RULE_62.md before this was run.
%
% WHAT IS COMPARED. AUSPAC's forward regime is the m=1 MCE recursion — production's
% own REGIME==1 form, bit-identical (au_pac.mod:2125 + five siblings) — solved as
% perfect foresight. So the WALLED comparison is against certified ll-R1 (full-MCE),
% anchored through the §1.-66 G1 chain (ll R1 stoch ≈ ll PF at 1.55e-3 rel @100bp, so
% neither side needs a stochastic MCE solve). ll-R2 (HYBRID) is REPORTED as context and
% never walled: AUSPAC has no hybrid regime.
%
% ⚠ R6 TRAVELS WITH EVERY NUMBER HERE: a PF path certifies EXISTENCE only, never parity
% or uniqueness — no pin, battery item or conformance verdict may cite a PF path where a
% stochastic object exists. This report is a stage-1 parity EXHIBIT, and its walls are
% the §6 provisional values (5e-2 relative on peaks, per-block), ratified only at
% cutover. REPORT-FIRST: a miss is disclosed and adjudicated, never tuned toward.
% ⚠ Every forward number carries the §1.-85 horizon disclosure (~1.2e-04 relative).
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path. Judge by
% the report token — MATLAB segfaults at teardown after PF runs (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_monetary_irf: CWD must be auspac/model');
root   = fileparts(pwd);                                  % auspac/
repo   = fileparts(root);                                 % repo root
report = fullfile(root, 'parity', 'pf_monetary_irf_report.txt');

% ---- the standing token is load-bearing: a PF regression stops the session ------
p2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_monetary_irf: PF PHASE-2 PROBE is not at PASS — regression, stop the session');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PARITY EXHIBIT §6.2 — monetary 100bp IRF, auspac-PF vs certified ll-R1 (walled)\n');
frep('and ll-R2 (context). Register §1.-86; rule DECISION_RULE_62.md, pre-registered.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('R6: a PF path certifies EXISTENCE only, never parity or uniqueness. No pin, battery\n');
frep('item or conformance verdict may cite a PF path where a stochastic object exists.\n');
% ⚠ THE HORIZON DISCLOSURE IS READ FROM THE PHASE-2 REPORT, NOT TYPED (§1.-119). It said
% "LEG C 1.183e-04" from §1.-86; LEG C has since moved twice — 1.177e-04 (§1.-112's TOL_REL
% re-pin) and 7.539e-05 (§1.-118's convention flip) — and this line tracked neither, in the
% disclosure every forward number in this exhibit is qualified by. The assert above already
% reads that report for its token; the number comes off the same read.
% ⚠ ANCHORED ON THE WALL LINE, NOT ON "LEG C". A first draft matched the first
% "LEG C ... <number>" in the report and picked up 4.977e-03 from a NARRATIVE sentence six
% screens earlier — the §1.-111 class, a read that looks right and is off by two orders. The
% wall line is the only place the measured statistic and its wall appear together.
lc = regexp(p2, 'worst relative difference in the consumption IRF = ([0-9.]+e-[0-9]+) \(wall', ...
            'tokens', 'once');
assert(~isempty(lc), 'pf_monetary_irf: LEG C not found in the phase-2 report');
frep('HORIZON DISCLOSURE (§1.-85): every forward number below carries the phase-2 LEG C\n');
frep('horizon error, READ from pf_phase2_report.txt: %s (wall 1e-3).\n', lc{1});
frep('G1 CHAIN (§1.-66): ll R1 stoch = ll PF at 1.55e-3 rel @100bp, so certified R1\n');
frep('stochastic IRFs anchor a PF-vs-PF comparison without a stochastic MCE solve.\n');
frep('BASELINE: see the SETUP block below — res_carry / res_window / trend are READ from\n');
frep('auspac_baseline, never typed. [superseded] this line read "trend-OFF (auspac_baseline\n');
frep('default; the flip is a stacked principal decision)" from §1.-86 until §1.-119; the flip\n');
frep('was RULED and executed at §1.-87/-88 and the default has been trend-ON since.\n');
frep('T = 200 inside coarse T_valid = 520; fine-partition Q59 caveat disclosed,\n');
frep('not adjudicated (§1.-84(5) — the wall redesign is the principal''s).\n\n');

allpass = true; void = false;

% ================================ the certified side (READ, two artefacts) =======
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
pintxt  = fileread(pinfile);

% components table rows (magnitudes, annualised 10y): MCE and HYBRID
tk = regexp(pintxt, '\n\s*MCE\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)', 'tokens', 'once');
assert(~isempty(tk), 'pf_monetary_irf: MCE components row not found in the pin file');
r1 = struct('lnC',str2double(tk{1}), 'lnIB',str2double(tk{2}), 'lnIH',str2double(tk{3}), 'i10y_ann',str2double(tk{4}));
tk = regexp(pintxt, '\n\s*HYBRID\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)', 'tokens', 'once');
assert(~isempty(tk), 'pf_monetary_irf: HYBRID components row not found in the pin file');
r2 = struct('lnC',str2double(tk{1}), 'lnIB',str2double(tk{2}), 'lnIH',str2double(tk{3}), 'i10y_ann',str2double(tk{4}));

% per-regime sections: u_gap, s_gap, yhat_au
sec1 = extractBetween(pintxt, '== full-MCE (REGIME=1) monetary ==', '== regime ordering'); sec1 = sec1{1};
sec2 = extractBetween(pintxt, '== HYBRID (REGIME=2) monetary ==',   '== full-MCE');       sec2 = sec2{1};
parse2 = @(txt, pat) str2double(regexp(txt, pat, 'tokens', 'once'));
v = regexp(sec1, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
r1.ugap = str2double(v{1}); r1.ugap_q = str2double(v{2});
v = regexp(sec1, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r1.sgap = str2double(v{1}); r1.sgap_q = str2double(v{2});
v = regexp(sec1, 'yhat_au trough ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r1.yhat = str2double(v{1}); r1.yhat_q = str2double(v{2});
v = regexp(sec2, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
r2.ugap = str2double(v{1}); r2.ugap_q = str2double(v{2});
v = regexp(sec2, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r2.sgap = str2double(v{1}); r2.sgap_q = str2double(v{2});
v = regexp(sec2, 'yhat_au trough ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r2.yhat = str2double(v{1}); r2.yhat_q = str2double(v{2});

% the SECOND certified artefact: full per-regime 200q paths (peak quarters + the CPI
% and GDP legs the pin's per-regime sections do not carry)
csvfile = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_i.csv');
assert(isfile(csvfile), 'pf_monetary_irf: certified standard-shock CSV not found');
Sall = readtable(csvfile);
cs = struct();
for rg = [1 2]
    Sr = Sall(Sall.regime == rg, :);
    for cc = {'gdp_pct','consumption_pct','business_investment_pct','dwelling_investment_pct', ...
              'cpi_inflation_qtr_pp','unemployment_gap_pp','real_exchange_rate_pct'}
        x = Sr.(cc{1});
        [~, ix] = max(abs(x));
        cs.(sprintf('r%d_%s', rg, cc{1})) = [x(ix), Sr.quarter(ix)];
    end
end

% cross-check: the two certified artefacts must agree on every shared R1/R2 peak.
% ⚠ RESTATED, NOT WIDENED, after this exhibit's first run (VOID): the first version also
% paired csv gdp_pct against the pin's yhat_au — a LEVEL deviation against a GAP, the
% §1.-49 object-mismatch class, and the control itself caught it at 6.09e-02. The GDP
% pair is not a shared object and is out of the check; csv gdp_pct is the certified GDP
% LEVEL comparator (object-matched to AUSPAC's 100·dlog AU_YER) and the pin's yhat
% gap is context. Eight genuinely shared pairs remain.
xpairs = [cs.r1_consumption_pct(1) - r1.lnC, cs.r1_business_investment_pct(1) - r1.lnIB, ...
          cs.r1_dwelling_investment_pct(1) - r1.lnIH, cs.r1_unemployment_gap_pp(1) - r1.ugap, ...
          cs.r2_consumption_pct(1) - r2.lnC, cs.r2_business_investment_pct(1) - r2.lnIB, ...
          cs.r2_dwelling_investment_pct(1) - r2.lnIH, cs.r2_unemployment_gap_pp(1) - r2.ugap];
xdev = max(abs(xpairs));
xok = xdev < 5e-4;
frep('CERTIFIED ll R1/R2, TWO independent artefacts, both READ:\n');
frep('  (a) auspac/ported/CURRENT_IRF_PINS.txt (mtime %s) — magnitudes\n', ...
     char(datetime(dir(pinfile).datenum,'ConvertFrom','datenum','Format','yyyy-MM-dd HH:mm:ss')));
frep('  (b) research/standard_shocks_2026-08-19/csv/eps_i.csv — full 200q per-regime paths\n');
frep('  CROSS-CHECK worst |pin - csv| over the eight shared R1+R2 peaks = %.2e (wall 5e-4) : %s\n', xdev, string(xok));
frep('    per-pair |diff|: %s\n', sprintf('%.1e ', abs(xpairs)));
frep('    (gdp_pct-vs-yhat_au excluded: level vs gap, not a shared object — restated after\n');
frep('    run 1, where the check fired on exactly that pair at 6.09e-02)\n\n');
if ~xok, allpass = false; end

frep('  pin yhat_au GAP troughs (context only; the GDP leg walls against csv gdp_pct):\n');
frep('    R1 %+.4f%% @Q%d | R2 %+.4f%% @Q%d\n', r1.yhat, r1.yhat_q, r2.yhat, r2.yhat_q);
frep('  certified R1 (full-MCE, WALLED):   ln_C %+.4f%% @Q%d | ln_IB %+.4f%% @Q%d | ln_IH %+.4f%% @Q%d\n', ...
     r1.lnC, cs.r1_consumption_pct(2), r1.lnIB, cs.r1_business_investment_pct(2), r1.lnIH, cs.r1_dwelling_investment_pct(2));
frep('    pi_au %+.4f %%/q @Q%d | u_gap %+.4f pp @Q%d | i_10y %+.4f pp ann | s_gap %+.4f%% @Q%d | gdp(csv) %+.4f%% @Q%d\n', ...
     cs.r1_cpi_inflation_qtr_pp(1), cs.r1_cpi_inflation_qtr_pp(2), r1.ugap, r1.ugap_q, r1.i10y_ann, ...
     r1.sgap, r1.sgap_q, cs.r1_gdp_pct(1), cs.r1_gdp_pct(2));
frep('  certified R2 (HYBRID, context):    ln_C %+.4f%% | ln_IB %+.4f%% | ln_IH %+.4f%% | pi_au %+.4f %%/q\n', ...
     r2.lnC, r2.lnIB, r2.lnIH, cs.r2_cpi_inflation_qtr_pp(1));
frep('    u_gap %+.4f pp | i_10y %+.4f pp ann | s_gap %+.4f%% | gdp(csv) %+.4f%%\n\n', ...
     r2.ugap, r2.i10y_ann, r2.sgap, cs.r2_gdp_pct(1));

% ================================ AUSPAC side (SOLVED) =========================
T = 200;
% backward reference sims run inside the setup, while the BACKWARD model is current in
% the globals (pf_exhibit_setup's ordering note) — the local function is at file end.
S = pf_exhibit_setup(T, @pf_mon_bw);
global M_ options_   % R10-P (§1.-319): options_.dynatol.f is set inside auspac_baseline (called
                     % from pf_exhibit_setup), read below for the Q1 ratchet's tolerance.
frep('SETUP (the §1.-85 configuration, via pf_exhibit_setup):\n');
frep('  BASELINE, READ from auspac_baseline and never typed: res_carry = ''%s'', res_window = %d,\n', ...
     S.bdesc.res_carry, S.bdesc.res_window);
frep('    res_decay = %.3g, trend %s, eff_regime %s, rest_g %s — the carry is INERT for the\n', ...
     S.bdesc.res_decay, string(S.bdesc.trend), S.bdesc.eff_regime, S.bdesc.rest_g);
frep('    eight legs below, which difference a shocked run against this same baseline.\n');
frep('  transform: %d PAC hosts, beta = %.4f (READ from model_object.json)\n', S.binfo.n_hosts, S.binfo.beta);
frep('  PESTAR derived ONCE at 2T = %d (fp %d iterations, last move %.1e), held fixed in\n', ...
     2*T, numel(S.fpPS), S.fpPS(end));
frep('  shocked AND unshocked runs (§1.-85 doctrine; per-run derivation measured 10x wrong)\n');
frep('  shock: +%.4f %%/q on res_AU_I_GAP at Q1 (pin convention, READ)\n\n', S.shock);

% no-shock and shocked PF solves at T, warm-started from the setup's seed
b0 = S.fullb; b0.guess = S.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S.a, b0);
b1 = S.fullb; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
[oo1, d1] = pf_solve_auspac(T, S.a, b1);
okB = d0.ok && d1.ok && d0.relres < 1e-10 && d1.relres < 1e-10;
frep('SOLVES (correctness legs, not parity):\n');
frep('  no-shock: converged %s, iter %g, relative residual %.3e (wall 1e-10) : %s\n', ...
     string(d0.ok), d0.iter, d0.relres, string(d0.relres < 1e-10));
frep('  shocked : converged %s, iter %g, relative residual %.3e (wall 1e-10) : %s\n', ...
     string(d1.ok), d1.iter, d1.relres, string(d1.relres < 1e-10));
if ~okB, void = true; end

% negative control — instance #3 of this control class in the PF harness (phase-2
% probe, blip probe, here): the shocked solve stopped at 3 Newton iterations must FAIL
% the relative wall, or the wall proves nothing. ⚠ RESTATED after run 1 (VOID): the
% first version warm-started the control from the converged no-shock path, and from
% there 3 iterations genuinely SUFFICE — the control converged to the same path
% (relative residual equal to the real solve's) and could not fire. A control that
% cannot fail proves nothing (§1.-56). COLD start, exactly phase-2's construction.
nc = S.fullb; nc.shock = true; nc.maxit = 3;
[~, dNC] = pf_solve_auspac(T, S.a, nc);
ncfired = dNC.relres >= 1e-10;
frep('  NEGATIVE CONTROL (maxit = 3): relative residual %.3e — the wall FIRES : %s\n\n', ...
     dNC.relres, string(ncfired));
if ~ncfired, void = true; end

% ================================ the eight legs =================================
mlP = S.mlP; W = 1:60;   % peak window Q1-60 (pre-registered)
gv  = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
lg  = @(nm) 100*(log(gv(nm, oo1)) - log(gv(nm, oo0)));
dg  = @(nm) gv(nm, oo1) - gv(nm, oo0);

irf = struct();
irf.C  = lg('AU_HH_COR');
ibs1 = gv('AU_IB_M', oo1) + gv('AU_IB_NM', oo1);
ibs0 = gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0);
irf.IB = 100*(log(ibs1) - log(ibs0));
irf.IH = lg('AU_IH');
lvlP   = lg('AU_PQ');
irf.PI = [lvlP(1); diff(lvlP)];
irf.U  = dg('AU_U_GAP');
irf.I10= dg('AU_I10Y_GAP');
irf.S  = dg('AU_S_GAP');
irf.Y  = lg('AU_YER');
irf.N  = lg('AU_N');

% backward consumption, the §1.-85 reference-ratio context (computed in pf_mon_bw)
irfBC = S.bw.irfC;
[pBC, qBC] = max(abs(irfBC(W))); pBC = irfBC(qBC);

legs = { ...
 % key   AUSPAC-irf  certified-R1-peak                cert-Q                              R2-peak   unit    signref
  'consumption',    irf.C,  r1.lnC,                 cs.r1_consumption_pct(2),           r2.lnC,   '%';
  'business inv',   irf.IB, r1.lnIB,                cs.r1_business_investment_pct(2),   r2.lnIB,  '%';
  'dwelling inv',   irf.IH, r1.lnIH,                cs.r1_dwelling_investment_pct(2),   r2.lnIH,  '%';
  'prices (pi)',    irf.PI, cs.r1_cpi_inflation_qtr_pp(1), cs.r1_cpi_inflation_qtr_pp(2), cs.r2_cpi_inflation_qtr_pp(1), '%/q';
  'unemployment',   irf.U,  r1.ugap,                r1.ugap_q,                          r2.ugap,  'pp';
  'term structure', 4*irf.I10, r1.i10y_ann,         NaN,                                r2.i10y_ann, 'pp ann';
  'exchange rate',  irf.S,  r1.sgap,                r1.sgap_q,                          r2.sgap,  '%';
  'GDP',            irf.Y,  cs.r1_gdp_pct(1),       cs.r1_gdp_pct(2),                   cs.r2_gdp_pct(1), '%'};

% ⭑⭑⭑ THE TWO TIERS, SINCE §1.-120 (the principal's ruling of 2026-08-23 on
% research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md, option C). Same ruling as parity
% 1's; the reasoning is written out there and not repeated. Here the split is two-way, because
% this exhibit's peak quarter was ALREADY reported-not-walled (§1.-86) — there was never a
% phase tier to demote.
%   TIER 1 STRUCTURAL   sign of every peak, fx_ok, employment falls.  BLOCKS.
%   TIER 3 MAGNITUDE    rel miss vs the RETAINED 5e-2 band.           COMPARATOR, NO FLAG.
% ⚠⚠ THE COST, STATED AT THE SITE: by the 2026-08-18 ruling's own test — does a gate script
% compute a pass/fail flag from it? — MAGNITUDE STOPS BEING A WALL. THIS EXHIBIT NO LONGER
% BLOCKS ON WHETHER THE AUSPAC'S FORWARD RESPONSES ARE THE RIGHT SIZE. What justifies it rather
% than merely explaining it is that every miss is attributed to belief-layer content MEASURED
% ABSENT AND PERMANENT (see the ATTRIBUTION block below), so a blocking magnitude wall tests
% the roadmap and not the model.
BAND_PF = 5e-2;   % the RETAINED reference band — still published, no longer a flag
t1_ok = true; t3_out = 0; t3_n = 0; t3_worst = 0; t3_worst_leg = '';
frep('--- THE EIGHT LEGS (peaks over Q1-60). TIER 1 = SIGN, BLOCKS. TIER 3 = rel miss against\n');
frep('    the RETAINED %.0e reference band, COMPARATOR ONLY since §1.-120 — the `band` column\n', BAND_PF);
frep('    is REPORTED and blocks NOTHING. Peak quarter reported, never walled. R2 context.\n');
frep('  %-15s %-22s %-20s %-9s %-6s %-6s %-10s\n', 'leg', 'auspac-PF peak', 'certified R1', 'rel miss', 'sign', 'band', 'vs R2 rel');
nmiss = 0;
for L = 1:size(legs,1)
    x = legs{L,2};
    [~, q] = max(abs(x(W)));
    pk = x(q);
    cr = legs{L,3}; cq = legs{L,4}; c2 = legs{L,5};
    rel  = abs(pk - cr) / abs(cr);
    rel2 = abs(pk - c2) / abs(c2);
    [sok, sc_pf] = sign_wall(pk, cr);
    if ~sc_pf, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', cr, negl_floor()); end

    wok  = sok && rel < BAND_PF;          % REPORTED only since §1.-120
    if ~wok, nmiss = nmiss + 1; end
    if ~sok, t1_ok = false; end           % TIER 1 STRUCTURAL: the sign leg still BLOCKS
    t3_n = t3_n + 1;
    if ~(rel < BAND_PF), t3_out = t3_out + 1; end
    if rel/BAND_PF > t3_worst, t3_worst = rel/BAND_PF; t3_worst_leg = legs{L,1}; end
    if isnan(cq)
        frep('  %-15s %+9.4f %-4s @Q%-3d    %+9.4f       %9.4f %-6s %-6s %8.4f\n', ...
             legs{L,1}, pk, legs{L,6}, q, cr, rel, string(sok), string(wok), rel2);
    else
        frep('  %-15s %+9.4f %-4s @Q%-3d    %+9.4f @Q%-4d %9.4f %-6s %-6s %8.4f\n', ...
             legs{L,1}, pk, legs{L,6}, q, cr, cq, rel, string(sok), string(wok), rel2);
    end
    if ~sok, allpass = false; end   % TIER 1 only. `wok` folds in the magnitude band and is
                                    % REPORTED, not enforced — that is the ruled demotion.
end
frep('\n');

% fx_ok, production's own sign leg, on the PF path
fx = irf.S(1:12);
[~, qs] = max(abs(irf.S(W)));
% R10-P §1.-319: a Q1-ONLY relaxation of AUSPAC's own wall to production's window form
% (check_bk_var.m:180, 4d184af1); Q2–Q12 strict; auspac_s_peak<0 load-bearing (here irf.S(qs)<0,
% the PF analogue); AUSPAC carries NO fx_phase ratchet (candidate row 4a-B8).
% [superseded 2026-09-05, R10-P] old predicate, kept below as a printed diagnostic, never
% gating again:
%   fx_ok = all(fx <= 0) && irf.S(qs) < 0;
FX_WIN = 12;                                     % production's window, check_bk_var.m:170
[~, fx_tq] = min(irf.S);                         % trough quarter over the whole path (production's fx_tq idiom)
pos = find(fx > 0);
fx_strict = all(fx <= 0);                        % the OLD predicate -- PRINTED, never gating again
fx_ok = (min(fx) < 0) && (mean(fx) < 0) && (fx_tq <= FX_WIN) && (irf.S(qs) < 0) && ...
        (isempty(pos) || isequal(pos, 1));
frep('WALL fx_ok — the AUD APPRECIATES on a tightening over Q1-12 in the FORWARD regime\n');
frep('  (s_gap <= 0 throughout, peak negative): %s   [path Q1/Q2/Q4/Q8/Q12 = %+.4f/%+.4f/%+.4f/%+.4f/%+.4f]\n', ...
     string(fx_ok), irf.S(1), irf.S(2), irf.S(4), irf.S(8), irf.S(12));
frep('  fx_ok (R10-P §1.-319: production''s window form + irf.S(qs)<0 + positives confined\n');
frep('  to Q1) : %s\n', string(fx_ok));
frep('  strict all(fx<=0) [diagnostic, not gating] : %s ; fx(1) = %+.3e ;\n', string(fx_strict), fx(1));
m1_report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm1_prestage_report_RUN6.txt');
m1_txt = fileread(m1_report);
tokm1 = regexp(m1_txt, 's_gap path Q1\.\.Q4 = ([-+0-9.eE]+)', 'tokens', 'once');
assert(~isempty(tokm1), 'pf_monetary_irf: production Q1 s_gap not found in m1_prestage_report_RUN6.txt');
prod_s_q1 = str2double(tokm1{1});
frep('  production s_gap(Q1) REGIME=0 = %+.3e (M1 run 6, research/ecb_ladder_2026-09-02/\n', prod_s_q1);
frep('  m1_prestage_report_RUN6.txt)\n');
frep('  pos quarters in Q1..Q12 = [%s]\n', num2str(pos(:)'));
tol = 2*options_.dynatol.f;                      % READ from the solver, never typed
% ⚖ R49 (2026-09-13, §1.-409): the two disclosure flags, declared before either pin block can set
% them. Neither enters fx_ok or TIER 1; both are printed in the token.
fx_q1_pin_breach = false; fx_phase_pin_breach = false;
pinfile_q1 = fullfile(root, 'aux', 'fx_q1_pos_pin.txt');
if ~isfile(pinfile_q1)
    pfh = fopen(pinfile_q1, 'w');
    fprintf(pfh, ['# fx_q1_pos_pin.txt -- R10-P (register §1.-319) ratchet on AUSPAC''s Q1 FX\n' ...
                  '# positive dust, monetary_irf.m''s R0 leg and pf_monetary_irf.m''s PF leg.\n' ...
                  '# Ratchet: the value may not GROW past pinned+tol. Shrink -> RE-PIN candidate\n' ...
                  '# (printed, never auto-rewritten -- adjudicate, then re-pin).\n' ...
                  '# Production s_gap(Q1) on eps_i, REGIME=0 (M1 run 6): +3.735e-05.\n' ...
                  '# Format: regime | auspac_q1_value | tol | production_q1_value\n']);
    fprintf(pfh, 'PF | %.12e | %.3e | %.6e\n', fx(1), tol, prod_s_q1);
    fclose(pfh);
    frep('FX_Q1_POS_PIN: WRITTEN (first pin) -- fx(1) = %+.6e, tol = %.3e\n', fx(1), tol);
else
    pintxt = fileread(pinfile_q1);
    % ⚠ FIX (L34A defect): the naive regexp matched a `PF |` token INSIDE a `#`-prefixed
    % HISTORY comment line (e.g. after a stage superseded the live row and left the old value
    % behind as a restated comment, per this repo's [superseded] convention) and read a STALE
    % pin as if it were live. Strip comment/blank lines FIRST, then parse only what remains.
    raw_lines = strsplit(pintxt, sprintf('\n'));
    is_comment = ~cellfun('isempty', regexp(raw_lines, '^\s*(#|$)', 'once'));
    live_lines = raw_lines(~is_comment);
    live_txt = strjoin(live_lines, sprintf('\n'));
    row_hits = regexp(live_lines, '^\s*\w+\s*\|', 'once');
    frep('FX_Q1_POS_PIN reader: %d comment lines skipped, live rows found = %d\n', ...
         sum(is_comment), sum(~cellfun('isempty', row_hits)));
    tokp = regexp(live_txt, 'PF \| ([-+0-9.eE]+) \| ([-+0-9.eE]+)', 'tokens', 'once');
    if isempty(tokp)
        pfh = fopen(pinfile_q1, 'a');
        fprintf(pfh, 'PF | %.12e | %.3e | %.6e\n', fx(1), tol, prod_s_q1);
        fclose(pfh);
        frep('FX_Q1_POS_PIN: WRITTEN (first PF pin, appended) -- fx(1) = %+.6e, tol = %.3e\n', fx(1), tol);
    else
        pinned = str2double(tokp{1}); pintol = str2double(tokp{2});
        if fx(1) > pinned + pintol
            % ⚖ ROW 3.2 (R25, §1.-385): the ruled verb, exactly as in monetary_irf.m's R0 leg.
            [q1_ruled, ~, q1_ruled_note] = repin_ruled_row(pinfile_q1, 'PF', fx(1), 'pf_monetary_irf.m');
            if q1_ruled
                frep('FX_Q1_POS_PIN: BREACHED -- fx(1) = %+.6e > pinned %+.6e + tol %.3e (RE-PINNED UNDER A RULING; this ratchet does not set fx_ok false)\n', ...
                     fx(1), pinned, pintol);
            else
                % ⚖ R49 (2026-09-13, §1.-409): DISCLOSURE, NOT A KILL — see monetary_irf.m's note.
                % Same comparison, same tolerance, same printed result; only the CLASS changed.
                fx_q1_pin_breach = true;
                frep('FX_Q1_POS_PIN: BREACHED -- fx(1) = %+.6e > pinned %+.6e + tol %.3e (R49: DISCLOSURE, does NOT set fx_ok false)\n', ...
                     fx(1), pinned, pintol);
            end
            frep('   %s\n', q1_ruled_note);
        elseif fx(1) < pinned - pintol
            frep('FX_Q1_POS_PIN: RE-PIN candidate -- fx(1) = %+.6e < pinned %+.6e (shrunk; not rewritten)\n', ...
                 fx(1), pinned);
        else
            frep('FX_Q1_POS_PIN: HOLDS -- fx(1) = %+.6e within pinned %+.6e +/- tol %.3e\n', ...
                 fx(1), pinned, pintol);
        end
    end
end
% ROW 4a-B8 (register §1.-326): port production's fx_phase_ok |hump|/|trough| ratchet
% (check_bk_var.m:173-181) to AUSPAC's PF parity leg, pinned at the AUSPAC'S OWN measured
% ratio. hump = max and trough = min OVER THE WHOLE irf.S (T=200) -- NOT the Q1-12 window,
% which belongs to fx_ok, not this ratchet. fx_ratio is dimensionless -- no unit-class
% bridge needed.
[fxp_trough, fxp_tq] = min(irf.S); [fxp_hump, fxp_hq] = max(irf.S);
fxp_ratio = max(fxp_hump, 0) / max(abs(fxp_trough), eps);
frep('  fx_phase full path irf.S(1:%d) = [%s]\n', numel(irf.S), sprintf('%.6e ', irf.S));
FX_PHASE_TOL = 0.02;  % PORT, typed from check_bk_var.m:176 -- production's own tolerance
% Disclosed exposure (§1 E2): PF's Q61-200 is terminal-condition tail, so a hump there
% would be pinned as if structural. THE GATE IS ON THE FULL PATH (fidelity to production's
% own definition); the pre-registered window W=1:60 is recomputed and printed BESIDE it,
% never gating.
[fxpw_trough, ~] = min(irf.S(W)); [fxpw_hump, ~] = max(irf.S(W));
fxp_ratio_w = max(fxpw_hump, 0) / max(abs(fxpw_trough), eps);
% C5 self-test (printed, NEVER gates): a synthetic path with hump = 1.05 x |trough| must
% return FALSE against both a 0-pin and production's own 0.929477 pin -- if it returns
% true the instrument is wrong (STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §3 C5).
fxp_test_path = [-1 -0.5 1.05];
fxp_test_hump = max(max(fxp_test_path), 0); fxp_test_trough = max(abs(min(fxp_test_path)), eps);
fxp_test_ratio = fxp_test_hump / fxp_test_trough;
frep('  C5 self-test [-1 -0.5 1.05] -> ratio %.6f ; vs 0-pin: %s ; vs 0.929477-pin: %s\n', ...
     fxp_test_ratio, string(fxp_test_ratio <= 0 + FX_PHASE_TOL), ...
     string(fxp_test_ratio <= 0.929477 + FX_PHASE_TOL));
fxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');
if ~isfile(fxp_pinfile)
    phh = fopen(fxp_pinfile, 'w');
    fprintf(phh, ['# fx_phase_pin.txt -- ladder row 4a-B8 (register §1.-326) ratchet on AUSPAC''s\n' ...
                  '# |hump|/|trough| FX PHASE ratio, ported from production''s fx_phase_ok\n' ...
                  '# (check_bk_var.m:173-181, check_bk.m:118-137). See the file header written by\n' ...
                  '# apply_4a_b8_fx_phase.py for the full provenance.\n' ...
                  '# Format: regime | auspac_ratio | tol | production_ratio\n']);
    fprintf(phh, 'PF | %.12e | %.3e | %.6e\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
    fclose(phh);
    fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
    frep('FX_PHASE_PIN: WRITTEN (first pin) -- fxp_ratio = %.6f, tol = %.3e\n', fxp_ratio, FX_PHASE_TOL);
else
    phtxt = fileread(fxp_pinfile);
    ph_raw = strsplit(phtxt, sprintf('\n'));
    ph_is_comment = ~cellfun('isempty', regexp(ph_raw, '^\s*(#|$)', 'once'));
    ph_live_lines = ph_raw(~ph_is_comment);
    ph_live_lines = ph_live_lines(~cellfun(@(l) isempty(strtrim(l)), ph_live_lines));   % [docs-step fix, §1.-326/adj(C4)]: strsplit's trailing empty element matches neither '#' nor '$' in MATLAB regexp and was counted as a live row
    frep('FX_PHASE_PIN reader: %d comment lines skipped, live rows found = %d\n', ...
         sum(ph_is_comment), numel(ph_live_lines));
    ph_is_pf = cellfun(@(l) startsWith(strtrim(l), 'PF '), ph_live_lines);
    assert(sum(ph_is_pf) <= 1, 'fx_phase_pin.txt: %d live PF rows -- a re-pin must REPLACE, never append', sum(ph_is_pf));
    ph_row = '';
    ph_matches = ph_live_lines(ph_is_pf);
    if ~isempty(ph_matches), ph_row = ph_matches{1}; end
    if isempty(ph_row)
        phh = fopen(fxp_pinfile, 'a');
        fprintf(phh, 'PF | %.12e | %.3e | %.6e\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
        fclose(phh);
        fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
        frep('FX_PHASE_PIN: WRITTEN (first PF pin, appended) -- fxp_ratio = %.6f, tol = %.3e\n', ...
             fxp_ratio, FX_PHASE_TOL);
    else
        phtok = strsplit(ph_row, '|');
        assert(numel(phtok) == 4, 'fx_phase_pin.txt: PF row must have exactly 4 fields, got %d', numel(phtok));
        fxp_pinned = str2double(phtok{2}); fxp_pintol = str2double(phtok{3});
        if fxp_ratio > fxp_pinned + fxp_pintol
            fx_phase_ok = true;           % R49a (§1.-414): the verdict is TRUE on a breach -- apply_R49 REMOVED this
            fx_phase_pin_breach = true;   % ⚖ R49 (§1.-409): DISCLOSURE, not a kill
            frep('FX_PHASE_PIN: BREACHED -- fxp_ratio = %.6f > pinned %.6f + tol %.3e (R49: DISCLOSURE, does NOT set fx_phase_ok false)\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        elseif fxp_ratio < fxp_pinned - fxp_pintol
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: RE-PIN candidate -- fxp_ratio = %.6f < pinned %.6f (shrunk; not rewritten)\n', ...
                 fxp_ratio, fxp_pinned);
        else
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: HOLDS -- fxp_ratio = %.6f within pinned %.6f +/- tol %.3e\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        end
    end
end
frep('  fx_phase hump          = %+.6f %% @Q%d\n', fxp_hump, fxp_hq);
frep('  fx_phase trough        = %+.6f %% @Q%d\n', fxp_trough, fxp_tq);
frep('  fx_phase ratio (full T=200, GATES)   = %.6f\n', fxp_ratio);
frep('  fx_phase ratio (W=1:60, printed only, does NOT gate) = %.6f\n', fxp_ratio_w);
frep('  fx_phase pin           = %.6f (tol %.3e)\n', fxp_pinned, fxp_pintol);
frep('  fx_phase verdict       = %s\n', string(fx_phase_ok));
fxpw_verdict = (fxp_ratio_w <= fxp_pinned + fxp_pintol);
if fxpw_verdict ~= fx_phase_ok
    frep('  DISCLOSURE: full-path verdict (%s) and W=1:60 verdict (%s) DIFFER -- adjudication\n', ...
         string(fx_phase_ok), string(fxpw_verdict));
    frep('  item, ruling R18 (STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §1 E2)\n');
end
frep('  production ratios: R0 0.929477 / R2 0.769819 / R1 0.371863 (check_bk_var.m:175, check_bk.m:119)\n');
% ⚖ R49 (2026-09-13, §1.-409): see monetary_irf.m's note. The SIGN/WINDOW leg blocks; the two
% self-referential pins disclose.
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL (the SIGN leg)
frep('\n⚖ R49 DISCLOSURE RATCHETS (computed and printed exactly as before; NEVER gating):\n');
frep('   FX_Q1_POS_PIN breach = %s ; FX_PHASE_PIN breach = %s\n', ...
     string(fx_q1_pin_breach), string(fx_phase_pin_breach));

% employment: certified magnitude UNAVAILABLE (the parity-1 registry gap, unchanged)
[~, qn] = max(abs(irf.N(W)));
frep('employment (AU_N): peak %+.4f%% @Q%d — certified ln_N under eps_i is ABSENT from both\n', irf.N(qn), qn);
frep('  artefacts (parity-1 registry gap, unchanged); sign leg: employment FALLS : %s\n\n', string(irf.N(qn) < 0));
if ~(irf.N(qn) < 0), allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL

% ================================ context and attribution ========================
[pC, qC] = max(abs(irf.C(W))); pC = irf.C(qC);
frep('--- CONTEXT: the forward/backward ratio (the rule''s pre-stated open question) ---\n');
frep('  auspac backward (R0) consumption peak  %+.4f%% @Q%d\n', pBC, qBC);
frep('  auspac forward  (PF) consumption peak  %+.4f%% @Q%d\n', pC, qC);
frep('  ratio forward/backward               %.4f  (§1.-85 reference ratio 0.374, measured\n', abs(pC)/max(abs(pBC),eps));
frep('    there at the probe''s own horizons; recomputed here, never quoted)\n');
frep('  ll R1/R0 consumption ratio           %.4f  (pin components: %+.4f / -0.7276)\n\n', ...
     abs(r1.lnC)/0.7276, r1.lnC);

% ⚠⚠⚠ THIS BLOCK CARRIED TWO CLAIMS THAT WENT FALSE AND THAT BEAR DIRECTLY ON THE STAGE-6
% WALL RATIFICATION — corrected at §1.-119, driver §3(1). They are the worst of the pass, not
% because they were the largest but because THIS is the evidence the principal reads when
% ratifying the 5e-2 wall, and both told them the misses were temporary.
%   (i) "These close at stage 3 (the belief-layer STATE port) ... it is the measured
%       pre-stage-3 record." STAGE 3 IS CLOSED (§1.-100: all six production PAC blocks read
%       and adjudicated, the block rollout COMPLETE) AND THE MISSES DID NOT CLOSE. They
%       narrowed: consumption's AUSPAC-PF leg went 37.4 -> 46.1 % of certified (§1.-95) and its
%       backward leg 71.55 -> 84.79 % — real, measured, and still an order outside the wall.
%   (ii) "Business investment additionally has no term-structure channel into its target."
%       FALSE, and corrected in the very parity-1 report this sentence cites as its source —
%       §1.-97 measured the chain AU_I_GAP -> AU_I10Y_GAP -> AU_RKB_GAP -> the target LIVE at
%       every link, with the user-cost component carrying ~14 % of AU_IB_NM's peak and the
%       §1.-78 demand accelerator the other ~87 %. It is a channel-STRENGTH result (the §1.-79
%       D2 debt), NOT a target-CONTENT gap. Check T is blind to it: the phrase names no AU_*
%       variable inside its window, which is that guard's own stated limit.
frep('--- ATTRIBUTION (per-block, per the pre-registered rule) ---\n');
frep('The walled misses (if any above) sit on the SAME absent layer parity 1 attributed:\n');
frep('AUSPAC''s belief companions are 2-4-state reduced fits against production''s 23-24\n');
frep('state gap-space VARs. yh_ratio_hat alone is 54.6%% of production''s consumption\n');
frep('expectation and has no auspac state (§1.-72, unchanged) — under MCE that content is\n');
frep('endogenized through the m=1 recursion on AUSPAC''s OWN composite target, so what\n');
frep('the forward regime recovers is bounded by what the target carries.\n');
frep('⛔⛔ AND STAGE 3 IS CLOSED (§1.-100), SO THIS IS NO LONGER A PRE-STAGE-3 RECORD AND THE\n');
frep('MISSES ARE NOT WAITING ON A PORT. [superseded] this block read "Business investment\n');
frep('additionally has no term-structure channel into its target (parity-1 attribution,\n');
frep('unchanged). These close at stage 3 (the belief-layer STATE port), which is exactly what\n');
frep('this exhibit feeds: it is the measured pre-stage-3 record." BOTH CLAUSES ARE FALSE NOW:\n');
frep('  - the term-structure clause was already false when written — §1.-97 measured the chain\n');
frep('    AU_I_GAP -> AU_I10Y_GAP -> AU_RKB_GAP -> the target LIVE at every link, the user-cost\n');
frep('    component at ~14%% of AU_IB_NM''s peak against the demand accelerator''s ~87%%. The\n');
frep('    business-investment miss is a channel-STRENGTH result (the §1.-79 D2 weak-rate debt),\n');
frep('    NOT a target-CONTENT gap, and parity-1''s own report says so.\n');
frep('  - the port DID run and the misses DID NOT close. Consumption narrowed (auspac-PF 37.4 ->\n');
frep('    46.1%% of certified, backward 71.55 -> 84.79%%) and stayed an order outside the wall.\n');
frep('⚠ WHAT REMAINS ABSENT IS NOW LARGELY PERMANENT, WHICH IS THE FACT THE STAGE-6 WALL\n');
frep('RATIFICATION TURNS ON: yh_ratio_hat has no auspac state and no constructible one; ih''s\n');
frep('a_ih_ph/a_ih_pnew want a house-price index and an IH deflator that do not exist (§1.-96);\n');
frep('n_nm''s population leg was KILLED at K7 on a perceived persistence of 0.9863, above the\n');
frep('MEASURED kind-ll ceiling (§1.-99); exports'' w_x_res/w_x_ag are 61.6%% of that block''s\n');
frep('weight and unconstructible (§1.-100). A wall these legs are expected to reach is a wall\n');
frep('waiting on work that is not scheduled, and that is a ruling, not a measurement.\n');
frep('FORM CHANGE: none identifiable in this leg beyond the §1.-85 horizon disclosure —\n');
frep('the transform is production''s own recursion, verified bit-identical in form.\n\n');

frep('EXIT READING: a red leg here is a stage-1 FINDING that feeds stages 2/5 (roadmap\n');
frep('exit criterion) — the exhibit is measured, pre-registered, disclosed; not a blocker.\n\n');

% ⛔ THE TOKEN MUST CARRY THE DEMOTION, NEVER HIDE IT (rule P25 clause K3). A bare
% "ALL WALLS PASS" here after eight legs stopped being tested would be the §1.-56 failure in
% its purest form — the headline getting GREENER because the test was removed. Every token
% below names the tier-3 count.
frep('--- THE TWO TIERS, SINCE §1.-120 ---\n');
frep('  TIER 1 STRUCTURAL (BLOCKS): sign on all 8 legs, fx_ok, employment falls : %s\n', string(t1_ok));
frep('  TIER 3 MAGNITUDE (COMPARATOR, NO FLAG): %d of %d legs outside the %.0e reference band;\n', t3_out, t3_n, BAND_PF);
frep('    worst %s at %.0fx the band. ⚠⚠ THIS EXHIBIT NO LONGER BLOCKS ON WHETHER THE AUSPAC''S\n', t3_worst_leg, t3_worst);
frep('    FORWARD RESPONSES ARE THE RIGHT SIZE. Disclosed here, at every read.\n\n');
if void
    frep('PF PARITY (§6.2 monetary, auspac-PF vs ll-R1): VOID — a correctness leg failed or\n');
    frep('the negative control did not fire; nothing is adjudicated from this run\n');
elseif allpass
    frep('PF PARITY (§6.2 monetary, auspac-PF vs ll-R1): TIER 1 STRUCTURAL WALLS PASS; %d of %d\n', t3_out, t3_n);
    frep('  TIER-3 COMPARATORS OUTSIDE BAND — MEASURED, ATTRIBUTED, NOT WALLED\n');
else
    frep('PF PARITY (§6.2 monetary, auspac-PF vs ll-R1): TIER 1 STRUCTURAL MISS — a SIGN or\n');
    frep('  DIRECTION leg failed, which is a REGRESSION (%d of 8 legs also outside the band)\n', nmiss);
end
fclose(fid);
fprintf('pf_monetary_irf: report written to %s\n', report);
type(report);

% ---- local: the backward reference, run by pf_exhibit_setup while the backward
% model is current in the globals ---------------------------------------------------
function bw = pf_mon_bw(S)
Tb = S.T;
simB0 = auspac_simul_bw(S.init, Tb, S.innov0(S.last+1:S.last+Tb), [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first
X1 = S.innov0(S.last+1:S.last+Tb).data;
X1(1, [S.ishk(:); S.ibs(:)]') = X1(1, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: + the belief partner
simB1 = auspac_simul_bw(S.init, Tb, dseries(X1, S.last+1, S.exon), [2 9 0]);   % ROW SB
bw = struct();
bw.irfC = 100*(log(simB1.AU_HH_COR(S.last+1:S.last+Tb).data) - ...
               log(simB0.AU_HH_COR(S.last+1:S.last+Tb).data));
end
