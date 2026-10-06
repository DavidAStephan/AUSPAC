# PRE-REGISTRATION — BGP2: ONE BGP RATE IN THE MINING CHAIN + THE COHERENCE INSTRUMENT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 3e2c4d50 (tree DIRTY with BGP1) | written: 2026-08-31, BEFORE any BGP2 edit -->

**The principal's ruling (2026-08-31):** *"implement what you recommend. the idea is that we have
a production model that has a balanced growth path where everything is growing at our assumed
pop+prody rates. it should also be the case that (to a very small degree of precision) growth in
potential is the same as growth in value-added is the same as the growth in expenditure"* — this
SUPERSEDES my "lean disclose" on the −0.099 residual: a trend wedge on the expenditure side is
exactly what the ruling forbids, so the de-drift alignment is DONE, not disclosed.

## THE EDITS

1. **`au_g_km` — the mining-capital BGP rate** (DERIVED, never typed: `0.175 (RBA, §1.-221) +
   100*mean(diff(AU_LSUP_L))` ≈ 0.556 %/q), replacing `au_g_y` (0.75, production's) in:
   - `blocks/mining.mod` `AU_DLN_KM` (3 slots: decay, weight, de-drift) and `AU_KM_L` (re-trend;
     KM_L is model-only — no history construction — and stays internally consistent because
     de-drift and re-trend move TOGETHER);
   - `blocks/wages.mod`'s mining-spillover leg (its own comment calls the constant "mining.mod:329's
     idiom" — it must move in lockstep or the projection cancellation `dln IB_M − g − DLN_KM → 0`
     breaks and wages inherit a permanent drag);
   - `data/build_dbase.m:848-866` — the PAIRED history rebuild (the DLN_KM/QNM_CYC chain is
     residual-free; .mod law and history construction must carry the SAME constant). The battery's
     pilot step 1 rebuilds the dbase, so the change flows through every downstream constructed
     series in one pass.
   ⛔ `au_g_y` itself is NOT touched: the government/fiscal chains use it in RELATIVE pairings
   (`au_g_g − au_g_y`) that production's calibration cancels — changing the value globally would
   inject new drifts there. Those chains are INSTRUMENTED (edit 3), not changed blind.
2. **`opts.qm_trend_mode`** in `twin_baseline.m`, DEFAULT `'bgp'`: the projection extends
   `AU_QM_TREND` at `g_EFF + g_LSUP` (= g_y*) instead of its history ramp slope (production's
   `g_qm` = 0.75); `'sample'` keeps the old derivation. History ramp untouched (the `wdr_window`
   precedent). Registered in Check U S2 in the same edit (§1.-107).
