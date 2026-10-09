<!-- written 2026-10-07 23:40 by the overnight session; completed in the morning pass. Every number is a pointer to the register entry or evidence file named. -->
# Overnight report, 2026-10-07 → 08 — the deployment-blockers programme after DB0

**Headline.** Eleven ledger rows closed as measurements or instruments, three rulings wait on you (R195, R196, R197), one LIVE row is
parked at its own STOP, one engineering row (the path purge) is applied and awaits its control battery. Nothing committed since
2e55f7e1; the tree carries everything. Guard sweep at writing: all pass except Check SCN S8 (reports regenerating) and Check PATHS (one
pending report file).

## What was decided by the rules you fixed, and what needs you

| row | state | what it says | needs you |
|---|---|---|---|
| DB1.1–1.3 (§1.-738) | RULED | the PAC double count is CONFIRMED on all four named hosts under R190 (S8: consumption +0.66, employment +0.81, business investment +3.05 on eps_i, prices +0.59); the mining control reads −0.19 only on a transitory commodity arm | — |
| DB1.4 (§1.-739) | PARKED | remedy (i) `kind ll→dl`, built in a clone only: C-Q1 STOP (no-shock GDP −0.047 % at Q1, consumption −0.14 % at Q20; after recalibration −0.17 % at Q200 — the DP2c pattern); verifier STOP: the pilot re-estimates the employment host; business investment's double count not repaired by (i). Tier-0 IRF effect: consumption −0.65→−0.31, eps_s unemployment sign repaired | **R195**: (a) revert and disclose [recommended]; (b) re-scope under a new C-Q1 ruling for re-mint rows + held coefficients; (c) remedy (ii) |
| DB2.1/2.3/2.7/2.8 (§1.-740) | RULED | provenance table (17 estimated-AU / 291 ported / 99 value-only / 9 calibrated / 40 launch / 260 minted / 24 typed / 45 unclassified), host roots (employment 0.89∠8.4 q), the calibrated-leg sensitivity table, disclosures 29–33 | — |
| DB3.1/3.2 (§1.-741/-742) | RULED | the class anchors a markup over trend-ULC (FR-BDF) or inflation only (ECB); the ULC-markup clone loses the nominal anchor and fails LR4 (0.66 of +1 pp) | **R196** (DB3.3): (a) the price-level-path anchor is the design [recommended]; (b) a debt → DB3.4 |
| DB3.5 (§1.-743) | RULED | disclosure 33 (rule arithmetic: 0.80 long-run inflation response, no r*), the tool refuses rule changes (C-RULE, SCN S7) | **R197**: build an r* term? (the test is fixed in the entry) |
| DB4.2 (§1.-744) | RULED | the launch unemployment dive is the employment host's momentum term (0.80 × launch-quarter growth); EC opposite; add-factor 10× smaller; 2023Q1 cannot run | — |
| DB4.4/4.8 (§1.-745) | RULED | the Australian evidence table with page cites; the stability statement | — |
| DB6.3 (§1.-746) | RULED | `auspac/KNOWN_LIMITATIONS.md`, generated head + owned body, Check KL; passed the fresh-reader test after a preamble was added | — |
| DB6.4 (§1.-750) | RULED | `auspac/README.md` is a 91-line manual; the diary is `README_BUILD_HISTORY.md`; Check README-NAMES | — |
| DB6.1 (§1.-751) | RULED (partial) | `documentation/AUSPAC_MODEL_DESCRIPTION.md` generated (409 equations by block, glossary, parameters, loadings) + preamble after a fresh-reader STOP; Check DD-DESC; the LaTeX appendix bodies are DB6.2 | — |
| DB6.2/7.6 (§1.-752) | partial | Check PATHS; 66 dead paths in the paper fixed; two rename-damage sentences reworded; CONTRIBUTING.md | — |
| DB6.6 (§1.-745) | RULED | `research/RULINGS_INDEX.tsv` (R3..R197, 190 with an origin) and `research/OPEN_ITEMS.md`, Check RIDX | hand-correct the index once |
| DB7.1 | applied, control pending | 189 files purged of machine paths; `auspac/aux/auspac_env.sh` + `auspac_paths.m`; Check PATHS-LIVE; the control battery DB7L1 runs in the night chain — if its reports differ from DB0L3's, the purge is reverted | — |
| DB4.6/4.7, DB5.1 (knock-outs), DB5.4 | queued | in `tools/db_night_chain2.sh` after the example regeneration | — |

