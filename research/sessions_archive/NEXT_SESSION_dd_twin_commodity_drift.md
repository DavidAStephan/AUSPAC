# NEXT SESSION — dd-twin: the commodity-price drift, and the terminal-regime `g_prod`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81 is uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Principal-directed. Takes up register **§1.-81** — which ran three linked investigations in one
session and ended by finding, in answer to a principal question about sectoral productivity, the
object that has been driving the twin's long-run instability all along.

**Read first, in order:** register §1.-77 → §1.-81 (§1.-81 is long and has three marked
continuations: the PF horizon, "ITEM 3", and "ITEM 3 STEP (i)"); `dd_twin/README.md` — every
measured trap, read it *before* writing anything; then the four memos under
`research/model_build/dd_twin_port/dd_twin_pf_terminal_2026-08-21/` and `research/model_build/dd_twin_port/dd_twin_bgp_2026-08-21/`, of which
**`FINDINGS_step_i.md` is the one this prompt continues**. Memory:
`project_dd_twin_pf_horizon_2026_08_21`, `project_dd_twin_pf_twin_2026_08_20`,
`reference_ecbmc_appendixe_no_leads`.

⚠ **The tree is DIRTY and §1.-81 is NOT COMMITTED.** Everything below builds on uncommitted work.
Leave it dirty; the human commits.

---

## WHERE THREE SESSIONS OF STABILITY WORK GOT TO

The twin has been unstable at long horizons since §1.-72 first found it has no balanced growth
path. Three sessions chased it and each moved the attribution. **The short version: every
explanation offered before this session was wrong, and the object that was actually doing it was
found by accident at the very end.**

| session | what it concluded | status now |
|---|---|---|
| §1.-77 | the degenerate baseline is the ESTIMATED IMPORT ELASTICITY (1.73) on absorption | **REFUTED at §1.-78 by measurement** |
| §1.-78 | it is a LEVEL of the output gap in a growth equation, closing a positive feedback loop | **CORRECT and fixed** — but it was not the whole story |
| §1.-80 | the forward (PF) twin fails at 2T because of the TERMINAL CONDITION | **REFUTED at §1.-81** — it was an absolute convergence wall below the double-precision floor |
| §1.-81 ITEM 3 | it is the I/K stock–flow closure (§1.-77's named debt) | **RULED OUT on evidence** — neither investment block leads |
| §1.-81 ITEM 3 | it is imports, because the I-O index re-weights the components | **REFUTED by its own test** — the index explains 0.132 of a measured 1.014 %/q |
| **§1.-81 close** | **the real commodity price drifts at +1.0 %/q forever, and that is 100 % of mining's target drift** | **the current attribution, and what this session implements** |

### What §1.-81 established, and what it cost to establish

**(1) The PF 2T failure was a mis-specified wall, not economics.** `sim1.m:151/158` accepts on
`norm(res,'Inf') < dynatol.f` — **absolute** — and 1e-9 is **0.54 ULP** of the scale `AU_COE` is
written on (1.516e+07). The ladder residuals are *exact* ULP multiples of the offending equation's
own scale, so **the wall was below the representable floor from T = 120 up and T = 120/140 passed
on rounding luck**. Replaced by a derived scale-aware wall plus a **relative**-residual assertion
(`pf_solve_twin`, `pf_resid_twin`). The 2T solve now converges in 10 iterations at the same
residual. Third instance of the §1.-73 lesson.

**(2) LEG C still fails, and the reason is the dd form.** The error profile grows steadily from Q5,
which a terminal wedge cannot do — it is truncation of the **forward sums themselves**. Decisive:
mean ΔTARGET over four disjoint 20-quarter windows has spread/|mean| up to **2.82**, so the targets
have **no asymptotic drift** and **no constant terminal condition is correct**. Cross-checked
against ECB-MC: production's REGIME==1 recursion is bit-identical to the twin's transform, and it
works there because production's targets are **gap-space** objects with mean-zero changes; ECB-MC
gets there by loading the trending target **only at lag** so the PV operator runs on a bounded gap.
The twin has neither device.

**(3) The twin's forward baseline had no trends in it at all.** `twin_baseline` froze every
exogenous at its terminal value, so `AU_NSUP_L` / `AU_LSUP_L` / `AU_EFF_L` / `AU_WDR_L` grew at
**exactly 0.000e+00** on the projection against historical drifts of 0.447 / 0.380 / 0.316 /
1.064 %/q. **Every gate, parity exercise and PF probe ever run in this twin ran with no population
growth, no efficiency growth and no world demand growth.** `opts.trend` was added, **default
false**, extrapolating the four at their own measured drift.

**(4) What that was worth, and what it isolated.** Mean |differential vs GDP| **0.4131 → 0.2619**
(37 % down); worst **0.6747 → 0.6940** — it does *not* improve, because `AU_IB_M` takes over.
`AU_X` at **−0.591 → −0.040** is the mechanism's proof (exports are driven by world demand, which
was frozen). **Step (i) isolated mining rather than merely predicting it.**

