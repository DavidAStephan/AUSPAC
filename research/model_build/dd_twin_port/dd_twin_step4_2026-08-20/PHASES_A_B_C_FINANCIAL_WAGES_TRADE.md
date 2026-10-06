<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

# dd-twin Phases A–C — financial/FX, wages, trade; and the error-correction defect they exposed

Register §1.-74. Principal-directed continuation of §1.-73, in the order recommended and
approved: **financial/FX → wages (with the ULC loop as an explicit deliverable) → trade.**
`dynare/` untouched throughout; the pin file and the certified standard-shock battery are read,
never regenerated.

The twin now carries **eleven blocks** — consumption, policy, financial, mining, business
investment, dwelling, employment, prices, wages, exports, imports — in one joint model of 76
endogenous variables, and `run_pilot.m` runs the whole chain with **zero aborts**:

| artefact | token |
|---|---|
| `blocks/*_block_report.txt` (11) | `… ESTIMATED` |
| `blocks/consumption_design2_mint.txt` | `DESIGN II MINT: ALL PASS` |
| `gates/pilot_gate_report.txt` | `PILOT GATE: ALL PASS` (6 walls, **28** replication series ≤ 3.8e-09) |
| `parity/monetary_irf_report.txt` | `WALLS MISS — EXPECTED, ATTRIBUTED` (7 legs) |
| `parity/tot_parking_report.txt` | `ALL WALLS PASS` (T4 rewritten, T6 new) |
| `probes/pac_host_probe_report.txt` | `REPRODUCED, CONTROL PASSES` |

---

## 1. The defect that mattered most was not in any of the three phases

Chasing why Phase A's term structure barely moved business investment turned up a **structural
error in every Design II block**, present since §1.-71 and inherited by all four composite
targets.

`pac_target_nonstationary(...)` resolves to the O-target **alone**. With the host written the way
§1.-71 recorded as mandatory, the error-correction term corrects to the **trend**, and the
kind-ll gap components reach the host through the forward expectation and nowhere else.
Production does not do that — `b0_c*(c_hat(-1) - ln_C(-1))` corrects to the **full** target, and
`c_hat` carries `a_c_i*i_gap`. The twin was error-correcting to the wrong object.

The fix needs no algebra: the composite target is already a model variable, so the host reads it.
What the grammar permits was measured, because three of four forms are rejected:

| host EC term | outcome |
|---|---|
| `ec*(AU_HH_TARGET(-1) - log(y(-1)))` | **compiles** — shipped |
| `ec*(pac_target_nonstationary(...) - log(y(-1)))` | compiles — what §1.-71 recorded, and economically wrong |
| `ec*(pac_target_nonstationary(...) + w*gap(-1) - log(y(-1)))` | `Error finding EC part of PAC equation` |
| `... + ec*w*gap(-1)` as a separate term | `Unsupported expression in PAC equation` |

**So the §1.-71 convention "the host EC term must be `pac_target_nonstationary(...)`" is wrong and
is corrected here.** Two consequences follow that the harness had to learn: the `_ns` auxiliary is
no longer generated at all (every `equation.evaluate` list moves to the target variable), and
**the composite target's own equation must be cherrypicked explicitly** — the `pe_*` component
auxiliaries come across with the host, the target equation does not, and omitting it leaves the
joint model declaring a variable with no equation to define it.

**Effect, measured on the monetary IRF with everything else held fixed: the twin's transmission
multiplied by roughly eight.** Consumption's peak went −0.008155% → −0.063911%, business
investment −0.001792% → −0.014842%, dwelling −0.007242% → −0.063695%. Design II already
reproduced production's *forward* channel bit for bit (gate WALL 5); this restored its
*error-correction* channel.

## 2. Phase A — financial/FX

`blocks/financial.{mod,m}`. **No PAC target here, and that is the faithful port**: production's
long rate is the expectations-hypothesis identity `i_10y_eh = pv_i + tp + cp_gap`
(`au_pac.mod:2834`), not an error-correction block. The precondition does not apply — there is no
target to read gap loadings off — and saying so mattered, because reaching for a composite target
would have invented a block production does not have.

- **The EH weights are imposed and DERIVED, not fitted.** Under the policy block's estimated AR(2),
  a 40-quarter average expected rate is a fixed linear function of two states; `financial.m`
  computes the weights from `policy_block_report.txt` (0.074094 on `i_gap_t`, 0.022336 on its lag)
  and checks them against the analytic infinite path sum (2.963746 vs 2.963789). The control fires
  if the weights never move off their placeholders or if the rule drifts toward a unit root.
