# ⛔⛔ RUN-TO-COMPLETION DRIVER — matching production's IRFs in the dd/PF twin, R4 ladder

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: d62d3438fb2543d6c96641193643d1b24b9fa592 (VERIFY with `git hash-object dd_twin/model/consumption_joint.mod` BEFORE anything) | repo-head: 91b5d7b4 | flags: REGIME=0 | written: 2026-08-24 -->

**How to invoke:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_R4_LADDER.md"*

> ⛔ **SUPERSEDED by `research/sessions_archive/NEXT_SESSION_dd_twin_IRF_FINISH.md`** (2026-08-25), which
> carries the same protocol sequenced for throughput, adds Check S, and encodes the
> standing authority the principal delegated at §1.-156/§1.-161. Kept as the record.

**Supersedes `NEXT_SESSION_dd_twin_PQ_FIRST.md`** and its three predecessors, all kept as the
record of the orders that were tried. **Read `research/open project issues.md` §1.-146 through
§1.-159 first** — that is the authoritative record and this driver is only its operating manual.

---

## §0 THE GOAL, AND THE CRITERION THAT DECIDES EVERY JUDGEMENT CALL

**Match production's IRFs in the twin-dd form.** The principal delegated the open rulings under
that guidance (§1.-156), and it resolves ties in ONE direction: **an attribution that excuses a
leg on grounds that no longer hold does not make the twin match production — it hides a live IRF
gap.** When in doubt, make the measurement STRICTER and the remaining gap VISIBLE.

**DONE is falsifiable** (R4 §4, ADOPTED at §1.-156, superseding `DEFECT 0`):
`DEFECT = 0` **and** `ATTRIBUTED-UNPORTED = 0` with the residue in `ATTRIBUTED-LEDGER`; every
RATIFIED entry's premise verified against the compiled model with a `file:line`; Check L clean;
all chain/PF walls green; guards consistent on one tree.

## §1 STATE AT HANDOVER

- **HEAD `91b5d7b4`, pushed.** ~40 files uncommitted: P68's killed artefacts and regenerated
  reports. **The human commits** — leave the tree dirty and report (CLAUDE.md hard rule), unless
  the principal asks.
- **Twin `d62d3438fb25`** = the P67B tree. P68 was killed and its three source files reverted;
  `dd_twin/P68R.done` is the revert-verification run.
- **Check Z: `DEFECT 27`** on that tree. ⚠ **The baseline is 34, not P64's 18** — RULING R4
  removed sixteen stale excuses with no model change (§1.-156, `FINDINGS_RULING_R4.md` §4).
  Scoring a step against 18 credits it with the ruling's effect.
- **Landed: P57–P66, P67B.** **Killed: P68** (§8 below).

## §2 THE PROTOCOL — R3 §2, unchanged, plus R4

Cumulative steps on an unsealed, uncommitted tree. Each step is **pre-registered** in
`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_P<n>.md` with its object derived from
the **compiled model**, its predictions, and its kill clauses **K1, K2, K4, K6**. Check Z is a
diagnostic at every step and the final acceptance. `equivalence_pin.txt` does not move until then.
**No wall widened, no band moved, no licence granted.** Amendments are written **between** passes,
never after the fact.

**⭑ EVERY RULE MUST CARRY A FALSIFICATION CLAUSE — "what would show this reading is wrong".**
This is not decorative. At P68 pass 3 every wall passed, PF PHASE-2 read 1.482e-15, phase
attribution read 25/25 — **and the port was completely inert**, because the coefficient multiplied
a state `aggregate()` had wired as exogenous-and-zero. The `eps_wdr` legs came back
**BIT-IDENTICAL** to the previous step. Only the pre-registered prediction caught it.
**A GREEN TOKEN SET IS NOT EVIDENCE THAT A PORT DID ANYTHING.**

