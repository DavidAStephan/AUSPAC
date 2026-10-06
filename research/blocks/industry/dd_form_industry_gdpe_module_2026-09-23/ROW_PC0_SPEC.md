# ROW PC0′ — the price block compares ACTUAL price levels (register §1.-564; the principal: "ok do those 3 in order")
<!-- written 2026-09-24 BEFORE the build. Model of record 4d65f8f39529. Tier-0 evidence: ROW_IG7A_SPEC.md cases D/D2. -->

**Written for:** the session that builds it and the principal reading the result.

## Why (measured, §1.-563/§1.-564)
`AU_P_QNM_L` is the ACTUAL VA-deflator level, a raw cumulation of `100·Δlog PQ_NM`. The other price levels are NET of the anchor:
`X_L = X_L(−1) + π_X − PIBAR + π_ss + DEV`, whose actual level is `X_L + AU_P_STAR_L`. Eleven behavioural equations compare the two
kinds as if they were one. Under a permanent inflation-target shift (LR4), the accumulated anchor lag `AU_P_STAR_L` (−5.1 %) then leaks
into relative prices: the consumption deflator ends 5 % below wages, headline CPI 4.9 % below the VA deflator.
- Tier 0 case D2 (the fix below, projection only) makes the LR4 price AND real sides neutral.
- In the record, the 10-year rate gap `AU_I10Y_GAP` drifts without bound under LR4 (+438 at Q200); under D2 it reads 0.

The principal ruled out the other fix, redefining `AU_P_QNM_L` net of the anchor: "we can't deflate by a de-anchored price level".

## The change — every comparison in ACTUAL levels (`X_L + AU_P_STAR_L`); `AU_P_QNM_L` and every deflator unchanged
Model (`prices.mod`, `financial.mod`, `imports.mod`):

| equation | added term | why |
|---|---|---|
| `AU_PI_C` EC bracket | −(1−ω_pc)·`AU_P_STAR_L(-1)` | P_C and P_M actual, against actual P_QNM |
| `AU_PI_IB` EC | −ω_ib·`AU_P_STAR_L(-1)` | target ω·P_QNM + (1−ω)(P_M+S) against P_IB+S |
| `AU_PI_IH` EC | −ω_ih·`AU_P_STAR_L(-1)` | same |
| `AU_PI_X`, `AU_PI_M_NE`, `AU_PI_M_E`, `AU_PI_AU_FOOD` ECs | −`AU_P_STAR_L(-1)` | target is actual P_QNM plus a commodity leg |
| `AU_PI_AU_EN` EC | −(1−ω_en)·`AU_P_STAR_L(-1)` | target (1−ω)P_QNM + ω(P_M_E+S) against P_EN+S |
| `AU_PI_AU_EN` growth leg | +ω_en·Δ`AU_P_STAR_L` | the actual target's growth |
| `AU_RP_K` | +`AU_P_STAR_L` | (P_IB+S) − P_QNM |
| `AU_RPM_NE_GAP`, `AU_RPM_E_GAP` | +`AU_P_STAR_L` | (P_M+S) − P_QNM, read by the import target |

- **Reference 0, not a launch constant.** Every `*_L` level and `AU_P_STAR_L` start at 0 at the start of history, so actual = net + S
  needs no normalising constant.
- **Law = history.** The history recursions in `prices.m` (import, IB, IH, EN/FOOD, X) use the same gap, and their seeds keep "gap = 0 at
  the history start". The `AU_PI_C` history carries its EC leg in `res_AU_PI_C` (N3.3); its gap and `au_pc_lvl0` re-derive.
  `AU_RP_K`'s history (`financial.m`, C3 offset algebra) and the RPM histories (`imports.m`) take the same term.
- The stored star series (`AU_P_*_STAR_L`) keep their own definitions. The nominal reports `AU_VN_NM`/`AU_VN_AG` correctly read the
  actual `AU_P_QNM_L` and are unchanged.

## Predictions — WHAT to measure (bars pre-registered)
- **B1:** pilot ALL PASS (WALL 1 replication: every changed law equals its history).
- **B2 (Tier 0, R0, the built model):**
  - LR4 at Q200: |Δ(P_C − P_QNM)| < 0.05 %;
  - the labour-income flow `log COE − (P_C_L + P_STAR_L)/100 − NSTAR − PROD_LAB`: |Δ| < 0.05 % on LR1, LR2 and LR4;
  - the calibration closes;
  - no-shock inflation Q4–Q8 within 2.5 ± 0.5 %.
- **B3:** the mini holds its walls. No new FAIL/MOVING row. R82's two pinned cells (both PIBAR shocks) are reported, whichever way they
  move.
- **B4:** the landing battery shows no new D0 failure and no lost D3 sign.
- **Reported:**
  - the history shift of each re-generated series (max |Δ|);
  - re-estimated constants (`au_pc_lvl0`, `au_rpk_launch`, the import-target and user-cost OLS);
  - the monetary cells;
  - `AU_I10Y_GAP` under LR4.

## Kill clauses
B1–B4; a guard failing for a reason not named here. Revert from the archived patch.

