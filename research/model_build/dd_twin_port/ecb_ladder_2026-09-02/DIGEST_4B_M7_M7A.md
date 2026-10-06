<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | numbers only, no verdict -->
# DIGEST — ladder row 4b-M7, tag M7A (certificate probe, no shipped file edited, no battery)

Spec: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M7_NATIVE_MCE_CERT.md`
Prereg (+3 instrument amendments, facts copied verbatim below): `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4B_M7_NATIVE_MCE_CERT.md`
Report of record (run 3): `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/mce_native_xcheck_report_M7A.txt`
Archived: `mce_native_xcheck_report_M7A_run2.txt` + `mce_native_xcheck_M7A_run{1,2,3}.log` (run1's own report file was not produced — the prereg's cp line for it targets a scratchpad path; only the scratchpad log `m7a_run1.log` exists, grepped below).

## (1) E1/E2 — anchor, alpha, C2

- Anchor `dwelling.mod:296` found once; scratch → `dd_twin/probes/mce_xcheck_dwelling_native.mod`.
- R2: `M_.pac.pac_ih.model_consistent_expectations` after `pac.initialize('pac_ih')` = **true** (native, no override — the R2 override call is a no-op, per the "after run 1" amendment).
- alpha (`M_.params(mce.alpha)`) = **[-0.7513000000, 0.2910000000]**; ec=0.5397000000, ar=0.2910000000, beta=0.9800000000.
- exact-A1 identity: A(1) = 1+alpha1+alpha2 = 0.5397000000 vs ec = 0.5397000000 : **true**.
- C2 two orderings: `M_.params(mce.alpha)` = [-0.7513000000000001, 0.291]; independent `flip(a2alpha([ec;ar]))` = [0.291, -0.7513000000000001]; bit-equal: **false**.
  - failVal token printed = **1.0423**. Recomputed independently: element-wise diff = [-1.0423, 1.0423]; **max(abs(diff)) = 1.0423** (matches the printed token exactly); **norm(diff) = 1.474034796061477** (does NOT match 1.0423). The printed 1.0423 is the max-abs-component / swap-magnitude, not the Euclidean norm of the ordering difference.
- cc (dd component `AU_IH_O` growth_neutrality_param_index) = **-0.0068778881**.
- Native generated text, verbatim:
  - dd (AU_IH_O): `-mce_alpha_pac_ih_1*(au_beta_discount_ih^1)*pe_ih_o(1)-mce_alpha_pac_ih_2*(au_beta_discount_ih^2)*pe_ih_o(2)+(1+mce_alpha_pac_ih_1+mce_alpha_pac_ih_2)*(diff(AU_IH_O)-(mce_alpha_pac_ih_2*au_beta_discount_ih^2)*diff(AU_IH_O(1)))`
  - dd GN correction: `pac_ih_component1_pac_growth_neutrality_correction*diff(AU_IH_O(-1))`
  - ll (AU_IH_HAT): `-mce_alpha_pac_ih_1*(au_beta_discount_ih^1)*pe_ih_hat(1)-mce_alpha_pac_ih_2*(au_beta_discount_ih^2)*pe_ih_hat(2)+(1+mce_alpha_pac_ih_1+mce_alpha_pac_ih_2)*(1+mce_alpha_pac_ih_1*au_beta_discount_ih^1+mce_alpha_pac_ih_2*au_beta_discount_ih^2)*AU_IH_HAT`

## (2) E3 transport

ec matches literal: **true**; ar matches literal: **true**; `au_beta_discount_ih == 0.98 (beta_pac)`: **true**.

## (3) E4 leg A

- C7: `dynatol.f=1.499e-07 x=1.000e-12 maxit=200` printed immediately before BOTH the no-shock and eps_i PF solves.
- No-shock re-solve reproduces setup path: max|d|=0.000e+00, relres=1.241e-15 : true. eps_i PF solve: relres=3.557e-10, converged=true.
- R6 settling: rho(full)=0.4568, rho(ar=0)=0.4511; rho^NPAD(full)=8.806e-69, rho^NPAD(ar=0)=7.135e-70 (NPAD=200).
- Arm table (both paths):
  | path | max\|ARM4-0\| | S1 | S2 | S3 | S4 | WEDGE |
  |---|---|---|---|---|---|---|
  | noshock | 6.325e-03 | 7.040e-05 | 1.502e-03 | 0.000e+00 | 1.157e-02 | 1.313e-02 |
  | epsi | 6.147e-03 | 7.040e-05 | 1.541e-03 | 0.000e+00 | 1.157e-02 | 1.312e-02 |
  FLOOR_A(k=8) = 2.555e-17; FLOOR_A(k=16) = 5.110e-17. Prediction 1 on both paths: **false**.
- C1 (negative control): perturbed max|ARM4(bad)-ARM0|: noshock 6.324e-03, epsi 6.147e-03, vs unperturbed 6.325e-03 / 6.147e-03.
  - Difference (perturbed − unperturbed): noshock = 6.324e-03 − 6.325e-03 = **-1.0e-06**; epsi = 6.147e-03 − 6.147e-03 = **0.0e+00** (both at the 4-sig-fig printing floor of the source report).
  - Ratio to FLOOR_A(16)=5.110e-17: noshock ≈ **-1.957e+10**; epsi = **0** (both figures reflect print-precision noise, not resolved sub-floor structure). C1 (control DOES fail prediction 1): **true**.
- C3 additivity (swept Q1..Q400, both paths): worst = [6.325e-03, 6.147e-03] vs FLOOR_A(16)=5.110e-17 : **false**.
- C4 common driving path: **true** (identical AU_IH_TARGET array object, no copy/perturb path exists).
- C6 tolerance rung: |residual at NPAD=200| − |at NPAD=400| worst = 0.000e+00 (< FLOOR_A(8)=2.555e-17) : **true**.
- Prediction 5: pf_termpe gOwn(AU_IH) = **0.5560 %/q**; predicted 0.557 %/q; within ±10%: **true**.
- S1/S2 shares vs pre-stated bands:
  - noshock: |S1|/|WEDGE| = **0.0054** (band [0.005,0.10]); |S2|/|WEDGE| = **0.1145** (band ≥0.50).
  - epsi: |S1|/|WEDGE| = **0.0054** (band [0.005,0.10]); |S2|/|WEDGE| = **0.1174** (band ≥0.50).

## (4) E5 leg B

- Z* (derived terminal pin) = **3.980394e-03**.
- C8: **1** text line differs (one logical equation, wrapped) : true; no `/100` or `*100` introduced : true.
- REFUSAL text verbatim: "Unable to perform assignment because the size of the left side is 377-by-402 and the size of the right side is 376-by-402."
- Compile-time joint scratch deleted from `dd_twin/model/`: **true**.
- "MCE variant (shipped, consumption_joint_mce) RECOMPILED so the working model is the shipped one."

## (5) C5 end

- 7 asserted-file hashes BEFORE→AFTER, all equal: `consumption_joint_mce.mod` 2dcf89807b48→2dcf89807b48; `consumption_joint.mod` 6d584195df63→6d584195df63; `dynare/au_pac.mod` 81152876c356→81152876c356; `dwelling.mod` b30ae9bd2b3a→b30ae9bd2b3a; `belief_core_decl.inc` a2e4e0e1fcf7→a2e4e0e1fcf7; `belief_core_vals.inc` fc57dc552764→fc57dc552764; `belief_core_eqns.inc` ff80c292d314→ff80c292d314.
- 18 further block `.mod` files DISCLOSED (not asserted, concurrent 4a-B3 build): all 18 unchanged (BEFORE=AFTER for each, e.g. `wages.mod` 50370d103f90→50370d103f90).
- `check_mce_form.py` exit=0 : **true**. Check MF: **PASS** (on-disk form fin-OFF matches declared form of record). S4 (row 4c-H1, hybrid form guard, additive): **PASS** — `consumption_joint_hyb.mod` on disk, S4a/S4b/S4c all PASS.

## (6) run-1 → run-2 → run-3 (what changed per control)

- **Run 1**: E1 appended `, model_consistent_expectations` to the `pac_model(...)` call → Dynare preprocessor error, verbatim (grepped from `m7a_run1.log`, the only surviving record of run 1): `ERROR: mce_xcheck_dwelling_native.mod: line 296, cols 96-124: syntax error, unexpected IDENTIFIER`. Failed before E2 completed.
- **Run 2** (`mce_native_xcheck_report_M7A_run2.txt` + `_run2.log`): E1 fixed — anchor now omits `auxiliary_model_name` (`pac_model(discount=..., model_name=pac_ih)`); R2 confirms `model_consistent_expectations=true` natively. alpha compiled = **[-0.9000000000, 0.1000000000]** on ec=0.2, ar=0.1 (block PLACEHOLDER values — E3 asserts fail: "matches literal: false" ×2 — leg-A numbers from run 2 are VOID). cc = 0.0553354513 (also on placeholders, void). Arm table computed on placeholders (max|ARM4-0| 1.867e-03/1.862e-03, WEDGE 3.040e-03/3.232e-03 — void). Aborted at E5: `mce_native_xcheck_probe: E5 edit changed line count` (probe line 505, `assert(numel(oldLines)==numel(newLines), ...)`) — the spliced equation was written on 3 physical lines vs the 1-line original. Token: `MCE NATIVE XCHECK PROBE (M7A): ABORTED`.
- **Run 3** (of record): E3 amended to transport the joint model's own literals (0.5397/0.291) before `pac.initialize`; matches literal now **true/true**. E5 amended to write the spliced equation as one line; C8 line-count assert passes. Full run completes: leg A predictions/controls as in (3); leg B reaches the PF solve stage and REFUSES on the 377×402 vs 376×402 array-size mismatch, disclosed per the pre-registered refusal path (§1 E5), not a kill. Token: `CONTROLS (C1..C8, E2/E3 asserts) all pass : false` / `MCE NATIVE XCHECK PROBE (M7A): MEASURED (wedge disclosed) -- FAIL on C2: 1.0423`.

## (7) git status / scratch-file location

`git status --short dd_twin/model dd_twin/blocks dd_twin/probes`:
```
 M dd_twin/model/build_joint_mce.m
