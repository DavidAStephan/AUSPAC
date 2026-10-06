<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- ladder row M3 (measurement, one probe, twin + production). Analyst (Opus) spec, filed by the orchestrator VERBATIM from the analyst's return; brief: the L34A REVERT ADDENDUM's "Pre-stage measurement owed — M3" + ledger row M3. Battery of record L34C: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | TOTALGAP 107 / INSIDE 18 | coverage 157/377. No battery (probe; mod_sha1 unchanged, no pin moves). -->
<!-- ORCHESTRATOR V1 (2026-09-05): PASS with one cite correction — the twin's exports lines in consumption_joint.mod are :2437 (AU_EXP_ECM), :2440 (AU_X_O), :2443 (AU_X_GAP), :2452 (AU_XDD); the analyst's ":2434" is AU_W_O (the wage target) and is struck. §6 note (a)'s "PERMANENT by §1.-245(7)" is [unverified] here — a note for a future 3.5 spec, not load-bearing for the probe. All other anchors grep-verified; no closed item re-opened; no ruling taken; PART (c)'s bridge visible on the variable; C1–C9 each able to fail. -->

# STAGE SPEC — LADDER ROW M3: THE eps_g EXPORTS/RER TRANSMISSION, TERM BY TERM
MEASUREMENT stage. One probe, production AND twin. No model change, no pin move, no battery, no ruling.

## §0 THE OBJECT

**What is measured.** The certified `eps_g/exports_pct` path (`csv/eps_g.csv` R0: −0.012037 @Q1, trough
−0.026857 @Q4, +0.001411 @Q10, trough −0.057784 @Q19, +0.030191 @Q33) against the twin's leg
(−0.0173240534 @Q3 argmax, **+0.00423206 @Q19**), decomposed into the terms each side's own equation writes.
Deliverable: **which term owns the sign**, and whether `s_bar`-class objects change it. [stated: brief §leg]

**PRODUCTION chain** (`dynare/au_pac.mod`, REGIME=0 linear IRF ⇒ every base is the steady state, all constants
and drifts drop out of the deviation; certified leg = `100*ln_x_level`, `make_shock_csvs.m:18,120`):
| leg | line | unit class | SS | on eps_g |
|---|---|---|---|---|
| `ln_x_level = ln_x_level(-1) + dln_x` | :2901 | FRACTION log-level, de-drifted | 0 | the leg |
| `dln_x` P1 `b0_x*x_gap(-1)` (0.3749) | :2967 | FRACTION/q | g_x | live |
| P2 `b1_x*(dln_x(-1)-g_x)` (0.0979) | :2967 | FRACTION/q | 0 | filter, not a source |
| P3 `b2_x*yhat_us` (0.0220) | :2967 | FRACTION | 0 | predicted ≡0 — ASSERT |
| P4 `b3_x*s_gap` (0.10) | :2967 | FRACTION (s_gap is FRACTION) | 0 | live |
| P5 `chi_xsup*w_x_res*eta_xm*(q_m_gap−q_m_gap(-1))` | :2967 | FRACTION | 0 | measure, may be ~0 |
| P6 `w_x_ag_val*dln_x_ag_use` (0.040509) | :2967 | FRACTION | 0 | measure, may be ~0 |
| P7 `−chi_xdd*xdd_absm/(mn_xres_c*w_x)` (÷0.1837655 ⇒ ×5.4417) | :2967,:3121 | FRACTION | 0 | live |
| P8 `eps_x` | :2967 | — | 0 | identically 0 — ASSERT |
`x_gap(-1) = ln_x_eq(-1) − ln_x_level(-1)` (:2964). `ln_x_eq` (:2961) splits FOUR ways: `(1−w_x_res−w_x_ag)*beta_x*ln_wdr`
(exogenous ⇒ ≡0 on eps_g, ASSERT), `w_x_res*ln_QN_m`, `w_x_ag*ln_Q_ag`, and the **competitiveness level**
`gamma_x*((pcm_aud_level − pQ_level_nm_cyc)/100)` — `gamma_x` 0.3928, PERCENT→FRACTION on a **visible /100**.
That level splits again: `pcm_aud_level = pcm_f_level + e_level` (:2648), `e_level` (:2622-2627) accumulates
`100*(s_gap−s_gap(-1))` **plus** `(s_bar−s_bar(-1))` **minus** `lambda_ppp*(pcm_aud_level(-1)−pQ_level_nm_cyc(-1)−s_bar(-1))`
(PPPANCHOR=1 at :38-39, `lambda_ppp`=0.0937) ⇒ e_level = 100*s_gap − lambda_ppp*Σ(competitiveness(-1) − s_bar(-1)) exactly.
`s_bar = −theta_rer_com*pcom_bar` and `pcom_bar` reads only `eps_tot_perm` ⇒ **s_bar ≡ 0 on eps_g** [inferred from
:2374/:2380; the probe ASSERTS it]. `xdd_absm` (:3121) splits SIX ways: c-net-of-rent, ib, ih, gc, gi, xoth.
`p_x_level`/deflators are not in this chain. [all rows stated from the pasted lines]

