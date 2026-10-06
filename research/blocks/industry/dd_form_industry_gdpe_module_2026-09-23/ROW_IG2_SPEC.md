# ROW IG2 — market non-mining GVA is the exact demand residual; the discrepancy is zero on every projection (register §1.-539, ruling A′)
<!-- written 2026-09-23 BEFORE the build; model of record consumption_joint.mod dd2caa585727 (L118A). Evidence for the form: IG2_T0_RESULT.md
     (§1.-537/-538). Script: apply_IG2.py (anchors asserted once, refuses a re-run). -->

## The change (form (a) + MUP, as measured at Tier 0)
1. **`AU_SD` becomes EXOGENOUS.** Its history is the ABS discrepancy (build_sector_layer.m already computes it as GDP − ΣGVA − TLS), and it
   is **0 on every projection quarter**. The equation `AU_SD = AU_Q_WEDGE − AU_TLS` goes; `AU_Q_WEDGE − AU_TLS = AU_SD` then holds by
   construction.
2. **`AU_Q_NM = AU_YER − AU_TLS − AU_SD − AU_Q_M − AU_Q_NMK − AU_Q_DW − AU_Q_AG`** (identities/model.inc). This is P-8, and PEER-A's `sfsup`
   made single-sector.
3. **`AU_YHAT_NM_DEM = au_w_qn_nm·(log AU_Q_NM − AU_QN_NM_L − AU_QADJ_NM)`**, moved from `blocks/supply.mod` to identities/model.inc.
   ⛔ **WHY IT MOVES:** `build_sector_layer.m` derives `AU_QADJ_NM`'s history FROM the demand gap's history, and it runs after every block.
   The direct form therefore cannot be checked inside the supply block, which runs first. supply.mod keeps its accumulator equation as the
   **history law** of the gap (build_dbase → the launch-normalised series). It is no longer cherrypicked, so in the joint model supply's
   readers see `AU_YHAT_NM_DEM` as a foreign read (RULE 15). Law = history: on history the direct form reproduces the data exactly, by
   `AU_QADJ_NM`'s construction.
4. **The accumulator `AU_Q_NM_DEM_L` becomes a REPORTING object.** Its only readers are the three division tilts, which read its increment.
   `res_AU_EPS_Q` no longer moves the gap; it is not a battery arm (it enters no probe or class-table list, only `AU_YHAT_NM`). Disclosed.
5. **Baseline (`twin_baseline.m`, every res_carry mode):** `AU_SD` = 0 on the projection. `AU_QADJ_NM` is raised by log((Q_NM+SD)/Q_NM) at
   launch, so the market LEVEL absorbs the launch discrepancy and the GAP does not jump. The rebase mode adds **MUP**. An assert refuses a
   model in which `AU_SD` is endogenous (the MI6 pattern).
6. **MUP**, the third steady-state-consistency scalar: `unconditional_close.m` iterates `mup += YHAT(T)/w_qn_nm` beside YUP/NADD in both
   passes (MUP, MUP_REF), stops on |Y gap|, |u-gap| **and |market gap ×100| < 0.005**, and writes them to `rebase_calibration.txt` with the
   model hash. It is never typed. **Check RC** gains S5: MUP present, and |terminal market gap| ≤ 0.01 (the same bar as the other two).
7. **The discrepancy WALL is ENFORCED.** Sector probe (D) computes SD from `AU_Q_WEDGE − AU_TLS` (the endogenous route, so it would catch a
   future edit that re-opened a leak), prints PASS/FAIL, and Check SEC gains **S5: max |SD|/GDP < 1e-12** on the no-shock path and on every
   leak arm. Pilot WALL 1 replaces `AU_SD` (now data) with `AU_Q_NM` (log) and `AU_YHAT_NM_DEM`.
8. **Coverage pin:** `ln_Q | AU_YER` SUBST → DDFORM (market GVA is the residual, so ΣGVA = GDP − TLS exactly; production's direction made
   exact). `sup_rec_E` ABSENT → DDFORM on `AU_SD` (`AU_SD ≡ 0` IS the supply reconciliation). `sd_gap` keeps ABSENT/DESIGN: it is still
   identically zero, now by construction. The ratchet is re-based in the register entry.

