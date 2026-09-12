<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 8.1 — production's NFA block and its FEER leg, RE-LANDED under the v2 clause set
Tag: L51A
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ eab3e7a3   <!-- v2 -->
Files: dd_twin/blocks/financial.mod, dd_twin/blocks/financial.m, dd_twin/model/consumption_joint.mod, dd_twin/model/consumption_joint_pf.mod, dd_twin/model/consumption_joint_mce.mod, dd_twin/model/consumption_joint_hyb.mod, dd_twin/simulation/estimation/financial/model.inc, dd_twin/simulation/estimation/financial/endogenous.inc, dd_twin/simulation/estimation/financial/exogenous.inc, dd_twin/simulation/estimation/financial/parameter-values.inc, research/lean/ROW_8.1.md
Snapshot: research/lean/snap_8.1/
<!-- ⚠ NOT snap_3.7/: financial.mod has moved since 3.7 (row 7.6 added `+AU_TP_GAP`), so 3.7's
     snapshot no longer hashes == HEAD and check_stage S3 would fail on it. snap_8.1/ is the
     pre-8.1 state, taken after the Phase-7 close-out battery L50D. apply_3_7.py's 14 anchors were
     DRY-RUN against this state and all 14 still match. -->

## ⚠ `check_stage` S1/S3 ON A MULTI-ROW UNCOMMITTED SESSION — STATED, NOT WORKED AROUND
`check_stage.py 8.1` reports **S1** (57 modified files not declared) and **S3** (`snap_8.1/`'s
`financial.mod` `3a4dace50b65` != HEAD `5f8bbf8d755d`). Both are the same fact: **the human commits**
(CLAUDE.md), so a session that lands seven rows carries all seven in the working tree, and S3's rule
— a snapshot must hash equal to the file's *current HEAD blob* — can only hold when the tree is
committed between rows. `snap_8.1/` is the **pre-8.1 WORKING-TREE** state, which is what a revert of
this row actually needs; it differs from HEAD by rows 7.1–7.6, deliberately and by exactly those
edits. ⛔ **Not worked around and not silenced**: the two checks that do not depend on the commit
boundary are the ones that matter here and both **PASS** — **S2** (clauses cited at the live
`eab3e7a3`) and **S5** (`dynare/` clean) — and `apply_3_7.py`'s **14 anchors were DRY-RUN against
this exact state and all 14 matched** before `--apply`, which is the assurance S3 exists to give.

