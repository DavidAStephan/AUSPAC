# dd-twin §1.-83 — the eff-regime ruling implemented; step (ii)'s opening attribution: WHAT CARRIES THE TRADE-PAIR DRIFT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81/§1.-82/§1.-83 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Principal-delegated ("implement what you recommend and keep working on implementation"),
continuing §1.-82 in the same session. Decision rules pre-registered in
`DECISION_RULE_step_ii.md` and `DECISION_RULE_step_ii_b.md` beside this file, each
written before its measurement and not edited after. Probe:
`dd_twin/probes/trade_drift_probe.m` (token `TRADE DRIFT PROBE: MEASURED`).
Production untouched; R6 holds.

---

## 1. The ruling implemented: `opts.eff_regime` defaults to `'terminal'`

The ITEM 2 recommendation — the session prompt's own, sharpened by the §1.-82
measurement — is now shipped: `twin_baseline` extrapolates `AU_EFF_L` at the
post-2008Q3 regime drift **0.144188 %/q** (derived from the series' trailing
constant-diff segment, never typed) by default. `'full'` is kept for sensitivity only.
The cost is disclosed in the code where the default is set: the twin's implied trend
growth moves below production's `g_y` = 0.75. The option remains inert when
`opts.trend` is false, so **no gate or parity path changed** — `opts.trend` itself
stays default-false, and my standing recommendation is that it stays so until step (ii)
closes the trade-pair drift (flipping it now would put every wall on a baseline whose
nominal side spirals — see §3).

## 2. The decomposition (part a): predictions vs outcomes, two of mine wrong

On the trend-ON baseline (shipped defaults), identity-anchored, late window:

| import target drift **+0.888 %/q** | contribution | share |
|---|---|---|
| index `au_m_abs·d(AU_IAD_L)` | +0.616 | 0.69 — **benign**: the index grows 0.616 vs GDP 0.636, it *tracks* |
| FX gap `gamma_m_w·d(AU_S_GAP)` | **+0.171** | 0.19 — the largest **pathological** share |
| output gap `chi_m_cyc_w·d(AU_Y_GAP)` | +0.101 | 0.11 |
| identity gap (control C1) | 1.7e-16 | exact |

Exports: target drift +1.014, of which world demand +1.092 (share 1.08) and the FX gap
−0.078. **PX held — exports are their own economics** (the target does what it is built
to do when world demand outgrows domestic GDP), so the §1.-82 hand-off is reclassified:
the export question is the **WDR window**, not the block.

**Recorded, not re-scored:** (i) my PM prediction — the output gap carries ≥ half the
non-index import drift — was **REFUTED** (it carries 0.37); (ii) part a's B signature
was a **rule defect**, written on the *total* target drift instead of the
*excess-over-GDP*, so it fires on a healthy GDP-tracking index. The economically
meaningful excess (+0.252 over GDP) is carried by the FX gap (+0.171) then the output
gap (+0.101), index −0.020.

## 3. The chain (part b): the S_GAP drift is a SYMPTOM, and the root is the output gap

`AU_S_GAP` drifts **−19.8 %/q** — but its law has `au_s_rho` = 0.942 < 1, so a
sustained drift is impossible unless the rate gap itself rises every quarter.
Pre-registered and confirmed:

* Quarterly inflation **accelerates** on the trend-ON baseline: 4.17 → 4.64 %/q across
  the late window (+0.0123 %/q per quarter; ~18 %/yr at the horizon — the nominal side
  is spiralling on the shipped trend-ON projection).
* `d(AU_U_GAP)` = −0.093 pp/q (Okun off the +0.118 %/q output-gap drift), the wage
  Phillips leg converts that into accelerating wages, prices follow, the Taylor rule
  chases (`d(AU_I_GAP)` +0.066), the 10y follows (+0.0339), and the S_GAP law's implied
  rate-gap drift matches the measured one at **ratio 1.002** (P3).

**CHAIN CONFIRMED**: Y_GAP → U_GAP → wages → prices → Taylor → I10Y → S_GAP. Candidate
**A (potential/actual coherence) is the root** even though C fired bigger by direct
share — the FX and rate gaps are the transmission, not the cause. No FX-block or
import-block edit is warranted; the §1.-81 candidates "the import target's constant /
relative-price component / GN term" are all **acquitted** — the block-vs-own-target
wedge is +0.121 %/q, small beside the target drift itself.

## 4. The WDR window is load-bearing (STAGE 3, sensitivity only — nothing shipped)

`AU_WDR_L` is extrapolated at its full-window drift **1.092 %/q**; its history's halves
differ ~2× (ratio 0.694). Unlike `AU_EFF_L` it has **no declared break structure**, so
no terminal segment is derivable and any window is a soft calibration. Re-simulated
with WDR at the second-half drift **0.758 %/q** (derived; one ~2.8e-04 window impurity
on the ratio, disclosed in the report — the in-probe control that caught it was
restated, not widened, when its premise proved wrong):

| late-window drift, %/q | WDR full | WDR 2nd-half |
|---|---|---|
| gY | +0.636 | +0.564 |
| gYstar | +0.518 | +0.523 |
| **d(AU_Y_GAP)** | **+0.118** | **+0.040** (−66%) |
| **d(AU_S_GAP)** | **−19.82** | **−7.19** (−64%) |
| d(M target) / d(X target) | +0.888 / +1.014 | +0.658 / +0.730 |

**Two thirds of the potential/actual wedge — and with it the nominal spiral — is the
world-demand extrapolation.** The remaining third (+0.040) is the genuinely structural
step (ii) residual.

## 5. Where this leaves step (ii), and the flag for the principal

* **Flagged, not ruled: the WDR window.** The delegation covers implementing a
  recommendation with a derivable basis; WDR has none (no break structure), so the
  window choice is a naked calibration and it is the principal's, with STAGE 3 as the
  evidence. Note its leverage: it is the single largest lever on the trend-ON
  baseline's usability found so far.
* **The structural residual** (Y_GAP drift +0.040 even at the softer window) is the
  targets-inherit-the-trend job proper: consumption/G inherit GDP, the ELS-keyed
  targets grow at potential, and nothing anchors actual to potential. That is the
  multi-block step (ii), and the I/K closure (ITEM 3 item 3) belongs inside it — its
  `g` now exists (`g_y* = g_EFF(terminal) + g_LSUP` ≈ 0.524 %/q, both derived).
* The Phillips wage leg reading a non-mean-reverting slack gap remains the §1.-76
  NAIRU debt's projection-side face; it is what turns a real-side wedge into a nominal
  spiral. Unchanged, named.

## Controls

C1(M) 1.7e-16, C1(X) 2.1e-15 (exact); C2 REST_DEM exactly 0; P3 ratio 1.002; the
STAGE 3 window control caught two real window mismatches before the stage was allowed
to report (both recorded in the probe's comments).
