<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b | repo-head: 1654160e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-11 -->
# NEXT SESSION — INSULATED BELIEF STATES (B1), THE LITERALS RE-POINTED (B2), THEN ROW 3.2 RE-BUILT ON THEM

**Paste everything below the line as the session prompt.**

---

You are continuing the AUSPAC dd-twin port (MATLAB R2026a + Dynare 7.0; read `CLAUDE.md` first). ⚖ **The principal's
standing instruction holds: finish it yourself, do not pause for review.** Rulings the work needs are yours to take as
§5(4) provisional rulings (options · taken · falsifier · reversal) in
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md` (APPEND-ONLY — a reversed ruling is struck, never edited).
**You may commit once per row** (register entry, ledger row, row file, evidence, snapshot in that commit). **Never push.**

## 0. Where things stand — re-derive every number, trust none of it
Read, in order: register `research/open project issues.md` §1.-384 … §1.-389; `research/model_build/dd_twin_port/lean/ROW_3.2.md`, `ROW_M11.md`,
`ROW_M12.md`, `ROW_BS1.md`; the scoping memo `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/SCOPE_BELIEF_STATES_2026-09-11.md` (**this
session executes its §3 recommendation**). One paragraph of context:

Row 3.2 (production's `pv_i_uip` literal replacing the twin's calibrated UIP shortcut) **reverted at its clause-3 dry
run** (§1.-386): payload `eps_i/RER` 9.7 % → 40 % of certified, but KILL (3) on `eps_g/RER`, `eps_g/exports_pct`,
`eps_pibar_au/exports_pct`, plus clause 2. **Phase 3's three-revert rule has ONE revert left.** M11 (§1.-387) put 87 %
of the wrong-sign `eps_g/RER` at the certified quarter on the literal's `AU_U_GAP` term reading the twin's REALISED u_gap.
M12 (§1.-388, read-only production probe) measured production's own `eps_g` appreciation at Q17 as RLONG 48 % + UIP 31 %
+ PRICE 15 % + NFA 6 %, with production's UIP leg APPRECIATING because it reads the insulated belief states `b_*(-1)`.
BS1 (§1.-389) showed the substitution is **standing**: the twin's joint model never includes the belief-core laws, so
every ported PV literal — including the LANDED `AU_PV_YH` and `AU_PV_U` (11 of 11 belief slots equal production's,
signed) — applies production's coefficients to realised states.

## 1. The rules of the ladder (unchanged; they bind every row)
- **Row cycle:** PREREG `research/model_build/dd_twin_port/lean/ROW_<id>.md` (≤ 60 lines; predictions WITH BANDS; ≥ 1 control that can be SEEN TO
  FAIL) → BUILD → `python3 dd_twin/aux/check_stage.py <id>` must PASS → RUN → VERDICT → **one `ladder-verifier` call on
  `opus`** (a second only when a STOP changes a conclusion) → FILE + COMMIT. The prereg is **immutable** once a run starts:
  correct it in the verdict, never in place. Edit row files by exact unique strings, never by line prefix.
- **Kill clauses:** `dd_twin/aux/STANDING_CLAUSES.md`. Clause 3 is scored by `dd_twin/aux/clause3_scan.py` (R26 = R14(ii)
  implemented). Clause 1 includes `fx_ok` ×3, `fx_phase` ×3, `FX_Q1_POS_PIN`, PF `pf_termpe`, BGP, PILOT GATE.
- **Before any battery, run the cheap dry run:** `zsh dd_twin/probes/clause3_dryrun.sh [--watch shock/leg …]
  [--probe FILE]` (~140 s; pilot → equivalence → scan; restores the tree; `--probe` runs a MATLAB file on the
  stage-applied model with `C3DRY_OUT` for its report). A dry-run PASS is "no clause-3 kill", never "the stage lands".
- **Battery:** `zsh /Users/davidstephan/Documents/AUSPAC/dd_twin/run_step.sh <TAG>` in the background; free tags start at
  **L63A**. One MATLAB process at a time. Revert = file copy from the row's snapshot, **never** `git checkout/restore/stash`.
- `dynare/` is read-only. Production is authority for values (`python3 dynare/aux/model_facts.py <name>`).
- **NOT AUTHORISED:** weakening a kill clause; widening any wall, tolerance or ratchet to make a stage pass (the ruled
  re-pins R25/R25a/R30 are the only licensed exception, run-written by `dd_twin/parity/repin_ruled_row.m`, armed per
  battery); re-opening §1.-368's cross-model FX-Q1 comparison; **re-opening the `AU_G_GAP` freeze** (`frozen_states_pin
  .txt:34`, M5/CLOSED — it needs a ruling about PRODUCTION; `b_g_gap` stays frozen at 0 and is disclosed); running an FX
  row "to see"; any CLAUDE.md closed item.
- The verifier has been right on every STOP this workstream has had. Hunt your own over-claims before it does: a claim's
  scope must equal what was measured; label `[inferred]`; name what the instrument cannot see.

## 2. ROW B1 — PRODUCTION'S 12 BELIEF EQUATIONS AS SIMULATED STATES, READ BY NOTHING (a null by construction)
**Object.** Emit production's insulated belief VAR (`au_pac.mod:2074-2110`, **12 laws**: `b_yhat_nm`, `b_g_gap`,
`b_s_gap`, `b_s_gap_lag`, `b_q_m_gap`, `b_yhat_nmk_gap`, `b_yhat_dw_gap`, `b_i_gap`, `b_i_gap_lag`, `b_pi_au_gap`,
`b_u_gap`, `b_yhat_us`) into the JOINT model as new prefixed states (e.g. `AU_BS_*`).
**Construction facts, verified 2026-09-11 in code — re-verify, line numbers drift:**
1. **Generator.** Extend `dd_twin/aux/make_belief_core.py` (its `E` list, ~:271-400, is the template; coefficients are the
   existing `bc_*` parameters in `belief_core_vals.inc`). Emit NEW files (e.g. `belief_state_decl.inc`,
   `belief_state_eqns.inc`); never touch the existing core files, which the BLOCK models use for minting.
2. **Where production reads REALISED inputs, read the twin's LIVE states:** `AU_PI_M`, `AU_PIBAR`, `AU_DPCOM` — NOT the
   generator's three companion AR laws for them (those would cut production's realised-price feed through `b_pi_au_gap`,
   M12's correction). `piQ` is DATA-blocked (drop its α_pc = −0.0002 leg, disclosed). Keep every unit bridge visible
   (the core's `/100` on `AU_YHAT_US`, `AU_S_GAP`; `100*AU_DPCOM`; `bc_okun_map`).
3. **⛔ One residual per equation.** `dd_twin/parity/twin_baseline.m:108` runs `calibrateresiduals`, which requires each
   residual to appear in exactly ONE equation (the recorded abort at `hyb_monetary_irf.m:169`). So production's SHARED
   shocks (e.g. `eps_i` in both the live rule and `b_i_gap`) **cannot be one twin varexo**: every `AU_BS_*` law gets its
   OWN residual (`res_bs_*`). In B1 none is fired — which is what keeps B1 a null.
4. **Wiring.** Include the new files in `dd_twin/blocks/consumption.mod` (decl near the core's `@#include` ~:146, equations
   near ~:458); add every `AU_BS_*` name to `consumption.m`'s `cherrypick()` list (~:1156) — **a name missing from that
   list reaches the joint model as a VAREXO while every gate stays green** (Check F3 / Check S) — and add a C-control that
   asserts each arrived in the cherrypicked `model.inc`. Histories: set `AU_BS_*` on `dbase` before the
   `dbase_updated` save (~:1226); zero histories are acceptable for B1 **only** because nothing reads the states.
