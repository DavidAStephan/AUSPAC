<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: fd87bb6 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# SPEC B — `dynare/gates/check_trend_consistency.m`: the theta_dem=0 trend-consistency stress gate

**Status: DESIGN SPEC — not yet implemented, not yet run.** Deliverable of workstream B
(weight-closure investigation, 2026-08-02). The gate is **DIAGNOSTIC**: it *measures* the
permanent demand-vs-potential wedge that each genuinely permanent shock leaves in the
identity gaps when the `theta_dem`/`theta_dem_nmk` error-corrections are switched off.
It **never fails the battery on a wedge finding** — its only hard assertions are
mechanical (model solved, steady state intact, no *explosive* root). It is **not** added
to the standing §3 battery of `research/open project issues.md`; it is a research
instrument whose output workstream C consumes.

**Register compliance [stated]:** `theta_dem = 0.05` is the ADOPTED FINAL FORM of register
§1.-4 ("GAP-IDENTITY RE-POINT: ADOPTED 2026-08-02, FINAL FORM = ECB-BASE growth accelerator
+ theta_dem=0.05", register lines 381–548). This gate does **not** re-litigate that ruling:
the `theta_dem=0` configuration is an **in-memory counterfactual** (`M_.params` override,
restored before exit), never written to `au_pac.mod`, never proposed as a production value.
No closed item (§5 list, CLAUDE.md hard-rule list) is touched. The gate turns the
qualitative claim at `dynare/au_pac.mod:1773` — the −0.0131 nmk closure wedge "decays
through theta_dem_nmk=0.05 (documented, immaterial)" — into a measured number per shock;
that is measurement, not re-litigation.

---

## 1. House pattern extraction (what the existing gates do, `file:line`)

### 1.1 `dynare/gates/check_bk_var.m` (REGIME=0 gate — the primary template)

- **Dynare invocation:** fresh preprocess + solve every run, no reuse of a stale
  workspace: `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');`
  then `dynare au_pac.mod -DREGIME=0 nograph` (`check_bk_var.m:16-17`). CWD is `dynare/`
  (invocation `matlab -sd dynare -batch "check_bk_var"`, `check_bk_var.m:13`); the
  preprocessor finds `au_pac.mod` there and writes `au_pac/` + `+au_pac/` alongside it.
- **Steady state:** `ys = oo_.dr.ys` — explicitly NOT `oo_.steady_state`, which
  stoch_simul never populates (`check_bk_var.m:21-25`, audit H3 2026-06-10). Verified by
  static residual: `maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', ..., 'assert', false)`
  with pass criterion `maxres < 1e-6` (`check_bk_var.m:28-29`).
- **Re-solve machinery (backward regime):** REGIME=0 is purely backward
  (`max|Jp1| < 1e-10`, `check_bk_var.m:41`), so the stability object is the linearised
  backward transition built by hand from the sparse dynamic Jacobian:
  ```matlab
  yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
  g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
          M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
  Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jp1 = g1(:,2*n+1:3*n); Jexo = g1(:,3*n+1:3*n+ne);
  T = -(J0 \ Jm1);  R = -(J0 \ Jexo);
  ```
  (`check_bk_var.m:33-43`). **This is the re-solve hook a parameter-override gate needs:**
  `au_pac.dynamic_g1` takes `M_.params` as an argument, so after mutating `M_.params` the
  new decision rule is one Jacobian evaluation away — no second `dynare` call, no
  `resol()`. Eigenvalues: `maxeig = max(abs(eig(T)))` (`check_bk_var.m:44`), gate band
  `maxeig <= 1 + 1e-6` "bounded transition (unit roots OK, none > 1)" (`check_bk_var.m:108`).
- **IRFs:** hand-iterated from R and T: `Y(:,1) = R(:,j)*impulse; for t=2:H, Y(:,t)=T*Y(:,t-1); end`
  at H=200 for monetary (`check_bk_var.m:47-50`) and at **economic impulse sizes**
  (`R(:,jk)*tgt`, not std-scaled) for the non-monetary set (`check_bk_var.m:85-89`);
  fraction-class variables reported ×100 as % (`check_bk_var.m:52,95`).
- **Env-var feature flag pattern:** `NONMON = str2double(getenv('NONMON')); if isnan(NONMON), NONMON = 1; end`
  (`check_bk_var.m:73`).
- **Report write:** collected `lines{}` cell, joined, echoed, then written with the
  **`gates/` prefix resolved from CWD=`dynare/`**:
  `fid=fopen('gates/check_bk_var_report.txt','w')` (`check_bk_var.m:139-141`).
  (CLAUDE.md prefers self-locating `fullfile(fileparts(mfilename('fullpath')),...)` for
  new code — this spec uses that; see §5.)
- **Verdict:** single `assert(gate_ok, ...)` after the report is on disk, then
  `fprintf('... GATE PASSED.\n')` (`check_bk_var.m:143-145`) so evidence survives a FAIL.

### 1.2 `dynare/gates/check_bk.m` (forward-regime gate — eigenvalue extraction cite)

- Forward regimes read eigenvalues from Dynare's own QZ output, not `eig(T)`:
  `ev = oo_.dr.eigval; ev = ev(isfinite(ev)); n_exp = sum(abs(ev) > 1 + 1e-6); maxeig = max(abs(ev));`
  (`check_bk.m:42-48`). The 1e-6 tolerance is deliberately Dynare's `qz_criterium`, not
  1e-9: "unit-root accumulators inside coupled loops evaluate with O(1e-8) QZ fuzz … and
  are NOT explosive roots" (`check_bk.m:44-46`). Our gate is REGIME=0/backward, so it uses
  the `eig(T)` route (§1.1), but it adopts the **same 1+1e-6 explosive threshold** for
  consistency with both parents (`check_bk_var.m:108`, `check_bk.m:47`).
- Regime parsing/report-naming discipline and the "never grade a stale workspace"
  `clear oo_ M_` guard (`check_bk.m:21`) are inherited.

### 1.3 `dynare/pins/derive_supply_pins.m` (the `M_.params` override precedent)

The house pattern for **override → rebuild T/R → restore** already exists and is exactly
what this gate generalises:
```matlab
ih = find(strcmp(M_.param_names,'rho_hstar'),1);
old = M_.params(ih); M_.params(ih) = 1.0;
[T2,R2] = buildTR(M_, ys, n, ne);        % local function wrapping the dynamic_g1 call
... iterate IRF ...
M_.params(ih) = old;
```
(`derive_supply_pins.m:50-58`; `buildTR` at `:27-33`). It also fixes the impulse
normalisation conventions for two of our permanent experiments: `+1% permanent population
level = one-off eps_pop_bar of 0.01*(1-rho_pop)` because "dln_pop_bar AR(1) cumulates to
eps/(1-rho) in the level" (`derive_supply_pins.m:3-4,41-44`; cf. `au_pac.mod:4395`), and
`+1% permanent lambdaN via one-off eps_lambdaN_LR = 0.01 into the random-walk level`
(`derive_supply_pins.m:15-17`). Same-file precedents for by-name param/endo/exo lookup:
`find(strcmp(M_.param_names,...),1)`, `find(strcmp(M_.exo_names,...),1)`,
`find(strcmp(M_.endo_names,...),1)` (`derive_supply_pins.m:36-53`).

One caveat the new gate must carry forward honestly: `check_bk_var.m:32-33` says "for an
exactly linear model the Jacobian is point-independent, but evaluate at dr.ys for
correctness" — the model is **not** exactly linear (the CES level `ln_QN_nm`,
`au_pac.mod:2672`, is nonlinear), so T/R are the **first-order** rule at `dr.ys`. That is
the same approximation every existing gate and every pin in `CURRENT_IRF_PINS.txt` uses;
the new gate matches it, it does not improve on it.

