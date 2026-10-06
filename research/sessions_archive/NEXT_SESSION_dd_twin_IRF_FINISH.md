# ⛔⛔ RUN-TO-COMPLETION DRIVER — closing the twin's remaining IRF gap against production

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: d62d3438fb2543d6c96641193643d1b24b9fa592 (VERIFY with `git hash-object dd_twin/model/consumption_joint.mod` BEFORE anything) | repo-head: 03ec7b67 | flags: REGIME=0 | written: 2026-08-25 -->

⛔⛔ **SUPERSEDED 2026-08-25 by `research/sessions_archive/NEXT_SESSION_dd_twin_RATE_LEG.md` (register §1.-165).**
Kept as the record. Its §3 STEP 1 hypothesis was **REFUTED** (§1.-163: the 28× was ONE divisor, not
the missing WACC); P67C and P67D have landed, `DEFECT 27 → 24`. **Do not drive from this file.**

<s>**Invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_IRF_FINISH.md"*</s>

**Supersedes `NEXT_SESSION_dd_twin_R4_LADDER.md`** (2026-08-24) and its four predecessors, all kept
as the record. Read **`research/open project issues.md` §1.-146 … §1.-161** — that is
authoritative; this is its operating manual, sequenced for throughput.

---

## §0 GOAL, CRITERION, AND YOUR STANDING AUTHORITY

**Match production's standard-shock IRFs in the dd/PF twin.** Every judgement call resolves by:
**an attribution that excuses a leg on grounds that no longer hold does not make the twin match —
it hides a live IRF gap.** Make the measurement STRICTER and the gap VISIBLE.

⭑ **STANDING AUTHORITY (the principal delegated twice — §1.-156 and §1.-161 — so DO NOT STALL):**
you MAY, without asking, decide anything that (a) makes a measurement stricter, (b) applies
already-ruled doctrine, (c) restates a wall onto the object the model now imposes **at the same
tolerance**, or (d) scopes a step down **with the omission named**. Record every such decision as
a ruling with its reason.
⛔ **You MAY NOT, without the principal:** widen a wall, move a band, grant or restore a licence,
re-baseline the parity record or the pinned trend-OFF legs, edit `equivalence_ledger.txt` beyond a
restatement whose grounds a landed port PAID, or **commit/push** (the human commits — leave the
tree dirty and report).

**DONE is falsifiable** (§1.-156): `DEFECT = 0` **and** `ATTRIBUTED-UNPORTED = 0` with the residue
in `ATTRIBUTED-LEDGER`; every RATIFIED premise verified against the compiled model with a
`file:line`; Check L clean; all chain/PF walls green; guards consistent on one tree.

## §1 STATE

⚠ **UPDATED 2026-08-25 — P67C AND P67D HAVE LANDED (§1.-163, §1.-164). READ THOSE FIRST.**
HEAD **`03ec7b67`**, **tree DIRTY, nothing committed** (the human commits). Twin
`d62d3438fb25` → `c18a663544fa` (P67C) → **`6bedf259de8e`** (P67D); param 299 → **300**.
**Check Z `DEFECT 27 → 24`**; TIER-1 structural miss `17 → 12`; UNATTRIBUTED `28 → 24`.
⚠ **The baseline is 34, not P64's 18** — RULING R4 removed sixteen stale excuses with NO model
change (§1.-156). Scoring against 18 credits a step with the ruling's effect.
Landed: **P57–P66, P67B, P67C, P67D**. Killed: **P68** (§7).

## §2 ⭑⭑⭑ READ THIS BEFORE PORTING ANYTHING — IT COST EVERY PASS 1 OF THE LAST LADDER

**Six consecutive steps failed their first pass on something other than the economics; five were
ONE class: a twin object is not production's object, and the rule matched VALUES without checking
OBJECTS.**

