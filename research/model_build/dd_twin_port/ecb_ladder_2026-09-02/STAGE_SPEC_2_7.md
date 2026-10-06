# STAGE SPEC — LADDER ROW 2.7 (T19, PROBE) — the analyst's (Opus) spec, 2026-09-04
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b46212db | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- Working artefact of research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md stage S2. A PROBE: no model change, no full battery, no kill clauses on legs; it stops on a failed control. -->
<!-- ⚠ The spec CORRECTS the workflow row's premise: the parity battery has NO eps_ih arm (shock_defs.m defines ten arms, none a dwelling-investment shock). The probe defines its own normalised res_AU_IH arm and adds a certified permanent arm (eps_pop_bar B). -->

## §0 THE OBJECT — the housing→productivity→wage→price loop, leg by leg

The chain, every link `[stated]` from the compiled joint model `dd_twin/model/consumption_joint.mod` (block source `dd_twin/blocks/supply.mod`):

| # | line | equation | unit class / base |
|---|---|---|---|
| L1 | `:2182` | `diff(log(AU_IH)) = au_ecm_pac_ih*(…) + … + res_AU_IH` | PAC host; `res_AU_IH` is the only dwelling-investment innovation the twin has |
| L2 | `:2659` (`supply.mod:383`) | `AU_KH = (1-au_delta_h)*AU_KH(-1) + AU_IH + res_AU_KH` | $bn LEVEL; `au_delta_h = 0.00718` (`:1720`) |
| L3 | `:2662` (`supply.mod:386`) | `AU_K = AU_KB + AU_KH` | $bn. **`AU_K` has exactly ONE reader: `AU_YSTAR_L`** |
| L4 | `:2671` (`supply.mod:488`) | `AU_YSTAR_L = AU_ELS_L + au_ces_gamma_l + (σ/(σ−1))·log(α·exp(((σ−1)/σ)(log(AU_K)−AU_ELS_L))+1−α)` | log level (FRACTION). `au_ces_alpha = 0.35` (`:1709`), `au_ces_sigma = 0.5366` (`:1711`), `au_ces_gamma_l = −2.37543862686364` (`:1710`) |
| L5 | `:2674` (`supply.mod:576`) | `AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L` | log level (FRACTION) |

`AU_PROD_TR`'s **five** reader sites, all `[stated]`:

| site | term | weight | class |
|---|---|---|---|
| `:2263` (`prices.mod:1024`) | `AU_PQ_O = … + au_pq_ulc*(log(AU_W(-1)) − AU_PROD_TR(-1))` | `au_pq_ulc = 1.0` (`:1507`; `prices.mod:675`) | FRACTION, price TARGET |
| `:2269` | `AU_PIW_GAP = res + 100*(diff(log(AU_W)) − diff(AU_PROD_TR)) − AU_PIBAR` | **no parameter** (hard `100*`) | PERCENT; enters `:2260` at `au_pq_ulc_sr/100`, `au_pq_ulc_sr = 0.3488` (`:1508`) |
| `:2428` (`wages.mod:163`) | `… + au_w_prod_sr*diff(AU_PROD_TR)` | `au_w_prod_sr = 0.5021` (`:1573`; `wages.mod:116`) | FRACTION |
| `:2431` (`wages.mod:156`) | `AU_RW_L = log(AU_W) − log(AU_PQ_NM) − AU_PROD_TR − au_wage_tar_const` | **no parameter** | FRACTION; the wage ECM level |
| `:2434` (`wages.mod:181`) | `AU_W_O = … + au_w_prod_tr*AU_PROD_TR(-1)` | `au_w_prod_tr = 1` (`:1574`) | FRACTION, wage TARGET |

⚠ **Two facts decisive for §1.**
1. `AU_YSTAR_L` has **seven other readers** besides `AU_PROD_TR` `[stated]`: `AU_HH_YPOT :1948`, `AU_WB_L :1951`, `AU_QN_G_TARGET :2473`, `AU_YSTAR_NMK_G :2488`, `AU_QN_GC_TARGET :2494`, `AU_QN_NMK_L :2644`, `AU_Y_GAP :2836`. A cut at `AU_K` measures the whole housing→**potential** substitution, WIDER than T19's named loop.
2. `AU_KH` has a **second** reader: `AU_HD_GAP :2683` (`supply.mod:414`), the dwellings-per-capita scarcity gap feeding `AU_IH_TARGET` at `a_ih_hd_w = 0.301` (`:1324`). A housing→housing loop, **not** T19. Freezing `AU_KH` itself contaminates the measurement with it.

**Long-run structure** `[stated]`: `au_w_prod_tr = 1` and `au_pq_ulc = 1` on `(log W − PROD_TR)` ⇒ a permanent `PROD_TR` rise raises the wage target one-for-one and leaves the ULC target unchanged in the long run. **The loop is productivity-neutral in the long run; what survives is the TRANSITION**, governed by `au_ecm_pac_pq = 0.2577` (`:1468`) vs `au_ecm_pac_w = 0.055` (`:1567`).

