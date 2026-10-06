# DECISION RULE — dd-twin step (ii) opening move: WHAT CARRIES THE TRADE-PAIR DRIFT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81/§1.-82 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Written BEFORE `probes/trade_drift_probe.m` runs and not edited after. Context: §1.-82
handed step (ii) to the trade pair (`AU_M` +0.248 / `AU_X` +0.238 differentials under
trend-ON, the two largest), and "what carries the import drift" has been a NAMED,
UNRESOLVED question since §1.-81 (its constant, the relative-price component, or the
growth-neutrality term — the I-O index was REFUTED as the carrier on the old baseline).
This pass runs under the §1.-83 ruling: `opts.eff_regime` default `'terminal'`.

## The measurement, and it is an identity-anchored decomposition, not a ranking

On the trend-ON no-shock baseline (shipped defaults: terminal eff regime), over the late
window, the two trade targets decompose EXACTLY:

* `d(AU_M_TARGET) ≡ au_m_abs·d(AU_IAD_L(-1)) + gamma_m_w·d(AU_S_GAP) + chi_m_cyc_w·d(AU_Y_GAP)`
  (residuals zero on the projection; `au_m_abs` = 1 imposed).
* `d(AU_X_TARGET) ≡ au_x_wdr·d(AU_WDR_L(-1)) + gamma_x_w·d(AU_S_GAP)`.

The probe reports each term, the identity gap (must be exact to fp — CONTROL C1), the
block's measured growth vs its own target's growth (the EC ties them; a persistent
wedge is a host-side finding), and the upstream objects `gY`, `gYstar`, `d(AU_Y_GAP)`,
`g(AU_K)`, `g(AU_ELS_L)` needed to design the fix.

## Pre-registered predictions

* **PX — exports are their own economics.** ~All of `AU_X_TARGET`'s drift is
  `au_x_wdr·d(AU_WDR_L)`: world demand grows 1.06 %/q historically against a projected
  GDP of ~0.64, so exports OUTGROWING GDP is the target doing what it is built to do,
  not a defect of the same kind as mining's was. If so, the "exports drift" hand-off is
  RECLASSIFIED: the question is whether `AU_WDR_L`'s full-sample drift is the right
  terminal assumption (an ITEM-2-class window question), not whether the block is wrong.
* **PM — the output gap carries the import residual.** The non-index part of the import
  target's drift is dominated (≥ half) by `chi_m_cyc_w·d(AU_Y_GAP)`, with
  `d(AU_Y_GAP) = gY − gYstar > 0` because bottom-up GDP growth exceeds potential growth
  on the projection. Back-of-envelope written before the run: unexplained import growth
  ≈ +0.26 %/q under 'full' arithmetic ≈ 0.858 × a plausible 0.28 %/q gap drift.
* **PS — the FX gap is not the carrier** (`AU_S_GAP` decays on a no-shock projection;
  its drift contribution is second-order).

## The rule

* **A fires (potential/actual coherence)** if `chi_m_cyc_w·d(AU_Y_GAP)` ≥ half of
  `d(AU_M_TARGET) − au_m_abs·d(AU_IAD_L)`. Consequence: the step (ii) fix is UPSTREAM
  of the import block — a drifting output gap on a no-shock projection is a
  wrong-by-construction baseline object (production's is mean-zero by design), and no
  import-block edit is to be made. The next implementation is the coherence work
  (potential inheriting the projection's growth — the I/K closure enters here and its
  `g` now exists under §1.-83).
* **B fires (composition)** if the index term carries it. Then the drift is the
  components' own differentials and step (ii) recurses into them; no import-block edit.
* **C fires (FX)** if the `S_GAP` term carries it — investigate the FX block's
  projection law before anything else.
* **D fires (host-side)** if the targets do NOT drift relative to GDP but the blocks
  do: the wedge is in the hosts (h-vector constants / GN terms / EC speed), and the
  fix is in the expectation layer, not the targets.
* **VOID** if C1 (identity exactness) fails or the trend-ON baseline does not solve.
* Multiple can fire with shares reported; the largest governs the next move. **This
  probe fixes nothing** — it is the step (ii) attribution, and any model change it
  motivates is its own staged, measured change.

## Controls

* C1 — both target decompositions sum EXACTLY (identities on a residual-free
  projection); the report prints the gap and it can be seen failing.
* C2 — `AU_REST_DEM` growth exactly 0 (the standing baseline-extraction control).
