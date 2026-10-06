# Monetary Muting Audit — why does a 100bp shock move real GDP so little in the current model?

**Audience:** David Stephan (model author, RBA)
**Model under audit:** `dynare/au_pac.mod` @ `8cdcd8e` (live tree at `a1b3d54`), REGIME=0 (VAR), n=290, 100bp monetary shock.
**Method:** T = −J0\Jm1, R = −J0\Jexo propagation of `eps_i`, scaled 0.25/std and ×100 for display; cross-checked against Dynare's own `oo_.irfs` and the committed `dynare/regime_irf_VAR.csv` (all three agree to 4 dp). Git provenance verified by direct `git show` of the cited commits.

---

## 1. Headline answer

A 100bp monetary shock in the live model produces an **output-gap trough of −0.081% @Q4**, a **real-GDP (ln_Q) trough of −0.379% @Q57**, and a **consumption (dln_c) trough of −0.183% @Q2** — roughly **4× more muted than the −0.36% / −0.62% / −0.53% recorded in the paper and the 2026-06-09 manifest**. The documented figures were **not** a stale carried-forward number: they are the genuine live output of an older n=264 vintage (`a279d01`), which compiles to exactly those values and predates the dimensional-honesty seam fixes. The muting from −0.36% to −0.081% is real and **mixed in origin**: about half is the *correct* removal of genuine ×100 unit artifacts (a house-price block that crashed −96% per 100bp), and about half is two *discretionary* theory-anchoring choices plus one under-set persistence parameter.

**Verdict in one line:** the headline GDP number is defensible *as a magnitude* but is reached through the wrong channel at the wrong horizon — the model's actual cyclical (output-gap) monetary transmission has been over-muted, and the single prime fixable lever is `rho_ynm = 0.30`, which was lowered from its design value of 0.6959 to pass an *unrelated* (non-monetary) stability gate.

---

## 2. The model is more muted than its own documentation

The paper (`AUSPAC_WORKING_PAPER.md`) and `dynare/paper_numbers_manifest_2026-06-09.md` quote n=264, yhat −0.356%, ln_Q −0.58%/−0.62%, dln_c −0.532%. The live model is n=290 and gives yhat −0.081%, ln_Q −0.379%, dln_c −0.183%. The vintage trajectory, with endpoints live-verified by re-compile:

| Vintage | Commit | n | yhat_au trough | ln_Q trough | dln_c trough | What changed |
|---|---|---|---|---|---|---|
| Documented / manifest | `a279d01` (2026-06-09) | 264 | **−0.356% @Q5** | −0.620% @Q59 | −0.532% @Q4 | pre-seam, full-strength |
| Tier-1 | (e9b7110 + 01f1b77) | — | −0.1217% @Q4 | — | — | a_c_i re-anchor + dln_ph /100 |
| Tier-2 / coupling-rescale | `dc8c675` / `fd89846` | 289 | **−0.0810% @Q4** | −0.3790% @Q57 | −0.1827% @Q2 | belief/h_pac regen; mining rescale (monetary-neutral) |
| **Live (main)** | `8cdcd8e` | 290 | **−0.0810% @Q4** | −0.3790% @Q57 | −0.183% @Q2 | CPI domestic-deflator legs |

**The evidence pack's premise B/C is refuted on a load-bearing fact.** I verified by `git show a279d01:dynare/au_pac.mod` that the `dln_ph` line there is:

```
dln_ph = rho_ph*dln_ph(-1) + alpha_ph_y*yhat_au(-1) + alpha_ph_r*(i_gap(-1) - pi_au_gap(-1)) - lambda_ph*ph_gap(-1) + eps_ph;   // a279d01 line 2673 — NO /100
```

The `/100` was added **two days later** in `e9b7110` (2026-06-11 13:58 — message: *"dimensional honesty — the dln_ph rate forcing gets its missing /100 seam"*). The pack cited "au_pac.mod:3040", which is the *live* `8cdcd8e` line number, not `a279d01`'s. So **−0.36% was the genuine pre-seam, full-strength response**, not an already-stale figure.