- **The term premium is the residual**, deliberately: it inverts to the observed EH residual, so a
  parity run with all residuals zeroed gives the pure expectations response — and the same
  residual is the `eps_tp` shock a future parity leg needs.
- **Estimated speeds**: `au_s_rho` 0.9420, `au_s_uip` 0.3401 (right-signed), `au_rkb_i10y` 0.6811,
  `au_rkb_ar_L1` 0.2498.
- **The wiring change that was the point**: `AU_RKB_GAP`'s realized law moved out of
  `business_inv.mod` into the financial block, tied to the twin's 10y. Business investment's
  kind-ll component was previously driven by its own residual alone — wired, weighted, and never
  moving.

**Prediction made before the run, and met.** The block's header states that production's `pv_i`
runs off the belief VAR at `a1_i` = 0.93 while the twin's runs off the realized AR(2) summing to
0.66, so the twin's long rate should move about a third as far on an identical EH mapping. The
measured ratio is **0.36** (+0.0741 pp annualised against a certified +0.2062). Nothing structural
is missing there; a belief law is.

**`fx_ok` was ported on day one**, not after a wrong sign survived a re-pin cycle: the twin
appreciates on a tightening throughout Q1–Q12, peak −0.0164% @Q7 against a certified −1.32% @Q8.
Object mismatch disclosed — the twin's is a nominal TWI gap, production's a real exchange rate.

⚠ **A prompt fact was wrong and checking it mattered.** The Step-4 prompt listed `FXRTWI` with
"318 obs to 2026Q2 `[stated]`". That is the *file's* row count; the *series* has **14
observations** (2023Q1–2026Q2). The spliced `FXRTWI_full` (225 obs from 1970Q2) is what the bridge
uses.

## 3. Phase B — wages, and a correction to §1.-73's attribution

`blocks/wages.{mod,m}` plus two new identities. The precondition applied to a block that is not a
PAC host in production reads its Phillips-curve loadings, and is decisive twice: `gamma_w` = 0
(**dead** — production has no direct price-indexation leg, so the twin ports none; prices reach
wages through the target only), and `kappa_w` = 289.8781 on `pv_u_gap` (**live, dominant,
unconstructible** — unemployment needs a labour force and the bridge has none). Third outcome
again: simple kind-dd target plus a named debt. The target imposes long-run homogeneity in the
price level **and** in labour productivity — the real product wage equals productivity.

**What became endogenous:** `AU_COE = AU_W * AU_N`, so unit labour cost — the price target's only
trend driver — now moves with wages and employment; and `AU_HH_DIR = AU_COE / AU_PQ`, the
real-income channel §1.-73 deliberately refused to wire while compensation was exogenous.

**⚠ THE PRICE SIGN DID NOT FLIP, AND THAT CORRECTS §1.-73.** The inflation peak moved from
+0.004542 %/q to **+0.002563 %/q** — halved, still positive against a certified −0.0748. §1.-73
recorded the constraint as *prices cannot be parity-evaluated before wages migrate*. Building the
block shows that was too generous to the twin. Three separate legs of the wage-price system —
`kappa_w` on unemployment, `a_pQ_u` on the unemployment gap, `a_pQ_y` on the output gap — are all
**supply-side** objects, and none arrives with wages. The mechanism is visible in the twin's own
arithmetic: employment's estimated output elasticity is 0.67, so a 1% output fall takes employment
down 0.67% and measured productivity down 0.33%, **raising** unit labour cost exactly when demand
is weak. That is real (labour hoarding); production offsets it with slack legs the twin has not
got.

**Corrected constraint: prices cannot be parity-evaluated before the SUPPLY BLOCK.** Measured, not
asserted — and the halving is itself the evidence that the wage channel is live and working in the
right direction.

**Nominal indeterminacy, disclosed.** With wages homogeneous in prices and prices in wages, the
nominal *level* has a unit root: nothing anchors it, because the policy block is a reduced-form AR
rather than a Taylor rule. The real dimension is pinned — the real wage gap is AR(1) with root
1 − (ec_wage + ec_price) — so the loop is stable where it needs to be and indeterminate where the
twin has no anchor. No wall may be written as if the price level returned.

## 4. Phase C — trade

**The data was never missing.** The prompt marked exports/imports/`ln_wdr` `[assumed-absent]` and
said to find them first. Found: ABS 5206 chain-volume exports (`A2304114F`) and imports
(`A2304115J`), 267 observations to 2026Q1, already on `data/model_data_quarterly.csv`; world
demand in the certified `data/wdr_observable_q.csv` (142 quarters). The mark did its job — it was
checked rather than trusted.

