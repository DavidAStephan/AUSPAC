<!-- model-sha1: 0e4cbb709dc3eb9a5237de1b6b3e41dc43b4d8ba | repo-head: 7c72e94 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->

# Dwelling investment — AUSPAC against FR-BDF, ECB-BASE, ECB-MC, peer AU models

Same method as the consumption pass: primary sources are the **operational code** where it
exists (ECB-MC appendix `ecb-mc.pdf` pp.76–77; PEER-B `.prg` files; PEER-A equation listing) rather
than the papers' stylised forms. `[stated]` = read from a reference. `[measured]` = from this repo.

---

## 1. The five references, side by side

### 1.1 ECB-BASE (`ecb-base.txt` §3.1.2) and ECB-MC (§A.1.2 + code p.76) `[stated]`

Both model residential investment **from the firm's side**. Target:

```
IH* = Y · (UC^H − RP^H)^β1 · (RP^H)^β2                            (eq.16 / eq.14)
ih* = β0 + y_t + β1·uc^H + β2·rp^H + γ·T                          (eq.17, log-linear)
uc^H = α^uc,H + δ^H + r^NFC − E_{t-1}Δrp^H                        (eq.18)
```

ECB-MC's deployed code (p.76):
```
log(DE_HH_OIHR) = const + β_trend·TTREND
                  + β_yer·log(DE_YER)                 % OUTPUT
                  + β_u_ihr2·log(DE_HH_U_IHR2)        % PURE user cost
                  + β_rppd_ihd·log(DE_S_RPPD_IHD)     % RELATIVE HOUSE PRICE
DE_HH_U_IHR2 = 400*(0.034 + DE_LRN/400 − DE_EHIC/400 − DE_ES_RPPD_IHD/100)
DE_ES_RPPD_IHD = 0.875*lag + 0.125*Δlog(RPPD/IHD)*100
```

Four things to note:
- **Output elasticity imposed at 1** (`+ y_t`, no coefficient) — Cobb-Douglas prior.
- **User cost and relative house price are DELIBERATELY SEPARATE arguments** — the paper says so
  explicitly: *"a clear distinction ... is made to allow the examination of different elasticities
  of investment to the two respective components."*
- `α^uc,H = 0.034` is **not depreciation** — it is *"other costs of housing capital (e.g.
  administrative and notary costs)"*, calibrated to Muellbauer (2012). The AU analogue is
  **stamp duty**, which AUSPAC already models endogenously.
- The capital-gain term is a **smoothed** expected relative-house-price growth (gain 0.125/q).

Estimated: **user-cost elasticity ≈ −0.16, "statistically significant and economically
important"**; relative prices *"relatively strong and significant"*; EC speed *"on average 10% of
the deviation closed per quarter"*.

Short run: `Δih = a0(ih*−ih)_{t-1} + Σa_i Δih_{t-i} + PAC + **θ^ih(Δy_t − Δȳ_t)** + e`
— the accelerator is **de-trended output GROWTH**, not a gap level.

### 1.2 FR-BDF (wp736 §4.6.3; update §3.5.2) `[stated]`

```
log IH* = γ0 + PV(y_H)_{t|t-1}
          + γ1(p_IH − p_C)                        γ1 = −2.2   (s.e. 0.11)
          + γ2(p_SH − p_C)                        γ2 = +0.55  (s.e. 0.036)
          + γ3[i_LH − PV(π_Q) + δ_H − (ī − π̄_Q)]  γ3 = −0.071 (s.e. 0.023)
```

- **Permanent income**, unit elasticity — the *same* `PV(y_H)` object the consumption target uses.
- ⭐ **NEW and EXISTING housing prices enter SEPARATELY, with opposite signs and a 4× magnitude
  difference.** Building is expensive → invest less (γ1 = −2.2); existing houses are valuable →
  build more (γ2 = +0.55). This is housing Tobin's q split into its two legs, and FR-BDF's own
  estimation rejects the symmetric restriction decisively.
- **User cost in the TARGET**, with δ_H = 1.8%/yr, centred on `(ī − π̄_Q)` in the update.
- Short run (update): β0 = 0.11 EC, β1 = 0.19 lag, **β2 = 0.49 on Δ(output gap)**, β3 = 0.05 on
  Δ(existing-housing deflator, trend-centred). Both ad-hoc terms are **changes**.

### 1.3 PEER-B (`7.investblock.prg:242`) `[stated]` — the AU comparator, Tobin's q in I/K space