?? dd_twin/probes/hybrid_exhibit_probe.m
?? dd_twin/probes/hybrid_exhibit_report.txt
?? dd_twin/probes/m4_prod_sgap_legs_probe.m
?? dd_twin/probes/m4_prod_sgap_legs_report.txt
?? dd_twin/probes/m4_twin_sgap_legs_probe.m
?? dd_twin/probes/mce_native_xcheck_probe.m
?? dd_twin/probes/mce_native_xcheck_report.txt
?? dd_twin/probes/mce_xcheck_dwelling_native.mod
?? dd_twin/probes/mce_xcheck_joint_native.mod
?? dd_twin/probes/run_hybrid_exhibit_probe.m
?? dd_twin/probes/run_m4_prod_sgap_legs_probe.m
?? dd_twin/probes/run_m4_twin_sgap_legs_probe.m
?? dd_twin/probes/run_mce_native_xcheck_probe.m
```
`dd_twin/model` shows only another coder's in-flight `build_joint_mce.m` (modified, not this stage's — per the prereg BEFORE-triple note); no scratch entry under `dd_twin/model`. `dd_twin/blocks` shows nothing (clean) — **confirmed**: neither `mce_xcheck_dwelling_native.mod` nor `mce_xcheck_joint_native.mod` appears under `dd_twin/blocks/` or `dd_twin/model/`; both are untracked artefacts of record solely under `dd_twin/probes/`.

## (8) RUN-4 ADDENDUM (report of record now run 4)

Report of record: `mce_native_xcheck_report_M7A.txt` (run 4, stamp 2026-09-06 07:14:34). Run 3
archived as `mce_native_xcheck_report_M7A_run3.txt`; log `mce_native_xcheck_M7A_run4.log`.

**PREREG's "INSTRUMENT AMENDMENTS after run 3" — five items, quoted verbatim** (`PREREG_4B_M7_NATIVE_MCE_CERT.md:170-197`):
1. "`bwdHand` index fix (`:746-763`). Minimal change: `PE(t) = (1-ec)*beta*PE(t+1) + ec*dY(t);` (was `dY(t+1)`), `dY` built exactly as before (one leading point, `dY(1) = y(1)-y0 = Delta y_1`). Index-convention comment added on all three arms: `bwdDD` (`:708-712`, TWO leading points, `dY(k)=Delta y_{k-1}`, `dTr(k)=Delta trend_{k-1}` — re-checked and found CONSISTENT, no change), `bwdLL` (`:734-735`, levels only, no dY), `bwdHand` (`:748-752`, ONE leading point, `dY(k)=Delta y_k`, FIXED)."
2. "New control C-P (`:344-390`), inserted between E3 and E4, gating leg A. A synthetic `Delta y == 0` except a single unit pulse `Delta y_{40} = 1` on `N=120` points (`y0=0`, `trend=0`) is run through both `bwdHand(y,y0,ec,beta,Npad)` and `bwdDD(y,y0,ec-1,0,beta,ec,0,trend,trend0,Npad)` at the run-3 `ecVal`/`betaVal` (read from `M_.params`, never typed); closed form `Z_t = ec*c^(t*-t)` for `t<=t*`, `c=(1-ec)*beta`, else `0`. Asserts `max|arm-closed| <=` a FLOOR_A-class floor scaled to the pulse's own magnitude, AND the peak-date argmax `== t*`, for BOTH arms (`okCP`). A second, disclosed-only, constant-drift synthetic (`Delta y == g = 0.01`, closed form `Z == ec*g/(1-c)`) is run through both the fixed `bwdHand` and an inline replica of the PRE-FIX (run-3) index, printed side by side to show both pass — the 'seen-to-pass-anyway' case named in the adjudication, disclosed not gating. `legA_unadjudicable = ~okCP` is carried through to leg A and the token; C-P failing does not suppress leg A's numbers."
3. "C1 rescale (`:493-513`). `alpha1` perturbed by a RELATIVE 10% (`(ecVal-1)*(1+0.10)`, was `*(1+1e-4)`) in ARM4; asserts `c1worst > 1e3 * baselineResidP1` (the post-fix, floor-level prediction-1 residual, captured right after the P1 loop at `:462`), both numbers printed. R5's header note (`:78-88`) amended `[superseded in part]`, not deleted."
4. "C3 relabelled (`:519-531`), the computation kept: report line now `\"C3 (conditional on P1: an identity restatement of ARM4-ARM0 -- carries no independent evidence)\"`, with a follow-up line naming it `ADJUDICATED ... classed a SPEC ERROR, not scored`. It no longer feeds `allctrl` or `failId` (both lines removed)."
5. "Token (`:684-698`): forms unchanged; a `legAtag` is computed once (`' LEG A UNADJUDICABLE (C-P FAIL)'` when `legA_unadjudicable`, else `''`) and appended to both the CERTIFIED and the MEASURED verdict lines."