## ⛔ PC0′ BUILT and REVERTED on its own B4 (landing battery L128A, 2026-09-24); the patch is archived for re-landing
Build: `apply_PC0.py` (6 files, 49 anchors).
- **Pilot run 1** aborted on `financial.m` C2's "ECM-zero at the family launch" control, the one reader outside `prices.m` that asserted the
  old gap. Fixed in the apply script and re-applied from a clean tree.

| bar | result |
|---|---|
| **B1** pilot | ALL PASS |
| **B2** Tier 0, R0, built (`evidence/pc0_t0.txt`) | LR4 Q200 Δ(P_C − P_QNM) −0.002; flow LR4/LR1/LR2 −0.002/−0.003/−0.003; the eight actual relative prices within 0.010; calibration closes; no-shock inflation Q4–Q8 2.30–2.45; `AU_I10Y_GAP` LR4 +0.0001 (record +438) — **PASS** |
| **B3** mini | 288 PASS, 0 FAIL, **0 MOVING** in all three regimes (R82's `LR4/eps_pibar_perm/MCE/RER`, the record's one MOVING row, now PASSES) — **PASS** |
| **B4** L128A | D1 PASS. D0: **17 NEW failures, all on `LR3/eps_pibar_au`** (R0 3, MCE 5, HY 9), and **6 pinned-OPEN cells HEALED**: LR3 HY RER; MCE NFA_GDP, X, Y_GAP, RER; LR4 MCE RER (both R82 cells). Guards: the standing Z, U, W, Q, TT, plus O and SEC (post-build). — **KILL** |

Re-estimates moved slightly:
- user-cost OLS: `au_rkb_i10y` 0.613 → 0.625, `au_rkb_ar_L1` 0.321 → 0.317, both significant;
- `au_rpk_launch`: −0.1293 → −0.1237.

**What the 17 are** (`evidence/pc0_reverted_L128A/`, the R0 dump `evidence/pc0_lr3_dump.txt`):
- The same rows were displaced in the RECORD, LARGER and of the OPPOSITE sign, and were accepted there as R75 CONVERGING. Examples
  (HY, Q200):

| row | record | PC0′ |
|---|---|---|
| K | +0.152 | −0.066 |
| KB_NM | +0.289 | −0.128 |
| consumption | +0.070 | −0.030 |
| G | +0.065 | −0.022 |
| GDP | +0.051 | −0.019 |

- Under PC0′ the slow mode (Phase N2's) peaks LATE. Consumption (HY) reads +0.003 / −0.049 / −0.030 at Q100/Q160/Q200, so R75's test
  (monotone, same sign, halving Q100→Q200) fails and the rows score FAIL/MOVING.
- The price side does what PC0′ was designed to do on this arm. The temporary anchor shock moves `AU_P_STAR_L` permanently (+3.62) while
  the actual VA deflator is unchanged, and every actual relative price is back within 0.01 by Q200.

**The IG5 precedent (§1.-553 → R82):** that build was reverted on new Phase-N2 slow-mode rows, archived, and re-landed once the principal
pinned those rows OPEN. Revert: `git checkout -- dd_twin`, pilot re-run, model md5 re-verified 4d65f8f3952978aa62d41b41725700c0.

## ⛔ CORRECTION and SECOND REVERT (2026-09-24, L128B): L128A ALSO FAILED D4/D5, which §1.-565 did not report
- **The re-landing under R83** (the principal: "ok implement what your recommend") was rebuilt and re-run as **L128B**, at the same model
  hash. D0 is identical: the 17 `LR3/eps_pibar_au` rows, the 6 cells HEALED.
- **But L128B, and L128A before it, also carry D4 anticipation FAIL (KILL) and D5 FAIL (KILL):** the `pf_e2_e3` wall **E2a** ("GDP and CPI
  inflation FALL in SR, TR and E2, both regimes") is false. The §1.-565 adjudication read D0 and D1 only, and so stated the kill
  incompletely; R83 was drafted on that incomplete reading.
- **The cell:** twin-R0, experiment E2 (both rate shocks). The CPI-inflation extremum over Q1–40 flips from **−0.0176 @Q4** (record) to
  **+0.0176 @Q23** (PC0′): a late positive overshoot now matches the initial fall.
  - The single-shock R0 response is unchanged (−0.015455 @Q4; wall P8 passes), and PF E2 and every other E2/E3 cell hold.
  - `[inferred]` The overshoot is PC0′'s neutrality at work: the tightening lowers CPI relative to the VA deflator, which the record left
    permanently lower and PC0′ brings back, a small late catch-up in inflation.
- **Verdict:** a correctness wall the ruling does not cover ⇒ REVERTED again. The tree is back on the record, md5 4d65f8f39529; L128B's
  scoreboard and `pf_e2_e3` report are archived. R83 is NOT written into STANDING_CLAUSES.

## ✅ LANDED on L128C (2026-09-24, register §1.-567) under R83 + R85 (STANDING_CLAUSES v20)
- **The build:** the same 49-anchor patch, plus R85's E2a window in `pf_e2_e3.m`.
- **D0:** 22 standing, none new after the R83 re-pin; 6 HEALED.
- **D1–D6:** D1, D2′, D3, D4 and D5 PASS; D6 disclosed.
- **D2 disclosure:** MCE `eps_s/business_investment_pct` leaves its band by 0.023 (a warning).
- **Guards:** Z and Q standing; U, W, TT and O PASS after the hand acts; SEC re-run.
