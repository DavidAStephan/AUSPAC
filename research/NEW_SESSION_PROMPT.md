# ⭐⭐⭐ THE LADDER, CONTINUED — S9 R1 DELIVERED, FOUR PORTING TRANCHES LANDED, THE ONE-HOP FRONTIER IS **CLOSED** (every remaining row sits behind a NAMED blocker), AND THE OBJECTS PACKET NOW PRICES G10. THIS SESSION RUNS **T16 (STAGE 8a / `pv_yh` — the highest-value object in the model, and it pays the G24 debt at the same time)** AND **T17 (R1's inference step, so R2 can begin)**. THE §A DELEGATION CARRIES FORWARD VERBATIM.

<!-- repo-head: 1b9e61e7 + this driver (tree CLEAN, pushed) | twin: endo 329 (aux 65) |
     exo 115 | param 686 | mod_sha1 c46eba2835d6 | REGIME=0 | COVERAGE 133/377 = 35.3 %
     written: 2026-09-01, ~01:40. -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

## §A THE STANDING AUTHORIZATIONS — carried forward VERBATIM
**The delegation (the principal, 2026-08-31):** *"commit and push then write a next session
prompt, can you make it a very long one, i want to go to bed so i wnt to setup a very long
series of stages that you can run (including implementing your recommendations as we go
without my review)"* — licensing: (1) implementing the agent's own recommendations with
prereg + alternatives + kills recorded; (2) commit+push per LANDED stage on the green state,
register entry in the same commit, never force; (3) wall re-arms at measured×3 and
reconciled ratchet re-pins, each disclosed.
**The second instruction (same night):** *"Also: S9 is OPEN — run R1 (the re-estimation
decision table) first, before T9."* — **CONSUMED** (§1.-237).
**The fences (unchanged, all held):** `dynare/` READ-ONLY; `theta_dem` LOCKED; the DEFECT
ratchet at ZERO; K6's frozen registry; the SEALED record moves only as a register decision
with `--register=` from ONE battery set (traps 54/55); ULC menu + W3e floor NOT TAKEN;
closed items closed; never tune into a comparator band. **G10 remains PROVISIONAL**
(§1.-234) — DO NOT upgrade it yourself.
⚠ **If the principal has replied, their message OUTRANKS this driver — re-plan from it.**
⭐ **And note a lesson from last night, recorded at §1.-241:** an agent deferral is not a
principal deferral. If you scope something and then defer it "for the principal's eye", check
whether any §A fence actually covers it — twice last night the honest answer was no, and the
work was done instead of held.

