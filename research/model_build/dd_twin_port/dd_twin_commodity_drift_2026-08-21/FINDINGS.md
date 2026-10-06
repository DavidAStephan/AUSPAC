# dd-twin §1.-82 — the commodity-price drift removed (ITEM 1, Option A): CONFIRMED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81 and this session uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Prompt: `research/sessions_archive/NEXT_SESSION_dd_twin_commodity_drift.md`. Decision rule pre-registered in
`DECISION_RULE.md` beside this file, written before the post-change run and not edited
after; the P0 baseline reports are archived under `p0_baseline/`. Production untouched
throughout: `au_pac.mod`, `dynare/` gates, pins and `model_object.json` READ, never
regenerated; R6 holds.

---

## The change (Option A, one change, measured)

`AU_PCOM_L` is now a **driftless random walk** — production's own `pcom_bar` form
(`au_pac.mod:2374`, "driftless RW; SS=0"). `au_pcom_drift` (a **significant** `dyn_ols`
estimate, +0.010012/q) is removed from the model and the estimation; the imposition
argument is written **beside the equation** in `blocks/mining.mod` per the prompt: the
claim is not that the in-sample drift is zero — Australia's terms of trade genuinely rose
over 1993–2011 — but that a relative price cannot grow without bound on a balanced growth
path, which is a THEORY TARGET under the coefficient policy (impose theory targets,
estimate speeds). The history is carried where production carries it: as permanent shocks
to a driftless trend (`eps_tot_perm` there, `res_AU_PCOM` here), which the inversion
already recovers. Option B (the `pcom_bar`/`pcom_gap` two-object port) was **not built**
and stays closed — see the rule's Option-B trigger below.

**P0 first**: the parity battery was re-run on the unchanged model (stamps 17:50) because
its reports were a session old. It reproduced the stale files' numbers exactly (T6
1.474e-02 fail, T4 1.141e-02 fail, T2/T3 UNAVAILABLE, cutover ALL PASS 46/56), so the
baseline stands. One correction against the rule as written: the rule's baseline table
listed T3 as "pass 0.994676" — the P0 record shows T2/T3 **UNAVAILABLE** (limits the Q168
baseline could not reach). The rule file is unedited per protocol; the Option-B trigger is
read over the walls actually passing/available at P0 (T1, T5a, T5b).

## Predictions vs outcomes

| prediction | outcome | verdict |
|---|---|---|
| P1 estimates + frozen `h_pac_mining_*` bit-identical, only `au_pcom_drift` gone | diff against archived report: **bit-identical**; gate WALL 5 passes | **HELD** |
| P2 target drift on trend-OFF projection ≤ 0.05 %/q (was 0.9961) | `AU_PCOM_L` projection growth **0.000e+00** (trend_probe); `AU_IB_M` g late **0.00000** | **HELD** |
| P3 differential sign flips, collapses both configs | OFF **+0.65651 → −0.00098**; ON **+0.69404 → −0.07252** | **HELD** |
| P4 finer `T_valid` off Q31; first-leaver no longer IB_M@Q32 | finer **Q59 OFF / Q73 ON**; coarse first-leaver now IB_M@**Q60** (transitional, see below) | **HELD** |
| P5 T1/T3 unaffected; **T6 still fails** | T1 passes; T2/T3 **become AVAILABLE for the first time and PASS**; **T4 and T6 now PASS** | **partly WRONG — favourable, attributed below** |
| P6 monetary legs and cutover signs unchanged | every sign leg identical; 46/56; magnitudes move only in the 3rd decimal (baseline nonlinearity, as registered) | **HELD** |
| P7 probe controls | REST_DEM exact 0; adding-up 1.647e-05 vs 5e-4 | **HELD** |

**Rule verdict: CONFIRMED — Option A ships.** No wall that passed or was available at P0
regressed; Option B's trigger did not fire and it stays closed.

## What the measurement showed

**(1) Under trend-OFF the twin now converges to a stationary point.** With no drift
anywhere (every exogenous frozen, residuals zero, PCOM flat), every block's growth
differential against GDP lands at **≤ 0.00117 %/q** by the late window (was up to 0.675),
GDP growth itself → 0.001 %/q, the baseline solves to **Q520** (was Q400), and both I/K
ratios **SETTLE** (business implied g 0.00001, dwelling 0.00009 — i.e. I/K → δ). The
trend-OFF "no BGP" pathology is gone because its only remaining drift source was the
commodity price. `bgp_probe`'s verdict-D signature still fires but now vacuously — the
"top three within 1.20×" are 0.001-sized numbers.

**(2) The mining share's Q32 ceiling breach is gone; what remains is a TRANSITION, not a
drift.** Mining's share now goes 0.0286 → 0.0615 @Q100 → settles 0.0576 — it crosses the
2× band edge at Q60 while the slow EC (0.0347) completes the adjustment history left
unfinished, and parks at 2.01× launch. Terminal share 0.0576 against 1.1117 before. The
first-leaver at Q60 is a band-edge graze, not the old explosion.

