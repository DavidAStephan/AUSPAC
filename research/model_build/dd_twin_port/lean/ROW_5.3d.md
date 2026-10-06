<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 4a95be9e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-08 -->
# ROW 5.3d (WORKFLOW_UNBLOCK W0.2 + W0.3) — THE SIX OWED P-ENTRIES, AND THE HOMELESS PF CELL
Tag: NONE (documentary + one MATLAB-free instrument; no battery, no `.mod`, no pin, no wall)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76ef3d2
Files: dd_twin/aux/p_entries.py, dd_twin/aux/p_entries_report.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_5.3d/

## Object
§1.-361 got **6 FILED / 6 `NO TICKET EXISTS`** and closed *"six new P-entries are owed"*. This row writes
them under 5.3b's rule — **a P-entry earns an object only if the mechanism IT NAMES pushes THIS leg in the
direction MEASURED** — and its trap: ⛔ **a `.mod` says where a variable ENTERS, never where an over-response
LIVES.** Objects **PARSED** from `miss_adjudicate_report.txt`; the test is `miss_adjudicate.py`'s own
`survives()`, **imported**. W0.3 (the PF cell of `eps_s/unemployment_rate_pp`, routed by driver §8 to the
now-BLOCKED `3.8C`) is settled here too. ⭐ **AND THE ROW ADDS A HORIZON TEST — a CORRECTION to 5.3b's
method, so it carries its own check (§6.11):** 5.3b reads direction at production's **argmax** while bands
are quoted **at a horizon**, and `class_bands.txt`'s eps_tot_perm row says *"TEMPORARY shocks vs AUSPAC's
PERMANENT one (weak comparator, disclosed)"* where that argmax is **Q200**. **H1** — argmax outside the
longest horizon any source quotes (**H, PARSED from the file's own `5 y` strings**)? **H2** — if so, does
the verdict survive at H? Failing H2 ⇒ `OBJECT-MISMATCH/UNAVAILABLE` (P40 C4), **not** a production defect.
Paths come from the certified CSVs the `cert` column is derived from, so H2 cannot contradict the band block.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | exactly 6 NO-TICKET objects parsed; every cited parameter resolves in `model_object.json`, value PRINTED. **C4** every input path printed; **C5** H printed with its source string + the y/y derivation's own L01-C1 re-run; **C6** no unresolved name | a typed object list, or a typo'd name, is the "a control's reference is itself a claim" trap |
| P2 | **H1 fires on 3 of 6** (the Q200 argmaxes) and **H2 kills exactly 1** — `eps_tot_perm/gdp_pct`, whose value at H is **opposite in sign** to the peers' `+0.33..+0.35` | a rule that kills 0 is decorative; one that kills all 3 is doing a verdict's work |
| P3 | **4 FILED** (`eps_i/consumption_pct`, `eps_s/exports_pct`, `eps_tot_perm/RER`, `eps_wdr/imports_pct`), **2 NO TICKET** (`eps_tot_perm/gdp_pct` on H2; `eps_s/unemployment_rate_pp`, its one candidate direction-REJECTED) | writing six because six were "owed" is a naming match at the level of the row |
| P4 | ⭐ P18 is a **long-run identity, not an attribution**: `s_bar = −theta_rer_com*pcom_bar` is the only permanent ToT→RER channel, so `theta_rer_com × impulse` reproduces the measured leg to **< 1 %** | a residual above 1 % means a second permanent channel exists ⇒ **STOP** |
| P5 | ⛔ **C2 ANTI-ARM**: each entry re-tested with its declared effect INVERTED behaves oppositely | a test that accepts a claim and its negation is vacuous |
| P6 | ⛔ **C3 REGRESSION**: the 6 objects 5.3b FILED keep their owners, H1/H2 printed for them too. ⚠ `eps_wdr/policy_rate_ann_pp` (`cert_q = 47`) **will trip H1**; if it also trips H2 that is a **finding against a FILED ticket** | a regression control that cannot touch the prior row's verdicts is not one |
| P7 | **W0.3** is settled with a **measured** reason, not a routing assertion | asserting "it waits on 3.8C" without reading 3.8C's own run repeats the §1.-369 class |

## VERDICT — 2026-09-08 (`dd_twin/aux/p_entries_report.txt`, exit 0; no battery)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | 6 + 6 parsed; **C5 reproduces the argmax against §1.-361's own `prod` column 12 of 12** (tol 5e-4); **C6** all **30 citations / 29 distinct names** resolve at `mod_sha1 81152876c356` — the count is PRINTED BY THE RUN (settle 5) |
| P2 | **MET** | **H = Q20** from *"still rising at 5 y"*; H1 fires 3 of 6, **H2 kills exactly 1** — `eps_tot_perm/gdp_pct` **+0.7534 @Q200 but −0.1136 @Q20**, side ABOVE → BELOW. C1: killed 1, spared 3 |
| P3 | **MET** | **4 FILED (P16/P17/P18/P19), 2 NO TICKET**, object for object as predicted |
| P4 | ⭐ **MET IN THE LONG RUN, AND SCOPED — finding 3** | `−0.214 × 10 = −2.1400` vs measured **−2.1330 @Q200** ⇒ **residual 0.327 %**, inside the 1 % STOP wall. ⚠ At the row's **own H = Q20** the residual is **13.24 %** and `s_gap` offsets **39.1 %** of the identity's band excess; the ticket is unaffected (outside the same edge at both horizons) |
| P5 | **MET after the control was RE-SPECIFIED — finding 2** | entries and anti-arms split 4-1 / 1-4; C2 now asserts **exactly one of the two is accepted** |
| P6 | **MET, and it fired** | `eps_wdr/policy_rate_ann_pp` trips H1 as forecast and **SURVIVES H2** (+0.0165 @Q20, still below the 0.06 point band); **0 of 6 moved owner**, none double-owned ⇒ §1.-361 stands |
| P7 | **MET** | `L55A_token_ABORTED.txt`: `PF BATTERY: ABORTED` / `RB3A PROBE: ABORTED` — 3.8C's own run never reached the PF leg |

**Clause line:** no `.mod`/battery/pin ⇒ clauses 1–3, 5 **NOT MEASURED** (not "not tripped"); **clause 4** measured and held. ⚖ **LAND.** **Settles:**
1. ⭐⭐⭐ **TWO OF THE SIX "OWED" ENTRIES SHOULD NOT BE WRITTEN, AND ONE IS NOT A PRODUCTION DEFECT AT ALL.** At the peers' own 5-year horizon `eps_tot_perm/gdp_pct` is **−0.1136**, *opposite in sign* to their +0.33…+0.35 ⇒ the "TOO-LARGE" the direction test consumed is a property of reading a **permanent** shock at Q200 against a **temporary** shock's peak, and the band's own source string said so in advance. ⚠ **A direction test inherits the horizon of the number it is handed**; 5.3b did not check that.
2. ⛔⭐⭐ **MY ANTI-ARM CONTROL FAILED A CORRECT RESULT ON ITS FIRST RUN.** *"The inverted claim must be REJECTED"* is right only for an entry that **earns**; for `N-LFP`, which the test correctly rejects, its negation matching **is** discrimination. Re-specified to **exactly one of {entry, anti-arm} accepted** ⇒ **a control written for the accept case is not a control for the reject case.**
3. ⛔⭐⭐⭐ **P18 IS THE ROW'S ONE ATTRIBUTION, AND MY FIRST VERSION APPLIED THE ROW'S OWN CORRECTION TO THE VERDICT BUT NOT TO IT — the verifier stopped that.** The identity `−theta_rer_com × 10 = −2.1400` reproduces the leg to **0.327 %** at the **argmax Q200** — the very horizon H1/H2 had just disqualified as a reading a band verdict may be taken at — and I wrote *"it alone sets how far outside the class this leg lands"*. At **H = Q20**, where this ticket's own H2 verdict was taken, the residual is **13.24 %**: `s_gap` has not died by 5 years and offsets **39.1 %** of the identity's band excess (0.6400 → 0.3899 outside the −1.5 edge). ⇒ **the attribution is licensed in the LONG RUN only**; both residuals now print. The **ticket stands** — outside the same edge at both horizons — and `theta_rer_com = 0.214` is still unratified (*"CANDIDATE 2026-08-08"*). ⭐ **A correction is a new claim that needs its own check, and applying it to the verdict but not to the row's single attribution is that check being skipped.**
4. ⭐ **P17 AND P11 POINT OPPOSITE WAYS ON THE SAME LEG AND BOTH STAND** — P11 exports too *small* to **world demand**, P17 too *large* to the **RER**; independent parameters, P11 direction-REJECTED there.
5. ⚠ **W0.3 IS NOT RE-ROUTED — IT GAINS A PRECONDITION:** the cell stays on `3.8C`, whose PF leg is itself blocked on §1.-369(ii)'s **OWED `pf_termpe` stationary-host wall repair** (reverted with the row, never re-run). ⛔ PF-vs-R0 is **not** evidence the object is the PF transform: R22(β) moves R0 too. ⚠ And a `(\d+)\s*y\b` regex read **H = 386 y** off `-0.386 y/y` — a leg name as a horizon; fixed, with the `4 ≤ H ≤ 200` assert that would have caught it. ⚠ *"All 22 cited names"* was **typed into three documents and was wrong** (30 citations, 29 distinct); the run now prints the count. Both, and finding 3, were the verifier's on one read.
**Next:** W0.4 (`pf_gn_wedge_probe` G1), then W0.1 (`1.2b`).