**C-P** (report lines 40-46): closed form `Z_t = ec*c^(t*-t)`, `t*=40`, `c=(1-ec)*beta=0.451094`. `bwdHand`: max|arm-closed|=**1.388e-17**, peak date=**40** (pred 40). `bwdDD`: max|arm-closed|=**1.388e-17**, peak date=**40** (pred 40). `FLOOR_A(16, pulse-scaled)=3.236e-15`. C-P (both arms at floor AND peak date correct): **true**.
Drift case (disclosed, not gating; report line 46): closed=9.832285e-03; **fixed-index max|.-closed|=5.397e-03**; **PRE-FIX-index max|.-closed|=1.128e-16** — "both pass, the seen-to-pass-anyway case" (as printed, no interpretation added here).

**Arm table** (report lines 56-59): `max|ARM4-0|` = **0.000e+00** noshock, **0.000e+00** epsi (both paths, run 4) — vs run 3's 6.325e-03 / 6.147e-03. S1/S2/S3/S4/WEDGE unchanged from run 3 to every printed digit: noshock S1=7.040e-05, S2=1.502e-03, S3=0.000e+00, S4=1.157e-02, WEDGE=1.313e-02; epsi S1=7.040e-05, S2=1.541e-03, S3=0.000e+00, S4=1.157e-02, WEDGE=1.312e-02. FLOOR_A(k=8)=2.555e-17, FLOOR_A(k=16)=5.110e-17 unchanged. Prediction 1 on both paths: **true** (was false in run 3).