## Things I did that you should know
- At about 23:45 I ran `git stash` by accident inside a diagnostic command and popped it within a minute; the tree was restored in full (255 paths) and the example regeneration ran through it. Check S8 will show any report written in that minute.
- I overwrote Check V's pin (`provenance_pin.txt`) once with my own ratchet and restored it from git before anything was committed; mine is `provenance_table_pin.txt`.
- The workflow and the DB1.4 prereg cited R147 for C-Q1; R147 is withdrawn (§1.-694) and the citations are corrected: C-Q1 is read before recalibration for every row.
- The night chains' results (ladder validity ranges, T = 300 re-solves, the DB5.1 knock-outs, the world-demand investment sign, DB7L1) are appended below in the morning pass.

## Morning pass (03:00–03:30; the night chains' results)

| row | result | pointer |
|---|---|---|
| DB7.1 | **LANDED on DB7L1**: the purged tree's landing battery is NO KILL and its six reports are non-stamp identical to DB0L3's | §1.-747 |
| DB4.6 | ladder (R0): linear within 2.6 % over ±300 bp; commodity prices inside 10 % only for −10..+20 %; world demand ±4 %; government 1–4 % of GDP. The tool prints C-RANGE per leg. Disclosure line 34 deferred to the next phase close (a disclosure change re-stales all 16 example reports) | §1.-748 |
| DB4.7 | T = 300 re-solves differ from T = 200 by ≤ 6e-6 % (MCE) and 5e-8 % (HY); H ≤ 160 stands | §1.-748 |
| DB5.1 | the opposed eps_s unemployment lobe is carried by the employment hat's real-wage leg (knock-out −0.61 → −0.24 pp), then momentum, then the GVA leg; the class carries the real wage in the employment TARGET as a level (FR-BDF eq. 55, ECB-MC eq. 34) | **R198** with its test (second/first lobe ratio 1.41 → bar 0.71) |
| DB5.2 | the commodity→AUD impact undershoots the data by 20–35 % (0.174 vs 0.22–0.27), not the ll-era 12× | **R199**: the "control × 3" bar re-stated as "inside the data range" |
| DB5.4 | the world-demand investment sign is the accelerator on a falling demand-gap change (closed item §1.-544): disclosed | §1.-749 |
| DB3.5 demo | the refusal fires: `REFUSE_rule_change.json` errors with the C-RULE message and writes no report | §1.-743 |
| DB6.7 | S8 + C-DISC; the sixteen example reports regenerated (33 disclosure lines) | §1.-752 |

**Guards at the end:** 35 in the sweep, all pass (eight new tonight: PV-TAB, ROOTS, PATHS-LIVE, KL, README-NAMES, RIDX, DD-DESC, PATHS; SCN
gained S7 and S8). Check O: 423/476 rows LANDED or RULED, 24 OPEN, 5 PARKED. Check G finds nothing on the lines added tonight.

**Rulings waiting on you:** R195 (DB1.4: revert and disclose, recommended), R196 (DB3.3: the price-level-path anchor is the design,
recommended), R197 (an r* term in the rule?), R198 (the real-wage leg to the employment target), R199 (the commodity→AUD impact term's
test). Each has its test fixed in its entry.

**Still open after tonight:** DB2.2/2.4/2.5/2.6 (block-report printing, the EC-speed profiles, the six-host wedge), DB4.1/4.3 (the
post-COVID recursion ruling, the episode replications), DB6.2/6.5 (the paper re-target, the operator guide), DB7.2/7.3/7.5 (the
aggregated sweep verdict, the vintage smoke test, the data builders), DB8, DB9. Nothing is committed: `git status` shows 276 modified and
63 untracked paths; `git add -A` works (nothing new is ignored).

## Morning pass 2 (06:50–09:30): DB1.4 re-scoped under R195 and LANDED (§1.-754)

