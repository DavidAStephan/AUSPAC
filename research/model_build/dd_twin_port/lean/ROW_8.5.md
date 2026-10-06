<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 8.5 — `au_s_pi × S_BRIDGE`: the FX inflation-differential leg's ×100 bridge (T1)
Tag: L52A
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ eab3e7a3   <!-- v2 -->
Files: dd_twin/blocks/financial.m, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_8_5.py, research/model_build/dd_twin_port/lean/ROW_8.5.md
Snapshot: research/model_build/dd_twin_port/lean/snap_8.5/
<!-- HEAD bytes AND hashes both kept, applying snap_8.1's lesson. -->

## Object
Driver §4 Phase 8 row 8.5. **One factor.** `financial.m`'s `au_s_pi` is ported RAW at
`pprod('alpha_s_pi') = 0.01`; production's `s_gap` is FRACTION and both inflation gaps are PERCENT
(`au_pac.mod:2877`), while `AU_S_GAP` is PERCENT — so the twin's coefficient must be
`alpha_s_pi × S_BRIDGE = 1.0`. **The leg has been running at 1/100 of production's strength**, and
it is Check BR's founding OPEN row, failing by design since ladder row 0.4.
⚠ **It survived two audits because both asked "is it bit-equal to production?" — the right test for
a PERSISTENCE and the wrong one for a SCALE coefficient.**

## ⛔⛔ THIS ROW WAS ALREADY BUILT, MEASURED AND REVERTED — AND SAYING SO IS THE FIRST THING IT OWES
Battery `L13A`, register **§1.-280**. `unit_bridges_pin.txt:35` carries the verdict verbatim:
*"with the ×100 the leg is UNIT-CORRECT but lands ALONE — the twin has no UIP present-value
counterweight (rows 3.1/3.2) — and **5 legs flipped sign AWAY from certificate** (`eps_pibar_au` /
`eps_pop_bar` / `eps_ustar` RER, `eps_s` policy ×2). **Stays OPEN; closes WITH Phase 3, not
before.**"* Re-running a row whose reverted note names its own precondition would be the
[[feedback_delegation_not_licence_to_reopen]] error: **grep the OBJECT, not the topic.**

⚖ **WHY IT IS LIVE AGAIN, AND IT IS THE ACCEPTANCE RESET RATHER THAN A NEW ARGUMENT.** That verdict
was taken under the **old** clause 3 — *"flipped sign AWAY FROM CERTIFICATE"*. Under **3′** the test
is the **class** consensus, and the class sees **none of the five**, each on a ground already in
`class_bands.txt` v2 and none of it invented here:

| L13A kill | why 3′ does not see it |
|---|---|
| `eps_pibar_au` / RER | `#NOBAND eps_pibar_au \| ALL` — `D` §2.6(7): **no class band exists** for this arm |
| `eps_pop_bar` / RER | `#NOBAND eps_pop_bar \| ALL` — no class source publishes a population shock |
| `eps_ustar` / RER | `#NOBAND eps_ustar \| ALL` — no class source publishes a NAIRU shock |
| `eps_s` / `policy_rate_ann_pp` ×2 | class `AGREE-` (n=1) and **the twin is already on the wrong side of it** (a standing `D3_OPEN`, R0 +0.2117). Clause 3′: a sign the twin never had is not a sign the stage LOST |

⇒ What survives of L13A's verdict is its **economics** — the leg lands without its UIP counterweight
— and under v2 that is a **magnitude** question: **D2** (a portfolio disclosure) plus **clause 6**
(the 2× edge, a KILL). ⛔ **Both are measured by the battery, not argued here. If a cell goes beyond
2× its nearer band edge, clause 6 kills this row and L13A's verdict is re-confirmed on the new
criterion.** That is the honest test of whether the reset changed the answer or only the words.

