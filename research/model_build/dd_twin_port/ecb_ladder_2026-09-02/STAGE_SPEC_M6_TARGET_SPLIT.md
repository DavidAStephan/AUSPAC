<!-- Filed by the orchestrator from the ladder-analyst's return, 2026-09-06 (the analyst has no Write tool); verbatim except the clause-3 substitution noted in §4.3 and the repo-head. V1 read pending. -->
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6bae1e1f (filed) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- twin object of record: dd_twin/model/consumption_joint.mod @ git hash-object 737d70bf9331ce2db74b1ced8e85d0b3292debca (post-L37C/L37D, 373 endo / 122 exo / 738 param) -->

# STAGE SPEC — ledger row M6 (MEASUREMENT, no model change). Tag M6A.
Ledger: `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md:67` (M6, OPEN). RECOMMENDED at register §1.-332
(`ADJUDICATION_M5_TWIN_CPI_M5A.md:86`, re-pointed by verifier-(b) ADDENDUM `:115`).

## §0 THE OBJECT

### 0.1 Why the split matters
M5 measured the twin's `AU_PI_C` fall on `eps_ustar`/`eps_pop_bar` and attributed it, at LEVEL 2, to the PAC **TARGET**
source (S @Q6 `-1.896e-01` of `-1.154e-01` = 164 %; L 148 %). It could **not** say which term of the target carries it.
The verifier-(b) addendum struck the "`AU_PQ_O` is inert" claim as FALSE and left the split **`[inferred]`, no share
quotable** (`ADJUDICATION_M5_TWIN_CPI_M5A.md:114`). The two candidate carriers are both labour-side but have **different
upstream owners**: `AU_PQ_O` is owned by `AU_W` (the wage LEVEL, via the wage host `consumption_joint.mod:2429`), while
`0.01*AU_PQ_HAT` is owned by `AU_U_GAP` and `AU_PIW_GAP` (the belief/aux gap law `:2273`). Row 3.8 is currently scoped on
`AU_U_GAP`; if `AU_PQ_O` owns the target, 3.8's object is wrong or secondary. M6 decides that, and nothing else.

### 0.2 The object, leg by leg — twin (production has no term-for-term counterpart; see 0.4)

| # | line | equation (verbatim shape) | unit class | base |
|---|---|---|---|---|
| A | `dd_twin/model/consumption_joint.mod:2261` | `diff(log(AU_PQ_NM)) = au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ_NM(-1))) + au_pq_pac_L1*diff(log(AU_PQ_NM(-1))) + pe_pq_o + gn*diff(AU_PQ_O(-1)) + au_pq_hat_tw*pe_pq_hat + AU_PIW_GAP*au_pq_ulc_sr/100 + au_pq_rer*AU_RER_PQ_GAP(-1) + au_pq_ygap_sr*AU_YHAT_NM_DEM + au_pq_uck_sr*diff(AU_RKB_GAP) + res_AU_PQ_NM` | FRACTION (log-diff/q); printed ×100 | ECM-zero-at-launch (dv, launch-zero) |
| B | `:2267` | `AU_PQ_TARGET = AU_PQ_O + AU_PQ_HAT*au_pq_hat_tw` | FRACTION (log level) | launch-zero in dv |
| C | `:2264` | `AU_PQ_O = res_AU_PQ_O + au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1))` | FRACTION (log level) | `au_price_tar_const = 5.4195089` drops in dv |
| D | `:2273` | `AU_PQ_HAT = au_pq_hat_rho*AU_PQ_HAT(-1) + AU_YHAT_NM(-1)*au_pq_hat_y + AU_I_GAP(-1)*au_pq_hat_i + AU_PI_GAP(-1)*au_pq_hat_pi + AU_U_GAP(-1)/100*au_pq_hat_u + AU_PIW_GAP(-1)*au_pq_hat_w + AU_TAU_GST_GAP(-1)*au_pq_hat_gst + res_b_pqhat` | PERCENT-ish aux index; scaled into B by `au_pq_hat_tw = 0.01` | launch-zero |
| E | `:2270` | `AU_PIW_GAP = res_AU_PIW_GAP + 100*(diff(log(AU_W)) - diff(AU_PROD_TR)) - AU_PIBAR` | PERCENT (`%/q`) | launch-zero |
| F | `:2429` | `diff(log(AU_W)) = ... + au_w_prod_sr*diff(AU_PROD_TR) - au_w_kappa*AU_PV_U/100 - au_w_rw_gap*diff(AU_RW_L(-1)) - AU_RW_L(-1)*au_ecm_pac_w + ...` | FRACTION | launch-zero |
| G | `:2438` | `AU_PV_U = (-0.002509161331)*AU_G_GAP(-1) - 0.000009974103*AU_S_GAP(-1)/100 + 0.000119938592*AU_S_GAP_LAG(-1)/100 - 0.016875699368*AU_YHAT_NM(-1) - 0.000238230171*AU_QM_GAP(-1) - 0.000363464884*AU_YHAT_NMK_GAP(-1) - 0.000580137262*AU_YHAT_DW_GAP(-1) + 0.001151323567*AU_I_GAP(-1) - 0.000092105146*AU_PI_GAP(-1) + 0.063269927274*AU_U_GAP(-1)/100 - 0.001616209902*AU_YHAT_US(-1)/100 - 0.000002229259*(AU_PI_M(-1)-au_pi_ss) - 0.000000694578*100*AU_DPCOM(-1)` | FRACTION (13 literal loadings, `au_pv_u` h-vector minted) | launch-zero |
| H | `:2255`, `:2258` | `pe_pq_o`, `pe_pq_hat` — the **two** frozen h-vector components (19 states each) | FRACTION | launch-zero |

