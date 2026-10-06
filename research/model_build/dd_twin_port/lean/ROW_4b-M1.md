<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 6d567476 | written: 2026-09-07 -->
# ROW 23 (ledger 4b-M1) — R-B3(a) RE-ADJUDICATED: K7/K8 RUN READ-ONLY WITH FIN ON
Tag: L49A (battery of record; the FIN-ON run is archived, not sealed — no `.done` minted)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/model/build_joint_mce.m, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/run_k7k8_fin_on.sh, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/k7k8_adjudicate.py, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/K7K8_FINDINGS.txt, research/model_build/dd_twin_port/lean/ROW_4b-M1.md, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/MANIFEST.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/gates/pf_gates_twin_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/gates/pilot_gate_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/parity/cutover_package_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/parity/govt_shock_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/parity/monetary_irf_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/parity/pf_e2_e3_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/parity/pf_monetary_irf_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/parity/tot_parking_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/probes/pf_phase0_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/probes/pf_phase2_report.txt, research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/after_FIN_ON/MANIFEST.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_4b-M1/

## Object
**R1 (§1.-343): "AUTHORISE K7/K8 read-only, `FIN_DEFAULT` NOT flipped."** K7 is the PF battery, K8 the
backward battery diffed against `before/`; the 2026-08-22 KILL was on a **stale archive**, not on
economics (row 0.5, §1.-276(3)). ⭐ **THE TOOL HAD NO VERB** — the only way to run with FIN on was to
flip the committed default, which the ruling forbids — so `DD_TWIN_FIN` is added in this file's own
`DD_TWIN_ANCHOR0` idiom (§6.5: add the verb, never bend an existing one).
⛔ **READ-ONLY IS ENFORCED, NOT PROMISED.** `run_k7k8_fin_on.sh` records the tracked set, archives the
FIN-ON outputs to `after_FIN_ON/`, restores each tracked file the run touched **from HEAD by file
copy** (§6.10 — never checkout/restore/stash) and **exits non-zero** if one is left modified.
⚠ **DISCLOSED:** the archive was assembled across **four** runs as the runner's own defects were found (settle 1), and the **coherent** arm was produced by a hand sequence, so the script is the *procedure*
of record and not the single invocation that produced every file. Read-only held at every step.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **PRE-CHECK, no MATLAB** — the FIN-**OFF** baseline against `before/` is **not** already clean, and every difference is **bookkeeping** (≤ 15 lines, **0** of them a measured IRF or wall) | if a *number* differed, the archive would be a different model and K8 could not be read at all — row 0.5's defect, in the report half |
| P2 | ⭐ **CONTROL, MUST FIRE** — after `refresh_before.sh L49A`, the same diff is **0 lines on all 11 files** | if the refresh left anything, the reference is not the current FIN-OFF state and K8 measures the archive, not the extension |
| P3 | ⭐⭐ **K8** — the five backward reports are content-identical. ⛔ *"A backward move means the change LEAKED and is a kill, not a finding"* (`DECISION_RULE.md:103`) | any move here ends R-B3(a) outright |
| P4 | ⭐⭐⭐ **K7, AND EVERY CRITERION SCORED IN *BOTH* STATES** — `PF PHASE-2 PASS`, §6.2 signs + `fx_ok`, §6.3 `ALL WALLS PASS`, PF gates | ⛔ a criterion already failing with FIN **off** is **not** a consequence of the extension, and charging it to FIN is the attribution error this session has been stopped on four times |
| P5 | ⛔ **`FIN_DEFAULT` unchanged; the tree ends byte-identical outside the declared set** | flipping it is 4b-M2's question, and §5(5) forbids widening any wall to make a stage pass |

## VERDICT — 2026-09-07 (numbers from `research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/K7K8_FINDINGS.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET — AND IT FIRED** | **3 of 10** files, **15** lines, **all bookkeeping**: a wall-clock timing, a wall split into `5b(i)`/`5b(ii)`, and two pin readers counting rows later landings added |
| P2 | ⭐ **MET** | after the refresh: **0** differing lines on all of them |
| P3 | ⭐⭐ **K8 PASS — STRUCTURALLY; THE ARMS CONFIRM IT, THEY DO NOT ESTABLISH IT** | stamps confirm all five were **re-run** (16:35 → 22:45–22:48). **ISOLATED: 0** lines — ⛔ *true by construction*. **COHERENT: 2** lines, both the *same* line in `cutover_package`, which **quotes the §6.2 PF verdict** |
| P4 | ⛔ **K7 KILLED ON §6.2** | `TIER 1 STRUCTURAL … : true → false`; `FX_Q1_POS_PIN` **RE-PIN candidate → BREACHED**, `fx(1)` **−4.151208e-02 → −3.603387e-02** (**−13.2 %**). `PF PHASE-2`, §6.3 and PF gates **unmoved** |
| P5 | **MET** | `FIN_DEFAULT` still `false`; every tracked file the runs touched restored from HEAD, **0** left modified beyond the declared set |