**Prediction 1**: **TRUE** (report line 59).

**C1** (report lines 61-66, relative-10% perturbation, run-4 form): noshock max|ARM4(bad)-ARM0| = **7.780e-04** (baseline 0.000e+00); epsi max|ARM4(bad)-ARM0| = **7.473e-04** (baseline 0.000e+00). C1: baseline=0.000e+00; 1e3x baseline=0.000e+00; perturbed=7.780e-04; the negative control DOES fail prediction 1: **true**.

**C3** (report lines 68-70, relabelled): additivity worst = **[1.735e-18, 1.735e-18]** vs FLOOR_A(16)=5.110e-17 : **true** (was [6.325e-03, 6.147e-03] : false in run 3). Relabel line: "C3 (conditional on P1: an identity restatement of ARM4-ARM0 -- carries no independent evidence)" / "ADJUDICATED (ADJUDICATION_4B_M7_M7A.md sec (2)): classed a SPEC ERROR, not scored (does not set failId)".

**C4** (line 72-73): "ARM0/ARM4 read the identical AU_IH_TARGET array object on both paths (by construction — no copy/perturb path exists in this code) : **true**" — unchanged from run 3.

**C6** (line 75): "|Prediction-1 residual at NPAD=200| - |at NPAD=400| worst = **0.000e+00** (< FLOOR_A(8)=2.555e-17) : **true**" — unchanged from run 3.

