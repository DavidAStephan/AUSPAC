# PREREG — **LADDER ROW 2.1 (T5 + `theta_rer`, ONE STAGE): THE `AU_PI_M` COMPOSITE IDENTITY GOES LIVE IN `imports.mod` UNDER THE §1.-266(11) REORDERING, AND THE PRICE HOST GAINS PRODUCTION'S `theta_rer` LEG, TOGETHER. KILL CLAUSE 3 RE-POINTED TO `AU_PI_C` ON THE ToT→CPI LEGS.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty, Phase 0 + Phase 1 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L17B, 0 aborts): endo 357 (aux 67) | exo 121 | param 715 | mod_sha1 e3072754ea41 | coverage 146/377 -->
<!-- BEFORE snapshot: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_2_1.csv (copied 2026-09-03 before any edit) -->

## §0 WHAT AND WHY — THIS STAGE HAS BEEN BUILT AND REVERTED THREE TIMES IN TWO HALVES

| attempt | what | killed by | register |
|---|---|---|---|
| C0A | `theta_rer` fold ALONE | `eps_tot_perm/cpi_inflation_qtr_pp` +0.0084 → −0.0096 (cert +0.1965): clause 3 | §1.-263 |
| C2A | `AU_PI_M` composite, history in `imports.m` | `WALL 1` 2.941e-01: ORDERING (clause 1) | §1.-265 |
| C2B | `AU_PI_M` composite, history in `prices.m` upstream of its consumers | 3 legs flipped AWAY: `eps_tot_perm/cpi` +0.0084 → −0.0492, `eps_pibar_au/RER` +0.0082 → −0.0102, `eps_wdr/dwellings` −0.0186 → +0.0180 (clause 3) | §1.-266 |

