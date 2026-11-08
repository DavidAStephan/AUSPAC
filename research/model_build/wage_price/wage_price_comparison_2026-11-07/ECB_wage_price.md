# ECB-BASE / ECB-MC / ECB-(RE)BASE: wage and price block

Sources: ECB-BASE = WP 2315 (Angelini et al. 2019); ECB-MC = WP 3119; RE-BASE = WP 2965. Page numbers are the printed page numbers. Text was extracted with `pdftotext -layout` into this folder (`ecb-*.txt`).

## 0. Architecture (all three papers)
- Production is **Cobb-Douglas**, `Y = A K^α (ζN)^(1−α)` (BASE §3.2.1 p.29; MC A.2 p.42). Neither paper uses CES; the only "elasticity of substitution" mentions are elsewhere (BASE p.44, a unit elasticity imposed as a prior in another block).
- The core deflator is the **GDP deflator at market prices** (`YED`). Neither paper has a value-added or basic-price deflator equation. ECB-MC's glossary lists `DE_MUD_N`, "Mark-up indicator (GDP deflator at basic prices growth − ULC growth)" (p.90), but no equation in Appendix E uses it (grep).
- Wages and the GDP deflator are **not PAC/ECM equations**. They are New-Keynesian Phillips curves (Galí–Smets–Wouters 2012 plus Cogley–Sbordone 2008 trend indexation). They come from **WAPRO**, a small Bayesian-estimated semi-structural system, and are exported into the main model (BASE §3.2.3 pp.32–35, App. B.4 pp.79–85; MC §2.1.4 pp.10–11, A.2.3 pp.44–48).

## (a) Wage equation
**ECB-BASE eq.(45), p.34 (= B.62, p.82):**
```
π^w_t + π^C_t = 1/(1+β_w δ_w) { (1−β_π^w)(1−δ_π^w)(π̄_t + Δȳ_t)
               + β_π^w E_t(π^w_{t+1}+π^C_{t+1}) + δ_π^w|γ_π^w (π^w_{t−1}+π^C_{t−1})
               − β_û^πw û_t + ξ_w ŵ_t } + e
```
Here π^w is **real** wage (compensation per employee) inflation, so π^w + π^C is nominal wage growth indexed to the consumption deflator. The equation has a trend-inflation-plus-trend-growth attractor, a one-step-ahead expectation, a lag, the unemployment gap, and the wage gap ŵ. The lag coefficient is written δ in (45) and γ in (B.62). Table D.14 lists both γ (AR, 0.39) and δ ("indexation on cons. deflator", 0.14).
⚠ The printed sign is `+ξ_w ŵ`, yet ŵ also enters the price curve with a + sign as marginal cost. Taken literally that destabilises the real wage, so either ŵ carries a different sign convention here or the sign is a typo. The paper does not resolve this.

**ECB-MC coded (DE, Appendix E "WAGE", p.79).** The equation is written as the **level gap of real compensation per employee** (in %), not as wage inflation:
```
G_C_CER = (0.4112·G_C_CER_VE + 0.3·G_C_CER(−1) + 0.1609·(EHIC − π_target)
           − 0.5523·G_A_YED + 0.3913·G_A_YED(−1)) / 1.1234  − 0.0921·G_R_LUN(−1) + res
log C_CER = G_C_CER/100 + log C_CER_TAR ;  log C_CEN = log C_CER + log HH_COD
```
`G_C_CER_VE` is a VAR forecast of the gap. `G_A_YED` is GDP-deflator inflation minus its target, so a surprise in prices lowers the real wage for a while [inferred: nominal stickiness]. The divisor is 1 + 0.4112×0.3, which is the 1/(1+βδ) form. The **lagged** unemployment gap (u − NAIRU) sits outside that divisor. The main-text eq.(47), p.48, repeats BASE (B.62) verbatim, so **the text and the code differ in form**.

## (b) GDP-deflator equation
**ECB-BASE eq.(44), p.33 (= B.56, p.81):**
```
π_t = 1/(1+β_π δ_π) { (1−δ_π+δ_πβ_π−β_π) π̄_t + β_π E_t π_{t+1} + δ_π π_{t−1}
                      + β_ŷ^π (ŵ_t + α/(1−α) ŷ_t) } + e
π̄_t = (1−β_π̄)π_ss + β_π̄ π̄_{t−1} + δ_π̄(π_{t−1} − π̄_{t−1})        (B.57)
```
This is hybrid NKPC inflation around a drifting attractor, with real marginal cost = wage gap + α/(1−α)×output gap. The paper derives the cost term from GSW's markup deviation `−α/(1−α)ŷ − ŵ + αk̂`, with the capital gap assumed closed (p.34).
[inferred] With k̂ = 0, n̂ = ŷ/(1−α), so `ŵ + α/(1−α)ŷ` equals the **real ULC gap measured at actual productivity**, with ŵ measured against trend productivity (see c). The term is the Cobb-Douglas MPL = W/P condition in gap form. There is **no price-level ECM and no explicit markup-over-ULC target**: the level of the real wage relative to productivity is pinned through ŵ.

