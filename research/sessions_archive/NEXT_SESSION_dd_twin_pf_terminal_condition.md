# NEXT SESSION — dd-twin: the PF TERMINAL CONDITION, and the horizon headroom it has to fit in

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Takes up from register **§1.-80**, which built the PF twin and got it solving, and stopped at
exactly one object. Scoping **§6.2** (twin-PF vs ll R1/R2), **§6.3** (E2 double shock, E3 forward
guidance) and the PF half of **§6.5** are all still blocked, but they are no longer blocked on
*"can the twin do perfect foresight at all"* — that is answered, bit-exact. They are blocked on
the terminal condition.

**Read first, in order:** register §1.-77 → §1.-80; `dd_twin/README.md` (every measured trap —
read it *before* writing anything); then the three memos under
`research/model_build/dd_twin_port/dd_twin_import_elasticity_2026-08-20/`, of which **`THE_PF_TWIN.md` is the one this
prompt continues**. Memory: `project_dd_twin_pf_twin_2026_08_20`,
`project_dd_twin_taylor_rule_2026_08_20`, `project_pfmode_implemented_2026_08_20`,
`project_pf_phase2_jumper_validation_2026_08_20`.

---

## WHERE §1.-80 GOT TO, IN ONE TABLE

| | |
|---|---|
| PF solves the twin **without a steady state** | **PASS**, `pf_phase0_probe`, worst \|PF − backward\| = **0.000e+00** |
| the MCE transform (10 PAC hosts, generated from the compiled model) | built, `build_joint_mce.m` |
| the forward model compiles with leads | **PASS**, `maximum_lead` 0 → 1 |
| the forward model solves at T = 80 | **PASS**, 1.8 s |
| horizon insensitivity, T vs 2T (production's G3, ported) | **FAIL** — the 2T solve does not converge |

Because LEG C fails, **no forward number is usable**. §6.2 was deliberately not attempted, and the
one figure the report prints — consumption on a 100bp tightening, backward −0.5246 % @Q26 against
forward −0.1961 % @Q19 — is labelled a reference point and is **not a result**. Do not quote it as
one.

---

## ITEM 1 — why the 2T solve fails, and it is NOT yet known

### 1.1 Two explanations are already ruled out. Do not re-run them.

* **The horizon exceeding `T_valid`.** First tried at T = 120 doubling to 240, past
  `tot_parking`'s measured `T_valid` = 168. Moved inside it (80 / 160). **Still fails.**
* **The initial guess.** A flat path is ~75 % wrong at Q160 on a series growing 0.85 %/q, so
  horizon continuation was added — the converged T solution, padded by its last column, seeds the
  2T solve. **Still fails.** The obstacle is not where Newton starts.

### 1.2 The leading hypothesis is the TERMINAL CONDITION — and it is `[inferred]`, not measured

`§1.-80` named it as what is left after ruling the other two out. That is an inference and the
session did not test it. **Test it before building anything on it.**

The mechanism, and the arithmetic is the reason to take it seriously. Each host now carries

```
PE_t = (1 - ec)·β·PE_{t+1} + ec·(TARGET_t - TARGET_{t-1})
```

`pf_phase2_probe` pins `PE_{T+1} = 0`. But the twin's targets **drift**, so the correct stationary
value is `ec·g / (1 - (1-ec)β)` for a target growing at g — **not zero**. A terminal error decays
*backward* at `(1-ec)β` per quarter, and with β = 0.98 and the twin's own estimated speeds that is
slow:

| block | `ec` | `(1-ec)β` | half-life | decay to 1e-3 |
|---|---|---|---|---|
| fiscal | 0.0284 | 0.9522 | 14.2 q | **141 q** |
| mining | 0.0347 | 0.9460 | 12.5 q | 124 q |
| exports | 0.0476 | 0.9334 | 10.1 q | 100 q |
| prices | 0.0491 | 0.9319 | 9.8 q | 98 q |
| consumption | 0.1329 | 0.8498 | 4.3 q | 42 q |

⚠⚠⚠ **AND THAT IS THE REAL SHAPE OF THE PROBLEM: THE REQUIRED HORIZON AND THE USABLE HORIZON ARE
ALMOST THE SAME NUMBER.** The slowest block needs ~141 quarters for a *wrong* terminal condition
to have washed out, and `T_valid` — the last quarter the no-shock baseline keeps every demand
share inside [0.5×, 2×] of its launch value — is **168**. There is ~27 quarters of headroom, on a
model whose baseline validity is itself a measured and moving quantity. **A twin that can only be
solved forward on a horizon it can barely reach is a finding in itself**, and it is the same
object §1.-72's *"the long-horizon baseline is not a balanced growth path"* has been circling
since the migration began.

So there are two ways out and they are not exclusive:

1. **Get the terminal condition right**, so the horizon does not have to be long enough to forget
   it. Per host, `PE_{T+1} = ec·ĝ/(1-(1-ec)β)` with `ĝ` **measured from that host's own target
   drift on the no-shock baseline**, not assumed and not typed. Derived from the model's own path
   is the doctrine (§1.-70's pinning rule, and the whole `T_valid` machinery).
2. **Extend `T_valid`**, which is ITEM 3 below and is a different piece of work.

### 1.3 A THIRD candidate nobody has tested, and it should be tested FIRST because it is cheap

⚠ **SCALING.** The stacked PF system at T = 160 is 126 variables × 160 periods ≈ 20 000 unknowns
whose natural magnitudes span **cvm levels ~1e5 down to PAC auxiliaries ~1e-4** — eleven orders of
magnitude in one Newton step. That span has already caused **three** separate defects in this
project (§1.-73's unreachable `dynatol`, §1.-80's phantom 1.171e-02 "model disagreement", and the
gate's absolute-vs-relative wall design). A badly conditioned Jacobian is a completely ordinary
reason for Newton to converge at 80 periods and not at 160, and it has nothing to do with
economics.

Cheap tests, in this order:

* **Where does it break?** Solve at T = 80, 100, 120, 140, 160. A *cliff* points at conditioning
  or at a specific horizon crossing something; a *gradual* degradation points at the terminal
  condition. This one measurement discriminates between the two leading hypotheses and takes one
  run.
* **Has PE converged by its own end at T = 80?** If `PE_t` is still moving at t = T, the terminal
  condition is binding *inside the reported window* and LEG C was never going to pass. Print the
  path.
* **`stack_solve_algo`.** Dynare offers several; the default is not always the best conditioned on
  a large stacked system. Try at least one alternative before concluding anything structural.

**Write the discriminating test down before running it**, per the standing decision-rule
discipline: *if the break is a cliff, the cause is X and the fix is Y; if it is gradual, the cause
is Z.* A test whose interpretation is chosen after the result is not a test.

### 1.4 The payoff, and it is the reason this item is first

If LEG C passes, **§6.2, §6.3 and the PF half of §6.5 all become constructible in the same
session** — three of the five cutover exercises, blocked since §1.-76. `pf_phase2_probe` already
carries the harness; §6.2 needs the certified R1/R2 numbers, which are in
`dynare/pins/CURRENT_IRF_PINS.txt` and `research/comparators/standard_shocks_2026-08-19/` and are **READ,
never regenerated**.

⚠ Do not attempt §6.2 before LEG C passes. Reading a forward IRF at one horizon with no evidence
that the answer is independent of it is precisely the §1.-77 error — a wall read off a path that
is not usable — committed inside the leg that exists to prevent it.

---

## ITEM 2 — the NAIRU, if ITEM 1 lands early

The binding debt on the twin's only failing wall. §1.-79 measured that a Taylor rule cuts
`tot_parking` WALL T6's residual by two thirds (4.085e-02 → 1.474e-02) and the terminal slack
divergence with it (−2.6038 → −0.9240 pp) **and T6 still fails**, because a rule can lean against a
gap whose reference object is exogenous to the shock but cannot close it. Trend employment is
population × trend participation × (1 − NAIRU/100), and the NAIRU is an exogenous AR(0.97).

⚠⚠ **§1.-76 ruled out the two obvious constructions and the ruling is bounding, not advisory:** a
wage-Phillips-curve NAIRU estimated by ML **piles up** at signal/noise 1e-6 and returns a constant
6.28 pp; an Okun-identified NAIRU is **circular** — it re-enters potential output through the
labour-supply term at CES weight 0.65 and the fixed point collapses onto u\* = u. **Do not
re-attempt either without a new identifying restriction**, and if you have one, state what it is
before you build.

---

## ITEM 3 — extending `T_valid`, if ITEM 1 says the horizon is the binding constraint

Only if 1.3's measurement points here. `T_valid` = 168 and the composition drift that ends it is
the §1.-72 non-BGP problem: each block drifts at its own estimated rate while the demand remainder
is held fixed. The named debt with the most direct bearing is **the I/K stock–flow closure**
(§1.-77, still unstarted): the twin has capital stocks (`AU_KB`/`AU_KH`, gate WALL 7) and
production's closure is `dln_k = (1−δ−g)dln_k(-1) + (δ+g)(dln_ib − g_ib)` (`au_pac.mod:2364`).

⚠ It changes the long-run composition, so **do not run it in the same pass as an ITEM 1 fix that
also changes the horizon** — §1.-78 spent a four-configuration sweep recovering an attribution
that was lost exactly this way, and §1.-79 avoided the repeat only by staging.

---

## STANDING ITEM FOR THE PRINCIPAL, not for this session to act on

⚠⚠ **A production comment contradicts its own equation, and it is unguarded.**
`au_pac.mod:2489` says of `ln_Leff_cyc` that `ib_hat` keys off it *"instead of potential, so
capital can't chase its own output contribution"*. The equation at `:2147` keys off
`ln_QN_nm_cyc`, which **is** capital-inclusive (`:2425`), and the loop closes through
`dln_k_nm ← dln_k ← dln_ib`. Consequence, arithmetic: the long-run user-cost elasticity is
**0.8255** rather than `sigma_nm` = 0.5366, a **53.8 %** amplification; the BGP is unaffected.
Check E only tests "feeds nothing live" / "reporting-only" claims, so this class of comment is
unguarded. Flagged since §1.-77; production stays untouched until the principal rules.

---

## Everything already measured — do not rediscover it

Beyond `dd_twin/README.md`, which carries the full list:

- **`options: stochastic` on line 1 blocks perfect foresight** (§1.-66's "unknown-#1 blocker"),
  and the twin's joint model carried it from §1.-70 to §1.-80. `build_joint_pf.m` writes the
  variant; the two `.mod` files differ on line 1 **and nowhere else**, asserted every run.
- ⚠⚠ **PIN `dynatol` ON EVERY SOLVE, NOT ONCE PER SESSION.** `dynare()` hands back a *fresh*
  `options_`, so the 1e-9 that `twin_baseline` and `pilot_gate` set is gone after any recompile,
  and `dynatol.f` is **absolute** while the twin spans 1e5 to ~1e-4 in one vector. It cost a
  1.171e-02 "model disagreement" that was a tolerance artefact.
- **`simul_backward_model` returns FEWER variables than it uses** — all 118 endogenous are in the
  inverted `init`; the output carries 71, dropping the AUX family. Initial conditions must come
  from `init` and comparison sets from the output.
- **The MCE transform DELETES 41 auxiliaries** (each the sole reader of a retired
  growth-neutrality term), so the MCE model is **not** a superset of the backward one. Any
  by-name map must survive that.
- **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66). Judge by the report file's final
  token, never the exit code — which is also true of every other script here.
- **A level of a model-endogenous gap in a growth equation closes a positive feedback loop**
  (§1.-78). Legitimate only where the theory is a Phillips curve, and only if the slack it reads
  mean-reverts — which §1.-79 then measured that it does not.
- **Never write a difference as an explicit two-lag subtraction in a PAC host** — it aborts the
  preprocessor on the Path-B `std::optional` assertion even with no logs anywhere. Use `diff()`.
- **A control whose PREMISE is wrong must be restated, not widened** — three times now (§1.-74's
  T4, §1.-76's T6, §1.-79's EH truncation leg). Before widening anything, ask what it was written
  to assert and whether that is still the claim.
- **Judge by the report FILE's final token**; reports are self-dated, and a gate report is not
  proof the gate ran.

## Hard rules

- **Production untouched**: `au_pac.mod`, `dynare/` gates, pins, the RDP. Both certified
  artefacts — `dynare/pins/CURRENT_IRF_PINS.txt` and `research/comparators/standard_shocks_2026-08-19/` — are
  **read**, never regenerated. R6 holds.
- ⚠ **R6 applies twice over to anything PF.** Production's own rule (`dynare/pf/pf_run.m`, from
  §1.-65): a PF path certifies **existence only, never uniqueness**. No pin, battery item or
  conformance verdict may cite a PF path where a stochastic object exists.
- **NEVER commit/push/branch/stash unless the principal asks.** Leave the tree dirty and report.
  ⚠ §1.-80 was committed at `7d4da7ba` on explicit direction; the tree is clean at
  `a1f9f31c` and **not pushed**.
- Coefficient policy: impose theory targets, estimate speeds, disclose calibrations.
- Every new wall needs a negative control that can be seen failing.
- Register: one entry per session under §1, `[dd-twin]`-flagged, evidence beside it; memory
  updated; claims marked `[stated]` / `[inferred]` / `[assumed-absent]`.

## Reproduce the current state

```
matlab -batch "run('dd_twin/run_pilot.m')"                       # everything (13 blocks, gate, 4 parity)
matlab -batch "run('dd_twin/run_design2_mint.m')"                # the six mints
matlab -sd dd_twin/model -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); \
  dynare_config; r=fileparts(pwd); addpath(r,fullfile(r,'parity'),fullfile(r,'probes'),fullfile(r,'model')); \
  pf_phase0_probe"                                               # PF PHASE-0 PROBE: PASS
matlab -sd dd_twin/model -batch "... same preamble ...; pf_phase2_probe"   # PF PHASE-2 PROBE: FAIL (LEG C)
```

Current tokens, all from one run: 13 blocks `ESTIMATED`; `PILOT GATE: ALL PASS` (**eleven**
walls); `STEP 5 BELIEF LAYER: ALL PASS`; `CUTOVER PACKAGE: ALL WALLS PASS` (46 of 56 sign matches,
**zero absent**); `PARITY 3: WALLS PASS`; `PARITY 1` sign on all eight;
⚠ **`PARITY 2: WALL FAILURE`** (T6 — attributed to the non-structural NAIRU, ITEM 2, and **not to
be widened**); `PF PHASE-0 PROBE: PASS`; ⚠ **`PF PHASE-2 PROBE: FAIL`** (LEG C, ITEM 1).
