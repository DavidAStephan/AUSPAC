# ⭐⭐⭐ THE LADDER, CONTINUED — THE ONE-HOP FRONTIER IS **CLOSED**, SO THIS SESSION STOPS PORTING ROWS AND STARTS **BUILDING OBJECTS**. IT RUNS **T16 (`pv_yh` / STAGE 8a — the highest-value object in the model, and it pays the G24 debt at the same time)**, **T17 (the NLS inference step, which is the only thing standing between S9 and R2)** AND **T18 (`e_level`, if the first two seal early)**. THE §A DELEGATION CARRIES FORWARD VERBATIM, EXTENDED BY THE PRINCIPAL'S NEW INSTRUCTION.

<!-- repo-head: f1c91d27 + this driver (tree CLEAN, pushed) | twin: endo 329 (aux 65) |
     exo 115 | param 686 | mod_sha1 c46eba2835d6 | REGIME=0 | COVERAGE 133/377 = 35.3 %
     written: 2026-09-01. -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

---

## §A THE STANDING AUTHORIZATIONS

**The delegation (the principal, 2026-08-31), verbatim:** *"commit and push then write a next
session prompt, can you make it a very long one, i want to go to bed so i wnt to setup a very
long series of stages that you can run (including implementing your recommendations as we go
without my review)"* — licensing, for this ladder's stages: (1) implementing the agent's own
recommendations with prereg + alternatives + kills recorded; (2) commit+push per LANDED stage
on the green state, register entry in the same commit, never force; (3) wall re-arms at
measured×3 and reconciled ratchet re-pins, each disclosed.

**The second instruction (2026-08-31):** *"Also: S9 is OPEN — run R1 (the re-estimation
decision table) first, before T9."* — **CONSUMED** (§1.-237).

**⭐ The third instruction (the principal, 2026-09-01), which is why this driver exists:**
*"write a new session prompt.md to keep working on the remaining workflow, implement your
recommendations from the last session"* — so **T16, T17 and T18 below are authorized as
stages**, because they are exactly what §1.-242's packet and the previous driver recommended.
⚠ **What it does NOT do, stated so it is checkable:** two of last session's recommendations
were *"put this to the principal"* — **G10's word** and **S9's re-estimation pick**.
"Implement your recommendations" on those means *put them in the packet*, which §D does. It
does **not** license upgrading G10 or moving a ported speed against §1.-136. Those need one
line from the principal and nothing else.

**The fences (unchanged, all held through six landed stages):** `dynare/` READ-ONLY;
`theta_dem` LOCKED; the DEFECT ratchet at ZERO; K6's frozen registry; the SEALED record moves
only as a register decision with `--register=` from ONE battery set (traps 54/55); the ULC
menu + W3e floor stay NOT TAKEN; closed items closed; never tune into a comparator band.
**G10 remains PROVISIONAL** (§1.-234) — DO NOT upgrade it yourself.

⚠ **If the principal has replied since, their message OUTRANKS this driver — re-plan from it.**

⭐ **A lesson from last session, recorded at §1.-241 and worth re-reading before you defer
anything:** an agent deferral is not a principal deferral. I scoped the government-deflator
cascade, deferred it "for the principal's eye", then checked whether any §A fence actually
covered it — none did — and landed it the same night. **Before holding work back, name the
fence. If you cannot name one, do the work.**

---

## §B THE PROTOCOL

Verify §0 line by line before anything else. One stage at a time, one MATLAB at a time,
batteries in the background with a poll on the `.done` token (**ABORT lines first, then
MTIMES** — trap 43).

⭐⭐ **BLOCK-CHECK BEFORE YOU SPEND A BATTERY.** Last session that caught four separate
defects at two minutes each where a battery would have cost twenty: a guard that refused a
whole row (`supply.m` L2-C1 on `dln_k_nm`), a control mis-coded as `== 0`, a `sprintf`-eaten
regex, and a missing parameter declaration. **This is the single highest-return habit in the
workflow.**

