<!-- Generated 2026-06-08 by an ultracode workflow (wf_5acc08eb-d69, 20 agents): 4 diagnoses
     (Schur modal analysis, taming-asymmetry, feedback-loop map, ECB-MC demand-code) + 6 cure
     candidates each adversarially verified; several TESTED LIVE on the toolchain. Corrects the
     stale 'b3_ib inert' claim (b3_ib=0.69 live override) and rho_pcomgap (0.60 live, not 0.92). -->

# Curing the AUSPAC non-monetary resonance (ECB-MC-grounded)

Lead-investigator synthesis of four independent diagnoses and six tested/refuted cure candidates. Every load-bearing fact below was re-verified against the live working-tree `dynare/au_pac.mod` (HEAD `7070735`, uncommitted `ln_z` external-target scaffold present). Line numbers are LIVE (the brief's and the diagnoses' citations are stale by ~7-9 lines; I give the live ones and flag the drift). The clean baseline gate was regenerated on the actual working-tree model and is reported in §1.

---

## 1. Bottom line + why only monetary stays sane

**Bottom line.** The non-monetary blow-up is a single shared structural defect — a *free near-unit-root demand accumulator* (`ln_q_nm_real`, `au_pac.mod:1859`) integrating persistent shock forcing — plus a *second, structurally separate* near-unit-root accumulator on the commodity/FX side (`pcom_gap`→`s_gap`, `:1962`/`:2390`). All shocks share one linear `T = -(J0\Jm1)` (REGIME=0 backward), so the asymmetry is NOT in `T,R`. Monetary is sane for one reason and one reason only: **excitation throttling at the belief stage** (`lambda_i_belief=0.1`, `:1029`, decoupled from the live Taylor `lambda_i=0.9576`, `:1028`). Monetary reaches the accumulator ONLY through five tamed `pv_*` present-value objects whose VAR-branch literals bake the 0.1 belief persistence; demand and commodity shocks reach the accumulators directly, with no analogous interception.

**The decisive, rigorous answer ("modal/excitation + taming finding").** Three converging proofs:

1. **Shared resonant subspace, asymmetric excitation (Diagnosis 0, Schur attribution, `dynare/diag_resonance2.m`, reconstruction error 1e-13).** The same slow stationary mode-band governs the peak of *every* shock — the resonant share of each peak is 70-100% across all shocks. yhat_au peaks load slow stable Schur modes at |μ|≈0.90-0.99; s_gap peaks load a faster cluster at |μ|≈0.77-0.89 (one mode is exactly `rho_s=0.775`). The differentiator is the **energy each shock's impulse injects into the resonant persistence bands**: the 100bp monetary impulse injects 0.32 into the [0.70,0.90) gap-resonance bands versus eps_g's 1.81 (5.7×) and eps_pcom's 23.5 (73×). Monetary is small AND lands mostly in the fast [0,0.70) band that does not ring.

2. **The taming is what holds monetary's energy out of the resonant bands (`PHASE0_FALSIFICATION_RESULTS.md`).** Un-tamed/un-insulated monetary gives yhat_au **−12.31%** — i.e. monetary blows up *identically* to the others when the belief throttle is removed. Amputating the `i_gap`/`pi_au_gap` loadings in all five `pv_*` collapses it to −1.25%. So "monetary works" is not a structural property of the monetary shock; it is the deliberate ~80× attenuation of monetary's on-ramp.

3. **Live clean baseline (regenerated this session on the working-tree model, `dynare/check_bk_var_report.txt`):**
   - monetary eps_i: yhat_au **−0.6590%@Q8**, s_gap −0.3856%@Q2 — PASS (SANE band |yhat_au|<2%, |s_gap|<5%).
   - eps_g → yhat_au **+30.690%@Q8**; eps_q → yhat_au **+41.327%@Q1**; eps_pcom → s_gap **−136.764%@Q4**; eps_q_us → s_gap −9.298%@Q7; eps_wdr → yhat_au +5.050%@Q5.
   - Gate: backward=1, max|eig(T)|=1.0, ss=0, monetary irf PASS, **nonmon FAIL**.