**Prediction 5** (lines 77-78): pf_termpe gOwn(AU_IH) = **0.5560 %/q**; predicted 0.557 %/q; within ±10%: **true** — unchanged from run 3.

**Share ratios** (lines 80-81): noshock |S1|/|WEDGE| = **0.0054** (pred [0.005,0.10]); |S2|/|WEDGE| = **0.1145** (pred ≥0.50). epsi |S1|/|WEDGE| = **0.0054**; |S2|/|WEDGE| = **0.1174** — unchanged from run 3, every digit.

**Leg B REFUSED** (lines 87, 93), same text: "compile/solve error — LEG B REFUSED, disclosed: Unable to perform assignment because the size of the left side is 377-by-402 and the size of the right side is 376-by-402." — unchanged from run 3.

**C5 hashes** (lines 96-102, asserted): `consumption_joint_mce.mod` 2dcf89807b48→2dcf89807b48; `consumption_joint.mod` 6d584195df63→6d584195df63; `dynare/au_pac.mod` 81152876c356→81152876c356; `dwelling.mod` b30ae9bd2b3a→b30ae9bd2b3a; `belief_core_decl.inc` a2e4e0e1fcf7→a2e4e0e1fcf7; `belief_core_vals.inc` fc57dc552764→fc57dc552764; `belief_core_eqns.inc` ff80c292d314→ff80c292d314 — all **true**, unchanged from run 3. 18 disclosed block hashes all BEFORE=AFTER in both runs; one disclosed value itself changed run-3→run-4 (another coder's concurrent edit, not this probe's): `wages.mod` was 50370d103f90→50370d103f90 in run 3, is 5197d65547bb→5197d65547bb in run 4 (still BEFORE=AFTER within run 4).