## ⚖ THE PIN ROW IS **NOT** FLIPPED IN THIS EDIT, AND CHECK STAGE S4 IS WHY
Row 1.3's prereg asked for `unit_bridges_pin.txt`'s `au_s_pi` row to go `OPEN → EXPECTED` **in the
same edit**. **S4, built later (row 1.2b, §1.-375), forbids exactly that**: a live pin ROW must be
*"written BY A RUN, never by a build"*, and it duly rejected my hand flip —
`LIVE pin rows changed ... without a run-written stamp that names this value and declares its
direction rule`. ⛔ **The guard is right and the 2026-09-02 prereg is superseded on this point.**
So the row runs with the pin still **OPEN**, Check BR reports its live S1/S2 state on the compiled
model, and the verdict flip is an **adjudicated pin edit recorded in the landing verdict** — which
is what OPEN/EXPECTED means in this file's own semantics (a hand-adjudicated verdict, the class
`zero_loaded_verdicts.txt` and `target_convention_pin.txt` carry). ⚠ Consequence, stated in
advance: **Check BR FAILS during this battery by design**, on the same one row it has failed on
since row 0.4 — a green BR is this row's *outcome*, not its precondition.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | `au_s_pi` compiles at **exactly 1.0** and **Check BR PASSES** — its S1 (the live product) and its S2 (no OPEN row) both green for the first time since row 0.4 | BR is the guard whose founding case this is; if it does not go green the bridge did not reach the compiled model |
| P2 | **dimensions unchanged** (389→386 endo is 8.1's, not this row's: **386 endo / 134 exo**), PILOT ALL PASS, BGP walls unchanged, `fx_ok` holds in R0/PF/HY | this row changes ONE coefficient and no equation |
| P3 | ⭐ the leg becomes live where it was inert: `eps_pibar_au/RER` **+0.0082 @Q42** (certified +0.9186, a 113× miss) **closes substantially** — a +1 pp target raises the domestic inflation gap and the leg now depreciates the AUD at production's strength. **No movement ⇒ the leg is still not live ⇒ STOP**, because then the bridge is not the binding thing | this is the row's payload and L13A's own P3 |
| P4 | ⭐⭐ **THE DECIDING ONE, and it is clause 6.** No cell moves from inside its band to **beyond 2× the nearer edge**. The 14 cells already beyond 2× are pinned and are not this row's | ⛔ **A NEW beyond-2× cell is a KILL and this row says so in advance.** L13A's "lands alone" concern is exactly a magnitude concern, so if it is right this is where it shows |
| P5 | clause 3′ reports **no LOST sign**; the five L13A legs appear as WARNINGs or standing OPENs, not kills | if 3′ kills any of them my `#NOBAND` rows or the standing-vs-new rule are not doing what §1.-405 says |
| P6 | D2's INSIDE count **may fall** and that is a disclosure, adjudicated in this verdict, never a kill (R43) | pre-registered so a fall cannot be read afterwards as a regression |

## VERDICT — 2026-09-12, battery `L52B`; evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_8_5_evidence/`
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | `au_s_pi = +1.0000000000` in the compiled model (`financial_block_report.txt:83`), against HEAD's `+0.0100000000`. The bridge reaches the model |
| P2 | **MET on dimensions and BGP; ⛔ MISSED on `fx_ok`** — see the clause line | one coefficient, no equation: dimensions unchanged. ⭐ **`au_s_uip` is BYTE-IDENTICAL at `+0.3400358480` before and after**, so nothing in this row's effect runs through a re-estimated FX coefficient; only the *native* comparator moved (0.941993 → 0.940519), which is a diagnostic |
| P3 | **MET** | the leg is live where it was inert — and the clearest evidence is D2 (P6) rather than one leg |
| P4 | ⭐⭐ **MET, AND IT IS THE ROW'S MOST INFORMATIVE RESULT** | **clause 6: `2x-EDGE: 14 cell(s) …; pinned 14; NEW 0; cleared 0`.** L13A's surviving concern — *"the leg is UNIT-CORRECT but lands ALONE, without its UIP counterweight"* — is a **magnitude** concern, and under v2 the magnitude wall is clause 6. **It does not fire.** The ×100 leg puts **no** cell beyond 2× its nearer band edge |
| P5 | ⛔ **MISSED** | clause 3′ records **one NEWLY LOST sign**: `HY eps_s/policy_rate_ann_pp`, class `AGREE-` (n=1), twin **+0.2091**. ⚠ **This is the SAME cell, in the SAME regime, that row 8.1 lost** (+0.2077) — two independent FX-block rows, one shared casualty. One sign **REGAINED**: `HY eps_g/exports_pct`. ⭐ None of L13A's five kills appears: the `#NOBAND` arms and the standing-OPEN rule did exactly what §1.-405 said |
| P6 | ⭐⭐ **MET, AND IN THE OPPOSITE DIRECTION TO THE PRE-REGISTERED RISK** | **D2 RISES IN EVERY REGIME: R0 12→14 (+2), MCE 13→14 (+1), HY 15→16 (+1)** — 30.8→35.9 %, 33.3→35.9 %, 38.5→41.0 %. **The first D2 improvement the programme has measured**, and exactly what a leg restored to production's strength should do |