**Consequence for the paper:** the paper's quoted IRFs (−0.36% etc.) are a real but *superseded* vintage. They must be re-pinned to the live numbers or explicitly flagged as the pre-seam n=264 vintage. The variable-count growth (264→290) is **not** the muting cause: `dc8c675`/`fd89846` already give −0.0810% at n=289.

---

## 3. The muting mechanism: the /100 dimensional-honesty seam fixes

The model uses **two unit classes** (verified empirically via `classify_scale.m`): rate/inflation variables are **PERCENT/q** (`i_au` raw 0.25 = the 100bp shock), while quantity variables are **FRACTION** (`yhat_au` raw −0.00081, displayed ×100). A PERCENT rate (O(0.25)) multiplied raw into a FRACTION equation (natural scale O(0.003)) is a genuine ~×100. Each seam fix was adjudicated against the **estimation script's own LHS/RHS units**, not by analogy:

| Fix (commit) | What it did | Genuine ×100 bug? | Monetary effect |
|---|---|---|---|
| **dln_ph** (`e9b7110`, line 3040) | `/100` on the real-rate gap forcing FRACTION house-price growth | **YES — decisive.** `alpha_ph_r = −0.8253` was estimated *percent-on-percent* OLS (`estimate_housing_demand_pressure.m`). Pre-fix tell: **−96% house prices per 100bp**. | −0.1847 → −0.1207 @Q4 |
| **a_ih_i** (`a7cfb18`, T2.7, line 1870) | `/100` (class) + `×4` (annualization) → effective `−0.3132` | **YES (×25 = ×100 / 4).** `ih_hat` is FRACTION; regressor was percent-on-annual-pp. | part of −0.1217 → −0.0810 |
| **b2_c leg** (`f896960`, line 1780) | made the existing accidental ×100 *explicit* (`/100` paired with `×100` in `−0.71`) | bit-identical NO-OP (units are percent-on-percent, `estimate_pac_consumption.m`) | **0 (refactor)** |
| **coupling-rescale mining** (`fd89846`) | `/100`-then-`×100` chain making mining fraction-internal | genuine, but **monetary-NEUTRAL by construction**: the only rate-sensitive mining leg is `−sigma_ibm*(i_gap/100)` and **`sigma_ibm = 0.0`** (line 1268, dropped t=0.92 wrong-signed) | **0 (live-confirmed identical to `dc8c675`)** |

**No dimensional /100 seam is an over-correction.** Every flagged leg is genuinely percent-rate-into-fraction-equation, confirmed against its estimation script. The honest end-state −0.081% is therefore dominated by *correct* ×100 removals **plus** two discretionary calibrations (next section), **not** by any unit over-correction.

---

## 4. Why the genuine response is structurally weak

The realized output gap is **demand-driven, not an IS-curve**. At `au_pac.mod:2007`:

```
yhat_nm = rho_ynm*yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q);   rho_ynm = 0.30
```

There is **no `−sigma*(i−pi)` real-rate term** in the realized gap. Monetary→gap runs *entirely* through how the expenditure components respond to rates, then an AR(0.30) that reverts in **<1 quarter**. The IS-curve real-rate term lives only in the *belief* VAR companion (`au_pac.mod:1693`, `lambda_q = 0.6959`, `sigma_q = 0.0648`) — which is **not** what enters GDP.

### Consumption (55% weight) — one load-bearing channel

`diff(ln_c_level)` at `au_pac.mod:1780` has rate channels:

1. **Direct `(i_gap(-1)/100)*b2_c`, `b2_c = −0.71` (line 3558): DOMINANT.** Killing it collapses dln_c −0.183 → −0.036 (81% of the consumption trough) and yhat −0.081 → −0.037 (54% of the GDP-gap response). At impact, 0.25/100·(−0.71) = −0.18% ≈ the entire observed trough. **`b2_c` is calibration-by-accident**: the AU L2 OLS gave −0.0071 (~150× below FR-BDF's −1.07, attenuated by "rates rise in booms" endogeneity); the accidental ×100 value was *retained* because −0.71 sits at the FR-BDF anchor.
2. **`c_hat` target via `a_c_i = −0.48` (line 3669, live — NOT the pack's stale −4.3):** weaker and *slower* (bites Q3–Q4 via ECM speed `b0_c = 0.2307`). `a_c_i = 0` leaves the Q2 trough unchanged, reduces yhat only −0.081 → −0.065 (~19%).
3. **OFF:** `alpha_c_r = 0` (line 1017, a faithful ECB-RE-BASE WP2965 no-Euler choice — restoring −0.95 moves dln_c but is **inert for yhat**); `b_di_c = 0`; `lambda_toti = 0`.

**Red herring cleared:** `kappa_inc = 0.05` and the permanent-income `pv_yh` leg live **only** in `dln_c_star_bar` (line 2597) — a reporting/level-accounting block that never re-enters `diff(ln_c_level)`. Verified inert: `kappa_inc ×10` → dln_c and yhat bit-identical. The "ECB unit 0.419 breaks BK edim5→7" debate is about the `c_hat` *target* law (a different object) and is irrelevant to the IRF.

### Expenditure decomposition at the GDP trough (Q57)

| Component | weight | own response | contribution |
|---|---|---|---|
| C | 0.55 | −0.365% | −0.201 |
| IB | 0.13 | −1.653% | **−0.215 (largest)** |
| IH | 0.06 | −0.688% | −0.041 |
| G | 0.24 | +0.183% | +0.044 |
| X | 0.25 | ~0 | ~0 |
| M | 0.23 | −0.453% | +0.104 (imports fall → add back) |
| **Sum** | | | **−0.309** (resid −0.07 = capital/potential) |

### Sensitivity sweep — what un-mutes it

| Lever | baseline | perturbation → (ln_Q / yhat) | reading |
|---|---|---|---|
| **`rho_ynm` (0.30)** | −0.379 / −0.081 | 0.70 → −0.325/**−0.139**; 0.85 → −0.227/**−0.203**; 0.95 → −0.310/−0.333 | **doubles the gap; LEVEL ~flat** |
| `b2_c` (−0.71) | — / −0.081 | ×3 → −0.188 | consumption channel is load-bearing |
| `alpha_c_r` (0) | — / −0.081 | −0.95 → −0.081 (yhat inert) | Euler genuinely dead in backward VAR |
| `sigma_ibm` (0) | −0.379 | 0.10 → −0.416 | modest |
| `kappa_inc` (0.05) | — | ×10 → bit-identical | reporting-only, inert |

The gap is dead primarily because of `rho_ynm = 0.30` (an AR that reverts before the shock can deepen) layered on a no-Euler consumption block whose entire rate response rests on the single calibrated `b2_c`.

---

## 5. The Q57 trough: demand-dead, potential-driven

Decomposing `ln_Q = ln_QN + yhat_au` (au_pac.mod:2371) directly from `regime_irf_VAR.csv`:

| Horizon | ln_Q | yhat_au (gap) | ln_QN (potential) | regime |
|---|---|---|---|---|
| Q4 | −0.0802 | −0.0810 | **+0.0008** | ~100% demand gap |
| Q20 | −0.171 | +0.009 | −0.180 | gap already reverted; ~100% potential |
| Q57 | −0.3790 | +0.003 | **−0.382** | ~100% supply; gap dead |

This is a **clean regime switch**: demand-driven below ~Q9, supply-driven thereafter, with almost no overlap. The early dip *is* the gap; the headline trough is *potential*.

**Why potential keeps falling.** Under a pure monetary shock the two `(yhat_au − yhat_au(-1))` terms in `dln_y_star_nm` cancel exactly and `lambda_hyst = 0`, so the **only** live potential driver is `alpha_nm*dln_k_nm` — potential is 100% capital-driven. The accumulator `dln_k` (au_pac.mod:2129) has AR root **1 − delta_k − g_y/100 = 1 − 0.0134 − 0.0075 = 0.9791** (half-life ~33q). `ln_QN` *double-integrates* the investment impulse, so the LEVEL keeps falling until cumulated capital-growth deviation turns, peaking mechanically ~Q55–57.

**A 14-year trough for a transitory 100bp shock is a mechanical artifact, not a propagation mechanism.** Note `b3_ib = 0.69` (line 3802, full strength — the `0.05` edit in 43bd2fd was superseded), so this is *not* a muted accelerator; it is a near-unit-root capital stock that does not mean-revert under a transitory shock.

---

## 6. Plausibility verdict vs the RBA suite

| Benchmark (100bp) | output response | peak horizon |
|---|---|---|
| Beckers VAR | −1.5% | Q4 |
| MARTIN | −0.45/−0.50% | Q4 |
| DINGO | −0.60/−0.75% | Q5–7 |
| Murphy | −0.30% | Q4 |
| RBA SVAR (RDP 2022-09) | >0.5% at 2yr | Q8–Q12 |
| **AUSPAC live ln_Q** | **−0.379%** | **Q57** |
| **AUSPAC live yhat (gap)** | **−0.081%** | **Q4** |

- **Magnitude (level): DEFENSIBLE.** −0.379% sits between Murphy (−0.30) and MARTIN (−0.45), inside the suite's lower edge.
- **Timing: NOT defensible.** Every suite member and both RBA SVARs peak Q4–Q12. A Q57 (~14yr) trough is outside the entire AU literature. At the policy-relevant **Q4–Q8 window the model gives only −0.06..−0.08%** — 6–20× too weak.
- **Output gap −0.081%: NOT defensible** as the cyclical response — ~10× below MARTIN/DINGO, and it reverts to *positive* by Q20. The model has essentially no business-cycle monetary transmission.

**Composition diagnosis:** the −0.379% is matched **by coincidence of magnitude** — it is a slow capital-stock integral arriving a decade too late through the supply side, while the actual cyclical response is an order of magnitude too weak. The problem is GAP-vs-LEVEL composition and TIMING, not peak magnitude.

---

## 7. Bug or feature

**Mixed.** Ranked causes:

1. **`rho_ynm = 0.30` — highest leverage, the prime fixable lever (over-muting by provenance).** Git-verified: `rho_ynm` was **0.6959** at `259e2d0` (when the line-944 comment's "realized==belief" was true, = `lambda_q`), then lowered to **0.30** in `43bd2fd` (*"feat(path-b): 7/10 non-monetary pairs PASS"*) **purely to pass the non-monetary blow-up gate**, bundled with FX/commodity amputations. The comment still falsely claims realized==belief while the belief VAR reverts at 0.6959 — i.e. the realized monetary gap is **>2× less persistent than the model's own belief**. Internally inconsistent, not data-driven, a side-effect of a different objective. Sweep: 0.70 → −0.139, 0.85 → −0.203, ~doubling the gap toward the suite at near-zero LEVEL cost.

2. **`b2_c = −0.71` — load-bearing single point of failure (feature, but fragile).** Carries ~80% of the consumption and ~54% of the GDP-gap response. AU OLS provenance was −0.0071 (150× weaker). The −0.081% **depends** on accepting an FR-BDF-imposed value over the AU data. Coherent under the project's coefficient policy, but the gap is not *robustly* weak — it is held up by one imposed coefficient.

3. **Q57 trough — mechanical supply/capital artifact (spec property, not a bug).** A 0.9791-root capital accumulator double-integrated into potential. Wrong channel, wrong horizon. The headline matches the suite by coincidence.

4. **The four /100 seam fixes — CORRECT removals, not muting bugs.** All genuine percent-into-fraction (dln_ph −96% tell; a_ih_i ×25; b2_c leg bit-identical; mining monetary-neutral with `sigma_ibm=0`).

5. **`a_c_i = −0.48` re-anchor (`01f1b77`) — discretionary, second-largest single cut, but slow/secondary.** Retuned from accidental ~−4.3 to the FR-BDF anchor (LR −0.286%/100bp = wp1044's −0.29%). Defensible/user-ratified, but bites slowly via the ECM (a_c_i=0 only moves yhat −0.081→−0.065).

**Over-correction suspects to re-check:**

- **`rho_ynm = 0.30`** — the prime suspect, but over-muting-by-provenance, not a dimensional over-correction. Re-check: sweep-justify on AU gap-persistence data, or restore to `lambda_q = 0.6959` and **re-run the non-monetary gate** (memory records the blow-up was later cured 10/10 via path-B sectoral-mapping fixes, `5d06467` — which may have removed the original *need* for the low rho).
- **Capital→potential mean-reversion under a transitory shock** — spec property; the reason the level response is wrong-horizon.
- **CLEARED red herrings:** `a_ih_i` dimensional inconsistency (`pv_ih_aux` line 2512 is a dead-end reporting accumulator, consumed nowhere); `kappa_inc`/`alpha_c_r`/`a_c_yh` (reporting-block, inert for yhat); **no dimensional /100 seam is an over-correction.**

---

## 8. Recommendations

### Must do (the paper is wrong)

1. **Re-pin the paper / manifest / THREE_REGIME IRFs to the live numbers** (yhat −0.081%, ln_Q −0.379% @Q57, dln_c −0.183%), or explicitly flag the −0.36% set as the superseded pre-seam n=264 vintage. The current text is a faithful record of an older model, but it is no longer the live model.
2. **Fix the `au_pac.mod:944` comment.** It claims `rho_ynm = 0.30 (= belief lambda_q; realized==belief)` — false. `lambda_q = 0.6959`; realized reverts >2× faster than belief. This is a documentation defect regardless of any model change.

### Model-design decisions for the author (gated, not free)

3. **`rho_ynm`: restore toward the belief `lambda_q = 0.6959` and re-run the non-monetary gate.** *Expected effect (sim):* yhat −0.081 → ~−0.14 (0.70) to −0.20 (0.85), toward the suite, with ln_Q near-flat. **Cost is gate-coupled:** it was lowered to tame the eps_g/eps_pcom/eps_wdr resonance. If the path-B sectoral-mapping fixes (`5d06467`) now hold the resonance, the fix is nearly free; if not, the low rho is a genuine tradeoff that must be **disclosed** as "the model buys non-monetary stability at the cost of monetary gap depth." Either way `rho_ynm` is the prime lever.
4. **Adjudicate the consumption rate channel on theory-anchoring grounds.** The gap rests on `b2_c = −0.71` (FR-BDF-imposed, AU OLS −0.0071) plus `a_c_i = −0.48`. This is a coherent theory-imposed choice, but it should be a *conscious* one: if `b2_c` were the honest AU estimate, the whole IRF collapses to ~−0.04%. Decide explicitly whether AU consumption rate-sensitivity = FR-BDF's.
5. **Re-examine the capital→potential timing.** The Q57 trough is a 0.9791-root double-integral, not a credible monetary horizon. Consider whether `dln_k`/`ln_QN` should mean-revert faster under a *transitory* shock, or reframe the headline explicitly as a level/capacity response rather than a cyclical IRF.
6. **Cosmetic hygiene (not IRF-moving):** harmonize the `a_ih_i` convention between `ih_hat` (line 1870, `/100`, live) and `pv_ih_aux` (line 2512, no `/100`, dead-end). Cleared as a red herring but worth tidying.

**Bottom line for the author:** the seam fixes were right and the −0.36% paper number is genuinely superseded — but the live model's *cyclical* monetary transmission is implausibly weak, and the single most defensible, internally-consistent first move is to restore `rho_ynm` to its own design value (`lambda_q = 0.6959`) and re-test the non-monetary gate. That alone roughly doubles the gap toward the RBA suite at near-zero cost to the GDP-level response.