**Token line, verbatim** (report line 143): "CONTROLS (C1..C8, E2/E3 asserts) all pass : **false**" / "MCE NATIVE XCHECK PROBE (M7A): MEASURED (wedge disclosed) -- **FAIL on C2: 1.0423**" — unchanged from run 3. C2's two orderings (line 21, unchanged): `M_.params(mce.alpha)` = [-0.7513000000000001, 0.291]; independent `flip(a2alpha([ec;ar]))` = [0.291, -0.7513000000000001].

**Run-3 → run-4 diff table, per control:**
| control | run 3 | run 4 | changed? |
|---|---|---|---|
| C-P | not present (run-3 had no C-P) | 1.388e-17 (both arms), peak 40/40, floor 3.236e-15, true | **new control** |
| prediction 1 | false (6.325e-03/6.147e-03 vs FLOOR_A) | true (0.000e+00/0.000e+00) | **changed** |
| C1 | 6.324e-03 / 6.147e-03 (abs 1e-4 perturbation) | 7.780e-04 / 7.473e-04 (rel 10% perturbation) | **changed (method + values)** |
| C2 | bit-equal false, FAIL 1.0423 | bit-equal false, FAIL 1.0423 | unchanged |
| C3 | worst [6.325e-03,6.147e-03], false | worst [1.735e-18,1.735e-18], true, relabelled/de-scored | **changed** |
| C4 | true | true | unchanged |
| C5 | all 7 asserted equal; 18 disclosed equal | all 7 asserted equal; 18 disclosed equal (wages.mod value itself moved between runs, BEFORE=AFTER intact both times) | unchanged (verdict) |
| C6 | 0.000e+00, true | 0.000e+00, true | unchanged |
| S1/S2/S3/S4/WEDGE (arm table) | as above | identical to run 3 | unchanged |
| Prediction 5 | 0.5560 %/q, true | 0.5560 %/q, true | unchanged |
| Share ratios | 0.0054/0.1145 (noshock), 0.0054/0.1174 (epsi) | identical | unchanged |
| Leg B refusal text | 377×402 vs 376×402 | 377×402 vs 376×402 | unchanged |
| Token | FAIL on C2: 1.0423 | FAIL on C2: 1.0423 | unchanged |

**`git status --short dd_twin/probes`:**
```
 M dd_twin/probes/brake_loop_probe.m
 M dd_twin/probes/brake_strength_probe.m
 M dd_twin/probes/fragility_probe.m
 M dd_twin/probes/pf_price_host_rate_probe.m
?? dd_twin/probes/hybrid_exhibit_report.txt
?? dd_twin/probes/mce_native_xcheck_probe.m
?? dd_twin/probes/mce_native_xcheck_report.txt
?? dd_twin/probes/mce_xcheck_dwelling_native.mod
?? dd_twin/probes/mce_xcheck_joint_native.mod
?? dd_twin/probes/run_mce_native_xcheck_probe.m
```
`dd_twin/blocks` and `dd_twin/model` each show nothing for these files under plain `git status`
(gitignored compile artefacts only: `dd_twin/blocks/+mce_xcheck_dwelling_native/`,
`dd_twin/blocks/mce_xcheck_dwelling_native.log` per `.gitignore:305,308`; parallel entries under
`dd_twin/model/` for the joint scratch) — confirmed by `ls`: `dd_twin/blocks/mce_xcheck_dwelling_native.mod`
and `dd_twin/model/mce_xcheck_joint_native.mod` do **not exist** on disk; both `.mod` scratch files
are present solely under `dd_twin/probes/`.
