# IG2-T0 — does the closed-loop model close the demand gap once market GVA is the demand residual? (register §1.-537, §1.-538)
<!-- 2026-09-23. Tier 0, R0 backward, SCRATCH copies only; the model of record consumption_joint.mod dd2caa585727 is untouched.
     Scripts: make_ig2t0_scratch.py (writes the scratch copies a/b/c/d), ig2t0_diag.m (driver). Evidence: evidence/ig2t0_*.txt -->

**Written for:** the principal, before IG2 is built.

> ⛔ **CORRECTED THE SAME DAY (§1.-538).** The first version of this page (§1.-537) said the market demand gap "does not close and is
> still moving", and it said a launch re-base "is not an option: it cannot remove a drift". **Both claims are withdrawn, and so is the
> recommendation of option A built on them.** A decomposition run after the principal ruled A (control PASS, 4.7e-14) shows the P-8 gap
> is a **launch LEVEL, not a drift**. Its change over 400 quarters in form (a) is −0.02, against −0.99 for today's accumulator. And a
> market-potential scalar calibrated like YUP/NADD **closes it**. Both A variants were then measured, and both leave the gap *wider*. The
> ruling was taken on the uncorrected framing, so it is put back to the principal, not overridden.

## Verdict
**Form (a) plus a third steady-state scalar on market potential ("MUP") closes all three gaps on the no-shock path**: the output gap, the
u-gap and the market demand gap. The discrepancy is zero to 3e-16. Today's model leaves the market gap at −0.24 (Q200) / −0.54 (Q400). So
IG2 built this way closes the gap *better* than the model of record.

## What was run
All forms make market non-mining GVA the exact level residual, `AU_Q_NM = AU_YER − AU_TLS − AU_SD − ΣQ_other`. `AU_SD` becomes exogenous:
history = ABS, **0 on the projection**. The launch discrepancy (0.831 $bn) goes into the market *level*, with `AU_QADJ_NM` +0.0022 so the
gap is continuous. Every form is re-calibrated by `unconditional_close.m`'s pass-1 rule at T = 400, the record's own horizon.
- **(a) direct:** `AU_YHAT_NM_DEM = w_qn_nm·(log AU_Q_NM − AU_QN_NM_L − AU_QADJ_NM)`.
- **(b) reconciled:** the accumulator is kept, error-corrected to (a)'s gap at production's θ_E = 0.10.
- **A1:** (a), with market capacity = ECB-MC's aggregate CES potential × (1 − TLS share) less the other sectors' capacities.
- **A2:** (a), with aggregate potential built up from the five sector capacities, so that with SD = 0 the output gap is log(ΣGVA/Σcapacity)
  less a launch offset. A sector's capacity is its own M1 level law with its gap term set to zero.
- **(a) + MUP:** (a), plus a third calibrated scalar added to `AU_QADJ_NM`. It is iterated with YUP and NADD until the terminal market gap is
  also zero (`mup += YHAT(T)/w_qn_nm`).

**Controls (clause 4), all PASS:**
- On the unchanged model the driver reproduces `rebase_calibration.txt`'s terminal gaps exactly (+0.001869 % / +0.004363 pp).
- The sector decomposition's weighted sum reproduces ΣQ/Σcap − 1 to 4.7e-14.
- History reproduces by construction in every form.

