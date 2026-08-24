# FINDINGS P64 — STEP 8 under R3 (exports and imports re-specified as production's growth-form ECMs): ✅ LANDED on pass 3, after two amendments and one falsified diagnosis

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P64): 0300e7bc978c… | repo-head: d1e7a1f3 | written: 2026-08-24 -->

Rule `DECISION_RULE_P64.md` (+ §4 written between passes 1–2 and §5 between 2–3); evidence
`p64_step/` (`pass1/`, `pass2/`, pass 3 at top level; twin object 155/51/50/300;
`p64_code.patch` cumulative; `p64_hist_probe.m` + its report).

## §1 SCORED

| | outcome |
|---|---|
| P64-A | ✅ every chain wall; `EXPORTS BLOCK: PORTED`, `IMPORTS BLOCK: PORTED`, both `PORT LANDED : true`; `PILOT GATE: ALL PASS`; `PARITY 2: ALL WALLS PASS`; WALL 6 lost the two mint rows as predicted |
| P64-B | ✅ `PF PHASE-2 PROBE: PASS` — LIVE terminal fixed point **1.335e-15** (P63: 3.566e-14), historical seed 9.072e-12 / fixed point 1.172e-13, both inside the unchanged 1e-10 wall |
| P64-C | **`DEFECT 23 → 18`**, INSIDE 4 → 8, NEAR 13 → 17, UNPORTED 84 → 85. The pinned `eps_tot_perm/exports_pct` DEFECT **RETIRED** as predicted, and four more with it (`eps_ustar`/M, `eps_g`/C, `eps_g`/IH, `eps_tot_perm`/IH). ⚠ **`exports` 12 → 11 and `imports` 9 → 8 — a fall, but far short of the rule's implied collapse**: the two blocks still carry 19 attributed legs between them, now on speeds-and-basis grounds the port did *not* address (see §2). `eps_g/imports` moved but stayed DEFECT (cert −0.533 @Q15 vs twin +0.801 @Q5) — direction was explicitly not predicted |
| P64-D | ✅ dims 155 endo (−6: two `pac_expectation` + four `pe_*`/target objects retired, four new states added), exo 50 (+1: `AU_QM_TREND` became exogenous), param 300 (−1) |
| — | ⭑ **`PHASE ATTRIBUTION: 25 of 25 LOCALISED, 0 MULTI-SOURCE, 0 OPEN`** (P63: 20 of 25, 5 MULTI-SOURCE). Not a registered prediction; the largest single move in the diagnostic this step produced |

## §2 WHAT THE STEP MEASURED BEYOND THE PREDICTIONS

1. ⛔ **§4(2)'S DIAGNOSIS WAS WRONG AND IS WITHDRAWN.** Pass 1's PF break was attributed to
   `AU_QM_TREND` being an endogenous deterministic drift; pass 2 made it exogenous and the
   historical leg went **2.048e-03 → Inf**, i.e. worse. The probe (`p64_hist_probe.m`) then
   measured the actual state of affairs: every trend driver *is* flat under trend-OFF (the fix
   did what it claimed, and is kept on its own merits — an endogenous drift that ignores the
   trend switch is the §1.-82/§1.-84 defect either way), **and the trend-OFF seed solve passes at
   relres 3.882e-14 in 8 iterations**. The model was never the problem.
2. ⭑ **The real cause was the GUESS, and the carrier is a P63 object.** The `Inf` was at the
   2T = 400 fixed point reached by a single `pf_grow_continue`. On the historical solve the export
   target swings **+4.149 → +5.628 → +4.255** log points while every other driver is flat — that
   is P63's capacity accumulator `AU_QNM_CYC` at `au_w_x_res` = 0.5158, **six times** the weight it
   carried at P63 (consumption's φ_fo slice, 0.0826). P63 measured that chain parks, but on the
   trend-ON *backward* model. R3's own pattern: each port exposes what the previous one's weight
   was hiding. Fixed by giving the historical leg the **ramped seed the live leg has used since
   §1.-88** — whose comment already records the general finding. **No wall moved**: `RELWALL`
   stays 1e-10 and every assertion is the one that was there.
3. ⚠ **THE PINNED STAGED-ATTRIBUTION TABLE HAS MOVED, AND IT IS REPORTED RATHER THAN ABSORBED**
   (§1.-107). `PESTARH` is now printed. LEG C rows 1–3: P63 1.753e-05 → P64 4.958e-05. Rows 4–5
   (`+ MCE-own aux init`, `+ terminal PE`): P63 6.254e-06 / 8.290e-06 → **NaN / NaN**. Diagnosed,
   not guessed: `hz` is set to `NaN` unless `dT0.ok && d20.ok && dT1.ok && d21.ok`, and `ok` is
   Dynare's **`dynatol.f` stopping flag** — so this is the §1.-95 stopping-rule-vs-correctness
   conflation, third instance (after the wage-seed case and P63 §5(4)'s W1 chain-B `Inf`), in a
   table whose own header already says those columns are no longer the published ones. ⚖ **NOT
   fixed here on purpose:** re-pointing that gate at `relres` would change the pinned record's
   printed values, which is exactly the silent re-baselining §1.-107 forbids. It is a one-line
   ruling for the principal, and the doctrine it would apply is already ruled. The table is a
   DIAGNOSTIC — no wall asserts on it, and `PF PHASE-2 PROBE: PASS`.
   ⚠ Separately, the header sentence *"Row 5 must still read 8.137e-03"* was **already false at
   P63** (1.753e-05 there) and is a stale claim predating the R3 ladder, not something P64 broke.
4. ⛔ **THREE `shock_battery.m` ATTRIBUTION ENTRIES ARE NOW FALSE AND ARE LEFT FROZEN** (§4(4),
   restated because it is the step's most consequential open item). `*/exports_pct` ("the twin's
   `AU_X_O` carries world demand alone"), `*/imports_pct` ("`AU_M_O` reads absorption `AU_IAD_L`
   alone") and `eps_wdr/*` ("the twin has ONE world-demand channel") describe absences **this port
   paid**. That registry is frozen by **kill clause K6**, live under R3, so correcting it after
   seeing the run is the laundering K6 exists to prevent — recorded here as a NEW FINDING WITH A
   PROPOSED ATTRIBUTION, which is what the registry's own rule prescribes. Withdrawing them makes
   the battery STRICTER (the safe direction) and is the principal's call — the §1.-142(4) posture
   on ledger C-3. `equivalence_ledger.txt` untouched.
5. **Check T earned its keep on this step's own prose.** `exports.m` shipped the sentence
   *"AU_QM_GAP is deterministic"*; the guard read the compiled model and refuted it (drivers:
   `AU_YHAT_US`, and the commodity gap at production's compiled `psi_qm = 0`). What is absent is
   its RESIDUAL. **Corrected at the source, not pinned away.** Two further candidates adjudicated
   SCOPED (claims about production's absent sub-terms, not about twin drivers).

## §3 GUARDS AT CLOSEOUT

Check V **PASS**, Check T **PASS** (after the correction above + 3 adjudications), Check X **PASS**
(4 adjudicated EXPECTED). Check Z **FAIL at 18 against its pin of 14 — EXPECTED AND CORRECT under
R3**: the pin does not move until final acceptance, so the count is the diagnostic and the failure
is the ratchet holding. Check W FAIL-on-drift, expected while the record stays sealed.
