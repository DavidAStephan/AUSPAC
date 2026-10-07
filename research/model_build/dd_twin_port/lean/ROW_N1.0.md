# ROW N1.0 — the trend-OFF baseline's de-drift rates are aligned with its flat drivers — PRE-REGISTRATION

Harness row (`auspac/parity/auspac_baseline.m`), no model change. Opened by N1.1's L99A revert (§1.-455); re-scoped 2026-09-17 when
§1.-452 item 3's `theta_dem` reopening was WITHDRAWN against §1.-220 (the principal: the fix is ALIGNMENT, never `theta_dem > 0`).
Script `research/model_build/programmes/dd_form_production_2026-09-16/apply_N1_0.py` (1 anchor, `--root` required). Lands AFTER N1.2b (one change per battery).

## Measured defect (scratch `n10_drift.m`, R0, T=400, the model of record)
| baseline | gap Q1 → Q400 | drift/q (Q300–400) | `AU_G_QNM` |
|---|---|---|---|
| trend-OFF, res_carry none (pf_phase2's HISTORICAL leg) | −0.027 → **+0.425** | **+1.0e-3** | 0.75 (historical constant) |
| trend-ON, res_carry none | −0.029 → +0.041 | +4.6e-5 | 0.556 (derived BGP) |
| trend-ON, default carry | −0.042 → −0.081 | +4.2e-5 | 0.556 |
Under trend-OFF every driver is flat but `AU_G_QNM`/`AU_G_WORLD`/`AU_G_IAD` keep their HISTORICAL constants (the setter lives inside
`if opts.trend`), so the demand accumulator subtracts 0.75 %/q nothing grows at, and `AU_QN_NM_L` FALLS −3.0e-3/q through `AU_WDR_DD`.

## Change
Under `trend=false` the three rate series are set to 0 (the growth rate of their own flat drivers). Trend-ON is byte-identical.

## Smoke (clone3, N1.0 on the model of record + N1.2b's ramp fix)
- trend-OFF drift **+1.0e-3 → +2.1e-4/q** (gap @Q400 +0.425 → +0.077); both trend-ON baselines unchanged to the printed digit.
- `pf_phase2` (landing tier): **PASS**; R51 STATE **ABSENT = pin**; most-parked host still **`AU_IB_NM`**, p **0.148 → 0.055**, margin
  **−0.002 → −0.0945**: the knife edge that flipped R51 three times (§1.-444/-446/-449) was largely this harness drift.
- The residual trend-OFF drift is the SECOND misalignment, NOT in this row: typed growth constants `au_g_x/c/ib/ih/g/m/y = 0.75`
  against the twin's BGP 0.556 %/q (exports −1.44e-3/q on trend-OFF; +4e-5/q residual on trend-ON) → row **N1.0b**.

## Reach and predictions (fast battery, on top of N1.2b's battery of record)
Only `pf_phase2_probe`'s trend-OFF legs (the only battery caller of `trend=false`).
- P1 NO KILL; D0 OPEN with no new failure (the LR probe is trend-ON); D1–D5 PASS.
- P2 every report IDENTICAL to N1.2b's battery except `pf_phase2_report.txt`'s trend-OFF lines (historical seed residual, the retired
  PESTARH negative control, the R51 p-table).
- P3 R51 STATE ABSENT, host `AU_IB_NM`, p ≈ 0.055; Check SD PASS (same host; the p trajectory breaks monotonicity, disclosed).
- P4 the retired-derivation negative control still REFUSES (it did in the smoke).
KILL: any D-line kill; an R51 state change; any non-`pf_phase2` report difference.