⭐ **WHAT CHANGED SINCE, AND WHY THIS IS NOT A FOURTH IDENTICAL ATTEMPT.** §1.-272 measured on a
production run that the certified `cpi_inflation_qtr_pp` leg is production's **headline `pi_au`**,
whose entire +0.1965 Q1 spike is **food +0.1055 and energy +0.1335**, while production's **core
`pi_c` is −0.0610 @Q1 and negative thereafter** (Q2 −0.0568, Q3 −0.0468, Q4 −0.0380; the probe's
decomposition residual is 1e-17, so this IS production's equation). The twin's `AU_CPI` is
`pi_c`-shaped. ⇒ **the leg that killed C0A and C2B compared the twin's CORE against production's
HEADLINE**, and a twin core going NEGATIVE on that shock is what production's own core does.
The SYNTHESIS (§7.3 row 2.1) therefore instructs: *"the kill clause should be evaluated on
`AU_PI_C` (core vs production's `pi_c`), not on the headline leg, until 2.2 lands. Pre-register
that re-pointing explicitly."* This file does that in §4.

⚠ **The other two C2B away-flips are NOT explained by the object mismatch.** They stand under
clause 3 verbatim, with the one reading the ladder has ruled since (§1.-283, SYNTHESIS §7.0(3)):
a lobe-order switch on a fragile biphasic path is not an inversion. Rows 1.5 and 1.6 have moved
the model since C2B, so their recurrence is not predicted either way — it is measured.

**What the stage closes if it lands:** Check F's last frozen belief state (`AU_PI_M`, pin :16);
the CPI's dead 21.62 % import leg (`prices.mod:1004`); `AU_P_M_L` / `AU_PI_IB`'s frozen import
input; the `consumption.mod:625` objection to the `pv_yh` `pi_m` leg (structurally, §1.-266(8));
and production's `theta_rer` leg on the price host (`au_pac.mod:2211`, 0.0067, LIVE).

## §1 WHAT IS BUILT — LIFTED, NOT RE-DERIVED

### 1.1 The composite (T5) — `imports.mod` + `imports.m` (equation), `prices.m` (history)
```
imports.mod   var AU_PI_M ; varexo AU_PI_M_NE AU_PI_M_E (foreign reads, prices cherrypicks both)
              parameters au_wm_ne au_wm_e            // = w_m_ne 0.95 / w_m_e 0.05, READ via pprod
              [name='AU_PI_M']  AU_PI_M = au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E;   // au_pac.mod:3056
imports.m     cherrypick += 'AU_PI_M'  (RULE 15, same edit)
```
The equation's home is `imports.mod` (§1.-265(2b): `prices.mod` includes `belief_core_eqns.inc`,
which already carries `[name='AU_PI_M']`; `AU_PIBAR` is the precedent). **The HISTORY is composed in
`prices.m`** immediately after STEP 1 writes `AU_PI_M_NE`/`AU_PI_M_E`, because `prices.m` consumes
`AU_PI_M` at three sites (`:328` → `AU_P_M_L`/`AU_PI_IB`, `:1291-1297` → `AU_PI_C`, `:2185` →
`res_AU_PQ_C`) and `imports.m` runs at PILOT 7e, after all of them (§1.-265(4), proven fix §1.-266(1)).

⛔ **THE REORDER, RESTATED FOR THE CURRENT LAYOUT** (the file has moved since C2B; the recipe is
re-applied, not copied): `Mp = dbase.AU_PI_M.data` at `:328` becomes `Mp_ret` (the retired belief-law
series, kept for the before/after control only); `finc = isfinite(Bq)` (§A3 — STAGE A's launch mask
cannot read a now-downstream object; `Bq` is finite in all 133 quarters so `i0c` is unchanged and
STAGE A's histories are bit-identical, control C2-C8); the `pml` accumulator, `pibstar`, and the
`pib`/`pibl` recursion (`:342-397`) with their A-C2/A-C3 controls and the `AU_PI_IB` / `AU_P_IB_L` /
`AU_P_IB_STAR_L` dseries writes (`:492-497`) MOVE BELOW the composite; `psl` stays. The moved
recursion seeds at `i0n = find(isfinite(Mp) & isfinite(Bq), 1)` (= 2, 1-based: the composite is NaN
at the seed step and at `AU_PQ_NM`'s terminal quarter), with **`pibl(1:i0n) = pibstar(i0n)`, the
ECM-ZERO-AT-LAUNCH base** (§8.3, §A3(2)), and is NaN wherever the composite is (§8.4 — no carry-forward).
The downstream controls A-C4 / A-C6 / C-C1 / E-C6 (`:990-1090`) read the composite mask.

### 1.2 The `theta_rer` fold — `prices.mod` + `prices.m` (PREREG_PHASE_C0_THETA_RER.md §1, verbatim)
```
[name='AU_RER_PQ_GAP']  AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;     // residual-free; /100 = pct -> frac
AU_PRICE_PAC:           ... + au_pq_rer*AU_RER_PQ_GAP(-1)                       // au_pq_rer = theta_rer = 0.0067, 1:1
```
A fold because a PAC additive term takes only `<one parameter>*<one variable>` (§8.7; the grammar
ACCEPTED this exact shape at C0A). Named `au_pq_rer`, not `au_theta_rer` (substring of
`au_theta_rer_com`, Check D). `au_pq_rer` joins `port_new` so NLS holds it fixed at the ported value;
placeholder `0.0067` in the `.mod` (the 1e-3 typo check at `prices.m:1516`). History
`(pcmA - pqcyc)/100` written after PHASE B, above every dyn_ols/NLS call (trap 17). Cherrypick +=
`'AU_RER_PQ_GAP'`; the A-C7 two-way list += the same.

### 1.3 The instrument — a SHADOW read of `AU_PI_C` beside the two CPI legs (`shock_legs.m`)
Row 0.1's SHADOW mechanism prints a non-scored twin series beside a leg. It currently prints only in
the NULL branch. This stage extends both batteries to print a registered shadow beside a SCORED leg
too, and registers `cpi_inflation_qtr_pp → AU_PI_C` (PERCENT, `dlv`) and `cpi_inflation_yy_pp →
yy4(AU_PI_C)`. **REPORTED, NOT SCORED**: it enters no verdict, token, ratchet or pin. It exists so
§4's re-pointed clause is judged on a number the battery prints, not on a probe.

### 1.4 Not in scope, disclosed
- `AU_PI_C`/`AU_CPI` keep reading the COMPOSITE where production's `pi_c` reads `pi_m_ne` (driver
  §3.5). Real, narrow, and §1.-268 measured it must not land alone; it is the next candidate after
  2.2, not part of T5. The composite is 95 % `AU_PI_M_NE`, so the shadow in 1.3 is a close read.
- STAGE 3b (row 2.2) is not touched: `AU_CPI` still reads `diff(log(AU_PQ(-1)))` and not `AU_PI_AU`
  (AG-C9 keeps asserting it).
- The `b_ECM_pc` CPI-level leg stays absent (§1.-268).

## §2 PREDICTIONS

| # | prediction | kill / action |
|---|---|---|
| **L21-P1** | `endo 358 (aux 66) \| exo 120 \| param 718`: `AU_PI_M` varexo→endo (+1 endo, −1 exo) and its lag auxiliary retires (−1 aux, the C2B composition, §1.-266(2)); `AU_RER_PQ_GAP` +1 endo (its (−1) lag mints no aux); `au_wm_ne`, `au_wm_e`, `au_pq_rer` +3 params | a different triple ⇒ read Check S **first** (§8.1) |
| **L21-P2** | `CHECK S: PASS`; Check **F** no longer lists `AU_PI_M` as frozen (pin :16 retired to a dated record) | F still listing it ⇒ the flip did not reach the joint model |
| **L21-P3** | ⭐ **MANY legs move** (C0A 114/136, C2B 115/136; both channels now land) | ⚠ **0 legs moved is a FAILURE** |
| **L21-P4** | `PILOT ALL PASS` (WALL 1 at solver floor, the §1.-266(1) proof); three BGP walls; both PF wall sets | any wall ⇒ **REVERT** (clause 1) |
| **L21-P5** | coverage **146 → 147**: `pi_m` UNADJUDICATED → **PORT** (a two-term identity, both inputs live, no substitute read directly); `pQ_level_nm` stays **SUBST** (the VA-deflator ruling §1.-245(7)) with its reason restated to say the `theta_rer` leg is now present | a different number ⇒ re-argue row by row (§1.-264(7)) |
| **L21-P6** | ⭐⭐ **the `eps_tot_perm` SHADOW `AU_PI_C` peaks NEGATIVE**, production's core sign (`pi_c` −0.0610 @Q1); band: twin core in [−0.15, −0.01] %/q, peak in Q1–Q20 | POSITIVE ⇒ **REVERT** (clause 3 as re-pointed in §4) |
| **L21-P7** | the HEADLINE verdicts on `eps_tot_perm/cpi_inflation_{qtr,yy}_pp` are expected to read DEFECT (twin core-shaped vs certified headline); adjudicated OPEN in the pin as an OBJECT MISMATCH closed by row 2.2 — the `_yy` row already says exactly that | — |
| **L21-P8** | `eps_pibar_au/policy_rate_ann_pp` (standing SIGN MISS, cert +0.1505, twin −0.0579) **reported, not a success criterion** (C2B moved it to +0.0731; §1.-268 to +0.1370) | — |
| **L21-P9** | `AU_P_M_L`, `AU_PI_IB`, `AU_P_IB_STAR_L`, `AU_P_IB_L` histories CHANGE and are NaN at indices 1 and 133; STAGE A's `AU_PQ_NM_CYC` / `AU_P_QNM_L` are BIT-IDENTICAL; `res_AU_PQ_C`'s NaN footprint unchanged (§A5) | unchanged histories ⇒ the reorder did not take |
| **L21-P10** | CR-2: `AU_RER_PQ_GAP` moves (range ~0.4, C0A 0.4322) and its contribution `au_pq_rer*range` is O(3e-3)/q — NOT inert | inert ⇒ the leg is dead, STOP |
| **L21-P11** | Check C's NC4 core-only set loses `AU_PI_M`; Check T fires on the restated "AU_PI_M IS FROZEN" claims (prices.mod :980/:1050/:1120/:1266, prices.m :1928/:2052/:2163, consumption.mod:625, twin_claims_pin:282); Check V tags the three new params PORTED from the report lines; Check BR: the three are registered so BACKLOG does not rise; Check Q/U may fire on moved numbers | each adjudicated **in its pin with a reason**; a guard that is right ⇒ fix the construction |

## §3 CONTROLS (each traced to the line that computes it; §6)
- **C2-C1** `dbase.AU_PI_M` satisfies `w_m_ne*AU_PI_M_NE + w_m_e*AU_PI_M_E` to 1e-12 over the **whole
  series** — asserted in `prices.m` (where it is composed) AND in `imports.m` (against the block's
  live `au_wm_*`, the cross-block consistency test).
- **C2-C2** `w_m_ne + w_m_e = 1` to 1e-12 on production's values (a composite that changes the SS
  is the one thing this identity must not do). *Can be seen to fail: production's arithmetic.*
- **C2-C3′** structural rest point: each STEP 1 leg's `(1−rho−alpha) + rho + alpha = 1` to 1e-12 on
  production's values (§A4); the window table of the composite's tail mean is REPORTED, not asserted.
- **C2-C4** before/after on the belief input: `corr`, `mean|diff|`, `max|diff|` between the retired
  belief-law `AU_PI_M` and the composite, written to the report (C2B: +0.2995 / 1.878 / 9.880).
- **C2-C5** Check D substring sweep of `au_wm_ne`, `au_wm_e`, `au_pq_rer` against the live list,
  both directions, in-block.
- **C2-C6** RULE 15 in-block: `AU_PI_M` in `imports.mod` and in `imports.m`'s cherrypick list;
  `AU_RER_PQ_GAP` in `prices.mod` and in `prices.m`'s list (the A-C7 two-way guard).
- **C2-C8** ⭐ `find(isfinite(Bq),1) == find(isfinite(Mp_ret)&isfinite(Bq),1)` — the control that says
  STAGE A did not move base. An equality between two independently computed indices.
- **C2-C9** the composite is NaN in exactly the quarters `AU_PI_M_NE` is (§8.4).
- **A-C2′** the moved recursion's ECM gap is exactly 0 at `i0n` (PHB1's abort, kept as a control).
- **CR-1..CR-4** from PREREG_PHASE_C0 §3: fold residual-free to 1e-12; the gap MOVES and its
  contribution is reported in the host's units; `theta_rer ≠ 0` in production; `au_pq_rer` and
  `au_theta_rer_com` are distinct compiled parameters.
