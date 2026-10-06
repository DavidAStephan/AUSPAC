# DECISION RULE P41 — closing criterion 1: a MEASURED attribution for the 25 unattributed legs

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Successor to `DECISION_RULE_P40`, which is **not
edited** — every correction to it is recorded here, which is what non-negotiable 6 requires.

---

## §0 ⛔ WHAT P40 GOT WRONG, RECORDED IN ITS SUCCESSOR RATHER THAN IN THE RULE IT BROKE

Four items. Three are defects in **my own** instrument, found by its own run.

1. ⭑⭑ **P-G IS REFUTED, AND BY A FACTOR OF TWO.** I predicted **2 to 12** `UNATTRIBUTED — NEW
   FINDING` legs and said I held the band loosely. The measured count is **25**. The band was not
   merely wrong, it was wrong in the direction that matters: I had assumed the frozen registry
   covered more of the battery than it does. **What it actually covers is the four parity-1 PAC
   hosts and the object mismatches** — and the battery's other legs (GDP, exports, imports,
   unemployment, the policy rate) **have never had a phase attribution measured by anyone**,
   because parity 1 does not carry them. That is the finding, and this rule exists to close it.
2. ⚠⚠ **P40's C3 NEGLIGIBILITY THRESHOLD IS NOT UNIT-INVARIANT, AND IT SPLIT ONE OBJECT IN TWO.**
   Under `eps_wdr`, `policy_rate_qtr_pp` (certified `+0.0063`) fell **below** the `0.01` line and
   was ruled CERT-NEGLIGIBLE with no sign flag, while `policy_rate_ann_pp` — **the same series
   multiplied by four** (`+0.0252`) — fell **above** it and was tested. One object, two verdicts,
   decided by an annualisation bridge. The threshold is defensible in economic units but it is
   **not invariant to the unit a column is published in**, and P40 did not say so. ⛔ **NOT FIXED
   HERE EITHER** — changing a pre-registered criterion after seeing which legs it caught is
   exactly what non-negotiable 6 forbids. It is **DISCLOSED**, and the successor to *this* rule
   may adopt a per-object (rather than per-column) criterion with that history recorded.
3. ⚠ **P40's ESCALATION LEDGER DOES NOT DISTINGUISH ARMS.** `eps_ustar / cpi_inflation_qtr_pp`
   appears **twice** in the escalated list — once for ARM A and once for ARM B — with nothing in
   the line to tell them apart. A ledger whose rows are not uniquely identified is a ledger you
   cannot act on. Fixed **in the report's labelling only** (a presentational change that moves no
   verdict), and recorded here.
4. ⚠ **THE SHOCK-LEVEL ATTRIBUTION IS REPRINTED UNDER EVERY LEG.** `eps_ustar`'s D1 paragraph
   appears thirteen times. The content is right; the report is ~900 lines and a large fraction of
   it is one paragraph. Presentational, fixed, no verdict moves.

**AND WHAT P40 GOT RIGHT, SCORED VERBATIM** (full scoring in `FINDINGS_P40.md`): **P-B**, **P-C**
(exactly `0.000e+00`), **P-D**, **P-E** hold; **P-A** holds on 3 of 4 with one leg reclassified by
C3 rather than failing; **P-F** — the open one — is **ANSWERED: the sign PASSES** (`eps_ustar`
GDP `+0.954 @Q71` against a certified `+0.612 @Q12`).

## §1 WHAT THIS PASS BUILDS

`dd_twin/parity/phase_attribution.m` (+ `run_phase_attribution.m`), writing
`dd_twin/parity/phase_attribution_report.txt` — again a **NEW** report, writing nothing in the
sealed record and re-running no battery item.

Plus a small refactor of P40's own three shock helpers into shared functions
(`shock_defs.m`, `shock_run_arm.m`, `shock_base_of.m`) so the two instruments cannot drift apart
on the shock table. ⚠ **That refactor must be a bit-for-bit no-op for `shock_battery_report.txt`
except its run stamp** — verified below, and it is **K4** if it is not.

## §2 THE METHOD — §1.-125's DEVICE, AND ITS OWN WARNING

§1.-125 attributed a phase miss by asking whether the lateness lived **upstream** (in the target's
own components) or **in the host's estimated speed**, and it classified by a **DERIVED reference
closure**, never a typed one. The README carries the warning in its own words:

> ⚠ **AND WHEN YOU CLASSIFY, DERIVE — DO NOT TYPE.** PASS 31 hand-typed those `[ENDOG]` flags and
> got two wrong. A typed classification **inside an instrument** is this repo's dominant failure
> mode wearing a lab coat.

So every classification here is computed from the simulated paths and the compiled equations.
**Nothing is typed.** The 25 legs fall into exactly three equation shapes, and each shape has an
EXACT decomposition available from paths already simulated — **no re-solve, no perturbed
parameter, no model change**:

* **SHAPE 1 — the demand identity.** `AU_YER = C + IB_M + IB_NM + IH + X - M + G + REST + res`
  (`consumption_joint.mod:855`). `dAU_YER(t)` decomposes into component LEVEL differences that
  sum **exactly**. Covers every `gdp_pct` leg.
* **SHAPE 2 — a linear filter over one or two states.**
  `AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP` (`:846`) and
  `AU_I_GAP = au_taylor_rho*AU_I_GAP(-1) + au_taylor_pi_r*AU_PI_GAP(-1) + au_taylor_u_r*AU_U_GAP(-1)`
  (`:666`). Both decompose exactly into their own terms. Covers every unemployment and
  policy-rate leg.