## §B THE PROTOCOL (unchanged)
Verify §0. One stage at a time, one MATLAB at a time, batteries in background with a poll on
the `.done` token (ABORT lines first, then MTIMES — trap 43). ⭐⭐ **BLOCK-CHECK BEFORE YOU
SPEND A BATTERY.** Last night that caught four separate things in two minutes each: a guard
that refused a whole row, a mis-coded control, a `sprintf`-eaten regex, and a missing
parameter declaration. Model/data edits get a prereg FIRST (mechanism [stated], predictions
with bands, kill clauses, a control that must FIRE, the §A quote). Any edit to
blocks/data/simulation/twin_baseline ⇒ FULL battery + coherence probe + `diff_legs` against a
snapshot taken BEFORE the edit + the 15-guard sweep. Preserve at every commit: PILOT ALL
PASS; PF 0 aborts; walls 0.013/0.022/0.020 PASS; TOTALGAP 99 / INSIDE 12 at pin; sweep
13 PASS + A GREEN + **W PASS** (a content move in a frozen report ⇒ **read what moved**, then
re-freeze from that battery's own full set, `--register=` in the same commit); Z ≤ 33;
X = 1 (`beta_ct`). Blocked ⇒ record G14-style, move on. **STOP the ladder** (STOP_REPORT.md,
commit, end) on: a wall FAIL; a pin move outside §A; unpredicted sign flips/verdict
transitions; PILOT bit-identity broken; a NEW PF abort resisting one attribution pass.
At budget end: rewrite this driver, update MEMORY, commit+push.

## §0 STATE AT HANDOVER — verify every line
| | value | re-verify |
|---|---|---|
| head | `1b9e61e7` + this driver, CLEAN, pushed. Last night: `8c33b917` (§1.-237 R1) · `bef03305` (§1.-238 T9 tr.1 + T10) · `9938416c` (§1.-239 T9 tr.2) · `96da3740` (§1.-240 the blocker structure) · `cd809189` (§1.-241 T13) · `1b9e61e7` (§1.-242 T15 + T14) | `git log --oneline -7` |
| twin | `endo 329 (aux 65) \| exo 115 \| param 686 \| mod_sha1 c46eba2835d6`; **COVERAGE 133/377 = 35.3 %**, UNADJUDICATED 127 | `check_coverage` |
| green state | 13 PASS + A GREEN + W PASS; X 1 (`beta_ct`, by design); Z FAIL(33) by design; TOTALGAP 99/99; INSIDE 12/12; triple **0.0005/0.0072/0.0066** three walls PASS | the §E sweep + the coherence probe |
| ⭐ **the frontier is CLOSED** | Set A is **six rows and every one is an adjudicated refusal** — `dln_k_nm`+`ln_K_nm` (supply.m L2-C1), `i_LB_firms`+`i_BBB`+`wacc` (the closed `i_10y`-LEVEL ruling R-B3 §1.-89), `ln_IHN` (`p_IH_level` absent). **No row is portable without building an object first** | re-run the closure (§E) |
| ⭐⭐ **the objects packet** | The greedy build order with a ceiling per step: `ln_Leff_cyc` +8 → 39.0 %, `pQ_level_nm` +7, **`pv_yh` +6 → 42.4 %**, `dln_y_star_ag` +5, `pQ_level` +11 → 46.7 %, `e_level` +10 → 49.3 %, `pi_m` +9, `pQ_level_nm_cyc` +6 → **53.3 % at eight**; twelve → **59.4 %**; ~36 rows no object unlocks | `FINDINGS_T14_THE_OBJECTS_PACKET.md` |
| ⭐ **S9 R1** | DELIVERED. `policy`'s **inflation leg** is the one RE-ESTIMATE CANDIDATE (α 1.216 vs 0.3001, reduced-form t +3.03; the only probe ever to pass a TIER-2 phase wall). `financial` conditional; `dwelling`+`fiscal` KEEP-PORTED; `mining`/`employment`/`business_inv` BLOCKED | `FINDINGS_S9_R1_DECISION_TABLE.md` |
| ⛔ **R2's blocker** | `pac.estimate.nls` returns **NO standard errors** ⇒ no significance evidence on ANY adjustment-cost speed. **R2 cannot begin on the PAC hosts** | `+pac/+estimate/nls.m` |
| the probe switch | `dd_twin/r1_native.m` + `AUSPAC_R1_NATIVE`, default OFF, asserted inert by two full batteries. Reusable for any per-host counterfactual | the file |
| dead ends | §1.-226..-242's, plus: `dln_k_nm`/`ln_K_nm`; `i_LB_firms`/`i_BBB`/`wacc`; `ln_P`, `ln_IHN`; the nominal overlay as a family; grepping `AU_S_LB_FIRMS` (it is `AU_S_LB_GAP`); `AU_QNM_CYC` is MINING, not `ln_QN_nm_cyc` | the register + the pin |

## §C THE STAGES FOR THIS SESSION

### T16 — STAGE 8a / `pv_yh` (the highest-value object in the model, twice over)
⭐⭐ **The single strongest item on the board, and last night's packet is why.** `pv_yh`
(`au_pac.mod:2753`) is **step 3 of the greedy build order (+6 rows)** *and* it is the object
whose collapse into a 7-state chain is why `beta_ct` was refused — **G24, Check X's one
standing OPEN item** (§1.-201, §1.-232). Nothing on record had connected those two facts
until §1.-242. **STAGE 8a therefore buys twice what its own register entry claims: it pays
the consumption debt AND unblocks six port rows.**
**Order (from `S9_REESTIMATION_SCOPE.md` §2.3, which already fixed it):** STAGE 8a port →
`beta_ct` re-land (retry the §1.-232-recorded probe set) → only then any re-estimation.
⚠ T4 already cleared this path's worst landmine (§1.-235: the fiscal de-drift bias that would
have injected ≈ +0.16 into the consumption target via `beta_ct` is repaired).
**Start by reading**, not by editing: what production's `pv_yh` is, what the twin's 7-state
substitute is, and why the collapse happened. Then prereg.