```
idw/kdw(-1) − idw_bgp = const + dummies
      + 0.07*( ar_odw − [(1+π^e/400)·rkddw_ann/400 + (ri10 − π^e)/400] )   % RETURN minus COST
      + 0.90*( idw(-1)/kdw(-2) − idw_bgp(-1) )                            % very high persistence
      − 0.0000956*( rcash(-1) − ri10(-1) − rcash(-5) + ri10(-5) )         % YIELD-CURVE SLOPE
idw_bgp = exp(g_trend) − 1 + rkddw_ann/400                                % BGP I/K = g + δ
```
`ar_odw` = actual return on dwelling capital (ownership-of-dwellings GVA net of taxes and labour
cost, over the nominal stock). Financing is the **10-year bond**, plus an explicit slope term.

### 1.4 PEER-A (`Equation Listing` C4A–C4D) `[stated]` — the richest specification of the five

```
qdwi = [pcret·(1−rtcre)·xrcre·(1−kvacd)/pidw]
       / { [(a6dw·rigl + (1−a6dw)·ri90 − fie)/(1+fie/100)]/400 + rkddw·(1+fie/400) + c1dw }

idw = kdw(-1)·{ (exp(grdw)−1+rkddw)·(1−a1dw−a2dw−a3dw)      % BGP I/K
              + a1..a3dw·[idw/kdw lags 1–3]
              + a4dw·Δ4[ (rwh·(1−rnu/100)) / (pkdwe·(rimort+1.5)) ]    % AFFORDABILITY, Δ form
              + a5dw·[ Δ4 log(npadb)/4 − Δ4 log(npop) ]                % ADULT-population composition
              + a11dw·Δ4 log(qdemd)                                    % dwelling-demand shifter
              + a0qdw..a4qdw·[qdwi−1] lags 0–4                         % TOBIN'S Q, five lags
              + a12dw·[ Δ4 log(pkdwe) − Δ4 log(pconut) − (1.1/2.1)·rriglat/100 ]  % real capital gain
              + GST dummies }
```
- Q is built on **rents**, net of **rental tax** and a **vacancy rate**.
- Financing is an explicit **short/long mix** (`a6dw·rigl + (1−a6dw)·ri90`), and the
  affordability term uses the **mortgage rate**.
- ⭐ **Two different Q ratios**: `qdwi` (with vacancy, for investment) and `qdw` (without, for
  the wealth equation) — the same critique households.md F4 recorded on the consumption side.
- Demographics enter **both** the short run (adult-vs-total population) **and** the trend `grdw`.

---

## 2. AUSPAC as built `[measured]`

```
ih_hat = rho_ih_aux·ih_hat(-1) + a_ih_y·ln_Leff_cyc(-1) + a_ih_i·(i_gap/100)
         + a_ih_pi·(pi_au_gap/100) + a_ih_u·u_gap(-1) + a_ih_uc·uc_h_gap(-1) + eps_var_ih

Δln_ih_level = b0_ih·(ih_hat(-1) − ln_ih_level(-1)) + b1_ih·Δln_ih_level(-1) + b2_ih·Δ(-2)
             + PAC + b3_ih·yhat_au
             + b_ph_ih·( ph_gap(-1) − (p_IH_level(-1) − p_C_level(-1))/100 )
             + c_eg·dln_ph(-1) + kappa_ih_pop·dln_pop_bar + eps_ih

uc_h_gap = (i_lh − (i_ss + (1−omega_lh)·tp_ss + spread_lh))/100 − pi_au_gap/100
           + tau_prop_gap − c_eg_h·dln_ph(-1)
```

Live values: `b0_ih 0.5397 · b1_ih 0.2910 · b2_ih 0 · b3_ih 0.2179 · b_ph_ih 0.0778 ·
c_eg 0.5481 · kappa_ih_pop 1.0 · a_ih_y 0.3010 (LR 1.0) · a_ih_i −0.3132 · **a_ih_uc 0** ·
rho_ih_aux 0.699 · delta_h 0.00718/q (2.87%/yr)`.

---

## 3. Findings, ranked

### F1 ⭐⭐ `uc_h_gap` is fully built and multiplied by ZERO at both of its readers

