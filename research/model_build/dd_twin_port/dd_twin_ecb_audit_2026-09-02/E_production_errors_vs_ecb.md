<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written 2026-09-02 -->

# E — Production `au_pac.mod` errors and questionable mechanics vs the ECB-BASE / ECB-MC / FR-BDF class

**Purpose.** The dd-form twin is porting production equation-by-equation. This document is the list
of things a faithful port would faithfully reproduce *as a mistake*, or would reproduce without
knowing it is a deliberate departure from the family. It re-checks the candidates from two prior
audits against the **compiled model** and the register, and adds new ones.

**Authority.** Every parameter value below is from `python3 dynare/aux/model_facts.py <name>` at
`mod_sha1 = 81152876c356c591092d579de017fe671ace2b20` (**FRESH**, 430 endo / 92 exo / 735 param,
generated 2026-08-20). Every equation claim cites `dynare/au_pac.mod:<line>`. Every IRF number is
read from `dynare/pins/CURRENT_IRF_PINS.txt` (2026-08-20 vintage) — none is quoted from prose.
Rulings are from `research/open project issues.md`. `[stated]` / `[inferred]` / `[assumed-absent]`
are marked per claim.

⚠ **Unit convention used throughout.** The pin file prints rates in **%/q**; the ECB and FR-BDF
figures are **annualised pp**. Every rate comparison below is ×4. Getting this wrong is what made
an earlier reading of the 10y response look 4× worse than it is.

⚠ **Two register entries the candidate lists cite no longer exist as headings.** `### 1.-48`,
`### 1.-57` and `### 1.-58` are referenced from later entries but carry no heading of their own in
the current register; their substance survives inside §1.-56, §1.-59 and §1.-60. Where a candidate
document cites them, I cite the surviving entry. `[stated]`

---

## 0. Headline — most of the ECB-shock candidate list has been repaired

The `ECB_SHOCK_COMPARISON_2026-08-18.md` numbers are all **[superseded]** (its own vintage note
says so). Five promotions landed after it: §1.-57 (folded), §1.-59, §1.-60 (symmetric FX,
`phi_g` retirement, ESAT re-fit), §1.-61 (`kappa_pac_n`). Measured at the current pin vintage:

| candidate | then (08-18) | now (08-20 pins) | verdict |
|---|---|---|---|
| R0 10y per 100bp | +0.058 pp ann | **+0.2062 pp ann** | FIXED — inside the AU band +20..40bp |
| `chi_i10y_*` sign miscitation | live, wrong cite | **comment corrected; both legs = 0** | FIXED (see §1.2 for what replaced it) |
| C/GDP trough ratio | 1.63 | **1.144** | FIXED — FR-BDF-shaped (1.05) |
| IB/GDP trough ratio | 5.9 / 6.7 | **3.392** | FIXED — inside family [3.1, 5], near ECB 4.1 |
| N/GDP (Okun) | ~1.05 | **0.66** (§1.-61) | FIXED |
| FX two-phase reversal ratio | 0.79 | **0.353** | PARTLY — reduced, export sign flip gone |
| forward FX < backward FX | yes (anti-family) | **VAR −1.320 / R2 −1.567 / R1 −1.750** | FIXED at §1.-60 |
| MCE doubling nominal response | pi_w R1/R0 = 2.04× | 1.06× (§1.-60) | FIXED |
| `phi_g` endogenous fiscal in the IRF | −0.1 | **0** | FIXED at §1.-60 |

What is **left** is a shorter and sharper list, and it is dominated by three things: the long-rate
→ investment chain, the nominal anchor, and the export/world-demand block. Those are the ones a
dd port must not copy without a decision. `[stated]`

---

## 1. Candidates from `research/comparators/ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md`

### 1.1 Backward 10-year response 4–5× below ECB and below the AU event-study band

- **WHAT.** `i_10y_eh = pv_i + tp + cp_gap + eps_10y` (`au_pac.mod:2833`);
  `i_10y = i_10y_eh − chi_i10y_u*(100*u_gap(-1)) − chi_i10y_pv*(100*pv_u_gap)` (`:2835`).
  Live: 100bp `eps_i` gives `i_10y` **+0.052 %/q @Q2 = +0.2062 pp ann** (R0), +0.2609 (R2),
  +0.2753 (R1) — `CURRENT_IRF_PINS.txt:13` and the regime block at `:278-281`. `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE WP2315 Fig D.3 backward 10y +0.245..+0.27 ann, hump at Q4–Q7.
  AU event-study band +20..40bp per +100bp (register, used to adjudicate the forward regimes).
- **STATUS TODAY.** **FIXED** at §1.-60 (executing the §1.-59 decision set; the repair itself is
  recorded in the folded §1.-57 and re-verified in §1.-60's battery, which reports
  +0.206/+0.275/+0.230). All three regimes inside the AU band. `[stated]`
- **SEVERITY.** — (closed).
- **RECOMMENDATION.** Port `a1_i = 0.93` and the LR-preserving rule-leg rescale *with* the
  h_pac/pv regen and the Leg-D `kappa_w` re-pin; the three are one change, not three.

### 1.2 `beta1_tp = 0` — the endogenous term premium ships inert

- **WHAT.** `tp = rho_tp*tp(-1) + (1-rho_tp)*tp_ss + beta1_tp*yhat_au(-1) + beta2_tp*ustp_gap + eps_tp`
  (`au_pac.mod:2819`). Live: **`beta1_tp = 0`** (`:1266`), `rho_tp = 0.8807` (`:1265`),
  `beta2_tp = 0.30` (`:1267`). `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE WP2315 p.47: *"both term premia and risk spreads are affected
  by expectations on future output gaps"*; ECB-MC WP3119 estimates the `U2_TP_10Y` cyclical loading
  freely.
- **STATUS TODAY.** **RULED**, and the ruling is good. `AU_PAC_MODEL_RATIONALE.md:5959-5979`
  records that `beta1_tp` was **never estimated** before 2026-08-10; when it finally was
  (`results_financial_block_xm.txt` S4, HAC), **every** point estimate on a realised gap came back
  **negative** where the model imposed positive, none significant at any horizon or sample, and the
  ECB-MC forward-average-gap regressor gave +0.742 (t +0.34) at 8q and −4.649 (t −0.70) at 20q. The
  coefficient policy sends an unidentified non-theory-target to zero. `[stated]`
- **SEVERITY for a class-conformant IRF: MEDIUM** — not because the zero is wrong, but because of
  its **joint consequence**, which nothing in the candidate lists states: see §1.3.
- **RECOMMENDATION.** Port the zero and port the rationale with it. Do not re-impose a sign the AU
  data rejects (`Never impose a stylised fact against a significant estimate` — and here there is
  no significant estimate at all, so calibration would be inventing one).

### 1.3 ⚠ NEW/SHARPENED — the long rate now has **no domestic cyclical channel at all**

- **WHAT.** Three legs, all exactly zero at this vintage:
  `beta1_tp = 0` (`:1266`), **`chi_i10y_u = 0`** (`:1329`, zeroed 2026-08-08 on determinacy),
  **`chi_i10y_pv = 0`** (`:1331`, zeroed 2026-08-18). So `i_10y ≡ i_10y_eh` identically
  (`:2835`, and the comment says so), and `tp` responds only to `ustp_gap`, a **foreign** state.
  The AU 10-year yield therefore responds to the AU business cycle **only** through the
  expectations hypothesis `pv_i`. `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE WP2315 pp.37/47/48 has *three* cyclical long-rate channels
  (term premium on the expected gap, corporate risk spread, sovereign spread). ECB-MC eq. for
  `U2_TP_10Y` and eq.49 for `DE_SCOE` both load the expected output gap.
- **STATUS TODAY.** **STANDS** as a joint property. Each leg's zero is individually ruled
  (`chi_i10y_u` at §1.-40-era determinacy work, `chi_i10y_pv` at §1.-60, `beta1_tp` per §1.2);
  **no ruling has ever considered them together**, and `check_zero_loaded.py` cannot see it —
  its Section 2 ratchets the *set* of zero parameters, not the fact that three of them are the
  only cyclical loadings on one variable. `[inferred]` from the equation text; the zeros
  themselves are `[stated]`.
- **SEVERITY: HIGH.** This is the upstream cause of §1.4 and of the term-premium/monetary potency
  gap. It also means the model cannot reproduce ECB-BASE's mechanism for the regime fan (see §1.6).
- **RECOMMENDATION.** Do **not** re-sign or re-calibrate; the register's §1.-60 §1.-21-instrument
  result is that the *observed* 10y sits **above** the companion-priced EH when expected
  unemployment is high — i.e. weakly the **ECB-BASE counter-cyclical sign, opposite to the dormant
  flight-to-quality convention still written in `:2835`**. Land the expected-gap instrument first
  (survey leg is blocked on non-ABS data — a sourcing decision), then estimate and impose only if
  insignificant. Meanwhile: the dd port should carry the three zeros **and a comment naming the
  joint consequence**, so the next reader does not rediscover it.

### 1.4 Term-premium shock 9× too potent on investment relative to the monetary shock

- **WHAT.** At the current pins: `eps_tp` puts **+0.2500 %/q = +100bp ann** into `i_10y` at Q1
  (`CURRENT_IRF_PINS.txt:92`) and gives `ln_IB` **−3.365% @Q10** (`:87` block, line
  `100bp term-prem eps_tp: ln_IB peak -3.365% @Q10`) ⇒ **−3.37 %/pp of 10y**.
  `eps_i` (100bp policy) gives `ln_IB` **−2.1568%** (`:279`) ⇒ **−2.16 %/pp of policy**.
  Relative potency TP/monetary = **1.56×**. `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE Fig D.7 (TP) vs Fig D.3 (monetary): `ln_IB` −0.60 %/pp of 10y
  vs −2.15 %/pp of policy ⇒ relative potency **0.28×**.
