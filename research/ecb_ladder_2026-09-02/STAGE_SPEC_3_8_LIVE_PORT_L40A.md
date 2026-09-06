<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# STAGE SPEC — ladder row **3.8**'s LIVE port: **REFUSED AT THIS SCOPE**, tag `3.8B` (document-only). `L40A` stays RESERVED and unspent.

<!-- twin object of record dd_twin/model/consumption_joint.mod @ 737d70bf9331ce2db74b1ced8e85d0b3292debca | endo 373 (aux 66) | exo 122 | param 738 | battery of record L38D | repo head 6005d0b2 | flags REGIME=0 COMFX=0 OPS=0 | written 2026-09-07 -->
<!-- Authorisation: R20(b), ADOPTED 2026-09-07 (PROVISIONAL_RULINGS.md:70,90). This spec REPORTS THAT THE ACT R20(b) AUTHORISES DOES NOT DO WHAT ITS MEMO SAYS IT DOES, and stops. It takes no ruling. -->

## §0 THE OBJECT

### A. The two identities are the SAME EQUATION. The difference is one line above them.

| | production `file:line` | twin `file:line` |
|---|---|---|
| gap definition | `au_pac.mod:2684` `u_gap = -ln_n_level + phi_lfp*lfp_gap` | `consumption_joint.mod:2681` `AU_U_GAP = 100*(au_phi_lfp*AU_LFP_GAP-AU_N_LEVEL)+res_AU_U_GAP` |
| the gap object | `:2196` `ln_n_level = (share_n_nm-share_n_nmk-share_n_ag)*ln_n_level_nm + share_n_nmk*ln_N_nmk + share_n_m*ln_N_m + share_n_ag*ln_N_ag` | `:2762` `AU_N_LEVEL = log(AU_N)-AU_NSTAR_L` |
| **where the trend goes** | **OUTSIDE the gap**: `:2608` `ln_N = ln_N_star + ln_n_level`, `:2605` `ln_N_star = ln_N_star(-1)+dln_n_star_bar+g_pop`, `:2711` `dln_n_star_bar = dln_pop_bar+dln_emprate+dln_lfp_star+share_n_nmk*nmk_trend-lambda_hyst*sigma_ces*rw_gap` | **INSIDE the gap**: `:2669` `AU_NSTAR_L = AU_NSUP_L+log(1-AU_UBAR_EFF/100)`, entering `AU_N_LEVEL` at unit weight, contemporaneously |
| the host | `:2257` PAC on **`diff(ln_n_level_nm)`** — a GAP host, stationary target `n_hat` (`:2199`) | `:2231` PAC on **`diff(log(AU_N))`** — a LEVEL host, target `AU_N_TARGET(-1)`, `AU_N_O = res+au_emp_tar_const+au_emp_scale*AU_NSTAR_L(-1)` (`:2234`), `au_emp_scale = 1` (`:1401`), speed `au_ecm_pac_n = 0.5034` (`:1400`) |
| participation | `:2731` `lfp_gap = rho_lfp*lfp_gap(-1)+alpha_lfp_u*u_gap(-1)+eps_lfp`, `0.85 / -0.15` | `:2765`, same term for term, `au_rho_lfp 0.85` (`:1771`), `au_alpha_lfp_u -0.15` (`:1707`), with the `/100` bridge |
| the three Leontief leaves | `:2446` `ln_N_m`, `:2501` `ln_N_nmk`, `:2516` `ln_N_ag` — each `ln_N_x(-1) + n_q_x*(dln_Q_x - g_x - dln_lambdaN - dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star [- nmk_trend])`; `n_q_m 0.2414`, `n_q_nmk 0.2538`, `n_q_ag 0.25` | **absent, and their inputs are absent**: `AU_Q_M_L`, `AU_Q_AG_L`, `AU_LAMBDAN` occur **0 times** in `consumption_joint.mod` [stated]. `AU_DLN_Q_NMK` (`:2657`) and `AU_NMK_TREND` (`:2636`) DO exist |

**UNIT CLASSES.** `AU_U_GAP`, `AU_UBAR`, `AU_UBAR_EFF`, `AU_PIW_GAP`, `AU_PIBAR` are **PERCENT (pp)**, SS 0 for the gaps. `AU_N_LEVEL`, `AU_LFP_GAP`, and every difference of `AU_NSTAR_L` are **FRACTION** (`0.01 = 1 pp`), SS 0. `AU_NSTAR_L`, `AU_NSUP_L`, `AU_LSUP_L`, `AU_POP_L`, `AU_EFF_L` are **trending exogenous LOG LEVELS**, not launch-zero, read only in differences or against `log(AU_N)`. The **only** bridges in the block are the single `100*` in `:2681` and the single `/100` in `:2765`, both asserted by regexp in 3.8A control C7 (`T:101`, PASS) [stated].