**Run a step:** `zsh dd_twin/run_step.sh P<n>` (~15 min, seven MATLAB stages).
**Judge by the report tokens in `dd_twin/P<n>.done`, NEVER the exit code.** If the pilot aborts,
every later token is STALE and must not be read (met at P66; §1.-147's trap).

## §3 THE ORDER

| step | object | status |
|---|---|---|
| P67 | **belief architecture** — the remaining PAC companions on production's belief-VAR laws | **NEXT.** `DECISION_RULE_P67.md` is staged but ⚠ its §1 rests on §1.-149's attribution, which `PROBE_P67A.md` FALSIFIED — **re-derive its object from the compiled model before running it.** Its real grounds: the `UP-belief` tier-3 row, the perceived/realized wedge, the FX `alpha_s_uip` leg (P65), and — measured at P67B — **`rKB_hat` as a belief PV of the user cost**, which owns the residual 28× magnitude gap on `eps_pibar_au`/IB |
| P69 | housing house-price legs `a_ih_ph`/`a_ih_pnew`/`c_eg` | staged in R4 §3. ⚠ the ONLY step with a **data precondition** — an ABS house-price series must clear `get_series` first. Scope that before writing the rule |
| P70 | consumption-remainder — the NW-L wealth/HtM/DSR legs, and P63 §5(2)'s ToT real-income object | staged in R4 §3 |
| P68 | supply / `kappa_xq` | ⛔ **KILLED, §8** — do not re-attempt as-is |

## §4 THE FAILURE MODE THAT HAS COST EVERY PASS-1 THIS LADDER

**Six consecutive steps failed their first pass on something other than the economics**, and five
were the same class: **a twin object is not production's object, and the rule matched VALUES
without checking OBJECTS.**

| step | what was assumed | what it actually was |
|---|---|---|
| C-3 (§1.-142) | `pibar_au` is exogenous | **endogenous**; a licence stood for weeks on it |
| P65 | `alpha_s_uip` multiplies the long rate | `pv_i_uip` is a **BELIEF-VAR PV over twelve states**; four walls failed incl. a ruled SIGN |
| P65 | `alpha_s_pi`/`alpha_s_rlong` port | they multiply **DIFFERENTIALS** whose foreign half the twin lacks — priced at **t = −3.34** |
| P67A | the anchor cluster is belief's | **`b_pibar_au` DOES NOT EXIST** (grep = 0); the real lever was a Fisher term in the user cost |
| P68 | `g_world` de-drifts `AU_WDR_L` | the twin's rate is **0.519 %/q**, not production's 0.75 |
| P68 | potential can carry the level | production's potential is **model-generated**; the twin's is **MEASURED**, so the leg would double-count |

**THE RULE THIS BUYS: before porting a coefficient, read the EQUATION that defines what it
multiplies, on both sides.** `python3 dynare/aux/model_facts.py <name>` gives the value; only the
`.mod` gives the object. **A value that matches proves nothing.**

## §5 THE GUARDS — run all six after any step

```
python3 dd_twin/aux/check_provenance.py        # V  every live coefficient carries a provenance tag
python3 dd_twin/aux/check_twin_claims.py       # T  absence-claims in dd_twin sources vs the compiled twin
python3 dd_twin/aux/check_twin_structure.py    # X
python3 dd_twin/aux/check_ledger_freshness.py  # L  NEW §1.-156 — no ledger row licenses on PAID grounds
python3 dd_twin/aux/check_claim_names.py       # R  NEW §1.-159 — model-state claims in rules name REAL objects
python3 dd_twin/aux/check_cherrypick.py        # S  NEW §1.-161 — a block-defined equation SURVIVED into the joint model
python3 dd_twin/aux/check_equivalence.py       # Z  EXPECTED to FAIL (pinned at 14, live 27) — a diagnostic, not a gate
```
⚠ **Check R's stated limit: it checks EXISTENCE, not correctness.** It would have caught C-3 and
`b_pibar_au`; it would NOT have caught P65's `pv_i_uip` mis-mapping.
⭑ **CHECK S CLOSES THE HALF OF CHECK J'S BLIND SPOT THAT BIT THIS LADDER** (§1.-161). Check J
compares LOADINGS and cannot see "the coefficient is fine but the state never moves"; Check S
compares WIRING — a variable a block gives an equation to must be ENDOGENOUS in the joint model,
or the cherrypick dropped it and `aggregate()` is reading a data path. **Verified by
reconstructing the P68 pass-3 state, where it detects both dead channels**, not by synthetic
controls alone. ⚠ Its stated limit: it proves an equation SURVIVED, not that it is correct, and it
still cannot see a state that is endogenous but never excited by any shock — that remainder is
Check J's variance gap and is still open (driver §7.6).

## §6 STANDING TRAPS
- **`pgrep -x MATLAB`** never matches — the process is `MATLAB_maca64`.
- **`dyn_ols` cannot parse a constant expression inside an equation** (`au_g_g/100`). Every ported
  form with an explicit drift hits it; use a direct OLS for the native comparator (P66).
- **The equivalence battery's pass-1 probe scale steps down** and PRINTS the scale (P66). A unit
  innovation is not safe on a persistent host.
- **A new state must be CHERRYPICKED**, or `aggregate()` silently resolves it as exogenous from
  the dbase and the channel is dead (P68 pass 3).
- **`AU_YSTAR_L` is built in BOTH `build_dbase.m` and the model** — change one and WALL 1 fails.
- Scripts run with **CWD = the block's own directory**; `run_step.sh` handles this.

## §7 OPEN FOR THE PRINCIPAL — none enacted
1. **T7** reads −0.01630 vs `|.| < 0.01` since P66. Ruled at §1.-157 as not a K1 (it is a
   baseline-level wall with its own token branch, and on HISTORY the criterion reads −0.00011),
   but the §1.-103 baseline item behind it is still open.
2. ✅ **PARITY 2's T5 decay is STOPPED (§1.-161), though the wall is not replaced.** Its
   reference now READS `AU_YER`'s component list from the compiled identity and asserts it covers
   every one, so a new term makes the wall **say so, by name**, instead of failing numerically and
   being re-derived by hand a fifth time. It reports `AU_YER's identity carries 8 components; the
   reference models 7 and declares 1 exogenous (AU_REST_DEM)`. ⚠ **Still open:** whether the
   one-unknown design should be replaced outright — that IS a wall replacement and is not taken
   unilaterally.
3. **There is no FOREIGN BLOCK in the ladder.** `UP-financial` cannot be closed by coefficient
   porting at all (§1.-157); its count is a FLOOR. Adding one needs new bridge data.
4. **§1.-84's common-trend work** — `AU_WDR_L` needs ONE rate across history, projection and the
   trend switch. **P68 is blocked on it** (§8).
5. **C-4, the NAIRU's law** — §1.-76 measured the circularity; porting an AR law onto a
   gap-identified NAIRU makes it dynamic, not structural. **Needs a ruling, not a port.**
6. **Check J's variance blind spot, REMAINING HALF.** Check S (§1.-161) now catches a state
   wired exogenous by a missed cherrypick. It does NOT catch a state that is properly endogenous
   but never excited by any shock in the battery. Closing that needs a leg comparing a state's
   VARIANCE across the shock battery — a guard change, and still your call.

## §8 P68, KILLED — READ BEFORE RE-ATTEMPTING
`DECISION_RULE_P68.md` §7–§9; evidence `p68_killed/` (`p68_code.patch` is the full reverted diff).
Production's `ln_wdr_dd` is SS = 0 **because its `dln_wdr` has SS = `g_world` exactly**. The twin's
`AU_WDR_L` has **no single rate**: historical mean ~1.09 %/q, projected `'bgp'` 0.519 %/q,
trend-OFF flat. Five passes each hit that one fact from a different side — the last got the chain
fully green and still diverged the PINNED trend-OFF fixed point at 5.981e-06.
**Re-attempt only after ruling §7.4, or by driving the capacity state from the SHOCK instead of
reconstructing it from `AU_WDR_L`'s level** (which needs a second `eps_wdr` instrument in
`shock_defs` — K6-adjacent, so a decision).

## §9 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. No wall widened, no band moved, no
licence granted without the principal. Comparator bands are WARNINGS; gate walls BLOCK
(CLAUDE.md). Mark claims `[stated]` / `[inferred]` / `[assumed-absent]` and never present an
inference with the confidence of a measurement. **Record a kill as fully as a landing** — this
ladder's most valuable findings came from steps that failed.
