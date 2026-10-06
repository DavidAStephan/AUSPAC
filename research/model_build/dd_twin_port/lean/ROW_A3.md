<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no model edit, no battery; dd_twin/ and dynare/ byte-identical across 93aef530..4b338dcd) | repo-head: 4b338dcd | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW A3 — WHAT A MAGNITUDE-AWARE RATCHET WOULD HAVE SCORED, AND WHY `tiers_missed` CANNOT BE THE ONE
Tag: A3P (documentary + instrument; ARCHIVED ARTEFACTS ONLY — no MATLAB, no battery, no `.done`, no guard edited, NO pin touched)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/open project issues.md, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_A3_evidence/tiers_score.py, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_A3_evidence/tiers_score_output.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_A3/
## Object
⛔ **NO `dd_twin/` OR `dynare/` FILE IS TOUCHED.** A(iii) (§1.-398, FILED, the principal's) asks whether a
**magnitude-aware** clause-2 ratchet would have scored the historical reverts differently. Its motivating
measurement: `tiers_missed` **FELL 3587 → 3251** under row 3.7 while the count ratchet **ROSE** (TOTALGAP
103→105, INSIDE 22→20), and rose to **4110** under 3.8C — the two measures disagreeing in sign on both rows.
⭐⭐⭐ **THE FIELD IS NEITHER A MAGNITUDE NOR A COUNT — IT IS A SET OF TIER IDS RENDERED AS DIGITS.**
`equivalence_battery.m:187-191` builds it by **concatenation**: `need=''`; append `'1'` if the sign misses,
`'2'` if `|dq| > DQ_CERT`, `'3'` if `|lr| > LX_CERT` (`DQ_CERT=1`, `LX_CERT=log(1.07)`, `:42`). Every other
reader treats it as a **character set** — `any(need=='1')` at `:385`, `:628-630`, `:681`, `:509`. At HEAD the
distinct values are `123`×18, `23`×54, `13`×4, `3`×25, `2`×2. ⇒ **summing it is a CATEGORY ERROR**: a leg
missing all three tiers contributes **123**, a leg missing magnitude alone contributes **3**, and the leading
digit's place value MOVES with how many tiers are missed. **3587 is arithmetic over labels.**
⚠ **It is also not INDEPENDENT of the ratchet it is offered as an alternative to:** it is populated on exactly
the **103** legs that *are* TOTALGAP (39 DEFECT + 62 ATTRIBUTED + 2 DEFECT·NEAR) and blank on all **42** others
(22 INSIDE, 10 CERT-NEGLIGIBLE, 9 NULL, 1 OBJECT-MISMATCH). Same membership, different weighting.
⚠ **And the genuine magnitude field is UNDEFINED WHERE IT MATTERS MOST:** `m.lr = NaN` whenever the sign misses
(`:186`), so `lr` is finite on only **81** of the 103 gap legs; the 22 it cannot score are the **tier-1 sign
misses**, the most serious class. A magnitude ratchet is blind to them by construction.
⭐ **Nothing governs it today:** no `*_pin.txt` and no `PROVISIONAL_RULINGS.md` row mentions `tiers_missed`;
Check Q only **prints** it (`check_pin_freshness.py:104`). So A(iii) is genuinely unpinned and nothing here re-opens a ruling.
⚠ **DISCLOSED — measured in SCOPING, before this prereg:** HEAD 3587/103/22; 3.7 3251/105/20; L55A(3.8C)
4110/104/21; L54A post 3383/106/19; 3.2b 3467/103/22; B2 3687/107/18; and C1's 14-endpoint key check. Every
number below the line is new.
⛔ **THIS ROW RULES NOTHING.** A(iii) stays the principal's; A3 supplies evidence and names the honest alternative.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | the decode identity holds EXACTLY at HEAD: Σ int(code) = 18·123 + 54·23 + 4·13 + 25·3 + 2·2 = **3587** ⇒ a mismatch means the field is not the positional concatenation claimed, and the Object is wrong |
| P2 | ⭐ **AT MOST ONE of the 8 rows can change verdict, and it is 3.1.** T2.1 scored 3.1's ONLY counted trip as clause 2 (L54A); 3.2/3.3/1.3 counted clause 3\|4, 4b-M6 clause 1, 3.8C clause 3\|2\|4, 1.4/2.5 UNDETERMINED ⇒ any OTHER row flipping means a clause was mis-carried here |
| P3 | L54A's PRE-side sum **EXCEEDS** its post 3383 — band **3450–3700** — i.e. `tiers_missed` FELL while TOTALGAP rose 103→106 and INSIDE fell 22→19 ⇒ a RISE would remove the disagreement and make A(iii) inert on its own best case |
| P4 | the disagreement's MECHANISM is membership-vs-code-length wherever it occurs: a leg LEAVING the gap set removes up to **123** while a leg JOINING as a tier-3-only miss adds **3** ⇒ a disagreeing attempt whose codes do NOT shorten refutes it |
| P5 | a properly magnitude-aware score — tier-1/2/3 **membership counts**, and Σ\|lr\| over the **81** legs where `lr` exists — **exonerates NOTHING**: 3.1 still trips on tier-1 membership ⇒ **if it DOES exonerate 3.1, say so plainly and A(iii) has a real case** |
## Controls — each with what would make it fire
- **C1 — COMPARABILITY, the driver's "else the reader is a different object":** all 12 endpoints (+HEAD, +3.7) must carry the SAME 145 `(shock,leg)` keys. **Measured in scoping: 14/14 IDENTICAL.** A differing key set ⇒ no cross-vintage total may be quoted.
- **C2 — REPRODUCE THE RECORD BEFORE QUOTING ANYTHING NEW:** each attempt's TOTALGAP/INSIDE recomputed here must equal `revert_replay_report.txt`'s recorded pair — L31C 107→105 / 18→20, L34A 107→107 / 18→18, L35B 107→108 / 18→17, L54A 103→106 / 22→19, L55A 103→104 / 22→21, L26A 109→110 / 16→15. **Any mismatch ⇒ STOP.**
- **C3 — NEGATIVE, MUST BE SEEN TO FAIL:** re-score with the field decoded as a COUNT of missed tiers (`len(code)`). If that ordered the attempts the SAME as the integer sum, the category-error claim would be EMPTY and P1/P4 collapse. It must **disagree** — on sign, for at least one attempt.
- **C4 — THE BLIND SPOT IS PRINTED, NEVER AVERAGED OVER:** the scorer prints, per attempt, how many gap legs carry no finite `lr`, so "magnitude-aware" is never quoted over legs it cannot score.
## Kill clauses
None as kills: documentary, no model file, no battery, no guard, no pin. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — documentary/instrument (`A3P`); every number is `ROW_A3_evidence/tiers_score_output.txt`'s own line
| # | MET? + evidence |
|---|---|
| P1 | **MET, exactly** — `18·123 + 54·23 + 4·13 + 25·3 + 2·2 = 3587` and `SUMINT = 3587`. The field is a **set of tier ids rendered as digits**, so the filed statistic sums labels |
| P2 | **MET** — `only-clause-2` is **True for 3.1 alone**; 1.3/3.2/3.3 count clause 3\|4, 3.8C counts 3\|2\|4, 4b-M6 clause 1, and 1.4/2.5 are UNDETERMINED (neither carries a counted clause, so clause 2 is not the sole trip for either). ⚠ **CORRECTED AFTER THE VERIFIER'S STOP:** this cell first said 1.4 **and 2.5** have no scored CSV. False, and refuted by this row's own artefact — the no-CSV rows are **1.4 and 4b-M6** (`tiers_score.py:40`, output `:20-21`), while **2.5 = L26A IS scored here** (TOTALGAP 109→110, INSIDE 16→15, SUMINT 3625→3807, tier1 22→24, and the **only** attempt where all four ratchets AGREE). §1.-400 had it right, so the row contradicted its own register entry. **The conclusion is unaffected: rows changed = NONE** |
| P3 | **MET** — L54A pre **3587** (band 3450–3700) > post **3383**: the filed sum FELL while TOTALGAP rose 103→106 and INSIDE fell 22→19. Of the six attempts it is the **only** one with that disagreement |
| P4 | **MET** — the mechanism is membership-vs-code-length, named: `eps_pibar_au/real_exchange_rate_pct` **123→13** (−110) and `eps_c/real_exchange_rate_pct` **123→23** (−100) SHORTEN as they recover a tier, while legs JOINING the gap set enter as short codes (`eps_g/business_investment_pct` **−→3**, +3). 11 legs changed code |
| P5 | ⚠ **MET IN CONCLUSION, WRONG IN MECHANISM — disclosed rather than re-scoped.** *"Exonerates nothing"* holds: **rows changed = NONE.** But I pre-registered the reason as *"3.1 still trips on tier-1 membership"*, and that is **FALSE** — L54A's tier-1 count **FELL** 22→21, so `R_tier1` does not trip. The real reason is the one the record states: **3.1's clause-2 trip is the CHECK-Z NAMING half** (`eps_g/business_investment_pct`, `eps_s/govt_consumption_pct`, `eps_s/govt_investment_pct`, each *"NAMED NOWHERE in the row's record"*), while its count movement is logged **RECORDED, NOT COUNTED**. A magnitude ratchet replaces the COUNT half, so it cannot reach the one row it could have reached |
**Controls.** P1 ✅ · C1 ✅ 16 endpoints, 145 keys **all identical** · C2 ✅ all six attempts reproduce the recorded pair · C3 ✅ **SEEN TO FAIL as required** — the int-decode and the count-decode disagree in **SIGN** on **L34A** and **L54A** · C4 ✅ printed (22 of 103 gap legs carry no finite `lr`, 21 %).
⛔ **THE FOUR RATCHETS ARE NOT INTERCHANGEABLE — THEY DISAGREE ON 5 OF THE 6 ATTEMPTS** (only L26A has all four agreeing). "Magnitude-aware" is therefore not one option but a **family**, and choosing a member is a ruling, not an implementation detail.
⭐⭐⭐ **AND A(iii) FAILS ON ITS OWN MOTIVATING CASE.** A *properly* magnitude-aware rule — paired `Σ|lr|` over legs where `lr` is defined on **both** sides — **TRIPS on 3.7** (62.080 → 62.447) and on L54A (63.314 → 64.062). So the filed statistic's disagreement with the count ratchet is **not** evidence that the magnitudes improved; on 3.7 they worsened while the label-sum fell.
⚠ **A BUILD DEFECT IN THIS ROW'S OWN INSTRUMENT, caught before any number was quoted:** the first parser hunted `revert_replay.py`'s *internal* phrase *"Check Z grew UNADJUDICATED"*, which the **report never prints**. It would have scored L54A's NAMING trip as a COUNT trip and **manufactured the single exoneration this row exists to test for.** Fixed to read what the artefact prints.
⚖ **FILED; RULES NOTHING.** A(iii) is **inert for the historical set** and the count ratchet is **vindicated** on it — said plainly, as pre-registered, rather than re-scoped. No ruling taken, no pin, guard, ledger row, `dd_twin/` or `dynare/` file touched. **The principal's.**