After your rulings R195–R199 and the (2c) answer, the double-count remedy was rebuilt as a baseline-moving row: the seven `kind ll` gap
components became `kind dl`, the employment host's two estimated coefficients were HELD (so no value moved), C-Q1 was REPORTED. Clone
chain, verifier read (a) PASS (four notes, carried), live chain, battery **DB1L1: NO KILL** (41 min). Consumption per +100 bp
−0.65/−0.42/−0.71 → **−0.31/−0.42/−0.34 %** (class −0.30..−0.12); D2 inside 19/24/17 → 23/24/20; D3 standing 12 → 9; D0 standing 37 → 22;
the launch unemployment swing +1.48 → +0.78 pp. Not fixed: business investment's double count only halved ((2c), disclosure 34);
monetary unemployment now BELOW the class band in R0/HY (disclosure 1). The launch path moved: GDP growth Q1 −0.045 pp, consumption level
−0.17 % at Q200 (disclosure 36, Amendment 8). Every hand act of the landing recipe is done (re-pins, tables, DISCLOSURES 1/11 + 34–36,
KL, diary, S02, Check B re-based with its reason, parity re-frozen, REVIEW §3.2b marked, ledger). **A DB7.1 regression** (nine files
with the placeholder `'<dynare>'`; the battery's export leg had failed silently) was found and fixed. The exhibits chain (model object,
the eps_i/eps_g/eps_s comparator families, the six examples on the new DISCLOSURES) ran after; see §1.-754 for the final guard line.
**Next row:** DB5.6 (R198, the real-wage leg to the employment target), which re-mints the employment hat under the same hold.

## Night 2 (2026-10-08 14:30 → 2026-10-09 00:40): the DB1 phase close and the tool rows

**Committed and pushed:** 0ee91a84 (the phase close + DB7.2 + DB6.5 + DB7.6), 3d1deb5b (DB2.2 + DB7.3 + DB4.1 diagnosis), 562290bf (DB2.4
+ three scopes). The record is unchanged: 8234b53d3a93.

| row | result | register |
|---|---|---|
| DB1.T3 phase close | DB1C1 record tier NO KILL; ten PHASE reports pass; comparator 38 batches / 194 cells (one memory-starved batch re-run); overlays + summary regenerated; a §1.-735 rename regression in the comparator map repaired; sweep 35/35 | §1.-761 |
| DB7.2 | the guard sweep has one verdict line, exits non-zero, with an owned expiring allow-file and a self-test | §1.-758 |
| DB6.5 | `auspac/OPERATOR_GUIDE.md`; fresh-reader test passed on all three questions | §1.-759 |
| DB7.6 | gitignore rewritten (ignored set verified identical); runner logs under `auspac/ledger/logs/`; the personal e-mail replaced | §1.-760 |
| DB7.3 | vintage smoke test PASS on the record (tightest bar 3.1 of 4 s.d.); the 2022Q2 re-fit cannot even pass its pilot | §1.-762 |
| DB4.1 | DIAGNOSED: the 2022Q2 re-fit aborts in the history replication on the price-level chain; **ruling R-DB4.1 owed** (recommend (c): disclose, run the 18 missing origins on the record's estimates) | §1.-762 |
| DB2.2 | anchor tests in every block report: the AU data reject 13 of 23 testable carried values at 5 %, incl. the six testable ported EC speeds | §1.-763 |
| DB2.4 | EC-speed profiles: employment's and dwellings' ports outside the 95 % sets (ratios 102, 133), non-mining investment's inside; **R-DB2.5 askable** (recommend keep-and-disclose; employment's 0.047 the one R89 candidate) | §1.-764 |
| DB2.6 / DB5.3 / DB4.3 | scoped (`SCOPE_DB2_6.md`, `SCOPE_DB5_3.md`, `SCOPE_DB4_3.md`); DB5.3 is **owed to you** (build or disclose; recommend build) | — |

**Also fixed tonight:** the DB1.4 declaration amendment renumbered to 8 (an Amendment 7 existed); `run_origin.sh`'s clone paths (every T2 origin
build had aborted since the §1.-733 reorganisation); two defects in new probes caught by their own first runs.

**Decisions owed by you:** R-DB4.1 (a/b/c), R-DB2.5 (per host), DB5.3 (build under the scope, or leave disclosed), DB7.4 (a second machine),
DB9 (Amendment 9 at the end). **Open rows:** DB2.6 (next MATLAB row, half a day), DB4.3, DB5.3 (if ruled), DB6.2 (the paper re-target, the
largest remaining item), DB7.5, DB8, DB9.


## Night 2, continued (2026-10-09 00:20 → 01:20): DB8 done (§1.-766)

