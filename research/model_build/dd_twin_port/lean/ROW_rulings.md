<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 1 — THE RULINGS SWEEP (no battery, no model change)
Tag: (none — no battery)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: research/model_build/dd_twin_port/lean/ROW_rulings.md, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md, research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md, research/open project issues.md, dd_twin/aux/check_stage.py
Snapshot: research/model_build/dd_twin_port/lean/snap_rulings/

## Object — R1 R2 R4 R5 R6 R14 R16 R17 R18 R21 R22 block every remaining ladder row. Taken PROVISIONALLY
under the standing no-pause authorisation, each with a reversal path. No coefficient moves, no `.mod`, no pin.

## Dispositions
| R | take | why (evidence) | reversal |
|---|---|---|---|
| R1 | **AUTHORISE K7/K8 read-only, FIN_DEFAULT NOT flipped** | the 08-22 KILL was on a stale archive; probe PASSES K0–K6 per-vintage (§1.-276(3), `rb3a_probe_report.txt`). Flipping `FIN_DEFAULT` is 4b-M2's question, not this one | withdraw the authorisation; no code stands under it |
| R2 | **the reading already in practice**: the CPI leg scores production's HEADLINE `pi_au`; `gdp_deflator_inflation_qtr_pp` stays NULL-scored | rows 2.2/3a landed exactly this (§1.-294, §1.-274); the convention has been applied implicitly since | one register entry re-scoring the leg in `equivalence_legs` |
| R4 | **DEFER to Phase 6** (blocks nothing today) | `alpha_ph_y = 0` is a production imposition for BK; re-testing it in the twin is an estimation question, and no ledger row names R4 as its blocker | re-open as a Phase-6 row |
| R5 | **CLOSED for the twin — it is a PRODUCTION TICKET** | ticket P1 already filed §1.-325 (`PRODUCTION_TICKET_P1_TAYLOR_PRINCIPLE.md`); `dynare/` is READ-ONLY here | none needed; the ticket is the record |
| R6 | **VERSIONED RE-FREEZE AT ROW 5.4**, scope = all 11 S2 drifts + BOTH S3 tokens + E6-b, manifest `register:` line citing this entry | measured today: 11/11 files drifted since the §1.-262 re-freeze; tokens changed on `monetary_irf` (7→6 outside) and `rb3a` (KILL→PASS). R12-P requires the scope to name pf_phase0/pf_phase2 S2 + rb3a S3 + E6-b | re-freeze deferred again by register entry; the seal is never re-cut early |
| R14(i)+(ii) | **(i)** certified-quarter magnitude is a **PRINTED DIAGNOSTIC, not a new kill** (adding a kill is not "the reading in practice"); **(ii)** a bare `t1b_sign_ok` 1→0 with label (none) and a TOWARD argmax is **NOT a kill** — it rests on phase, which TIER 2 already blocks (L34A) | as noted | drop the column; re-open (ii) — no code stands under it |
| R14(iii) | ⛔ **REFUSED provisionally — filed for the principal** | (iii) would exempt exactly the leg class that reverted L34A. Weakening a kill clause so a parked stage can pass is clause 4's forbidden move one level up. Refusing is a result, not a block | the principal rules; 3.3b proceeds under the literal clause |
| R16 | **the default that needs no ruling: §1.-323's emptying STANDS, the R8 block stays EMPTY** | `STANDING_CLAUSES.md` already records the block at 0 members; a battery revert does not undo a register entry (§1.-324 §5) | a register entry refilling the block — never a pin edit |
| R17 | **ADJUDICATED RE-PIN WITH THE REASON** (never a re-derived tolerance) | trap 3: a wall derived to let a lagged-PV stage pass is a typed wall. 4c-H3 already wrote `FX_Q1_POS_PIN \| HY` from the run's own measurement — same pattern | re-pin by register entry with the superseded value quoted |
| R18(a) | ⛔ **REFUSED provisionally** — the carry it asks for is an exemption **no clause provides**. The ONLY mechanism is an R8-block entry, which takes a register entry AND the admission rationale "under 5 % of certified in every state measured" — **UNMEASURED for these two legs**. Taking it would be inventing an exemption class | verifier read (b), 2026-09-07: with the legs sign-licensed, R8 empty and §1.-299 not reaching them (their `t1b_sign_ok` was 1), an AWAY flip is a clause-3 REVERT and no sentence exempts it. `STANDING_CLAUSES.md` | the measurement is filed as 3.3b's precondition; an R8 entry may still be proposed on it |
| R18(b) | **the legs are SIGN-LICENSED; the why-note at `dd_twin/aux/equivalence_ledger.txt:64` is FALSE and its correction is OWED — FILED on 3.3b, NOT done here** (this row edits no `dd_twin/` file but the tool fix) | the R8 block is EMPTY (§1.-323/-324) so nothing exempts them. Check Q's class: a verdict true, its note false. ⚠ the battery reprints that note into `equivalence_legs.csv` every run until it is edited | restore the note by register entry |
| R21 | **(i) CLOSED NEGATIVE** | the decider ran (ARM V, §1.-339): (iii) is live only at ρ=0.90, which the sweep *bracketed* — taking it is tuning toward the wall, and it is a second deliberate divergence from production's 0.995. (i) costs the twin nothing: the wage curve already carries the full backward `AU_PV_U` (§1.-331) | re-open with a ρ chosen on modelling grounds, never on the sweep |
| R22 | **(a) as INTERIM; (β) filed as ladder row `3.8C`** | (α) is refusable on its own measured two-loading contradiction (0.914712 vs 0.957337, neither 0.909994); (β) is the only faithful repair and is a large stage | (a) is a disclosure — drop it when 3.8C lands |

