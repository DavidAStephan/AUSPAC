# dd-twin §1.-76 — the STRUCTURAL supply side, the belief-layer ratification, and Step 5

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2f4f07ad | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Executes `research/sessions_archive/NEXT_SESSION_dd_twin_supply_and_beliefs.md` in the principal's stated
order: **(1) replace the filter-based supply side with a structural one; (2) ratify the
belief layer and run Step 5.** Production untouched throughout; `dynare/au_pac.mod`,
`dynare/aux/*.mod`, `dynare/pins/CURRENT_IRF_PINS.txt` and
`research/comparators/standard_shocks_2026-08-19/` were all **read** and none regenerated. R6 holds:
nothing here is conformance evidence for production, or the reverse.

Every token green: 13 block reports `ESTIMATED`, `PILOT GATE: ALL PASS` (now **nine** walls
plus WALL 5b), `STEP 5 BELIEF LAYER: ALL PASS`, `PARITY 2 … ALL WALLS PASS`,
`CUTOVER PACKAGE (§6 items 1, 4, part 5): ALL WALLS PASS`.

---

## 0. The headline the prompt asked for first: the PRICE SIGN

> "⚠⚠⚠ `AU_PROD_TR` IS LOAD-BEARING FOR THE PRICE SIGN … Re-run the monetary parity leg
> immediately after the swap and report the sign either way."

**The sign HELD, and it got bigger.**

| | inflation peak on a 100bp tightening | certified |
|---|---|---|
| §1.-75, filter trend productivity | −0.001132 %/q @Q6 | −0.0748 %/q @Q5 |
| §1.-76, production-function trend productivity | **−0.002719 %/q @Q23** | −0.0748 %/q @Q5 |

This is the load-bearing result of the pass, and not because the number moved. §1.-75's fix
— put **trend** unit labour cost in the price target instead of actual — was made on a
theoretical argument and then measured against a *filter*. A filter of measured productivity
is exactly the object most likely to make that fix work by accident, because a trailing mean
of `log(Y/N)` is guaranteed to be acyclical-ish at long horizons whatever the model does. The
structural trend is a different object built from factor inputs, and the sign survives it.
**The §1.-75 fix was not an artefact of the particular trend.**

Why it is safe, stated as a wiring fact rather than a correlation: in the joint model
`AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L`, and the efficiency trend and trend labour supply are
both exogenous. The **only** channel by which a monetary shock can move trend productivity is
the capital stock: at `I/K = 0.01726`/q a sustained 0.02 % investment fall moves K by ~7e-3 %
over twenty quarters and `Y*` by α times that — four orders of magnitude below the certified
inflation peak. The incumbent had no such channel either; what changed is that the new trend
is a genuine trend rather than a ~20-quarter-lagging average.

---

## 1. ITEM 1 — the structural supply side

### 1.1 What replaced what

| object | §1.-75 | §1.-76 |
|---|---|---|
| `AU_YSTAR_L` | potential employment × cumulated trailing-mean productivity growth, **re-centred** | **CES production function** over a perpetual-inventory capital stock and trend effective labour |
| `AU_PROD_TR` | cumulated trailing-mean of measured productivity | **`Y*/N*`**, the production function's own, with a wp1044 Eq-7 **broken deterministic** efficiency trend |
| `AU_UBAR` | 40-quarter **one-sided** trailing mean of `u` | production's own NAIRU proxy — full-history two-sided HP(1e5) |

Everything is built in `dd_twin/data/build_dbase.m` and recorded in
`dd_twin/data/supply_construction_report.txt`.

### 1.2 The production function

`ln Y* = ln γ + le + (σ/(σ−1))·log( α·exp(((σ−1)/σ)·(ln K − le)) + (1−α) )` — **au_pac.mod:2480's
algebraic form verbatim**, with `σ = sigma_nm = 0.5366` and `α = alpha_nm = 0.35` IMPOSED off
the compiled model (`sigma_ces = 0.5178` is the aggregate labour-FOC estimate, a different
object, printed as a comparator). Written on the ratio `ln K − le` so every term inside the
exponential is O(1) whatever the level of the stock.

