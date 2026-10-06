# DECISION RULE — PASS 35 (dd-twin driver STAGE 4: close or disclose `pf_gates_twin` W3e)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or run.** ⛔ **NOT EDITED AFTER THE RUN.** Stage 3 closed DONE at
§1.-127.

---

## §0 THE STATE, READ FROM THE SHIPPED REPORT

`WALL W3e` — *PE jumpers revert under the PERMANENT shock*, wall **5e-2** relative for hosts with
`ec >= 0.05`; slower hosts REPORTED, not walled. It is a **correctness** assertion on the twin's own
PF solution, not a parity comparison, and it has been **red throughout with no pass of its own**.

| host | ec | W3e ratio (permanent) | W2 ratio (transitory) | W3e verdict |
|---|---|---|---|---|
| AU_HH_COR | 0.1293 | 3.971e-02 | 6.347e-04 | true |
| AU_IB_M | 0.0347 | — (dust floor) | dust | REPORTED |
| AU_IB_NM | 0.0586 | 2.477e-02 | 1.018e-03 | true |
| AU_IH | 0.0790 | 2.666e-02 | 7.592e-04 | true |
| AU_N | 0.0717 | 6.029e-03 | 2.405e-03 | true |
| **AU_PQ** | 0.0491 | **8.147e-02** | 3.041e-03 | REPORTED (ec < 0.05) |
| **AU_W** | 0.0662 | **8.819e-02** | 3.910e-03 | **false** |
| AU_X | 0.0476 | 3.386e-02 | 4.013e-03 | REPORTED (ec < 0.05) |
| AU_M | 0.0639 | 5.600e-03 | 8.866e-03 | true |
| AU_G | 0.0284 | 1.972e-02 | 2.040e-03 | REPORTED (ec < 0.05) |

⚠⚠ **A HORIZON CONFOUND WAS SUSPECTED AND THE CODE REFUTED IT.** W2's header reads *"production
walls jumpers @Q395/T400; same late-window construction here"*, which I first read as W2 and W3e
being measured at different horizons — that would have made the transitory-vs-permanent comparison
worthless. `gates/pf_gates_twin.m` is unambiguous: **`T = 200` and `Wrev = 186:190` are shared by
both**, and the sentence describes *production's* construction. ⭑ The usual lesson runs the other
way (prose goes stale); here the prose was fine and **I misread it** — which is the same remedy:
**read the code, not the summary.**

⚠⚠ **AND THE `ec >= 0.05` EXEMPTION IS DOING LOAD-BEARING WORK THAT THE TOKEN HIDES.** `AU_PQ` sits
at **ec = 0.0491**, exempted by **0.0009**, and its ratio **8.147e-02** is the **second worst in the
table** and well outside the 5e-2 band. **The honest count of hosts outside the band is TWO, not
one.** ⛔ **The cut is NOT changed** — that would be re-scoping a wall (driver §0 non-negotiable 1).
It is **reported**.

## §1 THE HYPOTHESIS, AND WHY THE OBVIOUS EVIDENCE IS NOT ENOUGH

The driver's expectation: *"W3e is D3 surfacing in a reversion test"* — **D3**, the disclosed
**nominal-level unit root** (wages homogeneous in prices, prices in wages, nothing pinning the
nominal level).