**ECB-MC coded (DE, "WAPRO", p.79):**
```
A_YED = (0.3873·A_YED(−1) + 0.6295·A_YED_VE + 0.000625·Σ_{k=0..7} π^MED_{t−k}
         + 0.2269·EHIC + 0.1214·(G_C_CER + 0.4286·G_YER)) / 1.2443 + tax terms + res
```
`G_C_CER` (the real-wage gap) is the wage gap. α/(1−α) = 0.4286 implies **α = 0.30**; BASE calibrates α = 0.372 (Table D.12, p.100). The 0.3873, 0.6295 and 0.1214 are **identical to the EA posterior modes**. The constants reproduce exactly the **RE-BASE energy-augmented curve** (RE-BASE p.9) with φ_π = 0.000625: the denominator is 1+βδ+βφ+δφ−βδφ = 1.24428 and the attractor coefficient is (1−δ)(1−β)(1−φ) = 0.22685 [inferred from the arithmetic]. `EHIC`, the long-term inflation expectation, plays the role of π̄.

## (c) Long-run targets
- **Wage target, ECB-MC coded (p.79):** `log C_CER_TAR = const + trend·TTREND + log T_YER − log T_LNN + log YED − log HH_COD`, with unit coefficients (`coeff_one`). The target real consumption wage equals **trend (potential) output per trend employee** times the producer/consumer price wedge YED/COD, plus a constant (≈ log labour share [inferred]) and a deterministic trend. So the target is **productivity-indexed at trend productivity**, which amounts to a constant (trend-drifting) labour share. Trend nominal wage growth is `T_A_C_CEN = potential growth − population growth + EHIC` (p.79).
- **ECB-BASE:** ŵ is "the discrepancy between actual wages and the wage target in line with the first order condition for labour demand" (p.34), with FOC `(1−α)(Y/N)MC = W` (p.31). The exact data formula for ŵ is **not printed**; ŵ is imported into WAPRO as an observable "from ECB-BASE" (p.85).
- **Price:** there is no separate price-level target (see b). The steady state is π̄ → π_ss. The real-wage level is anchored by the wage target.
- **Employment (related):** BASE/MC text gives `n* = mc + log(1−α) + y − w` (BASE p.31 eq.42; MC p.43 eq.34). The ECB-MC code instead has `log OLNN = −0.015·G_C_CER + log T_LNN`, i.e. trend employment with a small real-wage-gap elasticity (p.74). Text and code differ here too.

## (d) Expectations
- BASE backward mode: E_t π_{t+1} and E_t π^w_{t+1} are **one-step-ahead VAR forecasts**, not PAC sums. In ECB-BASE they are dated t−1 to avoid simultaneity (p.84). WAPRO itself is estimated under rational expectations (pp.84–85).
- ECB-MC code: `A_YED_VE` and `G_C_CER_VE` are `var_expectation_model` forecasts (Dynare), not `pac_expectation`. Each draws on the core VAR: EA and country GDP-deflator inflation, output gaps, STN, EHIC, and the own variable (p.79; the coefficient lines are truncated in the PDF).
- **RE-BASE:** under MCE, E_t π_{t+1} and E_t W_{t+1} "are evaluated as a rational expectation forward term" (p.10). The VAR mode uses an ECM-VAR in companion form, replacing E_tπ_{t+1} with ιHx_t (eq.12, p.10). Table 1 (p.17) puts wages and the core deflator forward in **Hybrid MCE** and **Full MCE**; HICP and the other deflators stay "no exp." in every setting. RE-BASE's "m = 1" (p.14) refers to the **quadratic-cost PAC** case (Kennan/Rotemberg), not to the wage-price curves, which are already one-lead NKPCs. The wage curve "is not reformulated" (p.10).
- Long-term inflation anchor, RE-BASE eq.(11), p.10: `π̄_t = ρπ̄_{t−1} + (1−ρ)[ωπ_{t−1} + (1−ω)π*]`. ECB-MC code: `EHIC = 0.75·EHIC(−1) + 0.25·(0.4·A_YED(−1) + 0.6·A_YED_TAR(−1))` (p.79). BASE calibrates ρ = 0.25 and ω = 0.4 in its notation (p.54).