### B. What 3.8A measured, and the column it did not read

`P:19` derives `share_n_m*n_q_m + share_n_nmk*n_q_nmk + share_n_ag*n_q_ag = 0.090006` from the compiled shares [stated]. The 3.8A adjudication and the R20 memo (`PROVISIONAL_RULINGS.md:86`) read this as production's **retention** of a labour-supply trend. **It is not.** It is the coefficient on the `net*` half of a pair whose `own*` half `P:132-149` prints beside it. Production's actual retention, `−ln_n_level(q) / cum(trend)(q)`, computed from the two tables in the same report:

| q | 1 | 2 | 3 | 4 | 6 | 10 | 20 | 200 |
|---|---|---|---|---|---|---|---|---|
| `eps_pop_bar` (trend = `cum dln_pop_bar`, `P:177-194`) | **+7.35 %** | −20.49 | −27.63 | −22.24 | −5.09 | +7.34 | +2.65 | **+4.52 %** |
| `eps_ustar` (trend = `cum dln_emprate`, `P:89-106`) | **+7.28 %** | +15.88 | +25.94 | +32.42 | +33.14 | +12.60 | −9.17 | **−23.01 %** |

[inferred arithmetic; every input is a printed line of `p38_prod_ugap_report_3_8A.txt`, reproducible by hand]. **Two shocks, two different biphasic retention paths, agreeing only at Q1 (~+7.3 %) and nowhere else.** `0.090006` appears in neither column at any quarter on either shock.

### C. The twin's Q1 is zero by the recursion, not by a parameter

`T:176` / `T:327`: at Q1, `dv_logAN` is `+1.239915e-04` / `+1.014847e-04` and **all of it is the `au_n_ygap_sr` leg** — `TARGET +0.000e+00`, `PEO 0`, `PEHAT 0`, `GN 0`, `RES 0` [stated]. The host reads `AU_N_TARGET(-1)` (`:2231`), so nothing in `AU_N_O`, `au_emp_scale`, `au_ecm_pac_n` or the three `au_n_pac_L*` lags can produce a Q1 response. Removing the `(-1)` from `AU_N_O` (`:2234`) does not change this. ⇒ **`AU_U_GAP@Q1 = 100·ΔAU_NSTAR_L` minus a term of order 1e-4, on any parameterisation of the present architecture.**

### D. Bases, steady states, END dates, and the OLS cost of the refused candidate

`AU_USTAR_GAP` is identically zero in every certified experiment (`:2780`; no certified shock fires `res_AU_USTAR`) — ARM A moves `AU_UBAR`. `AU_NSTAR_L` moves on **only two** of the ten certified shocks. Last finite quarter (`T:33-42`) [stated]: `AU_N` **2026Q1**, `AU_W` 2026Q1, `AU_PIW_GAP` 2026Q1; `AU_NSTAR_L`, `AU_NSUP_L`, `AU_UBAR`, `AU_U_GAP`, `AU_LFP_GAP`, `AU_PROD_TR`, `AU_PQ_NM` **2025Q4**. ⇒ any new regressor built from `diff(AU_NSTAR_L)` is **NaN at 2026Q1** and would shorten the employment block's `dyn_ols` range by one quarter or force a truncation — a concrete cost of R22 option (α), to be paid explicitly, never silently.

**NOT CHANGED BY THIS ROW.** Every file under `dynare/`, `data/`, `documentation/`; every file under `dd_twin/`; every pin **value** (`equivalence_pin.txt` INSIDE **22** `:365` / TOTALGAP **103** `:372`, `biphasic_legs.csv`, `equivalence_legs.csv`, `identity_history_pin.txt`, `zero_loaded_pin`, `EIG_PIN`, `target_convention_pin`); Check Z's count (**41**, `T:25`/`T:431`); Phase 3 stays PARKED (§1.-324); the R8 block stays EMPTY (§1.-323). No closed item is touched (`theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`, `theta_dem` LOCKED, `alpha_c_r=0`, the +1 PV restriction, the insulated belief VAR, the m=1 MCE recursion, `ln_Leff_cyc`, the `s_bar` base, the `pQ_level` SUBST). **K7 stays killed; `AU_DPOP_BAR` is not touched.**

## §1 THE CHANGE — three text edits, zero model files, zero MATLAB, zero battery

