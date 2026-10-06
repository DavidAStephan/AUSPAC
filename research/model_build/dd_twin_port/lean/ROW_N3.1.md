# ROW N3.1 — THE INFLATION TARGET BECOMES AN EXOGENOUS POLICY VARIABLE (LR4, monetary superneutrality).
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8df7d05d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-20
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin on the N1.6c (L109A) build. -->

## 1. Result — mini `N31` + `N31T` (T = 200) against `L109A`

| LR4 wall failures (`eps_pibar_perm`) | R0 | HY | MCE |
|---|---|---|---|
| L109A | 20 | 20 | 23 |
| **N3.1** | **5** | **9** | **9** |

Every other arm is **unchanged in every regime** (`eps_eff_bar`, `eps_pop_bar_B`, `eps_s`). On a permanent +1 pp target change, R0 at
Q200: anchor **+0.24997**, CPI inflation **+0.24995**, nominal policy rate **+0.24924**, mortgage rate +0.24923 — all for +0.25 %/q —
with GDP +0.044, consumption +0.054, non-mining capital −0.047, real wage +0.005, u-gap +0.001. Status quo: `AU_KB_NM` **+6.5 %**,
`AU_IH` **−4.7 %** and falling, real wage **+1.98 %**, real policy rate −0.46.

## 2. The diagnosis — one defect under three symptoms (R0, 22 s a run)

- `AU_PQ_NM_CYC` de-trends the price level by the **constant** `au_piss_au` and sits **inside the price ECM**. Any steady inflation other
  than the old π_ss makes that level grow without bound and the ECM drags inflation back. CPI inflation rises +0.096 for an anchor of
  +0.204; wages follow the anchor, so the real wage parks at `(0.204−0.096)/au_ecm_pac_w` = **1.96 %** — measured **+1.98 %**.
  Production has the same form (`au_pac.mod:2220`).
- **Tested and worse:** de-trending by `AU_PIBAR`. The anchor partly follows actual inflation (ω = 0.3), so the model **loses its
  nominal anchor** — inflation overshoots (+0.41 for +0.30) and keeps rising. *The constant-path price level IS the nominal anchor.*
- **Tested and not enough:** ECB-BASE's Fisher intercept alone (the workflow's original N3.1). A nominal level shift then reads as a
  *real* one to every rate reader (capital +1.4 %, debt-service gap +1.4) and `au_lam_ibar_dom` = 0.985 makes the transition a century.

## 3. The design (`apply_N3_1.py`, 30 anchors, 6 files; pilot gate ALL PASS first build)

`AU_PITAR_DEV` = the target's deviation from `au_pi_ss`, %/q — **identically zero in history and on every baseline**, so every
substitution is "+ 0" and the default model is **byte-identical by construction**.

1. The 12 price-level paths, the anchor's attractor and the fiscal discount reference the **target**.
2. Nominal **levels** move one-for-one and **at once**: `AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_DEV`. `AU_IBAR` stays the *real-neutral
   carrier*, so the hash-guarded long-rate literal `(AU_IBAR(-1) − au_iss_dom)` is **not edited** and no lag or new state is needed.
3. Every reader of a nominal rate **level** against a constant is expressed **net of the target**: `AU_I_COE_GAP`, `AU_I_DEP_GAP`, and the
   three readers of `(AU_I_LH − au_lh_anchor)` (housing user cost, bank-lending state, debt-service gap) — `au_omega_lh == 1` is asserted
   live in `financial.m`, so that anchor shifts one-for-one.
- **Not edited, deliberately:** the three frozen expectation literals `(AU_PI_M(-1) − au_pi_ss)` — hash-guarded, worth 0.0001 %/q.

**Controls.** Productivity arm in R0 identical to **six decimals** before/after (+0.981136 / +0.981033 / +0.998673). The monetary IRF
report differs in one line, beyond the seventh significant figure (floating-point reordering). The parameter-shift diagnostic predicted
the built model to 3–4 decimals.

## 4. ⚖ The instrument changes with it — N3.2 resolved (PROVISIONAL, principal-visible)

`lr_probe`'s LR4 arm was a **permanent residual on the anchor's own law** at size `(1−λ)(1−ω)·0.25`, which holds the anchor off its
attractor for ever and, with ω = 0.30, could only deliver **+0.816** of the intended +1 pp — the question N3.2 asked. The arm now shocks
`AU_PITAR_DEV` by +0.25 and delivers **+1.00 pp exactly**. The id `eps_pibar_perm` is kept so the pinned rows stay comparable. A change
of instrument is not a kill (workflow §0.6); the first report under it is the new baseline for these rows.

## 5. The forward terminal — by formula, not by re-derivation

`PE* = ec·g/(1−(1−ec)β)` is derived once on the no-shock path and held fixed (the solver's live doctrine), whose header names its own weak
spot: *"a shocked path whose own tail drift differs from the baseline's does carry a terminal-condition error."* A permanent target change
**is** that case. **Measured:** MCE CPI inflation read **+0.99 pp at Q100 and +0.73 at Q200, and falling** — right away from the terminal,
dragged to the old rate near it. Here the drift change is **known**: the one nominal PE host (`AU_PQ_NM`) sees its target drift Δ/100
faster, so `dPE* = ec·(Δ/100)/(1−(1−ec)β)` = +2.364e-03 (5.910e-03 → 8.273e-03). Closed form, no per-run fixed point, so the difference
of the two solves stays clean; applied only to arms that shock `AU_PITAR_DEV`. **MCE LR4 12 → 9, and both inflation rows pass.**

## 6. What remains

- **R0 (5):** `AU_IH` +0.47, `AU_K` +0.13, `AU_M` +0.08, `AU_HH_COR` +0.054, `AU_KB_NM` (moving). Traced: the **consumption deflator ends
  2.67 % higher than the other price levels** after the transition, and the dwelling target reads `(AU_P_IH_L − AU_P_C_L)` — a separate,
  smaller relative-price effect inside the CPI block. Its own row.
- **MCE (9):** all converging, none parked — real wage 0.67 → 0.25 → 0.16, `AU_KB_NM` −0.78 → −0.45 → −0.34, policy rate +1.051 for +1.00.
  This is MCE's slower transition (N2.2), not an LR4 defect.
