<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: 522789a5 (model_facts --check echoes head=fd87bb6, a dead pre-history-rewrite SHA baked into the stale exporter stamp -- git cat-file -t fd87bb6 -> fatal; mod_sha1 is FRESH so all values below are sound) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# MEMO — `kappa_xq` consistency: current value, first-round condition, and the open wedge

**Workstream C of the weight-closure project (`research/model_build/accounting_identities/weight_closure_2026-08-02/`).
Status: MEMO ONLY.** No file outside this folder is touched; no parameter value changes;
no MATLAB/Dynare run performed. This memo is written to be register-ready — self-contained,
citing `file:line` throughout, so it can be dropped into `research/open project issues.md`
as a new entry without the reader needing `SPEC_C_kappa_xq_feer.md`.

Evidence markers: [stated] = read from code/compiled object this session; [computed] = my
arithmetic from [stated] inputs; [inferred] as labelled. All parameter values below verified
live via `python3 dynare/aux/model_facts.py <name>` against the FRESH compiled object
(`--check` → FRESH, `mod_sha1=19426a2...`, 411 endo / 93 exo / 642 param) in this session,
independently of `SPEC_C_kappa_xq_feer.md`'s own read.

---

## 1. What `kappa_xq` is and what it currently is

`kappa_xq = 0.1125` (`dynare/au_pac.mod:1532`) [stated] is the coefficient loading a
permanent world-demand shift into non-mining MARKET potential, in both its growth and level
forms:

- growth form, `au_pac.mod:2584`: `dln_y_star_nm = g_qnm + alpha_nm*dln_k_nm +
  (1-alpha_nm)*(...) + kappa_xq*(dln_wdr - g_world);`
- level form, `au_pac.mod:2672` (last term): `ln_QN_nm = ... + kappa_xq*ln_wdr_dd;` with
  `ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world)` (`:2662`, de-drifted, SS=0).

Its purpose (disclosed at `research/MODEL_HISTORY_AND_FINDINGS.md:238`, re-read this pass):
a permanent world-demand level shift must raise potential by exactly the permanent
export-demand leg it induces, else a permanent `eps_wdr` shock leaves a permanent output
gap.

**Provenance verdict [stated, provenance scout]:** `kappa_xq` is CALIBRATED-DISCLOSED — a
GE fixed-point calibration, not an estimate. No estimator script produces it; no competing
significant estimate exists anywhere in `research/`. **`kappa_xq` has zero occurrences in
`research/open project issues.md`** [assumed-absent, register full-file sweep, independently
re-confirmed in the math review appendix] — it is on no closed / do-not-re-litigate list.
Because no significant estimate is being overridden, the never-impose rule (CLAUDE.md,
lesson 2026-06-14) does not bind this question.

## 2. The first-round consistency condition and the corrected number

A permanent +1 unit shift in `ln_wdr` raises non-resource export demand by
`(1-w_x_res-w_x_ag)*beta_x` (`ln_x_eq`, `au_pac.mod:3265`), of which the market-VA demand
content is `w_x*m_x*(1-w_x_res-w_x_ag)*beta_x` (the `w_x*m_x*(dln_x-g_x)` leg of
`dln_Q_nm_dem`, `au_pac.mod:3486`), while potential VA rises by `w_qn_nm*kappa_xq` (the
`kappa_xq*ln_wdr_dd` leg of `ln_QN_nm`, `:2672`, weighted `w_qn_nm` inside `yhat_nm_dem`).
Equating demand-content to potential-content:

```
kappa_xq* = w_x * m_x * (1 - w_x_res - w_x_ag) * beta_x / w_qn_nm
```

This form is structurally right and class-invariant: both sides are loadings per unit of
`ln_wdr`, so the percent/fraction unit question cancels [verified, math review appendix].

**On today's compiled inputs, uncorrected for the pending workstream-A `m_x` rescale:**

```
kappa_xq* = 0.25 * 0.343808 * (1 - 0.513 - 0.10) * 1.0 / 0.583
          = 0.25 * 0.343808 * 0.387 * 1.0 / 0.583
          = 0.0570556                                            [computed]
```

