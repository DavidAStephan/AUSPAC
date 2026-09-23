# ROW IG1 (= MI7a) — why the sector layer's projection does not add up: DIAGNOSIS, not a build (register §1.-531)
<!-- 2026-09-23, model consumption_joint.mod md5 aef246367e2c (L117B, IG0 landed). Evidence: evidence/ig1_drift_diag.txt (R0, T = 200, default baseline). -->

## Measured `[stated]`
No-shock path, share of GDP (%) at Q1 → Q200 and growth (%/q) over Q1–40 / Q80–120 / Q160–200:

| object | share Q1 → Q200 | Δ pp | growth Q1–40 | Q80–120 | Q160–200 |
|---|---|---|---|---|---|
| GDP `AU_YER` | — | — | 0.567 | 0.543 | 0.550 |
| dwellings VA `AU_Q_DW` | 8.518 → 7.142 | **−1.376** | **0.369** | 0.478 | 0.524 |
| mining VA | 10.650 → 10.038 | −0.612 | 0.461 | 0.533 | 0.550 |
| market VA | 54.488 → 55.344 | +0.856 | 0.592 | 0.547 | 0.550 |
| non-market VA | 17.579 → 18.103 | +0.524 | 0.623 | 0.547 | 0.550 |
| farm VA | 2.082 → 2.096 | +0.014 | 0.553 | 0.553 | 0.553 |
| TLS (IO-weighted, IG0) | 6.412 → 6.335 | −0.077 | | | |
| **discrepancy `AU_SD`** | 0.272 → 0.943 | **+0.671** | | | |
| consumption | 50.48 → 52.12 | +1.64 | 0.664 | 0.538 | 0.549 |
| business investment | 15.05 → 13.25 | −1.81 | 0.324 | 0.546 | 0.552 |
| **dwelling investment `AU_IH`** | 5.82 → 5.27 | −0.55 | **0.285** | 0.551 | 0.552 |
| exports / imports | 25.07 → 24.06 / 23.47 → 22.27 | −1.01 / −1.20 | | | |

The chain: `AU_Q_DW = exp(0.95·AU_KDW_L(−1) + 0.05·AU_ELS_L + gap + adj)`; `AU_KDW_L = au_g_y/100 + lag + AU_K_DW_G`; `AU_K_DW_G` smooths
`dlog(AU_IH) − AU_G_QNM/100` at `δ_h + g` = 0.0127/q (half-life ≈ 54 q). Measured `AU_K_DW_G` −0.00136 / −0.00169 / −0.00062 / −0.00023 at
Q1 / Q40 / Q120 / Q200. Dwelling investment grows only 0.285 %/q over the first 40 quarters (its PAC host closing its launch position), the
capital stock integrates that, and the lost LEVEL is permanent: by Q200 the stock still grows 0.03 %/q below trend and the dwellings VA share
has lost 1.38 pp.

## What it means
1. **The workflow's first suspect is confirmed, but it is not a trend error in the capacity law.** `au_g_y`, `au_g_ih` and `AU_G_QNM` are all
   0.552618 (R69's derived rate); the law is internally consistent. The dwellings sector follows its own capital, and its capital follows the
   twin's own projection of dwelling investment, whose share of GDP falls 0.55 pp.
2. **The inconsistency is between two objects the IO tables tie together:** ownership-of-dwellings output and the RENT it supplies to
   consumption (`dw_c` = 0.177 of each $ of consumption is dwellings VA). On this path consumption's share rises 1.64 pp while dwelling capital's
   falls; nothing links them, so the gap lands in the discrepancy.
3. **Why IG1 cannot be skipped:** under IG2 market GVA becomes the residual `AU_YER − TLS − others`, so the +0.67 pp would move into market
   GVA — about +1.2 % on the no-shock market level by Q200 (0.67/54.5), a drifting demand gap, and goal 1 ("the unconditional solve closes gaps")
   broken by construction. That is the precondition MI7_SCOPE §4 predicted, now attributed.

## Options (the principal's to choose; I recommend (A))
- **(A) The PEER-A rent device now — IG4's option d2 pulled forward.** Split consumption into `AU_C_RENT = xr·exp(AU_KDW_L(−1))` (PEER-A
  `cre = xrcre·kdw(−1)`, :1576) and non-rent consumption `AU_C_NR` (the existing PAC host, re-targeted to non-rent); OD VA and rent then share
  one driver, so the dwellings piece of the discrepancy closes BY CONSTRUCTION, on history and projection alike. It is the PEER-A form, it is what
  G7 asks for, and IG4 would build it anyway. Cost: a consumption-block change — the consumption IRFs move (rent no longer responds to income or
  rates in the short run) and the class table must be re-read; its own spec and landing battery. Mining's −0.61 pp is left to IG3's buffers.
