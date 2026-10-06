# FINDINGS — the dd-twin SCALE-HYGIENE pass (S1–S4)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: efd99de3 (WORKING TREE DIRTY — this session) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-94. Executes the principal's ruling **S** (`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_AB.md` §4)
under the driver `research/sessions_archive/NEXT_SESSION_dd_twin_scale_hygiene.md`. Rule pre-registered in
`DECISION_RULE.md` (this folder) **after S1's inventory and before any change**, and not edited
after. Production (`dynare/`) untouched and authoritative; R6 holds; nothing committed, branched
or stashed.

Archives: `before/` (the §1.-88/§1.-91 green battery, 44 reports + the pre-change `dbase`),
`after_s3/` (the post-rescale, pre-port battery).

---

## §1 — S1: the inventory, and the driver's own prediction corrected

`dd_twin/probes/scale_inventory.m` (new) + `run_scale_inventory.m`. Every endogenous and
exogenous of the compiled model, max |value| over the inversion history and at Q346 of the
trend-ON baseline, against the double-precision residual floor `8·eps(S)` its scale implies.
Verdict `SCALE INVENTORY: MEASURED`.

**Before the pass** (`after_s3/../before` state — report re-run at 14:35):

| | |
|---|---|
| `S_max` | **2.7285e+08** — `AU_COE` |
| `S_min` | 1.0062e-04 — `pe_pq_piw` |
| span | **12.4 orders of magnitude** |
| `8·eps(S_max)` | 4.768e-07 against a typed wall of 1e-9 |
| variables with `8·eps(S) > 1e-9` | **7 of 162** (`AU_COE`, `AU_N`, `AU_YER`, `AU_ABS`, `AU_HH_COR`, `AU_X`, `AU_M`) |

⚠ **The driver's prediction that `AU_N` (~1.2e8 persons) was the largest scale is REFUTED by the
measurement and is recorded, not quietly re-scored.** `AU_N` peaks at 7.1361e+07; the largest is
`AU_COE` at **2.7285e+08**, because `AU_COE` is a NOMINAL flow carrying the price level as well as
the real trend and grows **776×** over the horizon against `AU_N`'s 4.9×. The equation that
actually floors the backward Newton is the level identity `AU_COE = AU_W*AU_N + res_AU_COE`
(`simulation/identities/model.inc`). The pass is unchanged by this — `AU_COE` was already on the
list — but it is the number the success criterion and the §5 horizon disclosure are read off.

---

## §2 — S2: the units map, verified at the bridge before anything downstream ran

Two bridges, named and applied **once per series at the point it is read**
(`dd_twin/data/build_dbase.m`): `M_PER_BN = 1000` (`$m → $bn`, every cvm flow plus `AU_COE` plus
the ABS capital anchor) and `PER_MILLION = 1e6` (`persons → millions`, `AU_N` and the head-count
log trends it is compared against). Everything derived — `AU_ABS`, `AU_REST_DEM`, `AU_HH_DIR`,
`AU_W`, the CES, `AU_IAD_L` — inherits the units and carries no second division.

**The double-bridge audit.** `blocks/supply.mod`'s two perpetual-inventory identities carried
`(AU_IB_M + AU_IB_NM)/1000` and `AU_IH/1000` because the stocks were `$bn` and the flows `$m`;
`build_dbase.m`'s `pim_stock` helper carried the same pair. Both are **removed** — with the flows
now `$bn` a division there is the double-bridge 1000× the §1.-84 `ik_closure_probe` was declared
VOID on. Asserted, not inspected: WALL 7 (capital accumulation) inverts to machine zero and its
negative control still fires.

`dd_twin/probes/scale_map_check.m` (new) scores the map series by series against the archived
pre-change bridge, **before any block was re-estimated**. Verdict `SCALE MAP CHECK: ALL PASS`:

* 18 level movers at their predicted ratio, worst deviation **2.2e-16** (`AU_N` ÷1e6, `AU_W`
  **×1000** — the two bridges composing, in the readable unit `$'000 per employee per quarter`,
  ≈ 24 at launch);