**On the workstream-A POST-RESCALE `m_x`** (the eight-leg closure factor, not the six-leg
one — see §3):

```
m_x_new   = 0.343808 * (w_qn_nm / L),  L = 0.5916443854  =>  m_x_new = 0.3387846973
kappa_xq* = 0.25 * 0.3387846973 * 0.387 * 1.0 / 0.583 = 0.0562220                 [computed]
```

Either way the first-round value sits at roughly **half** the committed 0.1125.

## 3. Cross-workstream correction — the closure factor workstream A must use

`SPEC_A_closure.md` §1.1 rescales `m_x` by `s_m = w_qn_nm/S` where `S` is the sum of
`dln_Q_nm_dem`'s growth-leg loadings under a uniform +1 shift. **The six-leg sum
`S = 0.59483024` is the wrong closure target.** The verbatim equation at
`au_pac.mod:3486` has **eight** growth legs: the `ib` bucket splits into
`w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m)` plus the domestic-content add-back
`w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m`. Under a uniform +δ shift of all growth deviations —
which also moves `dln_ib_m`, itself de-drifted with SS=0 (`:2538`) — the two mining-capex
legs contribute `w_ib*m_ib*(1-w_ib_m) + w_ib*phi_mcapex_dom*w_ib_m`, not `w_ib*m_ib`. Net
offset vs the six-leg sum:

```
w_ib*w_ib_m*(phi_mcapex_dom - m_ib) = 0.13 * 0.21 * (0.553980028 - 0.670678) = -0.0031858546
```

(`phi_mcapex_dom` `:1721`, `w_ib_m` `:1722`, both model_facts-confirmed live this session.)
True uniform-shift loading `L = 0.59483024 - 0.0031858546 = 0.5916443854`; correct factor
`s_m = w_qn_nm/L = 0.583/0.5916443854 = 0.9853892210`, not the six-leg `0.9801116`. The
six-leg factor does not close — it flips the residual (+0.008644 → -0.003122). The rescale
is exact because `phi_mcapex_dom = (1-omega_m_imp)*m_ib` is an expression (`:1721`), so it
scales homogeneously with `m_ib`.