(Note: the report file on disk had been overwritten by a verifier's Edit-1 test — eps_g +37.865%, monetary −0.8433%; I regenerated the clean baseline above. The earlier "−0.68%/−1.40%" figures cited across diagnoses are different scalings/builds — the live gate uses 25bp-scaled eps_i; compare any cure to the −0.6590% baseline at the SAME scaling.)

**One-sentence answer.** Only monetary stays sane because it is the only driver routed through a belief/PV interception layer that was deliberately throttled to `lambda_i_belief=0.1`; the identical resonant accumulator detonates for every shock — including monetary — whose energy reaches it un-throttled.

---

## 2. The resonance mechanism (the resonant mode + the feedback loop, with coefficients)

There are **two structurally distinct resonant chains**, not one. Both are free near-unit-root accumulators with no external bound — exactly the object ECB-MC never permits.

### Channel 1 — the demand accumulator (drives the yhat_au band: eps_g, eps_q, eps_wdr)

The free integrator (`au_pac.mod:1859`):
```
ln_q_nm_real = ln_q_nm_real(-1) + yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q - lambda_qn*yhat_nm(-1);   [:1859]
yhat_nm      = ln_q_nm_real - ln_QN_nm;                                                               [:1860]
yhat_au      = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + ...   (w_qn_nm=0.6043, :1273)                       [:1827]
yhat_dom     = w_c*(dln_c-g_c) + w_ib*(dln_ib-g_ib) + w_ih*(dln_ih-g_ih) + w_g*(dln_g-g_g)
               + w_x*(dln_x-g_x) - w_m*(dln_m-g_m) + (iv_gap-iv_gap(-1));                             [:2593]
```
`ln_q_nm_real` accumulates `yhat_dom` with **retention 1−lambda_qn = 0.90** (lambda_qn=0.10, `:1027`; half-life ~6.6q). The peak is the *area under the slowly-draining hump* of a persistent inflow — a **temporal integral, not a same-period algebraic loop** (verified: zeroing the single edge `J0[yhat_nm←yhat_dom]` drives eps_g to +0.00%; cutting yhat_dom→yhat_nm leaves eps_q at +43% because eps_q enters the accumulator *directly* via `+eps_q` at `:1859`).

**The within-period demand self-feedback** (the loop the early cures targeted) is small AND **negative**:
- consumption (`:1704`): `+yhat_au*b3_c + b_HtM*(wt_H_real_gap − yhat_au)` → net `(b3_c − b_HtM) = 0.0265 − 0.32 = −0.2935` (live: b3_c=0.0265 at `:3162`; b_HtM=0.32 at `:3346`).
- housing (`:1737`): `+yhat_au*b3_ih`, b3_ih=−0.0723 (`:3172`).
- government (`:2582`): `+phi_g*yhat_au`, phi_g=−0.10 (`:1258`) — countercyclical (stabilizing).

Net contemporaneous loop gain `= w_qn_nm·[w_c·(b3_c−b_HtM) + w_ih·b3_ih + w_g·phi_g] = 0.6043·[0.55·(−0.2935) + 0.06·(−0.0723) + 0.24·(−0.10)] ≈ −0.115`. **This is negative (a within-period damper), consistent with max|eig(T)|=1.0 (no static singularity).** It is NOT the amplifier.

**The actual amplifier is the positive loop through the level diffs:** `yhat_nm → ln_ib_level_nm → ln_ib_level → dln_ib → yhat_dom → ln_q_nm_real → yhat_nm`. Live (`:1786`):
```
diff(ln_ib_level_nm) = b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1)) + ... + yhat_nm*b3_ib + eps_ib_nm;   [:1786]
ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_level;                                        [:1715]
dln_ib = (ln_ib_level - ln_ib_level(-1)) + g_y;                                                     [:1937]
```
with **b3_ib = 0.69** (live override at `:3377`, overriding 0.3120 at `:3167`). This is the single largest positive gap→flow coefficient. **CORRECTION to the brief and to project memory:** the brief states "b3_ib/b3_ih are INERT clones (zeroing both = byte-identical IRF)." This is **STALE/FALSE for the current build.** `ln_ib_level_nm` is wired into the aggregate `ln_ib_level` (`:1715`) via the P3.6/audit-#5 re-wiring; b3_ib=0.69 is live in the Channel-1 loop. The byte-identical result reflects a prior architecture. (Lesser positive: b3_c=0.0265 on dln_c; iv_gap accelerator `iv_gap = rho_iv*iv_gap(-1) + psi_iv*yhat_au(-1)` at `:2614`, rho_iv=0.3278, psi_iv=0.0228 — its `:2607` "report-only" comment is STALE; it is live in yhat_dom via `(iv_gap−iv_gap(-1))`.)

### Channel 2 — the commodity/FX accumulator (drives the s_gap band: eps_pcom, eps_q_us)

This is **open-loop** with respect to the demand block (`s_gap` loads no yhat_au or demand target). Three stacked near-unit roots:
```
pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom;   (rho_pcomgap=0.60, :1284 — NOT 0.92)              [:1962]
s_gap    = rho_s*s_gap(-1) - alpha_s*pv_i_uip + alpha_s*(pi_au_gap-pi_us_gap)
           - beta_s_tot*pcom_gap + eps_s;   (rho_s=0.775 :1134, beta_s_tot=0.0624 :1144)            [:2390]
```
**CORRECTION:** the brief and diagnoses variously cite `rho_pcomgap=0.92`; the LIVE value is **0.60** (`:1284`). The −137% s_gap is dominated by the **direct `−beta_s_tot*pcom_gap` structural term**: a verifier's isolation test (zeroing `beta_s_tot`) collapsed eps_pcom→s_gap from −136.764% to **+12.158%** — i.e. **~91% of the s_gap blow-up is the direct `beta_s_tot·pcom_gap` gain**, NOT a demand-integrator amplification. The closed-form `pcom_gap→s_gap` chain (no demand block) peaks at −139.5%, matching the live −136.76%. **This refutes the "−1.40% structural / 98× demand amplifier" story in the commodity-channel cure** — that "−1.40%" was a misread of the calibration-target comment at `:1136`, not the model's response. Channel 2 is its own accumulator; `ln_q_nm_real` does not enter `s_gap`.

**Gap-resonance variable map (Diagnosis 0):** top loadings in |μ|∈[0.70,0.90) are DSR_gap, pi_au_trim, MAPU_hat, ln_ib_m_level, b_yhat_nm (belief state), dln_ph, m_e_gap, dln_g/dln_G_rep, p_M_e_level — the demand/credit accumulators plus the energy-import price.

---

## 3. Why monetary is the exception (selective taming; un-tamed monetary blows up too)

Monetary couples to BOTH accumulators only through the belief/PV layer, throttled at every entry:

- **The five `pv_*` objects** (consumption `pv_r_lh_gap`→`:1704`; permanent income `pv_yh`; long rate `pv_i`→`wacc`; FX `pv_i_uip`→`s_gap` `:2390`; wage `pv_u_gap`) load on the **belief companion states `b_*`**, NOT the live accumulating gaps. The belief rate row `b_i_gap` uses `lambda_i_belief=0.1` (`:1029`), decoupled from live `lambda_i=0.9576` (`:1028`).
- **The geometric PV gain is the throttle:** with the live rate the UIP loading is `1/(1−beta_uip·0.9576)≈8.4`; at the belief 0.1 it collapses to `1/(1−beta_uip·0.1)≈1.10`. The committed `pv_i_uip` loading on `b_i_gap(-1)` is +0.1024 — the un-tamed ~8.0 gain cut ~80×.
- **Channel 2 is inert under monetary by construction:** under eps_i, `dln_pcom≈0`, so `pcom_gap` and the whole s_gap chain are inert (the model's own comment at `:2420`). Monetary's s_gap response runs only through the tamed `pv_i_uip` and `(pi_au_gap−pi_us_gap)`.

**Un-tamed monetary blows up identically:** `PHASE0_FALSIFICATION_RESULTS.md` — un-insulated baseline eps_i → yhat_au −12.31%, s_gap −95.0%. This is the monetary counterpart of the +30.7%/−136.8% non-monetary blow-ups. The asymmetry is **the selective taming acting on a structural difference in coupling**: monetary is the only driver with a belief/PV interception stage; govt enters `yhat_dom` raw via `dln_g` (AR rho_g=0.85, w_g=0.24), commodity enters its own raw accumulator. There is no `lambda_g_belief` or `lambda_pcom_belief` to throttle them, because those shocks have no belief stage.

---

## 4. How ECB-MC avoids it (the demand/output-gap structural contrast)

ECB-MC (`.scratch_refs/ecb_mc_equations.txt`, App E DE block) has **zero free demand accumulator and zero gap→potential→target loop**:

- **Real GDP is a passive Divisia growth identity** (`:86-95`): `diff(log(DE_YER)) = Σ share_i·diff(log component_i)`. GDP is a leaf, feeds nothing back — it cannot resonate. Each demand component (`DE_HH_COR`, `DE_BU_ITR`, `DE_HH_IHR`, trade) is an independent PAC error-correcting to its OWN external target.
- **The output gap is realized − EXOGENOUS-RW potential, target FIXED AT ZERO** (`:103`, potential `DE_T_YER` at `:680-690`): potential is a production function of TFP/WAP/trend-LFP/trend-NAIRU, all exogenous random walks. **Potential does NOT respond to the gap — no hysteresis term.** The gap mean-reverts to a trend the demand side cannot shift.
- **Government is EXOGENOUS** (`:981/:984`): a fiscal shock is a one-line bump into the Divisia sum at a fixed share — no `phi_g·gap` accelerator, no gap-driven AR.
- **Demand PACs error-correct to bounded external targets** (consumption to wealth/permanent-income `DE_HH_OCOR` at `:232-241`; business inv to trend-GDP×trend-ratio RW targets at `:59-69`); the growth-neutrality correction loads the trending `_T` target only at LAG, never the contemporaneous gap. NFA cumulates a STATIONARY trade balance (`:607-609`). Unit roots are quarantined in external `z*=z*(-1)+η` targets the endogenous gap cannot move; FX is exogenous / UIP AR(0.99).

The contrast is exact: AUSPAC integrates the aggregate demand FLOW into a level (`ln_q_nm_real`) that then DEFINES the gap that drives the components and (via hysteresis `:2247`) the potential the targets chase; ECB-MC keeps every component independently error-correcting to an external trend, so GDP is a passive sum and the gap is BIBO-bounded by construction.

---

## 5. Ranked cure candidates

Bands: NONMON gate (`dynare/check_bk_var.m:62`) requires |yhat_au|<2%, |s_gap|<6% for all 5 non-monetary shocks AND each gap-target reverts to <10%×peak by Q400 (`nonmon_ok` is an AND over all 10 shock×target pairs, `:78` — so ANY single breach fails the gate). Monetary must hold the SANE band (|yhat_au|<2%, |s_gap|<5%, `:89`). Gate command (all candidates):
```
NONMON=1 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "setenv('NONMON','1'); check_bk_var"
```
Re-run `dynare/diag_resonance2.m` after each to confirm the targeted modal band fell.

### RANK 1 — RECOMMEND: tame the Channel-1 accumulator INTAKE selectively (the missing `lambda_*_belief` analog) [UNTESTED]
**Mechanism.** All four diagnoses + every verifier converge: the dominant amplifier is the `ln_q_nm_real` temporal integral (`:1859`), whose only same-period intake edge is `yhat_dom→yhat_nm` (cutting it zeros eps_g). The monetary-faithful cure is to throttle the demand intake the way the rate was throttled — make `yhat_nm` a bounded stationary AR on the *deviation* of `yhat_dom` rather than a free integral, OR insert a belief-smoothed intake. Concretely, the gap-target-at-zero rewrite (ECB-MC `:103`):
- **Edit (`au_pac.mod:1859-1860`):** replace the free level law with a stationary gap:
  `yhat_nm = (1-lambda_qn)*yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q) - (dln_y_star_nm - g_y);` and `ln_q_nm_real = ln_QN_nm + yhat_nm;` (level becomes report-only).
**Predicted effect.** This removes the unit root in `ln_q_nm_real`; the gap becomes AR(0.90) on a bounded forcing. eps_g and eps_q (the resonant share) should fall sharply — predicted single-digit, plausibly toward band; eps_q's ~30% direct-impact share survives the level→gap conversion (it still enters the forcing at `+eps_q`), so eps_q may remain the stubborn one. Channel 2 (s_gap) UNTOUCHED — needs Rank 2. **Monetary:** the PV machinery feeds this gap state; predict a moderate change (the throttled monetary intake is small, so likely stays in band, but MUST be re-confirmed). **BK: RISKY.** `BELIEF_REGEN_FINDINGS_2026-06-07.md` documents that removing this exact accumulator has flipped edim 5→7 (the trending-dl companion needs all-I(1) states). **Gate + `dynare/diag_eig_mode.m`** for the edim flip BEFORE trusting any IRF; revert if n_exp≠5. **Fallback if BK breaks:** keep the I(1) level but raise `lambda_qn` (0.10→0.15-0.20) — NOW that this is the targeted lever (not racing the supply loop). **Recommend** because it is the only candidate that attacks the proven dominant amplifier; defer the level→gap form to a branch with the eig-mode gate, try the lambda_qn bump first as the BK-safe probe.

### RANK 2 — RECOMMEND (commodity, mandatory for any gate pass): cut `beta_s_tot` directly [PARTIALLY TESTED]
**Mechanism.** ~91% of the −137% s_gap is the direct `−beta_s_tot·pcom_gap` term (`:2390`), verified by isolation. `beta_s_tot` is the actual lever, not the persistences.
- **Edit (`au_pac.mod:1144`):** `beta_s_tot = 0.0624` → `~0.020` (and if needed lower further; the structural sweep shows clearing <6% at baseline rho_s needs `beta_s_tot≈0.0027`, a 23× cut — i.e. near-elimination of the commodity→AUD channel).
**Predicted effect.** Linear in beta_s_tot on the −137%; the residual ~+12% feedback (into pv_i_uip/yhat_au) caps how low it goes. Likely brings eps_pcom→s_gap into the −40% range at 0.020, NOT under 6% alone. eps_q_us→s_gap similarly. **Monetary: bit-identical** (verified — beta_s_tot=0 left monetary at −0.6826%; commodity chain inert under eps_i). **BK: trivially safe** (lowers a stable forcing coefficient; max|eig|=1.0 verified). **Cost:** weakens the genuine commodity→AUD-appreciation channel (an industry-split tuned feature) — disclose as calibration, user-ratify. **Belief-regen note:** changing the s_gap basis does NOT require regen (beta_s_tot is a coefficient, not a basis); but if you instead change `pcom_gap`'s law of motion (Rank 4), the `b_q_m_gap` companion and `pv_i_uip` literal need regen. **Recommend** as the mandatory Channel-2 companion — no demand-side cure clears the gate without addressing s_gap, since `nonmon_ok` ANDs all pairs.

### RANK 3 — CONDITIONAL (combine with Rank 1): generalize-taming via belief state `b_yhat_nm` [TESTED — counterproductive on yhat_au; do NOT ship alone]
**Mechanism (sound in principle).** Substitute the tamed belief output state `b_yhat_nm` for the live `yhat_au` in the three demand-feedback terms — the literal generalization of the monetary belief-filter to the demand block. **Edits:** `:1704` (b3_c term + b_HtM arg), `:1737` (b3_ih), `:2582` (phi_g) → `b_yhat_nm`, behind a `yhat_belief` alias guarded for REGIME=1 compile safety.
**Tested result (verifier, live):** eps_g +31.91% → **+33.09%** (WORSE), eps_q +41.33% → **+44.50%** (WORSE), monetary −0.683 → −0.712. **Refuted** because the terms being substituted are a NEGATIVE within-period damper (§2); lagging/belief-routing a damper delays stabilization and raises the peak. **BK: safe** (substitutes a contemporaneous live term for a stable AR state). **Verdict: do NOT ship.** The mechanism story (that these accelerators are the amplifier) is sign-inverted. Listed because it cleanly falsifies the "contemporaneous loop is the resonance" hypothesis and confirms the amplifier is the accumulator (Rank 1).

### RANK 4 — DEFER (commodity persistence): bound `pcom_gap` / cut `rho_pcomgap`, `rho_s` [TESTED — weak]
**Mechanism.** De-stack the commodity accumulators. **Edits:** `:1962` EWMA-normalize `pcom_gap = rho_pcomgap*pcom_gap(-1) + (1-rho_pcomgap)*dln_pcom`; `:1284` rho_pcomgap 0.60→0.30/0.20; `:1134` rho_s 0.775→0.60.
**Tested result (verifier, live):** rho_s 0.775→0.60 alone moved eps_pcom→s_gap −136.76% → **−106.89%** (only −22%). rho_pcomgap sweep 0.60→0.40→0.20 → −136.8/−102.6/−80.1 (decoupled from eps_g/eps_q/monetary — clean attribution, BK-neutral, monetary-neutral). The EWMA edit triggers a **belief-regen debt** (`b_q_m_gap` `psi_qm·dln_pcom(-1)` and the frozen `pv_i_uip` literal were built against the free-accumulator basis) and halves the q_m_gap/mining-inv commodity responses as an undisclosed side effect. **Verdict: defer** — persistence is a far weaker lever than beta_s_tot (Rank 2); rho_s is AU-OLS (identification-protected). Use only as a top-up on Rank 2 if needed, and pay the regen debt for the EWMA form.

### RANK 5 — REJECT: external-target-demand (`ln_z` re-point of ECM targets) [TESTED LIVE — inert; ALREADY in the working tree]
**Mechanism (proposed).** Re-point the demand ECM targets from gap-driven potential (`ln_QN`/`ln_QN_nm`) to external RW targets `ln_z`/`ln_z_nm` (ECB-MC `z*=z*(-1)+η`). **Edits:** `c_hat` `:1710`, `ih_hat` `:1740` → `ln_z(-1)`; `ib_hat` `:1727`, `n_hat` `:1752` → `ln_z_nm(-1)`; add RW states `:2039/:2041`.
**Tested result — DECISIVE:** this cure is **already applied in the working tree** (I confirmed `:1710/:1727/:1740/:1752` load `ln_z`/`ln_z_nm`, and `:2039/:2041` define the RW states). The live gate STILL shows eps_g +30.690%, eps_q +41.327%. **The cure is inert — the model blows up with it fully applied.** Jacobian-edge probe: `Jm1[ib_hat←ln_QN_nm(-1)]=0` etc. — the ECM-target→potential loop carries zero gain because the targets no longer load potential, yet the blow-up survives unchanged. **This proves the gap→potential→target loop is NOT the amplifier** (the amplifier is the direct `yhat_dom` integral, Rank 1). **BK: safe** (adds decoupled unit-root RW states, re-points EC targets between I(1) states — no explosive root; verified). **Verdict: REJECT as a cure** (it is harmless but does nothing); the `ln_z` scaffold can stay (it is the right ECB-MC infrastructure) but is not load-bearing. Belief self-consistency drifts (frozen h vs re-pointed target) — gate-irrelevant, follow-up debt.

### RANK 6 — REJECT: ecbmc-output-gap (delete the `(yhat_au−yhat_au(-1))` hysteresis term) [TESTED LIVE — makes it WORSE]
**Mechanism (proposed).** Cut Leg-2 hysteresis re-injection at `dln_n_star_bar` (`:2247`) so potential is exogenous-trend (ECB-MC potential has no gap loading). **Edit:** drop `(yhat_au − yhat_au(-1))` at `:2247`.
**Tested result (verifier, live):** eps_g +30.69% → **+37.87%** (WORSE), eps_q +41.33% → **+56.51%** (WORSE), eps_pcom→yhat_au +5.91% → +7.86% (WORSE), monetary −0.659% → **−0.843%** (deepened). **Refuted.** The hysteresis term is a **negative (stabilizing) feedback**: yhat_au↑ → potential↑ → `yhat_nm = ln_q_nm_real − ln_QN_nm` ↓. Removing it removes a brake. Zeroing only its contemporaneous half sends eps_g to +8.8e40% (catastrophic). The cure's "80× ECM-target amplifier" is the same already-severed-and-inert loop as Rank 5. **BK: safe** but the mechanism is sign-inverted and the LR-money-non-neutrality cost (`project_potential_output_hysteresis`) is incurred for a strictly worse IRF. **Verdict: REJECT.** Note `lambda_hyst=0` already (`:1416`), so the `rw_gap` and `dln_ib_star_bar` hysteresis legs are already inert; only the un-gated `(yhat_au−yhat_au(-1))` term is live — and it stabilizes.

### REJECTED early candidate — loop-retarget (lag the contemporaneous accelerators) [TESTED — counterproductive]
Lagging `yhat_au→yhat_au(-1)` in `:1704/:1737/:2582`: eps_g +31.91→+33.09, eps_q +41.33→+44.50, monetary degraded. Same negative-damper sign error as Rank 3/6. The Edit-4 (pcom_gap EWMA) piece overlaps Rank 4. REJECT.

---

## 6. Recommended FIRST test for the main loop

**Highest expected value: RANK 1 in its BK-safe probe form — raise `lambda_qn`** (the accumulator drain), paired with **RANK 2** (the only thing that touches s_gap). This is the single highest-EV move because: (a) all diagnoses + all verifiers prove the demand accumulator `ln_q_nm_real` IS the amplifier, and lambda_qn is its drain; (b) the prior "lambda_qn crushes monetary" finding was under the OLD architecture where it raced the supply loop — with the (inert) supply loop and external targets now in place, the drain is the targeted lever; (c) it is BK-trivial (lowers a stable mode); (d) Rank 2 is mandatory for any gate pass and is monetary-neutral.

**Exact edits:**
- `au_pac.mod:1027`: `lambda_qn = 0.10;` → `lambda_qn = 0.20;` (probe; escalate to 0.30-0.40 if monetary holds).
- `au_pac.mod:1144`: `beta_s_tot = 0.0624;` → `beta_s_tot = 0.020;`

**Gate command:**
```
NONMON=1 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "setenv('NONMON','1'); check_bk_var"
```
**Read:** confirm max|eig(T)|≤1, monetary yhat_au stays |·|<2% (watch for the documented lambda_qn→monetary-magnitude trade — if monetary degrades below the production band, back lambda_qn off and escalate to the Rank-1 level→gap rewrite on a branch with `diag_eig_mode.m`). Inspect the eps_g/eps_q yhat_au rows and the eps_pcom/eps_q_us s_gap rows specifically. Expect: eps_g and eps_q materially reduced (drain doubled), eps_pcom→s_gap reduced ~3× (beta_s_tot cut). **Honest prediction: this is unlikely to clear all 10 pairs in one step** — eps_q's direct-impact share and the s_gap residual will likely remain above band, sending you to the Rank-1 level→gap rewrite (eig-gated) and a deeper beta_s_tot cut. But it is the cleanest, BK-safest first measurement that attacks the proven amplifier and gives a clean lambda_qn-vs-monetary trade reading.

---

## 7. Honest verdict: incremental cure or path-B re-architecture?

**A full cure is NOT achievable incrementally; it is the path-B re-architecture — but a partial, honest improvement IS incrementally achievable and worth shipping.**

The evidence is decisive and convergent:
- The two binding blow-ups are **free near-unit-root accumulators** (`ln_q_nm_real`, Channel 1; `pcom_gap`→`s_gap`, Channel 2). Every candidate that left those accumulators intact (Rank 5 external targets — already applied and inert; Rank 6 hysteresis; Rank 3 belief-substitution; loop-retarget) either did nothing or made it worse. The accumulator is the resonance; nothing short of removing/bounding it cures the band.
- Removing the Channel-1 accumulator (Rank 1 level→gap rewrite) is exactly the ECB-MC re-architecture (passive Divisia GDP + exogenous potential + gap-target-zero) that `BELIEF_REGEN_FINDINGS_2026-06-07.md` flagged as needed for genuine dl AND as the move that flips edim 5→7. That is a structural re-architecture, not a coefficient tweak, and it carries real BK risk that must be eig-gated.
- The Channel-2 cure (Rank 2 beta_s_tot) can bring s_gap down but to clear <6% requires near-elimination of the commodity→AUD channel (23× cut) — a structural decision, not calibration noise.
- Monetary's sanity is itself a path-B artifact: it is the ONE channel that already HAS the external-belief-filter interception. The faithful cure is to give Channels 1 and 2 the same interception/external-target discipline — which is the re-architecture.

This matches the project's standing verdict (`project_belief_regen_ecbmc_dl.md`, `ECBBASE_REBUILD_ROADMAP.md`): "genuine dl needs a model RE-ARCHITECTURE (path B); hybrid ll is the terminal state." The non-monetary resonance is the same wall from a new angle: the accumulators are load-bearing for the trending-dl structure, and bounding them the ECB-MC way is the re-architecture, not an increment.

**Recommended posture:** ship the BK-safe partial (Rank 1 lambda_qn bump + Rank 2 beta_s_tot cut, both user-ratified for their commodity/multiplier costs) to materially reduce the breaches and produce an honest, disclosed-limitation IRF set; reserve the Rank-1 level→gap rewrite (Channel 1) and a deeper Channel-2 external-target (`pcom_z` RW with belief regen) for a dedicated path-B branch, gated hard on `diag_eig_mode.m` (edim=5) and the full monetary band. Do not claim any of these cures the gate until `check_bk_var` with NONMON=1 returns PASS on all 10 shock×target pairs — current status is FAIL, and no tested candidate has cleared it.

**Key file:line index (LIVE):** `dynare/au_pac.mod` — accumulator `:1859`/`:1860`; yhat_au `:1827` (w_qn_nm=0.6043 `:1273`); yhat_dom `:2593`; demand contemp terms dln_c `:1704` (b3_c=0.0265 `:3162`, b_HtM=0.32 `:3346`), dln_ih `:1737` (b3_ih=−0.0723 `:3172`), dln_g `:2582` (phi_g=−0.10 `:1258`, rho_g=0.85 `:1257`, w_g=0.24 `:1262`); the live Channel-1 amplifier ln_ib_level_nm `:1786` (b3_ib=0.69 `:3377`) → ln_ib_level `:1715` → dln_ib `:1937`; iv_gap `:2614`; hysteresis `:2247` (lambda_hyst=0 `:1416`); drain lambda_qn=0.10 `:1027`; Channel-2 pcom_gap `:1962` (rho_pcomgap=0.60 `:1284`), s_gap `:2390` (rho_s=0.775 `:1134`, beta_s_tot=0.0624 `:1144`); belief taming lambda_i_belief=0.1 `:1029` vs live lambda_i=0.9576 `:1028`; ECM targets re-pointed to ln_z `:1710/:1727/:1740/:1752`, RW states `:2039/:2041`. Gate `dynare/check_bk_var.m` (NONMON bands `:62`, AND over pairs `:78`, monetary SANE `:89`). Diagnostics `dynare/diag_resonance2.m`, `dynare/diag_eig_mode.m`. ECB-MC contrast `.scratch_refs/ecb_mc_equations.txt` (Divisia GDP `:86-95`, gap=realized−exo-potential target-0 `:103`, exogenous potential `:680-690`, exogenous govt `:981/:984`, bounded PACs `:59-69`/`:232-241`, stationary NFA `:607-609`). Falsification `PHASE0_FALSIFICATION_RESULTS.md` (un-tamed monetary −12.31%); BK-risk `BELIEF_REGEN_FINDINGS_2026-06-07.md` (edim 5→7). NOTE: `dynare/build_pv_var.m` is referenced by some cures but the verifier reports it absent from the tree — confirm before relying on it for the belief literals.