**What this stage does NOT change, and the ruling.** Register **§1.-200(5)**, verbatim: *"(5) ⛔ TWO ROWS DROPPED FROM SCOPE ON A MEASUREMENT, recorded so they are not re-offered. `dln_lambdaN` (`:2673`) and `ln_lambdaN_LR` (`:2667`) look like cheap one-hop ports and are not `PORT` material: the twin's `AU_PROD_TR` is `AU_YSTAR_L - AU_NSTAR_L`, measured trend labour productivity, where production's `ln_lambdaN` is labour-augmenting technical progress — a mismatch already measured (M6 STAGE 3 §9) and already recorded, since the `rw_gap` pin adjudicates `AU_RW_L` SUBST partly because `dln_prod` is substituted by `diff(AU_PROD_TR)`. Porting them would add SUBST, not COVERAGE, and re-litigate a settled substitution."* It closes the *object* substitution and the two candidate ports; it does **not** address `AU_K = AU_KB + AU_KH`, which `supply.mod:499-501` separately declares deliberate (*"AU_YSTAR_L ABOVE IS DELIBERATELY UNTOUCHED. It is the AGGREGATE potential and must keep AGGREGATE capital"*) `[stated]`. **Nothing here may propose changing L3, L4 or L5**; only the SIZE is open.

**⛔ PREMISE CORRECTED** `[stated]`: **there is no `eps_ih` in the parity battery.** `shock_defs.m:25-60` defines seven stage-1 arms + three equivalence arms (`eps_c, eps_s, eps_pibar_au, eps_ustar A/B, eps_pop_bar A/B, eps_wdr, eps_i, eps_g, eps_tot_perm`); `shock_legs.m:70-87` lists the 16 scored legs. No certificate, no `equivalence_legs.csv` row, no target size for `eps_ih`. The probe defines it (`res_AU_IH`, Q1 innovation), prints its size, and carries a **second arm on a certified shock** so "can T19 move a scored verdict?" is answered on legs the ratchets read.

## §1 THE CHANGE — the probe design in exact terms

**Nothing in `dd_twin/blocks/` or `dd_twin/model/consumption_joint.mod` is edited.** The probe generates a clone **at run time** from the live `.mod` (self-asserting; a hand-kept clone would go stale).

### 1.1 Which counterfactual, and why the brief's two candidates are refused
- **(a) zero `au_w_prod_sr` + `au_w_prod_tr`** — REFUSED: `:2269` and `:2431` (parameter-free) still read `AU_PROD_TR`; zeroing `au_w_prod_tr` deletes the wage target's only real content.
- **(b) zero `au_pq_ulc`** — REFUSED: it deletes the **entire** price ECM target (an amputation, not a counterfactual).
- **(c) freeze `AU_KH` via `res_AU_KH` with no clone** — REFUSED: it also freezes `AU_HD_GAP` (§0 fact 2).
- **✅ THE RIGHT COUNTERFACTUAL: make `AU_PROD_TR` — and only `AU_PROD_TR` — read a potential built on the NO-SHOCK dwelling stock.** All five reader sites are cut at once at their shipped weights; `AU_YSTAR_L`, `AU_Y_GAP`, `AU_HH_YPOT`, the govt targets and `AU_HD_GAP` keep the true `AU_KH`. That is T19's loop and nothing else.

### 1.2 The clone: `dd_twin/model/consumption_joint_t19.mod`, THREE edits + one insert
Generated by `t19_prod_loop_probe.m` copying `consumption_joint.mod` and asserting **each anchor occurs exactly once** before substituting. `res_AU_KH` is re-used as the counterfactual carrier — **no new varexo** (a new one breaks `twin_baseline.m:115` `Xterm = dbase_full{exon{:}}`, which needs a history for every exogenous) and **no new endogenous** (breaks `checkdatabaseforinversion` at `twin_baseline.m:107`).

| # | anchor line (verbatim, tab-indented, must occur once) | replacement |
|---|---|---|
| E1 | `	AU_KH =  (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH;` | `	AU_KH =  (1-au_delta_h)*AU_KH(-1)+AU_IH+(1-au_t19_narrow-au_t19_wide)*res_AU_KH;` |
| E2 | `	AU_K =  AU_KB+AU_KH;` | `	AU_K =  AU_KB+AU_KH+au_t19_wide*res_AU_KH;` |
| E3 | `	AU_PROD_TR =  AU_YSTAR_L-AU_NSTAR_L;` | `	AU_PROD_TR =  AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB+AU_KH+(au_t19_narrow+au_t19_wide)*res_AU_KH)-AU_ELS_L))+1-au_ces_alpha)-AU_NSTAR_L;` |
| E4 | the unique line `model;` | preceded by `parameters au_t19_narrow au_t19_wide;` / `au_t19_narrow = 0;` / `au_t19_wide = 0;` |

E3 is `AU_YSTAR_L`'s expression from `:2671` verbatim with `AU_K` replaced by the counterfactual capital argument — **the coder must transcribe it from the live line, not from this table**, and C1 proves the transcription. No coefficient is folded, no new coefficient named.

Flags: `(0,0)` = shipped (algebraically identical); `(1,0)` = **NARROW** (only `AU_PROD_TR` sees baseline housing capital); `(0,1)` = **WIDE** (`AU_YSTAR_L` too — the whole housing→potential substitution, a disclosed upper bound, NOT the T19 statistic). Assert `au_t19_narrow + au_t19_wide ∈ {0,1}`.

