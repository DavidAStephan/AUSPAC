<!-- model-sha1: 02d7646888d7d21b6b10e87bee0508e1c607019f | repo-head: 08de1b88 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

# AUSPAC standard-shock IRFs vs ECB-BASE (WP 2315) and ECB-(RE)BASE (WP 2965)

**Question asked:** compare AUSPAC's standard shock impulses under REGIME=0 and REGIME=2 with
ECB-BASE (backward/VAR ≈ our REGIME=0) and ECB-(RE)BASE (expectation-swap ≈ our REGIME=2), flag
large differences — particularly the MCE↔VAR **ordering** — and list what needs investigating.

> ⚠ **VINTAGE NOTE, added 2026-08-19.** Every AUSPAC number in this document is the **2026-08-18
> §1.-57 vintage** and is now **[superseded]** as a measurement — five promotions have landed since
> (§1.-58/-59 investigation, §1.-60 symmetric FX + `phi_g` retirement + ESAT re-fit, §1.-61
> `kappa_pac_n`). The **current** shock matrix is
> [`research/comparators/standard_shocks_2026-08-19/auspac_shock_matrix.txt`](../standard_shocks_2026-08-19/auspac_shock_matrix.txt),
> alongside the 10-shock battery. The *analysis* below — the comparison method, the reference-model
> reads, and §7's ranked findings — remains the record of how the divergences were diagnosed, and
> §1.-59/-60/-61 record which of them were acted on (notably: the §6 "fan matches ECB" resolution
> was later RETIRED once §1.-59 measured that the match ran through the FX spec asymmetry).

**AUSPAC numbers** are live, generated this session by
[ecb_shock_matrix.m](ecb_shock_matrix.m) → [auspac_shock_matrix.txt](auspac_shock_matrix.txt)
(three regimes × seven shocks, levels and annualised rates, run log
[run_log.txt](run_log.txt)). They reconcile with `dynare/pins/CURRENT_IRF_PINS.txt` where the two
overlap. `[stated]`

**ECB numbers** are **figure reads** off `references/ecb-base.pdf` Figs D.3/D.7/D.8/D.9 (pp.111,
115–117) and `references/ecb-re-base.pdf` Figs 2/3/10/12 (pp.34, 35, 42, 44). Read to roughly
±0.02 on the output panels, worse on the compressed ones. Every ECB figure number below is
`[inferred]` in that sense — treat orderings and ratios as solid, third decimals as not.

---

## 0. Three things that had to be fixed before the comparison was even like-for-like

1. **The pin file's conditional-shock section reports `dln_c`/`dln_ib`/`dln_x`/`dln_m` — quarterly
   GROWTH rates. Every ECB figure plots LEVEL deviations.** Comparing them directly is a category
   error (it makes our investment response look ~8× too small). The matrix here reports levels.
2. **Rates.** Pins are `%/q`; all ECB panels are annualised pp. Everything below is ×4.
3. **The pins' "foreign demand" line is the wrong shock for this comparison.** It uses `eps_q_us`,
   which shocks `yhat_us` — a *transitory US output GAP*, AR(0.8057), half-life ~3q
   (`au_pac.mod:2252`). ECB-BASE Fig D.8 is a **permanent +1% world-demand LEVEL** shock. The
   AUSPAC analogue is **`eps_wdr`** (`ln_wdr` is I(1), `au_pac.mod:2859-2861`, so a one-off
   `eps_wdr = 0.01` *is* a permanent +1% level). Both are now measured.

## 1. Regime mapping — REGIME=2 is exactly ECB-(RE)BASE's reference case

| AUSPAC | forward objects | ECB-(RE)BASE setting |
|---|---|---|
| REGIME=0 | none (all five PVs on frozen-h belief VAR) | **Backward** (the ECB-BASE WP2315 original) |
| **REGIME=2 HYBRID** | `pv_i`, `pv_i_uip`, `pv_r_lh` — financial + FX only (`au_pac.mod:56-61`) | **"Backward with financial and UIP MCE"** — WP2965's *own reference benchmark* |
| REGIME=1 | all five | **Full MCE** |

WP2965 has no exact analogue of *its* "Hybrid MCE" in AUSPAC (that adds forward wage/price setting
without forward permanent income; our REGIME=1 jumps straight to both). So the clean pairings are
R0↔Backward and **R2↔Backward-with-financial-and-UIP-MCE**, which is the pairing the user asked
for and the one WP2965 itself treats as the reference. `[stated]`

---

## 2. Monetary shock, 100bp — the headline table

Troughs (level, % dev), annualised pp for rates. ECB-(RE)BASE columns are Fig 2/Fig 3 reads.