**Visible bridges, all `[stated]` from the compiled text:** `AU_U_GAP` enters D as `AU_U_GAP(-1)/100` (PERCENT→FRACTION);
`AU_PIW_GAP` enters A as `AU_PIW_GAP*au_pq_ulc_sr/100`; `AU_PV_U` enters F as `-au_w_kappa*AU_PV_U/100`
(`au_w_kappa = 289.8781` ⇒ effective `-2.898781`); inside G, `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_U_GAP`, `AU_YHAT_US` each
carry their own `/100` and `AU_DPCOM` carries a `*100`. `AU_PQ_HAT` enters B and A with the **`au_pq_hat_tw = 0.01`**
scale, which is the "0.01·" of the row-M6 title — it is a **scale**, not a unit bridge.

**Steady states / bases:** every quantity is measured as a launch-zero deviation `dv(X) = X_shock − X_base` from a
`twin_baseline(200)` run; `au_price_tar_const`, `au_pi_ss = 0.625`, `au_piss_au` and every constant cancel in `dv`.
**No `(X − steady state)` print is permitted anywhere in this stage** — that idiom is the M5 defect at
`m5_twin_cpi_perm_report_M5A_L35B.txt:111` (double subtraction on an object that is already a deviation).

**Data regressors / OLS ranges:** M6 fits nothing and reads no data regressor. The `au_pv_u` and `h_pac_pq_*` literals in
G and H are frozen mint output; their vintages are **not** re-derived here.

### 0.3 Compiled values (read from the compiled twin, never typed into the probe)
`au_ecm_pac_pq = 0.2577` · `au_pq_pac_L1 = 0.3037` · `au_pq_ulc = 1` (imposed unit elasticity) · `au_pq_ulc_sr = 0.3488` ·
`au_pq_rer = 0.0067` · `au_pq_ygap_sr = -0.001303602058` · `au_pq_uck_sr = 0.001878` · `au_pq_hat_tw = 0.01` ·
`au_pq_hat_rho = 0.334` · `au_pq_hat_y = 0.043` · `au_pq_hat_i = -0.021` · `au_pq_hat_pi = 0.007` ·
`au_pq_hat_u = -0.021` · `au_pq_hat_w = 0.4367` · `au_pq_hat_gst = 0.05` · `gn (pac_pq_component1_..._correction) = 0.0116030442` ·
`au_w_kappa = 289.8781` (`consumption_joint.mod:1469-1571`) [stated].

### 0.4 Production's counterpart, and what is NOT the same
Production has **no `pQ_O`**: its PAC target is `piQ_hat` alone (`dynare/au_pac.mod:2120-2121`), entering
`pQ_level_nm` (`:2211`) as `b0_pQ*(piQ_hat(-1) - pQ_level_nm_cyc(-1))`, with the ULC LEVEL carried instead by
`gamma_ulc_nm*(dln_ulc - pibar_au)` as a **flow**. The twin's `AU_PQ_O` is therefore a **dd/PF-structure choice, not a
port of a production term** — M6 measures it, does not judge it. The `piQ_hat`↔`AU_PQ_HAT` port **is** term-for-term on
coefficients (`rho_pQ_aux = 0.334`, `a_pQ_y = 0.043`, `a_pQ_i = -0.021`, `a_pQ_pi = 0.007`, `a_pQ_u = -0.021`,
`a_pQ_w = 0.4367`, `a_pQ_GST = 0.05`, `au_pac.mod:3949-3961`, `:985`) with **two differences** [stated]:
(i) production loads `(yhat_nm_dem(-1)/w_qn_nm)*a_pQ_y` with `w_qn_nm = 0.5830`; the twin loads `AU_YHAT_NM(-1)*au_pq_hat_y`
— **no `/w_qn_nm` and a different object** (`yhat_nm_dem` vs `AU_YHAT_NM`); (ii) production's `u_gap` is FRACTION class so
`a_pQ_u` carries no bridge, the twin's `AU_U_GAP` is PERCENT so it carries `/100` — the two are consistent, and M6 must
**confirm** that, not assume it. Production's own h-vector `h_pac_pQ_nm_*` (`au_pac.mod:1034-1152`) is a **single**
component loading `piQ_hat(-1) = 0.03325`, `pi_w_gap(-1) = 0.05339`, `u_gap(-1) = 0.02496`, `yhat_nm(-1) = 0.07881`,
`s_gap(-1) = 0.00849`, `s_gap_lag(-1) = -0.01035`; the twin mints **two** (`pe_pq_o`, `pe_pq_hat`) because its target has
two parts. That structural difference is `[stated]` and is **not** what M6 decides.