| assumed | actually |
|---|---|
| `pibar_au` is exogenous | **endogenous** — a licence stood for weeks on it (§1.-142) |
| `alpha_s_uip` multiplies the long rate | `pv_i_uip` is a **BELIEF-VAR PV over twelve states**; four walls fell incl. a ruled SIGN |
| `alpha_s_pi`/`alpha_s_rlong` port | they multiply **DIFFERENTIALS** whose foreign half the twin lacks — priced at **t = −3.34** |
| the anchor cluster is belief's | **`b_pibar_au` does not exist** (grep = 0); the lever was a Fisher term in the user cost |
| `g_world` de-drifts `AU_WDR_L` | the twin's rate is **0.519 %/q**, not 0.75 |
| potential can carry the level | production's potential is **model-generated**; the twin's is **MEASURED** |

**THE RULE: before porting a coefficient, READ THE EQUATION THAT DEFINES WHAT IT MULTIPLIES, ON
BOTH SIDES.** `model_facts.py <name>` gives the value; only the `.mod` gives the object.
**A value that matches proves nothing.** Budget the read — it is cheaper than a pass.

**AND: A GREEN TOKEN SET IS NOT EVIDENCE A PORT DID ANYTHING.** P68 pass 3 passed every wall
(`PILOT GATE: ALL PASS`, PF 1.482e-15, attribution 25/25) and was **completely inert** — the
`eps_wdr` legs came back BIT-IDENTICAL. **Every rule MUST carry a falsification clause**, and when
a prediction fails you CHECK WHY rather than explaining it away. That clause is what caught it.

## §3 THE WORK, SEQUENCED BY MEASURED VALUE

The 27 DEFECTs, counted off the live report:

| by shock | n | | by leg | n |
|---|---|---|---|---|
| `eps_pibar_au` | **9** | | `policy_rate` (ann+qtr) | **7** |
| `eps_tot_perm` | 5 | | `imports_pct` | 4 |
| `eps_g` | 4 | | `consumption_pct` | 4 |
| `eps_wdr` / `eps_s` | 3 / 3 | | `exports_pct` | 3 |
| `eps_c` / `eps_i` | 2 / 1 | | `unemployment` (rate+gap) | 4 |

⛔⛔ **STEP 1 IS DONE, AND ITS STATED HYPOTHESIS WAS REFUTED — DO NOT RE-CHASE IT (§1.-163).**
The 28× was **NOT** the missing WACC components. It **never could have been**: the anchor enters
`uc_k` (`au_pac.mod:2772`) **exactly once, at coefficient −1**, so spreads / `cg_k` / `rp_k` /
`alpha_CIT` are additional *drivers* and cannot scale the anchor's own coefficient. **The whole 28×
was ONE DIVISOR** — the twin's CES user-cost bridge was `/100` where production's is `/uc_k_ss`
(`a_rKB_uc = 100*(1−rho)/uc_k_ss` cancels the visible `/100`, so `rKB_hat = uc_k_gap/uc_k_ss`), a
**40.42×** understatement. P67C paid it, P67D then restored the Fisher term's identity long-run gain
(it sat inside an AR(1) at 1.295× the identity). `eps_pibar_au`/business investment
**+0.184 → +6.985 → +5.393** against cert **+5.122**; eight of the nine `eps_pibar_au` legs
SIGN-FIXED. ⚠ **The rest of the WACC is still worth porting (P67E) but owes NOTHING to this cluster.**
⭑ **AND IT WAS THE FOURTH MODEL-STATE CLAIM OF THE §1.-158 CLASS** — written in `build_dbase.m:29`,
`business_inv.m:102`, and **`PROBE_P67A.md` §3 itself**, which quoted `rKB_hat = uc_k_gap/100` while
**dropping `a_rKB_uc` from the line it was quoting**. **Check R cannot catch this class: every name
EXISTS, only the OBJECT is wrong.** Read `FINDINGS_P67C.md` and `FINDINGS_P67D.md` before Step 2.

<s>**STEP 1 — P67C: COMPLETE THE USER COST (the WACC composition).**</s> Highest value, and already
localised by measurement. P67B ported production's Fisher term and got `eps_pibar_au`/IB from a
wrong-signed −0.048 to **+0.184 @Q13 with the peak quarter EXACT (cert +5.122 @Q13)** — sign and
phase right, **magnitude 28× short** (§1.-158). The residual is that production's `uc_k`
(`au_pac.mod:2772-2774`) is a full Jorgenson WACC — corporate spreads, the smoothed capital-gains
term `cg_k`, `rp_k`, `alpha_CIT*tau_CIT_gap` — where the twin has a real 10y gap plus one Fisher
term. **Port what the twin has inputs for; name what it does not.** `eps_pibar_au`/IB drives
gdp → unemployment (Okun) → the policy legs, so this is the single biggest cluster.

