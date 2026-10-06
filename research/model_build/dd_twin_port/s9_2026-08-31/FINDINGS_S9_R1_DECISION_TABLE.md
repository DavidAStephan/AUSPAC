# S9 STAGE R1 — THE SPEED-GAP DECISION TABLE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->
<!-- ⚠ the stamp above is PRODUCTION's (dynare/au_pac.mod, via model_facts.py --stamp), which is
     what Check G reads. The TWIN this document is about carries mod_sha1 4b72c8e435eb — both are
     recorded because a dd-twin document cites production values and twin values side by side. -->

<!-- The deliverable the principal asked for: "S9 is OPEN — run R1 (the re-estimation
     decision table) first, before T9." (2026-08-31). Pre-registration, with its
     adjudication rule fixed before any probe ran:
     research/model_build/dd_twin_port/s9_2026-08-31/PREREG_S9_R1_SPEED_ADJUDICATION.md
     Evidence: research/model_build/dd_twin_port/s9_2026-08-31/R1_probe_matrix.txt (generated, every number READ
     from a report) and probes/ (the eight runs' JSON + archived reports).
     repo-head at writing: 5039ad8d + this stage | twin: endo 317 (aux 65) | exo 112 |
     param 680 | mod_sha1 4b72c8e435eb | REGIME=0 -->

## §0 WHAT R1 DID, IN ONE PARAGRAPH

Every Class-A host in the twin fits its own AU speeds and is then overwritten by
production's literal one line later, so the AU answer already exists inside every pilot
run and is thrown away. R1 built a documented, default-off probe switch
(`dd_twin/r1_native.m`, `AUSPAC_R1_NATIVE`) that declines that overwrite for ONE named
host, and ran **eight pilots**: the shipped baseline plus one per Class-A host.
**0 aborts in all eight.** Nothing landed: the tree ends the stage on the default path,
re-validated by a second full battery. The table below is the output; the principal picks
the re-estimation set, which R1 does not.

## §1 THE CONTROLS — THE INSTRUMENT IS INERT AND IT BITES

| control | expectation | result |
|---|---|---|
| **C-R1a** default path unchanged | must PASS | **PASS.** `diff_legs` vs the pre-edit snapshot: *136 legs before, 136 after — no leg changed, verdict, peak quarter or value. IDENTICAL.* The R1A pilot log is **byte-identical to T4A's** modulo timestamps (0 diff lines); the whole tracked-report diff after the battery is run stamps plus one wall-clock line (`converged = true wall = 6.0 s → 9.2 s`). Sweep 13 PASS + A GREEN + W PASS, X = 1 (`beta_ct`), Z = 33, TOTALGAP 99/99, INSIDE 12/12, the triple **0.0005 / 0.0072 / 0.0066**, all three walls pass |
| **C-R1b** the switch reaches the executed code | must **FIRE** | **FIRED.** Under `AUSPAC_R1_NATIVE=dwelling` the block reports `au_ecm_pac_ih = +0.0693158978` (not `+0.5397`), `au_ih_pac_L1 = +0.2454794898`, `au_ih_dy = +0.4220051771`, and **`PORT LANDED : false`** with the probe banner. The live values equal the NATIVE FIT block's own numbers to the last printed digit |
| **C-R1c** the probe is confined to its host | must PASS | **PASS in all seven probes.** Exactly one `PORT LANDED : false` per run, always the named host; the other six read `true` |

⭐ **The switch is also deterministic across runs**: the `dwelling` probe was run twice
and reproduced every leg peak to the digit (`-1.127366 @Q9` both times).

## §2 THE TABLE

Verdicts follow the rule fixed in **PREREG §9 before any probe ran**: **KEEP-PORTED
(ruled)** where §1.-136 answers it and nothing in the native fit reopens it;
**RE-ESTIMATE CANDIDATE** where the native fit is admissible, the probe runs, it
materially moves the twin, and the evidence to weigh it exists; **BLOCKED** where the
native fit is inadmissible, the probe breaks something, or the evidence needed does not
exist today.

| host | native → ported | signif. | what the probe did | verdict |
|---|---|---|---|---|
| **`policy`** | ρ 0.9641→0.9576; α **1.216→0.3001** (4.05×); β_u 0.318→0.644 | ⭐ **YES** — ρ t = 50.2, π-leg **t = 3.03**, slack leg t = −1.02 (insignificant) | Only run in the set to **PASS a TIER 2 phase wall — P5q, business-investment peak Q11 = certified Q11**. In the shipped configuration all four phase walls read false, and the report's own text records that phase is exact on NEITHER investment leg (§1.-120 §0). Costs magnitude everywhere: business inv 176→200 % of certified, consumption 179→202 %, term structure 233→257 %; FX improves 9.7→11.2 %. All long-run walls and horizons unmoved | ⭐ **RE-ESTIMATE CANDIDATE — and the strongest row in the table**, but only on the **inflation leg** (§3.1) |
| **`financial`** | ρ_s 0.775→0.942 | **NO S.E. ON RECORD** for the native ρ_s | FX peak −0.127 @Q7 → **−0.276 @Q16**; the exchange-rate leg goes 9.7 % → **20.9 %** of certified — the single biggest fidelity *improvement* on that leg the twin has recorded — while its phase moves from Q7 to Q16 against a certified Q8. Everything else ≈ unmoved. All walls hold | **RE-ESTIMATE CANDIDATE (conditional)** — genuinely open, but see §3.2: the joint partner `au_s_uip` is Class-C calibrated and unidentified, so the pair cannot be re-estimated together today |
| **`business_inv`** | b0 0.096→0.0248; b1 0.33→−0.174; **accelerator 1.1835→0.0458 (26×)** | **NO S.E.** (NLS) | The most spectacular row and the most misleading: business investment goes 176 % → **91.3 %** of certified. But its **phase collapses, Q10 → Q23** against a certified Q11, and consumption 179→138 %, unemployment 50→32 %. **The magnitude "match" is bought by deleting the channel that carries the response**: `monetary_irf_report` states the demand accelerator carries ≈ 87 % of `AU_IB_NM`'s peak, and the native fit cuts it 26-fold | **BLOCKED** — §3.3. A right answer for a wrong reason, and no s.e. to weigh it |
| **`mining`** | b0 0.1269→0.0135 (9.4×); b1 0.0742→0.283; pcom 0.0986→0.0323 | **NO S.E.** (NLS) | Almost invisible on PARITY 1 (business inv 176→172.5 %). But on **PARITY 2, its own exercise, it is decisive**: the parking horizon the mining EC needs goes **Q217 → Q866**, past the solver's T_valid of 520, and **WALLS T2 and T3 go UNAVAILABLE** — the twin's long-run terms-of-trade test can no longer be evaluated at all | **BLOCKED** — an EC speed whose half-life exceeds the model's own solvable horizon cannot be adjudicated, and no s.e. exists to argue for it |
| **`employment`** | b0 0.5034→0.0467 (10.8×); b1 0.2391→0.159; dy 0.377→0 | **NO S.E.** (NLS) | ⛔ **The worst row.** The employment peak leaves the window (Q8 → **Q56**), prices peak Q14 → **Q59**, u_gap peak Q7 → **Q55**; T_valid 520 → 400. And on **PARITY 3 it flips a sign the ported speed gets right**: the unemployment response to a 1 pp government spending increase goes **−0.352 pp @Q5 → +0.993 pp @Q20** — a spending increase *raising* unemployment, which the generator itself flags as wrong against the certificate | **BLOCKED** |
| **`fiscal`** | b0 **−0.0042**→+0.05 (**sign-different**); ρ −0.131→+0.85 | ⭐ **MEASURED THIS STAGE, and it settles the row: NEITHER coefficient is significant** — b0 t = **−0.31**, ρ t = **−1.48**, **R² = 0.0034** on n = 123 (§4.1) | Invisible on PARITY 1 (consumption 178.6→178.9 %) — the prediction that it would abort or break a wall MISSED in that form. It fails somewhere else instead: **the no-shock baseline's solvable horizon collapses, T_valid 520 → 209**, with the settling criterion FIRING on the `HH_COR` and `IB_NM` expenditure shares (late-window mean \|dlog share\| 1.245e-02 and 4.707e-03 against a floor of 1e-03), and T2/T3 go UNAVAILABLE in consequence. On PARITY 3 the policy-rate reaction flips −0.045 %/q @Q23 → +0.011 %/q @Q7 | **KEEP-PORTED (ruled) — and now with data behind it.** The AU regression has **nothing to say**: it explains 0.3 % of the variance and cannot distinguish either coefficient from zero, so the 2026-06-14 doctrine does **not** bind. The wrong sign it does produce is not a finding about Australia; it is noise that costs the projection 311 quarters of settling horizon |
| **`dwelling`** | b0 0.5397→0.0693 (7.8×); b1 0.291→0.245; dy 0.422→0 | **NO S.E.** (NLS) | Its own leg goes 88.5 % → **124.5 %** of certified (distance 11 → 25) and its phase Q6 → Q9 against a certified Q7 — worse on both. Consumption 179→184 %; the PARITY-3 multiplier 0.9272→0.9439. Every wall and every horizon unmoved | **KEEP-PORTED (ruled)** — the one row where the native fit is worse on **both** axes its own leg has, magnitude and phase, and buys nothing anywhere else. Nothing here reopens §1.-136 |

## §3 THE FOUR THINGS IN THE TABLE THAT ACTUALLY NEED READING

### 3.1 The policy row decomposes, and only one third of it is a live question
The Taylor rule's three speeds do **not** stand or fall together, and R1 is the first
measurement that separates them [stated, from `policy_block_report`'s own OLS output]:

| leg | native | s.e. | t | ported | live question? |
|---|---|---|---|---|---|
| smoothing ρ | +0.964136 | 0.019205 | **+50.2** | +0.9576 | **no** — 0.7 % apart; nothing to decide |
| inflation α | **+1.216112** | — (its reduced-form π-leg: 0.043615, s.e. 0.014385) | **+3.03** on the π-leg | **+0.3001** | ⭐ **yes** — 4.05×, and the reduced-form estimate is significant at 1 %. ⚠ α itself is a ratio of estimates; no delta-method s.e. was computed, so the significance claim is made about the reduced-form coefficient it is built from, not about α |
| slack β_u | +0.317741 | (from u-leg 0.011396 / 0.011172) | **−1.02** | +0.644 | **no** — the native slack response is not significantly different from zero, so the standing coefficient policy (*"calibrate only where unidentified — and disclose"*) keeps the ported value |

So the honest R1 recommendation is **not** "re-estimate the policy block". It is: *the
inflation response is the one speed in the twin where a significant AU estimate and the
ported value disagree materially, and where re-estimation buys a measured improvement
(the P5q phase wall).* ⚠ Two things are worth the principal's eye and neither is R1's to
rule: production's α = 0.3001 is a **long-run inflation response below one** by the rule's
own arithmetic (long run, i = α·π), and the AU data says 1.216 — ⛔ **this is NOT a claim
that production is indeterminate**; production is BK-determinate in all three regimes and
nothing here tests that, the point is only that the two numbers straddle unity and the AU
one is the significant one; and the 2026-06-14 doctrine (*"never impose a stylised fact against a
significant estimate"*) is engaged here more directly than anywhere else in the twin —
though production's calibration is not a stylised fact, and §1.-136 remains in force.

### 3.2 `financial` is open but not yet actionable
The FX leg is the twin's weakest magnitude (9.7 % of certified) and the native ρ_s is the
only thing measured this session that more than doubles it. But the native ρ_s was fitted
**jointly with `au_s_uip`** (`financial.m:457`), and `au_s_uip` is Class-C **calibrated**
from the preserved P64 object because the free estimate is insignificant and wrong-signed
once production's terms-of-trade leg is in the equation (t = −1.33, `financial.m:522-530`).
So the pair cannot be re-estimated together, the probe moved ρ_s alone against a
calibrated partner, and **no standard error for ρ_s is on record**. The row is a real
candidate; it needs its own identification question answered first. [stated]

### 3.3 The most attractive number in the table is the one to distrust
`business_inv` native lands the business-investment leg at 91.3 % of certified against a
shipped 176 %. Taken alone it looks like the best evidence in the stage for
re-estimation. It is not, and the reason is in the twin's own report: the demand
accelerator `au_binv_ygap` carries **≈ 87 % of `AU_IB_NM`'s peak response**
(`monetary_irf_report`, the §1.-97-corrected attribution), and the native fit takes it
from **+1.1835 to +0.0458** — a 26-fold cut. The leg gets the right size by not
responding, and the tell is the phase: the peak moves to **Q23** against a certified Q11.
⭐ **This is the R1 result most likely to be misread later, so it is stated here in the
terms the register will need: a magnitude match obtained by removing the channel that
produces the magnitude is not fidelity.** (Trap 22 in its general form: a leg's
closeness is not a contribution.)

### 3.4 `fiscal` — the prediction missed in form and held in substance
PREREG §4 P4 predicted the anti-correcting native `b0` would abort, fail a long-run wall,
or show `G` drifting without reversion. **It did the third, and nothing else** — no
abort, no wall FAIL, PARITY 1 essentially unmoved. What it did instead is arguably worse
and would have been easy to miss: the **no-shock baseline stops settling**. T_valid falls
from 520 to 209 quarters and the `HH_COR` and `IB_NM` expenditure shares' late-window
drift goes an order of magnitude past the settling floor. The government block drags the
composition of GDP with it, and every long-run wall that needs Q217 becomes UNAVAILABLE
rather than failing. ⭐ **Note what this says about the gate set**: a wrong-signed error
correction in a live block passed PILOT GATE ALL PASS, TIER 1 STRUCTURAL, WALLS G1/G2,
and every ratchet — it registered only in a horizon field. That is a Check-J-class
observation about coverage, recorded here and not chased (R1 is measurement).

**And the significance measurement closes the row** (`r1_fiscal_native_se_report.txt`,
computed for this stage because the block never printed it — the same direct OLS
`fiscal.m:673-683` runs, with the covariance the block does not compute):

```
au_g_pac_L1   rho  native  -0.131203   se 0.088409   t   -1.48   ported +0.850000
au_ecm_pac_g  b0   native  -0.004203   se 0.013467   t   -0.31   ported +0.050000
R2 0.003378     residual s.d. 0.009661     n = 123 (1995Q1..2026Q1)
```

⭐ **R² = 0.0034.** The native government-consumption ECM explains three tenths of one
percent of the variance and cannot distinguish either coefficient from zero. So the
anti-correcting sign is not an Australian fact that production's calibration is
overriding — **there is no estimate here to override**. The 2026-06-14 doctrine does not
bind, the coefficient policy's *"calibrate only where unidentified"* clause applies
directly, and the row is settled: KEEP-PORTED, with the horizon collapse recorded as the
measured cost of the alternative rather than as an argument.

## §4 SIGNIFICANCE: WHAT EXISTS, WHAT DOES NOT

### 4.1 Where it exists it decided two rows
`policy` (§3.1) and `fiscal` (§3.4) are the two hosts with standard errors, and in both
the significance — not the ratio — is what settles the verdict: policy's inflation leg is
significant at 1 % and becomes the stage's one recommendation; fiscal's whole regression
is insignificant with R² = 0.0034 and becomes a settled KEEP-PORTED. **That is the case
for building the inference step below.**

### 4.2 THE STANDARD-ERROR ASYMMETRY — R1'S PRECONDITION FINDING FOR THE WHOLE S9 PROGRAMME

⛔ **Four of the seven Class-A hosts have NO standard error on their native speeds, and
cannot get one from the current toolchain.** `pac.estimate.nls` (Dynare 7.0,
`+pac/+estimate/nls.m`) returns point estimates only — no Hessian, no covariance, no
`oo_` entry. Checked in the source, not assumed. The consequence is not a detail:

- The project's standing doctrine is *"never impose a stylised fact against a **significant**
  estimate"* and its coefficient policy is *"impose theory targets, **estimate speeds**,
  calibrate only where unidentified."* Both are tests on significance.
- For `dwelling`, `mining`, `employment` and `business_inv` — the four PAC hosts, i.e.
  **every adjustment-cost speed in the model** — that test **cannot be run today**, in
  either direction. The 7.8× / 9.4× / 10.8× / 3.9× ratios on record are ratios, not
  evidence about identification.
- ⭐ **So R2 cannot begin on the PAC hosts as the scope memo assumes.** It needs a prior
  step: an inference method for NLS-estimated PAC host speeds (numerical Hessian at the
  optimum, or a residual/parametric bootstrap through `pac.estimate.nls`). That is a real
  piece of work and it is R1's main finding about the programme's readiness, as opposed
  to about any host.

This was **pre-registered as the expected modal outcome** (PREREG §3 and §9) precisely so
it could not be presented afterwards as a discovery.

## §5 THE PREDICTIONS, SCORED

| | prediction | band | result |
|---|---|---|---|
| P1 | default invariance | exact | ⭐ **HELD** — `diff_legs` identical on 136 legs; pilot log byte-identical; triple unchanged; sweep at §0's green state |
| P2 | the switch bites (C-R1b) | must fire | **HELD** |
| P3 | ≥ 5 of 7 hosts **widen** their own leg's miss | ≥5/7 | ⛔ **MISSED — 2 of 7** (`dwelling`, `policy`). Four hosts move their own leg CLOSER to production's certified answer at their AU-native speed. **Attribution (§6)** |
| P4 | fiscal's native fit is not viable | ≥1 of three named forms | **HELD**, in the third form only (§3.4) |
| P5 | speeds do not flip transmission (TIER 1) | ≥5/7 | **HELD — 7 of 7** on PARITY 1. ⚠ But `employment` flips the PARITY-3 slack sign, which TIER 1 does not test (§3, employment row) |
| P6 | the four slow hosts peak LATER on their own leg | ≥3/4 | **HELD — 3 of 4** (`dwelling` Q6→Q9, `employment` Q8→Q56, `business_inv` Q10→Q23; `mining` unmoved on PARITY 1, its slowness showing up as PARITY 2's Q866 horizon instead) |

## §6 THE ATTRIBUTION FOR P3, WHICH IS THE STAGE'S REAL RESULT

P3 assumed something that reads as near-tautological and is false: that because the
certified side *is* production and the ported speeds *are* production's, a host at its AU
speed must sit further from the certificate. **It does not, for four of seven hosts.**

The reason is the one the twin has already recorded once, under a different name. **The
ported speed is production's, but the structure it operates in is not.** G24 (§1.-201)
recorded the extreme case — `beta_ct`, production's own coefficient, refused because the
twin's surrounding structure could not carry it. R1 measures the same thing continuously
and in the other direction: **production's speed inside the twin's structure is not the
fidelity optimum for every leg**, because the twin substitutes for production's belief
content, its potential-output construction and its industry disaggregation, and a speed
calibrated against the originals is not calibrated against the substitutes.

⚠ **What this does NOT license, stated plainly.** It is not an argument for re-estimating
toward the certificate — that would be tuning to a scoreboard (ruled against at P67D) and
would use production's IRF as a target, which R6 forbids. Every "closer" case in this
table is bought with something: `business_inv` buys magnitude by deleting its accelerator;
`financial` buys FX magnitude with a nine-quarter phase error; `employment` buys a small
unemployment improvement and pays with a sign flip on another exercise. **The finding is
that the fidelity cost of the ported speeds is real, measurable, and not uniformly in
production's favour** — which is exactly the input the principal needs to decide whether
§1.-136's fidelity-first stance is still the right one for specific blocks.

## §7 WHAT R1 RECOMMENDS (a recommendation, not a ruling — §8 of the prereg)

1. ⭐ **If one thing is picked, pick the policy block's inflation leg** (§3.1). It is the
   only row with a significant AU estimate, a large disagreement, a measured benefit (the
   first TIER-2 phase pass), and no admissibility problem.
2. **Before any PAC host is picked, build the inference step** (§4). Otherwise R2 would
   be re-estimating four adjustment-cost speeds with no way to say whether the new numbers
   are identified — which the coefficient policy forbids.
3. **`financial` second, after its identification question** (§3.2).
4. **`dwelling` and `fiscal` KEEP-PORTED; `mining`, `employment`, `business_inv` BLOCKED**
   with the named unblocking condition in each row.
5. **Nothing in the model moves on R1's account.** §1.-136 FULL FIDELITY FIRST is
   untouched, and every verdict above is evidence for a decision the principal owns.

## §8 WHAT IS ON DISK

| | |
|---|---|
| `PREREG_S9_R1_SPEED_ADJUDICATION.md` | the pre-registration + §9's adjudication rule, both written before the runs |
| `R1_probe_matrix.txt` | the full eight-column matrix, generated from the reports |
| `probes/*.json` | the machine-read row per run |
| `probes/*_reports/` | the archived `monetary_irf` / `pilot_gate` / `tot_parking` / `govt_shock` / `cutover_package` / block report per probe |
| `probes/R1_probe_driver_output.txt` | the probe driver's output verbatim, with each run's ABORT COUNTER (run-rule 2). ⚠ The raw MATLAB console logs are run-detritus under the repo's `*.log` convention and are NOT tracked; this file is the evidence they carried |
| `r1_fiscal_native_se_report.txt` | fiscal's native significance, computed here because the block never printed it |
| `dd_twin/r1_native.m` | the instrument, default-off and asserted inert |

**S9 R1: COMPLETE — the decision table is the principal's.**

---

# ⭐⭐⭐ APPENDED 2026-09-01 (T17) — THE FOUR BLOCKED ROWS, RE-OPENED WITH THE NUMBERS

**Nothing above is rewritten.** Every verdict in this file was correct on the evidence available
when it was made, and the reason those four rows read BLOCKED is recorded there as it stood.
This section adds what changed, and it is not a new measurement — it is a **correction to a
premise**.

## The premise that was wrong

This table's blocker, carried forward into the session driver and into `MEMORY.md`, was:

> `pac.estimate.nls` returns **NO standard errors** ⇒ no significance evidence on ANY
> adjustment-cost speed. **R2 cannot begin on the PAC hosts.**

`+pac/+estimate/nls.m` (Dynare 7.0) computes a **White–Domowitz HAC covariance** at lines 224-238,
stores `oo_.pac.<model>.covariance` and `.student` at 247-248, and **prints** `Estimates` /
`t-statistic` / `Std. Error` via `dyn_table` at 266-268. The block runs **after** the optimiser
branch, so it applies to `'annealing'` too. The scoping cited line 244 (`.residual`); the
covariance is five lines below it. ⭐ **The t-statistics were already printed in
`dd_twin/T15A_pilot.log` — this session's own predecessor battery — for all five PAC hosts.**

## What the numbers decide

Full table, method and limits: `research/model_build/dd_twin_port/t16_2026-09-01/FINDINGS_T17_NLS_INFERENCE.md`.
`z = (ported − native)/se`.

| row | native EC speed | se | t_nat | ported | z | verdict |
|---|---|---|---|---|---|---|
| `business_inv` | 0.024752 | 0.023164 | 1.07 | 0.0960 | +3.08 | **KEEP PORTED — decided** |
| `dwelling` | 0.069316 | 0.047502 | 1.46 | 0.5397 | +9.90 | **KEEP PORTED — decided** |
| `employment` | 0.046719 | 0.031151 | 1.50 | 0.5034 | +14.66 | **KEEP PORTED — decided** |
| `mining` | 0.013531 | 0.003905 | **3.47** | 0.1269 | **+29.03** | ⚖ **ESCALATED to the principal** |

**Three of the four decide KEEP-PORTED, and for a measured reason rather than an absent one:** the
twin's own data cannot distinguish those three speeds from zero, so under the 2026-06-14 doctrine
they cannot bind against production's value. That is a stronger KEEP than R1 could write.

`mining` is the single row where the twin's data is both **informative** (t = 3.47) and in
**conflict** with the ported value. It joins the packet, it does not move: §1.-136 FULL FIDELITY
FIRST is a standing ruling and needs one line from the principal.

⭐ **AND ONE ROW THIS TABLE NEVER SCOPED.** `prices` (`au_ecm_pac_pq`) also has a **significant**
native estimate (t = 2.71) rejecting its ported value (z = +10.0). It was not among R1's four
because R1 scoped the PAC *adjustment-cost* hosts; it belongs beside `mining` in the packet.

⇒ **the re-estimation candidate set is three legs, not one:** `policy`'s inflation leg (R1's own
pick, t = +3.03), `mining`'s EC speed, and `prices`' EC speed.

⚠ **Read `FINDINGS_T17_NLS_INFERENCE.md` §4 before acting on any of it.** `z` is a ONE-SAMPLE
statistic and overstates; native and ported are not estimates of the same object; `'annealing'` is
seeded but not global; and §1.-237's own lesson — *a closer leg is not fidelity* — applies with
force, since `mining`'s native speed is a **9.4× slower** error correction than the ported one.
