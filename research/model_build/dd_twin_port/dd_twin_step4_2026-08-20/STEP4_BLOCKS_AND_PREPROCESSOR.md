<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

# dd-twin Step 4 completed — dwelling, employment and prices; a preprocessor abort reproduced

Register §1.-73. Take-up of `research/sessions_archive/NEXT_SESSION_dd_twin_step4_onward.md`, which left Step 4
with `ib_nm` done and **`ih`, `n_nm`, `pQ_nm`** outstanding. All three are now live, estimated,
cherrypicked and in one joint model. Nothing under `dynare/` was touched; the pin file and the
certified standard-shock battery were **read**, never regenerated.

Everything below is reproduced by

```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')"
```

which now runs ten steps with **zero aborts** and these report tokens:

| artefact | token |
|---|---|
| `blocks/consumption_design2_mint.txt` | `DESIGN II MINT: ALL PASS` |
| `blocks/{consumption,policy,mining,business_inv}_block_report.txt` | `… ESTIMATED` |
| `blocks/dwelling_block_report.txt` | `DWELLING BLOCK: ESTIMATED` |
| `blocks/employment_block_report.txt` | `EMPLOYMENT BLOCK: ESTIMATED` |
| `blocks/prices_block_report.txt` | `PRICES BLOCK: ESTIMATED` |
| `gates/pilot_gate_report.txt` | `PILOT GATE: ALL PASS` (6 walls, 15 replication series) |
| `parity/monetary_irf_report.txt` | `WALLS MISS — EXPECTED, ATTRIBUTED` (5 legs) |
| `parity/tot_parking_report.txt` | `ALL WALLS PASS` |
| `probes/pac_host_probe_report.txt` | `PAC HOST PROBE: REPRODUCED, CONTROL PASSES` |

---

## 1. The per-block precondition has three outcomes, not two

§1.-72 ruled that the form is chosen by reading the production target's gap loadings off the
**compiled** model. Running that on the three remaining blocks produced a case the two-way rule
does not cover.

| block | precondition read (`model_facts.py`) | verdict |
|---|---|---|
| `ih` | `a_ih_i`=0, `a_ih_pi`=0, `a_ih_u`=0 **dead**; `a_ih_uc`=−0.4966, `a_ih_hd`=0.301, `a_ih_ph`=0.0434, `a_ih_pnew`=0.1736 **live** | **Design II** |
| `n_nm` | `a_n_i`=`a_n_pi`=`a_n_u`=0 **dead**; `a_n_y`=0.257 on `yhat_nm_dem` **live but unconstructible**; `a_n_rw`=−0.0159/100 immaterial | **SIMPLE + named debt** |
| `pQ_nm` | `a_pQ_w`=0.4367 (dominant), `a_pQ_i`=−0.021, `a_pQ_u`=−0.021, `a_pQ_pi`=0.007, `a_pQ_y`=0.043, `a_pQ_GST`=0.05 — **every loading live** | **Design II, three components** |

**The third outcome is `n_nm`'s: LIVE-BUT-UNAVAILABLE.** The one material stationary loading is on
the market demand-side output gap, which is observed GDP minus potential — and the twin has no
supply block. Two wrong answers were available and both were rejected explicitly: declaring a
kind-ll component at an invented weight (the Check-J failure mode the §1.-72 ruling exists to
prevent) or fabricating a filtered potential-output object to construct the gap (the supply-side
work the twin defers). The correct handling is a simple target plus a **named debt**. Where the
content goes meanwhile is worth stating, because it does not vanish: the O-target is built on
observed GDP, which is trend *plus* cycle, so the gap content rides inside the dd component until
potential output arrives. That is the business-investment block's actual-for-potential disclosure
seen from the other side.

**`ih` is the case that shows why the read is per block and not per family.** Its live content is
entirely housing-specific — user cost, dwellings-per-capita scarcity, the Tobin-Q price pair —
and the rate/inflation/slack legs that consumption loads are *all three zero*. A composite built
by analogy with consumption would have declared exactly the wrong components.

## 2. What was built

All three follow the established idiom (`dyn_ols` target → companion → `pac.estimate.nls` host →
`cherrypick` → `aggregate`), with the O-target carried as a log-level variable.

**`blocks/dwelling.{mod,m}` — Design II.** Components: `AU_IH_O` (kind dd, growth member) +
`AU_I_GAP` (kind ll) at the imposed `a_ih_uc/100` = −0.004966. Estimated: EC 0.0634, AR 0.2910,
the b3_ih-analogue GDP-growth leg 0.7361, target constant −2.7854. Imposed: unit long-run scale
elasticity (production imposes exactly this through `a_ih_y == 1 − rho_ih_aux`).