**Clause line:** clauses 1–5 **NOT MEASURED** (read-only; nothing scored, no `.done`). ⚖ **LAND.**
Pins: none. **Settles:**
1. ⛔⭐⭐⭐ **K8's FIRST "PASS" WAS A FILE COMPARED WITH A COPY OF ITSELF, AND THE VERIFIER CAUGHT IT.**
   `run_pf_battery` writes **none** of K8's five reports, so their "0 differing lines" measured only that they **had not been re-run**. ⭐ **A report that was not re-run cannot be evidence of no leak**
   — the adjudicator now compares **run stamps first** and an unmoved stamp is a **control failure**. Two further runner defects followed, each the same question — *which script produces the evidence?*
   `run_parity` died in `twin_baseline` for want of `run_pilot` and wrote a **truncated** `monetary_irf_report` (**observed 232 lines short; not archived — the next run clobbered it**), which a line-count diff reads as an enormous leak; and
   `run_parity` is **not the runner at all** — `run_pilot.m:203-210` writes all five, and `run_parity` is not in `run_step.sh`'s sequence.
2. ⭐⭐ **K8 THEN PASSES, ON TWO ARMS THAT ONE ARM COULD NOT SEPARATE.** **ISOLATED** (forward reports
   left FIN-OFF): **0** lines over five. **COHERENT** (FIN-ON forward reports in place): **one** line, in `cutover_package`, and it is a **quotation of the §6.2 PF verdict** — K7's own result
   propagating into a report that cites it, **not an independent backward move**. ⭐ Structurally too: `build_joint_mce` is called by **exactly one** script in the twin, `parity/hyb_monetary_irf.m`, and
   that script is in the **PF** battery.
3. ⛔⭐⭐⭐ **K7 IS KILLED ON ITS OWN NAMED CRITERION — AND NOT ON THE SIGN.** `fx(1)` weakens from
   −4.151208e-02 to −3.603387e-02, **13.2 % less impact appreciation**, which **breaches `FX_Q1_POS_PIN`** and takes `fx_ok` true → false. ⚠ **Both values are negative**: the AUD still
   appreciates and the leg's economics survive. What fails is a **ratchet**, and §5(5) forbids widening one to make a stage pass. `DECISION_RULE.md:113` names exactly this as a kill.
4. ⚠⭐⭐ **TWO CRITERIA DID NOT MOVE, AND ONE WAS ALREADY FAILING.** `PF PHASE-2: PASS` and §6.3 `ALL WALLS PASS` are identical in both states; **PF gates read `WALLS MISS — MEASURED, ATTRIBUTED` in both**, so criterion 4 is **not** a FIN consequence. ⭐ Scoring every criterion in **both** states is what makes that separable. (The gates *file* moves **140** lines; only its **verdict token** is claimed unmoved, and the adjudicator compares only that.)
5. ⭐⭐⭐ **C-H8 FIRED FOR REAL, ON A LIVE CAUSE, THE DAY AFTER 4c-H7 EXECUTED IT SYNTHETICALLY.**
   `DD_TWIN_FIN=1` changes the **default path**, so C-H8's no-args build differed from the entry copy and the guard **voided the hybrid leg** rather than adjudicating from a contaminated run. That
   leg's numbers are archived and **not read**; the verb's side effect is documented in the runner.
6. ⛔ **THE REFERENCE WENT STALE AGAIN, IN THE REPORT HALF.** Row 0.5 fixed the archive for the
   **model**; the **reports** drifted the same way, and 15 bookkeeping lines would have read as a K8 leak. Refreshed by its **own verb** at L49A before anything was measured. **Reversal:** withdraw
   R1's authorisation; no code stands under it but the env verb, inert while `DD_TWIN_FIN` is unset.

**Next:** `4b-M2` — rule `FIN_DEFAULT` on this evidence.