**E1 — the ledger cell.** `research/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md:66`. Anchor (occurs once, the tail of row 3.8's cell), replace **verbatim**:
`LIVE port L40A reserved, gated on R20.`
with:
`LIVE port L40A REFUSED AT SCOPE 2026-09-07 (3.8B, §1.-340): R20(b)'s premise falsified — production's netting terms are one half of a cancelling pair (own+net, P:149), ported alone they move the leg AWAY (+0.090 pp on a +0.957 pp gap), and production's retention is not a constant (+7.35/-27.63/+4.52 % on eps_pop_bar vs +7.28/+32.42/-23.01 % on eps_ustar at Q1/Q4/Q200). L40A UNSPENT. The two real repairs are R22's (alpha) and (beta) — the principal's.`

**E2 — the R22 memo.** `research/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md`. Anchor (occurs once, the last line of the R20 block, `:96`), APPEND **after** it the block at **ATTACHMENT A** below, verbatim, unedited.

**E3 — four pin NOTES, values untouched.** `dd_twin/aux/equivalence_pin.txt`, the four `unemployment_*` rows for `eps_ustar`/`eps_pop_bar`. **Append** to each existing note, inside the same quotes, `[RE-MEASURED 2026-09-07, 3.8B: production's retention of a labour-supply trend is NOT the 0.090006 netting constant — it is a biphasic path, +7.35/-27.63/+4.52 % (eps_pop_bar) and +7.28/+32.42/-23.01 % (eps_ustar) at Q1/Q4/Q200; the twin's Q1 is zero by the PAC recursion (T:176 TARGET +0.000e+00). Cause CONFIRMED = host basing, not a missing term. R22.]`. **No verdict, no class, no count, no `INSIDE`, no `TOTALGAP` line is edited.**

**E4 — the register entry** `§1.-340`, headline at ATTACHMENT B.

*(No `.mod`, no `.m`, no `.csv`, no `.done`, no mint file. No new parameter, no new variable, no new equation, no `dyn_ols` call, so the substring-collision check, the one-parameter-one-variable rule, the bare-LHS rule and the cherrypick-list rule have no object here. No history is generated, so no launch-quarter law and no NaN-before rule applies.)*

## §2 PREDICTIONS

Units: `AU_U_GAP` and all cert legs in **pp** (`equivalence_legs.csv` units); CPI legs in **%/q**; PF drifts "of the wall"; the triple as printed.

| # | prediction | what else would produce this number |
|---|---|---|
| **P1** | **The netting is half a cancelling pair.** `P:149` (`eps_pop_bar` Q200) shows `ownAg +2.500e-03` = `−netAg`, `ownM +2.417e-03` vs `netM −2.414e-03`, `ownNmk +2.500e-03` vs `netNmk −2.538e-03`; weighted leaf residue ≤ 4 % of `Σ share·n_q = 0.090006` | a leaf whose own-VA term happened to be small would print small `own*` too — separated because the cancellation is **exact to 4 digits on ag** and **3 on mining**, which coincidence does not produce |
| **P2** | **Naive port moves AWAY.** Adding `−0.090006·cum(trend)` to `AU_N_LEVEL` gives `AU_U_GAP@Q1(eps_pop_bar)` = **+1.0799 pp** (from +0.989852, `T:303`) against cert **+0.032514** (`P:197`) — a **+0.090 pp move away** on a +0.957 pp gap | a sign slip would give −0.900 pp; the sign is fixed twice over, by `u_gap = −ln_n_level` (`:2684`) and by `AU_U_GAP = 100*(…−AU_N_LEVEL)` (`:2681`), and both are printed VERBATIM at `T:49` and in `P`'s header |
| **P3** | **No single loading serves both shocks.** A host leg `+x·ΔAU_NSTAR_L` reproducing cert Q1 needs **x = 0.914712** (`eps_ustar`) and **x = 0.957337** (`eps_pop_bar`); at the "derived" `1−0.090006 = 0.909994` the twin lands **+0.0811 pp** vs cert +0.076196 (1.06×) and **+0.0799 pp** vs cert +0.032514 (**2.46×**) | a probe that solved only `eps_pop_bar` would report a clean 0.957 and look like a finding — the separator is that BOTH shocks are solved and printed, and the spread 0.0426 is 4.7 % of the coefficient |
| **P4** | **The retention path is biphasic and shock-specific** — §0 B's table. Any spec that quotes `0.090006` as "production's retention" is quoting a compiled number for a job it does not do | the Q1 agreement at +7.3 % on both shocks would let a Q1-only reading pass — the separator is Q4 (+32.42 vs −22.24 %), where the two shocks have **opposite signs** |
| **P5** | **Nothing moves in the model.** `mod_sha1` of `consumption_joint.mod` = `737d70bf9331…` at START and END; `equivalence_legs.csv` `319c5cfb…`, `biphasic_legs.csv` `9b9bf611…`, `equivalence_pin.txt` `c8f48c4d…`, `identity_history_pin.txt` `13adc70e…` — the first three **byte-identical**, `equivalence_pin.txt` differing **only** in the four note strings of E3 with `INSIDE 22` / `TOTALGAP 103` and every verdict token unchanged; Check Z **41**; **0 of 145 legs move**, because no battery runs | ⚠ **a `0 of 145 legs` print is byte-identical to the §8.1 failure mode (the stage never ran).** The separators are that this row *has no run to fail* and that its evidence is E1–E4's diff itself. Say this in the digest, in these words |
| **P6** | **The walls are NOT MEASURED, and must be reported in those exact words** — PILOT, BGP, `fx_ok` R0+PF, the `fx_phase` 0.02 ratchet, PF every host OWN / `pf_termpe`, the solver triple, Checks C/T/U/Q/H/O/MJ/MF. No build, no pilot, no battery ⇒ none was asked | writing "NOT TRIPPED" would read as evidence of a green wall. It is not. `TOTALGAP 103` / `INSIDE 22` hold **at pin, by non-execution**, not by measurement |

**P7 — the STANDING pre-registration for whichever repair R22 licenses** (so it is registered before, not discovered after). At the measured loading **−0.183406 pp/pp** (`= −au_w_kappa·0.063269927274/100/100·100`, `T:248`), a repair of `AU_U_GAP` to the certificate moves `AU_PIW_GAP` by **+0.174258 pp @Q1 / −0.100560 pp @Q6** (`eps_ustar`, `T:248-249`) and **+0.175581 / −0.055495** (`eps_pop_bar`, `T:397-398`) [stated].

⛔ **I disagree with the brief's stated direction, and say so with the numbers.** The certified CPI legs on both supply shocks are **CERT-NEGLIGIBLE ⛔ ESCALATED**: cert `cpi_inflation_qtr_pp` **+0.001065 @Q6** vs twin **−0.085424 @Q5** (`equivalence_legs.csv:60`), and **+0.00101** vs **−0.080569** (`:76`) — *"production says nothing happens, the twin says something does"* [stated]. The target is **zero**, and the twin's trough is **negative**. Raising early wages therefore makes the trough **SHALLOWER**, i.e. **TOWARD**. Sized: the FLOW route (`au_pq_ulc_sr 0.3488`) gives ≤ **+0.061 %/q** against a `100·dlogPQNM` trough of −0.159 @Q5 (`T:225`) = **38 % shallower**; the LEVEL route (`au_pq_ulc = 1`, which M6 measured owns **92.5 %/92.8 %** of the target) gives **+1.74e-03** against an `AU_PQ_O` trough of −5.900e-03 @Q6 (`T:226`) = **29 % shallower**. ⇒ **PREDICTION: the CPI *trough* legs improve 25–45 % on both shocks; the RISK is PHASE, not magnitude** — the same repair deepens Q7–Q12 by up to −0.101 pp of `AU_PIW_GAP`, so the leg's argmax may migrate from Q5 and register as a `dq` regression with no magnitude gain. [inferred arithmetic — a signed chain, not a run; it is exactly the kind of claim that must not wear a measurement's confidence.]
**Second risk, unpriced anywhere to date:** `AU_N` is live into household income — `:2843` `AU_COE = AU_W*AU_N`, `:2846` `AU_HH_DIR = AU_COE/AU_PQ`, `:1952` `AU_WB_L = log(AU_HH_DIR)−AU_YSTAR_L−au_wb_l_launch` → consumption. A repair that makes employment jump ~0.91 % at Q1 raises the wage bill by 0.91 % on impact, and `eps_ustar/gdp_pct` is **already** twin +1.0625 @Q20 against cert +0.611914 @Q12 (`equivalence_legs.csv:50`) — i.e. **already 1.74× and 8 quarters late**. Pushing it further is a clause-3-adjacent risk on `gdp_pct` and must be in R22's own prereg.