*Substituted, disclosed*: `AU_I_GAP` (real cash-rate gap) for production's `uc_h_gap` (a real
**housing-loan**-rate gap, `au_pac.mod:3426`). Tighter than the analogous business substitution —
Australian mortgages are predominantly variable-rate and priced off the cash rate — but it drops
the property-tax lever and the capital-gains term. Observed GDP stands in for `ln_Leff_cyc`.
*Disclosed absences*, all live in production and all needing data the bridge has not got:
`hd_gap`, `ph_gap`, the new-dwelling relative price.

⚠ `au_ih_pac_L1` estimates to **0.2910** against production's `b1_ih` = **0.2910**. That is a
coincidence, not a constraint: the twin initialises it at 0.10, estimates it by NLS on twin data,
and nothing anywhere references `b1_ih`. Recorded because a four-decimal agreement invites the
opposite conclusion.

**`blocks/employment.{mod,m}` — SIMPLE, kind dd DECLARED.** Companion: the O-target's growth,
alone — log GDP is deliberately *not* a second member, because the O-target is an exact affine map
of it and that is the singular-`sur` trap §1.-72 ruled on. Estimated: scale elasticity 0.6683, EC
0.0722, AR 0.1940, contemporaneous GDP-growth leg 0.3531.

*The scale elasticity is ESTIMATED — the only twin target elasticity that is*, and it is a
deliberate departure. Production never writes a level elasticity of employment to output down: its
target is homogeneous in the output *gap* and trend employment comes from the supply block. The
twin has no productivity trend to impose unit homogeneity against, and imposing 1 would make
employment grow at GDP's rate, since log N = log Y − log(Y/N) and Y/N trends. Disclosed per
coefficient policy. *Not ported*: the real-wage leg (1.6e-4 effective, and the twin's real wage is
entangled with employment itself) and the population leg (no population trend on the bridge).

**`blocks/prices.{mod,m}` — Design II with THREE components**, the first multi-gap composite
minted in this repo: `AU_PQ_O` (kind dd) + `AU_PIW_GAP` (kind ll, at `a_pQ_w/100`) + `AU_I_GAP`
(kind ll, at `a_pQ_i/100`). The wage-inflation gap is declared first because it carries
production's dominant loading. Estimated: EC 0.0437, AR 0.2822, short-run ULC leg −0.0245, markup
5.6992. Imposed: **long-run homogeneity of the desired price level in nominal unit labour cost.**

Production's price target has no trend driver at all — `piQ_hat` is a percent-class target for the
*de-trended* VA price level — so the dd form has to supply one, and the family answer is a markup
over ULC. *Object mismatch, disclosed and material*: production's `pQ_nm` is the non-mining market
VA deflator and the manual panel carries no VA deflator, so the twin's host is the CPI; the parity
leg therefore compares against `pi_au` and prints `piQ` beside it as a comparator only.

## 3. Two solver/toolchain findings, both with reproducers

### 3a. The Path-B `std::optional` preprocessor abort REPRODUCES

§1.-69's Phase-0 re-probe recorded that the historical native-PAC crash "never reproduced" on
Dynare 7. It does. In a **PAC host equation**, a regressor combining two `diff(log(·))` terms with
`+` or `−` aborts `dynare-preprocessor` 7.0-arm64:

```
/opt/homebrew/Cellar/gcc/15.2.0_1/include/c++/15/optional:1179:
constexpr const _Tp& std::optional<_Tp>::operator*() const & [with _Tp = int]:
Assertion 'this->_M_is_engaged()' failed.
```

An unguarded `std::optional` dereference — a hard abort, not a diagnostic. The reproducer is a
**one-line delta** from a block that compiles, estimates and simulates:
`probes/pac_host_two_difflog.mod` is `blocks/dwelling.mod` with its host leg changed from
`au_ih_dy*diff(log(AU_YER))` to `au_ih_dy*(diff(log(AU_COE)) - diff(log(AU_YER)))`.
`probes/pac_host_one_difflog.mod` is the same file with the mathematically identical
`diff(log(AU_COE/AU_YER))`, and it compiles — that is the control that makes the finding a
statement about the *operator* rather than about the block. `probes/run_pac_host_probe.m` runs both
and asserts one fails and one passes.

The trigger was isolated by varying composite-target use, component count (3 → 2), companion
member count (3 → 2), single vs double logs in the target equation, and the block's economics.
**None of those crashes on its own.** Scope stated narrowly, and **upstream-reportable — nothing
was filed from the repo.**

The workaround is in the shipped block: write `diff(log(X/Y))` and `log(X(-1)/Y(-1))`.

Two secondary observations that cost time and are now in `dd_twin/README.md`. First,
`"Could not normalize the static model"` is a **warning**, printed for every block here including
the ones that estimate and simulate — do not chase it. Second, and the reason a bisection went
astray for a while: **running `dynare-preprocessor` directly is not equivalent to `dynare()`**, so
a raw-preprocessor run is not evidence that a block does or does not build.