**Action [RESOLVED 2026-08-02 — verify, do not re-derive]:** adopted in SPEC_A as revised
(this memo was written 20:53, SPEC_A's math-review revision landed 21:04): SPEC_A/PATCH_A
carry the eight-leg `s_m = 0.985389220995` throughout, and all 13 derived literals were
machine-verified as raw × eight-leg s_m (S′ rel resid 1.1e-13). LANDED 2026-08-03: checker
8/8 PASS, S = 0.583 exact. The paragraph below is the historical review finding that forced
that revision, kept for the record.
**Original action (historical):** workstream A's `s_m` must be **0.9853892210**, and every
derived `m_i`/`o_d_i` literal in `SPEC_A_closure.md` §4 (E2-E8) that used the six-leg
`0.9801116` needs re-arithmetic before that patch is applied. `m_x_new = 0.3387846973`
above supersedes `SPEC_A_closure.md`'s figure for `m_x`.

## 4. Why the committed 0.1125 differs from the first-round number

The disclosed derivation (`research/MODEL_HISTORY_AND_FINDINGS.md:238`) was computed on a
2026-06 input vintage: `kappa_xq = w_x*m_x*(1-w_x_res)*beta_x/w_qn_nm =
0.25*0.379963*0.487*1.0/0.6043 = 0.076553`, then lifted to a GE fixed point 0.1125 by a
two-point solve on an end-of-horizon drift residual (kappa=0 → +0.0463; kappa=0.0766 →
+0.0148; gain -0.4115/unit). Three inputs have drifted since [stated, current vs quoted
derivation]:

1. `m_x` 0.379963 → 0.343808 (io_bridge re-pin);
2. `w_qn_nm` 0.6043 → 0.583;
3. non-resource share 0.487 = (1-w_x_res) → 0.387 = (1-w_x_res-w_x_ag): the F8 agriculture
   carve-out (2026-07-04, `au_pac.mod:3247-3252`) removed the ag slice from `ln_x_eq`'s
   `ln_wdr` loading, and `kappa_xq` was never rebased for it.

Re-running the disclosed recipe on today's inputs: first-round 0.0562220 (post-rescale, §3);
scaled by the OLD GE multiplier (0.1125/0.076553 = 1.4696) → ≈0.0826 [computed]. The
exact-fixed-point form on the stale 2026-06 induced-demand offset `D=0.1928` gives ≈0.0840
— these differ ~1.7% because the multiplicative form silently bakes in the old `w_qn_nm`
(see §5). **Neither 0.0826 nor 0.0840 is a target** — the GE gain is vintage-dependent (it
runs through `ib_hat`'s anchor, which moved to the capital-inclusive `ln_QN_nm_cyc` on
2026-08-01, through the 2026-08-02 gap-identity re-point, and through the capital-into-
potential loop of §6 item 5) and must be re-measured, not reused.

**An unexamined third candidate: marginal vs average VA content.** The demand leg uses
`m_x = 0.343808` (`:1606`, "market VA content of TOTAL exports, resource + ag EXCLUDED"), an
average over the export bundle, while an `eps_wdr` increment is purely non-resource/non-ag,
whose content is `m_xnr = 0.533312` (`:1607` — declared and assigned but **referenced by no
equation** in the .mod, model_facts-confirmed live this session: "1 further live-code
line," which resolves to its own declaration comment, not a reader). On `m_xnr` the first
round would be `0.25*0.533312*0.387/0.583 = 0.08850` [computed], close to the committed
0.1125 before any GE multiplier. This does not by itself justify 0.1125 — the demand side of
`dln_Q_nm_dem` really does load `m_x`, so internal model-consistency and consistency-with-
the-data-marginal are separate questions — but it must be adjudicated before the wedge is
attributed wholly to vintage drift + GE gain. `m_xnr` being live-but-unreferenced is a
side-finding worth a `find_dead_names.py` check (hand-verify survivors per doctrine).

## 5. The exact fixed-point form (why a multiplicative constant is the wrong repair)

The disclosed GE correction is exactly `kappa* = A/(w_qn_nm - D)`, `A = w_x*m_x*
(1-w_x_res-w_x_ag)*beta_x`, `D` = induced demand per unit of potential (measured). A
multiplicative form `kappa* = MU * A/w_qn_nm` with frozen `MU = w_qn_nm/(w_qn_nm-D)` looks
equivalent on one vintage but is not: `MU` is itself a function of `w_qn_nm`, so freezing it
silently decouples from exactly the input the repair is meant to track. Verified on the
2026-06 vintage: disclosed gain -0.4115 = -(w_qn_nm-D) with `w_qn_nm=0.6043` ⇒ `D=0.1928`;
`kappa* = 0.0462656/0.4115 = 0.11243 ≈ 0.1125`; `MU = 0.6043/0.4115 = 1.4685 ≈ 1.4696`. On
today's inputs the two forms already differ ~1.7% (MU-form ≈0.0826 vs D-form ≈0.0840, both
at stale `D`). **The D-form is the one that stays exact under weight re-pins with `D` held
fixed**; it is the form carried into the prepared patch (`PATCH_C_kappa_xq.md`).

## 6. What the first-round algebra misses — why a stress gate, not algebra, must arbitrate

The §2 condition is exogenous-export-demand accounting only. It omits, at minimum:

1. **The `gamma_x*(s_bar/100+s_gap)` leg of `ln_x_eq`** (`:3265`): `eps_wdr` moves domestic
   activity → inflation → policy → `pv_i_uip` → `s_gap` (`:3150`/`:3156`), so realised export
   demand deviates from the pure `beta_x*ln_wdr` leg by an endogenous RER response.
2. **The resource leg `w_x_res*ln_QN_m`** (`:3265`): first-round algebra assumes the
   resource export slice is invariant to world demand; `ln_QN_m` is endogenous and can
   respond at long horizons.
3. **Income second-rounds through potential-anchored demand targets** — `ib_hat` (anchored
   to `ln_QN_nm_cyc` since 2026-08-01), `c_hat` (permanent income), `g_hat`, all read
   potential, inducing further demand that potential must in turn cover. This is the
   mechanism the original derivation identified as raising the cointegrating value; its gain
   (1.47× on the 2026-06 vintage) is a measured GE object, not closed-form.
4. **`theta_dem`'s error-correction.** `theta_dem*yhat_nm_dem(-1)` (`:3486`; `theta_dem=0.05`
   at `:1545`) bleeds any residual wedge out of the gap over time, so the *end-of-horizon
   level* of `yhat_nm_dem` is uninformative about `kappa_xq` — it is forced to zero for ANY
   value (see §7) — and the mismatch shows up only in the transition path.
