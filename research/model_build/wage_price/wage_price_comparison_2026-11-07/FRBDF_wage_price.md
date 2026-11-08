# FR-BDF wage and price blocks (read from the papers)

Sources: **L19** = Lemoine et al. (2019), BdF WP 736 (`references/wp736.pdf`), printed pages (PDF page = printed + 3).
**U26** = Dubois et al., "Re-estimated FR-BDF", BdF WP 1044, May 2026 (`references/FR-BDF-update.pdf`), printed pages.
Checked by rendering pp. 42 and 47 of L19 (the bars and superscripts that pdftotext drops).

## (c) Long-run VA price target: a markup over efficient unit labour cost, from the labour FOC

- CES technology, labour-augmenting: `Q = γ[αK^((σ−1)/σ) + (1−α)(E H N)^((σ−1)/σ)]^(σ/(σ−1))` (eq 24, p.31).
- Labour FOC under a constant markup µ: `W̃/P_Q = ((1−α)/µ) γ^((σ−1)/σ) E H (Q/(E H N))^(1/σ)` (eq 27, p.33). This is EMMA's MPL = µ·W/P.
- Combining eq 27 with eq 24 gives the factor price frontier (eq 29, p.33). Capital enters through its **marginal product** Q'_K (eq 30), **not** through the user cost: capital has adjustment costs, so the capital FOC (eq 26) is not imposed (p.33–34).
- The estimated target is eq 38 (p.36), restated on p.42:
  `p*_Q,t = c0 + σ/(1−σ)·log(1−α) − 1/(1−σ)·log[1 − α^σ (Q̄'_K,t/γ)^(1−σ)] + log( W̃_t / (Ē_t H_t) )`.
  - It carries a **unit coefficient** on log total labour cost per efficient hour. W̃ is gross wages plus employer contributions.
  - It uses **trend** efficiency Ē, not actual productivity: the Solow residual is replaced by Ē because it is cyclical (p.35). Ē is a broken deterministic trend with a 2008Q3 step and AR smoothing.
  - It uses the HP-**trend** marginal product of capital Q̄'_K, which follows an AR(1) in projection (p.35–36).
  - The theoretical constant is c0 = log(µ/γ) (eq 41, p.37). **Only c0 is estimated.** σ, α, γ and µ come from the "model-consistent calibration" (Table 4.3.2, p.39): σ 0.53, α 0.26, γ 0.34, µ 1.31.
  - ⚠ Table 4.4.2 (p.42) prints µ 0.335 and γ 1.31 (s.e. 0.001). That looks like µ and γ swapped, with the estimated row really being c0 [inferred].
- The same FOC gives the employment target (eq 55, p.51): `n*_S = b0 + q − ē − h − σ(w̃ − p_Q − ē − h)`, with only b0 estimated.

## (b) VA price short run: a PAC equation (L19 eq 44, p.42; Table 4.4.3)

`π_Q,t = PV(π*_Q)_t|t−1 + β0[p*_Q,t−1 − p_Q,t−1] + β1 π_Q,t−1 + β2 ŷ_t + (1−β1−ω) π̄*_Q,t−1 + ε`

- Estimates: β0 = 0.06 (0.02), β1 = 0.50 (0.09), β2 = 0.09 (0.03); ω = 0.46 is imposed (no s.e.) by growth neutrality, sum d_i = ω (p.25–26). R² 0.40, sample 1997Q1–2017Q4.
- β2·ŷ_t is an ad hoc current-demand term for "non-optimizing firms".
- π̄*_Q is the HP trend of target inflation. It is exogenous in simulation: AR(0.95) toward π̄ = 0.0048 per quarter (eq 48, p.43).
- PAC discount factor β = 0.98, calibrated (p.29).
- Reading: VA inflation error-corrects slowly (6% a quarter) toward the markup-over-ULC level, plus the expected PV of target growth, its own lag and the output gap.

## (a) Wage equation: a Galí NK wage Phillips curve, with no level target