### 0.5 What this stage does NOT change
No `.mod`, no parameter, no pin, no history, no `equivalence_legs.csv`, no `biphasic_legs.csv`, no mint file, no
`dd_twin/M6A.done`. The ruling that says so: M5's own precedent — a MEASUREMENT row lands as a measurement with
`C-M8 START==END` on the real repo's hash and reachable-path `git status` set (`ADJUDICATION_M5…:68`), verdict LAND.

### 0.6 PRE-STATED OUTCOMES (declared before the run)
Decided on the **RAW level** share at Q6, `share_O(q) = dv(AU_PQ_O)(q) / dv(AU_PQ_TARGET)(q)`, on **both** shocks:
- **OUTCOME U** — the ULC LEVEL owns it: `share_O ≥ 60 %` at Q6 on both shocks.
- **OUTCOME H** — the belief gap owns it: `1 − share_O ≥ 60 %` at Q6 on both shocks.
- **OUTCOME S** — split: neither ≥ 60 %, or the two shocks disagree.
Denominator guard: if `|dv(AU_PQ_TARGET)(q)| < 1e-6` the share prints `NaN` with `DECIDABLE=0`; a share is never
printed against a near-zero denominator.

**What each licenses (RECOMMENDATIONS to the principal; M6 rules nothing):**
- **U** ⇒ the carrier is `AU_W` at unit elasticity. Row **3.8** should be **re-scoped or re-titled** from "the twin's
  `AU_U_GAP`" to "the twin's wage LEVEL `AU_W` and its host's inputs (`AU_PV_U`, `AU_RW_L` ECM, `AU_PIBAR` anchor)",
  with `AU_U_GAP` entering only through `AU_PV_U`'s `/100` inside the host's own `/100` — a 1/10 000 double bridge.
- **H** ⇒ the carrier is `AU_PQ_HAT`. Row 3.8's object is right **only if** the `AU_U_GAP` leg outranks the
  `AU_PIW_GAP` leg in §2 P4; if it does not, 3.8 should be re-pointed at `AU_PIW_GAP` / the wage curve.