---

## 2. What the gate measures (and why theta_dem=0 is the right stress)

### 2.1 The identity-gap chain [stated, re-read from `au_pac.mod` this session]

Market (`au_pac.mod:3485-3498`):
```
dln_Q_nm_dem = w_c*m_c*(dln_c-g_c) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g) + w_x*m_x*(dln_x-g_x) - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;
ln_Q_nm_dem  = ln_Q_nm_dem(-1) + dln_Q_nm_dem;
yhat_nm_dem  = ln_Q_nm_dem - w_qn_nm * ln_QN_nm - kappa_mqc * qn_m_abs + w_qn_nm * eps_q;
```
(`kappa_mqc = 0`, RETIRED, `au_pac.mod:1534` [stated via model_facts].)

Non-market (`au_pac.mod:3542-3549`):
```
dln_Q_nmk_dem = w_c*n_c*(dln_c-g_c) + w_ib*n_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ih*n_ih*(dln_ih-g_ih) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g) + w_x*n_x*(dln_x-g_x) - theta_dem_nmk*yhat_nmk_dem(-1) + w_qn_nmk*g_y;
ln_Q_nmk_dem  = ln_Q_nmk_dem(-1) + dln_Q_nmk_dem;
yhat_nmk_dem  = ln_Q_nmk_dem - w_qn_nmk * ln_QN_nmk + w_qn_nmk * eps_nmk;
```
Headline: `yhat_au = ln_Q - ln_QN` (`au_pac.mod:2376`); discrepancy:
`sd_gap = yhat_E - yhat_au` (`au_pac.mod:3460`). `theta_dem`'s own comment states its
remaining duty: "long-run demand-to-potential and demand-to-VA reconciliation (sd_gap
closes with no permanent leak)" (`au_pac.mod:1543-1544`).

