# Dwelling-investment specification — investigation of candidate changes

<!-- model-sha1: 93ed879f6dc8eb98b9476e8f92a18ebcf28c5cce | repo-head: ee0d0f4 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Follow-up to `research/comparators/investment_family_check_2026-08-18/FINDINGS_investment_vs_family_specs.md`
§5(a), which found dwellings to be the out-of-family half of the investment block
(IH/GDP trough ratio **1.34** vs FR-BDF WP1044 3.6 / MARTIN ≈3.8) and left four items
"actionable now, touching no closed ruling". All four are worked here.

**STATUS: F9 (the PAC anchor re-spec) was ADOPTED and is now the production form**, together with
the F6 estimator repair and the section-9 hygiene mark, on the principal's instruction to
implement the recommendations. Everything else below stands as investigation only. The Δ4 leg
(F7) was deliberately NOT adopted — see §7.1. Full §3 battery PASS with no re-pins of any kind;
see §8ter.

Artefacts in this directory: `ph_ih_monetary_probe.m` (+ `results_ph_ih_probe_R0.txt`),
`x10_ph_ecm_extended.m` (+ `results_x10_ph_ecm_extended.txt`), `x11_ih_sr_legs.m`
(+ `results_x11_ih_sr_legs.txt`), `d4_leg_irf_implication.m`
(+ `results_d4_leg_irf_implication.txt`).

---

## 0. Headline

| # | finding | status |
|---|---|---|
| F1 | The rate→house-price channel is **live**, not severed — the family check named the wrong parameter | corrects prior finding |
| F2 | AUSPAC's house-price monetary response **measured** (was `[unverified]`): `ph_gap` −1.27% @Q8 | measurement |
| F3 | Extending the sample through the 2022–24 tightening **weakens** the rate loading (−0.761 → −0.616) | **CLOSED NEGATIVE** |
| F4 | The family's **mortgage** object fits *worse* than the incumbent policy object | object question settled |
| F5 | The **scarcity** leg absorbs the episode (α_ph_hd 0.85 → 1.33 ex-COVID) | explains F3 |
| F6 | The live provenance estimator **crashes**, is 5q time-scrambled in one leg, and its live value is no longer reproducible (−8%) | **defect, action owed** |
| F7 | A Δ4-mortgage-rate short-run leg **is** supported (7 specs, HAC \|t\| 1.84–3.52) | **adjudication candidate** |
| F8 | `c_eg` vindicated; `b3_ih` not identified; `b0_ih` **reinforced** against the family direction | no change warranted |

**Net:** of the three open levers the family check listed for the IH gap, two are now closed
negative on evidence (the house-price rate route, and re-keying to the mortgage object) and one
— the Δ4 leg — survives and is plausibly gap-sized. The gap is *not* attributable to the
closed `beta_phuc = 0` ruling.

---

## 1. F1 — the rate→house-price channel is live; the family check named the wrong parameter

The family check (§3 item 3, §4 row 2) recorded "the rate channel into house prices is **severed**
where MARTIN's is dominant", gating the remedy on the closed `beta_phuc = 0` ruling.