**(5) ⚠⚠⚠ And then the principal asked whether the long-run productivity assumption is equal
across sectors. It is — and checking it found the actual culprit.**

---

## ⚠⚠⚠ ITEM 1 — THE COMMODITY-PRICE DRIFT. THIS IS THE WHOLE POINT OF THE SESSION.

### The finding, and the arithmetic is exact

The twin's real commodity price is a random walk **with drift**
(`dd_twin/simulation/estimation/mining/model.inc:11`):

```
AU_PCOM_L = au_pcom_drift + AU_PCOM_L(-1) + res_AU_PCOM;     au_pcom_drift = 0.010012
```

so the **real** commodity price level rises **1.0 %/q forever**. Mining investment's target loads
it at `theta_ibm = 0.9949`:

```
AU_IB_M_O = res + au_mining_tar_const + AU_PCOM_L*theta_ibm + au_ibm_leff*AU_ELS_L
```

| | |
|---|---|
| `AU_IB_M` target drift, measured §1.-81 (spread **0.00** across four windows) | 0.9961 %/q |
| `au_pcom_drift` | 1.0012 %/q |
| ratio | **0.9949001** = `theta_ibm` to seven significant figures |

**100 % of mining's target drift is the commodity-price drift.** That single object explains: why
mining's target drift is *exactly* constant (it is deterministic by construction); why the mining
share of GDP reaches **1.1117** by Q400 and leaves the `[0.5×, 2×]` band at **Q32**; why `AU_IB_M`
was the **only** block that got *worse* under trends-on; and why it is now the binding block.

### ⚠⚠ Production does not do this, and says so in its own comment

`au_pac.mod:2374`:

```
pcom_bar = pcom_bar(-1) + eps_tot_perm;   // long-run real commodity-price trend LEVEL (driftless RW; SS=0)
```

and the observed price error-corrects to it (`:2376`, at `lambda_pcom`). **In a no-shock projection
production's real commodity price is FLAT. The twin's rises 1 %/q forever.** Permanent
terms-of-trade movements in production happen through `eps_tot_perm` shocks to the trend — which is
exactly what the twin's inversion machinery already recovers into `res_AU_PCOM`.

### ⚠⚠⚠ THE HARD PART, AND DO NOT SKIP IT: `au_pcom_drift` IS A SIGNIFICANT ESTIMATE

It is **estimated by `dyn_ols`** (`dd_twin/blocks/mining.m:36`), not calibrated. The standing rule
is **never impose a stylised fact against a significant estimate** (CLAUDE.md, lesson of 2026-06-14), and
setting it to zero looks exactly like that. **The justification has to be made properly or not at
all:**

> The claim is **not** that the in-sample drift is zero — it is not, and Australia's terms of trade
> genuinely rose over 1993–2011. The claim is that **a relative price cannot grow without bound on
> a balanced growth path**, which is theory, and the coefficient policy is *impose theory targets,
> estimate speeds*. Production imposes exactly this restriction and documents it. The historical
> rise is then carried where production carries it — as **permanent shocks to a driftless trend**,
> which the residual inversion already recovers — rather than as a permanent growth rate.

**Write that argument into the block, not just into the report.** A future session that finds
`au_pcom_drift` pinned at zero with no reasoning beside it will re-estimate it.

### Two implementations, and the measurement decides

