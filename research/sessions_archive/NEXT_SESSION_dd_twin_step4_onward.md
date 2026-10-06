# NEXT SESSION(S) — dd-twin: Step 4 onward, to the parity record (registers §1.-68…-72)

> **SUPERSEDED 2026-08-20.** Every block on this document's list now exists (§1.-73/-74/-75).
> The live take-up is **`research/sessions_archive/NEXT_SESSION_dd_twin_supply_and_beliefs.md`**: replace the
> filter-based supply side with a structural one, then ratify the belief layer and run Step 5.
> Three statements below are wrong and are corrected there: trade's `[assumed-absent]` (the data
> was in the repo), `FXRTWI`'s "318 obs" (that is the file's row count; the series has 14), and
> "wages must precede prices" (the binding constraint was the supply side, and the residual cause
> turned out to be the dd form itself).

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 10c9b7ff | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Supersedes `research/sessions_archive/NEXT_SESSION_dd_twin_build.md`, whose Steps 1–3 are **done and pushed**.
This is the take-up for Step 4 onward.

> **STATUS UPDATE 2026-08-20 (register §1.-73, memo
> `research/model_build/dd_twin_port/dd_twin_step4_2026-08-20/STEP4_BLOCKS_AND_PREPROCESSOR.md`).** The three remaining
> **PAC blocks are DONE**: `ih` (Design II), `n_nm` (SIMPLE — the precondition's third outcome,
> live-but-unavailable) and `pQ_nm` (Design II, three components). Five PAC blocks now run in one
> joint model; the pilot gate carries six walls and the monetary parity exercise five legs.
> **Still outstanding in this document, and unchanged:** trade, financial/FX, fiscal (§ "Step 4
> (continues) — trade, financial/FX, fiscal" below), and Step 5, which remains gated on
> checkpoint 1. Two things below are now stale and the reasons are in §1.-73: the ⚠ note that
> "`ih` and `ib_nm` never used an h-vector in production" is still true of production but no
> longer describes the twin's blocks, and the peak-quarter registry gap is CLOSED (the quarters
> were in `research/comparators/standard_shocks_2026-08-19/csv/`, the other certified artefact). A **second**
> migration-order constraint now stands beside the financial/FX recommendation: **wages must
> accompany or precede prices** — measured, not argued.
>
> **STATUS UPDATE 2, same day (register §1.-74, memo
> `research/model_build/dd_twin_port/dd_twin_step4_2026-08-20/PHASES_A_B_C_FINANCIAL_WAGES_TRADE.md`).** The principal
> directed Phases A/B/C in the recommended order and they are **done**: financial/FX (term
> structure + exchange rate + the realized user-cost law), wages (the ULC loop closed, real income
> wired), and trade (exports + imports). **Eleven blocks now run in one joint model.** What this
> document still has open: **fiscal**, the last §4 block, and **Step 5**, still gated on
> checkpoint 1. Three of its statements are now superseded: the trade row's `[assumed-absent]` was
> WRONG (the data was in the repo), the `FXRTWI` row's "318 obs" is the file's row count and the
> series has 14, and "wages must precede prices" is too generous — the corrected constraint is
> that **the SUPPLY BLOCK gates the price and wage parity legs**, which is not in §4's scope at
> all and is the natural next scoping question.

**Where the program stands.** The twin is real and running. `dd_twin/run_pilot.m` executes the
whole chain — bridge → Design II mint → three block estimations → policy block → aggregate →
gate → two parity exercises — with **zero aborts** and every report token green:

| artefact | token |
|---|---|
| `blocks/consumption_design2_mint.txt` | `DESIGN II MINT: ALL PASS` |
| `blocks/consumption_block_report.txt` | `CONSUMPTION BLOCK: ESTIMATED` |
| `blocks/policy_block_report.txt` | `POLICY BLOCK: ESTIMATED` |
| `blocks/mining_block_report.txt` | `MINING BLOCK: ESTIMATED` |
| `blocks/business_inv_block_report.txt` | `BUSINESS INV BLOCK: ESTIMATED` |
| `gates/pilot_gate_report.txt` | `PILOT GATE: ALL PASS` (5 walls, 8 series ≤ 8.7e-13) |
| `parity/monetary_irf_report.txt` | `WALLS MISS — EXPECTED, ATTRIBUTED` |
| `parity/tot_parking_report.txt` | `ALL WALLS PASS` |

**Read first, in order:** register §1.-68/-69/-70/-71/-72; `dd_twin/README.md` (conventions and
every measured trap — read it *before* writing a block, most of what follows is there);
`research/model_build/dd_twin_port/dd_twin_consumption_p2_2026-08-20/DESIGN_II_RATIFICATION.md` (Step 1) and
`STEPS_2_3_PARITY_AND_MINING.md` (Steps 2–4a); `research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md`
(architecture §3, migration order §4, belief designs §5, parity doctrine §6, estimation plan §7).
Memory: `project_dd_twin_design2_ratified_2026_08_20`, `project_dd_twin_steps23_2026_08_20`,
`project_mining_pac_kind_dl_2026_08_14`.

---

## Standing checkpoints — pause for the principal

1. **Belief-layer design ratification (checkpoint 1) — STILL OPEN.** The evidence package is
   delivered and the recommendation is RATIFY Design II. **Step 5 does not start until the
   principal rules.** Do not roll the Design II pattern across the six companions before then.
2. **Naming hybrid** (scoping §3) — incidental evidence delivered; nothing forced it. Ratify when
   convenient.
3. **Parity tolerance walls** (§6: twin-R0 1e-2 rel on peaks + sign/phase exact; twin-PF 5e-2 rel)
   — provisional until ratified at cutover.
4. **Migration ORDER is a principal call, and there is now a reason to change it** — see the
   recommendation below.
5. Anything touching `dynare/` production stays out of bounds. Cutover is never a session's call.

### Recommendation to the principal: pull FINANCIAL/FX forward

Scoping §4 puts financial/FX at position 4. The Step-4a parity leg argues for moving it to the
front of the queue: **there is no term structure in the twin**, so a policy-rate innovation cannot
reach investment through *any* path. Mining's target is commodity-only (`sigma_ibm = 0`) and
non-mining's user-cost gap is driven by its own residual. Certified ll: `ln_IB` −2.1568% and the
10y +0.2062pp on the same shock; twin: −0.001575%, and all of that arrives via the accelerator
(GDP identity → investment target), none via a rate channel. Every further block added *before*
the term structure inherits the same dead channel. `FXRTWI` is in `data/model_data_quarterly.csv`
(318 quarterly obs to 2026Q2) and `au_10y` is already on the bridge, so the data is not the
blocker. **Flagged, not acted on.**

---

## Step 4 (continues) — the remaining PAC blocks

Done: `ib_nm` (as `blocks/business_inv.*`). Remaining: **`ih`** (dwelling investment), **`n_nm`**
(non-market employment), **`pQ_nm`** (non-market prices).

**The per-block precondition, now mandatory (§1.-72 ruling).** Before choosing a form, read the
production target's gap loadings off the **compiled** model:

```
python3 dynare/aux/model_facts.py <sigma_or_weight_name>
```

If the stationary loadings are live → **Design II composite target** (kind-dd trend + kind-ll gap
components). If they are zero → **simple target**, and declare the `kind` that matches how the
target sits in the companion. Mining's `sigma_ibm = 0` made it simple; `sigma_nm = 0.5366` made
non-mining composite. **A kind-ll component over a zero loading is a Check J zero-loaded channel.**

**Data reconnaissance already done — verify before relying on it:**