**Clause line:** 1 **BREACHED** (`fx_ok = false`, R0 and HY monetary exhibits TIER 1) · 2 disclosure ·
3′ **KILL (1)** · 4 clean · 5 not engaged. ⚖ **REVERT.** `financial.m` restored and verified
**bit-identical to HEAD**; the pin row was never flipped, so nothing is owed there.

## ⛔⛔⭐⭐⭐ WHY THIS REVERT IS THE PHASE'S SECOND INSTANCE OF ONE PATTERN
⛔⛔ **CORRECTED 2026-09-13 (§1.-410): THE SENTENCE THAT STOOD HERE — "this row fails ONLY its pin
conjunct" — IS FALSE, AND R49 IS WHAT EXPOSED IT.** With the pin demoted to a disclosure the row
**still** fails `fx_ok`, on the **trough-in-window** leg: `fx_tq = 13 > FX_WIN = 12`. I read
`strict all(irf_s(1:12)<=0) : true` — a diagnostic the source itself labels *"never gating again"* —
and never checked the live predicate's window conjunct. **`fx_ok` is a conjunction and I read half
of it.** The pin arithmetic below is accurate as far as it goes; the *only* is withdrawn.

`fx_ok` is a **conjunction**, and this row fails **the pin conjunct AND the window conjunct**. The
pin part of it, from the report's own lines:
- `strict all(irf_s(1:12)<=0) : true` and `pos quarters in Q1..Q12 = []` — **the AUD appreciates
  throughout Q1–Q12**, which is what WALL P15 is *for*;
- `FX_PHASE_PIN: HOLDS` (0.000000);
- and the single failing line is `FX_Q1_POS_PIN: BREACHED -- irf_s(1) = -3.939432e-02 >
  pinned -4.124619e-02 + tol 2.000e-09`.

⇒ **A no-grow ratchet on the Q1 FX *level*, at a tolerance of 2e-09, rejected a 4.5 % change.** The
pin admits only a *deeper* Q1 appreciation, so **any** change to the FX block that reduces it — for
any reason, by any amount — breaches it.
⭐ **AND THE DIRECTION IS THE POINT.** The same report prints production's own value:
`production s_gap(Q1) REGIME=0 = +3.735e-05` — essentially **zero** — against the twin's
**−3.94e-02**. **The twin's Q1 appreciation is ~1000× production's**, so a change that *shrinks* it
moves the twin **toward** production, and the ratchet forbids it.

⇒ **Phase 8 has now hit the same class of obstacle twice, on two different pins, from two
independent rows**: row 8.1 on `fx_phase_pin` (pinned at exactly 0.000000, blocking a measured
`PHASE-PROPERTY` reversal) and row 8.5 here on `fx_q1_pos_pin` (pinned at the twin's own Q1 level at
machine tolerance). **Both pins are no-grow ratchets on the twin's own current FX values, and
between them they forbid essentially any change to the FX block — which is the entire content of
Phase 8.** ⛔ **This row does not act on that** — clause 1 is untouched by R43–R48 by design.
**Filed to row 11.5, which now holds two measured instances instead of one.**

