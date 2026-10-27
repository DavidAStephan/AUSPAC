<!-- model-sha1: 202c5f3f0ac19b04383c550d8f0ea7f502369ac0 | repo-head: 5406712 | flags:  | written: 2026-10-28 -->
# PREREG RV2.6 (+ RV2.4's reporting forms) — dead objects and stale claims, DYNAMICS-NEUTRAL (written before any run)

Apply script `apply_RV26.py` (anchors asserted once; `--root` required). Chain `tools/rv2bc_chain.sh` (clone → apply → pilot → C1 → reduced
screen → live → landing battery RV2BL1 → landing examples → sector probe → sweep). Rulings: RVQ8 taken provisionally as recommended (R360), in its
narrowest form; RV2.4 takes the workflow's "mark REPORTING-ONLY" option for S1, S2 and S3 and sets S5's placeholder; I8 was closed by reading
(§1.-1050).

**What changes.**
1. `wages.m` no longer cherrypicks `AU_W_O` (the wage block's DIFFERENCE law for the wage target) into the joint model, which already carries the level
   identity `AU_WAGE_TARGET` for the same left-hand side. Its two coefficients `au_w_o_drift`, `au_w_o_ar_L1` therefore leave the joint model
   (Check UP's two pinned OPEN names). The block keeps, estimates and reports its own law.
2. Two comment strings that `apply_live_n_target.m` writes into the generated model are corrected for the default `ygap_rw` form.
3. Block comments only (they do not reach the joint model): `dwelling.mod`'s "uc_h_gap is a LIVE channel" marked [superseded] (SP.L2);
   `prices.mod`'s placeholder `au_pq_hat_u` −0.00021 → −0.021 (`prices.m` overwrites it); REPORTING-ONLY notes on `AU_PI_W_M` (S1),
   `AU_PI_AU_TRAD` (S2), `AU_PI_IB`'s latent `au_alpha_pib` weight (S3) and `AU_NAIRU_REP` (S2).

**Not done here (left, stated):** RVQ8's recommended deletions of `AU_UC_H_GAP`, `AU_DLN_IH_L1`, the dwelling block's four uncompiled loadings and
the `wages.mod` `AU_PV_U` form (S4); the REPORTING-ONLY tags on the financial-account layer's equation names. Each changes the endogenous set or a
block law, so it is not dynamics-neutral by construction; it is a row for the next session.

**Proof owed (bars; each is a STOP in the chain).**
- C1: after the clone's pilot, the joint model equals the record line for line once `//` comments and every line naming the two deleted
  parameters are removed (`tools/c1_joint_null.py`); the new joint names neither parameter.
- S1: pilot ALL PASS (WALL 1 included). S3: recalibration + Check RC PASS.
- S4: the R0 class table equals the record's at the record's rounding: max |screen − record| ≤ 5e-5 over every R0 cell (the record prints 4 dp).
- Live: the live joint blob equals the clone's.
- Landing: RV2BL1 NO KILL, by every D-row read; Check UP PASS with 0 unread non-zero parameters after its `--repin` (2 → 0).
Prediction: the dimension counts fall by exactly 2 parameters (782 → 780) and nothing else; every published number is unchanged.