**TWIN chain** (`dd_twin/blocks/exports.mod` = `consumption_joint.mod:2437,2440,2443,2452`; leg =
`100*(log AU_X₁ − log AU_X₀)`, `shock_legs.m:43,77`; two NONLINEAR runs differenced ⇒ the launch-zero /
`au_pcom_norm` / ECM-zero-at-launch bases **all cancel in the difference** [stated: dl() is a difference]):
T1 `au_ecm_pac_x*AU_X_GAP(-1)` 0.3749 | T2 `au_x_pac_L1*(…(-1))` 0.0979 (filter) | T3 `au_x_us*AU_YHAT_US/100`
(AU_YHAT_US = au_lambda_q_us*AU_YHAT_US(-1)+res, :1996 ⇒ **≡0**, ASSERT) | T4 `au_x_fx*AU_S_GAP/100` 0.10, AU_S_GAP
PERCENT, visible /100 | T5 `au_x_qm_sr*diff(AU_QM_GAP)` (AU_QM_GAP reads AU_PCOM_L, AU_PCOM_BAR, AU_YHAT_US(-1),
:2449; `au_psi_qm`=0 dead in production too ⇒ predicted ≡0, ASSERT) | T6 `au_x_ag_val*AU_X_AG_USE` (:2713, farm-gap
driven ⇒ predicted ≡0, ASSERT) | T7 `−au_x_xdd*AU_XDD`, `au_x_xdd`=5.4417178415 = chi_xdd/(mn_xres_c*w_x), five
components `au_xdd_c/ib/ih/g/x` | T8 `res_AU_X` (same in both runs ⇒ cancels, ASSERT).
`AU_X_GAP = AU_X_O − log(AU_X)` (:2443/exports.mod:202); `AU_X_O` = const + `au_x_wdr_eff*AU_WDR_L` (exogenous ⇒ ≡0, ASSERT)
+ `au_w_x_res*(AU_QNM_CYC + AU_QM_TREND)` (AU_QM_TREND deterministic ⇒ 0 in the difference, `phase_attribution.m:637`)
+ **`gamma_x_w*AU_S_GAP`**, `gamma_x_w` = 0.003928 = gamma_x/100 — the SUBST, the bridge folded into the coefficient
and the OBJECT changed from a competitiveness LEVEL to a stationary FX gap (`coverage_map_pin.txt:158`) [stated].
`AU_S_BAR = (−au_theta_rer_com)*100*(AU_PCOM_BAR − au_pcom_norm)`, AU_PCOM_BAR reads only `res_AU_PCOM_BAR` (:2002)
⇒ **AU_S_BAR ≡ 0 on eps_g**, ASSERT. Twin RER leg = `AU_S_GAP + AU_S_BAR`, both PERCENT, no bridge (`shock_legs.m:86`).

**What M3 does NOT change.** No `.mod`, no parameter, no pin, no ledger row, no `equivalence_pin`; `mod_sha1`
stays `6d584195df63`; no battery is run (workflow §5 rule 5: PROBE/MEASURE takes no verifier read) [stated: brief STATE].
No estimation is opened, so **no OLS range and no data-regressor END date exist for this stage** [stated].
`dynare/` is compile-only. R14 is the principal's; the `AU_S_BAR` base on `au_pcom_norm` and the `pQ_level` SUBST
are closed items and are not re-opened here.

