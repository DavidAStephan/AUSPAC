# dd-twin §1.-84 — step (ii) proper: THE TWIN'S PROJECTION HAS A COMMON TREND

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81..§1.-84 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Session prompt `research/sessions_archive/NEXT_SESSION_dd_twin_step_ii_common_trend.md`; principal
instruction **"read and implement"**, read as the §1.-83 delegation continued
("implement what you recommend"). Every ruling below is **delegated-implemented,
disclosed as such, and one line to flip**. Decision rules pre-registered beside this
file (`DECISION_RULE.md`, `DECISION_RULE_step1.md`, `DECISION_RULE_step2.md`), each
written before its run and not edited after. Production untouched; R6 holds.

---

## 1. The window ruling (implemented, then SUPERSEDED the same session — both recorded)

The prompt's first item was the WDR window. Ruled `'half2'` (trailing-half drift,
derived in `twin_baseline` from its own per-series window — the probe's disclosed
2.775e-04 window impurity thereby removed) and measured: all four pre-registered
predictions PASS (inertness EXACTLY 0; derived rate 0.7712 vs the probe's 0.758;
d(Y_GAP) +0.0489 in band; the `'full'` sensitivity column reproduced the pre-ruling
numbers). The trend-ON baseline's solvability improved Q300 → Q400 on the window
alone.

**Then step 1 dissolved the window question.** Production's own device was READ
(`au_pac.mod:1194-1201`): every real drift is **IMPOSED** at `g_y`, **including
`g_world` (:1198)**, with history's faster world-trade growth riding `eps_wdr` shocks
(:2956) — §1.-82's `pcom` device. A window is a measured-history calibration; the BGP
restriction is theory, imposable per the coefficient policy with the imposition
disclosed. `'full'` and `'half2'` remain as sensitivity modes;
`trade_drift_probe` STAGE 3 is the standing sensitivity record (shipped 0.5245 vs
full 1.0920 %/q; under full: d(Y_GAP) +0.124, d(S_GAP) −17.3 — the whole pathology
returns with the window, which is the strongest evidence the ruling matters).

## 2. Step 1 — the carrier attribution, and the repair (`probes/ygap_carrier_probe.m`)

The twin's exogenous carry exactly TWO common-trend violators on the projection
(varexo list adjudicated one by one): `AU_WDR_L` (extrapolated ≫ g_y*) and
`AU_REST_DEM` (held FLAT — the offsetting violator; its share decays toward zero,
dragging actual below potential). Identity-anchored contribution table on the
(half2,flat) baseline, late window (adding-up control 3.2e-07 against a 5e-4 wall):

| contribution to d(Y_GAP) = +0.0489 %/q | %/q | class |
|---|---|---|
| `AU_X` (the WDR key) | **+0.1003** | carrier — **signature W fires** |
| `AU_M` | −0.0705 | follower (absorption index) |
| `AU_HH_COR` | +0.0130 | follower (permanent income) |
| `AU_G` | +0.0096 | follower (GDP key) |
| `AU_REST_DEM` | −0.0023 | carrier — **signature R fires** |
| ELS-keyed (IB_M/IB_NM/IH) | ≤0.001 each | already inherit potential (E does NOT fire) |

⚠ **A defect in my own pre-registration, recorded not re-scored**: the rule predicted
REST's drag at ≈−0.017 %/q using the LAUNCH share against a LATE-window measurement —
the §1.-81 launch-shares-vs-average-growth error, this time inside a *prediction*. By
the late window REST's share has decayed ~7×, hence −0.0023. The band was wide enough
that nothing turned on it.

**The changes** (each inert under trend=false, asserted EXACTLY 0): `opts.wdr_window`
gains `'bgp'` — `AU_WDR_L` extrapolated at g_y* = g_EFF(effreg) + g_LSUP, both already
derived in-function (the restriction is production's and cited; the rate is the twin's
own, never typed); `opts.rest_growth` `'bgp'` — `AU_REST_DEM` grown geometrically at
the same g_y* (a raw cvm level: `exp(g)`, not the log-linear TRENDS extrapolation).

**Measured under (bgp,bgp), and the pre-registered flip rule read TRUE:**

| trend-ON, late window | (half2,flat) | **(bgp,bgp) shipped** |
|---|---|---|
| d(AU_Y_GAP) %/q | +0.0489 | **+0.00019** |
| worst component growth differential vs GDP | 0.155 (`AU_X`) | **0.00153** (`AU_M`) |
| mean differential | 0.071 | 0.00063 |
| d(AU_S_GAP) %/q | −7.86 | **+0.067** |
| inflation acceleration %/q per q | +0.0051 | **+0.00006** |
| gY vs gYstar %/q | 0.571 / 0.522 | 0.5251 / 0.5249 |
| solves to | Q400 | Q400 |

**The twin's forward baseline is on a common trend for the first time** — gY, gYstar,
g(K) (0.5257), every target drift and both trade blocks all at ~0.5245-0.5251 %/q,
and the §1.-83 nominal spiral is defused by real-side coherence with the Phillips
wage leg UNTOUCHED (the standing trap honoured: the fix made Y_GAP mean-stable on the
projection; the NAIRU debt itself is unchanged, see §6). Trend-ON now matches the
trend-OFF stationary baseline's quality (worst differential 0.00153 vs 0.00117 %/q).

## 3. Step 2 — the I/K closure is PAID BY MEASUREMENT (`probes/ik_closure_probe.m`)

