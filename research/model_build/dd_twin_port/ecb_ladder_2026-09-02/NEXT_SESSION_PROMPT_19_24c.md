# NEXT SESSION PROMPT — the lowest OPEN row whose dependencies are LANDED or RULED: 1.9 (T20's lag), then 2.4c (`cg_k`), 2.7, 4b-M8/M9 (written 2026-09-03 late night after L27B, row 2.6 LANDED §1.-300)

> **[superseded 2026-09-03 late night]** Row 1.9 LANDED in the same session (§1.-301). The live prompt is `NEXT_SESSION_PROMPT_24c.md` (row 2.4c next). This file is kept as the record of what row 1.9 was asked to do.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin: endo 371 (aux 66) | exo 122 | param 736 | mod_sha1 8ef3f8fdb543 | COVERAGE 156/377 = 41.4 % | UNADJUDICATED 1 | register §1.-300 -->

Paste the block below as the first message of a new session. It points at the one driver
(`research/sessions_archive/workflow_sep2.md`) and the one living audit ledger; it is not a driver itself.

---

Read `research/sessions_archive/workflow_sep2.md` §1, §1.1, §2A and §6 (the clause-3 sentences, including the §1.-299 refinement of 3(b)), then
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md` §7.2 row 1.9 context (§3 T20, A1.2's T20 line, A1.5's row 1.9), §3
T14/T19, ADDENDUM A1.6–A1.8, then `WORKFLOW_STATUS.md` (every row and §8), then register entries §1.-298 to §1.-300 in
`research/open project issues.md`.
Verify §1's table before touching anything: `git status && git log --oneline -6` (tree CLEAN and PUSHED),
`python3 dd_twin/aux/check_repoint_readiness.py` (`endo 371 (aux 66) | exo 122 | param 736 | mod_sha1 8ef3f8fdb543`),
`dd_twin/L27B.done` (row 2.6's closing pass, 0 aborts; C, T, U, Q, H, O PASS; Z 43 all pinned; W and BR FAIL by design),
`grep 'pf_termpe: AU_PQ_NM\|pf_termpe: AU_IH \|pf_termpe: AU_IB_NM' dd_twin/L27B_pf.log` (`AU_PQ_NM … own +1.5769e-02 -> OWN`;
`AU_IH … -> OWN, gap-drift 0.174 of the wall`; `AU_IB_NM … -> OWN, gap-drift 0.009` — THREE lines, byte-identical since L26R),
`python3 dd_twin/aux/check_coverage.py` (156/377 = 41.4 %; UNADJUDICATED 1 = `cg_k`; ABSENT 62 = RULED 2 / DESIGN 20 / DEFERRED 40;
SUM CONTROL 377; ratchet floors 156 / 1), `python3 dd_twin/aux/check_equivalence.py` (TOTALGAP 109 / INSIDE 16, both at pin).

**WHAT THE LAST SESSION LEFT (§1.-300).** Row 2.6 LANDED: the 94 UNADJUDICATED rows were adjudicated by reading both equations (23
SUBST, 2 PARTIAL, 1 DDFORM), the inventory gained the `ABSENT` class for the 62 rows the twin has NO equation for (the note's first
word is the ground; Check C asserts it, sums the seven buckets to 377, and carries NC5 — it counts toward nothing), and five
reporting-only equations landed INERT on `L27A` (`AU_XN_L`, `AU_CN_L`, `AU_IHN_L`, `AU_PI_AU_TRAD`, `AU_PI_AU_NONTRAD`; 0 of 145 legs).
⇒ **The capital chain (`dln_k_nm`, `ln_K_nm`, `dln_y_star_nm`, `ln_QN_nm_cyc`) is SUBST, and the pin says why: the FORM difference
between production's BGP-loaded capital growth and the twin's exact `AU_KB_NM` IS the T15 object (§1.-77(4)) — do not build it.**
⇒ **`sup_rec_E` is DEFERRED on a PROBE wall** (`fiscal.mod` [D5]: built, reverted at NBT1 on `pf_phase2`'s LIVE SEED; the fix is a
scale FLOOR in `pf_resid_twin.m:64`, argued on its own evidence) — not a cheap port. ⇒ **Filed with its recipe, not built:** the
star-trend quartet (`dln_c_star_bar`, `ln_C_star`, `dln_ih_star_bar`, `ln_IH_star`) — a reachable PORT whose inputs `AU_I_LH`/`AU_PI_C`
have no history at consumption's step, so its home runs after prices and financial; four inert coverage points if wanted.

**THEN the ladder, under the standing discipline** (prereg under driver §6 in `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`, snapshot the
pre-stage files and `equivalence_legs.csv` + `biphasic_legs.csv` BEFORE_<row>, every edit through an `apply_<row>.py` with anchors
asserted once and a dry run, one battery per stage — `L28*` onward is free — `refresh_before.sh <TAG>` after a green landing, the
register entry BEFORE the closing pass, the ledger row in the same commit, commit and push each LANDED or REVERTED stage).

1. **Row 1.9 — T20's lag.** `AU_IB_NM_TARGET` and `AU_IH_TARGET` read their gap legs CONTEMPORANEOUSLY where production's `ib_hat`
   (`au_pac.mod:2147`) and `ih_hat` (`:2181`) read them at (−1); row 1.7 DISCLOSED it in the `ib_hat`/`ih_hat` pin rows and filed the lag
   as a separate candidate (§1.-284(3)). One stage, attribution kept separate from T16; expect the ib_nm and ih legs to re-time by one
   quarter. Read `business_inv.mod:278` (`AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP`) and `dwelling.mod` (`AU_IH_TARGET` with
   `AU_UC_H_GAP`, `AU_HD_GAP`, `AU_PH_GAP`, the row-2.3b `a_ih_pnew` leg already at (−1)) FIRST and decide which legs production lags —
   the prereg's §0 is that reading, per leg, with the production line beside each. ⛔ The BELIEF forms (`AU_IB_NM_HAT`, `AU_IH_HAT`) are
   untouched (the row-2.5 discipline: the three mint files may change only their run stamps; Check B PASS). Clause 1 = BOTH PF margin
   lines (`AU_IB_NM` 0.009, `AU_IH` 0.174 of the wall); Check H's ZIMIC rows on both targets are rows this stage OWNS if it moves them;
   clause 3 carries both sentences verbatim (R8; the §1.-299-refined 3(b)). Predict the re-timing leg by leg in the units the
   instrument reports, and predict which lobe-order pairs (row 0.7's class: `eps_s/policy_rate`, `eps_tot_perm/unemployment`,
   `eps_s/business_investment`) may cross — say so before the data.
2. **Then 2.4c — `cg_k`,** the last non-credit `uc_k` term: `cg_k = rho_cg*cg_k(−1) + (1−rho_cg)*(rp_k − rp_k(−1))` (`:2780`, `rho_cg` 0.85
   CALIBRATED-DISCLOSED), entering `AU_RKB_GAP` at `−(1−delta_k)` at its LONG-RUN gain under the P67D doctrine (`(1 − ar)` × the
   production loading, folded into ONE DERIVED coefficient; the `/100` visible on the variable; `dyn_ols` refuses a product of two
   parameters). `AU_RP_K` exists (row 2.4b). Its history: generated by its own law on `AU_RP_K`'s history from the launch quarter
   (§8.4: NaN before), seeded at 0 (SS 0) — say which base convention in the prereg §0 and check the regressor's END date against the
   OLS range (the L25A/L25B class). All three PF lines as clause 1. This is the ONE remaining UNADJUDICATED row; landing it takes
   `UNADJUDICATED` to 0 and the pin's `uc_k` row from PARTIAL to "the credit chain only (R-B3)".
3. **Then 2.7** (T19: zeroed-weight counterfactual on `au_w_prod_sr` / `au_pq_ulc` under `eps_ih`, size recorded, no model change) and
   **4b-M8 / 4b-M9** (probes: the dwelling regressor's PF drift; the leave-one-out over the `'hosts'` carry set). Rows BLOCKED on
   R1/R3/M1–M3/4c/5 stay blocked; do not rule for the principal. Phase 3 (3.1/3.2, the 10-y PV and the UIP object — the twin's OWN class
   miss, ADDENDUM A1.4) is the next phase once Phase 2's open rows are landed or filed; the pin now names the objects they replace
   (`pv_i`, `i_10y_eh`, `pv_i_uip` → `AU_I10Y_GAP`, SUBST) and its acceptance set (the R8 leg + row 1.3's five) is pre-registered.

Standing rules that bit on 2026-09-03 (driver §1.1, §8): Check C's S2 refuses a PORT pin row until the joint model carries the name
(pin new PORT rows AFTER the battery); a pin note may not contain `|`; a new equation count fires Check U on `S02_overview.tex:359`
(anchor by line — that file carries four L25C-dated comment sites); the PF and R-B3 logs end in `MATLAB is exiting because of fatal
error` on EVERY battery (the accepted pthread teardown) and carry ~2,400 `err. = NaN` Newton lines (the pinned trend-OFF record) —
read the report TOKENS; read a level's BASE convention off its seed line (three conventions, §8.3); a regressor's END date is a sample
fact to check before the battery (§8.4); `dyn_ols` refuses a product of two parameters in a fixed term; a control that fails on data
before `dynare()` costs a battery each time — put base and range facts in the prereg's §0; Check Q's rows print as `⛔ STALE <leg>`
blocks; an INSIDE loss that is attributable is re-pinned with the reason and said plainly; never edit a source while a battery runs;
a `.done` token from an aborted pilot is a RECORD; Check C prints FAIL once after any pin change; Check T fires on ordering sentences
a moved block falsifies — restate `[superseded]`; the coverage pin key is production's TAG; `dynare/` is read-only; Check W fails by
design, do not unseal. At budget end rewrite `research/sessions_archive/workflow_sep2.md` §1 from the state you actually leave, update the ledger and
MEMORY, and leave the tree committed and pushed.
