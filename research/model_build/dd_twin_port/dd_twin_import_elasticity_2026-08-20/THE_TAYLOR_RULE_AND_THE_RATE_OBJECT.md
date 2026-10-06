# dd-twin §1.-79 — the Taylor rule, and the rate object that had been wrong since the pilot

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: f19b545d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Principal-directed continuation of §1.-78 ("keep working on implementing"). Production
untouched — `au_pac.mod`, `dynare/aux/`, `dynare/pins/CURRENT_IRF_PINS.txt` and
`research/comparators/standard_shocks_2026-08-19/` were all READ, none regenerated. R6 holds.

Reproduce: `matlab -batch "run('dd_twin/run_pilot.m')"`.

---

## The one-line result

§1.-78 named the missing Taylor rule the twin's largest single missing channel. Porting it
required reading production's rule off the compiled model first — and that read found that
**the twin's policy rate had been the wrong object since the §1.-70 pilot**. Correcting it,
*before* the rule was added, was worth **nine tenths of the twin's monetary transmission**.
The rule then damped the result back into range. The twin now delivers 72% of production's
certified consumption response where it delivered 10%, and the magnitude dimension of parity
— never previously met — is partly met.

---

## ⚠⚠⚠ THE OBJECT MISMATCH

Production's `i_gap` is the **NOMINAL** cash-rate gap. Its own declaration says so:

```
i_au   // Nominal cash rate (%/q): Taylor-rule gap i_gap plus the
       // time-varying neutral anchor ibar                       au_pac.mod:110
i_au = i_gap + ibar;                                             au_pac.mod:2261
alpha_ph_r = -0.8253;   // REAL-rate-gap forcing (i_gap - pi_au_gap)
                                                                 au_pac.mod:1788
```

The twin's `AU_I_GAP` was an **ex-post REAL** gap from §1.-70 to §1.-78, under a header in
`build_dbase.m` asserting *"Same object class as production's belief state i_gap"*. It was not.
Every block loading it at one of production's own coefficients — `a_c_i` in the consumption
target, `a_ih_uc`/`a_ih_i` in dwelling, `a_pQ_i` in prices — was applying a **nominal**-rate
coefficient to a **real**-rate state. That is the §1.-49 failure mode.

**How it survived four sessions of parity work is the lesson.** Under a MONETARY shock the two
objects move together — a tightening raises the nominal rate and, with sticky prices, the real
one — so every sign leg parity 1 tests passes either way. They come apart under an INFLATION
shock, which the twin could not construct **because it had no inflation target**. The defect and
the thing that would have exposed it were the same missing block.

⚠ **It was not careless.** Demeaning the nominal rate over 1993–2026 is indefensible on its own:
Australian cash rates went 5.75%/yr → 0.10%/yr → 4.35%/yr, so a constant-mean "gap" would be a
30-year trend. The real rate was the pragmatic choice. The fix is not to demean the nominal rate
either — it is to port **production's own anchor**, which is what makes a nominal gap well posed:

```
ibar     = lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss                au_pac.mod:2329
pibar_au = lambda_pibar*pibar_au(-1)
         + (1-lambda_pibar)*((1-omega_pibar)*pi_ss_au + omega_pibar*pi_au(-1))
                                                                      au_pac.mod:2335
pi_au_gap = pi_au - pibar_au                                          au_pac.mod:2265
```

All five constants are **READ from `dynare/aux/model_object.json`**, not typed — a hand-typed copy
is a snapshot that goes stale silently, and staleness is this project's dominant failure mode.
⚠ `ibar` is deliberately **not** wired to `pibar`: register §5.47 ruled that Fisher wiring "not
worth doing", so porting it would be porting a wiring production ruled against.

---

## STAGE A — the object correction alone

Measured on its own, before the rule, because the two would otherwise have been inseparable.

| | before (real) | after (nominal) |
|---|---|---|
| correlation between the two objects | | **+0.594** |
| sd | 0.736 | 0.454 |
| realized policy law, AR(2) persistence sum | **0.663** | **0.9665** |
| consumption monetary response, % of certified | **10.36%** | **134.86%** |

**The ex-post real rate was contaminated by realised quarterly CPI noise, and that noise was
destroying the policy state's persistence.** 0.9665 is essentially production's `lambda_i` =
0.9576. A rate channel that works through discounted sums is roughly linear in that persistence,
which is where the order of magnitude comes from.