* 7 log-level movers at their predicted additive shift, worst deviation 3.5e-14;
* the two **composition invariants** — the objects built from BOTH bridges at once, and the reason
  the map is written as two bridges rather than a list of divisions — hold exactly:
  `AU_ELS_L` 3.46e-14, the price target's ULC object `log(AU_W) − AU_PROD_TR` **2.62e-14**, the
  price host's `log(AU_COE/AU_YER)` 2.22e-16, and `AU_COE = AU_W*AU_N` in the new units 2.84e-14;
* 12 untouched series **bit-identical**, 3 derived-from-movers within Tier A;
* the demand identity closes at 1.14e-13 on the bridge;
* the negative control fires (`AU_N` scored against a deliberately wrong 1/1000 reads 9.99e-01).

⚠ **A defect in the PRE-REGISTERED RULE, recorded rather than erased.** `DECISION_RULE.md` §2's
*table* omitted `AU_EFF_L`, while §2's own composition argument named its shift explicitly ("the
CES efficiency inversion `lE = log(el^{1/ξ}/L_act)` moves by **+L6** because `L_act = AU_N·hrs`
moves by −L6"). `AU_EFF_L` **is** that `lEbar`, so the prediction existed and the table was
incomplete; the first run of the check scored it in the bit-identical list and it read
**1.3815e+01 = L6 exactly**. The rule is not edited after the fact — the check was re-tiered and
this paragraph is the record. Two further rows (`AU_Y_GAP`, `AU_PIW_GAP`, `AU_H_Q_YER`) were
mis-tiered the same way: they are DERIVED from moved objects, so re-dividing before taking the log
re-rounds them at 1e-16..1e-13, and bit-identity was the wrong tier — Tier A (1e-10) is.
`AU_EFF_L`'s +L6 is also why `AU_ELS_L` is invariant **inside the compiled model** as well as in
the bridge: `supply.mod:148` writes `AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1 − AU_UBAR/100)`.

