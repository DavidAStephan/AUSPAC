# DECISION RULE — stage 3, session 4: the `n_nm` (employment) population-growth port

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any change.** Stage 3's rollout under R-B2 (§1.-89), continuing §1.-95
(consumption), §1.-96 (`ih`), §1.-97 (`ib_nm` null port + `pQ_nm`) and §1.-98 (`a_pQ_u`).
Production untouched; R6 holds; one change, measured; not edited after.

---

## §1 — The precondition, READ FROM THE COMPILED MODEL

`au_pac.mod:2199`:

```
n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y
      + i_gap(-1)*a_n_i + pi_au_gap(-1)*a_n_pi + u_gap(-1)*a_n_u
      + dln_pop_bar(-1)*a_n_pop + (ln_rw_level(-1)/100)*a_n_rw + eps_var_n
```

`rho_n_aux` = 0.743, and from `model_object.json`:

| loading | value | twin status |
|---|---|---|
| `a_n_i`, `a_n_pi`, `a_n_u` | **0 / 0 / 0** | **DEAD — must never be declared** (as in `ih`) |
| `a_n_y` on `yhat_nm_dem/w_qn_nm` | 0.257 = 1 − `rho_n_aux` exactly | **already ported** at §1.-75 — `AU_Y_GAP` at `a_n_y_w` = 0.257, the one loading in the twin that ports with NO unit bridge |
| **`a_n_pop` on `dln_pop_bar`** | **1** — the largest coefficient in the target | **THE PORT. Newly constructible — see §2** |
| `a_n_rw` on `ln_rw_level/100` | −0.0159 ⇒ an effective −1.59e-04 | **NOT this pass — see §4**, and its "immaterial" verdict is a RAW-COEFFICIENT argument of exactly the class §1.-98 withdrew |

⚠⚠ **THE BLOCK'S OWN HEADER IS STALE IN THREE PLACES AND CONTRADICTS ITS OWN CODE.** It opens
*"the twin CANNOT CONSTRUCT [yhat_nm_dem], because … the twin has no supply block"* and concludes
*"SIMPLE kind-dd target"* — while the same file declares a `pac_target_info` composite with an
`AU_Y_GAP` component, under a later note recording that §1.-75 discharged exactly that debt. And
it records the population leg as not ported because *"the bridge carries no population trend"*,
which **§1.-96 made false** when it built `AU_POP_L`. All three are corrected with this port; the
superseded readings are quoted and dated, and **Check T is run after** (it reads variable names,
so it sees the third but not the first two — which is its stated limit, met in practice).

## §2 — Why `dln_pop_bar` is constructible NOW and was not before

`AU_POP_L` — log population in millions, built at §1.-96 for the `ih` port from labour force ÷
participation rate (`build_dbase.m:408`). Its first difference is exactly `dln_pop_bar`'s object:
a quarterly log growth rate of population.

⚠ **UNITS: NO BRIDGE, and that is a claim to state rather than assume.** Production's `n_hat`
targets `ln_n_level`, a log employment gap — FRACTION class. The twin's `AU_N_TARGET` is a LOG
LEVEL and its host error-corrects `AU_N_TARGET(-1) − log(AU_N(-1))` — also log/fraction.
`dln_pop_bar` and `diff(AU_POP_L)` are both log growth rates. **So `a_n_pop_w` = `a_n_pop` = 1
with no `/100` and no `×0.01`** — the same shape as `a_ih_hd_w` (§1.-96) and the opposite of
`a_pQ_u_w`, which needs two bridges (§1.-98). Read from `model_object.json`, never typed.