**Suggestive**: the two hosts outside the band are **exactly the twin's two nominal-level hosts**
(`AU_W`, `AU_PQ`); the other **eight are real quantities and all eight are inside**; and the ratio
is **not ordered by `ec`** (`AU_HH_COR` has the largest `ec` and a mid ratio; `AU_N`'s `ec` exceeds
`AU_W`'s with a ratio 15x smaller).

⚠⚠⚠ **BUT "THE TWO NOMINAL HOSTS ARE THE TOP TWO OF TEN" IS WEAK EVIDENCE AND I AM NOT BUILDING A
VERDICT ON IT.** Two named hosts occupying the top two slots by chance is ~1/45 ≈ **2.2 %** — 
suggestive, not proof. **And a second candidate reading is not excluded by it**: the transitory→
permanent *degradation factor* is **not** distinctively nominal (`AU_HH_COR` degrades **62.6x**,
worse than `AU_W`'s 22.6x or `AU_PQ`'s 26.8x), so "the nominal hosts degrade specially" is
**already refuted**. What is distinctive is only the **absolute level** of the permanent-shock ratio.

## §2 THE DECISIVE TEST — on LEVELS, where D3 actually lives

D3 is a statement about the **nominal level**, so test it there rather than on the jumpers.
Under **the same permanent +10 % commodity shock W3 uses**, form the shock-differenced quarterly
growth rate `g_X(t) = Δ log X_t` and read it at **Q190**, where `W3b` already certifies the **shock
itself has parked flat** (`|d(Q190) − d(Q100)| = 0.000e+00`), so any residual drift is the model's.

**D3 predicts, and each is falsifiable:**
* **(T1)** `|g|` at Q190 is **materially nonzero** for `AU_W` and `AU_PQ` — the nominal levels are
  still drifting.
* **(T2)** Those two drifts are **approximately EQUAL** — a *common* nominal drift is what
  "homogeneous in each other" means.
* **(T3)** The **real wage** `log(AU_W) − log(AU_PQ)` has **settled**: `|g|` at Q190 orders of
  magnitude below (T1). The ratio is pinned even though the level is not.
* **(T4)** The **real hosts have settled**: `|g|` at Q190 small for `AU_HH_COR`, `AU_IH`, `AU_N`, …

**If (T1)–(T4) hold, D3 is MEASURED, not inferred, and it mechanically explains W3e**: a PE jumper
is a discounted forward sum, so a host whose level is still drifting at Q190 cannot have a settled
jumper there.

**If they fail, the attribution is UNPROVEN** and Stage 4 exits saying exactly that — W3e red with
an **incomplete** attribution — rather than asserting a tidy story.

## §3 PREDICTIONS

* **P-1** (T1) holds: `|g|` at Q190 exceeds **1e-6** (log units/quarter) for both `AU_W` and `AU_PQ`.
* **P-2** (T2) holds: the two drifts agree to within a factor of **2**.
* **P-3** (T3) holds: the real wage's `|g|` at Q190 is at least **10x** below the smaller of the two
  nominal drifts.
* **P-4** (T4) holds: every real host's `|g|` at Q190 is below the smaller nominal drift.
* **P-5** W3e stays **FALSE** and no wall, cut or tolerance is touched.
* ⭑ **P-6 — WITHHELD DELIBERATELY.** I am **not** predicting whether the nominal drift is a
  *constant* rate (a pure level indeterminacy, benign) or an *accelerating* one (a genuine
  instability, which would be far worse and would not ship disclosed). The probe reports
  `g(Q100)` beside `g(Q190)` so the two are distinguishable, and I do not know which it is.
  ⚠ **If it accelerates, the DISCLOSED verdict is NOT available** and Stage 4 must report a
  correctness problem rather than a documented limitation.

## §4 KILL CLAUSES

* **K1** The probe's permanent-shock solve does not reach the 1e-10 correctness wall → the
  measurement is VOID; no attribution is taken from it.
* **K2** The probe does not reproduce W3e's own published ratios for `AU_W` and `AU_PQ` to 3
  significant figures → it is not measuring the shipped object (§1.-122's lesson: a probe that
  reproduces the CALL but not the SEED measures nothing) → VOID.
* **K3** Any of the eleven battery tokens moves → **S-1**: revert, halt, report.
* **K4** Check T/U/V/W/X goes red → revert, halt, report.
* **K5** Writes confined to `dd_twin/probes/`, `research/dd_twin_finish_2026-08-23/`, the three
  record files, and `dd_twin/*.log`.
* **K6** A "finding" already disclosed is downgraded to a re-statement and said to be one. ⚠ D3 is
  **already a named, disclosed debt** — so the *finding* here can only be **the measurement**, never
  D3's existence.
* **K7** No typed absolute tolerance on an unmeasured floor. ⚠ P-1's `1e-6` is a **prediction
  band**, not a wall: nothing passes or fails on it, and the measured values are printed.

## §5 MAY / MAY NOT

**MAY**: create `dd_twin/probes/w3e_probe.m` + runner + report; write under
`research/dd_twin_finish_2026-08-23/`; update the three record files.

**MAY NOT**: ⛔ **widen, re-scope or delete W3e, its 5e-2 wall, or its `ec >= 0.05` cut** — the
driver's non-negotiable 1, and the whole reason this stage exists; touch production,
`dd_twin/model/`, `dd_twin/blocks/`, `dd_twin/gates/`, `dd_twin/parity/`, any tolerance or default;
fix D3; commit, push, branch or stash.
