# DECISION RULE — PASS 30 (dd-twin STAGE 1: PHASE — measure, then rule)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or any run.** Driver: `research/NEXT_SESSION_dd_twin_FINISH.md`
§4 STAGE 1. ⛔ **THIS FILE IS NOT EDITED AFTER THE RUN** (driver §0 non-negotiable 5). A clause
that turns out wrong is recorded in its successor.

---

## §0 BASELINE, VERIFIED BEFORE ANYTHING WAS TOUCHED

All eleven battery tokens read verbatim off their report files and match driver §7. Checks
**T / U / V / W** all PASS. No S-1 condition. Recorded here so the "before" is dated.

## §1 WHAT IS BEING MEASURED, AND WHY THE OBVIOUS PROBE WOULD HAVE BEEN WRONG

4 of 4 peak-quarter walls fail in parity 1 — consumption **Q30 vs Q10**, business investment
**Q15 vs Q11**, dwelling **Q11 vs Q7**, prices **Q37 vs Q5**. The driver asks for the mechanical
determinants (EC speed, AR lag, expectation persistence) beside the peaks, plus **a counterfactual
per leg: set that leg's EC speed to production's and re-read the peak quarter**.

⚠⚠⚠ **THE NAIVE FORM OF THAT COUNTERFACTUAL IS INCOHERENT AND I AM RECORDING WHY BEFORE RUNNING
IT.** Dynare's `+pac/+update/parameters.m:87` builds
`pacvalues = M_.params([pacmodel.ec.params; pacmodel.ar.params(1:max_lag)'])` and hands it to
`pac-tools/hVectors.m`, where it becomes `alpha` and sets `A_1 = polyval([alpha;1],1)`,
`A_b = polyval([alpha;1],beta)` and the `G` matrix. **The PAC expectation weights `h_pac_*` are a
FUNCTION of the EC speed and the AR lag.** The twin's joint model carries those weights as frozen
literals (`model/consumption_joint.mod:340-381`) with no `var_model`/`pac_model` left to re-mint
from, so overwriting `au_ecm_pac_consumption` in `M_.params` and re-simulating would run a host
that error-corrects at production's speed while looking forward with weights minted for the twin's.
That is not "production's speed in the twin"; it is a model that exists nowhere. **This is the
§1.-107 class — "pinning is not a one-time act" — reached from a new direction.**

**THE FORM ACTUALLY RUN**, which does not need a re-mint because it holds the forward weights'
OUTPUT fixed rather than their inputs:

> Take the leg's own **shock-differenced simulated paths** for the composite target `TGT_t`, the
> unrolled expectation terms `PE_t` and the growth-neutrality term, and hold them FIXED. Re-solve
> the host's own difference equation
> `dy_t = ec*(TGT_{t-1} - y_{t-1}) + ar*dy_{t-1} + PE_t`
> recursively for `y`, varying **only** `(ec, ar)`. Read the peak quarter.

This is a **partial-equilibrium** diagnostic and its limitation is stated at every read: it
suppresses general-equilibrium feedback (a faster consumption host moves GDP, which moves the
target). ⚠ It is a **diagnostic, not a proposal** — production's speed is estimated on a different
object (§1.-71: 0.1313 vs 0.2006, "same order, different thing").

**IT CARRIES ITS OWN VISIBLE-FAILING CONTROL** (driver §0 non-negotiable 6): run with the twin's
**own** `(ec, ar)` the recursion must reproduce the simulated level path to machine precision. If
it does not, the recursion is not measuring the shipped host and **the whole probe is void** (K1).

## §2 THE ARMS

Per leg, four arms, all on the same held-fixed forcing:
* **A0 REPRODUCTION** — twin `(ec, ar)`. Must reproduce the simulation. The control.
* **A1 EC-ONLY** — `ec := production's`, `ar` at the twin's.
* **A2 AR-ONLY** — `ar := production's`, `ec` at the twin's.
* **A3 BOTH** — both at production's.

A1/A2 are separated deliberately: on business investment the two move the peak in **opposite**
directions (`ec` 0.0586 -> 0.096 pulls in; `ar` -0.1937 -> +0.33 pushes out), and a single combined
arm would report a net with no way to read which term did it.

Legs and their parameters, READ from the compiled artefacts, not typed from memory:

| leg | twin `ec` | prod `ec` | twin `ar` | prod `ar` | twin Q | cert Q |
|---|---|---|---|---|---|---|
| consumption `AU_HH_COR` | `au_ecm_pac_consumption` 0.1293 | `b0_c` 0.2006 | `au_hh_cor_pac_L1` -0.0985 | `b1_c` 0.0100 | 30 | 10 |
| business inv `AU_IB_NM` | `au_ecm_pac_binv` 0.0586 | `b0_ib` 0.0960 | `au_ib_nm_pac_L1` -0.1937 | `b1_ib` 0.3300 | 15 | 11 |
| dwelling `AU_IH` | `au_ecm_pac_ih` 0.0790 | `b0_ih` 0.5397 | `au_ih_pac_L1` +0.3014 | `b1_ih` 0.2910 | 11 | 7 |
| prices `AU_PQ` | `au_ecm_pac_pq` 0.0491 | `b0_pQ` 0.2577 | `au_pq_pac_L1` +0.3099 | `b1_pQ` 0.3037 | 37 | 5 |