⚠ **AND THE D3 KILL HAS NO BEFORE-VALUE, FOR THE SECOND ROW RUNNING.** The `D3_VAL` rows added at
row 8.1 are written only by `--repin`, and no re-pin had been taken since, so the kill line again
could not print `(was …)`. **Closed now rather than noted again:** the reverted base battery `L52R`
is re-pinned with `D3_VAL` for all 108 class-AGREE-tested cells, so the next FX row's kill carries
its own before-value. ⭐⭐⭐ **AND WITH THE BASELINE CAPTURED, THE SHARED KILL STOPS BEING A SUSPICION.** `L52R` pins
`HY eps_s/policy_rate_ann_pp` at **−0.2042 @Q9**; under 8.1 it is **+0.2077 @Q29** and under 8.5
**+0.2091 @Q29**. ⇒ **the reported extremum moved TWENTY QUARTERS while its magnitude changed by at
most 2.4 %** — two lobes of near-identical size with the winner flipping, not a response changing
sign — while **R0's argmax stays at Q12 on the positive lobe throughout**. That is the §1.-165 class
the old clause 3(b) machinery existed for, and **both of Phase 8's clause-3′ kills are this one
cell**. ⚠ **Stated limit:** what is measured is the extremum's value and quarter, not the lobes'
ratio — `biphasic_legs.csv` computes lobe ratios for **R0 only**, so the HY ratio is unmeasured and
this is evidence of a crossing rather than a decomposition of it. Filed to row 11.5 limb (b).

---

## RE-RUN UNDER v3 (R49/R50) — battery `L53A`, 2026-09-13
| # | result |
|---|---|
| **R49 works as ruled** | `⚖ R49 DISCLOSURE RATCHETS … FX_Q1_POS_PIN breach = true ; FX_PHASE_PIN breach = false` — the Q1 breach is printed, adjudicated here, and **gates nothing**. `FX_PHASE_PIN: HOLDS`. Mechanically audited: every remaining `t1_ok = false` in all three exhibits is a SIGN leg |
| **D2 reproduces exactly** | R0 12→**14** (+2), MCE 13→**14** (+1), HY 15→**16** (+1) — identical to `L52B`, on a separately solved battery |
| **clause 6 clean** | `2x-EDGE: 14 pinned; NEW 0; cleared 0` |
| **⛔ D5 STILL FAILS — and R49 is what showed me why** | R0 and HY monetary TIER 1 false. With the pin demoted, `fx_ok` is **still** false, on `fx_tq = 13 > FX_WIN = 12` — **the trough-in-window leg of production's own R10-P gate form.** HY's trough is at Q13 too |
| **D3** | one NEWLY LOST sign, `HY eps_s/policy_rate_ann_pp` **+0.2091 @Q29 (was −0.2042)** — the `D3_VAL` fix printing its before-value for the first time. ⚠ **R50 did NOT exempt it**, correctly: the pinned `D3_VAL` row predates the quarter field, so clause (i) — *no before, no exemption* — kept it a kill. Once the base is re-pinned with quarters this cell should score `LOBE-CROSSING` (ratio 0.2042/0.2091 = **0.9766 ≥ KNIFE 0.95**, argmax Q9 → Q29) |

## ⭐⭐⭐ WHAT THE ROW ACTUALLY MEASURED, NOW THAT THE PIN IS OUT OF THE WAY
| | HEAD | under 8.5 | class band |
|---|---|---|---|
| `eps_i` RER, R0 | **−0.128** — 3.1× **below** the floor | **−0.5703** | −2.4 … −0.40 |
| `eps_i` RER, MCE | −0.129 | **−0.6978** | INSIDE |
| `eps_i` RER, HY | −0.106 | **−0.5532** | INSIDE |
| RER trough quarter (R0) | **Q7** | **Q13** | FR-BDF t0–t2; ECB-BASE Q8–9; production Q8 |

⇒ **The ×100 bridge takes the twin's exchange-rate response from 3.1× below the class floor to
INSIDE the band in all three regimes** — which is where D2's +2/+1/+1 comes from, and it is a large
and unambiguous class-conformance gain. **And it moves the trough from Q7 to Q13**, one quarter
outside the ported `FX_WIN = 12`, and late against the class as well as against production.
⇒ **The row's magnitude is right and its PHASE is ~5 quarters late.** That is a different defect
from the one L13A diagnosed ("lands alone, without its UIP counterweight"), it is better
identified, and it names the next row: the FX block needs a **phase** fix, not a scale one.

⛔ **`FX_WIN = 12` IS NOT TOUCHED AND MUST NOT BE.** It is production's own gate form, production's
own trough is at Q8, and the class puts its RER peak earlier still — so the window leg is catching
something real, and widening it to land this row would be the forbidden move CLAUDE.md names.

