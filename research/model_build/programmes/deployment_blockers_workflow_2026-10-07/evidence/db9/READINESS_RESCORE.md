<!-- model-sha1: 77c2f1ad926877221eadcebe3f44e65c5fc63d2f | repo-head: 09ccfd6 | flags:  | written: 2026-10-09 -->
# DB9.5 — the readiness matrix of REVIEW.md §0, re-scored against the evidence produced since 2026-10-07

## (a) Method

A fresh-context read, 2026-10-09 ~13:30, on the record joint blob 77c2f1ad9268 (Amendment 9, battery DB5L2, landing tier). Read:
`research/audits_reviews/rba_deployment_readiness_review_2026-10-07/REVIEW.md` (§0 matrix, §3 findings and their "→" annotations, §5);
`WORKFLOW_DEPLOYMENT_BLOCKERS.md` (B1–B6, DB0–DB9, exit criterion §14); the Phase DB ledger rows in
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`; `NIGHT_REPORT_2026-10-08.md`,
`DECISIONS_DB_2026-10-07.md`; the evidence folders db1–db9 (DB1_RESULT/S tables by pointer, `db4/episodes/SUMMARY.md`,
`db4/db41_T1/COMPOSITE.md`, `db5/comfx_impact.md`, the db9 logs); register §1.-736..-778 (for what was done and ruled);
`auspac/scenario/DISCLOSURES.txt` (36 lines), `auspac/KNOWN_LIMITATIONS.md`, `auspac/OPERATOR_GUIDE.md`,
`documentation/AUSPAC_MODEL_DESCRIPTION.md` (exists, 1,743 lines), the paper's `sections/S01..S12` headings, `appendix/R_reference.tex`
and `S12_conclusion.tex`, the forecast-evaluation `REPORT.md`, `PRODUCTION_READY_DECLARATION_v3.md` Amendments 8–9, and (pointed to by
disclosures 1/16) `auspac/probes/class_table_report.txt` (P5 exit = 77c2f1ad9268). **Ran nothing** except `model_facts.py --stamp` and
greps; no MATLAB, no battery, no guard. Every number is a pointer to the file or entry cited. **Caveat:** DB9.1/DB9.2 are OPEN — the
record-tier close battery DB9C1 started 13:06 and its log was empty at writing (`evidence/db9/close_T3.log`), so this re-score rests on
the landing-tier battery DB5L2 and on comparator/wedge/forecast evidence measured one record back (8234b53d3a93, §1.-777).

## (b) The re-scored matrix

Rule applied: a use moves only if the evidence shows the §0 reason gone; a reason DISCLOSED rather than fixed does not move "not fit";
a reason the principal RULED a design/limit is marked "ruled limit" (the workflow's §14 term) but does not make the use fit.

| use | was | verdict | why (evidence) — what changed since 2026-10-07 |
|---|---|---|---|
| Author-run what-if deviations, R0, monetary and fiscal legs, 1–3 years, with the disclosures | usable now, GDP only with confidence | **usable now, GDP only with confidence** (unchanged) | The double count is gone on consumption/employment/prices (DB1.4, §1.-754; S8 −0.32/−0.22/−0.44) and the fiscal unemployment cell is inside in every regime (disclosure 1). But consumption per +100 bp is still beyond the band's deep edge (−0.31 R0, −0.33 HY, −0.41 MCE vs −0.30..−0.12; Amendment 9, S12) and monetary unemployment flipped from over- to UNDER-response, below the band in R0/HY (+0.069/+0.094 vs 0.11..0.22, tagged OPPOSED in `class_table_report.txt:413-420`); business investment's double count only partly removed (disclosure 34). GDP stays the one path to hold with confidence. |
| The same in MCE/HY (announced or surprise paths, deviations only) | usable, with the regime named on every number | **usable, with the regime named on every number** (unchanged; better evidenced) | T = 300 re-solves differ from T = 200 by ≤ 6e-6 (MCE) / 5e-8 (HY) (DB4.7, §1.-748); the m=1 wedge is measured on the six MCE hosts (DB2.6, §1.-768; MCE only, §1.-778); the surprise-sequence option exists with C-EQ-S exact (DB8, §1.-766). HY still sits outside the R0/MCE bracket (D4 disclosed, §1.-776). |
| Exchange-rate, terms-of-trade, world-demand or import-price scenarios | not fit | **not fit** (one of four reasons fixed) | FIXED: the import-price consumption sign (DB5.3, §1.-776; fuel trough −0.039 % R0/HY). DISCLOSED, not fixed: the appreciation's opposed u lobe, halved by DB1.4 (−0.61 → −0.26 pp) but the class-form fix failed its bar (DB5.6, R198b §1.-757); re-measured 2026-10-10: −0.24 pp @h15 on 77c2f1ad, −0.23 pp on the DW1 record, ratio 0.75 (§1.-782, §1.-784, disclosure 16). DISCLOSED (R204, §1.-781, 2026-10-10): commodity→AUD impact 0.17–0.19 vs data 0.22–0.27 — R199's build condition failed (the impact term estimated in the model's own law on the US$ index is zero, t −0.36), so the gap is disclosed (line 4) and its two simulation-only causes and the A$-numeraire defect are filed for the next programme. RULED LIMIT: world demand at half the class (§1.-544); its investment sign is that item's consequence (DB5.4). Still: ToT GDP +0.70 vs 0.33..0.35 (class table:489). PARTLY FIXED 2026-10-10: fuel → dwellings +0.31 → +0.09 % (DW1, §1.-784; dwelling real rates on expected inflation), and the appreciation's dwelling fall −1.26 → −0.74 % (band edge −0.65). |
| Scenarios about the policy rule, r*, the inflation target, or forward guidance under partial credibility | not fit | **not fit — RULED LIMIT for rule/r*/anchor (R206, §1.-781); partial credibility BUILT (PC1, §1.-783)** | RULED: the price-level-path anchor is the design (R196, §1.-753); no r* term (R197); rule arithmetic printed (line 33) and the tool REFUSES rule/anchor/r* specs (C-RULE, SCN S7, §1.-743). FIXED: unannounced-surprise sequences in MCE/HY (DB8, §1.-766), so announced-vs-surprise bracketing of a rate path is now possible. BUILT 2026-10-10: partial credibility, a fixed weight c on the announced instrument path, identities to both endpoints walled (PC1, §1.-783, disclosure 9). |
| Baseline forecast of record, or scenarios whose level paths are published | not fit | **not fit** (unchanged) | The pre-registered T2 headline is unchanged: 3/16 vs AR, 0/16 vs no-change, INCOMPLETE (REPORT.md §1). The R200 composite (N = 43, with look-ahead) is a coverage statement only: 6/16 vs AR, u RMSE 2.8–4.6× AR (`db41_T1/COMPOSITE.md`). Recursion on samples ending 2020–22 still fails; R200 DISCLOSES it rather than fixes it (§1.-773). Launch u swing halved (+1.48 → +0.78 pp, disclosure 36) but present, a launch convention (R145, DB4.2). Episodes mixed (§1.-765); R158 still deferred (DB4.5 PARKED). |
| Nominal, fiscal-sustainability, NFA or deflator paths beyond ~10 years | not fit | **not fit — RULED LIMIT (R205)** | No DB row addressed this row: NFA mean reversion, the Baumol drift (R110) and the nominal discrepancy (disclosure 26) stand as on 2026-10-07; disclosures 5, 26, 28 unchanged. RULED LIMIT (R205, §1.-781, 2026-10-10): beyond about ten years these paths are a use limit of the model of record (line 5). |
| Handover to RBA analysts; running on RBA infrastructure | not ready | **not ready** (narrowed: the document half is met) | FIXED: a generated dd model description (DB6.1, §1.-751); paper S02–S12 and Appendices B–D re-targeted, the ll text demoted to Appendix R (DB6.2, §1.-777, uncommitted at writing); 189 files purged of machine paths behind one config file (DB7.1, §1.-747); operator guide passes the fresh-reader test (DB6.5, §1.-759); aggregated sweep (DB7.2); scripted data builders (DB7.5). NOT MET: no second machine has run a clean clone (DB7.4 PARKED on R194, S12 ¶"one machine only"); runners remain zsh (OPERATOR_GUIDE §2). |

## (c) Blocker end states

| # | end state | one line, pointers |
|---|---|---|
| B1 PAC double count | **PARTLY FIXED** | Confirmed on four hosts (§1.-738); FIXED on consumption, employment, prices by `kind dl` (DB1.4, §1.-754, Amendment 8); business investment only halved (S +3.05 → +2.40), left as built by R195 (2c) and DISCLOSED (line 34). |
| B2 identification and provenance | **DISCLOSED** (+ instruments) | Provenance table and Check PV-TAB (DB2.1); anchor tests reject all six testable ported EC speeds (DB2.2, §1.-763); employment/dwellings ports outside their 95 % sets (DB2.4, §1.-764); kept by R201 (§1.-772); host roots (DB2.3), calibrated-leg sensitivity (DB2.7), wedge (DB2.6); lines 29–32. No speed is AU-identified. |
| B3 nominal anchor and rule | **RULED LIMIT** | R196: price-level-path anchor is the design (DB3.2 showed the ULC form loses the anchor, §1.-742); R197: no r*; line 33 + C-RULE refusal (§1.-743); README text marked superseded (DB3.1). |
| B4 validation | **PARTLY FIXED** (mostly DISCLOSED) | Done: launch-dive trace (DB4.2), episodes (DB4.3), AU evidence table (DB4.4), scale ladder + C-RANGE (DB4.6), T = 300 (DB4.7), stability statement (DB4.8), T1 coverage of 18 origins (R200). Not done: OOS skill (T2 headline unchanged), post-COVID re-estimation (disclosed, R200), R158 comparison (DB4.5 PARKED), the @RBA band row still unscored (DB4.4 left it for a battery). |
| B5 Australian shocks | **PARTLY FIXED** | Import-price income channel FIXED (DB5.3, §1.-776); FX→u opposed lobe DISCLOSED (DB5.6 stopped, R198b); world-demand investment sign DISCLOSED as a closed item's consequence (DB5.4); commodity→AUD impact **OPEN** (re-measured 20–35 % under, R199 test fixed, build decision not taken). |
| B6 handover and portability | **PARTLY FIXED** | DB6.1–6.7, DB7.1–7.3, 7.5–7.6 RULED/LANDED; DB7.4 second machine PARKED on R194 — the one item that decides "running on RBA infrastructure". |

## (d) Still not fit, not ruled a permanent limit — the next programme's first items

1. **Baseline forecast / published levels** (matrix row 5): no demonstrated OOS skill on the pre-registered test; unemployment launch
   dynamics (momentum 0.80 × launch growth, DB4.2) and the u RMSE multiple; post-COVID re-estimation failure (R200 disclosed only);
   R158's RBA-forecast comparison (deferred by the principal, not ruled a limit).
2. ~~**Nominal / NFA / deflator paths > 10 years** (row 6)~~ — RULED A USE LIMIT (R205, §1.-781, 2026-10-10).
3. **Commodity→AUD impact** (row 3): R199 resolved to DISCLOSE (R204, §1.-781); what remains is the A$-numeraire defect of the commodity history and the realised-price lag behind a trend shock (filed, §1.-781).
4. **Appreciation's opposed unemployment lobe** (row 3): disclosed after DB5.6's stop, but not ruled a permanent limit; re-measured on 77c2f1ad (−0.24 pp @h15, ratio 0.75, §1.-782).
5. **Terms-of-trade GDP and RER outside the class** (row 3; F-DH5a "not landable", disclosure 4) and the **fuel → dwellings spike** (cut from +0.31 to +0.09 % by DW1, §1.-784; the consumption real rate still reads headline CPI).
6. ~~**Partial-credibility forward guidance** (row 4)~~ — BUILT (PC1, §1.-783): a fixed weight c, certainty-equivalent, no learning.
7. **Second-machine run** (row 7): DB7.4 PARKED on R194; without it "running on RBA infrastructure" cannot become usable.
8. **Monetary unemployment under-response** (row 1's qualifier): R0/HY now below the band with an OPPOSED tag; disclosed (line 1: "read
   a monetary unemployment path as a lower bound"), not ruled.

## (e) Disagreements and verdicts not decided

- **`KNOWN_LIMITATIONS.md` §3–§5 contradict the evidence** (head regenerated 13:23 today; the owned body is from 2026-10-07): it says the
  import-price channel is parked (landed §1.-776), DB8 is open (§1.-766), the paper's §4–§10 describe the archived model and DB6.2/DB6.1
  are open (§1.-777, §1.-751), DB7.5 is open (§1.-769), and that the eps_s opposed lobe is "the employment host's own oscillation …, not the
  real-wage leg (DB5.1, §1.-745)" — §1.-749 says the opposite (the real-wage leg carries it; knock-out −0.61 → −0.24). Its §4 says "every
  2019Q2–2024Q2 origin fails", against §1.-773. Its §2 matrix is the 2026-10-07 matrix verbatim (with "REVIEW.md REVIEW.md"). §6 promises
  a validity-range disclosure line that does not exist in `DISCLOSURES.txt` (line 34 went to business investment; DB4.6 deferred it).
- **Disclosure 6** still quotes the swing as "+0.13 at Q1 … +1.27 at Q8" on the "record model"; disclosure 36 and Amendment 8 put it at
  +0.78 pp by Q13 on the record. Line 6 was not among DB9.3's refreshed lines (§1.-778).
- **Disclosure 16** says the opposite lobe "has not been re-measured since rows DB1.4 and DB5.3"; REVIEW §3.1's annotation and DB5.6's
  control give −0.26 pp / ratio 0.73 on the DB1.4 record (8234b53d3a93). True only for the DB5.3 record, which moved eps_s consumption
  materially; the current lobe is unmeasured.
- **Amendment 9** says B5 "(the import-price channel) is FIXED"; true of the consumption sign, but the same fuel shock still spikes
  dwelling investment through the headline-CPI real rate (line 11), so import-price scenarios are not clean.
- **The DB1 exit "B1 FIXED on three hosts"** is right on the S statistic, but the fix moved monetary unemployment below the class band in
  R0/HY; the class table tags it OPPOSED "AUSPAC-OWN of the worst kind". A warning, not a wall (bands rule), but a user-visible trade.
- **`research/OPEN_ITEMS.md`** still lists DB2.2…DB7.2 as open, "the paper's ll-era sections", and "surprise sequence not built" — stale until
  the phase-close regeneration.
- **Scoreboard gap:** DB5L2's token carried an unscored BGP WALL FAILURE line (a probe-control artefact per §1.-778; the growth walls held);
  the D5 fix is filed for DB9.1. Until DB9C1 reads, the record has no record-tier battery on 77c2f1ad.
- **Workflow coverage:** no blocker B1–B6 maps to matrix row 6, so §14's exit (every row usable or ruled limit) cannot be met by this
  programme as written — it needs a ruling.
- ~~**Undecided:** whether R196/R197 count as the principal ruling the *use* (rule/r*/target scenarios) a permanent limit, or only ruling the
  model's *design*.~~ DECIDED: the use is a permanent limit (R206, §1.-781, 2026-10-10). I scored them "ruled limit" because the tool refuses those specs by design (C-RULE); the principal should confirm.
  Also undecided: whether the paper re-target counts before its pending independent read and commit (§1.-777).