⚠ The business-investment parity leg is the **sum** `AU_IB_M + AU_IB_NM`; the counterfactual is run
on `AU_IB_NM`, the PAC host that carries the rate channel, and the composite peak is reported
beside it. Disclosed, not hidden.

## §3 PREDICTIONS — scored verbatim, band and all

* **P-1** Direction: every leg's A1 peak is **no later** than its A0 peak (production's `ec` exceeds
  the twin's on all four).
* **P-2** **DWELLING CLOSES**: A3 peak quarter <= **Q8** (certified Q7). Reason: production's `ec`
  is 6.8x the twin's and the miss is only 4 quarters.
* **P-3** **PRICES DOES NOT CLOSE**: A3 peak quarter >= **Q15** (certified Q5).
* **P-4** **CONSUMPTION DOES NOT CLOSE**: A3 peak quarter >= **Q18** (certified Q10).
* **P-5** ⭑ **WITHHELD ON BUSINESS INVESTMENT, AND THE WITHHOLDING IS THE POINT.** `ec` pulls in,
  `ar` pushes out, the two are of comparable size, and I cannot sign the net without measuring it.
  I predict only the **separated** arms: A1 <= A0 and A2 >= A0. **A3 IS NOT PREDICTED.**
* **P-6** **FORCING PHASE**: the composite target's own shock-differenced peak quarter is
  >= Q20 for consumption and >= Q25 for prices.
* **P-7** The A0 reproduction control reproduces every leg to relative error < 1e-10.

## §4 KILL CLAUSES

* **K1** A0 fails for a leg (relative reproduction error >= 1e-10). -> **That leg's counterfactual
  is VOID and no ruling is taken from it**; it is reported UNAVAILABLE with the reason. If A0 fails
  on **all four**, the probe is void entirely and Stage 1 is reported failing.
* **K2** Any of the eleven battery tokens moves during the measurement phase. -> **S-1**: revert,
  halt, report.
* **K3** Check T, U, V or W goes red during the measurement phase. -> revert, halt, report.
* **K4** Three or more legs' A3 land **exactly** on their certified quarter. -> STOP AND AUDIT
  before any ruling: that pattern is more consistent with the certified answer having leaked into
  the diagnostic than with the model.
* **K5** The probe writes anywhere outside `dd_twin/probes/` and
  `research/dd_twin_finish_2026-08-23/`. -> revert.
* **K6** CLAUSE 10 (inherited from §1.-117): any solve's `relres` worse than pre-change by more
  than one order of magnitude. -> revert.

## §5 THE RULING RULE — fixed before the numbers, applied mechanically

Per leg, with `Q_twin` shipped, `Q_cert` certified, `Q_swap` = A3, `Q_force` = the composite
target's own shock-differenced peak quarter:

* **(A) SPEED-EXPLAINED -> S-3.** If `|Q_swap - Q_cert| <= 2`. The miss is explained by an
  estimated speed and would close under a re-estimation, which is **new economics**. Record it as a
  named, sized opportunity and **do not chase it inside this driver**. The leg **stays BLOCKING and
  RED** — S-3 is not a demotion.
* **(B) FORCING-BOUNDED -> DEMOTE to a TIER-3 comparator**, using the §1.-120 machinery, only if
  **BOTH** hold:
  * **(B1)** `Q_force >= Q_cert` — the forcing itself peaks no earlier than the certified peak, so
    **no host speed whatever** could put the peak at `Q_cert`; and
  * **(B2)** the report **NAMES** the forcing component responsible and its **already-measured**
    reduced/absent status, with a register citation. A leg whose lateness cannot be named goes to
    (C). ⚠ "The forcing is late" alone is NOT sufficient — the driver's demotion route requires the
    cause to be the *same measured-permanent absent belief content* as magnitude, and an unnamed
    cause is not that.
* **(C) NEITHER -> stays BLOCKING and RED**, and the report says so in those words.

⚠ The `<= 2` band in (A) is a **classification** band on a diagnostic, fixed here before the
measurement. **It touches no wall.** `WALL P3 / P5q / P7q / P10` remain **exact peak-quarter
equality** and are not relaxed by any part of this pass.

## §6 WHAT THIS PASS MAY AND MAY NOT CHANGE

**MAY**: create `dd_twin/probes/phase_probe.m` + runner + report; create files under
`research/dd_twin_finish_2026-08-23/`; and — **only if §5 (B) fires for a leg** — edit
`dd_twin/parity/monetary_irf.m` to move that leg's phase verdict from TIER 2 to TIER 3, and re-run
parity 1. The token must then **name the count of demoted legs**, per driver §7.

**MAY NOT**: widen, re-scope or delete any wall; demote a leg by any route other than §5 (B);
touch production; touch `dd_twin/model/`, `dd_twin/gates/`, `twin_baseline.m`, any tolerance, any
default, any ratchet pin; commit, push, branch or stash anything.

⚠ If NO leg qualifies under (B), **no token changes and no shipped file is edited**, and that is a
complete and successful pass — Stage 1's exit is *a measured attribution per leg*, not a demotion.
