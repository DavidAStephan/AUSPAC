<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 17fd2eb | flags:  | written: 2026-10-07 -->
# Decisions R189–R194 (phase DB0.3, R-DB1..R-DB6) and two timing answers, taken by the principal on 2026-10-07

Taken with `AskUserQuestion` (two blocks, recommended option first) after DB0.1/DB0.2 and BEFORE any DB1 instrument was written or any
measurement in this programme existed. Each answer is quoted verbatim. Decision rules fixed here govern the measurements that follow and
are not re-judged on their results (memory `feedback_delegation_cannot_rejudge_results`; workflow §0 0.7).

**R189 (R-DB1, scope).** Question: which phases may this and later sessions execute? Answer: **"(a) All phases (Recommended)"**.
- DB0–DB9 are all in scope. Any model row may still end "disclose, nothing built". LIVE rows (DB1.4, DB3.4, DB5.3, DB5.x) are built only
  when their own ruling step opens them.

**R190 (R-DB2, the DB1 decision rule).** Answer: **"Take it as written (Recommended)"**. The rule of `WORKFLOW_DEPLOYMENT_BLOCKERS.md` §3
DB1.3 is fixed verbatim:
1. Per (host, gap component, arm), `S = Σ_{h=1..8} pe-part(h) / Σ_{h=1..8} EC-part(h)`; recorded also at the 20-quarter window and with the
   Q8 share of the host's level deviation carried by the two parts together (DB1.2).
2. **Confirmed** for a host iff S > 0 for the gap component that carries its named arm (consumption: the rate gap on `eps_i`; employment:
   the demand gap on `eps_g`; business investment: the user-cost gap on `eps_s` or `eps_i`; prices: the ULC/demand gap on `eps_pQ_nm`)
   AND control C1 (mining, `kind dl`, on `eps_tot_perm`) shows S ≤ 0 on its own gap component AND control C4 (a one-component scratch
   host with known h) reproduces the algebra's sign relation. If C1 or C4 fails, the instrument is wrong, nothing is concluded, the row
   is re-tooled.
3. **Not confirmed** iff S ≤ 0 on every host: B1 closes "tested, not a double count"; DISCLOSURES line 11 gains one sentence with the
   pointer; REVIEW.md §3.2b is marked superseded.
4. Confirmed on some hosts: DB1.4 builds the remedy for those hosts only.
5. The size of the over-count (the evaluator's 2.4×/2.7×) is NOT a bar and is not read; S's sign is the whole test.
6. C2 (residual ≤ 1e-10 on every host and arm) is the instrument's own wall: a non-zero residual invalidates the table.

**R191 (R-DB3, the anchor question).** Answer: **"(a) Ask 'intent or debt?' with evidence (Recommended)"**.
- DB3.2 builds the class's ULC-markup target in a scratch clone through the block and the pilot, no recalibration, markup constant
  normalised on the projection; measures R0 on `eps_i`, `eps_eff_bar`, `eps_g`, `eps_pQ_nm`, `eps_pibar_au` the price level at Q12/Q28/Q40,
  CPI y/y at Q3/Q8/Q21 and the LR4 wall at T = 200, beside the status quo by the same script. R-DB7 is taken on that table at DB3.3.

**R192 (R-DB4, validation evidence).** Answer: **"The DB4 set as written (Recommended)"**.
- DB4.1–DB4.8 as written are the evidence set for an RBA-facing claim. DB4.5's deferral is a separate answer (below), so the set is
  "as written minus DB4.5 while R158 stays deferred", and KNOWN_LIMITATIONS states that.

**R193 (R-DB5, paper strategy).** Answer: **"(a) Re-target to the model of record (Recommended)"**.
- DB6.2 rewrites §3–§10 and Appendices B–G for the dd model from DB6.1's generated description; the ll text becomes a historical
  appendix with its frozen tables; the ll appendix generators are the template.

**R194 (R-DB6, second machine).** Answer: **"None available yet"**.
- DB7.4 (fresh-clone run on a second machine) is **PARKED** until the principal names a machine; it is stated as a limit in
  KNOWN_LIMITATIONS (DB6.3) and in Amendment 8 (DB9.4). DB7.1–DB7.3 and DB7.5–DB7.6 run on this machine; DB7's exit is met only
  partially and the ledger says so.

**Two timing answers (not R-numbered; the workflow asked for them at DB0.3):**
- **DB4.5 / R158.** Question: lift the deferral of the RBA SMP published-forecast comparison? Answer: **"Keep it deferred"**. DB4.5 is
  PARKED on R158; the limitations note carries the reason ("deferred by the principal; not scored in this programme").
- **DB5.3 timing.** Question: rule now that the gap-form import-price row is built, or at DB5.5? Answer: **"Rule at DB5.5 (Recommended)"**.
  DB5.3 stays OPEN; its ruling is taken at DB5.5 beside R-DB8/R-DB9 with DB4.4's evidence in hand. R185 (its parent) is unchanged.

**Not taken here (by design):** DB1.4's remedy choice, R-DB7 (DB3.3), R-DB8/R-DB9 (DB5.5), DB8's design options. Their menus depend on
the diagnoses.