### 3b. `dynatol.f` is ABSOLUTE, and 1e-12 was unreachable the moment the model stopped being recursive

§1.-70 established that solver-tolerance-sized walls must pin `options_.dynatol.{f,x}` first, and
the gates pinned both at 1e-12. That is **below the double-precision floor** for this model: the
demand identity is written on cvm levels of order 1e5, so the best achievable absolute residual
there is ~1e-10. It never bit before because until dwelling investment arrived **no equation read
`AU_YER` contemporaneously** — the model was fully recursive and the Newton hit the solution in one
step. The dwelling host's `b3_ih`-analogue leg makes the demand identity simultaneous and the
iteration has to converge for real.

Diagnosing it is harder than it should be, because Dynare's own failure-reporting path then calls a
function that does not exist in 7.0 (`dynamic_backward_model_for_simulation`,
`+backward_model/simul_nonlinear_model.m:148`): **an unmeetable tolerance surfaces as an
undefined-function crash**, several frames away from the cause.

Gates and parity now run at `dynatol.f = 1e-9` (1e-14 relative on that identity, three orders below
the 1e-6 replication wall). Walls whose quantity is floored by the solver were widened with the
reason stated in place: `tot_parking` T1 1e-10 → 1e-9, T4 1e-10 → 1e-8, T5a stated at 1e-9.

## 4. Gate: ALL PASS, and a new wall

`gates/pilot_gate.m` now carries **six** walls over **15** replication series. Walls 1–5 unchanged
in kind: replication worst **2.179e-09** on `AU_HH_COR` (wall 1e-6; larger than the previous
1e-13 purely because of §3b), identity residual 5.821e-11, the zero-residual counterfactual moves
1.457e-02, the Design II mint finite with GN 0.0719, and the 24/24 frozen-literal bijection at
4.7e-17.

**WALL 6 — the twin-side zero-loaded-channel guard**, the twin's Check J. Every declared kind-ll
component must arrive in its host with material weight. The comparison is in **contribution units**
(|h| × std of the state), never raw coefficients: the dd component's h multiplies a growth state
~5e-3 and an ll component's h multiplies a gap in percent/quarter ~1, so a coefficient comparison
would be exactly the percent-vs-fraction category error Check J was built to avoid. It carries an
**inline negative control** — the same flag recomputed with each weight forced to zero, which must
come out false.

| block | component | contribution | vs dd | ratio |
|---|---|---|---|---|
| consumption | `AU_I_GAP` @ `a_c_i` | 1.677e-04 | 1.641e-04 | 1.022 |
| business_inv | `AU_RKB_GAP` @ `sigma_nm_w` | 1.588e-05 | 6.023e-05 | 0.264 |
| dwelling | `AU_I_GAP` @ `a_ih_uc_w` | 2.316e-05 | 6.371e-05 | 0.364 |
| prices | `AU_PIW_GAP` @ `a_pQ_w_w` | 8.505e-08 | 2.827e-05 | **3.0e-03** |
| prices | `AU_I_GAP` @ `a_pQ_i_w` | 4.618e-07 | 2.827e-05 | 1.6e-02 |

⚠ Worth reading rather than skipping: **production's DOMINANT price loading arrives as the twin's
WEAKEST component**, three times the wall and no more. The weight is production's own; what is
small is the *h*, because the twin's wage-inflation gap is estimated as nearly white
(`au_piw_ar_L1` = 0.0103) and an unforecastable state carries almost no forward content. That is a
statement about the twin's reduced-form wage process, not about `a_pQ_w`, and it is the same
absence that produces the price parity result below.

Mining and employment are not checked by WALL 6 by design: they declare simple targets, and a
component there would be the very channel the wall exists to catch.

## 5. Parity: the twin now passes on a second dimension

`parity/monetary_irf.m` runs **five legs** against the certified ll R0 answer, both sides read at
run time.

**The §1.-72 peak-quarter registry gap is CLOSED, and it was never a gap in the model.** The pin
file's components table carries magnitudes only, which is why §1.-72 reported the leg as
UNAVAILABLE. The certified standard-shock battery — `research/comparators/standard_shocks_2026-08-19/csv/` —
carries the full 200-quarter path per regime, so the peak quarters were in *the other certified
artefact* all along. Both are now read, and their magnitudes are **cross-checked** (worst
|pin − csv| = 3.5e-05 over five shared peaks, which is pin-file rounding); a future divergence
between two independently generated certified artefacts is itself a finding.