* **Capital is endogenous and accumulates the twin's own investment**, which is production's
  standing ruling that potential reads ACTUAL capital (memory `project_capital_in_potential_output`).
  **Two** stocks, because one depreciation rate cannot serve both: business at `delta_k =
  0.0134`, dwellings at `delta_h = 0.00718`, both compiled values. Measured: a single-stock PIM
  at `delta_k` undershoots the ABS stock's growth by **23 %**; the two-stock version by **10 %**.
  That is what settled the split.
* **The PIM is used, not the ABS series, and the reason is stated**: the ABS stock is annual and
  linearly interpolated, so it carries no genuine quarterly information; and only a stock
  accumulated from the model's own investment can be an endogenous state with an exact
  accumulation identity to wall-test. The residual ~9 % level gap is **public investment**,
  which §1.-75 already disclosed the twin does not separately identify. The ABS series is used
  once, as the level anchor, and is otherwise a comparator.
* ⚠ **Carry the stock in $bn, not $m, and it is load-bearing.** `dynatol.f` is an ABSOLUTE
  residual tolerance (§1.-73). A stock at ~8e6 floors its accumulation residual at ~1e-9 —
  the gate's own wall. At $bn it floors at ~2e-12, and WALL 7 comes out at exactly 0.
* **γ is pinned by the wp1044 §3.1.2 normalisation** `K = E·L` at a base period, giving
  `γ = Y/K` there. The base period is chosen **structurally** — the quarter closest to
  potential, `|u − NAIRU|` minimal, which lands on 2019Q1 — and **not** to centre the gap.
  That is what leaves WALL 9 able to fail.
* **Trend efficiency is the wp1044 Eq-7 broken deterministic trend** of the inverted-CES Solow
  residual (breaks 2002Q2 / 2008Q3 + a COVID level shift), the method
  `data/estimate_trend_efficiency.m` already implements for production. Deterministic is the
  point: a trend that cannot bend to the cycle cannot hand the price target a procyclical unit
  labour cost. Fitted regime growth **0.9146 / 0.2146 / 0.1442 %/q**, bracketing the compiled
  `g_prod = 0.40 %/q`; R² 0.9879. The decline is the measured AU productivity slowdown.
* **Trend participation and trend hours** get the same broken trend plus a cyclical term on the
  unemployment gap, so their cycles are removed by an economic relation rather than a window.
  Both cyclical coefficients come out negative as theory requires (−0.003532 and −0.001562 per
  pp), R² 0.918 and 0.955.
* **No population series is needed.** `LF/LFPR` is population, so the actual participation rate
  cancels and only the trend survives. `data/abs_3101_erp_q.csv` ends 2025Q3, a quarter before
  the labour panel, and would have shortened every derived range for nothing.

**The gap that comes out** — `mean −0.000134, sd 1.005 %, drift −0.034 pp over the sample`,
and **not re-centred**. §1.-75's construction added `mean(log Y − ystar)` explicitly, which
made any such check a tautology. `corr(AU_Y_GAP, −u_gap) = +0.492` is now a genuine
validation: the unemployment gap is built from the unemployment rate alone and the output gap
from the production function alone.

### 1.3 ⚠⚠ The NAIRU is NOT structural, and two structural constructions were built and failed

The prompt asked for "a structural NAIRU". **It is not delivered, it is a named debt, and the
two failures are the informative part.**

**(a) A wage-Phillips-curve NAIRU** — the textbook object: an unobserved AR(`rho_ustar` = 0.97,
ported) state identified by an accelerationist wage Phillips curve, estimated by maximum
likelihood with a Kalman filter and RTS smoother. ML **piled up** at signal/noise 1e-6 and
returned a **constant** NAIRU of 6.28 pp with a slack coefficient of **−0.019**. That is the
repo's own `project_au_flat_phillips` ruling arriving from a new direction: the AU wage Phillips
curve does not identify a NAIRU on 33 years of data with the twin's reduced-form wage equation.

