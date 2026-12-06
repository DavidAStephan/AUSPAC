<!-- model-sha1: f6c35d675e6fd0d808635965351f474a02b0323e | written: 2026-12-05 | resolved: 2026-12-05 (evening) -->
# Programme RW: the TODOs left after Stage 5, and how each was resolved

Each was a claim the drafters and verifiers could not verify from an artefact on the record, marked in red in `main_rw.pdf`.
On 2026-12-05 the principal asked for the probes to be run to fill them. All the runs were on the model of record (joint f6c35d675e6f).
- **Chain A** (`tools/todo_chain_a.sh`, log `tools/todo_chain_a.log`):
  - the LR probe in R0 at T=400 with its dump;
  - the LR probe in all three regimes at T=200: **1,064 PASS / 55 FAIL** (it was 1,032 / 87 on 662c5b76bc38);
  - the calibrated-leg sensitivity;
  - the BGP coherence probe: WALLS PASS.
- **Chain B** (`tools/todo_chain_b.sh`, log `tools/todo_chain_b.log`):
  - `tools/rw_todo_probe.m`, which writes `evidence/rw_todo_probe_report.txt`;
  - the announced-for-Q20 rate rise in MCE and HY (`evidence/out_RW_announced_q20_{MCE,HY}/`);
  - the seven `PHASE_OC_*` optimal-control examples.
- **Helper:** `tools/trade_residual_tests.py` writes `evidence/trade_residual_tests.txt`.

Every number now in the paper carries a `%` source comment beside it.

## Still open
- **W06a:182, :359.** The dynamic-contribution charts, from generator G7. They are deferred by R507: G7 is built after the restructure lands.
- ~~**W08 (recursive OOS evaluation and episode replays).**~~ **DONE 2026-12-06** (register §1.-1244).
  - The recursive tier cannot run on f6c35d675e6f: R387 stops every origin, with the rule's long-run inflation response 0.43–0.80 on short samples.
  - The relaunch tier ran at 53 of 58 origins and all 43 headline origins (`results/rw_oos/RESULTS.md`).
  - W08, Appendix G and W07:621 are updated.
  - The episode replays were not re-run, and the paper says so.

## Resolved

### W02_glance.tex
- **NFA unit.** It is per cent of **quarterly** GDP:
  - the published ABS position, sign-reversed, measured from its 1993Q1–2026Q1 mean (−197.9);
  - the 2026Q2 launch value is +101.9, which is −96.0 per cent of quarterly GDP, about −24 per cent of annual.
  - Sources: `data/build_bop_nfa_q.py`, and the /400 bridge at `apply_review_rows.m:619`.
  - This closes STAGE2_WORKLIST item 2.
- **Sector balances.** Left as a source comment. AU_B_N is named ambiguously and is identically zero.
- **Coherence probe.** Re-run on f6c35d675e6f:
  - growth rates: potential 0.5528, GDP 0.5527, assumed 0.5537 per cent a quarter;
  - the potential-to-GDP gap is 0.0001, against a wall of 0.013.
- **Per-equation numbers.** Verified where each block is drafted.

### W04_supply.tex
- **Mining and dwelling share fall.** Traced from `rw_todo_probe` (B):
  - the mining cycle falls 11.9 log points over Q1→Q100;
  - dwellings: au_kappa_qh = 1, and IH/KH is 0.0118 → 0.0126 against δ_h 0.0072.
  - The capacity-to-investment link is marked inferred.

### W05b_pac.tex
- **User-cost gap and the IB_NM wedge.** The user-cost gap is +0.065; IB_NM sits +0.17 per cent over its target at Q400.
- **KB_NM in MCE and HY.** 0.83 in MCE and 0.88–0.89 in HY; the NAIRU arm is 0.86 / 0.94.
- **Mining.** 14.0 per cent under target at Q400 (14.2 at Q200).
- **Announced rate rise (line ~425).** +100 bp annualised at Q20, announced and credible. Business investment:

  | | MCE | HY |
  |---|---|---|
  | Q4 | −0.36 | −0.07 |
  | Q16 | −1.38 | −0.79 |
  | Q20 | −1.69 | −1.01 |
  | trough | −2.02 @Q27 | −2.04 @Q31 |

  - The ten-year yield is +0.13 / +0.18 pp at Q1 (MCE / HY).
  - The rule eases before the rise arrives: the policy rate is −0.23 / −0.08 pp at Q16.
  - The m=1 against native-form difference was **not** re-measured. The text says so and keeps the earlier build's 6.3e-5.

### W06a_other.tex
- **Wage-share comparison.** Removed; no artefact.
- **Exports residual.** Engle–Granger with dummies rejects at 5%: −3.85 against −3.74.
- **Imports.**
  - the speed rise is decomposed by the level step;
  - ADF −4.00;
  - the speed to 2019 is 0.29.
  - Source: `evidence/trade_residual_tests.txt`.