5. **The capital-into-potential loop.** `dln_y_star_nm` reads ACTUAL capital
   `alpha_nm*dln_k_nm` (`:2584`) and `ln_QN_nm` reads `ln_K_nm` (`:2672`), while `ib_hat` is
   anchored on `ln_QN_nm_cyc` (`:2238`) — so `kappa_xq` → potential → `ib_hat` → K →
   potential is a second amplification loop, distinct from item 3's demand second-rounds. It
   is inside the measured GE gain `D` and is why `D` must be re-measured whenever the `ib`
   anchor moves (as it did 2026-08-01).

## 7. The arbiter: why end-of-horizon level is degenerate, and what to use instead

`eps_wdr` is iid into `dln_wdr` (`:3235`), so a one-off `eps_wdr` is a permanent `ln_wdr`
LEVEL shift. At the new steady state every growth-deviation leg of `:3486` is zero and
`dln_ib_m = 0` (`:2538`), so `dln_Q_nm_dem = w_qn_nm*g_qnm - theta_dem*ȳ`; since
`ln_Q_nm_dem` must grow at `w_qn_nm*g_qnm` to keep pace with `w_qn_nm*ln_QN_nm` (`:3498`,
`kappa_mqc=0`), the end-of-horizon gap is `ȳ = 0` **exactly, for any `kappa_xq`** — a
two-point solve on that metric is unidentified. (The 2026-06 solve pre-dates `theta_dem`:
`MODEL_HISTORY_AND_FINDINGS.md` records `ln_Q_nm_dem` was then "a FREE accumulator, no EC
to potential," and its kappa=0 residual +0.0463 reproduces exactly the no-EC accounting
content `w_x*m_x*(1-w_x_res)*beta_x = 0.25*0.379963*0.487 = 0.04626`.)

The well-posed metric is the **CUMULATIVE gap**. Integrating `:3486` over the path:
`theta_dem·Σ_t yhat_nm_dem(t) = Σ_t(demand legs) - w_qn_nm·Δ∞ln_QN_nm`, so a closing
`kappa_xq` operationally means

```
Σ_{t=0..H} yhat_nm_dem(t) = 0   under a permanent eps_wdr shock, H = 200
```

monotone-decreasing in `kappa_xq` — a well-posed two-point solve. `kappa_xq` is zero under
every shock except `eps_wdr` and `eps_gprod` (`dln_wdr = g_world + eps_wdr + eps_gprod`,
`:3235`; `eps_gprod` also hits `ln_lambdaN_LR`, `:2879`), so any gate must report an
`eps_gprod` row too — by linearity the `eps_wdr` calibration also closes the wdr component
of `eps_gprod`, but the row must be shown, not assumed.