- Structural form: `π_W,t − x_t−1 = α + βE_t−1[π_W,t+1 − x_t] − λ(u_t − u_N,t)` (eq 49, p.45).
- Indexation: `x_t−1 = c1 π_C,t−1 + c2[π_W,t−1 − c1 π_C,t−2]` (eq 50, p.46).
- Estimated form (eq 52, p.47; Table 4.5.3, p.48):
  `π_W,t = β0 + [Δē_t + π̄_t] + β1(π_C,t−1 − π̄_t−1) + β2[π_W,t−1 − Δē_t−1 − π̄_t−1 − β1(π_C,t−2 − π̄_t−2)] + β3(Δ4(w^m_t−1 − e_t−1) − π̄_t−1) + β4 PV(û)_t−1|t−2 + ε`
- Estimates: β0 −5e−4 (centring constant, phased out in simulation), β1 0.24 (0.1), β2 0.32 (0.1), β3 0.22 (0.1) on the minimum wage, β4 −0.32 (0.2). R² 0.18, sample 1997Q2–2017Q4.
- The minimum wage is endogenised by an indexation rule (eq 51, p.46).
- Reading:
  - Wage growth is anchored to **trend efficiency growth plus the inflation anchor** (Δē + π̄).
  - Short-run terms are partial indexation to lagged CPI (consumption deflator) inflation, wage persistence, the minimum wage, and the **expected discounted unemployment gap**.
  - **There is no error-correction toward a wage level, a wage share or the MPL.** Footnote 38 (p.45): "We also considered a wage setting approach but obtaining a significant coefficient of adjustment toward the long run proved difficult."
  - [inferred] The level of the real product wage per efficient hour is therefore pinned only by the price side, through eq 38.
- Long run: labour supply is vertical, and u returns to an exogenous u_N (from a Kalman-filtered price Phillips curve, p.40, p.45).
- Implied partial-equilibrium slope ∂π/∂u = 0.34, or 0.45 against the annual output gap (eq 54, p.48).

## (d) Expectations

- **VAR-based (E-SAT) is the estimation and forecasting regime** (p.29–30; footnote 84 p.116).
- **PV(π*_Q)** is the PAC present value. Three auxiliary equations are added to E-SAT (Table 4.4.4, p.44):
  - target growth: `π*_Q = β0(π_W − Δē) + (1−β0)π̄*_Q`, with β0 = 0.59 (eq 45, p.42);
  - an efficient-real-wage Phillips curve: `(1−ρL)(π_W − Δē − π̄*_Q) = β0 û`, with ρ 0.25 and β0 −0.04, R² 0.02 (eq 46, p.43);
  - Okun's law: û on ŷ with AR(1) errors, coefficients 0.946 and −0.246 (eq 47).
  - Reading: expected price-target growth is driven by expected efficient wage growth.
- **PV(û)** is a constant-discount present value. Its Okun auxiliary is in eq 53 and Table 4.5.2 (p.47). The MCE form is `PV(û)_t = 0.02 û_t + 0.98 PV(û)_t+1` (eq 137, p.116).
- **MCE and hybrid** (financial variables forward, the rest VAR) are simulation options only (§6.1, p.116–117).
  - The coefficients are **not re-estimated**; only the PV terms are swapped.
  - The PAC PV becomes a lead recursion: `PV(π*_Q)_t = 0.06π*_Q,t − 0.03π*_Q,t+1 + 1.41PV_t+1 − 0.48PV_t+2` (eq 138, Table 6.1.1).
  - MCE runs under perfect foresight, as deviations from a baseline that is identical across regimes.

## (e) Indexation and gap terms

| | Wages | VA price |
|---|---|---|
| Indexation | Lagged CPI, coefficient 0.24; lagged wage, 0.32 | Own lag, β1 = 0.50 |
| Anchor | π̄ (Consensus/professional CPI forecast), one anchor for all inflation | π̄*_Q |
| Gap term | Expected PV of the **unemployment** gap | Current **output** gap ŷ |

