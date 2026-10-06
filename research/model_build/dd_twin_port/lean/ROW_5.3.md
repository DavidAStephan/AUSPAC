<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 10 (ledger 5.3) — SPLIT THE MISSES INTO PRODUCTION TICKETS AND TWIN STAGES
Tag: (none — documentary; no MATLAB, no battery, no model file)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/aux/miss_split.py, dd_twin/aux/miss_split_report.txt, research/model_build/dd_twin_port/lean/ROW_5.3.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.3/

## Object
§7.6(3): *"Split every miss into **inherited** and **own**; for each inherited item file a production
ticket, for each own item a twin stage."* Input is §1.-351's column, **consumed not re-derived** — an
earlier version over-counted INHERITED by 7 for want of a side test. **The 64 cells are 28 distinct
(shock, leg) objects**, so the output is 28 adjudications, not 64.
⭐⭐ **THE MAPPING IS THE RISK, MADE MECHANICAL.** Assigning an inherited miss to a ticket is an
**attribution**, and most P-entries are **shock-specific** (P6 the fiscal shock's CPI, P14 the FX
shock's CPI, P7 the world-demand output gap), so a leg-only match is the loose inference this session
has been caught on eight times. The rule, by script over the §4 P-table's own text:
- **EXACT** — the P-entry names **both** this shock and this leg's object ⇒ file the ticket.
- **CANDIDATE** — names the **object** but not the shock ⇒ ticket *candidate*, adjudication owed.
- **UNMAPPED** — names neither ⇒ **no ticket is invented**; it is filed as needing one.
⛔ Only **EXACT** may be filed as a production ticket in this row. **P1 is already filed** (§1.-325).
## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | the 64 cells resolve to **28 distinct (shock, leg) objects**: 12 INHERITED, 5 OPPOSED, 11 TWIN-OWN | a different count means I have mis-parsed §1.-351's report, and every downstream adjudication is built on sand |
| P2 | ⭐ the split is **consumed, not recomputed** — the script reads §1.-351's `CAUSE[..]` lines and never re-evaluates a band | re-deriving risks reproducing the side-test bug that over-counted INHERITED by 7 |
| P3 | ⭐⭐ **EXACT matches are a MINORITY**, and the majority of inherited objects get **no ticket** | if a mechanical shock-and-object rule matched most of them, the rule is too loose — a mapping that always succeeds discriminates nothing (the §1.-351 lesson) |
| P4 | every OPPOSED object is routed to a **twin stage, never a ticket** | OPPOSED means production missed the *other* way: it is twin-own of the worst kind and a ticket would misfile it |
| P5 | ⚠ **MEASURED**: how many inherited objects end UNMAPPED, i.e. have **no production ticket in the P-table at all** | this is the number that says how much of §4's P-table is missing, and it is a result, not a failure |
| P6 | no model file, no pin, no MATLAB; `mod_sha1` `737d70bf9331`; `dynare/` clean | documentary row |
## VERDICT — 2026-09-07 (numbers from `dd_twin/aux/miss_split_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⚠ **MISSED, THEN MET AFTER TWO FIXES TO MY OWN SCRIPT** | run 1 gave **25** objects: keying on `(shock, leg)` alone collapsed classes. Re-keyed on `(shock, leg, class)` ⇒ **28: 12 / 5 / 11**. Run 2 still mis-parsed one-sided bands (finding 4); after both fixes the counts hold |
| P2 | **MET** | the script parses §1.-351's own `CAUSE[..]` lines; it evaluates no band and re-derives no verdict |
| P3+P4 | ⭐⭐ **MET** | **EXACT 3 of 12** (P14 `eps_s`/CPI, P1 `eps_i`/CPI, P6 `eps_g`/CPI) · CANDIDATE 7 · UNMAPPED 2 — a minority, as required, since a rule matching most would discriminate nothing; and all 5 OPPOSED objects route to twin stages, none ticketed |
| P5+P6 | ⚠ **MEASURED / MET** | **2 UNMAPPED** — `eps_wdr/imports_pct` and `eps_s/unemployment_rate_pp` have **no entry in §4's P-table at all**; no model file, pin or MATLAB, `mod_sha1` `737d70bf9331`, `dynare/` clean |

**Clause line:** clauses 1–5 **NOT MEASURED** (documentary). ⚖ **LAND.** Pins: none. **Settles:**
1. ✅ **§7.6(3) IS EXECUTED: 28 objects split.** 12 inherited → production tickets, 16 own (5 OPPOSED +
   11 TWIN-OWN) → twin stages. **Only 3 EXACT mappings are filed**; the other 9 are recorded as owed,
   and **no ticket is invented for an UNMAPPED object**.
2. ⭐⭐ **THE P-TABLE DOES NOT COVER ITS OWN TERRITORY.** Of 12 inherited objects only **3** match on
   both shock and object; **7 are CANDIDATE** (object named, shock not — `eps_tot_perm/cpi` matches
   four at once); **2 are UNMAPPED with no entry at all**. §7.6(3) says "file a production ticket" as
   though one exists; for 9 of 12 it does not, or not unambiguously. **A measurement, not a shortfall.**
3. ⚠ **ONE MIXED-CLASS OBJECT — my first draft said three.** `eps_s/unemployment_rate_pp` is INHERITED
   under R0/HY and **OPPOSED** under PF. Genuine, and it does show **the inherited/own split is not
   regime-invariant** as §7.6(3) assumes — but on **one** object, not three. Needs a per-regime
   adjudication; not auto-filed.
4. ⛔⭐⭐⭐ **THE OTHER TWO WERE A PARSING ARTEFACT, AND THE IMPOSSIBILITY WAS PRINTED IN MY OWN OUTPUT.**
   The leg regex required a two-sided band, so a **one-sided** one (`class_bands.txt` leaves `lo`/`hi` =
   NA where the references disagree on sign — `0.24..NaN`) left the leg label stale and charged those
   CAUSE lines to the **previous leg**: two phantom mixed objects, and two real ones hidden
   (`eps_tot_perm/consumption_pct`, `.../policy_rate_ann_pp`). ⚠ **The report showed
   `eps_tot_perm/cpi_inflation_yy_pp` as INHERITED `R0/PF/HY` AND TWIN-OWN `R0/PF/HY` — the same regimes
   both sides, which cannot mean "mixed by regime". I read it and did not see it; the verifier did.**
   ⇒ **an impossible row in your own output is a defect in the instrument, not a surprising result.**
5. ⭐ **P1's MISSED COUNT CAUGHT THE FIRST BUG** — 28 predicted, 25 delivered, so I looked for a cause
   instead of adjusting the prediction. **A missed count is a lead.** It did not catch the second.
**Next:** `5.4` (walls + guard sweep + R6's versioned Check W re-freeze), `5.6e`, `5.6f`, `4b-M1`, `3.8C`, `M10`; the 7 CANDIDATE + 2 UNMAPPED mappings and the 1 mixed-class object are owed.