`uc_h_gap` is a correct composite housing user cost — mortgage-rate gap, less expected inflation,
plus property tax, less an adaptive capital gain (`c_eg_h = 0.5481`). Structurally it is
**ECB-BASE eq.18 plus a property-tax term the ECB version lacks**. It has exactly two readers:
`ih_hat` (coefficient `a_ih_uc = 0`, *"RETIRED: composite user-cost LEVEL not AU-identified …
report-only"*) and `ph_eq` (`beta_phuc = 0`, same wording).

So AUSPAC's housing-investment rate channel is `a_ih_i·(i_gap/100)` — **the policy-rate gap**.
It is the only model of the five whose dwelling investment responds to the *policy* rate rather
than a lending, mortgage or bond rate. ECB-BASE/MC use `r^NFC`; FR-BDF uses `i_LH`; PEER-B uses
`ri10` plus a slope term; PEER-A uses a short/long mix plus the mortgage rate in affordability.
Every one of them also carries **depreciation and an expected capital gain** inside the user cost.

⚠ Note the reference-graph guards cannot see this: Check E is transitive on *references*, and the
references exist — they are just multiplied by zero. `find_dead_names` likewise passes.

⚠ Note also that ECB-BASE estimates this elasticity at **−0.16 and calls it "economically
important"**, and FR-BDF at −0.071 — so "not AU-identified" is a statement about AU data, not
about the family, and the honest options are to impose the family value or to disclose the zero
as a live divergence rather than as a retirement.

### F2 ⭐⭐ Two level-in-a-growth-equation legs — the same form just retired from consumption

`b3_ih·yhat_au` and `b_ph_ih·(ph_gap − rel. price)` are **level gaps inside a growth equation**,
so each carries a long-run level effect outside the target:

| leg | coefficient | implied LR level effect (coef/b0_ih) |
|---|---|---|
| `b3_ih` output gap | 0.2179 | **0.404** |
| `b_ph_ih` relative price | 0.0778 | **0.144** |

The family puts both in **change/growth** form or in the **target**:
- Accelerator: ECB-BASE/ECB-MC `θ^ih(Δy_t − Δȳ_t)`; FR-BDF-update β2 = 0.49 on **Δ**(output gap).
- Relative price: in the **target** for all three (ECB β2^ih; FR-BDF γ1/γ2).

⚠ **And `b3_ih`'s own comment says the regressor is `contemp Δy-ỹ`** — the family's de-trended
growth object — while the code carries `yhat_au`, the gap **level**. Comment and code describe
different regressors. `b3_ih` is flagged "insig, right-signed", so nothing rests on the value, but
the mismatch should be resolved either way.

### F3 ⭐⭐ The new/existing house-price split is imposed symmetric; FR-BDF's estimates reject that 4:1

AUSPAC writes `b_ph_ih·(ph_gap − (p_IH_level − p_C_level)/100)` — existing-house price *minus*
new-housing cost, **equal and opposite coefficients**, one parameter. FR-BDF estimates the two
legs freely and gets **γ1 = −2.2 (new) and γ2 = +0.55 (existing)** — same signs as AUSPAC's
restriction, but a factor of four apart and both far larger than 0.0778. AUSPAC's total
relative-price elasticity, even counting the back-door route through the EC (0.144), is an order
of magnitude below every reference. Both AU comparators build their Q on this same ratio.

### F4 ⭐ The EC speed is a large outlier

| model | b0_ih | half-life |
|---|---|---|
| **AUSPAC** | **0.5397** | **0.9 q** |
| ECB-MC IT | 0.211 | 2.9 q |
| FR-BDF update | 0.11 | 5.9 q |
| ECB-BASE | 0.10 | 6.6 q |
| ECB-MC ES | 0.084 | 7.9 q |
| ECB-MC DE | 0.057 | 11.8 q |
| FR-BDF wp736 | 0.056 | 12.0 q |
| ECB-MC FR | 0.035 | 19.5 q |
| ECB-MC NL | 0.006 | 115 q |

AUSPAC closes its housing gap in **under one quarter**; the family takes 3–20. It is 2.6× the
highest of nine reference values. It is a **promoted AU estimate** (fix-fleet B12, N=122,
t=10.27), so doctrine protects it — but the divergence is large enough to be worth a stated
defence in the paper, and it is what makes F2's implied level effects as small as they are (a
fast EC divides them down).

### F5 ⭐ The scarcity signal reaches prices but not supply

`hd_gap` (dwellings per capita) drives house prices hard — `alpha_ph_hd = 0.8547`, described in
the `.mod` as *"the only adopted hd leg"* — but it does **not** enter `ih_hat` or the short-run
investment equation. A housing shortage therefore raises prices, and reaches construction only
second-hand through `b_ph_ih = 0.0778`. PEER-A wires dwelling demand `qdemd` **directly** into [superseded]
investment (`a11dw`) *and* into the trend `grdw`. This is the most economically consequential
structural asymmetry found: in an economy where the policy debate is supply responsiveness to
shortage, AUSPAC's supply does not see the shortage.