**Clause line (v3):** 1 **BREACHED** (`fx_ok` false on the **window** leg, R0 and HY) · 2 disclosure
· 3′ **KILL (1)**, pending the quarter-aware re-pin · 4 clean · 5 not engaged. ⚖ **REVERT**, and
`financial.m` verified **bit-identical to HEAD**.
⚠⚠ **THE CORRECTION IS THE ROW'S MOST IMPORTANT PRODUCT.** Yesterday's verdict said this row fails
*only* the pin conjunct and that *"every economic leg of the wall passes"*. **Both were false.** I
read `strict all(irf_s(1:12)<=0) : true` — a diagnostic the source labels *"never gating again"* —
and never checked `fx_tq <= FX_WIN`. **R49 did not let a bad row through; it removed the pin that
was hiding the real wall.** A ruling that changes what a gate reports is exactly when the
half-read conjunction surfaces, and this one did.

---
## 🔁 RE-RUN on the 11.14 base (register §1.-422) — battery `L79A`, 2026-09-14. Predictions BEFORE the battery.
Base `L78A` (`a3f5b996e5e4`): `eps_i` RER −0.4921 @Q7 R0 / −0.4918 PF / −0.4921 HY; CPI y/y −0.19/−0.18/−0.20. Snapshot `snap_8.5_L79/`.
| # | prediction | a miss means |
|---|---|---|
| Q1 | build + PILOT pass; Check BR's founding row closes (BR finding count −1) | build defect |
| Q2 | `eps_i` RER magnitude **rises** in all regimes (the differential leg is 100× stronger); stays inside −2.4..−0.4 | beyond −4.8 ⇒ clause 6 kill |
| Q3 | ⭐ **the L53A killer**: `fx_ok` trough-in-window. L53A's trough went Q7 → Q13 because the CPI gap it multiplies did not turn; 11.14 made CPI turn by Q12 (PF `AU_PI_C` +0.018 @Q12). Predicted trough **≤ Q12** in R0 — stated as the row's decisive, falsifiable claim | trough > Q12 ⇒ clause-1 REVERT; the phase defect is not CPI-driven |
| Q4 | D1/D5 hold (HY solves); no new D3 kill (R50/R54 apply as coded) | kill |
> ⚠ Process note: `apply_8_5.py` APPLIES BY DEFAULT (it has `--revert`, no dry run); my "dry run" call wrote the file and the `--apply` call then failed its anchor. The snapshot was re-taken from `git show HEAD` (financial.m clean at session start) and the diff verified to be exactly the one factor + C-85 before reading any result.

### ⛔ `L79A` result (8.5 alone on the 11.14 base) — Q3 MET, D3 KILL → ONE ADJUDICATED FIX = 8.3 on top (`L80A`)
Q1 MET (build, PILOT). Q2 MET: `eps_i` RER −0.4921 → **−0.6460 / −0.6256 / −0.6502** (R0/PF/HY), inside −2.4..−0.4. ⭐ **Q3 MET — L53A's killer is gone:
`fx_ok` TRUE** (R0 path Q1/2/4/8/12 +0.0041/−0.2167/−0.5109/−0.6344/−0.4048; PF TIER 1 true), as predicted from 11.14's CPI turn. Q4: D1/D5
PASS, 2×-edge NEW 0, D2 15/14/15 unchanged. ⛔ **D3 KILL:** R0/HY `eps_g/exports_pct` class AGREE−, −0.0176 @Q3 → **+0.0231 @Q31** (ratio 0.76 < KNIFE;
both above NEGL 0.01 — neither R50 nor R54 applies, and no floor is invented after the fact). Evidence `ROW_8_5_L79A/`.
**Adjudicated fix (the stop rule's one):** L13A's standing verdict is that this unit-correct leg "lands ALONE, without its counterweight". The
counterweight production carries on a demand shock is the real long-rate differential (`alpha_s_rlong`, row 8.3), which appreciates the AUD
on the rate rise and keeps exports class-signed (production cert −0.0578 @Q19). ⇒ 8.3 applied on top; battery `L80A` scores the pair; if it
kills, BOTH revert (`snap_8.5_L79/`, `snap_8.3_L80/`).
