# NEXT SESSION PROMPT — review the ECB-mechanics audit against the goal, reconcile its ledger, then row 2.4b (T14) (written 2026-09-03 evening after L24B, head 7aa5fd3e)

Paste the block below as the first message of a new session. It points at the one driver
(`research/sessions_archive/workflow_sep2.md`) and the one living audit ledger; it is not a driver itself.

---

Read `research/sessions_archive/workflow_sep2.md` §1, §1.1 and §2A, then the audit `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md`
IN FULL (§1 the verdict, §3 the twin's defect register T1–T20, §4 what a port must not copy, §5 the regimes, §6 the class
comparison, §7 the seven-phase ladder with its acceptance lines at §7.4/§7.5/§7.7, §8 the rulings referred up), then its
ledger `WORKFLOW_STATUS.md` (every row and §8), then register entries §1.-292 to §1.-296 in `research/open project issues.md`.
Verify §1's table before touching anything: `git status && git log --oneline -6` (head `7aa5fd3e`, tree CLEAN and PUSHED),
`python3 dd_twin/aux/check_repoint_readiness.py` (`endo 365 (aux 66) | exo 122 | param 729 | mod_sha1 db059db95f06`),
`dd_twin/L24B.done` (0 aborts; C, T, U, Q, H, O PASS; Z 44 all pinned; W and BR FAIL by design),
`grep 'pf_termpe: AU_PQ_NM\|pf_termpe: AU_IH ' dd_twin/L24B_pf.log` (`AU_PQ_NM … own +1.5219e-02 [AU_PQ_O] -> OWN, gap-drift 0.000,
spread 0.021`; `AU_IH … -> OWN, gap-drift 0.165 of the wall`), `python3 dd_twin/aux/check_coverage.py` (150/377).

**FIRST, BEFORE ANY STAGE: REVIEW THE AUDIT AGAINST THE PROJECT's GOAL, AND RECONCILE ITS LEDGER.** The goal, in the
principal's words (2026-08-23, `research/AU_PAC_MODEL_RATIONALE.md` and the register): *"port production over to a structure
familiar to the ECB staff"* — the twin is meant to BE AUSPAC written the way ECB staff read a model, structurally met, not yet met
on content. The audit of 2026-09-02 is the map of that gap; six ladder stages have landed on it since, and a map that is not
re-read against its territory goes stale in exactly the way this repo names as its dominant failure mode. Do this, in order, and
record it as a dated ADDENDUM section appended to `SYNTHESIS_AND_WORKFLOW.md` (the body of the SYNTHESIS is a dated finding and is
NEVER rewritten; an addendum is dated, signed with the head it was written at, and says what it supersedes) plus ledger rows:
1. **Re-read §1 (the verdict) against today's numbers** and write the addendum's first table: coverage 146 → 150 PORT (the row-by-row
   rule, `check_coverage.py`); the parity object (INSIDE 11 → 17, TOTALGAP → 108, sign 79 of 92, peak 12 of 81 — from
   `parity/equivalence_report.txt` and `shock_battery_report.txt`, never from memory); which of §1's four verdict paragraphs a
   landed row changed (the CPI is now HEADLINE `pi_au`; the dwelling target carries every one of production's live legs; the
   trade-price family is complete on the twin's side; the PF terminal condition pins to each host's own trend half). Say what is
   UNCHANGED too — the financial/FX block is still "the one that is not close", and §1's RBA-share sentence still stands.
2. **Walk §3's T1–T20 one row at a time** and give each a dated status in the addendum: PAID (cite the register entry and
   battery), PARTLY PAID (what remains), OPEN, or SUPERSEDED (say by what). Known from this session: T7 PAID (§1.-294); T18 PAID
   (§1.-293, and the measurement at §1.-292 REFUTES the typed-rate premise T18 was written under — say so); T2 PARTLY (row 1.4
   reverted; the `1/(1−ρ)` FORM question stands and is now visible on `eps_tot_perm/dwelling_investment_pct`); T14 OPEN and
   scoped (row 2.4b below); T15 OPEN; T1 OPEN (row 1.3 reverted, re-sequenced to Phase 3); T12 OPEN with new evidence (the
   nominal side under PF, R9). Do not guess the others — read the register entries the ledger rows cite.
3. **Reconcile §8 of the SYNTHESIS with §8 of the ledger**: the SYNTHESIS lists seven referred rulings (R1–R7); the ledger now
   carries R8 (RULED (a), §1.-288) and R9 (OPEN, §1.-292: the twin's nominal side under perfect foresight on the shipped baseline —
   instrument share 0 %, PF transform 54 %, carried residuals as a set 83 %, anchor loop 19 %, model-own 17 %). The addendum
   lists R8 and R9 with their evidence pointers; the ledger's §8 stays the living record. R7 (does §7 supersede the driver's §3
   ladder?) is still OPEN — note in the addendum that in practice every stage since Phase 0 has run off §7 through the ledger,
   and refer that fact up rather than ruling it.
4. **Re-read §7's acceptance lines (§7.4 backward-regime parity, §7.5 MCE, §7.7 the class table) against `parity/equivalence_report.txt`'s
   class-bands block and the L24B exhibits** and state, per phase, how far the acceptance is from being met, with numbers and the
   report they come from. This is the paragraph that keeps the ladder pointed at the goal instead of at the next row.