## (e) Indexation and slack
- Price: indexation to past inflation δ_π, plus a Cogley–Sbordone drifting attractor. There is **no unemployment term**; slack enters through ŷ and ŵ.
- Wage: indexation to the consumption deflator (π^w + π^C), lagged nominal wage growth, and the attractor π̄ + Δȳ. Slack is the **unemployment gap û = u − ū (NAIRU)**: WAPRO estimates ū as AR plus AR growth (B.65–B.67, p.83), but ECB-BASE takes it as exogenous (p.85). In ECB-MC, `T_R_LUN` is AR(1) to a constant (p.74), and the wage equation uses `G_R_LUN(−1)`. **Neither paper uses the term "NAWRU".**

## (f) Coefficients (BASE Tables D.13/D.14 p.100, D.16 p.101: Bayesian posterior modes, beta priors)
- **Price:** β_ŷ^π (marginal cost) 0.121 (prior 0.20); δ_π 0.387; β_π 0.630; attractor δ_π̄ 0.097, β_π̄ 0.796.
- **Wage:** β_π^w 0.811; γ_π^w 0.391; δ_π^w 0.141; β_û^πw 0.092; ξ_w **0.500 (s.e. 0.277) in D.14 but 0.103 (s.e. 0.021) in D.16**, an internal inconsistency in the paper.
- α = 0.372 is calibrated (D.12).
- **ECB-MC:** no estimate table for wages or prices (Tables 1–5 cover consumption, investment and trade only). The coded DE price coefficients equal the EA modes. In the coded wage equation, β = 0.4112, lag = 0.3 (a round number, [inferred] calibrated), 0.3913 and 0.0921 equal the EA modes, and 0.1609 and 0.5523 are not traceable to a table.
- General rule (MC p.13): "parameters of the target variables are mostly calibrated … dynamic adjustment … estimated."
- **RE-BASE:** "All Phillips curve parameters are kept as in the original estimation". φ_π and p are calibrated to the energy-crisis pass-through, and ρ is re-calibrated (pp.9–10).

## (g) Other deflators
- **ECB-BASE generic form, eqs.(46)–(47), p.35:** `p* = (1−ω)p_y + ω p_m`, with ω the import content from IO tables, and `Δp = β0(p*−p)_{−1} + β1Δp* + β2Δp*_{−1} + (1−β1−β2)Δp_{−1}`, which imposes dynamic homogeneity. This covers the demand deflators and core HICP. Government investment deflator: eq.(25), p.23, ν = 0.16. Government consumption deflator: an identity from the consumption deflator, public wages and productivity. In WAPRO, π^C = 0.81π + 0.19π^m (B.61; Table D.16).
- **ECB-BASE trade (pp.26–27):**
  - Export target `xxd* = α + cxd + 0.73(κ mxd + (1−κ)p_y − cxd)` (eq.30; D.8).
  - Extra-EA import target on competitors' prices, energy (0.12) and p_y (0.30) (eq.31; D.9).
  - Intra-import target `mnd* = mxd + 0.45(p_y − mxd)` (eq.32).
- **ECB-MC coded:**
  - HICP chain (p.73): `OHEF = (1−s_c)YED + s_c MEED + trend`; `OHEG = (1−ω)YED + ω(MED/EXR)`; `OHIF = YED + trend`. Short-run ECMs are written as deviations from `EHIC/400`, and `HICP = HEX^(1−w) HEG^w`.
  - Consumption deflator (p.76): `OCOD = HICP + const + trend`, with short-run homogeneity across ΔHICP, ΔYED and ΔMED. This anchors it to **HICP, not directly to YED/MTD**, which is a change from BASE.
  - Investment deflators: `OITD`, `OIHD = (1−s_i)YED + s_i MTD + trend` (p.76).
  - Imports (pp.77–78): `OMEED = ωCMD + (1−ω)YED + trend`; `MTD = MEED^(1−s)(MED/EXR)^s`; extra-EA `OMXD` on CMDEX, energy and YED.
  - Exports: `OXTD = CXD + β(YED−CXD) + β(MED/EXR−CXD) + trend`, with the short-run unit pass-through of ΔYED imposed.
  - The GDP-deflator curve itself takes no import or competitor prices; only energy enters, in MC and RE-BASE.

## Bottom line vs EMMA
ECB matches EMMA in one respect: marginal cost in the price equation is the Cobb-Douglas real ULC gap, `ŵ + α/(1−α)ŷ`, and the wage is anchored to trend productivity, which implies a constant labour share.

ECB differs from EMMA in four respects:
1. Price is an **inflation NKPC with no markup/price-level ECM**.
2. Cobb-Douglas, not CES.
3. The core deflator is the GDP deflator at market prices, not a value-added deflator.
4. The wage-curve slack is the unemployment gap to the NAIRU, with real-wage-gap error correction. In ECB-MC the wage equation is coded in real-wage-gap levels.
