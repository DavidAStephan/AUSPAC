<!-- Generated 2026-06-08 by an ultracode workflow (wf_c67fcb82-725, 31 agents): 4 recon +
     6 work-streams x (design + 3 adversarial verifiers) + integrate/critic/final. All locators
     verified live at HEAD fbb6ed7. Builds on CURE_NONMONETARY_INVESTIGATION_2026-06-08.md. -->

# PATH-B RE-ARCHITECTURE — the integrated, staged, eig-gated cure plan (FINAL)

Verified live at HEAD `fbb6ed7`, `main`, `dynare/au_pac.mod` clean. This single plan folds the five work-streams (core-passive-gdp, component-external-targets, potential-hysteresis, commodity-fx-channel, belief-expectation-regen) and the staging-eig-gating spine into one dependency-ordered sequence, with every verifier fix AND every critic correction applied, and every infeasible step's fallback named.

**Four critic material errors corrected in this final** (all re-verified live): (E1) `:3037`/`:3038` are two distinct SS pins — disambiguated everywhere; (E2) `lambda_qn` (`:1025`, the EC-drain `−lambda_qn·yhat_nm(-1)`) ≠ `lambda_q` (`:1023`, the belief AR) — Fallback-4 is now explicitly scoped to the non-rewrite branch only, because the rewrite **deletes** `lambda_qn`; (E3) the hysteresis strip carries a `(1−alpha_nm)=0.65` scaling AND has two unstated collateral employment-trend consumers (`dln_n_star :2234`, `ln_N_star :2091`) — this is the decisive reason Stage 2 clones rather than in-place edits; (E4) the `n_hat` "re-point" is a phantom (`n_hat :1748` already loads `ln_QN_nm(-1)`, not yhat) — dropped. **The verdict is re-weighted** (§11): the binary is NOT Stage-3 BK (likely PASS) but whether the user ratifies the `beta_s_tot` amputation the s_gap pairs require.

---

## 1. Objective + the cure thesis

**Objective.** Make `NONMON=1 check_bk_var` (REGIME=0, production VAR) PASS all 10 non-monetary pairs (5 shocks × {yhat_au<2%, s_gap<6%}, all reverting) while keeping monetary SANE (|yhat_au|<2%), `max|eig(T)|≤1+1e-6` (`check_bk_var.m:88`), `max|SS|<1e-8`, and re-passing the O2 hybrid gate (`check_bk`, `n_exp==nfwd`, `:53`).

**The cure thesis — remove the free accumulator, not damp it.** The amplifier is the temporal integral at `au_pac.mod:1855`: `ln_q_nm_real = ln_q_nm_real(-1) + yhat_dom − w_ib·w_ib_m·dln_ib_m + eps_q − lambda_qn·yhat_nm(-1)` (verified live), a level state with retention `1−lambda_qn = 0.90`. A persistent demand inflow `yhat_dom` into a 0.90-retention level geometric-sums to a `1/(1−0.90)=10×` low-frequency gain; the gap `yhat_nm = ln_q_nm_real − ln_QN_nm` (`:1856`) inherits that integral and propagates it to `yhat_au` (`w_qn_nm=0.6043`, `:1823`). The ECB-MC structure has **no such state**: real GDP is a passive Divisia growth identity (`ecb_mc_equations.txt:86-95`) that feeds nothing back, the output gap is `realized − exogenous-RW potential` with target ≡ 0 (`:103`), and each component error-corrects to its own external bounded target.

**Why incremental calibration cannot.** Raising `lambda_qn` (0.10→0.20→0.40) only shortens the integral's memory; it never removes the integration, and the on-disk probe confirms it: `lambda_qn=0.20 + beta_s_tot=0.020` gives eps_g +30.7→+24.8%, commodity s_gap −137→−41% — **gate still FAILS**, monetary degrades (−0.66→−0.56%, little headroom). Re-pointing the ECM targets to external `ln_z` while the accumulator survives was tested **INERT** (CURE Rank 5): the integrator launders any upstream boundedness back into a near-unit-root level. Deleting hysteresis while the accumulator survives is **WORSE** (CURE Rank 6: eps_g +30.7→+37.9%) — hysteresis is a stabilizing brake *for the integral*. The only structural cure is to delete the integral and replace the brake with genuine mean-reversion, atomically.

**The linchpin (verified live).** The belief companion `aux_consumption.mod:99` is a plain `var_model` (NOT `trend_component_model`), and both it and `b_yhat_nm` (`au_pac.mod:1638`) already model `yhat_nm` as a stationary AR(`lambda_q`=0.6959, `:1023`) sharing `eps_q` with the realized side. The bounded form the cure needs is therefore **already structurally admissible** in the companion — the rewrite brings the realized side toward the belief, not away from it.

**The decisive BK reframing (verified).** Production is REGIME=0, purely backward (`check_bk_var.m:33` asserts `backward = max(abs(Jp1(:))) < 1e-10`, `n_exp=0`). **There is no Blanchard-Kahn count in REGIME=0, so the edim 5→7 flip cannot bite the success bar.** The REGIME=0 hazard is the lower one: `max|eig(T)|>1` (a too-persistent backward mode) or a singular `J0`. The edim flip is a REGIME=1/O2 phenomenon, re-checked only at the end. This materially de-risks the framing — the cure removes a unit root and inserts a stationary one (eig moves *inward*). **But the framing also under-weights the real binary (§11): s_gap is structurally decoupled from the accumulator (`:2381`), so the demand cure cannot clear the two s_gap pairs at all.**

---

## 2. The atomic CORE — what MUST land together, and why

Three independently-tested facts force a single atomic commit (one edit-set, one dual-gate):

1. **Accumulator removal** (`:1855-1856`): replace the free integral with a stationary AR gap.
2. **Exogenous potential** (Stage-2 clone `ln_QN_nm_exo`): the gap reverts to a hysteresis-free exogenous RW.
3. **Hysteresis decision**: the brake is *replaced* by the gap's own mean-reversion `rho_ynm<1`.

**Why atomic (each refuted as a partial):** (a) accumulator-removal with hysteresis retained → the bounded gap reverts to a gap-contaminated potential, re-introducing the loop ECB-MC forbids; (b) hysteresis-removal with the accumulator present → Rank-6 WORSE; (c) target re-point alone → Rank-5 INERT. They are one saddle: the integral, its gap definition, the potential it reverts to, and the hysteresis feedback. Split them and you get either a strictly worse IRF or a broken gate. **The Rank-6 trap is avoided precisely because the brake is never absent — within the same commit, `rho_ynm<1` is the new brake, AND the Stage-2 exo-scaffold lands first (ordering enforced) so no intermediate state has a bounded gap reverting to a gap-contaminated potential.**