**P4b — THE FRAGILE PAIRS, STATED BEFORE THE DATA.** The COMPLETE `twin_lobe_ratio ≥ 0.95` set in today's live `dd_twin/parity/biphasic_legs.csv` is **five pairs** [stated]:

| leg | line | ratio | `t1b_sign_ok` today | label |
|---|---|---|---|---|
| `eps_c/cpi_inflation_yy_pp` | `:13` | 0.966318384939954 | **0** | `biphasic FRAGILE`, no T1 label |
| `eps_s/policy_rate_ann_pp` | `:29` | 0.95204661079341 | **1** | `T1:LOBE-ORDER` |
| `eps_s/policy_rate_qtr_pp` | `:30` | 0.95204661079341 | **1** | `T1:LOBE-ORDER` |
| `eps_g/unemployment_rate_pp` | `:115` | 0.971905357234878 | **1** | `biphasic FRAGILE cert-fragile` |
| `eps_g/unemployment_gap_pp` | `:116` | 0.971905357234873 | **1** | `biphasic FRAGILE` |

**Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.** This row's own object, disclosed: `eps_ustar/unemployment_gap_pp` ratio 0.378825, `t1b 0`; `eps_ustar/unemployment_rate_pp` `T1:INVERTED`, `t1b 0`, ratio 0.390671; **`eps_pop_bar/unemployment_rate_pp` and `/unemployment_gap_pp` are ALREADY `T1:INVERTED` with `t1b_sign_ok = 0`**, ratio 0.381894 (`:70,71`) — not in the fragile class, already 0, so they **cannot** change 1 → 0. `3.8B` writes no csv, so no label can flip; the set is stated so a later flip cannot be back-dated here. ⚠ **These two rows carry the ONLY sign licence on a labour leg** (`equivalence_legs.csv:74,75`, FINDINGS_P40_P44 F3) — so under any R22 port, clause 3's base sentence bites on them in full.

