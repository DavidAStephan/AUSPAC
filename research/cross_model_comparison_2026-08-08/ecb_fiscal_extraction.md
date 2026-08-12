<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | written: 2026-08-08 -->
<!-- Reference extraction (not AUSPAC findings): ECB-BASE WP2315 / ECB-MC WP3119 / ECB-(RE)BASE WP2965 fiscal & public-sector blocks. Supports fiscal_public.md. Page cites = printed WP page (+1 for PDF viewer). -->

# ECB-BASE / ECB-MC fiscal & public-sector block (extraction)

Main fiscal treatment: ECB-BASE §3.1.3 (pp. 21–23) and App. B.3 (pp. 74–78); household accounting App. B.6 (pp. 86–88); ECB-MC §2.1.1 (p. 9), App. A.1.3 (pp. 37–38) and the equation listing (pp. 68–80).

## 1. Government expenditure
- ECB-BASE: three-layer behavioural (not optimising) — target `G* = S_g·Ȳ^N` (constant share of nominal potential, 2014–17 average); trend ECM reverting 10%/q to target, growing with smoothed potential (eq. 23); SR ECM with dynamic homogeneity (eq. 24). Items (Table B.1): govt consumption disaggregated into compensation (real ECM), purchases (real ECM), residual (fixed share); **GFCF = generic real ECM, no accelerator, no user cost** ("government investment does not follow an optimizing approach", p. 8); benefits in cash & subsidies nominal ECM.
- Deflators: govt consumption deflator endogenous identity (purchases valued at the private consumption deflator + public wage bill); govt investment deflator ECM around (1−ν)p^y+ν·p^m, ν=0.16 from I-O tables.
- Public labour: employment an identity from a public Cobb-Douglas; public productivity and compensation per head mechanically = aggregate (B.54–B.55). No independent public wage bargaining.
- **Public capital in potential**: via aggregate K only at the common elasticity α — no separate public stock, no externality (ECB-MC code: `SKFR` cumulates GO_ITR+BU_ITR+HH_IHR; `T_YER = α·SKFR + …`).
- **ECB-MC**: entire government block **exogenous** in the forecasting configuration ("the fiscal block is treated as exogenous… it does not exhibit feedback effects", App. A.1.3 p. 38).

## 2. Tax instruments
- `REV_i = τ_i·BASE_i` (eq. 19), implicit rates: corporate DT on GOS+mixed income; household DT on compensation; indirect on consumption+govt purchases; SSC on compensation; two residual items (Table B.2, p. 76).
- Rate dynamics (eq. 20–21): AR(2) deviation from own trend + **α^τ·ŷ output-gap term** (estimated, magnitudes unpublished); trend reverts to a fixed exogenous τ* (2014–17 average) — rates cannot stabilise debt in the published version.
- **Where taxes distort — ECB-BASE: almost nowhere.** No VAT term in HICP/deflators/wages; no SSC labour-cost wedge; no corporate tax in user cost (eq. 10); only housing taxes in the housing user cost. Disposable income: yes (see §6).
- **ECB-MC adds the wedges**: (1) net-indirect-tax terms in the HICP component Phillips curves with **differentiated calibrated pass-through** (energy 1.0, food 0.6, core 0.5; and 0.4 in the GDP-deflator equation) with lag terms distinguishing temporary vs permanent measures; (2) employers' SSC wedge: `C_WAR = C_CER − C_GO_BU_SCN/HH_COD`; (3) **corporate tax in user cost**: `U_ITR = 400·ITD(−1)·(δ + r − (1−δ)·capgains)/(1 − BU_S_DTN)`; housing user cost divides in `S_TIH`. Direct taxes/SSC split across income types by exogenous shares (S_DTNL/S_DTNT/S_SCNL/S_SCNT).

## 3. Transfers & automatic stabilisers
- Benefits in cash = nominal ECM anchored to a constant share of **potential** output; **no unemployment or output-gap term in any spending equation** — expenditure-side automatic stabilisation essentially absent (no unemployment-benefit cyclicality).
- Revenue-side stabilisation dominant: cyclical bases mechanically + the behavioural α^τ·ŷ rate term.

## 4. Budget constraint & debt
- Identities (Table B.3): total revenue/expenditure; `go b9n = go trn − go toe`; **`go mal = go mal(−1) − go b9n + go dda`** — gross nominal debt, DDA set ≈ 0 over the horizon; stock-flow consistent by construction.
- **Interest payments = maturity-rollover rule** (B.52–B.53, p. 77): 94% of the stock stays on the existing implicit rate, ~6%/q rolls at a blend of old implicit and new market rate; new borrowing at half the current market rate. The 0.06 = EA average share of debt maturing within 90 days (2014–17). Slow, calibrated pass-through of market rates into debt service — a genuine strength vs one-period-debt setups.
- Debt-to-GDP not a modelled variable in ECB-BASE (only ECB-MC, in the spread).

