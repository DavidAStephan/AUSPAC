<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: fd87bb6 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# Runbook — `dynare/gates/check_trend_consistency.m` (workstream B, weight-closure 2026-08-02)

**Status: script written, NOT yet run** (the implementing agent cannot invoke MATLAB/Dynare
per its constraints). This is the exact invocation for the human/next agent who can.

## Invocation (serialized — see hazard note below)

```
cd /Users/davidstephan/Documents/AUSPAC
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency"
```

Equivalently, with the repo-standard background+poll pattern for a slow run:

```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency" \
  > /tmp/check_trend_consistency.log 2>&1 &
# poll:
tail -f /tmp/check_trend_consistency.log
```

Optional env overrides (none required for a default run):

```
PERMTRENDS=1 AUSPAC_TC_TOLA=0.01 AUSPAC_TC_TOLD=2e-4 \
  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency"
```
(`PERMTRENDS=1` is accepted by the doctrine header but the rho:=1 optional block for
`eps_hstar`/`eps_lfpstar` is NOT yet wired in the shipped script — see "Known gap" below.)

## Preconditions

1. **Clean-ish tree, no concurrent gate/pin/diagnostic run.** This script (like every
   `check_*`/`derive_*`/`repin_*` script) does a fresh `dynare au_pac.mod -DREGIME=0
   nograph`, which writes `dynare/au_pac/` and `dynare/+au_pac/` next to `au_pac.mod`.
   Running it at the same time as any other gate corrupts both runs with a bogus FAIL
   (documented hazard, register §3.H / memory `project_session_2026_07_27`). Do not batch
   this into a parallel tool-call group with `check_bk`, `check_bk_var`,
   `check_gn_residuals`, `repin_irf`, etc.
2. **CWD is `dynare/`.** The `-sd dynare` flag sets it; do not `cd` into `dynare/gates/`
   first and do not prefix the script name with `gates/` — `dynare/startup.m` already puts
   `gates/` on the MATLAB path (CLAUDE.md CWD convention).
3. **REGIME=0 only.** The script hard-asserts `max|Jp1|<1e-10` after solving and errors
   loudly if the model is not purely backward. Do not invoke with `DYN_FLAGS` forward
   overrides (`-DREGIME=1` / `-DREGIME=2`) — the `T=-(J0\Jm1)` construction is invalid
   there and the assert will catch it, but there is no point running it.
4. **No git precondition.** Unlike `check_tier3_sync.sh` this gate does not git-mutate
   anything; it only touches `M_.params` in memory (restored before exit on every path,
   including error paths, via a `try/catch` around the override block —
   `check_trend_consistency.m:52-63`) and writes one report file. A dirty tree is fine.

## Expected runtime

Dominated by the single `dynare au_pac.mod -DREGIME=0 nograph` preprocess+solve — the same
cost as one `check_bk_var` run. On top of that: two `buildTR` Jacobian evaluations (dense
411×411 solve `J0\Jm1`, `J0\Jexo`) plus `6 shocks × 2 configs × 200 quarters` of a
411-state linear recursion (cheap, vectorized per step). **Comparable to `check_bk_var`
wall-clock**, i.e. low tens of seconds to a few minutes on this machine's prior gate runs.
Use the generous-timeout doctrine: **up to 600000 ms** if invoked via a tool with a timeout
parameter, or run in the background and poll the log — do not assume a short default
timeout is enough.

## How to read the report

Report path: `dynare/gates/check_trend_consistency_report.txt` (self-located via
`fullfile(fileparts(mfilename('fullpath')), ...)`, `check_trend_consistency.m:140`).

Layout (see `SPEC_B_stress_gate.md` §6.2 for the full field-by-field contract):

1. **Header/provenance line** — timestamp, `M_.fname`, dims (`endo_nbr`/`exo_nbr`/
   `param_nbr`), the *live pre-override* `theta_dem`/`theta_dem_nmk` values read from
   `M_.params` (never hardcoded — if these don't read 0.05/0.05, the model has moved since
   this spec's stamp and the whole run should be treated as informative-only until
   re-verified against `model_facts.py`).
2. **`config BASE` / `config THETA0` lines** — `max|eig|`, `n_unit` (roots within 1e-6 of
   the unit circle), `n_expl` (roots strictly outside 1+1e-6 — **must be 0 in both
   configs**, that is the gate's only hard bar besides the SS residual), `maxres` (static
   residual at `dr.ys`, must be `<1e-6` in both configs).
