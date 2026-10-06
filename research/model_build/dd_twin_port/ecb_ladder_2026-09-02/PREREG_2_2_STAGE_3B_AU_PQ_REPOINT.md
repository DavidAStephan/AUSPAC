# PREREG — **LADDER ROW 2.2 (T7, STAGE 3b): THE TWIN's CPI BECOMES PRODUCTION's HEADLINE `pi_au`. ONE LINE. AN OBJECT REPAIR, WITH TWO REPAIRS INSIDE IT.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE: the restored post-1.7 state (battery L21S; mod_sha1 e3072754ea41, endo 357 (aux 67) | exo 121 | param 715 | coverage 146/377) -->
<!-- BEFORE snapshot: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_2_1.csv (asserted identical by L21R and L21S) -->

## §0 WHAT AND WHY — driver §3.2a, verbatim in substance
§1.-272 measured on a production run that the certified `cpi_inflation_*` legs are production's HEADLINE
`pi_au` (a four-component aggregate: food 0.17, energy 0.07, rent 0.065, core 0.695) and that the twin's
`AU_CPI` law is `pi_c`-SHAPED, i.e. CORE. STAGE 2 (§1.-273) built the food and energy components and STAGE 3a
(§1.-274) built `AU_PI_C`, `AU_PI_AU_CORE` and `AU_PI_AU` — all inert because `AU_CPI` never read them (the
AG-C9 control asserts exactly that at every battery). Row 2.1's two passes then showed the shadow read of
`AU_PI_C` is IDENTICAL to the scored leg on every shock — the twin's CPI IS the core, mechanically.

