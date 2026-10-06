<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 000c03fa | written: 2026-09-07 -->
# ROW 22 (ledger 5.6g) — HOW FAR INSIDE THE WINDOW A TERMINAL PE ERROR IS ACTUALLY VISIBLE
Tag: L53P (probe-only; L49A the battery of record — no `.mod`, no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/pf_termreach_probe.m, dd_twin/probes/pf_termreach_join.m, dd_twin/probes/pf_termreach_report.txt, dd_twin/probes/pf_termreach_report_T200.txt, dd_twin/probes/pf_termreach_report_T300.txt, research/model_build/dd_twin_port/lean/ROW_5.6g.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6g/

## Object
Filed at §1.-354. `pf_termpe.m` answers the reach question **only for the recursion's own eigenvalue**
`aa = (1-ec)*beta` — band `[0.871, 5.722] q`, guarded by Check MF S5 — and says so: *"a PE error also
reaches the window through the LEVEL equations the host feeds, which this arithmetic cannot see."*
Two no-shock solves per horizon, identical but for the terminal — **A** `termPE = PESTAR` (correct),
**B** `termPE = 0` (**§1.-80's condition**) — and `B − A` is read on the **PE states** and on
**shock_legs.m's own eleven legs**, at **two horizons**, **one MATLAB process each** (§6.6).
⛔ **TWO OBJECT ERRORS WERE CAUGHT BEFORE THE VERDICT, BOTH BY THE VERIFIER.** (i) The "size" check
read `endo_simul(:,end)` — the column `pf_solve_twin` **assigns** — so `|0−PE*|/|PE*| ≡ 1`,
arithmetic in a measurement's clothes; §1.-81's object is the last **solved** quarter, `mlP+T`.
(ii) Reach at a **fixed absolute** tolerance compares PE states peaking at ~5e-3 against `AU_YER` at
~1.3e+1 — a **magnitude comparison wearing a reach test's clothes**. Both grids are printed; every
claim below is made on the **scale-free** one.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **C1, a real control** — a **null arm** (`termPE = PESTAR` in both solves) gives `max|C−A| < 1e-10`. ⚠ **C1b is BOOKKEEPING, not a control**: it reads back the column `pf_solve_twin` *assigns*, so it can only catch a wrong **index map**, never solver behaviour | if the instrument cannot report "no difference" every depth is unfalsifiable (§1.-359). C1b is stated as what it is because calling an assignment read-back a control is the same over-claim this row exists to avoid |
| P2 | ⚠ **MEASURED, no band** — the realised drag at the last **solved** quarter, against §1.-81's `[0.89, 1.18]` | ⛔ if it lands outside, the row **may not** say "an error of §1.-81's size"; what is injected is §1.-80's *condition* |
| P3 | ⭐⭐⭐ **THE OPEN QUESTION, SCALE-FREE** — does the **LEVEL** route out-reach the recursion, and by how much, at four relative tolerances? | on the absolute grid the answer is 40–90 q and worthless; the honest number is whatever survives normalising each object by its own peak |
| P4 | ⭐⭐ **THE UNIT-FREE DISCRIMINATOR** — measured scale-free reach against the eigenvalue's **own** reach, per host, at both horizons — **calibrated against a SYNTHETIC pure-decay path under the identical rule**, so a homogeneous decay gives exactly 1.000 | ⛔ normalising by each object's own peak could build an `aa`-dependence into the statistic and manufacture the pattern with no feedback at all; C3 shows the raw integer rule is off by up to **25 %** where predicted `k` is ~3, which is why the calibrated ratio and not the raw one is the statistic |
| P5 | no `.mod`, no coefficient, no pin, no wall, no leg scored; `consumption_joint.mod` `737d70bf9331` byte-identical entry and exit | probe-only row |

## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/pf_termreach_report.txt`, token PASS)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET** | C1 = **0.000e+00** both horizons; C1b = **0.000e+00** (index map correct — bookkeeping) |
| P2 | ⚠ **MEASURED — AND OUTSIDE §1.-81's BAND** | arm B **[0.4775, 0.8606]** (T=300: [0.4776, 0.8610]) against §1.-81's `[0.89, 1.18]`; arm A **[0.0000, 0.0032]** |
| P3 | ⭐⭐⭐ **MET, AND IT IS SMALL** | scale-free: level out-reaches PE by **+1 / +2 / +2 / +1 q** at 1e-4 / 1e-3 / 1e-2 / 1e-1 — **identical at both horizons** |
| P4 | ⭐⭐ **MET — AND *NOT* MONOTONE, WHICH THE ROW CHECKED RATHER THAN CLAIMED** | calibrated band **[0.70, 2.92]**, **exactly horizon-invariant**; `AU_IB_M` returns **1.00 at all four tolerances** |
| P5 | **MET** | `737d70bf9331` byte-identical entry and exit; no pin, wall or leg |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only). ⚖ **LAND.** Pins: none. **Settles:**
1. ⭐⭐⭐ **THE EIGENVALUE MIS-STATES THE REACH, AND THE CLAIM IS THE MAGNITUDE — NOT THE ORDERING.**
   Calibrated measured ÷ synthetic reach at 1e-4, identical at both horizons: `AU_IH` (`aa` 0.4511) **2.50**, `AU_N` (0.4867) **2.92**, `AU_PQ_NM` (0.7275) **1.48**, `AU_HH_COR` (0.7834) **1.26**, `AU_IB_M` (0.8556) **1.00**, `AU_IB_NM` (0.8859) **0.88**. ⛔ **The ordering is NOT monotone and is NOT the finding** — the two fastest are inverted at all four tolerances and the join prints `MONOTONE ... : 0`.
   ⭐ **The finding is that two hosts sit at 2.5–2.9× their own recursion's reach while `AU_IB_M` sits at exactly 1.00 at all four tolerances** — a no-feedback reference arriving *from the model*, beside a synthetic null that is 1.000 by construction. ⛔ It localises the defect in the *eigenvalue as a predictor* and does **not** name the equation that carries it.
2. ⛔⭐⭐⭐ **THE HEADLINE I NEARLY WROTE WAS SCALE.** On the absolute grid the level route "out-reaches"
   the recursion by **40–90 quarters** (149 vs 98 at 1e-8; at 1e-2 no PE state clears the tolerance at all). Normalise each object by its own peak and the gap is **1–2 quarters**. ⭐ **A fixed absolute
   tolerance across objects three orders apart is a magnitude test, not a reach test.**
3. ⚠⭐⭐ **THE DRAG IS NOT §1.-81's, AND THE ROW NAMES NO CAUSE FOR THAT.** Under §1.-80's terminal
   today's six hosts sit at **0.48–0.86** of `PE*` at the last solved quarter against §1.-81's **0.89–1.18**. ⛔ **THREE** things differ — the speeds, ten hosts vs six, T=80 vs 200/300 — and **this design separates none of them**, so the row records the difference and does **not** attribute it to the re-pin.
   What it does license: the row may **not** call its injection "an error of §1.-81's size". Arm A's **0.000–0.003** is the contrast that makes the number readable.
4. ⚠ **WHICH INVARIANCE HOLDS IS ITSELF A RESULT.** Scale-free depth is invariant (≤1 q) and the
   over-run ratio exactly so; **absolute** depth is not (level legs move 6 q), because `max|B−A|` grows
   with the horizon on the **flow** legs (×1.74–1.77) and is near-flat on the stationary ones (`AU_U`/`AU_U_GAP`/`AU_I_GAP` ×1.001, `AU_S_GAP` ×1.011).
   ⛔ Two disclosures against over-reading that: **`AU_U` and `AU_U_GAP` are ONE datum**
   (`AU_U = AU_UBAR_EFF + AU_U_GAP`, trend unshocked), and **`AU_PQ` at ×2.061 sits outside the flow
   cluster and is not explained here.**
5. ⚖ **SCOPE.** This measures the reach of §1.-80's terminal condition on **today's six hosts**; it is
   not a re-run of §1.-81 and does not re-open it. **Reversal:** re-open 5.6g.

**Next:** Tier B continues — `4b-M1` (R-B3(a) re-adjudication, read-only), then `4b-M2`.