**Two views, and they can disagree.** (A) CONTEMPORANEOUS FLOW: each term's value in `dln_x` / `diff(log AU_X)` at a
quarter. (B) ACCUMULATED LEVEL: each **source** term fed alone through the equation's own closed-loop filter, all
other sources zeroed; by linearity of the ECM in (log X, dlog X) the contributions sum to the leg exactly. The
filter's homogeneous part — the `b0` pull-back on the own lagged level, the `b1` momentum, and the **own-`dln_x`
loading inside xdd** — is NOT a source and must not appear as a column. Production's own-x loading is
−chi_xdd/(mn_xres_c*w_x) × chi_xddx*mn_iad_xoth*w_x/(1 − chi_xddx*mn_iad_xoth*chi_xdd/mn_xres_c) ≈ **−0.0884**
(xdd_absm self-references through `dln_x_res_use`'s own −chi_xdd term, :2979); the twin's is
−au_x_xdd*au_xdd_x ≈ **−0.0812** (no self-reference). Both must be DERIVED in code from `M_.params` and PRINTED, never
typed. **View (B) answers "owns the sign of the level at Q19"; view (A) answers "owns the flow".** Report both.
[inferred: arithmetic from the compiled values in the brief; the probe recomputes]

## §1 THE CHANGE — the probe (no model edit anywhere)

Files created: `dd_twin/probes/m3_exports_decomp_probe.m`, `dd_twin/probes/run_m3_exports_decomp_probe.m`,
report `dd_twin/probes/m3_exports_decomp_report.txt`; prereg `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_M3_EXPORTS_DECOMP.md`.
Shape follows `m2_r8_channel_probe.m` exactly: root self-resolved, `allctrl` gate, per-control PASS flag,
terminal token `M3: MEASURED -- …` or `M3: FAIL -- …`. Every coefficient read from `M_.params` via `pval`, never typed.

**PART (a) PRODUCTION.** Compile `au_pac.mod -DREGIME=0 nograph` in `dynare/`; `assert_ss_resid`. Build the IRF with
`make_shock_csvs.m`'s **own** arithmetic (`:81-96`: `Y(iv,1)=dr.ghu*u; Y(iv,t)=dr.ghx*Y(sidx,t-1)`), normalise with
`:102` (`[~,q]=max(abs(Y(ln_G,1:40))); base=100*Y(ln_G,q)*w_gc; sc=1.00/base`) — argmax and `w_gc` recomputed, not
typed. Extract the P1–P8 terms, the four `ln_x_eq` components, the three competitiveness sub-terms
(`e_level`, `pcm_f_level`, `−pQ_level_nm_cyc`) and e_level's own two parts (the `100*s_gap` accumulation and the
`−lambda_ppp*Σ(comp(-1)−s_bar(-1))` anchor accumulation), and the six `xdd_absm` components. Emit view (A) and view (B).

**PART (b) TWIN.** C0 dbase pre-flight (`m1_prestage_probe.m:161-179` idiom, trap 63); `cd dd_twin/model`;
`dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')` — recompile the on-disk file, do NOT run the
block pipeline (`m1:117-138`). Re-assert the solver triple after the compile (`twin_baseline.m:70-72`; `dynare()`
resets `options_` on every compile). Baseline `T=200; [init,innov0,exon,last,bdesc]=twin_baseline(T);
sim0=simul_backward_model(init,T,innov0); rs=(last+1):(last+T)`. Run the eps_g arm through
`shock_defs('equivalence')` → `shock_run_arm` → `shock_base_of('g_gdp_pk',…)` with **shock_battery's two-pass
normalisation** (`:266-292`), never re-implemented. Compute each T1–T8 term on run 1 and on run 0 **separately from
their own simulated paths, then difference** — never linearise. Emit view (A) and view (B), with T7 split five ways
and T1 split into AU_X_O's components minus the own lagged level.

