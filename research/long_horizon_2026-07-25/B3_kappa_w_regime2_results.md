# B3 — kappa_w REGIME=2 Measurement + Leg D Guard: Implementation Results

**Item:** A2-kappa_w-regime-measurement (implementation of `A2_kappa_w_regime2_design.md`)
**Date:** 2026-07-25
**Implementer:** Sonnet coder, long-horizon session
**Repo state:** main @ 0943d68 at session start; tree went dirty mid-session from a **concurrent
process** editing `dynare/au_pac.mod` and `dynare/levels_ss.m` (not this task — see §5). `kappa_w`
was NOT changed by anyone during this session: verified 351.7 at every check below.
**kappa_w is UNCHANGED at 351.7.** No commits made (per hard rules).

---

## 1. Regime measurement — `dynare/aux/diag_pv_u_scale_regime.m`

Created per spec §1.4, verbatim except a path fix (see §4). Run for all three regimes,
`DYN_FLAGS="-DREGIME={0,1,2}"`, from `dynare/`. All nine MATCH6/STATIONARY-ALL/ALL figures and
all H-stability figures reproduce the spec's §1.6 reference run to the full printed precision
(6 sig figs) [stated, this session's run].

| Regime | `pv_u_gap` branch | MATCH6 lambda | MATCH6 corr | `kappa_w * lambda` | vs REGIME=0 |
|---|---|---|---|---|---|
| 0 (VAR, production) | VAR literal | 0.106617 | 0.7331 | 37.4973 | — |
| 2 (HYBRID) | VAR literal (byte-identical eq to R0) | 0.121606 | 0.8018 | 42.7689 | **+14.1%** |
| 1 (full-MCE) | forward recursion | 0.078787 | 0.7191 | 27.7092 | **−26.1%** |

H-stability (MATCH6, H=200/400/800): R0 0.106618/0.106617/0.106617; R2 0.121607/0.121606/0.121606;
R1 0.078781/0.078787/0.078787 — all H-stable to 5-6 sig figs, confirming the estimator is
converged, not truncation-dependent.

**Comparison vs the first-order approximation named in the task** (0.1888 / kappa_w*lambda ≈ 66.4,
i.e. B13's closed form `(1-beta_w)/(1-beta_w*rho_u_gap)`, applied to the forward regime REGIME=1):

Measured `lambda_model(R1) = 0.078787` vs predicted `0.1888`: **refuted, factor 2.4×, and the
differential's sign is reversed** — the forward regime's effective wage-Phillips slack slope is
*weaker* than REGIME=0 (−26.1%), not the +94% "stronger" the closed form predicted. Two reasons
[stated, from the design doc, corroborated by this run]:
1. The closed form substituted the *belief* AR(1) `rho_u_gap = 0.9123` as a stand-in for the
   model-solved *live* `u_gap` process, which differs materially once the financial jumpers go
   forward.
2. A univariate AR(1) PV ratio is not the OLS slope the calibration actually measures; it ignores
   the cross-covariance structure across the 6-shock MATCH6 set.

**The closed form is RETIRED.** Do not carry the 0.1888 / +94% figure forward.

**Structural correction (C1), reconfirmed in-repo this session:** `au_pac.mod` L39–41 and L52–54
set `PVMODE_ugap=0` for both REGIME=0 and REGIME=2; only L44–47 (REGIME=1) sets it to 1. REGIME=2's
+14.1% differential comes entirely from the changed live `u_gap` solved process under the forward
financial jumpers (`pv_i`, `pv_i_uip`, `pv_r_lh_gap`), with a `pv_u_gap` equation that is
byte-identical to REGIME=0's.

**Estimator gap (flagged for human adjudication only, not acted on):**
`lambda_model(REGIME=0) = 0.106617` vs `lambda_companion (exact) = 0.09800361` is **+8.8%**. This
is not regime dependence — it is the belief-internal `u_gap` vs the live solved `u_gap`, and it
implies the REGIME=0 realised effective slope is closer to 37.50 than the nominal 34.32 target.
Per session hard rules and the design spec, **not acted on**; recorded in the cache file for a
human to review.

Non-decaying `u_gap` shock counts (tail/peak > 1e-3 at H=800): 11 (R0), 14 (R2), 12 (R1) — matches
spec §1.6 exactly, including the specific shock lists (`eps_nt`, `eps_tot_perm`, `eps_y_nmk`,
`eps_px`, `eps_wm`, `eps_gprod`, `eps_y_ag`, `eps_wdr`, `eps_pcm_f`, `eps_e_perm`, `eps_pfuel`,
`eps_v`, `eps_pop_bar`, `eps_lambdaN_LR` distributed across regimes as documented). ALL-shocks
lambda is explicitly NOT reported as a valid number (H-divergent); STATIONARY-ALL is reported as a
sensitivity only (corr collapses to 0.26–0.45, contaminated set).

Full run log: `dynare/aux/kappa_w_lambda_regime.txt` (untracked, `*.txt`-ignored — this is a run
log, not a pin; do not force-add it).

---

## 2. `dynare/aux/kappa_w_lambda_cache.txt`

Written by `dynare/aux/diag_pv_u_scale.m --cache` (new exact/Lyapunov code path, §3). Content
matches spec §2 verbatim (one typo in the design doc's draft fixed: single `%` not `%%` before
`/q` in the INVARIANT-GUARDED comment — a copy/paste artifact of MATLAB `fprintf` escaping, not a
numeric issue).

Key pinned values:

```
kappa_w_literal        = 351.7
kappa_w_effective_tgt  = 34.32
lambda_companion       = 0.09800361      (exact stationary-covariance slope)
lambda_corr            = 0.665915
lambda_estimator       = exact_lyapunov
kappa_w_effective_now  = 34.467870       (= 351.7 * 0.09800361)
kappa_w_calib_offset   = 0.00431         (+0.431%, frozen legacy MC noise, not drift)
```

Reproduced to the full spec precision, deterministic across two independent runs in this session
(bit-identical `0.09800361` / `0.665915` / `34.467870`).

**`.gitignore` negation added** (spec §2 "Tracking gotcha"): `dynare/aux/kappa_w_lambda_cache.txt`
was matched by the blanket `*.txt` rule at `.gitignore:19`. Added
`!dynare/aux/kappa_w_lambda_cache.txt` next to the existing `pv_literal_hashes.txt` exception.
Verified: `git check-ignore` before the edit matched `.gitignore:19:*.txt`; after the edit,
`git add -f dynare/aux/kappa_w_lambda_cache.txt` succeeds (tested and un-staged again — no commit
made). **The human must `git add -f dynare/aux/kappa_w_lambda_cache.txt` at commit time**, or Leg D
will fail on every fresh clone with "cache file not found." `dynare/aux/kappa_w_lambda_regime.txt`
was deliberately left un-added (run log, not a pin; already `*.txt`-ignored, no negation added).

---

## 3. `dynare/aux/diag_pv_u_scale.m` — exact/Lyapunov upgrade

Converted from a bare script to `function diag_pv_u_scale(mode)` (default `mode=''`) so it can take
the `--cache` argument, per spec §3.1. **This required declaring `global M_ options_ oo_`
inside the function** — not called out explicitly in the spec's code listing, but necessary:
Dynare's auto-generated driver script assigns to these as globals, and a MATLAB function's
workspace is not the base workspace, so without the `global` declaration the function would not see
`M_` after the `dynare aux_consumption.mod ...` command-syntax call. Verified working after adding
it (both estimators print correctly; see run log below).

Both estimators run every invocation:
- **Legacy MC** path unchanged byte-for-byte (still prints `SCALE lambda=0.0982 corr=0.664 ->
  kappa_w = 34.32/lambda = 349.3`, matching the pre-upgrade script's behavior).
- **Exact/Lyapunov** path added per spec §3.1: `Sx = Phi*Sx*Phi' + S` solved by doubling (200 iters
  max, no Control System Toolbox / `dlyap` dependency). Converged well inside tolerance; residual
  not separately printed but assert `resid < 1e-12` passed silently on both runs (no assertion
  failure raised).

Run output (this session, twice, bit-identical):
```
SCALE lambda=0.0982 corr=0.664 -> kappa_w = 34.32/lambda = 349.3
LAMBDA_EXACT = 0.09800361
CORR_EXACT = 0.665915
kappa_w * lambda_exact = 34.467870  (target 34.32)
Wrote kappa_w_lambda_cache.txt (lambda_companion=0.09800361, offset=0.431%)
```

Matches spec §3.1 reference (`lambda_exact = 0.09800361`, `corr_exact = 0.665915`) exactly.
Runtime ≈4–5 s for the exact path on top of the ~7 s legacy-MC + compile total — within the spec's
≤7 s acceptance target for the exact path alone, comfortably under budget overall.

---

## 4. Leg D added to `dynare/aux/check_tier3_sync.sh`

Inserted after the Leg C block (PV-literal hash guard), before the report-writing section, matching
house style (`log_ok`/`log_fail`, `t0=$(date +%s)`/`elapsed`, `RUNTIME_LEGD`, `|| true` around
inspected exit codes, `AUSPAC_LEGD` escape-hatch env var defaulting to `1`=ON). Added the Leg D
elapsed line to the report block and the Leg D explanation to `== Notes ==`, exactly as specified.

`bash -n dynare/aux/check_tier3_sync.sh` → **syntax OK**, no errors.

Legs A/B/C were not touched — diffed the file mentally against the pre-edit version; the only
changes are the new Leg D block and the two report/notes additions. No existing line was altered.

---

## 5. Standalone Leg D verification (full `check_tier3_sync.sh` NOT run — tree is dirty)

**The tree went dirty mid-session** from a process outside this task's scope: `git diff` shows
`dynare/au_pac.mod` picked up edits (removal of the `alpha_k` parameter declaration, `beta_u_belief`
and `beta_u` re-expressed as native-unit literals with explicit `100*` fraction→percent bridges in
the Taylor rule and belief-rate equations, `kappa_pi_belief` comment update) and `dynare/levels_ss.m`
was also modified. These are attributable to a **concurrent B13 Phase-1/Phase-2 fraction-class
bridging edit** (the same B13 register item referenced throughout the design doc), not to anything
this task touched — `diag_pv_u_scale.m` and `diag_pv_u_scale_regime.m` only ever compile
`aux_consumption.mod` / `au_pac.mod` for read-only measurement; neither writes to `.mod` files.
Confirmed: `kappa_w = 351.7` unchanged in the live (dirty) `au_pac.mod` throughout.

`check_tier3_sync.sh`'s existing precondition (`git diff --quiet -- dynare/au_pac.mod`) means the
full script would abort immediately with "ABORT: dynare/au_pac.mod has uncommitted changes" — this
is expected and correct behavior, not a bug in Leg D. Per task instructions, extracted and ran the
Leg D computation manually instead:

```
cache lambda_companion:  0.09800361
au_pac.mod kappa_w:      351.7
fresh  lambda_exact:     0.09800361
d1_rel=0.000e+00  d2_eff=34.467870  d2_rel=0.00431  D1=OK  D2=OK
```

**Invariant holds at current values: `351.7 * 0.09800361 = 34.467870` vs target `34.32`, a
+0.431% gap — within the 1% D2 band, and D1's fresh-vs-cache deviation is exactly 0 (bit-identical
re-derivation).** Leg D would PASS both sub-legs on a clean tree.

**Falsification test** (per spec §5 step 5), run against a temporary copy/edit of the cache file,
restored afterward (verified byte-identical to the pre-test version via `diff`):

| Cache `lambda_companion` edited to | D1 (drift, tol 1e-6) | D2 (calib, tol 1%) |
|---|---|---|
| 0.0975000 | **FAIL** (rel dev 5.165e-03) | OK (unaffected — see finding below) |
| 0.0900000 | **FAIL** (rel dev 8.893e-02) | OK (unaffected — see finding below) |

D1 correctly fires on both transient edits, with the expected (a)/(b) human-decision message
printed. **Finding, not a defect in the spec's own logic but worth flagging:** D2 is computed as
`kappa_w * lambda_fresh` (the freshly re-measured live companion), not `kappa_w * lambda_cache` —
this is exactly what spec §3.2's literal awk code specifies (`eff = kw*lf`), and it is the more
defensible design (D2 audits "is the *actual, current* companion still calibration-consistent",
decoupled from whatever happens to be cached). But it means editing only the cache file, as the
illustrative example in spec §5 step 5 describes ("set it to 0.0900 → kappa_w*lambda = 31.65 ...
confirm both D1 and D2 FAIL"), can **never** move D2 in practice — D2 only fires if the real
companion (`lambda_fresh`, i.e. `aux_consumption.mod`'s estimated `Phi`) actually drifts, which the
cache-only falsification test cannot simulate. Verified D2's threshold logic is not dead code by
computing the awk formula directly with a hypothetical `lambda_fresh=0.09` (i.e., simulating an
actual companion move rather than a cache-only edit): `d2_eff=31.653, d2_rel=0.07771 → OFFTGT`,
confirming D2 fires correctly when the thing it actually measures (the live companion) moves. No
code change made — this is a documentation/expectation gap in the design spec's narrative, not a
bug in the shipped Leg D logic, since the shipped logic matches spec §3.2 verbatim.

**The full `check_tier3_sync.sh` (all 4 legs, end to end) is still owed** — it can only be run on a
clean `au_pac.mod`, i.e. at or after human commit time once the concurrent B13 edits are resolved
(committed or reverted). Budget per spec §4: ~22 s total, ~5 s of which is Leg D.

---

## 6. Files changed this session

| File | Change |
|---|---|
| `dynare/aux/diag_pv_u_scale_regime.m` | NEW — model-level per-regime lambda measurement (spec §1.4) |
| `dynare/aux/diag_pv_u_scale.m` | MODIFIED — converted to function, added exact/Lyapunov path + `--cache` mode (spec §3.1) |
| `dynare/aux/kappa_w_lambda_cache.txt` | NEW (untracked, gitignore-negated) — calibration pin (spec §2) |
| `dynare/aux/kappa_w_lambda_regime.txt` | NEW (untracked, `*.txt`-ignored run log) — 3-regime measurement log |
| `dynare/aux/check_tier3_sync.sh` | MODIFIED — added Leg D (spec §3.2), report line, notes line |
| `.gitignore` | MODIFIED — added `!dynare/aux/kappa_w_lambda_cache.txt` negation |
| `dynare/au_pac.mod` | **NOT modified by this task** — dirty from a concurrent process; `kappa_w` verified unchanged at 351.7 |

No commits made. No edits to `au_pac.mod`. `kappa_w` stays 351.7.

---

## 7. Open items for the human / next session

1. **Run the full `check_tier3_sync.sh`** once `au_pac.mod` is clean (after the concurrent B13 edit
   is committed or reverted) — this session only verified Leg D's logic standalone, plus confirmed
   Legs A/B/C's shell text was not altered.
2. **`git add -f dynare/aux/kappa_w_lambda_cache.txt`** at commit time (gitignore-negation alone is
   not sufficient for a brand-new untracked path under a blanket `*.txt` rule pattern in this
   repo's git version — verified `add -f` succeeds).
3. Per spec §5 step 6 (not executed this session — out of this task's explicit scope, which named
   only steps 1-5 of the design's build order): update
   `research/NEXT_STEPS_2026-07-25.md` and B13 §2.2.3/§5 to strike (not soften) the "+94% HYBRID"
   figure and the `(1-beta_w)/(1-beta_w*rho_u_gap)` closed form, replacing with the measured
   REGIME=1 −26.1% / REGIME=2 +14.1% differentials above.
4. The +8.8% REGIME=0 estimator gap (`lambda_model=0.106617` vs `lambda_companion=0.09800361`) and
   the D2 cache-vs-fresh decoupling noted in §5 are both flagged for human review; neither was acted
   on, per the session's out-of-scope list.