### F6 ⭐ The house-price target `ph_eq` is nearly empty

`beta_phy = 0` (income, RETIRED), `beta_phuc = 0` (user cost, RETIRED), `beta_rent_ph = 0`
(rents, *"BK-infeasible: loading the I(1) rent into the reverting ph_eq injects a near-unit-root
mode"*). What remains is `−theta_uc·uc_trend − theta_stamp·tau_stamp_gap`. The `.mod` says so
itself: *"ph_eq inert → reverts to TREND"*.

ECB-MC's house-price target (eq.59) is `rp^H* = α + β1·yh − β1·kh + β3·uc^HP` — income, the
housing **stock** with the same coefficient and opposite sign (an inverted demand curve), and the
user cost. PEER-A's Q is built on rents with vacancy and tax adjustments. AUSPAC's house price is
therefore momentum (`rho_ph = 0.51`) + real rate (`alpha_ph_r = −0.83`) + scarcity
(`alpha_ph_hd = 0.85`) around a slow trend, with no income, rent or user-cost anchor.

The `beta_rent_ph` reason is a real technical constraint, not an oversight — but it is worth
recording that **both AU comparators build housing on rents**, and that AUSPAC has `p_Qdw_level`
live and unused for this purpose.

### F7 Possible population double-count

`dln_pop_bar` enters **twice**: inside `ln_Leff_cyc` (the target anchor, LR elasticity 1) and
again directly in the short run at `kappa_ih_pop = 1.0`. The objects differ (level vs growth
deviation), so it is not a literal duplication, but a single demographic shock hits the equation
through both. No reference does this; PEER-A, the closest, uses **adult-vs-total population
composition** in the short run and puts the level effect in the trend. Worth a measurement.

### F8 The target anchor is effective labour supply, not output or permanent income

`ih_hat` anchors on `ln_Leff_cyc` = pop × participation × hours × (1−u*) × λ_N. ECB-BASE/MC
anchor on **output** (elasticity imposed 1); FR-BDF on **permanent income** `PV(y_H)` — the same
object its consumption target uses. Given XM-C3 just made AUSPAC's consumption target read
`pv_yh`, there is now an obvious symmetry argument for housing. Anchoring the desired dwelling
stock on effective population is defensible on its own terms and is arguably the more natural
long-run driver for housing specifically — but it is a divergence that is currently undocumented
as such.

---

## 4. Where AUSPAC is ahead

- **Endogenous, time-varying transaction costs.** `tau_stamp_gap` with `theta_stamp = 2.0`
  capitalising into `ph_eq`, plus `a_to_stamp = 1.50` on turnover. ECB-BASE carries the same
  economic object as a **calibrated constant** (`α^uc,H = 0.034`, Muellbauer). AUSPAC makes it a
  policy lever. No other model in the set has this.
- **Property-tax gap** `tau_prop_gap` inside the user cost — absent from all five references.
- **Turnover → debt → DSR chain** (`to_gap → d2y_gap → DSR_gap`) with endogenous leverage —
  households.md already recorded this as unique among the five.
- **Dwellings as a quasi-industry** with a production-of-rent ratchet (`kappa_qh = 0.95`,
  `ln_QN_dw = kappa_qh·ln_K_dw + …`). PEER-A has `creeq: cre = xrcre·kdw(-1)` — the same idea —
  but ECB/FR-BDF do not carry a dwellings production sector at all.
- **Demographics in housing at all**, which the three European models entirely lack.

---

## 5. Recommended order if this is pursued

1. **F1 `a_ih_uc`** — the highest ratio of economic content to effort. The object already exists
   and is already correct; only the loading is zero. Impose the family value (ECB-BASE −0.16,
   FR-BDF −0.071) as a disclosed calibration, or re-estimate on the current vintage. This also
   moves housing investment onto the **mortgage** rate, which is what an AU model should use, and
   connects the `i_lh`/`omega_lh`/`spread_lh` machinery that already exists.
2. **F5 scarcity → supply** — a direct `hd_gap` leg in `ih_hat`, PEER-A `a11dw` precedent. The
   most economically consequential gap.
3. **F2/F3 together** — move the relative-price leg into the target and split new from existing,
   FR-BDF-style; resolve the `b3_ih` comment-vs-code mismatch and put the accelerator in Δ form.
   Structurally identical to the XM-C5 repair just made on the consumption side.
4. **F7** measure the population double-count; **F4/F6/F8** document as disclosed divergences.

---

## 6. OUTCOME — implemented 2026-08-09, in this order

| item | verdict |
|---|---|
| **F1 → XM-H1** | **ADOPTED.** `a_ih_uc` 0 → −0.3132; `a_ih_i`/`a_ih_pi` retired to 0. The rate channel now runs through `uc_h_gap` (mortgage rate + adaptive capital gain + property tax), not the bare policy rate. **Size deliberately unchanged** at adoption — this pass re-routes without re-sizing, so the gate evidence stays readable. IRF moved −0.5536 → −0.5533. |
| **F5 → XM-H2** | **ADOPTED.** `a_ih_hd = 0.3010` on `hd_gap(−1)`, unit LR elasticity on the same construction as `a_ih_y`. Supply can now see the shortage. |
| **F2/F3 → XM-H3** | **ADOPTED.** Relative price moved to the **target**, split at FR-BDF's 4:1 (`a_ih_ph = 0.0434` existing, `a_ih_pnew = 0.1736` new, entered negative); `b_ph_ih` → 0. Accelerator `b3_ih` moved to the **change** form, resolving the comment-vs-code mismatch. ⚠ The near-unit-root hazard that keeps `beta_rent_ph` at zero did **not** materialise: max&#124;eig&#124; R2 went *down*, 1.090898 → 1.090871. That hazard is specific to the I(1) rent, not to level-price targets generally. |
| **F7 → XM-H4** | **CLEARED, no action.** Under a permanent +1% population shift, `ln_K_dw` @Q200 is 0.9652 / 0.9660 / 0.9668 % at `kappa_ih_pop` = 0 / 0.5 / 1 — identical to three decimals — while the Q40 transition moves 0.4211 → 0.4362. A pure speed device; the permanent level stays in `ln_Leff_cyc`. Artefact: `dynare/diagnostics/xm_housing_probe_report.txt`. |
| **F4, F6, F8** | **DOCUMENTED as disclosed divergences** at `b0_ih`, `beta_rent_ph` and `a_ih_y` in the `.mod`, and in S05 of the paper. `b0_ih` is a promoted AU estimate and was **not** changed. |

**Also fixed in passing:** the Appendix B housing entries were **both wrong** — the
`ln_ih_level` slot displayed a bare accumulator identity for what is actually the PAC
short-run equation, and the `ih_hat` slot displayed a garbled version of that short-run
equation for what is actually the target. This is the housing twin of the `c_hat` defect the
register already recorded for the consumption appendix. Both rewritten.

**Battery**: all three BK gates PASS · GN identity 1.11e-16 · C21 reproduces the documented
fragility set exactly · repin + both derived-pin cross-checks PASS · C18 pin at p58.0 inside
the band · Checks E/F/G/I + Appendix B/C/D PASS · `find_dead_names` 0 dead · paper rebuilds.
**EIG_PIN re-pinned both roots**: R2 → 1.090871168, R1 → 2.221156931 (+2.08e-03, the largest
R1 displacement recorded, and expected — H1/H3 change the housing PAC block's own target
composition and the R1 jumper set is 5 PV roots + 6 PAC roots). Dims **433/93/734**.

**Behaviour**: the monetary IRF *shallowed* slightly, VAR −0.5536 → −0.5354 @Q7, and full-MCE
CPI improved to −0.1368 %/q (**8.8%** of bound headroom). The regime ordering is unchanged and
its spread narrowed further, 0.060 → 0.047 pp.

## 7. What is left, and deliberately so

- **The user-cost channel is right-shaped but small.** `a_ih_uc = −0.3132` reproduces the
  retired policy-rate magnitude (−0.26% of housing investment per annualised pp). The family
  implies −1.7% (FR-BDF) to −2.4% (ECB-BASE). Closing that is a **re-sizing** decision, and
  doing it in the same pass as the re-routing would have made neither measurable. Next.
- **Both relative-price legs remain an order of magnitude below FR-BDF's absolute levels**
  (γ₁ = −2.2, γ₂ = +0.55). Same argument: shape first, scale second.
- **`b0_ih`** stays at 0.5397 — a promoted AU estimate, defended in prose.
- **`ph_eq`'s thinness (F6)** stands, because `beta_rent_ph` is blocked by a genuine
  stationarity constraint. But H3's result — a level *price* target that did not move the
  jumper root — suggests the rent leg may deserve a re-test with a stationarised rent object.