Current values [stated, `model_facts.py`, FRESH at mod_sha1 19426a28]: `theta_dem = 0.05`
(#252, `au_pac.mod:1545`), `theta_dem_nmk = 0.05` (#133, `au_pac.mod:1785`),
`w_qn_nm = 0.583` (`:1650`), `w_qn_nmk = 0.1849` (`:1651`), `kappa_xq = 0.1125` (`:1532`),
`kappa_mqc = 0` (`:1534`).

### 2.2 The wedge mechanism

The demand-leg coefficient sums do **not** equal the potential weights: the six market
legs sum to 0.59483 vs `w_qn_nm = 0.583` (+0.01183; +0.00864 including the `dln_ib_m`
net tilt), and the nmk legs sum to 0.17176 vs `w_qn_nmk = 0.1849` (−0.01314 — the
documented wedge at `au_pac.mod:1773`) [computed, workstream A fact base §8a/8b, weights
re-confirmed via model_facts this session]. Because every leg is **de-drifted**
(`dln_x − g_x`) and the BGP offsets are constants that vanish in the deviation-space
state vector, these closure wedges are invisible on the balanced path and invisible under
transitory shocks. They bind exactly when a **permanent shock moves component levels
differentially from the potential level**: the demand aggregate then settles at
`Σ_i w_i·a_i·Δlvl_i` while the potential term settles at `w_qn·Δpot`, and the difference
is a permanent level wedge in `yhat_*_dem`.

Under production `theta_dem = theta_dem_nmk = 0.05`, that wedge is error-corrected to
zero — the EC hides anchor heterogeneity by construction. With both set to 0 the
`ln_Q_*_dem` accumulators lose their cointegration with `w_qn_*·ln_QN_*`, `yhat_*_dem`
becomes a unit-root accumulator, and the H=200 asymptote of each gap **is** the measured
per-trend inconsistency. That is the entire point of the stress configuration.

---

## 3. The permanent-shock set (each verified by its law of motion, `file:line`)

Enumerate from `M_.exo_names` at run time (93 exo [stated, model_facts build line]); the
gate must `find(strcmp(M_.exo_names, name),1)` and **skip-with-note** any absent name
(pattern: `check_bk_var.m:88`). Verification of "genuinely permanent" below was done by
re-reading each law of motion in `au_pac.mod` this session:

| # | shock | law of motion [stated] | permanent? | impulse (economic) | rationale for size |
|---|---|---|---|---|---|
| 1 | `eps_lambdaN_LR` | `ln_lambdaN_LR = ln_lambdaN_LR(-1) + eps_lambdaN_LR + eps_gprod;` — random-walk level, `au_pac.mod:2879` | YES (level) | 0.01 | +1% permanent labour-augmenting TFP; the repin_irf supply-pin experiment (`derive_supply_pins.m:15-17`) |
| 2 | `eps_gprod` | same RW `au_pac.mod:2879` **plus** `dln_wdr = g_world + eps_wdr + eps_gprod;` `au_pac.mod:3235` — one-off growth that integrates via `ln_wdr = ln_wdr(-1) + dln_wdr;` `au_pac.mod:3237` | YES (composite level: TFP + world demand) | 0.01 | +1% global-productivity composite (stderr comment `au_pac.mod:4589`) |
| 3 | `eps_pop_bar` | `dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar;` `au_pac.mod:3688`; growth AR(1) ⇒ level cumulates to eps/(1−rho_pop) | YES (level) | `0.01*(1-rho_pop)` read live from `M_.params` (`rho_pop = 0.5579` [stated, model_facts, `au_pac.mod:4393`]) | +1% permanent population level; exact `derive_supply_pins.m:41-44` normalisation; cf. `au_pac.mod:4395` |
| 4 | `eps_tot_perm` | `pcom_bar = pcom_bar(-1) + eps_tot_perm;` — driftless RW, `au_pac.mod:2500`; also re-levels nominal deflators (`:2856`, `:2869`) | YES (level, percent-class) | 10.0 | +10% permanent commodity trend; the `check_bk_var.m:85` economic size for this shock |
| 5 | `eps_wdr` | one-off in `dln_wdr` (`au_pac.mod:3235`) ⇒ **permanent +eps in the level** `ln_wdr` (`au_pac.mod:3237`, "I(1) world-demand TREND") | YES (level, fraction-class) | 0.01 | +1% permanent world-demand level; fraction-class per `check_bk_var.m:85` comment ("eps_wdr fraction-class => 1pp = 0.01"). **This is the kappa_xq row — see §7** |
| 6 | `eps_e_perm` | `e_level = e_level(-1) + eps_e_perm + …;` RW, `au_pac.mod:2836` (percent-class) | YES, but **nominal** | 1.0 (=1%, stderr convention `au_pac.mod:4631`) | INFO-only real-neutrality row: real gap asymptotes should be ≈0 in BOTH configs; a nonzero theta0 asymptote here flags a nominal→real leak, not weight-closure |

**Candidates examined and EXCLUDED, with the disqualifying law [stated]:**

- `eps_ustar`: `u_star_gap = rho_ustar*u_star_gap(-1) + eps_ustar;` (`au_pac.mod:2937`)
  with `rho_ustar = 0.97 < 1` (`au_pac.mod:1256`, model_facts) — highly persistent but
  **stationary**, not permanent. Excluded from the matrix; its H=200 tail would measure
  incomplete convergence, not a trend wedge.
- `eps_hstar`: `h_star_gap = rho_hstar*h_star_gap(-1) + eps_hstar;` (`au_pac.mod:3812`),
  `rho_hstar = 0.90` (`au_pac.mod:2090`) — stationary. A permanent variant exists only
  under the `rho_hstar := 1` override (`derive_supply_pins.m:49-58`); offered behind the
  optional `PERMTRENDS=1` flag (§4 step g), default OFF, because it compounds a second
  override onto the stress config.
- `eps_lfpstar`: `lfp_star_gap = rho_lfpstar*lfp_star_gap(-1) + eps_lfpstar;`
  (`au_pac.mod:3819`), `rho_lfpstar = 0.97` (`au_pac.mod:2091`) — stationary; same
  optional-override treatment as `eps_hstar`.
- `eps_lfp`, `eps_h`: cyclical gap innovations (`lfp_gap` `au_pac.mod:2969`, `h_gap`
  `au_pac.mod:2974`; rho 0.85 / 0.70) — not trend shocks at all.
- `eps_dy_bar`: `dy_bar_gap = dy_bar_gap(-1) + eps_dy_bar;` (`au_pac.mod:3785`) IS a
  random walk, but `dy_bar_gap` has **no live reader** — its only other appearances are
  the declaration (`:162`), initval (`:4240`), `varobs` (`:4659`) and the shock block
  (`:4674`) [stated, full-file grep this session]. Shocking it moves nothing but itself;
  excluded as uninformative (a zero row by construction).
- `eps_q` / `eps_nmk`: enter `yhat_nm_dem` / `yhat_nmk_dem` directly (`au_pac.mod:3498`,
  `:3549`) but are transitory demand innovations, not trend laws — out of scope.

---

## 4. Algorithm — `dynare/gates/check_trend_consistency.m`, step by step

**(a) Solve the production model.** Exactly the `check_bk_var.m:16-17` preamble:
Dynare addpath, `clear oo_ M_` (`check_bk.m:21` hazard guard), then
`dynare au_pac.mod -DREGIME=0 nograph`. REGIME=0 [ruling-consistent: production default,
CLAUDE.md]. Assert purely backward (`max|Jp1| < 1e-10`, `check_bk_var.m:41` pattern) —
this gate's T/R construction is only valid for the backward regime; if someone runs it
under `DYN_FLAGS` forward flags, error out with a clear message rather than produce
garbage. Take `ys = oo_.dr.ys`; compute `maxres0 = assert_ss_resid(M_, oo_, 'tol',1e-6,
'label','check_trend_consistency/base','assert',false)`. Build `[T0,R0]` via the
`buildTR` local function (verbatim `derive_supply_pins.m:27-33`).

**(b) Override and re-solve.** By-name indices
`ip1 = find(strcmp(M_.param_names,'theta_dem'),1)`,
`ip2 = find(strcmp(M_.param_names,'theta_dem_nmk'),1)`; assert both found (a rename such
as the 2026-08-02 `yhat_nm_resid`→`yhat_nm_dem` one must break this gate loudly, not
silently). Save `old1/old2`, print the live pre-override values into the report (never
hardcode 0.05 — read from `M_.params`), set both to 0, rebuild `[T1,R1] = buildTR(...)`
at the **same** `ys`, then `maxres1 = assert_ss_resid(...)` again with the overridden
`M_.params`. SS-invariance is expected analytically — `theta_dem` multiplies
`yhat_nm_dem(-1)` which is 0 at SS ("SS=0", `au_pac.mod:3493-3498`), likewise the nmk
term — but the gate **verifies** it (`maxres1 < 1e-6`) instead of assuming it; a future
re-spec that de-zeroes the SS of the gap would otherwise silently invalidate the reuse of
`ys`. Restore `M_.params(ip1)=old1; M_.params(ip2)=old2;` in the tail of the script AND
protect the restore with `onCleanup` immediately after the override, so an error mid-run
cannot leave a mutated `M_` in an interactive workspace (`derive_supply_pins.m:58`
restores unconditionally but has no error path protection; this gate improves on that).
Note the tilt satellite (`tilt_* = (1-theta_dem)*tilt_*(-1) + …`, `au_pac.mod:3514-3518`)
also reads `theta_dem` — the override intentionally covers it; its roots move 0.95→1.0
and it stays report-only ("nothing reads these vars", `au_pac.mod:3512`).

**(c) Shock set.** The §3 table, resolved against `M_.exo_names` at run time; absent
names emit `(shock absent)` rows (pattern `check_bk_var.m:88`) so the gate survives
future shock-list edits and the report shows what was skipped.

**(d) IRFs, H=200, both configs.** For each shock j and each config
`(T0,R0)`/`(T1,R1)`: `Y = zeros(n,H); Y(:,1) = R(:,j)*impulse; for t=2:H, Y(:,t)=T*Y(:,t-1); end`
(`check_bk_var.m:89` economic-impulse convention — sizes from the §3 table, NOT
std-scaled). H=200 matches the pin horizon (memory: `paper_irf_peaks.txt` is 40q-truncated,
pins are H=200 — the truncation trap is known; do not shorten).

**(e) Asymptote + drift, per recorded variable.** Recorded rows (by-name lookup, assert
found): `yhat_nm_dem`, `yhat_nmk_dem`, `yhat_au`, `sd_gap`, plus the decomposition rows
`ln_Q_nm_dem`, `ln_QN_nm`, `ln_Q_nmk_dem`, `ln_QN_nmk` (§7). All fraction-class ⇒ report
×100 in % (`check_bk_var.m:52` convention; units doctrine, no cross-class coupling here).
Define per series s(t):
  - `asym = mean(s(180:200))` — 21-quarter tail mean, robust to residual oscillation;
  - `drift = OLS slope of s(t) on t over t=150..200` (%/quarter) — computed as
    `polyfit(150:200, s(150:200), 1)`, first coefficient. Rationale: with theta_dem=0 the
    gaps are unit-root accumulators; after a *level* shock the de-drifted growth legs
    return to 0 so the gap should **settle at a constant wedge** (drift≈0), but slow
    stationary carriers (rho 0.97 legs elsewhere in the system) can still be converging
    at Q200 — a materially nonzero drift means "tail not settled; asym is a lower bound,
    flag it", distinguishing a true permanent wedge from an unconverged transient.
  - Classification per (shock, variable, config):
    `SETTLED-ZERO` if `|asym| < TOL_A` and `|drift| < TOL_D`;
    `SETTLED-WEDGE` if `|asym| >= TOL_A` and `|drift| < TOL_D`;
    `DRIFTING` if `|drift| >= TOL_D` (asym reported but annotated `~`).
    Defaults: `TOL_A = 0.01` (%), `TOL_D = 2e-4` (%/q ⇒ 0.02% per 100q); both
    env-overridable (`AUSPAC_TC_TOLA`, `AUSPAC_TC_TOLD`) since they are diagnostic
    thresholds, not gate bands.

**(f) Report.** See §5/§6.

**(g) Optional `PERMTRENDS=1`** (env flag, `check_bk_var.m:73` idiom, default 0): adds
two rows built with a *third* config each — `rho_hstar := 1` + theta0 (impulse
`eps_hstar = 0.01`) and `rho_lfpstar := 1` + theta0 (impulse `eps_lfpstar = 0.01`) —
following `derive_supply_pins.m:49-58`. Default OFF because these compound overrides
answer a different question (trend-labour-supply anchoring) and should not clutter the
core matrix.

**Runtime note:** one preprocess/solve + two (or four with PERMTRENDS) Jacobian builds +
`(6 shocks × 2 configs)` dense 411-state iterations — dominated by the single `dynare`
call, i.e. comparable to one `check_bk_var` run. Invoke with the generous-timeout
doctrine (up to 600000 ms) or in the background with log polling [CLAUDE.md].

---

## 5. Doctrine block (must appear in the script header comment)

1. **Concurrency:** `⚠ NEVER run concurrently with any other gate/pin/diagnostic — all
   of them share the Dynare build products dynare/au_pac/ and +au_pac/ written next to
   au_pac.mod; concurrent runs produce bogus FAILs.` (register §3.H / memory
   session_2026_07_27 hazard; same warning class as the battery serialisation rule.)
2. **CWD convention:** runs with CWD=`dynare/`
   (`/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency"`);
   `dynare/startup.m` puts `gates/` on the path, so the bare script name works — do NOT
   add subfolder prefixes to the invocation.
3. **Write self-locating:** the report path is
   `rpt = fullfile(fileparts(mfilename('fullpath')), 'check_trend_consistency_report.txt');`
   — the CLAUDE.md-preferred form that survives future moves (equivalent under the
   current layout to the `'gates/check_trend_consistency_report.txt'` prefix form used by
   `check_bk_var.m:141`). Loads (none needed here beyond the .mod itself) would be bare.
4. **Diagnostic, not a battery member:** header states explicitly: "DIAGNOSTIC gate — a
   wedge is a FINDING, never a FAIL. Hard assertions are mechanical only (solved /
   backward / SS residual / no explosive root). Not part of the register §3 standing
   battery."
5. **Report ≠ proof of run:** per CLAUDE.md ("a gate report is not proof the gate ran"),
   the report header must carry a provenance line: run timestamp, `M_.fname`, dims
   (`M_.endo_nbr`/`M_.exo_nbr`/`M_.param_nbr`), the live pre-override
   theta_dem/theta_dem_nmk values, and H. (The `.mod` sha1 is not available inside MATLAB
   without shelling out; timestamp + dims + live params is the achievable stamp.)
6. **Restore discipline:** `onCleanup` restore of both params (§4b) — the gate must be
   incapable of leaving a mutated `M_.params` behind.

---

## 6. Stability handling and the report format

### 6.1 Eigenvalue policy [the load-bearing design point]

With `theta_dem = theta_dem_nmk = 0`, **extra unit eigenvalues are EXPECTED, not a
defect**: the cointegration of `ln_Q_nm_dem` with `w_qn_nm·ln_QN_nm` (and nmk mirror) is
severed, so each `yhat_*_dem` chain contributes +1 unit root, and the three report-only
tilts (`(1-theta_dem)` AR roots, `au_pac.mod:3514-3518`) move 0.95→1.0, +3. Expected
delta ≈ **+5** unit roots [inferred — the gate measures and prints the actual delta; do
not hard-assert +5]. Therefore:

- **The gate must NOT assert BK-count equality or unit-root-count equality.** The correct
  hard assertion is **no explosive root**: `max(abs(eig(T1))) <= 1 + 1e-6`, the identical
  threshold and rationale as `check_bk_var.m:108` ("bounded transition, unit roots OK,
  none > 1") and `check_bk.m:47` (QZ-fuzz tolerance comment `check_bk.m:44-46`; our
  backward `eig(T)` route per `check_bk_var.m:42-44` has smaller fuzz but keeps the same
  band for comparability). Asserted for BOTH configs.
- **Print the eigenvalue deltas:** for each config report `maxeig`, `n_unit`
  (`sum(abs(abs(ev)-1) <= 1e-6)`), `n_explosive` (`sum(abs(ev) > 1+1e-6)`), the delta
  line `unit roots: base -> theta0 (+k)`, and the top-10 moduli of each config
  side-by-side (sorted descending) so a future reader can see *which* roots walked to the
  unit circle. An explosive root under theta0 would be a genuine discovery — it would
  mean theta_dem is currently damping a locally unstable demand loop, contradicting the
  §1.-4 "loop-safe at 0.05, growth form removed the loop at source" adoption record
  (`au_pac.mod:1538-1544`, register §1.-4 lines 384-401) — which is exactly why it is the
  one thing this gate hard-fails on.

### 6.2 `check_trend_consistency_report.txt` layout

```
========== check_trend_consistency (theta_dem=0 stress, DIAGNOSTIC) ==========
run: <timestamp>   model: au_pac  411 endo / 93 exo / 642 param   REGIME=0 backward=1
live params: theta_dem=<v> (au_pac.mod:1545)  theta_dem_nmk=<v> (:1785)   H=200
config BASE : as compiled            max|eig|=<v>  n_unit=<k0>  n_expl=0  maxres=<v>
config THETA0: theta_dem=0, theta_dem_nmk=0  max|eig|=<v>  n_unit=<k1>  n_expl=0  maxres=<v>
unit-root delta: +<k1-k0>   top-10 |eig| BASE vs THETA0: <two columns>
--- consistency matrix (asym = mean Q180-200 in %, drift = slope Q150-200 in %/q) ---
TC|<shock>|<impulse>|<config>|yhat_nm_dem=<asym>/<drift>|yhat_nmk_dem=<asym>/<drift>|yhat_au=<asym>/<drift>|sd_gap=<asym>/<drift>|<class>
   ... one machine-parseable TC| line per (shock x config), class in {SETTLED-ZERO, SETTLED-WEDGE, DRIFTING} (worst across the four variables) ...
--- kappa_xq decomposition rows (eps_wdr, eps_gprod; THETA0 config; % of GDP-class units) ---
KX|<shock>|Q=<q>|dem=<ln_Q_nm_dem>|pot=<w_qn_nm*ln_QN_nm>|wedge=<dem-pot>|yhat_nm_dem=<v>
   ... at Q = 1,4,8,20,40,100,150,200 ...
--- per-shock verdict lines ---
TREND <shock>: <PASS|INFO> <one-line human summary>
GATE (mechanical only): solved=1 backward=1 ss_base=1 ss_theta0=1 expl_base=0 expl_theta0=0 => PASS
================================================================================
```

Verdict semantics: `PASS` on a `TREND` line = production-config asymptotes all
`SETTLED-ZERO` (the live model is trend-consistent for that shock — theta_dem is doing
its stated `au_pac.mod:1543-1544` duty); `INFO` = everything else, including every THETA0
wedge finding. **Only the final `GATE (mechanical only)` line feeds `assert()`.** The
`TC|`-prefixed lines are the machine-parseable contract for workstream C: stable field
order, `|` separators, `%+.6e` numerics, no prose.

---

## 7. The kappa_xq interface (what workstream C reads from this gate)

`kappa_xq = 0.1125` [stated, model_facts, `au_pac.mod:1532`] is CALIBRATED-DISCLOSED — a
GE fixed-point ("zero-drift") correction of the accounting value 0.076553
(provenance scout; `research/MODEL_HISTORY_AND_FINDINGS.md:237-239`). Its two live
readers put a world-demand term into market **potential**:
`dln_y_star_nm … + kappa_xq*(dln_wdr - g_world)` (`au_pac.mod:2584`) and
`ln_QN_nm … + kappa_xq*ln_wdr_dd` (`au_pac.mod:2672`, with
`ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world)`, `au_pac.mod:2662`). The **demand**
side's world-demand exposure runs through exports:
`ln_x_eq = (1 - w_x_res - w_x_ag)*beta_x*ln_wdr + …` (`au_pac.mod:3265`) into the
`w_x*m_x*(dln_x - g_x)` leg of `dln_Q_nm_dem` (`au_pac.mod:3486`) plus all GE feedbacks
(income → c, accelerator → ib, …).

**The eps_wdr THETA0 row of the matrix is the measured anchor-heterogeneity wedge.**
Q-by-Q, the `KX|eps_wdr|…` lines give, for a +1% permanent `ln_wdr`:

- `pot = w_qn_nm·Δln_QN_nm` → asymptotes at `w_qn_nm·kappa_xq·0.01 = 0.583×0.1125×0.01
  = 6.557e-4` (0.0656% in report units) **plus** any capital-deepening response of the
  CES to the demand cycle — the pot column measures the total, the analytic value is the
  direct-channel floor [computed from stated values];
- `dem = Δln_Q_nm_dem` → the full GE demand response; its direct-export floor is
  `w_x·m_x·(1−w_x_res−w_x_ag)·beta_x·0.01 = 0.25×0.343808×0.387×1.0×0.01 = 3.327e-4`
  (0.0333%) using `w_x_res = 0.513`, `w_x_ag = 0.10`, `beta_x = 1.0` [stated,
  scout §6 / model_facts `au_pac.mod:1699,1700,1529`];
- `wedge = dem − pot` and its settled asymptote `yhat_nm_dem(asym)`.

Interpretation contract for workstream C: `yhat_nm_dem(asym) < 0` on the eps_wdr THETA0
row ⇒ **kappa_xq over-sizes** potential's world-demand anchor relative to the demand
system's GE long-run response (potential permanently outruns identity demand — the
partial-equilibrium floors above already suggest this sign, −0.032pp direct, but GE
feedbacks can overturn it, which is precisely what the gate measures);
`> 0` ⇒ under-sized; `≈ 0` ⇒ the 0.1125 GE fixed point is trend-consistent inside the
identity-gap architecture as well as in the drift metric it was originally solved on.
The `eps_gprod` row is the companion reading where the SAME world-demand shift arrives
jointly with the +1% lambdaN it proxies (`au_pac.mod:2879,3235`) — if eps_wdr shows a
wedge but eps_gprod does not (or vice versa), the inconsistency localises to the
kappa_xq leg vs the lambdaN 1:1 leg respectively. In the production config the same rows
must read ≈0 (the EC absorbs the wedge at rate theta_dem) — that pair of readings, wedge
size under THETA0 vs absorbed-to-zero under BASE, is the complete Q-by-Q evidence the
kappa_xq question needs: it converts "does 0.1125 leak drift?" from the original
fixed-point residual metric into a per-trend, per-quarter, GE-consistent measurement.
No re-derivation of kappa_xq and no value change is proposed here [ruling-safe: kappa_xq
is not a register closed item; any future re-fit is workstream C's decision, informed by
this measurement].