| | **AUSPAC R0** | **ECB Backward** | | **AUSPAC R2** | **ECB Bwd+fin+UIP** | | AUSPAC R1 | ECB Full MCE |
|---|---|---|---|---|---|---|---|---|
| GDP | **−0.362** | −0.66 *(BASE: −0.53)* | | **−0.376** | **−0.50** | | −0.354 | −0.44 |
| Consumption | −0.589 | −0.30 *(BASE −0.28)* | | −0.597 | −0.27 | | −0.551 | −0.22 |
| Business investment | −2.13 | −3.3 *(BASE −2.15)* | | −3.00 | −3.2 | | −3.69 | −2.6 |
| Employment | −0.381 | −0.15 *(BASE −0.255)* | | −0.389 | −0.12 | | −0.195 | −0.08 |
| Potential GDP | −0.125 | −0.25 | | −0.171 | −0.19 | | −0.205 | −0.15 |
| Imports | −0.654 | *(BASE −0.73)* | | −0.746 | — | | −0.712 | — |
| Exports | **+0.252 @Q20** | *(BASE −0.39)* | | −0.152 | — | | −0.173 | — |
| GDP deflator infl. | −0.260 | −0.115 *(BASE −0.325)* | | −0.175 | −0.11 | | **−0.437** | −0.07 |
| CPI/HICP infl. (y/y) | −0.171 | −0.15 | | −0.127 | −0.13 | | −0.245 | ~−0.10 |
| Wage inflation | −0.404 | *(BASE −0.30)* | | −0.405 | −0.13 | | **−0.822** | −0.11 |
| **10-year rate** | **+0.058 @Q21** | **+0.27 hump @Q7** *(BASE +0.245 @Q4)* | | **+0.255 @Q1** | **+0.15 @Q1→+0.05** | | +0.299 @Q1 | +0.22 @Q1 |
| Nominal FX | −0.603 | −0.85 | | −0.382 | −2.4 | | −0.525 | −2.4 |

### 2.1 The ordering divergence

**ECB, GDP trough:** Backward −0.66 → Backward+UIP −0.62 → **Backward+fin+UIP −0.50** → Hybrid MCE
−0.54 → Full MCE −0.44. Monotone dampening in the forward direction, and WP2965 states the
mechanism explicitly (p.19): financial MCE gives *"a more abrupt repricing in the yield curve which
unwinds gradually, as opposed to the hump-shaped response of the VAR-based expectations. The NFC
cost of financing … would then increase **less** … reflected in the slightly **dampened** response
of expenditures and GDP."* Total spread **0.22 pp = 33%**.

**AUSPAC, GDP trough:** VAR −0.362, **HYBRID −0.376**, MCE −0.354. Total spread **0.014 pp = 4%**.

Two distinct divergences:

- **(D1) The sign of the VAR→HYBRID step is reversed.** ECB's financial-MCE swap makes the
  contraction **24% shallower**; ours makes it **4% deeper**. This is the ordering question in the
  prompt, and it is the one that has a clean mechanical cause (§2.2).
- **(D2) The whole regime fan is ~8× too compressed.** 4% vs 33%. AUSPAC's expectation regime is
  nearly irrelevant for output; in ECB-(RE)BASE it is the paper's entire subject.

MCE-shallowest **agrees** with ECB-(RE)BASE in sign (and with FR-BDF), which register §1.-56
already treats as the family-consistent outcome. That part is fine. Note also that §1.-56 was right
to demote the depth ranking to informational: at a 0.014 pp spread it cannot carry a ruling — but
the *ECB comparison* does not turn on the ranking, it turns on the **step size and its sign**,
which is a different and much larger object.

### 2.2 Mechanism: our backward long rate barely responds to policy

This is the single most consequential number in the comparison.

| 10y response to 100bp, annualised pp | AUSPAC | ECB |
|---|---|---|
| Backward / VAR | **+0.058** (peak, at **Q21**; **−0.004 @Q4, −0.026 @Q8**) | **+0.245…+0.27**, hump-shaped, peak Q4–Q7 |
| Financial MCE | +0.255 on impact, unwinding | +0.15 on impact, unwinding |

In ECB-BASE the backward long rate rises *more* than the MCE one over the first two years, so
swapping to MCE **lowers** cumulative financing costs → dampening. In AUSPAC the backward long
rate is **4–5× smaller than ECB's and actually negative through Q8**, so swapping to MCE **raises**
financing costs → our HYBRID is deeper. D1 is fully explained by this one channel. `[stated]`

Two candidate causes, both visible in the model:

- **`beta1_tp = 0`** (`au_pac.mod:1242`, "unidentified in AU data"). ECB-BASE credits its long-rate
  hump jointly to the expectation hypothesis **and** an endogenous term premium: *"both term premia
  and risk spreads are affected by expectations on future output gaps. Higher interest rates point
  to a negative output gap and consequently **higher** premia and spreads"* (WP2315 p.47). AUSPAC
  ships that channel inert. `[stated]`
- **⚠ The counter-cyclical premium enters with the opposite sign to the source it cites.**
  `au_pac.mod:2748`: `i_10y = i_10y_eh − chi_i10y_u*(100*u_gap(-1)) − chi_i10y_pv*(100*pv_u_gap)`,
  commented as *"ECB-BASE WP2315 p.37/48 term premia on expected output gaps"*. A tightening raises
  `u_gap`, so both terms **subtract** from the long rate — where ECB-BASE's premia **add**. Both
  stories are defensible in isolation (ours is sovereign flight-to-quality, theirs is a
  risk/term premium on private financing), but they are opposite-signed and the AUSPAC comment
  cites the ECB text for the sign the ECB text does not carry. Not adjudicated here — flagged.
  Note this term is exactly what §1.-48/§1.-56 spent two rulings taming in REGIME=1; the finding
  here is about **REGIME=0**, which those rulings did not examine.

**Corroborating evidence the register already holds:** §1.-48 anchors the 10y at **+20–40bp per
+100bp cash surprise** from AU event studies and uses that band to adjudicate the forward regimes
(both pass: +0.255, +0.299). **The production regime, at +5.8bp, is 3–7× BELOW that same band**,
and the register's own table prints the number without remarking on it. ECB-BASE's backward
+24.5bp lands inside the AU band. `[stated]`

### 2.3 Second ordering divergence — on the nominal side, and it is bigger

ECB (WP2965 p.20, and FRB/US in their Fig 1): *"Model-consistent expectations, in both models, lead
to a reduced response of output and respectively create a **lower response of inflation**."*
Their GDP deflator goes −0.115 (backward) → −0.07 (Full MCE), i.e. **−39%**.

AUSPAC goes the other way, hard:

| | VAR | MCE | change |
|---|---|---|---|
| GDP deflator (piQ) | −0.260 | −0.437 | **+68%** |
| CPI y/y | −0.171 | −0.245 | +43% |
| **Wage inflation** | −0.404 | **−0.822** | **+104%** |

So AUSPAC's full-MCE reproduces the ECB's *output* dampening but **doubles** the nominal response
where the ECB halves it. Prime suspect `[inferred]`: the wage curve's `kappa_w · pv_u_gap` term —
§1.-48 measured the full-MCE `pv_u_gap` at **3.27×** the belief-VAR literal, and resolution C
deliberately left the *wage* curve on the MCE object while re-pointing only the premium to the
belief literal. **§1.-48 recorded that the wage curve "re-equilibrates benignly (pi_w peaks nearly
regime-identical)". At this vintage it does not: −0.404 vs −0.822 is 2.0×.** Either that changed
after the 08-14 to 08-18 promotions or the two measurements are not the same object; it needs
re-checking before §11.1 or the RDP quotes regime-invariance of the wage response. `[stated]`

### 2.4 Composition: our demand mix responds nothing like ECB's

Ratios to the GDP trough, which are unit-free and immune to the figure-read error:

| trough ratio | AUSPAC R0 | AUSPAC R2 | ECB-BASE | ECB-(RE)BASE bwd |
|---|---|---|---|---|
| Consumption / GDP | **1.63** | 1.59 | 0.53 | 0.45 |
| Bus. investment / GDP | 5.9 | 8.0 | 4.1 | 5.0 |
| Employment / GDP | **1.05** | 1.04 | 0.48 | 0.23 |

- **Consumption falls ~3× more, relative to GDP, than in either ECB model.** Register memory
  records this ratio (1.69 at the time) as checked against the FR-BDF family and judged conformant,
  and as "composition-capped". That verdict is about FR-BDF; against **both** ECB vintages the same
  ratio is a 3× outlier. Both can be true — but the RDP benchmarks against ECB-BASE as well, so the
  disclosure should say which peer the ratio matches.
- **Employment falls roughly one-for-one with GDP** (Okun elasticity ≈1.0), vs 0.23–0.48 in ECB.
  Memory has "the employment 2.1× gap is INTRINSIC to the frozen h-vector" — consistent, and this
  is the cross-model measurement of the same thing. Investment is in the ECB range in R0 and
  drifts above it in the forward regimes.

