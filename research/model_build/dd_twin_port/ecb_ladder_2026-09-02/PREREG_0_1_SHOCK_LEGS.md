# PREREG — **LADDER ROW 0.1: `shock_legs.m` SCORES THE OBJECTS IT HAS.** A REPORTING change; the model is not touched.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery AG2): endo 358 (aux 68) | exo 121 | param 713 | mod_sha1 9e5ba48a39e6 | coverage 146/377 -->
<!-- ladder: research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md §7.1 row 0.1; ledger WORKFLOW_STATUS.md -->

## §0 WHAT AND WHY

SYNTHESIS T17: the parity instrument scores the wrong object on three columns. (a)
`govt_investment_pct` is `<NULL>` on the ground *"the twin's fiscal block carries AU_G only; no
public investment"* — **false since M5 STEP B+C** (`blocks/fiscal.mod:346` carries production's
`dln_ig` law on `AU_IG`, read by eight equations; inventory row `dln_ig | AU_IG | PARTIAL`).
(b) `gdp_deflator_inflation_qtr_pp` is `<NULL>` on a corrected, TRUE ground (§1.-270(7)) and
ruling **R2 is OPEN**. (c) no year-ended CPI leg exists, so the RBA band (−0.10..−0.25 pp
year-ended per +100 bp) cannot be read off the twin.

