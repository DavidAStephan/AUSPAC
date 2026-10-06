# S9 SCOPING — THE RE-ESTIMATION PROGRAMME (design memo; NO model change)

<!-- T12 of the overnight ladder (§1.-235). The charter's second half: "recreate
     production first, then we re-estimate as we go." Production is recreated to its
     achievable ceiling (the provisional declaration, §1.-234); this memo is the packet
     for the principal to OPEN S9 — opening it remains the principal's, per the workflow.
     repo-head at writing: 9fbf7f3b + the T4 session | mod_sha1 53eca10626e7 -->

## §1 THE INVENTORY — what today's twin actually carries (from the block reports, [stated])

**Class A — PORTED production speeds/laws, with the NATIVE AU estimate already printed
beside them as a comparator** (fidelity-first, §1.-136; the re-estimation "what would
change" is thus already measured, block by block):
| block | ported (production) | native AU comparator on record | ratio |
|---|---|---|---|
| dwelling (P61) | `au_ecm_pac_ih` = 0.5397 | 0.0693 | **7.8×** |
| mining (P63) | `au_ecm_pac_mining` = 0.1269 | 0.0135 | **9.4×** |
| fiscal (P66) | `au_ecm_pac_g` = 0.05, `au_g_pac_L1` = 0.85 | −0.0042, −0.1312 | sign-different |
| employment (P60), business-inv (P62), policy (P54: `lambda_i`/`alpha_i_live`/`beta_u`), financial (P65 s_gap law), consumption (P48/§1.-136: companion + speeds from the ll model) | production's literals throughout | native fits printed per report | various |
- The belief layer: the six Design-II companions are MINTED from production's compiled
  model (2-4-state reduced fits of its 23-24-state VARs) — not estimated on AU data at all.

**Class B — estimated on the twin's own data** (`dyn_ols` in-block): the trade ECM
short-run legs, parts of prices/wages' short-run dynamics, various satellite AR's.
`supply.m` estimates NOTHING (its report says so) — the supply block is identities +
ported constants.

**Class C — calibrated, disclosed**: `au_s_uip` = 0.34 (financial, the report's ⛔ NOT
PORTED — CALIBRATED entry); the transmission normalisation constants pinned to companion
moments (the §1.-107/pinning doctrine).

## §2 WHAT THE RULINGS DEFERRED TO S9 (each becomes an estimation question here)

1. **The park/closure design** (§1.-232 option A accepted the park; R2's options (b)
   generational-speed and (c) capital-anchor were REOPENED AS DESIGN at §1.-226(3)) —
   in S9 these are specifications to be ESTIMATED, not calibrated: does AU data want a
   demand→potential error-correction the twin/production hard-zero (`theta_dem`)? ⚠ The
   estimation would have to confront §1.-226's measured slope (closure at t½ 30-80q needs
   c ≈ 0.44 against estimated host speeds ~0.1) — an estimate near zero would CONFIRM the
   park; a material estimate would be the first evidence against production's zero.
2. **The DIRECTION cause's channel strengths** (§1.-231): `au_pq_uck_sr`/`au_pq_ulc_sr`
   are estimates; re-estimation on AU data (with the identity-Okun slack now in the
   information set) could move the impact cost hump — but the ruled cause says the PF
   trough needs belief content no re-estimation of the price law supplies. Expectation:
   modest. Do it to have the AU-data answer on record, not to fix the leg.
3. **The G24 beta_ct debt** (§1.-232/Check X): production's 0.2735 is UNPORTABLE until
   the pv_yh collapse is replaced (STAGE 8a). ⭐ **T4's repair is the enabling work**: the
   fiscal de-drift bias that would have injected ≈ +0.16 into the consumption target via
   beta_ct is repaired this session — the re-land's worst landmine is cleared. Order:
   STAGE 8a port → beta_ct re-land (retry the §1.-232-recorded probe set) → only then any
   re-estimation of the consumption tilts.
4. **The classifier-menu design** (§1.-231/T3): not an estimation item — stays the
   recorded NOT-TAKEN packet; listed here so S9 doesn't re-derive it.

## §3 WHAT S10 DID AND DID NOT DO TO EXISTING ESTIMATES (the sleeper, stated precisely)

