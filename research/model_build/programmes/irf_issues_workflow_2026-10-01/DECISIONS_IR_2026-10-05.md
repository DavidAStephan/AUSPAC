<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-05, BEFORE any IR0.4 re-verification or IR1 measurement -->
# Decisions R160–R163 (phase IR0.6, R-IR1..R-IR4), taken by the principal on 2026-10-05

Taken with AskUserQuestion at the start of the session, before any IR0.4 re-verification number or any IR1 measurement existed. Each
answer is quoted verbatim; each is the recommended option of `WORKFLOW_IRF_ISSUES.md` §2 IR0.6. The decision rules below are fixed
ahead of the measurements they govern (memory `feedback_delegation_cannot_rejudge_results`).

**R160 (R-IR1, instrument scope).** Question: may the comparator probe's conditioning change (C1 release the nominal FX pin, C2 hold the
fiscal rule, C3 re-size shocks to the papers' normalisation) and the 47 overlays be regenerated? Answer: **"Yes (Recommended)"**.
- IR1 changes `research/comparators/comparator_overlays_2026-09-29/` only (probe, map, summariser, overlay drawer, README), never `dd_twin/`.
- The L169A as-is outputs are kept (`auspac_ddform_L169A_asis.csv`, `overlays_L169A_asis/`) so every change is diffable.
- No model number changes; IR1 rows end RULED (instrument).

**R161 (R-IR2, the convention for "held" exchange rates, C1).** Answer: **"(c) Both, one cycle (Recommended)"**.
- For one comparator cycle (IR1.7) every nominal-held arm is run twice: (a) the nominal rate pinned over the paper's stated hold window
  only, released afterwards so `res_AU_S_GAP` follows its own law; (b) today's full-horizon pin, its real-gap build-up disclosed.
- Both are drawn side by side. The choice between (a) and (b) for later cycles is put to the principal after IR1.7, with the measured
  difference (it is not pre-judged here).

**R162 (R-IR3, priorities).** Answer: **"Confirm A→B→C→D→E (Recommended)"**.
- IR4 (data and tool defects) before any behavioural fix; then cluster A nominal → B labour → C real persistence → D open economy and
  energy → E accounting and data.

**R163 (R-IR4, the purpose bar for "wrong sign" findings, M1 and M5).** Answer: **"Yes (Recommended)"**.
- A fix for M1 or M5 lands only if the sign is restored on the target arm in **every** regime (R0, HY, MCE) **and** no class-table D3
  cell flips (D3 unchanged).
- Magnitudes are not a landing criterion: they are disclosed, never tuned (bands are warnings).
- The row-specific target statistic (which variable, which horizons) is fixed at the cluster's IR3 ruling, before the build, and
  calibrated on its control arm; R163 is the floor every such rule must meet.

---

# Decisions R164–R165 (after IR1.7), taken by the principal on 2026-10-06

Taken with AskUserQuestion after the IR1.7 re-score existed (`evidence/ir1/rescore.md`): R161 deferred this choice to that point by
design, so it is a choice on a new measurement, not a re-judgement of a fixed rule. Both answers are the recommended option.

