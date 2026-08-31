# WORKFLOW — dd-twin PRODUCTION READY · STAGE 2

<!-- repo-head at writing: 19a136a6 + the §1.-226/-227 session (uncommitted) | written: 2026-08-31 | supersedes this file's stage-1 ladder (kept below as the sealed record); the driver NEW_SESSION_PROMPT.md executes milestones of THIS ladder -->

**THE STANDING MULTI-SESSION PLAN.** A session driver (`NEW_SESSION_PROMPT.md`) executes one
or a few milestones and rewrites itself for the next session; this file holds the mandate,
the milestone ladder, the acceptance tests, and the exit checklist. Update the status column
as milestones seal; do not renumber within a stage.

## THE MANDATE (the principal's rulings, verbatim anchors — unchanged)
1. **The product**: a production-ready dd-form twin with a PF solver, ECB-BASE style — *"a
   working twin … way more important than irf matching production, maybe production has
   errors!"*
2. **The fidelity doctrine**: *"to the degree possible, replicate production however, we
   should not be afraid of making changes where we think there are technical or economic
   reasons for changing them."* Every deviation is pre-registered, measured, and carries the
   ruling that licenses it.
3. **The BGP requirement**: *"a balanced growth path where everything is growing at our
   assumed pop+prody rates … (to a very small degree of precision) growth in potential is
   the same as growth in value-added is the same as the growth in expenditure."* The
   acceptance instrument is `dd_twin/probes/bgp_coherence_probe.m` — **both pairs walled and
   PASSING since M8A** (economy 0.0143 < 0.05; sector 0.0644 < 0.20). Stage 2 exists to
   shrink the remaining measured seams to the economy pair's precision.