### T17 — R1's INFERENCE STEP (so R2 can begin at all)
`pac.estimate.nls` gives point estimates only, so **every adjustment-cost speed in the model
has no standard error** and both governing doctrines (*"never impose against a SIGNIFICANT
estimate"*; *"estimate speeds, calibrate only where unidentified"*) are untestable on them.
Build one: a **numerical Hessian at the NLS optimum**, or a residual/parametric bootstrap
through `pac.estimate.nls`. Report-only until it works; then it is its own stage, and it
turns R1's four BLOCKED rows into decidable ones.

### OPTIONAL, only if T16/T17 seal early
- **`e_level`** (objects packet step 6, +10) — the cleanest single open object: neither a data
  blocker nor a ruling, and everything it reads the twin already has. ⚠ It is the head of the
  FX/commodity price-level chain, so the +10 is the chain, not the row.
- ⛔ **NOT `ln_Leff_cyc`** (step 1, +8) without a ruling: it is a **SUBST**, so building it
  puts a second labour aggregate beside `AU_ELS_L` — the same "two disagreeing objects" shape
  that made `supply.m`'s L2-C1 refuse `dln_k_nm`. Expect a guard to refuse it too. **Scope it
  and put it to the principal**, do not land it.

## §D THE MORNING PACKET (append to; never consume)
1. **G10**: confirm or countermand the PROVISIONAL declaration (§1.-234) — one word.
   ⭐ **It can now be priced**: `FINDINGS_T14_THE_OBJECTS_PACKET.md` gives *done* a number at
   every step — 35.3 % today, 39.0 % for one object, 53.3 % for eight, 59.4 % for twelve, and
   ~36 rows no object unlocks. The packet **recommends nothing**, by design.
2. **S9's pick**: R1's table is delivered; the set to re-estimate is the principal's. The
   narrow recommendation is **the policy block's inflation leg only** — and note it is the one
   place where a *significant* AU estimate (t = 3.03) and production's calibration straddle
   unity on the Taylor principle.
3. **The R2 blocker**: no standard errors on any PAC host speed (T17 above).
4. **The T4-successor lead** (parked no-shock baseline LEVELS: `AU_Y_GAP` +6.7 %, the
   identical `AU_I_H/G/F_GAP` complex −0.103, `AU_REV_RES_GAP` +1.30) — still unchased.
5. **⭐ A decision the packet surfaces**: steps 2/5/8 of the build order are **one DATA
   decision, not three modelling ones** — does the project acquire an AU non-mining VA
   deflator series, or rule that the twin will not carry one?
6. Standing not-taken packets: the ULC classifier menu; the W3e economic floor; a K6
   R4-2-style batch for T6's proposed attributions.

## §E COMMANDS + TRAPS
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_step.sh <TAG>        # full battery ~20 min; .done ABORT LINES FIRST, then MTIMES
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"   # walls 0.013/0.022/0.020
python3 dd_twin/aux/diff_legs.py <before.csv>    # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'  # SEALED: flip to `no`, freeze, then --seal
python3 dynare/aux/check_paper_dims.py           # Check I after ANY dims move — it WILL fire
```
**The closure** (re-derive it, never quote it — every landing moves it): the method is in
`FINDINGS_T9_BLOCKER_STRUCTURE.md` §1 and the greedy order in `FINDINGS_T14_...` §4.
**Traps**: `research/TRAPS_dd_twin.md` (**1-58**; 56-58 were added last night). The ones that
cost the most: **42** (a name grep is not a disproof — `AU_QNM_CYC` is MINING; `AU_S_LB_GAP`
is not `AU_S_LB_FIRMS`); **56** (a Python heredoc halves MATLAB regex backslashes and
`sprintf` eats the rest — build patterns by **concatenation**); **57** (an identity through
`log()` or a divide can never be `== 0`); **58** (**a guard that refuses your port is the
finding**); **40** (two unit classes, every bridge visible — last night a single chain
carried two ×100s in *opposite* directions); **35/41**, **15**, **11**, **54/55**.

## §F NON-NEGOTIABLES
Mark claims `[stated]`/`[inferred]`/`[assumed-absent]`. Prereg before edits; a control shown
to FAIL; kills recorded as fully as landings; the stopping rule honoured. ⭐ **A guard firing
on your change is the guard WORKING** — read what it says; if it refuses a row, the refusal
is the finding. Last night four guards fired on landed work and every one was adjudicated
with a reason and none was silenced. Commits per §A only. The morning packet's items are the
principal's — appended to, never consumed.