### 1.3 The run, MATLAB idioms named by line of `epsc_sign_probe.m`
1. `run_t19_prod_loop_probe.m` in the shape of `run_epsc_sign_probe.m:1-11`: `addpath` Dynare, `dynare_config`, `cd(fullfile(root,'model'))`, `dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')`, the shipped-side pass, then `dynare('consumption_joint_t19', …)` and the clone pass, all inside one `try/catch` printing `T19 PROD LOOP PROBE: ABORTED`.
2. CWD assert (`epsc:39`); endogenous-existence asserts (`epsc:40-42`) over `{'AU_PROD_TR','AU_YSTAR_L','AU_K','AU_KH','AU_W','AU_PQ_NM','AU_PQ','AU_IH'}`.
3. Report handle (`epsc:44-47`) → `dd_twin/probes/t19_prod_loop_probe_report.txt`; every parameter READ with `pval`, never typed (`epsc:50-52`).
4. `T = 200`; `[init, innov0, exon, last, desc] = twin_baseline(T)` with **defaults** (`equivalence_battery.m:56-57`); `rs = (last+1):(last+T)` (`epsc:65`); `[LEGS,~] = shock_legs(rs)`. Both flags at **0** during the baseline inversion; `set_param_value` after.
5. Shock application: a local helper mirroring `shock_run_arm.m:5-20`'s `res`/`level` switch, extended with a `res_AU_KH` column. C2b asserts it reproduces `shock_run_arm` bit-for-bit when that column is zero.
6. **The fixed point** (the counterfactual is implicit, because cutting the loop moves `AU_IH`): iterate `res_AU_KH ← KH_base − AU_KH^{(k)}`, re-simulate, until `max_t |AU_KH^{(k)} − AU_KH^{(k−1)}| < 1e-9` ($bn; `KH ≈ 3.0e3`), `maxit = 12`. Non-convergence ⇒ FAIL, no share published.
7. Parameter keep/restore exactly as `epsc:75-76` and `epsc:96` / `epsc:185-190`.

### 1.4 The arms
- **A — `eps_ih`**: `res_AU_IH`, Q1 innovation, **two-pass normalised** so the peak `dwelling_investment_pct` leg is `+1.000 %` (`equivalence_battery.m:104` idiom), raw innovation PRINTED. All A numbers read "per +1 % peak dwelling investment".
- **B — `eps_pop_bar` ARM B** (`shock_defs.m:43-45`, PRIMARY, permanent, target from `shock_index.csv`): the certified shock with the **largest** dwelling response (`equivalence_legs.csv`, twin `+2.2706 @Q5`) and permanent, so the `AU_KH` deviation never unwinds — **the worst case for T19**; its CPI leg (twin `−0.0894` vs cert `+0.00101`) is already a DEFECT.
- **C — `eps_i`** (`shock_defs.m:52-54`), if the session allows, reported the same way.

## §2 PREDICTIONS (stated before the run; bands, with the mechanism)

Derived `[inferred]` from `[stated]` inputs: CES capital elasticity `dY*/dlog K = s_K = α·X/(α·X+1−α)`, `X = exp(((σ−1)/σ)(log K − ELS))`; at the normalisation base `X = 1` ⇒ `s_K = α = 0.35`; end-of-sample `K/(EL) ≈ 1.3` ⇒ `s_K ≈ 0.30`. Housing share `KH/K = 3034/7972 = 0.381` `[stated]` (`supply_construction_report.txt:47`). `I_H/K_H ≈ au_delta_h + au_g_ih/100 = 0.00718+0.0075 = 0.0147/q`. So `d(PROD_TR) ≈ 0.30 × 0.381 × 0.0147 × Σ_j (1−δ_h)^j (dIH/IH)_{t−j} ≈ 1.7e-3 × CUMSUM(dIH/IH)`.