Model/data edits get a **prereg FIRST**: mechanism `[stated]`, predictions with bands, kill
clauses, a control that must **FIRE**, and the §A quote. Measurement stages get findings
memos. Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline` ⇒ FULL battery +
coherence probe + `diff_legs` against a snapshot taken **BEFORE** the edit + the 15-guard
sweep.

**Preserve at every commit:** PILOT ALL PASS; PF 0 aborts; walls **0.013 / 0.022 / 0.020**
PASS; **TOTALGAP 99 / INSIDE 12** at pin; sweep **13 PASS + A GREEN + W PASS** (a content
move in a frozen report ⇒ **read what moved**, then re-freeze from that battery's own full
set with `--register=` in the same commit); Z ≤ 33 all-adjudicated; **X = 1** (`beta_ct`).
Blocked ⇒ record G14-style and move on.

**STOP the ladder** (write `STOP_REPORT.md`, commit, end) on: a wall FAIL; a pin move outside
§A; unpredicted sign flips or verdict transitions; PILOT bit-identity broken; a NEW PF abort
that resists one attribution pass.

**At budget end:** rewrite this driver, update MEMORY, commit + push.

---

## §0 STATE AT HANDOVER — verify every line

| | value | re-verify |
|---|---|---|
| head | `f1c91d27`, tree CLEAN, pushed. Last session: `8c33b917` (§1.-237 R1) · `bef03305` (§1.-238 T9 tr.1 + T10) · `9938416c` (§1.-239 T9 tr.2) · `96da3740` (§1.-240 blocker structure) · `cd809189` (§1.-241 T13) · `1b9e61e7` (§1.-242 T15 + T14) · `f1c91d27` (driver) | `git status && git log --oneline -8` |
| twin | `endo 329 (aux 65) \| exo 115 \| param 686 \| mod_sha1 c46eba2835d6`; **COVERAGE 133/377 = 35.3 %**, UNADJUDICATED 127 | `check_coverage` |
| green state | 13 PASS + A GREEN + W PASS; **X 1** (`beta_ct`, the G24 debt, by design); Z FAIL(33) by design; TOTALGAP 99/99; INSIDE 12/12; triple **0.0005 / 0.0072 / 0.0066**, three walls PASS | the §E sweep + the coherence probe |
| ⭐⭐ **the frontier is CLOSED** | Set A is **six rows and every one is an adjudicated refusal** — `dln_k_nm` + `ln_K_nm` (`supply.m` L2-C1), `i_LB_firms` + `i_BBB` + `wacc` (the closed `i_10y`-LEVEL ruling R-B3 §1.-89), `ln_IHN` (`p_IH_level` absent). ⇒ **No row is portable without building an object first. That is why this session's ladder is objects, not rows.** | re-run the closure (§E) |
| ⭐⭐ **the objects packet** | Greedy build order with a ceiling per step: `ln_Leff_cyc` +8 → 39.0 %, `pQ_level_nm` +7, **`pv_yh` +6 → 42.4 %**, `dln_y_star_ag` +5, `pQ_level` +11 → 46.7 %, **`e_level` +10 → 49.3 %**, `pi_m` +9, `pQ_level_nm_cyc` +6 → **53.3 % at eight**; twelve → **59.4 %**; ~36 rows no object unlocks at all | `FINDINGS_T14_THE_OBJECTS_PACKET.md` |
| ⭐ **S9 R1** | DELIVERED. `policy`'s **inflation leg** is the one RE-ESTIMATE CANDIDATE (α 1.216 native vs 0.3001 ported, reduced-form **t = +3.03**; the only probe ever to pass a TIER-2 phase wall). `financial` conditional; `dwelling` + `fiscal` KEEP-PORTED; `mining` / `employment` / `business_inv` BLOCKED | `FINDINGS_S9_R1_DECISION_TABLE.md` |
| ⛔ **R2's blocker** | `pac.estimate.nls` returns **NO standard errors** ⇒ no significance evidence on ANY adjustment-cost speed, and both governing doctrines are tests *on* significance. **R2 cannot begin on the PAC hosts.** T17 is the fix | `+pac/+estimate/nls.m` |
| the probe switch | `dd_twin/r1_native.m` + `AUSPAC_R1_NATIVE`, default OFF, asserted inert by two full batteries. **Reusable for any per-host counterfactual** — do not rebuild it | the file |
| dead ends | §1.-226..-242's, plus: `dln_k_nm` / `ln_K_nm`; `i_LB_firms` / `i_BBB` / `wacc`; `ln_P`; `ln_IHN`; the nominal P·Q overlay as a family; grepping `AU_S_LB_FIRMS` (it is `AU_S_LB_GAP`); `AU_QNM_CYC` is **MINING**, not production's `ln_QN_nm_cyc` | the register + the pin |

---

## §C THE STAGES FOR THIS SESSION

### ⭐⭐⭐ T16 — `pv_yh` / STAGE 8a: THE HIGHEST-VALUE OBJECT IN THE MODEL, TWICE OVER

**Why it is first.** `pv_yh` (`au_pac.mod:2753`) is **step 3 of the greedy build order (+6
rows)** *and* it is the object whose collapse into a seven-state chain is why `beta_ct` was
refused — **G24, Check X's one standing OPEN item** (§1.-201, §1.-232). §1.-242 was the first
entry to connect those two facts. **STAGE 8a therefore buys twice what its own register entry
claims: it pays the consumption debt AND unblocks six port rows.** T4 already cleared this
path's worst landmine (§1.-235: the fiscal de-drift bias that would have injected ≈ +0.16 into
the consumption target via `beta_ct` is repaired).

**⭐ IT IS FAR MORE TRACTABLE THAN THE REGISTER'S FRAMING SUGGESTS, AND HERE IS THE
PRE-SCOPING — verified by reading, so do not re-derive it, verify it.**

`pv_yh` is a 15-leg belief-VAR PV literal. **Thirteen of the fifteen legs are already in the
twin:**

| leg | coefficient | share of Σ\|coef\| | twin |
|---|---|---|---|
| `yh_ratio_hat(-1)` | +0.153374953520 | **54.20 %** | `AU_YH_RATIO` (**PORT**, rebuilt at M3 STAGE C amendment C6) |
| `b_yhat_nm(-1)` | +0.047939909352 | 16.94 % | `AU_YHAT_NM` (MINT, belief core) |
| `b_u_gap(-1)` | −0.033395127595 | 11.80 % | `AU_U_GAP` (MINT) |
| `b_yhat_dw_gap(-1)` | +0.022209168407 | 7.85 % | `AU_YHAT_DW_GAP` (MINT) |
| `b_q_m_gap(-1)` | +0.007222000817 | 2.55 % | `AU_QM_GAP` (MINT) |
| `b_yhat_us(-1)` | +0.006295684247 | 2.23 % | `AU_YHAT_US` (MINT) |
| `b_yhat_nmk_gap(-1)` | +0.005754057174 | 2.03 % | `AU_YHAT_NMK_GAP` (MINT) |
| `b_g_gap(-1)` | +0.004584151597 | 1.62 % | `AU_G_GAP` (MINT) |
| `b_i_gap(-1)` | −0.001728858060 | 0.61 % | `AU_I_GAP` (MINT) |
| `b_s_gap_lag(-1)` | −0.000246045400 | 0.09 % | `AU_S_GAP_LAG` (MINT) |
| `b_pi_au_gap(-1)` | +0.000202790341 | 0.07 % | `AU_PI_GAP` (MINT-PARTIAL) |
| `b_s_gap(-1)` | +0.000046643678 | 0.02 % | `AU_S_GAP` (MINT) |
| `dln_pcom(-1)` | +0.000001455582 | 0.001 % | `AU_DPCOM` (**PORT**) |
| ⛔ `(pi_m(-1) − pi_ss_au)` | +0.000004717580 | 0.002 % | **ABSENT** (`pi_m` is UNADJUDICATED) |
| ⛔ `(piQ(-1) − pi_ss_au)` | −0.000000200157 | 0.0001 % | **ABSENT** (`piQ` is UNADJUDICATED) |

⭐ **The two blocking legs together carry 0.0017 % of the coefficient mass** — five orders of
magnitude below the dominant term. So `pv_yh` is **effectively portable now**, with a
remainder that is measurable, tiny and disclosable rather than a blocker.

**⛔⛔ THE DESIGN FORK, NAMED IN ADVANCE SO IT IS NOT DISCOVERED HALFWAY THROUGH.**
Production's 15 coefficients are **derived from production's own compiled belief companion**.
The twin's belief core is a **Design-II re-mint** — 2-4-state reduced fits of production's
23-24-state VARs (§1.-171..-179). So a verbatim copy of the literal would apply production's
weights to **differently-minted states**. Two admissible designs, and the prereg must choose
one and say why:
- **(a) COPY THE LITERAL** — maximal fidelity to production's numbers, but the PV is then not
  internally consistent with the twin's own companion. This is the §1.-136 FULL FIDELITY
  FIRST reading, and it is the one the programme has taken everywhere else.
- **(b) RE-DERIVE THE PV FROM THE TWIN'S OWN CORE** — internally consistent, but the numbers
  are not production's, and Check B / the `pv_literal_hashes` leg will both have opinions.

⚠ Whichever is chosen, the **seven-state chain it replaces** must be retired explicitly, not
left beside it: `consumption.m` keeps `w_qn_c_sum` as a LOCAL **for that chain alone**
(`consumption.mod:476`), and that local is the thing to follow.

**Order (fixed already by `S9_REESTIMATION_SCOPE.md` §2.3):** STAGE 8a port → `beta_ct`
re-land (retry the §1.-232-recorded probe set, using the `AUSPAC_S7G_OFF` per-leg switch) →
**only then** any re-estimation of the consumption tilts.

**What it unlocks, transitively, so P-predictions can be exact:** `ln_C`, `ln_C_star`,
`ln_CN`, `dln_c_star_bar`, `ln_IH_star`, `dln_ih_star_bar` — the consumption/dwelling
star-level family.

**Acceptance.** Check X's `beta_ct` row **PAID** (or a measured, attributed refusal, which is
just as publishable — §1.-201 is the precedent); COVERAGE 133 → 134 for `pv_yh` itself, and
the six unlocked rows re-scoped; `diff_legs` **WILL** move here and that is expected — this is
the first stage in four that changes a live channel, so **predict the direction and size in
the prereg** and attribute every leg that moves.

---

### ⭐⭐ T17 — THE NLS INFERENCE STEP: THE ONLY THING BETWEEN S9 AND R2

`pac.estimate.nls` (Dynare 7.0) returns point estimates only — no Hessian, no covariance, no
`oo_` entry. So `dwelling`, `mining`, `employment` and `business_inv` — **every
adjustment-cost speed in the model** — have no significance evidence, and both governing
doctrines (*"never impose against a **significant** estimate"*; *"estimate speeds, calibrate
only where unidentified"*) are untestable on them. R1 could not decide those four rows and
said so; this stage is what turns them into decidable ones.

**⭐ The entry point is verified and it is close to the surface** (read `nls.m` before
designing):
- line 94, `write_residuals_routine(...)` **writes a residual routine to disk** for the
  equation being estimated;
- lines 102-105 build **`ssrfun`**, a handle returning the sum of squared residuals for a
  parameter vector;
- line 213 minimises it (`dynare_minimize_objective`, the twin uses `'annealing'`);
- line 244 stores `oo_.pac.<model>.residual`.

**Two admissible routes; the prereg picks one and says why.**
- **(A) NUMERICAL HESSIAN at the optimum.** Rebuild the same `ssrfun` from the written
  residual routine, take a finite-difference Hessian at the estimated parameter vector, and
  form the standard NLS covariance `V = s²·(H/2)⁻¹` with `s² = SSR/(n−k)`. **Cheap** — one
  Hessian per host, no refits — and it is the same object `dyn_ols` already reports for the
  linear hosts, so the twin's three OLS hosts become the **validation set**: run the route on
  a linear host and it must reproduce `dyn_ols`'s standard errors. ⭐ **That is the control
  this stage must have**, and it is a control that can visibly fail.
- **(B) RESIDUAL BOOTSTRAP.** `oo_.pac.<model>.residual` is already stored, so resample-refit
  needs no new machinery — but each refit runs `'annealing'`, so it is expensive, and the RNG
  seeding (`rng(20260820,'twister')` at every block head) must be handled deliberately or the
  bootstrap inherits one seed.

**Recommendation: build (A), validate it against `dyn_ols` on a linear host, and keep (B) as
the disclosed fallback** for any host where the Hessian is ill-conditioned (which is itself a
finding about identification, and should be reported as one rather than worked around).

**Report-only until it works.** When it does, re-open R1's four BLOCKED rows with the numbers
and append the result to `FINDINGS_S9_R1_DECISION_TABLE.md` — do **not** rewrite the table's
verdicts silently; add a dated section, because the original verdicts were correct on the
evidence available when they were made.

**Acceptance.** Standard errors for all four PAC hosts' EC speeds; the linear-host validation
reproducing `dyn_ols` to a stated tolerance; a written statement of which of R1's four BLOCKED
rows the numbers now decide, and in which direction.

---

### T18 — `e_level`, ONLY IF T16 AND T17 SEAL EARLY

Objects-packet **step 6, +10 rows**, and the **cleanest single open object in the model**:
neither a data blocker nor a ruling. Production's `e_level` (`:2627`) is the nominal
exchange-rate **LEVEL** — a random-walk accumulator of the gap change plus `s_bar`, with a
PPP anchor under `PPPANCHOR` — and the twin carries `AU_S_GAP`, a **gap**. Everything it reads
the twin already has. ⚠ It is the head of the FX/commodity price-level chain
(`pcm_aud_level`, `p_oil_aud_level`, `p_fuel_aud_level`, `pi_au_trad`), so the +10 is the
chain, not the row — scope the chain, land the head.

### ⛔ AND ONE THING NOT TO DO, WITH ITS REASON

**Do NOT land `ln_Leff_cyc`** (packet step 1, +8, the largest single) **without a ruling.** It
is adjudicated **SUBST**: the twin already has `AU_ELS_L`, a different object. Building
production's version puts **two disagreeing labour aggregates** in one model — the identical
shape that made `supply.m`'s CONTROL L2-C1 refuse `dln_k_nm` last session with *"two
disagreeing capital objects must not both go live. STAGE 8b must CHOOSE."* **Expect a guard to
refuse it, scope it, and put it to the principal.** That is the recommendation, not an
obstacle to route around.

---

## §D THE MORNING PACKET (append to; never consume)

1. **G10** — confirm or countermand the PROVISIONAL production-ready declaration (§1.-234),
   one word. ⭐ **It can now be priced**: `FINDINGS_T14_THE_OBJECTS_PACKET.md` gives *done* a
   number at every step — **35.3 % today, 39.0 % for one object, 53.3 % for eight, 59.4 % for
   twelve**, and ~36 rows that no object unlocks at all. The packet **recommends nothing**, by
   design.
2. **S9's pick** — R1's table is delivered; the set to re-estimate is the principal's. The
   narrow recommendation is **the policy block's inflation leg only**, and it is the one place
   where a *significant* AU estimate (t = 3.03) and production's calibration **straddle unity
   on the Taylor principle**. ⛔ Nothing moves on it without one line from the principal,
   because §1.-136 FULL FIDELITY FIRST is a standing ruling.
3. **The R2 blocker** — no standard errors on any PAC host speed. T17 is the fix and is in
   this session's ladder; if it lands, item 2's scope widens from one leg to five.
4. **The T4-successor lead** — parked no-shock trend-ON baseline LEVELS: `AU_Y_GAP` +6.7 %
   late-window, the identical `AU_I_H/G/F_GAP` complex −0.103 (one upstream object), and
   `AU_REV_RES_GAP` +1.30. Still unchased; still the biggest open measurement.
5. **⭐ A decision the packet surfaces and nothing else has** — build-order steps 2, 5 and 8
   are **ONE DATA decision, not three modelling ones**: does the project acquire an AU
   non-mining VA deflator series, or **rule that the twin will not carry one**? Today `AU_PQ`,
   a CPI, stands in for it, and that substitution alone caps the port near 40 %.
6. **`ln_Leff_cyc`** — the largest single object (+8) and it needs a ruling before anyone
   builds it (§C's last item). Two disagreeing labour aggregates, or one; the principal's.
7. Standing not-taken packets: the ULC classifier menu; the W3e economic floor; a K6
   R4-2-style batch for T6's proposed attributions.

---

## §E COMMANDS + TRAPS

```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_step.sh <TAG>       # full battery ~20 min; .done ABORT LINES FIRST, then MTIMES
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"   # walls 0.013/0.022/0.020
python3 dd_twin/aux/diff_legs.py <before.csv>   # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'
#   ⚠ the record is SEALED: flip MANIFEST's `SEALED: yes` to `no`, freeze, then re-run --seal
python3 dynare/aux/check_paper_dims.py          # Check I after ANY dims move — it WILL fire
```

**The closure** — re-derive it, never quote it; every landing moves it. Method in
`FINDINGS_T9_BLOCKER_STRUCTURE.md` §1 (an `UNADJUDICATED` row is reachable once every
equation-read is adjudicated `PORT`/`PARTIAL`/`DDFORM`; `MINT` counts, **`SUBST` does not**),
greedy order in `FINDINGS_T14_...` §4. ⭐ §1.-241 showed the arithmetic is self-consistent
across a landing (COVERAGE +4, reachable −4, ceiling unchanged) — that is a free regression
test on any future measurement, so run it.

**Traps** — `research/TRAPS_dd_twin.md`, **1-58**. The ones that actually cost time last
session, in order:
- **42** a name grep is not a disproof — `AU_QNM_CYC` is **MINING**, not production's
  non-mining `ln_QN_nm_cyc`; `AU_S_LB_GAP` is not `AU_S_LB_FIRMS`. **Read both equations.**
- **56** a Python heredoc **halves MATLAB regex backslashes** and `sprintf` eats the rest, so
  the control fires on correct code. **Build patterns by concatenation.**
- **57** an identity through `log()` or a divide can **never** be asserted `== 0`; 1e-12 is
  the project's identity wall.
- **58** ⭐ **a guard that refuses your port is the finding.** Two rows died that way in one
  night and both refusals are better records than the ports would have been.
- **40** two unit classes, every bridge **visible** — last session one four-row chain carried
  two ×100s in *opposite* directions, and one of them was production's own.
- **35/41** a block compiles against its OWN `.mod`; **15** cherrypick in the SAME edit;
  **11** write a zero OUT when both objects exist; **54/55** freeze from ONE battery set with
  `--register=` as an input; **43** report mtimes are the only proof a gate ran.

---

## §F NON-NEGOTIABLES

Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. Prereg before edits; a control
shown to **FAIL**; kills recorded as fully as landings; the stopping rule honoured.

⭐ **A guard firing on your change is the guard WORKING.** Read what it says. If it refuses a
row, the refusal is the finding — write it up, adjudicate it in the pin **with a reason**, and
never silence it. Last session four guards fired on landed work; all four were adjudicated and
none was silenced.

⭐ **Adjudicate a zero in the pass that introduces it** (P33 K6). Check X's ratchet demanded
exactly that at §1.-241 and it was right to.

⭐ **An adjudication that is a control beats an adjudication that is a promise.** T13's two
written-out zeros are EXPECTED *because* `T13-C3b` asserts production's zeros against the
compiled model on every run — so the reasoning cannot go stale silently. Prefer that shape.

Commits per §A only — green state, register entry in the same commit, push, never force.
The morning packet's items are the principal's: **appended to, never consumed, by this
session.**