## Readers of the demand gap (re-grepped at V0: **16**, not the workflow's 13)
The workflow's list missed the three BEHAVIOURAL hosts: `AU_IB_NM` (Δgap, accelerator), `AU_N` (short-run gap), `AU_PQ_NM` (short-run gap).
Every one of the 16 reads the gap as a GAP (market VA against its CES potential, fraction class), and that meaning is kept. None reads the
accumulator's LEVEL except its own equation and the tilts' increment. **What changes is the gap's PATH:** it now follows the residual, so on
any shock that moves expenditure GDP differently from the old accumulator, all 16 readers move. That is every shock.

## Predictions — WHAT to measure (not outcomes)
- **P1 History unchanged.** Pilot ALL PASS; WALL 1 with `AU_Q_NM` and `AU_YHAT_NM_DEM` at solver precision; Check H PASS. Counts: endo −1
  (`AU_SD`), exo +1, param −1 or −2 (`au_yhat_nmdem_const` and `au_kappa_mqc` leave the joint model with the accumulator form). Measure;
  don't assume.
- **P2 The invariant.** max |SD|/GDP ≤ 1e-12 on the no-shock path and on every arm in R0, HY and MCE (exogenous zero, read back through
  the endogenous route).
- **P3 Calibration.** unconditional_close converges on three scalars; MUP within about ±50 % of the Tier-0 +0.0121 (a scratch copy is not
  the build: the history-law split and the forward pairs differ). YUP moves toward zero.
- **P4 No-shock R0 market gap:** about 0 at Q400 by construction; read Q20/Q100/Q200 against Tier 0 (+0.53 / −0.17 / −0.07). Report the
  Q1→Q200 change (the LEVEL-vs-DRIFT lesson).
- **P5 The leak report inverts.** On the farm, dwellings and non-market arms, dSD/dQ = 0 and the "other sectors" column carries what GDP
  does not. Under P-8 a supply-side sector gap displaces market GVA unless expenditure moves; IG3 builds the delivery. So the market demand
  gap FALLS on those arms, and through `AU_N`/`AU_PQ_NM` so do employment and prices. Measure the non-market arm's u-gap (was −0.079 pp).
- **P6 IRFs move** (the 16 readers). Adjudicate the class table: D3 lost signs, D2′ implausible cells. Most likely to move are fiscal
  (G/IG), world demand, the sector-gap arms, monetary. No direction is pre-registered beyond P5: GE, one-equation reasoning refused.
- **P7 MCE/HY builders:** no string substitution touches `AU_YHAT_NM_DEM`'s or `AU_Q_NM`'s equation (grep, V0). The only anchor in
  `build_joint_mce.m` that names the gap is the retired N1.12 employment leg (`ancNew`). The regenerated `_mce`/`_hyb` must carry the new
  equations verbatim (diff).
- **P8 The Q0→Q1 discrepancy step** (0.12 → 0.28 % of GDP) is the rebase's demand jump not delivered to any sector. Under P-8 it lands in
  market GVA, which is the design. Expect it to vanish from SD and not be "fixed" elsewhere.

## Kill clauses
Pilot FAIL or any history change (P1); the discrepancy wall fails on any arm or regime (P2); the calibration does not converge, or Check RC
fails (goal 1); a NEW D0 failure (R72 re-pins excepted: a row a correct fix newly EXPOSES); a D3 lost sign not covered by R50/R54/R59/R77; a
D2′ implausible cell; D1/D4/D5 fail; a guard that passed on L118A now fails for a reason not listed here (Z and Q stay failing by design;
coverage/provenance re-pins need a register line).

## Cadence
Tier 0 R0 diagnostic and the sector probe on the built model → Tier 1 mini (three regimes) → Tier 4 `run_step_fast.sh L119A` for the landing.
⚠ **The machine is on BATTERY (39 % at writing).** Tier 4 is not launched until it is on AC power: a battery that dies mid-run leaves a
partial artefact, and an incomplete artefact is not a measurement (feedback memory).

## Built-as (recorded after the build, §1.-540)
- No assert on a model that still carries `AU_SD` as endogenous (item 5): the ENFORCED discrepancy wall (Check SEC S5) is the guard, and an assert
  would break every tool that runs an older model through `twin_baseline`.
- Check A's `au_kappa_mqc` zero-lock gains `live=False`: the parameter left the joint model with the accumulator form, so S1 (live value) is N/A;
  S2 still asserts every `.mod` assignment is 0.
- The coverage row for `sup_rec_E` names `AU_Q_NM`, the equation that performs the reconciliation (Check C S2 requires a real twin equation).
