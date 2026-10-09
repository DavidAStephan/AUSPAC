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

---
# Rulings R195–R199 (taken by the principal on 2026-10-08, in conversation, on the night's evidence; each test was fixed in its register entry before the ruling)

The principal's words: "Ok implement your recommendation" to the five recommendations put in one message (R195 (b) re-scoped on the IR6.2
precedent; R196 (a); R197 no; R198 build; R199 accept the re-stated test).

**R195 (DB1.4, §1.-739): (b), RE-SCOPED.** The `kind ll → dl` remedy is rebuilt as a row that moves the no-shock projection BY DESIGN (the
IR6.2 / R184 precedent: C-Q1 is REPORTED with the full launch path, not a STOP), with three conditions fixed now: (1) the employment host's
estimated coefficients are held at the record values (`au_n_pac_L1` 0.7980, `au_n_dy` 0.2314) so no estimated value moves; (2) the
business-investment pairing is repaired first — the live target carries the belief hat `AU_IB_NM_HAT` as the belief target does, so the
`dl` switch reaches that host; (3) the stops are the kill clauses D1–D5 by reference, the D3 rule (no new sign loss), the mini and the
phase battery, with the class-table cells named in advance; the landing is judged on the walls and the class table, and the changed
baseline is disclosed as a forecasting-mode convention change (the forecast of record's unemployment and GDP paths at h = 1–8 printed
beside today's). The remedy's own control (S ≤ 0 on the four named cells, business investment on eps_i) is read in the clone at Tier 0.
**R196 (DB3.3, §1.-742): (a).** The price-level-path anchor is the design: disclosure 17 is rewritten in the workflow's words and the
limitations note lists it under "do not use for"; DB3.4 is not opened.
**R197 (§1.-743): no.** No neutral-rate term is built; the rule's limits stay disclosed (line 33) and the tool's refusal stands.
**R198 (DB5.1, §1.-749): build.** A LIVE row moves the real-wage leg from the employment belief hat to the employment TARGET as a
contemporaneous level term of the class's form (FR-BDF eq. 55 / ECB-MC eq. 34); purpose test the eps_s unemployment second-lobe/first-lobe
ratio 1.41 → below 0.71, side conditions no D3 loss on the eps_g and eps_i unemployment paths and no new D2 OUTSIDE, C-Q1 reported as for
R195 (it re-mints the employment hat), mini and phase battery.
**R199 (DB5.2, §1.-749): accepted.** The commodity→AUD test is "impact elasticity inside the data's 0.22–0.27 with no new D3 loss and no new
LR3 loss on the RER"; whether to build the impact term is decided after DB4.3's mining-boom replication.

**R195, condition (2) decided (the principal, AskUserQuestion, 2026-10-08): (2c) "Leave the pairing; disclose".** The `dl` switch is applied to
the investment hat as built; the row fixes consumption, employment and prices, and DISCLOSES that business investment's double count is only
partly addressed (its S stays positive; its eps_i cell is already inside the class band). Options (2a) (the live target carries the hat; reopens
row 1.4's static-composite form and §1.-299) and (2b) (the belief component becomes the RKB gap; touches production's companion, §1.-301) were
declined. The row is DB1.4 re-scoped, prereg `PREREG_DB1_4b.md`.

**R198a (DB5.6, 2026-10-08, the principal, AskUserQuestion after `SCOPE_DB5_6.md`): BUILD, TEST RE-STATED.** R198's purpose test (the eps_s
unemployment second-lobe/first-lobe ratio 1.41 → below 0.71) was met by the record DB1.4 produced (0.73; the statistic's h8 denominator is
now negative), so it measured nothing. Re-stated: the opposed-lobe ratio (|most negative dU| / |first positive peak|, h1..h40, R0, the
DB5.1 dumps) must read **≤ 0.50**; the control (blob 8234b53d3a93) fails it at 0.73. Side conditions as R198: no D3 loss on the eps_g,
eps_i and eps_pQ_nm unemployment paths, no new D2 OUTSIDE, MCE/HY eps_s unemployment keep the class sign, C-Q1 REPORTED. The build is the
class form: the real wage a contemporaneous level term of the employment TARGET at −σ (−0.5366), the hat's AR real-wage leg removed
(a joint-level change: no re-mint, no re-estimation, HOLD_N inert). Declined: a non-regression-only test; parking the row.