---

## 8. Reference implementation (drop-in; agent must not edit au_pac.mod — this is a NEW file, allowed)

```matlab
% check_trend_consistency.m -- DIAGNOSTIC stress gate: theta_dem = theta_dem_nmk = 0.
% Measures the permanent demand-vs-potential wedge each genuinely PERMANENT shock leaves
% in the identity gaps (yhat_nm_dem / yhat_nmk_dem / yhat_au / sd_gap) once the
% demand->potential error-corrections are switched off. A wedge is a FINDING, never a
% FAIL: hard assertions are mechanical only (solved / backward / SS residual / no
% EXPLOSIVE root). Extra UNIT roots under the override are EXPECTED (+~5: two severed
% cointegrations + three tilt AR(1-theta_dem) roots reaching 1) -- do NOT BK-count.
% NOT part of the register S3 standing battery. Workstream C reads the TC|/KX| lines
% (weight_closure_2026-08-02); the eps_wdr THETA0 row is the kappa_xq anchor wedge.
%
% ⚠ NEVER run concurrently with any other gate/pin/diagnostic: all share dynare/au_pac/
%   and +au_pac/ next to au_pac.mod; concurrent runs produce bogus results.
% ⚠ Slow (one full dynare preprocess+solve): use a generous timeout (<=600000 ms) or
%   run in the background and poll the report.
% ⚠ A committed report is NOT proof this ran on the current model -- check the
%   provenance line (timestamp + dims + live thetas) and re-run if in doubt.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency"
% Env:  PERMTRENDS=1 adds rho:=1 permanent-variant rows for eps_hstar/eps_lfpstar
%       AUSPAC_TC_TOLA / AUSPAC_TC_TOLD override the diagnostic thresholds.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                  % never grade a stale workspace (check_bk.m:21)
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;                                % the SS actually used (check_bk_var.m:21-25)
maxres0 = assert_ss_resid(M_, oo_, 'tol',1e-6, 'label','check_trend_consistency/base', 'assert',false);

% --- backward-regime guard: T/R construction below is only valid for REGIME=0 ---
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
assert(max(abs(g1(:, 2*n+1:3*n)), [], 'all') < 1e-10, ...
    'check_trend_consistency: model is not purely backward -- run only under REGIME=0');

[T0,R0] = buildTR(M_, ys, n, ne);

% --- override theta_dem + theta_dem_nmk -> 0, re-solve, restore-safe ---
ip1 = find(strcmp(M_.param_names,'theta_dem'),1);
ip2 = find(strcmp(M_.param_names,'theta_dem_nmk'),1);
assert(~isempty(ip1) && ~isempty(ip2), 'theta_dem / theta_dem_nmk not found in M_.param_names');
old1 = M_.params(ip1); old2 = M_.params(ip2);
cleanup = onCleanup(@() restore_params(ip1, old1, ip2, old2));   %#ok<NASGU>
M_.params(ip1) = 0; M_.params(ip2) = 0;
[T1,R1] = buildTR(M_, ys, n, ne);
maxres1 = assert_ss_resid(M_, oo_, 'tol',1e-6, 'label','check_trend_consistency/theta0', 'assert',false);

% --- eigen summaries (explosive threshold = 1+1e-6, check_bk_var.m:108 / check_bk.m:47) ---
ev0 = abs(eig(T0)); ev1 = abs(eig(T1));
s0 = eigsum(ev0); s1 = eigsum(ev1);

% --- permanent-shock set (laws verified in the spec; sizes = economic impulses) ---
rho_pop = M_.params(find(strcmp(M_.param_names,'rho_pop'),1));
shocks = { ...  % name, impulse, note
  'eps_lambdaN_LR', 0.01,               '+1% permanent lambdaN (RW :2879)'; ...
  'eps_gprod',      0.01,               '+1% global productivity composite (:2879 + :3235)'; ...
  'eps_pop_bar',    0.01*(1-rho_pop),   '+1% permanent population level (AR growth :3688)'; ...
  'eps_tot_perm',   10.0,               '+10% permanent commodity trend (RW :2500, pct-class)'; ...
  'eps_wdr',        0.01,               '+1% permanent world-demand LEVEL (:3235->:3237) [kappa_xq row]'; ...
  'eps_e_perm',     1.0,                '+1% permanent NOMINAL FX (RW :2836) [neutrality row]'};

vars  = {'yhat_nm_dem','yhat_nmk_dem','yhat_au','sd_gap'};
iv    = cellfun(@(v) find(strcmp(M_.endo_names,v),1), vars);
assert(all(iv > 0), 'a recorded variable is missing from M_.endo_names (rename?)');
idem  = find(strcmp(M_.endo_names,'ln_Q_nm_dem'),1);
ipot  = find(strcmp(M_.endo_names,'ln_QN_nm'),1);
wqnnm = M_.params(find(strcmp(M_.param_names,'w_qn_nm'),1));
H = 200; TOLA = envnum('AUSPAC_TC_TOLA', 0.01); TOLD = envnum('AUSPAC_TC_TOLD', 2e-4);
kxq = [1 4 8 20 40 100 150 200];

L = {}; TC = {}; KX = {}; TR = {}; all_prod_zero = containers.Map;
cfgs = {'BASE', T0, R0; 'THETA0', T1, R1};
for k = 1:size(shocks,1)
    j = find(strcmp(M_.exo_names, shocks{k,1}),1);
    if isempty(j), TC{end+1} = sprintf('TC|%s|(shock absent)', shocks{k,1}); continue; end
    prod_zero = true;
    for c = 1:2
        T = cfgs{c,2}; R = cfgs{c,3};
        Y = zeros(n,H); Y(:,1) = R(:,j)*shocks{k,2};
        for t = 2:H, Y(:,t) = T*Y(:,t-1); end
        cls = 'SETTLED-ZERO'; f = '';
        for v = 1:4
            s = Y(iv(v),:)*100;                       % fraction-class -> %
            a = mean(s(180:200)); pf = polyfit(150:200, s(150:200), 1); d = pf(1);
            if abs(d) >= TOLD, cls = 'DRIFTING';
            elseif abs(a) >= TOLA && ~strcmp(cls,'DRIFTING'), cls = 'SETTLED-WEDGE'; end
            f = [f sprintf('|%s=%+.6e/%+.3e', vars{v}, a, d)];
            if c == 1 && (abs(a) >= TOLA || abs(d) >= TOLD), prod_zero = false; end
        end
        TC{end+1} = sprintf('TC|%s|%+.6g|%s%s|%s', shocks{k,1}, shocks{k,2}, cfgs{c,1}, f, cls);
        if c == 2 && any(strcmp(shocks{k,1}, {'eps_wdr','eps_gprod'}))
            for q = kxq
                dem = Y(idem,q)*100; pot = wqnnm*Y(ipot,q)*100;
                KX{end+1} = sprintf('KX|%s|Q=%d|dem=%+.6e|pot=%+.6e|wedge=%+.6e|yhat_nm_dem=%+.6e', ...
                    shocks{k,1}, q, dem, pot, dem-pot, Y(iv(1),q)*100);
            end
        end
    end
    vt = 'INFO'; if prod_zero, vt = 'PASS'; end
    TR{end+1} = sprintf('TREND %s: %s  (BASE settled-zero=%d; THETA0 wedge measured above)', shocks{k,1}, vt, prod_zero);
end
% (PERMTRENDS=1 optional block: rho_hstar:=1 / rho_lfpstar:=1 + theta0, impulse 0.01,
%  derive_supply_pins.m:49-58 pattern -- same TC|/TREND emission; omitted here for brevity.)

% --- mechanical verdict + report ---
expl0 = sum(ev0 > 1 + 1e-6); expl1 = sum(ev1 > 1 + 1e-6);
gate_ok = (maxres0 < 1e-6) && (maxres1 < 1e-6) && (expl0 == 0) && (expl1 == 0);
gs = 'FAIL'; if gate_ok, gs = 'PASS'; end
L{end+1} = '========== check_trend_consistency (theta_dem=0 stress, DIAGNOSTIC) ==========';
L{end+1} = sprintf('run: %s   model: %s  %d endo / %d exo / %d param   REGIME=0', datestr(now,31), M_.fname, n, ne, M_.param_nbr);
L{end+1} = sprintf('live params: theta_dem=%.6g (au_pac.mod:1545)  theta_dem_nmk=%.6g (:1785)   H=%d  TOLA=%.3g%%  TOLD=%.3g%%/q', old1, old2, H, TOLA, TOLD);
L{end+1} = sprintf('config BASE  : max|eig|=%.8f n_unit=%d n_expl=%d maxres=%.3e', s0.mx, s0.nu, expl0, maxres0);
L{end+1} = sprintf('config THETA0: max|eig|=%.8f n_unit=%d n_expl=%d maxres=%.3e', s1.mx, s1.nu, expl1, maxres1);
L{end+1} = sprintf('unit-root delta: %+d (expected ~ +5: 2 severed cointegrations + 3 tilts)', s1.nu - s0.nu);
L{end+1} = ['top-10 |eig| BASE  : ' sprintf('%.8f ', s0.top)];
L{end+1} = ['top-10 |eig| THETA0: ' sprintf('%.8f ', s1.top)];
L{end+1} = '--- consistency matrix (asym = mean Q180-200, %; drift = slope Q150-200, %/q) ---';
L = [L, TC, {'--- kappa_xq decomposition (THETA0; dem=ln_Q_nm_dem, pot=w_qn_nm*ln_QN_nm, %) ---'}, KX, TR];
L{end+1} = sprintf('GATE (mechanical only): ss_base=%d ss_theta0=%d expl_base=%d expl_theta0=%d => %s', maxres0<1e-6, maxres1<1e-6, expl0, expl1, gs);
L{end+1} = '================================================================================';
txt = strjoin(L, '\n'); fprintf('\n%s\n', txt);
rpt = fullfile(fileparts(mfilename('fullpath')), 'check_trend_consistency_report.txt');
fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, 'check_trend_consistency MECHANICAL FAIL: ss_base=%d ss_theta0=%d expl_base=%d expl_theta0=%d (a THETA0 explosive root would contradict the loop-safe-at-0.05 adoption record, register 1.-4)', ...
    maxres0<1e-6, maxres1<1e-6, expl0, expl1);
fprintf('check_trend_consistency GATE PASSED (mechanical); see report for wedge findings.\n');

function [T,R] = buildTR(M_, ys, n, ne)        % derive_supply_pins.m:27-33 verbatim
    yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    J0 = g1(:, n+1:2*n); Jm1 = g1(:, 1:n); Jexo = g1(:, 3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
end
function s = eigsum(ev)
    s.mx = max(ev); s.nu = sum(abs(ev - 1) <= 1e-6);
    ev = sort(ev,'descend'); s.top = ev(1:min(10,numel(ev)));
end
function v = envnum(nm, d)
    v = str2double(getenv(nm)); if isnan(v), v = d; end
end
function restore_params(i1, v1, i2, v2)
    global M_;  % onCleanup safety net; the normal path restores via the same indices
    if ~isempty(M_) && isfield(M_,'params'), M_.params(i1) = v1; M_.params(i2) = v2; end
end
```