**What this stage does, and does not do:**
- **(a) un-NULLs `govt_investment_pct` on `AU_IG`**, the same `100*Δlog` construction as `AU_G`
  (production's column is `100*ln_IG`, `make_shock_csvs.m:17`; `ln_IG` is the running sum of
  `dln_ig`, au_pac.mod:3104; the twin's `AU_IG` is the level whose `diff(log)` is that law).
- **(c) adds `cpi_inflation_yy_pp`**: on BOTH sides the 4-quarter moving sum of the quarterly
  deviation — exact for a log-difference rate, and the same transform applied to the certified
  column and to the twin's own `dpi` (`shock_cert_derived.m`, ONE place). Owner block `pQ`.
- **(b) leaves `gdp_deflator_inflation_qtr_pp` NULL** — R2 is the principal's; §1.-270(7) says in
  terms that scoring the narrower object is *"a PRINCIPAL'S DECISION, not a repair"*. What it
  adds is a **SHADOW read**: the ruled substitute `100*diff(log(AU_PQ_NM))` is PRINTED beside the
  NULL row on every shock, marked REPORTED-NOT-SCORED, so R2 can be ruled on a number that is
  live at every battery instead of one probe. It enters NO verdict, NO token, NO ratchet.

## §1 WHAT CHANGES (files)

| file | change |
|---|---|
| `dd_twin/parity/shock_legs.m` | `govt_investment_pct` → `AU_IG`; new row `cpi_inflation_yy_pp`; second output `SHADOW` for the NULL leg; header rewritten to state the TRUE grounds |
| `dd_twin/parity/shock_cert_derived.m` | NEW. Appends `cpi_inflation_yy_pp` to a certified table; carries its own control (§3 C2) |
| `dd_twin/parity/equivalence_battery.m` | call the derivation after `readtable`; `OWN` gains `govt_investment_pct→fiscal`, `cpi_inflation_yy_pp→pQ`; NULL row prints the SHADOW number |
| `dd_twin/parity/shock_battery.m` | same three edits; the stale NULL comment corrected |
| `dd_twin/aux/equivalence_ledger.txt` | `UP-fiscal` prose RESTATED: "the twin has no AU_IG" is false; legs/tiers **not** extended (what licenses the new leg is measured, not granted) |

Nothing under `dd_twin/blocks/`, `dd_twin/model/` or `dynare/` is touched.

## §2 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **L01-P1** | dimension triple **identical** `endo 358 / exo 121 / param 713`, `mod_sha1 9e5ba48a39e6`; `PILOT ALL PASS`; BGP walls 0.013/0.022/0.020; every PF token unchanged | any change ⇒ this was not a reporting change ⇒ **REVERT** |
| **L01-P2** | ⭐⭐ **all 136 existing rows of `equivalence_legs.csv` IDENTICAL** in verdict, peak quarter and value (`diff_legs.py` restricted to the old leg names: 0 moved). NULL count 18 → **9** | any existing leg moving ⇒ **REVERT** |
| **L01-P3** | rows 136 → **154** (+9 `govt_investment_pct`, +9 `cpi_inflation_yy_pp`); the shock battery's leg count rises by the same 18 and its 6-shock token may change ONLY in its counts for the new legs | a different count ⇒ a leg was dropped or double-counted ⇒ STOP |
| **L01-P4** | the new legs' verdicts are **unknown by design**. Certified values (from the CSV, exact): IG peaks `eps_c −0.0145@Q58`, `eps_g −0.0295@Q26`, `eps_i −0.2022@Q29`, `eps_pibar_au +0.5053@Q31`, `eps_pop_bar +1.0117@Q200`, `eps_s +0.0900@Q32`, `eps_tot_perm +0.7748@Q200`, `eps_ustar +0.6421@Q14`, `eps_wdr +0.2110@Q200`; y/y CPI peaks `eps_i −0.2732@Q7`, `eps_s −0.9043@Q3`, `eps_pibar_au +0.5010@Q11`, `eps_tot_perm +0.2346@Q2`, `eps_g −0.0251@Q16`, the rest CERT-NEGLIGIBLE (<0.01). **Every non-INSIDE new leg with no licensing ledger row lands DEFECT** (no row names either leg; only the shock-scoped `*` rows `UP-supply` (eps_ustar, eps_pop_bar; tiers 23) can license) | none — these are measurements |
| **L01-P5** | ⭐ **PRE-REGISTERED PIN MOVES.** Check Z's ratchets are RE-BASED, not relaxed: each new DEFECT gets an `OPEN` line whose note cites this prereg; `TOTALGAP`, `INSIDE` and any `UNPORTED` count that rises are re-pinned to the post-0.1 totals **with the old value kept in the line**. Growth is admissible **only on the 18 new legs**; §4 clause 2 is amended to exactly that | any growth on an EXISTING leg ⇒ **REVERT** |
| **L01-P6** | `eps_i / cpi_inflation_yy_pp`: production's own certified trough is **−0.2732 pp @Q7**, i.e. **outside** the RBA band (−0.10..−0.25) by 0.023 — recorded here as a class disclosure about PRODUCTION, not the twin (CLAUDE.md: comparator bands warn, never block) | none |
| **L01-P7** | the SHADOW `gdp_deflator` number is finite on all 9 shocks and reproduces the §1.-270 probe on `eps_tot_perm` (twin substitute **≈ −0.02 @Q1**, sign opposite the certified +1.1888) | a different number ⇒ the substitute is not `100*diff(log(AU_PQ_NM))` ⇒ STOP |

## §3 CONTROLS

- **L01-C1** `shock_cert_derived` applied to a constant column `c` returns `[c,2c,3c,4c,4c,…]` to
  1e-12 — asserted **inside the function on every call**, so a mis-aligned window is seen to fail.
- **L01-C2** the twin-side y/y equals the twin-side quarterly leg's own 4-sum to 1e-12 on every
  shock (asserted in-battery; the two are built from the same `dpi`).
- **L01-C3** `diff_legs.py` against `equivalence_legs_BEFORE_0_1.csv`: 0 of the 136 old legs moved
  (this is L01-P2, made a control by being run).
- **L01-C4** the SHADOW row is printed for every shock and enters no token: the equivalence token's
  six counts equal the CSV recount (Check Z S1), with NULL = 9.
- **L01-C5** Check T re-run: the rewritten comments raise no unadjudicated candidate, and the
  `UP-fiscal` restatement keeps the withdrawn sentence visible in brackets.
- **L01-C6** Check O: row 0.1 LANDED citing a battery token that exists and a register entry that
  exists (this stage's `§1.-275`).

## §4 KILL CLAUSES (PREREG_CPI_AGGREGATE §4, amended at 2 only)

1. `PILOT GATE` not ALL PASS / any BGP wall / any PF wall set regresses ⇒ **REVERT**.
2. ⚠ **AMENDED FOR A REPORTING STAGE:** Check Z growth confined to the 18 NEW legs is the
   pre-registered cost of un-NULLing and is RE-BASED in the pin; growth on ANY EXISTING leg, or
   INSIDE falling on any existing leg ⇒ **REVERT**.
3. Any EXISTING leg changes sign, quarter or value ⇒ **REVERT** (a map edit that reaches a leg it
   does not name). New legs cannot "flip away" — they were unscored — a sign miss there is a
   FINDING, pinned OPEN.
4. Any control L01-C1..C6 fails ⇒ **STOP**.
5. Check H is not touched by this stage (no accumulator changes); if it moves, STOP and read why.

## §5 BATTERIES
`L01A` — the landing. `L01B` — confirming pass after the pins are written (Check Z must PASS on
the re-based pin, and every other guard must be as at AG2).