## 5. Fiscal reaction function: **none, in all three papers**
- Stated three times in ECB-BASE (pp. 8, 21, fn. 3 p. 9): no debt-deviation term; "the current model does provide a stationary debt level in steady state, but the level itself is not determined"; an "extended version" with debt targeting is referenced but never specified.
- Stationarity comes from exogenous anchors (τ→τ*, G→S_g·Ȳ^N): the debt *ratio* converges but the level is hysteretic; fiscal policy Ricardian-passive by assumption, not rule.
- **RE-BASE does not add one**: Government block "No exp." in every expectation setting (Table 1, p. 20). The govt-spending shock is pure debt-financed with no anticipated financing — and under Full MCE the multiplier is *larger* (permanent-income households front-load the benefit with no expected tax liability). Clean comparative point: **model-consistent expectations without a fiscal rule make the multiplier bigger, not smaller.**
- ECB-MC explicit (§3.5.5, p. 32): "no fiscal rule is active to stabilize the debt ratio, and agents do not expect higher taxes… minimal crowding-out effects."

## 6. Household disposable income
- Pure identities (B.76–B.80): GBPI = CEN + GOS^HH + MIN^HH + NPI^HH; GDI = GBPI − direct taxes − SSC + benefits + other; regrouped into **DINL / DINT / DINP** which the consumption function reads with separate MPCs (Ση=1); RoT consumption reads labour+transfer income only — the key fiscal transmission asymmetry (a transfer hits RoT one-for-one; property income does not).
- ECB-MC code ties HH taxes/benefits to fiscal aggregates by growth links; real income deflated by the private consumption deflator — so **in ECB-MC only**, a VAT change lowers real disposable income via COD; in ECB-BASE that channel does not exist.

## 7. Sectoral net lending, wealth, sovereign spread
- Household sector fully closed (B.81–B.83): NBLP^HH → ΔHHW with revaluation `REV = s0 + s^GB(·) + s^CB(·) + s^COE(·)`; government debt enters household wealth **only through the yield-revaluation weight s^GB** — no Blanchard-Yaari debt-wealth effect.
- Total-economy closure incomplete and admitted (pp. 87–88): NPI unspecified, GOSMIN a residual, no four-sector net-lending matrix.
- **Sovereign spread**: absent in ECB-BASE (no fiscal variable in any interest-rate equation); **present in ECB-MC** — dedicated COUNTRY-PREMIUM block (code p. 72): `CP_10Y = const + ρ·CP_10Y(−1) + b1·G_YER_E10Y + b2·YER_VAR + b3·YER_VAR·DB + b4·DB2YEN_DM(−1) + b5·DF2YEN(−1) + b·DB2YEN_DM_SQ…` — expected 10y output gap, growth volatility, demeaned debt/GDP, **its square**, deficit/GDP, and a volatility×debt interaction. Caveat: `GO_MAL`/`GO_B9N` are exogenous in the delivered configuration, so the debt→spread→interest→deficit→debt loop is structurally available but **not closed**.

## Quick comparative summary

| Feature | ECB-BASE | ECB-MC | RE-BASE |
|---|---|---|---|
| Govt C/I | ECM around potential-share trend | Exogenous | Unchanged, "No exp." |
| Public K in potential | Aggregate K, elasticity α only | Same | Same |
| Taxes | 4 rate×base + 2 residual | Same, exogenous rates | Same |
| VAT → prices | No | **Yes** (0.5–1.0 by component) | No |
| SSC → labour cost | No | **Yes** | No |
| CIT → user cost | No | **Yes** (1/(1−τ)) | No |
| Transfer cyclicality | None | Exogenous | None |
| Debt identity | Yes (DDA≈0) | Debt exogenous | n/a |
| Interest payments | Rollover rule (6%/q maturing) | Inherited | n/a |
| Fiscal rule | **None** | **None** | **None** |
| Debt → spread | No | **Yes**, nonlinear | No |
| Sectoral net lending | HH closed; economy not | HH closed | n/a |

Single most consequential point: in all three papers the fiscal block is an unclosed, non-stabilising accounting-plus-ECM structure with no debt feedback rule — every reported multiplier is a no-financing-response multiplier, and RE-BASE shows the distortion *grows* as expectations become model-consistent.