The VA price also reads labour-market slack indirectly, through PV(π*_Q) via û. The policy-function weight on û_t−1 is −1.1e−2.

## (g) Other deflators: ECMs, with targets = IAD-weighted p_Q and import prices (L19 §4.7, pp.75–83)

| Deflator | Target | Short run |
|---|---|---|
| Consumption (ex VAT) | `p*_C = 0.77 p_Q + 0.23 p_M + trend` (eq 79, p.76); import weight calibrated from the import content of demand | `π_C = (1−β0−β1)π̄_Q + 0.63π_Q,t + 0.16π_Q,t−1 + 0.05Δ(P_MNRJ/P̄) − 0.05(p_C − p*_C)_t−1` (eq 80) |
| Business investment | `(1−0.27)p*_Q + 0.27[(1−0.25)p_MO + 0.25p_MNRJ]` (eq 81–82) | |
| Household investment | 0.83 p_Q + 0.17 p_M (eq 83–84) | |
| Exports | `0.73[(1−0.33)p_Q + 0.05p_MNRJ + 0.28p_MO] + 0.27p_CX` (eq 85, Table 4.7.8) | Short-run π_Q coefficient 0.89 |
| Non-energy imports | `0.56p_Q + 0.44p_CM − 0.31ω` (eq 88, Table 4.7.10) | |
| Energy imports | `0.18p_Q + 0.82(p_OIL − usd)` (eq 90, Table 4.7.11) | |
| Government consumption | | `0.54(π_W,t−1 − Δē_t−1) + 0.46π̄_t−1`, calibrated (eq 92, p.83) |

- p_M is an accounting identity (eq 87).
- Import prices therefore carry feedback from p_Q; pass-through to the consumption deflator runs through import weights and a non-linear energy term.
- Wages feed prices only through W̃ in p*_Q (and the government deflator). Prices feed wages through π_C.

## (f) What the 2026 update changed (U26)

**VA price**
- "Neither the target equation nor the short-term equation have undergone any structural modification"; dummies were added (p.28).
- New estimates (eq 16, Table 3.3.3, p.29): β0 0.05, β1 0.20 (was 0.50), β2 0.09, ω 0.62.
- Calibration (Table 3.1.5, p.20): σ 0.4951, α 0.21, γ 0.26, µ 1.33, c0 1.64.
  - σ is now **estimated from the employment FOC**, using observed productivity as a proxy (Table 3.1.3, p.17), because the investment-based σ was unstable.
  - γ = mean(Q/K) over 2019.
  - Ē has a second break and a −5.9% COVID step; trend growth is 0.67% (was 0.87%).
- The auxiliary wage-PC slope fell from 0.53 to 0.46 (p.31).

**Wages**
- Same eq 24 (p.33) plus COVID dummies. Estimates: β1 0.25, β2 0.17, β3 0.12, β4 −0.31; R² 0.97 (Table 3.4.3, p.35).
- The PV(û) Okun auxiliary coefficient is −0.20 (was −0.27).
- The partial-equilibrium slope is 0.21, or 0.2 against the output gap, described as a "flatter wage Phillips curve" (eq 26, p.35).
- The minimum wage is now hourly, with lags (eq 23, p.32).
- New forecasting-side equations: negotiated wages (unemployment gap −0.14) and the monthly basic wage (eqs 27–28, p.36).

**Employment and expectations**
- In simulation, the employment trend is anchored to the FOC target using filtered q (p.39).
- Expectation regimes are unchanged. Finance PVs now use information dated t (p.12, p.21, p.62).

**Deflators and trade prices**
- Consumption: adds non-energy import inflation (0.061) and dummies.
  - ⚠ Table 3.6.3 prints the target β0 as 0.78 against eq 52's import-weight slot (2019: 0.23). This is probably the p_Q weight [inferred].
- Business investment target: d1 = 0.717 on p_Q (eq 55).
- Export short-run π_Q coefficient: 0.52, which the text says fell from 0.88.
- Imports add a synthetic oil and gas price index (eqs 115–116).
- A new HICP block was added (p.62).
