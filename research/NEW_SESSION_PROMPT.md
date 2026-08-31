# ⭐⭐⭐ NEXT SESSION — **THE REMAINING WORKFLOW TO A PRODUCTION-READY TWIN. THE §2A ROOT CAUSE IS FULLY DIAGNOSED AND NEEDS A RULING, NOT MORE DIAGNOSIS.**

> ⚠ **[superseded] PARTIALLY EXECUTED 2026-08-31 (register §1.-222 / §1.-223 — read those first).**
> DONE: §3A's narrowing (**production's `yhat_nm_dem` parks too** — `theta_dem = 0` compiled, and
> production's own committed `pf_phase0_results.mat` shows the gap at 37 % of peak @Q395 and
> RISING; `research/yhat_park_ruling_2026-08-31/`) + both stale probe reports stamped; §3B's two
> items MEASURED on the shipped projection (`probes/bgp_split_probe.m` — both LIVE:
> `g(AU_PROD_TR)` 0.0958 vs 0.175, `g(AU_QNM_CYC)` −0.382 %/q; both fixes are RULINGS, evidence
> in `bgp_audit_2026-08-31/FINDINGS_BGP_TRENDS.md`'s MEASUREMENT UPDATE); §3E's **guard U is
> GREEN** (per-vintage S1 pins — the checker's own named design — plus corrected live claims in
> README/S02/S11). REMAINING: the §2A ruling itself (A), the §3B ruling(s), §3C, §3D, W (blocked
> on C/D), §3F, and §4's exit criteria incl. the un-diagnosed teardown segfault.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 317 (aux 65) | orig_endo 252 | exo 109 | param 684 | repo-head: 3e1539ee | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THE GOAL, unchanged since 2026-08-31.** The principal ruled:
> *"First priority is a working twin, this is way more important than irf matching production,
> maybe production has errors!"* and *"we are porting the current production model literally but we
> can deviate if we find errors/discrepancies in the production code."*

⇒ **The target is a production-ready dd-form twin with a PF solver, ECB-BASE style.**
`TOTALGAP`, `DEFECT`, `INSIDE` and Check Z are **DIAGNOSTICS, NOT THE SCOREBOARD**. Do not chase a
leg miss. ⛔ Never re-pin a ratchet (G7) — disclose instead.

---

## §0 ⚠⚠ STATE — VERIFY EVERY LINE. ONE ITEM WAS IN FLIGHT AT HANDOVER.

| | value | how to re-verify |
|---|---|---|
| repo head | **`3e1539ee`**, pushed | `git log --oneline -1` |
| battery `RBA1` | ✅ **ADJUDICATED — 0 ABORTS, all structural walls pass** (§1.-221) | `dd_twin/RBA1.done` |
| tree | **DIRTY** — regenerated block reports from `RBA1` | `git status` |
| Check C | COVERAGE **121/377 = 32.1 %**; UNADJUDICATED 139; PORTABLE NOW 11 | `check_coverage.py` |
| ratchets | `TOTALGAP` 100 (pin 99), `INSIDE` 11 (pin 12), Check Z 39 — regressed, **DISCLOSED, not re-pinned** | `check_equivalence.py` |
| guards | `A`(new)/`B`/`C`/`D`/`F`/`H`/`L`/`R`/`S`/`T`/`V`/`Y` PASS · `X` 2 OPEN by design · `U`/`W` **FAIL** | the §6 sweep |
| PF walls | W1, W2, W3a/b/c PASS; W3d EXACT; **W3e FAILS on `AU_PQ`** | `pf_gates_twin_report.txt` |
| `tot_parking` | **T7 LEVEL WALL fails "by design until option B/C"** (§1.-103) | its report |

### ⭐ `RBA1` IS DONE — the RBA productivity imposition SHIPPED (§1.-221)
`eff_regime = 'rba'` (0.175 %/q = RBA's 0.7 %/yr) is the new default in `parity/twin_baseline.m`.
`g_y*` **0.5238 → 0.5497 %/q**; late GDP growth **0.4925 → 0.5162**. All five pre-registered
predictions scored in `research/rba_prod_2026-08-31/PREREG_RBA_PRODUCTIVITY.md`.

⛔⛔ **THE RESULT YOU MUST CARRY FORWARD: THE RATCHETS CANNOT SEE A BGP CHANGE.** `TOTALGAP`
100→100, `INSIDE` 11→11, Check Z 39→39 — while **115 of 136 legs moved in VALUE with 0 sign flips
and NOT ONE verdict changed.** They are DEVIATION-based and structurally insensitive to the
long-run trend rate. ⇒ **Never cite them to validate or refute a BGP change.** Judge a BGP change
on the projection's own growth rates and on the structural walls.

⭐ And the same fact **confirms §2A from the other end**: the parked gap barely moved
(`AU_YHAT_NM_DEM` ratio 1.277 → 1.276) under a real +0.0259 pp/q trend change, which is what §2A
predicted and is now tested rather than argued.

---

## §1 WHAT THIS SESSION LANDED — three commits, all pushed

1. **§1.-220 `a99d84f0`** — `theta_dem` RULED OUT + **Check A** (`dd_twin/aux/check_zero_lock.py`).
2. **`bc084050` / `5e1834ad`** — W3d7/W3d8/W3d9, the §2A diagnosis, closed end to end.
3. **`0b659fe7` / `3e1539ee`** — the BGP audit **and its correction** (I got a verdict wrong; see §4).
4. **§1.-221** — the RBA productivity imposition, battery `RBA1` adjudicated, 0 aborts.

---

## §2 ⭐⭐⭐ THE §2A ROOT CAUSE — DIAGNOSED, CLOSED, AND WAITING ON A RULING

**Do not re-diagnose this. The chain is measured end to end with controls at every step**
(`pf_gates_twin_report.txt` W3d7/W3d8/W3d9; `research/theta_dem_lock_2026-08-31/`):

```
demand parks    +1.539e-03  (VA units)      identity control 9.244e-16
  → AU_IB_NM    +2.973e-04
  → AU_KB_NM    +2.120e-04   pass-through 0.713 — THIS LINK WORKS
  → potential   +6.190e-05   = 4.0 % of the demand rise
```

**⭐ §1's "the deviation GROWS" is TRUE BUT CONVERGENT.** Flow decay 0.99076/q, half-life 74.7 q ⇒
the gap **PARKS at ≈1.70e-03** `[inferred]`, extrapolated past the T = 200 horizon. **The defect is
not a growth rate — it is a GAP PARKING NON-ZERO**, which is a permanent forcing on the employment
host, i.e. W3d6's exact standoff.

**⭐⭐⭐ WHY POTENTIAL CANNOT ABSORB IT — A SPECIFICATION, NOT A COEFFICIENT:**
1. the demand accelerator is in **DIFFERENCES** — `consumption_joint_pf.mod:1902`,
   `au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))` ⇒ **a PARKED gap has zero difference and calls forth
   EXACTLY ZERO investment**; and
2. the long-run capital anchor has **NO demand term** — `:1914`,
   `AU_Q_GAP = AU_ELS_L - AU_RKB_GAP*au_theta_kq/au_uc_k_ss - log(AU_KB_NM)` — while
   `dev(AU_ELS_L)` is **exactly 0.000e+00**.

⛔ **AND THE TWIN IS FAITHFUL. Both shapes are PRODUCTION'S OWN** — `au_pac.mod:2231` carries the
same differenced `b3_ib` accelerator and the same labour-anchored `lambda_kacc` leg. `[stated]`

### ➡ THE RULING THE PRINCIPAL OWES, and the ONE experiment that would narrow it
> **Does production's `yhat_nm_dem` also park after a permanent shock — and is production simply
> never asked, because nothing in its battery runs a 190-quarter permanent-shock deterministic
> solve?** `[unverified]`

- If **production parks too** ⇒ a **shared specification gap**; fixing the twin is a deliberate
  deviation (the prompt licences it) but it is a large call.
- If **production does not park** ⇒ something else in the twin differs and it is a **porting**
  question, not a design one.

⛔ **Production cannot be run from here** (`dynare/` READ-ONLY; an earlier session already recorded
that instrument as impossible). Narrowing it without a production run: **is production's
`yhat_nm_dem` COINTEGRATED with `w_qn_nm*ln_QN_nm` by construction, or only by the `g_qnm` trend
alignment?** The first closes it; the second does not.

⛔⛔ **THE OBVIOUS LEVER IS RULED OUT AND MECHANICALLY LOCKED.** `au_theta_dem` is production's
demand→potential error-correction and would force the gap closed. **§1.-220 forbids un-zeroing it
as a REMEDY** and **Check A** fails the build if it moves. The parked gap is exactly the symptom
`theta_dem` was invented to hide. A diagnostic run that sets it non-zero to MEASURE something is
allowed if reverted and never committed.

---

## §3 THE REMAINING WORKFLOW — in this order

### **A — THE §2A RULING.** §2. It is the one blocking item and nothing else in this list resolves it.
⭑ Two loose ends from §1.-221, both cheap: `perm_closure_probe_report.txt` and
`epsc_sign_probe_report.txt` are **six days stale and name `eff_regime terminal`, which is no longer
the default** — add them to `run_step.sh` or stamp them, before they mislead someone the way they
nearly misled me.

### **B — FINISH THE BGP RE-ANCHORING.** Two items, both measured, neither done.
`research/bgp_audit_2026-08-31/FINDINGS_BGP_TRENDS.md` is the evidence. **Read its CORRECTION
section before acting — the first verdict in that file is WITHDRAWN.**
1. ⚠ **`AU_NSTAR_L` +0.4733 %/q vs `g_pop` 0.35, and `AU_PROD_TR` +0.2657 vs `g_prod` 0.40 —
   EXACTLY OFFSETTING** (they sum to `AU_YSTAR_L` 0.7390). The *sum* is nearly right, the *split*
   is wrong by ±0.13 pp/q. **`AU_PROD_TR` feeds the price target** (`AU_PQ_O = au_pq_ulc*(log AU_W
   − AU_PROD_TR)`), so this biases the price target's trend **+0.134 pp/q upward, forever.**
   ⚠ `[inferred]`, **NOT measured**: that this contributes to the W3d3/W3d4 nominal chain. **Attribute
   it before asserting it.** These are dbase HISTORY objects — a different lever from `twin_baseline`'s
   projection, and the principal's RBA ruling was about the projection rate.
2. ⚠ **`AU_QNM_CYC` trends +0.2341 %/q where a CYCLICAL object should be SS = 0.** It enters the
   export target at `au_w_x_res = 0.5158`. This looks like a **plain defect, not a judgment** — but
   verify that before fixing it.
⭑ **Already done and NOT to be redone:** `wdr_window = 'bgp'` (the projection's `AU_WDR_L` at
`g_y* = g_EFF + g_LSUP`, production's restriction, cited) and `rest_growth = 'bgp'` were **already
shipped defaults** before this session. `au_g_world = 1.2994` is the **HISTORY de-drifting constant**
and ⛔ **MUST NOT be moved to 0.75 as a one-liner — measured, that makes `AU_QN_NM_L` 0.7549 → 0.8868
and the potential/demand wedge 28× WORSE.**

### **C — THE TWO PF EXHIBITS.** `pf_monetary_irf`'s DIRECTION leg (8 of 8 Tier-3 comparators
outside band) and `pf_e2_e3`'s stalled k-leg. ⭐ **Check W's FROZEN RECORD shows both once PASSED**,
so **diff live against `dd_twin/parity/frozen_parity_record/`** rather than reasoning from scratch.
⚠ That record is an OLDER model — ten PE states against today's six — so it is a lead, not a target.

### **D — `tot_parking`'s T7 LEVEL WALL.** *"Fails by design until option B/C"* (§1.-103).
**Needs a ruling before it can be worked**, and with W3e it is one of the two standing wall failures.

### **E — GUARDS `U` AND `W` BACK TO GREEN.** Both fail today and both are *tractable*:
- **`U`** — a parity-1 term-structure absence claim in live prose. Re-run the battery, then correct
  the claim, or mark it `[superseded]` **at the site**.
- **`W`** — the frozen-parity record disagrees with live on `tot_parking` (which is D) and
  `rb3a_probe_report.txt` is **missing entirely** (`live: (none)`). The second is likely just a
  regeneration.

### **F — PORTING, BACKGROUND ONLY.** COVERAGE 121/377. **Ceiling ≈ 49 % without a non-mining VA
deflator, and ABS does not publish one** (`data/estimate_ces_nm_deflator_retest.m` says so). 63 of
the 139 unadjudicated rows are reachable; the other 76 trace to that deflator.
⚠ `pi_ih`/`pi_m_ne`/`pi_m_e`/`pi_x` **all read `piQ` — one ruling settles four rows**; §1.-217(2).

---

## §4 ⛔ EXIT CRITERIA — what "production ready" MEANS. Do not declare it without these.
1. **Every structural wall passes** — W3e and `tot_parking` T7 are the two open ones. A wall is a
   correctness assertion; a comparator band is not (CLAUDE.md's test: does a gate script compute a
   pass/fail flag from it?).
2. **Every ratchet is at pin, or the principal has re-pinned it.** `TOTALGAP` 100 vs 99, `INSIDE` 11
   vs 12, Check Z 39. ⛔ **The agent never re-pins (G7).**
3. **Guards A–Z green**, or OPEN with a written, dated adjudication (`X`'s 2 are OPEN *by design*).
4. **The BGP is coherent** — §3B closed, and the twin's long-run path defensible against the RBA's
   own assumptions rather than against sample trends.
5. **`documentation/rdp/sections/S02_overview.tex` is current.** It **MUST be fixed in the same
   commit** as any step changing a variable, shock or parameter count. Current for **twelve+**
   consecutive steps — do not be the one who breaks it.
6. **Reproducibility.** ⚠ **MATLAB SEGFAULTS AT TEARDOWN on every `run_pf_gates_only` run** (exit
   137, "Segmentation violation", ~3 s AFTER the report is written; report complete each time,
   `try/catch` never fires, `ABORTED` count 0). **Flagged, NOT diagnosed.** A production model
   should not crash on exit — diagnose or explicitly accept it, in writing.

---

## §5 ⛔ TRAPS — everything in `DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§7 still holds. **NEW:**

22. ⭐⭐⭐ **A RATIO IS NOT A CONTRIBUTION.** W3d8's DWELLINGS leg has the largest ratio in the table
    (32.076) and is **2 % of the flow**. Rank by magnitude at the horizon, then read the ratio.
23. ⭐⭐⭐ **NAME THE OBJECT THE EQUATION ACTUALLY READS, THEN MEASURE IT.** I put `dev(log AU_IB)`
    beside `dev(log AU_KB_NM)` and drafted a **"50× broken accumulation chain"**. `AU_KB_NM`
    accumulates from **`AU_IB_NM`** (`supply.mod:464`), and `AU_IB` carries mining capex — exactly
    what a commodity shock moves most. Real pass-through **0.713**, not 0.02. **The claim was false
    and it was composition.** Same class as §1.-220's `pprod`-vs-`pval`.
24. ⭐⭐ **A DATE MISALIGNMENT INSIDE A DIAGNOSTIC IS INVISIBLE TO CHECK Y**, which scans
    `blocks/`, `data/`, `parity/`, `probes/`, `model/` — **not `gates/`**. W3d8's first run had
    `diff(dev(X))(k)` (period `k+1`) against a level regressor sliced `1:T-1` (period `k`).
    **The pre-registered kill clause caught it**: identity 4.163e-05, and the leg numbers were NOT
    read until it came back **2.695e-15**.
25. ⭐⭐⭐ **"EXIT CODE 0" FROM A DETACHED BATTERY MEANS THE WRAPPER FORKED, NOT THAT THE RUN
    FINISHED.** `nohup zsh run_step.sh &` reported completion in **90 seconds**; only
    `RBA1_pilot.log` existed and there was no `.done`. **Rule 1 is the only thing that caught it.**
    Wait with `until [ -f dd_twin/<TAG>.done ]; do sleep 20; done`.
26. ⚠ **MATLAB FORBIDS CHAINED INDEXING ON A CALL** — `num2cell(x){:}` is a *syntax error*, not a
    style point. Assign, then expand.
27. ⚠ **A HISTORY CONSTANT AND A PROJECTION RATE ARE DIFFERENT OBJECTS** (see §4 of this file). I
    conflated them and published a wrong verdict.
28. ⚠ **`pf_solve_fp` seeds the terminal PE from a prior solve** and converges to a *tolerance*, so a
    near-unit-root ratio moves between runs at identical configuration. **Read the SPLIT, not the
    third decimal.** ⭑ But note the W3d7 run reproduced every pre-existing number **bit-identically**.

---

## §6 THE SWEEP AND THE COMMANDS
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
matlab -batch "run('dd_twin/run_pilot.m')"     # PILOT ONLY, ~2 min — THE diagnostic
zsh dd_twin/run_step.sh <TAG>                  # the full battery                  ~20 min
matlab -batch "run('dd_twin/probes/run_pf_gates_only.m')"   # PF gates alone       ~1 min
python3 dd_twin/aux/diff_legs.py <before.csv>  # LEG VERDICTS, never totals
```

## §7 NON-NEGOTIABLES — unchanged
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing**, with
predictions, kill clauses and **a control shown to FAIL** — and **run a negative control's count
before writing it down**. **Record a kill as fully as a landing.** **Amend a mis-specified clause
the moment you find it, before the result.** **Honour the stopping rule you wrote.**
⛔ **`dynare/` is READ-ONLY.** ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **NO OBJECT SUBSTITUTED FOR A MISSING ONE** (§8). Inertness never justifies a refusal;
**IMPOSSIBILITY does, and so does a WALL — and a wall is not the porter's call.**
⛔ **The human commits.** Leave the tree dirty and report unless asked.