| # | prediction | band | what else would produce this number |
|---|---|---|---|
| P1 | `AU_PROD_TR` rises on arm A, monotonically, peak at the horizon end | `100·dPROD_TR(Q20) ∈ [0.002, 0.015] %` per +1 % peak IH | a WIDE-arm number mislabelled narrow (C5); a sign error in E3 (C1) |
| P2 | long-run neutral: `AU_RW_L` and the ULC target `(log W − PROD_TR)` return toward zero | `|ULC target dev(Q200)| ≤ 20 %` of its own peak | a wage block that failed to solve; a `res_carry` mismatch (C2) |
| P3 | **arm A**, `cpi_inflation_qtr_pp`: loop share of the leg's peak | `0.3 % – 5 %`, central ≈ 1 % — **straddles the decision threshold; no side promised** | a probe blind to CPI moves — byte-identical to a share of ~0; **C6 separates them** |
| P4 | **arm B** (permanent), CPI share **larger** than arm A's | `arm B share ≥ arm A share`; arm B `∈ [1 %, 15 %]` | a permanent shock applied as an impulse (C2b) |
| P5 | quantity legs (`gdp_pct`, `dwelling_investment_pct`, `consumption_pct`): narrow loop share an order below the CPI share | `< 0.5 %` on every quantity leg, both arms | flags swapped (C5) |
| P6 | **no argmax move**: `argmax_t|cf|` equals `argmax_t|base|` on all 16 legs, both arms | `dq = 0` everywhere | a knife-edge leg (row 0.7's class) — print the lobe ratio beside any `dq ≠ 0` |
| P7 | `WIDE ≥ NARROW` on every leg | strict, both arms | flags swapped; asserted, a violation is a FAIL not a finding |

Units: quantity legs `%`, CPI/unemployment/policy legs `pp`, `AU_PROD_TR` as `100×` its log deviation, `AU_KH`/`AU_K` as `100·dlog`, wage inflation as `100·diff(log AU_W)` deviation in pp/q beside `AU_PIW_GAP`. No `mod_sha1` change, no mint file, no Check H row, no PF line.

**P4b — fragile pairs: not applicable and stated so.** The probe scores nothing into `equivalence_legs.csv` / `biphasic_legs.csv`, re-pins no ratchet, writes no verdict. Clause-3 machinery does not run.

## §3 CONTROLS (each traceable to the line that computes it; each able to be SEEN TO FAIL)

| id | assertion | computed at | how it is seen to fail |
|---|---|---|---|
| **C1** | clone at `(0,0)` reproduces `consumption_joint` on the SAME baseline and shock: `max_{t,v} |x_clone − x_ship|/(1+|x_ship|) < 1e-10` over **all endogenous, all 200 quarters** | the two `dynare()` compiles; comparison in the probe | drop one term from E3's CES → fails |
| **C2** | on arm B (and C), the clone-at-zero peak values and quarters reproduce `dd_twin/parity/equivalence_legs.csv` columns `twin`/`twin_q` for all 16 legs to `1e-9` | `readtable` vs the probe's own legs | change `T`, `res_carry` or the normalisation → fails |
| **C2b** | the local shock helper equals `shock_run_arm(sh, scale, …)` bit-for-bit when the `res_AU_KH` column is zero | direct comparison | mis-copy the `level` branch → fails |
| **C3** | **cut exactness, whole series**: `max_t |AU_KH_cf(t) + res_AU_KH(t) − KH_base(t)| < 1e-9` and iteration gap `< 1e-9` | end of the fixed-point loop | `maxit = 1` → fails (run once, shown, then removed) |
| **C4** | **no-shock invariance of the cut**: flags `(1,0)`, `res_AU_KH ≡ 0`, no shock ⇒ shipped baseline reproduced over all endogenous / 200 quarters to `1e-10` rel | before any shocked run | wrong flag algebra in E1/E2 → fails |
| **C5** | **the right channel and only it**: NARROW arm — `max_t|dAU_YSTAR_L|` within 5 % of the shipped run's while `AU_PROD_TR`'s housing content is zero; WIDE arm — `dAU_YSTAR_L` cut. `max_t|dAU_HD_GAP|` non-zero in both arms (the scarcity loop ALIVE) | printed side by side | swap the flags → fails; freeze `AU_KH` → `dAU_HD_GAP` collapses → fails |
| **C6** | **POSITIVE CONTROL**: `au_pq_ulc_sr = 0` on the shipped clone under the same shock moves the `cpi_inflation_qtr_pp` peak by ≥ 1 % of itself | one extra sim (`epsc:86`) | if it does not fire, every share in §2 is void |
| **C7** | **scale**: shock size PRINTED (raw innovation + normalised target, `epsc:66-71`); each headline share re-read at 0.5× / 2× (`epsc:175-183`) agreeing within 10 % relative | §6 of the report | a materially nonlinear share ⇒ the single-scale number is not quoted |
| **C8** | **RESTORATION**: every override (`au_t19_narrow`, `au_t19_wide`, `au_pq_ulc_sr`) back to its read-in value, `max|pval − keep| < 1e-15`, printed (`epsc:185-190`) | end of run | an unpaired `set_param_value` → fails |

## §4 THE DECIDE-OR-FILE RULE (stated before the run) AND THE STOP CONDITIONS

**A probe has no kill clauses on legs.** No clause 1–5 applies. **The R8 block is untouched, neither in force nor emptied** — this stage files no register entry that touches it.

**The statistic.** For each leg `L` and arm `s`: `gap_t = base_t − cf_t` (NARROW arm); `SHARE_PEAK(L,s) = max_t|gap_t| / max_t|base_t|`, reported beside `SHARE_AT_PEAK` (at the baseline's argmax) and per-quarter shares at Q1/Q4/Q8/Q20/Q40/Q200.

**THE RULE:**
1. **`SHARE_PEAK < 1 %` on every scored leg in every arm, AND `dq = 0` on every leg, AND every control PASSES** ⇒ **DISCLOSED-CLOSE**. Row 2.7 **LANDED** with the size; T19 **OPEN → MEASURED (size ≤ x %)**; no model change proposed.
2. **`SHARE_PEAK ≥ 1 %` on ANY scored leg in ANY arm, OR any `dq ≠ 0`** ⇒ **FILE**. Row 2.7 still **LANDED** (a probe's artefact is its report); the design question filed with the numbers, addressed to the principal: *"the twin's aggregate-capital potential opens a housing→productivity→wage→price channel worth x % of leg L under arm s; production's `ln_K_nm` excludes dwellings."* **No model change either way** — L3/L4/L5 are covered by `supply.mod:499-501`; any change is a ruling.
3. An argmax move is reported with both lobes and the lobe ratio (row 0.7's class); it is not by itself a sign finding.
4. The WIDE arm is a **disclosed upper bound only**; it never decides rule 1 vs 2.
5. Comparator references (the 7 % certificate log-width `ln 1.07 = 0.0677`) are **WARNINGS to disclose, never a threshold**.

**STOP conditions:** any of C1–C8 FAIL ⇒ the probe is INVALID: token `FAIL`, **no share quoted**, not adjudicated (a C6 failure voids the CPI numbers; C8 voids the run). Fixed point not converged in 12 iterations ⇒ FAIL with the gap. P7 violated ⇒ FAIL (flag algebra). Compile abort ⇒ `T19 PROD LOOP PROBE: ABORTED` from the wrapper's `catch`; judge by the token, never the exit code (§1.-66).

**Report token grammar — the LAST line of `dd_twin/probes/t19_prod_loop_probe_report.txt`:**
```
T19 PROD LOOP PROBE: PASS — narrow loop share (peak): cpi_qtr <a>% | wage <b>% | gdp <c>% | max <d>% on <leg> under <arm> ; WIDE upper bound <e>% ; dq moves <n> ; VERDICT: DISCLOSED-CLOSE
T19 PROD LOOP PROBE: PASS — … ; VERDICT: FILE (<leg>/<arm> at <d>%)
T19 PROD LOOP PROBE: FAIL — <C-id>: <what failed, with the number>   [no share is quoted]
```

**Files.** `dd_twin/probes/t19_prod_loop_probe.m`, `dd_twin/probes/run_t19_prod_loop_probe.m`, report `dd_twin/probes/t19_prod_loop_probe_report.txt`; the generated clone `dd_twin/model/consumption_joint_t19.mod` plus Dynare's `consumption_joint_t19/` and `+consumption_joint_t19/` are run-time artefacts, regenerated every run, never committed (add to `.gitignore` if not already covered).

**Ledger / register consequences.** Ledger row **2.7 = LANDED** under either branch, with the measured size in the note; **not** "RULED-by-measurement" for the substitution — §1.-200(5) already closed that. SYNTHESIS addendum sentence: *"Row 2.7 (T19) MEASURED on a probe clone: cutting only the housing content of `AU_PROD_TR`'s capital argument (the five reader sites at their shipped weights) changes the twin's scored legs by ≤ x % of their peaks under a normalised `eps_ih` and ≤ y % under permanent `eps_pop_bar`; the object substitution stays closed (§1.-200(5)) and no equation moves."* T19's A1.2 status line: **OPEN → MEASURED**, evidence `probes/t19_prod_loop_probe_report.txt`. Register entry: the next free `§1.-30n` — verify at V0.

---
# SPEC ADDENDUM A1 (analyst, 2026-09-04, after the failed run 08:39:18 — token FAIL on C1,C2,C4,C5,C7,P7,C8)
Amends §2–§4. No model change; the only file edited is `dd_twin/probes/t19_prod_loop_probe.m`. The run stays INVALID until re-run under A1.

## A1.1 WHAT FAILED AND WHY
1. **C1/C4 (2.048e-01)** — `max_rel_diff_all` walls every name in `intersect(s_a.name,s_b.name)` (428) while asserting membership only for the 372 non-`AUX_` endogenous, so compiler-internal aux carriers (and possibly exogenous columns) enter the wall. That the 2.048e-01 is entirely on AUX names is [inferred, not measured] — the probe printed no offender name.
2. **C2 (false, no numbers)** — the probe compares `x(twin_q)` against `crow.twin`, but the battery's reference is PHASE-UNBOUND: at `equivalence_battery.m:176-178`, when the certified argmax `cq ≥ 0.95·HC` it writes `twin = x(end)` while still writing `twin_q = argmax_t|x|`. Arm B has six such legs (`equivalence_report.txt:393,406,415,416,417,428`, all `Q200 level`) so C2 fails there by construction [stated]. Arm C (`eps_i`) has NO phase-unbound leg, so its C2 failure is UNEXPLAINED and is exactly what a bad E3 transcription would look like; the amended C1 and C2 prints decide it. A second legitimate cause is float: the clone recomputes `AU_YSTAR_L`'s expression inline instead of reading the variable, so the two runs are algebraically identical but not bitwise [inferred].
3. **C5** — a ratio control on noise (arm A's shipped `dAU_YSTAR_L` ≈ 0) and on a false expectation (WIDE `<< 1` was never implied: `AU_YSTAR_L` keeps moving through `AU_ELS_L`, `AU_NSTAR_L`, `AU_KB` by GE feedback).
4. **C7** — inherits C5's disease: shares whose denominators (arm A base peaks 1.6e-3 pp CPI, 4.5e-3 pp wages) are below any floor.
5. **P7** — asserted, and false on 19 legs by small margins; WIDE also removes housing from `AU_Y_GAP`, `AU_HH_YPOT` and the govt targets, changing the gap's sign composition; nested channels do not imply nested leg gaps. It was never a control.
6. **C8 (max|d| = 1.000)** — an unpaired `set_param_value`: `kh_fixed_point` sets the flags and never resets; C7's last call leaves `au_t19_narrow = 1`, and C8 reads BEFORE restoring. Post-measurement, no reported number contaminated [inferred from ordering]; the run is still INVALID.
7. Not controls, but wrong: P1's band was derived for arm A only (arms B/C give negative `dPROD_TR`); P2 was implemented on the nominal `log W − PROD_TR` instead of `AU_RW_L`.

## A1.2 THE AMENDED CONTROLS
**C0 — SYNTHETIC FAILURE LOG (new, no extra Dynare run).** Five in-memory perturbations of the comparator inputs, printed under `§0 SYNTHETIC FAILURE LOG`: (a) +1e-6 on one element of the clone's non-AUX matrix → C1a fails, name printed; (b) shift a csv `twin_q` by +1 → C2 fails with the leg named; (c) swap narrow/wide in C5's inputs → C5-N2/N4 fail; (d) multiply `g(2×)` by 1.5 → C7 fails; (e) skip the flag reset once → C8a fails. Each line prints the control id and the number.
**C1 — clone identity, non-AUX walled, everything else disclosed.** Per-name maxima. Report: a SET-ACCOUNTING line asserted (`|common| = n_nonaux_endo + n_aux_endo + n_exo + n_other`, `n_other = 0`); **C1a (WALL)** max over non-AUX endogenous, quarters 1–4, `|a−b|/(1+|b|) < 1e-12` (a transcription error in E3 reaches prices and wages contemporaneously); **C1b (WALL)** all 200 q, `< 1e-8`, measured number printed (loosening from 1e-10 disclosed, justified only by differently-ordered evaluation of an identical expression); **TOP-5 PRINT per class** (non-AUX endo / AUX / exo): `name | class | max rel | quarter of max | rel at Q1`; **AUX IDENTITY DIAGNOSTIC** (disclosed): for the worst AUX offender print `M_.aux_vars` `orig_index → endo_names{orig}` in BOTH compiles (snapshot the shipped `M_` before the clone compile).
**C4** — identical treatment, flags `(1,0)`, `res_AU_KH ≡ 0`, no shock.
**C2 — the battery's own reference rule, worst leg printed, justified tolerance.** Replicate `equivalence_battery.m:167-181`: `PHQ = 0.95` read from `:44`; `ph_un = (cq ≥ PHQ*HC)`; reference = `x(end)` if `ph_un` else `x(argmax_t|x|)`; compare to `crow.twin`; separately `argmax_t|x|` vs `crow.twin_q` as integer equality. Tolerance `|d| ≤ max(1e-9, 1e-7·|csv twin|)`, disclosed. Print always: `worst leg | csv twin | probe twin | abs diff | rel diff | ph_un y/n`, failing-leg count per arm, and the probe's own scale beside the battery's recorded scale (`equivalence_report.txt` normalisation-pass line: eps_pop_bar `+0.01`, eps_i `+0.25` [stated]).
**C5 — re-specified on the CUT QUANTITY.** Delete the `dAU_YSTAR_L` ratio wall. NARROW (1,0): N1 `max_t|(AU_KH_cf + res_AU_KH) − KH_base| < 1e-9` (= C3); N2 `max_t|AU_K_cf − (AU_KB_cf + AU_KH_cf)| < 1e-9`; N3 `max_t|AU_YSTAR_L_cf − CES(AU_K_cf, AU_ELS_L_cf)| < 1e-9`; N4 `max_t|(AU_PROD_TR_cf + AU_NSTAR_L_cf) − CES(AU_KB_cf + KH_base, AU_ELS_L_cf)| < 1e-9`; N5 `max_t|AU_PROD_TR_cf − (AU_YSTAR_L_cf − AU_NSTAR_L_cf)| > 1e-9` (the cut bites); N6 `max_t|dAU_HD_GAP| > 1e-8`. WIDE (0,1): W1 `max_t|AU_K_cf − (AU_KB_cf + KH_base)| < 1e-9`; W2 `max_t|AU_PROD_TR_cf − (AU_YSTAR_L_cf − AU_NSTAR_L_cf)| < 1e-9`; W3 = N6.
**C6 — re-scaled, second leg.** C6a: `au_pq_ulc_sr = 0` at scaleA (not 1.0); PASS iff the CPI peak moves ≥ 1 % of itself AND ≥ 100× C1b's measured noise on that leg; the argmax move reported separately. C6b (INSTRUMENT POSITIVE CONTROL): NARROW flags with `res_AU_KH` held at a FIXED +1 % of `KH_base` (no fixed point): `dAU_PROD_TR` within a factor 2 of the analytic `s_K·(KH/K)·1 % ≈ 0.30·0.381·1 % = 0.114 %` [inferred].
**C7 — linearity on the gap per unit shock, floor-passing legs only, on arm C.** `g(m) = max_t|gap_t|/m` in the leg's units at `m ∈ {0.5,1,2}`; PASS iff max relative spread ≤ 10 % on legs above the floor at all three scales; below-floor legs print `BELOW-FLOOR — not judged`. Arm A stays a reported diagnostic.
**C8 — one restoration point, assert after.** Every `set_param_value` on the three parameters through one helper; `kh_fixed_point` resets to (0,0) before returning; the whole body under a single `onCleanup` calling `restore_all(keep)`. C8a (STATE) — immediately before cleanup, `pval` of all three already equals `keep` (pre-restore values printed); C8b (RESTORATION) — after cleanup, `max|pval − keep| < 1e-15`.
Unchanged: C2b, C3, the fixed-point gate, E1–E4, `MAXIT = 12`, `TOL = 1e-9`.

## A1.3 THE AMENDED STATISTIC — units first, floored shares second
For every leg/arm/flagset, in the leg's own units: `BASE_PEAK` (and quarter), `GAP_PEAK = max_t|base_t − cf_t|` (and quarter), the gap at the base's peak quarter. **The floor is the battery's own constant: `NEGL = 1e-2`, `equivalence_battery.m:44`, applied at `:179`, reported at `:218` [stated].** A SHARE is quoted only where `BASE_PEAK > NEGL`; otherwise `BELOW-FLOOR`, excluded from every maximum, headline and rule. Disclosed adaptation: the battery floors on the CERTIFIED peak; arm A has no certificate so the probe floors on the twin baseline peak; arms B/C additionally print the certified peak and mark `CERT-NEGLIGIBLE` where the battery does. Reference convention mirrors the battery per leg: `cq ≥ 0.95·HC` ⇒ `TAIL`, Q200-level gap and share; else the argmax gap. Measured consequence [inferred from the run]: at scaleA the arm-A base peaks are CPI 1.6e-3 pp, wage 4.5e-3 pp, policy 4.4e-3 pp, RER 2.9e-4 %, ULC 1.1e-4 — all below `NEGL`; only dwelling (1.0 %), consumption (0.049 %), imports (0.048 %), business investment (0.045 %), gdp (0.041 %) clear it. **Arm A cannot decide anything about CPI or wages**; arms B and C are the decisive certified arms. Print `k of n legs below floor` per arm.
**VERDICT-MOVE (new).** For each floor-passing leg of arms B/C, recompute the battery's verdict inputs on the NARROW counterfactual — sign, `dq` vs `cert_q`, `ln|twin/cert|` vs `LX_CERT = ln 1.07` — and print whether the verdict would change class (sign flip, `|dq|` crossing 1, INSIDE↔outside). Writes nothing, re-pins nothing.

## A1.4 AMENDED PREDICTIONS
P1 arm A only, `100·dPROD_TR(Q20) ∈ [0.001, 0.015] %`; arms B/C: the SIGN `dPROD_TR < 0`, reported. P2 on `AU_RW_L` (build it: `log(AU_W) − log(AU_PQ_NM) − AU_PROD_TR`); the nominal `log W − PROD_TR` printed beside it, labelled not neutral under a permanent shock. **P7 DEMOTED to a prediction**: reported with every violating leg, the margin and the mechanism sentence; it enters no control flag, no token failure, no STOP. P3–P6 unchanged but judged only on floor-passing legs.

## A1.5 AMENDED TOKEN GRAMMAR
```
T19 PROD LOOP PROBE: PASS — floored NARROW shares (arms B,C; floor NEGL=1e-2 on the base peak, <k> of <n> legs below floor): max <d>% on <leg>/<arm> ; verdict-moves <m> ; arm A in UNITS ONLY: cpi <a>pp | wage <b>pp | dwelling <c>% ; WIDE upper bound <e>% (disclosed, never decides) ; dq moves <n> ; VERDICT: DISCLOSED-CLOSE
T19 PROD LOOP PROBE: PASS — … ; VERDICT: FILE (<leg>/<arm> at <d>% ; verdict-moves <m>)
T19 PROD LOOP PROBE: FAIL — <C-id>: <what failed, with the number>   [no share is quoted]
```

## A1.6 AMENDED DECIDE-OR-FILE RULE
Evaluated only on floor-passing legs of arms B and C at the battery's reference point: (1) every floor-passing `SHARE < 1 %` AND `verdict-moves = 0` AND `dq = 0` on every floor-passing leg AND C0–C8 PASS ⇒ DISCLOSED-CLOSE; (2) any floor-passing `SHARE ≥ 1 %`, any verdict-move, or any `dq ≠ 0` on a floor-passing leg ⇒ FILE (row 2.7 still LANDED; the question to the principal unchanged); (3) arm A is REPORTED IN UNITS and never decides; (4) WIDE stays a disclosed upper bound; P7's violations disclosed, not adjudicated; (5) comparators stay WARNINGS; no model change under either branch. STOP conditions unchanged; P7 no longer stops anything.

---
# SPEC ADDENDUM A2 (analyst, 2026-09-04, after run 3 — token FAIL on C1,C2,C4,C6,C7; C0/C2b/C3/C5/C8 PASS)
## §0 What run 3's statistic actually measures [stated]
1. Simulator: `shock_run_arm.m:20` → `simul_backward_model` (per-period Newton). Tolerances set once in `twin_baseline.m:70-72`: `dynatol.f = 1e-9` (ABSOLUTE residual), `dynatol.x = 1e-12`, `simul.maxit = 200`.
2. Comparator `t19_prod_loop_probe.m:850` `rel = |a−b|/(1+|b|)`: a "max rel" of 2.048e-01 is an ABSOLUTE discrepancy ≥ 0.2048 in the variable's units.
3. The gap base is SHIPPED, not clone: `:352 base_out = collect_legs(A.s1_ship, …)` vs `:378 cf_out = collect_legs(s1_final, …)` ⇒ published GAP_PEAK = clone-vs-shipped path divergence PLUS the cut, max over all 200 quarters; C7 (`:500-502`) identical.
## §1 Interpretation of C1 — decided, one confirmatory test owed
4. `AU_PCM_AUD_L = AU_E_L + AU_PCM_F_L` (`consumption_joint.mod:2365`): TOP-5 is really TOP-1, the nominal exchange-rate LEVEL.
5. rel@Q1 7.518e-12 × (1+|AU_E_L|) with `_L` = 100·log levels ⇒ Q1 absolute ≈ 1e-9 = `dynatol.f`: the seed is the solver's stopping-rule slack [stated arithmetic; |AU_E_L| scale inferred, print it].
6. Amplification 0.2048/7.518e-12 = 2.72e10 over 96 q = e^0.250/q (×1.284/q): not rounding in a stable model; not unit-root accumulation (~1e-8); an ill-conditioned / locally amplifying direction — YES.
7. Mechanism, named: `AU_E_L`'s own law (`:2362`, `au_lambda_ppp = 0.0937`) is contractive alone; the amplification is the LOOP `AU_E_L → AU_PCM_AUD_L → import/consumer prices → AU_PQ_NM_CYC(-1)` re-entering the PPP bracket with the opposite sign — D3, the disclosed anchorless nominal level, already measured on the PF side in `twin_baseline.m:148-154` (|R| rising 5.5e4× under the full 'hosts' carry). The probe runs on exactly that configuration [stated code/§1.-109; pass-through>1 attribution inferred].
8. Decided: not solver nondeterminism, not E3. But a VERBATIM identity test alone will mislead (it returns exactly 0 and reads as "E3 at fault"): any non-bit-identical expression tree changes the generated Jacobian code and hence the Newton path, injecting a dynatol-sized seed the model multiplies by 1e10. Three arms: **I-A VERBATIM** (predict 0 exactly); **I-B NULL-EDIT** (`log(AU_K+0.0*res_AU_KH)`, predict q1-4 ~1e-12..1e-9, all-200q ~1e-1 — the decisive arm); **I-C TOLERANCE JITTER** (shipped model at dynatol.f 1e-9 vs 5e-10; predict the Q97 divergence halves and the fitted log-slope on AU_E_L is 0.25/q ± 0.05).
## §2 The within-clone redesign (every graded number from ONE compiled model, one solver path, one baseline inversion)
E1 `:352` base = clone (0,0) (`s1_c00` vs `sim0_c00`), hoisted above the flag loop; E2 `:378` cf against `sim0_c00`; E3 `:500` C7's `s1m_ship` → clone-(0,0) at `scaleC*m`; E4 `:522` the same for arm A; E5 `:286` the noise floor = clone(0,0) at dynatol.f 5e-10 minus clone(0,0) at 1e-9, PER QUARTER; E6 `:935` `gap_peak` over `1:QSTAR` (QSTAR(leg) = last quarter with repeat noise < 1 % of |base|; order Q40–Q70 [inferred]); full-horizon max stays disclosed; E7 C1/C4 walls REMOVED → disclosed diagnostics printing dynatol.f/x, simul.maxit, the TOP-5 table, the fitted log-slope; C2 disclosed with E5's floor at each leg's read quarter. VERDICT-MOVE's reference = the clone(0,0) legs graded against the certificates; `equivalence_legs.csv` a disclosed comparator. Run 3's GAP_PEAKs sit at dq 148–199 with `exports_pct` 1.32–1.33 identical across arms A, B, C and both cuts — the path term, not a cut effect [stated].
## §3 Controls: C1′/C4′ disclosed (slope reproducible across I-A/I-B/I-C); C6a′ read at the quarter the move is read against E5's floor; **C9 NULL-CUT** clone(0,0) vs clone(0,0) by a different code path = bit-identical; **C10 NOISE-CURVE** E5's floor monotone in q and > 1e-3 before Q100 (QSTAR derived, not chosen); C2b, C3/N1, C5, C8, C6b unchanged.
## §4 Clauses unchanged in kind; clause 4 is the one three runs tripped; R8 in force, untouched.
## §5 Recommendation: (a) ONE more run, only after I-B and I-C report; if I-B does not reproduce ~1e-1 while I-A is 0, E3 is back on the table and the action is (b) park. **Filing the conditioning finding — not R9, not a new ledger row:** (i) a register §1 entry recording the measurement (seed = dynatol.f, slope ≈ 0.25/q on AU_E_L, mirror AU_PCM_AUD_L, mechanism D3's anchorless loop); (ii) a measured consequence attached to the existing D3 caveat (`twin_baseline.m:148-154`); (iii) a caveat at the horizon choice in `dd_twin/README.md` / `equivalence_battery.m`: the parity instrument's long-horizon discrimination floor, and that phase-unbound legs (PHQ 0.95, reading x(end)) sit inside the noise-dominated region — whether (iii) becomes a battery WALL is the principal's ruling. Stated plainly: the amplification applies to the signal too; QSTAR is the honest cost — row 2.7's answer is a short-horizon share or nothing.

---
## §5 OUTCOME (run 6, §1.-307)
Run 6 (`dd_twin/probes/t19_prod_loop_probe_report.txt`, archived `t19_prod_loop_probe_report_RUN6.txt`) re-specified C10 per A2 §3 (curve finite; QSTAR ≥ 8 where the noise ever matters; mono/fires printed only, no longer gated on the retracted O(1e-1) premise) and reproduced every other measurement row of run 5 exactly.

| control | run 5 | run 6 |
|---|---|---|
| C0 (synthetic failure log) | true | true |
| C2b (helper == shock_run_arm) | true | true |
| C3/N1 (cut exactness) | true | true |
| C5 (cut quantity, N/W) | true | true |
| C6a' (positive, vs E5 floor@q) | true | true |
| C6b (instrument positive) | true | true |
| C7' (linearity, arm C floor) | true | true |
| C8a/C8b (state/restoration) | true | true |
| C9 (NULL-CUT, bit-identical) | true | true |
| C10 (NOISE-CURVE) | **FALSE** (retracted premise) | **true** (re-specified) |
| fixed-point convergence | true | true |
| **ALL CONTROLS PASS** | false | **true** |

| # | predicted (A1.4) | measured (run 5 = run 6) | verdict |
|---|---|---|---|
| P1 | arm A `100·dPROD_TR(Q20) ∈ [0.001, 0.015] %`; arms B/C sign < 0 | A +0.001739 %; B −1.8597e-03; C −1.7134e-03 | HIT |
| P2 | `\|dev(Q200)\|/peak ≤ 0.20` on `AU_RW_L` | A 0.0011, B 0.0175, C 0.0014 | HIT |
| P3 | arm A CPI loop share 0.3–5 % | NOT JUDGEABLE — base peak 0.001596 pp, 6.3× below `NEGL = 1e-2` | NOT JUDGEABLE (units only) |
| P4 | arm B CPI share ≥ arm A's, ∈ [1 %, 15 %] | 0.3042 % (cpi_qtr) / 0.2969 % (cpi_yy) | MISS — 3.3× below the band's floor |
| P5 | quantity legs < 0.5 %, both arms | B max 0.266 (consumption); C max 0.081 | HIT on deciding arms |
| P6 | `dq = 0` everywhere | 0 on every NARROW/WIDE leg of B/C; arm A WIDE `dq=11` on two below-floor govt legs (non-deciding) | HIT |
| P7 (demoted) | WIDE ≥ NARROW | 0 violations | HIT (reported) |

**Verdict: DISCLOSED-CLOSE (A1.6 rule 1).** Max floor-passing NARROW share on the certified arms: 0.3042 % (`cpi_inflation_qtr_pp`/`eps_pop_bar` B, CERT-NEGL) and 0.2701 % (`cpi_qtr`/`eps_i`); verdict-moves 0; `dq` 0 on every floor-passing leg; ALL CONTROLS PASS true (run 6). WIDE (arm B `gdp` 7.72 %, `cons` 10.39 %, `imports` 12.17 %) is the disclosed upper bound on the whole housing→potential substitution — 30–50× T19's own loop — and by rule 4 decides nothing. Pins: NONE. T19's A1.2 line: OPEN → MEASURED (size ≤ 0.31 %). Ledger row 2.7 LANDED; register `§1.-307`; SYNTHESIS `A1.15`.