**One wall restated, not widened (§5 of the rule, and disclosed there before it was made).**
`pilot_gate` WALL 2's threshold was the literal `1e-9*1e5` — a wall DERIVED as "1e-9 relative on
cvm levels ~1e5" and then frozen. Left alone it would have become **100× looser in the relative
terms it was written in**. It now measures the identity's own scale from the data it is read on
(§1.-81's doctrine), and both numbers are printed so the change is visibly a tightening:
the restated wall is **6.940e-07**, and the retired literal 1.000e-04 would now be **144× looser**.
Measured residual: **1.164e-10 → 2.274e-13**.

---

## §3 — S3: the full re-estimation and the battery diff-read

`run_pilot` (full chain: bridge → Design II mints → 15 block estimations → aggregate → gate →
four parity exercises). **Every token green-or-attributed, exactly as `before/`:**

| report | token |
|---|---|
| `pilot_gate` | `PILOT GATE: ALL PASS` |
| `monetary_irf` | `WALLS MISS — EXPECTED AT THIS STAGE, ATTRIBUTED` |
| `tot_parking` | `ALL WALLS PASS` |
| `govt_shock` | `WALLS PASS — crowding-out attributed` |
| `cutover_package` | `ALL WALLS PASS` |
| `step5_belief_layer` | `ALL PASS` |
| `consumption_design2_mint` | `DESIGN II MINT: ALL PASS` |

**Diff-read against `before/`, all 44 reports, stamps ignored: 28 content-identical, 16 differ,
0 missing — and every difference is a predicted mover or a tier-B re-rounding.**
`parity/monetary_irf_report.txt` — the whole eight-leg IRF exhibit — is **content-identical**,
which is the single strongest statement the pass can make: the twin's monetary transmission is
untouched by the units.

### The movers, each closed in arithmetic rather than argued

| object | before | after | Δ | predicted |
|---|---|---|---|---|
| `au_exp_tar_const` | +10.5778128881 | +3.6700576091 | −6.9077552790 | **−L3** ✓ |
| `au_binv_tar_const` | +2.1222101555 | −4.7855451234 | −6.9077552789 | **−L3** ✓ |
| `au_dwl_tar_const` | +1.6700912655 | −5.2376640134 | −6.9077552789 | **−L3** ✓ |
| `au_mining_tar_const` | −3.0158282966 | −9.9235835756 | −6.9077552790 | **−L3** ✓ |
| `au_ces_gamma_l` | +4.4738236926 | −2.4339315863 | −6.9077552789 | **−L3** ✓ |
| CES normalisation γ = Y/K | 87.6914 | 0.0877 | ÷1000 | ✓ (re-derived in the bridge) |

(`−L3 = −6.9077552790`; every deviation is at the reports' own 10-decimal print precision.)

* **`au_emp_tar_const` moved by neither L3 nor L6 — and it is closed exactly.** The employment
  O-target regresses `AU_N_O` on `AU_NSTAR_L` with **both** the constant and the scale estimated,
  and both sides move by −L6, so `Δconst = L6·(scale − 1)`. Measured Δ = −0.0428551616 implies
  `au_emp_scale` = **0.996898039966**; the block reports `au_emp_scale` = **+0.9968980400**,
  unchanged. Agreement to ten significant figures.
* **`au_consumption_tar_const` and `au_imp_tar_const` did NOT move, and that is the prediction
  too**: both targets carry their driver at an elasticity **imposed at 1** (`au_hh_dir` = 1;
  `beta_m_ne` = 1 on `AU_IAD_L`), and driver and left-hand side both move by −L3, so the constant
  is invariant by construction.

### Tier B, and it is small

Estimated speeds and the frozen-literal mints move in the 8th significant figure — the optimiser
path under re-rounded logs, well inside the pre-registered 1e-6: `au_ecm_pac_binv` 1.4e-7 rel,
`au_ecm_pac_ih` 4.1e-8, `au_ih_dy` 9.5e-8, `au_ecm_pac_mining` 3.5e-8, `au_binv_ygap` 2.1e-8,
the `h_pac_*` literals 1e-13..4e-8 relative, the growth-neutrality scalars ~1e-7. Every Design II
mint file and the whole `step5_belief_layer` bijection are **content-identical**, so the frozen
`h_pac_*` reproduction against `dynare/au_pac.mod` did not move at all.

### What the pass bought on the backward Newton, measured

| | before | after |
|---|---|---|
| `pilot_gate` WALL 2, `max|res_AU_YER|` | 1.164e-10 | **2.274e-13** (512×) |
| `govt_shock` demand-identity residual | 1.382e-10 | **7.816e-14** (1768×) |
| `tot_parking` `T_valid` (the no-shock ladder's reachable horizon) | **400** (the 520 rung died at Q457) | **520** — the 520 rung now solves |
| `scale_inventory` `S_max` | 2.7285e+08 | **2.7285e+05** |
| variables with `8·eps(S)` above the typed 1e-9 | **7 of 162** | **0 of 162** |
| span | 12.4 orders | **9.4 orders** |

`tot_parking`'s `T_shk` = 346 with T2 = 7.760e-09 and T3 = 0.994900 are **identical** to `before/`,
and the §1.-82 drift re-injection control still fires at Q30. Two report lines moved for stated
non-model reasons: WALL 1's "worst" label switched from `AU_U_GAP` to `AU_U`, which are an exact
tie at 1.077e-07 on **both** sides (`max` picked the other tie-winner; the number did not move);
and WALL 10's negative control fell 1.198e-05 → 5.073e-06 because it is `1e-6 ×` a log level that
moved by −L3 — it still fires at 5e+06 times its wall.

**Criteria 1–4 of `DECISION_RULE.md` §4: MET.**

---

## §4 — S3's PF half: ⚠ THE PASS REVEALS THE LAST TYPED ABSOLUTE LITERAL IN THE PF HARNESS

`run_pf_battery`: **`PF PHASE-0 PROBE: PASS`** (unchanged). **`pf_phase2_probe` ABORTS** at its
PESTAR seed solve — `pf_solve_ramp`'s rung 100 stalls **bit-exactly** at 3.97881e-09 for 195
Newton iterations against a wall of 1e-9. §6.2 / §6.3 / §6.5 therefore did not run.

This is **not** a model change and **not** a regression in the twin's own correctness assertion.
It is measured, not argued — `dd_twin/probes/pf_stall_probe.m` (new), which walks the ramp and
prints Dynare's absolute reading and the twin's relative one side by side:

| rung | ok | iter | max\|endo\| | wall `dynatol.f` | abs resid | worst abs eq | **rel resid** | worst rel eq |
|---|---|---|---|---|---|---|---|---|
| 50 | true | 7 | 1.1018e+04 | 1.0000e-09 | 1.8190e-12 | `AU_K`@6 | 4.7568e-16 | `AU_PI_GAP`@4 |
| 100 | **false** | 201 | 1.4970e+04 | 1.0000e-09 | **3.9788e-09** | **`AU_COE`@100** | **2.2124e-12** | `AU_COE`@100 |

Set beside the **pre-change** record in `before/probes/pf_phase2_report.txt` (LEG B), the reading
is unambiguous:

| | before | after |
|---|---|---|
| absolute residual, worst on `AU_COE` | **3.725e-09** | **3.9788e-09** — *essentially unmoved* |
| the derived wall it was judged against | 5.960e-08 | **1.000e-09** |
| verdict | converged (5 iterations) | **fails at maxit** |
| relative residual, the twin's own assertion | 2.197e-14 | 2.2124e-12 — **passes its 1e-10 wall on both sides** |

**What this says, `[stated]`.** `pf_solve_twin`'s wall is `max(1e-9, 8·eps(scale))`. The `max`'s
1e-9 floor was written so the derived wall could never be *tighter* than §1.-80's typed value, and
it was inert while `8·eps(scale)` dominated — which it did only because the scale was unhygienic.
Now that the scale is hygienic the floor **binds for the first time**, and the achieved absolute
residual of the stacked PF Newton **did not fall with the units** (3.725e-09 → 3.979e-09 on the
same equation), so a wall that used to sit 16× above the reachable residual now sits 4× below it.
**The `max(1e-9, …)` floor is the last typed absolute literal in the PF harness, and it is the
same class of object this whole pass exists to remove, one level down.** `pf_solve_twin`'s own
header already states the doctrine — *"TOL_ULP = 8 is a stated safety factor and is NOT what does
the work: the correctness assertion is the RELATIVE residual `d.relres`"* — but
`pf_phase2_probe`'s `assert(dP.ok, …)` gates on Dynare's **absolute** status, not on `relres`.

**⚠ NOTHING WAS CHANGED HERE, AND THAT IS DELIBERATE.** `DECISION_RULE.md` §5 set the standard for
a wall restatement in this pass — *"the restated form must be shown to be TIGHTER than the literal
it replaces"* — and every candidate fix for the PF wall is **looser** at the failing rung. Making
it anyway would be tuning a wall to pass, which is the one thing this migration's discipline
forbids. It is a **wall redesign**, and wall redesigns in this project are the principal's
(§1.-85's ladder criterion, §1.-87's `T_valid` — both went to a checkpoint). It is presented in
`DECISION_MEMO.md` with options, not taken.

⚠ **Two tracked PF reports on disk are from this aborted run** and no longer carry their §1.-88
content: `probes/pf_phase0_report.txt` (a complete, PASSING re-run) and
`probes/pf_phase2_report.txt` (**truncated at the abort — it has no verdict token**, so judging by
token correctly reports "not passed"). The §1.-88 originals are in `before/probes/`; the other
three PF reports (`pf_monetary_irf`, `pf_e2_e3`, `pf_gates_twin`) were never reached and stand
untouched at their §1.-88 vintage.

**Criterion 5 of `DECISION_RULE.md` §4: NOT MET — measured, attributed, and referred.**

---

## §5 — S4: the port re-applied, and K6 read again

`python3 research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/apply_port.py` (verbatim, reproducible; it extends
`pe_eval_names.m` and `pilot_gate` WALL 6 itself), then the full `run_pilot`. ⚠ The port is
**scale-neutral by construction** and this was checked before it was applied: `AU_YH_RATIO` is
built entirely from `AU_Y_GAP` and `AU_U_GAP`, both scale-invariant, and its loadings come from
`dynare/aux/model_object.json` (production, which did not move).

### K6 — the wall that killed the pilot at §1.-90

| | §1.-90 (killed) | §1.-94 (now) |
|---|---|---|
| `tot_parking` shocked path | **Newton death @Q312 < T_ec 346**, script crashed | **`T_shk` = 346 = requested** |
| `T_valid` | (unreached) | **520** ≥ `T_ec` 346 |
| WALL T2 (mining parks) | unevaluable | **7.760e-09** (wall 1e-6) — identical to the unported twin |
| WALL T3 (long-run elasticity) | unevaluable | **0.994900** = the imposed `theta_ibm`, exactly |
| token | kill clause fired | **`PARITY 2: ALL WALLS PASS`** |
| `pilot_gate` | ALL PASS | **`PILOT GATE: ALL PASS`** |
| WALL 6, the 6-member companion | all 3 ll components loaded | **all 5 consumption ll components materially loaded** (ratios 6.31 / 0.260 / 0.202 / 0.094 / 0.239) |
| parity 1 consumption | −0.6170 % @Q31 = **84.79 %** of certified | **−0.616968 % @Q31 = 84.79 %** — reproduced |
| signs + `fx_ok` | all 8 pass | **all 8 pass** |
| `govt_shock` / `cutover_package` | — | `WALLS PASS` / `ALL WALLS PASS` |

### Probe A — the single number the pass was ruled on

`PROBE A: FULL HORIZON`. **`D = 347` of 346**, at the **UNCHANGED** typed `dynatol.f = 1e-9` and
`maxit = 200`, and **identically in all four numerical configurations** (maxit 1000 → 347;
dynatol.f 1e-8 → 347; both → 347). At §1.-93 the same port on the same shocked path died at
**Q312**, and only a loosened 1e-8 reached the horizon. The NAIRU sweep now moves nothing:
δ = 0 / 0.05 / 0.10 / 0.25 / 0.50 pp all give D = 347 — where at §1.-93 it read 312/321/347/347/347
and that pattern was read (correctly) as *floor luck, not slack closure*. **The floor luck is
gone because the floor is gone.**

⚠ **The probe's control and its verdict ladder were RESTATED, NOT WIDENED — the ninth instance.**
Its control asserted `D` inside the §1.-92 death bracket (300, 312], which the pass was ruled to
falsify; a control may not assert what the change exists to remove, and may not be deleted either.
The historical bracket is still **printed** as the before/after record and no longer gates; the
protection it actually provided — that `D` is parsed from the Newton and not defaulted to `T+1` by
a swallowed error — is restated against an independent, **visibly-failing** leg: an unreachable
`dynatol.f = 1e-13` **must still kill the path**, and it does, at **D = 5**. The verdict ladder
gained the rung it never had (`FULL HORIZON`), because every branch it shipped with described a
path that dies and it would have called this outcome `MARGINAL`.

**Criteria 7 and 8 of `DECISION_RULE.md` §4: MET. Criterion 9 (K7, the PF half) is blocked by §4
and is not scored.**

---

## §6 — What is left standing, and what is not

* **The §1.-90 kill's mechanism is removed and measured**: the consumption state port now passes
  its full K-ladder including K6, at the unchanged tolerance, and buys the same
  71.55 % → 84.79 % of certified monetary parity it bought at §1.-90.
* **The §1.-93 attribution is CONFIRMED, not merely consistent**: the kill was the
  absolute-tolerance class. Paying it as scale hygiene — with no tolerance loosened anywhere —
  removed the death, and the same pass independently moved `T_valid` 400 → 520 on the *unported*
  twin, which the port had nothing to do with.
* **D1 (the NAIRU) remains an unpaid ECONOMIC debt** and is untouched: under the port a permanent
  +10 % commodity level still opens `AU_Y_GAP` +5.8 % and `AU_U_GAP` −4.54 pp at Q346, bounded
  (every 20-quarter growth ratio 0.975–1.003, no geometric flag) but large. That is a **stage-3
  comparator finding** to carry into the `eps_tot_perm` legs of the cutover package and into
  stage 5, exactly as §1.-93 said — it is not a wall, and it did not kill anything.
* **NOT paid, and now named precisely**: the PF harness's `max(1e-9, …)` absolute floor (§4).
* **NOT paid, unchanged**: D3, the nominal price level's unit root, which is why the fix is
  horizon-bounded (`DECISION_RULE.md` §5 — the typed wall is valid past `T_ec` 346 and the
  ladder's working Q400, and stops being valid around Q460).