5. **Guards that will move:** `check_twin_structure` X-S2 will list unread `AU_BS_*` names (adjudicate in its pin, naming
   B2 as the reader); endo +12 moves the twin's `mod_sha1` (Check PP needs the landing battery's token; Check U's twin-triple
   restatements); run the full `zsh dd_twin/aux/run_guard_sweep.sh` after the battery and account for every change.
**Predictions (write bands):** endo +12, exo +12 (the `res_bs_*`), param unchanged; PILOT GATE ALL PASS; every scored leg
unchanged **within the §1.-305 compile floor** (two compiles of a byte-identical joint model diverge ~4e-10 at Q1 and up
to 0.46 on `AU_E_L` at Q200 — so NOT byte identity); clause 3 no kill; TOTALGAP/INSIDE unchanged.
**Controls that can fail:** each `AU_BS_*` law's coefficients equal production's, SIGNED, slot for slot (extend
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_BS1_evidence/bs1_check.py`; its v1 mistakes are listed in `ROW_BS1.md`); all 12 states
endogenous in the joint model; a negative control — drop one name from the cherrypick list on a scratch copy and show the
C-control fire. Dry run first, then the battery, then LAND.

## 3. ROW B1b — THE CERTIFIED SHOCKS FIRE THE BELIEF RESIDUALS (a scoring-instrument row; still a null)
Production's shocks update beliefs (`b_i_gap` has `+ eps_i`, `b_s_gap` `+ eps_s`, `b_yhat_nm` `+ eps_q`, `b_yhat_us`
`+ eps_q_us`, `b_pi_au_gap` `+ eps_pi`, `b_yhat_dw_gap` `+ eps_q_dw`, `b_g_gap` `+ eps_g`). In the twin that means each
shock arm in `dd_twin/parity/shock_defs.m` fires the matching `res_bs_*` **beside** its live residual, in the right unit
class. Mapping (candidates in `SCOPE_BELIEF_STATES` §2 — verify each): `eps_i`→`res_AU_I_GAP`+`res_bs_i_gap`;
`eps_s`→`res_AU_S_GAP`+`res_bs_s_gap`; `eps_q`→`res_AU_EPS_Q`+`res_bs_yhat_nm`; `eps_q_us`→`res_AU_YHAT_US`+`res_bs_yhat_us`;
`eps_pi`→`res_AU_PI_GAP`+`res_bs_pi_gap`; `eps_q_dw`→`res_AU_YHAT_DW_GAP`+`res_bs_yhat_dw_gap`; `eps_g`: **`res_bs_g_gap`
NOT fired** (frozen, disclosed); `eps_q_m`: no twin counterpart. **No arm fires more than one residual today** — check that
`shock_run_arm.m` handles a list, and that normalisation (`shock_base_of`) is untouched. **Because nothing reads `AU_BS_*`
yet, this row must leave every scored leg unchanged within the floor — a second null, and its control.** Take the unit
mapping as a provable table (production `b_*` class vs the twin state's class, from `make_belief_core.py`'s `CORE`), not
by name. If any mapping cannot be made faithful, rule it (§5(4)) and disclose.
⚠ **Open question to MEASURE before B2, not assume:** what history do the belief states need? Production's `b_*` are
unobserved; find how production initialises them for simulation (its forecast harness / `dynare/forecast/`) before
choosing zeros, a filtered path, or the belief law run on observed forcing (`belief_core_dbase.m`'s idiom).

## 4. ROW B2 — RE-POINT THE TWO LANDED LITERALS ONTO THE BELIEF STATES
Re-point `AU_PV_YH` (read by `AU_HH_TARGET`) and `AU_PV_U` (read by the wage equation) from the live `AU_*` states onto
`AU_BS_*`, slot for slot, coefficients byte-identical (the realised terms production itself reads — `piQ`, `pi_m`,
`dln_pcom`, `yh_ratio_hat` — stay realised, as in production). **This is a LIVE change to LANDED rows** (stage 8a / T16;
row 4a-B3): its own prereg with named clause-3 risk legs (the consumption and wage legs across all shocks), dry run
first, full battery, revert by file copy on a kill. It does NOT spend Phase 3's budget — say so, and budget for it anyway.
Record what the landed rows' own adjudications claimed and what changes.

## 5. ROW 3.2 RE-BUILT ON THE BELIEF STATES — PHASE 3's LAST REVERT
Write `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2b.py` from `apply_3_2.py` (anchors asserted once; the literal's 15 terms
unchanged except that its belief slots read `AU_BS_*`; the realised `pi_m`/`dln_pcom` terms and the foreign term stay live).
**Pre-register BEFORE any run: a dry-run clause-3 KILL counts as Phase 3's revert #3 — it re-parks Phase 3 and the workflow
goes to its Exit with a finding** (`research/model_build/dd_twin_port/WORKFLOW_dd_twin_COMPLETION_2026-09-08.md` Tier 3). Predictions to write,
from the evidence: `eps_g/RER` — with `b_g_gap` frozen the belief states barely move on `eps_g`, so the UIP leg carries
only the realised-price feed through `b_pi_au_gap` — M12 says that split is UNMEASURED, so predict with an honest band and
`--watch` it; `eps_g/exports_pct` and `eps_pibar_au/exports_pct` were never decomposed (M11) — they are the named risks;
`eps_i/RER` payload band from 3.2's own dry run (−0.526 @Q7 on realised states). Use `--probe` with a decomposition like
`dd_twin/probes/w32g_uip_probe.m` to see the split in the same run. On a dry-run PASS: the battery **armed**
`DD_TWIN_REPIN_RULED="R25a:fx_q1_pos_pin.txt,R30:fx_q1_pos_pin.txt"` (R25's scope token lives in the appended amendment
row R25a; the verb refuses anything outside `[repin: … R0,PF]` / `[… HY]`, one-shot per regime). Expect the `fx_phase`
ratchets and `fx_ok`'s sign/window legs to be checked unarmed — they are not covered. Land only if every clause passes.

## 6. Stop conditions
Stop and write the finding (register entry + ledger) if: B1 or B1b cannot be made a null within the floor; a unit mapping
cannot be made faithful and no ruling can honestly take it; B2 reverts and its kill is not understood; or 3.2 reverts
(Phase 3 re-parks). A stop with a measured reason is a valid outcome — never soften a clause to avoid one.

## 7. Report at the end
Per row: the commit, the verdict, the verifier's STOPs and what changed. Then what is left and which rulings (if any) are
the principal's.