Pre-registered hypothesis: the twin's EXACT PIM self-closes at I/K = δ + g_lvl once
step 1 supplies a settled g — K → I/(g_lvl+δ) with no new equation. Measured, shipped
trend-ON: `(IB_M+IB_NM)/KB` = 0.018569 vs δ_k+g = 0.018659 (**−0.48%**), `IH/KH` =
0.012393 vs δ_h+g = 0.012439 (**−0.37%**), both settled; trend-OFF control lands on δ
alone (+0.08% / +1.4%). **Verdict: the exact PIM + the common trend ARE production's
closure; `au_pac.mod:2364` is NOT ported** (porting it would replace an exact identity
with its own log-linearisation — §1.-77's half-port lesson pointed the other way).
The §1.-77 named debt is closed.

⚠ The probe's FIRST run was VOID: I omitted the visible `/1000` bridge ($bn stocks,
$m flows) and the trend-OFF control caught the exact 1000× — the repo's own named
100×-class seam, caught by the control built to catch it. Recorded in the probe.

## 4. Step 3 — the finer `T_valid`, re-read and published, verdict horizon UNCHANGED

`tot_parking` now publishes a REPORT-ONLY fine-partition section (IB_M and IB_NM
separate): T_valid_fine vs coarse, every long-run wall re-read at both horizons, off
the same simulations as the shipped walls. What exits at the finer horizon is
mining's share completing a ~2× TRANSITION that then PARKS (§1.-82) — the [0.5×,2×]
band GRAZES a settled transition and reads it as baseline invalidity, which would
re-open the T2/T3 unavailability §1.-82 closed. **Stated, not adjudicated: a
transition-aware criterion is a wall redesign and is the principal's.** The shipped
verdict horizon is unchanged (PARITY 2 still ALL WALLS PASS), per §1.-82(17)'s
prohibition on moving every wall's horizon alongside other changes.

## 5. Step 4 — the PF re-run: the TERMINAL-CONDITION problem DISSOLVED, LEG C did not, and the prompt's conjecture is REFUTED

First PF run since §1.-82 (deliberately last, per the dependency order). LEG A/B pass
(relative residual 8.180e-13 against 1e-10; the three-iteration negative control fires
at 7.3e-04). Two findings, opposite directions:

* **The terminal-condition side is RESOLVED by the stationary baseline.** The hosts'
  trend-OFF target drifts are now ~0 (consumption g = 1.74e-04/q; `AU_IB_M` EXACTLY
  0 — the §1.-82 drift removal visible inside the PF harness), so PE* ≈ 0 and a
  constant terminal condition is now essentially CORRECT — §1.-81(6)'s "no constant
  terminal condition can be correct for this model" is **superseded on the trend-OFF
  baseline**. The fixed-point terminal machinery confirms rather than fights it.
* **LEG C barely moved and still fails**: 8.369e-03 (was 8.934e-03) against the 1e-3
  wall, with the SAME growing-from-Q5 profile — truncation of the slow-EC forward
  sums (`AU_G` ec = 0.0284 needs ~141 quarters), pure horizon arithmetic that no
  baseline repair could touch. **The session prompt's step-4 rationale — "the PF
  ladder's drift problem is exactly what steps 1–2 address" — is REFUTED BY
  MEASUREMENT and recorded, not re-scored.** The ladder: ρ = 0.2988 (geometric),
  extrapolated residual beyond T = 160 **1.379e-04 relative** (was 1.434e-04),
  monotonicity fails at the same mid rung (80→100) as §1.-81 → the restatement fails,
  the wall is NOT widened, token `PF PHASE-2 PROBE: FAIL`, and the forward numbers
  stay unusable for parity. Reference point unchanged: consumption −0.5260% @Q26
  backward vs −0.1963% @Q19 forward, ratio 0.373.
* **What the session DID change about the arithmetic**: §1.-81 noted "a parity
  exercise needs T ≈ 140 and `T_valid` = 168 — ~28 quarters of headroom". `T_valid`
  (coarse) is now **520**, so the required horizon is REACHABLE with ~370 quarters of
  headroom for the first time. Raising the probe's T (80/160 → e.g. 200/400) is the
  named next lever on LEG C, a staged change of its own — and the 80→100 monotonicity
  blip needs attribution before the ladder is trusted at longer horizons.

## 6. Controls restated (running count), and standing debts UNCHANGED

* `trade_drift_probe` C2 asserted REST's drift is exactly 0 — false BY DESIGN once
  `rest_growth='bgp'` shipped. RESTATED (eighth instance), not widened: C2a the
  still-flat `AU_YHAT_US` must drift EXACTLY 0 (the original extraction-arithmetic
  test on a subject whose premise holds); C2b REST's dlog must reproduce the wired g*
  to 1e-12 (measured 3.6e-15).
* The probe's STAGE-1 signature reads (B/C/D fire) are now ratios of ~1e-3 %/q
  numbers — the pathology they were built to attribute is gone; they are no longer
  economically meaningful and the probe's attribution role is complete.
* **Debts NOT paid by this session, named so the green numbers cannot hide them**:
  the NAIRU is not structural (§1.-76 — T6's slack divergence under a ToT shock is
  its live symptom, unchanged); the rate channels are too weak (§1.-79); the nominal
  LEVEL keeps its unit root (only the real-side coherence changed); the EH
  joint-expectation debt; `AU_COE` scale hygiene (§1.-81). The eff-regime tension
  (twin trend growth 0.525 vs production's g_y 0.75 — a comparator, disclosed) stands.