**STEP 2 — P67: THE BELIEF ARCHITECTURE.** `DECISION_RULE_P67.md` is staged ⚠ **but its §1 rests
on §1.-149's attribution, which `PROBE_P67A.md` FALSIFIED — RE-DERIVE its object from the compiled
model first.** Its real grounds: the `UP-belief` tier-3 row; the §1.-79 perceived/realized wedge
(**the 7 `policy_rate` DEFECTs are mostly the twin OVERSHOOTING** — `eps_c` +0.232 vs +0.182,
`eps_g` +0.449 vs +0.249 — which is that wedge); P65's `alpha_s_uip` leg on `pv_i_uip`; and
`rKB_hat` as a **belief PV** of the user cost, which is the other half of Step 1's magnitude gap.

**STEP 3 — P70: CONSUMPTION-REMAINDER.** `consumption_pct` is DEFECT on **four** shocks
(`eps_s`, `eps_pibar_au`, `eps_wdr`, `eps_tot_perm`), wrong-signed on most. Objects: the NW-L
wealth / hand-to-mouth / DSR / deposit legs, and P63 §5(2)'s **ToT real-income** object —
production closes a permanent ToT boom with consumption RISING +0.34 % where the twin falls.

**STEP 4 — P69: HOUSING house-price legs** `a_ih_ph`/`a_ih_pnew`/`c_eg`.
✅ **THE DATA PRECONDITION IS SCOPED AND IT CLEARS — `SCOPING_P69_DATA.md` (2026-08-25).**
`data/house_price_spliced_ext.csv`: **267 obs, 1959Q3 → 2026Q1, zero blanks**, terminal quarter the
same as the manual panel. ⚠ It is **not** exposed through `get_series`, and that is **not** a
blocker — the driver line below slightly mis-states the contract: CLAUDE.md's rule is *builders read
raw files, estimators read through `get_series`*, and `dd_twin/data/build_dbase.m` is a **builder**
that already `readtable`s five raw CSVs. ⚠ **STILL UNSCOPED, and it must be before the rule:**
whether the twin can build the *objects* the legs multiply — `ph_gap`, the new-dwelling relative
price `(p_IH_level − p_C_level)/100`, and `c_eg`. A price LEVEL clearing is not its GAP clearing.
<s>⚠ The only step with a DATA precondition — an ABS house-price series must clear `get_series`
first. Scope that BEFORE writing the rule.</s>

**If a step stalls, move to the next and record why.** Landing three of four beats stalling on one.

## §4 PROTOCOL — R3 §2, unchanged

Cumulative steps on an unsealed, uncommitted tree. Pre-register each in
`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_P<n>.md`: object derived from the
**compiled model**, predictions, **a falsification clause**, kill clauses **K1/K2/K4/K6**.
Amendments written **between** passes, never after. Check Z is a diagnostic per step and the final
acceptance; `equivalence_pin.txt` does not move.
**Run:** `zsh dd_twin/run_step.sh P<n>` (~15 min). **Judge by the tokens in `dd_twin/P<n>.done`,
never the exit code.** ⚠ **If the pilot aborts, every later token is STALE** — do not read them.
Preserve each step's evidence under `p<n>_step/` (or `p<n>_killed/` + the reverted diff).

## §5 GUARDS — all seven after every step
```
python3 dd_twin/aux/check_provenance.py        # V  every live coefficient carries a provenance tag
python3 dd_twin/aux/check_twin_claims.py       # T  absence-claims in dd_twin sources
python3 dd_twin/aux/check_twin_structure.py    # X
python3 dd_twin/aux/check_ledger_freshness.py  # L  no ledger row licenses on PAID grounds
python3 dd_twin/aux/check_claim_names.py       # R  model-state claims in rules name REAL objects
python3 dd_twin/aux/check_cherrypick.py        # S  a block-defined equation SURVIVED into the joint model
python3 dd_twin/aux/check_equivalence.py       # Z  EXPECTED to FAIL (pinned 14, live 27) — a diagnostic, not a gate
```
Limits, stated: **R** checks EXISTENCE not correctness (it would not have caught `pv_i_uip`).
**S** proves an equation SURVIVED not that it is correct, and **cannot see a state that is
endogenous but never excited** — Check J's variance gap, still open.