3. **`unit-root delta`** — expect roughly **+5** under THETA0 vs BASE (two severed
   cointegrations in `yhat_nm_dem`/`yhat_nmk_dem` + three tilt AR(1-theta_dem) roots
   walking 0.95→1.0). This is a sanity cross-check, not a pass/fail gate — the script does
   **not** assert on this number (SPEC §6.1: "do NOT hard-assert +5").
4. **`TC|` lines** — the machine-parseable payload for workstream C. Format:
   `TC|<shock>|<impulse>|<config>|yhat_nm_dem=<asym>/<drift>|yhat_nmk_dem=.../...
   |yhat_au=.../...|sd_gap=.../...|<class>` where `<class>` ∈
   `{SETTLED-ZERO, SETTLED-WEDGE, DRIFTING}` (worst-of-four-variables per row). `asym` =
   mean of Q180–200 in %, `drift` = OLS slope over Q150–200 in %/quarter. A `BASE` row
   that is not `SETTLED-ZERO` is itself informative (theta_dem is not fully absorbing the
   wedge even in production) but is **not** a gate failure — read it as a finding.
5. **`KX|` lines** — kappa_xq decomposition, THETA0-config-only, for `eps_wdr` and
   `eps_gprod`, at Q ∈ {1,4,8,20,40,100,150,200}: `dem` (`ln_Q_nm_dem`, %), `pot`
   (`w_qn_nm·ln_QN_nm`, %), `wedge` (`dem-pot`), and `yhat_nm_dem` itself. Sign convention
   (SPEC §7): `yhat_nm_dem(asym) < 0` on the `eps_wdr` row ⇒ kappa_xq over-sizes potential's
   world-demand anchor relative to demand's GE long-run response; `>0` ⇒ under-sized; `≈0`
   ⇒ trend-consistent. Compare against the eps_gprod row to localize (kappa_xq leg vs the
   lambdaN 1:1 leg).
6. **`TREND <shock>: PASS|INFO` lines** — `PASS` means the **production-config** (BASE)
   asymptotes for that shock are all `SETTLED-ZERO`, i.e. theta_dem is doing its stated job
   (`au_pac.mod:1543-1544`) for that particular permanent shock. `INFO` covers everything
   else, **including every THETA0 wedge finding by design** — THETA0 findings are never a
   PASS/FAIL matter, only BASE rows are graded this way, and even that grading is
   informational (it does not feed `assert()`).
7. **`GATE (mechanical only): ... => PASS|FAIL`** — the **only** line that feeds the
   script's `assert()`. PASS requires: both static-residual checks `<1e-6` AND zero
   explosive roots in both configs. A FAIL here (in particular an explosive root under
   THETA0) is a **genuine discovery** — it would mean `theta_dem` is currently damping a
   locally unstable demand loop, contradicting the register §1.-4 "loop-safe at 0.05"
   adoption ruling — and should be escalated, not treated as an expected diagnostic
   wedge finding.

## Post-run housekeeping

- This gate is **not** part of the register §3 standing battery — do not add it to that
  list, and do not treat its report as required evidence for unrelated parameter/data
  changes.
- Per CLAUDE.md ("a gate report is not proof the gate ran"), always check the provenance
  line (item 1 above) before trusting a committed report — re-run if the dims or live
  theta values don't match the current `model_facts.py --stamp`.
- Workstream C should consume the `TC|`/`KX|` lines directly (stable field order, `|`
  separators, `%+.6e`/`%+.3e` numerics, no prose per line) rather than re-deriving the
  numbers from a human-read summary.

## Known gap (disclosed, not fixed here)

`PERMTRENDS=1` is documented in the script's header/doctrine comment (per SPEC §4g /
§5) but the actual `rho_hstar:=1` / `rho_lfpstar:=1` third-config block is **not wired**
in the shipped `check_trend_consistency.m` — the spec itself marks this block "omitted
here for brevity" in its reference implementation (SPEC_B_stress_gate.md:518-519) and
this implementation carried that omission forward verbatim rather than inventing an
unreviewed third-config path. Setting `PERMTRENDS=1` today has **no effect** (the flag
is read nowhere in the script). If workstream C needs the `eps_hstar`/`eps_lfpstar`
permanent-variant rows, that block must be added following the `derive_supply_pins.m:49-58`
override pattern (a *third* `(T2,R2)` config with `rho_hstar`/`rho_lfpstar` set to 1 in
addition to the theta0 override) before setting the flag.
