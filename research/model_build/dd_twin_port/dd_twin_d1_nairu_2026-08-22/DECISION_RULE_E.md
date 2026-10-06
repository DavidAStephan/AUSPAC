# DECISION RULE E — step 3a: the BRAKE-STRENGTH probe (PRE-REGISTERED, written before the run)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-105. Driver `research/sessions_archive/NEXT_SESSION_dd_twin_level_boom.md` STEP 3, under the
standing §1.-103 delegation ("implement your recommendations then keep implementing",
`FINDINGS_C.md` RULING). Probe `dd_twin/probes/brake_strength_probe.m`. **Report-only. Nothing
is fixed, no parameter is left moved, no wall is added.**

## Why this probe exists — the recommendation is challenged by an artefact already on disk

`FINDINGS_D.md` §3 recommends **B-b (the wage slack leg) first**, on the reasoning that a −5 pp
slack gap that moved wages "would raise prices, lift the rule's inflation leg and cut real
income; the boom then self-limits". Two already-run reports put that reasoning in doubt, and
neither was consulted when the recommendation was written:

* `probes/policy_drift_report.txt` Q181-200: the projection already parks at **`I_GAP` +3.79 %/q
  nominal against `PI_GAP` +0.57 %/q — a real policy-rate gap of ≈ +3.2 %/q (13 %/yr)** — and
  `Y_GAP` is *still* +5.97 %. The brake is already at full lock and demand does not respond.
* The same report reads the rule's own legs: the **slack leg carries 0.83 of the sustained gap
  and the inflation leg 0.17**. `au_taylor_u_r` = −0.0229 responds to `AU_U_GAP` **directly**, so
  B-b's channel (slack → wages → prices → `PI_GAP` → `au_taylor_pi_r`) is *redundant with a leg
  of the rule that is already five times stronger*.
* `probes/rkb_channel_probe_report.txt`: the rate channel carries **13.6 %** of the investment
  response; the accelerator carries 87 %.

If that reading is right, B-b sends a larger signal into a channel that does not transmit, and
the binding constraint is **transmission (B-c / D2)** or the **target constants (B-a)** — not the
nominal signal. That is an empirical question and it is cheaper to measure than to argue, so it
is measured before a coefficient is touched.

## The statistic — the WALL T7 statistic, unchanged

`mean AU_Y_GAP` over **Q41..200** of the trend-ON no-shock projection, wall `|·| < 0.01`
(`parity/tot_parking.m:555`). Read beside it: window mean `AU_U_GAP` (pp), `AU_I_GAP` (%/q),
`AU_PI_GAP` (%/q), and `Y_GAP` at Q200. The backward simulator is purely recursive, so Q1..200
of a `T = 200` solve is bit-identical to Q1..200 of `tot_parking`'s `T = 346` solve — **L0 must
reproduce +0.06330 or the probe is VOID.**

## The legs — one parameter family per leg, every override restored and the restoration asserted

`twin_baseline` is re-run **inside** each leg after the override, so the counterfactual re-inverts
its own history rather than borrowing the shipped inversion.

| leg | override | family |
|---|---|---|
| **L0** | none (SHIPPED) | control |
| **L1** | `au_w_slack` × 5 | B-b |
| **L2** | `au_w_slack` × 25 | B-b |
| **L3** | `au_w_slack` = 0 | B-b NULL control |
| **L4** | {`a_c_i`, `sigma_nm_w`, `a_ih_uc_w`} × 5 | B-c |
| **L5** | {`a_c_i`, `sigma_nm_w`, `a_ih_uc_w`} × 25 | B-c |
| **L6** | `au_taylor_u_r` × 3 | signal-vs-transmission separator |

All three B-c loadings are negative in the shipped model (−0.011456 / −0.005366 / −0.004966), so
scaling up strengthens the brake; `au_w_slack` = −0.0022196 likewise. **The multipliers are
deliberately far beyond anything that would ship** — this probe asks which family *can* move the
level at all, not what the coefficient should be. A leg that cannot close the level at ×25 will
not close it at a defensible value.

## Predictions — stated before the run, not edited after

* **P-E0** (control) L0 mean = +0.06330 ± 1e-6. Otherwise VOID.
* **P-E1** L3 ≠ L0 by more than 1e-4. *The null control: if the slack leg is inert the probe
  cannot say anything about it, and P-E2 would be unfalsifiable.*
* **P-E2** L2 (slack ×25) still FAILS T7: `|mean| ≥ 0.01`.
* **P-E3** L5 (rate ×25) closes more of the level than L2: `|mean(L5)| < |mean(L2)|`.
* **P-E4** L6 (policy slack response ×3) moves `|mean|` by less than 1 lp — the *signal* is not
  the binding constraint.
* **P-E5** NO leg reaches `|mean| < 0.01`.

P-E2..P-E5 are my expectations and P-E5 is the one I most expect; each is independently
falsifiable and L0/L3 are the controls that make them so.

## The rule — what each outcome commits the next pass to

1. **L2 passes T7 (P-E2 refuted)** → `FINDINGS_D`'s recommendation stands. Step 3b builds **B-b**
   as its own pre-registered pass, with the significance of the `au_w_slack` estimate established
   first (the never-impose-against-a-significant-estimate rule applies to the twin's own).
2. **L2 fails and L5 passes** → the recommendation is **REVISED on measurement** to **B-c first**.
   Step 3b builds the rate channels; B-b is not attempted, and the revision is recorded in
   `FINDINGS_D` rather than quietly superseded.
3. **L2 fails, L5 fails, and P-E3 holds (L5 closes more than L2)** → both brakes are too weak to
   be the mechanism at any defensible strength: the level is a **TARGET-CONSTANT** problem.
   B-b and B-c are both refuted as first moves and step 3b becomes the **B-a scoping** — with the
   significance of the three target constants measured, because B-a overrides estimates and the
   mining transition the principal ruled to let park.
4. **L2 fails, L5 fails, and P-E3 is also refuted (the slack leg closes more than the rate leg)**
   → outcome 3's conclusion holds but the *ordering* evidence is against my reading; record that
   and leave the B-a/B-b choice for the principal.
5. **L0 fails P-E0, or a leg diverges and cannot be re-run** → VOID; report the failure, change
   nothing.

An outcome that is not on this list is reported as unforeseen, not fitted to one of these.

## Hard rules carried in

Production untouched. Nothing committed. One change at a time. `dynatol` pinned by
`twin_baseline`. Judged by the report token, never the exit code. `check_twin_claims.py` and
`check_provenance.py` re-run after the prose lands.