- **(B) The disclosed fallback:** reference the discrepancy share to its own no-shock path (the ROW 10.2r `X_*REF` device), so IG2's residual
  sees only shock-induced deviations. Cheap and behaviour-free, but it hard-codes the drift as a reference, which the workflow itself calls the
  fallback, and it leaves OD output and rent inconsistent.
- **(C) Re-examine the dwelling-investment projection** (why `AU_IH` grows at half the trend rate for 40 quarters). A behavioural question about
  the housing PAC host's launch, not a sector-layer one; it would not remove the structural gap in (2).

## Status
Nothing built for IG1; no model file changed by this diagnosis. IG2 is blocked on this choice.

## ⛔ CORRECTION (same day, after the ruling): the "slow initial growth" is two LAUNCH-SEAM artefacts, not dwelling economics
Evidence: `evidence/ig1_ih_diag.txt` (term-by-term decomposition of `diff(log(AU_IH))`), `_w1` variants (rebase window 1 q), and the dbase
history of `AU_K_DW_G`.

1. **Dwelling INVESTMENT is not slow; it spikes and unwinds.** At projection Q1 `AU_IH` jumps **+10.4 %**: the host's error correction reads
   the LAST HISTORY target (+13.6 % above actual — on history that gap is offset by a host residual of about −8.5 %/q), while the projection has
   already zeroed the host residual; one quarter later the rebased target (≈ 2 % below launch `AU_IH`) takes over, and `AU_IH` error-corrects
   back down for ~20 quarters. The house-price capital-gains leg adds +1.2..+2.0 pp in Q1–Q4 as `AU_PH_GAP` also jumps (−4.9 → +7.9 %).
   ⭐ By Q200 `AU_IH` is back at its PRE-spike launch share (5.27 % of GDP at Q0 and at Q200). The "0.285 %/q over Q1–40" above was measured
   FROM the post-spike Q1 — it is the unwinding. The rebase window is not the cause (window 1 q: 5.39 % / dwellings VA 7.27 %, vs 5.27 / 7.14).
2. **Dwellings OUTPUT falls because the dwelling-capital index inherits a state defined against a different growth rate.** `AU_K_DW_G`
   smooths `dlog(AU_IH) − AU_G_QNM/100`, and on HISTORY `AU_G_QNM` = 0.75 %/q (the full-sample rate) while the projection uses 0.5526 (R69).
   Measured: `AU_K_DW_G` = **−0.261 %/q at 2026Q1** (history mean dlogIH 0.54 %/q, last 40 q 0.15 %/q, against 0.75). At launch the de-drift
   rate drops to 0.5526 but the state is not re-based, and `AU_KDW_L` ACCUMULATES it: −0.261/1.27 ≈ **−20 % on the dwelling-capital level**
   in the long run, of which ≈ −0.197/1.27 ≈ −15 pp is the rate mismatch alone and ≈ −5 pp the genuine recent investment slump `[inferred from
   the recurrence, not yet measured by a counterfactual run]`. × κ_qh = 0.95 → most of the −1.38 pp dwellings share loss.
   This is the R69 class ("a constant added to an accumulating level every quarter"), across the history/projection seam.

**Consequence for the ruling.** Option (A) — the PEER-A rent device — was chosen on the uncorrected diagnosis. It still fixes a real
inconsistency (OD output and rent share no driver), but the drift's main source is a seam defect in `AU_K_DW_G` that option (A) would
propagate into rent (rent ∝ the same mis-accumulated stock). The cheaper, prior fix is the workflow's own IG1 (i): re-base `AU_K_DW_G` at
launch to the projection's de-drift rate (or build its history against `AU_G_QNM`'s projection value), then re-measure the drift. Put back to
the principal; nothing built.