* **SHAPE 3 — a PAC host over a composite target.** `AU_X` / `AU_M` / `AU_IH`, each with its
  target (`AU_X_TARGET = AU_X_O + gamma_x_w*AU_S_GAP`, `:792`;
  `AU_M_TARGET = AU_M_O + gamma_m_w*AU_S_GAP + chi_m_cyc_w*AU_Y_GAP`, `:810`;
  `AU_IH_TARGET = AU_IH_O + a_ih_uc_w*AU_I_GAP + a_ih_hd_w*AU_HD_GAP`, `:723`). The target
  decomposes exactly into its components; the **target-to-host peak lag** is then the host's own
  estimated speed. This is §1.-125's device verbatim. Covers exports, imports and dwelling.

## §3 THE CLASSIFICATION, AND THE FAILURE OUTCOME THAT MAKES IT NON-VACUOUS

Per leg, one of:

* **(I) IDENTITY-INHERITED** — SHAPE 1 or 2, and **one contributor accounts for ≥ 50 % of the
  response at the twin's peak quarter**. The attribution is that contributor **and its own
  already-ruled verdict**, named.
* **(H) HOST — UPSTREAM** — SHAPE 3, and the **target** also peaks later than the certified host
  quarter. The lateness is in the target's components, not the host's speed; the dominant
  component is named.
* **(H) HOST — SPEED** — SHAPE 3, and the target peaks **at or before** the certified quarter
  while the host peaks after. The lateness is the host's own EC/AR speed, reported with both.
* **(S) SIGN, LOCALISED** — a TIER-1 miss where one target component carries **≥ 50 %** of the
  target response at the twin's peak **and the opposite sign to certified**.
* ⛔ **(M) MULTI-SOURCE — STILL NOT LOCALISED** — no contributor reaches 50 %. The **full share
  table is printed** and the leg is **NOT claimed as attributed**.

⭑ **(M) IS WHY THIS INSTRUMENT IS NOT A RUBBER STAMP.** A classifier that cannot return "I did not
localise it" attributes everything and measures nothing — the §1.-56 lesson (*a control that does
not visibly FAIL proves nothing*) applied to an attribution device. The 50 % bar is **fixed here,
before the run**, and is not moved afterwards.

## §4 THE PREDICTIONS

| # | prediction | band |
|---|---|---|
| **P41-A** | **THE SELF-ASSERT.** The SHAPE-1 and SHAPE-2 decompositions reproduce their own left-hand sides to machine precision. ⭑ **This CANNOT fail unless the instrument is broken** (§1.-131: *"a baseline draw that reproduces a shipped number cannot fail — so if it fails, the instrument is broken, not the model"*), so it is coded as an **`assert`, not an observation.** | rel. residual < 1e-8 |
| **P41-B** | `eps_c` GDP: the twin's Q1 peak is **consumption-dominated** — `dC/dYER >= 0.5` at Q1 — so GDP's phase is (I) INHERITED from consumption, whose §1.-125 verdict is **(C) UNREACHABLE**. | share ≥ 0.5 |
| **P41-C** | `eps_s` dwelling **SIGN**: localised to `a_ih_uc_w*AU_I_GAP`. An appreciation contracts demand, the twin's Taylor rule **EASES**, and the twin's dwelling block has **no house-price leg to oppose it** (§1.-96) — so the rate component should be ≥ 50 % of `dAU_IH_TARGET` at the twin's peak and **positive**. | ≥ 0.5, positive |
| **P41-D** ⭑ | **OPEN — I DO NOT KNOW.** How many of the 25 come back **(M) MULTI-SOURCE**. I predict **0 to 6** and hold it loosely — ⚠ and I am on record having just blown a band of exactly this kind (P-G, §0.1), which is a reason to state it, not to omit it. |
| **P41-E** | Every unemployment leg is **(I)** with `AU_Y_GAP` as the dominant contributor, at share **≈ 1** — the Okun equation has exactly one non-autoregressive driver. | share ≥ 0.9 |

## §5 THE KILL CLAUSES

* **K1** — any of the eleven battery tokens moves, or Check W reports drift. **S-1: revert, record, stop.**
* **K2** — **P41-A's assert fires.** The instrument is broken; **no result from it may be reported
  as a model fact.** Fix the instrument, re-run, and record that the first version was wrong.
* **K3** — I find myself wanting to move the **50 % bar**, or to add a fourth "nearly localised"
  class, after seeing the shares. That is P40's K6 in a new place. **Forbidden.** (M) is a result.
* **K4** — the §1 refactor changes any number in `shock_battery_report.txt`. It is meant to be a
  pure no-op; if it is not, **revert it and duplicate the shock table instead**, disclosing the
  duplication as a drift hazard.
* **K5** — any edit to `twin_baseline.m`, a block, or a shipped `.mod`. **Stop** (P40 K5).
* **K6** — the same stage fails twice with different approaches. **S-4.**

## §6 DONE, FOR THIS RULE

1. All 25 legs classified **(I)/(H)/(S)/(M)**, each from a computed decomposition.
2. The (M) count reported honestly, whatever it is; **criterion 1 is met when every leg carries a
   MEASURED classification**, which an (M) is — *"I decomposed it and no single source dominates"*
   is a measurement, and an unexamined leg is not.
3. P40's four corrections recorded (§0 — done, above, before the run).
4. Tokens and guards unchanged. Nothing committed. Production untouched.
