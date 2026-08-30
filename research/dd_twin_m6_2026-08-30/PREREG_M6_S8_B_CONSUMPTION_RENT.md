# PRE-REGISTRATION — **ITEM B: D3 PROPERLY SCOPED. `AU_DLN_C`'s RENT LEG + ITS IDENTITY CLOSURE.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 23a8a7a13680 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Driver `NEW_SESSION_PROMPT.md` §3B. Prior attempt: `FINDINGS_M6_S8_D3_CONSUMPTION_RENT.md` (REVERTED).
Acceptance test: **CHECK H**, built as item A this session (`FINDINGS_M6_S8_A_IDENTITY_HISTORIES.md`).

⛔ **THE ECONOMICS IS SETTLED AND IS NOT RE-OPENED.** The unit question is answered — **NO BRIDGE**,
on four independent lines (`FINDINGS_M6_S8_D3_CONSUMPTION_RENT.md` §3). This is a plumbing step.

---

## §1 ⭐⭐⭐ THE SCOPE IS BIGGER THAN THE HANDOFF SAID, AND CHECK H MEASURED IT BEFORE ANY EDIT

The D3 map lists **six** sites. Running the repair **in memory** — no file touched — and re-reading
Check H shows the six going clean and **five more residual-free identities breaking**:

| wave | identities | how reached |
|---|---|---|
| 1 | `AU_XDD`, `AU_B_H`, `AU_Q_NM_DEM_L`, `AU_YHAT_DOM`, `AU_Q_DIV_L`, `AU_Q_NMK_DEM_L` | read `AU_DLN_C` **directly** — and these are **exactly** the six, confirming D3's own arithmetic instrument was complete at the first level |
| 2 | `AU_W_H_GAP`, `AU_B_ROW` (read `AU_B_H`), `AU_X_RES_USE` (reads `AU_XDD`), `AU_YHAT_NM_DEM` (reads `AU_Q_NM_DEM_L`), `AU_YHAT_NM` (reads `AU_YHAT_DOM`) | **second round** |
| 3 | 13 `pe_*`/`pac_expectation` + `AU_HH_TARGET` | carry **no dbase history** (the pinned NOEVAL set) / rebuilt by `equation.evaluate` |

⇒ ⭐ **THE VERIFICATION SET IS 11, THE EDIT SET IS STILL 6.** Every wave-2 row is built in the *same
loop* as its wave-1 parent (`wH`/`bROW` in `fiscal.m`'s SCC loop, `XRES`/`YNMD` in `build_dbase.m`'s
M5 loop, `YNM` in its YDOM loop), so they follow **automatically**. Naming 11 sites would overstate
the work; verifying only 6 would understate the risk. **Check H verifies all 11 in two seconds.**

## §2 THE SIX EDITS

| # | file:line | what |
|---|---|---|
| 1 | `blocks/consumption.mod:706` | `AU_DLN_C = diff(log(AU_HH_COR)) + au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1));` |
| 2 | `blocks/consumption.m:148` | its history, rent leg **NaN-guarded to 0** (see §3) |
| 3 | `data/build_dbase.m:881` | ⚠ **`AU_XDD` MOVES INSIDE THE M5 LOOP.** Its rent leg needs `DW(t)`, computed there; its only in-file reader is `XRES(t)` at `:958`, **inside the same loop and after `KDWU(t)`**, so the move is clean. `AU_XDD` thereby joins the `nmd_const` fixed point |
| 4 | `data/build_dbase.m` `[H]` (`QDEM`) | `dC(t)` gains the rent leg inside the `m_cnr` bracket |
| 5 | `data/build_dbase.m` YDOM loop (`:1021`) | same; `DW` is fully computed by then, so no re-order |
| 6 | `blocks/fiscal.m:127`, `blocks/supply.m:535`, `:632` | re-point the inline `log(AU_HH_COR)` growth to `dbase.AU_DLN_C` |

⛔ **`build_dbase.m` CANNOT READ `dbase.AU_DLN_C`** — it runs before every block, and `AU_DLN_C` is
created in `consumption.m`. Sites 3-5 must recompute the rent leg inline, and it must agree with
site 2 **exactly**. That is the whole reason D3 was a data-layer change and not a one-line port.

## §3 THE ONE DESIGN DECISION, MADE BEFORE THE RESULT
`AU_YHAT_DW_GAP` is NaN before the M5 recursion's `i0`. Writing `AU_DLN_C = dlogC + rent` naively
would make `AU_DLN_C` NaN over that whole head - **shortening its panel**, which is exactly what
D3's control C7 was written to catch. So the rent leg is **NaN-guarded to 0**, matching
`build_dbase.m`'s own `fin = @(x) fillmissing(x,'constant',0)` convention already used on every
other leg of the same recursion. D3's amendment 2 blamed an initial-condition shift and was
**wrong**; this is not that fix - it is a panel-length guarantee, and P3 tests it directly.

---