- **L21-C10** `diff_legs.py` against `equivalence_legs_BEFORE_2_1.csv`, read with `biphasic_legs.csv`.
- **L21-C11** the `eps_tot_perm` shadow `AU_PI_C` line is PRESENT in `equivalence_report.txt` beside
  the scored leg, and the leg's own verdict, tiers and value are computed from `AU_PQ` exactly as
  before (the shadow enters nothing — grep the ROWS/CSV columns are unchanged in count).

## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4, WITH CLAUSE 3 RE-POINTED AS THE SYNTHESIS INSTRUCTS
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses ⇒ **REVERT**.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
   (A new DEFECT whose movement is attributable to this stage is pinned OPEN with a true reason in
   the same commit — the §1.-283 precedent; that is adjudication, not silencing.)
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** — with exactly two pre-registered
   qualifications, both the ladder's own rulings and neither invented after the data:
   - **(a) the ToT→CPI legs are judged on the CORE object.** For `eps_tot_perm/cpi_inflation_qtr_pp`
     and `cpi_inflation_yy_pp` the sign test is the SHADOW `AU_PI_C` against production's `pi_c`
     (−0.0610 @Q1; y/y −0.2026 over Q1–Q4, both NEGATIVE, `prod_cpi_q1_probe_report.txt`). A negative
     twin core is TOWARD production; a positive one is AWAY and kills. The headline verdicts on these
     two legs are an OBJECT MISMATCH until row 2.2 and are pinned as such (SYNTHESIS §7.3 row 2.1).
     ⚠ This qualification applies to `eps_tot_perm` ONLY — the one shock on which §1.-272 measured
     the core/headline split; no other shock's core has been read off production.
   - **(b) a LOBE-ORDER switch is not an inversion** (§1.-283(3), SYNTHESIS §7.0(3)): a flip where
     `biphasic_legs.csv` shows the sign-correct lobe still present at ≥ 0.9 of its prior size and only
     the argmax crossed is pinned OPEN as `T1:LOBE-ORDER`, not a kill.
   Everything else — including `eps_pibar_au/real_exchange_rate_pct` and `eps_wdr/dwelling_investment_pct`
   if they invert again — is clause 3 verbatim. **Not adjudicable past.**
