<!-- model-sha1: 56c8b9d48061c84f53dbf2abc77d57aa986effd7 | repo-head: 57f9dad5 | record: DW1L1 (§1.-784) | written: 2026-10-11 -->
# WORKFLOW: the remaining open rows (programme RI, 2026-10-11)

**What this is.** The programme that finishes every open row and ledger item left after the deployment-blockers programme (DB0–DB9,
closed §1.-780) and the 2026-10-10 rows (PC1, DW1, CN1). Its driver is `PROMPT_NEXT_SESSION.md` in this folder (the principal's
authorisation: run scripts, adjudicate against pre-registered tests, commit and push each finished row). Ledger rows carry the
prefix **RI** in `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`; register entries start at §1.-787.

**Starting state (verified 2026-10-11 07:57, §1.-787):** record joint blob 56c8b9d48061 (DW1L1, Amendment 11); `model_facts.py --check`
FRESH; tree clean at 50d6f00c; guard sweep 37/37 PASS. Last record-tier battery DB9C1 on 77c2f1ad9268 (one landing back).

**Machinery (every model row):** prereg stamped before any run (statistic as named, control MEASURED on the record, bar set
relative to it, side tests, what is not predicted) → gap form for any new level or reference term, filled in `auspac_baseline.m`'s
single all-gap-terms-off simulation → clone chain (pilot, T0 read, mini, full landing battery in the clone) → live chain only on a
clone NO KILL → hand acts on NO KILL; full revert + record pilot on a KILL. A re-judgement of a killed result is the principal's act.

**Out of scope, closed by ruling (cite, never re-argue):** the CLAUDE.md closed list (`theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`,
`beta_s_tot`/`au_s_tot`, `lambda_rw_lvl`, `b_fill_n=0`, `a_to_stamp`, the +1 PV restriction, the insulated belief VAR, the hand-rolled
m=1 recursion); `alpha_c_r = 0` (load-bearing); matrix row 6 = nominal/NFA/deflator paths beyond ~10 years (R205, a RULED use limit);
rule/r*/anchor scenarios (R206); DB1.4's double-count fix (§1.-754); R198b (the class-form real-wage test for the FX lobe, §1.-757).

| row | item | kind | exit | status |
|---|---|---|---|---|
| RI.A1 | N1.6 — the unconditional baseline's u-gap non-closure | measurement | RULED on a record measurement, or a real row | see ledger |
| RI.A2 | N1.0b — typed growth constants vs the BGP | measurement | same | see ledger |
| RI.A3 | W0.3 — the mini instrument | reading | same | see ledger |
| RI.A4 | ledger rows for the 10-10 rows (PC1, DW1, CN1) that never got one | hygiene | rows added | see ledger |
| RI.B | the real exchange rate's slow late-horizon reversion (LR3 eps_pibar_au RER/NFA rows; permanent-ToT RER outside the class; PF wall W2 whenever a host reads the RER) | diagnosis in R0, then a pre-registered candidate | LANDED, or a recorded verdict | see ledger |
| RI.C | CN1 re-attempt (AUD commodity income, v3 = mining cash flow only) | live row | only if RI.B lands; otherwise stays PARKED/BLOCKED on RI.B | see ledger |
| RI.D | the monetary unemployment under-response (R0/HY +0.07/+0.09 pp vs 0.11..0.22, OPPOSED, disclosure 1) | knock-out decomposition in R0, then a candidate that keeps DB1.4 (side test S) | LANDED, or disclosed with the decomposition | see ledger |
| RI.E | the terms-of-trade GDP outside the class (+0.44..+0.70 vs 0.33..0.35) | reading of F-DH5a's rulings (§1.-674..-694) | RULED if the reasons hold | see ledger |
| RI.F | the appreciation's opposed unemployment lobe (−0.23 pp @h15, ratio 0.75; R198 bar 0.50) | re-measure; re-attempt only with a candidate that differs from DB5.6 | LANDED, or disclosed | see ledger |
| RI.G | forecast skill and post-COVID re-estimation (R200 disclosed; T2 3/16 vs AR) | SCOPE.md, then a pre-registered recursive re-estimation and the T2 re-run on the pre-registered scorer | a recorded verdict | see ledger |
| RI.H | the phase close on the final record (record-tier battery, full comparator re-run, PHASE examples, hand acts, readiness re-score) | battery | LANDED (close tier) | see ledger |
| RI.I | DB7.4 (second machine, R194) and DB4.5 (RBA comparison, R158) | asked once at the start (2026-10-11): the principal kept both PARKED | PARKED | PARKED |

**Order.** A first (cheap) → B (R0 diagnosis, then prereg) → C only on B LANDED → D → E → F → G (scope, then build) → H on the final
record. One MATLAB at a time; the machine is 8 GB and swaps, so the long chains run detached under `caffeinate` and are polled.

**Done means.** Every RI row LANDED, RULED or PARKED with its owner; `check_workflow_status.py` 0 OPEN, 0 IN-PROGRESS outside PARKED;
H on the final record; guard sweep 37/37; readiness re-score regenerated; register header, OPEN_ITEMS and KNOWN_LIMITATIONS state the
new position; everything committed and pushed. The programme log is `LOG.md` in this folder.