## The numbers (R0 no-shock, re-calibrated; market gap ×100 in the accumulator's GDP-weighted log points)
| form | market gap Q1 / Q20 / Q100 / Q200 / Q400 | change Q1→Q400 | Y gap % Q20 / Q400 | u-gap pp Q20 / Q400 | YUP / NADD / MUP |
|---|---|---|---|---|---|
| control (today, record cal.) | +0.45 / +0.67 / −0.13 / **−0.24** / **−0.54** | −0.99 | +0.20 / +0.002 | −0.01 / +0.004 | −0.00127 / −0.00356 / — |
| (a) direct | +0.63 / +1.13 / +0.44 / +0.53 / +0.61 | **−0.02** | +0.39 / +0.004 | −0.13 / −0.001 | +0.00197 / −0.00304 / — |
| (b) θ_E = 0.1 | +0.45 / +0.96 / +0.41 / +0.52 / +0.59 | +0.14 | +0.39 / +0.004 | −0.12 / −0.001 | +0.00192 / −0.00305 / — |
| A1 (market capacity by subtraction) | +0.54 / +1.00 / +0.54 / +0.69 / +0.79 | +0.25 | +0.47 / +0.003 | −0.17 / −0.000 | +0.00246 / −0.00301 / — |
| A2 (potential by aggregation) | +0.63 / +1.00 / +0.53 / +0.66 / +0.75 | +0.12 | +0.50 / +0.004 | −0.17 / +0.000 | +0.00380 / −0.00360 / — |
| **(a) + MUP** | **−0.08 / +0.53 / −0.17 / −0.07 / −0.002** | +0.08 | +0.40 / +0.004 | −0.13 / +0.001 | **+0.00023 / −0.00329 / +0.01209** |

max |SD|/GDP on the projection: control 1.4e-02, every scratch form ≤ 3.6e-16. Potential growth, last 40 q: 0.5525–0.5528 %/q in every form.

## What it means
1. **The drift that P-8 creates is closed by the model itself.** In form (a) the market residual absorbs the other sectors' shortfall
   (mining −0.62, dwellings −0.44 pp). Market capital and potential follow it, so the gap barely moves after Q1. The drift in today's model
   is the *accumulator* under-running that residual (−0.99 over 400 q). That is where the +0.65 pp discrepancy drift came from.
2. **What remains is a level set at launch.** The rebase removes the launch-window output gap from the demand targets but does nothing to
   the market sector's own level, so the market starts about 1.1 % above its CES potential and stays there. That is a steady-state
   consistency matter, the same class as YUP and NADD. **MUP = +0.0121** (market potential re-based up 1.2 %) closes it. YUP then falls
   back near zero (+0.0002), so less uniform demand boost is needed. At Q200 the market gap is −0.07, converging by R75's definition
   (Q100 −0.17 → Q200 −0.07, same sign, less than half).
3. **Why A1 and A2 do worse (measured, not argued).** The decomposition shows non-market output about **+9 % above its "capacity"**: at
   launch 9.93 %, at Q400 8.47 %. `AU_YHAT_NMK_DEM` carries a *level*, not a gap. Any sum of capacities therefore sits 2.34 % below the CES
   potential. A2's launch offset carries that 2.34 % into "output gap = 0". Non-market's excess then decays (about −1.5 pp over 400 q), and
   the market has to fill it. Potential by aggregation needs every sector's gap object to be a true gap first, and non-market's is not.
   That belongs to IG6.
4. **The transition is hotter in every P-8 form**: Q20 output gap +0.39…+0.50 against +0.20, u-gap −0.12…−0.17 against −0.01. It is
   disclosed, not diagnosed; IG2's spec pre-registers it.
5. **A seam found (lesson 1):** the control's own discrepancy steps from 0.12 % of GDP at Q0 to 0.28 % at Q1. Under P-8 that step lands in
   the market gap. IG2 owns it.

## The options, re-put (the principal's call; recommendation first)
- **A′ — build IG2 as form (a) + MUP (recommended).**
  - Exact on the discrepancy, and it closes the market gap at the terminal.
  - MUP is **calibrated by `unconditional_close.m` and written to `rebase_calibration.txt` with the model hash**, never typed, like YUP/NADD
    (Check RC then covers three scalars).
  - It also removes today's unwalled −0.54 market-gap drift.
  - Add the terminal market gap to Check RC's closure test so it cannot drift silently again.
- **A — potential by aggregation, as ruled.** Measured: it leaves the gap at +0.66 (Q200) and needs non-market's gap made a true gap first
  (IG6). It could be re-opened after IG6 as a consistency upgrade, not as the fix for this gap.
- **B — form (a) alone, disclosed.** A constant +0.5…+0.6 market-gap level for ever.
