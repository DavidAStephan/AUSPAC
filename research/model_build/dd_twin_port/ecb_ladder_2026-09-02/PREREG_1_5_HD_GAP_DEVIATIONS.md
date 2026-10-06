# PREREG — **LADDER ROW 1.5 (T9): `AU_HD_GAP` ACCUMULATES DEVIATIONS FROM DRIFT, SO ITS STEADY STATE IS ZERO.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE: the post-1.4 state (written while L13A runs; batteries L14A then L15A) -->

## §0 THE DEFECT (SYNTHESIS §3 T9)
Production: `hd_gap = rho_hd·hd_gap(-1) + (dln_pop_bar − dln_k_dw)` (au_pac.mod:2533), where BOTH
drivers are DEVIATIONS with steady state 0 — `dln_pop_bar` is an AR in the population-growth
deviation (:3333) and `dln_k_dw` accumulates `(dln_ih − g_ih)` (:2525) — so `hd_gap`'s SS is 0.
Twin: `AU_HD_GAP = au_rho_hd·AU_HD_GAP(-1) + diff(AU_POP_L − log(AU_KH))` (supply.mod:410; history
build_dbase.m:663-673 identically) accumulates RAW growth rates, so its SS is
`(g_pop − g_kh)/(1 − 0.714) ≈ −0.014` (`[inferred]` size, SYNTHESIS), and that constant feeds
`AU_IH_TARGET` at `a_ih_hd` (3.32× stronger after row 1.4) and `AU_DLN_PH` at 0.85. The §1.-259
class: set membership is not commensurability.

## §1 THE CHANGE
- supply.mod:410 → `AU_HD_GAP = au_rho_hd·AU_HD_GAP(-1) + (diff(AU_POP_L) − au_g_pop/100) − (diff(log(AU_KH)) − au_g_ih/100) + res`,
  with a NEW parameter `au_g_pop` = production `g_pop` (0.35 %/q) READ (build_dbase.m saves it to
  `supply_calib.mat`, supply.m `assignp`s it; `au_g_ih` exists). `param` 713 → 714.
- build_dbase.m:663 nets the SAME two drifts, so Check H (identity histories) is the exactness wall.
- The belief companion's `AU_HD_GAP` member (an AR on itself) is untouched; Check B unchanged.

## §2 PREDICTIONS
| # | prediction | kill |
|---|---|---|
| L15-P1 | `param` +1 (714), endo/aux/exo unchanged; PILOT ALL PASS (WALL 12 inverts the bridge); Check H PASS; Check B PASS | any ⇒ REVERT |
| L15-P2 | `AU_HD_GAP`'s history mean moves toward 0 (from ≈ −0.014); the dwelling target and house-price legs shift LEVEL, and dwelling.m's OLS re-fits `au_dwl_tar_const`, so the ECM gap at launch is unchanged to first order — the RESPONSE moves little; `dwelling_investment_pct` and any house-price-driven leg move small on every shock | a large move ⇒ investigate (a level constant should not change a response) |
| L15-P3 | 0 sign flips away; DEFECT/INSIDE/TOTALGAP ratchets hold | any ⇒ REVERT |
| L15-P4 | Check BR gains no row (a drift is not a scale coefficient); Check V tags `au_g_pop` PORTED | V failing ⇒ STOP |

## §3 CONTROLS
- L15-C1 build_dbase.m: the history recursion's steady state on a constant-growth synthetic input is EXACTLY 0 (can be seen to fail).
- L15-C2 `au_g_pop` equals production `g_pop` to 1e-12 (supply.m assert).
- L15-C3 Check H on `AU_HD_GAP`: history equals the compiled law to 1e-10 on the full series.
## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim. Battery `L15A`.