**Gate status at time of writing:** `SPEC_B_stress_gate.md` (this folder) now exists and
specifies `dynare/gates/check_trend_consistency.m` (not yet run), which measures a closely
related but not identical object: it sets `theta_dem = theta_dem_nmk = 0` (removing the EC
entirely, "THETA0" config) and reads the settled mean level of `yhat_nm_dem` over Q180-200
under a permanent `eps_wdr`/`eps_gprod` shock (`SPEC_B_stress_gate.md` §7-§8, `KX|`/`TC|`
report lines). This is the same "kill the EC, expose the level wedge" logic used to explain
the reproducibility of the 2026-06 no-EC residual (§4 above), but it is a level-under-
theta_dem=0 read, not the literal `Σ_{t=0..200} yhat_nm_dem(t)=0` statistic under the live
`theta_dem=0.05` called for above. **Before using `check_trend_consistency`'s `KX|eps_wdr|`
rows to solve `<D_GE_XQ>`, confirm which of the two statistics workstream B's runner
actually reports on, and if it is the THETA0-level statistic, either (a) accept it as an
equivalent identification of the same fixed point (it removes the same theta_dem
degeneracy) with its own translation to `D`, or (b) extend the gate to also emit the
production-theta_dem cumulative sum.** This is not adjudicated in this memo.

## 8. Ruling requested for the register

No parameter value changes are proposed. The wedge (0.0562-0.0571 first-round vs 0.1125
committed) is [stated: vintage drift in three inputs, §4] + [inferred: a GE amplification
gain that must be re-measured on current-vintage anchors, §4/§6] + [open: the marginal-vs-
average `m_x` vs `m_xnr` question, §4] + [open: which of two arbiter statistics the
existing SPEC-B gate implements, §7]. Recommended register posture: **disclosed-and-
unidentified, no value change**, pending (i) workstream A's rescale correction (§3), (ii)
a `check_trend_consistency` run reporting the `eps_wdr`/`eps_gprod` KX rows, and (iii)
adjudication of which arbiter statistic those rows answer. The prepared patch
(`PATCH_C_kappa_xq.md`) converts `kappa_xq` from a free literal into a formula derived from
its own disclosed inputs plus one measured offset `D`, so it cannot again silently decouple
from `m_x`/`w_qn_nm`/`w_x_res`/`w_x_ag` vintage changes — but it is gated on the full
battery in that document and is NOT proposed for application in this workflow.

---

## Citation index

- `dynare/au_pac.mod`: `:1532` (kappa_xq assignment), `:1529` (beta_x), `:1545` (theta_dem),
  `:1597` (w_x), `:1606-1607` (m_x/m_xnr), `:1650` (w_qn_nm), `:1699-1700` (w_x_res/w_x_ag),
  `:1721-1722` (phi_mcapex_dom/w_ib_m), `:2238` (ib_hat anchor), `:2538` (dln_ib_m SS=0),
  `:2584` (dln_y_star_nm growth form), `:2662/:2672` (ln_wdr_dd / ln_QN_nm level form),
  `:2879` (ln_lambdaN_LR), `:3235` (dln_wdr = g_world+eps_wdr+eps_gprod), `:3247-3252` (F8 ag
  carve-out), `:3265` (ln_x_eq), `:3486` (dln_Q_nm_dem), `:3498` (yhat_nm_dem identity).
- `research/MODEL_HISTORY_AND_FINDINGS.md:237-239` — disclosed 2026-06 derivation.
- `research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md` §1.1, §4 (E2-E8) — closure factor
  this memo corrects (§3).
- `research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_B_stress_gate.md` §7-9 — the existing
  `check_trend_consistency` interface (§7 above).
- `research/open project issues.md` — zero occurrences of `kappa_xq` [assumed-absent, full
  sweep].

## Evidence discipline

Values: [stated] via `model_facts.py` against the FRESH object, independently re-verified
this session (§0 preamble). Equations: [stated], re-read from `dynare/au_pac.mod` this
session at the cited lines. §2-§5 arithmetic: [computed] from those stated values. Register
absence: [assumed-absent] per the cited sweep. §7's characterisation of
`check_trend_consistency`'s statistic: [stated] from `SPEC_B_stress_gate.md`'s own text, not
independently re-derived from the (unrun) script in this pass.
