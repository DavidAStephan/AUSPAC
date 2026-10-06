# ROW BL1 — demand-host launch continuity: the rebase add-factors at the LAUNCH-QUARTER distance (prerequisite of IG7c; register §1.-570)
<!-- written 2026-09-24 BEFORE any measurement, under "ok implement the remaining items ... skip review". Model of record f5622a16afb9. -->

**Written for:** the session that builds it and the principal reading the result.

## Why (measured, `evidence/ig7c_launch_seam_sectors.txt`, on the IG7c build — the sector layer is the record's)
GDP jumps **+1.3 % at Q1** of the no-shock projection (694.0 → 703.1 $bn):
- dwelling investment **+11 %** (37.0 → 41.0);
- business investment **+3.2 %** (102.8 → 106.1);
- exports +1.0 %;
- the launch discrepancy (0.83 $bn) moved into the market level by design (IG2).

Market GVA, the demand residual, jumps +2.25 %, and market GOS +5.8 %, which killed IG7c's P3′ (§1.-569).

`[inferred]` The rebase sets each demand target's add-factor at the **launch-WINDOW mean** (12 q) of the host's distance to its target.
RW1c moved the wage and price LEVEL anchors to the launch-quarter distance, and its spec kept the demand targets on the window ("which
averages a cycle in composition"). That choice was the session's, not a ruling.

## The change (Tier 0 first, behind `TWIN_REBASE_LAUNCHQ=1`; the default is unchanged until the row lands)
In `twin_baseline.m`'s rebase loop the distance becomes `D = log X(last) − target(last)` instead of the window mean, for every RB host. It is
the RW1c doctrine: the projection starts with no pull from a cycle average.

## Bars (pre-registered)
- **Q1:** the no-shock Q1 growth of GDP, dwelling investment and business investment is each within ±1 % of its launch-window mean
  quarterly growth.
- **Q2:** the calibration closes; no-shock inflation Q4–Q8 within 2.5 ± 0.5 %.
- **Q3:** the no-shock u-gap peak (Q1–Q40) does not exceed the record's (+0.91) by more than 0.1 pp.
- **Q4:** the mini holds its walls. The landing battery shows no new D0 failure, no lost D3 sign, D4/D5 PASS and D2′ 0 implausible — every
  D-row read.
- **Reported:**
  - each host's D (window vs launch quarter);
  - the market GVA Q1 jump;
  - the monetary cells.

## Kill clauses
Q1–Q4; a guard failing for a reason not named here.

## ⛔ BL1 as specified: KILLED at Tier 0 (`evidence/bl1_t0.txt`) — the diagnosis is the result
- **Q1 fails:** the launch-quarter D left the Q1 jumps UNCHANGED (IH +10.39 % vs +10.39, GDP +1.30 vs +1.30).
- **Q2 fails:** the calibration did not close in 14 passes.
- Q3 passes.

**The add-factor cannot move Q1:** the host reads its target at (−1).

**Measured (`evidence/bl1_host_residuals.txt`):** the dwelling host's HISTORY residual is −8 to −10.6 % EVERY quarter (12-q mean −9.3 %). The
dwelling target sits 16 % above actual investment (window-mean D −0.16), so the EC term pushes ≈ +9 %/q, and the residual cancels it. Mining
investment: residual mean −8.1 %. On the projection the rebase shifts the target by D, but at Q1 the host still reads the UNSHIFTED history
target: the RW1b/`pqshift` launch-state seam, on every demand target.

## ROW BL1b — every 'T' target's LAUNCH STATE shifted by its add-factor (the `pqshift`/`nmshift` pattern), PRE-REGISTERED BEFORE MEASURING
- `twin_baseline.m` (switch `TWIN_REBASE_TGTSHIFT=1` at Tier 0): each rebased target's `init` series carries its add-factor, so the host reads
  at Q1 the target the projection uses. Growth-neutrality terms read differences, so they are unchanged.
- The 'H'-mode host (IG) is untouched: its add-factor is on the host residual.
- **Bars Q1–Q4 unchanged.**

### BL1b measured
- **Tier 0** (`evidence/bl1b_t0.txt`), no-shock Q1 growth, record → BL1b:
  - dwelling investment +10.39 → +1.54 %;
  - business investment +3.14 → +2.00 %;
  - GDP +1.30 → +1.11 %.
- **Q1–Q3 PASS:** the calibration closes (6 passes); inflation Q4–Q8 2.33–2.47; u-gap peak 0.90 → 0.85; monetary cells unchanged (consumption
  −0.649 @Q13).
- **Mini:** 288 / 0 / 0.
- **L130A: D1 KILL.** The PF phase-0 equivalence wall (PF must reproduce the backward path) failed, 8.5 on `AU_KB`.
  - Measured cause: `init` carries Dynare's AUXILIARY lag series computed from the UNSHIFTED targets (`AUX_ENDO_LAG_114_1 = AU_IB_M_O(-1)`).
    The backward simulator rebuilds them; the PF harness reads them from `init`.
  - Fixed in `twin_baseline.m`: after the launch-state shifts, the auxiliaries are recomputed by the model's own
    `dynamic_set_auxiliary_series`. PF phase-0 then PASSES with worst |PF − backward| 0.000e+00.
  - L130A's MCE/HY cells ran on the stale auxiliaries ⇒ re-run as **L130B**.
