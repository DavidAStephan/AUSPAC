# ⛔ CHECKPOINT B — the belief-layer design ratification for the STATE port (dd-twin stage 3)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (clean at session start) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-89. Session brief `research/sessions_archive/NEXT_SESSION_dd_twin_checkpoint_b.md` (the
§1.-83..88 delegation continued). **This memo is the deliverable and the session STOPS at
its STOP line** — no belief-layer build, no model edit, no estimation; the roadmap (stage
3) forbids any build before the ratification. No MATLAB was run: every number below is
cited to a report or research artefact already on file (`[stated]` unless marked), and the
battery tokens were re-verified by READING the tracked reports at session start —
`PF PHASE-2 PROBE: PASS` (`dd_twin/probes/pf_phase2_report.txt`), `PILOT GATE: ALL PASS`,
`PARITY 2: ALL WALLS PASS`, `PARITY 3: WALLS PASS`, `CUTOVER PACKAGE: ALL WALLS PASS`,
`PF PHASE-0: PASS`, `PF BLIP PROBE: MEASURED — M`, §6.2 `WALLS MISS — MEASURED,
ATTRIBUTED`, §6.3 `ALL WALLS PASS`, §6.5 `WALLS MISS — MEASURED, ATTRIBUTED` — all as
§1.-88 left them. Production untouched and authoritative; R6 holds — a PF path certifies
EXISTENCE only, never parity or uniqueness.

**Relation to the §1.-76 ratification (so this checkpoint is not double-counted).**
Checkpoint 1 (§1.-76, principal-directed 2026-08-20) ratified Design II for the **mint
machinery** — and step 5's own report bounds that ruling: *"Step 5 closes the DESIGN
question, not the STATE question"* (`dd_twin/blocks/step5_belief_layer_report.txt`).
Checkpoint B is the second, stage-3 gate the scoping doc and roadmap require: ratify the
design **as the carrier of the belief-layer STATE port** (§2 below — the actual build),
now with stage 1's measured price on file, plus one NEW scope question stage 1 surfaced
(§3). Three rulings are stacked at the STOP.

**Vintage discipline** (the §1.-88 trap note): the §6.2 miss table below is the
**trend-OFF §1.-86 vintage** (frozen in `research/model_build/dd_twin_port/dd_twin_trend_flip_2026-08-22/before/`);
the live trend-ON §1.-88 re-read moved every entry in the third decimal only (consumption
−0.1970 → −0.1974%, fwd/bwd ratio 0.3744 → 0.3793, misses still 0.63–0.97;
`dd_twin/parity/pf_monetary_irf_report.txt`). The step-5 evidence predates both baselines
(run stamp 2026-08-20) and is baseline-independent: mint units are never simulated. Each
number below says which vintage it is.

---

## §1 — The design choice