### W06b_other.tex
- **Sensitivity difference.** Now from the regenerated `calibrated_leg_sensitivity_report.txt`.
- **E_L history residual.** Cumulates to **+5.8** over 1997Q3–2026Q2. The earlier "about 11" is withdrawn.
- **Budget semi-elasticity.** Re-derived analytically, 0.4397.
- **NFA stocks.**
  - at Q200 and Q400, from the LR dumps;
  - for the commodity arm: −17.5 / −22.6 / −18.3 at Q200 (R0 / MCE / HY) and −26.9 at Q400 (R0).
- **Policy-smoothing table.** Eight response rows were added from `rw_todo_probe` (G); its control reproduces the class table exactly.

### W07_properties.tex
- **LR table and counts.**
  - the rows and the counts paragraph are refreshed: 1,064 / 55, of which R0 12, MCE 23, HY 20;
  - 17 supply failures, all KB_NM;
  - 38 temporary-shock failures: 21 capital or investment rows and 17 NFA rows.
- **User-cost strip.** It explains about **three-quarters** of the KB_NM shortfall, not all of it.
- **Six Q400 NFA values.** Read directly; they are CONVERGING, not PASS.
- **Resource share of exports.** 54 per cent of volumes, 46 per cent of values.
- **Fuel channel.** The CPI impact is +0.135 shipped and −0.067 with the fuel leg stripped (au_beta_fp set to zero in the probe; shipped 0.9253), so fuel carries the rise.
- **External-balance gap after the commodity rise.** Stated.
- **Cost-push price level.**
  - it peaks at about 1.1 per cent, then falls **below** its path by Q22–30;
  - "permanently higher" is withdrawn.
- **Consumption shock on potential.** +0.02 early, −0.01 to −0.025 near Q40, back within 0.005 by Q100.
- **Calibrated-leg ranges.** Re-run; the shipped row now matches the class table.
- **Optimal control (line ~652).** Quoted from the seven `PHASE_OC_*` reports (all WALLS PASS, 2026-12-05 20:44–21:59, f6c35d675e6f).
  - **Equal-weight plan, gap to the rule:**
    - R0: −1.24 pp at Q6;
    - HY: −1.38 pp at Q8;
    - MCE: −0.61 pp at Q12.
  - **Loss reduction:** 34 % (R0), 37 % (MCE), 40 % (HY).
  - **MCE mandate panel:** the balanced-approach mandate holds the rate 0.46 pp above the rule at Q4.
  - **R0 lower bound (3 %):** binds in 2 of 24 quarters, and the loss rises by less than 0.1 %.
  - **Commodity −20 % for eight quarters:**
    - largest cut: R0 −0.80 pp at Q6; MCE −0.42 pp at Q12;
    - loss reduction: 11 % (R0) and 17 % (MCE).
  - ⚠ **`PHASE_OC_EXAMPLE_SCN_MCE_FLOOR` no longer binds.**
    - The 2 % floor was set above the earlier optimum's 1.41 % trough; the optimum now bottoms at 3.54 %, so the floor has 0 of 24 quarters binding.
    - The example no longer exercises the floor.
    - The paper says so. The spec is the principal's to re-set; it was not changed here.
  - **Check SCN:** these seven runs refresh 7 of the 10 PHASE reports behind the SCN S8 allowance (row TX1, until 2026-12-12).

## Guard sweep after the runs (2026-12-05 22:01)
- **Result:** 49 PASS / 2 non-PASS / 1 allowed, of 52.
- **W:** standing; none of its inputs changed.
- **SCN:** allowed under row TX1.
- **RP (relative prices), FAIL, NEW.**
  - **Cause.** Chain A regenerated `auspac/probes/lr_neutrality_report.txt` on the model of record. The committed report and `relprice_pin.txt` were from UFF1 (662c5b76bc38). On f6c35d675e6f five rows have grown past the ratchet:

    | row | now | pin |
    |---|---|---|
    | eps_tot_perm relp_g, R0 | 0.224 | 0.118 |
    | eps_tot_perm relp_g, HY | 0.237 | 0.117 |
    | eps_wdr_perm relp_m, R0 | 0.731 | 0.627 |
    | eps_wdr_perm relp_m, MCE | 0.693 | 0.617 |
    | eps_wdr_perm relp_m, HY | 0.723 | 0.625 |

    Six eps_eff_wdr and eps_pop_wdr relp_m rows shrank.
  - **What it is.** A disclosure ratchet, not a wall. The growth came in with the landings since UFF1, which ran light batteries with no LR probe. This run is the first to see it.
  - **Not re-pinned.** A re-pin must carry its battery token (Check PP), so it belongs to the next battery. No paper claim reads these rows.

### appendix/F_solution.tex
- **Counts and KB_NM ranges.** Refreshed to the same LR run.