3. **The coherence instrument** — `probes/bgp_coherence_probe.m`: measures, on the shipped
   projection's late window, the growth of potential (`AU_YSTAR_L`), expenditure (`AU_YER` and
   every component), and the sector VA pair (`AU_Q_NM_DEM_L` vs `au_w_qn_nm·AU_QN_NM_L`), each
   against `g_y*`. This is the principal's acceptance test made mechanical. First run MEASURES
   the achievable precision; the wall is then set at measured×headroom (production's doctrine),
   not guessed here.

## PREDICTIONS — written before any BGP2 edit ran

| # | prediction | kill clause |
|---|---|---|
| P1 | projection `g(AU_QNM_CYC)` = **0 ± 0.01 %/q** (was −0.0988) | \|g\| > 0.02 ⇒ the alignment failed — revert |
| P2 | projection `g(dln AU_IB_M)` **unchanged** at 0.556 ± 0.01 (the de-drift constant does not drive capex growth; the O-target does) | moved > 0.05 ⇒ something else changed — stop |
| P3 | HISTORY `AU_QNM_CYC` drift +0.234 → **+0.2515 ± 0.02 %/q** (= 0.51×(1.0489−0.556); the `au_g_world` class — history is data, the drift is the mining boom, disclosed not fixed) | outside ⇒ the history rebuild did not take — stop |
| P4 | late wage growth unchanged within 0.005 %/q (the mspill de-drift now cancels EXACTLY where it cancelled only approximately) | |
| P5 | coherence probe: **\|g(AU_YER) − g(AU_YSTAR_L)\| and \|g(AU_X) − g_y*\| both SHRINK vs their pre-BGP2 values**; absolute levels MEASURED, wall set after | |
| P6 | deviations: **0 sign flips, 0 verdict changes** (constants cancel in deviations; only baseline trend paths move) | any wall breaks or either ratchet leaves its pin ⇒ **REVERT** |

**Controls:** C1 `au_g_km` reads back = 0.175 + 100·mean(diff LSUP) and mining.m RE-RUNS the
DLN_KM recursion over history with the compiled constant, asserting < 1e-9 against the stored
series (the .mod↔dbase seam guarded mechanically); C2 `qm_trend_mode='sample'` derives 0.75;
C3 wages' and mining's `au_g_km` identical (Check D + the probe); NC1/NC2 refire.

**G7:** nothing re-pinned. **`dynare/` READ-ONLY.** Ruling 2 (the demand-level closure) follows
in its own pre-registered step AFTER BGP2 adjudicates — its half-life sizing wants this baseline.

---

# RESULTS — landed on the FOURTH battery launch (`BGP2`, 2026-08-31), confirmed by `R2REV`

**The three aborted launches, recorded as fully as the landing:** run 1 — wages.m's own C5
cross-block guard fired on the ruled constant change, EXACTLY AS DESIGNED (upgraded to assert
both halves of the new `au_g_km` lockstep, strictly stronger than the old one-sided form);
run 2 — my C5b upgrade's regex truncated at the mspill bracket's nested parens (the recorded
own-control trap class, hit again; fixed to a line match, verified OFFLINE before relaunch);
run 3 — the leftover `au_g_y` in wages' port struct and the D2/C3 identity constants (all
migrated). Run 4: **0 pilot aborts, param 684 → 685 (`au_g_km = 0.549743`, identical across
mining and wages to 15 digits), S02's dimension sentence updated in the same session.**

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | g(QNM_CYC) = 0 ± 0.01 | **+0.0035 %/q** (was −0.0988; the residual = 0.51 × the 0.0063 %/q derivation seam between `au_g_km`'s full-sample g_LSUP (0.3747, `dbase_updated`) and the projection loop's (0.3810, `dbase_full`) — two reads of "the same" rate, disclosed) | **HELD** |
| P2 | g(dln IB_M) unchanged 0.556 | **+0.5560** | **HELD** |
| P3 | history QNM_CYC drift +0.2515 ± 0.02 | **+0.2916 — MISSED by 0.02.** ⚠ The kill clause's stated ground ("the rebuild did not take") is REFUTED by the mechanical seam assert (< 1e-9: .mod and dbase provably share the constant); what failed is MY constant-excess approximation, which ignores that the decay/weight constants also changed the boom-years' smoothing. Same approximation-error class as the original audit's 0.152-vs-0.234. No revert — the clause's diagnosis does not hold; the implementation check that DOES hold is the seam assert. | **MISSED, attributed** |
| P4 | wage growth undisturbed | pilot + shock battery clean; the mspill projection cancellation now EXACT | **HELD** |
| P5 | coherence wedges SHRINK | exports wedge **−0.0499 → +0.0029**; capacity leg **−0.0988 → +0.0035**; \|g(POT) − g(EXP)\| **0.0250 → 0.0143 %/q** | **HELD** |
| P6 | 0 sign flips / 0 verdict changes; ratchets at pin | **115 value moves, 0 flips, 0 transitions; TOTALGAP 99 = pin, INSIDE 12 = pin** | **HELD exactly** |

Controls: C1 seam < 1e-9 (both directions of the .mod↔dbase pair); C2 `qm_trend_mode='sample'`
reads back 0.75; C3 the cross-block value identical to 15 digits; NC1/NC2 refired. The
coherence wall is ARMED at 0.05 %/q (3.5× the measured 0.0143) on the economy pair; the
sector-VA leg stays reported-not-walled pending Ruling 2. `R2REV` confirmed the R2 revert
bit-identically (no leg changed — verdict, peak quarter or VALUE) at BGP2's exact mod_sha1.