4. Any control in §3 fails ⇒ **STOP** (C2-C2, C2-C5, C2-C6, CR-3, CR-4 are pre-battery).
5. Check **H** disagrees with `AU_PI_M`'s or `AU_RER_PQ_GAP`'s joint equation ⇒ fix the **construction**,
   not a pin (the flat-fill class first).

Battery **`L21A`**. Ledger row 2.1 → IN-PROGRESS at this file; LANDED/REVERTED with the register
entry in the same commit. Restore, if needed, is a full battery `L21R` (trap 63), not a checkout.

---

# OUTCOME — **BUILT, MEASURED, REVERTED ON CLAUSE 3.** Batteries `L21A` (pilot ABORTED on my own control, §5), **`L21B`** (0 aborts, the joint stage), `L21R` (the restore).

## §5 THE BUILD WORKED, AND THE FIRST BATTERY DIED ON MY OWN CONTROL
`L21A` aborted at the price block: CR-4 read `pval('au_theta_rer_com')`, a FINANCIAL-block parameter that
prices' `M_` does not compile. **A control that reaches outside its own block's model object cannot run.**
Rewritten as a block-local test (substring sweep of `au_pq_rer` over `pnames()`; production's `theta_rer`
≠ `theta_rer_com`). Trap 63 paid in full: every downstream leg read the truncated dbase and aborted;
the token was renamed `L21A_ABORTED.done.txt` so nothing can quote it.