**Implementation notes for the implementer (not optional):**
- `M_` is a script-workspace variable in `-batch` runs, not a true global; if the
  `restore_params` global-based safety net proves unreliable under R2026a script
  semantics, replace it with an explicit try/catch around the override section that
  restores in `catch` and rethrows — the requirement is the *guarantee*, not the
  mechanism. Verify at implementation time.
- `assert_ss_resid(M_, oo_, ...)` is assumed to evaluate the static residual from the
  passed `M_` (i.e. it sees the overridden params) at `oo_.dr.ys` — that is how
  `check_bk_var.m:28` and `check_bk.m:38` use it. **Read
  `dynare/gates/assert_ss_resid.m` before implementing** to confirm it takes params from
  the `M_` argument and not from a regenerated structure; if it re-derives params, call
  the static residual directly via `au_pac.sparse.static_resid`-family functions instead.
  [inferred — signature confirmed from call sites only; the function body was not read in
  this design pass.]
- The `polyfit` over `150:200` uses raw quarter indices; the slope is per-quarter, which
  is what TOLD is denominated in. Centring (`x - mean(x)`) is numerically cleaner and
  changes nothing else; implementer's choice.
- Line numbers quoted in comments (`:2879` etc.) are current at mod_sha1
  `19426a288ab37db1ec578a10847059ba2b67a78d`; they are documentation, not lookups — the
  script itself resolves everything by name.
