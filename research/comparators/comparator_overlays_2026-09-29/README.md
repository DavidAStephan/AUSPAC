<!-- model-sha1: 5c887c9bd23f6e8e473fde65a781ed9ad2605585 (auspac/model/consumption_joint.mod, the dd-form model of record, battery L166A) | written: 2026-09-29 -->
# The dd-form twin against the reference papers' own IRF figures

**Purpose.** For each IRF figure published by ECB-BASE (WP2315), ECB-(RE)BASE (WP2965), ECB-MC (WP3119), FR-BDF 2019 (wp736)
and FR-BDF 2026 (WP1044), re-create the same experiment in the dd-form twin at the paper's own shock size and shape, with the policy
rule and the exchange rate held fixed where the paper holds them fixed, in the twin's three regimes (R0 backward, HY hybrid, MCE full
model-consistent), and draw the twin over the paper's digitised lines. The paper lines come from
`research/comparators/comparator_irfs_2026-09-26/` (vector-extracted from the PDFs); nothing there is edited.

⚠ **[updated 2026-09-30 evening] Every arm was RE-RUN on the record L169A** (rows UC1 and LB1; register §1.-711; driver `run_rerun_record.sh`, reports `comparator_arms_report_rec169_*.txt`, 157/157 arm-regime cells, 0 failures, nominal pins ≤ 9.8e-07). `auspac_ddform.csv`, `SUMMARY_peaks.md` and `overlays/` are the record. The results paragraphs below were written on L167A; where they quote a number, the section "Record re-run on L169A" at the end supersedes it.

⭐ **[2026-10-05] IR1 INSTRUMENT** (programme `research/model_build/programmes/irf_issues_workflow_2026-10-01/`, rulings R160/R161, register §1.-719). The
L169A outputs are archived unchanged in **`asis_L169A/`** (CSV, overlays, report, SUMMARY, pins, map, probe), so every change below is
diffable. No model number changes. What changed in the instrument:

| row | finding | change |
|---|---|---|
| IR1.1 | C1 | **`_neerw` arms** (R161 option (a)): the nominal rate is pinned over the paper's window W only — ECB-MC 16 q (its "partialization", p.28), ECB-BASE 20, ECB-(RE)BASE and FR-BDF 2019 40, FR-BDF 2026 41 (each figure's display horizon; `neer_windows` reads the arm's figures from the map) — then RELEASED: the exchange-rate law stays live (variants `neerwin`, `rulefix_neerwin`, …) and the pin residual is zero after W. The full-horizon `_neer` arms (option (b)) stay; both are drawn, (a) dash-dot, for one cycle. The pin update is passed through the live law's inverse AR filter (`u_t − ρ_s·u_{t−1}`; identity when ρ_s = 0, so `_neer` is unchanged). |
| IR1.2 | C2 | **fiscal hold** `fiscfix`: zeroes the nine stabiliser feedback coefficients `au_tauG_ygap`, `au_rho_stab_2`, `au_kappa_wG_stab` (AU_TAU_G_GAP, `consumption_joint.mod` :2852), `au_tau_gst_y` (:2579), `au_cit_ygap` (:2900), `alpha_tau` (:2198), `au_alpha_tr_u`, `au_alpha_tr_tauG`, `au_alpha_tr_payg` (:2888, :2945). Used where the paper holds its fiscal rule: the five ECB-MC arms (`rulefix_fiscfix_fxfix`) and the ECB-BASE arms (`mon_100bp_fiscfix` for D.3, `tp_100bp_rho06`, `wdr_1pct_permanent`, `costpush_gdpd1pp_fiscfix`; §4.2 "exogenous fiscal and external blocks"). Control printed per arm: `FISC-HOLD max\|d instr\|` over h ≤ 40 (0.0 in the smoke run). Debt is unanchored under the hold; every path still reverts by h ≈ 40. |
| IR1.3 | C3 | **sizing**: ECB-BASE D.9 normalised on its stated "+1 pp on annual GDP-deflator inflation" (`costpush_gdpd1pp_fiscfix`, replaces `costpush_025_endo`; it needs a +0.90 % VA-price impulse, 3.6× the old +0.25 %, which is M12's pass-through question); ECB-(RE)BASE Figs 8–9 on "potential GDP +1 % on impact" (`AU_EFF_L` scale 1.517 / 1.513; potential was +0.66); FR-BDF 2019's term premium at its own long-rate decay 0.80/q (`tp_100bp_rho080_ruleoff`; the FR-BDF 2026 line decays 0.906/q and keeps the 0.91 arm — 4.2.1 is split by paper line). |
| IR1.4 | C4 | **variables**: `real_wage` → `wage_to_productivity` (100·AU_RW_L) and a TRUE `real_wage` (AU_W/AU_PQ); `real_exchange_rate` → `rer_gap_plus_bar` (−(AU_S_GAP+AU_S_BAR), the model's gap STATE) and a TRUE `real_exchange_rate` (−(AU_PCM_AUD_L − AU_PQ_NM_CYC), VA-price-deflated, the PPP object of AU_E_L); `trade_balance` → NOMINAL (dAU_TBN_GDP) and `trade_balance_volume`; new `inflation_va` (non-mining VA price), drawn against FR-BDF's "GDP deflator", which is FR-BDF's value-added price (TWINVAR); `current_account` → `nfa_ratio_change`: ⚠ **the L169A `current_account` was 100× too large** (it multiplied AU_NFA_GDP, already in percent, by 100) and is a stock, not the current-account flow — no paper draws it, so no overlay was affected. |
| IR1.5 | C5 | **display and paths**: ECB-MC panels to h = 40 with the paper window shaded; R0 drawn last with markers; FR-BDF 6.3.1 adds the twin's GDP and CPI panels; multi-arm figures keep the regime colours; nominal-held FX panels labelled; titles wrapped, never truncated. Every government-spending arm now PINS log G to its stated path (`G-PIN`, res_AU_G iterated; the open-loop residual drifted 4.37 → 3.90 % by regime). ECB-BASE D.8 gains a nominal-held arm (`wdr_1pct_permanent_neer`/`_neerw`). |
| IR1.6 | C6 | superseded sentences marked ⚪ below (fiscal rule, oil export-price channel, ECB-MC Fig 11, the world-demand attribution). |

**IR1 re-run result (2026-10-06):** 84 arms, 242 arm × regime cells, every forward residual ≤ 1.95e-13; nominal pins ≤ 9.9e-07, G
pins ≤ 9.5e-07; two MCE sustained-G nominal-held arms needed 16 joint-pin iterations and were re-run with `COMPARM_NEERMAX_F=40`
(`ir1_mce_REP`). Per finding (`research/model_build/programmes/irf_issues_workflow_2026-10-01/evidence/ir1/rescore.md`): the exchange-rate shock's
non-reversion (M18) and world demand's permanent real gap (C1) are GONE under the window pin and exist only under the 100-quarter pin;
the ECB-MC fiscal arm's consumption and investment shortfalls shrink by about a third and a half with the fiscal rule held (M17) but
remain; the productivity CPI lobes grow 1.52× with the paper's sizing and keep their sign pattern (M1); FR-BDF 5.2.6's VA inflation is
+1.00 at impact on the like-for-like object (M12's magnitude reading was the wrong object). ⚠ New: under the 100-quarter nominal pin the
gap STATE and the price-deflated real exchange rate diverge (+11.0 vs −0.3 at h = 99 on the FX arm), and exports read the state (M19).

**Programme RV close RV4 (2026-10-29, register §1.-1064): the overlays and `SUMMARY_peaks.md` are re-run on the record e8eeaa56ced8** (RVFL1; `research/model_build/programmes/review_fixes_workflow_2026-10-27/tools/rv4_close.sh`, 38 batches, 0 failed rows, 0 EMPTY); see "Record re-run on RV" at the end. The SPMC3 note below is [superseded 2026-10-29, RV4].

**SP phase close SPMC3 (2026-10-26, register §1.-1027): the overlays and `SUMMARY_peaks.md` are re-run on the record 0b94a2132b13** (`sp_close5.sh`, 38 batches, 0 failed rows, 0 EMPTY). [superseded 2026-10-26] **SP phase close SPMC2 (2026-10-24, register §1.-993): the overlays and `SUMMARY_peaks.md` are re-run on the record dd9b5b935bc1** (`sp_close4.sh`, 38 batches, 0 failed rows, 0 EMPTY, 192 cells). [superseded 2026-10-24] **SP phase close SPMC1 (2026-10-23, register §1.-976): the overlays and `SUMMARY_peaks.md` are re-run on the record 98161965063a** (driver `run_rerun_ir10.sh` via `simulation_properties_2026-10-13/tools/sp_close3.sh`, 38 batches, 0 failed rows, 0 EMPTY, 192 arm × regime cells). [superseded 2026-10-23] **SP phase close (2026-10-17, register §1.-889): the overlays and `SUMMARY_peaks.md` are re-run on the record f81e1a31c3aa** (driver `run_rerun_ir10.sh`, 38 batches, 0 failed rows, 0 EMPTY, 192 arm × regime cells; `merge_batches.py --only ir10_`). Moved since the IR10.2 run: monetary GDP −0.38/−0.51/−0.44 → −0.28/−0.34/−0.33 (R0/HY/MCE), term-premium GDP −0.32 → −0.05 (FR-BDF 2026 arm) — the SP.K business-investment rows.

**IR10.2 (2026-10-07, register §1.-731): the overlays and `SUMMARY_peaks.md` now come from the FINAL record of the IR programme.**
- The model is the same blob, with IR6.2's employment launch convention (§1.-729); IR8.2 was reverted (§1.-730).
- Driver `run_rerun_ir10.sh` (a copy of the IR1 driver, suffix `ir10_*`; the C8 fix has been in the probe since IR5.1): 38 batches,
  0 failed, worst forward relres 3.1e-13. Then `merge_batches.py --only ir10_` (192 arm × regime cells; the retired `_neer` clones were
  not re-run, R164).
- Against the IR1 run the twin's cells moved by at most about 1.4 % (IR6.2's measured bound).
- The IR1 batch outputs (`*_ir1_*`) are kept as history.

Driver `run_rerun_ir1.sh` (suffix `ir1_*`), then `python3 merge_batches.py --only ir1_` (a FRESH merge: no earlier rows), then
`summarise_overlays.py > SUMMARY_peaks.md` and `overlay_irfs.py`. The probe's three research hooks `COMPARM_OUTDIR` / `COMPARM_SET` /
`COMPARM_DUMP` (IR0.3) are inert when unset.

**Status: PROBE-ONLY.** No pin, no wall, no ratchet, no model edit. Every twin number is a difference from a no-shock path solved
under the same conditioning variant (R9-P). Judge a run by `comparator_arms_report.txt`, which prints, per arm and regime, the
solver's correctness residual (wall 1e-10, the repo's own), the route (primary / 2T-seed retry / per-equation fallback, the
class-table probe's own three routes) and the realised size of the shock read back off the path.

## Files

| file | what |
|---|---|
| `comparator_arms_probe.m` | the MATLAB probe: 32 arms x {R0, MCE, HY} (forward-guidance arms MCE only). CWD contract auspac/model, called BY NAME; `COMPARM_ONLY` / `COMPARM_REGIMES` / `COMPARM_SUFFIX` run a subset |
| `comparator_arms_report.txt` | the run report (residuals, routes, realised shocks) |
| `auspac_ddform.csv` | the twin's paths, 100 quarters, 27 variables, in the comparator schema (`model = AUSPAC-DD`, `method = model`, `source_ref = arm_id`, `variant = R0 / HY / MCE`, `h` = quarters since impact) |
| `twin_arm_map.csv` | arm_id -> paper figure (model, figure prefix, the paper's variants drawn, the twin regimes drawn, a note on the residual mismatch) |
| `overlay_irfs.py` | draws `overlays/<model>_<figure>_<shock>.png` and `overlays/INDEX.md` |

Run: `cd auspac/model; matlab -batch "addpath(<dynare>); addpath(<this folder>); comparator_arms_probe"`, then
`python3 research/comparators/comparator_overlays_2026-09-29/overlay_irfs.py` (needs `comparator_irfs_2026-09-26/all_models.csv`, regenerated by
that folder's `combine.py`).

## How each paper shock is re-created

The twin's harness applies a shock as a T-vector shape on one or more exogenous (pf_solve_twin.m's own `a.shape` mechanism for MCE
and HY; the innovation matrix directly for R0). Where a paper forces a PATH on an endogenous variable (a rate held for 16 quarters, an
exchange rate held for 8), the twin's residual path is the OPEN-LOOP path implied by that variable's own law (the double-shock exhibit's
convention, pf_e2_e3.m), with the feedback legs live unless the variant zeroes them. The report prints the realised path so the
reader can see how far feedback moved it.

**Conditioning variants** (post-compile parameter overrides, reset before every variant, the same override on the no-shock reference):

| variant | override | used for |
|---|---|---|
| endo | none | ECB-BASE; ECB-(RE)BASE's fully endogenous monetary figures; FR-BDF's monetary figures |
| rulefix | au_taylor_rho = au_taylor_pi_r = au_taylor_u_r = 0 (the policy rate equals its residual) | FR-BDF's exchange-rate shock (EA rate exogenous to France) |
| fxfix | au_s_rho = au_s_uip = au_s_tot = au_s_pi = au_s_nfa = 0 (the exchange-rate gap equals its residual) | ECB-(RE)BASE's "FX and spreads exogenised" figures; FR-BDF C.4 |
| rulefix_fxfix | both | FR-BDF's non-monetary shocks (short rate and NEER unchanged). ⚪ [superseded 2026-10-05, IR1.2: "ECB-MC's basic model elasticities (rule, exchange rate and fiscal rule held)" — this variant never held the fiscal rule: it zeroes only the Taylor and exchange-rate coefficients, and the tax and transfer stabilisers stayed live. ECB-MC's arms now use `rulefix_fiscfix_fxfix`, see "IR1 instrument"] |
| neerfix / rulefix_neerfix | fxfix (/ rulefix_fxfix) PLUS a `res_AU_S_GAP` path, iterated so that the NOMINAL rate `AU_E_L` equals its no-shock path (or an imposed nominal path), mirrored into the belief partner | every paper figure whose text holds (or leaves flat) the NOMINAL rate: the `_neer` arms (row MW1.2, R149, 2026-09-29) |

⚠ **[added 2026-09-29, row MW1.2, register §1.-701] `fxfix` holds the twin's REAL exchange-rate gap `AU_S_GAP`, not the nominal rate.**
The nominal rate `AU_E_L` then moves through its PPP correction (−λ_ppp·(PCM_AUD − PQ_NM_CYC − S_BAR), λ_ppp ≈ 0.094/q). No paper
holds a real rate: where the text says what is held it is the nominal (NEER / euro NEER) rate, and in FR-BDF's non-monetary figures the
NEER is UIP-driven but unmoved (`twin_arm_map.csv`, columns `fx_held` with the paper's page and `neer_arm`; the literature check is
`research/model_build/programmes/model_weaknesses_workflow_2026-09-29/evidence/mw1/fx_conditioning_by_arm.csv`). The `_neer` arms are the like-for-like
re-creations and are the main twin line in every overlay they apply to; the real-held arm is drawn dotted.

**Arms** (sizes at the twin's 2026Q1 launch shares: G/Y 0.229, C/Y 0.511, IB_NM/Y 0.122, X_NR/Y 0.111):

| arm | shock in the twin | paper figures |
|---|---|---|
| mon_100bp / mon_m100bp | policy residual +/-0.25 %/q one quarter, belief partner fired, rule on | ECB-(RE)BASE Figs 1-3; ECB-BASE D.3; FR-BDF 2026 4.1.1, 5.1.1; FR-BDF 2019 5.2.1, 6.2.x, A.2 |
| mon_100bp_fxfix | as above, REAL exchange-rate gap exogenised (the `_neer` clone holds the nominal rate) | ECB-(RE)BASE Fig 4; FR-BDF 2026 C.4 |
| mon_100bp_16q_ruleoff | +100 bp held 16 q, rule off, FX exogenised | ECB-MC Fig 9 |
| mon_100bp_ant20 | +100 bp dated Q20, announced Q1 | ECB-(RE)BASE Fig 5 |
| fg_25bp_{1,2,4,8}q | -25 bp for n quarters then AR(0.92), rule off (MCE only) | FR-BDF 2019 Fig 6.3.1 |
| fisc_1pct_sustained_fxfix / _ant20_fxfix | G +1 % of GDP sustained (open-loop path on the G ECM), from Q1 / from Q20 | ECB-(RE)BASE Figs 12, 13 |
| fisc_1pct_rho09_ruleoff | G +1 % of GDP decaying 0.9, rate and FX fixed | FR-BDF 2019 5.2.4; FR-BDF 2026 4.4.1, 5.2.1, F.7 |
| fisc_1pct_16q_ruleoff | G +1 % of GDP for 16 q, rule and FX fixed | ECB-MC Fig 13 |
| wdr_1pct_permanent / _rho09_ruleoff / _ar09_1pctgdp_fxfix / _16q_ruleoff | world demand +1 % permanent / decaying 0.9 / AR(0.9) scaled to 1 % of GDP ex ante / 16 q | ECB-BASE D.8; FR-BDF 5.2.3, 4.6.1; ECB-(RE)BASE Fig 14; ECB-MC Fig 12 |
| fx_10pct_8q_ruleoff / fx_10pct_16q_ruleoff_fxfix | 10 % appreciation held 8 q then 0.9 / held 16 q | FR-BDF 2026 4.3.1; ECB-MC Fig 11 |
| oil_10pct_8q_ruleoff / _sustained_fxfix / _ant20_fxfix | imported fuel price (USD) +10 % for 8 q then 0.9 / sustained / from Q20 | FR-BDF 5.2.5, 4.7.1, E.6; ECB-(RE)BASE Figs 10, 11 |
| tp_100bp_rho091_ruleoff / tp_100bp_rho06 / tp_100bp_16q_ruleoff | term premium +100 bp decaying 0.91 / 0.6 / held 16 q | FR-BDF 5.2.2, 4.2.1; ECB-BASE D.7; ECB-MC Fig 10 |
| prod_1pct_sustained_fxfix / _ant20_fxfix / _phased_ruleoff | labour efficiency +1 % permanent / from Q20 / phased in as 1-0.86^t | ECB-(RE)BASE Figs 8, 9; FR-BDF 2019 5.2.7 |
| costpush_1pct_ruleoff / costpush_025_endo | VA-price residual sized to +1 % / +0.25 % price level at Q1 (two-pass normalisation on R0, carried to MCE/HY) | FR-BDF 2019 5.2.6; ECB-BASE D.9 |
| cons_1pctgdp_fxfix / inv_1pctgdp_fxfix | one-quarter consumption / non-mining investment residual sized to 1 % of GDP ex ante | ECB-(RE)BASE Fig 14 |

## Not re-created, with the reason

- ECB-(RE)BASE Figs 6-7 (central-bank asset purchases) and FR-BDF 2019 Fig 6.4.1 / Table 6.4.2 (the 2015-16 APP): the twin has no
  asset-purchase object; the APP's term-premium and exchange-rate legs could be run as sequences but were not.
- FR-BDF 2026 Fig 4.5.1 (public wage bill), Figs 6.x (the 2022-25 ECB tightening episode: a specific rate path plus a target shock),
  Fig D.5 (debt rule suspended); FR-BDF 2019/2026 Figs 3.x (the E-SAT satellite VAR alone); ECB-BASE Figs D.5-D.6 (channel-exclusion
  variants). Each is a paper-specific device, not a standard shock.
- Paper variables the twin does not carry are listed per figure in `overlays/INDEX.md` and are not drawn.

## Standing differences a reader must hold in mind

1. **Different economies and different closures.** France is in a monetary union (its short rate is the EA rate); the euro area is
   large and its exchange rate is often exogenised; Australia is a small open commodity exporter with its own rule. The variants above
   copy the paper's closure where the twin can; the belief VAR stays insulated (register §1.-671), so under rulefix the belief
   companion still believes in the estimated rule and R0's long rate (a belief-state sum) sees a forced path only through the
   partnered residual.
2. **Oil.** For France and the euro area an oil shock is a terms-of-trade loss on imported energy. The twin's arm is the imported fuel
   price alone with commodity export prices unchanged, so it is the CPI/import-price channel only, with no income gain.
3. **Exchange-rate shocks.** France's NEER moves 5.7 % for a 10 % euro appreciation (intra-EA trade); the twin's arm is the full 10 %.
4. **Fiscal.** FR-BDF's shock is intermediate consumption; ECB-(RE)BASE's is government consumption; the twin's is total government
   consumption through its ECM with an open-loop residual path.
5. **Normalisations.** ECB-(RE)BASE's Fig 14 shocks are 1 % of GDP EX ANTE; the twin's are sized the same way on launch shares.
6. **Regime labels.** R0 <- FR-BDF VAR-based / E-SAT, ECB-BASE, ECB-(RE)BASE Backward; HY <- FR-BDF Hybrid, ECB-(RE)BASE financial+UIP
   MCE and Hybrid MCE; MCE <- FR-BDF MCE, ECB-(RE)BASE Full MCE. ECB-MC's country lines are all backward-looking.

## Results (run of 2026-09-29, model 5c887c9bd23f, 32 arms, 88 arm-regime cells, 0 refusals, every solve inside the 1e-10 wall)

`overlays/INDEX.md` lists the 47 overlays; `SUMMARY_peaks.md` gives, per figure, the max-|.| over 40 quarters of nine headline
variables for the paper's variants beside the twin's three regimes [superseded 2026-09-29, row MW1.1: it now gives the LEAD lobe, the
trough and the peak; the max-|.| column reported whichever lobe of a two-lobed path was larger]. The run needed one mechanical repair, recorded in `batch_logs/`: a name-lookup slip in the realised-shock printer (exogenous drivers such as AU_WDR_L are not in the forward solvers' output) raised a MATLAB error, and MATLAB's known teardown segfault after a -batch error (register §1.-66) followed it. ⚠ CORRECTED 2026-09-29: the first run's crash was read at the time as an interpreter segfault after three forward arms, and the commit message of 32ce3423 says so. The log shows the same printer error before the segfault. The forward and hybrid arms were then run as 22 short processes (`run_batches.sh`, `run_repair.sh`, merged by `merge_batches.py`); that split was not in fact needed.

**Monetary, +100 bp one quarter (ECB-(RE)BASE Figs 2-4, ECB-BASE D.3, FR-BDF 2026 4.1.1/5.1.1/C.4, FR-BDF 2019 5.2.1/6.2.x).**
GDP trough R0 -0.53, HY -0.65, MCE -0.45 against ECB-(RE)BASE Backward -0.68 / Hybrid -0.59 / Full MCE -0.37, ECB-BASE -0.53 and
FR-BDF 2026 VAR -0.21 / Hybrid -0.34 / MCE -0.28. The twin sits on top of ECB-BASE and inside the ECB-(RE)BASE fan; FR-BDF's
responses are a third of the size for every regime (a monetary-union economy whose short rate follows the EA rule). The regime
ORDER matches FR-BDF (hybrid deepest) on the hybrid step and ECB-(RE)BASE (MCE shallowest) on the MCE step. With the exchange rate
exogenised (Fig 4, C.4) the twin loses 20 % of its GDP response, the paper's models 30-50 %. Consumption is 2-3 times the class in
every regime, the known inherited cell. The twin's 10-year jumps +0.39 (MCE) / +0.33 (HY) at impact against +0.22..+0.25.
FR-BDF 2019's easing figures (6.2.x, A.2) are the mirror image: +0.53 / +0.66 / +0.45 against +0.15 / +0.28 / +0.19.

**Monetary, ECB-MC basic elasticity (Fig 9: +100 bp held four years, rule off).** HY lies inside the five-country fan on GDP (-0.75
at Q15 against DE -0.92, FR -0.51, IT -0.65, ES -0.84, NL -0.98), employment, investment and imports; R0 is deeper (GDP -1.54,
consumption -1.7 against -0.5..-0.9: the backward twin keeps extrapolating the held rate); MCE is shallower (-0.33) because it
sees the end of the path. A 16-quarter held rate is the one exercise where the three regimes fan out widely.

**Anticipated monetary shock (ECB-(RE)BASE Fig 5: +100 bp at t = 20 announced at t = 1).** Both forward regimes react from the
announcement, as the paper's do, and more strongly: GDP -0.25 (MCE) / -0.30 (HY) before the shock against -0.10 in the paper,
with the 10-year and the exchange rate rising from Q1. The extra strength is the twin's endogenous exchange rate, which the paper
exogenises in this figure, plus the rule easing ahead of the anticipated slowdown (-0.1 pp by Q16). [superseded 2026-09-29, row MW1.2:
with the nominal rate held as the paper holds it, GDP at Q18 is −0.31 (MCE) / −0.24 (HY) against −0.40 / −0.30 real-held and the
paper's −0.17 (Full) / −0.09 (Hybrid): the exchange rate carries about a fifth of the excess, not most of it; the paper also holds
spreads, which the twin does not.] R0 is the flat control.

**Forward guidance (FR-BDF 2019 Fig 6.3.1).** The paper's figure shows only the rate paths; the twin reproduces them exactly.

**Fiscal.** Sustained G +1 % of GDP with the exchange rate exogenised (ECB-(RE)BASE Fig 12): GDP peak +1.20 / +1.19 / +1.13
against +1.22 / +1.25 / +1.19, the twin peaking at Q1 rather than Q2; the anticipated version (Fig 13) +1.19 / +1.02 / +1.01 at Q20
against +1.18 / +1.23 / +1.19. FR-BDF's transitory shock (4.4.1, 5.2.1, F.7, 5.2.4): +1.11 / +1.11 / +1.05 against +0.85 (2026)
and +1.15 (2019); the twin's multiplier dies faster (GDP +0.1 by Q10 against +0.4) and its unemployment swings twice as far, the
disclosed Okun over-response. ECB-MC's four-year fiscal elasticity (Fig 13) builds to +1.4..+2.2 by Q15 while the twin's stays at
+1.2 and fades, the widest fiscal gap in the set. Business investment is negative on every fiscal figure where the class has it
positive (standing D3 disagreement).

**World demand.** The twin delivers about half the class on every figure (+0.08 against +0.18 permanent in ECB-BASE, +0.64 against
+1.2 on ECB-(RE)BASE's 1 %-of-GDP arm), because resource exports (52 % of exports) are supply-determined, a disclosed departure
(R74(e)). [superseded in part 2026-09-29, row MW1.2: with the nominal rate held as ECB-(RE)BASE holds it, its 1 %-of-GDP arm gives
+0.98 (R0) / +0.92 (HY) / +0.96 (MCE) against +1.19..+1.22, so "half" holds for the permanent, fully endogenous arm (+0.08 against
+0.18) and not for the exchange-rate-held arm.]

**Exchange rate.** A 10 % appreciation held eight quarters (FR-BDF 2026 4.3.1) costs the twin -2.1 % of GDP against France's -1.0;
per unit of effective appreciation (France's NEER moves 5.7 %) the two are close. ⚪ [superseded 2026-10-05, IR1.6: "and the twin
matches ECB-MC's -1.3..-1.5 on the four-year version (Fig 11)" — on L169A the twin's Fig 11 GDP trough is −1.96 (real-held) and −2.84
(nominal-held), outside that range.]

**Oil.** The one sign disagreement of the set: the papers' oil price is a terms-of-trade loss (GDP -0.2), the twin's imported fuel
price arm leaves GDP flat to slightly positive (+0.05). ⚪ [superseded 2026-10-05, IR1.6: "because the fuel price also enters export
prices" — WRONG: `AU_P_OIL_USD_L` reads only `AU_DPCOM` and `AU_PCOM_BAR`, and the fuel price's only readers are the energy-import price
and its inflation (`consumption_joint.mod` :2342, :2669, :2681, :2684). No export-price channel exists. Why an imported-fuel price rise
is expansionary is open: FINDINGS M5, IR2.D1.] An oil shock is not the same object for an energy exporter; the CPI panels are the
comparable ones.

**Term premium.** ⚪ [superseded 2026-10-27, row RV0.2, register §1.-1049: since DB1.4 and SP.DY2 (§1.-1007..-1011) the transmission is a
tenth of the class, not 3-10 times it. On the SPNKL1 record (sentinel arm `tp_100bp_rho06`, 2026-10-27) GDP is −0.01 / −0.01 / −0.02 (R0 / HY /
MCE) against ECB-BASE D.7's −0.27, consumption 0.00 against −0.09, and the exchange rate does not move against ECB-BASE's +4 %; FR-BDF 2026
4.2.1 −0.19 against −0.03 / −0.03 / −0.10; ECB-MC Fig 10 −0.39..−0.54 against −0.05 / −0.05 / −0.17. One channel (the business user
cost) carries it, and the exchange-rate law has no long-rate leg (DISCLOSURES lines 24 and 43). The sentence that follows is the
2026-09-29 reading.] FR-BDF: the twin is 3-10 times the paper on GDP (-0.53 / -0.53 / -0.37 against -0.05 / -0.19), the known
production finding (X4). ECB-BASE D.7: -0.27 / -0.27 / -0.15 against -0.27, on top of it. ECB-MC's four-year version: -0.81 (R0 and
HY) against -0.4..-0.5, MCE -0.56 inside.

**Productivity.** Every regime reaches +0.85 at Q40 against ECB-(RE)BASE's +0.9..+1.07 and FR-BDF's +0.81 (phased). The
anticipated version (Fig 9) behaves as the paper's. Unemployment falls on impact only in MCE, as in ECB-(RE)BASE's Full MCE.

**Cost-push.** FR-BDF 5.2.6 (VA price +1 %, rates fixed): GDP falls -0.47 in the paper; in the twin it rises +0.17 (R0, HY) and
falls only in MCE (-0.14), because with the rate held fixed the backward twin's real rate falls and demand rises. ECB-BASE D.9
(rule on): -0.03 against -0.17. [superseded 2026-09-29, rows MW1.1/MW1.2, register §1.-701: the sign contrast was the summary's choice of lobe, and the
mechanism named is not the one that carries GDP. See "Cost-push, re-read" below.]

**Demand residuals (ECB-(RE)BASE Fig 14).** Consumption 1 % of GDP: GDP +0.86 against +1.2; investment 1 % of GDP: +1.31 against
+1.24.

**Overall.** On the standard monetary, fiscal, productivity and demand shocks the twin's three regimes sit inside or on the edge
of the reference fans, with the ECB models closer than FR-BDF (whose responses are systematically smaller for an economy inside a
monetary union). The twin differs from the class in five places, each already disclosed elsewhere in the register: consumption's
monetary response (2-3x), the world-demand delivery (half), the term-premium transmission (3-10x FR-BDF), the Okun over-response,
and the fiscal multiplier's persistence. Two objects are not comparable across economies and are drawn only with that warning:
the oil price and, per unit, the exchange rate.

## Re-run with the NOMINAL exchange rate held (2026-09-29 evening; rows MW1.1–MW1.3, R149, register §1.-701)

23 `_neer` arms x {R0, HY, MCE} = 69 cells, every one pinned (max|dE_L| < 1e-6 over the exported window, 6–10 iterations; forward solves
inside the 1e-10 wall; reports `comparator_arms_report_neer_*.txt`, driver `run_neer_batches.sh`). The pin updates the `AU_S_GAP` path
from `AU_E_L`'s own law (identical in the three joints), `neer_update` in the probe. R0 control: with the belief partner off the
cost-push arm reproduces `research/model_build/programmes/model_weaknesses_workflow_2026-09-29/evidence/origin` case C (trough −0.2107 @Q6, peak +0.1247 @Q14,
Q1–20 sum −0.479; `evidence/mw1/auspac_ddform_neerctl.csv`).

**Cost-push, re-read (FR-BDF 2019 Fig 5.2.6: VA price +1 %, short rate and NEER unchanged).** Every regime falls first and overshoots.
Nominal-held: R0 −0.21 @Q5 then +0.12 @Q13; HY the same; MCE −0.18 @Q4 then +0.07 @Q12 (real-held: −0.16/+0.17, −0.16/+0.17,
−0.14/+0.11). FR-BDF: −0.47 @Q7, no overshoot. **Both lobes are non-mining business investment** (R0 about −1.2 % then +1.4 %), carried
by the user cost's smoothed capital-gains term: a transitory VA-price rise reads as a capital loss on capital goods, its reversal as a
gain (register §1.-513/R77; with the term zeroed on a scratch copy both lobes vanish). The first version of this README attributed the
positive lobe to a falling real rate lifting demand; consumption carries at most +0.06 %. Remaining gaps against FR-BDF: consumption
rises (+0.05 %) where FR-BDF's falls −0.25 %; exports fall −0.29 % against −0.91 %; CPI y/y rises +0.55 against +1.26 pp. ⚠ The twin's
`real_exchange_rate` series (`AU_S_GAP + AU_S_BAR`) moves only +0.37 under the nominal pin: export competitiveness in the twin is read
through `AU_RER_PQ_GAP` (nominal rate less the VA price) and the short-run `AU_S_GAP` leg, and the series named "real exchange rate" is
not a price-deflated effective rate. ⚠ Unemployment FALLS (−0.24 pp @Q5) while GDP falls; FR-BDF's rises (+0.18 @Q12). Filed for the
labour diagnosis (MW2.3).

**What the nominal pin changes elsewhere.** Monetary, fiscal, oil, term-premium and productivity arms move by at most a few hundredths
(table below). World demand moves most among the transitory arms: the ECB-(RE)BASE 1 %-of-GDP arm rises from +0.64 to +0.98 (paper
+1.19..+1.22), because under a held nominal rate the equilibrium real appreciation (the FEER reads world demand) cannot come through the
nominal rate. ⚪ [qualified 2026-10-05, IR1.6: part of that rise is produced by the full-horizon pin itself, which builds a real gap
that never unwinds (FINDINGS C1); the window-held arm of IR1.1 separates the two.] ⚠ **Where the pin must hold the nominal rate far from PPP for long, `AU_S_GAP` accumulates the PPP pull**: holding
`dE_L` at a target requires `ΔS_GAP = … + λ_ppp·(target − dPQ_cyc − dS_BAR)` every quarter. On the two exchange-rate shocks (a 10 %
NOMINAL appreciation, as both papers impose it) the twin's real gap reaches +16 % (8 q) and +22 % (16 q), and GDP −2.8 / −3.0 % against
−2.1 / −2.0 real-held; that excess is the twin's exchange-rate law, not a price effect, so for the FX figures read the real-held
(dotted) line beside it. France's own NEER moves 5.7 % for the euro's 10 % (FR-BDF 2026 eq. 99).

| arm | regime | GDP min / max, real-held | GDP min / max, NOMINAL-held | twin RER label max apprec. (nominal-held) |
|---|---|---|---|---|
| cons_1pctgdp_fxfix | R0 | -0.05@9 / +0.86@1 | -0.09@9 / +0.85@1 | +0.18 |
| cons_1pctgdp_fxfix | HY | -0.09@9 / +0.86@1 | -0.12@9 / +0.85@1 | +0.17 |
| cons_1pctgdp_fxfix | MCE | -0.03@24 / +0.85@1 | -0.04@8 / +0.84@1 | +0.16 |
| costpush_1pct_ruleoff | R0 | -0.16@4 / +0.17@13 | -0.21@5 / +0.12@13 | +0.37 |
| costpush_1pct_ruleoff | HY | -0.16@4 / +0.17@13 | -0.21@5 / +0.12@13 | +0.37 |
| costpush_1pct_ruleoff | MCE | -0.14@3 / +0.11@11 | -0.18@4 / +0.07@12 | +0.36 |
| fisc_1pct_16q_ruleoff | R0 | -0.48@17 / +1.20@1 | -0.52@17 / +1.20@1 | +0.33 |
| fisc_1pct_16q_ruleoff | HY | -0.48@17 / +1.20@1 | -0.52@17 / +1.20@1 | +0.33 |
| fisc_1pct_16q_ruleoff | MCE | -0.38@18 / +1.14@1 | -0.42@18 / +1.13@1 | +0.30 |
| fisc_1pct_ant20_fxfix | R0 | +0.00@0 / +1.19@20 | +0.00@0 / +1.18@20 | +0.29 |
| fisc_1pct_ant20_fxfix | HY | -0.15@18 / +1.02@20 | -0.15@18 / +1.02@20 | +0.18 |
| fisc_1pct_ant20_fxfix | MCE | -0.12@18 / +1.01@20 | -0.13@18 / +0.99@20 | +0.31 |
| fisc_1pct_rho09_ruleoff | R0 | -0.02@35 / +1.11@1 | -0.02@33 / +1.11@1 | +0.16 |
| fisc_1pct_rho09_ruleoff | HY | -0.02@35 / +1.11@1 | -0.02@33 / +1.11@1 | +0.16 |
| fisc_1pct_rho09_ruleoff | MCE | -0.00@40 / +1.05@1 | -0.01@40 / +1.05@1 | +0.15 |
| fisc_1pct_sustained_fxfix | R0 | +0.44@40 / +1.20@1 | +0.41@40 / +1.20@1 | +0.36 |
| fisc_1pct_sustained_fxfix | HY | +0.14@40 / +1.19@1 | +0.13@40 / +1.19@1 | +0.23 |
| fisc_1pct_sustained_fxfix | MCE | +0.43@40 / +1.13@1 | +0.39@40 / +1.13@1 | +0.44 |
| fx_10pct_16q_ruleoff_fxfix | R0 | -1.97@5 / +0.99@21 | -2.98@15 / -0.19@0 | +21.89 |
| fx_10pct_16q_ruleoff_fxfix | HY | -1.97@5 / +1.02@21 | -2.94@15 / -0.17@38 | +21.89 |
| fx_10pct_16q_ruleoff_fxfix | MCE | -1.83@4 / +1.10@21 | -2.77@6 / -0.33@0 | +21.97 |
| fx_10pct_8q_ruleoff | R0 | -2.11@5 / +0.59@30 | -2.76@7 / -0.19@0 | +15.97 |
| fx_10pct_8q_ruleoff | HY | -2.11@5 / +0.60@29 | -2.76@7 / -0.19@0 | +15.97 |
| fx_10pct_8q_ruleoff | MCE | -1.92@4 / +0.54@25 | -2.74@6 / -0.33@0 | +15.91 |
| inv_1pctgdp_fxfix | R0 | -0.04@10 / +1.31@2 | -0.09@10 / +1.30@2 | +0.31 |
| inv_1pctgdp_fxfix | HY | -0.07@10 / +1.32@2 | -0.12@10 / +1.30@2 | +0.31 |
| inv_1pctgdp_fxfix | MCE | +0.04@25 / +1.28@2 | +0.01@10 / +1.27@2 | +0.28 |
| mon_100bp_16q_ruleoff | R0 | -1.54@16 / -0.01@0 | -1.53@16 / -0.01@0 | -0.00 |
| mon_100bp_16q_ruleoff | HY | -0.75@15 / -0.01@0 | -0.70@10 / -0.01@0 | +0.00 |
| mon_100bp_16q_ruleoff | MCE | -0.33@6 / -0.05@40 | -0.32@6 / -0.04@40 | +0.00 |
| mon_100bp_ant20 | R0 | -0.50@26 / +0.00@0 | -0.40@25 / +0.00@0 | -0.00 |
| mon_100bp_ant20 | HY | -0.66@24 / -0.00@0 | -0.58@24 / +0.00@0 | +0.00 |
| mon_100bp_ant20 | MCE | -0.49@23 / -0.02@0 | -0.38@23 / -0.02@0 | +0.00 |
| mon_100bp_fxfix | R0 | -0.42@6 / -0.01@0 | -0.42@6 / -0.01@0 | -0.00 |
| mon_100bp_fxfix | HY | -0.52@7 / -0.01@0 | -0.53@7 / -0.01@0 | +0.00 |
| mon_100bp_fxfix | MCE | -0.31@6 / -0.04@0 | -0.31@6 / -0.04@0 | +0.00 |
| oil_10pct_8q_ruleoff | R0 | -0.02@34 / +0.05@4 | -0.02@33 / +0.05@4 | +0.02 |
| oil_10pct_8q_ruleoff | HY | -0.02@34 / +0.05@4 | -0.02@33 / +0.05@4 | +0.02 |
| oil_10pct_8q_ruleoff | MCE | -0.01@29 / +0.03@4 | -0.01@27 / +0.03@4 | +0.01 |
| oil_10pct_ant20_fxfix | R0 | +0.00@0 / +0.04@22 | +0.00@0 / +0.04@22 | +0.02 |
| oil_10pct_ant20_fxfix | HY | -0.01@11 / +0.03@31 | -0.01@11 / +0.03@31 | +0.01 |
| oil_10pct_ant20_fxfix | MCE | -0.00@7 / +0.03@31 | -0.00@7 / +0.03@31 | +0.01 |
| oil_10pct_sustained_fxfix | R0 | +0.00@0 / +0.04@12 | +0.00@0 / +0.04@12 | +0.02 |
| oil_10pct_sustained_fxfix | HY | +0.00@0 / +0.04@3 | +0.00@0 / +0.04@3 | +0.01 |
| oil_10pct_sustained_fxfix | MCE | +0.01@40 / +0.03@12 | +0.01@40 / +0.03@11 | +0.01 |
| prod_1pct_ant20_fxfix | R0 | -0.09@20 / +0.79@40 | -0.09@20 / +0.78@40 | -0.00 |
| prod_1pct_ant20_fxfix | HY | -0.08@20 / +0.80@40 | -0.08@20 / +0.80@40 | +0.01 |
| prod_1pct_ant20_fxfix | MCE | +0.00@0 / +0.78@40 | +0.00@0 / +0.78@40 | +0.03 |
| prod_1pct_phased_ruleoff | R0 | -0.01@1 / +0.82@40 | -0.01@1 / +0.82@40 | +0.01 |
| prod_1pct_phased_ruleoff | HY | -0.01@1 / +0.82@40 | -0.01@1 / +0.82@40 | +0.00 |
| prod_1pct_phased_ruleoff | MCE | +0.04@0 / +0.82@40 | +0.04@0 / +0.81@40 | +0.04 |
| prod_1pct_sustained_fxfix | R0 | -0.09@1 / +0.85@40 | -0.09@1 / +0.85@40 | +0.02 |
| prod_1pct_sustained_fxfix | HY | -0.09@1 / +0.87@40 | -0.09@1 / +0.86@40 | +0.03 |
| prod_1pct_sustained_fxfix | MCE | +0.09@1 / +0.85@40 | +0.09@1 / +0.84@40 | +0.03 |
| tp_100bp_16q_ruleoff | R0 | -0.81@16 / +0.00@0 | -0.81@16 / +0.00@0 | +0.01 |
| tp_100bp_16q_ruleoff | HY | -0.81@16 / +0.00@0 | -0.81@16 / +0.00@0 | +0.01 |
| tp_100bp_16q_ruleoff | MCE | -0.56@8 / -0.04@0 | -0.59@8 / -0.04@0 | +0.01 |
| tp_100bp_rho091_ruleoff | R0 | -0.53@8 / +0.00@0 | -0.56@8 / +0.00@0 | +0.01 |
| tp_100bp_rho091_ruleoff | HY | -0.53@8 / +0.00@0 | -0.56@8 / +0.00@0 | +0.01 |
| tp_100bp_rho091_ruleoff | MCE | -0.37@6 / -0.03@0 | -0.39@7 / -0.03@0 | +0.00 |
| wdr_1pct_16q_ruleoff | R0 | -0.08@20 / +0.08@4 | +0.00@0 / +0.16@16 | -0.00 |
| wdr_1pct_16q_ruleoff | HY | -0.08@20 / +0.08@4 | +0.00@0 / +0.16@16 | -0.00 |
| wdr_1pct_16q_ruleoff | MCE | -0.07@20 / +0.08@4 | +0.01@0 / +0.16@16 | -0.00 |
| wdr_1pct_rho09_ruleoff | R0 | -0.02@25 / +0.07@3 | +0.00@0 / +0.11@4 | -0.00 |
| wdr_1pct_rho09_ruleoff | HY | -0.02@25 / +0.07@3 | +0.00@0 / +0.11@4 | -0.00 |
| wdr_1pct_rho09_ruleoff | MCE | -0.02@22 / +0.07@3 | +0.00@0 / +0.11@4 | -0.00 |
| wdr_ar09_1pctgdp_fxfix | R0 | -0.16@15 / +0.64@3 | +0.01@0 / +0.98@4 | -0.00 |
| wdr_ar09_1pctgdp_fxfix | HY | -0.16@14 / +0.64@3 | -0.02@40 / +0.92@4 | -0.00 |
| wdr_ar09_1pctgdp_fxfix | MCE | -0.16@23 / +0.61@3 | +0.02@0 / +0.96@4 | -0.00 |

## Record re-run on L169A (2026-09-30 evening; rows UC1 + LB1; register §1.-711)

Headline cells (R0 / HY / MCE; extremes over Q1–Q40, h = quarters since impact; nominal-held arms where the paper holds the nominal
rate):

| arm | GDP | unemployment | consumption |
|---|---|---|---|
| cost-push 1 %, rule off, nominal held | −0.084 @9 / −0.083 @9 / −0.123 @4; no overshoot (was −0.21 then +0.12) | **−0.379 @5** / −0.379 / +0.172 | −0.089 / −0.089 / −0.074 |
| +100 bp (rule on) | −0.545 / −0.671 / −0.449 | +0.294 / +0.364 / +0.134 | −0.654 / −0.708 / −0.416 |
| +100 bp, nominal held | −0.430 / −0.547 / −0.310 | +0.229 / +0.291 / +0.091 | −0.599 / −0.650 / −0.380 |
| G +1 % of GDP decaying 0.9, rate and nominal rate held (FR-BDF) | +1.099 / +1.099 / +1.045 | −0.408 / −0.408 / −0.305 | −0.216 / −0.216 / −0.197 |
| world demand +1 % permanent | +0.089 / +0.086 / +0.085 | −0.036 / −0.033 / −0.031 | — |
| world demand 1 % of GDP, nominal held (ECB-(RE)BASE) | +0.982 / +0.913 / +0.966 | −0.461 / −0.392 / −0.353 | — |
| 10 % appreciation held 16 q (real-held) | −1.959 / −1.960 / −1.867 | **−1.222 @25** / −1.229 / +0.668 | −1.213 / −1.211 / −0.634 |

**What moved, and why:**
- UC1 removed the cost-push GDP overshoot.
- LB1's more persistent employment lag:
  - lets the cost-push real-wage hiring grow (unemployment −0.38 pp @Q5 while GDP falls; FR-BDF's rises +0.18; DISCLOSURES line 15);
  - gives exchange-rate shocks a large late unemployment lobe of the opposite sign (DISCLOSURES line 16; −1.22 pp @Q25 on the 16-quarter
    appreciation).

## Phase-close re-run on DB1C1 (2026-10-08 evening; the DB1 phase close, register §1.-761)

Every batch of `run_rerun_ir10.sh` re-run on the record **8234b53d3a93** (row DB1.4 landed, §1.-754): R0 in one process, then the 19 MCE
and 18 HY batches, 17:59–23:36; 38 batches, 0 failed rows; the MCE W5 batch (`oil_10pct_ant20_fxfix_neerw`, `tp_100bp_rho091_ruleoff_neerw`,
`tp_100bp_16q_ruleoff_neerw`) produced 0 rows at 19:50 while the machine was paging (swap 5.6 GB) — its no-shock base hit the solver's
iteration cap — and was re-run alone at 23:39 with all three cells solved (relres ≤ 6e-14); 194 arm × regime cells merged, as on the previous
record. `SUMMARY_peaks.md` and `overlays/` regenerated. One repair on the way: `twin_arm_map.csv`'s column `twin_regimes` had not been renamed
with the scripts at §1.-735 (`overlay_irfs.py` read `auspac_regimes`), so the overlays had been unregenerable since the rename; the column is
now `auspac_regimes`. The class-table reading of the record is in `auspac/probes/class_table_report.txt` (consumption per +100 bp
−0.31/−0.42/−0.34 % R0/MCE/HY, §1.-754); the MCE column of this table is unchanged by DB1.4 by construction.

## Record re-run on RV (2026-10-29; programme RV's close RV4; register §1.-1064)

Record e8eeaa56ced8 (landing battery RVFL1, after batches E, E2 and F: R364 two-stock business capital, R367 dwelling deletions, R370 MCE
dwelling deflator, RV1.3 forward UIP fixed-point terminal, R366 forward 10-year neutral-rate leg, R368 A$ commodity price at the total real
rate, R369 mining companion in A$). Driver `rv4_close.sh` (evidence `research/model_build/programmes/review_fixes_workflow_2026-10-27/evidence/rv4_close/`):
38 batch reports, 0 failed rows, 0 EMPTY; merged 614,400 rows, 192 arm × regime cells; `SUMMARY_peaks.md` and `overlays/` regenerated.
Headline GDP cells against the SPMC3 run (R0 / HY / MCE, lead peak): +100 bp −0.27 / −0.34 / −0.34 (was −0.28 / −0.36 / −0.34);
G +1 % sustained, FX held (ECB-(RE)BASE Fig 12) +1.25 / +1.25 / +1.30 (was +1.24 / +1.24 / +1.28); world demand permanent (ECB-BASE Fig D.8)
+0.17 in every regime (was +0.18); term premium 16 q (ECB-MC Fig 10) −0.05 / −0.05 / −0.17 (unchanged); value-added price +1 % (FR-BDF 2019
Fig 5.2.6) −0.17 / −0.17 / −0.15 (was −0.18 in each). The paper's comparator table (S11, `tab:properties_dd_euro`) is re-quoted from this run.

