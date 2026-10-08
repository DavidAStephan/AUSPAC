<!-- written 2026-10-07 by the DB3.1 reading agent; every number is a pointer to the cited page -->
# DB3.1 — The class papers' long-run price targets (reading record, no model claims)

Sources (repo `references/`): **wp736.pdf** = Lemoine et al., FR-BDF, BdF WP 736 (142 pp); **FR-BDF-update.pdf** = the FR-BDF
re-estimation update (133 pp); **ecb-mc.pdf** = ECB WP 3119, ECB-MC (104 pp); **ecb-base.pdf** = Angelini et al., ECB WP 2315,
ECB-BASE (123 pp). Page numbers are **PDF page / printed page**. Tags: `[stated]` read on the page; `[inferred]` my reading.

## 1. FR-BDF (wp736) — value-added price of market branches, §4.4

**Long-run target = the factor-price frontier, eq. (38) p.39/36, restated p.45/42** `[stated]`:

    p*_Q,t = c0 + σ/(1−σ)·log(1−α) − 1/(1−σ)·log(1 − α·(Q'_K,t/γ)^(1−σ)) + log( W̃_t / (Ē_t·H_t) )

- **It is a markup over the efficient hourly labour cost**: `c0 = log(µ/γ)` (eq. 41 p.40/37), µ = 1.31 calibrated (Table 4.3.2
  p.42/39; fn 28 p.39/36). The labour-cost term is `W̃/(Ē·H)` = total labour cost per head (gross wage + employer contributions,
  Table 4.3.1 p.35/32) per hour, deflated by **trend** labour efficiency `Ē` (p.38/35: "the Solow residual is replaced by trend labor
  efficiency Ē_t in each equation") `[stated]`. So the ULC in the target is **trend-productivity ULC**, not actual ULC `[stated]`.
- The second regressor is the **HP-trend marginal return on capital** `Q'_K` (p.44/41, Table 4.4.1): the FPF uses the marginal
  product of capital rather than the user cost (p.37/34, p.44/41) `[stated]`. Only the intercept c0 is estimated (p.45/42).
- **Import prices do NOT enter the VA price target** `[stated]`: eq. (38) has no import-price term. Import prices enter the *other*
  deflators' targets as IAD-weighted combinations, e.g. consumption deflator eq. (79) p.79/76 `p*_C = (1−β0)p_Q + β0·p_M + β1·T + β2`,
  β0 = 0.23 (Table 4.7.2); business-investment deflator eq. (81) p.80/77; §4.7 p.78/75 "their long run relation is modeled as a
  linear combination of market value added and import prices".
- **No price-level anchor (no inflation-target price-level path) in the target** `[stated]`: no `π̄·t` or trend-price term in eq. (38).
  A trend price `P̄_t` growing at π̄ exists but is used only to normalise the energy-price term of eq. (80) (fn 53 p.79/76).
- Short run, eq. (44) p.45/42 `[stated]`: `π_Q,t = PV(π*_Q)_{t|t−1} + β0(p*_Q,t−1 − p_Q,t−1) + β1·π_Q,t−1 + β2·ŷ_t + (1−β1−ω)·π̄*_Q,t−1 + ε`,
  β0 = 0.06, β1 = 0.50, β2 = 0.09, ω = 0.46 (Table 4.4.3). `π̄*_Q` = HP trend of target inflation, exogenous in simulation,
  eq. (48) p.46/43 `π̄*_Q,t = 0.95·π̄*_Q,t−1 + 0.05·π̄`, π̄ = 0.0048/q `[stated]`.
- (Table 4.4.2 p.45/42 prints µ = 0.335, γ = 1.31 — transposed relative to Table 4.3.2 p.42/39, γ = 0.34, µ = 1.31 `[inferred]`.)

## 2. FR-BDF update — §3.3 "Value added price"

- **Target unchanged** `[stated]` p.31/28: "Neither the target equation nor the short-term equation have undergone any structural
  modification relative to the 2019 version"; the same FPF equation is restated p.31/28 (eq. 4 of the update, §3.1). Re-calibrated:
  σ = 0.4951, α = 0.21, γ = 0.26, c0 = 1.64 (Table 3.3.2 p.32/29) `[stated]` ⇒ µ = γ·e^{c0} ≈ 1.34 via eq. (41) of wp736 `[inferred]`.
- Short run eq. (16) p.32/29 = wp736 eq. (44) plus dummies; β0 = 0.05, β1 = 0.20 (was 0.50), β2 = 0.09, ω = 0.62 (Table 3.3.3) `[stated]`.
- Same answers as §1: trend-efficiency ULC + trend return on capital, no import prices, no price-level path `[stated]`.
- Long-run inflation anchor raised: "inflation target for both France π̄ and π̄_ea is now 2% annually" p.26/23; πbar 0.0048 → 0.0050/q
  (Table 3.2.1 p.28/25) `[stated]`. BGP output growth 0.87 %/yr (p.24/21).

## 3. ECB-MC (WP 3119) and ECB-BASE (WP 2315) — GDP deflator via WAPRO

**No level target for the GDP deflator in either model** `[stated]`: it is an inflation Phillips curve around a time-varying attractor.
ECB-MC eq. (36) p.46/45 ≡ ECB-BASE eq. (44) p.34/33 ≡ (B.56) p.82/81:

    π_t = 1/(1+β_π δ_π) · [ (1 − δ_π + δ_π β_π − β_π)·π̄_t + β_π·E_t π_t+1 + δ_π·π_t−1 + β^π_ŷ·( ŵ_t + α/(1−α)·ŷ_t ) ] + e^π_t

- "Marginal costs are approximated via a combination of the output gap and the wage gap" (ECB-MC p.46/45; ECB-BASE p.81/80) `[stated]`.
  The wage gap ŵ is "the discrepancy between actual wages and the wage target in line with the first order condition for labour
  demand" (ECB-BASE p.35/34), i.e. the FOC `(1−α)(Y/N)·MC = W` (p.32/31; ECB-MC p.44/43 `n* = mc + log(1−α) + y − w`) `[stated]`.
  ⇒ in the long run ŵ = 0 pins the real wage to productivity × MC, which is a **markup-over-(actual-productivity)-ULC relation
  enforced through the wage gap, not through a price-level target** `[inferred]`. ECB-MC's database carries a "Mark-up indicator
  (GDP deflator growth − ULA growth)" `DE_MUD_N` (p.91/90) `[stated]`, no equation shown for it.
- **Capacity** enters only as the output gap ŷ (eq. 36/44); **import prices do not enter the GDP-deflator curve** `[stated]`. They
  enter the *other* prices' long-run levels: ECB-BASE eq. (46) p.36/35 `p* = (1−ω)·p_y + ω·p_m` (ω = import content from I/O tables),
  short run eq. (47) with dynamic homogeneity; ECB-MC eqs. (38)–(41) p.46–47/45–46 for HICP core/energy/food, (45) p.48/47 for the
  consumption deflator; WAPRO import-price Phillips curve (B.58) p.82/81 and `π^C = β·π + (1−β)·π^m` (B.61) p.83/82 `[stated]`.
- **Inflation attractor**, ECB-MC eq. (37) p.46/45 ≡ ECB-BASE (B.57) p.82/81 `[stated]`:
  `π̄_t = (1−β_π̄)·π^EA_ss + β_π̄·π̄_t−1 + δ_π̄·(π_t−1 − π̄_t−1) + e` — "to accommodate medium term deviation of inflation from the
  inflation target". ECB-BASE also runs a long-term-expectations rule, eq. (71) p.54/53:
  `π^e_t = (1−ρ)π^e_t−1 + ρ[(1−ω)π*_t−1 + ω·π_t−1]`, target π* "trending towards 1.9%", ρ = 0.25, ω = 0.4 (p.55/54) `[stated]`.

## 4. What pins long-run inflation; does a one-off cost shock move the price LEVEL permanently?

**FR-BDF (both vintages).** LR inflation = the ECB target: π̄ = 1.9 %/yr (Table 3.1.3 p.24/21), 2 % in the update (p.26/23).
It enters (i) E-SAT's shifting endpoint `(1−λ_π̄ L)(π̄_t − π̄) = ε` and the Phillips curve `(1−λ_π L)(π_Q,t − π̄_t) = κ_π ŷ_t−1`
(p.19/16; update eqs. 9, 14 p.25/22); (ii) the **wage Phillips curve intercept** `[∆ē_t + π̄_t]`, eq. (52) p.50/47 (update eq. 24
p.36/33): "We used only one long run trend (π̄_t) for all inflation types, including wage inflation" `[stated]`; (iii) the VA-price
short run through `π̄*_Q` (eq. 48) and all demand deflators (eq. 80 p.79/76); (iv) the **Taylor rule is EA-wide inside E-SAT only**
(p.19/16) — in the full model "the real interest rate here is exogenous in the long run, determined by the exogenous nominal interest
rate and by the ECB inflation target" (§2.7 p.16/13) `[stated]`.
**Price level**: §2.7 p.16/13 `[stated]`: "As competitors' prices are exogenous, as well as the nominal exchange rate in the long run,
the level of the real exchange rate determines the level of the domestic value added price in the long run." So FR-BDF has a
**price-LEVEL anchor, supplied by the open-economy closure (exogenous nominal exchange rate + foreign price level), not by a
target path** `[inferred from the stated sentence]`. Confirmed by the cost-push IRF (§5.2.6 p.115/112) `[stated]`: a 1 % markup shock
→ VA inflation +1.5 pp peak, then "stays below the baseline during around 20 quarters … Lower inflation with respect to the baseline
after four quarters is necessary for the price level to adjust downward and for the output gap to close through external trade."
⇒ **no permanent price-level drift after a one-off cost shock in FR-BDF**; convergence is slow — "in the absence of independent
monetary policy, the closure of these gaps is only ensured by price-competitiveness mechanisms" (§5.1 p.105/102, ~40 years) `[stated]`.
A *permanent* real shock does shift the level: after the +1 % labour-efficiency shock "the domestic price level is permanently
reduced" (p.117/114) `[stated]` — consistent with a level pinned by the LR real exchange rate `[inferred]`.

**ECB-BASE.** LR inflation = π^EA_ss through the attractor (B.57) and the expectations rule (71); the attractor enters the price curve
(44), the **wage curve's nominal anchor** `(π̄_t + ∆ȳ_t)` (eq. 45 p.35/34; B.62 p.83/82), and the **policy rule**
`i_t = Φ_i i_t−1 + (1−Φ_i)(π̄ + r̄) + (1−Φ_i)Φ_Π π̂_t + Φ_∆Π ∆π + Φ_y ∆ŷ_t` (eq. 48 p.38/37; WAPRO B.64 p.84/83) `[stated]`. The rule
reacts to the inflation gap and output gap, never to a price level; the price curve is in inflation with no level term; the nominal
exchange rate follows PPP/UIP with the domestic price level on the right (eqs. 34–38 p.29–30/28–29, β1 = 1 imposed) so it absorbs a
level shift `[stated]` ⇒ **a one-off cost shock leaves a permanent price-level effect; only inflation returns to π̄** `[inferred]`
(the paper shows no cost-push IRF and makes no price-level statement either way `[stated-absent]`). Demand deflators and HICP are
level-cointegrated with (p_y, p_m) (eq. 46), so they inherit the GDP deflator's level drift `[inferred]`.

**ECB-MC.** Same WAPRO equations (36)–(37), same wage anchor (eq. 47 p.49/48) `[stated]`. Policy: "a common, area-wide, reference
short-term rate … assumed to follow a simple monetary policy rule" (p.12/11), but in projections "the exchange rates as well as a set
of euro area and foreign interest rate is given as an assumptions" (p.43/42), and the monetary-policy BME "deactivates the Taylor
rule" (p.30/29) `[stated]`. HICP short-run equations index to long-term inflation expectations `π^e_t/400` (eqs. 42–44 p.47–48/46–47)
`[stated]`. Price-level conclusion as ECB-BASE `[inferred]`; no cost-push IRF shown `[stated-absent]`.

## 5. Summary table

| model | long-run price target | import prices in LR target? | price LEVEL anchored to a path? | what pins LR inflation |
|---|---|---|---|---|
| FR-BDF 2019 (wp736) | FPF eq. (38): markup µ=1.31 over hourly labour cost ÷ **trend** efficiency, + trend return on capital; level ECM target | No (only in demand/consumption deflators, eq. 79 β0=0.23) | Not to a target path; **level pinned in LR by the real exchange rate with exogenous nominal FX and foreign prices** (p.16/13); cost shock's level is undone (p.115/112) | exogenous π̄ = 1.9 %/yr: E-SAT endpoint, wage-PC intercept `∆ē+π̄`, `π̄*_Q`, deflators; EA Taylor rule only inside E-SAT |
| FR-BDF update | unchanged FPF; σ .4951, α .21, γ .26, c0 1.64 (p.32/29) | No | as above | π̄ = 2 %/yr (0.0050/q), same wiring |
| ECB-BASE (WP 2315) | none in levels: NKPC in inflation around attractor π̄_t with output gap + wage gap (eq. 44); LR ULC/markup relation only through the wage gap = labour FOC | No (only in demand deflators/HICP, eq. 46 `p*=(1−ω)p_y+ωp_m`) | No; level free, FX absorbs it (PPP/UIP eqs. 34–38) `[inferred]` | attractor π̄_t → π_ss (B.57), expectations rule (71) → 1.9 %, policy rule (48) with `(π̄+r̄)`, wage anchor `(π̄+∆ȳ)` |
| ECB-MC (WP 3119) | same WAPRO (eq. 36) | No (HICP/deflator LR levels, eqs. 38–41, 45) | No `[inferred]` | attractor (37); π^e in HICP equations; EA policy rule (p.12/11), rates given in projections (p.43/42) |