`L21B`: **`endo 358 (aux 66) | exo 120 | param 718 | mod_sha1 0827f5120a5a` — L21-P1 EXACT.** `PILOT
GATE: ALL PASS`, WALL 1 worst 6.488e-08 (the §1.-266(11) reorder re-applied to today's layout took);
BGP walls 0.013/0.022/0.020; PF phase-0/phase-2 PASS, `pf_e2_e3` ALL WALLS PASS. Every control passed
and reproduced C2B/C0A's numbers to the digit: C2-C1 identity 0.000e+00 over 131 quarters, C2-C2 sum 1,
C2-C8 index 1 == 1, C2-C4 corr +0.2995 / mean|diff| 1.878 / max|diff| 9.880, tail means 8/20/40q
+0.8877/+0.6456/+0.2760 (the §A4 window artefact reproduced and reported), CR-2 range 0.4322 and
contribution 2.8955e-03/q. Guards on the joint state: **F PASS (the frozen set is EMPTY for the first
time), C PASS at coverage 147/377 = 39.0 %, B PASS (C2-P12 did not fire), H PASS, S PASS, D PASS**;
T fired on `consumption.mod:626` ("AU_PI_M is a varexo") as L21-P11 predicted; U/Q on moved numbers.
**133 of 145 legs moved** (L21-P3). TOTALGAP 113 → 112, INSIDE 12 → 13. `RB3A: KILL at K0` is the
per-vintage archive needing its refresh (now `research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/refresh_before.sh`), not
an economics result.

## §6 THE EIGHT SIGN FLIPS — SEVEN TOWARD, ONE AWAY, AND THE ONE IS THE CLAUSE
| leg | cert | before → after | reading |
|---|---|---|---|
| `eps_pibar_au/policy_rate_ann_pp` | +0.1505 @Q25 | −0.0579 @Q38 → **+0.0742 @Q19** | TOWARD — the standing SIGN MISS (§1.-266(6), §1.-268(5)) is CLOSED |
| `eps_pibar_au/policy_rate_qtr_pp` | +0.0376 | −0.0145 → **+0.0185** | TOWARD |
| `eps_s/policy_rate_ann_pp` | −0.3615 @Q12 | +0.1791 @Q30 → **−0.1850 @Q9** | TOWARD — §1.-283(3)'s lobe-order switch reversed |
| `eps_s/policy_rate_qtr_pp` | −0.0904 | +0.0448 → **−0.0462** | TOWARD |
| `eps_tot_perm/dwelling_investment_pct` | −0.4769 | +0.0687 → **−0.0680** | TOWARD (as at C2B); DEFECT → ATTRIBUTED |
| `eps_tot_perm/cpi_inflation_qtr_pp` | headline +0.1965 @Q1; **core −0.0610 @Q1** | +0.0100 @Q12 → **−0.0487 @Q1** | clause 3(a): judged on the CORE — sign AND quarter are production's core; 80 % of its magnitude (L21-P6 inside its band) |
| `eps_tot_perm/cpi_inflation_yy_pp` | core y/y −0.2026 | +0.0387 → **−0.1359 @Q4** | clause 3(a): TOWARD the core |
| **`eps_pibar_au/real_exchange_rate_pct`** | **+0.9186 @Q16** | **+0.0086 @Q42 → −0.0105 @Q23** | ⛔ **AWAY.** `biphasic_legs.csv`: `T1:INVERTED` — the sign-correct lobe fell +0.0086 → +0.0042 (ratio 0.49 < the pre-registered 0.9), so clause 3(b) does NOT apply. **REVERTED.** |

⭐ **THE SHADOW READ IS IDENTICAL TO THE SCORED LEG ON EVERY SHOCK, TO SIX DECIMALS — AND THAT IS THE
PROOF, NOT A DEFECT.** In deviations from baseline the twin's `AU_CPI` law and `AU_PI_C` are the same
linear recursion driven by the same inputs (they differ only in a residual that cancels), so their IRFs
coincide. The instrument therefore demonstrates mechanically that the scored `cpi_inflation_*` legs
measure CORE, which is exactly the premise §1.-272 established on a production run and the re-pointed
clause rests on.

## §7 ⭐⭐⭐ THE FINDING — THE RER FLIP BELONGS TO THE COMPOSITE, NOT TO `theta_rer`, AND IT IS PHASE 3's LEG
Three measurements separate the halves: `theta_rer` ALONE (C0A, §1.-263) changed ONE verdict, the CPI
leg — the RER leg did not move off its sign; the composite ALONE (C2B, §1.-266) flipped this RER leg
+0.0082 → −0.0102; the JOINT stage flips it +0.0086 → −0.0105 — the composite's number, essentially
unchanged by the fold. ⇒ **the composite drives it.** And the leg is **~1 % of certified in every state
measured** (+0.0086 / −0.0105 against +0.9186): production's +0.92 depreciation on a +1pp target comes
through `alpha_s_uip · pv_i_uip`, the belief-VAR present value of the rate differential, which the twin
does not have (rows 3.1/3.2). A live import-price chain moves the twin's near-zero RER through the
inflation gap → policy → 10-y substitute, and the sign of a near-zero number follows. **This is the
§1.-280 pattern verbatim** (row 1.3's `au_s_pi` bridge: unit-correct, lands ALONE, flips RER legs, cannot
land without the UIP PV counterweight, RE-SEQUENCED to Phase 3). §1.-266(8) said of this exact leg:
*"It trips the clause and it should, but do not treat restoring its sign as evidence of anything."*

⇒ **ROW 2.1 SPLITS ON THE MEASUREMENT:** (a) the `theta_rer` fold, whose only kill leg is now judged on
the core, is re-registered as its own stage (PREREG_2_1A_THETA_RER_CORE_CLAUSE.md); (b) the `AU_PI_M`
composite (T5) is RE-SEQUENCED to land WITH Phase 3 (rows 3.1/3.2), with `eps_pibar_au/RER` as that
phase's acceptance test alongside row 1.3's five legs. Everything the composite closes — the empty
frozen set, the standing policy-rate sign miss, TOTALGAP 112 / INSIDE 13, coverage 147 — is MEASURED
and waits there; the reorder recipe is re-applied and proven on today's layout (WALL 1 6.5e-08), and
the joint-state files are archived beside this file's battery artefacts (`equivalence_legs_AFTER_2_1_JOINT_L21B.csv`).

## §8 WHAT THE REVERT COST ME, STATED
The inverse edit was applied by hand-written exact replacements (no snapshot of the pre-stage files
existed because the tree carries uncommitted Phase 0/1 work, so `git checkout` was not available).
Two false-positive residual-marker assertions (pre-existing prose at prices.mod:487 and :994 mentioning
`au_pq_rer` / "row 2.1") aborted the inverse script twice, and each time a restore battery had been
launched in the SAME command — two mis-launches on a half-reverted tree, both killed within a minute.
⭐ **Rule for next time: snapshot the exact pre-stage files before the first edit, and never launch a
battery in the same command as a guarded edit.** The restore is proven by `L21R`, not by the diff.