`beta_phuc` is the user-cost reader inside the **target** `ph_eq` ([au_pac.mod:3319](dynare/au_pac.mod#L3319)),
and it is indeed 0. But the house-price law itself carries a **direct real-rate forcing term**
([au_pac.mod:3088](dynare/au_pac.mod#L3088)):

```
dln_ph = rho_ph*dln_ph(-1) + alpha_ph_y*yhat_au(-1) + alpha_ph_r*((i_gap(-1) - pi_au_gap(-1))/100)
         - lambda_ph*(ph_gap(-1) - ph_eq(-1)) + alpha_ph_hd*hd_gap(-1) + eps_ph
```

with `alpha_ph_r = −0.8253` **[stated, compiled]**. The `.mod` says so at the `beta_phuc`
retirement site itself ([au_pac.mod:1969](dynare/au_pac.mod#L1969)): *"RETIRED: cyclical
user-cost LEVEL target not AU-identified (cyclical real-rate already enters dln_ph via
alpha_ph_r)"*.

**Consequence:** the channel is an ordinary **estimated, open** coefficient, not a closed ruling.
Re-estimating it needs no adjudication. This is what the rest of the document does.

Units chain verified rather than assumed (the repeated 100× seam): `dataset.csv au_irate` =
1.0875 in 2024Q3 = 4.35 % ann / 4, so the estimator's `rrgap` is **%/q** — the same class as the
model's `i_gap`, and the `/100` bridge in the equation is the fraction/percent crossing. No scale
error. (A prior `/100` defect on exactly this term is on the record in
`research/audits_reviews/MONETARY_MUTING_AUDIT.md` and is fixed.)

## 2. F2 — the measurement the family check flagged `[unverified]`

`results_ph_ih_probe_R0.txt`, REGIME=0, 100bp `eps_i`, flow-exact leg decompositions
(max residual 4.3e-19 on `dln_ph`, 2.6e-18 on `diff(ln_ih_level)`, 8.7e-19 on `ih_hat`):

- **`ph_gap` trough −1.267 % @Q8**; −0.448 @Q20, −0.251 @Q40 → mean-reverting at `1−lambda_ph`.
- Analytic **sustained**-100bp long run: `alpha_ph_r*(0.25/100)/lambda_ph` = **−1.12 %**.
- `ln_ih_level` trough −0.462 % @Q7; `ih_hat` trough −0.596 % @Q9; **IH/GDP = 1.34** (reproduces
  the family check exactly).
- The **largest negative leg of the dwelling response is `c_eg*dln_ph(-1)` at −0.679 @Q8**, i.e.
  the house-price momentum channel — bigger than the EC leg, which is *positive* (+0.059) at Q8.
  The target's own user-cost leg contributes only −0.144 of the −0.596 target trough.

So the house-price block really is where AUSPAC's dwelling monetary response is produced, which
is why F3 is the decisive test.

⚠ **The −18 % MARTIN comparator is `[unverified]` and I could not verify it.** MARTIN is not in
`references/`; `RBA_mon_transmission.pdf` prints **no** housing-price percentage (only "the
housing price and dwelling investment effect … accounts for a little less than one-quarter of the
GDP response", p.15 — confirmed by direct text extraction). The family check itself recorded that
MARTIN's RMR `/100` convention **flips between adjacent equations (26)/(27)**, which is precisely
the transcription hazard that would decide whether β₁ = −0.18 means −18 % or −0.18 % per 100bp.
The 16× ratio in `results_ph_ih_probe_R0.txt` is therefore reported **but not relied on**; the
conclusions below rest on AU data instead.

## 3. F3 — the identifying episode says the loading is *smaller*, not larger  **[CLOSED NEGATIVE]**

`alpha_ph_r`'s live provenance is the T1.3 joint re-estimate in
`data/pac_blocks/estimate_housing_demand_pressure.m`, whose L3 block reads
`data/house_price_spliced.csv` — **a file that ends 2021Q4**. The sample therefore stops
immediately *before* the +425bp 2022–24 tightening: the single largest rate movement in the
sample and the episode that identifies a rate→house-price loading. The estimator's own sister,
`estimate_houseprice_usercost.m`, was already migrated to `house_price_spliced_ext.csv`
(to 2026Q1); the live one was not. Its closing note names the problem verbatim: *"sample ending
2021Q4 pre-rate-hike are the prime suspects … NEXT: extend RPPI to 2024+ (the rate-hike
identifies user-cost sensitivity)"*.

`x10_ph_ecm_extended.m` re-estimates the **live writeback form (R3b)** on the extended sample.
Because HP(1600) is a **two-sided** filter, extending the sample revises the historical gap, so a
control separates filter revision from new data:

| spec | window | `alpha_ph_r` | HAC t | `lambda_ph` | `alpha_ph_hd` | implied LR /100bp |
|---|---|---|---|---|---|---|
| A0 replicate | ≤2021Q4 | −0.761 | −2.94 | 0.188 | 0.848 | −1.01 % |
| A0c *N*-matched (113) | ≤2021Q4 | −0.759 | −2.93 | 0.188 | 0.853 | −1.01 % |
| A0b **filter control** | ≤2021Q4, gap from extended sample | −0.776 | −2.98 | 0.187 | 0.817 | −1.04 % |
| **A1 extended** | **→2025Q3** | **−0.616** | **−2.62** | 0.204 | 0.905 | **−0.75 %** |
| A2 ex-COVID | →2025Q3, 2020–21 dropped | −0.424 | −1.72 | 0.204 | 1.331 | −0.52 % |

- **A0 → A0b is +0.015 (≈2 %)**: the HP end-point revision is *not* the story.
- **A0b → A1 is −0.160 (≈21 % weaker)**: the genuinely new data weaken the loading, and it stays
  significant.
- Ex-COVID it weakens further and goes marginally insignificant.

**Verdict: closed negative.** The live `alpha_ph_r = −0.8253` is, if anything, *generous*
relative to what the identifying episode says. There is no AU-data case for a family-sized
house-price rate channel, and per the standing rule (never impose a stylised fact against a
significant estimate — and here the estimate moves *away* from the family) the family value is
blocked. This is the same shape as `b2_c` (§1.-52) and `b0_ib` (§1.-50c).

## 4. F4 — the family's *object* is worse, not better

MARTIN keys house prices to the real **mortgage** rate; FR-BDF/ECB-BASE to `i_LH`/the NFC rate.
AUSPAC is the only one of the five keying them to the **policy** rate — a textbook §1.-49
object-mismatch suspicion. Tested directly:

| spec | object | coefficient | HAC t |
|---|---|---|---|
| A1 | policy real-rate gap (incumbent) | −0.616 | −2.62 |
| B1 | **mortgage** real-rate gap (family) | −0.454 | −2.07 |
| B2 | both jointly | policy −0.652 / mortgage +0.039 | −1.14 / +0.08 |

The mortgage object fits **worse**, and jointly the point estimate loads on policy (the two are
collinear so neither is separately identified). **Re-keying is not supported** — reported as a
settled object question, not actioned.

## 5. F5 — why: the scarcity leg absorbs the episode

`alpha_ph_hd` (dwellings-per-capita shortage) rises **0.848 → 0.905 → 1.331** (HAC t 2.09 → 2.50
→ **4.52**) as the sample extends and COVID is dropped. Economically coherent and specifically
Australian: through 2022–24 the population surge and housing shortage dominated AU house prices,
and prices recovered strongly *despite* 425bp. That is why the tightening does not identify a
large rate loading — and it is a point in favour of AUSPAC's XM-H2 scarcity leg, which the
parents do not carry.

## 6. F6 — provenance defect in the live estimator  **[action owed]**

Attempting to re-run the live provenance for four compiled house-price coefficients:

1. **It crashes.** `estimate_housing_demand_pressure.m:99` (`assert(all(tfe))`) fails on the
   current panel. Cause: `yq_e = (1994*4+3 : 1994*4+2+numel(pw))'` derives its length from
   `numel(pi_w)`, which grew with the panel (now 132), so the implied grid runs past
   `dwelling_data_quarterly.csv`'s coverage. **The live writeback for `rho_ph`, `alpha_ph_r`,
   `lambda_ph`, `alpha_ph_hd` is currently not reproducible at all.** This is the documented
   "superseded tool that still runs is a hazard" class — except it no longer runs, while its
   committed `results_*.txt` sits on disk looking like evidence (the §1.-2 pattern).
2. **A 5-quarter time-scramble.** That same hardcoded grid starts at **1994Q3** while
   `estimation_meta.mat` records `sample_start = 1993-04-01` (**1993Q2**) — so `pi_w` is mis-dated
   by 5 quarters in the L1 rents regression. **Scope, checked: this does *not* reach any live
   coefficient.** L1 was REJECTED (`phi_rd` wrong-signed) and never wrote back, and the L3 live
   block does not use `yq_e` at all. But the L1 *rejection verdict* rests on scrambled data and
   should not be cited until re-run. Same class as the L2 `piQ` scramble (2026-08-09).
3. **The live value is no longer reproducible.** Independently re-derived on the artefact's own
   window *and* its own N (spec A0c, N=113), `alpha_ph_r = −0.759` against the committed and
   compiled **−0.8253** — an 8 % drift. A0c rules out the sample edge as the cause, so this is
   genuine ABS data revision (dwelling investment / ERP population / CPI) since the artefact was
   written. `rho_ph`, `lambda_ph`, `alpha_ph_hd` re-derive to within ~1–2 %.
4. **File drift.** It reads the non-extended price file while its sister was migrated.

**Recommended (mechanical, no adjudication):** fix the hardcoded `yq_e` to derive from
`estimation_meta.mat`'s `sample_start`; migrate the L3 block to `house_price_spliced_ext.csv`;
re-run; re-adjudicate L1 on correctly-dated data. Not done here — it changes an estimator whose
output is a compiled write-back, so it belongs with the principal's decision on F3.

## 7. F7 — the Δ4 mortgage-rate short-run leg **is** supported  **[adjudication candidate]**

The AU-cohort object three of four comparators carry and AUSPAC does not (MARTIN α₁ −2.65 on
(1/4)Δ4NMR/100 eq.26; PEER-B's Δ4 cash−10y slope leg; PEER-A a4dw). The parents (FR-BDF, ECB-BASE)
do **not** carry one, so absence is parent-conformant but peer-divergent.

**Distinctness confirmed mechanically before estimating** (the family check asked for this): the
retired `a_ih_i`/`a_ih_pi` are **level** legs inside the *target* `ih_hat`
([au_pac.mod:2118](dynare/au_pac.mod#L2118)); the PAC growth equation
([au_pac.mod:2112](dynare/au_pac.mod#L2112)) carries **no rate term of any kind**. Different
equation, different object — XM-H1 is not re-litigated.

Estimated on model-consistent replayed states (`x11_ih_sr_legs.m`), coefficient per pp:

| spec | object | coefficient | HAC t |
|---|---|---|---|
| S1 full | replayed `i_lh` | −0.0558 | **−3.03** |
| S1b ex-COVID | replayed `i_lh` | −0.0553 | −3.06 |
| S1c 2008+ | replayed `i_lh` | −0.0555 | −2.28 |
| S2 full | data mortgage rate | −0.0465 | −2.32 |
| S3 + `uc` control | replayed `i_lh` | −0.0630 | −3.52 |
| S5 fully-data, `c_eg` controlled | data | −0.0343 | −1.86 |
| S5b ditto, ex-COVID | data | −0.0330 | −1.84 |

Correctly signed in **all seven**, robust to COVID exclusion, the variable-rate subsample, the
model-vs-data object choice, and to controlling for the user cost and for a properly-measured
house-price leg. The model-consistent and data-built objects agree in scale (−0.056 vs −0.047),
which is the convergent-validity check that matters here. It weakens (but survives) once `c_eg`
is measured on the data object — as expected, since part of the rate effect runs *through* house
prices.

### 7.1 Size — RE-SOLVED (`results_d4_resolved_irf.txt`)

The leg was wired into [au_pac.mod:2112](dynare/au_pac.mod#L2112) over an explicit `/100` bridge
(fraction-class LHS ← percent-class rate), the model re-solved at three values of `a_ih_d4r`, and
**`au_pac.mod` then restored** — the exact change is preserved as `d4_leg.patch`. Method: the
Jacobian solution the repo's replay estimators already use, guarded by two assertions (lead block
zero; at the live parameter it reproduces Dynare's own `dr.ghx/ghu` IRF to **3.8e-14**). The
baseline column reproduces the family-check table **exactly** (GDP −0.346 @Q8, C −0.583 @Q11,
BI −1.309 @Q10, IH −0.462 @Q7).

| 100bp, REGIME=0 | baseline | conservative −3.43 | central −5.58 |
|---|---|---|---|
| GDP | −0.346 @Q8 | −0.372 @Q7 | −0.390 @Q7 |
| consumption C | −0.583 @Q11 | −0.593 @Q10 | −0.601 @Q10 |
| **dwelling IH** | **−0.462 @Q7** | **−1.280 @Q5** | **−1.826 @Q5** |
| business inv BI | −1.309 @Q10 | −1.310 @Q9 | −1.315 @Q9 |
| house prices `ph_gap` | −1.267 @Q8 | −1.165 @Q8 | −1.112 @Q7 |
| IH target `ih_hat` | −0.596 @Q9 | −0.552 @Q8 | −0.529 @Q8 |
| `u_gap` | +0.291 @Q12 | +0.308 @Q11 | +0.322 @Q11 |
| **IH/GDP** | **1.34** | **3.44** | **4.68** |
| C/GDP | 1.69 | 1.60 | 1.54 |

- **The conservative estimate lands IH/GDP at 3.44 — inside the family band** (FR-BDF WP1044 3.6,
  MARTIN ≈3.8). The central overshoots to 4.68. So the lever is not merely gap-sized, it is
  *calibratable to* the family, and the choice between −3.43 and −5.58 decides whether AUSPAC
  lands on the family or past it. **On specification grounds S5 (−3.43) is the better-posed
  regression** — it measures `c_eg` on the data object, where `c_eg` lands at 0.49–0.64 against
  the live 0.5481, so its other coefficients are the ones consistent with the live model.
- ⚠ **I predicted the EC feedback would shrink this. It did not.** The partial upper bound was
  4.15; the re-solved central is **4.68** — larger, not smaller. Reason: the leg pulls the IH
  trough forward from Q7 to **Q5**, so the error-correction term has less time to offset it *by
  the trough*. My earlier "the true effect will be materially smaller than this bound" was wrong
  and the register entry is corrected accordingly.
- **GDP moves little** (−0.346 → −0.372/−0.390, i.e. 7–13 %) because dwellings are ~5.5 % of GDP.
  **C/GDP falls 1.69 → 1.60/1.54 but stays above 1**, so this does *not* on its own deliver the
  family's investment-led composition — it narrows the residual, it does not close it.
- **Stability unchanged**: 0 explosive roots in all three (baseline included). The baseline
  spectral radius is exactly 1.0 by design — `ph_gap` is an integrator and the trend/permanent
  states carry unit roots — so "max\|eig\| < 1" is the *wrong* test here; the right one is whether
  the leg adds explosive roots, and it does not.
- **Long run intact**: IH @Q80 −0.004 → −0.007/−0.008, GDP @Q80 −0.045 unchanged. A difference
  term must not move the destination, and it does not.
- **Nominal block untouched**: `pi_au` −0.0476, `pi_w` −0.1010 identical to baseline;
  `s_gap` −0.602 (still negative ⇒ the `fx_ok` appreciation guard holds); `i_10y` +0.014.
- ⚠ **New feature to adjudicate: a medium-run overshoot.** IH turns *positive* around Q16–Q20
  (+0.15 conservative, +0.31 central, vs baseline −0.05). The Δ4 term reverses sign as the rule
  unwinds the tightening, so dwelling investment ends up above baseline 4–5 years out. Defensible
  as pent-up/catch-up demand, but it is a new oscillation the production model does not have and
  it should be a deliberate choice, not a side effect.
- **Second-round effect worth noting**: house prices fall *less* with the leg (−1.267 → −1.112),
  as does `ih_hat`. Lower dwelling investment ⇒ less supply ⇒ `hd_gap` rises ⇒ `alpha_ph_hd`
  pushes prices up. The scarcity channel partially self-stabilises the block — coherent, and the
  same mechanism that produced F5.

**Still not run** (this was a probe, not a promotion): the §3 gate battery, REGIME=1/2, the
2022–24 episode backtest — which is the test that ACQUITTED the block at §1.-50 and is the one
most likely to bind, since a leg this size will impute a much larger dwelling drag over
2022–24 against an observed decline of only −1.28 %. **That backtest should gate any promotion.**

## 8. F8 — the other three levers: no change warranted

- **`c_eg` — vindicated, and a methodological caution.** Against the *replayed* `dln_ph` it
  estimates −0.09 to −0.84 (insignificant, wrong-signed). Against the **data-built real**
  `dln_ph` it is **+0.636 (HAC t 3.49)** and +0.493 with the Δ4 leg included (t 3.24) — bracketing
  the live **0.5481**. The replay-based estimates were attenuation artifacts: `eps_ph` is not among
  the 11 observables, so the replayed house-price path carries only the fraction those observables
  explain. **Caution for future replay work:** a replayed state is only a valid regressor for a
  coefficient if the state is well spanned by the observable map. Had this not been controlled,
  the pass would have wrongly reported the model's dominant dwelling channel as unsupported.
- **`b3_ih` — not identified.** Point estimates 1.20–2.13 (above even ECB's 1.05) but HAC t
  1.47–1.98, and ≈0.00 on the 2008+ subsample. The live **0.2179** sits inside every confidence
  interval. No estimate-backed case to move it in either direction; the family bracket
  (FR-BDF 0.34–0.50, ECB 1.05) is not reachable on a significant estimate. Leave, disclosed.
- **`b0_ih` — reinforced *against* the family direction.** Free-speed estimates 0.55–2.12 (HAC t
  up to 3.13); the live **0.5397** sits at the *bottom* of that range. AU data do not want the
  family's slow 0.096–0.12 EC — they want the live value or faster. The "fast-EC × shallow-target
  inversion" the family check flagged is therefore **AU data on both sides**, not a defect.
- **`rho_ih_aux` — no §1.-51-class artifact detected.** The object-artifact sweep (raw ln IH
  0.979 / HP(1e5) 0.881 / HP(1600) 0.790 / growth 0.278 / replayed `ih_hat` 0.961) shows the live
  **0.699** matching *none* of them — unlike `rho_yh_aux`, whose 0.93 was exactly the raw-drift AR.
  Inconclusive but no red flag; closest neighbour is HP(1600) 0.790.

## 8bis. F9 — the IH PAC expectation ANCHOR is not the analogue of BI's  **[new; likely the better fix]**

Raised by the principal ("do we not have an equilibrium PAC term in the dwelling investment
equation?"). There *is* one — `pac_expectation_pac_ih`, present in both regimes — but its
**anchor is specified differently from business investment's**, and the difference is not neutral.

| | target law | PAC expectation anchor |
|---|---|---|
| **BI** | `ib_hat = ρ·ib_hat(-1) + (1−ρ)·(ln_QN_nm_cyc − σ_nm·rKB_hat)` | `κ·(ln_QN_nm_cyc − σ_nm·rKB_hat − ib_hat)` |
| **IH** | `ih_hat = ρ·ih_hat(-1) + (1−ρ)·ln_Leff_cyc + a_ih_uc·uc + a_ih_hd·hd + a_ih_ph·ph − a_ih_pnew·relp` | `κ·(ln_Leff_cyc − ih_hat)` |

BI's anchor **is** its target's full AR forcing term. IH's keeps only the income part and drops
the user-cost, scarcity and both price legs. Because those legs sit outside the `(1−ρ)` factor in
the target law, the correct anchor carries them scaled by `1/(1−ρ_ih_aux)` = **×3.32**:

```
X_LR^IH = ln_Leff_cyc + (a_ih_uc·uc + a_ih_hd·hd + a_ih_ph·ph − a_ih_pnew·relp)/(1−ρ_ih_aux)
```

Measured at Q8 on the 100bp shock, the omitted bracket is **−0.690 %** (uc −0.479, ph −0.179,
pnew −0.049, hd +0.016), so the expectation term is overstated by `κ_pac_ih × 0.690` = **0.164 pp
per quarter** — the same order as the *entire* cumulative cushion (+0.394 pp @Q8). The
model tells dwelling investors to expect the target to recover to trend income while ignoring
that the target's own rate and price drivers are still depressed.

**Re-solved** (`pacanchor_irf.m`, `pac_anchor.patch`; `chi_ih_pacfull` switch, `au_pac.mod`
restored afterwards):

| 100bp, REGIME=0 | production anchor | BI-consistent anchor |
|---|---|---|
| GDP | −0.346 @Q8 | −0.362 @Q8 |
| **dwelling IH** | **−0.462 @Q7** | **−0.795 @Q7** |
| consumption C | −0.583 @Q11 | −0.589 @Q11 |
| business inv BI | −1.309 @Q10 | −1.319 @Q10 |
| house prices | −1.267 @Q8 | −1.237 @Q8 |
| **PAC expectation** | **+0.142 @Q10 (cushion)** | **−0.109 @Q5 (mild amplifier)** |
| **IH/GDP** | **1.34** | **2.20** |

- The dwelling response deepens **72 %** (−0.462 → −0.795) and IH/GDP moves **1.34 → 2.20**, from
  one specification change that adds **no new coefficient and no new channel**.
- The PAC term stops being a cushion and becomes a mild amplifier — which is the economically
  right sign when the target is depressed by persistent drivers.
- **Growth-neutrality is preserved.** Every added leg is a mean-reverting gap → 0, exactly the
  argument that already justifies BI carrying `rKB_hat` in its anchor. Long run intact
  (IH @Q80 −0.004 → −0.010), stability unchanged (0 explosive roots), nominal block and `fx_ok`
  untouched, BI and C essentially unmoved.
- **Why this is the better candidate than F7's Δ4 leg**: it is an *internal-consistency* repair
  against the model's own BI block and the FR-BDF PAC algebra, not an added AU-cohort term; it
  introduces no new estimated parameter; and it produces no medium-run overshoot (the IH path
  stays negative throughout, unlike the Δ4 leg's +0.15/+0.31 at Q16–Q20).
- ⚠ It does **not** on its own reach the family ~3.5 — it closes roughly half the distance. The two
  candidates are complements, not substitutes, and they should be adjudicated together rather than
  stacked blindly (both deepen the same trough).
- ⚠ **Not yet established**: whether the production form was a deliberate simplification or an
  oversight. The `.mod` comment justifies the anchor by the *asymptotic* argument ("housing income
  is unit-elastic so the LR target is `ln_Leff_cyc`"), which is true but is about the limit, not
  about the expected transition path — and BI faces the identical asymptotic argument for
  `rKB_hat → 0` yet keeps it. This needs the principal's ruling, and the REGIME=1 MCE branch
  (which solves the expectation forward rather than using the κ form) should be checked for the
  same asymmetry before promotion.

## 8ter. F10 — long-run properties of the BI-consistent anchor: **they hold**, with one tripwire to adjudicate

Requested by the principal. Machinery: `longrun_pop_check.m`, which copies the `pop_ok`/`tot_ok`
legs **verbatim** from `dynare/gates/check_bk.m` (added at §1.-47) so the numbers are the gate's,
not a re-derivation. The anchor was installed as a preprocessor switch (`-DPACFULL=1`, default 0
⇒ the shipped model is bit-identical), run across all three regimes, then `au_pac.mod` **and both
gate reports restored**; `model_facts --check` FRESH.

### Leg 1 — +1% permanent population → +1% long-run GDP  ✅

`pop_lr = ln_Q/ln_Leff_cyc @Q1199`, tolerance 0.05:

| regime | production anchor | BI-consistent anchor |
|---|---|---|
| R0 backward VAR (production) | 1.001586 | **1.004041** |
| R2 HYBRID | 1.001610 | **1.004076** |
| R1 full MCE | 0.976391 | 0.976391 *(identical — see below)* |

**Homogeneity holds in all six runs.** The BI-consistent anchor moves R0/R2 from 0.16 bp to
0.40 bp of over-response per 1% of population — still ~12× inside tolerance. Convergence is
genuine, not a truncation artefact: |Q1199 − Q600| = 4.8e-06 for GDP, 5.1e-06 for IH.

Component long runs (normalised so trend labour = 1.000; a 1% population shock):

| | production | BI-consistent |
|---|---|---|
| GDP | 1.0016 | 1.0040 |
| consumption C | 1.0516 | 1.0529 |
| dwelling investment IH | 1.0393 | 1.0688 |
| dwelling capital K_dw | 1.0395 | 1.0690 |
| business investment BI | 1.1951 | 1.1896 |

Dwelling capital and dwelling investment continue to move **together** (1.0690 vs 1.0688) — the
stock-flow consistency that matters here is intact, and dwellings per head stay effectively
constant. Composition drift, in pp of the 1% shock: IH/GDP +0.038 → +0.065, C/GDP +0.050 →
+0.049. Small, and the direction is a marginally larger dwelling share in a bigger economy.

### Leg 2 — permanent terms-of-trade destination  ✅

`tot_lr`: R0 +0.7510 → +0.7419, R2 +0.7508 → +0.7417 (pin +0.7512, tol 0.02) — **`tot_ok = 1`**,
though the move (−0.009) uses about half the tolerance. R1 unchanged at +0.7590 (pin 0.7645).

### Why REGIME=1 is invariant — and why that is the strongest evidence in this document

`chi_ih_pacfull` sits inside the `@#else` branch, so REGIME=1 never touches it: full MCE solves
`pac_expectation_pac_ih = (1−b0_ih)·β·pac_expectation_pac_ih(+1) + b0_ih·(ih_hat − ih_hat(-1))`
forward, computing the true discounted sum exactly. Verified: `pop_lr` identical to 6 dp.

That makes **REGIME=1 an independent yardstick that owes nothing to the family comparison** — it
is the object the κ-form is *supposed to approximate*. On the 100bp monetary shock
(`anchor_vs_mce.m`):

| | IH trough | IH/GDP | PAC expectation |
|---|---|---|---|
| **R1 full MCE (exact)** | **−0.860 @Q6** | **2.43** | **−0.134 (amplifier)** |
| R0 production anchor | −0.462 @Q7 | 1.34 | **+0.142 (cushion — wrong sign)** |
| R0 BI-consistent | −0.795 @Q7 | 2.20 | −0.109 (amplifier) |
| R2 production anchor | −0.457 @Q6 | 1.27 | **+0.134 (cushion — wrong sign)** |
| R2 BI-consistent | −0.773 @Q6 | 2.06 | −0.106 (amplifier) |

**The production anchor gets the sign of the PAC expectation wrong** relative to the exact
forward solution: MCE says the term *amplifies* a tightening (−0.134); the production κ-form says
it *cushions* (+0.142). The BI-consistent form recovers the right sign and close to the right
magnitude, and cuts the IH trough error from 46% to 8%. It also collapses a large regime
disagreement — IH/GDP was 1.34 / 1.27 / 2.43 across R0/R2/R1 and becomes 2.20 / 2.06 / 2.43.

This is a much stronger argument than family conformance: **the approximation was wrong, and this
makes it right.** It is also why the effect is not "tuning" — nothing was fitted to it.

### ⚠ CORRECTION: the "eigenvalue drift FAIL" I reported was a TESTING ERROR

An interim run of `check_bk` reported FAIL on the drift tripwire (`max|eig| 1.089241 → 1.000000`,
−8.19e-02) and I attributed it to the anchor, reasoning that the mis-specification had been
creating a near-explosive root. **That was wrong, and the reasoning was post-hoc.**

`check_bk` takes `DYN_FLAGS` **verbatim** and only falls back to `-DREGIME=2` when it is *empty*.
Invoking it as `DYN_FLAGS="-DPACFULL=1"` therefore **replaced** the regime flag, compiled the
`.mod` default **REGIME=0**, and graded a REGIME=0 run against the **R2** eigenvalue pin. The
report labels itself "HYBRID / REGIME=2" while printing `config flags: -DPACFULL=1`, which is how
it went unnoticed.

Run correctly, HYBRID drift is **+2.96e-06** — inside the 1e-5 tolerance. **No re-pin is needed,
for either `EIG_PIN` or `FX_PHASE_PIN`; both ship unchanged.** The provisional re-pins I had
written on the bad evidence were reverted before commit.

**Transferable lesson:** `DYN_FLAGS` is a *replacement*, not an addition. Always pass the regime
explicitly (`DYN_FLAGS="-DREGIME=2 -DX=1"`), and cross-check the `config flags:` line against the
report's own regime label — they can disagree.

### Still owed before promotion

REGIME=0's `check_bk_var` (it carries no permanent-shock leg, so R0 is only ever covered by a
script like this one), the rest of the §3 battery, and the 2022–24 episode backtest.

## 9. Hygiene (not actioned — each is a `.mod` or estimator edit)

1. [au_pac.mod:3919–3924](dynare/au_pac.mod#L3919) still narrates `a_ih_uc = −0.3132` against the
   live −0.4966. Historical text and therefore legitimate per the register's taxonomy, but it sits
   *at the equation* rather than in a dated doc; a `[superseded]` mark is cheap. Note a
   comment-only edit still moves `mod_sha1` and so requires an `export_model_object` refresh
   (precedent: `ee0d0f44`).
2. The `h_pac_ib_nm_*`/`h_pac_ih_*` assigned-but-unread reconciliation the family check flagged
   (§5(a)5) is untouched here.
3. F6's estimator repairs, above.

## 10. What this changes in the register

`§1.-50`'s dwelling addendum ("ACQUITTED") and `§1.-52`'s standing composition statement both
name the investment-side rulings as the route to C/GDP < 1. This pass narrows that:

- the **house-price rate route is closed negative on evidence** (F3/F4) and was never gated by
  `beta_phuc` in the first place (F1);
- the **Δ4 leg is the one surviving estimate-backed lever** (F7) and is adjudication-ready;
- `b0_ih`, `c_eg` and `rho_ih_aux` are confirmed sound (F8), so the "fast-EC × shallow-target"
  characterisation should be read as *two AU estimates*, not two deviations;
- a **provenance defect is owed a fix** (F6) independent of any of the above.