**The fatal Edit-2 correction (core-passive-gdp verifier, MANDATORY).** The naive form `yhat_nm = rho_ynm·yhat_nm(-1) + forcing − (dln_y_star_nm − g_y)` **breaks SS bit-identity**: at REGIME=0 SS, `dln_y_star_nm=0` (`:3023`) so `−(dln_y_star_nm − g_y) = +0.75 ≠ 0`, giving `yhat_nm=+0.75` and failing `ss_ok`. The trend term is **double-counted** — `yhat_dom` is already the de-drifted Divisia sum (`:2584`, every leg is `dln_x − g_x`). **Drop the trend subtraction entirely.**

**The contemporaneous-loop correction (Recon-3 staging verifier, MANDATORY).** The form `yhat_nm = rho_ynm·yhat_nm(-1) + (yhat_dom − ...)` keeps **contemporaneous** `yhat_dom` on the RHS, and `yhat_dom → dln_c/dln_ih → yhat_au → yhat_nm` (via `b3_c`/`b3_ih` at `:1700/:1733`) closes a within-period algebraic cycle the current predetermined-level form does not have → risk of singular/ill-conditioned `J0` that `diag_eig_mode` cannot diagnose. **Lag the demand forcing** to break the cycle and match the belief's own lag-1 timing.