**§1.-74's standing attribution of the twin's chronic 1–11%-of-certified monetary magnitudes to
"no Taylor rule, reduced belief companions" was therefore wrong about the dominant cause.**

Gate ALL PASS at Stage A. `T_valid` 163 → 162 and T6 4.085e-02 → 4.053e-02 — essentially
unmoved, which is what isolating a monetary object from a real long-run identity should look
like.

---

## STAGE B — the rule, and its free estimates land on production's

Production's form verbatim (`au_pac.mod:2291`), B1's activity leg on the unemployment gap.
**Estimated, not imposed** — a policy reaction function is a behavioural relation, not a theory
target — and written in reduced form because `dyn_ols` is linear in parameters and `(1-rho)*alpha`
is not. Structural coefficients recovered:

| | twin (free) | production |
|---|---|---|
| smoothing `rho` | **0.9616** | `lambda_i` 0.9576 |
| slack `beta_u` | **0.5954** | 0.6440 |
| inflation `alpha` | **1.0700** | `alpha_i_live` 0.3001 (calibrated) |

R² 0.9667; both of the block's own walls pass. ⚠ **1.07 is essentially production's own
commented-out line** [superseded] — `alpha_i_live = 1.04; // Taylor-principle live inflation
response` is a DEAD line in `au_pac.mod`; the LIVE value is `alpha_i = 0.3001`. The
twin's data, freely, satisfies the Taylor principle where production's live calibration does not.

⚠⚠ **The 100× bridge is absent and its absence is the correct port.** Production writes
`100*u_gap` because ITS u_gap is fraction class; the twin's `AU_U_GAP` is already in percentage
points (sd 0.33, not 0.0033). Carrying it across would have been a 100× error of exactly the
class the two-unit-classes doctrine exists to prevent.

**The rule damps Stage A's overshoot back into range**: consumption 134.86% → **72.10%**.

---

## What parity looks like now

**Magnitude — the dimension the twin has never met — is partly met.** The report now *recomputes*
these every run: the sentence "Magnitudes remain 1–11% of certified" had been hardcoded since
§1.-73 and was false the moment Stage A landed. A hardcoded summary of a measured quantity is the
§1.-56 failure mode in prose form.

| leg | twin as % of certified |
|---|---|
| consumption | **72.10%** |
| unemployment | **71.86%** |
| dwelling investment | 30.93% |
| exchange rate | 23.75% |
| business investment | 6.22% |
| term structure | 247.56% |

The **price leg moved 3.6% → 39%** of certified (−0.029184 %/q @Q37 against −0.0748 @Q5) and
**sign still passes on all eight legs**.

⚠ The term structure overshoots, and **the direction was predicted before it was measured**:
`financial.m` excludes the rule's two reaction legs from the expected policy path, and a rule that
leans against slack cuts sooner than the own-lag root implies, so the derived long-rate response
is an **upper bound**. Named debt — closing it needs a joint expectation over
{`i_gap`, `pi_gap`, `u_gap`}, and the supply block is estimated after `financial`.

