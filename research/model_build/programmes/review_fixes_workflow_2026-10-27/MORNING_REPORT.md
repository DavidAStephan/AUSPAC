<!-- model-sha1: e8eeaa56ced8c3ccfe283702d12242cbee4c51ca | section 0 written 2026-10-29 07:20 after the RV4 close -->
# Programme RV — report

## 0. Second night, 2026-10-28/29: every recommendation implemented, programme RV CLOSED

**Record now:** joint blob **e8eeaa56ced8**, landing battery **RVFL1** (§1.-1063, Amendment 53), close token **RV4C1** (sealed by citation,
§1.-1064). Nothing was pushed. The principal's instructions: "Implement your recommendations" (R364–R370, §1.-1059), "On those two
questions, implement what u recommend" (R371/R372, §1.-1061), and, at bedtime, "push through all remaining workflows, implement
recommendations as you go".

| batch | commit | battery | joint | what landed |
|---|---|---|---|---|
| E | 1ea2d143 | **RVEL2** NO KILL (RVEL1 KILL at D5, R366 reverted) | e473b01992e9 | R364 two-stock AU_KB (RV2.3); R367 dwelling dead-end deletions (778 parameters); R370 full-MCE dwelling deflator on AU_PI_GAP |
| E2 | fb01a323 | **RVEL3** NO KILL | e473b01992e9 (R0 untouched) | RV1.3 forward UIP fixed-point terminal (R365 + R371: control fires at the wall bar 1e-2); R366 forward 10-year neutral-rate leg (R372: HY invariant READ, 76 = 76) |
| F | e6e23132 | **RVFL1** NO KILL | **e8eeaa56ced8** | R368 A$ commodity price at the total real exchange rate; R369 mining companion re-minted in A$ (779 parameters) |
| RV4 | (this commit) | RV4C1 by citation | e8eeaa56ced8 | T3: 10 PHASE + 8 landing examples ALL WALLS PASS; full comparator 38/38, 0 failed; overlays, paper §11, KL, readiness matrix |

**What changed in the model's behaviour.** Monetary GDP on +100 bp −0.273 / −0.336 / −0.343 (R0 / MCE / HY; was −0.277 / −0.332 /
−0.349). The permanent +10 % commodity rise: GDP +0.52 / +0.47 / +0.49 (was +0.70 / +0.62 / +0.65; now ~1.5× its band edge, was 2×),
business investment R0 +1.79 % (was +2.27), consumption +0.48 / +0.52 / +0.48 (under D2′'s 0.72), year-ended CPI into its band in R0 and HY,
R0's long-run policy rate out of its band (+0.082, band ≥ 0.12). A +100 bp neutral-rate move now lifts the MCE 10-year +0.72 pp (was
−0.003). The forward solves are ~145× less horizon-dependent (W3E-R witness 2.54e-3 → 1.75e-5). D2 25/23/24; no cell beyond 2× its edge.

**Things that went wrong and were caught (none was a measurement):**
- RVEL1 KILL at D5: the HY exhibit's compile invariant hard-coded one lead chain; R366 makes two. Reverted; the restatement was put to the
  principal (R372) rather than made after the result. Lesson filed: a structural invariant typed into a gate is part of a row's spec.
- E2 attempt 1: an apostrophe in a MATLAB report string from my apply script; the chains now run `checkcode` on changed .m files.
- F attempt 1: a mining.m control asserted the old law's literal text; restated to R369's law (same purpose).
- F's launch trigger printed FIRES without measuring (`launch_comp` called without Dynare); resumed at the trigger, now an INCOMPLETE stop.
- Check Y's Y-S2 flagged RV1.3's assert; adjudicated a false positive, the guard tightened (the slice must assign the asserted name) with NC5.

**Paper and documents.** §11 was re-read against the new table: much of its prose predated RV (term premium −0.04/−0.08 → −0.02/−0.07; the
term-premium dwelling sign clause was wrong for R0/HY; the Australian-suite table and commodity paragraph carried an older vintage). All
re-quoted from the class table and the new comparator run. Dimensions 488/416/186/779. The readiness matrix is re-scored for RV: every
verdict unchanged.

