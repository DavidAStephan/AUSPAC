# NEXT SESSION(S) — dd-twin: the STRUCTURAL supply side, then RATIFY the belief layer and run Step 5

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2f4f07ad | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->


> **EXECUTED 2026-08-20 — register §1.-76.** Both items delivered; memo
> `research/model_build/dd_twin_port/dd_twin_supply_2026-08-20/STRUCTURAL_SUPPLY_AND_STEP5.md`. Read the register
> entry, not this file, for what actually happened. Three things below were answered
> differently from how they were framed, and the differences are the findings:
> **(a) the NAIRU is NOT structural** — two structural constructions were built and measured
> to fail, and the second failure (an output-gap-identified NAIRU is circular in any model
> whose potential output needs employment at the NAIRU) is a general result, not a twin
> limitation; **(b) the price-sign hazard this prompt named correctly did NOT fire** — the
> sign held and grew, which is what makes §1.-75's fix a result rather than an artefact of
> its filter; **(c) the §6 cutover package is delivered only for items 1 and 4** — the rest
> needs a perfect-foresight twin that does not exist. Kept as the record of what was asked.

Supersedes `research/sessions_archive/NEXT_SESSION_dd_twin_step4_onward.md`, whose Step 4 list is **complete** —
every block in scoping §4 now exists. This is the take-up for the two items the principal has
named, **in this order**:

1. **Replace the filter-based supply side with a structural one.**
2. **Ratify the belief layer (checkpoint 1) and run Step 5.**

**The order is load-bearing and it is the principal's.** Step 5 rolls the Design II pattern across
production's six *real* belief companions, and those companions carry gap states — `yhat_nm`,
`u_gap`, `ln_QN_cyc` — that the twin can only construct from a supply side. Doing beliefs first
would mint composite targets over states the twin cannot produce, which is the
LIVE-BUT-UNAVAILABLE trap §1.-73 named and §1.-75 paid off four times.

---

## Where the program stands

**Thirteen blocks** in one joint model, `dd_twin/run_pilot.m` end to end with **zero aborts**:
consumption, policy, financial, supply, mining, business investment, dwelling, employment, prices,
wages, exports, imports, fiscal.

| artefact | token |
|---|---|
| `blocks/*_block_report.txt` (13) | `… ESTIMATED` |
| `gates/pilot_gate_report.txt` | `PILOT GATE: ALL PASS` (6 walls, worst replication 2.06e-08) |
| `parity/monetary_irf_report.txt` | eight legs — **sign passes on all eight**, phase on dwelling |
| `parity/tot_parking_report.txt` | `ALL WALLS PASS` |
| `parity/govt_shock_report.txt` | `WALLS PASS` (multiplier 1.04; crowding-out legs miss, attributed) |
| `probes/pac_host_probe_report.txt` | `REPRODUCED, CONTROL PASSES` |

**Read first, in order:** register §1.-68 through §1.-75; `dd_twin/README.md` (every measured trap
— read it *before* writing a block); then the three §1.-73/-74/-75 memos under
`research/model_build/dd_twin_port/dd_twin_step4_2026-08-20/`. Memory: `project_dd_twin_supply_2026_08_20`,
`project_dd_twin_phases_abc_2026_08_20`, `project_dd_twin_step4_2026_08_20`,
`project_capital_in_potential_output`, `project_potential_output_hysteresis`.

---

## ITEM 1 — the structural supply side

### What exactly is being replaced

Three objects, all built by trailing-mean filters in `dd_twin/data/build_dbase.m` and all declared
as filters in `blocks/supply.mod`'s header:

| object | current construction | replaces with |
|---|---|---|
| `AU_UBAR` | trailing 40q mean of the unemployment rate | a structural NAIRU |
| `AU_YSTAR_L` | potential employment × cumulated trailing-mean productivity growth, re-centred | production-function potential output |
| `AU_PROD_TR` | cumulated trailing-mean productivity growth | the production function's trend productivity |

⚠⚠⚠ **`AU_PROD_TR` IS LOAD-BEARING FOR THE PRICE SIGN, AND THAT IS THE SINGLE BIGGEST HAZARD IN
THIS ITEM.** §1.-75's headline result — the inflation response finally signing correctly — rests on
the price target being a markup over *trend* unit labour cost, `log(AU_W(-1)) - AU_PROD_TR(-1)`.
Swap the trend and the price sign is back in play. **Re-run the monetary parity leg immediately
after the swap and report the sign either way.** If a structural trend productivity is noisier or
more procyclical than the filter, the sign can flip back — and if it does, that is a finding about
the structural construction, not a licence to keep the filter quietly.

### The design production actually uses — read it, don't assume it

- `ln_QN = ln_QN(-1) + dln_y_star` (`au_pac.mod:2368`) — potential output ACCUMULATES a growth
  rate; it is not a level formula.