**(b) An Okun-identified NAIRU** — `u* = u` minus the output-gap-implied cycle, with (ρ, ω)
chosen to make the NAIRU as smooth as possible. **Degenerate, and the reason generalises.**
The NAIRU re-enters potential output through the labour-supply term `(1 − u*/100)` at CES
weight `1 − α = 0.65`, so a NAIRU identified FROM the output gap has no independent content.
The fixed point converges — loop gain ≈ −0.42 — onto `u* = u`: y_gap sd collapses to 0.9 %,
u_gap sd to 0.33 pp, i.e. no cycle at all.

> **THE CIRCULARITY IS THE FINDING, and it is not a twin problem.** Any supply side in this
> family needs employment at the NAIRU to compute potential output. Production escapes it by
> declining to identify the NAIRU at all: `u_star_gap` is EXOGENOUS, an AR(0.97) on `eps_ustar`
> (au_pac.mod:2713), calibrated. The twin now does the same thing with the same object.

**What the swap did fix, and it is not cosmetic.** The incumbent 40-quarter trailing mean is
ONE-SIDED. At 2025Q4 it reads **4.90 pp** against an actual 4.26 and an HP trend of 4.23 — a
**0.68 pp end-of-sample bias**, i.e. a permanent phantom unemployment gap of that size sitting
under every block that loads slack, right at the forecast origin.

### 1.4 THE NAIRU IS NOW A LIVE MODEL STATE, which is a different thing from structural

`AU_NSUP_L` and `AU_LSUP_L` carry trend labour supply **excluding** the `(1 − u*/100)` margin,
and `blocks/supply.mod` multiplies it back in. Without that split, `AU_UBAR` would only ever
have entered through data already built and a NAIRU shock would have **no transmission at
all** — `AU_U` feeds no other equation. It is production's own wiring (`dln_n_star_bar` carries
`dln_emprate`, the NAIRU margin, into trend employment and hence potential). This is what makes
`eps_ustar` — one of the ten certified standard shocks — constructible for the first time, and
§3.2 below is what it exposed.

### 1.5 The three new walls, each with a control that bites

| wall | result | negative control |
|---|---|---|
| **7** capital accumulation identity inverts to machine zero | `max\|res_AU_KB\| = max\|res_AU_KH\| = 0.000e+00` (wall 1e-9) | a depreciation rate wrong by 1e-4/q would put **4.938e-01** in that residual, 5e8× the wall |
| **8** CES holds **end to end through the simulation** (simulated `AU_YSTAR_L` vs the CES recomputed from simulated `AU_K` and simulated `AU_ELS_L`) | **1.776e-15** (wall 1e-10) | the same comparison with α perturbed by 0.01 gives **3.696e-04** |
| **9** the gap is mean-zero and driftless **without being re-centred** | mean **+0.000029**, drift **−0.0015** over the sample | the same test on the gap plus a 2 pp level shift and a 3 pp drift comes out FALSE |

WALL 8's stated limit: it tests that the model computes the CES it declares. It does **not**
test that the CES is the right production function — σ and α are imposed and not identified here.

### 1.6 Okun is a genuine free estimate again

`au_u_rho = 0.8332`, `au_okun = 13.0831`, implied long-run ratio **0.784 pp per 1 % output
gap** (conventional 0.5; §1.-61 measured production's implied ratio at 0.66 — comparators,
never walls). §1.-75's 0.9565/1.7651 are **not comparable**: the gap they were estimated on is
a different object. Under the *rejected* Okun-NAIRU design these coefficients would have BEEN
the identifying restriction and the regression a tautology; they are not.

---

## 2. THE SECOND §1.-75-CLASS FINDING: the wage and price targets used different productivity

**Found by a wall firing, which is what the wall was for.** `tot_parking` WALL T6 came out at
**7.438e-03** against a 5e-03 wall on a permanent ToT shock, the first time it had ever failed.