### 2.5 FX: our forward regimes move the currency *less*, ECB's move it *much more*

ECB: turning on UIP MCE takes the appreciation from −0.85% to **−2.4%** (2.8× larger, and it
becomes an impact jump). AUSPAC: −0.603 (VAR) → −0.382 (HYBRID) / −0.525 (MCE) — the forward
regimes are **smaller**, and all three are 3–6× below ECB's MCE magnitude. Additionally AUSPAC R0
carries a **two-phase reversal** (appreciation −0.603 @Q7, then depreciation **+0.466 @Q20**,
ratio 0.79) which has no counterpart in any ECB figure — theirs revert monotonically to zero. That
overshoot is what turns our R0 export response **positive** (+0.252 @Q20) where ECB-BASE's exports
are −0.39 throughout. `[stated]`

---

## 3. The other three ECB-BASE standard shocks (vs REGIME=0)

### 3.1 Term premium, 100bp (ECB-BASE Fig D.7)

| | AUSPAC R0 | AUSPAC R2 | ECB-BASE |
|---|---|---|---|
| GDP | −0.453 @Q8, **+0.001 on impact** | −0.263 @Q8 | **−0.27 on impact**, → −0.10 plateau |
| Bus. investment | **−5.30** | −4.58 | −0.60 |
| Exports | −0.714 | −0.175 | −0.80 on impact |
| FX | −1.46 @Q7 | −0.467 @Q2 | **−4.0 on impact** |
| Employment | −0.470 | −0.260 | −0.09 |

- **⚠ The term-premium shock is disproportionately potent on investment.** Relative to the same
  model's own monetary shock, ECB's TP shock moves investment **0.28×** as much; AUSPAC's moves it
  **2.5×** — a **9× discrepancy in relative potency**. In AUSPAC the term premium, not the policy
  rate, is the dominant investment driver. This is the mirror image of §2.2: `eps_tp` puts the full
  +1.00pp into `i_10y` by construction, while `eps_i` puts in only +0.058pp.
- **Impact-quarter transmission is absent in R0** (GDP +0.001%, FX +0.011%) where ECB's is
  impact-*dominated* via the instantaneous FX jump. Expected given `rho_s = 0.775` and a backward
  FX, but even R2/R1 impact FX (−0.03/+0.02) is nowhere near ECB's −4%.

### 3.2 Permanent +1% world demand (ECB-BASE Fig D.8) — measured with `eps_wdr`

| | AUSPAC R0 (`eps_wdr`) | ECB-BASE |
|---|---|---|
| GDP | +0.198 @Q60, still rising | **+0.175, permanent** |
| Exports | **+0.391** | **+0.95** |
| Imports | +0.247 | +0.43…+0.56 |
| Employment | +0.025 | +0.075 |
| **Output gap** | **+0.011 (≈0)** | opens (their text) |
| GDP deflator | **+0.002** | **+0.035, permanent** |
| Policy rate | +0.027 | +0.06 |

The **GDP** multiplier matches well. Two structural differences underneath it:

- **Our export elasticity to world demand is 2.4× smaller** (+0.39 vs +0.95). Cause is visible and
  deliberate: `ln_x_eq` (`au_pac.mod:2864`) loads `beta_x·ln_wdr` only on the **non-resource,
  non-agricultural share**; resource exports are tied to `ln_QN_m` (capacity), not world demand.
  Defensible for Australia — but it should be *stated* rather than left to be discovered.
- **⚠ Our world-demand boom is inflation-neutral by construction.** Potential rises +0.196 against
  output's +0.198, so no output gap opens and the deflator moves +0.002pp — while ECB-BASE gets a
  permanent +0.035pp and a policy response. The absorber is the `kappa_xq` export-capacity leg
  (`au_pac.mod:2354/2411`), which routes permanent world demand into market potential essentially
  one-for-one. Whether the absorption should be that complete is a live question, not a settled one.

For contrast, the shock the pins actually carry (`eps_q_us`, transitory US gap) gives GDP +0.060
@Q4 — a third of the ECB number, but it is a different experiment and should not be cited against
Fig D.8.

### 3.3 Cost-push (ECB-BASE Fig D.9)

Shock normalisations differ (ECB: +1pp on annual GDP-deflator inflation; AUSPAC: 1pp on
`eps_pQ_nm`, which lands +2.66pp annualised on `piQ` at impact), so **only signs and profiles are
comparable**, not levels.