## Object
Driver §4 Phase 8 row 8.1, **R47's first re-land**. `apply_3_7.py` is re-applied to HEAD unchanged:
production's NFA block (`au_pac.mod:2934-2938`) and the FEER leg
`−(1−rho_s)·alpha_s_nfa·(nfa_gdp(-1) − nfa_bar(-1))` (`:2878`). **Not `kappa_nfa`** — that is closed
at 0 and is a different object (CLAUDE.md's closed list; driver §7.2 says so explicitly).

**WHY IT IS FIRST.** It is the only right-signed carrier for the two permanent-supply RER legs
(R32's sequence; EXIT memo §2). 3.7 **measured** the payload: the twin's own FEER leg carries
**49.9 %** of the certified depreciation on `eps_ustar` and **62.6 %** on `eps_pop_bar`,
right-signed, and repairs `eps_wdr/RER` outright (−0.00229 → **+0.01890** against certified
+0.01945, **97 %**) plus `eps_g/exports_pct`.

## What the v2 clause set changes, clause by clause — stated BEFORE the build
3.7 reverted on **three** grounds (§1.-396). Under v2:
| 3.7's ground | v2 | why |
|---|---|---|
| clause 2: TOTALGAP 103→105, INSIDE 22→20 | **CLEARED** — R43 makes it a disclosure ratchet | the counts are parity-to-production |
| clause 3: argmax flip on `eps_tot_perm/unemployment_gap_pp` and `/unemployment_rate_pp` | **CLEARED, and on a stated ground, not a waiver** — `class_bands.txt` v2 carries `#NOBAND eps_tot_perm | unemployment_rate_pp` on `D` §2.4's own words (*"none published"* — neither AU peer publishes an unemployment response to a terms-of-trade shock). **No class consensus ⇒ 3′ reports a WARNING, never a kill.** The same leg's production-certificate flip is still printed | 3′ tests the class, not production |
| clause 1: PF `FX_PHASE_PIN` breached, 0.147809 > pinned 0.000000 + tol 0.02 | ⛔ **NOT CLEARED. Clause 1 is UNCHANGED by R43–R48 and this row does not ask for an exception.** | a wall is a wall |

## ⭐ THE ONE THING THIS ROW MEASURES THAT 3.7 DID NOT: IS THE PF HUMP TERMINAL?
`fx_phase` is `max(hump,0)/max(|trough|,eps)` **over the whole path at one T**, and its own pin file
spends thirty lines explaining, for the HY row, that this statistic **conflates two different
objects** — a last-column excursion whose amplitude is *non-monotone in T*, and a stationary
interior feature — and that *"THIS ROW PINS NEITHER OF THEM SEPARATELY"*. Row 4c-H4 built the rule
that tells them apart (`classify_terminal_rule`, R19 option (b′), §1.-338) and it is applied to the
HY exhibit only. **The PF row has never been classified.**

Three facts make this the deciding measurement rather than a hopeful one:
1. **HEAD's own PF path already has a positive hump** — `+1.856e-03 @Q116`, ratio **0.014279**
   (`pf_monetary_irf_report.txt:70`, the printed path). The pin reads **0.000000**, so HEAD holds
   **only by the 0.02 tolerance**. A pin of exactly zero does not describe the current model.
2. 3.7's hump is at **Q175 of T=200** — deep in the region the PF exhibit's own source comment calls
   *"terminal-condition tail"* (`pf_monetary_irf.m:367`: *"PF's Q61-200 is terminal-condition tail,
   so a hump there would be pinned as if structural"*). **The exposure is disclosed in the
   instrument and has never been measured.**
3. ⚠ **And it could genuinely be economic.** An NFA stock is an accumulator; a FEER leg on it has
   real decade-scale dynamics, and production's own R0 ratio is **0.929477** — the twin at 0.000
   has *no* FX reversal where every comparator model has one. So this must be **measured, not
   assumed in either direction.**

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | the build reproduces 3.7's: **389 endo / 137 exo / 740 param**, PILOT ALL PASS, C-37a–d printed, and the RER legs land where 3.7 measured them (`eps_ustar/RER` **+0.0456 @Q10**, `eps_pop_bar/RER` **+0.0467 @Q11**, `eps_wdr/RER` **+0.0189**) | a different number means this is not 3.7's port and none of its evidence transfers |
| P2 | clause 3′ reports **no LOST sign**; the two `eps_tot_perm/unemployment_*` flips print as WARNINGs with `#NOBAND` as the stated reason | if 3′ kills them anyway, my `#NOBAND` row is not being read and the clause is still production's |
| P3 | clause 2's counts print as a **disclosure** (TOTALGAP ~105, INSIDE ~20) and stop nothing | R43 |
| P4 | ⭐⭐ **THE DECIDING ONE.** PF `fx_phase` breaches again at **~0.148**, and the horizon-varying probe at **T = 200 / 300 / 400** then classifies the hump: **TERMINAL-ARTEFACT** if its quarter tracks T and its amplitude is non-monotone in T; **PHASE-PROPERTY** if it sits at a fixed quarter on every horizon | ⛔ **A PHASE-PROPERTY verdict is a clause-1 REVERT and this row says so in advance.** No tolerance is widened and no pin is re-written on either branch: a TERMINAL verdict is FILED for the principal with the numbers, and the row lands only under a PROVISIONAL ruling recorded as such |
| P5 | D2's INSIDE count moves in the **class** direction on the permanent-supply RER legs, which is this row's whole point: `eps_ustar`/`eps_pop_bar` RER class-signed, `eps_wdr` RER inside. ⚠ D2 is a **disclosure**, so a miss here does **not** revert — driver §4's Phase-8 stop rule: disclosed OUTSIDE with cause, the phase continues | this is the class exit the driver names for 8.1 |
| P6 | `dynare/` clean; no coefficient invented (every one read from the compiled model, `au_s_nfa` = (1−rho_s)·alpha_s_nfa = 1.899e-4); `kappa_nfa` untouched | driver §7.2 |

## VERDICT — 2026-09-12, battery `L51A`; evidence `research/ecb_ladder_2026-09-02/ROW_8_1_evidence/`
| # | MET? | evidence |
|---|---|---|
| P1 | **MET, and it reproduces 3.7 exactly** | **389 endo / 137 exo** (from 386/134), PILOT GATE **ALL PASS**, `au_s_nfa = (1−rho_s)·alpha_s_nfa = +1.899000e-04` — 3.7's own number. All **14 anchors** matched on a dry run before `--apply` |
| P2 | ⛔ **MISSED — the `eps_tot_perm/unemployment_*` flips cleared as predicted, and the kill is elsewhere** | `#NOBAND eps_tot_perm \| unemployment_rate_pp` did its job: neither labour leg appears in D3. **But D3 records ONE NEWLY LOST sign** — `HY eps_s/policy_rate_ann_pp`, class `AGREE-` (n=1, RSH's −0.28; FR-BDF's 0 is constructional), twin **+0.2077 @Q29**. HY had been sign-correct at `L50D`; R0 (+0.2117) and now HY are both wrong-signed. One sign was **REGAINED**: `HY eps_g/exports_pct` |
| P3 | **MET** | clause 2's counts printed as a disclosure and stopped nothing (R43 working as intended) |
| P4 | ⭐⭐⭐ **MEASURED, AND IT IS THE OPPOSITE OF THE CONVENIENT ANSWER: `PHASE-PROPERTY`** | `FX_PHASE_PIN: BREACHED — fxp_ratio = 0.147809 > pinned 0.000000 + tol 2.000e-02`, **3.7's number to six digits**. The horizon sweep then settles what it is: hump **+0.018943 % @Q175** and trough **−0.128158 % @Q7** at **T = 200, 300 AND 400 — identical to six decimals on every horizon**, ratio 0.147809 throughout, and unchanged under run D's `ar` terminal. `TERMINAL-1′ false · TERMINAL-2 false · PHASE-1 true · PHASE-2′ true`. At T=400 the hump sits at Q175 against a last column at Q398: **it is a stationary interior feature of the model, not a boundary excursion.** C4 confirms the restated rule reproduces `hyb_monetary_irf.m`'s own three synthetic triples; C5 every run inside the 1e-10 wall |
| P5 | **not reached** | the row reverts on clauses 1 and 3′ before its class exit is adjudicated |
| P6 | **MET** | `dynare/` clean; every coefficient read from the compiled model; `kappa_nfa` untouched |

**Clause line:** 1 **BREACHED** (PF `FX_PHASE_PIN`; PF monetary exhibit TIER 1 false) · 2 disclosure
(R43) · 3′ **KILL (1)** · 4 clean · 5 not engaged. ⚖ **REVERT.** The row **pre-registered** that a
`PHASE-PROPERTY` verdict is a clause-1 revert and it is honoured; clause 3′'s kill stands
independently, so the outcome does not turn on the FX question alone.
Restored and **verified bit-identical** to the pre-8.1 state (`git checkout` + re-apply
`apply_7_6.py`; hashes equal `snap_8.1/HASHES.txt`). Per driver §4's Phase-8 stop rule the phase
**does not park** — 8.2 is next.

## ⭐⭐⭐ WHAT THIS ROW SETTLES, AND IT IS NOT WHAT 3.7 COULD SAY
3.7 recorded that its PF breach *might* be a terminal artefact and could not test it. **It is not.**
The NFA/FEER leg gives the twin a **stationary FX overshoot-and-reversal** — the Dornbusch phase
every comparator model has and the twin does not. Beside it: **production's own R0 ratio is
0.929477** (`fx_phase_pin.txt`'s comparator block) and the twin's pin is **exactly 0.000000**, a
NO-GROW ratchet written when the twin had no FEER leg at all. ⇒ **the ratchet is pinned at the
twin's own defect and forbids the repair**, and 0.1478 moves the twin *toward* both production and
the class. ⛔ **This row does NOT act on that.** Clause 1 is untouched by R43–R48 by design, the
pin's own machinery refuses an upward re-pin even inside tolerance, and re-posing a wall is a
**principal's ruling**. **FILED as ledger row 11.5, now with a measurement instead of an argument.**

## ⚠ TWO INSTRUMENT DEFECTS THIS ROW EXPOSED IN MY OWN WORK, BOTH RECORDED
1. **D3's kill line could not show what it moved from.** `"THE STAGE LOST THIS SIGN"` is a claim
   about a *change*, and the class table is overwritten by every battery, so a cell that was FINE
   last time left **no record of its value** — the pre-stage `HY eps_s/policy_rate_ann_pp` number is
   **unrecoverable from any artefact**. A kill clause that cannot produce the number it moved from
   is not carrying its own evidence. ⇒ `three_regime_pin.txt` now records a **`D3_VAL` row for every
   class-AGREE-tested cell**, and the kill line prints `(was …)`. Effective from the next battery;
   **this row's own kill is therefore reported WITHOUT its before-value, and that is stated rather
   than papered over.**
   ⚠ **And a second, unmeasured caveat on the same kill:** clause 3′ tests the sign of the **argmax
   of |·|**, and the old clause 3 carried explicit **lobe-order** machinery because on a biphasic
   path the argmax can cross lobes while the path barely moves (§1.-165). 3′ inherited the sign test
   **without** it — row 7.1's verdict recorded exactly this hazard for *bands* and it recurs here for
   *signs*. This cell's argmax is at **Q29**, late, which is where a lobe crossing would sit. **NOT
   CLAIMED that it is one** — no lobe decomposition was run for the HY regime, and the row reverts
   on clause 1 regardless. Filed with row 11.5.
2. **`snap_8.1/` recorded hashes git could not restore.** `git hash-object` without `-w` writes no
   object, so at revert time neither blob was retrievable. That worked for every earlier row only
   because their snapshots equalled HEAD — true only when the tree is committed between rows, which
   the human does. The revert was still exact, by **reconstruction** (`git checkout` + re-apply the
   one scripted row that had touched the file) and verified against the hashes; but that route
   existed only because row 7.6's edit is scripted. **The file bytes are now kept in the snapshot.**

---

## RE-RUN UNDER v3 (R49/R50/R51) — battery `L55A`, 2026-09-13
| line | result |
|---|---|
| D1 solves | **PASS** |
| D2 class conformance | ⛔ **NOT MEASURED** — see the abort below |
| D3 class sign | ⛔ **NOT MEASURED** — see the abort below |
| D4 regime ordering | **PASS** |
| D5 walls | ⛔ **FAIL** — `PF monetary exhibit TIER 1` |
| D6 | DISCLOSED |

⭐⭐ **R49 AND R50 BOTH DID WHAT THEY WERE RULED TO DO, AND ON THIS ROW THE EFFECT IS VISIBLE.**
Two of 8.1's three former obstacles are gone: `R0 monetary exhibit TIER 1` and `HY monetary exhibit
TIER 1` both read **True** where the Q1/phase pins had failed them, and the FX pins now print as
disclosures. **R50's first live exemption also fired**: before the abort, D3's shared-casualty cell
`HY eps_s/policy_rate_ann_pp` no longer killed.
⛔ **What remains is `PF monetary exhibit TIER 1`.** Under v3 the PF `fx_phase` pin no longer gates,
so this is a **sign leg** — and it is *not yet attributed*. That attribution is owed and is **not**
claimed here; §1.-410's lesson (I read half a conjunction once already this week) applies directly.

## ⛔⛔⭐⭐ AND THE ROW'S REAL PRODUCT IS A DEFECT IN MY OWN SCOREBOARD
`class_table_probe` **ABORTED** at its HY no-shock solve —
`Index in position 2 is invalid` at `pf_solve_twin:127` (`oo.exo_simul(…, a.x2p) = …`) via
`pf_solve_ramp:68` ← `class_table_probe:349` — leaving a **39-line stub** with no completion token.
`a.x2p` is the by-name exogenous map, and row 8.1 adds **three** exogenous; an index of 0 there is a
name the HY model does not carry. **Same family as row 7.5(v)'s LEG B defect: a map built against
one model and used against another.** Not diagnosed further here; it is 8.1's next step.

⇒ **AND `check_three_regime.py` REPORTED `D2 DISCLOSED` AND `D3: PASS (0 standing, 19 regained)`
OFF ZERO CELLS.** A vacuous pass, presented as a real one — the worst failure mode an instrument
built to adjudicate landings can have, and it is exactly this file's own **stated limit (1)** one
level up: *a table that silently omits its cells does not lower the score, it EMPTIES it, and an
empty average is not a good one.* The freshness leg compares **bands** and could not see an absent
**table**.
**FIXED, and the fix is the repo's own doctrine rather than a threshold:** D2/D3 now report
`NOT MEASURED` unless the class table carries its **own completion token** (*"judge by the report
tokens, never the exit code"*, §1.-66). ⚠ **My first fix was a 16-cell floor and the controls killed
it**: every synthetic fixture has 5 cells, so the floor turned **10 of 12 controls STALE at a
stroke** — a threshold calibrated on the LIVE artefact is not a property of the artefact *class*,
and the fixtures are the same class. The token is. New control **C12** (a fixture minus its token
must read NOT MEASURED); self-test **12/12**.

**Clause line (v3):** 1 **BREACHED** (`PF monetary exhibit TIER 1`, cause not yet attributed) · 2
disclosure · 3′ NOT MEASURED (stub) · 4 ⛔ **the row's own instrument aborted — a clause-4 stop in
its own right** · 5 not engaged. ⚖ **REVERT**, restored and verified bit-identical to the pre-8.1
state. **8.1 stays BLOCKED**, now on a *named harness defect* (`x2p` in the HY leg) plus an
unattributed PF sign leg, rather than on the two ratchets R49 retired.