| row | what | entry |
|---|---|---|
| DB8.1–8.3 | **forward scenarios as a SEQUENCE OF UNANNOUNCED SURPRISES**: `condition_path_surprise.m`, spec field `credibility: surprise`, the announced twin published beside (`deviations_announced.csv`), walls C-EQ-S (the K = 1 identity: EXACT) and C-SEQ (printed), Check SCN S9, a seventh landing example (`EXAMPLE_policy_rate_MCE_surprise`, WALLS PASS). Measured: +100 bp held 4 q in MCE, the announcement deepens GDP by at most 0.028 pp (Q4), business investment by 0.13 % (Q5), gone by Q8 | §1.-766 |

**Read this one number:** the forward-guidance effect of a four-quarter hold is 0.03 pp of GDP in this model. The tool now measures it
instead of the README asserting it is "a different experiment". Partial credibility (a weight between announced and surprise) is still not
built and disclosure 9 says so.

**Still owed by you:** unchanged (R-DB4.1, R-DB2.5, DB5.3, DB7.4, DB9). **Open rows:** DB2.6 (next MATLAB row), DB5.3 (if ruled), DB6.2,
DB7.5, DB9 (incl. the comparator chain's empty-batch tally fix, DB9.2).

## Night 2, continued (01:20 → 02:10): DB9.2 part and DB2.6 (§1.-767, §1.-768)

| row | what | entry |
|---|---|---|
| DB9.2 (part) | the comparator chain counts EMPTY batches (per-batch `VERDICT OK|EMPTY`, a closing `COMPARATOR CHAIN … VERDICT`); self-tested on the record's 38 reports and a fake empty one | §1.-767 |
| DB2.6 | **the m=1 wedge on all six MCE hosts** (`probes/mce_wedge_probe.m`, gates all PASS): on the +100 bp response the hand form's expectation term differs from Dynare's native order-m form by up to 2.3e-03/q in dwellings (ratio 1.06), 1.0e-03 in business investment (0.86), 4.4e-04 in employment (1.72), a fifth of the native term in consumption, a third in prices, 0 in mining. Found on the way: three live targets no longer equal the mint's composites (dwellings' target has no HAT; consumption's carries PV_YH and the wealth gaps), and the hand form omits growth neutrality, so the forward no-shock drifts are their own. The regime table's footnote and disclosure 9 now carry the number, read from the report | §1.-768 |

**Read this:** the forward regimes' expectation terms are of the same size as the native ones on four hosts but a different shape; the paper's
regime table says so in its footnote, generated. The CLAUDE.md closed item (the hand-rolled m=1 recursion) is not reopened.

**Still owed by you:** unchanged (R-DB4.1, R-DB2.5, DB5.3, DB7.4, DB9). **Open rows:** DB5.3 (if ruled), DB6.2, DB7.5, DB9.

## Night 2, continued (02:10 → 02:50): DB7.5 done (§1.-769)

| row | what | entry |
|---|---|---|
| DB7.5 | **scripted builders for the two hand-maintained inputs + a generated data dictionary.** `data/build_labour_macro_series.py` reproduces every walled cell of the committed labour file (the capital column turned out to be 5204 all-industries net capital stock minus agriculture, exact on every June). `data/build_us_ygap.py` codes the §1.-700 carry-forward; rebuilt on today's BEA vintage the two carried quarters come out 0.07 / 0.20 pp higher than stored (disclosed; nothing overwritten — a changed input is a model change). `data/DATA_DICTIONARY.md` is generated (`make_data_dictionary.py`, Check DICT in the sweep); the June audit snapshot is archived | §1.-769 |

**Still owed by you:** unchanged (R-DB4.1, R-DB2.5, DB5.3, DB7.4, DB9). **Open rows:** DB5.3 (if ruled), DB6.2 (the paper), DB9.

## Night 2, continued (02:20 → 02:40): DB6.2 appendices F and G (§1.-770)

The paper's solution appendix (F) and forecast-validation appendix (G) now describe the model of record instead of the frozen reference:
F states how each regime is solved and what every battery tests, with the m=1 wedge and what is not established; G reports the dd
evaluation as pre-registered (incomplete, unfavourable) and the four episode replications in one table. The PDF builds; Checks PATHS, I
and P pass. The section rewrite (S02–S10, S03), Appendix E and the deck remain: that is the multi-session part of DB6.2.

**Still owed by you:** R-DB4.1, R-DB2.5, DB5.3, DB7.4, DB9 (Amendment 9). **Open rows:** DB5.3 (if ruled), DB6.2 (the sections), DB9.

## 2026-10-09 day: your rulings R200–R203 implemented (§1.-772..-776)

| item | what | entry |
|---|---|---|
| R200 (DB4.1) | the 18 headline origins without a recursive run ran on the record's estimates (18/18 pass); the 43-origin composite, printed beside the T2 headline: 6/16 cells beat AR (2 significant), AR significantly better in 8; post-COVID 9/16 (1 significant); disclosed in the limitations note, Appendix G and the evaluation report | §1.-773 |
| R201 (DB2.5) | the rejected ported adjustment speeds kept and disclosed | §1.-772 |
| R202/R203 (DB5.3) | **the import-price income channel, in gap form, is in the record (DB5L2).** Tier 0 exact (no-shock path unchanged), purpose met (fuel shock: consumption now falls, trough −0.039 % R0). The first battery killed it on one slow capital row; that row converges at T = 300, you ruled it into the R143 family, the re-landed battery has no kill | §1.-774..-776 |

**Record:** joint blob 77c2f1ad9268 (Amendment 9). **Still owed by you:** DB7.4 (a second machine). **Open rows:** DB6.2 (the paper's
sections S02–S10), DB9 (close-out: record battery, comparator re-run, Amendment 10, the readiness re-score).

## 2026-10-09 afternoon: DB6.2 (the paper) and DB9 (the close-out) — §1.-777..-780

| row | what | entry |
|---|---|---|
| DB6.2 | **the paper describes the model of record.** S02–S12 new or rewritten (eleven writers under one brief, then an independent 25-item accuracy review applied); Appendices B–D generated from the compiled model; the levels model's text kept verbatim as Appendix R; builds clean; RBA deck withdrawn | §1.-777 |
| corrections | the hybrid regime keeps the hosts' belief expectations (only MCE has the m=1 recursion) — Appendix F, the regime-table footnote and disclosure 9 had said both; the balanced-growth probe's control fixed; nine disclosures refreshed | §1.-778 |
| DB9.1/9.4/9.5 | record-tier battery DB9C1, **NO KILL**; the balanced-growth verdict now scored; Amendment 10; REVIEW.md §7 blocker end states; the readiness re-score (2 uses usable, 4 not fit, handover narrowed) | §1.-779 |
| DB9.2 | the full comparator re-run on the record | §1.-780 |

**Decisions owed by you:** R199 (build the commodity→AUD impact term or disclose; DB4.3 confirmed the undershoot), a ruling on the
long-horizon nominal paths (matrix row 6), and whether R196/R197 make rule/anchor scenarios a permanent limit. DB7.4 stays parked.

## 2026-10-09/10 — DB9 close-out, part 2 (register §1.-780): programme CLOSED

- **Comparator re-run on the record 77c2f1ad9268:** 38 batch reports, 0 failed rows, 0 EMPTY, VERDICT PASS; 192 arm x regime cells; overlays, arms report and `SUMMARY_peaks.md` regenerated.
- **Guard sweep:** 37/37 PASS.
- **m=1 wedge re-measured on the record:** all gates pass; dwellings 2.294e-03/q (ratio 1.06), essentially unchanged; consumption's interior ratio moved 0.74 -> 1.01.
- **Paper:** S03 wedge table, S11 euro-area table (seven cells by 0.01) and S11 optimal-control paragraph (commodity scenario 9.3 % R0 / 30.3 % MCE) moved to the record; builds clean.
- **Ledger:** DB9.2 LANDED, DB9.6 RULED. Owed by the principal: R199 (commodity->AUD build), matrix row 6, R196/R197 as a use limit. DB7.4 and DB4.5 stay parked.

## 2026-10-10 — rulings R204–R206 (register §1.-781)

- **R204 (R199 implemented):** resolves to DISCLOSE. The impact term estimated in the model's own FX law on the US$ commodity index is zero (t −0.36); the A$-index estimate is wrong-signed (numeraire-contaminated). The undershoot (0.187 on a realised permanent rise, 0.174 on the trend arm) is the realised price lagging its trend through the closed au_s_tot term, plus the fuel-CPI inflation leg. Filed: the A$ numeraire of the commodity history, the realised lag, the fuel double move.
- **R205:** long-horizon nominal/NFA/fiscal/deflator paths are a ruled use limit. **R206:** rule/r*/anchor scenarios are a ruled use limit; partial credibility open.
- Disclosures 4, 5, 33; KNOWN_LIMITATIONS; readiness re-score; paper S09 updated. Model unchanged.