**PART (c) THE COUNTERFACTUAL COMPETITIVENESS TERM — REPORTED, NOT BUILT.** Compute
`(100*gamma_x_w) * ((AU_PCM_AUD_L − AU_PQ_NM_CYC)/100)` on the twin's own two runs, differenced — one parameter, one
variable, the `/100` **visible** on the variable, the PERCENT→FRACTION bridge explicit. Print it beside
`gamma_x_w*AU_S_GAP` at every printed quarter; print `100*gamma_x_w` beside production's `gamma_x` and assert equality
to 1e-12 (a cross-model parameter identity control, C7). Then propagate it through the twin's OWN ECM filter
(view B) holding all other sources at their measured values, and report the implied `exports_pct` level. **Mark it
PARTIAL-EQUILIBRIUM**: it holds the C/IB/IH/G/S paths fixed, so it is exact within the exports equation and an
approximation in general equilibrium; say so in the report line itself.

**PART (d) THE RER SIDE.** Production `s_gap` on eps_g decomposed into M2's six legs (`m2_r8_channel_probe.m:167-183`,
re-used verbatim) at Q17 (cert argmax) and at its own argmax; twin `AU_S_GAP` into its five (`:2110`) at Q26 and argmax;
`s_bar` and `AU_S_BAR` printed and asserted ≡0.

**PART (e) THE FX GAIN — the ordering number.** Feed a **sustained +1.00 PERCENT** `AU_S_GAP` path through the twin ECM
filter alone (all other sources zero) and report the implied `exports_pct` level at Q1, Q4, Q19, Q40 and its analytic
long-run value `gamma_x_w + (au_x_fx/100)/au_ecm_pac_x` adjusted for the own-x loading. This is the **maximum** any
row-3.3 change can move the exports leg, per percent of AU_S_GAP it moves. Repeat for production (`gamma_x/100` +
`b3_x` route) so the two gains are comparable.

Printed quarters (all parts): **Q1, Q2, Q3, Q4, Q6, Q8, Q10, Q12, Q15, Q17, Q19, Q20, Q26, Q33, Q40**, plus the
twin's own |leg| argmax over Q1..Q40 and the certified argmax (Q19 exports, Q17 RER).

## §2 PREDICTIONS (units = the report's: `exports_pct` = % of level; flows = %/q of the log level)