| | AUSPAC R0 | ECB-BASE |
|---|---|---|
| Output | gap **+0.083 @Q5**, level −0.090 @Q12 | **−0.17 @Q8**, negative throughout |
| Employment | **−0.077 @Q18** | **+0.19 @Q18** |
| Bus. investment | −2.30 @Q3, then **+1.13 @Q8** | −0.53 @Q11, no sign flip |
| Dwelling investment | **+0.66 @Q4** | (n/a) |
| FX | +1.28 (depreciation) | +0.60 (depreciation) ✔ same sign |
| Policy rate | +0.034 | **+0.37** |

- **⚠ Three sign divergences**: our output *gap* rises where ECB's output falls; our employment
  falls at the horizon where ECB's rises (their channel is the real-wage fall raising labour
  demand); our business investment flips sign inside 8 quarters. None of these is proof of a
  defect — different shock object, and AU has a mining VA deflator in the middle of it — but three
  sign disagreements on one shock is worth a deliberate look.
- **The policy response is ~14–28× weaker** per unit of inflation (0.034pp of policy rate against
  +1.27pp annualised `pi_au` on impact, vs ECB's +0.37 against +1.0). Mechanically explained and
  **already known to the project**: `alpha_i = 0.3001` (`au_pac.mod:1153`, an estimate, below the
  Taylor principle) combined with `lambda_i = 0.9576` smoothing; there is a `STRONG_TAYLOR=1`
  variant at 1.04 (`:1155`) that is off in production. Recording it here because it is the largest
  single policy-block difference from both ECB models.

### 3.4 Fiscal and commodity — no problem found

- **Government consumption.** `eps_g` peaks `ln_G` at +2.55% @Q4 = **+0.51pp of GDP** at
  `w_gc = 0.20`; GDP peaks +0.519% @Q4 → **implied peak multiplier ≈ 1.0** (impact-quarter version
  ≈0.91). ECB-(RE)BASE Fig 12 (sustained 1%-of-GDP) peaks ≈1.15. Different shock persistence, but
  the same neighbourhood. No flag.
- **Commodity price +10%.** Not a like-for-like: ECB's Fig 10 is an *imported oil* price rise (a
  terms-of-trade **loss**, GDP −0.13, HICP +0.27pp), AUSPAC's `eps_pcom` is an *export* commodity
  price rise (a terms-of-trade **gain**, GDP +0.274, CPI y/y +0.174pp, FX −1.25 appreciation). The
  mirror-imaging is correct and the CPI magnitudes are the same order. No flag — but the RDP should
  not present these as comparable panels.

### 3.5 A systematic difference across every shock: no impact-quarter transmission in R0

ECB-BASE impact-quarter GDP: −0.10 (monetary), −0.27 (term premium), +0.12 (world demand), −0.05
(cost-push). AUSPAC REGIME=0: −0.007, +0.001, −0.000, +0.006 — **one to two orders of magnitude
smaller**, so every AUSPAC profile is displaced roughly 1–2 quarters later than its ECB counterpart.
This follows from all-lagged PAC/EC specifications plus a backward FX, and it is not obviously
wrong, but it is the reason peak *timings* line up better than the early quarters do.

---

## 4. Ranked investigation list

**P1 — The REGIME=0 long-rate response to policy (+5.8bp per 100bp).** Causes D1 directly, is 4–5×
below ECB-BASE's backward, and sits 3–7× below the AU event-study band (+20–40bp) that register
§1.-48 uses to adjudicate the *other* two regimes. Decompose `i_10y = i_10y_eh − chi_i10y_u·u_gap
− chi_i10y_pv·pv_u_gap` under `eps_i` in R0 and report the three terms separately; then ask whether
the belief-VAR `pv_i` under-transmits the live `lambda_i = 0.9576` rate persistence (the console
value at that persistence is ≈+0.42pp annualised, ~7× what we get). **Do not** re-open the §1.-56
depth ruling — this is a magnitude question in the production regime, which that ruling does not
cover.

**P2 — The sign of the counter-cyclical long-rate premium vs its cited source.** `au_pac.mod:2748`
subtracts a premium in a downturn and cites ECB-BASE p.37/48, whose text has premia *rising*.
Adjudicate the AU evidence (sovereign flight-to-quality vs term/risk premium — they are different
objects and AUSPAC may want both), and either re-point the comment or re-sign the term. Note that
`beta1_tp = 0` currently means the *only* cyclical long-rate channel is this one.

**P3 — Full-MCE nominal amplification (wage inflation 2.0× the VAR regime).** Directly contradicts
the ECB/FRB-US family result ("lower response of inflation" under MCE), and appears to contradict
§1.-48's own record that `pi_w` peaks nearly regime-identically. Re-measure `kappa_w · pv_u_gap`
vs `pv_u_gap_mce` at the current vintage and decide whether resolution C should extend to the wage
curve as it did to the premium.

