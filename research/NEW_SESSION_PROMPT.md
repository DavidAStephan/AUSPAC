# ⭐⭐⭐ NEXT SESSION — **THE ROOT CAUSE IS FOUND AND NAMED. `AU_YHAT_NM_DEM` IS A GAP THAT IS NOT STATIONARY, AND EVERY REMAINING PF FAILURE HANGS OFF IT.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 317 (aux 65) | orig_endo 252 | exo 109 | param 684 | mod_sha1 e678586a6339 | repo-head: a64d86d9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THE GOAL CHANGED ON 2026-08-31 AND EVERYTHING BELOW FOLLOWS FROM IT.** The principal ruled:
> *"First priority is a working twin, this is way more important than irf matching production,
> maybe production has errors!"* and *"we are porting the current production model literally but we
> can deviate if we find errors/discrepancies in the production code."*

⇒ **The target is a production-ready dd-form twin with a PF solver, ECB-BASE style.**
`TOTALGAP`, `DEFECT`, `INSIDE` and Check Z are **DIAGNOSTICS, NOT THE SCOREBOARD**. Do not chase a
leg miss. ⛔ Still **never re-pin a ratchet** (G7) — disclose instead.

---

## §0 STATE — verify every line

| | value | how to re-verify |
|---|---|---|
| repo head | **`a64d86d9`**, pushed | `git log --oneline -1` |
| twin | `endo 317 (aux 65) \| orig_endo 252 \| exo 109 \| param 684`, `mod_sha1 e678586a6339` | `build_joint` count line |
| **PF battery** | ⭐ **0 ABORTS** (was 1 for the whole programme) | `run_pf_battery.m` |
| `PF PHASE-0` / `PF PHASE-2` | **PASS / PASS** | their reports |
| `pf_gates_twin` | **W1,W2,W3a,W3b,W3c PASS; W3d EXACT; NC1–3 FIRE; W3e FAILS on `AU_PQ`** | its report |
| `pf_monetary_irf` / `pf_e2_e3` | report on merit; DIRECTION leg fails / k-leg stalls | their reports |
| Check C | COVERAGE **121/377 = 32.1 %**; UNADJUDICATED 139; PORTABLE NOW 11 | `check_coverage.py` |
| ratchets | `TOTALGAP` **100** (pin 99), `INSIDE` **11** (pin 12), Check Z **39** — **regressed, DISCLOSED, not re-pinned** | `check_equivalence.py` |
| guards | `B/C/D/F/H/L/R/S/T/V` PASS; `X` 2 OPEN by design; `U`/`W` FAIL | the §5 sweep |
| tree | ⚠ **7 tracked files uncommitted** — the W3d2–W3d6 diagnostics in `pf_gates_twin.m` + regenerated reports | `git status` |

---

## §1 ⭐⭐⭐ THE FINDING — READ THIS BEFORE PLANNING ANYTHING

**Nine hypotheses died before this one landed.** The chain below is measured end to end, every link
in `pf_gates_twin_report.txt` (W3d2–W3d6, all REPORTED not walled):

```
AU_YHAT_NM_DEM  — a demand GAP whose deviation GROWS after a PERMANENT shock (1.277)
  → au_n_ygap_sr forcing on the employment host grows in lockstep (1.277)
  → the host sits in a STANDOFF: ECM pull +5.850e-05 vs gap push −5.851e-05
  → AU_N_LEVEL = log(AU_N) − AU_NSTAR_L diverges (6.440)
  → AU_U_GAP deviation grows (6.350)
  → au_w_slack drags wage growth ever harder
  → d(dlog AU_W) grows (2.979)
  → d(dAU_PQ_O) grows (1.459)  ⇒ THE MODEL IS NOT NOMINALLY NEUTRAL
  → PE_MCE_AU_PQ cannot revert ⇒ WALL W3e FAILS
```

⭐ **THE STANDOFF IS EXACT, AND IT IS THE PROOF.** The employment host is *not* failing to
error-correct — it is held at a displacement slaved to its forcing at
`au_n_ygap_sr/au_ecm_pac_n = 0.078710`. Check: `1.477e-03 × 0.078710 = 1.1625e-04` against a
**measured ECM error of 1.162e-04**. Four significant figures.

⭐ **AND THE CULPRIT WAS ALREADY DOCUMENTED.** `prices.mod` records, from M5 STEP E:
> *"The twin's `AU_YHAT_NM_DEM` **TRENDS −10.85 pp across the sample** where production's is
> stationary by construction, and this is a LEVEL leg."*

M5 STEP E **refused to repoint the price host onto it for exactly this reason** and the refusal was
right. The object was never fixed; it was routed around. It is now the root of every remaining PF
failure.

⛔ **WHAT IS EXONERATED, MEASURED NOT ARGUED** — do not re-open any of these:
`AU_NSTAR_L` (deviation **exactly 0.000e+00**, three windows — the supply block is neutral);
`AU_N_TARGET` (0.087, returns to baseline); `AU_PROD_TR` (0.221); `diff(log(AU_YER))` (0.153);
`PE_MCE_AU_N` (0.205); the D2 mining spillover (0.044); `AU_RW_L` (0.960 but **FLAT** — a constant
drag cannot cause growth); the `U_GAP↔LFP_GAP` loop (root **0.775**, stable); the terminal
condition (half-lives 0.9–5.7q); `au_omega_pibar` (28 % of the drift spread, **0 %** of W3e);
`au_emp_scale` (fixed at §1.-219 — a real defect, but not this one).

