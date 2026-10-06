# PRE-REGISTRATION — T9 TRANCHE 1: THE THREE DIVISIONAL REPORTING GAPS AND THEIR SUM

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->
<!-- twin at writing: endo 317 (aux 65) | exo 112 | param 680 | mod_sha1 4b72c8e435eb | REGIME=0.
     Written BEFORE any edit. Driver: research/sessions_archive/NEW_SESSION_PROMPT.md §C T9, tranche order
     item 1 (G13's reporting-only rows). §A delegation quoted at §0. -->

## §0 AUTHORITY

The §A delegation, verbatim as the driver carries it: *"commit and push then write a next
session prompt, can you make it a very long one, i want to go to bed so i wnt to setup a
very long series of stages that you can run (including implementing your recommendations
as we go without my review)"*. Fences unchanged: `dynare/` READ-ONLY; **`theta_dem`
LOCKED** (this tranche touches an equation family that READS `au_theta_dem` and does not
change it); the DEFECT ratchet at ZERO; no re-pin outside §A.3.

**T9 tranche rule** (driver §C): prereg → edit → FULL battery → sweep → commit, tranche
size ≤ ~6 equations, G13's reporting-only rows first, and *"each one still needs its twin
equation named and Check C's S2 to pass."*

## §1 THE TRANCHE — FOUR EQUATIONS, ONE BLOCK

| production | line | twin name | equation |
|---|---|---|---|
| `yhat_cst_rep` | `au_pac.mod:3165` | `AU_YHAT_CST_REP` | `s_div_cst*yhat_nm_dem + tilt_cst` |
| `yhat_gds_rep` | `:3167` | `AU_YHAT_GDS_REP` | `s_div_gds*yhat_nm_dem + tilt_gds` |
| `yhat_svc_rep` | `:3169` | `AU_YHAT_SVC_REP` | `s_div_svc*yhat_nm_dem + tilt_svc` |
| `yhat_sat_sum_rep` | `:3171` | `AU_YHAT_SAT_SUM_REP` | `yhat_cst_rep + yhat_gds_rep + yhat_svc_rep − yhat_nm_dem` |

All four are `REPORTING-ONLY`, `UNADJUDICATED`, and land in **`supply.mod`** beside the
`[E3]/[E4]/[E5]` tilt equations they read. Home chosen by the block=own-`.mod` rule
(trap 35): every read is **already declared in `supply.mod`** — `AU_TILT_CST/GDS/SVC`
(declared and defined there), `AU_YHAT_NM_DEM` (defined there), and the parameters
`au_s_div_cst/gds/svc` (ported and asserted there by the ITEM E port loop). **Nothing new
is declared beyond the four variables themselves.**

**Units [stated]:** FRACTION throughout, no bridge anywhere. `supply.mod`'s `[E]` header
already establishes the tilts are fraction/SS = 0 and `AU_YHAT_NM_DEM` is the fraction gap
the tilts subtract at `au_theta_dem*AU_YHAT_NM_DEM(-1)`. Production's rows are the same
class. **A `/100` anywhere in this tranche would be the error, not the fix** (trap 40).

## §2 WHAT IS *NOT* IN THE TRANCHE, AND WHY (scoping recorded so the next session does not re-derive it)

- **`ln_q_cst_rep` / `ln_q_gds_rep` / `ln_q_svc_rep` (`:3176-3180`) — BLOCKED, and the
  blocker is a NAME COLLISION worth recording.** They read `ln_QN_nm_cyc`, production's
  **non-mining** market capacity (`:2486`, cumulating `dln_y_star_nm − g_qnm`). The twin
  has `AU_QNM_CYC` — which is **NOT that object**: it is the **MINING** time-to-build
  capacity chain (`mining.mod:368`, `au_kappa_qk_m` on `AU_DLN_KM_*`), i.e. production's
  `ln_QN_m` family. ⭐ **In the twin, `QNM` (no underscore) means MINING and `QN_NM` means
  non-mining** — consistent across `AU_QNM_ABS` / `AU_G_QNM` / `AU_QN_NM_L`, but it reads
  like production's `nm` and is exactly the mis-port trap 42 warns about. Verified by
  reading both equations, not by name. `ln_QN_nm_cyc` has no twin counterpart; its own row
  is `UNADJUDICATED, blocker UPSTREAM:dln_y_star_nm`.
- **The nominal P·Q overlay** (`ln_YEN/XN/MN/CN/IBN/IHN/GN`, `:2908-2921`) — deferred to a
  later tranche as ONE family, because they share a **level-convention question** that must
  be answered once: production's `ln_m_level`/`ln_C`/`ln_IB` are trending log accumulators
  while the twin's `AU_M`/`AU_IB` are actual levels, so `log(AU_M)` and `ln_m_level` differ
  by a level constant. Landing them one at a time would answer it repeatedly and
  inconsistently. `ln_IBN` and `ln_MN` carry `blocker == NONE` and are still NOT taken here.
- **The external-balance family** (`tb_gap`, `inc_out_gap`, `nfa_gdp`, `ca_gap`,
  `gni_gap`) — genuinely absent from the twin (**no** `AU_TB_GAP` / `AU_INC_OUT_GAP` /
  `AU_NFA_GDP` in the compiled twin object); a coherent blocked cluster, not a tranche.
- **`ln_P` (`:2617`)** — its read `pQ_level` is adjudicated **SUBST** (twin `AU_PQ` is a
  CPI host where production's is a VA deflator), so writing `AU_P_L = AU_P_STAR_L + AU_PQ`
  would reproduce production's equation over a **different price index** and could only
  honestly be recorded `SUBST`, which adds nothing to COVERAGE. ⛔ **Not taken** — G13's
  own warning is that reporting-only rows are "the easiest place to inflate a number".

## §3 MECHANISM [stated]

`yhat_*_rep` re-splits the market demand-side output gap across production's three
statistical divisions: a proportional share `s_div_*` of the aggregate gap, plus that
division's `tilt_*`, which accumulates the composition of final demand (each demand
component `z` enters at `w_z·o_div_z·(dln z − g_z)`, net of the division's share of the
aggregate). They feed nothing — production's own liveness classification — so the tranche
adds four algebraic reporting identities over states the twin already carries and
**cannot** change any dynamic path. That is the whole reason G13 ranks them first.

## §4 PREDICTIONS

- **P1 — INERT.** Every dynamic path is unchanged: `diff_legs` **0 moves, 0 flips, 0
  verdict transitions** on 136 legs; the triple **0.0005 / 0.0072 / 0.0066** at the digits,
  all three walls pass; PILOT GATE ALL PASS; PARITY 1 TIER 1 PASS; TOTALGAP 99, INSIDE 12;
  sweep 13 PASS + A GREEN + W PASS (⚠ Check W will legitimately DRIFT if any frozen report
  moves — see §7). *Band: exact. This is the strongest claim in the prereg and the one that
  makes the tranche zero-risk if true.*
- **P2 — DIMS.** `endo 317 → 321`, `aux` unchanged at 65, `exo 112`, `param 680`
  unchanged (no new parameter). `mod_sha1` MOVES (a real edit). *Band: exact on the counts.*
- **P3 — COVERAGE.** Check C `COVERAGE 121 → 125` (`/377`, 32.1 % → 33.2 %),
  `UNADJUDICATED 139 → 135`. Check C S2 passes on all four new pin lines. *Band: exact.*
- **P4 — THE STRUCTURAL IDENTITY.** Because `au_s_div_cst + au_s_div_gds + au_s_div_svc =
  1` **exactly** (measured 1.000000000000, both models), `yhat_sat_sum_rep` reduces
  algebraically to `tilt_cst + tilt_gds + tilt_svc`. Prediction: on history,
  `max|AU_YHAT_SAT_SUM_REP − (AU_TILT_CST + AU_TILT_GDS + AU_TILT_SVC)| < 1e-12`.
  *This is control **T9-C1**.*
- **P5 — AND IT IS NOT ZERO, WHICH IS THE POINT.** Production's comment calls
  `yhat_sat_sum_rep` an *"adding-up trap: == 0"*. It is **not** zero, in production or in
  the twin, and `supply.m`'s existing E-C1/E-C1b controls already measured why: the
  `o_div` partition holds on the `ib` and `g` legs and FAILS on `c` (9.568e-02) and `x`
  (2.548e-01), because `dln_Q_nm_dem` carries sub-legs the tilts do not. Prediction:
  `std(AU_YHAT_SAT_SUM_REP)` on history is **> 1e-6**, i.e. the row carries content.
  *This is control **T9-C2**, and it is the control that must be able to FAIL: a row that
  is identically zero would be a vacuous port and would have to be adjudicated, not landed.*

## §5 CONTROLS

- **T9-C1 (must PASS, structural not counted — trap 19).** `max|AU_YHAT_SAT_SUM_REP −
  ΣAU_TILT_*| < 1e-12` on every evaluable date. It fails on a mistyped `s_div`, a dropped
  term, or a sign error, and it is an *identity consequence of the port*, not a threshold.
- **T9-C2 (must be able to FAIL, and its non-zero value is a measurement).**
  `std(AU_YHAT_SAT_SUM_REP) > 1e-6`. ⚠ Run-rule 20: the number is measured and printed
  BEFORE the assertion is trusted, and the block report prints the continuous value on PASS
  (trap 45/48) so the next marginal case is free.
- **T9-C3 (must PASS).** `max|Σ_div AU_YHAT_*_REP − AU_YHAT_NM_DEM − AU_YHAT_SAT_SUM_REP|`
  = 0 to machine precision — the definition itself, asserted so a later edit to one of the
  four cannot silently desynchronise them.
- **T9-C4 (the head control, Check H's class).** Each new row is ALGEBRAIC (no own lag), so
  it has no seed and no head artefact — unlike the tilts, which needed the `i0-1` seed.
  Asserted by construction: the histories are built by direct evaluation, not recursion,
  and the block report says so.

## §6 KILL CLAUSES

- **K1 — P1 fails.** Any leg moves in `diff_legs`, or any wall/token leaves its class ⇒
  **revert the whole tranche**. A reporting-only row that changes a dynamic path is not a
  reporting-only row, and the finding (which row, which path) is recorded in place of the
  landing.
- **K2 — T9-C1 fails.** The port is wrong. Fix within the tranche if the cause is a typo I
  can name from the diff; otherwise revert and record. ⛔ **No tolerance widening** — 1e-12
  is an identity, not a comparison.
- **K3 — T9-C2 fails** (the sum IS identically zero). Then the row is vacuous, the E-C1b
  reasoning in `supply.mod`'s `[E]` header is falsified, and **`yhat_sat_sum_rep` is NOT
  landed** — it is adjudicated and the finding is that production's partition closed.
  The other three still land.
- **K4 — COVERAGE moves by anything other than +4.** A different number means the pin
  lines are not doing what I think; stop and reconcile before committing (§1.-167(1)).

## §7 ACCEPTANCE

1. Block check on `supply` clean, then the **FULL battery** (`run_step.sh T9A`) with
   0 aborts, `.done` ABORT LINES read FIRST then MTIMES (trap 43).
2. P1–P5 scored; T9-C1/C3 PASS, T9-C2 measured and printed.
3. `diff_legs` against a snapshot taken BEFORE the edit (trap 3).
4. Sweep 13 PASS + A GREEN; **Check W**: if any frozen report moves content, the record is
   re-frozen **from the T9A set alone** with `--register=§1.-238` in the same commit
   (trap 54/55, §A.3).
5. Coherence probe: the triple unchanged, three walls pass.
6. Register entry in the same commit; commit + push.

## §8 WHAT THIS TRANCHE DOES NOT CLAIM

Four reporting rows are four reporting rows. COVERAGE 125/377 is **33.2 %**, the ceiling
is ≈ 49 % without the NM deflator (its `DATA:` blocker is EARNED and stands), and G10's
`DDFORM`-vs-`PORT` question — what *done* means — is the principal's and is untouched here.

---

# RESULTS — SCORED AGAINST §4, ON BATTERY `T9A` (2026-08-31)

`zsh dd_twin/run_step.sh T9A`, **0 aborts** (ABORT lines read first, then MTIMES — trap 43);
every token in its baseline class; supply block-checked before the battery was spent.

| | prediction | result |
|---|---|---|
| **P1** | INERT: every dynamic path unchanged | ⭐ **HELD.** `diff_legs` vs the pre-edit snapshot: **136 legs before, 136 after — no leg changed, verdict, peak quarter or value. IDENTICAL.** Triple **0.0005 / 0.0072 / 0.0066**, all three walls PASS. PILOT GATE ALL PASS; PARITY 1 TIER 1 STRUCTURAL PASS; PARITY 3 WALLS PASS; CUTOVER ALL WALLS PASS. `TOTALGAP` 99/99, `INSIDE` 12/12 |
| **P2** | `endo 317 → 321`, aux/exo/param unmoved | **HELD exactly.** `endo 321 (aux 65) \| exo 112 \| param 680`; `orig_endo 252 → 256`; `mod_sha1 4b72c8e435eb → bf693a5de431` |
| **P3** | `COVERAGE 121 → 125`, `UNADJUDICATED 139 → 135` | **HELD exactly.** Check C: `COVERAGE = 125/377 = 33.2 %`; `UNADJUDICATED 135`; S2 resolves all four new pin lines; NC1–NC4 all true |
| **P4** | T9-C1: the sum collapses to the tilt sum, `< 1e-12` | **HELD.** `max\|diff\| = 2.776e-17` — machine precision, seven orders inside the wall |
| **P5** | T9-C2: and it is **not** vacuously zero, `std > 1e-6` | **HELD, and this is the measurement.** `std(AU_YHAT_SAT_SUM_REP) = 2.077540e-02` — four orders above the floor |

**T9-C3** = `0.0e+00` exactly (the four rows internally consistent).
**T9-C4** holds by construction (algebraic rows, histories built by direct evaluation, no seed,
no head artefact; the block report says so).

## ⭐ WHAT THE TRANCHE MEASURED, BEYOND THE FOUR ROWS

**Production's `yhat_sat_sum_rep` comment — *"adding-up trap: == 0"* — is false as an
identity, and the twin can now say by how much.** T9-C1 establishes that because
`sum(au_s_div_*) = 1` exactly, the row collapses algebraically to `tilt_cst + tilt_gds +
tilt_svc`; `supply.m`'s pre-existing E-C1/E-C1b controls had already established that those
three do **not** sum to zero, because the `o_div` partition holds on the `ib` and `g` demand
legs and fails on `c` (9.568e-02) and `x` (2.548e-01). So the row is **the size of that
incompleteness**, and T9-C2 puts it at **2.0775e-02** in gap standard deviation. ⚠ It is
reporting-only in both models, so nothing depends on it — but a reader of production's comment
would have taken it for zero, and now the twin's own report says otherwise with a number.

## ⛔ THE NAME COLLISION, RECORDED BECAUSE IT ALMOST COST A MIS-PORT

`ln_q_{cst,gds,svc}_rep` (`:3176-3180`) were in the first draft of this tranche. They read
`ln_QN_nm_cyc`, production's **non-mining** market capacity, and the twin has `AU_QNM_CYC` —
which is the **MINING** time-to-build capacity chain (`mining.mod:368`, `au_kappa_qk_m` on the
`AU_DLN_KM_*` lag ladder), i.e. production's `ln_QN_m` family. In the twin, **`QNM` without an
underscore means MINING and `QN_NM` means non-mining** (`AU_QNM_ABS`, `AU_G_QNM` vs
`AU_QN_NM_L`), and the convention is consistent — but a production reader sees `nm`. Caught by
reading both equations rather than matching names (trap 42), before any code was written.
The three rows stay `UNADJUDICATED`; `ln_QN_nm_cyc` has no twin counterpart.

## GUARDS

Sweep after the battery: **13 PASS + A GREEN**, `X` 1 open (`beta_ct`, the G24 debt, by
design), `Z` FAIL(33) by design. **Check W** drifted on three frozen reports and the drift was
read before acting: `pf_phase0` (317→321, 252→256), `pf_phase2` (321→325 plus `AUX_*`
renumbering), `rb3a_probe` (359→363) — **the dimension count and nothing else; no verdict, no
wall, no economic quantity**. Record **re-frozen and re-sealed from the T9A set alone**
(trap 54) with `--register=§1.-238` carrying that reconciliation (trap 55); **Check W PASS**.
Prior freezes preserved at `a54ac065` / `e5f605cb` / `ca113981`.