The S1/S2/S10/T4 rate-series repairs are **projection-only**: history is bit-identical
(seam-asserted), so **every existing estimate remains sample-valid** — no estimator ever
saw the repaired projection. What changed is the SIMULATION environment the estimated and
ported speeds operate in (the de-drifted gap is a different-behaving DRIVER in
counterfactuals, not a different REGRESSOR in the sample). Consequence for S9: re-run
estimations only where the SPECIFICATION changes (e.g. a new closure term), not because
of the seam repairs. ⚠ The overnight driver's T12 bullet overstated this as "estimates
now on a different-behaving driver" — corrected here; the record beats the driver.

## §4 THE PROGRAMME — staged, each stage one session, the battery as harness

| stage | object | method | acceptance |
|---|---|---|---|
| R1 | **The speed gap, adjudicated block-by-block**: for each Class-A host, decide KEEP-PORTED vs RE-ESTIMATE on the native comparator already on record + an out-of-band IRF read | no estimation yet — a decision table with the native/ported IRF pair per host (the per-leg pilot switch machinery from §1.-232's G24 entry is the instrument) | the table; the principal picks the set to re-estimate |
| R2 | Re-estimate the picked speeds (coefficient policy: impose theory targets, ESTIMATE speeds, calibrate only unidentified — disclose) | `dyn_ols`/NLS in-block, the estimator not the equation (the M5 lesson); h_pac/companion re-mints where EC speeds move (Tier-2 recipe) | full battery green; walls hold; every leg move predicted or adjudicated; comparator bands = disclosure only |
| R3 | The closure question (§2.1) as estimation | a pre-registered nest: production's zero vs a free theta_dem-class term, on history | the estimate + its s.e. decide; a zero CONFIRMS the park ruling with data |
| R4 | STAGE 8a pv_yh replacement → beta_ct re-land (§2.3) | the porting programme's own gates | Check X's G24 row PAID |
| R5 | The belief companions re-fit on AU data (the 2-4-state fits' loadings re-estimated against twin history rather than production's VAR) | the Design-II mint machinery with AU-data targets; Check B is the harness | MEAN(LIVE) fidelity re-measured; a WORSE fit is a finding, not a failure |

**Data constraints carried**: the NM deflator DATA blocker (one named ABS table) caps
what any price-side re-estimation can see; the manual panel ends 2026Q1; builders read
raw, estimators read `get_series` (the standing doctrine).

## §5 WHAT OPENING S9 COSTS
Nothing until R2: R1 is measurement on machinery that exists. The principal's opening
word can therefore be cheap: "run R1" produces the decision table with no model change.

---

## §6 STATUS — S9 IS OPEN; R1 IS DONE (added 2026-08-31, register §1.-237)

The principal opened S9 in the session-launch message of 2026-08-31 (*"S9 is OPEN — run R1
(the re-estimation decision table) first, before T9"*). **R1 is delivered** and its output
supersedes §4's R1 row as the live description of that stage:

- the table: `research/model_build/dd_twin_port/s9_2026-08-31/FINDINGS_S9_R1_DECISION_TABLE.md`
- its pre-registration (verdict rule fixed before the runs):
  `research/model_build/dd_twin_port/s9_2026-08-31/PREREG_S9_R1_SPEED_ADJUDICATION.md`
- the evidence: `R1_probe_matrix.txt`, `probes/` (eight runs), and the instrument
  `dd_twin/r1_native.m` (default-off, twice asserted inert by full battery)

**Two things in R1's result change this memo's own §4 plan and are recorded here so the
next session does not re-derive them:**

1. ⛔ **R2 cannot start on the PAC hosts.** `pac.estimate.nls` returns no standard errors,
   so four of the seven Class-A hosts — `dwelling`, `mining`, `employment`,
   `business_inv`, i.e. **every adjustment-cost speed in the model** — have no
   significance evidence at all, and both governing doctrines are tests on significance.
   **R2 needs a prior step: an inference method for NLS-estimated PAC host speeds**
   (numerical Hessian at the optimum, or a bootstrap through `pac.estimate.nls`).
2. ⭐ **The one row R1 recommends is narrower than a block.** Not "re-estimate policy" —
   the Taylor rule's three speeds decompose, and only the **inflation leg** is a live
   question (native α 1.216 vs ported 0.3001, reduced-form t = +3.03; smoothing is 0.7 %
   apart and the native slack response is insignificant at t = −1.02).

§2's deferred questions are unchanged, except that §2.3's ordering now has R1's evidence
behind it and §4's R3 (the closure question) is untouched by this stage.