- ⚠ **Potential output reads ACTUAL capital**, not a smoothed capital path — see memory
  `project_capital_in_potential_output`. This is a deliberate ruling; do not "improve" it.
- `ln_Leff_cyc` (`:2487`) is the de-drifted EXOGENOUS effective-labour deviation — population plus
  labour-augmenting growth — and **excludes** the capital term that makes `ln_QN_nm_cyc`
  capital-inclusive. The two objects are different and several twin blocks key off the first.
- `u_star_gap = rho_ustar*u_star_gap(-1) + eps_ustar` with `rho_ustar` = **0.97** (`:2713`) — the
  NAIRU gap is an AR, not a filter.
- `lambda_hyst = 0` and it is CLOSED (register §5; memory `project_potential_output_hysteresis`).
  **Do not restore hysteresis.**
- `delta_k` = **0.0134** per quarter, `sigma_ces` = **0.5178**. Read both off the compiled model
  again before use — `python3 dynare/aux/model_facts.py <name>` — never off this document.

### Data reconnaissance — VERIFIED 2026-08-20, and verify it again anyway

The last prompt's data table was wrong twice (it marked trade `[assumed-absent]` when the series
were in the repo, and quoted a file's row count as a series' observation count). These were checked
by reading the files:

| object | source | coverage `[stated]` |
|---|---|---|
| participation rate | `data/labour_macro_series.csv` `participation_rate_sa` | 192 obs, 1978Q1–2025Q4 |
| average hours | same file, `avg_monthly_hours_per_worker_sa` | 190 obs, 1978Q3–2025Q4 |
| unemployment rate, labour force | same file | 192 obs, 1978Q1–2025Q4 (already on the bridge) |
| capital stock | same file, `capital_nonfarm_cvm_annual_interp` | 266 obs 1959Q3–2025Q4 — ⚠ **ANNUAL, INTERPOLATED** |
| capital by industry | `data/market_sector_capital.csv` (`k_all`, `k_market`, `k_mining`, `k_nonmining_market`) | 66 rows — ⚠ **ANNUAL** |
| population (ERP) | `data/abs_3101_erp_q.csv` | 177 quarters, 1981Q3–2025Q3 |

⚠ **Two capital hazards.** Every capital series on the bridge is annual or annual-interpolated, so
an interpolated stock carries no genuine quarterly information — and the twin already accumulates
quarterly investment (`AU_IB_M`, `AU_IB_NM`, `AU_IH`). A perpetual-inventory stock built from the
twin's own investment at `delta_k` is the obvious alternative. **Build both, compare them, and say
which you used and why** — do not assume the ABS series is better because it is data.

⚠ **Population ends 2025Q3**, a quarter before the labour series and two before the consumption
panel. Every range in the twin is DERIVED for exactly this reason; add each new series to the
`ok` masks of every block that reads it. The symptom of forgetting is
`pac.estimate.init: Some variable values are missing in the database`, which names neither the
block nor the series (§1.-75).

### What the structural block must deliver, and the walls it owes

At minimum: a potential-output path and a NAIRU that between them produce `AU_Y_GAP` (FRACTION
class) and `AU_U_GAP` (PERCENT class) with the **same unit classes as now**, because four blocks
load them at production's own weights and the bridges are written on those classes
(`a_n_y` ports with NO bridge; `chi_m_cyc` /`w_qn_nm`; `a_pQ_y` /`w_qn_nm`/100).

New walls this item owes, each with a negative control (§1.-56):

- the production function's own identity — potential output equals its factor inputs at the
  imposed elasticity, tested end to end through the simulation the way `tot_parking`'s T6 tests
  wage homogeneity;
- the capital accumulation identity (`K = (1-delta)K(-1) + I`) inverting to machine zero, the same
  class of wall as `res_AU_YER`;
- the gap must still be mean-zero-ish over the sample, or the EC terms that load it inherit a
  constant — the current construction re-centres explicitly and a structural one may not need to,
  but the check must exist either way.

**Then re-run everything** — the four blocks that load the gaps re-estimate, WALL 6's ratios move,
and all three parity exercises change. Report the price sign first.

---

## ITEM 2 — ratify the belief layer, then Step 5

### The ratification

**The principal directed ratification on 2026-08-20** ("then ratify the belief-layer"), so
checkpoint 1 is CLEARED and Step 5 may proceed. Record it in the register as a principal ruling,
citing the evidence package that was already complete at §1.-71:

- the composite target reproduces **all 24 frozen `h_pac_c_*` literals** on the real production
  23-state companion, worst |diff| **4.716e-17** — a bijection at bit level, not a subset;
- it simultaneously reproduces the §1.-69 leg-B dd encoding (0.9181182187881258 / GN
  0.0718817812118743);