## §3 CONTROLS — each traceable to the line that computes its verdict, each able to be SEEN TO FAIL, each sweeping the whole series

- **C1 — the retention table is re-derived, not quoted.** Recompute all 16 cells of §0 B from `P:44-61`, `P:88-106`, `P:131-149`, `P:176-194` and assert each to 0.5 pp of the value printed here. **FAILS** if `0.090006` reappears at any quarter on either shock — which is the whole claim. Whole sweep Q1..Q200, not the quarters that suit it.
- **C2 — the cancellation is checked on every leaf at every printed quarter**, not at Q200 only: `|own_x(q) + net_x(q)|` reported for x ∈ {m, nmk, ag} at all 18 `QS` on both shocks. Seen to fail if any leaf's pair fails to converge.
- **C3 — the AWAY sign of P2 is derived twice**, once from `u_gap = -ln_n_level` (`au_pac.mod:2684`) and once from `AU_U_GAP = 100*(…-AU_N_LEVEL)` (`consumption_joint.mod:2681`), both quoted VERBATIM. Disagreement is a STOP.
- **C4 — the two-loading solve is shown**, both algebra lines, both inputs cited to `T:150`/`T:176` and `T:303`/`T:327`. If the two loadings agree to 3 decimals, P3 is void and the refusal must be re-argued.
- **C5 — the Q1-zero claim is read from the report, not asserted**: `T:176` and `T:327` quoted with their `TARGET +0.000e+00` column.
- **C6 — scope.** `git hash-object dd_twin/model/consumption_joint.mod` = `737d70bf9331…` before and after; `git status --porcelain` shows **exactly** E1–E4's files and nothing under `dynare/`, `data/`, `documentation/`, `dd_twin/`.
- **C7 — pin invariance.** `sha1` of `equivalence_legs.csv`, `biphasic_legs.csv`, `identity_history_pin.txt` **identical**; `equivalence_pin.txt` diffed line-by-line and asserted to differ **only** inside the four quoted note strings, with `INSIDE | 22` and `TOTALGAP | 103` byte-identical. A diff that touches any other line is a STOP.
- **C8 — the Check Z count is PRINTED, not asserted**: 41 at both ends, read from `dd_twin/L38D.done`.
- **C9 — the CPI direction is stated as [inferred] and its inputs are quoted**: `equivalence_legs.csv:60,61,76,77` for the certificates, `T:225,226` for the twin's troughs. A digest that presents P7 as measured is a clause-4 stop.