| block | series | source | status |
|---|---|---|---|
| `ih` | `I_dw_cvm_sa` | `data/dwelling_data_quarterly.csv` | 266 obs, 1959Q3–2025Q4 `[stated]` |
| `n_nm` | `au_employment` | manual panel | on the bridge already `[stated]` |
| `pQ_nm` | `au_cpi` | manual panel | on the bridge already `[stated]` |
| FX | `FXRTWI` | `data/model_data_quarterly.csv` | 318 obs to 2026Q2 `[stated]` |
| trade | exports/imports/`ln_wdr` | not located | **`[assumed-absent]` — find it first** |

⚠ **`ih` and `ib_nm` never used an h-vector in production** — `pac_ih`/`pac_ib_nm` are direct
proportional terms (`au_pac.mod:2049`, `:2094`), which is why the 44 `h_pac_ih_*`/`h_pac_ib_nm_*`
literals are dead. Read the block's own spec; do not assume the consumption pattern.

**Per-block parity** = the block's legs of the standard-shock battery
(`research/comparators/standard_shocks_2026-08-19` is the certified set).

## Step 4 (continues) — trade, financial/FX, fiscal

- **Trade.** The paused Phase-5 blocker (trending `ln_wdr` → I(2)) gets the native answer:
  `trend_component_model` on the wdr trend. Reopen memory `project_levels_phase5_trade` for the
  failure record *before* designing. Locate the data first — it was not found this session.
- **Financial/FX.** Port the `fx_ok` sign wall (`s_gap < 0` on a tightening) into `dd_twin/gates/`
  **from day one** — a wrong FX sign passed every magnitude gate once already. R2-analogue jumpers
  move to PF solving. See the recommendation above for why this may want to come first.
- **Fiscal.** Small, calibrated, last before beliefs.

## Step 5 — the belief layer (LAST, and GATED on checkpoint 1)

After ratification: roll the Design II pattern across the six companions, then assemble the full
§6 parity record as the cutover package — the standard-shock battery, the monetary IRF per
regime-analogue via the G1 chain, E2/E3, the §11.1 ruled property, the GN identity and the PF
gates. The post-cutover twin gate list is already written (§6); implement it as asserting scripts
with report tokens, hash-stamped.

---

## Everything already measured — do not rediscover it

### Composite targets (`pac_target_info`)

- The **target equation admits nothing but declared components**. With `transform_unary_ops` a
  `log(X)` term is an `AUX_UOP` auxiliary, *not* the component `X`, and the preprocessor refuses.
  **Carry trends as log-level VARIABLES.**
- Pair `kind` to the companion, per `pac-tools/hVectors.m:60-64`: differenced member → `dd`,
  level member → `dl`, stationary → `ll`. A level member declared `dd` mints an h that multiplies
  a log LEVEL inside a growth-rate equation and the host NLS degenerates.
- `growth` is forbidden on `kind ll`; ≥1 component must be nonstationary; the host EC term must be
  `pac_target_nonstationary(...)`; `pac_model` takes no `auxname` and no `growth` once components
  are declared; composites need a `var_model` auxiliary (`+pac/+update/parameters.m:82` errors on
  `trend_component_model`).
- **With components declared there is no `pac_expectation_pac_<model>` variable.** The expectation
  expands inline as `Σ wᵢ·pe_<component>` with weights read off the target equation; each `pe_*` is
  its own endogenous auxiliary, alongside the target's `_ns` variable. Anything evaluating the old
  name must switch.