**And the Phase-5 blocker does not arise.** The ll-model trade migration paused because a trending
`ln_wdr` drove the target to I(2). In dd form world demand is simply an I(1) log level in the
O-target and the host differences it; no `trend_component_model` is needed at this level.

- **Exports** (Design II): kind-dd world demand at production's `beta_x` = 1, plus a kind-ll
  competitiveness component at `gamma_x`/100. **The first block whose live loading became
  constructible because an earlier phase supplied the state** — the exchange rate arrived in Phase
  A. Production's `b2_x` US-demand leg is ported and estimated (`us_ygap` is on the panel).
  Disclosed: production scales 61.6% of exports on sectoral *capacity*, which the twin has not got.
- **Imports** (Design II + a debt): kind-ll relative import price at `gamma_m_pne`/100;
  `chi_m_cyc` = 0.5 on the output gap is **live but unconstructible** — the largest single
  disclosed absence in the block, since imports are the most cyclical part of Australian demand.
  The absorption elasticity is estimated, not imposed, because production imposes 1 on an index
  that is already import-content-weighted and the twin's absorption is not.

Net exports join the demand identity; `AU_ABS` is a new absorption identity.

## 5. Gates and parity

**Gate: ALL PASS**, six walls, **28** replication series, worst 3.821e-09 (wall 1e-6). WALL 6 was
extended to the two new kind-ll components — an under-covering guard is the failure mode it exists
to prevent. Ratios: consumption 0.976, business investment 0.265, dwelling 0.353, prices/wage-gap
3.1e-03, prices/rate-gap 1.7e-02, exports 2.16, imports 51.9.

**ToT parity: ALL WALLS PASS**, with T4 **rewritten and T6 added**. The old T4 asserted that
consumption is exactly inert on a ToT shock; the wage block gave consumption a real-income channel
and the wall **fired** (5.2e-02 against a 1e-8 wall). That is a negative control doing its job, so
it was replaced rather than widened — widening would have hidden the coupling the phase was built
to create. The replacement is the consumption block's own homogeneity identity (long-run response
must equal real labour income's: 0.051679 vs 0.053314, |diff| 1.6e-03), and the new T6 tests the
wage block's homogeneity end to end through the simulation: dlog W − dlog P − dlog(Y/N) =
**4.1e-04**.

**Monetary parity, seven legs**, all read at run time from two cross-checked certified artefacts:

| leg | twin | certified | sign | phase |
|---|---|---|---|---|
| consumption | −0.0785% @Q7 | −0.7276% @Q10 | ✓ | ✗ |
| business investment | −0.0170% @Q13 | −2.1568% @Q11 | ✓ | ✗ |
| dwelling investment | −0.0680% @Q7 | −0.9053% @Q7 | ✓ | **✓** |
| prices (CPI) | +0.00256 %/q @Q4 | −0.0748 %/q @Q5 | ✗ | ✗ |
| employment | −0.0025% @Q8 | not in either registry | ✓ | — |
| term structure | +0.0741 pp ann. | +0.2062 pp ann. | ✓ | — |
| exchange rate | −0.0164% @Q7 | −1.3200% @Q8 | ✓ (`fx_ok`) | ✗ |

⚠ **A §1.-73 headline regressed and it must be said plainly.** That entry reported phase parity
passing on **both** investment legs (business investment Q11, dwelling Q7). With the new channels
live, business investment's peak moved to Q13 and consumption's from Q6 to Q7 — dwelling still
matches exactly, business investment no longer does. The earlier double match was partly
coincidental; the honest statement now is that **one** leg matches phase exactly, untuned.
Magnitudes remain 0.8–11% of certified, and the attribution is unchanged in kind: the missing
supply block, no Taylor rule, and reduced belief companions.

## 6. Standing checkpoints — nothing here is a principal's call taken

1. **Belief-layer ratification (checkpoint 1)** — still open; Step 5 not started; the Design II
   pattern has not been rolled across the six production companions.
2. **Parity walls** — still the §6 provisional values, never tuned toward.
3. **Migration order** — the approved order was executed. The remaining flagged constraint is the
   corrected one: **the supply block gates the price and wage parity legs**, and it now gates more
   than §1.-73 thought.
4. **Fiscal** is the last block of §4 and is not built; the supply side is not in §4's scope at all
   and is the natural next scoping question.
5. R6 holds: nothing in `dd_twin/` is conformance evidence for production, or the reverse.