## Phase 3 — ⛔ STAYS PARKED
R18(a) refused, so nothing lifts the §1.-324 park: with the legs sign-licensed and clause 3 literal, 3.3b
faces the wall that killed L35B. **3.3b's first obligation is the MEASUREMENT** (the two RER legs' twin
response as a share of certified, every state) that would decide an R8-block entry — a measurement row,
not a port. **The ladder is not blocked**: `5.1`, `4b-M1`, `3.8C` are open and need no ruling.

## Predictions (pre-registered) and VERDICT — 2026-09-07
| # | prediction (band) — "what else would produce this" | MET? | evidence |
|---|---|---|---|
| P1 | no coefficient/`.mod`/pin ROW/`dynare/` change (exact) — a rulings row editing the model is out of scope by construction | **MET** | `check_stage.py rulings` S4 "no pin file modified", S5 "dynare/ clean" |
| P2 | `check_stage.py rulings` PASSES S1–S5 (exit 0) | **MET** | exit 0, all five sections `+` |
| P3 | guard sweep unchanged: Z FAIL(41), BR FAIL(1), W FAIL, rest PASS (exact) — a docs-only row moving a guard would mean a guard reads prose | **MET** | sweep at both ends of the row, line for line; Check O moved PASS→PASS (52/81 → 63/85 LANDED/RULED) |

**Clause line:** clauses 1–5 **NOT MEASURED** (no battery ⇒ no wall, sign leg or ratchet evaluated);
clause 3 vacuous, no leg re-scored. ⚖ **LAND.** Register **§1.-343**; ledger R1 R2 R4 R5 R6 R14 R16 R17
R18 R21 R22 → RULED. **Pins moved: none.** Twin unchanged `737d70bf9331`.

**Found, not looked for**
1. ⭐ **ROW 0's tool could not express the register's path.** `check_stage.py` S3 parsed a snapshot path as
   `(\S+)`, so `research/open project issues.md` was inexpressible. Fixed to accept a quoted path (control:
   the quoted register resolves, a wrong sha still fails); the register is declared but **not snapshotted**
   — a revert never un-writes a register entry (§1.-324 §5).
2. ⚠ **The prompt's §2 omits Check W FAIL** (failing since the §1.-262 re-freeze, expected by design until
   5.4 — measured 11/11 files drifted, both S3 tokens changed); its **§3 wrongly gates Phase 5 on Phase 3**
   (`5.1` was already OPEN at §1.-333); and **R18/R21/R22 had no ledger rows**, so Check O could not see them.
3. ⭐ **The verifier STOPPED this row's first R18 disposition, right on three counts**: R18 was never in the
   prompt's table (so "a departure from its recommendation" was false provenance), "is corrected" claimed an
   edit that had not happened, and R18(a)+(b) as first taken contradicted each other. R18(a) is now REFUSED
   rather than granted on an exemption the clause system cannot express.

**Stays open:** R14(iii) and R18(a) refused-and-filed (both the principal's); R6 executes at 5.4; the
`equivalence_ledger.txt:64` note correction is owed on 3.3b. **Next:** `5.1`, `4b-M1`, `3.8C`; `3.3b` only
as a MEASUREMENT row.