- The growth-neutrality scalar is a function of `{ec speed, ar lag, discount}` **alone** — not of
  the companion. (The `aux_consumption_dd.mod` header's claim to the contrary is wrong.)
- **Wrap `pac.print`**: it crashes on composite targets (`print_expectations.m:442`). Its `.inc`
  artefacts are written before the crash — read those.

### Estimation and structure

- **An O-target and its single driver cannot both be companion members** — same series up to an
  affine map, singular cross-equation covariance, `sur` dies on `chol` (`sur.m:161`). Declare one;
  estimate equation-by-equation with `dyn_ols`.
- **`dyn_ols` cannot read a single-equation model** — `get_ast` does `ast = tmp.abstract_syntax_tree`
  and `loadjson_` collapses a one-element array to a struct. A block needing one estimated equation
  needs a second **real** one (`blocks/policy.mod` uses production's own AR(2) pair).
- **Only cherrypicked parameters reach the joint model.** A block's *perceived* companion law stays
  in the estimation `.mod`, so `au_i_gap_ar_L1`, `au_ib_m_o_drift` and kin are absent from `M_` at
  simulation time. Use `dd_twin/pval_block.m`.
- `pac.initialize` must be re-run after any companion parameter change (`get_companion_matrix`
  rebuilds from `M_.params`).

### Traps that cost time

- **`pval.m`, never an anonymous handle.** `@(nm) M_.params(...)` captures `M_` **by value at
  creation**, which silently makes every post-re-mint check vacuous.
- **A control that cannot visibly FAIL proves nothing** (§1.-56). Two walls were found vacuous this
  session and rebuilt: a finiteness-only counterfactual check (a simulator echoing its input would
  pass it) and the re-mint invariance checks above. Every new wall needs a negative control.
- **Judge by the report FILE's final token**, never the exit code or stdout. Three times a script
  died *after* its walls ran and *before* its token was written, leaving the previous run's green
  report on disk. Reports are now self-dated; keep that up.
- **Derive every date from the data.** Blocks arrive with different vintages (mining investment
  ends a quarter before the consumption panel). A hardcoded terminal date launches experiments off
  a row of NaNs.
- ⚠ **The long-horizon baseline is NOT a balanced growth path.** Blocks drift at their own
  estimated rates while `AU_REST_DEM` is held fixed, so GDP composition drifts. **Read long-horizon
  shares at the launch point, never the terminal one.** The identity wall can never catch this —
  the remainder is built as a residual, so the identity holds whatever the composition does.
- Twin scripts are called BY NAME with their folder addpath'd, **never `run()`**; CWD contract in
  `dd_twin/README.md`; pin `options_.dynatol.{f,x}` (defaults 1e-5) before any
  solver-tolerance-sized wall.
- 7.0: `pac_expectation_pac_<model>` tag for SIMPLE targets only; `dynare_config` before standalone
  `dseries`; `ygrowth`-then-window; MATLAB not on PATH
  (`/Applications/MATLAB_R2026a.app/bin/matlab -batch`, generous timeouts, background+poll).

---

## Hard rules

- **Production untouched**: `au_pac.mod`, `dynare/` gates, pins, the RDP. The pin file is **read**,
  never regenerated. R6 holds: nothing in `dd_twin/` is conformance evidence for production, or the
  reverse.
- **NEVER commit/push/branch/stash unless the principal asks.** Leave the tree dirty and report.
- Coefficient policy: impose targets, estimate speeds, disclose calibrations; never impose a
  stylised fact against a significant estimate. Comparator bands WARN; twin walls BLOCK. The test:
  does a gate script compute a pass/fail flag from it?
- Every substitution the twin makes for an unavailable production object (`AU_HH_DIR`,
  `AU_H_Q_YER`, `AU_I_GAP`, `AU_RKB_GAP`, observed-GDP-for-potential) is **pilot-only and
  disclosed**, never a calibration candidate. Keep adding to that list rather than quietly
  normalising them.
- Register: one entry per session under §1, `[dd-twin]`-flagged, evidence beside it; memory
  updated; claims marked `[stated]`/`[inferred]`/`[assumed-absent]`; cite shipped 7.0 `.m` headers
  or Zimic repo files for any API claim.

## Reproduce the current state

```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')"        # everything
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_design2_mint.m')" # the mint alone
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/gates/run_gate_only.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_parity.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_trend_entry_probe.m')"
```