**P1.** Production Q1 level: the `w_gc*mn_iad_g` govt component of P7 = −(0.001234/0.1837655)*Δdln_g(Q1) =
−0.006715*0.0168428 = **−0.01131 %**, i.e. **94 % (band 85–100 %)** of the certified −0.012037. *What else:* any
other single xdd component of comparable size — separated by printing all six components at Q1. [inferred]
**P2.** Production Q19 level, view (B): the **competitiveness component of `ln_x_eq`** (the `gamma_x` route through
P1) is the largest single NEGATIVE contributor, share **40–110 %** of −0.057784; `b3_x*s_gap` (P4) second,
**10–60 %**; the **xdd block is POSITIVE (offsetting) at Q19, +10 to +60 %**, because `govt_consumption_pct` is
−1.530433 and falling at Q19 so `Δdln_g < 0`. *What else:* the same total arises with xdd ownership if `Δdln_g`
were still positive at Q19 — separated by printing the `dln_g` deviation path and its sign. [inferred]
**P3.** Within the competitiveness component, `−pQ_level_nm_cyc` plus the `−lambda_ppp*Σ(comp(-1))` anchor
accumulation own the Q15–Q19 trough; the `100*s_gap` part of `e_level` is **smaller in magnitude than the price
part at Q19** (band: price+anchor ≥ 55 % of the competitiveness component). *What else:* a large s_gap
excursion would give the same component total — separated because `s_gap`'s path is printed and the RER certificate
is only −0.115408 % at Q19. [inferred]
**P4.** Twin Q19 level (+0.00423206): the **AU_XDD block owns the sign**, share **≥ 70 %** and POSITIVE; the two FX
routes combined (T4 `au_x_fx` + `gamma_x_w` inside T1) are **< 25 %** in magnitude. *What else:* ECM overshoot from
the Q3 trough would look like this in a naive reading — it does not appear here because view (B) puts the `b0`
pull-back and the `b1` momentum in the FILTER, not in a column; that is the control that separates them. [inferred]
**P5.** Twin `au_x_fx` leg alone at Q19: |contribution| < **0.001 %** of level (AU_S_GAP ≈ −6.5e-4 % ⇒ flow
−6.5e-7 %/q). *What else:* nothing at this size but arithmetic error — C1's identity is what stands behind it. [inferred]
**P6.** PART (c): the counterfactual competitiveness term is **NEGATIVE at Q15–Q19 and at least 10× larger in
magnitude than `gamma_x_w*AU_S_GAP` at the same quarters**, and its view-(B) contribution moves the twin's Q19
level DOWN, TOWARD the certified −0.057784. *What else:* if `AU_PQ_NM_CYC` barely moves on eps_g the two terms
would be the same size — separated by printing `AU_PQ_NM_CYC` and `AU_E_L` paths in full. [inferred]
**P7.** PART (e): the twin's long-run exports gain per +1 % sustained `AU_S_GAP` is
≈ 0.003928 + 0.001/0.3749 ≈ **0.0066 in log = 0.66 %**, and production's is the SAME to within the e_level-vs-100*s_gap
wedge. **Therefore row 3.3's objects (`alpha_s_rlong`, `s_bar`) reach the exports leg ONLY through AU_S_GAP**, at
that gain — on eps_g, with AU_S_GAP ~1e-3 %, a bound of **~1e-3 % of exports level**, i.e. **< 25 % of the +0.00423
that has to be closed**. *What else:* a 3.3 change that moved AU_S_GAP by whole percentage points on eps_g would
break the bound — separated by reporting the bound **per percent**, so the joint spec can apply it to whatever
AU_S_GAP move 3.3 actually produces. [inferred — this is the number the adjudication conditioned on]
**P8.** Twin-vs-production at Q3 (−0.01732 vs −0.02659, 0.65×): the four **absent** xdd sub-terms
(`w_gi*mn_iad_ig`, `−s_crent*dln_k_dw_use`, `−w_x_res*dln_x_res_use`, `−w_x_ag_val*dln_x_ag_use`;
`coverage_map_pin.txt:163`) account for **< 30 %** of the gap; the rest is different C/IB/IH/G component paths.
*What else:* a coefficient mismatch — excluded by C7, which asserts the shared coefficients equal across models. [inferred]
**P9.** `mod_sha1` unchanged; no `equivalence_legs.csv` row moves; 0 of 145 legs move **because nothing is edited** —
this is byte-identical to a probe that silently failed to run, and the control that separates them is the report's
own reproduction controls C2/C3 (which cannot pass unless both models were actually simulated). [stated]
**P4b — the fragile pairs.** NOT OWED at M3: no model state changes, so no leg, label or `t1b_sign_ok` can move and
no clause-3 list is at risk. The joint spec re-lists `biphasic_legs.csv` pairs with lobe ratio ≥ 0.95 before it
builds. For the record, under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL)

- **C0 COMPILE/FLAGS.** `assert_ss_resid` PASS on production; flags read back **from the source text**: `REGIME==0`,
  `PPPANCHOR==1` (`au_pac.mod:38-39`), `chi_xdd==1`, `chi_xddx==1`, `chi_xsup==1` live in `M_.params`. Twin: dbase
  pre-flight (present sentinels, each last-non-NaN within one quarter of the latest), compile OK, dimension triple
  printed, solver triple re-asserted post-compile. FAILS if any flag differs.
- **C1 IDENTITY, PRODUCTION.** P1..P8 sum to `dln_x` at **every** quarter Q1..Q40 (not just the printed ones),
  `max|resid| < 1e-10` absolute; and the six components sum to `xdd_absm`, the four components sum to `ln_x_eq`,
  the three sub-terms sum to the competitiveness level, same wall. Also view (B): the summed contributions equal
  `100*ln_x_level` at every quarter to the same wall propagated through the filter.
