# PRE-REGISTRATION — DEEP PUSH PHASE D1: **THE ACCELERATOR READS THE WRONG CAPITAL STOCK**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE this step: `endo 304 (aux 64) | orig_endo 240 | exo 108 | param 662`, `mod_sha1 b4951bd33991`; AFTER (sealed): same counts, `mod_sha1 739c32df9895` | repo-head: 2383a4d6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Written **before** the edit. Driver §4 Phase D, row D1. ⛔ **IRF-moving, so it is ONE change and it is
NOT batched with anything** (driver §2). Baseline is Tranche B1, sealed: `endo 304 (aux 64) |
orig_endo 240 | exo 108 | param 662`, `mod_sha1 b4951bd33991`, `TOTALGAP 99`, `INSIDE 12`,
COVERAGE 111/377.

## THE DEFECT, AND THE TWIN ALREADY SAYS SO IN TWO PLACES

Production's non-mining investment accelerator (`au_pac.mod:2231`) carries
`lambda_kacc*((ln_N_eff(-1) + ln_lambdaN(-1)) − theta_kq*rKB_hat(-1) − ln_K_nm(-1))`, i.e. the
Tobin-q gap is measured against **non-mining** capital. The twin
(`business_inv.mod:349`) writes
`AU_Q_GAP = AU_ELS_L − au_theta_kq*AU_RKB_GAP/au_uc_k_ss − log(AU_KB) − au_q_gap_launch`, where
**`AU_KB` is TOTAL business capital** — mining plus non-mining
(`AU_KB = (1−au_delta_k)*AU_KB(-1) + AU_IB_M + AU_IB_NM + res_AU_KB`).

⭐ **The twin has production's object exactly**, as `AU_KB_NM` (`supply.mod:441`,
`AU_KB_NM = (1−au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM`).
⭐⭐ **And this is the choice the twin's own STEP L2 ruling anticipated in writing:**
`supply.m`'s control message says *"the twin already reaches non-mining capital **EXACTLY via
`AU_KB_NM`**, and two disagreeing capital objects must not both go live. STAGE 8b must CHOOSE."*
`business_inv.mod:346` carries the standing disclosure *"⚠ AU_KB is TOTAL business capital;
production's ln_K_nm is non-mining."* **This step makes the choice.**

## ⚠ IT IS NOT THE ONE-SYMBOL CHANGE THE DRIVER DESCRIBES, AND THE FILE WARNS WHY
`business_inv.mod:345`: *"⚠ THE SAME BRIDGE IS BUILT TWICE — here and in `business_inv.m`'s
`q_raw` on the dbase. **They change together or the launch constant and `au_binv_kacc` decouple.**"*
So the change is **four coupled edits**, not one:
1. `business_inv.mod:349` — `log(AU_KB)` → `log(AU_KB_NM)`.
2. `business_inv.m:76` — `log(dbase.AU_KB.data)` → `log(dbase.AU_KB_NM.data)`, which **recomputes
   `au_q_gap_launch`** (it is `q_raw` at the last finite observation).
3. Declare `AU_KB_NM` as `varexo` in `business_inv.mod` (trap 35: a block compiles against its own
   `.mod`; its equation lives in `supply.mod`, and `supply` runs before `business_inv` in
   `run_pilot.m`, so its dbase history exists).
4. ⛔ **REMOVE the `AU_KB` declaration from `business_inv.mod`.** `AU_KB` is `varexo` there and
   `:349` is its **only** code site, so the swap orphans it and **Dynare refuses to preprocess**
   (trap 22). ⚠ `AU_KB` stays live in the JOINT model — `AU_K = AU_KB + AU_KH` still reads it — so
   no joint count changes.

## PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| **P1** | **Counts UNCHANGED** at `endo 304 (aux 64) / orig_endo 240 / exo 108 / param 662`; `mod_sha1` **changes**. No state is created or destroyed — one symbol is swapped and a block-local declaration moves. | any count moves ⇒ I have changed the joint model's shape, which this step must not |
| **P2** | `au_q_gap_launch` **increases**. It is `q_raw` at the last finite date and `q_raw` contains `− log(K)`; `AU_KB_NM < AU_KB` because `AU_KB` adds mining capital, so `− log(AU_KB_NM) > − log(AU_KB)`. | it falls or is unchanged ⇒ the two capital series are not what I think they are; stop and read them |
| **P3** | ⭐ **Legs MOVE, and the movement is concentrated in `business_investment_pct`.** This is the session's first IRF-moving change; a null result would mean `au_binv_kacc*AU_Q_GAP` is a dead channel, which would itself be a Check-J-class finding worth as much as the repair. | 0 of 136 legs move ⇒ P3 killed, and the finding is that the accelerator leg is inert — report it as such |
| **P4** | ⛔ **I am NOT predicting that the two sign-inverted DEFECTs flip.** `eps_wdr/business_investment_pct` (cert **+0.145443@41** vs twin **−0.133420@25**) and `eps_g/business_investment_pct` (cert **−0.703996@14** vs twin **+0.353517@30**) are the legs a mining-contaminated accelerator could plausibly invert, so they are the ones to **watch**; predicting a flip would be hoping, and a step scored on a hoped-for target is the §1.-207 mistake. **Recorded as the hypothesis under test, with the outcome to be reported either way.** | — (declared non-predictive) |
| **P5** | ⚠ **`eps_c/business_investment_pct` is the ONE `INSIDE` business-investment leg** (cert 0.614997@3, twin 0.644448@3). It is the leg most at risk of leaving `INSIDE`, which would move the `INSIDE` ratchet **down from 12**. | if it does: **this is a PORT step, so default 3.4 applies — DISCLOSE and KEEP**, name the legs, and report the regression as prominently as any gain. ⛔ It is **not** 3.5's discretionary case: production reads `ln_K_nm` and restoring production's object is a port, not a tuning. |
| **P6** | Guards return to baseline; `Z`'s DEFECT/UNPORTED counts may move and that is expected on an IRF-moving step. | a **gate wall** fails (pilot_gate, BK, SANE magnitude, FX sign, identity residuals) ⇒ **default 3.6: REVERT**, then attribute with `run_pilot` and a per-leg switch, not another battery |

## CONTROLS

- **D1-C1 (structural, cross-file — and it closes the hazard the file warns about permanently).**
  `business_inv.m` asserts that the capital object named in `business_inv.mod`'s `AU_Q_GAP` line is
  the **same** object its own `q_raw` reads. ⭐ *"The same bridge is built twice and they must change
  together"* has been a **comment** since P67C; this makes it a **check**. It fails today if either
  side is edited alone.
- **D1-C2 (structural).** `AU_KB` must no longer appear in `business_inv.mod` code, and `AU_KB_NM`
  must appear exactly at its declaration and in the `AU_Q_GAP` line. ⚠ Matched with an explicit
  non-word lookaround, **not `contains`** — `AU_KB` is a prefix of `AU_KB_NM`, so `contains` would
  make C2 self-contradictory. (Measured before writing: this is the same trap that would have
  misfired both of Tranche B1's controls.)
- **D1-C3 (measured).** `au_q_gap_launch` must actually change from its B1 value, and the two capital
  histories must differ — a swap that changed nothing would mean I edited a name, not an object.

## WHAT I AM NOT PREDICTING
- Which non-`business_investment` legs move through the chain, or by how much.
- Any COVERAGE change: `ln_ib_level_nm` is already pinned `PORT` and this repair does not alter its
  classification. ⚠ **If anything, it makes that existing `PORT` claim MORE true** — but I am not
  claiming coverage for it, because the row was already counted.
