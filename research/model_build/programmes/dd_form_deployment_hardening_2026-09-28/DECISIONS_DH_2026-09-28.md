<!-- model-sha1: 24eb6e0ba45dc3da2206a00c83f3dfb3bfcda803 | written 2026-09-28 on the record L163A (mod_sha1 24eb6e0ba45d) | register §1.-669 | rulings R131–R136, taken by the agent on the principal's instruction of 2026-09-28 ("implement the WORKFLOW_DEPLOYMENT_HARDENING.md in full ... if there is a decision to be made, you make it for me"), BEFORE any measurement they govern -->
# Decisions for the deployment-hardening programme (R131–R136)

**The rule for choosing.** Each decision picks among MODEL or INSTRUMENT options and is taken before the measurement it governs. None
changes a kill clause, a tolerance, a family cap or a verdict horizon; those stay the principal's own acts (memory
`feedback_delegation_cannot_rejudge_results`). Each is PROVISIONAL and reversible by a register entry.

| # | workflow id | Item | Decision | Why |
|---|---|---|---|---|
| **R131** | R-DH1 | The R102 calibration hold | **LIFT.** Delete `dd_twin/parity/rebase_calibration_HOLD.txt` and re-solve YUP/NADD/MUP and the legs-OFF pair on the record, under PREREG_DH1's STOPs. | R102's own scope was "while the linearisation programme runs"; §1.-668 finished that queue. A deployed forecast needs Check RC FRESH, and lifting makes the guard stricter (HELD → FRESH), not looser. |
| **R132** | R-DH2 | Default belief convention for conditional scenarios | **`partnered`** (the live residual's `belief_partner` fires 1:1 inside the inversion loop), with `naive` always available as a sensitivity. | The certified IRF arms fire the partner (`shock_defs.m`), so a partnered scenario is the object the model publishes; a naive one is an unpublished object. |
| **R133** | R-DH3 | Labour-hoarding design | **(a)** an hours-per-head margin θ_h in the employment target, θ_h estimated on ABS hours per employee and adopted iff \|t\| ≥ 1.96, else calibrated to a cited class value and disclosed. **Fallback if the row reverts: (c)** a published Okun correction factor. | L1b (§1.-594) measured that no existing parameter carries the over-response; the host speeds are R89-estimated and cannot be overridden; the intensive margin is the ECB-MC/FR-BDF design and is estimable on AU data. |
| **R134** | R-DH4 | Taylor-rule unemployment weight | **Re-estimate after DH3** conditional on the rule's significant ρ and π-weight; adopt iff \|t\| ≥ 1.96, else keep production's value and disclose. | F3 found it unidentified on the record with the old labour response; the regressor changes with DH3. No sourced class value exists locally (F3). |
| **R135** | R-DH5 | Household income object for the ToT channel | **(a)** add the real trading gain, built from the model's own export/import price levels (`AU_P_X_L`, `AU_P_M_L`) and volumes, to the household income base with an imposed household share; the consumption speeds are kept unless a conditional re-estimate is significant. **Fallback if it reverts: (c)** scope out with the disclosure line. | The income base is potential output by construction (P52), so a pure price gain cannot reach it; IG7e found the property-income tilt insignificant, so (b) is already measured negative. |
| **R136** | R-DH6 | Uncertainty bands | **(a)** both a residual block-bootstrap fan and a parameter fan (R89-estimated speeds only), token `DIAGNOSTIC -- NOT GATE EVIDENCE`. | The bootstrap is the forecast user's fan and is cheap on R0; the parameter fan reuses the C18 design; neither may be read as a wall. |

**Battery scale (the principal, same instruction: "use small scale batteries where feasible").** Every model-changing row is checked by
its per-row gates, the R0 diagnostic and the mini (`run_mini.sh`), and LANDS PROVISIONAL (R97). **One** fast battery
(`run_step_fast.sh`) scores the whole programme at DH7, and the rows that land are ledgered against it. A failure there is bisected
over the provisional rows. No per-phase battery is run unless a row's own gates cannot be read without one.