- growth-neutrality is companion-independent, measured across four trend idioms;
- the pilot gate's WALL 5 re-checks the bijection on every run and still passes at 13 blocks.

⚠ **One correction must ride with the ruling.** §1.-71 also recorded a convention that §1.-74
proved WRONG: the host EC term must read the **composite target variable**, not
`pac_target_nonstationary(...)`, which resolves to the O-target alone and error-corrects to the
trend. Design II is ratified in its CORRECTED form. Any Step-5 mint that reproduces §1.-71's host
shape verbatim will rebuild the defect.

⚠ **If the ratification evidence no longer reproduces — WALL 5 failing, or a mint diverging — STOP
and report rather than ratifying anyway.** A ruling recorded against evidence that has since moved
is exactly the staleness this repo's guards exist to prevent.

### Step 5 itself

Roll the Design II pattern across the **six production companions**, then assemble the §6 parity
record as the cutover package.

What the twin has now is REDUCED companions — two to four states each, fitted on bridge data.
Production's are 23–24 states of gap-space belief. §1.-72 measured the cost: the frozen vector's
dominant gap loading `yh_ratio_hat` (+0.1130, **54.6%** of the consumption expectation) has no twin
state at all. Step 5 is where that closes, and it is why the supply side comes first.

`blocks/consumption_design2.{mod,m}` is the worked example — the production companion ported
VERBATIM, used as a MINT unit and never cherrypicked. The remaining five follow it.

The cutover package (scoping §6): the standard-shock battery, the monetary IRF per regime-analogue
via the G1 chain, E2/E3, the §11.1 ruled property, the GN identity and the PF gates — implemented
as asserting scripts with report tokens, hash-stamped.

---

## Everything already measured — do not rediscover it

Beyond `dd_twin/README.md`, which carries the full list:

- **The host EC term reads the composite target variable** (§1.-74). Three of four grammars are
  rejected; the `_ns` auxiliary is no longer generated; **the target equation must be cherrypicked
  explicitly**.
- **The precondition has THREE outcomes** (§1.-73): loadings dead → simple target; live and
  constructible → Design II; live but UNCONSTRUCTIBLE → simple target **plus a named debt**. Four
  such debts were paid at §1.-75 when the gap arrived. Naming them is what made that possible.
- **A live production loading can still be immaterial** — check the arithmetic before declaring a
  component. `a_pQ_u` re-expresses to 1:2000 against `a_pQ_w` and was deliberately not wired
  (§1.-75); `a_n_rw` likewise (§1.-73).
- **In a dd-form price block the target must carry TREND unit labour cost** (§1.-75) — the one
  place where the FORM, not a missing block, changes an answer. §1.-72's "no part is attributable
  to the dd form change" no longer holds in general.
- **A PAC host may not combine two `diff(log(·))` terms** — it aborts the preprocessor on an
  unguarded `std::optional` dereference (§1.-73). Use `diff(log(X/Y))`.
- **`dynatol.f` is an ABSOLUTE tolerance**; 1e-12 is unreachable on a 1e5-scale identity and the
  failure is disguised as an undefined-function crash (§1.-73). Gates run 1e-9.
- **`aggregate()` cannot parse comments** in `simulation/identities/*.inc` (§1.-74).
- **An O-target and its single driver cannot both be companion members** — singular `sur` (§1.-72).
- **The long-horizon baseline is NOT a balanced growth path** — read shares at the launch point
  (§1.-72).
- **Judge by the report FILE's final token**, never the exit code; reports are self-dated.

---

## Hard rules

- **Production untouched**: `au_pac.mod`, `dynare/` gates, pins, the RDP. Both certified artefacts
  — `dynare/pins/CURRENT_IRF_PINS.txt` and `research/comparators/standard_shocks_2026-08-19/` — are **read**,
  never regenerated. R6 holds: nothing in `dd_twin/` is conformance evidence for production, or
  the reverse.
- **NEVER commit/push/branch/stash unless the principal asks.** Leave the tree dirty and report.
- Coefficient policy: impose theory targets, estimate speeds, disclose calibrations; never impose a
  stylised fact against a significant estimate. Comparator bands WARN; twin walls BLOCK.
- Every substitution for an unavailable production object is **pilot-only and disclosed**. Keep
  adding to that list rather than quietly normalising it — and when a debt is paid, say which
  entry it discharges.
- Every new wall needs a negative control that can be seen failing.
- Register: one entry per session under §1, `[dd-twin]`-flagged, evidence beside it; memory
  updated; claims marked `[stated]`/`[inferred]`/`[assumed-absent]`.

## Reproduce the current state

```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')"        # everything
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_design2_mint.m')" # the mint alone
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/gates/run_gate_only.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_parity.m')"
```