The mechanism. The wage target imposed unit homogeneity in **actual** productivity, `P·Y/N`;
the price target has imposed it in **trend** unit labour cost, `W/AU_PROD_TR`, since §1.-75. So
the wage EC pinned `log W − log P = log(Y/N)` while the price EC pinned
`log W − log P = AU_PROD_TR`. **Two error corrections pinning the same object to two different
things**, which has no steady state at all when they diverge: wages and prices drift.

They did not diverge while `AU_PROD_TR` was a moving average OF actual productivity — which is
exactly why nothing caught it for a session — and they diverged the moment potential output
became a production function. The divergence is real, not numerical: a permanent commodity boom
raises mining investment, hence capital, hence potential output and trend productivity, while
ACTUAL productivity does not follow, because the twin's output is demand-determined and its
employment target's output elasticity is 0.666, not 1.

**The fix is a port, not a tuning.** Production's wage equation indexes to
`dln_prod = dln_lambdaN` — the labour-augmenting TREND, not measured productivity. The twin's
wage target now reads `log(AU_PQ(-1)) + AU_PROD_TR(-1)` at imposed unit elasticities, and
actual productivity growth still reaches the wage through the short-run host leg
`au_w_prod_sr*diff(log(AU_YER/AU_N))`, which is where production puts it. **Trend in the
target, actual in the short-run leg, in both blocks.** T6 restated against what is imposed:
**1.936e-03** (wall 5e-3), pass.

⚠ **The general lesson, and it is a guard-design lesson.** T6 was written at §1.-74 against the
then-current price target. §1.-75 changed that target and did not revisit the wall, so for one
session T6 tested an identity the model no longer imposed — and it kept **passing**, because
the filter `AU_PROD_TR` happened to be inert under the shock it was tested with. **When a
target's specification changes, re-read every wall that names the object it dropped.**

The old actual-productivity residual is now **printed, not walled**: the trend-vs-measured
productivity wedge at Q240 is `dAU_PROD_TR 0.007788 − dlog(Y/N) 0.002464 = +5.324e-03`.
Nothing in the twin restricts it, and its size is the size of the missing supply→demand
channel (§3.2).

---

## 3. ITEM 2 — ratification, Step 5, and the cutover package

### 3.1 CHECKPOINT 1 — the belief layer, ratified, and the evidence re-verified first

The principal directed ratification on 2026-08-20. **The evidence was re-verified before the
ruling was recorded, per the prompt's instruction to stop rather than ratify against evidence
that had moved.** It reproduces at 13 blocks: gate WALL 5 matches **24 of 24** frozen
`h_pac_c_*` literals with worst `|diff| = 4.716e-17`, and WALL 4's per-component mint and GN
scalar are unchanged.

**One correction rides with the ruling**, as the prompt required: §1.-71 also recorded that
the host EC term must be `pac_target_nonstationary(...)`. §1.-74 proved that wrong — it
resolves to the O-target alone, so the host error-corrects to the TREND. **Design II is
ratified in its CORRECTED form**: the host reads the composite TARGET VARIABLE.

### 3.2 STEP 5 — Design II across all six production companions

`blocks/design2_spec.m` + `make_design2.m` + `design2_mint.m` + `step5_report.m`.

**The five new mint units are GENERATED from production's own companions, not hand-copied**, and
that is a doctrine choice: a hand-copy of a 250-line companion is a snapshot that goes stale
silently — this repo's dominant failure mode — while a generator reads the companion from
`dynare/aux/` every run and **errors** if its shape has moved. `consumption_design2.mod` stays
hand-written; it is the §1.-71 ratification article.

| block | form | c1 | c2 | frozen | worst \|diff\| |
|---|---|---|---|---|---|
| consumption | design2 | 25 | 25 | 24 | 4.716e-17 |
| business_inv_nm | design2 | 24 | 24 | 23 | 6.939e-17 |
| housing_inv | design2 | 22 | 22 | 21 | 4.667e-17 |
| employment_nm | design2 | 23 | 23 | 22 | 4.705e-17 |
| pQ_nm | design2 | 24 | 24 | 23 | 4.163e-17 |
| business_inv_m | **simple** | 23 | 23 | 23 | 4.597e-17 |