**Cutover battery: 46 of 56 sign matches** (was 35 of 45), 10 wrong-signed, **zero absent** (was
4). ⚠ **`eps_pibar_au` is constructible for the first time and its named debt is discharged** —
the stated reason ("no inflation target and no Taylor rule, so the nominal anchor the shock moves
does not exist") died with this block. **6 of its 7 legs match on sign.** Its magnitudes are
4–28× certified and that is disclosed, not scored: the twin has no offsetting nominal structure
for an anchor shift. **§1.-74's disclosed nominal indeterminacy closes with the anchor.**

---

## ⚠⚠⚠ Two predictions this register made, both falsified, both recorded

### T6 improves by two thirds and still fails

| | §1.-78 | §1.-79 |
|---|---|---|
| T6 residual (wall 5e-3) | 4.085e-02 | **1.474e-02** |
| terminal slack divergence | −2.6038 pp | **−0.9240 pp** |
| dlog P at the horizon | 0.2142 | **0.0956** |

§1.-78 attributed T6 to the missing rule. The rule is here, at production's own form and near
production's own coefficients, and the gap still does not close. **A rule can lean against a gap
whose reference object is exogenous to the shock; it cannot close it.** A permanent commodity boom
raises the twin's ACTUAL employment above a TREND employment that cannot follow — trend employment
is population × trend participation × (1 − NAIRU/100), and the NAIRU is an exogenous AR(0.97)
(§1.-76). **The debt moves to "the NAIRU is not structural"**, whose circularity result bounds how
it can be paid. T6 is not widened and not reclassified. `T_valid` 163 → **168**.

### Parity 3's crowding-out legs did not close either

§1.-75 wrote, and `govt_shock.m`'s header repeated: *"Those misses are the MISSING TAYLOR RULE and
close when a rule migrates; nothing may be retuned toward them."* The rule migrated; twin ln_C is
+1.0096% against a certified −0.359%. The rule **reacts, and in the right direction** — measured
and now printed: policy rate **+0.3332 %/q @Q31**, long rate +0.1716, unemployment gap −0.8923 pp
@Q11. It is simply not enough against a 1pp-of-GDP impulse, because consumption's only rate channel
is the kind-ll `AU_I_GAP` component at `a_c_i` and business investment's is `AU_RKB_GAP` through
the long rate. **The attribution moves from "no policy reaction" to "the rate channels the reaction
must work through are too weak"** — the same object as business investment's 6.2% monetary
magnitude. The falsified paragraph is left standing in the script as the record of what was
predicted.

---

## New guards, and one restated control

**Gate WALL 11** (eleven walls now): the nominal anchor must agree between the bridge that builds
the series and the compiled model that carries the equations. `max|res_AU_PIBAR|` and
`max|res_AU_PI_GAP|` both **0.000e+00** at a 1e-12 wall, negative control 7e+05×. ⚠ **It is the
guard that would have caught this session's own defect** — `AU_I_GAP` was wrong for four sessions
because nothing compared the twin's rate state against production's definition of it, and a
residual that must invert to machine zero is a comparison that cannot be forgotten.

The policy block ships two walls of its own: the slack leg must estimate **negative** (written with
a PLUS in the `.mod` precisely so a wrong-signed estimate cannot be disguised by the parameter's
name — the `fx_ok` lesson ported to a new leg), and |rho| < 1.

⚠⚠ **A control fired and its premise was wrong — restated, not widened, for the third time in this
migration** (§1.-74's T4, §1.-76's T6, now this). `financial.m`'s EH derivation required the
truncated 40-quarter path sum to match the analytic **infinite** sum within 1%, with the comment
*"if the policy rule were ever re-estimated near a unit root this leg would fire"*. At rho = 0.9616
it fired. **But the model uses the truncated sum, because a 10-year rate genuinely IS a 40-quarter
average.** "The truncation is numerically adequate" and "the 40-quarter average equals the
infinite-horizon average" are different claims, and only the first is a requirement; the second is
false as economics at any realistic smoothing parameter, and asserting it would force the rule's
persistence *down* to make a wall pass. Replaced by a control that tests the **machinery** — the
matrix recursion must reproduce an independent explicit forward iteration, |diff| 0.000e+00 — with
the span **disclosed**: a 10-year rate covers **79.1%** of the expected policy path.

## Three stale claims corrected in place

- `build_dbase.m`'s *"Same object class as production's belief state i_gap"*.
- `monetary_irf.m`'s hardcoded *"Magnitudes remain 1–11% of certified"* — now recomputed each run.
- The belief/realized persistence wedge, previously *"an artefact of two reduced-form fits"* that
  would close *"when the nominal block brings a rule"*. The rule arrived and the wedge did **not**
  close, because it is now **production's own configuration** — the belief-`a1_i`-vs-live-rule
  split register §5 closed as the insulated-belief-VAR property. It is a design choice, not a
  defect.

## Every token, from one run

13 blocks `ESTIMATED` · **`PILOT GATE: ALL PASS` (eleven walls)** · `STEP 5 BELIEF LAYER: ALL PASS`
· `CUTOVER PACKAGE: ALL WALLS PASS` · `PARITY 3: WALLS PASS` · `PARITY 1`: sign on all eight ·
**`PARITY 2: WALL FAILURE`** (T6).

## Open, re-ranked by this pass

1. **The NAIRU is not structural** — now the binding debt on T6, bounded by §1.-76's circularity
   result.
2. **The rate channels are too weak** — the new attribution for parity 3, and the same object as
   business investment's 6.2% monetary magnitude.
3. The EH joint-expectation debt (`financial.m`).
4. The I/K stock–flow closure (§1.-77, still unstarted).
5. The PF half of scoping §6; the STATE question.
6. ⚠ Still standing for the principal and untouched: `au_pac.mod:2489`'s comment contradicts its
   own equation at `:2147`.