## §4 PREDICTIONS
* **P1 - CHECK H RETURNS TO EXACTLY THE PINNED SEVEN.** After the pilot rebuilds the dbase,
  `CHECK H: PASS` with **0 unpinned breaches**, i.e. all 11 closure members back under the wall.
  ⛔ **This is the acceptance test D3 did not have. If it fails, the edit is wrong - not the guard.**
* **P2 - `param` STAYS 663 and `orig_endo` STAYS 240.** Both coefficients already exist in the joint
  model (D3's P3, verified). ⚠ **`aux` is NOT predicted** - it is a preprocessor outcome and has
  been the only wrong number in a pre-registration three times.
* **P3 - `AU_DLN_C`'s FINITE PANEL IS UNCHANGED**, 131 observations, first finite index unmoved.
  This is C7 as a *prediction* rather than a post-hoc explanation.
* **P4 - `coverage_map_pin.txt:44`'s FLAG CLEARS.** `yhat_dom | AU_YHAT_DOM | PORT` is flagged *"may
  be overstated"* precisely because production's `yhat_dom` reads the full `dln_c` including rent
  while the twin's reads the rent-free growth. Site 5 fixes that, so the row becomes a true `PORT`.
  ⭑ **COVERAGE does not rise** - the row was already counted; what changes is that the count becomes
  honest. Scoring this step on a coverage gain would be scoring it on a payoff it cannot deliver.
* **P5 - THE IRF EFFECT IS SMALL BUT NOT ZERO.** The rent leg has sd **2.150e-04 fraction/q**,
  **1.28 %** of consumption-growth sd. I predict `TOTALGAP` **stays at its pin of 99** and `INSIDE`
  at **12**, with **some** legs moving. ⛔ I do **not** predict a direction: this leg has never been
  live, and D3 never reached an IRF.
* **P6 - `AU_XDD`'s FIXED POINT STILL CONVERGES.** `build_dbase.m`'s `assert(abs(mean(YNMD)) < 1e-10)`
  holds with `AU_XDD` inside the loop. ⚠ **This is the prediction I am least sure of** and the one
  most likely to be wrong: `AU_XDD` now feeds `XRES -> QDEM -> YNMD -> DW -> AU_XDD`, closing a loop
  that was previously open. If it does not converge, that is a real finding about the recursion,
  not a bug to be forced through.

## §5 KILL CLAUSES - **and they will be honoured, not amended**
1. ⛔ **CHECK H not clean after the pilot ⇒ diagnose ONCE from its output, fix, re-run the pilot.**
   If it is still not clean after **that one** attempt, **B is reverted.** (D3 was reverted after
   two amendments; this budget is deliberately tighter because the instrument is now sharper.)
2. ⛔ **`PILOT GATE` not `ALL PASS` ⇒ revert.** No third attempt, no third amendment.
3. ⛔ **P6 fails (the fixed point does not converge) ⇒ revert and RECORD the non-convergence** as a
   finding about `build_dbase.m`'s recursion. That is a result, not a failure.
4. ⛔ **A ratchet regresses ⇒ port-disclose (3.4) if it is `TOTALGAP`/`INSIDE` moving on a faithful
   port; revert (3.5) if discretionary.** Either way run `diff_legs.py` and NAME THE LEGS -
   `TOTALGAP` is not injective.
5. ⛔ **`S02_overview.tex` in the same edit** if any count moves.

## §6 CONTROLS - counts measured BEFORE being written here (rule 20)
* **B-C1 (positive, RUN):** the in-memory repair takes the six from breach to clean -
  `AU_XDD` 3.31e-06->1.08e-19, `AU_B_H` 2.68e-04->6.94e-18, `AU_YHAT_DOM` 2.68e-04->1.39e-17,
  `AU_Q_DIV_L` 2.68e-04->3.33e-16, `AU_Q_NM_DEM_L` 1.57e-04->4.44e-16, `AU_Q_NMK_DEM_L`
  3.46e-05->5.55e-17. **The repair is proven correct before the first edit.**
* **B-C2 (structural, RUN):** the six direct readers of `AU_DLN_C` are **exactly** the six named,
  measured on the compiled joint model with a non-word-boundary regex, not `contains`.
* **B-C3 (negative, RUN):** repairing only the six leaves **five** wave-2 rows breaching - so a
  six-site repair with no closure check would still have been wrong. That count is why §1 exists.
* **B-C4 (structural, to write):** assert `pprod('chi_csup') == pval('au_chi_csup')` and
  `pprod('s_crent') == pval('au_s_crent')`, so the inline rent leg in `build_dbase.m` and the
  parameterised one in `consumption.mod` cannot silently diverge.
* **B-C5 (negative, to write):** assert `AU_DLN_C`'s finite count is unchanged (P3), so a leg that
  shortens the panel aborts the block rather than being discovered at a gate wall.

⛔ **AND THE LIVE OBLIGATION FROM ITEM A:** once B lands, `check_identity_histories.py --negative`
replays D3 onto a dbase that **already carries it** - a no-op, and the control would pass silently.
**The negative control must be re-pointed in the same commit as B.** Written down here so it is
not discovered later by a guard that quietly stopped guarding.