- **C2 CERTIFICATE REPRODUCTION.** `100*Y(ln_x_level)`, `100*Y(s_gap)+Y(s_bar)`, `100*Y(ln_G)`, `100*Y(ln_Q)` vs
  `csv/eps_g.csv` regime 0, Q1..Q40: `max|diff| ≤ 1e-6` (the 6-decimal csv supports a half-ulp of 5e-7; the wall is
  one ulp). FAILS if the probe is not measuring the certified object.
- **C3 TWIN LEG REPRODUCTION.** `100*(log AU_X₁ − log AU_X₀)` equals `equivalence_legs.csv`'s twin values:
  −0.0173240534 @Q3 and +0.00423206 @Q19, to the twin's own reproducibility floor; achieved normalisation error
  `< 1 %` (`shock_battery.m:296`, rule P40 K3). FAILS if the arm is mis-normalised.
- **C4 IDENTITY, TWIN — DERIVED FLOOR, NOT TYPED.** T1..T8 sum to `diff(log AU_X)` at every quarter Q1..Q200,
  `max|resid| ≤ nfloor = max(2*K*options_.dynatol.f, 1e-12)` with **K computed in code** as Σ|coefficients| at the
  granularity of the split actually used (`phase_attribution.m:261-272`). ⚠ The ledger row's "1e-12" is the
  **production-side** (linear, exact) tolerance; an absolute 1e-12 on the twin is below the solver's own achievable
  accuracy and is the §1.-81 class error. The report states this in as many words. View (B)'s wall is C4's
  per-quarter residual **propagated through the same filter**, computed, not typed.
- **C5 SELF-TEST.** Drop the `au_xdd_g` component from the twin reconstruction and the `w_gc*mn_iad_g` component from
  production's: each identity must break at Q3/Q19 by **exactly** that component's own value at that quarter (to the
  respective floor). Proves C1/C4 are not tautologies. Repeat once for `au_x_fx`.
- **C6 ZERO ASSERTIONS (each able to fail).** `max|·|` over Q1..Q40 below the respective floor for: production
  `s_bar`, `eps_x`, `yhat_us`, `ln_wdr`; twin `AU_S_BAR`, `AU_PCOM_BAR`, `AU_WDR_L`, `AU_YHAT_US`, `AU_QM_GAP`,
  `AU_X_AG_USE`, `AU_PCM_F_L`, and `res_AU_X`/`res_AU_X_O` identical across runs. Any non-zero is a **finding, not a
  failure** — it is reported with its size and the affected term keeps its column; only a non-zero **left out of the
  decomposition** is a failure, which C1/C4 catch.
- **C7 CROSS-MODEL COEFFICIENT IDENTITY.** `100*gamma_x_w == gamma_x`, `au_ecm_pac_x == b0_x`, `au_x_pac_L1 == b1_x`,
  `au_x_fx == b3_x`, `au_x_xdd == chi_xdd/(mn_xres_c*w_x)`, `au_xdd_g == w_gc*mn_iad_g`, `au_xdd_c == w_c*mn_iad_cnr`,
  `au_xdd_ib == w_ib*mn_iad_ib`, `au_xdd_ih == w_ih*mn_iad_ih`, `au_xdd_x == chi_xddx*mn_iad_xoth*w_x`, each to 1e-9
  relative. FAILS if a twin coefficient has drifted from production's — which would make P8's attribution false.
- **C8 OWN-LOADING DERIVATION.** The two own-`dln_x` filter loadings are derived in code from `M_.params` and printed;
  view (B) must reproduce each side's path with them. A mis-derived loading FAILS C1/C4's view-(B) leg.
- **C9 SCOPE.** `git status` clean for `dynare/` and `dd_twin/` model files at the end; `mod_sha1` re-read and equal
  to `6d584195df63`; the probe writes only its own report. FAILS on any tracked model/pin edit.

## §4 KILL CLAUSES (a MEASUREMENT's clauses — the five landing clauses do not apply)

1. **Any control C0–C9 FAILS ⇒ STOP.** No number in the report may be read as a model fact, no adjudication is made
   off a broken decomposition, and the §6 table is not applied. The probe writes `M3: FAIL -- <control>`.