**The shipped CORE equation (both corrections applied):**
```
yhat_nm      = rho_ynm*yhat_nm(-1) + (yhat_dom(-1) - w_ib*w_ib_m*dln_ib_m(-1) + eps_q);
ln_q_nm_real = ln_QN_nm_exo + yhat_nm;   // pure no-lag reporting identity (verified: read nowhere else)
```
with `rho_ynm = lambda_q = 0.6959` (`:1023`, the belief's own coefficient → realized≡belief, Stage 5 a near-no-op). **IDENTIFICATION HONESTY (critic):** `lambda_q` was estimated as the *belief's own* persistence, not the realized non-mining gap's; reusing it makes realized≡belief by **construction, not data**. This is a **calibration choice dressed as identification** — disclose it as calibration (consistent with the retired "nothing-calibrated" rule; call it what it is). At SS: `yhat_nm = 0.6959·0 + 0 = 0` ✓ bit-identical; `ln_q_nm_real = ln_QN_nm_exo(SS) + 0` ✓ pin `:3037` holds; `yhat_nm=0` pin `:3038` holds. **Both SS pins (`:3037` ln_q_nm_real, `:3038` yhat_nm) are DISTINCT lines and BOTH stay — neither is the trend (E1).** `ln_q_nm_real` stays declared and in `stoch_simul` (do **not** delete it). The `+eps_q` direct term survives (handled by S0, not the model).

**The CRITICAL term the rewrite DELETES (E2).** The live `:1855` ends in `− lambda_qn·yhat_nm(-1)` (verified). The shipped CORE removes this term. **Therefore `lambda_qn` (`:1025`) no longer appears in the demand law after Stage 3.** Any later instruction to "raise `lambda_qn`" (Fallback 4) is **incoherent with the rewrite** and applies ONLY to the non-rewrite Fallback-2.5 branch — flagged explicitly there.

**Effort:** the CORE is ~4 model edits + the Stage-1 exogenous-potential scaffold it reverts to + the 5 contemporaneous J0 readers. The wall-clock cost is the gate battery and the lagged-forcing `rho_ynm` sweep, not the edits.

---

## 3. Staged plan — ordered steps

Branch `path-b-rearch` off `main`. `main` stays production. Dual-gate + commit every step. Toolchain: `/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "<cmd>"`.

**Baseline regen (prerequisite, Recon-WS error #1).** The plan's legacy "baseline to beat" (eps_g +30.69%) is the **pre-Architecture-B** number. HEAD `fbb6ed7` already ships `lambda_qn=0.10`/`rho_pcomgap=0.60`; regenerate `check_bk_var` on committed HEAD and overwrite the baseline table BEFORE Stage 1 (real start ≈ eps_g +24.8% / eps_pcom s_gap −41% / monetary −0.56%), or you will "achieve" already-banked wins.

---

### STAGE −1 — Two scratch greps + branch (BK-trivial; the staging verifier's mandatory pre-tests) — **DONE**
- **Action:** branch `path-b-rearch`; isolate the untracked WIP (`VAR_FIX_PLAN_WIP.md`, `continue_var_fix*`, `extract_wip.py`, `build_continue.py` — all confirmed present in working tree) so the diff is clean. Confirm two facts: (1) `aux_consumption.mod:99` is `var_model` not `trend_component_model` (**verified live: `var_model(model_name = esat_consumption,`** → linchpin holds → Stage 3 admissible); (2) `ln_q_nm_real` is read nowhere but its own LoM/gap/decl/SS — **verified live: read surface is exactly `{137 decl, 1855 LoM, 1856 gap, 3037 SS}`, no dangling readers** (reporting-identity demotion is clean → no singular `J0` from a dangling reader).
- **Risk/gate:** none. **Success:** both facts confirmed. **Dependency:** none. **Fallback:** if the companion were a trend-component object, the bounded form would be inadmissible → abort to the Stage-3 calibration fallback. (It is not; proceed.)

### STAGE 0 — eps_q normalization decision (harness, no model change; BK-trivial)
- **Action (`check_bk_var.m:67-69`):** eps_q is sized `R(:,jk)*tgt` with `tgt=1.0` (verified `Yk(:,1) = R(:,jk)*tgt` at `:69`), same convention as the other non-mon shocks — it is **already economically normalized** (commodity-fx verifier: NOT raw; the "std-scale like eps_i" framing is wrong — the `sc=0.25/stdv` scaling is the *monetary* convention). eps_q's +41%@Q1 is a genuine impact response to a 1pp E-SAT-IS shock via the `+eps_q` direct term (verified live at `:1855`), which **survives any level→gap conversion** (it survives into the shipped CORE `+eps_q`). **Decision (USER-ratified):** either (a) judge eps_q on its Q2+ reverting path (skip the Q1 impact in the peak detector), or (b) accept eps_q as a structurally-impact-dominated pair that may stay out of band for non-resonance reasons. Do **not** silently re-scale to game the gate.
- **ECB-MC device:** none (instrumentation). **Risk/gate:** none. **Success:** GATE A bit-identical; eps_q row interpretable. **Dependency:** blocks Stage 3 *acceptance* (else eps_q is an unkillable phantom that masks the cure). **Fallback:** disclose eps_q as the one pair the cure is structurally powerless over (R4, HIGH).

### STAGE 1 — Channel 2 (commodity/FX), independent + open-loop (LOW BK risk; banked partial first) — **THE REAL BINARY LIVES HERE, see §11**
- **Action 1a (coefficient, zero-regen):** `beta_s_tot` 0.0624→0.020 (`:1142`). ~91% of the s_gap blow-up is the direct `−beta_s_tot·pcom_gap` term (verified live in `s_gap` at `:2381`: `... − beta_s_tot·pcom_gap + eps_s`). Monetary bit-identical (commodity chain inert under eps_i).
- **Action 1b (structural EWMA, ATOMIC with regen):** `pcom_gap = rho_pcomgap·pcom_gap(-1) + (1−rho_pcomgap)·dln_pcom` (`:1958`, currently no `(1-rho)` factor → free-stacking). EWMA is *more* stationary (`max|eig(Phi)|` falls — the safe direction). Pay the regen debt: `b_q_m_gap` law (`:1641`) + `pv_i_uip` literal (`:2375`) via `build_pv_var.m`, **in the same commit**.
- **ECB-MC device:** exogenous commodity world price (`:854-855`), FX/UIP AR(0.99) (`:611-613`), no `beta_s_tot` analog (commodity is an exogenous world price into deflators only).
- **Risk/gate:** 1a trivial. 1b LOW + belief-regen debt → GATE A + GATE B + GATE D. **eig-gate:** `max|eig(T)|` cannot rise (EWMA more stationary); confirm `build_pv_var.m` `max|eig(Phi)|<0.97` before pasting (printout at `aux/build_pv_var.m:21`).
- **Success:** eps_pcom→s_gap and eps_q_us→s_gap rows drop; monetary unchanged; GATE B `n_exp==2` (O2 default) holds; GATE D commodity band share fell.
- **Dependency:** Stage 0. **Fallback:** ship 1a alone (zero-regen partial) if 1b's regen flips O2.
- **HONEST FLOOR (commodity-fx WS) — RE-WEIGHTED TO HEADLINE (critic):** **s_gap is structurally INDEPENDENT of the demand accumulator.** Verified live: `s_gap` (`:2381`) is driven by `pv_i_uip`, `(pi_au_gap−pi_us_gap)`, and `−beta_s_tot·pcom_gap` — **none touch `yhat_nm` or the accumulator.** Therefore the entire atomic CORE (Stages 2–5) does **NOTHING** for the two s_gap breaches. Clearing s_gap<6% may need `beta_s_tot≈0.0027` (23× cut = near-elimination of the genuine commodity→AUD channel of a commodity exporter) — a **USER value-judgment / feature amputation**, not a technical fix. **And there are TWO s_gap breaches:** eps_pcom (commodity, direct `−beta_s_tot·pcom_gap`) AND eps_q_us −9.3% (routes through pi_us_gap/UIP, NOT pcom_gap). 1a/1b address only the first; the eps_q_us→s_gap pair needs the `alpha_s·pv_i_uip` UIP leg → **Stage 6 (which touches a LIVE monetary channel).** **This — not Stage-3 BK — is where "all 10 pairs PASS" actually dies (§11).**

### STAGE 2 — Exogenous-RW potential scaffold, INERT (LOW BK risk; the anchor the CORE reverts to) — **MUST land before Stage 3 (ordering enforced)**
- **Action:** add `ln_QN_nm_exo` (clone `ln_QN_nm` `:2030`) driven by `dln_y_star_nm_exo` — a clone of `dln_y_star_nm` (`:2006`) but with its `dln_n_star_bar` leg replaced by a **hysteresis-free** `dln_n_star_bar_exo`, plus an exogenous AR shock (mirror ECB-MC `DE_EPS_L_DE_T_YER` AR(0.9782), `:690`). Wire report-only (`var(η)=0`). Bit-identical.
- **★ THE `(1−alpha_nm)` SCALING + COLLATERAL-CONSUMER CORRECTION (E3, critic, MANDATORY — this is why we CLONE, not edit in place).** Verified propagation chain: `dln_n_star_bar` (`:2238`) contains `(yhat_au − yhat_au(-1))`; it enters `dln_y_star_nm = g_y + alpha_nm·dln_k_nm + (1−alpha_nm)·dln_n_star_bar + dln_tfp` (`:2006`) **scaled by `(1−alpha_nm)=(1−0.35)=0.65`** — the gap's potential reverts to hysteresis at **0.65×, not 1×** (the draft never named this factor). Crucially, `dln_n_star_bar` is **also** read by **two other live accumulators**: `dln_n_star = rho_n_star·dln_n_star(-1) + (1−rho_n_star)·dln_n_star_bar` (`:2234`) and `ln_N_star = ln_N_star(-1) + dln_n_star_bar` (`:2091`). So **editing `:2238` in place would mutate the EMPLOYMENT trend (`ln_N_star`, `dln_n_star`), not just output potential** — unstated collateral damage. **The Stage-2 clone-to-`ln_QN_nm_exo` is the correct architecture precisely because it isolates the output-potential channel: clone `dln_n_star_bar`→`dln_n_star_bar_exo` (hysteresis term dropped), route ONLY `dln_y_star_nm_exo` through it, and leave `:2238`/`:2234`/`:2091` untouched so the employment trend is preserved bit-identical.** Note: `lambda_hyst=0` (`:1414`) already zeroes the `−lambda_hyst·sigma_ces·rw_gap` leg, but the `(yhat_au − yhat_au(-1))` term is **SEPARATE** from the `lambda_hyst` term — so verify `ln_N_star`/`dln_n_star` paths are genuinely inert under the clone (they are, because we don't touch `:2238`).
- **ECB-MC device:** `DE_T_YER` (`:680-685`) — potential as a production fn of exogenous trends, no gap loading.
- **Risk/gate:** LOW (adds a decoupled I(1) RW at drift `g_y`, allowed at |eig|=1). GATE A bit-identical; GATE B confirm `n_exp` unchanged.
- **Success:** both gates bit-identical to Stage 1. **Dependency:** Stage 1. **Fallback:** if the inert RW flips O2's count, scope `@#if (REGIME==0)`.

### STAGE 3 — ★ THE ATOMIC CORE (HIGH BK risk; the go/no-go for the DEMAND side)
- **Action (ONE commit):** the shipped CORE equation from §2 (`:1855-1856`), reverting to `ln_QN_nm_exo` (Stage 2), `rho_ynm=lambda_q=0.6959`. Both verifier corrections applied (no trend double-count; lagged forcing). **The `−lambda_qn·yhat_nm(-1)` term is DELETED (E2).** The 5 *contemporaneous* `yhat_nm` J0 readers move in THIS commit (see §7 Batch-3-contemporaneous list).
- **ECB-MC device:** `DE_G_YER = realized − exogenous potential`, target ≡ 0, BIBO-bounded; `ln_q_nm_real` demoted to a passive leaf (`DE_YER`).
- **Risk/gate — the central BK hazard (but NOT the binary; see §11).** REGIME=0: removing a unit root and inserting AR(0.6959) cannot lift `max|eig(T)|>1` *unless* `rho_ynm≥1` or the forcing carries a near-unit root (the `b3_ib` loop — Stage 4). Real REGIME=0 risks: singular `J0` (mitigated: pure no-lag reporting identity + lagged forcing) and a too-persistent `rho_ynm`. REGIME=1/O2: this is where the 2→≠2 flip can bite.
- **Gate battery, in order (run scratch pre-tests first):**
  1. Scratch: `rcond(J0)` check + `rho_ynm` sweep 0.60–0.85 + Jacobian-edge probe on **both** the integral edge AND the `b3_ib` edge (`:3366=0.69`, verified the residual within-period amplifier).
  2. **GATE B first** (`check_bk`): if `n_exp≠2` (O2 default), STOP.
  3. **GATE C** (`diag_eig_mode`): validate on last-passing model first; read the new mode's top equation (jumper=lost-PV; accumulator=I(2)). **Also `rcond(J0)`** — a singular `J0` shows as failed-solve/NaN, not eig>1, and GATE C cannot eigendecompose a singular `J0`.
  4. **GATE A** (`NONMON=1 check_bk_var`): `ss_ok` FIRST (any SS drift = STOP, trace to the trend term, do NOT patch the SS pins `:3037`/`:3038`); eps_g/eps_q yhat_au rows must drop materially.
  5. **GATE D** (`diag_resonance2`): slow [0.90,1.0) band share must COLLAPSE toward `rho_ynm`. **Peak fell but band share didn't = symptom, REVERT.**
  6. **Acceptance criterion:** scratch IRF must *beat* the Stage-1+lambda_qn partial (not just be BK-green).
- **Hysteresis decision (USER-ratified):** dropping `(yhat_au−yhat_au(-1))` from the output-potential channel forfeits the documented LR-money-non-neutrality (`project_potential_output_hysteresis`). ECB-MC genuinely has none, so this is *more* faithful to the stated goal — but it is a feature loss requiring sign-off. (The employment-trend hysteresis at `:2091`/`:2234` is **preserved** by the clone, so this loss is scoped to output potential only.)
- **GO/NO-GO:**
  - GATE A demand-pairs PASS + GATE B PASS → the genuine ECB-MC cure on the demand side; proceed to Stage 4. **(Does NOT clear the 2 s_gap pairs — those gate on Stage 1/6 + user ratification.)**
  - GATE A demand-pairs PASS, GATE B BREAK (**most likely**) → ship REGIME-0-only via `@#if (REGIME==0)`, O2 keeps the old accumulator as a documented diagnostic config. **Production IS REGIME=0, so the demand cure SHIPS.** Consistent with "VAR-dl = production, O2 = diagnostic."
- **Dependency:** Stages 1+2. **Fallback ladder (honest, in order):**
  1. REGIME-0-scope `@#if (REGIME==0)`.
  2. **Fallback 2.5** (staging verifier): keep the I(1) accumulator but add an explicit EC-to-exo-potential drain `−kappa_exo·yhat_nm(-1)` — keeps `J0` shape/edim, BK-trivial, faster reversion, strictly between rewrite and lambda_qn-drain.
  3. Belief regen if GATE C shows a stale `pv_*`.
  4. **Fallback 4 — APPLIES ONLY TO THE NON-REWRITE BRANCH (E2):** raise `lambda_qn` 0.10→0.20→0.40 (muted-not-cured, watch monetary). **This knob exists ONLY if Stage 3's rewrite was NOT executed (i.e. under Fallback 2.5's retained accumulator or a full revert). It is INCOHERENT with the shipped CORE, which deleted `lambda_qn` from the demand law.** Do not present it as a live tuning knob on the rewritten equation.
  5. The wall (§11).