**Option A — driftless RW (minimal, exactly production's `pcom_bar`).** Drop the drift term;
`res_AU_PCOM` carries the history. One line, and the no-shock projection goes flat.

**Option B — port production's TWO-object architecture.** A driftless trend `AU_PCOM_BAR` plus an
observed `AU_PCOM_L` that error-corrects to it at production's `lambda_pcom` = **0.10** (`au_pac.mod:1541`; READ from
`model_object.json`, never typed). Richer, and it is what production actually has — the observed
price can deviate persistently while the long run is anchored.

⚠ **Do A first and measure it**, because it is the minimal change that tests the diagnosis. Only
go to B if A leaves the ToT dynamics visibly wrong — and say which, on evidence. §1.-78 lost an
attribution by changing two things at once.

### What to measure, before and after, in one staged run

* `bgp_probe` — the growth differentials (worst AND mean; both, per §1.-81, because the worst is
  dominated by one block and quoting it alone misleads), and `T_valid` on the **finer** partition.
  Prediction to write down **before** running: `AU_IB_M`'s differential collapses from +0.694 and
  the finer-partition `T_valid` moves off Q31 for the first time.
* `pilot_gate` — all eleven walls. ⚠ The mining block re-estimates, so `au_mining_tar_const` and
  the frozen `h_pac_mining_*` literals move; **Tier-3 Leg A and gate WALL 5 are the guards.**
* `parity/tot_parking` — WALL T6 and the mining EC legs. This shock *is* a permanent ToT shock, so
  it is the most exposed exercise in the twin.
* `parity/run_parity` and `cutover_package` — the 46/56 sign matches.

---

## ITEM 2 — THE TERMINAL-REGIME `g_prod`, and it is a separate pass

⚠ **Do not do this in the same pass as ITEM 1.**

`opts.trend` currently extrapolates `AU_EFF_L` at its **full-sample** mean, 0.3158 %/q. That is
wrong on BGP logic and §1.-81 says so: `AU_EFF_L` is the wp1044 Eq-7 **broken deterministic trend**
with breaks at **2002Q2 and 2008Q3**, regime growths **0.9146 / 0.2146 / 0.1442 %/q**. A
full-sample average across a structural break describes **no regime the economy was ever in**,
least of all the one it is heading into.

| candidate | %/q | %/yr | what it is |
|---|---|---|---|
| post-2008 regime | **0.1442** | 0.58 | where the economy currently is — the BGP-consistent choice |
| full sample (shipped) | 0.3158 | 1.26 | an average across two breaks; no regime |
| production's `g_lambdaN` | 0.40 | 1.60 | calibrated; "the three regimes bracket it" |

**The recommendation is the terminal regime, 0.1442**, with the choice disclosed as a calibration.
⚠ But note what it does downstream: `g_y = g_prod + g_pop` then falls to ≈0.49 %/q against
production's 0.75, so the twin and production would no longer agree on total trend growth — and
§1.-81 measured that on the one **like-for-like** comparison (`g_y`, real GDP growth against real
GDP growth) they currently agree to **−0.0363 %/q**, inside the pre-set band. **That tension is
real and is the principal's call, not the implementer's.** Measure both, present both, do not pick
silently.

⚠⚠ **And do not repeat §1.-81's own mistake here.** Its pre-registered comparison of `g_pop` and
`g_prod` against production was **defective — an object mismatch**: production's `g_pop` is
*population* growth while the twin's `AU_NSUP_L` is *trend labour supply ex-NAIRU* (population ×
participation, and participation rose); production's `g_prod` is output per head while the twin's
`AU_EFF_L` is labour-**augmenting** efficiency. Only `g_y` is like-for-like. A comparison between
different objects is not a disagreement to adjudicate.

---

## ITEM 3 — only after ITEMs 1 and 2 land

In the order the dependencies allow, from §1.-81 (18):

1. **Decide whether to flip `opts.trend` to default true.** It changes the object every gate and
   every parity exercise reads, so it is a principal ruling with the before/after published — which
   §1.-81 produced and did not act on.
2. **Then the I/K stock–flow closure**, production's form
   `dln_k = (1−δ−g/100)·dln_k(-1) + (δ+g/100)·(dln_i − g_i)` (`au_pac.mod:2364`). ⚠ It **cannot**
   be written before the common growth rate exists, because the `g` in it *is* that rate — which is
   why §1.-77's named debt could never have been the first step.