**Left for you.** RV2.7 (RVQ9, the consumption target's timing) is PARKED: its recommended fix is unavailable and I had no alternative to
recommend, so I did not rule it. Three small items reported at §1.-1060 (wages.mod's block regressor kept, AU_ABS untagged, pf_phase3_probe's
own map), none owed. The ledger: 515/544 rows LANDED/RULED, 0 OPEN, 7 PARKED.

---

# Programme RV — overnight report, 2026-10-27/28 (first night; kept as written)

<!-- model-sha1: 66a8577367429b5cfe6525977230deaa725ed535 | written: 2026-10-28 07:40, finalised 10:20 after RV2BL1 -->

**Record now:** joint blob **66a857736742**, landing battery **RV2BL1** (register §1.-1057, Amendment 50). Nothing was pushed. RV4 (the
phase close) was not started.

## 1. What landed

| step | commit | battery token | joint blob | what it is |
|---|---|---|---|---|
| RV0 | c62c887c | none owed (key = SPNKL1) | 1f2de835 | text, guards (Checks UP, DN, RH), disclosures, unit-class sentences, register header, tag guard (RV1.1) |
| RV1 | 54067129 | none owed (R97: blob reproduced byte for byte) | 1f2de835 | RV1.2 real convergence flag in `financial.m`; RV1.5 PF cache key; RV1.6/RV1.7 comments and labels |
| RV2.2 | a13220a8 | **RV2AL2** NO KILL (key 680141aa) | **202c5f3f0ac1** | the US Phillips curve, US rule and foreign competitor price read their percent drivers with no `/100` |
| RV2.6 + RV2.4 | a99febe0 | **RV2BL1** NO KILL (key e7805842) | **66a857736742** | dead `AU_W_O` law and its two coefficients out of the joint model (782 → 780 parameters); REPORTING-ONLY marks; S5 placeholder. Class table identical to RV2AL2's in all three regimes |
| RV3 rulings | e50661c0 | none owed (no model change) | 202c5f3f0ac1 | Tier 0 reads; R360–R362; the questions entry §1.-1056 |

RV2AL2 in one line: D0 the same 13 standing rows at their pins, D1 PASS, D2 24/23/23 unchanged, D2′ PASS, D3 the same 6 standing, D4
disclosed, D5 PASS (W3e true); eight landing examples WALLS PASS; Check SEC PASS; sweep 42/42.

RV2BL1 in one line: C1 joint null PASS (3018 code lines identical once comments and the two names are removed); the same D-rows as RV2AL2
(D0 13 standing at their pins, D2 24/23/23, D3 6 standing); eight examples WALLS PASS; Check UP 0 OPEN after the re-pin; the paper's
parameter count updated to 780 (Check I); sweep 42/42.

## 2. What was ruled provisionally, and on what measurement

| ruling | question | taken | the measurement it rests on |
|---|---|---|---|
| R354 | RVQ2, US bridges | fix both | units read off the laws: percent gap into %/q rates, %/q into a percent level |
| R355 | E7, AU_YHAT_NM mining trend | disclose, not built | history de-drifts every leg with constants, simulation with AU_G_QNM; fixing one leg would not make it consistent |
| R356 | RVQ11, forward 10-year impact | disclose | MCE +0.4385, HY +0.4658 = the 40-quarter mean of the model's own rate path to 1e-4; rule smoothing 0.9615 |
| R357 | RVQ14, FX pass-through | disclose | the CPI import weight 0.2162 is ported, with no AU estimate to test |
| R358 | RVQ12, world demand long run | disclose | the N4.1 permanent-gap class (R108), a closed design |
| R359 | RVQ4, MCE reference path | keep, disclose | reference vs no-shock path differ by up to 1.1e-3 / 5.1e-3, entering both solves identically |
| R360 | RVQ8 + RV2.4, dead objects | narrowest dynamics-neutral form | Check UP: two unread coefficients; the joint model already owns AU_W_O by the level identity |
| R361 | RVQ13, oil real side | disclose | fuel +10 % held 8 q: consumption −0.032 % (R0), −0.035 % (MCE); carried by the terms-of-trade loss and the rate |
| R362 | RVQ15, MCE consumption on sustained G | disclose | MCE consumption +0.50 % at Q18 through PV_YH (+0.51), absent in R0 |
| R363 | RVQ10, term premium's FX leg (RV3.1) | disclose | in the FX block's own OLS frame (control reproduces au_s_rho 0.979791 to 2e-7): the reference's real long-rate differential −0.064 per %/q, Newey–West t −0.09; the reference's port value rejected, t +2.65 |

## 3. What was killed or parked, and why

- **RV2.3 (E8, mining capital depreciating at its own rate) was killed at RV2AL1 and reverted.** D0 found one new row: the government-wealth
  gap after a temporary inflation-target shock, R0, −0.0502 against a 0.05 tolerance (record −0.0496). A bisect in the clone gave RV2.3 alone
  −0.050239 and RV2.2 alone −0.049572, so RV2.3 is the cause. The same row is owned by R350, which ruled it through at −0.0523. Extending
  that ruling is your call. **Recommended:** re-land RV2.3 under R350.
- **RV1.3 (the forward UIP present value's terminal) was parked at the batch-A screen.** It cuts the forward solves' horizon sensitivity
  about 140-fold, so W3E-R's negative truncation control (R287) no longer fires and the gate reads VOID. The control is yours to restate.

## 4. What is left for you

The nine questions in register §1.-1056, each with a recommendation:

1. RV2.3 re-land under R350 (recommended yes).
2. RVQ1: the A$ commodity price at the total real exchange rate (recommended yes, with SP.H5's tests).
3. RVQ3b: restate W3E-R's control and land RV1.3 (recommended yes).
4. RVQ5: add the neutral-rate leg to the forward 10-year. Measured tonight: R0's 10-year moves +1.00 per +1 pp of AU_IBAR, MCE's −0.003 (recommended add).
5. RVQ6: dwelling real rates on model-consistent expected inflation in MCE.
6. RVQ7: re-mint the mining companion (decide with RVQ1).
7. RVQ9: the consumption target's timing; the recommended fix is blocked by the PAC API.
8. The RV2.6 remainder: deletions that change the endogenous set.
9. Nothing further on RV3.1: R363 measured it and disclosed it (no build). Re-open only if you want the leg imposed against the estimate.

RV4, the phase close (T3, 5–6 hours), is yours to start.

## 5. The ten class-table cells that moved most against 1f2de835

Ranked by absolute change in the peak value (`tools/ct_top_moves.py`, record class table at 1f2de835 against the live one at RV2BL1;
`evidence/rv2bc/ct_top_moves_RV2BL1.txt`). All of it is RV2.2's: RV2BL1 moved no cell.

| shock | leg | regime | 1f2de835 | now | change |
|---|---|---|---|---|---|
| eps_s | exports_pct | MCE | -2.8271 | -2.8329 | -0.0058 |
| eps_s | exports_pct | HY | -2.8402 | -2.8458 | -0.0056 |
| eps_s | business_investment_pct | HY | -1.0943 | -1.0970 | -0.0027 |
| eps_s | gdp_pct | HY | -1.1082 | -1.1108 | -0.0026 |
| eps_s | gdp_pct | MCE | -1.0845 | -1.0870 | -0.0025 |
| eps_s | imports_pct | MCE | +0.7672 | +0.7654 | -0.0018 |
| eps_s | imports_pct | HY | +0.7175 | +0.7158 | -0.0017 |
| eps_s | business_investment_pct | MCE | -0.7912 | -0.7928 | -0.0016 |
| eps_s | exports_pct | R0 | -2.8519 | -2.8533 | -0.0014 |
| eps_i | exports_pct | HY | -0.3424 | -0.3434 | -0.0010 |

Nothing moved by more than 0.006. The largest moves are the 10 % appreciation's trade and output responses in the forward regimes.