| leg | twin | certified | sign | magnitude | phase |
|---|---|---|---|---|---|
| consumption | −0.008155% @Q6 | −0.7276% @Q10 | ✓ | ✗ (1.12% of certified) | ✗ |
| business investment | −0.001725% @Q11 | −2.1568% @Q11 | ✓ | ✗ | **✓** |
| dwelling investment | −0.007231% @Q7 | −0.9053% @Q7 | ✓ | ✗ | **✓** |
| prices (CPI) | +0.000595 %/q @Q4 | −0.0748 %/q @Q5 | **✗** | ✗ | ✗ |
| employment | −0.002653% @Q8 | not in either registry | ✓ (vs `u_gap` +0.3334pp) | UNAVAILABLE | — |

**PHASE is the first parity dimension the twin has actually met**, and it was not tuned for: both
investment legs peak in exactly the certified quarter, and the peak quarter is set by the EC speed,
the AR lag and the expectation's persistence — all estimated on twin data with no reference to the
certified answer. Magnitudes remain ~0.1–1% of certified and are attributed as before to absent
blocks.

**Dwelling investment is the first twin block with a live policy-rate channel into investment.**
§1.-72 measured that a policy innovation could reach investment by *no* path. It can now, through
this component, because production's `uc_h_gap` is a housing-loan-rate gap and the twin's proxy is
the cash-rate gap. It is **not** a term structure and does not substitute for one: business
investment's `AU_RKB_GAP` is still driven by its own residual alone, so the §1.-72 recommendation
to pull financial/FX forward stands undiminished.

### The price leg's SIGN failure is structural, and it is this session's sharpest result

The twin's price target is a markup over nominal unit labour cost — the family form, and the only
trend a dd-form price block can carry. But **nominal compensation is exogenous in the twin**, so a
tightening lowers output with COE fixed, unit labour cost mechanically *rises*, and the desired
price level rises with it. The rate-gap component pushes the other way at production's own
`a_pQ_i` and is swamped (WALL 6: 1.6e-02 of the dd contribution).

This is not a defect in the dd form and not a case for retuning. It is a **migration-order
constraint, measured rather than argued: prices cannot be parity-evaluated before wages migrate**,
because half of their long-run driver is missing. The same asymmetry is why `blocks/prices.mod`
**deliberately does not wire** `AU_HH_DIR` to the new endogenous price level, though the identity
`AU_COE/AU_PQ` is now available and would look like an obvious coupling win: with no wage block a
tightening would *raise* real income and consumption, reversing the sign of the one leg that
currently passes. A one-sided real-income channel is worse than an absent one. `[inferred]` — the
sign argument is arithmetic; the magnitude has not been measured.

## 6. ToT parking: ALL WALLS PASS, with a stronger wall

`parity/tot_parking.m` still passes every wall, and T5 was rebuilt because dwelling investment
changed what the right answer is. The demand identity is now **simultaneous at impact** — mining
lifts GDP, GDP lifts dwelling investment in the same quarter, and dwelling investment is itself in
the identity — so the bare mining share is no longer the correct prediction. T5 is now two walls:

- **T5a**, the coupling is exactly its GDP-growth leg: |dlog IH(1) − `au_ih_dy`·dlog Y(1)| =
  **1.05e-15**;
- **T5b**, impact GDP solves the identity *exactly* (`fzero`, not linearised): simulated
  0.00034916 vs the identity solution 0.00034916, |diff| = **5.24e-16**.

The linearised reading s_ibm/(1 − `au_ih_dy`·s_ih) misses by 5.7e-03 relative on a 10% shock — a
first-order wall at 1e-3 would have reported a correctly wired model as broken, which is why the
wall is stated on the exact solution. All other ToT walls hold: permanence 1.7e-16, mining parks,
long-run elasticity = the imposed `theta_ibm` to 4.9e-07, and consumption exactly inert (the
negative control).

## 7. Standing checkpoints, unchanged and unresolved

Nothing here rules on anything reserved to the principal.

1. **Belief-layer ratification (checkpoint 1)** — still open. Step 5 has not been started and the
   Design II pattern has not been rolled across the six companions.
2. **Naming hybrid** — more incidental evidence, nothing forced.
3. **Parity tolerance walls** — still the §6 provisional values, never tuned toward.
4. **Migration order** — the §1.-72 recommendation to pull financial/FX forward stands, and this
   session adds a **second, independent ordering constraint: wages must accompany or precede
   prices.** Both are flagged, neither acted on.
5. `dynare/` production untouched throughout. R6 holds: nothing here is conformance evidence for
   the production model, or the reverse.

## 8. Registry gaps flagged for the principal

- **Employment under a 100bp `eps_i` is in neither certified artefact.** The pin file records
  `ln_N` under `eps_g`/`eps_pQ_nm`/`eps_tp`/`eps_wdr`/`eps_q_us`; the standard-shock CSVs carry the
  unemployment rate instead. `repin_irf` or the shock battery could emit it. Until then the twin's
  employment magnitude leg is UNAVAILABLE, not passed.
- The `std::optional` preprocessor abort (§3a) is upstream-reportable with a minimal reproducer in
  the repo.
