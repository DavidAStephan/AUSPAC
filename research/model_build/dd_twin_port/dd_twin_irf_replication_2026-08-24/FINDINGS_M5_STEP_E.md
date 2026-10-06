# FINDINGS — M5 STEP E: `UP-yhat_nm` PAID AND THE LEDGER ROW DELETED, AND A SECOND REPOINT REFUSED ON A MEASUREMENT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): sha1(consumption_joint.mod)=see §0 | repo-head: f4b6ca86 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `DECISION_RULE_M5E.md` (P3.a, pre-registered before any edit) under
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_M5E_YHAT_NM_REPOINT.md`. Follows M5 STEP D (§1.-187, `bb57192d`).
Production READ-ONLY, never run, never written. **Nothing committed; the tree is left dirty.**

---

## §0 THE HEADLINE

| | before | after |
|---|---|---|
| ⭑⭑⭑ **`UP-yhat_nm` ledger row** | PORT, tier 3, cap 0.30 | ⭑ **DELETED — not restated.** The M3 exit condition of the standing workflow |
| ⭑⭑⭑ **the h-slot `h_pac_*_var_yhat_nm_lag_1`** | bound to `AU_Y_GAP`, the AGGREGATE gap | ⭑ **bound to `AU_YHAT_NM`**, production's own `:2278` |
| ⭑⭑⭑ **every minted `h_pac_*` coefficient** | — | ⭑ **252 of 252 BIT-IDENTICAL, worst \|diff\| = 0.000e+00** |
| **IRF legs changed** | — | ⛔ **114 of 136, with 5 SIGN FLIPS** |
| `TOTALGAP` | 102 | ⭑ **100** (DEFECT 31 → **29**, UNPORTED 71 → 71) |
| `INSIDE` | 9 | ⭑ **11** |
| Check B MEAN(LIVE) / REPRODUCED / sign | 98.4 / 98.3 / 32-32 | **unchanged** |
| Check C COVERAGE | 47/377 = 12.5 % | **unchanged** |
| Check F frozen / SHAREs | 2 / `ih` 0.91 · `pQ_nm` 0.75 · `c` 0.45 | **unchanged** |
| joint model | `endo 196 (aux 61) \| exo 67 \| param 509` | **unchanged**; `mod_sha1 52d57e55f52b` |
| `pilot_gate` | ALL PASS | **ALL PASS**, both passes |

**Run TWICE. Pass 2 reproduced pass 1 exactly: `diff_legs.py` — *"no leg changed — verdict, peak
quarter or value. IDENTICAL."*** Every report token identical across the two passes.

⛔ **AND THE STEP THAT WAS PRE-REGISTERED TO SCORE WORSE SCORED BETTER.** The driver §1 said to
*"be prepared for `TOTALGAP` to go up"*; it went **down by 2**, and `INSIDE` **up by 2**. That is
reported here as prominently as a regression would be, and it is **not** presented as the
step's justification — the justification is that a substitution was removed. **Neither ratchet
was re-pinned** (they stand at 99 and 12, failing, as the driver required).

---

## §1 ⭑⭑⭑ THE STEP'S REAL CONTENT WAS THE ENUMERATION, AND A SIGNATURE MADE IT MECHANICAL

Driver §2.2 was right that *"that enumeration IS most of the step"*. **25 code sites.** What made
it decisive was a diagnostic **already in the tree and never noticed**:

> ⭑⭑⭑ **PRODUCTION READS THREE DIFFERENT OBJECTS WHERE THE TWIN WRITES ONE NAME — AND THE TWIN'S
> OWN COEFFICIENT FOLDS ALREADY SAY WHICH IS WHICH.**

| twin coefficient | fold `[stated]` | ⇒ production's object | verdict |
|---|---|---|---|
| `au_ih_ygap_sr = b3_ih` (`dwelling.m:30`) | **none** | `yhat_au` `:2186` | ✅ stays |
| `b3_c = pprod('b3_c')` (`consumption.m:91`) | **none** | `yhat_au` `:2134` | ✅ stays |
| `au_n_ygap_sr = b5_n/w_qn_nm` (`employment.m:41`) | `/w_qn_nm` | **`yhat_nm_dem`** `:2257` | ⛔ refused, §2 |
| `au_binv_ygap = b3_ib/w_qn_nm` (`business_inv.m:144`) | `/w_qn_nm` | **`yhat_nm_dem`** `:2231` | ⛔ refused, §2 |
| `au_pq_ygap_sr = b2_pQ/w_qn_nm/100` (`prices.m:56`) | `/w_qn_nm` | **`yhat_nm_dem`** `:2211` | ⛔ refused, §2 |
| `chi_m_cyc_w = chi_m_cyc/w_qn_nm` (`imports.mod:143`) | `/w_qn_nm` | **`yhat_nm_dem`** `:3008` | ⛔ refused, §2 |

**The fold is present on exactly the four legs whose production counterpart reads `yhat_nm_dem`
and absent on exactly the two that read `yhat_au`.** Earlier sessions folded each coefficient
correctly and left the *object* substituted, so the fold is a reliable, checkable signature of a
mis-pointed leg. ⭑ **The driver found one of these four (`imports`, §2.3); there are four.**

### 1.1 THE RENAME IS EXACT, NOT INTERPRETIVE
Every production satellite lists **`var_yhat_nm` as an eqtags MEMBER** (`aux_consumption.mod:143`)
while **`yhat_au` is an untagged identity there and is NOT a member** (`:180`) `[stated]`. So the
h-slot has always been `yhat_nm`, and binding it to `AU_YHAT_NM` is a port, not a judgement.

### 1.2 ⛔ A GLOBAL RENAME WOULD HAVE BEEN A CATEGORY ERROR, AND SIX SITES PROVE IT
`consumption.mod:402` (live `yh_ratio_hat`, `:2137`), `:416` (live `tau_PAYG_gap`, `:3348`),
`:493` (`b3_c`, `:2134`), `dwelling.mod:325` (`b3_ih`, `:2186`), `supply.mod:550` (`iv_stock`,
`:3113`) all correctly **stay** on `AU_Y_GAP`. The belief `AU_YH_RATIO` and the live
`AU_YH_RATIO_tmp` now read **different objects on purpose** — that *is* the Zimic split, and
making them agree would destroy it.

⚠ **`supply.mod:369`'s Okun is a seventh site and a DIFFERENT question.** Production's LIVE
`u_gap` (`:2684`) is `-ln_n_level + phi_lfp*lfp_gap`, an identity — **there is no production
counterpart to the twin's reduced-form Okun at all.** It is **UNPORTED, not mis-pointed**, and is
recorded as its own to-do rather than folded into this step.

### 1.3 ⭑ THE ONE GENUINE JUDGEMENT CALL, MADE EXPLICITLY
`consumption.mod:486`'s `au_c_tw_y_live*AU_Y_GAP` was repointed. `au_c_tw_y_live = a_c_yh*wpv(iY)`
(`consumption.m:310`) and the `iY` state's row in that pv chain is
`A1(iY,[iY iI iPI]) = [lambda_q, -sigma_q, sigma_q]` (`consumption.m:269`) — **`b_yhat_nm`'s law
and no other state's**. Leaving it would multiply a pv weight by a series different from the state
whose law generated the weight. ⚠ **A LIVE-model change, disclosed as one.**
⚠ **NOT touched:** `A1(iYH,iY)` still carries the retired collapsed `w_qn_c_sum = 0.9787` — a
pre-existing, disclosed approximation (`consumption.m:78`). Re-pointing the state is this step;
re-weighting the pv chain is not, and folding one into the other would have hidden it.

---

## §2 ⛔⛔⛔ THE SECOND REPOINT IS REFUSED, AND THE REFUSAL IS MEASURED

The driver §2.3 offered the `yhat_nm_dem` repoint as *"small and isolated"*. **I measured the
object before wiring it.** All from `dbase_updated.mat`, 131 finite quarters `[stated]`:

| series | sd | trend | **over the sample** | sd(detrended) | corr(`AU_Y_GAP`) |
|---|---:|---:|---:|---:|---:|
| `AU_Y_GAP` | 0.010077 | −0.0004 %/q | −0.05 pp | 0.010076 | 1.000 |
| `AU_YHAT_NM` | 0.011944 | −0.0051 %/q | −0.67 pp | 0.011785 | +0.340 |
| ⛔ `AU_YHAT_NM_DEM` | 0.034146 | **−0.0828 %/q** | ⛔ **−10.85 pp** | 0.013311 | **+0.095** |
| ⛔ `AU_YHAT_NM_DEM/w_qn_nm` | 0.058570 | — | — | — | +0.095 |

⭑⭑⭑ **THE 5.81× LEVEL RATIO IS ALMOST ENTIRELY A TREND. Detrended the object is only 1.32×
`AU_Y_GAP`.** A gap that walks 10.85 pp across the sample is not a gap, and **three of the four
legs read it as a LEVEL.**

**AND THE MECHANISM IS IDENTIFIED, TO THREE DECIMALS, NOT INFERRED:**
- **Production makes the cancellation exact BY CONSTRUCTION.** `dln_Q_nm_dem`'s steady state is
  `w_qn_nm*g_qnm` (`au_pac.mod:3728`) and `ln_QN_nm` trends at `g_qnm` (`:2486`), so
  `yhat_nm_dem = ln_Q_nm_dem − w_qn_nm*ln_QN_nm − …` (`:3156`) is **stationary by design** `[stated]`.
- **The twin puts one side on a ported constant and the other on its own data.**
  `AU_Q_NM_DEM_L` carries the imposed `+au_w_qn_nm*au_g_qnm/100` (`supply.mod:485`,
  `au_g_qnm = 0.75`) ⇒ **+0.4373 %/q**, but *realises* **+0.366 %/q**, because
  `au_g_c/au_g_ib/au_g_ih/au_g_g/au_g_x/au_g_m` are **all ported at 0.75** while the twin's data do
  not grow at 0.75. Meanwhile `AU_QN_NM_L` (M5 STEP A's CES split) trends **+0.770 %/q** ⇒
  `au_w_qn_nm*AU_QN_NM_L` trends **+0.449 %/q**.
- **0.366 − 0.449 = −0.083**, which is the measured trend **to three decimals.** The residual is
  fully explained.

⭑ **THIS IS M5 STEP A's `AU_WDR_DD` CLASS EXACTLY** — *a PORTED parameter is the WRONG OBJECT for
the twin's data* — and STEP A resolved it with a **DECLARED NORMALISATION**. Here the same class
sits under the whole expenditure decomposition, and **a constant normalisation cannot fix a trend.**

**WHAT REFUSING COSTS, STATED:** four legs keep a substitution. **What wiring it would have cost:**
a −10.85 pp drift into the import ECM target, `pQ_level_nm` and `ln_n_level_nm`, and — through
`diff()`, which turns the trend into a **constant** — a permanent **−0.098 %/q** bias in non-mining
business-investment growth. **A certain regression, bought with no fidelity gain**, because the
object delivered would not be production's object.

⛔ **THIS IS A TO-DO, NOT A LEDGER ROW.** The standing workflow §0: *a ledger row may record only
an IMPOSSIBILITY.* Nothing here is impossible — the trend is constructible away. It is written
into `coverage_map_pin.txt`'s `yhat_nm_dem` row, into the four `.mod` comments, and belongs to
whoever re-opens that `PARTIAL` (driver §3 item 6).

### 2.1 ⚠ THE GUARD GAP THIS EXPOSES IS THE SIBLING OF ONE ALREADY NAMED
Driver §3.7: *"No guard reads a HISTORY'S SCALE."* **No guard reads a history's TREND either.**
Check F asks whether a state *can* move, Check J whether a coefficient is weightless, Check B
whether coefficients match — **none asks whether a series called a gap behaves like one.**
⭑ **A GAP-STATIONARITY REPORT IS NOW PRINTED BY `build_dbase.m` on every run** (trend, pp over
sample, detrended sd, corr) for the three objects, with `AU_Y_GAP`'s −0.05 pp as the negative
control. **Printed, not asserted** — the bound is unadjudicated. The ratchet is scoped in
`DECISION_RULE_M5E.md` §7 and **not built here**: this step already repointed 25 sites and §1.-78
says never two at once.

---

## §3 THE PREDICTIONS

| # | predicted | measured |
|---|---|---|
| **P1** | `endo`/`exo` UNCHANGED at 196/67 | ✅ **`endo 196 (aux 61) \| exo 67 \| param 509`** |
| **P2** ⭑⭑⭑ | every minted `h_pac_*` unchanged to **1e-12** | ✅ **BETTER: 252/252 bit-identical, worst \|diff\| 0.000e+00.** ⚠ my own caveat — that the h *constants* might move with the four re-run target histories — **did not materialise**, and I do not claim to have predicted that |
| **P3** ⭑⭑ | Check B MEAN(LIVE)/REPRODUCED/sign unchanged, and an *improvement* would be a red flag | ✅ **98.4 / 98.3 / 32-32, unchanged.** The red flag did not fire |
| **P4** ⭑⭑⭑ | **>100 of 136 legs change**; sign flips possible and NOT a kill | ✅ **114 changed, 5 sign flips** — §4 adjudicates each |
| **P5** | Check F frozen 2, every SHARE unchanged | ✅ 2; `c` 0.45 · `ih` 0.91 · `ib_nm` 0.48 · `n_nm` 0.20 · `pQ_nm` 0.75 · `ib_m` 0.00 |
| **P6** | Check F's negative control still FAILS after the repoint | ✅ **`CHECK F NEGATIVE CONTROL: ✅ FAILED as required`** |
| **P7** | COVERAGE rises by **at most 1, plausibly 0** | ✅ **0 — 47/377 = 12.5 %, unchanged.** This step corrects the *argument* of equations already counted |
| **P8** | `pilot_gate` ALL PASS; guards at their pre-existing state | ✅ ALL PASS ×2; `B/S/V/C/L/R/T/F` **PASS**, `X` **2 OPEN** (`S3:AU_DPOP_BAR`, `S4:hpac_structural`), `Y` 1 hit (`fiscal.m:36`, carried), `U/W/Z` pre-existing |
| **P9** | neither ratchet re-pinned, whatever they do | ✅ pins stand at `TOTALGAP` 99 / `INSIDE` 12; Check Z still FAILs on both |
| **P10** | guards `V`, `C`, `R`, `T` break | ⚠ **HALF-MISS: only `R` and `T` broke. `V` and `C` PASSED.** Reported as a half-miss, not restated — the driver's *"every step of this shape breaks all four"* is **too strong**, and this step is the counter-example |

### ⛔ KILL CLAUSES — **NONE FIRED.**
KILL-1 (h moved) no — 0.000e+00. KILL-2 (WALL 5/5b) no — the design2 mints differ only in their
run stamp. KILL-3 (WALL 1) no — `pilot_gate` ALL PASS. KILL-4 (SANE/nominal walls, BK/PF) no.
KILL-5 (Check B moved ≥0.1 pp) no. KILL-6 (frozen set / SHARE) no. KILL-7 (control dead) no.

---

## §4 ⛔⛔ THE FIVE SIGN FLIPS, ADJUDICATED ONE AT A TIME

*"A SIGN FLIP PASSES EVERY MAGNITUDE GATE"* — CLAUDE.md. **Adjudicated against production's
CERTIFIED sign, not against a tier count.**

| # | leg | certified | twin before | twin after | verdict |
|---|---|---|---|---|---|
| 1 | `eps_tot_perm/dwelling_investment_pct` | **−0.4769 @Q8** | +0.1644 @Q13 | **−0.1088 @Q157** | ✅ **wrong-signed → RIGHT-SIGNED.** DEFECT → ATTRIBUTED(housing). ⚠ the peak is now Q157 against Q8 — a severe phase miss traded for a correct sign |
| 2 | `eps_wdr/dwelling_investment_pct` | **−0.0169 @Q53** | +0.0716 @Q11 | **−0.0586 @Q39** | ✅ **wrong-signed → RIGHT-SIGNED**, and the phase improves (Q11→Q39 against Q53). DEFECT → ATTRIBUTED(housing) |
| 3 | ⛔ `eps_s/dwelling_investment_pct` | **−1.1684 @Q4** | **−0.6828 @Q8** | **+0.2607 @Q25** | ⛔⛔ **RIGHT-SIGNED → WRONG-SIGNED. A GENUINE REGRESSION.** ATTRIBUTED(housing) → **DEFECT**. The single worst thing this step did |
| 4 | `eps_pop_bar/cpi_inflation_qtr_pp` | +0.00101 @Q6 | −0.1596 @Q6 | +0.1970 @Q3 | ⚠ **CERT-NEGLIGIBLE ⛔ ESCALATED, unchanged.** The certified peak is 1e-3 — *"production says nothing happens, the twin says something does"*, before **and** after. The flip lands on production's nominal sign, but on a leg where production's sign carries no information |
| 5 | `eps_ustar/cpi_inflation_qtr_pp` | +0.00107 @Q6 | −0.1657 @Q6 | +0.1906 @Q3 | ⚠ same class as 4 |

**NET ON SIGN: 2 legs moved INTO production's certified sign, 1 moved OUT, 2 are on
certified-negligible legs where the sign is not informative in either direction.**

⛔ **FLIP 3 IS THE STEP'S REAL COST AND IS NOT AVERAGED AWAY.** `eps_s` (the FX shock) on dwelling
investment: production contracts dwelling investment sharply and early (−1.17 % @Q4); the twin now
*expands* it (+0.26 % @Q25). ⚠ **It is also on the AT-RISK list's shape**: the equivalence report's
lobe table shows the twin's `eps_s/dwelling_investment_pct` path carries a **cert-signed lobe at
−0.2334 @Q4 with ratio 0.895** — i.e. production's response *is* present in the twin's path at
Q4, nearly as large as the reported peak, and the peak selection at Q25 is what reports the flip.
**That is a description, not an excuse:** the reported peak is the scored object and it is wrong.

---

## §5 THE FULL VERDICT-SET CHANGE, NOT JUST THE TOTALS

**DEFECT 31 → 29.** Left DEFECT: `eps_i/imports_pct`, `eps_tot_perm/dwelling_investment_pct`,
`eps_wdr/dwelling_investment_pct`. Became DEFECT: `eps_s/dwelling_investment_pct` (§4.3).

**INSIDE 9 → 11.** Entered: `eps_c/dwelling_investment_pct`, `eps_i/gdp_pct`,
`eps_ustar/unemployment_gap_pp`. Left: `eps_pop_bar/imports_pct`.

⚠ **`eps_i/imports_pct` LEFT DEFECT, AND I AM NOT CLAIMING THAT PAYS THE §1.-186(7) DEBT.** That
leg became a DEFECT at M5 STEP B+C and its cause was recorded `[inferred]` to the `ig` un-fold and
**never verified leg-by-leg** (driver §3 item 2 — *"my debt, unpaid"*). It is no longer a DEFECT.
**That is not the same as having verified the inference**, and the debt is carried, not closed.

---

## §6 WHAT WENT WRONG IN MY OWN EXECUTION

### 6.1 ⛔⛔ I NEARLY ACCEPTED A PASS-2 RESULT FROM A RUN THAT NEVER HAPPENED
Pass 2 was launched with `nohup … &` inside a backgrounded tool call. The launcher exited
immediately, the harness reported **exit code 0**, and the run was reaped after the pilot leg —
leaving `M5E2_pilot.log` on disk and **no `M5E2.done`**. `diff_legs.py` then compared the pass-1
legs CSV **against itself** and reported *"IDENTICAL"*. ⭑ **The only thing that caught it was
noticing the missing `.done` token before reading the diff.** The re-run (foreground, polled to the
`.done` token) is the one reported in §0. ➡ **THIS IS §1.-183's "AN ABORTED RUN WHOSE REPORT STILL
SAID PORTED", IN A NEW COSTUME: A REPRODUCIBILITY CHECK THAT COMPARES A STALE ARTEFACT TO ITSELF
ALWAYS PASSES.** A `diff` is only evidence if the *after* image was actually regenerated.

### 6.2 ⚠ I RAN CHECK F's NEGATIVE CONTROL WITH THE WRONG FLAG AND READ THE RESULT AS A FAILURE
`--neg` is not `--negative`; the guard silently ran in normal mode and returned `CHECK F: PASS`,
which I briefly read as *"the control has stopped firing"*. With the correct flag it prints
`CHECK F NEGATIVE CONTROL: ✅ FAILED as required`. **My error, corrected in under a minute, and
recorded because the near-miss shape is the same as 6.1: an instrument that did not run reads
exactly like an instrument that ran and found nothing.**

### 6.3 ⚠ MY OWN E6 TABLE WAS WRONG AND I CORRECTED IT INSIDE THE PRE-REGISTRATION
The first draft of `DECISION_RULE_M5E.md` §3 said three blocks would stop needing `AU_Y_GAP`
after the repoint. **They do not** — §2 refuses Group F, so their host legs still read it, and all
five core-including blocks need the `varexo` declaration. Corrected before implementing, with the
correction left visible in the rule. ➡ *A refusal in §2 changes §3; write them together or one
silently contradicts the other.*

### 6.4 ⚠ THE PASS-2 TOKEN SUMMARY CAPTURED A STALE `tail -1` ON ONE REPORT
`M5E2.done`'s `shock_battery_report.txt` line shows an interior line rather than the verdict.
The file **on disk** carries the identical verdict to pass 1
(`TIER 1 STRUCTURAL MISS on 14 leg(s); TIER 2 PHASE MISS on 65; 79 of 83 …; 26 UNATTRIBUTED`),
verified directly. A `run_step.sh` harness artefact, not a model difference — **recorded rather
than smoothed over, because "the token line differs" is exactly what a real regression looks like.**

### 6.5 ⚠ A DRIVER CLAIM REFUTED BEFORE ANY EDIT
Driver §2.3: *"production takes it at `(-1)`; the twin reads it contemporaneously."* **FALSE** —
`imports.mod:176` has read `AU_Y_GAP(-1)` since the equation was written, and the block's own
comment states the timing deliberately. Recorded rather than skipped.

### 6.6 ⚠ GUARDS I BROKE, AND HOW EACH WAS FIXED
- **Check R** (4 hits, **all in my own decision rule**): the belief core's residual for the y
  state, under both its old and its new spelling, and **two `consumption.mod` EQUATION TAGS**
  (the live household-income-ratio law and the live payroll-tax-gap law, `:402` / `:416`).
  ⭑ **Fixed by REPHRASING, not pinning** (§6 trap 7). The two tags are the instructive pair:
  an equation tag is **not a model object**, it never enters either compiled object, and writing
  one in prose as though it were a variable is exactly the confusion Check R exists to catch.
  The residual pair is the same class one level down — the generator derives that name from the
  state's, so it was never a separate edit and naming it implied an edit that does not exist.
  **Third time in three sessions Check R has caught my own documents, and the fix is the same
  every time: say what the thing IS, do not name it as if it were in the model.**
- **Check T** (5 hits): the five new `varexo AU_Y_GAP` comments are falsifiable claims about the
  reference graph. Adjudicated **`SCOPED`** with the reason written out: each claims *"exogenous
  here, resolved by cherrypick against the joint identity"*, **not** *"AU_Y_GAP feeds nothing
  live"*, which would be false and is not claimed.
- **Check Z**: one **UNPINNED** DEFECT, `eps_wdr/imports_pct`. ⚠ **PRE-EXISTING, NOT MINE** — it
  was already DEFECT before this step (−0.012684 @Q11) and the §1.-166 re-adjudication named it
  only inside a *comment block* and never wrote the row, so S3 has been reporting it unadjudicated
  ever since. Given an `OPEN` row, which **licenses nothing and leaves Check Z failing**. Leaving
  it would be §6 trap 9 — a standing red that trains you to skip the guard.
- ⭑ **Check F's negative control was repointed** (`check_frozen_states.py:89`): it named
  `AU_Y_GAP`, which stops being a core state, so it **would have silently stopped firing.** A
  control that cannot fail is worse than no control. P6 is the positive test that it still does.
- ⭑ **`twin_claims_pin.txt`'s `AU_YHAT_NM` verdict expired exactly as written** (§6 trap 8) and is
  **re-adjudicated `SUPERSEDED`, not carried.** ⭑ Its M5 STEP D measurement remains true *about
  M5 STEP D* — 136 legs IDENTICAL while the object was inert — **and that is precisely what makes
  this step's 114 moved legs attributable to the repoint and to nothing else.**

---

## §7 WHAT THIS STEP DOES **NOT** CLAIM
1. ⛔ It does **not** claim `AU_YHAT_NM` reproduces production's `yhat_nm` **path**. The inputs are
   the twin's own and no production run exists to compare against.
2. ⛔ It does **not** claim the IRF movement is an improvement in fidelity. `TOTALGAP` and `INSIDE`
   improved; **that is a scoreboard, and §1.-167(1) already ruled the scoreboard is not the
   target.** The claim is narrower and stronger: **a substitution was removed and the h-vectors
   proved bit-invariant under it**, so what moved is transmission, not arithmetic.
3. ⛔ It does **not** attribute the 114 moved legs to individual causes. One change landed, but it
   touches five belief target laws, four constructed histories and one live target leg at once.
4. ⛔ It does **not** verify §1.-186(7)'s `eps_i/imports_pct` inference (§5).
5. ⛔ It does **not** pay `UP-pQ`, `UP-housing`, `UP-employment` or any other ledger row.
6. ⛔ It does **not** touch `AU_G_GAP`, `AU_PI_M`, `tau_GST_gap`, the `w_qn_c_sum` pv weight,
   `supply.mod:369`'s Okun, or Checks U/W/I.
7. ⛔ **No re-estimation** (§1.-136; M8). No ratchet re-pinned. Nothing committed.

## §8 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written.** **No re-estimation.** **No object substituted
for a missing one** — §2 is that rule *holding*: a trending object was refused rather than
substituted for production's stationary one. Comparator bands are WARNINGS; gate walls BLOCK, and
none broke. Claims marked `[stated]` / `[inferred]`. **A regression is reported at the top of its
own section (§4.3) and the improvement is not allowed to average it away. Three of my own errors
are recorded in §6, one of which nearly let a run that never happened certify itself.**
**Nothing committed; the tree is left dirty.**

## §9 SCOPED, NOT BUILT — named so it is somebody's
1. **A gap-stationarity ratchet** (`check_gap_stationarity`) over every state the twin calls a gap.
   `build_dbase.m` now prints the measurement; nothing asserts on it. `AU_YHAT_NM_DEM`'s −10.85 pp
   is its first finding, `AU_Y_GAP`'s −0.05 pp its negative control.
2. **`AU_YHAT_NM_DEM`'s trend** (§2) — the owner of `yhat_nm_dem`'s `PARTIAL` row, and the gate on
   the four refused legs.
3. **`supply.mod:369`'s Okun** — twin-native; production's live `u_gap` is an identity (`:2684`)
   and has never been ported.
4. **Checks U / W / I as ONE job** — carried since §1.-179, still nobody's.
5. **`eps_s/dwelling_investment_pct`** (§4.3) — the regression this step caused, now an OPEN DEFECT.