2. **An identity that does not reproduce its own left-hand side ⇒ the term table is mis-transcribed ⇒ STOP and
   diagnose.** Raising a floor without a diagnosis is forbidden (rule P43 K2).
3. **No ruling is taken here.** R14 is the principal's and M3 does not gate it. The `AU_S_BAR` base on
   `au_pcom_norm` and the `pQ_level` SUBST are closed items and are not re-opened, re-argued or re-measured.
4. **No model change.** If a question can only be answered by editing a `.mod`, the probe stops and the question is
   filed for the joint spec. Any tracked edit under `dynare/` or `dd_twin/` (C9) voids the run.
5. **The five landing-stage clauses 1–5 are NOT engaged** (no leg moves, no PF host, no Check Z/H row, no pin).
   **The R8 block is neither in force nor emptied at M3** — only a register entry empties it, and M3 writes none.
   Comparator bands (class bands, RBA, event-study) are not consulted; nothing here is tuned toward anything.

## §6 DECISION TABLE — what the joint spec does with each outcome (the orchestrator applies this; the analyst does not decide it)

| # | measured (from P4/P6/P7) | consequence for the ONE joint stage |
|---|---|---|
| (i) | XDD-OWNED: twin Q19 xdd share ≥ 70 %, both FX routes < 25 %, and PART (e)'s per-percent gain × any plausible 3.3 AU_S_GAP move < the +0.00423 to be closed | **3.3 supplies no counterweight on exports.** Name **row 3.5 — the `ln_x_eq` competitiveness-level closure** (AU_X_O reads the competitiveness LEVEL in place of `gamma_x_w*AU_S_GAP`; both inputs already exist and are live: `AU_PCM_AUD_L` :2364 PORT, `AU_PQ_NM_CYC` :2352 SUBST) either **in** the joint stage or as its **own prior** stage. Argument for prior-and-alone: it moves a target that every exports/RER/imports leg reads, and a joint build cannot attribute a clause-3 flip to it. |
| (ii) | FX-OWNED: either FX route ≥ 50 % of the twin's Q19 level, or PART (e)'s gain × 3.3's AU_S_GAP move ≥ the gap | 3.3 suffices; the joint stage runs **3.1+3.2+3.3(+1.3)** as filed and 3.5 is not named. |
| (iii) | MIXED (neither band met, or the two views disagree — a term owns the flow and another owns the level) | The joint spec carries **both** and states which view it is judged on; 3.5 is filed as a named row but **deferred**, and the joint stage's exports predictions are written from PART (e)'s gain rather than from a sign expectation. |

**Notes a 3.5 spec must carry (not settled here).** (a) The closed `pQ_level | AU_PQ | SUBST` row is a **different
object** from `pQ_level_nm_cyc | AU_PQ_NM_CYC | SUBST` (`coverage_map_pin.txt:225` vs `:115`) — a 3.5 port touches the
latter, whose substitution is PERMANENT by §1.-245(7) [orchestrator: unverified at V1] and **disclosed**, not closed-and-untouchable [stated].
(b) 3.5 therefore buys **fidelity, not coverage**: `ln_x_eq | AU_X_O` (`:158`) stays SUBST because its new input is
SUBST — exactly PQ1's outcome. Predict no coverage move and say so before the build. (c) Grammar: the additive term
must be `<one parameter>*<one variable>` with the `/100` **visible on the variable**; folding the bridge into the
coefficient is the very defect `:158` records. That likely means one new named identity variable for
`AU_PCM_AUD_L − AU_PQ_NM_CYC` with its own history generated by its own law from the launch quarter (NaN before), one
derived coefficient (no product of two parameters in a `dyn_ols` fixed term), a substring-collision check of the new
name against the live parameter list **both ways**, and the new equation's name added to the block's cherrypick list
in the same edit. (d) `AU_X_O` sits at `consumption_joint.mod:2440` and `AU_PCM_AUD_L` at `:2364`, so the joint model
already orders prices before exports; whether the **block pipeline** does is a build question the 3.5 spec must verify
against `run_pilot` [inferred from line order only]. (e) 3.5 changes a target every exports/imports/RER leg reads —
its prereg must list the fragile pairs and the sign-licensed legs before it builds.