5. **Add to the ledger** whatever the review shows is missing: a row for any defect the six landed stages exposed that no row
   owns (candidates: the `eps_s/policy_rate` knife-edge argmax, third crossing at §1.-294; the PF drift of the dwelling target's new
   regressor, §1.-295(5); the leave-one-out over the `'hosts'` carry set named at §1.-292 as R9's next measurement). Never delete
   a row; supersede in the note. Run `python3 dd_twin/aux/check_workflow_status.py` (Check O) after every ledger edit.
Commit the review (addendum + ledger + a register entry §1.-297 summarising what it changed) BEFORE the first model stage, so the
map is current when the next stage is judged against it.

**THEN the ladder, under the standing discipline.** The audit ledger is the spine of the session: every stage you land, revert
or rule updates its row (status, battery tag, register §, date, note) in the same commit as the register entry and the battery
token; cite `SYNTHESIS_AND_WORKFLOW.md` §7 (and the new addendum) for what each row means. Every stage gets a prereg under driver
§6 in `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/` whose clause 3 carries the R8 sentence verbatim (driver §6) and whose clause 3(b) is tied
to `biphasic_legs.csv`'s `T1:LOBE-ORDER` / `T1:INVERTED` label; snapshot the pre-stage files and `equivalence_legs.csv` before the
first edit; one battery per stage (`zsh <abs path>/dd_twin/run_step.sh <TAG>` from a shell whose cwd is the repo root, after
`git ls-files dd_twin/<TAG>.done` shows the tag is FREE — the whole `M5*` prefix is August's and a mis-tagged launch deleted a
tracked token this evening); `refresh_before.sh <TAG>` after a green landing and a closing pass before the commit; commit and
push each LANDED stage on its green state, and each REVERTED stage with its finding, register entry and ledger row in the same commit.

1. **Row 2.4b — T14, the non-credit `uc_k` terms on `AU_RKB_GAP`.** Production's `uc_k` (`au_pac.mod:2774`) is
   `(wacc − pibar_au) + 100·delta_k − (1 − delta_k)·cg_k + chi_rpk·(uc_k_ss/100)·rp_k + alpha_CIT·tau_CIT_gap`, with
   `rp_k = p_IB_level − pQ_level_nm` (:2776). The twin's `AU_RKB_GAP` (`consumption_joint.mod:2077`) carries the 10y, an AR term and
   a Fisher term only. Measured this evening (§1.-296(1)): `rp_k` is constructible as `AU_P_IB_L − AU_P_QNM_L` (both PERCENT, on
   the family's launch base — check the BASE, not just the names, §8.2/§8.3), `AU_TAU_CIT_GAP` exists, `cg_k` is NOT carried,
   `100·delta_k` drops in gap form. The prereg's first section is the OBJECT question: the twin's user cost is a GAP and
   production's is a LEVEL, so each new term must be the deviation of production's term from its own steady state, with the
   bridge visible (`uc_k_ss/100` is production's own; read `model_facts.py chi_rpk uc_k_ss alpha_CIT`). It is a LIVE change to
   business investment: `eps_i/business_investment_pct` and `eps_tot_perm/business_investment_pct` are the legs to read first,
   T15's "77 % of production's user-cost elasticity" is the comparator to disclose beside them (not a target to tune to), and
   BOTH PF margin lines (`AU_PQ_NM`, `AU_IH`) plus the new `AU_IB_NM` line are clause 1. The credit-spread chain is a CLOSED
   ruling — not proposed. Ledger row 2.4 → LANDED when 2.4b lands.
2. **Row 2.5 — T15**, the business-investment scale object (or the disclosed rescale): read `consumption_joint.mod:2016-2019`
   and `au_pac.mod:2147` first; the choice between a potential-output-based scale in `AU_IB_NM_O` and rescaling `sigma_nm_w` by
   `1/(1−alpha_nm)` is the prereg's first section, decided on the CES fixed point, not on the leg.
3. **Row 2.6** — re-adjudicate the UNADJUDICATED rows against the bracket [38.7 %, 91.2 %] and land the cheap PORTs
   (`ln_K_nm`, `dln_k_nm`, `dln_y_star_nm` …); judge by defects closed, not by the count; the one Phase 2 row that does not
   touch the CPI chain's PF margin.
4. Then the lowest-numbered OPEN row whose dependencies are LANDED or RULED, one stage per prereg. A stage that trips a clause
   is REVERTED with a full restore battery, never a checkout, its finding recorded, and the ladder continues.

Standing rules that bit on 2026-09-03 (driver §1.1): honour the kill clause even when the stage's own legs are INSIDE; a PF ABORT
is a clause-1 revert, not a diagnosis to argue past — but an abort in the stage's OWN instrument code on a non-pinning call is
diagnosed and re-run under the same prereg with an addendum (M5B → M5C); read both `pf_termpe` margin lines in every `<TAG>_pf.log`;
never launch a battery in the same command as a guarded edit, and launch it with an absolute path; a control may not `pval()` a
parameter another block compiles; a K0 KILL from R-B3(a) right after a model change is the per-vintage archive, not the extension
(`refresh_before.sh`); a Check Q note quoting a production or lobe number with `@Q` fires the guard — write "at Qn" or bracket it;
Check C prints FAIL once after any pin or inventory change (its regeneration) — re-run before adjudicating; the coverage pin key is
production's TAG (`p_X_level`, not `def_p_X_level`); Check BR's backlog rises by every PORTED-tagged coefficient, inert or not;
write UTF-8 adjudication scripts to a FILE with a coding line, never through a heredoc to `python3 -`; the `AU_PI_C` shadow beside
the CPI legs is REPORTED, never scored; `dynare/` is read-only; Check W fails by design, do not unseal. At budget end rewrite
`research/sessions_archive/workflow_sep2.md` §1 from the state you actually leave, update the ledger and MEMORY, and leave the tree committed and pushed.