- Check G note: this spec quotes current compiled values (theta_dem 0.05 etc.) verified
  via model_facts at the stamp above; if any drift before implementation, re-verify with
  `python3 dynare/aux/model_facts.py <name>` — never from this file.

---

## 9. Expected findings (pre-registration, so workstream C can't HARK)

[inferred, stated-arithmetic only — the gate measures, these are priors:]
1. `eps_e_perm` THETA0: all four real gaps SETTLED-ZERO (nominal neutrality; any wedge is
   a leak finding of independent interest, cf. the S2-EXPORTS reverted-probe history at
   `au_pac.mod:~3247-3260`).
2. `eps_lambdaN_LR` THETA0: near-zero wedge is the design claim of the PEER-B-ARCH
   labour-augmenting rebuild ("lambdaN 1:1 in LR", `au_pac.mod:2671` comment area) — the
   demand side must GE-converge to the same +1%×weights the potential side takes
   directly. A material wedge here would be the most serious possible finding.
3. `eps_pop_bar` THETA0: same 1:1 logic (memory: +1% pop → GDP/emp 1.0000, population
   coherence project) ⇒ prior near-zero.
4. `eps_wdr` THETA0: the open question — direct-channel floors give dem 0.0333% vs pot
   0.0656% (§7), i.e. a −0.03pp-order wedge before GE feedbacks; the measured value is
   the workstream C input on kappa_xq.
5. `eps_tot_perm` THETA0: expected nonzero and structurally interpreted — mining
   reallocation deliberately moves market demand and potential asymmetrically
   (`phi_mcapex_dom < m_ib`, Dutch-disease RER leg `theta_rer_com`); this row is a
   characterisation, not a defect metric.
6. `yhat_nmk_dem` rows: the −0.0131 closure wedge (`au_pac.mod:1773`) should surface
   under any shock that permanently moves the nmk demand legs' levels relative to
   `w_qn_nmk·ln_QN_nmk` — its per-shock size is the workstream A/C cross-check.