## §6 STANDING TRAPS
- **`pgrep -x MATLAB`** never matches — it is `MATLAB_maca64`.
- **`dyn_ols` cannot parse a constant expression inside an equation** (`au_g_g/100`). Every ported
  form with an explicit drift hits it — use a direct OLS for the native comparator.
- **A new state must be CHERRYPICKED** or `aggregate()` resolves it exogenous-from-dbase and the
  channel is dead. **Check S now catches this** — run it.
- **`AU_YSTAR_L` is built in BOTH `build_dbase.m` and the model.** Change one and WALL 1 fails.
- **The pass-1 probe scale steps down and PRINTS the scale.** A unit innovation is not safe on a
  persistent host.
- ⚠ **`rb3a_probe` NO LONGER SOLVES** since P67C — the E3 ladder is all NaN, `Failed to solve
  perfect foresight model`, then it dies on `fprintf` of a `<missing>` string (`rb3a_probe.m:295`)
  and segfaults at teardown. **NOT a K1** (its verdict was already `KILL at K0`; R-B3(a) is a
  permanently rejected variant, §1.-101/-108; it is a probe, not a battery wall) and **every live PF
  wall still passes**. Expect it. Owed: a probe that cannot report its own failure is the *"a gate
  report is not proof the gate ran"* class.
- **`T7` reads −0.01630 vs `|.| < 0.01` since P66** — ruled NOT a K1 (§1.-157): a baseline-level
  wall with its own token branch, and on HISTORY the criterion reads −0.00011. Expect it; it is
  not your step's failure.
- Blocks run with **CWD = their own directory**; `run_step.sh` handles it.

## §7 NEEDS THE PRINCIPAL — do not stall on these, route around them
1. **T7 / the §1.-103 baseline item** — a baseline decision, not a coefficient.
2. **Whether PARITY 2's T5 one-unknown DESIGN is replaced.** Its decay is stopped (§1.-161: the
   reference now reads `AU_YER`'s components from the compiled identity and names any it lacks),
   but replacing it is a wall replacement.
3. **No FOREIGN BLOCK in the ladder** — `UP-financial`'s count is a **FLOOR**, not a debt any port
   can pay (§1.-157). Needs new bridge data.
4. **§1.-84's common-trend work** — `AU_WDR_L` needs ONE rate across history, projection and the
   trend switch. **P68 is blocked on it** (§8). Would re-baseline every IRF.
5. **C-4, the NAIRU** — §1.-76 measured the circularity; an AR law makes it dynamic, not
   structural. **The recommendation is to NOT port it**, already implemented as P68 §1's scope-out.
6. **Check J's variance half** — a state endogenous but never excited. A guard change.

## §8 P68 IS KILLED — read `DECISION_RULE_P68.md` §7–§9 before re-attempting
Production's `ln_wdr_dd` is SS = 0 **because its `dln_wdr` has SS = `g_world` exactly**. The twin's
`AU_WDR_L` has **no single rate**: history ≈ 1.09 %/q, projection 0.519 %/q, trend-OFF flat. Five
passes each hit that from a different side; the last got the chain fully green and still diverged
the PINNED trend-OFF fixed point at 5.981e-06. **Re-attempt only after §7.4, or by driving the
capacity state from the SHOCK** (needs a second `eps_wdr` instrument — K6-adjacent, a decision).

## §9 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. Comparator bands are WARNINGS; gate walls
BLOCK. Mark claims `[stated]` / `[inferred]` / `[assumed-absent]` and never give an inference the
confidence of a measurement. **Record a kill as fully as a landing** — this ladder's most valuable
findings came from steps that failed. **Report what did NOT move as prominently as what did.**