---

## §2 THE WORK — in this order

### **A — ⭐⭐⭐ MAKE `AU_YHAT_NM_DEM` STATIONARY. This is the whole job.**
`supply.mod:882`:
`AU_YHAT_NM_DEM = au_yhat_nmdem_const + AU_Q_NM_DEM_L − au_w_qn_nm*AU_QN_NM_L − au_kappa_mqc*AU_QNM_ABS + au_w_qn_nm*AU_EPS_Q`

It is a **difference of two trending levels** — realised demand minus potential — and nothing forces
them to share a trend. Production's is stationary **by construction**; the twin's is a residual
between two independently-built objects.
⭑ **START BY READING PRODUCTION'S :3156 AND ASKING WHY ITS VERSION CANNOT DRIFT.** The answer is
the specification, not a coefficient. ⚠ `au_kappa_mqc = 0`, so that leg is inert — do not be
distracted by it.
⛔ **This is IRF-moving and it touches a live object read by the price host, the employment host and
the belief core. ONE battery, never batched.**

### **B — the two remaining PF exhibits, now that they RUN**
`pf_monetary_irf`'s DIRECTION leg (8 of 8 Tier-3 comparators outside band) and `pf_e2_e3`'s stalled
k-leg. ⭐ **Check W's FROZEN RECORD shows both once PASSED** (`pf_e2_e3: ALL WALLS PASS`,
`pf_monetary_irf: TIER 1 STRUCTURAL WALLS PASS; 8 of 8`), so **diff live against
`dd_twin/parity/frozen_parity_record/`** rather than reasoning from scratch. ⚠ That record is an
OLDER model — ten PE states against today's six (wages/exports/imports/govt were re-specified as
ECMs at P58/P64/P66) — so it is a lead, not a target.

### **C — `tot_parking`'s T7 LEVEL WALL** — *"fails by design until option B/C"* (§1.-103).
**Needs a ruling before it can be worked**, and it is the last standing wall failure.

### **D — porting, as BACKGROUND work only**
COVERAGE 121/377. **Ceiling ≈ 49 % without a non-mining VA deflator, and ABS does not publish one** —
`data/estimate_ces_nm_deflator_retest.m` says so in as many words (industry GVA is chain-volume
only). 63 of the 139 unadjudicated rows are reachable; the other 76 trace to that deflator.
⚠ `pi_ih`/`pi_m_ne`/`pi_m_e`/`pi_x` all read `piQ` — **one ruling settles four rows**; see §1.-217(2).

---

## §3 ⛔ THE TRAPS — carried forward, plus what this session earned

Everything in `DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§7 still holds. **New:**

17. ⭐⭐⭐ **A CONSTANT DRIFT ERROR IS INVISIBLE TO A DRIFT-*SPREAD* TEST.** `AU_N` scored **0.00** on
    `pf_phase2`'s four-window spread while its target drifted at the wrong value forever. Four
    hypotheses died because every one of them tested for *non-constant* drift. **Test the LEVEL of
    a drift against its theory value, not just its stability.**
18. ⭐⭐⭐ **"A GATE REPORT IS NOT PROOF THE GATE RAN" — REALISED TWICE IN ONE DAY.** `ok12` reported
    failure exactly when its property held (`abs(Inf−Inf)=NaN`, `NaN==0` false); `pf_gates_twin.m`
    **had never parsed** and its two-day-stale report read *"nothing is adjudicated from this run"*,
    which parses as a soft verdict. **Neither was visible from the token block.** ⭑ Check report
    **mtimes** against the run, every time.
19. ⭐⭐ **ALGEBRA BEFORE A RUN.** Two hypotheses were killed in twenty seconds by computing a loop
    root (`0.85 + 0.5×(−0.15) = 0.775`) instead of spending ten minutes. **A stable system's
    deviation can only grow if its FORCING grows** — that single fact directed the last three steps.
20. ⚠ **`pf_gates_twin.m` IS A SCRIPT.** A local function there has its **own workspace** and cannot
    see `frep`; a diagnostic must be an inline loop. And MATLAB **doubles apostrophes** inside
    single-quoted strings — a Python `assert s.count(old)==1` catches the mismatch before writing.
21. ⚠ **`pf_solve_fp` SEEDS THE TERMINAL PE FROM A PRIOR SOLVE** and converges to a *tolerance*, so a
    near-unit-root state's reported ratio moves between runs at identical configuration
    (`PE_MCE_AU_PQ` 0.5802 ↔ 0.8436). **A symptom of the defect, not an independent one** — expect it
    to settle when §2A lands, and do not chase it before.

---

## §4 NON-NEGOTIABLES — unchanged
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing**, with
predictions, kill clauses and **a control shown to FAIL** — and **run a negative control's count
before writing it down**. **Record a kill as fully as a landing** — nine are recorded above and they
are why §1 is one line rather than a search. **Amend a mis-specified clause the moment you find it,
before the result.** **Honour the stopping rule you wrote.**
⛔ **`dynare/` is READ-ONLY.** ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **NO OBJECT SUBSTITUTED FOR A MISSING ONE** (§8). Inertness never justifies a refusal;
**IMPOSSIBILITY does, and so does a WALL — and a wall is not the porter's call.**
⭑ **`documentation/rdp/sections/S02_overview.tex` MUST BE FIXED IN THE SAME COMMIT** as any step
that changes a variable, shock or parameter count. Current for **twelve** consecutive steps.