### STAGE 4 — Passive Divisia: bound the demand-component back-loop (LOW-MODERATE BK risk)
- **Action:** after Stage 3, `yhat_nm` reverts to exogenous potential, but `yhat_dom` still carries the residual within-period amplifier `yhat_nm → ln_ib_level_nm (b3_ib=0.69, :3366) → dln_ib → yhat_dom`. Two sub-actions, **risk-ascending**:
  - *Load-bearing:* re-point the demand ECM targets that load **yhat-contaminated potential** to `ln_QN_nm_exo` — `ib_hat` (`:1723`); `c_hat` (`:1706`), `ih_hat` (`:1736`) → the exogenous anchor. (component-external-targets WS; closes factor-demand audit #1 for `ib_hat`. **NB:** ECM re-points alone are Rank-5 INERT — the genuinely load-bearing action is the `b3_ib` loop-gain, not the re-points.)
  - **★ PHANTOM TASK DROPPED (E4, critic):** the draft's `n_hat → ln_QN_nm_exo` re-point is a **no-op**. Verified live: `n_hat` (`:1748`) **already loads `ln_QN_nm(-1)*a_n_y`** (NOT `yhat`). Re-pointing it to `ln_QN_nm_exo` is a potential-to-potential swap that is **INERT** once Stage 3 has made `yhat_nm` revert to `ln_QN_nm_exo`. **DROP it** (or, if executed at all, flag as a cosmetic alignment with zero IRF effect — do not count it as a cure action).
  - *The amplifier:* address `b3_ib=0.69` at **`:3366`** (the FINAL of three assignments — verified `:865=0.3144`, `:3156=0.3120`, `:3366=0.69`; last-wins makes `:3366` live; the CURE doc's `:3377` is stale) only if a residual eps_g/eps_q breach remains. With `yhat_nm` now bounded the loop is largely tamed; if not, route through the bounded gap / lag / reduce (estimate/calibrate, disclose). Also audit `iv_gap = rho_iv·iv_gap(-1) + psi_iv·yhat_au(-1)` (`:2605`, the THIRD feedback edge the "passive Divisia" claim glosses — component-external-targets verifier) and the b3_c last-wins gotcha (`:3151=0.0265` wins over `:824`).
- **ECB-MC device:** Divisia GDP (`:86-95`); business-inv external RW target `DE_BU_OITR_T` (`:65`).
- **Risk/gate:** LOW-moderate. GATE A + GATE B after **each batch** (do NOT batch all consumers). **Success:** eps_g/eps_q/eps_wdr fall toward band. **Dependency:** Stage 3 PASS. **Fallback:** if a re-point flips edim, keep that consumer on the old gap (SS-invariant → mixed wiring BK-consistent).

### STAGE 5 — Belief reconciliation + h_pac re-mint (LOW BK risk in REGIME=0; mandatory, not optional)
- **Action — CORRECTION (belief-regen verifier + critic, MANDATORY):** the 5 h_pac vectors read **realized** `yhat_nm(-1)` (verified live at `:1684/1729/1761/1767/1785`; coefficient `h_pac_ih_var_yhat_nm_lag_1 = 0.1096365088186536` at `:908`), NOT belief — so the Stage-3 forcing change makes them stale even at `rho_ynm=0.6959` (the AR coefficient matches but the *forcing* law changed). Re-mint the 296 h_pac via `pac.print` against the new realized law. This is BK-safe in REGIME=0 (h_pac stays a frozen-constant × predetermined-state, contributes no new modes).
- **★ UNDERSTATEMENT CORRECTED (critic): budget for a `pv_*` DRIFT, not a clean no-op.** §6 admits `rho_ynm=0.6959` matches the belief AR coefficient but **NOT** its forcing (`−sigma_q·rate-gap + delta·yhat_us` vs the realized Divisia `yhat_dom(-1)`). Because the BELIEF and REALIZED laws now **diverge in forcing**, the realized-side change can also contaminate the lag reads of `q_m_gap`, `yhat_nmk_gap`, `yhat_dw_gap` IF the belief companion `Phi` shifts, and a clean `pv_*` no-op is **NOT guaranteed**. **Honest position: Stage 5 is a real h_pac re-mint AND a likely `pv_*` drift — budget for both.** The 5 `pv_*` literals read belief `b_*(-1)`; regen them via `build_pv_var.m` whenever the belief companion `Phi` changes OR when the realized↔belief forcing divergence is shown (by the GATE-C/IRF check) to move the `pv_*` basis.
- **ECB-MC device:** `var_expectation_model` consistency. **Risk/gate:** after re-mint, **dual gate** (`check_bk_var` + `check_bk`); if O2 flips, scope the re-mint REGIME-0-only (primary fallback, ahead of disclosed-mismatch). **Monetary guard:** confirm the `pv_i_uip` `b_i_gap(-1)` loading stays within ±5% of +0.1024; if a regen drifts monetary out of band, REVERT it. **Success:** GATE A all reverting demand pairs; monetary preserved; GATE B O2 (or documented REGIME-0 scope). **Dependency:** Stage 3 (and 1b if EWMA changed the commodity basis). **Fallback:** ship AR(0.6959) belief + disclosed realized↔belief forcing mismatch (quantify its IRF effect, don't assume neutral).

### STAGE 6 (CONTINGENT) — Stationary-NFA / UIP-AR(0.99) (MODERATE BK risk; REQUIRED for the eps_q_us s_gap pair)
- **Action:** if the `alpha_s·pv_i_uip` UIP loop floors s_gap above 6% (Stage 1 floor / eps_q_us −9.3% breach), demote `pv_i_uip` (`:2375/2377`) to a tamed AR or reduce `alpha_s` (`:1133=0.15`), mirroring ECB-MC FX UIP AR(0.99) (`:611-613`) with no rich PV gain. **Risk/gate:** moderate (**FX is a live monetary channel** — re-check monetary after) — full GATE A + re-check monetary + the ±5% `pv_i_uip` guard. **Dependency:** Stage 1. **Fallback:** accept a disclosed s_gap limitation. **NOTE (§11):** because s_gap is decoupled from the demand cure, **this stage — together with Stage 1's `beta_s_tot` amputation — is the actual gate on "all 10 pairs PASS."**

### FINAL — O2 re-check + disclosure
Full `build_pv_var.m` regen against the final basis; `check_bk_var` (all 10) + `check_bk` (O2). Declare success ONLY when GATE A all 10 pairs PASS + reverting, monetary |yhat_au|<2%, AND GATE B (or documented REGIME-0 scope) holds. Write the disclosed-limitation note: cleared pairs; eps_q normalization; hysteresis/LR-money-neutrality loss (output-potential only, employment-trend preserved); commodity-channel weakening (`beta_s_tot` amputation magnitude); UIP rework touching the monetary channel; `rho_ynm=lambda_q` reuse = calibration-not-identification; monetary-multiplier shrinkage; any disclosed realized↔belief forcing mismatch.

---

## 4. Demand external-targets + the `ln_z` infra

The `ln_z`/`ln_z_nm` scaffold is **NOT in the tree** (all recons confirm; the CURE doc's "working-tree scaffold" is unrecoverable). Path-B builds it fresh, and its **correct path-B form is the exogenous-RW potential the gap reverts to** (Stage 2's `ln_QN_nm_exo`), not "an alternative ECM target" (which is Rank-5 INERT). The Stage-4 ECM re-points are a secondary cleanup. Per-component faithful targets (component-external-targets WS): business-inv → `ln_z_nm` (trend non-mining output, keeps `−sigma_nm·rKB_hat` user-cost wedge, `sigma_nm=0.545`); employment → **already loads `ln_QN_nm` (`:1748`); align to `ln_QN_nm_exo` is cosmetic (E4)**; consumption/housing → `ln_z_c` (an **honest empty proxy** — ECB-MC `DE_HH_OCOR` needs a wealth stock `DE_HH_TWR`, blocked on ABS 5232; faithful in form, calibrated in content, disclose); **government correctly gets NO target** (ECB-MC leaves it exogenous; `phi_g·yhat_au` becomes a bounded forcing for free once the gap is bounded). **Trade is the proof-of-concept** — exports already error-correct to trending `ln_wdr` and imports to `ln_d_iad_ne`, the live ECB-MC `O_*`/`*_T` device, demonstrating the PAC machinery admits external bounded targets without breaking BK.

---

## 5. Channel-2 commodity/FX

Open-loop w.r.t. demand → independent, banked FIRST (Stage 1). **Structurally decoupled from the accumulator — the demand cure does nothing here (critic, §11).** Two breaches, not one: eps_pcom (direct `−beta_s_tot·pcom_gap`, `:2381`, Stage 1a/1b) and eps_q_us (UIP/`pi_us_gap` leg, Stage 6). ECB-MC has no commodity accumulator and no `beta_s_tot` analog (commodity is an exogenous world price into deflators only; FX is exogenous/UIP AR(0.99)). The honest floor is that clearing the gate may require near-elimination of `beta_s_tot` (≈0.0027, 23×) — a real commodity-exporter feature loss requiring user ratification. The belief-filter generalization to demand/commodity is **REFUTED** (CURE Rank 3: throttling a damper raises the peak; there is no `lambda_g_belief` to build) — the structural external-target discipline is the correct and sufficient substitute.

---

## 6. Belief/expectation regen + monetary preservation

**Monetary is preserved by construction:** the rate reaches the accumulators only through the 5 `pv_*` objects, whose REGIME=0 literals bake the throttled `lambda_i_belief=0.1` (`:1027`, decoupled from live `lambda_i=0.9576` at `:1026`) — ~80× attenuation (`pv_i_uip` loads `b_i_gap(-1)` at +0.1024, `:2375`). The CORE rewrite touches the demand accumulator, not this on-ramp. **Guard:** after any regen, confirm the `pv_i_uip` `b_i_gap(-1)` loading stays within ±5% of +0.1024; if a regen drifts monetary out of band, REVERT it (validated monetary is a hard constraint). **Regen surface (graded, verifier+critic-corrected):** the realized-law rewrite mandates a **h_pac re-mint** (h_pac reads realized `yhat_nm(-1)` at `:1684/1729/1761/1767/1785`, Stage 5) AND — per the critic — a **likely `pv_*` drift** (NOT only "if Phi changes"): `rho_ynm=0.6959` matches the belief AR coefficient but NOT the belief's forcing (`−sigma_q·rate-gap + delta·yhat_us` vs the realized Divisia `yhat_dom(-1)`), so the realized↔belief laws diverge in forcing and the clean `pv_*` no-op is not guaranteed. **Budget for h_pac re-mint AND a `pv_*` re-mint; treat the no-op as the optimistic case, not the plan.** Monetary may *shrink* (some of −1.40%/−0.66% was free-accumulator over-amplification) — ECB-MC-faithful (bounded gaps) but disclose the headline change.

---

## 7. Downstream-consumer migration (ordered)

~30+ live readers of `yhat_au`/`yhat_nm` (the "~18" undercounts — component-external-targets/belief verifiers found ~30-49 raw reads). The symbol stays a gap; only its time-series properties change, so most are **form-invariant** and SS-invariant (all gaps=0 at SS, `:3037-3040`) → individually gate-able. **CRITICAL (core-passive-gdp verifier):** the *contemporaneous* `yhat_nm` readers enter `J0` and move in the **atomic Stage-3 commit**, NOT staged-later. Migrate the rest risk-ascending:
- **Batch 1 (inert/AR/report):** E-SAT aux (`:1703`, `pv_*_aux :2187-2202`), leverage (`:2353`), house-price (`alpha_ph_y=0`, `:2625`), fiscal `tau_G`/`b_G`/`b_H` (`:2663/2669/2672`), `wt_H_real_gap` (`:2752`). Gate A+B bit-identical.
- **Batch 2 (nominal + stabilizing-demand):** Taylor `i_gap` (`:1869`), govt `phi_g·yhat_au` (`:2573`), `iv_gap` (`:2605`), consumption `b3_c`+HtM (`:1700`), housing `b3_ih` (`:1733`). Expect demand rows to fall.
- **Batch 3 (the amplifier, LAST, alone):** business-inv `b3_ib=0.69` (`:3366`), employment `b5_n` (`:1788`), the h_pac realized-`yhat_nm(-1)` reads (`:1684/1729/1761/1767/1785`). Gate A+B+D; if it flips, keep on old gap (mixed wiring BK-consistent).
- **Batch 3-contemporaneous (MOVES IN STAGE 3, not later):** the contemporaneous `yhat_nm` readers that enter `J0` — `pac_pQ_nm` Phillips (`:1761`), `ib` (`:1782`), `n` (`:1788`), plus `yhat_au` (`:1823`). These are part of the atomic CORE commit.
- **Batch 4 (REGIME=1-only jumper reads):** `pv_yh :2259`, `pv_u_gap :2227`, `pv_i_uip :2377`, etc. The edim-flip locus → REGIME-0-scope fallback if it breaks.

---

## 8. eig-gating harness + per-step gates + scratch pre-tests + rollback + go/no-go

**Per-step gate recipe (run in order, every step):**
1. **GATE A — success bar (REGIME=0):** `setenv('NONMON','1'); check_bk_var` → `gate_ok` (`:91`: `back_ok && ss_ok && eig_ok && irf_ok && rev_ok && (~NONMON || nonmon_ok)`): backward (`:33`), `max|eig(T)|≤1+1e-6` (`:88`), `max|SS|<1e-8`, monetary SANE (`irf_ok`: |yhat_au|<2.0, |s_gap|<5.0, `:89`), all 10 pairs in band (yhat_au<2.0, **s_gap<6.0** via `sgap_band` `:62`) + reverting (`rev_ok` `:90`). **Run `ss_ok` FIRST — any SS drift = STOP, trace to the trend term, do NOT patch the SS pins `:3037`/`:3038` (two distinct pins, E1).**
2. **GATE B — edim canary (REGIME=1 O2):** `check_bk` → `n_exp==nfwd` (`:53`, general — catches any flip). **The O2 default is 2 jumpers** (`pv_yh`, `pv_u_gap`; `:21` demotes iuip/i/rlh via `-DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0`), `max|eig|≤1.0526`; full-MCE is 5 jumpers at 1.08708. Run whenever a step touches `yhat_nm`'s LoM, potential, jumpers, or the belief companion; ALWAYS at the end.
3. **GATE C — root localizer (on eig failure):** `diag_eig_mode` — validate on last-passing model FIRST, then read the new mode's top equation. **Also check `rcond(J0)`** — a singular `J0` shows as a failed solve/NaN, not eig>1, and GATE C cannot eigendecompose a singular `J0`.
4. **GATE D — resonance attribution (after any cure step):** `diag_resonance2` — slow [0.90,1.0) band share must COLLAPSE. Validate it reproduces known modes first. Peak-fell-but-band-didn't = REVERT.

**Scratch pre-tests (in `scratch_bk_test/`, before any model edit):** (1) Jacobian-edge probe on the integral edge AND the `b3_ib` edge (`:3366`); (2) eps_q Q1-artifact confirmation; (3) `rcond(J0)` + `rho_ynm` sweep for Stage 3; (4) the two Stage −1 greps (done).

**Rollback triggers:** GATE A `ss_ok` fail (SS drift) → STOP, trace to trend (do NOT patch `:3037`/`:3038`); GATE B `n_exp≠nfwd` → REGIME-0-scope; GATE C new mode on a `pv_*` → belief regen; GATE C new mode on an accumulator / singular `J0` → revert the structural form; GATE D band-share didn't fall → symptom, revert; monetary `pv_i_uip` loading drift >±5% → revert the regen; Stage-3 BK-green but IRF worse than the partial → fall to Fallback 2.5 (NOT Fallback 4, which is incoherent with the rewrite, E2).

**Go/no-go points:** Stage 3 GATE A∧B (the demand-side binary); **Stage 1/6 `beta_s_tot` near-elimination + UIP rework = the s_gap binary and the ACTUAL gate on "all 10 pairs" (§11)**; Stage 3 hysteresis (user ratification); Stage 5 O2-flip (REGIME-0-scope vs disclosed mismatch).

---

## 9. Dependency-ordered task checklist

1. **[S−1]** Branch; isolate WIP; confirm `var_model` companion + `ln_q_nm_real` reader surface. **[done — verified live]**
2. **[S0]** Regen HEAD baseline; eps_q normalization decision (user). *(deps: 1)*
3. **[S1a]** `beta_s_tot`→0.020 (`:1142`); GATE A/B/D. *(deps: 2)*
4. **[S1b]** EWMA `pcom_gap` (`:1958`) + belief regen (atomic); GATE A/B/D. *(deps: 3; optional)*
5. **[S2]** `ln_QN_nm_exo` inert scaffold via cloned hysteresis-free `dln_n_star_bar_exo` (NOT in-place `:2238` — preserves employment trend, E3); GATE A/B bit-identical. *(deps: 2)*
6. **[S3]** ★ ATOMIC CORE (rewrite `:1855-1856` deleting `lambda_qn`, revert to `ln_QN_nm_exo`, `rho_ynm=lambda_q`, + the contemporaneous J0 readers `:1761/1782/1788/1823`); scratch pre-tests → GATE B→C→A→D; user-ratify hysteresis. *(deps: 4 or 3, 5)*
7. **[S4]** ECM re-points (`ib_hat :1723`, `c_hat :1706`, `ih_hat :1736`; **DROP phantom `n_hat` re-point**, E4) + `b3_ib :3366`/`iv_gap :2605` loop audit, batched; GATE A/B per batch. *(deps: 6)*
8. **[S5]** h_pac re-mint (mandatory, `:1684/1729/1761/1767/1785`) + **budgeted `pv_*` re-mint (likely, not optional)**; dual gate. *(deps: 6, 4)*
9. **[S6]** UIP/NFA rework (`pv_i_uip :2375`, `alpha_s :1133`) IF eps_q_us/eps_pcom s_gap won't clear — touches a live monetary channel. *(deps: 3)*
10. **[FINAL]** O2 re-check; disclosure note. *(deps: 6-9)*

---

## 10. Risk register

| # | Risk | Stage | Likelihood | Mitigation / fallback |
|---|---|---|---|---|
| R1 | Stage-3 O2 edim flip (2→≠2) | S3 | HIGH | REGIME-0-scope `@#if`; production is REGIME=0 → demand cure still ships |
| R2 | Singular/ill-conditioned `J0` from contemporaneous loop | S3 | MED (mitigated) | lagged forcing + no-lag reporting identity; `rcond(J0)` pre-check |
| R3 | SS drift breaks `ss_ok` (trend double-count) | S3 | LOW (corrected) | drop trend subtraction; `ss_ok` first; do NOT patch `:3037`/`:3038` (two distinct pins, E1) |
| R4 | eps_q Q1 unkillable (direct `+eps_q` `:1855`) | S0/S3 | HIGH | harness decision; disclose as structural exception |
| **R5** | **s_gap pairs need near-zero `beta_s_tot` (23×) — feature amputation** | **S1/S6** | **HIGH** | **USER value-judgment; THE ACTUAL BINARY (§11), not Stage-3 BK** |
| R6 | eps_q_us s_gap breach (UIP, not commodity) | S1/S6 | MED→HIGH | Stage 6 (touches live monetary channel); not addressed by demand cure |
| R7 | h_pac stale after forcing change | S5 | HIGH | mandatory re-mint (BK-safe in REGIME=0) |
| **R7b** | **`pv_*` drift (realized↔belief forcing divergence)** | **S5** | **MED-HIGH** | **budget a `pv_*` re-mint; no-op is optimistic, not the plan (critic)** |
| R8 | Monetary multiplier shrinks | S3+ | MED | disclose; ECB-MC-faithful; ±5% pv_i_uip guard |
| R9 | `b3_ib`/`iv_gap` residual within-period amplifier survives | S4 | MED | reduce/lag `b3_ib :3366`; audit `iv_gap :2605` |
| R10 | Hysteresis feature loss (LR money non-neutrality, output potential) | S3 | CERTAIN | user ratification; ECB-MC has none → more faithful; employment trend preserved by clone |
| **R11** | **In-place `:2238` edit damages employment trend (`ln_N_star :2091`, `dln_n_star :2234`)** | **S2** | **CERTAIN if done in place** | **CLONE `dln_n_star_bar_exo`; never edit `:2238` in place (E3)** |
| **R12** | **Fallback 4 (`lambda_qn` raise) applied to rewritten eq = incoherent** | **S3 fallback** | n/a | **`lambda_qn` deleted by rewrite; Fallback 4 scoped to non-rewrite branch only (E2)** |
| R13 | `rho_ynm=lambda_q` reuse = calibration dressed as identification | S3 | CERTAIN | disclose as calibration, not data-identification (critic) |

---

## 11. HONEST verdict — is path-B likely to clear the gate?

**The biggest failure risk is NOT Stage-3 BK — it is the s_gap value-judgment. (Re-weighted per the critic.)** The plan's earlier framing over-weighted the Stage-3 Blanchard-Kahn hazard. The decisive reframing is verified live: production is REGIME=0, purely backward (`check_bk_var.m:33`), no BK count; the belief companion is a plain `var_model` (`aux_consumption.mod:99`); `ln_q_nm_real` has no dangling readers (`{137,1855,1856,3037}`); and the rewrite removes a unit root and inserts AR(0.6959) — eig moves *inward*, singular-`J0` is mitigated by lagged forcing + a no-lag reporting identity. **So REGIME=0 will most likely PASS BK on the Channel-1 demand pairs.** The two fatal Stage-3 bugs the verifiers caught (trend double-count → SS drift; contemporaneous loop → singular `J0`) are both fixed in the shipped CORE equation.

**Where "all 10 pairs PASS" actually dies:** verified live, `s_gap` (`:2381`) is driven by `pv_i_uip`, `(pi_au_gap−pi_us_gap)`, and `−beta_s_tot·pcom_gap` — **none of which touch `yhat_nm` or the demand accumulator.** Therefore the **entire atomic CORE (Stages 2–5) does NOTHING for the two s_gap breaches (eps_pcom, eps_q_us).** Even a fully-successful Stage 3 leaves **2 of 10 pairs failing**, and clearing them requires:
1. **near-elimination of a real commodity-exporter channel** (`beta_s_tot` ≈0.0027, a 23× cut), AND
2. **a UIP rework (Stage 6) that touches a LIVE MONETARY channel** for eps_q_us.

**So the binary is a USER VALUE-JUDGMENT, not a technical BK question:** the demand-side cure is feasible and mechanically clean; "all 10 pairs PASS" is gated on whether the model author will **ratify amputating the commodity→AUD channel of a commodity exporter** (and reworking the FX/UIP channel that carries part of the monetary transmission). If the user **refuses** that amputation — a defensible economic position — then the outcome is the **disclosed partial**: the demand pairs cleared (a genuine, clean, ECB-MC-faithful win), the s_gap pairs disclosed as a commodity-feature limitation. That is exactly the standing `BELIEF_REGEN` verdict, but reached **empirically and gated, never by assertion**.

**Three additional places path-B is partial-only:**
1. **The O2 hybrid (REGIME=1) likely breaks** the edim count — removing the I(1) accumulator unbalances the MCE-jumper saddle, exactly as `BELIEF_REGEN` documents. **Acceptable and expected:** the cure ships REGIME-0-only (production is the VAR), O2 stays a disclosed diagnostic. This is the realistic *success*, not a failure.
2. **eps_q's Q1 +41% may survive everything** — the direct `+eps_q` impact term (verified `:1855`), structurally present in any demand state, persists through the level→gap conversion into the shipped CORE. If the user insists on the raw 1pp impulse without the Q2+-path harness decision, this single pair may keep the AND-gate at FAIL for non-resonance reasons even with the resonance fully cured.
3. **`rho_ynm=lambda_q` is calibration, not identification** — `lambda_q` is the belief's own persistence, not the realized non-mining gap's; reusing it makes realized≡belief by construction. The cure is honest only if disclosed as such.

**The terminal fallback if Stage 3 breaks even REGIME=0** (eig>1 or singular `J0` the lagged form doesn't cure): **Fallback 2.5** (I(1) accumulator + explicit EC-to-exo-potential drain `−kappa_exo·yhat_nm(-1)`, BK-trivial) → if still failing, the disclosed partial (Stage 1 `beta_s_tot` cut + **`lambda_qn` drain — coherent ONLY here because Fallback 2.5 retains the accumulator and its `lambda_qn` term, E2**) — materially reduces eps_g/eps_wdr/eps_pcom toward band WITHOUT claiming all 10 pairs, and the standing verdict (genuine-dl needs a deeper rebuild replacing the all-I(1) companion, not just the accumulator) stands, framed as the paper's §7.5 candid limitation. The plan reaches this verdict **empirically and gated, never by assertion.**

**Effort per stage:** S−1/S0 trivial (greps + 1 harness decision); S1 small (1 coefficient; 1b adds a regen) **but carries the real binary**; S2 small (one inert clone — cloned `dln_n_star_bar_exo`, NOT in-place `:2238`); **S3 is the bulk** (4 atomic edits deleting `lambda_qn` + 4 contemporaneous J0 readers + the full gate battery + `rho_ynm` sweep — the BK showstopper, but likely PASS); S4 moderate (batched re-points, phantom `n_hat` dropped + loop audit); S5 moderate (296-coefficient h_pac re-mint + likely `pv_*` re-mint + dual gate); S6 contingent moderate (live monetary channel).

**Key files (absolute, all locators re-verified live at `fbb6ed7`):** `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod` (CORE :1855-1856, hysteresis source `dln_n_star_bar` :2238 scaled by (1−alpha_nm)=0.65 at :2006 into ln_QN_nm :2030, collateral employment-trend consumers `dln_n_star` :2234 + `ln_N_star` :2091, yhat_au :1823, yhat_dom :2584, b3_ib live-assignment :3366 [dead :865/:3156], iv_gap :2605, ECM targets c_hat :1706/ib_hat :1723/ih_hat :1736/n_hat-already-potential :1748, h_pac realized-yhat_nm(-1) reads :1684/1729/1761/1767/1785 [coef h_pac_ih_var_yhat_nm_lag_1=0.1096365 at :908], s_gap :2381, pcom_gap :1958, beta_s_tot :1142, alpha_s :1133, lambda_q=0.6959 :1023, lambda_qn=0.10 :1025, lambda_i=0.9576 :1026, lambda_i_belief=0.1 :1027, lambda_hyst :1414, alpha_nm=0.35 :1312, belief b_yhat_nm :1638, pv_i_uip :2375, SS pins ln_q_nm_real=0 :3037 + yhat_nm=0 :3038 [distinct]); `/Users/davidstephan/Documents/AUSPAC/dynare/check_bk_var.m` (backward :33, sgap_band=6 :62, impulse R(:,jk)*tgt :69, eig_ok :88, irf_ok :89, rev_ok :90, gate_ok :91); `/Users/davidstephan/Documents/AUSPAC/dynare/check_bk.m` (O2 default 2-jumper flags :21, n_exp==nfwd :53); `/Users/davidstephan/Documents/AUSPAC/dynare/diag_eig_mode.m`, `/Users/davidstephan/Documents/AUSPAC/dynare/diag_resonance2.m`; `/Users/davidstephan/Documents/AUSPAC/dynare/aux/build_pv_var.m` (max|eig(Phi)| pre-gate :21), `/Users/davidstephan/Documents/AUSPAC/dynare/aux/aux_consumption.mod` (var_model :99); `/Users/davidstephan/Documents/AUSPAC/.scratch_refs/ecb_mc_equations.txt` (Divisia :86-95, gap :103, exo potential :680-690, UIP :611-613, commodity world price :854-855); `/Users/davidstephan/Documents/AUSPAC/CURE_NONMONETARY_INVESTIGATION_2026-06-08.md`, `/Users/davidstephan/Documents/AUSPAC/BELIEF_REGEN_FINDINGS_2026-06-07.md`.