4. **2026-08-31 rulings consumed**: trend-ON terminal PE (SEALED); the R2 level-leg closure
   (KILLED by measurement — do not re-land that design; §1.-226); M8A (*"implement your
   recommendation"*) — the wedge decomposed at its source, walls armed (§1.-227).

## THE DISCIPLINE (unchanged, every milestone)
Pre-register (predictions, kill clauses, a control shown to FAIL) → edit → battery →
read the `.done` ABORT lines first → score EVERY prediction, misses as fully as hits →
`diff_legs` (verdicts, never totals) → guard sweep → tallies (Check U names what went
stale; S02 dims move in the same commit) → register entry → memory. Kills recorded and
reverts verified bit-identically. `dynare/` READ-ONLY. `theta_dem` LOCKED. **No ratchet
pin moves without a fresh quoted principal authorization** (§1.-226 is the worked example
of one whose premise died in measurement: the pin then does NOT move). Wall re-arming
after a repair (tighter, at new-measured×3) is the documented hand-off and is
session-executable with disclosure; wall WIDENING is the principal's.

## THE STAGE-2 LADDER

| # | milestone | the measured object (from §1.-227's probes) | acceptance test | status |
|---|---|---|---|---|
| **S1** | **The WDR capacity seam** — `AU_QN_NM_L` reads `kappa_xq*AU_WDR_CAP` (κ = 0.24) and the blend drifts ≈ **−0.74 %/q** on the projection, dragging sector potential **−0.178 %/q**; labour+capital CES alone sits ON g_y* (+0.5714). Scope `AU_WDR_CAP`'s construction and projection mode; the `AU_QM_TREND` 'bgp' mode (BGP2) is the candidate pattern, with the PAIRED history treatment. ⚠ the WDR trend is the recorded I(2)/trending series (the Phase-5 pause) — scope BEFORE sizing; production's treatment of wdr-in-potential is the fidelity reference | sector-potential wedge \|g(QN_NM_L) − g_y*\| falls from 0.163 to ≤ ~0.05; the CES arithmetic still closes (< 0.01, the seam probe's PB-4 form); battery clean, ratchets at pin (legs moving beyond a predicted set ⇒ stop, principal) | **LANDED §1.-228** (S1A): the rate exogenised as `AU_G_WORLD` (`wdr_dedrift_mode`, Check U S2); wedge **0.163 → 0.0048**, triple 0.0040/0.0342/0.0309, blend flat 0.0000, ratchets at pin, 0 flips. ⛔ **PF phase-2 ABORTED** on `pf_termpe`'s AU_PQ classification (by 0.8 % of its gap; measured + attributed in `PREREG_S1_WDR_SEAM.md` RESULTS) — **stop-and-report: S2 waits on the principal's adjudication**; the ULC-rate classifier lead is S3's |
| **S2** | **The IAD level seam** — the import-adjustment levels (`AU_IAD`, `AU_IAD_E`) inside `consumption_joint.mod:2402` carry ≈ **−0.05 %/q** of the scaled VA drift (the whole honest VA wedge is −0.059); the imports GROWTH part contributes +0.032. Scope what the IAD levels are, why the projection holds them non-zero, and production's analogue | honest VA wedge \|g(POT) − g(VA)\| falls from 0.0644 toward the economy pair's ~0.01–0.02; then RE-ARM the sector wall tighter at new-measured×3 (the hand-off pattern, disclosed) | **LANDED §1.-229** (S2A, on the principal's "IAD repair now, disclose rise"): `AU_G_IAD` varexo, three constants retired, `AU_IAD_E_L` extended in the paired half; IAD flows ~0, dispersion D → +0.002; the VA pair ROSE 0.0342 → 0.0386 as ruled (two compensating errors; the residual is PURELY the g_qnm non-homogeneity — S10's packet). ⭐ The S1A PF abort HEALED (0-abort battery; AU_PQ wall distance 1.006 → 0.361). **Both walls re-armed ×3: 0.013 / 0.116, PASSING** |
| **S3** | **§3C exhibits** — `pf_monetary_irf` DIRECTION (7-of-8 outside band; the frozen record shows it once passed — diff against `frozen_parity_record/` as a LEAD on the POST-P1 model) and W3e's two false hosts (AU_IB_NM 0.129, AU_PQ 0.977; the W3d2–d8 diagnostics are already in the report). ⚠ also check `pf_e2_e3.m` for the `d.ok &&` conflation class P1 re-pointed in `pf_gates_twin` (its VOID is a stalled-but-correct k-leg, §1.-111). **⚠ S1 added the gating item: `pf_termpe/pf_bgp_drift` refuses AU_PQ (drift 1.4639e-02, 0.8 % of gap outside the 0.45 wall) and the PF battery aborts at phase-2 — the {gR, gN} menu lacks the ULC-class rate `au_pi_ss/100` for `AU_PQ_TARGET = W − PROD_TR` (§1.-228(4), a change to P1-SEALED machinery = the principal's)** | DIRECTION passes or the miss carries a named, ruled cause; W3e adjudicated economic-vs-numerical per host; pf_e2_e3 adjudicates or its gate is re-pointed under R4-4; the AU_PQ terminal-PE classification carries a ruling | OPEN — **the S1A abort HEALED at S2A** (AU_PQ distance 0.361, measured by the gObs print; the classifier question is now a lead, not a gate). ⚠ new thinnest margin: **AU_N at 0.622** (target drift 3.81e-03 vs real 5.56e-03, §1.-229(3)) |
| **S10** | **The one-rate demand identity** (the principal's packet, drafted in the driver §1) — with both seams repaired, EVERY remaining BGP gap is the hardcoded-0.75 set (`g_c…g_m`, `g_qnm`) riding a 0.556 economy: the READD non-homogeneity carries the whole VA wedge (+0.0386, desk-confirmed to 0.001). The §1.-228 exogenized-rate pattern is the worked instrument; ⚠ the fenced §1.-227(4) ruling-out is PREMISE-DEAD post-S1 but reopening it is the principal's; ⚠ the BGP2-prereg fiscal-relative-pairing hazard (`au_g_g − au_g_y` classes) demands a pre-edit sweep of every g_j reader | the principal rules; on 'yes' the triple lands at the economy pair's ~0.005 class — objective 3 finished | **LANDED §1.-230** (S10A, on the principal's "implement your recommendation" ruling; PREREG_S10_ONE_RATE.md): ONE varexo `AU_G_QNM` (%/q) carries every de-drift AND the READD in `AU_Q_NM_DEM_L` (history ≡ 0.75 bit-identical, projection g_y*; `au_g_qnm` retired, exo 112/param 680). **THE TRIPLE: 0.0005 / 0.0072 / 0.0066** (was 0.0043/0.0386/0.0351) — every component within 0.004 of g_y*; PB-7 gap drift +0.0205 → +0.0038. 0-abort battery, ratchets at pin (99/12/36), 114 value moves 0 flips. Walls re-armed ×3: economy 0.013 (unchanged), sector 0.116 → **0.022**, transition **ARMED 0.020** — ALL THREE pairs walled; **objective 3 DONE** |
| **S4** | **Check W re-frozen** — the principal re-freezes the parity record once S3 resolves | Check W PASS | OPEN (principal act) |
| **S5** | **Check Z's standing debts** — the 36 findings: retire the stale pin notes it names (e.g. `eps_tot_perm/govt_consumption_pct` no longer appears), adjudicate the UNPINNED defect rows | Check Z PASS or every finding carries a dated adjudication | OPEN |
| **S6** | **Porting resumes** (background) — COVERAGE 121/377, ceiling ≈ 49 % without the NM deflator | COVERAGE climbs; every port sealed by its block battery | BACKGROUND |
| **S7** | **The baseline boom packet** — the no-shock demand gap drifts **+0.0607 %/q** (PB-7, AU_EPS_Q flat; the §1.-103 launch-disequilibrium account) and the W3 SHOCK park stands (T7 fails by design). One decision packet for the principal: §1.-103's options A/B/C, now WITH the measured fact that no demand-side closure design can reach the sector wedge (§1.-226/-227) and the R2 slope in hand | the principal rules; the ruling's implementation gets its own prereg | OPEN (principal decision packet — assemble AFTER S1/S2 shrink the seams) |
| **S8** | **The teardown segfault** — MATLAB exits 137 after `run_pf_gates_only`; time-boxed ≤ 1 session-hour, else accepted in writing under the report-token doctrine | diagnosed, or a dated written acceptance | OPEN |
| **S9** | **Re-estimation phase opens** — *"recreate production first, then we re-estimate as we go"*: the §2A-class parked-gap specification questions AND the killed closure's design question (options (b)/(c)) become estimation questions here | the principal opens it; out of scope until S1–S5 seal | PARKED |

## THE EXIT CHECKLIST ("production ready" — do not declare it without all of these)
1. Every structural wall passes or carries a dated ruling (open: W3e, T7 — S3/S7's objects).
2. Every ratchet at pin, or re-pinned under a quoted principal authorization (none issued;
   §1.-226's died with its premise).
3. Guards A–Z green or OPEN with dated adjudications (X's 2 are OPEN by design).
4. The BGP coherent — the coherence probe walls BOTH pairs (armed and passing since M8A);
   after S1/S2 the walls re-arm at the tighter measured×3 and still pass; every deviation
   from production carries its ruling.
5. `documentation/rdp/sections/S02_overview.tex` current — dims move in the same commit,
   tallies refreshed whenever Check U names them.
6. Reproducibility — S8 closed; the battery 0-abort on a clean checkout.

## STANDING HAZARDS (the short list; the long one is the driver's §5 + DEEP_PUSH §5–§7)
- The `.done` token block's abort lines are the truth; head tokens can be stale.
- A guard firing on a ruled change is the guard working: upgrade, never delete.
- `d.ok` is a STOPPING rule; `d.relres` is the CORRECTNESS test (§1.-95/R4-4) — three
  gates were re-pointed at P1; pf_e2_e3 may carry the same class (S3 checks).
- **Unit classes bite the instruments too**: the sector wedge was 76 % a probe artefact
  (share-scaled drift vs growth rate, §1.-227). Any new probe row states its units.
- An authorization premised on an arithmetic estimate dies with the estimate — score the
  premise before the irreversible half (§1.-226).
- A licensed resize may be declined on a measured slope; the before/after battery pair IS
  the mechanical check (trap 35 cuts both ways).
- Two derivations of "one" rate (trap 32) — unify the read if it ever binds.

## STAGE 1 — SEALED RECORD (2026-08-23 → 2026-08-31; do not re-open)
M1 trend-ON terminal PE **SEALED** (§1.-226; PE1/PE1b) · M2 demand→potential closure
**KILLED by measurement** (§1.-226; R2B2/R2C — c-slope: t½ window needs c ≈ 0.44, VA wedge
c ≈ 45; re-pin not executed) · M3 sector triple **RESOLVED at M8A** (§1.-227: 76 % units
artefact; walls armed BOTH pairs) · M4–M10 carried into S3–S9 above. Details: the register
§1.-222…-227 and `research/bgp_coherence_2026-08-31/`.