Bijective in both directions on every block. Three things this establishes that one block could
not:

1. **The belief layer is not a consumption result.** §1.-71 ratified Design II on one
   companion; a single block cannot distinguish "the composite target preserves the forward
   transmission" from "this companion happens to be block-diagonal in a way that makes it work".
2. ⚠ **The minted h-vector is INVARIANT to the host's error-correction expression, and that had
   never been tested.** `consumption_design2.mod` ships the §1.-71 host form; the five generated
   units ship the §1.-74 corrected one. Both reproduce their frozen literals bijectively at bit
   level. `hVectors.m` implies it — it reads {ec speed, ar lag, discount} and the companion,
   never the EC's target expression — but nothing had measured it. **Consequence: the §1.-74
   ×8 defect was a SIMULATION defect only. The expectation was always right; the error
   correction was pointed at the wrong object.**
3. **Mining is the control that keeps the precondition from being decorative.** It reads DEAD
   (`sigma_ibm = 0`) and takes a SIMPLE `kind = dl` target. One of the six comes out the other
   way, so the read is a reading.

**New WALL D in every mint: growth neutrality is COMPANION-INDEPENDENT.** Perturb `lambda_q`
(a companion coefficient every one of the six carries) — the h-vector must MOVE and the GN
scalar must stay BIT-IDENTICAL, then restore bit-exactly. Both halves are required; a test in
which nothing moved would be vacuous. §1.-71 measured this on one toy across four trend idioms,
and it is the claim `aux_consumption_dd.mod`'s own header got wrong. It now holds on the six
real production companions.

**Gate WALL 5b** carries the five further bijections, so this is in the battery and not just in
a memo.

**What Step 5 does NOT establish, stated plainly.** These are MINT units, never cherrypicked and
never simulated. They establish that the composite machinery reproduces production's forward
transmission on production's own companions. They do **not** put a 23-state gap-space companion
inside the twin: those states are model-internal by design, so host NLS against them stays
impossible until the blocks producing them migrate **and** the twin grows the states themselves.
The twin's estimable blocks still run 2–4-state reduced companions, and §1.-72's measurement of
what that costs — `yh_ratio_hat` alone is 54.6 % of consumption's expectation and has no twin
state — stands unchanged. **Step 5 closes the DESIGN question, not the STATE question.**

### 3.3 The cutover package (§6), partial and stated as partial

`parity/cutover_package.m`. Delivered: §6.1 (the standard-shock battery) and §6.4 (the §11.1
ruled property). Named as needing a perfect-foresight twin that does not exist: §6.2 (twin-PF
vs ll R1/R2 through the G1 chain), §6.3 (E2/E3), and §6.5's PF constructions.

**§6.4 — the §11.1 ruled property HOLDS in the twin** (WALL C1), with a negative control on the
no-shock baseline that comes out FALSE: consumption −0.0782 % @Q8, business investment
−0.0238 % @Q19, dwelling −0.0682 % @Q7, imports −0.0813 % @Q31 all fall, the 10-year rate rises
+0.0185 %/q @Q1.

**§6.1 — 7 of the 10 certified shocks are constructible; 31 of 49 legs match on sign.** The
per-shock reading is the informative part:

| shock | sign score | reading |
|---|---|---|
| `eps_i` 100bp tightening | **7/7** | fully coherent; ratios 0.009–0.107 of certified |
| `eps_c` consumption demand | 6/7 | shock RESCALED to the certified normalisation (peak consumption 1.0047 % of GDP against a 1.0000 % target, DERIVED); exports miss because the twin's exports read world demand and the exchange rate only, and neither moves — an absent response, not a wrong-signed one |
| `eps_s` 10 % appreciation | 6/7 | imports miss: the twin's ABSORPTION channel swamps the relative-price channel, so imports fall where production's rise |
| `eps_g` +1pp of GDP | 2/7 | the crowding-out legs, already attributed to the missing Taylor rule (§1.-75) and unchanged |
| `eps_tot_perm` +10 % permanent | 4/7 | |
| `eps_wdr` +1 % permanent | 6/7 | |
| `eps_ustar` NAIRU −1pp | **0/7** | **see below** |