3. **Re-derive `T_valid` on the finer partition** and re-read every long-run wall against it, as
   one deliberate staged change with before/after published. ⚠ §1.-81 measured that
   `tot_parking`'s `T_valid` = 168 **nets a rising mining share against a falling non-mining one
   inside one aggregate** — mining alone leaves the band at **Q32** — so every long-run wall read
   at Q168 sits on a path where mining is 4.7×–13.3× its launch share.
4. **Only then re-run `pf_phase2_probe`.** Its ladder already reaches **3.310e-04** relative
   between T = 140 and 160 — inside the 1e-3 wall. What fails is monotonicity and the shorter
   horizons, both the same drift problem.

---

## Everything already measured — do not rediscover it

Beyond `dd_twin/README.md`, which carries the full list:

- **The convergence wall is DERIVED now, and the assertion is the RELATIVE residual.** `dynatol.f`
  is absolute; on this model 1e-9 is 0.54 ULP of `AU_COE`'s scale. Use `pf_solve_twin` /
  `pf_resid_twin`; do not write a new absolute tolerance.
- ⚠ **`AU_COE` carries a scale of 1.516e+07** in a Newton vector that also holds PAC auxiliaries at
  ~1e-4. The "$bn not $m" doctrine was applied to the capital stocks and never to this flow. A
  hygiene debt, but the next absolute tolerance anyone writes will hit it.
- **`sim1` never solves the terminal column** — a converged solve's last column is still whatever
  the caller put there. Use `pf_grow_continue`, never a pad of `endo_simul(:,end)`.
- **The MCE variable map is not a bijection in either direction.** 39 MCE variables had no initial
  condition at all; 3 of 6 shared-by-name auxiliaries held different values. `pf_map_twin` rebuilds
  them from the model's own `dynamic_set_auxiliary_series`.
- **Dynare 7 runs a homotopy loop by default** over `oo_.steady_state`, which the twin lacks. Set
  `no_homotopy`.
- **The terminal PE is a property of the MODEL, not of the truncation point** — derived per run it
  took LEG C from 4.977e-03 to 5.054e-02. And **one pass is not a derivation**: the map is a
  contraction of modulus ~0.56.
- **A constant-zero terminal condition is horizon-independent by construction and therefore
  FLATTERS LEG C.** The lowest LEG C number is not the best terminal condition.
- **`AU_G` already satisfies the BGP condition** (differential −0.0008 %/q) because its target is
  keyed to GDP. It is the twin's own worked example. ⚠ The generalisation is **not** "key every
  target to GDP" — that is economics by convenience.
- ⚠ **`AU_UBAR` must never be extrapolated as a growth rate.** It is a RATE in pp; its real
  −0.0326 pp/q drift over 400 quarters puts the NAIRU at −9 %. A trend in a rate is not a growth
  rate.
- **The LR productivity assumption is COMMON ACROSS SECTORS and production imposes it** — one
  `g_lambdaN = 0.40`, appearing in every industry's potential output (`:2419` mining, `:2425`
  non-mining, `:2437` dwellings, `:2506` farm) and netted out of every employment leaf. There is no
  sectoral productivity heterogeneity to model.
- **A control whose PREMISE is wrong must be RESTATED, not widened — six times now** (§1.-74 T4,
  §1.-76 T6, §1.-79 EH, §1.-81 LEG C, §1.-81's adding-up control, §1.-81's `AU_UBAR` control).
  Before widening anything, ask what it was written to assert and whether that is still the claim.
- **Judge by the report FILE's final token**, never the exit code. MATLAB segfaults at teardown
  after a PF run.
- ⚠ **Call twin scripts BY NAME with the right folders on the path, never via `run()`.**
  `run_gate_only.m` does not add `dd_twin/` itself, so `pval` is undefined under it — met and
  recorded at §1.-81.

## Named, unresolved — carried forward

- **What carries the import drift?** The I-O scale driver explains 0.132 %/q of a measured
  1.014 %/q. The residual is inside the import target — its constant, the relative-price component,
  or the growth-neutrality term.
