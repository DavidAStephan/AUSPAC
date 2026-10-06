# NEXT SESSION PROMPT — row 4b-M5 (the price host's own BGP rate), re-land row 2.2, then row 2.3b (written 2026-09-03 after L23B, head bab64883)

Paste the block below as the first message of a new session. It points at the one driver
(`research/sessions_archive/workflow_sep2.md`) and the one living audit ledger; it is not a driver itself.

---

Read `research/sessions_archive/workflow_sep2.md` §1, §1.1 and §2A, then the audit ledger
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` (rows 2.2, 2.3, 4b-M5 and §8), then register
entries §1.-288, §1.-289, §1.-290 and §1.-291 in `research/open project issues.md`, and the SYNTHESIS row
T18 (`SYNTHESIS_AND_WORKFLOW.md` §3, and §7.5 row M5). Verify §1's table before touching anything:
`git status && git log --oneline -6` (head `bab64883`, tree CLEAN and PUSHED),
`python3 dd_twin/aux/check_repoint_readiness.py` (`endo 362 (aux 66) | exo 121 | param 723 | mod_sha1 e24c88a3244f`),
`dd_twin/L23B.done` (0 aborts; C, T, U, Q, O PASS; Z 44 all pinned; W and BR FAIL by design),
`grep 'pf_termpe: AU_PQ_NM' dd_twin/L23B_pf.log` (gObs +1.3509e-02 -> NOMINAL, distance 0.604, p 1.27177).

**The audit ledger is the spine of this session.** Every stage you land, revert or rule updates its row
(status, battery tag, register §, date, note) in the same commit as the register entry and the battery token.
Cite `SYNTHESIS_AND_WORKFLOW.md` §7 for what each row means; never rewrite the SYNTHESIS, only the ledger. Run
`python3 dd_twin/aux/check_workflow_status.py` (Check O) after every ledger edit. Every stage gets a prereg under
driver §6 in `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/` whose clause 3 carries the R8 sentence verbatim (driver §6) and
whose clause 3(b) is tied to `biphasic_legs.csv`'s `T1:LOBE-ORDER` / `T1:INVERTED` label; snapshot the pre-stage
files and `equivalence_legs.csv` before the first edit; one battery per stage (`zsh <abs path>/dd_twin/run_step.sh
<TAG>` from a shell whose cwd is the repo root); `refresh_before.sh <TAG>` after a green landing and a closing
pass before the commit; commit and push each LANDED stage on its green state, and each REVERTED stage with its
finding, with the register entry and the ledger row in the same commit.

**1. Row 4b-M5 first — `pf_termpe`'s third BGP rate (T18). It gates row 2.2.** §1.-290 measured that
`pf_termpe/pf_bgp_drift` (`dd_twin/model/pf_termpe.m`) knows two rates — REAL `gR` = the `AU_ELS_L` trend
(5.560e-3/q) and NOMINAL `gN = gR + au_pi_ss/100` (1.181e-2/q) — and classifies the PRICE host `AU_PQ_NM` as
NOMINAL at gObs 1.3509e-02, p = 1.27, i.e. already ABOVE the nominal rate, 0.604 of the 0.45·gap wall. A
price-LEVEL host's balanced drift is `au_pi_ss/100` = 6.25e-3/q, a rate the classifier does not carry; STAGE 3b on
top of row 2.1 took gObs to 1.518e-02 and the whole PF half (phase-2 probe, `pf_monetary_irf`, `pf_e2_e3`,
`pf_gates_twin`, R-B3(a) K3+) ABORTED. Two deliverables, in order, each under its own prereg:
- (a) **EXPLAIN p = 1.27.** Under perfect foresight the twin's price host trends at ~1.35 %/q against a
  `pi_ss` of 0.625 %/q, with the REGIME-0 BGP coherence probe passing (walls 0.013/0.022/0.020) and the
  backward 145-leg battery unaffected. Instrument it before changing anything: print, for every PAC host,
  gObs against its OWN target law's implied rate (SYNTHESIS T18: "derive g per host from its own target law");
  read the PF terminal paths of `AU_PQ_NM`, `AU_PIBAR`, `AU_PI_AU`/`AU_PQ`, the policy rate and the composite
  `AU_PI_M` over the classification window; say whether the 1.35 %/q is a nominal-anchor property of the
  joint model (the P1 / `omega_pibar` / GN-on-a-trending-target class, rows 4b-M4 and 4d) or an artefact of
  how `pf_termpe` builds the terminal condition. This is a measurement stage (no model change, no clause 3);
  its deliverable is a finding in the register and the ledger row's note.
- (b) **CLASSIFY THE PRICE HOST ON ITS OWN RATE.** Land the instrument change the measurement supports —
  admit a third rate `gP = au_pi_ss/100` for price-level hosts, or derive g per host from its target law —
  with a control that can be seen to fail (the L22B abort message, `archive_row22R_3b_L22B/pf_abort_message.txt`,
  is the negative control: the changed classifier must classify the L22B drift and must STILL refuse a
  genuinely mixed drift). `dynare/` is read-only; `dd_twin/model/pf_termpe.m` is the twin's. Do not widen the
  0.45 wall — a wider wall is the relaxed-guard move §1.-249 forbids; a NAMED rate is the fix.
  Ledger row 4b-M5 -> LANDED (or RULED, if the measurement shows the drift is the model's and not the
  instrument's — then it is referred up as a §8 ruling and row 2.2 stays BLOCKED, stated plainly).

**2. Re-land row 2.2 (STAGE 3b) once 4b-M5 is LANDED.** The edit is one command,
`python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_2_2R.py` (re-check its anchors against the post-2.3a `prices.m`
first — 2.3a added text after the ROW 2.1 block and after the `AU_PI_C` history; the script asserts every
anchor occurs once, so a miss aborts before writing). Fresh prereg lifting `PREREG_2_2R_STAGE_3B_UNDER_R8.md`
with its §5 OUTCOME numbers as the bands: expect `eps_tot_perm/cpi_inflation_qtr_pp` ≈ +0.198 @Q1 (cert +0.1965)
INSIDE, `eps_s/cpi_inflation_qtr_pp` ≈ −0.586 @Q1 (cert −0.582) INSIDE, TOTALGAP ≈ 109, INSIDE ≈ 16, the R8
leg still inverted and SCORED, and — the reason it was reverted — the PF half running to completion under the
new classifier; clause 1 kills on any PF abort. Disclose `eps_tot_perm/dwelling_investment_pct` (+0.252 @Q4 on
L22B, `T1:LOBE-ORDER`, `t1b_sign_ok 1`, lobe ratio 0.334 — row 1.4's dwelling-target FORM question) in the pin
with a true note; it is not a kill under clause 3(b) as written but it is the leg 2.3b must be judged with.
Ledger row 2.2 -> LANDED, register entry, `refresh_before.sh`, closing pass, commit and push.

**3. Then row 2.3b — the `a_ih_pnew` leg on the dwelling target.** Row 2.3a (§1.-291) built `AU_PI_IH`,
`AU_P_IH_L`, `AU_P_IH_STAR_L` and `AU_P_C_L` in `prices.mod` [IH], inert by design. The leg is
`- a_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100)` on `AU_IH_TARGET_tmp` (`dwelling.mod:426`; `a_ih_pnew` 0.1736
READ via pprod; both levels PERCENT, the /100 visible). The prereg's first section is the ORDERING DECISION,
measured at §1.-291(4): `run_pilot.m` runs dwelling at step 7a and prices at 7c, and the two levels depend on
the composite, `AU_P_M_L`, `AU_P_QNM_L` and `AU_PI_C` (all 7c). Choose and justify one route — build the target's
history in `prices.m` and re-evaluate the dwelling target there (the row 2.1 "move the write upstream of every
consumer" recipe, inverted), or re-order the blocks — and write the control that shows the dwelling target's
history satisfies its live law INCLUDING the new leg over the whole series (Check H's question, asked in-block).
It is NOT inert: it moves the dwelling host, so `pf_termpe`'s `AU_PQ_NM` line and the dwelling host's own line
are controls with the §1.-290 wall as clause 1, and `eps_tot_perm/dwelling_investment_pct` is the leg to read
first. Ledger row 2.3 -> LANDED when 2.3b lands.

**4. Then continue at the lowest-numbered OPEN row whose dependencies are LANDED or RULED** (2.4 PHASE F trade
prices + T14; 2.5 T15; 2.6 the adjudications and cheap supply-side PORTs — 2.6 is the one Phase 2 row that does
not touch the CPI chain's PF margin), one stage per prereg. A stage that trips a clause is REVERTED with a full
restore battery, never a checkout, its finding recorded, and the ladder continues.

**Standing rules that bit on 2026-09-03 (driver §1.1):** honour the kill clause even when the stage's own legs
are INSIDE (row 2.2 was); a PF ABORT is a clause-1 revert, not a diagnosis to argue past; read the
`pf_termpe: AU_PQ_NM` margin line in every `<TAG>_pf.log` — it is printed on success and gates nothing;
snapshot the exact pre-stage files before the first edit; never launch a battery in the same command as a
guarded edit, and launch it with an absolute path (a moved cwd killed one launch with exit 127); a control may
not `pval()` a parameter another block compiles; a K0 KILL from R-B3(a) right after a model change is the
per-vintage archive, not the extension (`refresh_before.sh`); a Check Q note quoting a production or lobe number
with `@Q` fires the guard — write "at Qn" or bracket it; parse a guard's FULL output before adjudicating (Check T
listed nine sites where a truncated view showed one); the `AU_PI_C` shadow beside the CPI legs is REPORTED, never
scored; `a_ih_ph` and `c_eg` are already ported (M6 STAGE 7 B/C) — do not re-port them. `dynare/` is
read-only. Check W fails by design — do not unseal. At budget end rewrite `research/sessions_archive/workflow_sep2.md` §1 from the
state you actually leave, update the ledger and MEMORY, and leave the tree committed and pushed.