**This stage is the flip:**
```
[name='AU_CPI']
diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C;      // was the pi_c-shaped RHS (kept [superseded] beside it)
```
⚠⚠ **TWO REPAIRS, NOT ONE, AND THE ATTRIBUTION SAYS SO** (driver §3.2a): (1) the AGGREGATE — the twin's CPI
gains food, energy and rent; (2) the AR OBJECT — `AU_PI_C` writes `au_pc_rho*AU_PI_C(-1)` (lagged CORE,
production's `rho_pc*pi_c(-1)`) where `AU_CPI` wrote `au_pc_rho*diff(log(AU_PQ(-1)))` (lagged HEADLINE). Both
land with this one line.

**Disclosed cost, the SYNTHESIS's own note on row 2.2:** the core still routes 21.62 % of its weight through
the FROZEN `AU_PI_M` (T5 re-sequenced to Phase 3, §1.-285), so the headline's core component moves on nothing
through its import leg until then. And it takes the twin OUT of the RSH/DINGO band toward production on the CPI
legs (`D` §4.2 item 8) — recorded, not a defect.

## §1 WHAT IS BUILT
- `prices.mod` `[name='AU_CPI']`: the RHS above; the old RHS kept as a `[superseded]` comment. `res_AU_PQ_C`
  stays (production's `eps_pc`-class residual on the CPI law), FRACTION as before: `AU_PI_AU` is PERCENT, so
  `/100` is the ONE visible bridge and the only term.
- `prices.m`: (a) **AG-C9 INVERTS** — it asserted `AU_CPI` does NOT read `AU_PI_AU`; from this stage it asserts
  it DOES and no longer reads `diff(log(AU_PQ(-1)))` (control 3b-C1, can be seen to fail either way); (b) the
  `res_AU_PQ_C` construction at PQ1 re-derives against the new law, `rhs_c = AU_PI_AU/100`, and PQ1-F reconstructs
  to 1e-12 (3b-C2); PQ1-G (non-zero variance) stays; the PQ1 report line's stale "PREREG P4 predicted +0.0232"
  comparator is restated (the mean is a different object now) with the old sentence kept; (c) the report text
  claiming `AU_CPI` is `pi_c`-shaped is restated `[superseded]`.
- No new names: nothing to cherrypick, no RULE-15 exposure — 3b-C3 checks the COMPILED joint `AU_CPI` line reads
  `AU_PI_AU` after the build (`consumption_joint.mod`), which is the one way a one-line edit can silently not take.
- Pins: `coverage_map_pin` — `pi_c` stays PARTIAL; `pi_au` PORT (already); the `AU_CPI`-shaped disclosures on the
  `pQ_level` / `pi_au` rows restated; `equivalence_pin` — the `eps_tot_perm/cpi_inflation_yy_pp` OPEN note (which
  names this stage as its cure) re-adjudicated on the new number, and every CPI-leg verdict that changes gets a
  true note (the §1.-283 practice).

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **3b-P1** | `endo 357 (aux 67) \| exo 121 \| param 715` UNCHANGED (the `AU_PQ(-2)` auxiliary survives because `AU_PIBAR` also reads `diff(log(AU_PQ(-1)))`, joint :1912); `mod_sha1` changes | a different triple ⇒ Check S first |
| **3b-P2** | 3b-C3: the compiled joint `AU_CPI` reads `AU_PI_AU/100` | fails ⇒ the edit did not take; STOP |
| **3b-P3** | ⭐ **MANY legs move**, every CPI leg among them, and this is NOT inert — `0 legs moved` is a FAILURE | — |
| **3b-P4** | PILOT ALL PASS; BGP walls; PF walls | any ⇒ REVERT |
| **3b-P5** | ⭐⭐ `eps_tot_perm/cpi_inflation_qtr_pp` turns POSITIVE AT IMPACT (the food + energy spike; cert +0.1965 @Q1) — the sign and the Q1 phase are predicted; **the MAGNITUDE is NOT promised** (the components carry their own coefficients and `AU_P_QNM_L` is a ruled SUBST). Band for the record only: [+0.02, +0.40] @Q1–Q2 | ⚠ NEGATIVE at impact ⇒ the components do not reach the aggregate — investigate before anything else; a small positive is a MEASUREMENT, not a miss |
| **3b-P6** | `eps_s/cpi_inflation_{qtr,yy}_pp` move toward the certified −0.58 @Q1 / −0.90 @Q3 (the energy component responds to the appreciation through `AU_P_OIL_AUD_L`); `eps_i`'s CPI phase (Q13 vs Q5) is REPORTED | — |
| **3b-P7** | Check Z's CPI-leg verdicts are RE-ADJUDICATED, not automatically won; coverage unchanged at 146 (`pi_c` stays PARTIAL, `pi_au` already PORT) | Z grows unadjudicated ⇒ clause 2 |
| **3b-P8** | `res_AU_PQ_C` refits: its mean and sd change and its NaN footprint follows `AU_PI_AU`'s (REPORTED) | — |

## §3 CONTROLS
- **3b-C1** AG-C9′: `prices.mod`'s `[name='AU_CPI']` text contains `AU_PI_AU` and NOT `diff(log(AU_PQ(-1)))` — asserted in-block.
- **3b-C2** PQ1-F: `res_AU_PQ_C` reconstructs the NEW law to 1e-12 over the full finite range.
- **3b-C3** post-build: `grep` the compiled joint `AU_CPI` line for `AU_PI_AU` (and Check S PASS).
- **3b-C4** `diff_legs.py` against `equivalence_legs_BEFORE_2_1.csv`, read with `biphasic_legs.csv`.
- **3b-C5** AG-C4 (the four weights sum to 1) and AG-C3 (`AU_PI_AU` equals its weighted sum) still PASS — the aggregate the CPI now reads has a steady state.

## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 with clause 3 as follows, WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses ⇒ **REVERT**.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with ONE qualification, the ladder's own ruling
   (§1.-283(3), SYNTHESIS §7.0(3)) now tied to the INSTRUMENT rather than to a hand ratio (the row 2.1a §6 lesson):
   a flip that `biphasic_legs.csv` labels **`T1:LOBE-ORDER` with `t1b_sign_ok = 1`** (the sign-correct lobe is
   present and the twin is sign-correct at the certified peak quarter) is pinned OPEN as a lobe-order switch, not
   a kill; a flip labelled **`T1:INVERTED`** kills. No core-object qualification: from this stage the CPI legs are
   judged on the certified headline directly, which is the point of the stage.
4. Any control in §3 fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches ⇒ fix the construction (it touches none — `AU_CPI` carries a residual).

Battery **`L22A`**; RB3A archive refresh + closing pass **`L22B`** on a green landing. Restore, if needed, is a full battery.

---

# OUTCOME — **BUILT, MEASURED, REVERTED ON CLAUSE 3 — BY THE SAME 1 %-OF-CERTIFIED RER LEG THAT KILLED THE JOINT STAGE.** Battery **`L22A`** (0 aborts), restore `L22R`.

## §5 THE OBJECT REPAIR DID EXACTLY WHAT IT SAID
`endo 357 (aux 67) | exo 121 | param 715 | mod_sha1 0d18a6c70030` — **3b-P1 EXACT** (the `AU_PQ(-2)` auxiliary
survived through `AU_PIBAR`). 3b-C1/C2/C3 PASS: the compiled joint line reads `diff(log(AU_PQ)) = AU_PI_AU/100 +
res_AU_PQ_C` (consumption_joint.mod:2245); PQ1-F reconstructs at 1.7e-18; the refit residual has mean +0.007 %/q
and sd 0.66 %/q (3b-P8). `PILOT GATE: ALL PASS`; BGP walls 0.013/0.022/0.020; PF phase-0/2 PASS. 133 of 145 legs
moved (3b-P3); coverage 146 (3b-P7); TOTALGAP 113 / INSIDE 12 held; Z 43 → 44 (one new DEFECT, §6).

⭐⭐⭐ **3b-P5 CONFIRMED, AND THEN SOME.** `eps_tot_perm/cpi_inflation_qtr_pp`: +0.0100 @Q12 → **+0.2317 @Q1**
against the certified **+0.1965 @Q1** — sign right, IMPACT quarter right, 118 % of certified — the leg three
faithful price-block ports made monotonically worse (§1.-268(3)) and that §1.-269/-272 diagnosed as a missing
Q1 transient on the wrong object. `_yy_pp`: +0.0387 @Q14 → **+0.3538 @Q4** (cert +0.2346 @Q2). **3b-P6
CONFIRMED:** `eps_s/cpi_inflation_qtr_pp` −0.0577 @Q10 → **−0.2997 @Q1** (cert −0.5816 @Q1; phase now EXACT),
`_yy` −0.211 @Q11 → −0.302 @Q2 (cert −0.904 @Q3). `eps_pibar_au` CPI legs +0.108 → +0.142 (cert +0.127) and
+0.428 → +0.564 (cert +0.501). The `eps_pibar_au` policy-rate SIGN MISS closed a SECOND way (−0.0579 @Q38 →
+0.0687 @Q19, cert +0.1505) — so the composite (§1.-285) and the headline object each close it independently.

## §6 ⛔ THE KILL
`eps_pibar_au/real_exchange_rate_pct`: +0.0086 @Q42 → **−0.0099 @Q22** against **+0.9186 @Q16**;
`biphasic_legs.csv`: `T1:INVERTED`, sign-correct lobe +0.0086 → +0.0052. Clause 3 as written for this row kills
on that label. **REVERTED.** Restore `L22R`.

## §7 ⭐⭐⭐ THE FINDING — ONE LEG WITH AN ABSENT CHANNEL NOW BLOCKS EVERY STAGE THAT TOUCHES THE CPI CHAIN
Three stages today were built cleanly and killed by this one leg or its sibling class: the joint composite
(`L21B`, this leg), the fold alone (`L21C`, a lobe-order switch 0.015 inside a hand ratio), and STAGE 3b
(`L22A`, this leg). In every state — before, C2B, L21B, L21C, L22A — the twin's response is **±0.01 against a
certificate of +0.92**, because production's depreciation on a +1pp target is `alpha_s_uip·pv_i_uip`, the
belief-VAR present value of the rate differential, which the twin substitutes with a 40-quarter perceived-AR
average of the domestic 10-y (rows 3.1/3.2). A near-zero number's sign follows whatever the CPI chain does to
the policy rate. **Clause 3 written as "ANY leg" therefore makes Phase 2's CPI work unlandable before Phase 3,
whatever it achieves on the legs the stage is about.** That is not a reading I may apply to this battery — the
clause was written before the data and §6 says so — but it is a ruling the principal can make in a sentence:

**FILED AS R8 (ledger §8):** *for a leg whose certified channel the twin does not carry (verdict
ATTRIBUTED(unported:<block>) with "SIGN NOT LICENSED" in its own note), is a sign flip of the twin's ~1 %-of-
certified residual response a clause-3 kill, or is it scored SIGN-NOT-LICENSED until the block lands?* If the
latter, **both proven builds land as archived** — the joint composite (§1.-285: frozen set empty, coverage 147,
TOTALGAP 112, INSIDE 13) and STAGE 3b (this file: the certified CPI object at Q1) — with `eps_pibar_au/RER`
carried as Phase 3's acceptance test, which is what row 1.3's ruling already made it (§1.-280(3)).

Until then row 2.2 is REVERTED and re-sequenced behind Phase 3 / R8, with its build archived
(`equivalence_legs_AFTER_2_2_L22A.csv`, `biphasic_legs_AFTER_2_2_L22A.csv`, scratch `row22_3b/`).