*(3.8A's C1/C2/C3/C4/C5/C10 have no object here: nothing is simulated, so there is no normalisation, no identity residual, no superposition and no solver triple to assert. Saying so is the control.)*

## §4 KILL CLAUSES

1. **PF / gate walls — NOT MEASURED** (these words, never "not tripped"). `3.8B` runs no PF battery, no pilot and no build, so `pf_termpe` was never asked and **a PF own-rate REFUSAL on any host would be clause 1** for whatever R22 licenses. If any of E1–E4 cannot be applied because its anchor does not occur exactly once, that is a **STOP**, not a null.
2. **Check Z growing unadjudicated ⇒ REVERT.** No battery runs and no verdict, class or count is written, so Check Z cannot move; the digest must **PRINT 41 unchanged as evidence, not assert it** (C8).
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with these pre-registered qualifications — both sentences VERBATIM from `PREREG_1_9_T20_TARGET_LAG.md:40-41`:**
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. `[the block's membership sentence that followed here is superseded — see the R8 STATUS bullet below]`
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **R8 STATUS AT THIS STAGE: the block is EMPTY (0 members) and stays empty (§1.-323).** Emptied by register entry; **a battery revert does not undo a register entry** (§1.-324 §5); only a register entry could refill it and `3.8B` proposes none. ⇒ **the R8 sentence exempts nothing here.**
   - **HOW CLAUSE 3 WILL READ A FLIP *TOWARD*, pre-registered for R22.** `eps_pop_bar/unemployment_rate_pp` and `/unemployment_gap_pp` are already `T1:INVERTED` with `t1b_sign_ok = 0` (`:70,71`); a repair that shrinks the Q1 hump below the twin's own tail lobe **−0.378019 @Q14** moves the argmax to Q14, whose sign matches the cert argmax, i.e. `t1b_sign_ok` **0 → 1** — **not a kill**, an IMPROVEMENT, obliging the pin row to move OPEN → `ATTRIBUTED(...)` with the flip's numbers and the word **TOWARD** in the note (the `equivalence_pin.txt:100-107` precedent). Clause 3 kills only on **AWAY**, and on these two rows the sign IS licensed (`equivalence_legs.csv:74,75`).
   - **AT `3.8B` THE CLAUSE IS INAPPLICABLE BY CONSTRUCTION**: no model file changes, no leg is re-scored, no csv is written (C6/C7 are the evidence). A leg value found to have moved is C6 failing ⇒ clause 4.
4. **Any control (C1..C9) fails ⇒ STOP.** Widening a tolerance is the forbidden move. **Clause 4 covers this row's own text**: an edit applied to a non-unique anchor, a note that changes a verdict token, a digest that reports P7 as measured, or an empty section, is a clause-4 stop, not a null result.
5. **Check H / residual-free identities.** `3.8B` owns **no** Check H row and writes **no** history; `identity_history_pin.txt` contains **zero** rows naming `AU_U_GAP`, `AU_N_LEVEL`, `AU_NSTAR_L` or `AU_N` [stated, 0 matches]. If any edit is found to have broken a residual-free identity it does not own, **fix the construction, never the pin**.

**Comparator WARNINGS — disclose, never clausal:** the `unemployment_rate_pp` OBJECT MISMATCH (`equivalence_legs.csv:58`, `u_meas_rep` loads `lfp_gap` at 1 and `u_gap` at `phi_lfp = 0.5`, with `eps_ustar` pinned `OBJECT-MISMATCH/UNAVAILABLE` while `eps_pop_bar` is pinned `ATTRIBUTED` — an inconsistency worth naming and not worth fixing here); the arrival-profile difference (production 44.2 % of the population trend at Q1 vs the twin's 100 %) which is a **convention**, reported as a size and never as a verdict; the FR-BDF unemployment class band.

## §5 ARTEFACTS AND TAG

Tag **`3.8B`**. No probe, no log, no report, no MATLAB. Artefacts: `DIGEST_3_8_LIVE_PORT_REFUSED_3_8B.md`, `ADJUDICATION_3_8_LIVE_PORT_3_8B.md`, this spec filed as `STAGE_SPEC_3_8_LIVE_PORT_L40A.md`. **Ledger cell:** per Check O the cell cites the model state the refusal is grounded in — the shipped `mod_sha1 737d70bf9331…` and battery `L38D`, both PRINTED. **`dd_twin/3_8B.done` must NOT be minted; mint files are stamps only.** **Battery tag `L40A` is NOT CONSUMED and remains RESERVED for whatever R22 licenses.**

## §6 WHAT THIS ROW DOES NOT DECIDE

It does not rule R22 — **that is the principal's, and the spec stops there.** It does not re-open K7 or touch `AU_DPOP_BAR` (R20's own option (c)/(d) are untouched and remain open). It does not close row 3.8 negative: the defect is real, is 11.110× at Q1, and blocks row 3.6 (the Taylor rule's `unemployment_gap_pp` input) — it is **PARKED ON A RULING**, not closed. It does not land, re-spec or re-park rows 3.3, 3.3b, 3.6, 3.7 or 1.3, does not un-park Phase 3, does not rule on R18. It does not re-base the twin's employment host, does not reverse the SUBST adjudication at `au_pac.mod:2194`, and does not touch `au_ecm_pac_n`, `au_emp_scale`, `au_phi_lfp`, `au_alpha_lfp_u`, `au_w_kappa`, `au_pq_ulc`, `au_pq_ulc_sr` or the `AU_PV_U` literal. It tunes nothing toward any band. It does not measure MCE or HYBRID. It does not re-adjudicate M6's OUTCOME U, which stands and which P7 above uses as an input.

---

### ATTACHMENT A — the **R22** memo, to be filed VERBATIM under §1 E2

> ## R22 — FILED for the principal (2026-09-07, §1.-340; NO provisional ruling taken)
>
> **Why it exists.** R20(b) was adopted on 2026-09-07 and instructs `L40A` to "port production's industry-share-weighted netting into the twin's `AU_U_GAP`/`ln_n_level` basing". Specifying it falsified its premise, from 3.8A's own report:
> 1. **The netting terms are one half of a cancelling pair.** `p38_prod_ugap_report_3_8A.txt:149` prints `own*` beside `net*`: at Q200 on `eps_pop_bar` `ownAg +2.500e-03` cancels `netAg −2.500e-03` exactly. What removes the trend from production's `u_gap` is the leaves' **own-VA** response; the netting is what stops it double-counting.
> 2. **Ported alone it moves the leg AWAY**: `AU_U_GAP@Q1(eps_pop_bar)` +0.989852 → **+1.0799 pp** against cert +0.032514.
> 3. **There is no constant to port.** Production's retention of a labour-supply trend is biphasic and shock-specific: `eps_pop_bar` +7.35 / −27.63 / +4.52 % and `eps_ustar` +7.28 / +32.42 / −23.01 % at Q1 / Q4 / Q200. `0.090006` is not the retention at any quarter on either shock.
> 4. **No parameter can move the twin's Q1.** The host reads `AU_N_TARGET(-1)`, so `T:176`/`T:327` print `TARGET +0.000e+00` at Q1; production's trend passes *outside* the host (`au_pac.mod:2608`).
>
> **The options.**
> - **(a) CLOSED NEGATIVE.** Accept the twin's level basing as a disclosed divergence; pin the four unemployment legs OPEN with the retention table; row 3.6 inherits it. Cost: the twin's unemployment gap stays 11.110× at Q1 and wrong-signed at Q3.
> - **(α) A DISCLOSED CONTEMPORANEOUS TREND LEG in the twin's host.** One new parameter `au_n_ntrend`, one new derived variable `AU_DNSTAR_DEV = diff(AU_NSTAR_L) − au_g_pop/100` (the `AU_HD_GAP:2687` idiom), one additive term in `[name='AU_N']`. Inert on **8 of the 10** certified shocks. ⚠ Its loading is **not** production's netting constant: the two certified shocks demand **0.914712** and **0.957337**, and at `1−0.090006 = 0.909994` the twin lands 1.06× cert on `eps_ustar` and **2.46×** on `eps_pop_bar`. ⚠ It also costs one quarter of the block's `dyn_ols` range (`AU_NSTAR_L` ends 2025Q4, `AU_N` 2026Q1) and opens the `AU_COE → AU_HH_DIR →` consumption channel on impact, against an `eps_ustar/gdp_pct` leg already 1.74× and 8 quarters late. **It is CALIBRATION, and calling it "the netting" would be false.**
> - **(β) PRODUCTION'S ARCHITECTURE.** `log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` as a definition, the PAC host moved onto `AU_N_LEVEL` with a stationary target. This is the faithful port and the only one that makes the netting *emerge*. It is a LARGE stage: it retires `AU_N_O`/`au_emp_scale`/`au_emp_tar_const`, changes the `pac_target_info` component structure and `pe_n_o`, touches the `esat_n` companion's eqtag list (`employment.mod:179`), the minted h-vectors, Check B and Tier-3 Leg A, and re-estimates the block.
> - **(γ) BOTH**, sequenced (α) as an interim with (β) filed as its successor.
>
> **The orchestrator's recommendation, not a ruling:** **(β)** is the only faithful repair and should be specced as its own ladder row with its own battery; **(a)** is the correct interim so the ladder is not blocked. **(α) is refusable on the measured two-loading contradiction** and should not be taken as "the netting repair" under any reading of R20(b).
>
> **What decides it cheaply, if the principal wants evidence before ruling:** one build of (α) at `au_n_ntrend = 0.909994`, scored on the two supply shocks only, with the CPI-phase and `gdp_pct` risks of §2 P7 pre-registered. That is a stage, not a probe, and it needs this ruling first.
>
> **Dependants:** ledger row 3.8's `L40A` (RESERVED, UNSPENT); row 3.6 (the Taylor rule's `unemployment_gap_pp` input). **Reversal path:** none needed — no code was written under R20(b) or R22.

### ATTACHMENT B — register headline for §1.-340

`ROW 3.8's LIVE PORT REFUSED AT SCOPE (3.8B, no model change, no battery, no MATLAB, L40A UNSPENT) — R20(b)'s PREMISE IS FALSIFIED BY 3.8A's OWN REPORT, READ ONE COLUMN FURTHER: production's three trend-netting terms are ONE HALF OF A CANCELLING PAIR (P:149, ownAg +2.500e-03 cancels netAg −2.500e-03 exactly; ownM/netM 2.417 vs 2.414e-03; ownNmk/netNmk 2.500 vs 2.538e-03), so what removes the trend from production's u_gap is the leaves' OWN-VA response and the netting is only what stops it double-counting; ported alone the netting moves the leg AWAY (+0.090006·cum(trend) enters u_gap POSITIVELY ⇒ twin Q1 +0.989852 → +1.0799 pp against cert +0.032514); and there is NO CONSTANT TO PORT — production's retention of a labour-supply trend is biphasic and shock-specific, +7.35/−20.49/−27.63/−22.24/−5.09/+7.34/+4.52 % (eps_pop_bar) against +7.28/+15.88/+25.94/+32.42/+33.14/+12.60/−23.01 % (eps_ustar) at Q1/2/3/4/6/10/200, agreeing only at Q1 and OPPOSITE-SIGNED at Q4; 0.090006 is the coefficient on the net* half alone and is production's retention at no quarter on either shock. The faithful port needs BOTH halves of each leaf ⇒ three sector VA levels the twin does not carry (AU_Q_M_L / AU_Q_AG_L / AU_LAMBDAN: 0 occurrences), three new histories, and an AU_N_LEVEL re-composition that DOUBLE-COUNTS non-market employment inside the twin's single AU_N unless the host is re-based — the architectural re-basing R20(b) does not license. And no parameter can move the twin's Q1 in any case: the host reads AU_N_TARGET(-1), so T:176/T:327 print TARGET +0.000e+00 at Q1 and the whole Q1 response is the 1.2e-04 au_n_ygap_sr leg. TWO REAL REPAIRS EXIST — (α) a DISCLOSED contemporaneous trend leg (one param, one derived variable, inert on 8 of 10 shocks, but the two shocks demand loadings 0.914712 vs 0.957337 so one constant cannot serve both, and it costs one quarter of the block's OLS range) and (β) production's own architecture (log(AU_N) = AU_NSTAR_L + AU_N_LEVEL with the PAC on the gap, which retires AU_N_O/au_emp_scale and touches the esat_n companion, the minted h-vectors, Check B and Tier-3 Leg A) — FILED AS R22, THE PRINCIPAL'S. Also corrected: 3.8A's P8 note and this brief both mis-stated the CPI direction — the certified CPI legs on both supply shocks are CERT-NEGLIGIBLE (+0.001065/+0.00101 @Q6) against a twin trough of −0.085424/−0.080569 @Q5, so raising early wages makes the trough SHALLOWER, i.e. TOWARD, by 29 % on the LEVEL route (M6's 92.5 % owner) and 38 % on the FLOW route; the real risk is PHASE (the argmax migrating off Q5) and the unpriced AU_COE → AU_HH_DIR → consumption channel against an eps_ustar/gdp_pct leg already 1.74× and 8 quarters late. Twin state unchanged 373 (aux 66) | 122 | 738 | 737d70bf9331; INSIDE 22, TOTALGAP 103, Check Z 41, R8 block EMPTY, L40A RESERVED. NEXT: R22.`

---

### Files this spec cites (absolute)

- `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod` — `:2196, 2199, 2257, 2446, 2501, 2516, 2605, 2608, 2684, 2711, 2714, 2717, 2731, 2739`
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/model/consumption_joint.mod` — `:1400-1412, 1571, 1707, 1761-1781, 2231, 2234, 2240, 2248-2252, 2269-2273, 2428-2432, 2636, 2653-2657, 2669, 2672, 2678, 2681, 2684, 2687, 2755-2789, 2843, 2846, 1952`
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/supply.mod` — `:405-484, 578-631`; `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/employment.mod` — `:25-64, 179, 234-257, 288-342`
- `/Users/davidstephan/Documents/AUSPAC/research/ecb_ladder_2026-09-02/p38_prod_ugap_report_3_8A.txt` — `:19, 44-61, 88-106, 108-120, 131-149, 176-194, 196-208`
- `/Users/davidstephan/Documents/AUSPAC/research/ecb_ladder_2026-09-02/p38_twin_ugap_report_3_8A.txt` — `:49, 101, 106, 150, 176, 225-226, 248-249, 303, 327, 397-398, 431-437`
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/equivalence_legs.csv` — `:50, 58-61, 74-77, 79`; `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/biphasic_legs.csv` — `:13, 29, 30, 55, 56, 70, 71, 115, 116`
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/aux/equivalence_pin.txt` — `:365, 372`; `/Users/davidstephan/Documents/AUSPAC/dd_twin/aux/identity_history_pin.txt` (0 labour rows)
- `/Users/davidstephan/Documents/AUSPAC/research/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md` — `:70, 76-96` (R20); `PREREG_1_9_T20_TARGET_LAG.md:40-41`; `STAGE_SPEC_3_8_LABOUR_UGAP.md:68-72`; `ADJUDICATION_3_8_LABOUR_UGAP_3_8A.md:57-68`; `ADJUDICATION_M6_TARGET_SPLIT_M6A.md:23, 58`; `/Users/davidstephan/Documents/AUSPAC/research/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md:66`

**Two corrections the orchestrator should carry regardless of the ruling:** (i) `employment.mod:40`'s claim that "`AU_W`'s host reads `diff(log(AU_YER/AU_N))`" is **[superseded]** — the compiled host at `:2429` reads `au_w_prod_sr*diff(AU_PROD_TR)` and `AU_RW_L`, and `AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L` (`:2678`) does **not** read `AU_N`; (ii) `PROVISIONAL_RULINGS.md:86` and `ADJUDICATION_3_8_LABOUR_UGAP_3_8A.md`'s "production nets to 0.090006 per unit of shift" is a **half-pair coefficient**, not a retention, and every downstream sentence resting on it needs the §0 B table instead.