**(3) `tot_parking` reads `ALL WALLS PASS` for the first time in the twin's history, and
the honest read is in three parts.**
  * `T_valid` = **520** now exceeds `T_ec` = 346, so **T2 and T3 — UNAVAILABLE since
    §1.-77 — are evaluated for the first time**: mining parks (8.2e-09) and the long-run
    elasticity comes out **0.994900 vs the imposed 0.994900** (|diff| 5.4e-08). The
    block's defining property is now verified end to end.
  * **T6's pass does NOT pay the NAIRU debt.** The slack gap still diverges (−0.1320 pp
    at Q346 and still widening) — the defect §1.-79 attributed to the non-structural
    NAIRU is intact. The residual fell 1.474e-02 → **2.243e-03** (and slack −0.9240 →
    −0.1320 pp, both ~85%) because the shocked-minus-baseline difference is no longer
    read off a path where mining compounds at +1 %/q. This is §1.-77's lesson in the
    other direction: a wall can fail for a reason that has nothing to do with what it
    tests, and most of T6's excess over its wall was the degenerate baseline, not the
    NAIRU. The NAIRU debt stays open, now measured at 2.2e-03-under-the-wall size.
  * T4 (consumption inherits ToT through real labour income only) passes at 1.905e-03
    for the same reason.

**(4) Trend-ON improves and hands off to step (ii).** Worst differential 0.694 → **0.248**
(now `AU_M` +0.248 / `AU_X` +0.238 — the trade pair outgrowing domestic absorption), mean
0.262 → **0.114**, GDP-ON growth 1.008 → **0.779 %/q** (production's 0.750 for scale,
comparator only), solves Q240 → Q300, finer T_valid Q31 → **Q73**. Mining under ON sits at
−0.073 — no longer the binding block. **The step (ii) baton passes from mining to the
trade pair**, and the import-drift carrier is the same named, unresolved question §1.-81
left (its constant, relative-price component, or GN term — the I-O index is refuted as
the carrier).

**(5) A named-unresolved item is recontextualised, not closed.** §1.-81's "the dwelling
capital stock is shrinking" (IH/KH 0.0065 < δ_h 0.0072) was measured on the
drift-contaminated baseline; on the new stationary baseline IH/KH settles at 0.00727 ≈
δ_h (implied g +0.00009). Whether the shrinkage reappears on a trended baseline is for
step (ii) to re-read.

## Housekeeping

* PF/MCE joint variants regenerated (`build_joint_pf`, `build_joint_mce` — 10 hosts,
  β = 0.98) so the tracked generated models carry the new mining block; their stale
  gitignored compile dirs removed. **The PF probes were NOT re-run** — that is ITEM 3
  item 4, deliberately after ITEMs 1–2.
* `run_pilot.m`'s header and `dd_twin/README.md` updated where they asserted the
  tot_parking token is `WALL FAILURE` — a stale expected token would misjudge the next
  run (§1.-2's lesson applied to comments).

---

# ITEM 2 — the terminal-regime `g_prod`, measured both ways, PICKED NEITHER

Separate pass, run after ITEM 1 was adjudicated. Rule pre-registered in
`DECISION_RULE_item2.md`; probe `dd_twin/probes/eff_regime_probe.m`, report token
`EFF REGIME PROBE: MEASURED` (stamp 18:00). `twin_baseline` gains **`opts.eff_regime`**,
default **`'full'`** — the shipped behaviour is unchanged and the option is asserted INERT
when `opts.trend` is false (control C1: max|diff| exactly 0). Under `'terminal'` the
`AU_EFF_L` drift is the trailing constant-diff segment of the series' own history —
**derived, never typed** (its diff is a step function: 0.9146 → 0.2146 at 2002Q2 →
0.144188 at 2008Q3, COVID shifts returning exactly to it; the ≥8-bit-equal-diffs assertion
is control C2).

| | `'full'` (shipped) | `'terminal'` |
|---|---|---|
| `AU_EFF_L` drift used | 0.325785 %/q (crosses two breaks) | **0.144188 %/q** (post-2008Q3 regime) |
| GDP growth late, trend-ON | 0.77863 %/q | 0.63634 %/q |
| gap to production `g_y` = 0.75 | **+0.0286** | **−0.1137** |
| worst \|differential\| | 0.24797 (AU_M) | 0.37309 (AU_M) |
| mean \|differential\| | 0.11384 | 0.16964 |
| finer `T_valid` | Q73 | **Q183** |
| solves to | Q300 | Q300 |

Predictions Q1–Q3 held (rate exactly 0.144188; direction down; terminal clearly below
production). **The measurement sharpened the tension rather than resolving it, in a way
worth the principal's attention:** the terminal regime moves total trend growth AWAY from
production's calibration and WORSENS the growth differentials (slower GDP makes the trade
pair's excess growth relatively larger) — but it nearly TRIPLES the usable baseline
horizon (finer T_valid Q73 → Q183), because the whole projection drifts more slowly and
the shares breach their bands later. So "BGP-consistent regime choice" buys baseline
usability at the price of the production-growth match and larger measured imbalances.
**No default flipped; the choice is flagged for the principal** alongside the standing
step-(i) question of whether `opts.trend` itself should default true.

## Named, unresolved — carried forward

* **What carries the import drift** — unchanged, and now the binding step (ii) question
  (with exports' mirror +0.238 under trend-ON).
* **The NAIRU is not structural** — open; T6 passing does not close it (see (3)).
* **The rate channels are too weak** (§1.-79); the EH joint-expectation debt.
* **Why the trend-ON baseline solves shorter than trend-OFF** (Q300 vs Q520 now).
* The production-side `ib_hat` comment contradiction (`au_pac.mod:2489` vs `:2147`) —
  standing for the principal, untouched.