**P4 — Term-premium vs monetary relative potency on investment (9× vs ECB).** Falls out of P1: if
the monetary long-rate response is repaired, the ratio moves toward the ECB's ~0.3–4 band on its
own. Re-check after P1 rather than tuning the investment block.

**P5 — The REGIME=0 FX two-phase reversal (+0.466% depreciation @Q20, 79% of the appreciation).**
Absent from every ECB figure and it flips the sign of our export response by Q20. `rho_s = 0.775`
plus the belief-PV loading is the place to look. This is a *shape* defect, not a sign defect — the
existing `fx_ok` gate only tests Q1–12 appreciation and passes.

**P6 — Consumption/GDP = 1.6 and Employment/GDP = 1.05, both ~3× ECB.** Not necessarily wrong
(FR-BDF-conformant per the family check), but the RDP benchmarks against ECB-BASE too. Decide which
peer the disclosure claims, and state it.

**P7 — Should a permanent world-demand boom really open no output gap?** `kappa_xq` absorbs it into
market potential essentially one-for-one (+0.196 potential vs +0.198 output), so the deflator moves
+0.002pp against ECB-BASE's permanent +0.035pp. Also: an AU-relevant world-demand boom would
plausibly move `pcom` too, which this experiment holds fixed.

**P8 — Cost-push profile: three sign disagreements** (output gap up, employment down at Q18,
business investment flipping −2.30 → +1.13). Worth one deliberate read of the `pQ_nm` → real-side
chain before the RDP shows a cost-push panel.

**P9 — Housekeeping in the pins/paper, cheap:**
(a) add **level** responses (`ln_C`, `ln_IB`, `ln_X`, `ln_M`, `ln_N`) to the conditional-shock
section of `repin_irf.m` — the current `dln_*` lines cannot be compared to any reference model;
(b) add **`eps_wdr`** as the world-demand pin and stop presenting `eps_q_us` as the foreign-demand
benchmark;
(c) emit the conditional shocks for R1/R2, not R0 only — the regime question cannot be asked of
the pins as they stand.

---

## 5. What did *not* diverge

Worth recording, because these were the plausible failure points:

- **MCE-shallowest on output agrees with ECB-(RE)BASE** (and FR-BDF). The direction of the full-MCE
  step is right; only its size (−2% vs −33%) and the nominal side are wrong.
- **Fiscal multiplier ≈1.0** vs ECB's ≈1.15.
- **World-demand GDP multiplier** +0.198 vs +0.175.
- **Imports on the monetary shock** −0.65 vs ECB-BASE −0.73.
- **Business investment in R0** −2.13 vs ECB-BASE −2.15.
- **Commodity/oil mirror-imaging** is correct in sign and order of magnitude.
- **The §11.1 ruled property** (every component falls, 10y rises, all three regimes) holds in this
  independent measurement.

---

## 6. RESOLUTION ADDENDUM (same day, register §1.-57)