Production's belief layer: per-block **insulated gap-space belief VARs** (the 23-eq
`esat_consumption` class), frozen `h_pac_*` literals in the monolith, Tier-3 Leg A
guarding the splice. The native stack offers three constructs (scoping
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` §5):

### Design II — composite `pac_target_info` targets over `var_model` companions: **RECOMMENDED**

Target declared as a `kind dd` trend component + `kind ll` gap components over a
`var_model` companion carrying both; the host EC reads the composite TARGET VARIABLE
(the §1.-74 corrected form — the §1.-71 `pac_target_nonstationary` convention is wrong
and multiplied monetary transmission ~8× when restored).

**Evidence, all on file:**

* **Bit-level reproduction of production's forward transmission on production's OWN
  companions** (`dd_twin/blocks/step5_belief_layer_report.txt`, §1.-76): all six
  production PAC blocks — five Design II composites + mining as the simple-target
  control — reproduce their frozen `h_pac_*` literals bijectively, worst |diff|
  4.163e-17…6.939e-17. Mining is what keeps the per-block precondition from being
  decorative: `sigma_ibm = 0` reads DEAD and comes out SIMPLE `kind dl`, one of six the
  other way (§1.-72's per-block ruling: Design II only where the production target
  genuinely carries gap content).
* **The mint is invariant to the host's EC expression** (step 5, measured): the §1.-71
  and §1.-74 host forms both reproduce the literals bit-for-bit — so the §1.-74 defect
  was a simulation defect only, and the expectation machinery itself has no seam.
* **Growth neutrality is companion-independent** (`design2_mint.m` LEG 5 / WALL D,
  measured on the six real companions): perturb a companion coefficient and the h-vector
  MOVES while the GN scalar stays bit-identical.
* **The machinery is live in the twin, not just minted**: consumption, `ib_nm`, `ih`,
  `pQ_nm` run composite targets through cherrypick + aggregate today, and the full
  battery on top of them reads green-or-attributed (§1.-88).
* **The insulation argument**: a `var_model` auxiliary is a *declared block*, not the
  realized live laws — which is exactly what "insulated" means in production today. It
  survives by construction under Design II; stage 3 asserts it anyway, per block.

**Cost / residual risk**: the open items are exactly §2's state questions — the
I(1)-state idiom in a `var_model` companion (the old R0 blow-up class) and the
grown-companion estimation. Known preprocessor traps are documented with reproducers in
`dd_twin/README.md` (the two-`diff(log())` abort, the `kind` declaration rules, the
`pac.print` crash). Post-cutover, Design II is what lets Tier-3 Leg A and the
frozen-literal drift class RETIRE (scoping §6): `pac.update.expectation` runs at build
time, so the splice Leg A guards stops existing.

### Design I — family-literal (gap-blind expectation + host-side gap regressors): NOT recommended

`trend_component_model` target, cyclical transmission only via host regressors — what
ECB-BASE actually is. **Measured cost**: the gap-blind dd mint carries h = 0.9181 on
`c_star(-1)` and ZERO elsewhere (§1.-69 leg B), i.e. it drops the frozen vector's entire
transmission content (`i_gap` −0.00202, `yh_ratio_hat` +0.1130, `tau_PAYG` −0.0372 —
§1.-69's reconciliation ruling, measured 2026-06-21; the same bracketing is why the
2026-06-21 GN-upgrade comparison, `research/comparators/ECBMC_vs_AUSPAC_GN_UPGRADE_COMPARISON_2026-06-21.md`
§3, kept the multivariate expectation — a gap-blind 2-state forecast moves AWAY from
ECB-MC, not toward it). It **mutes the forward monetary channel**, would move the
certified IRFs, and fails parity as scoped. Only viable if the parity doctrine is
renegotiated. Nothing measured since 2026-06-21 weakens this; stage 1 strengthened it
(the §6.2 misses are already attributed to *too little* gap content in the expectation,
and Design I removes what remains).

### Design III — hand-rolled carryover of frozen twin h-vectors: the fallback

Freeze twin h-vectors offline exactly as production does today. Zero design risk, zero
shareability gain, and it **keeps the frozen-literal drift class that Tier-3 Leg A exists
to police** — cancelling one of the migration's stated wins (the scoping §6 retirement of
Leg A). Retain as the fallback if the §2 consumption pilot trips its kill criteria.

**Recommendation: ratify Design II** as the carrier of the state port, with Design III as
the recorded fallback and Design I rejected.

---

## §2 — The STATE-port scope the ratification unlocks (stage 3's actual work)

**The priced case, measured at stage 1** (this is what the port buys):

* Twin-PF consumption is **37.4% of certified R1** with every sign, `fx_ok`, and the
  E2/E3 decomposition correct — all eight §6.2 magnitude legs miss at 0.63–0.97 relative
  (trend-OFF §1.-86 vintage, `before/pf_monetary_irf_report.txt`; trend-ON third-decimal
  only). The twin's fwd/bwd consumption ratio is 0.3793 against ll's R1/R0 = 0.7239: the
  forward regime damps more than production's because what the m=1 recursion endogenizes
  is bounded by what the composite target carries, and the belief-layer states are not
  in it.
* **`yh_ratio_hat` alone is 54.6% of production's consumption expectation and has no twin
  state** (§1.-72, `research/model_build/dd_twin_port/dd_twin_consumption_p2_2026-08-20/STEPS_2_3_PARITY_AND_MINING.md`,
  unchanged since). The twin's estimable blocks run 2–4-state reduced companions on
  bridge data against production's 21–25-member gap-space companions (step-5 table);
  §1.-72 also measured the belief/realized persistence wedge (perceived AR(1) 0.5099 vs
  realized 0.6626).

**Scope to ratify** (so the ruling covers the build, not just the construct):

1. **Grow-vs-justify, per block, measured.** For each PAC block in turn: grow the twin
   companion toward production's gap-space state set, or record a justified reduced
   companion — a per-block recorded decision with its parity exercise, never drift.
   Partial adoption is legitimate (the `c_hat` wealth/income seam legs may stay outside
   the declared target) but must be recorded the same way.
2. **The I(1)-state idiom is piloted FIRST, on consumption, with Phase-0-style kill
   criteria.** How a trending state enters a `var_model` companion is exactly where the
   old R0 belief-VAR blow-up on trending states lives (scoping §5(iii)); the
   `{c_star, c_bel}` cointegrated-pair idiom from the dd mint is the candidate answer.
   No rollout before the pilot's verdict; Design III is the fallback if it kills.
3. **Rollout in the scoping §4 order**, each block with its parity exercise re-run, the
   insulation property asserted per block, and the belief companions estimated by the
   ESAT-BVAR custom two-step (scoping §7 — unchanged, minus the frozen-literal
   transplant).
4. **Exit criterion** (roadmap stage 3, verbatim): every live PAC host's expectation runs
   on a declared in-model companion (or a recorded per-block exception), parity exercises
   re-run, and the full-monetary-IRF-per-regime exhibit (scoping §4 row 6) green or
   disclosed.

**Recommendation: ratify this scope as written.** The one open judgment inside it — how
far to grow each companion — is deliberately left to per-block measurement rather than
ruled globally here, because §1.-72's attribution is block-specific and a blanket
23-state mandate would impose states some blocks demonstrably do not load (the mining
lesson, and the Check-J failure mode of wiring channels at invented weights).

---

## §3 — NEW SCOPE QUESTION: do the NON-PAC expectation channels join the port?

**Evidence (§1.-86, measured; `dd_twin/parity/pf_e2_e3_report.txt`):** under dated
monetary shocks the twin-PF 10y and `s_gap` impact responses are **exactly 0 for every
k > 1**, while production's R1 10y impact declines 0.2755 → 0.1478 with k. Cause by
construction: `build_joint_mce` transforms the TEN PAC HOSTS only — the financial block's
EH sum and the FX law still run the perceived AR companion under PF. Related, same
vintage: the 10y is the one §6.2 leg that lands ABOVE certified (+0.5149 vs +0.2753 pp
ann @Q1, trend-OFF §1.-86) — the twin's non-PAC forward machinery is not
production-shaped in either direction.

**Option (a) — extend the MCE transform to the financial/FX PV objects.** The forward
channels then anticipate dated shocks, as production's forward regimes do; part of the
§1.-79 weak-rate-channels debt is addressed where it lives. **Cost**: the transform
surface grows beyond the PAC parse — `build_joint_mce` rewrites hosts recognized by
shape, and the EH sum / FX law are different shapes needing their own rewrite and their
own phase-0-style feasibility probe with kill criteria; scope grows in the one place the
migration has repeatedly found hard (the §1.-80/-81 PF harness lessons all live here).

**Option (b) — keep the perceived-AR channels under PF as a DELIBERATE belief/realized
wedge.** Production's own insulated-belief design read one way: the belief companion is
never the realized law. **Cost**: dated-shock exhibits stay non-anticipating in the term
structure and FX forever — a standing disclosure on every E3-class exhibit, and a
permanent structural gap against production's forward regimes (production R1 DOES
anticipate; the wedge reading is a defensible design stance, not a parity fact).

**Recommendation: (a), staged and gated — not built now.** Rule the *intent* to extend
the transform, executed as its own phase-0-style probe at the financial/FX step of the
§4 rollout (row 4), with kill criteria pre-registered; option (b) is the recorded interim
state until that probe passes, with the non-anticipation disclosure carried on every
dated-shock exhibit meanwhile. If the probe kills, (b) becomes the recorded permanent
stance. Either way the finding stays tied to the §1.-79 weak-rate-channels debt in the
stage-5 pay-vs-disclose memo.

---

## ⛔ STOP — rulings requested (recorded below once the principal answers; §1.-87 pattern)

* **R-B1 (design)**: Design II ratified as the carrier of the belief-layer state port?
  (Recommended: YES; III fallback; I rejected.)
* **R-B2 (state-port scope)**: the §2 scope — per-block grow-vs-justify, consumption
  I(1)-idiom pilot first with kill criteria, §4-order rollout, stage-3 exit criterion —
  ratified as written? (Recommended: YES.)
* **R-B3 (non-PAC channels)**: extend the MCE transform to the financial/FX expectation
  channels — (a) staged-and-gated, or (b) deliberate wedge? (Recommended: (a) staged,
  (b) interim.)

No build starts in this session regardless of when the ruling arrives — the build is its
own measured pass (the checkpoint-A/§1.-88 pattern).

---

## RULING (recorded after the STOP; principal-directed 2026-08-22 — "implement your recommendations then work on next steps")

* **R-B1: RATIFIED AS RECOMMENDED.** Design II is the carrier of the belief-layer state
  port; Design III is the recorded fallback if the consumption pilot kills; Design I is
  rejected.
* **R-B2: RATIFIED AS WRITTEN.** Per-block grow-vs-justify with recorded decisions; the
  consumption I(1)-state-idiom pilot runs FIRST with Phase-0-style kill criteria
  pre-registered before any run; rollout in the scoping §4 order; the roadmap stage-3
  exit criterion governs. No blanket state mandate.
* **R-B3: OPTION (a) STAGED AND GATED.** The intent to extend the MCE transform to the
  financial/FX expectation channels is ruled; execution waits for its own
  phase-0-style probe at the §4 financial/FX rollout step, kill criteria pre-registered.
  Option (b) — the perceived-AR belief/realized wedge — is the recorded interim state,
  with the non-anticipation disclosure carried on every dated-shock exhibit until the
  probe passes. The finding stays tied to the §1.-79 weak-rate-channels debt in the
  stage-5 memo either way.

Execution begins with the consumption I(1)-idiom pilot as its own measured pass
(`research/model_build/dd_twin_port/dd_twin_state_port_2026-08-22/`), per the checkpoint-A/§1.-88 pattern.