⚠⚠ **`eps_ustar` MISSES ON EVERY LEG, and that is the most useful result in the battery.**
Production's answer to a 1 pp NAIRU cut is expansionary — GDP +0.612 % @Q12 — because
production has a supply-side channel to ACTUAL output: lower equilibrium unemployment lowers
the real wage, firms hire, output rises. The twin's answer is contractionary on every leg
(GDP −0.531 %, consumption −2.543 %, imports −3.573 %) because **the twin has no supply→demand
channel at all**: a NAIRU cut raises trend labour supply, raises potential output, and
therefore only OPENS A NEGATIVE OUTPUT GAP, which the gap-loaded targets in employment,
imports and prices then read as contraction.

This is the same debt the T6 disclosure sizes, isolated by the one shock that has no demand
component. **It was not measurable before this pass** — with `AU_UBAR` folded into the bridge
the shock had no transmission whatsoever, and a zero response and a wrong-signed one look
identical in a sign table only if nobody checks. Naming it costs nothing and hiding it would
have cost the next session.

Three shocks are NOT constructible and each carries its reason: `eps_pop_bar` (no population
block — trend labour supply is exogenous), `eps_ibar_us` (no world interest rate), `eps_pibar_au`
(no inflation target and no Taylor rule, so the nominal anchor the shock moves does not exist —
§1.-74 disclosed the unit root).

⚠ The §6 provisional **magnitude** walls (1e-2 relative on peaks) are deliberately NOT applied
in this script. They would fail everywhere and say nothing new; the magnitude attribution lives
in `parity/monetary_irf_report.txt` and is unchanged in kind.

---

## 4. The monetary parity record, eight legs

**Sign passes on all eight.** Consumption −0.0782 % @Q8 (reverts by Q60), business investment
−0.0176 % @Q16, dwelling −0.0682 % **@Q7 — phase exact**, prices −0.002719 %/q @Q23,
employment −0.0312 % @Q12, unemployment +0.0257 pp @Q13, term structure +0.0741 pp ann.,
exchange rate −0.0164 % @Q7 (`fx_ok`).

⚠ **A §1.-73 headline regressed further and it is said plainly.** That entry reported phase
parity on BOTH investment legs; §1.-74 lost business investment to Q13; this pass moves it to
Q16. Only dwelling still matches phase exactly. The earlier double match was partly
coincidental and has been treated as such since §1.-74.

Three stale paragraphs in `parity/monetary_irf.m` were **corrected in place** rather than left
to be quoted: the price-leg attribution still said "there is no wage block" (there has been one
since §1.-74) and described the target as carrying nominal ULC (it has carried trend ULC since
§1.-75); the GE bullet still said no income, employment or FX response exists; and the
"five of six PAC blocks" bullet listed six names. The income loop closed at §1.-74 and nobody
had gone back.

---

## 5. What is open

* **A structural NAIRU** — the named debt of §1.-3 above, with two measured failures and a
  statement of what it would take: a jointly estimated wage–price system with a labour-supply
  block. The circularity result bounds how much any such attempt can hope for.
* **A supply→demand channel** — the debt `eps_ustar` isolates and T6 sizes (5.324e-03 at Q240).
  Until it exists the twin cannot answer any supply-side shock correctly, and that is now
  measured rather than suspected.
* **§6.2 / §6.3 / the PF half of §6.5** — all blocked on a perfect-foresight twin. Production
  has PFMODE (§1.-66) and the twin does not. This is the single largest remaining piece of the
  cutover package, and a per-regime parity record is meaningless until then because the twin
  has one regime analogue.
* **The STATE question** — the twin's reduced companions against production's 23–24-state
  gap-space ones. Step 5 closed the design; this is the remaining cost, unchanged at §1.-72's
  measurement.

## Reproduce

```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')"        # everything
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_design2_mint.m')" # the six mints
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/gates/run_gate_only.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_parity.m')"
```