⚠⚠⚠ **THIS PORT MAKES THE §1.-96 "POPULATION CARRIED TWICE" DEBT CONSEQUENTIAL FOR THE FIRST
TIME, and that is disclosed before the run rather than discovered after.** The twin's O-target is
`AU_N_O = au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1)`, and `AU_NSTAR_L` is trend employment =
population × trend participation × (1 − NAIRU). So after this port **the employment target reads
population twice: once inside `AU_NSTAR_L` and once as `diff(AU_POP_L)`** — where production has
ONE `pop_bar` feeding both `ln_N_star` and `n_hat`. ⚠ **This is NOT double-counting the same
number**: `AU_NSTAR_L`'s growth is population growth PLUS trend-participation growth MINUS the
NAIRU drift, so the two objects genuinely differ, and production carries the same two pieces from
one source. But the twin builds them from the same labour-survey columns as **separate exogenous
states**, so a coherent population experiment must move both — the `hd_channel_probe` disclosure,
now binding on a second block. **Recorded, not fixed** (wiring them together re-baselines every
gate — §1.-96's own ruling).

## §3 — THE CHANGE (one component)

1. **Bridge**: `AU_DPOP` = `diff(AU_POP_L)` in `data/build_dbase.m`, so the inversion has the
   observed series to match.
2. **`blocks/supply.mod`** — the REALIZED law, an IDENTITY where `AU_POP_L` is already read:
   `AU_DPOP = diff(AU_POP_L) + res_AU_DPOP;`
3. **`blocks/employment.mod`** — `AU_DPOP` joins `esat_n` as a member with a PERCEIVED AR(1) law
   (`au_n_dpop_ar_L1`, residual `res_n_dpop`) and is declared a **kind ll** component at
   `a_n_pop_w` = 1, `auxname pe_n_dpop`. ⚠ The perceived law is **deliberately NOT cherrypicked**
   — the established `AU_I_GAP`/`AU_Y_GAP`/`AU_HD_GAP` convention.
4. **New `pilot_gate` WALL 13**: `res_AU_DPOP` inverts to machine zero — the bridge and the
   compiled model are the same object (the WALL 10/11/12 pattern), **with a negative control
   that can be seen failing**. ⚠ Unlike §1.-97's and §1.-98's ports, this one DOES introduce a
   new state, so the §1.-96 template's step 3 applies in full.
5. `pe_eval_names.m` gains `pe_n_dpop`; `pilot_gate` WALL 6 gains the employment component-3 row.
   **Extend, never fork.**

**Nothing else moves.** No wall is widened. `dynatol.f` stays typed at 1e-9.

## §4 — What is NOT in this pass, and why

`a_n_rw` = −0.0159 on `ln_rw_level/100`. `ln_rw_level` IS constructible now (`log(AU_W/AU_PQ)`,
both endogenous since §1.-74), and its exclusion rests on *"an effective 1.6e-4 — immaterial"* —
**a RAW-COEFFICIENT argument, the exact class §1.-98 withdrew for `a_pQ_u`** on the ground that
WALL 6 is a CONTRIBUTION test and `h` cannot be computed without declaring the component. It is
**named here and deliberately deferred** (one change at a time, §1.-78), not silently inherited.
The block report gains a REPORT-ONLY bound in WALL 6's units so the next pass starts from a
measurement. ⚠ The second stated reason — *"the twin's real wage is entangled with employment
itself"* — is a REAL and separate objection (`AU_W`'s host reads `diff(log(AU_YER/AU_N))`), and
it does not dissolve with constructibility.

## §5 — THE K-LADDER (pre-registered; the first failure kills and reverts)

| | test | criterion |
|---|---|---|
| **K0** | the new identity | `res_AU_DPOP` inverts to machine zero (**WALL 13**) **and** its negative control fires |
| **K1** | compile | `employment.mod` + `supply.mod` compile; the joint model aggregates |
| **K2** | mint | Design II per-component h finite over every member; the dd GN scalar finite and nonzero |
| **K3** | host NLS | non-degenerate — `au_ecm_pac_n` in (0,1), no collapse to a bound |
| **K4** | WALL 6 | the NEW kind-ll component is MATERIALLY loaded (ratio > 1e-3, unwidened) |
| **K5** | pilot gate | `PILOT GATE: ALL PASS` |
| **K6** | `tot_parking` | `ALL WALLS PASS`, `T_shk` = `T_ec` = 346, **T2/T3 EVALUATED** |
| **K7** | PF battery | `PF PHASE-2: PASS`, LEG C under the unwidened 1e-3, §6.3 `ALL WALLS PASS` |

**Kill clauses** (any one fires ⇒ revert and write up):
* any `pilot_gate` wall fails, or a negative control stops firing;
* `tot_parking` loses `T_shk` = 346 or T2/T3 become unevaluable;
* **downstream contamination**: any non-employment, non-supply block ESTIMATE moves outside
  1e-6 relative;
* the §11.1 ruled property breaks (`cutover_package` C1); `fx_ok` or any parity-1 sign leg flips;
* ⚠⚠ **the NEW one, and it is this port's specific risk: `au_n_dpop_ar_L1` estimates at or above
  0.99.** A kind-ll component must be STATIONARY, and population growth is highly persistent. A
  near-unit-root perceived law would make the PAC forward sum diverge in all but name and would
  put a trending object in a stationary slot — the R0 belief-companion blow-up class (README).
  **If it fires the port is reverted, not damped**: damping an estimated persistence to fit a
  slot is imposing a stylised fact against a significant estimate.

## §6 — PREDICTIONS, stated before the run

* **P-N1**: `au_n_dpop_ar_L1` lands in **(0.5, 0.99)** — population growth is persistent but
  Australian population growth has visible breaks (the mining boom, the 2020 border closure), so
  it should not read as a unit root on this sample. ⚠ This is also the kill clause's own subject,
  so it is stated as a range I am willing to see refuted in either direction.
* **P-N2 (direction only, a comparator not a wall)**: parity 1's employment leg moves by
  **almost nothing** on the MONETARY shock. `dln_pop_bar` is exogenous to a policy innovation, so
  the component's own state does not move on that shock at all — the §1.-96 lesson applied
  BEFORE the run instead of after it. **The standard battery is the wrong instrument and I am
  saying so in advance.**
* **P-N3**: measured on the shock it IS about — a permanent +1 % population level shift, the same
  experiment `hd_channel_probe` runs — the component transmits with production's sign (more
  population growth ⇒ higher desired employment), and its counterfactual with `a_n_pop_w` = 0 is
  **strictly smaller**, not zero, because `AU_NSTAR_L` already carries population into the
  O-target. ⚠ **Contrast §1.-96 explicitly**: `hd_gap`'s counterfactual was EXACTLY zero because
  nothing else carried population into dwellings. Here it will not be, and a probe that expected
  zero would misread its own control.
* **P-N4**: WALL 6's new row lands **above** the two 1.2e-03 rows `pQ_nm` carries — the weight is
  1 against 7e-05 and −2.1e-06 — but **below** `AU_Y_GAP`'s 3.656 in the same block, because
  population growth's standard deviation is two orders below an output gap's. A range.

**If P-N2/P-N3/P-N4 fail the port is NOT killed** — only the K-ladder and the §5 stationarity
clause kill. A ported spec at production's own value is not retuned to move an IRF.