The principal mandated an alignment pass on this document's findings. Implemented in
[../ecb_alignment_2026-08-18/](../ecb_alignment_2026-08-18/ECB_ALIGNMENT_IMPLEMENTATION_2026-08-18.md):
`a1_i` 0.85→0.93 (FR-BDF's E-SAT persistence) + LR-preserving rule-leg rescale + full h_pac/pv
regen + Leg-D `kappa_w` re-pin (417.24→280.23) + `chi_i10y_pv` 1.00→0. Post-change
(`auspac_shock_matrix.txt` regenerated at the new vintage; pre-change run preserved as
`auspac_shock_matrix_BASELINE_prefix.txt`):

- **P1 RESOLVED.** R0 10y +0.209 ann @Q2 (+0.167 @Q4), inside the AU band, ECB-shaped. All three
  regimes' 10y now in-band (+0.209/+0.295/+0.251).
- **§2.1 (D1+D2) RESOLVED.** Fan now VAR −0.487 | R2 −0.379 (−22%) | R1 −0.322 (−34%) vs ECB's
  −24%/−33%. Ordering AND spread match the family.
- **§2.3 RESOLVED.** pi_w R1/R0 = 1.06× (was 2.04×), front-loaded; pi_au R1 < R0 — the family
  pattern. P3 transport rejected as unnecessary (see implementation doc §4).
- **P2 RESOLVED.** chi_i10y_pv retired to 0 (unidentified + band-rejected + family-contradicted);
  the WP2315 miscitation on the i_10y equation fixed.
- **P4 largely RESOLVED downstream:** TP-vs-monetary relative potency on investment now
  −4.25/−3.54 ≈ 1.2× (was 2.5× vs ECB's 0.28×) — the monetary side caught up; residual gap is the
  TP shock's own strength, unreviewed.
- **P5 largely RESOLVED:** R0 two-phase ratio 0.79→0.33; the export sign flip is gone
  (ln_X −0.573 @Q9, was +0.252 @Q20; ECB-BASE −0.39).
- **P6 moved:** C/GDP trough ratio 1.63→1.57, N/GDP 1.05→1.17 (ECB ~0.5) — still open, disclosure
  decision owed.
- **NEW disclosure:** y/y CPI trough −0.271 vs the RBA comparator band −0.10..−0.25 (8% past the
  deep edge; first-year −0.128 inside). Adjudication owed.
- **P7, P8, P9** untouched — still open as §4 lists them.

---

## 7. POST-FIX RE-READ — what is still worth investigating (2026-08-18, after §1.-57)

The repair changed every number, so the §4 list was re-derived at the new vintage and FR-BDF was
given a proper leg (this document originally leaned on ECB and treated FR-BDF second-hand).
Ranked, highest first.

### A1 ⚠⚠ THE TWO REFERENCE MODELS DISAGREE, AND WE HAVE PICKED A SIDE (new, and it corrects a cited claim)

| step (output trough) | AUSPAC | ECB-(RE)BASE | FR-BDF |
|---|---|---|---|
| VAR → Hybrid (**financial** forward) | **−22%** | **−24%** | **+89%** |
| Hybrid → MCE (**non-financial** forward) | −15% | −12% | −32% |
| VAR → MCE (net) | **−34%** | **−33%** | **+28%** |

Both references agree the *non-financial* step dampens. They disagree on the *financial* step —
and that is exactly the step §1.-57 changed. FR-BDF wp736 §6.2 is explicit: *"the GDP response in
the Hybrid case is larger than in the VAR-based case … forward-looking financial variables create
an **amplification** effect."* ECB-(RE)BASE p.19 is equally explicit the other way (*"dampened
response of expenditures and GDP"*). AUSPAC now reproduces ECB on both steps to within 3pp.

⚠ **A cited claim was wrong and is corrected in this pass.** `repin_irf.m` and RDP §11.1 both
recorded that *"FR-BDF gets MCE-SHALLOWEST legitimately (wp736 Fig 6.2.2/A.2)"*. It does not: the
wp736 peaks are VAR-based **0.148** < MCE **0.19** < Hybrid **0.28**, so FR-BDF's shallowest regime
is **VAR-based**, and MCE is shallower only than Hybrid. §1.-48 used that misreading as part of its
warrant. The *conclusion* (depth ranking is informational, not ruled) survives and is arguably
strengthened by the disagreement — but the citation must not license any particular ordering.

**Worth investigating:** which configuration AUSPAC *should* have is a live question, not settled by
this pass. It turns on whether the belief satellite over- or under-predicts the policy path relative
to model-consistent pricing — a property of the satellite, not of the model class. See A2, which
suggests our answer is currently incoherent.

### A2 ⚠⚠ WE GET ECB'S ORDERING THROUGH A DIFFERENT CHANNEL THAN ECB DOES (new)

ECB's dampening comes from the **long rate**: its backward 10y humps *above* the MCE one, so
financial MCE lowers cumulative financing costs. **Ours does not do that.** Post-fix the R0 10y
(+0.209) is still *below* R2 (+0.251) and R1 (+0.295) — the FR-BDF configuration, which should
*amplify*. The ordering is instead delivered by the **FX/trade channel**:

| 100bp eps_i | R0 backward | R2 fin-MCE | R1 full MCE |
|---|---|---|---|
| `s_gap` (appreciation) | **−1.330** | −0.386 | −0.482 |
| `ln_X` (exports) | **−0.573** | −0.148 | −0.170 |

Our backward FX moves **3.4× the forward FX**. Both references have it the other way round:
ECB-(RE)BASE's UIP-MCE appreciation is **2.8× larger** than its backward one (−2.4 vs −0.85), and
FR-BDF's forward-financial exports move **4× more** than VAR-based (+0.70 vs +0.17). So AUSPAC is
the only one of the three whose *backward* regime has the strongest exchange-rate channel — and
that, not the financing cost, is what makes R0 deepest. Right answer, different mechanism.
`pv_i_uip` is built from the same belief companion that §1.-57 re-tuned, so this is the obvious
place to look next.

### A3 ⚠ INVESTMENT'S **LONG-RATE** ELASTICITY IS ~9× ECB'S, ITS POLICY-RATE ELASTICITY ONLY 1.6× (sharpened P4)

Per unit of the rate that actually moves in each experiment:

| | AUSPAC | ECB-BASE | ratio |
|---|---|---|---|
| `ln_IB` per +1pp **10y** (eps_tp) | **−5.31 %/pp** | −0.60 %/pp | **8.8×** |
| `ln_IB` per +1pp **policy** (eps_i) | −3.54 %/pp | −2.15 %/pp | 1.6× |

So the anomaly is specifically the **10y → WACC → `uc_k` → `ib_hat`** chain, not investment's
overall rate sensitivity. It is unchanged by §1.-57 (`eps_tp` bypasses `pv_i`, hitting `i_10y`
directly) and it is why our term-premium shock is 9× ECB's on investment (−5.31 vs −0.60) while our
monetary shock is only 1.6× theirs. Look at `omega_coe`/`omega_lb`/`omega_bbb` and the `uc_k`
loading. **This is now the largest single unexplained magnitude gap in the comparison.**

### A4 ⚠ OUR MONETARY IRF CONTAINS AN ENDOGENOUS FISCAL EXPANSION; ECB's DOES NOT (new)

ECB-BASE §4.2: *"All impulse response functions are computed under **exogenous fiscal** and external
blocks."* AUSPAC's are not: on a 100bp tightening `ln_G` rises **+0.927% @Q14** (≈ +0.19pp of GDP at
`w_gc = 0.20`), via `phi_g = −0.1` in the `dln_g` law, with a second stabiliser in the `tau_G`
transfer rule (`alpha_tauG_y = 0.05`). Both are **calibrated, not estimated**. Two consequences:
the peer comparison is not like-for-like (ours has a stabiliser theirs switches off, so our
contraction is *understated* relative to the comparator), and a live channel of that size has never
been tested. Cheap first step: re-run the monetary IRF with `phi_g = 0` and `alpha_tauG_y = 0` and
report the difference as a disclosed comparability adjustment.

### A5 EMPLOYMENT IS THE LARGEST REMAINING COMPOSITION OUTLIER (was P6, re-measured)

Trough ratios to GDP, post-fix R0, against both references:

| ratio | AUSPAC | ECB-BASE | ECB-(RE)BASE | FR-BDF |
|---|---|---|---|---|
| C / GDP | 1.44 | 0.53 | 0.45 | **1.05** |
| IB / GDP | **6.7** | 4.1 | 5.0 | 4.5 |
| **N / GDP** | **1.08** | 0.48 | 0.23 | — |

Consumption is now clearly FR-BDF-shaped (1.44 vs their 1.05) rather than ECB-shaped — which
retires the P6 framing: the right disclosure is *"FR-BDF-like, ~3× ECB"*, not *"outlier"*.
Investment sits above **both**. Employment/GDP ≈ 1 (an Okun elasticity of ~1 against a conventional
~0.5) remains 2–4× the family and is the one to chase — memory records it as intrinsic to the frozen
`h_pac_n_nm` vector, which is a testable claim.

### A6 P7 WORLD DEMAND — UNCHANGED, STILL OPEN

A permanent +1% world-demand shock opens **no output gap** (+0.010 @Q4) and moves the deflator
**+0.002pp**, because `kappa_xq` routes it into market potential ~1:1 (potential +0.196 vs output
+0.198). ECB-BASE gets a permanent +0.035pp deflator and a +0.06pp policy response. Untouched by
§1.-57 (MP-exogenous). Also still true: our export elasticity to world demand is 2.4× smaller
(+0.39 vs +0.95), deliberately, because resource exports are capacity-tied.

### A7 P8 COST-PUSH SIGNS — UNCHANGED, STILL OPEN

Output *gap* rises (+0.083) where ECB's output falls; employment −0.077 @Q18 where ECB's rises
+0.19; `ln_IB` flips −2.30 @Q3 → +1.13 @Q8. Three sign disagreements on one shock.

### A8 P9 PINS HOUSEKEEPING — CHEAP, OWED

Levels alongside `dln_*`, `eps_wdr` as the world-demand pin, per-regime conditional shocks.

### CLOSED BY THIS RE-READ — not defects

- **Impact-quarter transmission (~0 in R0).** Originally flagged in §3.5. FR-BDF's VAR-based output
  starts at ≈+0.01 at Q1 (wp736 Fig A.2) — the same near-zero impact. It is a property of the
  backward-PAC family, not an AUSPAC defect. Do not chase.
- **P5 FX two-phase reversal** — ratio 0.79 → 0.33, export sign flip gone. Superseded by A2, which
  is the sharper version of the same question.