**R198b (DB5.6, asked 2026-10-08 13:55 after the Tier-0 STOP, §1.-756): what follows the STOP?** Options put: (a) accept — DB5.6 ends
DISCLOSED, the hat-leg form (N1.14b/N1.15) stays, the clone evidence and the two normalisation fixes are kept as instruments; (b) re-state the
row as a class-form row (features, not results): the ratio is REPORTED (0.511), the battery decides on D3 (eps_pQ_nm's five sign cells named)
and D2; (c) a new row with the lagged form `AU_RW_L(-1)` in the target. The agent recommends (a): the bar was set as one the control fails and
the build missed it; the eps_pQ_nm amplification (2.5×) is the mechanism that killed row 12.7, and a battery on it would spend 45 min to learn
what Tier 0 already shows.
**R198b decided (the principal, AskUserQuestion, 2026-10-08 ~14:00): (a) ACCEPT THE STOP.** DB5.6 ends DISCLOSED; the hat-leg form
(N1.14b/N1.15) stays; the clone evidence and the two launch-normalisation fixes are kept as instruments for any later level-term row.

**R-DB4.1 (asked 2026-10-09, after `evidence/db4/postcovid_divergence.md`): the post-COVID recursion.** On the DB1.4 record the 2022Q2 re-fit
ABORTS in the pilot's history replication (the price-level chain, period 74-75); the three estimates that moved before the abort are
dwellings' lag 0.567 -> 0.557, the rule's smoothing 0.952 -> 0.981, the wage lag 0.526 -> 0.630. Options: (a) a minimum-sample / pandemic-
quarter rule on R89 adoption; (b) a per-block identification wall in the pilot (would not have caught this build); (c) disclose that the
model is not re-estimated on samples ending 2020-2022 and run the 18 missing T2 origins on the record's estimates. Recommended (c).

**R-DB2.5 (opened 2026-10-09 by DB2.2, §1.-763; to be asked with DB2.4's profile sets):** the anchor tests reject, at 5 %, every ported EC speed
a block can test (employment, mining, prices, dwellings, fiscal, imports) and three ported host lags. Per host the options are (i) keep the
port and DISCLOSE that the AU data reject it (the class value is a theory/class choice, "features not results"), or (ii) re-estimate under R89
with the row's own prereg, mini and battery (the native speeds are 4-10x slower, so the transmission would change materially). DB2.4's
profile says, per host, whether the port lies outside the 95 % likelihood set when the lag is re-estimated with it; the question is put
once those sets are read. Recommendation pending the sets.
**R-DB2.5, recommendation after DB2.4 (§1.-764):** employment's ported speed 0.503 and dwellings' 0.540 lie outside their 95 % likelihood
sets (ratios 102 and 133); non-mining investment's 0.096 lies inside its set. Recommended: (i) keep-and-disclose for both (done in the
limitations note: the data want speeds 8–10× slower; the class speed is a feature choice), noting that dwellings' native speed is not
itself significant against zero (t 1.4) so R89 would keep the imposed value anyway, and that employment's native 0.047 (t 2.0) is the one
candidate for a re-estimation row under R89 if the principal wants an AU-identified speed there (a transmission change of the first order:
prereg, mini, battery, and the launch convention R184 re-read). Nothing is adopted without that ruling.


**TAKEN 2026-10-09 (register §1.-772), the principal: "implement the decisions as you recommend".**
- **R200 = R-DB4.1 (c):** disclose that the model is not re-estimated on samples ending 2020–2022; run the 18 headline origins with no T2 run at T1 on the record's estimates; score a composite headline beside (not replacing) the T2-only headline.
- **R201 = R-DB2.5 (i):** keep-and-disclose every rejected ported EC speed, employment and dwellings included; employment's native 0.047 recorded as the one future R89 candidate, not opened.
- **R202 = DB5.3:** build under SCOPE_DB5_3.md (LIVE row; purpose test = consumption falls on the fuel arm; C-Q1 zero by construction at Tier 0).
- Not ruled: DB7.4 (stays PARKED on R194), DB9 (follows).

**R-DB5.3 (asked 2026-10-09 after battery DB5L1, register §1.-774): re-land the import-price income channel?** DB5.3 passed Tier 0 exactly and its
purpose test (fuel arm: consumption now FALLS, R0 mean −0.030 % vs +0.0005 %), then the landing battery killed it on ONE new long-run row,
LR4/eps_pibar_perm/MCE/AU_KB_NM. **The test attached:** the row is smaller than the record's at every horizon (Q100 0.154 vs 0.216; Q200 0.088 vs
0.099); it fails only R75's converging ratio |d200|/|d100| (0.57 > 0.5; the record's 0.46 passed); at T = 300 it PASSES on both models (DB5.3
0.0104, record 0.0121), so it converges and T = 200 truncates it; its HY sibling (the pinned R143 member) HEALED. Options: (a) re-land with the
row added to the R143 slow-capital family as OPEN-KNOWN in lr_pin (identical model: no new battery under R97; hand acts, disclosure 11
rewritten, examples re-run); (b) leave the channel disclosed (disclosure 11 stands). **Recommended (a).**

**TAKEN 2026-10-09 (register §1.-775): R203 = R-DB5.3 (a)** — re-land DB5.3 with LR4/eps_pibar_perm/MCE/AU_KB_NM in the R143 slow-capital family (LR_REF 0.099347).


# Rulings R204–R206 (taken by the principal on 2026-10-10: "for those 3 decisions, implement your decisions"; register §1.-781)

**R204 = R199 implemented.** Recommended: build the commodity→AUD impact term. R199 admits it only if sourced from the class or estimated and
significant. Estimated in the model's own exchange-rate law on the US$ commodity index it is zero (t −0.36), the A$-index estimate is
wrong-signed and numeraire-contaminated, and the class has no such term → the decision resolves to **DISCLOSE** (DISCLOSURES line 4). Filed:
the A$ numeraire of the commodity history; the realised-price lag behind a trend shock (it opens the closed au_s_tot term in simulation only);
the fuel double move.

**R205 (readiness matrix row 6): ruled a use limit.** Nominal, fiscal-sustainability, NFA and deflator paths beyond about ten years are not fit
for use with the model of record (DISCLOSURES line 5).

**R206 (R196/R197 scope): the USE is a permanent limit.** Scenarios about the policy rule, r* or the inflation target are a ruled use limit
(the tool already refuses them, Check SCN S7); forward guidance under partial credibility stays open (not built, not ruled) (DISCLOSURES line 33).
