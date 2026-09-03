# PREREG — **LADDER ROW 2.5: T15, THE BUSINESS-INVESTMENT SCALE OBJECT — decided on the CES fixed point: the LIVE target's user-cost loading becomes production's long-run value `−theta_kq/uc_k_ss` (= `sigma_nm_w/(1 − alpha_nm)`, three READ constants), the belief form keeps `sigma_nm_w`, and the capital-inclusive driver is NOT re-landed (a measured half-port, §1.-77(4)).**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6ac2f56c (row 2.4b landed, §1.-298, tree CLEAN and PUSHED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L25D): endo 366 (aux 66) | exo 122 | param 732 | mod_sha1 71cf3a4c19ca | coverage 151/377 | TOTALGAP 109 / INSIDE 16 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_5.csv + biphasic_legs_BEFORE_2_5.csv (copied after L25D, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_5/ (business_inv.m, business_inv.mod, monetary_irf.m at HEAD 6ac2f56c) -->

## §0 THE OBJECT — decided on the CES fixed point, not on the leg
Production's live target (`au_pac.mod:2147`): `ib_hat = ρ·ib_hat(−1) + (1 − ρ)·(ln_QN_nm_cyc(−1) − sigma_nm·rKB_hat(−1))`, where `ln_QN_nm_cyc` is the
de-drifted NON-MINING POTENTIAL and is CAPITAL-INCLUSIVE (`:2482`, `dln_y_star_nm` carries `alpha_nm·dln_k_nm`, `:2425`). To first order the target closes a
fixed point in desired capital: `k* = α·k* + (1 − α)·ℓ − σ·r ⇒ k* = ℓ − σ/(1 − α)·r`, so production's LONG-RUN user-cost elasticity of non-mining capital is
`−sigma_nm/(1 − alpha_nm) = −theta_kq = −0.8255` (`model_facts theta_kq`, assigned exactly as `sigma_nm/(1 − alpha_nm)`, `au_pac.mod:1571`), which is also the
elasticity production's Tobin-q accelerator carries (`:2231`). The twin's live target (`business_inv.mod:278`) is `AU_IB_NM_O + sigma_nm_w·AU_RKB_GAP` with
`AU_IB_NM_O` scaled 1:1 on the EXOGENOUS effective labour `AU_ELS_L` and `sigma_nm_w = −sigma_nm/uc_k_ss` (the P67C bridge), so its own user-cost elasticity is
`−sigma_nm = −0.5366`; only the q-leg (`au_binv_kacc·AU_Q_GAP`, at `theta_kq`) carries the fixed-point value, and the blend is ≈ 77 % of production's (audit A D6).
**The two options the ladder named, and the decision:**
- **(a) a potential-output-based scale in `AU_IB_NM_O`** (read the capital-inclusive `AU_QN_NM_L(−1)`, production's `ln_QN_nm` term for term, `supply.mod:558`,
  on `AU_KB_NM`). **NOT taken.** It was TRIED FIRST and MEASURED at §1.-77(4): with a capital-inclusive driver the twin's IB/Y passes twice its launch value by Q128
  and reaches 13× by Q520 — the twin drives an investment FLOW toward a LEVEL target with no I/K restriction, where production ties the flow to the stock through
  `dln_k = (1−δ−g)·dln_k(−1) + (δ+g)·(dln_ib − g_ib)` (`:2364`). `business_inv.mod:405-428` records it as a half-port and names the stock-flow closure a DEBT; the
  R2 demand-closure attempts (2026-08-31, `PREREG_R2_DEMAND_CLOSURE.md`) were reverted twice on their own clauses and the closure-design question was RETURNED TO THE
  PRINCIPAL ("do not re-land THIS DESIGN; option (c) capital-anchor and the BGP3/M8 re-scope are the live alternatives"). Re-landing a driver that was measured to
  diverge, on a closure question the principal holds, is not a ladder row.
