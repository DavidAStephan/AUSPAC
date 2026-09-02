# PREREG — **LADDER ROW 1.7: (T16) THE EXPORT HOST GAINS PRODUCTION'S FARM-CAPACITY LEG; (T20) THE TWO CONTEMPORANEOUS TARGET GAP LEGS ARE DISCLOSED IN THE PIN.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE: the post-1.6 state (battery L17A) -->

## §0 T16 (SYNTHESIS §3)
Production's `dln_x` (au_pac.mod:2967) carries `+ w_x_ag_val * dln_x_ag_use` (`w_x_ag_val = 0.040509`),
where `dln_x_ag_use = chi_xagcap*dln_x_ag_cap + chi_xag*eta_xag*(yhat_ag_gap − yhat_ag_gap(-1))`
(:2984). The twin has that object EXACTLY — supply.mod:1054 `AU_X_AG_USE = au_chi_xagcap*AU_X_AG_CAP +
au_chi_xag*au_eta_xag*(AU_YHAT_AG_GAP − AU_YHAT_AG_GAP(-1))`, and supply.mod:823 already reads it at
`au_w_x_ag_val` inside the demand tilt — but the export host (exports.mod:175-183) does not read it.
Both are FRACTION-class growth terms: no bridge.

## §1 THE CHANGE (T16)
exports.mod: `AU_X_AG_USE` added to the block's `varexo` (a supply-block object read here, the
`AU_QNM_CYC`/`AU_DLN_C` idiom); parameter `au_x_ag_val` declared and READ in exports.m as
`pprod('w_x_ag_val')` (a NEW NAME rather than a second declaration of supply's `au_w_x_ag_val`,
so the aggregator never has two assignments to one name; Check D substring rule checked: no
compiled name is a substring of `au_x_ag_val` or vice versa); host line `+ au_x_ag_val*AU_X_AG_USE`.
`param` +1.

## §2 T20 — DISCLOSED, NOT LAGGED
`AU_IB_NM_TARGET` and `AU_IH_TARGET` read their gap legs contemporaneously where production's
`ib_hat`/`ih_hat` read them at (-1) (`A` §0.2); the pin discloses it only for consumption. The
SYNTHESIS offers "lag them, or disclose in the pin". Lagging changes two PAC targets' timing in
one stage on top of T16; this row DISCLOSES (coverage_map_pin rows `ib_hat` and `ih_hat` gain the
sentence) and files the lag as a separate candidate stage, so T16's attribution stays clean.

## §3 PREDICTIONS
| # | prediction | kill |
|---|---|---|
| L17-P1 | `param` +1, endo/aux/exo unchanged; PILOT ALL PASS; BGP walls hold | any ⇒ REVERT |
| L17-P2 | `exports_pct` moves on the shocks that move farm capacity/use: `eps_pop_bar`, `eps_ustar`, `eps_wdr`, `eps_tot_perm` (small; the weight is 0.04); `eps_i` exports barely | exports moving on a shock that moves neither `AU_ELS_L` nor `AU_YHAT_AG_GAP` ⇒ investigate |
| L17-P3 | 0 sign flips away; ratchets hold; `UP-exports`'s remaining ground ("farm capacity ln_Q_ag has no twin series and is substituted") is RESTATED in the ledger in the same edit | any flip away ⇒ REVERT |
| L17-P4 | Check V tags `au_x_ag_val` PORTED; Check D PASS; Check L: the `UP-exports` restatement keeps the old sentence | STOP |

## §4 CONTROLS
- L17-C1 exports.m: `au_x_ag_val == w_x_ag_val` to 1e-12 and `== supply's au_w_x_ag_val` (the same production value twice, asserted equal).
- L17-C2 the compiled host reads `AU_X_AG_USE` (grep).
- L17-C3 `diff_legs.py` against `equivalence_legs_BEFORE_1_7.csv`.
## §5 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim. Battery `L17A`.