- **The dwelling capital stock is shrinking** (`IH/KH` = 0.0065 against `au_delta_h` = 0.0072).
  Target-drift artefact or genuine mis-specification, untested.
- **Why does the trend-ON baseline solve only to Q240** where trend-OFF reaches Q400?
- **The NAIRU is not structural** (§1.-76/§1.-79) — still the binding debt on WALL T6, and §1.-76's
  circularity result bounds how it can be paid.
- **The rate channels are too weak** (§1.-79); the EH joint-expectation debt (`financial.m`).
- ⚠ **Standing for the principal, untouched:** `au_pac.mod:2489`'s comment contradicts its own
  equation at `:2147` (`ib_hat` keys off capital-inclusive `ln_QN_nm_cyc`; long-run user-cost
  elasticity 0.8255 rather than `sigma_nm` = 0.5366, a 53.8 % amplification). Flagged since §1.-77.

## Hard rules

- **Production untouched**: `au_pac.mod`, `dynare/` gates, pins, the RDP. `CURRENT_IRF_PINS.txt`
  and `research/comparators/standard_shocks_2026-08-19/` are **read**, never regenerated. R6 holds, and applies
  twice over to anything PF — a PF path certifies **existence only, never uniqueness**.
- **NEVER commit/push/branch/stash unless the principal asks.** Leave the tree dirty and report.
  ⚠ §1.-81 is uncommitted; this session builds on a dirty tree.
- **One change at a time, measured**, with the before/after published. §1.-78 spent a
  four-configuration sweep recovering an attribution lost by changing two things at once.
- **Pre-register the decision rule before the measurement**, in
  `research/<topic>_<date>/DECISION_RULE.md`, and do not edit it afterwards. A test whose
  interpretation is chosen after the result is not a test. §1.-81 did this three times and it
  ruled out the named debt twice.
- **Every new wall needs a negative control that can be seen failing.**
- Coefficient policy: impose theory targets, estimate speeds, disclose calibrations. **Never impose
  a stylised fact against a significant estimate** — see ITEM 1's justification, which is the one
  place this session deliberately imposes over an estimate and must argue for it.
- **Nothing inert ships.** A parameter declared into the compiled model and read by no equation is
  the Check-J failure mode this repo has hit three times.
- Register: one entry per session under §1, `[dd-twin]`-flagged, evidence beside it; memory
  updated; claims marked `[stated]` / `[inferred]` / `[assumed-absent]`.

## Reproduce the current state

```
matlab -batch "run('dd_twin/run_pilot.m')"                        # everything (13 blocks, gate, 4 parity)
# probes — CWD = dd_twin/model, called BY NAME:
P="addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; \
   r=fileparts(pwd); addpath(r,fullfile(r,'parity'),fullfile(r,'probes'),fullfile(r,'model'),fullfile(r,'gates'));"
matlab -sd dd_twin/model -batch "$P pf_phase3_probe"    # the ULP ladder      -> MEASURED
matlab -sd dd_twin/model -batch "$P pf_phase2_probe"    # the forward twin    -> FAIL (LEG C)
matlab -sd dd_twin/model -batch "$P bgp_probe"          # the BGP decomposition -> MEASURED
matlab -sd dd_twin/model -batch "$P trend_probe"        # step (i)            -> MEASURED
matlab -sd dd_twin/model -batch "$P dynare('consumption_joint','stochastic','nopreprocessoroutput','notime'); pilot_gate"
```

Current tokens: `PILOT GATE: ALL PASS` (eleven walls, re-run 2026-08-21 after the `twin_baseline`
change — the default-off path is unchanged); `PF PHASE-2 PROBE: FAIL` (LEG C, and its restated
ladder); `BGP PROBE: MEASURED`; `TREND PROBE: MEASURED`;
⚠ `PARITY 2 (permanent ToT parking): WALL FAILURE` (T6 — attributed to the non-structural NAIRU,
**not to be widened**; and note this is the exercise ITEM 1 most exposes).
⚠ **That parity token is from the PREVIOUS session's run (stamp 2026-08-20 21:18) and was NOT
re-run at §1.-81** — the `twin_baseline` change is default-off so it should be unchanged, but a
gate report is not proof the gate ran (§1.-2). **Re-run the parity battery before reading any of
its numbers as the baseline for ITEM 1.**