- **S** ⇒ 3.8 must carry both and cannot be scoped by M6 alone; say so and stop.
- **3.3b** is **not** unblocked by any outcome (still gated on R18, the principal's). M6 adds one datum: if the
  `AU_S_GAP(-1)/100` term of `AU_PV_U` is < 0.5 % of `Σ|terms|` at Q6/Q8, then **FX does not reach the CPI through the
  wage curve**, and 3.3b's CPI circularity runs only through `AU_PI_M`/`AU_RER_PQ_GAP`/the h-vector `s_gap` loadings.

## §1 THE PROBE

**No model change. No edit list.** The only new artefact is `dd_twin/probes/m6_twin_target_split_probe.m` (+ its runner
`dd_twin/probes/run_m6_twin_target_split_probe.m`), written fresh from the M5 probe's ARM-S idiom.

### 1.1 ONE ARM, and the L35B decision
**ONE arm, `ARM S`, on the SHIPPED twin, compiled in place, no edit** — `REAL_REPO = /Users/davidstephan/Documents/AUSPAC`,
`consumption_joint.mod` at hash `737d70bf9331ce2db74b1ced8e85d0b3292debca`. **The L35B scratch is NOT needed and MUST NOT
be built.** Decided here, with the reason: (a) the question is not Phase-3-specific — it asks which term of *today's*
target carries the trough, and row 3.8 will be built on the shipped twin; (b) ARM L carries the **pre-4a-B3 wage block**
and therefore **has no `AU_PV_U`** (`DIGEST_M5…:18`), so the one leg M6 owes could not be measured on it at all;
(c) a second Newton solve on a differing system buys a cross-build null with **no derived floor** (M5 §0(b)). Disclosure
carried into the digest: M6's numbers are **not** term-comparable with M5's ARM-L LEVEL-2 table; the comparator is M5's
**ARM S** column, and C-N1 reproduces it.

Shocks: `eps_ustar`, `eps_pop_bar`, PRIMARY arm only (`shock_defs('equivalence')`, `[S.primary]`), normalised by the M5
two-pass normaliser `cq_run_norm_arm` (K3 wall 1 %). `T = 200`, `HT = 200`.
Quarter grid `QS = [1 2 3 4 5 6 7 8 9 10 11 12 16 20 30 40 100 200]` — **contiguous Q4–Q12** as the ledger requires.

### 1.2 LEVEL-2b — the identity that IS the stage (derived floor)
For every `q` in `1..200`: `r2b(q) = dv(AU_PQ_TARGET)(q) − dv(AU_PQ_O)(q) − au_pq_hat_tw*dv(AU_PQ_HAT)(q)`.
`K_2b = 1 + 1 + au_pq_hat_tw = 2.01` ⇒ floor `2*K_2b*options_.dynatol.f = 4.020e-09`. PASS flag on
`max_{1..200} |r2b| ≤ floor`. Print the three series at every `QS` quarter plus `share_O` and `DECIDABLE`.

### 1.3 LEVEL-2c — per-source propagation of `dv(AU_PQ_O)`, the two inputs
`dv(AU_PQ_O)(q) = dv(res_AU_PQ_O)(q) + au_pq_ulc*( dvlogW(q−1) − dv(AU_PROD_TR)(q−1) )`, where
`dvlogW = log(s1{'AU_W'}(last:last+HT)) − log(sim0{'AU_W'}(last:last+HT))`.
⚠ **Trap, stated before the run:** `dvlogW` MUST be built from the two simulated LEVEL paths and only then logged and
lagged. `log(dv(AU_W))` and `dv(...)` of an already-logged series are different objects; this is M5's flow-vs-level
lesson (amendment #10: `m3_propagate_filter` returns the **STATE**, and the comparison object was wrong for nine runs)
transposed to a `log`. `K_2c = 1 + 2*au_pq_ulc = 3` ⇒ floor `6.000e-09`, PASS flag on `max_{1..200}`.
Print, per `QS` quarter, the **two inputs separately**: `wageIn(q) = au_pq_ulc*dvlogW(q−1)` and
`prodIn(q) = −au_pq_ulc*dv(AU_PROD_TR)(q−1)`, plus `dv(res_AU_PQ_O)(q)`, with their shares of `dv(AU_PQ_O)(q)`
under the same `DECIDABLE` guard.

### 1.4 LEVEL-2d — the [accounting] PACEXP of M5 turned into NAMED legs
`pe_pq_o` and `pe_pq_hat` are **compiled endogenous variables** (`:2255`, `:2258`), so they are readable by `dv()`.
Assert both readable; if either is not, print `LEVEL-2d NOT AVAILABLE` with `PASS=0` and fall back to M5's accounting
residual, **disclosed**. Identity for `q` in `1..200`:
`r2d(q) = f_PACEXP_M5(q) − [ dv(pe_pq_o)(q) + au_pq_hat_tw*dv(pe_pq_hat)(q) + gn*( dv(AU_PQ_O)(q−1) − dv(AU_PQ_O)(q−2) ) ]`
where `f_PACEXP_M5` is rebuilt exactly as `m5_twin_cpi_perm_probe.m:412-413`. `K_2d = 1 + au_pq_hat_tw + 2*|gn| = 1.03321`
⇒ floor `2.066e-09`, PASS flag. This makes the belief-vector channel of `AU_PQ_HAT` visible **twice** (ECM route
`0.2577 × 0.01`, expectation route `× 0.01`) instead of hiding in a residual.

### 1.5 LEVEL-2e — the TARGET source split in M5's own filtered units
`f_TARGET_O(q) = au_ecm_pac_pq*dv(AU_PQ_O)(q−1)`; `f_TARGET_HAT(q) = au_ecm_pac_pq*au_pq_hat_tw*dv(AU_PQ_HAT)(q−1)`.
Each propagated by `l2flow(m3_propagate_filter(f, au_ecm_pac_pq, au_pq_pac_L1, 1))` — the **identical** call M5 used
(`m5_twin_cpi_perm_probe.m:415`), `l2flow(y) = [y(1); diff(y)]`. By linearity their sum must equal M5's `pic2_TARGET`
to the LEVEL-2 floor: `K_pac = 0.2577+0.3037+0.3488+0.0067+0.0013036+0.001878+1 = 1.9200816` ⇒ floor **3.840e-09**
(the value M5 printed, `..._SHIPPED.txt:88`). PASS flag on `max_{1..200}|pic2_TARGET − (O + HAT)|`.
Print `100*pic2_TARGET_O` and `100*pic2_TARGET_HAT` beside `100*pic2_TARGET` at every `QS` quarter.
⚠ Ordering note, pre-stated: the filtered **flow** oscillates (M5's TARGET column runs `0, 0, −5.043e-02, −1.896e-01,
−5.528e-02, +3.148e-02` at Q1/Q2/Q4/Q6/Q8/Q10) because the filter's roots are complex at `b0 = 0.2577, b1 = 0.3037`.
The **verdict is taken on the RAW level (§1.2)**; the filtered split is reported for comparability with M5 only.

### 1.6 LEVEL-4 — the accounting decomposition of `dv(AU_PQ_HAT)`, coefficients keyed by NAME
Read the `AU_PQ_HAT` block from the compiled `consumption_joint.mod` by
`regexp(modTxt, "name='AU_PQ_HAT'\][\s\S]*?res_b_pqhat;", 'match','once')` (C-N7 prints it verbatim). For each of the six
named drivers `V ∈ {AU_YHAT_NM, AU_I_GAP, AU_PI_GAP, AU_U_GAP, AU_PIW_GAP, AU_TAU_GST_GAP}` recover the **parameter NAME
and the bridge** with
`\<V\>\(-1\)(?<br>/100)?\*(?<par>\w+)`, and the AR term with `(?<par>\w+)\*\<AU_PQ_HAT\>\(-1\)`. Values come from
`pval(par)` (exact `strcmp` on `M_.param_names`, `dd_twin/pval.m:8`) — **never typed, never inferred from the name**.
Forcings: `f_j(q) = coef_j * bridge_j * dv(V_j)(q−1)`, plus `f_res(q) = dv(res_b_pqhat)(q)`.
Propagation: `y_j = m3_propagate_filter(f_j, 1−au_pq_hat_rho, 0, 1)` — the `b0=1−rho, b1=0, denom=1` idiom whose own
self-test proves `y_t = rho*y_{t−1} + f_t` (`m5_twin_cpi_perm_probe.m:110-117`). **`AU_PQ_HAT` is a LEVEL/state, so NO
`l2flow` is applied here**; the comparison object is `dv(AU_PQ_HAT)` itself. Print that sentence in the report.
Identity: `r4(q) = dv(AU_PQ_HAT)(q) − [ au_pq_hat_rho*dv(AU_PQ_HAT)(q−1) + Σ_j f_j(q) + f_res(q) ]`,
`K_4 = 0.334+0.043+0.021+0.007+0.021/100+0.4367+0.05+1 = 1.891910` ⇒ floor **3.784e-09**.
Superposition: `r4s(q) = dv(AU_PQ_HAT)(q) − Σ_j y_j(q) − y_res(q)`, floor `K_4*2*dynatol.f/(1−au_pq_hat_rho) = 5.681e-09`
(M5 amendment #7's derivation: the identity residual carried forward geometrically through the AR — **derived, not tuned**).
Table at Q4…Q12: one row per quarter, one column per leg (`y_j`), plus `Σ`, `dv(AU_PQ_HAT)`, `r4`, `r4s`, and each leg's
share of `Σ_j |y_j|` (the AR carry excluded from that denominator and reported separately).

### 1.7 AU_PV_U — term by term at Q6/Q8, and the regex M5 could not write
**Why M5's regex failed** [stated]: it was `([+-]\s*[\d.]+)\s*\*\s*\(AU_S_GAP\(-1\)/100\)`
(`m5_twin_cpi_perm_probe.m:447`) — it demands a literal `(` immediately before `AU_S_GAP` and the `/100` **inside** the
parentheses. The compiled term is `-0.000009974103*AU_S_GAP(-1)/100` (`:2438`): no parentheses, bridge outside. Hence
`NaN` on every arm. **A second, unreported defect in the same print:** the companion regex `…\(?AU_U_GAP\(-1\)` (`:446`)
matched and returned `+0.063269927274` but **never captured the `/100`**, so the printed coefficient is 100× the
effective loading; any use of it without hand-applying the bridge is a 100× error.
**Corrected, per named variable `V`** (MATLAB `regexp`, run against the `AU_PV_U` block only):
```
(?<sgn1>[+-])?\s*\(?\s*(?<sgn2>[+-])?\s*(?<mag>\d+\.?\d*(?:[eE][+-]?\d+)?)\s*\)?\s*\*\s*(?<pre>100\s*\*\s*)?\(?\s*\<V\>\(-1\)(?<post>\s*/\s*100)?
```
effective coefficient `= sgn1*sgn2*mag * (100 if pre) * (0.01 if post)`, default sign `+`. This admits all three compiled
shapes: sign inside the parentheses (`(-0.002509161331)*AU_G_GAP(-1)`), bridge after the variable
(`…*AU_U_GAP(-1)/100`), and a leading `100*` (`…*100*AU_DPCOM(-1)`). Word boundaries `\<`/`\>` are mandatory so
`AU_S_GAP` never matches inside `AU_S_GAP_LAG` and `AU_I_GAP` never matches inside `AU_I_GAP_LAG`.
Thirteen terms expected: `AU_G_GAP, AU_S_GAP, AU_S_GAP_LAG, AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP,
AU_I_GAP, AU_PI_GAP, AU_U_GAP, AU_YHAT_US, AU_PI_M, AU_DPCOM`. Identity (the control that makes the regex falsifiable):
`rPVU(q) = dv(AU_PV_U)(q) − Σ_k coefEff_k * dv(V_k)(q−1)`, `K_pvu = Σ_k |coefEff_k| + 1 ≈ 1.022532` ⇒ floor **2.045e-09**,
`max_{1..200}`, PASS flag. Print at Q6 and Q8: every term's contribution, its share of `Σ|terms|`, and the
onward contribution to the wage host `−au_w_kappa*dv(AU_PV_U)/100 = −2.898781*dv(AU_PV_U)` in `diff(log AU_W)` units.

### 1.8 CONTROLS (every one traceable to the line that computes its verdict; every one able to be SEEN TO FAIL)
| id | what | verdict computed at | how it fails |
|---|---|---|---|
| C-N0 | liveness + normaliser, both shocks | `cq_run_norm_arm` err `< 1 %`; `s1` empty ⇒ `allctrl=false` | a dead shock prints `err` ≥ 1 % or `PASS-1 PROBE FAILED` |
| C-N1a | reproduction, LIVE csv | re-read `dd_twin/parity/equivalence_legs.csv` field 5 at field-6 quarter; `|dv(AU_PI_AU)(q*) − csv| < 1e-5` | the model moved since M5 |
| C-N1b | reproduction, M5 ARM-S LEVEL-2 | re-read `m5_twin_cpi_perm_report_M5A_SHIPPED.txt` by regex `^  Q6\s+100\*dlogPQNM`, compare TARGET and ULC at Q6 (`eps_ustar −1.896e-01 / +7.446e-02`; `eps_pop_bar −1.800e-01 / +7.315e-02`), tol **1e-4 = one ULP of the `%+.3e` format at that magnitude** (derived from the print width, not tuned) | any drift in state or in the LEVEL-2 construction |
| C-N2 | five identities: 2b, 2c, 2d, 4, PV_U | each vs its derived floor above, `max` over **Q1..Q200** (whole sweep, never the printed grid) | a mis-transcribed leg, a dropped bridge, a wrong lag |
| C-N3 | two superpositions: LEVEL-4 (`5.681e-09`), TARGET split (`3.840e-09`) | as §1.5/§1.6 | a filter-convention error |
| C-N4 | leg recovery | assert **7** legs found in `AU_PQ_HAT` and **13** in `AU_PV_U`; assert the `/100` bridge present on `AU_U_GAP` in `AU_PQ_HAT` and **absent** on the other five; print every recovered `(variable, parameter NAME, bridge, pval)` quadruple | a renamed parameter, a moved bridge, a silent `NaN` |
| C-N5 | substring-collision sweep | for every recovered parameter NAME, report any other compiled name that strictly contains it or is strictly contained by it. **Known live case: `au_pq_ulc` ⊂ `au_pq_ulc_sr`.** Assert `pval` resolves by `strcmp` (exact) and print the assertion | a substring lookup would return the wrong parameter |
| C-N6 | flow-vs-level declaration | print `LEVEL-4 compares LEVELS (no l2flow); LEVEL-2e compares FLOWS (l2flow applied)`; the two identities are its verdict | wrong object ⇒ C-N2/C-N3 fail loudly |
| C-N7 | compiled-equation scan, VERBATIM | print `AU_PQ_NM`, `AU_PQ_O`, `AU_PQ_TARGET`, `AU_PQ_HAT`, `AU_PIW_GAP`, `AU_W`, `AU_PV_U`, `pe_pq_o`, `pe_pq_hat`; assert each found | a regenerated joint model |
| C-N8 | scope | `git -C REAL_REPO hash-object dd_twin/model/consumption_joint.mod` at START and END, equal, and printed; reachable-path (`dynare/`, `data/`, `documentation/`) `git status --porcelain` set-equal START==END; **assert `~isfile('dd_twin/M6A.done')` at END** | any write |
| C-N9 | solver triple ×2 | `dynatol.f=1e-9`, `dynatol.x=1e-12`, `simul.maxit=200`, re-asserted post-compile and post-`twin_baseline` | a runner that resets them |
| C-N10 | dbase pre-flight | sentinels `AU_PQ_NM, AU_PQ_O, AU_PQ_TARGET, AU_PQ_HAT, AU_PIW_GAP, AU_W, AU_PROD_TR, AU_PV_U, AU_U_GAP, AU_PI_C, AU_PI_AU, pe_pq_o, pe_pq_hat, res_AU_PQ_O, res_b_pqhat`; tail spread ≤ 1 q | a truncated series |
| C-N11 | denominator guard | `DECIDABLE=0` and `NaN` whenever `|denominator| < 1e-6` | prevents a 10 000 % share |
| C-N12 | filter self-test | `m3_propagate_filter(f,1−rho,0,1)` vs a hand recursion with `yRef(1)` assigned **before** the loop (M5 amendment #1), `max|err| < 1e-14` | a changed filter |
| C-N13 | Check Z count, printed | re-read the shipped Check Z count from the file the battery writes it to; if the path does not resolve on the shipped tree, print `CHECK Z COUNT: NOT AVAILABLE` with `PASS=0` | closes M5's open disclosure gap (`ADJUDICATION_M5…:68`) |
**Every printed comparator carries a PASS flag and a floor, or it is deleted** — M5's driver lesson, binding here.
The run token is `M6: MEASURED` only if **all** controls PASS; otherwise `M6: FAIL — <failNote>`.

## §2 PREDICTIONS (bands stated before the data; each with "what else would produce this number")
- **P1 — OUTCOME U.** `share_O(Q6) ≥ 60 %` on both shocks; central band **85–105 %** (may exceed 100 % if the HAT term is
  opposite-signed). *Pre-data arithmetic, `[inferred]`:* `dv(AU_PQ_O)` **cumulates** `(dv AU_PIW_GAP + dv AU_PIBAR)/100`
  from Q1, while `0.01*dv(AU_PQ_HAT) ≈ 0.01*0.4367*dv(AU_PIW_GAP)(−1)/(1−0.334) ≈ 0.0066*dv AU_PIW_GAP` is memoryless;
  the cumulation wins once `|Σ_{k<q} dv AU_PIW_GAP| > 0.66*|dv AU_PIW_GAP(q−1)|`. *What else:* a `share_O ≈ 100 %` would
  also appear if `dv(AU_PQ_HAT)` were accidentally read as zero (an unread series) — separated by P4, which requires
  `dv(AU_PQ_HAT)` non-zero and leg-decomposed to a 3.8e-09 identity.
- **P2 — the ratio path.** `|0.01*dv(AU_PQ_HAT)| / |dv(AU_PQ_O)| ≤ 0.50` at every `q` in Q4..Q12; at Q2–Q3 it is
  **larger, band 0.25–0.90**, because `AU_PQ_O` has had only one or two quarters to cumulate. *What else:* a monotone
  ratio at every horizon would indicate the two are the same object mis-split — excluded by C-N2's 2b identity.
- **P3 — filtered/raw agreement at Q6.** `sign(pic2_TARGET_O(6)) = sign(pic2_TARGET(6))` and `|pic2_TARGET_O(6)|` is the
  larger of the two sub-sources, on both shocks. *What else:* filter oscillation can flip a flow sign without flipping
  the level — which is exactly why the verdict is on §1.2's raw level; a P3 miss is a **disclosure, not a verdict change**.
- **P4 — `AU_PQ_HAT` leg ranking, Q4..Q12.** `AU_PIW_GAP` is leg #1 with **≥ 70 %** of `Σ_j|y_j|` at every quarter in
  Q4..Q12 (band 70–99 %); the **`AU_U_GAP` leg ≤ 1 %** (band 0–3 %) — arithmetic: `0.021*0.31/100 = 6.5e-05` against
  `0.4367*0.05 = 2.2e-02`, a ~300× gap at Q6 using M5's own `AU_U_GAP(Q6) = −3.116e-01`, `AU_PIW_GAP(Q6) = +5.205e-02`
  (`..._SHIPPED.txt:106`); `AU_TAU_GST_GAP ≤ 5 %`. *What else:* a `0 %` on `AU_U_GAP` would also be produced by a dropped
  `/100` **or** a dropped leg — separated by C-N4's bridge assertion and C-N2's 3.784e-09 identity.
- **P5 — the `AU_YHAT_NM` leg is ≤ 25 %** of `Σ_j|y_j|` at Q6. **If it exceeds 25 %, that is a NEW FINDING about the
  port, not a result of this stage**: production divides by `w_qn_nm = 0.5830` and uses `yhat_nm_dem`; the twin uses
  `AU_YHAT_NM` raw (§0.4(i)). File it as a new ladder row; **do not fix it here**.
- **P6 — `AU_PV_U`.** The `AU_S_GAP(-1)/100` term is **< 0.5 %** of `Σ_k|terms|` at Q6 and Q8 (point estimate ~1e-5 %:
  `−9.974103e-06*2.512e-02/100 = −2.5e-09` against `Σ ≈ 2e-04`); `AU_U_GAP` + `AU_YHAT_NM` together **≥ 80 %**; the onward
  wage-host contribution `−2.898781*dv(AU_PV_U)(Q6)` lies in `+3e-04 .. +9e-04` on `diff(log AU_W)` (M5's adjudication
  reconstructed `+5.71e-04` by hand, `ADJUDICATION_M5…:57`). *What else:* a near-zero FX share would also arise from a
  regex that silently dropped the term — excluded by C-N4's count-13 assertion and C-N2's PV_U identity.
- **P7 — identities.** All five C-N2 residuals and both C-N3 residuals below their derived floors, `max` over Q1..Q200.
- **P8 — stamps only.** `consumption_joint.mod` hash `737d70bf9331…` identical START==END; reachable-path `git status`
  set-equal; **0 of 145 legs moved** because **no battery runs**; `equivalence_legs.csv` and `biphasic_legs.csv`
  unchanged; `dd_twin/mint/` untouched; **`dd_twin/M6A.done` NOT minted**; `mod_sha1` unchanged.
  ⚠ *What else:* **`0 of 145 legs moved` is byte-identical to the §8.1 failure mode** (the probe never ran, or ran
  against a stale object, and measured nothing). The controls that separate them: **C-N0** prints two non-zero
  normalisation scales with achieved bases; **C-N1a/b** print two independent reproductions against files written by a
  different session; **C-N2** prints five non-trivial identity residuals; and the Q1..Q12 tables print **non-zero**
  `dv(AU_PQ_TARGET)`, `dv(AU_PQ_O)`, `dv(AU_PQ_HAT)`. A silent no-op cannot produce those.

### P4b — THE FRAGILE PAIRS, stated before the data
Every pair in `dd_twin/parity/biphasic_legs.csv` (LIVE) with `twin_lobe_ratio ≥ 0.95`, with today's `t1b_sign_ok`:

| shock / leg | ratio | `t1b_sign_ok` today | `t1_label` today | csv line |
|---|---|---|---|---|
| `eps_g` / `unemployment_rate_pp` | 0.971905357234878 | **1** | (none; `biphasic FRAGILE cert-fragile`) | `:115` |
| `eps_g` / `unemployment_gap_pp` | 0.971905357234873 | **1** | (none; `biphasic FRAGILE`) | `:116` |
| `eps_c` / `cpi_inflation_yy_pp` | 0.966318384939954 | **0** | (none; `biphasic FRAGILE`, `CERT-NEGLIGIBLE ⛔ ESCALATED`) | `:13` |
| `eps_s` / `policy_rate_ann_pp` | 0.952046610793410 | **1** | `T1:LOBE-ORDER` | `:29` |
| `eps_s` / `policy_rate_qtr_pp` | 0.952046610793410 | **1** | `T1:LOBE-ORDER` | `:30` |

(M5's clause 3 quoted `0.977521152467982` for the `eps_g` pair; that is a **different csv vintage** — the LIVE value is
`0.971905…` [stated].) **Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.**
For this stage the point is moot: **no leg is re-scored**, so no `t1b_sign_ok` can change and clause 3 cannot trip (§3).

## §3 CONTROLS → §3 is §1.8. Each control's verdict line is named there; each fails loudly; each C-N2/C-N3 residual is
a `max` over the **whole** Q1..Q200 sweep, never over the printed grid — a control that checks only the range its own
loop wrote is not a control.

## §4 KILL CLAUSES
1. **PF own-rate REFUSAL on any host.** No PF battery runs in this stage ⇒ report **NOT MEASURED**, never "NOT TRIPPED".
2. **Check Z growing unadjudicated.** No shipped file changes (C-N8). C-N13 **prints the shipped Check Z count**, which
   M5 failed to do; if C-N13 cannot resolve the path, clause 2 is reported **NOT MEASURED**, not NOT TRIPPED.
3. **Sign-licensed / lobe-order / inversion.** **CANNOT TRIP BY CONSTRUCTION**: no battery, no leg re-scored, no
   `equivalence_legs.csv` or `biphasic_legs.csv` written, zero flips possible. **The R8 block is EMPTY (0 members),
   emptied by register entry §1.-323, and stays empty at this stage** — a battery revert does not undo a register entry
   (§1.-324 §5), and M6 proposes none, so **the R8 sentence exempts nothing here**.
   The two pre-registered qualifications, pasted VERBATIM by the orchestrator from `PREREG_1_9_T20_TARGET_LAG.md:40-41` (the analyst's brief had not carried them; its `[assumed-absent]` slot is replaced here):
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   **THE R8 BLOCK IS EMPTY (§1.-323) AND EXEMPTS NOTHING AT THIS STAGE** — emptied by a register entry that §1.-324 records as standing after the L35B revert; M6 proposes no register entry. The R8 bullet's trailing sentence ("Today the block holds one leg…") is verbatim and `[superseded]` by §1.-323.
4. **A control failing is a STOP.** All 14 controls are **own-code** — they live in the new probe, not in the model.
   Any `PASS=0` ⇒ token `M6: FAIL`, the numbers are **DISCLOSED, NOT CERTIFIED**, and license nothing (M5's ARM-CF
   precedent). This is the live clause for M6.
5. **Check H / residual-free identity.** M6 **owns no Check H row** and writes **no history**; nothing is flat-filled or
   carried. If a Check H row the stage does not own is implicated, **fix the construction, never the pin**.

## §5 ARTEFACTS AND TAG — M6A
- `dd_twin/probes/m6_twin_target_split_probe.m`, `dd_twin/probes/run_m6_twin_target_split_probe.m` (new, untracked-OK).
- `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m6_twin_target_split_report_M6A.txt` (report of record) and `..._M6A.log`.
- `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/DIGEST_M6_TWIN_TARGET_SPLIT_M6A.md` (numbers only, no verdict), then
  `ADJUDICATION_M6_TWIN_TARGET_SPLIT_M6A.md`.
- **`dd_twin/M6A.done` MUST NOT be minted** (C-N8 asserts its absence at END). No mint file is written; mint stamps only.
- **Battery cell:** per Check O the cell cites the model state MEASURED, and **M6 runs no battery** — the cell reads
  `L37D (shipped, printed hash 737d70bf9331ce2db74b1ced8e85d0b3292debca, 373 endo / 122 exo / 738 param)`.
- Ledger `WORKFLOW_STATUS.md:67` row M6 moves OPEN → LANDED (as a measurement) or FAIL, on the adjudication.

## §6 WHAT THIS STAGE DOES NOT DECIDE
1. **Whether `AU_PQ_O` should exist.** Production has no counterpart term (§0.4); that is a design question and needs a
   ruling, not a measurement. **This needs ruling Rn — the spec stops here.**
2. **Whether the missing `/w_qn_nm` and the `AU_YHAT_NM` vs `yhat_nm_dem` object difference is a port defect.** P5 only
   sizes it; a new ladder row is filed if P5 misses.
3. **Row 3.8's scope.** M6 recommends (§0.6); the principal rules.
4. **Row 3.3b.** Stays BLOCKED on R18 under every outcome.
5. **`AU_U_GAP`'s own sign defect** (`+1.026 @Q1` vs cert `+0.278 @Q4`, cert-opposite on `eps_pop_bar`) — that is row 3.8.
6. **The h-vector literals** in `pe_pq_o`, `pe_pq_hat`, `au_pv_u`: read and used, never re-derived or re-minted.
7. **Anything closed:** `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot`, `lambda_rw_lvl`, `theta_dem`,
   `alpha_c_r=0`, the +1 PV restriction, the insulated belief VAR, the m=1 MCE recursion, `ln_Leff_cyc`, the `s_bar`
   base, the `pQ_level` SUBST — none is re-opened, mentioned or touched.