- **STATUS TODAY.** **PARTLY FIXED.** The monetary side is now **exactly** ECB-BASE
  (−2.16 vs −2.15, ratio 1.003 — this is a striking match). The 10y side is **5.6× ECB**
  (was 8.8× at the 08-18 vintage). The relative-potency discrepancy is **5.6×** (was 9×).
  Diagnosed at §1.-59 A3 and re-stated at §1.-63: pass-through 0.749 (of which ~80% is
  **calibrated** — `w_COE = 0.5` at `:1269` and `omega_coe = 0.15` at `:1775`, with **no AU
  cost-of-equity series**; only `omega_lb = 0.5188` at `:1776` is estimated) × user-cost base
  × CES −0.5366. §1.-59's mechanism finding is that ECB prices *expected* financing costs while
  `rKB_hat` prices the **realised lagged gap at near-unit long-run gain**. **NOT ACTIONED.**
- **SEVERITY: HIGH.** It is the largest single unexplained magnitude gap in the comparison
  (§1.-59's own words), and it sits on the WACC, which every investment IRF runs through.
- **RECOMMENDATION.** Do not tune the investment block. Add an **expected/duration pricing** of the
  premium in `rKB_hat` (the §1.-21 instrument's third named consumer) and estimate the loading;
  impose the family's unit elasticity only if the AU estimate is insignificant.

### 1.5 Consumption/GDP trough ratio ~1.6 vs ECB 0.45–0.53

- **WHAT.** Live: `ln_C` −0.7276 against `ln_Q` −0.6359 (`CURRENT_IRF_PINS.txt:279` and `:276`)
  ⇒ **C/GDP = 1.144**. `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE 0.53; ECB-(RE)BASE backward 0.45; FR-BDF wp736 **1.05**.
- **STATUS TODAY.** **FIXED as a defect, STANDS as a disclosure.** 1.63 → 1.44 (§1.-57) → **1.144**.
  The model is now essentially **FR-BDF-shaped** and ~2.2× ECB. §1.-52 (`b2_c` closed to 0) and
  §1.-51 (`rho_yh_aux` re-estimated) are the two repairs. `[stated]`
- **SEVERITY: LOW** for the IRF; **MEDIUM** for the RDP, which benchmarks against ECB-BASE too.
- **RECOMMENDATION.** Disclosure only: state *"FR-BDF-like, ~2.2× ECB"* rather than "outlier".
  No coefficient change.

### 1.6 Employment/GDP ≈ 1 (Okun) vs ECB 0.23–0.48

- **WHAT.** `kappa_pac_n = 0.2026513937197513` (`au_pac.mod:4146`), the analytical growth-neutral
  PAC gain `b0_n*(1-rho_n_aux)/(1-(1-b0_n)*beta_pac*rho_n_aux)`, replacing the frozen
  `h_pac_n_nm` vector. `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE 0.48; ECB-(RE)BASE backward 0.23.
- **STATUS TODAY.** **FIXED at §1.-61.** The frozen-h expectation was 1.9× the R1-exact one and 7q
  late; the kappa form gives Okun trough ratio **0.659 vs benchmark 0.605** (was ~1.05). Live
  `u_gap` peak on 100bp is **+0.3334 pp** (`CURRENT_IRF_PINS.txt:21`, was +0.528). `[stated]`
- **SEVERITY.** — (closed).
- **RECOMMENDATION.** The dd port should carry the **kappa form**, not the frozen h-vector — this
  is one of the few places the port structurally *improves* on what it replaces, because the native
  `pac_expectation` machinery mints the analytical gain rather than a frozen literal.

### 1.7 Two-phase FX reversal turning exports positive

- **WHAT.** `CURRENT_IRF_PINS.txt:15-16`: R0 `s_gap` appreciation **−1.320% @Q8**, then
  depreciation **+0.466% @Q21**, ratio **0.3528**. R2 0.2454, R1 0.2695. `[stated]`
- **ECB/FR-BDF REFERENCE.** No ECB figure has a two-phase FX reversal; theirs revert monotonically.
- **STATUS TODAY.** **PARTLY.** Ratio 0.79 → 0.353 and the **export sign flip is gone** (it was
  `ln_X` +0.252 @Q20). Superseded framing at §1.-59 A2. `rho_s = 0.775` (`:1279`) plus the
  belief-PV loading remains the mechanism. Note that `check_bk_var`'s `fx_ok` leg tests only
  Q1–Q12 appreciation, so the reversal is **unguarded**. `[stated]`
- **SEVERITY: LOW-MEDIUM.** No sign consequence survives; it is a shape difference that would show
  in a long-horizon RDP panel.
- **RECOMMENDATION.** Port as-is; add a **shape** assertion (reversal ratio < 0.5) to the twin's
  FX gate rather than re-tuning `rho_s`, which is an estimate.

### 1.8 MCE doubling the nominal response where ECB halves it

- **WHAT.** Wage curve `pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c − kappa_w*@{WAGE_PV} +
  (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod + ... − lambda_rw*rw_gap(-1)
  − lambda_rw_lvl*ln_rw_level(-1) + eps_w` (`au_pac.mod:2705-2706`, `[name='pi_w']`).
  `kappa_w = 289.8781` (`:1210`), re-pinned at §1.-60 Leg D. `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-(RE)BASE WP2965 p.20: *"Model-consistent expectations, in both
  models, lead to a reduced response of output and respectively create a lower response of
  inflation."*
- **STATUS TODAY.** **FIXED at §1.-60**: `pi_w` R1/R0 = **1.06×** (was 2.04×), front-loaded, and
  `pi_au` R1 < R0 — the family pattern. §1.-59's proposed P3 transport of resolution C to the wage
  curve was **rejected as unnecessary**. `[stated]`
- ⚠ **BUT the evidence is no longer pinned.** `pi_w` appears **exactly once** in the whole
  `CURRENT_IRF_PINS.txt` (line 18, REGIME=0 only); the R1 and R2 monetary sections carry
  `ln_Q`/`u_gap`/`s_gap` and **no inflation rows at all**. The very quantity this candidate is
  about cannot be re-checked from the authoritative pin file, and **Check P cannot guard a claim
  that has no pin**. `[stated]` See NEW FINDING N6.
- **SEVERITY: LOW** for the model; **MEDIUM** for evidence discipline.
- **RECOMMENDATION.** Add per-regime `pi_w`/`pi_au`/`piQ`/`pi_c` rows to `repin_irf.m`'s R1/R2
  monetary sections before the twin claims regime-invariance of the nominal response.

### 1.9 Cost-push raising the output gap and lowering employment

- **WHAT.** 1pp `eps_pQ_nm`: `yhat_au` **+0.088% @Q5** (gap) but `ln_Q` **−0.090% @Q13** (level);
  `ln_N` **−0.060% @Q17**; `ln_IB` −0.727 @Q5 (`CURRENT_IRF_PINS.txt:58-71`). `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE Fig D.9: output −0.17 @Q8 negative throughout; employment
  **+0.19 @Q18** (their channel is a real-wage fall raising labour demand).
- **STATUS TODAY.** **RULED at §1.-59 A7**, all three legs:
  (1) the output "sign disagreement" is a **gap-vs-level category error** — the *level* falls,
  same sign as ECB; quote the level row.
  (2) employment: AU labour demand is demand-determined with a deliberately tiny real-wage leg,
  **`a_n_rw = −0.0159`** (`:1231`, verified live) — structural, disclose.
  (3) the `ln_IB` flip is the estimated sub-Taylor rule (see §1.10). `[stated]`
- **SEVERITY: LOW** (adjudicated), but see §1.10 for the piece that is *not* closed.
- **RECOMMENDATION.** Port unchanged; make the dd twin's cost-push exhibit report `ln_Q`, not
  `yhat_au`, or it will look like a sign defect it is not (the same trap as §1.-269).

### 1.10 The policy rule's response to a cost-push is ~14× weaker than ECB's

- **WHAT.** 1pp `eps_pQ_nm` gives `pi_au` **+0.3172 %/q = +1.269 pp ann @Q1** and `i_au`
  **+0.0082 %/q = +0.0328 pp ann @Q4** (`CURRENT_IRF_PINS.txt:71,73`) ⇒ **0.026 pp of policy per
  pp of inflation**. ECB-BASE: +0.37 per +1.0 ⇒ **0.37**. Ratio **14.3×**. `[stated]`
- **MECHANISM (this is the entry that matters most for the twin).**
  `i_gap = lambda_i*i_gap(-1) + (1-lambda_i)*(alpha_i_live*pi_au_gap(-1) − beta_u*(100*u_gap(-1))) + eps_i`
  (`au_pac.mod:2291`), with `alpha_i_live = alpha_i = 0.3001` (`:1172`, `:1176`),
  `lambda_i = 0.9576` (`:1120`), `beta_u = 0.644` (`:1179`).
  `pi_au_gap = pi_au − pibar_au` (`:2265`), and
  `pibar_au = lambda_pibar*pibar_au(-1) + (1-lambda_pibar)*((1-omega_pibar)*pi_ss_au + omega_pibar*pi_au(-1)) + eps_pibar_au`
  (`:2335`) with `lambda_pibar = 0.93` (`:1185`), `omega_pibar = 0.30` (`:1186`).
  **`ibar = lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss + eps_ibar` (`:2329`) carries NO Fisher
  adjustment for `pibar_au`**, and `i_au = i_gap + ibar` (`:2261`).
  ⇒ **A permanent +1pp rise in `pi_au` raises the nominal policy rate in the long run by
  `alpha_i × (1 − omega_pibar)` = 0.3001 × 0.70 = `+0.210 pp`**, i.e. it *lowers* the real rate by
  0.79pp. The Taylor principle is violated **twice over**: once by `alpha_i < 1`, and again by the
  anchor absorbing 30% of any permanent move out of the rule's own argument. `[stated]` —
  arithmetic from the three cited equations; the ~14× IRF gap is the measured consequence.
- **ECB/FR-BDF REFERENCE.** ECB-BASE's rule and ECB-MC's both satisfy the Taylor principle in the
  long run; ECB-BASE's anchor is a Kalman attractor to the **target**, not to realised inflation.
  FR-BDF wp736 runs a constant target.
- **STATUS TODAY.** **PARTLY.** `alpha_i = 0.3001` is a genuine AU **estimate** and the register
  treats it as do-not-tune (§1.-59 A7(3)); a `STRONG_TAYLOR=1` variant at 1.04 exists
  (`:1174`) and is **off** in production. `omega_pibar = 0.30` has **no rationale block anywhere** —
  `AU_PAC_MODEL_RATIONALE.md:6394` is a single descriptive line and there is no derivation, no
  loop-gain analysis, and no discussion of the anchor tracking realised inflation
  `[assumed-absent]`. The **interaction of the two** has never been adjudicated. `[stated]`
- **SEVERITY: HIGH — and specifically high for a dd/PF port.** In REGIME=0 the model is fully
  backward (max|eig(T)| = 1.000000, §1.-64), so nothing tests the nominal block's long-run gain;
  under **perfect foresight**, which is how the dd twin and the whole family solve MCE, a nominal
  block whose LR policy response is 0.21 has no well-defined terminal condition. The twin has
  already hit exactly this: `dd_twin/model/build_joint_mce.m:63-78` measures the no-shock T=400
  path with realised inflation *"still falling at 0.149 by Q392"* and `AU_PQ_TARGET`'s drift spread
  at 1.51 against 0.00–0.05 for the other five hosts, and sets `au_omega_pibar = 0` in the forward
  variant only.
- **IS IT A PRODUCTION DEFECT OR A PF ARTEFACT?** The twin's own header (`:75-77`) rules
  *"PRODUCTION IS NOT THEREBY WRONG … harmless in a BACKWARD STOCHASTIC solve"*. That ruling is
  **right about stability and incomplete about economics**: the drift the PF solve exposes is the
  same object as the 0.21 long-run policy response, which is a *behavioural* property of the
  production model, not an artefact of the solver. The correct statement is: **the backward
  stochastic solve cannot detect it, and the deterministic forward solve cannot tolerate it.**
  `[inferred]`
- **RECOMMENDATION.** Do not touch `alpha_i` (significant estimate). **Adjudicate `omega_pibar`
  as a production item**, not as a twin-local override: either (a) estimate it (it never has been)
  and impose 0 only if insignificant, or (b) add the missing Fisher leg
  `ibar → i_ss + (pibar_au − pi_ss_au)`, which restores a unit long-run nominal response through
  the anchor without touching the estimated rule coefficient. (b) is the ECB-BASE structure and is
  a one-line, battery-gated change. Either way the twin's `au_omega_pibar = 0` override should be
  retired in favour of the production decision rather than diverging permanently.

### 1.11 Permanent world demand inflation-neutral via `kappa_xq`

- **WHAT.** `kappa_xq = 0.24` (`au_pac.mod:1324`), entering
  `dln_y_star_nm = g_qnm + alpha_nm*dln_k_nm + (1-alpha_nm)*(...) + kappa_xq*((1-chi_wdrcap)*(dln_wdr - g_world) + chi_wdrcap*(ln_wdr_cap - ln_wdr_cap(-1)))` (`:2425`), with
  `chi_wdrcap = 1`. Live: permanent +1% world demand gives `ln_Q` **+0.209% @Q200**,
  `yhat_au` peak **+0.0165%** (essentially no gap), `pi_au` **+0.0004 %/q = +0.0016 pp ann**
  (`CURRENT_IRF_PINS.txt:97-116`). `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE Fig D.8: GDP +0.175 permanent, deflator **+0.035 pp permanent**,
  policy +0.06.
- **STATUS TODAY.** **RULED-AS-DESIGN at §1.-59 A6, but the design question is still open.**
  `kappa_xq = 0.24` was **measured** as the closure value at which permanent world demand routes
  into market potential ~1:1, replacing the retired `theta_cost` drain. §1.-59 records ECB's
  +0.035 as running through a wage-price-RER closure *"the flat AU Phillips refuses"*. The register
  is explicit that whether the absorption should be **that complete** is a live question. `[stated]`
- **SEVERITY: MEDIUM.** The GDP multiplier matches (+0.209 vs +0.175); it is the *composition* of
  the response — zero gap, zero inflation, zero policy — that is unlike any family member.
- **RECOMMENDATION.** Do **not** re-litigate `theta_cost = 0`. Instead make the twin's world-demand
  exhibit report the **gap and the deflator alongside the level**, so the near-zero is visible
  rather than implied, and disclose the closure. If it is ever adjudicated, the lever is
  `kappa_xq`, which is a measured closure value, not an estimate — so it can move without
  violating the coefficient policy.

### 1.12 Export elasticity to world demand 2.4× smaller by design

- **WHAT.** `ln_x_eq = (1 − w_x_res − w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag
  + gamma_x*((pcm_aud_level − pQ_level_nm_cyc)/100)` (`au_pac.mod:2960`), with
  `w_x_res = 0.515788` (`:1574`), `w_x_ag = 0.10`, `beta_x = 1.0` (`:1321`),
  `gamma_x = 0.3928`. ⇒ effective world-demand elasticity **0.3842**. Live: `ln_X` **+0.391 @Q14**
  on permanent +1% world demand (`CURRENT_IRF_PINS.txt:105`). `[stated]`
- **ECB/FR-BDF REFERENCE.** ECB-BASE Fig D.8: exports **+0.95**.
- **STATUS TODAY.** **STANDS, deliberate.** Resource exports (51.6% of the total) are tied to
  `ln_QN_m` (mining capacity), not world demand.
- ⚠ **SHARPENED — the resource half responds to essentially nothing cyclical.** Beyond the missing
  world-demand leg, **`b_xres = 0`** (RER elasticity of resource exports, "calibrated 0; insig")
  and **`psi_qm = 0`** (`:2282`: `q_m_gap = rho_qm*q_m_gap(-1) + psi_qm*pcom_gap + psi_qm_wd*yhat_us(-1) + eps_q_m`,
  so mining utilisation does **not** respond to the commodity price — "supply/capacity-constrained").
  So **more than half of Australian exports respond to neither world demand, nor the exchange rate,
  nor the commodity price** — only to mining capacity and to `psi_qm_wd = 0.1987` on the US gap.
  `[stated]` This is *defensible* for Australia and is *not* what any reference model does.
- **SEVERITY: MEDIUM.** It is the structural reason the world-demand and cost-push panels look
  unlike ECB's, and it is invisible unless someone adds up three separate zeros.
- **RECOMMENDATION.** Port unchanged and **state it once, in one place**, rather than leaving it to
  be assembled from three parameter declarations. If ever revisited, `b_xres` is the only one of
  the three that was zeroed on insignificance rather than on a capacity argument — estimate it
  first, impose only if insignificant.

---

## 2. Candidates from `research/comparators/cross_model_comparison_2026-08-08/SYNTHESIS.md` §1–§2

The "household income re-plumbing package" has **largely landed**. Item by item:

### 2.1 Household income severed from wages × employment

- **WHAT.** `wt_H_real_gap = rho_wtH*wt_H_real_gap(-1) + alpha_wtH_y*yhat_au(-1) + alpha_wtH_u*u_gap(-1) + alpha_wtH_tau*tau_PAYG_gap(-1) + eps_wtH` (`au_pac.mod:3375`).
  Live: `rho_wtH = 0.766`, **`alpha_wtH_y = 0.50` KEPT CALIBRATED** ("estimate sign-flips across
  specs, t_NW = −1.77 spec B"), **`alpha_wtH_u = 0`**, `alpha_wtH_tau = −0.40` (insignificant
  throughout). **Neither `pi_w` nor `ln_n_level` appears.** `[stated]`
- **THE REPAIR THAT LANDED.** `dln_c` (`:2134`) now carries
  `alpha_c_wb*((pi_w(-1) − pi_c(-1))/100 + diff(ln_n_level(-1)) + (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1)))`
  with **`alpha_c_wb = 0.18`** — the FR-BDF-update WP1044 Δlog(real wages+transfers) term, with
  visible /100 bridges. `[stated]`
- **ECB/FR-BDF REFERENCE.** FR-BDF's 2026 update (WP1044) replaced its own output-gap proxy for
  household income with exactly this Δlog(wages+transfers) term.
- **STATUS TODAY. PARTLY FIXED.** The **short-run** consumption growth equation now reads the real
  wage bill directly. The **long-run** target does not: `c_hat` (`:2140`) loads
  `beta_cl*(wt_H_real_gap(-1) − yh_inc_agg(-1))` at **`beta_cl = 0.5135`** — 2.9× the SR leg —
  and `wt_H_real_gap` is still an AR on the output gap at a **calibrated, sign-unstable** 0.50.
  So the large channel runs off a proxy and the small one off the measured object. `[stated]`
- **SEVERITY: MEDIUM.**
- **RECOMMENDATION.** Add the wage-bill leg to `wt_H_real_gap` itself (it is a belief-companion
  state, so this needs an h_pac regen — one battery pass, not a drive-by). Estimate the loading;
  the fact that the *output-gap* loading sign-flips across specs is itself evidence the regressor
  is the wrong one.

### 2.2 `tau_G` transfers cut that no household feels

- **STATUS TODAY. FIXED** (P1, 2026-08-08, fiscal F2). `tr_H_real_gap` (`au_pac.mod:3380`) carries
  `(1-rho_tr)*alpha_tr_tauG*(tau_G(-1) − tau_G_ss − tau_G_res(-1))/tau_G_ss` with
  **`alpha_tr_tauG = 0.40`**. `[stated]`
- ⚠ **Note the AU-specific reason the theory value could not be imposed.**
  `AU_PAC_MODEL_RATIONALE.md:5768-5772`: FR-BDF runs alpha = 1 because French transfers are 16% of
  GDP; at Australia's `tau_G_ss = 0.065` the unit-alpha loop gain doubles and
  **`check_bk_var` max|eig| = 1.0088 — the model explodes**. 0.40 reproduces France's loop gain.
  A dd port that "restores the theory value" would break determinacy. **Flag this loudly in the
  port.** `[stated]`
- **SEVERITY.** — (closed), but the trap is HIGH for a porter.

### 2.3 No adding-up across income propensities

- **STATUS TODAY. FIXED.** `beta_cl = 0.5134840981707649`, `beta_ct = 0.2734757021915060`,
  `beta_cp = 0.0937084573942923`, `a_c_w = 0.11933174224343678`.
  **Sum = 0.99999... ⇒ Ση = 1 is imposed**, ECB-BASE-style (each is its raw share × 0.9562).
  `[stated]`
- ⚠ **But three sibling propensities in the SR equation are dead:** `b_HtM = b_HtM_tr = b_HtM_pr = 0`
  (all "RETIRED … same level-gap-in-a-growth-equation form"), and `alpha_c_w = 0` (`:4139`, wealth
  moved to `c_hat`). So `dln_c` (`:2134`) still *writes* four income/wealth terms that are all
  multiplied by zero. Structurally harmless; a porter reading the equation would over-count the
  live channels 4-to-1. `[stated]`
- **RECOMMENDATION.** In the dd port, write the structural zeros **out** and leave a comment
  (this repo's own trap-11 preference), rather than carrying four inert terms into a new file.

### 2.4 Fiscal debt identity not arithmetic (`w_G`)

- **STATUS TODAY. FIXED.** `w_G = w_G_ss + exp(−(g_y + pi_ss_au)/100)*(w_G(-1) − w_G_ss) + b_G`
  (`au_pac.mod:3264`) — a genuine stock identity with a nominal-growth denominator correction and
  a visible /100 bridge, replacing the smoothing law. `b_G` (`:3248`) carries instrument-revenue
  legs (`w_c*tau_GST_gap`, `w_bG_payg*tau_PAYG_gap`, `w_bG_cit*tau_CIT_gap`, `rev_res_gap/100`)
  and services on the **actual** stock `w_G(-1)`. `[stated]`
- ⚠ **Documented asymmetry:** `w_F`/`w_H`/`w_N` (`:3262`, `:3274`, `:3277`) keep the old smoothing
  law `rho_wealth_smooth*x(-1) + (1-rho_wealth_smooth)*x_ss + b_x` — report-only, and the .mod
  says so. A porter should not "fix" them for symmetry; they are not identities. `[stated]`

### 2.5 France's steady-state fiscal vector used verbatim

- **STATUS TODAY. FIXED** (P2, 2026-08-08, fiscal F3). `AU_PAC_MODEL_RATIONALE.md:7760-7765`:
  the AU vector is from **ABS 5232 T28 / 5512 GFS / 5206**, explicitly replacing FR-BDF's
  France-verbatim wp736 eq.123-125 values (which were w_F −2.8, w_G −1.6, w_N 0.08, tau_F 0.026,
  tau_G 0.16, tau_N 0.00026). Live: `w_F_ss = −7.0`, `w_G_ss = −0.9`, `w_N_ss = 0`,
  `tau_G_ss = 0.065`, `tau_F_ss = 0.020`, `tau_N_ss = 0`. Disclosed caveat: SS NIIP = 0 forces
  households to absorb +7.9 against a measured 6.7–7.35. `[stated]`
- **RECOMMENDATION.** None. Port the AU vector and the caveat.

### 2.6 World demand measured nowhere

- **STATUS TODAY. PARTLY FIXED.** `AU_PAC_MODEL_RATIONALE.md:5360-5367`: `ln_wdr` is now
  **measured** — export-weighted partner import volumes with market-share rotation inside the
  weights, built to 2026Q1 in `data/wdr_observable_q.csv`; `eps_wdr`'s stderr was re-calibrated to
  the measured std (2.681 %/q, AR(1) = 0.280), correcting a 5× under-scaling.
- ⚠ **BUT the model still does not read it.** `dln_wdr = g_world + eps_wdr + eps_gprod`
  (`au_pac.mod:2956`) is white noise around a constant; `ln_wdr = ln_wdr(-1) + dln_wdr` (`:2958`).
  `varobs` (`:4289`) is `yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap` —
  **no `dln_wdr`**. The observable exists on disk and is not in the estimation panel; the rationale
  doc calls this a P5 item. So a world-demand shock is still an unrestricted innovation, and the
  measured AR(1) = 0.280 persistence is **not** in the model. `[stated]`
- **SEVERITY: MEDIUM.** Every ECB Fig-D.8 comparison runs through this shock.
- **RECOMMENDATION.** Wire `dln_wdr` into `varobs` and give it the measured AR(1); this is an
  estimation-side change with no architecture, and it makes the world-demand panel citable.

### 2.7 Slowest mortgage pass-through

- **STATUS TODAY. RULED.** `AU_PAC_MODEL_RATIONALE.md:7299-7329`. The vintage defect (RBA F5
  FILRHLBVS, a posted *list* price overstating the outstanding rate by 2.19 pp p.a.) was found and
  corrected; re-estimated on both correct-concept vintages, `omega_lh = 1` is **data-supported**
  (cash leg t +8.08 on the outstanding series; 10y leg wrong-signed and insignificant on every
  vintage), and `rho_lh` barely moved, 0.7996 → **0.7917**. The conclusion is explicit: *"the F1
  'slowest mortgage pass-through of the five models' finding is a property of the AU data, not of
  the bad vintage."* Live: `rho_lh = 0.7917`, `omega_lh = 1.0`. `[stated]`
- **RECOMMENDATION.** None. Port and cite. (Disclosed residual: DW = 0.65, so `rho_lh` is the
  weakest-identified of the three.)

### 2.8 WACC weights = France

- **WHAT.** `w_COE = 0.5` (`au_pac.mod:1269`), `w_LB_firms = 0.3` (`:1270`), `w_BBB = 0.2` (`:1271`).
- **STATUS TODAY. STANDS — and it is worse than "France verbatim": there is no provenance at all.**
  `w_COE` appears **once** in the 8266-line rationale doc, incidentally
  (`AU_PAC_MODEL_RATIONALE.md:7452`, "s_COE carries w_COE=0.5, the largest weight"); `w_LB_firms`
  and `w_BBB` appear **zero** times. No France cite, no ABS cite, no cite. `[assumed-absent]`
  Related and *documented*: `s_COE` is a pure AR because AUSPAC has no AU cost-of-equity series
  (`:7448-7453`), a disclosed family gap.
- **SEVERITY: MEDIUM** — these weights sit directly upstream of §1.4, the largest magnitude gap in
  the comparison, and 80% of the 10y pass-through is calibrated on them.
- **RECOMMENDATION.** Re-derive the 0.5/0.3/0.2 split from **ABS 5232 financial accounts**
  (corporate liability structure). This is a data lookup, not an estimation, and it is the cheapest
  available move on §1.4.

---

## 3. The explicitly-named extra checks

### 3.1 `phi_g = 0` — government spending has no output-gap feedback

**FIXED / RULED at §1.-60**, principal-directed. `phi_g = 0` (`au_pac.mod:1475`, "RETIRED
2026-08-18 … was −0.1 calibrated-untested"), ratcheted into `zero_loaded_pin.txt`. Pedigree check
recorded at §1.-59 A4: PEER-B's public consumption has **no** gap feedback; PEER-A uses
taxes/transfers; ECB-BASE computes all IRFs under **exogenous fiscal**. `alpha_tauG_y = 0.05`
(`:1805`) was **kept** — it has FR-BDF eq.125 pedigree. Measured worth: the retirement deepened the
100bp GDP trough −0.487 → −0.588 (+21%), putting AUSPAC inside ECB backward's −0.53/−0.66.
`[stated]` **No action.** The dd port should carry the zero *and* the `alpha_tauG_y` keep — the
asymmetry is the ruling, not an oversight.

### 3.2 `omega_pibar = 0.30` — production defect or PF artefact?

Answered in full at **§1.10**. Short form: the twin's ruling ("harmless in a backward stochastic
solve") is correct about *stability* and incomplete about *economics* — the same object is a 0.21
long-run policy response to inflation, which is a behavioural property of production. **HIGH
severity for the dd port.** Recommendation: adjudicate as a production item (estimate `omega_pibar`,
or add the missing `ibar` Fisher leg), rather than leaving the twin permanently diverged at
`au_omega_pibar = 0`.

### 3.3 `pi_c`'s `b_ECM_pc` CPI-level leg

- **WHAT.** `pi_c = rho_pc*pi_c(-1) + (1-rho_pc)*((1-omega_pc)*(w_c_nm_core*(pQ_level_nm − pQ_level_nm(-1)) + w_c_nmk_core*pi_g) + omega_pc*pi_m_ne) + b_ECM_pc*(p_C_star_level(-1) − p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc` (`au_pac.mod:3063`).
  Live: **`b_ECM_pc = 0.0300`**, `rho_pc = 0.6609`. `[stated]`
- **ECB/FR-BDF REFERENCE.** FR-BDF eq.80 ECM, β₃ = **0.05** — the family comparator, cited in the
  rationale.
- **STATUS TODAY. RULED, thoroughly** (`AU_PAC_MODEL_RATIONALE.md:5906-5940`). The full
  adjudication is on the record: 0.0888 (t +9.55) is an omitted-variable-biased estimate (drops to
  +0.0055, t +0.84, once `rho_pc` is present); 0.0055 is correctly specified but unidentified and
  implies a **126-quarter half-life**; 0.0300 gives 23 quarters, the same order as every other EC
  speed in the block, and is bracketed by the two estimates. **CALIBRATED-DISCLOSED.**
- ⚠ **BUT it carries an OPEN finding the twin must know about:** the **late FX-driven reflation
  hump**, *"present at EVERY setting from 0.0055 to 0.0888"* and *"a genuine, newly VISIBLE
  property of the model"* — with realistic CPI persistence the early disinflation no longer
  dominates the `s_gap` overshoot-reversal around Q15–Q19, and **above ~0.035 the hump becomes
  larger in absolute value than the Q5 trough, flipping the reported peak's sign.** `[stated]`
- **SEVERITY: MEDIUM** for the model; **HIGH as a porting trap** — the twin scores legs by
  peak-and-quarter (§1.-269 already lost a session to exactly that statistic), and this parameter
  sits on a documented sign-flip cliff at 0.035 against a live 0.030. A port that nudges
  `b_ECM_pc` to "the family value 0.05" would cross it.
- **RECOMMENDATION.** Port 0.0300 verbatim. Do **not** move it toward FR-BDF's 0.05. Add the
  Q15–Q19 hump to the twin's certified-leg reads so a sign flip is diagnosed, not scored.

### 3.4 The `pQ_level_nm` Divisia / share term

- **WHAT.** `piQ = (pQ_level − pQ_level(-1)) + (1/100)*Σ share_i(-1)*(π_i − π_agg)`
  (`au_pac.mod:2341-2346`, five sector legs).
- **STATUS TODAY. RULED AS DELIBERATELY INERT — and this matters.** Every factor is an SS-zero
  deviation, so **each product is second-order and identically zero at `order=1`**
  (`au_pac.mod:231` and `AU_PAC_MODEL_RATIONALE.md:2954-2955`). Production solves with
  `stoch_simul(order=1, ...)` (`au_pac.mod:4283`). ⇒ **the Divisia term is exactly zero in every
  production IRF.** It is live only under `gates/check_nl.m`'s nonlinear backward solve. `[stated]`
- ⚠ **`SYNTHESIS.md` §3 lists this among "where AUSPAC is ahead of the family" — a lead that does
  not exist in the production solution.** Also disclosed at `:2956-2960`: the **first-order**
  composition term `(pi_ss_au/100)*share_VA_sum_nom(-1)` is *deliberately not adopted*, so `piQ`
  stays the fixed-weight deflator at order 1 **by design**.
- **SEVERITY: LOW** for the IRF (it is zero); **MEDIUM** for the RDP, which should not claim it.
- **RECOMMENDATION.** The dd port may omit the second-order term entirely at order 1 without any
  numerical consequence — but if it omits it, it must also drop the RDP's "ahead of the family"
  claim, and if it keeps it, keep the `check_nl.m` leg that makes it non-decorative.

### 3.5 The GDP identity closure

- **WHAT.** `sd_gap = yhat_E − yhat_au` (`au_pac.mod:3136`), the statistical discrepancy between
  the expenditure and production gaps, **report-only** and correctly tagged.
- **STATUS TODAY. MEASURED, floor established, not closed.**
  `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/FINDINGS_table_interrogation.md` (at an older sha,
  0e53efd5, 419/93/693 — **[superseded] as a measurement**, retained as method): the wedge is
  split into **UNROUTED-VA (the floor — mining/dwellings/agriculture content of uncovered demand,
  which survives a *perfect* import block)**, LEAK (avoidable), BASIS (closure rescale), RECON
  (0.0% everywhere). Headline at that vintage: MEAN 13.4% / 0.00665 pp, SUM 0.57210 pp over 86 rows.
  ⚠ **A live interaction:** §1.-63 measures `share_E_sum_nom` off by **0.35pp of GDP** against an
  `sd_gap` of 1e-4, caused by the `_star` accumulator contract violation in `ln_C`/`ln_IB`/`ln_IH`
  — i.e. part of what the identity table attributes to structure is actually the phantom
  user-cost channel. That is **scoped and NOT implemented** (§1.-63). `[stated]`
- **SEVERITY: MEDIUM.** A dd port that rebuilds the expenditure side gets a chance to close the
  LEAK component structurally; it also inherits the `_star` violation if it ports `dln_ib_star_bar`
  verbatim.
- **RECOMMENDATION.** Fix `dln_ib_star_bar`'s `−sigma_nm*Δ rKB_hat` term **in the port, not in
  production** (§1.-63's scoped fix, which is pin-moving in production and free in a new build),
  and re-run the identity table at the twin's vintage rather than citing the 08-04 numbers.

### 3.6 Parameters that ship exactly zero and make a channel dead

`python3 dynare/aux/check_zero_loaded.py` → **PASS**, 90 pinned exactly-zero parameters, set
unchanged. Check J's Section 1 (h-vector relative magnitude) reports four EXPECTED weightless
states plus **one stale verdict line** (see N5). Beyond the ones treated above (`beta1_tp`,
`chi_i10y_u`, `chi_i10y_pv`, `phi_g`, `b_HtM*`, `alpha_c_w`, `b_xres`, `psi_qm`), the zeros that
change a family comparison:

| parameter | equation | consequence |
|---|---|---|
| **`gamma_w = 0`** | `pi_w` (`:2705`) | **the wage Phillips curve has NO CPI-indexation term.** Wages are anchored to `pibar_au`, the *de-anchoring* anchor, not to realised CPI. Declared "AENA: insignificant/wrong-signed → 0". Every family member carries one (ECB-BASE ξ_w, FR-BDF's NKWPC indexation, peer AU models). This is the second half of the §1.10 loop: realised π → anchor → wage growth, with no direct π → wage leg. **SEVERITY: HIGH for a PF port** — it is precisely the chain `build_joint_mce.m:66-74` measures as undamped. Already a `SYNTHESIS` Tier-2 item (constrained FR-BDF-style re-try). |
| **`beta_phy = 0`, `beta_phuc = 0`, `beta_rent_ph = 0`** | `ph_eq` (`:3435`) | the house-price **target** has no cyclical content at all — only `−theta_uc*uc_trend(-1) − theta_stamp*tau_stamp_gap(-1)` survive. AU house prices revert to a pure trend; income does not enter. ECB-MC's GHW/house-price block reads disposable income. **SEVERITY: MEDIUM.** |
| **`alpha_ph_y = 0`** | `dln_ph` (`:3204`) | house prices do not respond to the output gap either — declared a **BK exception** ("closes a ph_gap→ih→yhat→dln_ph loop that would break BK once `b_ph_ih` is live"). A structural zero imposed for numerical, not economic, reasons — the one class of zero a dd/PF port might legitimately revisit, since PF has no BK condition. |
| **`delta_food_pcom = 0`, `delta_energy_pcom = 0`** | food/energy CPI targets (`:3296`, `:3308`; the `pcom` legs at `:3300`, `:3312`) | the CPI's **food and energy** components — the two the twin ported at §1.-273 — have **zero commodity-price loading** at `w_cpi_food = 0.17` and `w_cpi_energy = 0.07`, i.e. 24% of the CPI basket. In a model whose headline mechanism is the commodity/ToT channel. ⚠ `:3300` says *"delta_food_pcom SHIPS 0: see the parameter block"* — but the parameter block (`:4062-4063`) is a **bare assignment with no rationale at all**, so the pointer dangles. Note the *tradeables* split does carry one (`delta_trad_pcom = 0.15`, `:4065`), so this is an inconsistency inside the price block, not a blanket decision. **SEVERITY: MEDIUM**, and directly relevant to §1.-272's finding that the whole certified `pi_au` spike is food + energy. |
| **`a_ih_i = a_ih_pi = a_ih_u = 0`; `a_n_i = a_n_pi = a_n_u = 0`; `a_c_u = 0`** | PAC targets | the dwelling-investment, employment and consumption **targets** carry no rate, inflation or unemployment forcing. This is the structural reason the frozen h-vectors transmit so little (§1.-59 A5's "1.9× and 7q late"). Mostly superseded for employment by `kappa_pac_n` (§1.6). |

### 3.7 `[unverified]` / `calibrated-untested` markers in the `.mod`

`grep -niE "\[unverified\]|calibrated-untested|unadjudicated|PLACEHOLDER|FIXME|TODO"` over
`au_pac.mod` returns **no live `[unverified]` markers**. What it does return:

- `phi_g = 0; // … was -0.1 calibrated-untested` (`:1475`) — historical, the item is closed.
- `// dwelling-services VA (reporting): ln_QN_dw + (placeholder) yhat_dw_gap` (`:2542`).
- `var eps_prop; stderr 0.015; // (fraction class; placeholder)` and
  `var eps_fw; stderr 0.020; // (fraction class; placeholder)` (`:4231-4232`) — **two shock sizes
  are placeholders**, and both feed household income/wealth. They matter for the C18 uncertainty
  fan, not for the IRFs. **SEVERITY: LOW.** Recommendation: calibrate to the measured std of the
  ABS series the same way `eps_wdr` was (`AU_PAC_MODEL_RATIONALE.md:7645-7652` is the template).
- Fifteen `verbatim` markers in the deflator block (`:1423-1456`) — these are *estimated* AU
  coefficients carried across from a satellite, not foreign values; `:1423-1424` explicitly flags
  that the old "reporting-only → bit-identical" justification for them **"is now false"**.

### 3.8 Sign conventions of every FX / ToT term

Audited term by term against the convention **`s_gap < 0` = appreciation** (`au_pac.mod:2878` and
the symmetric `:2894`). All six legs are correctly signed. `[stated]`

| term | live value | sign check |
|---|---|---|
| `− alpha_s_uip * pv_i_uip` | 0.0185 | AU tightening ⇒ `pv_i_uip` > 0 ⇒ `s_gap` ↓ = **appreciation** ✔ |
| `+ alpha_s_pi * (pi_au_gap − pi_us_gap)` | 0.01 | AU inflation above US ⇒ depreciation ✔ (PPP) |
| `− beta_s_tot * pcom_gap` | 0.0003 | ToT gain ⇒ appreciation ✔ (closed item; magnitude not re-litigated) |
| `− alpha_s_rlong * (real-long differential)` | 0.02 | AU real long rate above US ⇒ appreciation ✔ |
| `− (1−rho_s) * alpha_s_nfa * (nfa_gdp(-1) − nfa_bar(-1))` | 0.000844 | net creditor ⇒ appreciation ✔ |
| `+ gamma_x * ((pcm_aud_level − pQ_level_nm_cyc)/100)` in `ln_x_eq` | 0.3928 | foreign price in AUD up ⇒ exports up ✔ |
| `+ alpha_prop_com * (pcom_level(-1)/100)` in `prop_H_real_gap` | 0.01 | windfall ⇒ dividends up ✔ |
| `+ alpha_pQm*(dln_pcom + Δe_level + eps_tot_perm)` in `pi_Q_m` (`:2455`) | — | permanent ToT ⇒ mining VA deflator up ✔ |

The live pins confirm the convention end to end: `10% eps_pcom: s_gap IMPACT elasticity −0.000738
pp/pp (s_gap<0 = appreciation) [SIGN OK]` (`CURRENT_IRF_PINS.txt:33`). **No sign defect found.**

⚠ **One latent sign/algebra defect, dormant.** See N3 — the `COMFX == 1` sub-branch inside the
*forward* `s_gap` branch (`:2896`) is stale after the §1.-60 symmetric-FX repair.

### 3.9 The belief-VAR insulation — consequences for the regime fan

Design choice, closed, **not re-litigated here**. Its consequences, stated:

1. **The regime fan is delivered by the FX/trade channel, not by financing costs.**
   Live: `ln_Q` troughs VAR **−0.6359** | HYBRID **−0.7006** (+10.2% deeper) | MCE **−0.5991**
   (−5.8%) (`CURRENT_IRF_PINS.txt:275-276`); `s_gap` VAR −1.320 | HYBRID −1.567 | MCE −1.750.
   The 10y is VAR **+0.2062** < HYBRID +0.2609 < MCE +0.2753. So the **backward** long rate is the
   *smallest*, not the largest. **ECB-BASE's mechanism is the opposite** (its backward 10y humps
   *above* the MCE one, so financial MCE *lowers* cumulative financing costs and dampens). AUSPAC
   now lands on **FR-BDF's side** of the family split — wp736 §6.2: *"forward-looking financial
   variables create an amplification effect"* — and after §1.-60 it lands there *for FR-BDF's
   reason* (the symmetric FX spec), which is a real improvement over §1.-57's accidental
   ECB match through a spec asymmetry. `[stated]`
2. **The fan is still compressed.** Spread 0.0992 pp = **15.6%** of the VAR trough, against ECB's
   33% and FR-BDF's 28%. The register (§1.-56) **demotes the depth ranking to informational** and
   rules only the component-sign + long-rate invariant, which holds in all three regimes. `[stated]`
3. **The insulation is what makes the frozen h-vectors possible**, and the frozen vectors are what
   §1.-59 A5 measured as "1.9× the R1-exact expectation and 7q late" — the Okun outlier, now closed
   by moving employment off the frozen vector (§1.-61). **The same argument applies to the four
   remaining frozen vectors** (`h_pac_c`, `h_pac_ib_m`, `h_pac_ib_nm`, `h_pac_ih`) and has not been
   made for them. `[inferred]`
4. **For the dd port this is the load-bearing design decision.** §1.-69's reconciliation ruling
   already records that the native dd expectation is **gap-blind by family design**, and that the
   frozen vectors' transmission content must ride `pac_target_info` composite targets or the twin
   mutes the forward monetary channel. Do not treat the insulation as a detail to be reproduced
   incidentally.

---

## 4. NEW FINDINGS

### N1 ⚠⚠ A comment in `au_pac.mod` asserts a live propagation path that is multiplied by zero

`au_pac.mod:3380`, on `tr_H_real_gap`:
> *"NB tr_H_real_gap also feeds ph_eq (beta_phy) — the tau_G leg reaches house prices too
> (expected propagation)."*

**`beta_phy = 0`** (`:2023`, "RETIRED: cyclical house-price LEVEL target not AU-identified"). The
path does not exist. Worse, the *same file* gets it right 176 lines earlier — `:3204` says
*"ph_eq inert (beta_phy/beta_phuc=0) → reverts to TREND"*. Two comments in one `.mod` contradict
each other about the same parameter. `[stated]`

**Why no guard caught it:** `check_structural_claims.py` (Check E) tests only *negative* liveness
claims — `CLAIM_RE` at `dynare/aux/check_structural_claims.py:53-57` matches "feeds nothing",
"feeds no dynamics", "is reporting-only", "is read by nothing", "is never read". A **positive**
liveness claim ("X feeds Y") is outside its grammar entirely. CLAUDE.md's own framing —
*"a comment asserting X feeds nothing live is a falsifiable claim about the reference graph"* —
has an unguarded mirror image. `[stated]`

**SEVERITY: LOW** for the IRF, **MEDIUM** as a guard gap.
**RECOMMENDATION.** Delete the clause (or re-point it at `beta_phy`'s zero). Widen Check E with a
positive form: `<name> (also )?feeds <name>` fails if the parameter on the named path is zero.

### N2 ⚠⚠ A second false liveness comment — and this one names the wrong consumers entirely

`au_pac.mod:2951`, on `rev_res_gap`:
> *"Feeds ONLY gov_debt_res (:3700), a terminal accumulator that nothing reads — so this is
> reporting in substance, but it is NOT tagged report-only."*

`rev_res_gap` in fact feeds **three** live objects besides `gov_debt_res`:
`b_G` (`:3248`, `+ rev_res_gap/100`), `w_G_res` (`:3267`), and `tau_G_res` (`:3272`). Via
`b_G → w_G → tau_G → tr_H_real_gap → c_hat`, a commodity windfall reaches household consumption
through a five-hop fiscal chain. The cited line number `:3700` is also stale (`gov_debt_res` is at
`:2953`). `[stated]`

**Nuance, stated honestly:** the *economic* intent — commodity windfalls stay non-recycled — **is**
honoured, by the `−tau_G_res(-1)` linear-superposition twin inside `tr_H_real_gap` (`:3380`). So
the household leg is netted out exactly. The comment's **literal claim about the reference graph
is still false**, and `b_G`/`w_G` are live dynamic states regardless of the netting.

**Why no guard caught it:** "Feeds ONLY X" is not in `CLAIM_RE`'s alternation, and "reporting in
substance" is not `PAREN_CLAIM_RE`'s `(report-only)`. Check E reports
`claims checked: 7   unparseable (not judged): 4` — this comment is not even among the four; it is
simply invisible to both regexes. `[stated]`

**SEVERITY: MEDIUM.** A porter reading `:2951` would conclude the resource-fiscal flow is
decorative and drop it, silently deleting a live fiscal channel.
**RECOMMENDATION.** Correct the comment (name all four consumers, fix the line number, state the
superposition netting as the reason the *household* effect is nil). Add `feeds ONLY` and
`reporting in substance` to Check E's grammar.

### N3 ⚠ A stale, now-wrong `COMFX` branch left behind by the §1.-60 symmetric-FX repair

`au_pac.mod:2896`, inside the **forward** (`PVMODE_iuip == 1`) `s_gap` branch:
```
    - rp_com   // COMFX commodity-news wedge (undifferenced: this branch carries no rho_s*s_gap(-1) term)
```
The comment's premise was true before §1.-60. **§1.-60 restored `rho_s*s_gap(-1)` to exactly this
branch** (`:2894` is now form-identical to `:2878`). So the justification for leaving `rp_com`
undifferenced is gone: with `rho_s` present, an undifferenced `−rp_com` **is** re-accumulated at
`rho_s`, unlike the backward branch's quasi-differenced `−(rp_com − rho_s*rp_com(-1))` whose
documented net contribution is exactly `−rp_com(t)`. The two branches now treat the same wedge
differently for no reason. `[stated]`

Dormant in production (`COMFX = 0` by default, `:31-33`, "ruled dead, K6"), so no live number moves.
**SEVERITY: LOW live, MEDIUM as a port hazard** — a dd port that enables the commodity-news channel
inherits an asymmetry that was an artefact of a repair, not a decision.
**RECOMMENDATION.** Quasi-difference the forward branch too, or delete the branch. Comment-only fix
is not enough here — the maths is now inconsistent between two branches that §1.-60 deliberately
made form-identical.

### N4 ⚠ The `b_ECM_pc` justification comment is truncated mid-sentence

`au_pac.mod:3953` reads, in full:
```
b_ECM_pc     =  0.0300;  // CALIBRATED-DISCLOSED. Was 0.0888 [superseded]. THIS IS THE ONE NUMBER IN
```
The next line is `gamma_oil`. The sentence ends on the preposition. The full text —
*"THIS IS THE ONE NUMBER IN [the price block] THAT IS NOT AN ESTIMATE, and the reasoning is on the
record because the alternative readings are all defensible"* — survives only in
`AU_PAC_MODEL_RATIONALE.md:5910-5911`. So the single most load-bearing calibrated number in the
price block carries an **incomplete justification in the instrument itself**, which is the exact
failure class §1.-270 named ("a stale justification living in the INSTRUMENT, where no prose sweep
reaches it"). `[stated]`
**SEVERITY: LOW** numerically, **MEDIUM** for a port that reads the `.mod` as its source of truth.
**RECOMMENDATION.** Restore the sentence, with the `:5906-5940` cross-reference and — this is the
part that matters — the **0.035 sign-flip cliff** (§3.3), which is nowhere in the `.mod`.

### N5 Check J carries a stale verdict line

`python3 dynare/aux/check_zero_loaded.py` PASSes but prints:
```
  + pibar_au: no longer weightless -- verdict line is stale, remove it
```
i.e. `zero_loaded_verdicts.txt` describes a state that is no longer weightless. Harmless, but it is
the ratchet-decay pattern the register itself built **Check Q** for (§1.-245/-246: *"Check Z's pin
DECAYED AGAIN — 9 of 20 notes described a leg the model no longer had"*). **SEVERITY: LOW.**
**RECOMMENDATION.** Remove the line; it costs nothing and a ratchet with dead entries trains
readers to skim it.

### N6 The pin file cannot answer the regime-nominal question it exists to guard

`pi_w` appears **once** in all 283 lines of `CURRENT_IRF_PINS.txt` (line 18, REGIME=0). The
HYBRID (`:122-`) and full-MCE (`:198-`) monetary sections carry `ln_Q`, `u_gap`, `u_meas_rep`,
`s_gap` and the FX two-phase ratio — **and no inflation rows at all**. The finding that produced
§2.3 of the ECB comparison (MCE doubling the nominal response) was closed at §1.-60 on evidence
that is **not in the pin file**, so **Check P cannot guard it** and the next reader cannot verify
it without a MATLAB run. `[stated]` This is the same shape as Check P's own documented origin (a
whole regime table a vintage behind under a note claiming it was read from the pin file).
**SEVERITY: MEDIUM.**
**RECOMMENDATION.** Add `pi_au` / `pi_w` / `piQ` / `pi_c` peak rows to the R1 and R2 monetary
sections of `repin_irf.m`, and add a Check P registry claim for the R1/R0 `pi_w` ratio.

### N7 `w_COE` / `w_LB_firms` / `w_BBB` have no provenance of any kind

Recorded above at §2.8; repeated here because it is genuinely **new** — the `SYNTHESIS` claim was
"France verbatim", and the truth is weaker and worse: `w_LB_firms` and `w_BBB` appear **zero**
times in the 8266-line rationale document, and `w_COE` once, incidentally. These weights carry
~80% of the calibrated share of the 10y→WACC pass-through that §1.4 identifies as the largest
remaining magnitude gap. `[assumed-absent]` **SEVERITY: MEDIUM.**

### N8 Two shock standard deviations are declared placeholders

`au_pac.mod:4231-4232`: `eps_prop` (household property income) at `stderr 0.015` and `eps_fw`
(financial wealth) at `stderr 0.020`, both commented `// … placeholder`. They do not affect IRFs
(which are unit-shock scaled) but they do affect the **C18 uncertainty fan** and any variance
decomposition. `[stated]` **SEVERITY: LOW.**
**RECOMMENDATION.** Calibrate to measured ABS std, following the `eps_wdr` precedent
(`AU_PAC_MODEL_RATIONALE.md:7645-7652`), which found a 5× under-scaling on that shock.

---

## 5. Ranked top-10 — what a dd-form port should NOT copy verbatim

Ranked by (severity for a class-conformant IRF) × (probability a faithful port reproduces it
silently).

| # | Item | Where | Why it must not be copied blind |
|---|---|---|---|
| **1** | **`omega_pibar = 0.30` + `alpha_i = 0.3001` + a Fisher-less `ibar`** ⇒ **long-run policy response to inflation = 0.210** | `:1186`, `:1172`, `:2329`, `:2291`, `:2335` | The Taylor principle fails twice over. Invisible in REGIME=0 (backward, no BK condition); **fatal under perfect foresight**, which is how the twin and the whole family solve MCE. The twin has already had to override it. §1.10 / §3.2. **Decide it in production, don't diverge in the twin.** |
| **2** | **The long rate has no domestic cyclical channel** — `beta1_tp = 0`, `chi_i10y_u = 0`, `chi_i10y_pv = 0` | `:1266`, `:1329`, `:1331`, `:2819`, `:2835` | Each zero is individually ruled; the **joint** state has never been adjudicated and no guard can see it. It removes ECB-BASE's entire term-premium mechanism, and it is the upstream cause of #3. §1.3. |
| **3** | **The 10y → WACC → `uc_k` chain is 5.6× ECB while the policy-rate chain is 1.00× ECB** | `:1269-1271`, `:1775-1777`, `rKB_hat` | Largest unexplained magnitude gap in the whole comparison, and 80% of the pass-through rests on **three weights with no provenance at all** (N7). Reproducing it hard-wires a term-premium shock 5.6× too potent. §1.4 / §2.8. |
| **4** | **`gamma_w = 0`** — the wage Phillips curve has no CPI-indexation term | `pi_w`, `:2705` | The wage–price loop runs *only* through `pibar_au`, i.e. through #1. Every family member has an indexation term. This is the second blade of the PF drift the twin measured. §3.6. |
| **5** | **The `_star` accumulator contract violation** (`dln_ib_star_bar` carries `−sigma_nm*Δ rKB_hat`) | §1.-63, scoped not implemented | `ln_IB` reports the user-cost channel **twice**; it also puts `share_E_sum_nom` 0.35pp of GDP off against a 1e-4 `sd_gap`. Free to fix in a new build, pin-moving in production. **Fix it in the port.** §3.5. |
| **6** | **`b_ECM_pc = 0.0300` and the undocumented sign-flip cliff at ~0.035** | `:3063`, `:3953` | The value is right and thoroughly ruled; the **cliff is not in the `.mod`** (N4), and the twin scores legs by peak-and-quarter — the exact statistic the cliff flips. A port "correcting" it toward FR-BDF's 0.05 would silently invert a reported sign. §3.3. |
| **7** | **`alpha_tr_tauG = 0.40`, not the theory value 1.0** | `:3380`, rationale `:5768-5772` | At AU's `tau_G_ss = 0.065` the unit-alpha loop gain **explodes** — `check_bk_var` max\|eig\| = 1.0088, bisected. A port that "restores the theory value" (a natural instinct given the imposed-elasticity comment right beside it) breaks determinacy. §2.2. |
| **8** | **More than half of exports respond to nothing cyclical** — `w_x_res = 0.516` tied to `ln_QN_m`, plus `b_xres = 0` and `psi_qm = 0` | `:2960`, `:2282` | Three separate zeros that only add up to a structural statement when read together. Defensible for Australia, unlike every reference model, and never stated in one place. §1.12. |
| **9** | **`ph_eq` is entirely inert as a cyclical target** (`beta_phy = beta_phuc = beta_rent_ph = 0`), plus `alpha_ph_y = 0` imposed **for BK reasons** | `:3435`, `:3204`, `:2023` | AU house prices revert to a pure trend and never see income. `alpha_ph_y = 0` is the one structural zero imposed for a **numerical** constraint the dd/PF port does not have — so the port should re-test it rather than inherit it. §3.6. |
| **10** | **Two false liveness comments and one stale branch** — `beta_phy` (N1), `rev_res_gap` (N2), the forward `COMFX` wedge (N3) | `:3380`, `:2951`, `:2896` | All three are exactly the "faithful port reproduces a mistake" case: a porter reading the `.mod` as truth would wire a dead path (N1), delete a live one (N2), and inherit a repair artefact (N3). Check E's grammar cannot see any of them. |

**Honourable mentions — copy these deliberately, they are right and non-obvious.**
`kappa_pac_n` over the frozen `h_pac_n_nm` (§1.6 — the port structurally improves here);
`alpha_c_r = 0` (ECB-(RE)BASE's device (B), *"no explicit real-interest-rate Euler channel →
no forward guidance puzzle"*, WP2965 p.20 — closed, and the reason full MCE is bounded at all);
`phi_g = 0` with `alpha_tauG_y = 0.05` **kept** (the asymmetry is the ruling, §3.1);
Ση = 1 across the income propensities (§2.3);
`omega_lh = 1` (§2.7 — data-supported, not merely institutional);
the AU fiscal steady-state vector from ABS (§2.5);
and the symmetric FX spec (§1.7/§3.9), which is what put the regime fan on a defensible mechanism.

---

## 6. Evidence ledger

- **Model state.** All parameter values from `model_facts.py` at `mod_sha1 81152876…` (FRESH).
  All equation cites verified by direct read of `dynare/au_pac.mod` at that sha.
- **IRF numbers.** `dynare/pins/CURRENT_IRF_PINS.txt`, 2026-08-20 vintage, ×4 where annualised.
  No IRF number in this document is quoted from prose.
- **Rulings.** `research/open project issues.md` §1.-56, §1.-59, §1.-60, §1.-61, §1.-63, §1.-64,
  §1.-69, §1.-245/-246, §1.-269..-274, and §5. §1.-48/-57/-58 exist only as references.
- **Guards run this session, all PASS:** `check_zero_loaded.py` (with one stale verdict line, N5),
  `check_structural_claims.py` (7 checked, 4 unparseable — and two false comments outside its
  grammar, N1/N2), `check_target_convention.py`, `check_satellite_fidelity.py`,
  `check_paper_irf.py` (30/30), `check_appendix_tables.py`, `check_paper_dims.py`.
- **No MATLAB was run. `dynare/` was not modified. Nothing was committed.**