**R164 (R161's follow-up, the nominal-hold convention from the next cycle on).** Answer: **"(a) window, drop (b) (Recommended)"**.
- The window-held arm (`_neerw`: nominal rate held over the paper's window, then released) is the comparator's nominal-held line; the
  100-quarter `_neer` arms are retired from the run (`run_rerun_ir1.sh` schedules no N batches unless `IR1_WITH_NEER=1`); real-held
  stays dotted. Applied the same day to `overlay_irfs.py`, `summarise_overlays.py`, `SUMMARY_peaks.md` and `overlays/`. The IR1 cycle's
  side-by-side numbers stay in `evidence/ir1/rescore_numbers.md`.

**R165 (M19's classification).** Answer: **"Open IR2.D5, measure only (Recommended)"**.
- New row IR2.D5 (cluster D): which real exchange rate should exports read (the gap state `AU_S_GAP` or the price-deflated rate), and
  does any production scenario path (the scenario tool's FX legs, DISCLOSURES line 14) reach the regime where they diverge? Measure
  only; nothing is built until IR3.D rules.

---

# Decisions R166–R169 (IR3.A, cluster A), taken by the principal on 2026-10-06

Taken with AskUserQuestion on the IR2 cluster-A memos (`evidence/ir2/{A1A2,A3,A4,A5}/ROW_*.md`, register §1.-720), before any cluster-A
build. All four are the recommended option.

**R166 (M1, M2): "Disclose both (Recommended)".** No build. DISCLOSURES gains (at IR10.4, numbers re-read from the record then): a
permanent supply shock's price level returns to the inflation-target path, so CPI inflation turns positive after the first year (R0
+0.21 @7 at the papers' sizing); a tightening's price level round-trips (+0.09 @30, R0). Both are the price host's anchor to the
target-path price level (§1.-491, R85), inherited from the reference; neither reopens those rulings.

**R167 (M3): "Disclose (Recommended)".** No build. DISCLOSURES: the forward-regime AUD response to +100 bp (+0.27 impact, +0.62 peak, MCE;
the UIP loading is the reference's calibrated-disclosed 0.0185), and the nominal rate's late PPP-driven drift while the real gap stays
appreciated. `alpha_s_uip` (ll 1.-61) and the reverted `alpha_s_rlong` port (§1.-417) stay as they are.

**R168 (M16): "Disclose (Recommended)".** No build. DISCLOSURES: the rule reads last quarter's inflation and unemployment gaps (the
reference's MARTIN convention), so it does not move in the impact quarter of a non-rate shock.

**R169 (M11 / C8): "Fix C8 + check + disclose (Recommended)".** (1) Comparator instrument (research-side, no model change): on rule-off
rate-hold arms the belief partner `res_bs_i_gap` receives the OPEN-LOOP path through its own AR law instead of a 1:1 copy, and the
affected arms are re-run in every regime; this departs from R132/R149's 1:1 mirror for held paths in the COMPARATOR only. (2) Check the
scenario tool's exposure (its rate legs run with the rule on). (3) Disclose the R0 10-year's impact zero and late sign flip as the
insulated belief VAR's properties (the closed item stated, not reopened). Ledger rows IR5.1 (C8 fix) and IR5.2 (scenario check).

---

# Decisions R170–R171 (IR3.B, cluster B), taken by the principal on 2026-10-06

On the cluster-B memos (`evidence/ir2/{B1,B2}/ROW_*.md`, register §1.-722); both the recommended option.

**R170 (M7): "Disclose (Recommended)".** No build. DISCLOSURES line 16 (FX-only today) is replaced at IR10.4 by one line covering every
shock: the second, opposite unemployment lobe (second/first 0.4–1.1, R0) is the real wage swinging the other way in the second phase,
read by the hiring target through the CES real-wage leg (N1.14b), amplified on some arms by LB1. N1.14b / R79 / R92 / R153 untouched.

**R171 (F1): "Disclose + scope (b) (Recommended)".** (1) DISCLOSURES: the first-year unemployment forecast moves in the direction that
closes the launch distance between market employment and its target (0.5 per quarter), historically mostly a dive. (2) Ledger row IR6.1:
SCOPE a forecasting-mode launch convention that carries the employment target's launch add-factor so D_n = 0 at launch (BL1b's tgtshift
pattern). It touches R74/R145; it must be shown inert on IRFs (deviations) and re-scored on the T0 tier (reporting only), and it returns
to the principal before anything lands. Under R162 it runs after the IR4 data/tool rows.

---

# Decisions R172–R173 (IR3.C, cluster C), taken by the principal on 2026-10-06

On the cluster-C memos (`evidence/ir2/{C1,C2,C3}/ROW_*.md`, register §1.-723); both the recommended option.

**R172 (M6, M10, M15): "Disclose all three (Recommended)".** No build. At IR10.4: DISCLOSURES line 7 extended to sustained G (the N4.1
class, with the slow capital crowd-out strongest in HY); a line for M10 (MCE business investment falls before an announced hike because the
user cost reads the forward 10-year; ≈ 1.8× the paper's own MCE line); a line for M15 (transitory capital crowd-out lowers potential after a
demand shock). M6's monetary plateau is already DISCLOSURES line 13 (§1.-613).

**R173 (M17): "Disclose (Recommended)".** No build. DISCLOSURES: a debt-financed G expansion lowers the consumption anchor at once by G's
non-market content (`AU_HH_YPOT` nets `w_nm_g·AU_G`, inherited from the reference's tax-financed-output netting); with the rate held,
consumption falls (−0.26 % at 16 q, R0).

---

# Decisions R174–R176 (IR3.D, cluster D), taken by the principal on 2026-10-06

On the cluster-D memos (`evidence/ir2/{D1..D5}/ROW_*.md`, register §1.-724); all the recommended option.

**R174 (M5, M9): "Disclose + scope fix (Recommended)".** DISCLOSURES at IR10.4 (line 11 extended): with the nominal rate held, real rates
read headline inflation, so an imported-fuel rise raises consumption and dwelling investment; no import real-income channel exists. Ledger
row **IR8.1** scopes the fix: real rates on UNDERLYING inflation (the anchor or core CPI) in the consumption target and house-price growth,
AND an import-price real-income channel symmetric with the trading gain (MW2.2's candidate (c)). Fixed in advance (R163): a build lands only
if consumption's sign on `oil_10pct_8q_ruleoff` is restored in R0, HY and MCE and no class-table D3 cell flips; the commodity-EXPORT control
keeps its sign. The row returns to the principal with measurements before any build; R155's semi-elasticity and `alpha_c_r = 0` untouched.

**R175 (M19): "Disclose (Recommended)".** DISCLOSURES line 14 extended: a conditioned real-gap path is the model's gap state; the price-
deflated real exchange rate decays back within the window (+10 held 16 q → +2.2 by Q15) while exports respond to the state. No build.

**R176 (M4, M8): "Disclose both (Recommended)".** DISCLOSURES lines: the FX law has no long-rate leg, so term-premium shocks barely move
the AUD (the reference's `alpha_s_rlong` port reverted, §1.-417); world demand moves exports only from the quarter after (inherited timing;
the contemporaneous coefficient was insignificant). No build.

---

# Decisions R177–R179 (IR3.E, cluster E), taken by the principal on 2026-10-06

On the cluster-E memos (`evidence/ir2/{E1..E5}/ROW_*.md`, register §1.-725).

**R177 (M12, M13): "Disclose both (Recommended)".** No build. DISCLOSURES at IR10.4: a VA-price rise passes 0.27 to the GDP deflator on
impact and 0.41 after, with the nominal statistical discrepancy absorbing about half the nominal VA rise on impact (M12); fiscal-arm h0/h1
jumps are a deflator composition effect plus the wage-bill and G-netting legs (M13).

**R178 (F4, F3): "Disclose both for now"** — NOT the recommended option ("Fix F4, then F3"); recorded as the principal's choice. No data
change in this programme: IR4.1 (the AU_IG key fix) and IR4.4 (the AU_REST_DEM launch rule) close RULED, not built. DISCLOSURES at IR10.4:
the record's public-investment series is one quarter late (dbase 2026Q2 = ABS March 2026; fix designed: `igk − 1` in `build_dbase.m`,
local, inert for every other caller — `evidence/ir2/E3`), and a launch at a non-positive `AU_REST_DEM` fails (2019Q2–2020Q2 on the record
data; options (a)–(c) in `evidence/ir2/E4`). R162's "IR4 data fixes first" is superseded for these two rows by this ruling.

**R179 (F8, F9): "Disclose + file wedges (Recommended)".** DISCLOSURES at IR10.4: the bridge's mining/export price-level drift (F8). The F9
residual table is filed as a standing diagnostic (`evidence/ir2/E5/residual_means_model.*`), and the two 100 %-one-signed wedges go to the
register's §4 (long-horizon, parked) as items 4.10 (the VA price host, −0.023/q) and 4.11 (the consumption target, +0.024 before 2019).

---

# Decisions R180–R183 (IR3.F, cluster F), taken by the principal on 2026-10-06

On the cluster-F memos (`evidence/ir2/{F1..F4}/ROW_IR2_F*.md`, register §1.-726). All four are tool or gate-instrument rows; none touches
an equation, a parameter or a published number on a converging run.

**R180 (F2, backward solver): "Fallback wrapper (Recommended)".** IR4.2 builds ONE wrapper, `dd_twin/aux/twin_simul_bw.m`. It calls the
default solver first. On a throw or on any non-finite value in the simulated block, it retries with `solve_algo` 9, then 0, then 2
(never 14, which fails the 2015Q4 control; never 3, which is identical to 9). It prints which solver ran, restores `options_.solve_algo`,
and throws if every solver fails. The production callers are repointed to it. Bar: every currently-converging run is bit-identical (the
class table, the scenario examples, the forecast of record, the converging T0 launches), and the four failing T0 launches converge and
agree with 9 to ≤ 1e-6.

**R181 (F5, conditioning loop): "Measured derivative (Recommended)".** IR4.3 puts the prototype's change into the ONE R0 loop
`dd_twin/scenario/condition_path.m`. It measures each leg's impact derivative with one probe solve, steps by e/d where |d − 1| ≥ 0.5, and
asserts that every miss is finite. A README line says log-form hosts are conditioned in their own level units. Bar: Check SCN; the 13
shipped specs bit-identical in their published paths; the forecast evaluation's 2010Q1 conditional run reproduced without `log_legs`.

**R182 (F6, masked Newton error): "On default path (Recommended)".** IR4.5 ships the fail-loud helper, still named
`dynamic_backward_model_for_simulation.m`, in `dd_twin/aux/newton_diag/`, on the joint model's path. It throws `twin:newton` with the
solver's errorcode, the period and the worst equations, and is inert on success. The plain forwarding shim stays a research tool and is
never shipped.

**R183 (F7, WALL 1): "Tighter solve, same wall (Recommended)".** IR4.5 changes `pilot_gate.m` WALL 1 in three ways, and the 1e-6 wall is
unchanged:
- its replication simulation runs at `dynatol.f` 1e-11 / x 1e-14;
- its sizing comment is corrected to the measured amplification (319–389 into `AU_S_GAP`);
- its `max` uses `'includenan'`, with an explicit finiteness test.

Bar: reachable and passing on the record and on the post-COVID T2 builds; every other wall's number unchanged.

---

# Decisions R184–R185 (the IR6.1 and IR8.1 scoping returns), taken by the principal on 2026-10-06

**R184 (IR6.1, F1): "Land as default, ρ 0.9 (Recommended)".** The employment target's launch add-factor becomes the forecasting mode's
default. It closes D_n at the launch quarter and decays at ρ = 0.9/q on `res_AU_N_O`, with the launch state shifted (BL1b's pattern)
(`evidence/ir6/ROW_IR6_1.md`). It is a LIVE forecasting-mode row, **IR6.2**. The forecast of record, the DH6/OC example baselines and the
class table are re-run. DISCLOSURES line 6 is rewritten: the momentum effect (0.80 × the launch quarter's employment growth) remains.
The T0 re-score is disclosed as reporting only, never as the landing criterion.

**R185 (IR8.1, M5/M9): "Build b+c, calibrated (Recommended)".** A LIVE design row, **IR8.2**, built after IR6.2 lands (one LIVE row at
a time):
- the consumption target's and house-price growth's real rates read core inflation (`AU_PI_AU_CORE − AU_PIBAR`);
- the consumption anchor gains the import-price real-income term mirroring DH5's trading gain;
- both are written in the consumption and dwelling blocks, with the expectation re-minted by the pilot;
- `au_tgm_res` is set by a pre-registered calibration that keeps D2′ (the terms-of-trade consumption cell under 3× its band's far edge).

R163's bar applies, with the R0 impact blip (+0.005 in scoping) pre-registered as the bar's open question. The row returns to the
principal before landing.

**R186 (IR6.2 landing, confirm or revert, taken after the battery): "Land, disclose re-timing (Recommended)".**
- R184 stands, and the convention lands as the forecasting mode's default.
- R145's purpose test (§1.-690, a closed ruling) was measured on the built row (`evidence/ir62/r145.txt`): the record launch's u-gap is
  re-timed. Q1 +0.26 → +0.13, Q4 +0.86 → +0.55, but the Q8 peak goes +1.19 → +1.27 (max |u-gap| over Q1–40 is worse; L1 fails for
  both; L2–L4 pass).
- R145 is cited, not overturned: the launch hump stays a disclosed property, and DISCLOSURES line 6 states the measured re-timing and the
  momentum effect.
- The R184 question had quoted only the h4 numbers; this ruling was taken with h8 and R145's test in view.

**R187 (IR8.2 calibration, taken on the Tier-0 measurement at the principled share): "Model's share, disclose D2′ (Recommended)".**
- `au_tgm_res = w_iad_c` (consumption's share in the import-content-weighted demand index, the model's own; 0.5146).
- At it, the scratch measurement (`evidence/ir8/ROW_IR8_1.md` §5) restores the fuel shock's consumption sign in HY and MCE throughout,
  and in R0 from the second response quarter. The export control and D3 hold, and the scoreboard reads NO KILL.
- D2′ fails in MCE only: `eps_tot_perm/consumption_pct` +0.75 = 3.13× the far edge. That cell is pre-registered in PREREG_IR8_2 as a
  DISCLOSED EXCEPTION, not a STOP. Every other D2′ cell and R163's bar still bind.
- R185's "keeps D2′" clause is superseded for that one cell by this ruling.

**R188 (IR8.2 reverted at its C-Q1 STOP, §1.-730): "Disclose; file the redesign (Recommended)".** IR8.2 closes REVERTED. DISCLOSURES
item 11 is extended with the IR8.1/IR8.2 measurements at IR10.4. The gap-form redesign (the import term read relative to the projection's
own relative-price path, with core-inflation real rates) is filed to register §4 as item 4.12 (parked).