- **(b) the disclosed rescale — TAKEN, on the fixed point's own arithmetic:** the live target's user-cost loading becomes `au_binv_uc_lr = −theta_kq/uc_k_ss`
  (= `sigma_nm_w/(1 − alpha_nm)`; three READ constants, both identities ASSERTED to 1e-12), so the live target's long-run capital demand is `k* = ℓ − theta_kq·r` —
  production's fixed-point value, and the SAME `k*` the twin's own q-leg already error-corrects to (today the two disagree: the target says `ℓ − σ·r`, the q-leg
  `ℓ − θ·r`, and the model's long-run capital is a speed-weighted blend of the two). What (b) does NOT reproduce, disclosed: production's short-run path, where the
  target moves with `α·k_t` as capital accumulates (the deepening dynamics) — that is the closure debt, unchanged. **Not a tuning:** `theta_kq` is a compiled
  production parameter, imposed by theory in production (coefficient policy: theory targets imposed), and the value is READ.
- ⛔ **THE BELIEF FORM IS UNTOUCHED.** `AU_IB_NM_HAT` (`:265`, production's `var_ib`, the companion) keeps `sigma_nm_w`: production's belief companion loads
  `−sigma_nm·rKB_hat` and the Design II mint reconciles to production's frozen literals (WALL 5/5b, Check B). The Zimic split (belief target for the mint, live target
  for the host) is exactly where this lands. Consequence for Check H: the live/belief wedge on `AU_IB_NM_TARGET` (pin row 40, `6.783e-01`, rel 0.149 — "the largest
  wedge in the model and nobody owns it yet") will GROW, because the live law's user-cost half is now 1.538× the belief's; it is re-adjudicated from the measurement
  (the row 2.3b precedent), and this stage OWNS that row's note.

## §1 WHAT IS BUILT — `apply_2_5.py` (every anchor once, dry run first)
`business_inv.mod`: parameter `au_binv_uc_lr` (placeholder, SET in `.m`); the LIVE target reads `au_binv_uc_lr*AU_RKB_GAP`; the comment restated. `business_inv.m`:
`set_param_value('au_binv_uc_lr', -pprod('theta_kq')/pprod('uc_k_ss'))`, asserted equal to `sigma_nm_w/(1 − alpha_nm)` to 1e-12 (C1); a DERIVED report line.
`monetary_irf.m`: the attribution line prints the live weight beside the belief one. Pins on green: `identity_history_pin` (the ZIMIC row), `coverage_map_pin`
(the `ib_hat` note: the live loading is now production's fixed-point value; relation unchanged), `equivalence_pin`/Q/Z/U as the legs move.

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **P1** | `endo 366 (aux 66) \| exo 122 \| param 733`; `mod_sha1` changes | a different triple ⇒ Check S first |
| **P2** | compiled live target `AU_IB_NM_O+au_binv_uc_lr*AU_RKB_GAP`; the `AU_IB_NM_HAT` line BYTE-IDENTICAL; the three `*_design2_mint.txt` files and WALL 5/5b unchanged (the mint saw nothing) | a mint file changing ⇒ the belief form moved ⇒ STOP |
| **P3** | PILOT ALL PASS; BGP walls hold; Check B PASS | — |
| **P4** | **LIVE**: the target's user-cost half ×1.538 ⇒ ≥ 100 of 145 legs move; `eps_i/business_investment_pct` MORE negative than −3.836 (already 1.78× the certified −2.157 — the LR elasticity was never the binding miss on this shock; **T15's "77 %" is disclosed beside it and is now 100 %**); `eps_g/business_investment_pct` more negative (−0.575 → toward −0.704); `eps_c/business_investment_pct` +0.654 → lower, predicted to STAY INSIDE [0.573, 0.658] (cert +0.615); `eps_pibar_au/IB` +6.06 → larger (away in magnitude, no flip). No sign flip predicted; `eps_s/IB` stays `T1:LOBE-ORDER` | a leg flipping AWAY ⇒ clause 3; `eps_c/IB` leaving INSIDE ⇒ attributed and re-pinned (clause 2 asks for attributability, and the cause is this weight) |
| **P5** ⭐ (clause 1) | PF: all hosts `-> OWN`; `AU_IB_NM` gap-drift 0.009 → [0.005, 0.05]; `AU_PQ_NM` own 1.5769e-2 ± 1e-3; `AU_IH` 0.174 ± 0.02 | any REFUSAL ⇒ clause 1 REVERT |
| **P6** | Check H: the `AU_IB_NM_TARGET` ZIMIC wedge grows (predicted 6.78e-1 → 0.9–1.2) and the row FIRES; re-adjudicated with the measurement; every other identity unchanged | a non-ZIMIC identity breaking ⇒ clause 5 |
| **P7** | coverage 151 unchanged; TOTALGAP/INSIDE within ±2, attributed; Check BR backlog 317 (DERIVED tag) | Z grows unadjudicated ⇒ clause 2 |

## §3 CONTROLS
**C1** `au_binv_uc_lr = −theta_kq/uc_k_ss` AND `= sigma_nm_w/(1 − alpha_nm)` to 1e-12 (three READ constants; the fixed-point algebra is what is asserted).
**C2** the belief form untouched: `git diff` on the three mint files EMPTY after the battery; Check B PASS; the compiled `AU_IB_NM_HAT` line identical. **C3** Check D
substring sweep both directions on `au_binv_uc_lr`. **C4** the compiled live line (P2). **C5** `diff_legs.py` vs BEFORE_2_5 with the biphasic labels. **C6** the three
`pf_termpe` lines quoted.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses or any PF exhibit ABORTS (an own-rate REFUSAL on any host) ⇒ **REVERT** (restore the three
   files from `snapshot_pre_2_5/`, full restore battery). A K0 kill from R-B3(a) is the per-vintage archive, not a kill.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches (other than the ZIMIC row this stage owns) ⇒ fix the construction.

Battery **`L26A`** (free); on green `refresh_before.sh L26A`, pins, closing pass **`L26B`**. Ledger row 2.5 → LANDED with the register entry in the same commit.

## §5 OUTCOME (2026-09-03, battery `L26A`; register §1.-299) — REVERTED on clause 3(b) as written
| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `endo 366 \| exo 122 \| param 733` | `endo 366 (aux 66) \| exo 122 \| param 733 \| mod_sha1 7f731ad1aab6` | EXACT |
| P2 | live line reads `au_binv_uc_lr`; `AU_IB_NM_HAT` identical; mint files unchanged | `AU_IB_NM_TARGET = AU_IB_NM_O+AU_RKB_GAP*au_binv_uc_lr`; HAT line identical; the six mint files differ ONLY in their run stamps (Check B PASS) | MET |
| P3 | PILOT ALL PASS, BGP, Check B | all PASS | MET |
| P4 | ≥ 100 legs; `eps_i`/IB more negative; `eps_g`/IB toward; `eps_c`/IB stays INSIDE; no flip | 133 legs; `eps_i`/IB −3.836 → **−4.497** (2.08× cert); `eps_g`/IB −0.575 → −0.641; **`eps_c`/IB +0.654 → −0.673 @Q16, LOBE-ORDER, INSIDE → DEFECT** (twin +0.652 at the certified peak Q3); four flips (two toward: `eps_g`/imports, `eps_pibar_au`/policy pair left DEFECT) | REFUTED on `eps_c` and on "no flip" |
| P5 | PF all OWN; `AU_IB_NM` in [0.005, 0.05] | all OWN; 0.014; `AU_PQ_NM` 1.5778e-2; `AU_IH` 0.174 | MET |
| P6 | ZIMIC wedge 0.9–1.2, fires, re-adjudicated | 1.001 (rel 0.209); Check H PASS | MET |
| P7 | coverage 151; TOTALGAP/INSIDE ±2 attributed; BR 317 | 151; TOTALGAP 109 → 110, INSIDE 16 → 15 (attributed to the `eps_c` lobe); BR 317 | MET on the count, not on the direction |
**Clause 3(b):** `eps_tot_perm/unemployment_{rate,gap}_pp` +0.0350 @Q26 → −0.0360 @Q7, labelled `T1:INVERTED` (`t1b_sign_ok 0`) — a kill as written ⇒ **REVERTED** (`L26R`). The
label's substance was unchanged (the pair was `T1:INVERTED` with `t1b_sign_ok 0` before row 2.4b too; 2.4b crossed the argmax by 1e-6, this stage crossed it back on a
0.996-ratio path); the clause is honoured and the lesson carried forward (§1.-299(3)): the next prereg's clause 3(b) treats `INVERTED` as a kill only on a CHANGE in
`t1b_sign_ok`. **Finding:** the disclosed rescale is not T15's fix — the monetary and anchor IB legs already over-respond with the weaker loading and worsen with the
stronger; the object is the deepening dynamics, i.e. the I/K closure the principal holds.
