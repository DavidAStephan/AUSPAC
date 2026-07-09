## Appendix G: Business-investment PAC rejection on AU data

This appendix documents the one block of the five-block partial replication that **rejects the
wp1044 PAC restriction on Australian data**, and the calibration fallback adopted in production as a
consequence. The other four blocks (VA-price, employment, consumption, housing investment) reproduce
a moderate error-correction structure with the wp1044 growth-neutrality restriction imposed; business
investment alone fails on every specification variant tested, and it fails the *same way* whether the
left-hand side is aggregate non-dwelling GFCF or the cleaner ex-mining (non-mining-market)
reconstruction introduced by the industry split. The block therefore carries the wp1044 deep
parameters verbatim — the **Option-1 hybrid calibration** — with the AU-specific dynamics entering
through the surrounding error-correction, accelerator, and demand machinery rather than through a
fitted forward-looking first-order condition.

The appendix is deliberately compact and self-contained: §G.1 states the structural restriction;
§G.2–§G.3 tabulate the eleven variants and the killer free-OLS diagnostic; §G.4 records the
alternative-target (terms-of-trade) test; §G.5 documents the adopted calibration; §G.6 shows the
industry split confirms rather than rescues the rejection; §G.7 closes with how the live block stands
today, including the PEER-A capital-stock accelerator added after this investigation. The live
estimation record is `data/pac_blocks/results_business_inv.txt` (aggregate) and
`results_business_inv_nm.txt` (ex-mining); the full narrative of the eleven-variant exploration is
preserved in the business-investment block spec.

### G.1 The structural restriction in question

wp1044 §3.5.3 (Eq 46) specifies the business-investment PAC equation. The first-order condition of
the firm's quadratic adjustment-cost problem delivers four present-value (PV) terms with *structural*
coefficients — they are identities of the model, not free parameters:

- $\mathrm{PV}(\Delta\hat q)_{t\mid t-1}$ at coefficient $+1$ (market value-added gap growth);
- $\mathrm{PV}(\Delta\bar q)_{t\mid t-1}$ at coefficient $+1$ (market value-added trend growth);
- $\mathrm{PV}(\Delta\log\hat r_{KB})_{t\mid t-1}$ at coefficient $-\sigma$ (user-cost gap growth);
- $\mathrm{PV}(\Delta\log\bar r_{KB,\,t-1})_{t\mid t-1}$ at coefficient $-\sigma$ (user-cost trend growth),

where $\sigma=\sigma_{ces}=0.5366$ is the AU labour-FOC CES substitution elasticity. The required
restriction is therefore

$$
\Delta\ln IB_t \;=\; \dots \;+\; (+1)\,\mathrm{PV}(\Delta\hat q) \;+\;(+1)\,\mathrm{PV}(\Delta\bar q)
\;-\;\sigma\,\mathrm{PV}(\Delta\log\hat r_{KB}) \;-\;\sigma\,\mathrm{PV}(\Delta\log\bar r_{KB}).
\tag{Appendix G.1}
$$

wp1044 reports these coefficients at exactly $+1$ and $-\sigma$ in its fitted equation (Table 3.5.13),
with $R^2=0.83$ on French data. The question for the AU replication is whether AU business-investment
data are consistent with the same $+1/-\sigma$ identities.

### G.2 The eleven specification variants

All variants are estimated on the same AU sample — $N\approx 121$ quarterly observations, 1993Q2–2023Q3
— with $\Delta\ln IB = 100\cdot\Delta\log(\text{au\_gfcf\_nondwelling})$ as the left-hand side. The
user-cost PV coefficient is fixed at the substitution elasticity: the imposed *model* value is
$\sigma_{ces}=0.5366$ (the aggregate labour-FOC CES elasticity that enters the simulation of Appendix
G.1), while the OLS diagnostics were run at the block's sample-vintage estimate $\sigma=0.5178$; the two
are within-sampling-error variants of the same elasticity and the rejection is invariant to which is
used. The wp1044 ingredients carried into each variant are: the error-correction term
on $\log(I^*_B/I_B)$, depth-2 own-lags, the four PV terms of (Appendix G.1), the derived
growth-neutrality combination $(1-\beta_1-\beta_2-\omega)(\Delta\bar q_{t-1}+\Delta\log\bar r_{KB,t-1})$,
the demand accelerator $\beta_3$ on a synthetic final-demand gap ($c+i^H+\text{exports}$), the
calibrated PAC weight $\omega=0.35$, and three COVID dummies (2020Q1–Q3). The variants progressively
relax the strict restriction, add AU-specific dummies, change the target variable, and drop the PAC
machinery entirely, to isolate *what* the data reject.

Table G.1 reports the raw $R^2$ and the verdict for each.

**Table G.1: Eleven specification variants of wp1044 Eq 46 on AU data**

| Variant | Spec | $R^2$ (raw) | Verdict |
|---|---|---|---|
| baseline | strict wp1044 PAC | 0.09 | Coefficients hit the clamps; almost no structural signal |
| v1 | strict PAC + 10 AU dummies (GST, GFC, mining-boom phases, COVID) | 0.11 | Dummies do not penetrate the over-fit PAC structure |
| v2 | pre-residualise dummies, then PAC on residuals | −23.7 | Two-stage approach inconsistent; PV depends on un-cleaned VAR |
| **v3-A** | **PV regressors with FREE coefficients + dummies** | **0.53** | Best fit; **PV($\Delta\hat q$) coef $=-5.03$ → PAC structurally rejected** |
| v3-B | strict PAC + dummies, single shot | −2.20 | Single-shot does not fix the wedge |
| v3-C | strict PAC + dummies, iterative, looser clamps | −67.0 | Diverges; $\beta_1,\beta_2$ hit the clamps |
| v4 | combined PV at coef $=+1$ (sum) + dummies | −33.0 | Weaker restriction still fails |
| v5 | strict PAC + dummies + ToT + 3-segment piecewise trends | −10.7 | $R^2_{adj}=0.73$ but raw $R^2=-10.7$; wedge persists |
| v6 | **Option 2: replace $q$ with $q_{AU}$ (ToT-augmented target)**, strict PAC + dummies | −39.1 | Commodity-augmented target still rejects strict PAC |
| wp736 | wp736 Eq 64 (2019 simpler 2-PV form) + dummies | −0.75 | The pre-COVID original spec also fails on AU |
| simplified | drops PV machinery: lags + ECM + $\Delta$df gap + dummies | 0.33 | $\beta_1=0.23\approx$ wp1044's 0.33; $\beta_3=0.82\approx$ wp1044's 0.69. **No PAC structure** but a useful reduced-form benchmark |

Two facts stand out. First, the only specification with a respectable raw fit (v3-A, $R^2=0.53$) is
the one that **abandons** the structural restriction by estimating the PV terms freely. Second, the
*reduced-form* benchmark that drops the PAC machinery altogether (simplified, $R^2=0.33$) recovers
short-run coefficients close to wp1044's calibrated values ($\beta_1=0.23$ vs 0.33, $\beta_3=0.82$ vs
0.69). The data tolerate a standard ECM-plus-accelerator; what they reject is specifically the
forward-looking FOC.

### G.3 The killer diagnostic (variant v3-A)

When the four PV regressors are estimated as free OLS regressors (v3-A, the highest-$R^2$ variant),
the structural restrictions of (Appendix G.1) are flatly rejected:

**Table G.2: Free-OLS PV coefficients vs the wp1044 structural identities (v3-A)**

| PV term | wp1044 imposed | v3-A AU free-OLS | Diagnostic |
|---|---|---|---|
| PV($\Delta\hat q$) | **+1.00** | **−5.03** | **Wrong sign, $5\times$ wrong magnitude** |
| PV($\Delta\bar q$) | +1.00 | +2.77 | Right sign, $2.8\times$ wrong magnitude |
| PV($\Delta\log\hat r_{KB}$) | $-\sigma=-0.54$ | −1.25 | Right sign, $2.3\times$ wrong magnitude |
| PV($\Delta\log\bar r_{KB}$) | $-\sigma=-0.54$ | +0.001 | Wrong sign, near-zero magnitude |

The lead-coefficient mismatch on $\mathrm{PV}(\Delta\hat q)$ — $-5.03$ against the required $+1.00$ —
is the structural killer. AU business-investment agents respond to forward-looking market-VA-growth
expectations in the *opposite* direction from wp1044's FOC prediction, and with five times the
magnitude. This is not a finite-sample noise problem: the mismatch is order-of-magnitude, it has the
wrong sign, and *no subset* of the four FOC restrictions is satisfied by the data. The trend term
$\mathrm{PV}(\Delta\bar q)$ keeps the right sign but the wrong magnitude; the user-cost trend term
collapses to zero.

### G.4 The alternative-target test (variant v6 / Option 2)

The most plausible benign explanation is not "AU agents are different" but "AU agents respond to a
*different target*" — specifically the commodity-augmented terms-of-trade target $q_{AU}=q+0.18\cdot
\log(\text{ToT})$, which would reflect the resource-export economy's value-added being driven by the
terms of trade rather than by smoothed domestic market VA. Variant v6 replaced $q$ with $q_{AU}$ in
the long-run target and re-ran the PV decomposition with free coefficients:

**Table G.3: Option-2 (ToT-augmented target) free-OLS PV coefficients**

| PV term | Option-2 v6 AU free-OLS | wp1044 would imply |
|---|---|---|
| PV($\Delta \hat q_{AU}$) | **−0.11** | +1 |
| PV($\Delta \bar q_{AU}$) | +0.30 | +1 |
| PV($\Delta\log\hat r_{KB}$) | −0.27 | $-\sigma=-0.54$ |
| PV($\Delta\log\bar r_{KB}$) | +0.025 | $-\sigma=-0.54$ |

The decisive result is $\mathrm{PV}(\Delta\hat q_{AU})\approx 0$: **changing the target variable does
not rescue the PAC structure.** AU business investment responds to forward-looking expectations of
neither market value added *nor* terms of trade with anything like the structural FOC coefficient.
Option 2 is empirically rejected and not pursued further. (Note that the production model *does* carry
a live terms-of-trade channel into investment — via the commodity-driven mining-capex leg and the
ToT-augmented user cost — but not through a fitted forward-looking FOC on a $q_{AU}$ target.)

### G.5 The Option-1 hybrid calibration adopted

The path-forward decision is the standard small-open-economy remedy when local data identify a
structural equation poorly: **import the deep parameters from the larger, better-identified economy
and let the country-specific dynamics enter through the rest of the model.** The business-investment
deep parameters are taken from wp1044 Table 3.5.13 and remain the live production values:

$$
b_{0,ib}=0.096,\quad b_{1,ib}=0.33,\quad b_{2,ib}=0.11,\quad b_{3,ib}=0.69,
\quad \omega_{ib}=0.35,\quad \sigma_{ces}=0.5366.
\tag{Appendix G.2}
$$

These override the Phase-V single-equation writebacks (which were $b_0=0.0181$, $b_1=0.0809$,
$b_2=0$, $b_3=0.3120$ — themselves the artefacts of the rejected fit). The wp1044 PAC *form* — coef
$+1$ on the VA-growth PV terms, coef $-\sigma$ on the user-cost PV terms — is preserved verbatim in
the simulation; only the deep parameters are imported. AU-specific business-investment dynamics enter
the production model through other routes:

- the AU-estimated E-SAT belief VAR propagating into the block's PAC expectation, now carrying the
  full post-split state — the non-mining-market gap $\hat y^{nm}$, the mining-capacity gap $q^m_{gap}$,
  the non-market gap $\hat y^{nmk}$ and the dwellings gap;
- the AU-estimated other PAC blocks feeding investment through the GDP identity and the demand block;
- the AU-estimated short-run shock $\varepsilon^{ib,nm}$ (stderr $=0.0272$);
- AU-specific commodity and mining-cycle shocks flowing through trade, the deflator block, and the
  real-WACC user cost.

The same logic underlies the live target re-specification: the desired-investment object $\widehat{ib}$
error-corrects to the **exogenous** effective-labour trend $\ell^{eff,cyc}$ (re-anchored 2026-06-23)
so capital does not chase its own output, pinning $k^*=0$ and keeping TFP/labour $\to$ GDP at exactly
$1{:}1$ (see the business-investment chapter for the full target and user-cost dynamics).

### G.6 The industry split confirms — not rescues — the rejection

The natural test of the "mining-sector dominance" hypothesis is to split AU business investment into
mining and non-mining components and re-estimate wp1044 Eq 46 on the cleaner ex-mining series, which
strips out the rate-insensitive, commodity-driven mining capex cycle. The result is that the
**non-mining series rejects the PAC structure as well**. On the ex-mining left-hand side the AU
iterative-OLS PAC returns:

**Table G.4: PAC re-estimation on the ex-mining (non-mining-market) GFCF series**

| Coefficient | Estimate | t-stat | Interpretation |
|---|---|---|---|
| $b_0$ (ECM speed) | 1.606 | 4.64 | Explosive ($>1$); not a valid error-correction speed |
| $b_1$ ($\Delta\ln IB$ lag-1) | 0.830 | 2.27 | Implausibly large momentum |
| $b_2$ ($\Delta\ln IB$ lag-2) | 0.561 | 1.68 | Borderline |
| $b_3$ ($\Delta$df gap accelerator) | −0.828 | −0.58 | **Wrong-signed and insignificant** |
| $\chi$ | 0.592 | — | — |
| $R^2$ | **0.18** | — | $N=121$; rejection confirmed |

*Source:* `results_business_inv_nm.txt` (iterative OLS, $\sigma=0.5178$, three COVID dummies). The
aggregate total-GFCF series is even weaker — $R^2\approx 0.09$, $\beta_3$ insignificant ($t<1$), and
no valid $\chi$ root ($N=120$; `results_business_inv.txt`). The file's own verdict is unambiguous:
"non-mining REJECTS too $\to$ wp1044 Option-1 calibration is the correct fallback for the `_nm` clone
(now validated on the ex-mining series)."

The economic reading is the cross-block conclusion of the business-investment chapter: **neither
component of AU business investment satisfies the strict restriction** — the mining leg because it is
supply/commodity-driven
and rate-insensitive (the mining capex domestic-rate elasticity is dropped, $\sigma_{ibm}=0$: the
rate-term OLS coefficient is insignificant, $t=0.90$, and the implied elasticity is wrong-signed), and
the non-mining leg because the
forward-looking AU FOC is itself mis-specified. Accordingly, the production model keeps the wp1044
calibration for the non-mining PAC and handles mining with a separate thin, rate-insensitive
error-correction equation ($b_{0,ibm}=0.1269$, $t=-2.51$; capacity ratchet $\kappa^m_{qk}=0.51$,
delivering PEER-A-style decreasing returns).

The industry split that hosts this test is now five-way at the value-added frontier — mining
($w^{QN}_m=0.118$), non-mining market ex-agriculture ($w^{QN}_{nm}=0.583$), non-market public
($w^{QN}_{nmk}=0.185$), ownership of dwellings ($w^{QN}_{dw}=0.093$) and agriculture
($w^{QN}_{ag}=0.021$) — but the BI rejection is anchored on the mining vs non-mining-business cut,
which is the relevant partition for wp1044 Eq 46. Candidate future extensions: (i) lengthen the AU
sample by splicing pre-1993 ANA data; (ii) extend the equation with a Bernanke–Gertler–Gilchrist
financial-accelerator shock (the leverage-based NFC accelerator now in the financial block is a
partial step in this direction); (iii) re-estimate wp1044 on a longer French sample to verify whether
part of the AU $R^2$ shortfall is a mechanical sample-length effect.

### G.7 What the live block looks like today

The Option-1 calibration is preserved, but two structural additions since this investigation deserve
a note here so the rejection is read in context rather than as the last word on the block.

First, the desired-investment target was re-anchored (2026-06-23) to the exogenous effective-labour
trend, so the forward-looking VA-growth FOC that this appendix rejected is effectively switched off in
production: the surviving wp1044 PAC term is the growth-neutral, backward form
$\kappa^{pac}_{ib}(\ell^{eff,cyc}-\sigma_{nm}\widehat{rKB}-\widehat{ib})$ with
$\kappa^{pac}_{ib}=0.0763$ derived from $(b_{0,ib},\rho_{ib},\beta_{pac})$, which goes to zero in the
long run so investment converges and $k^*=0$.

Second, the FR-BDF pure flow-target that this block inherited produces very slow capital convergence
(wp736 documents $\sim$40-year balanced-growth-path convergence). The production model adopts the
**PEER-A Tobin's-Q capital-stock accelerator** $\lambda_{kacc}\bigl[(\ell^{eff}+\lambda^N)-k^{nm}\bigr]$
with $\lambda_{kacc}=0.05$ (added 2026-06-25), keyed off the *exogenous* desired capital so it adds no
self-reinforcement and preserves the $1{:}1$ TFP/labour-to-GDP property; it shortens the half-life of
the non-mining capital gap from roughly 7.2 to 5.2 years. The accelerator's capital-gap coefficient is
right-signed but imprecise in the AU estimation, so $\lambda_{kacc}$ is calibrated small — the same
weak-identification verdict that drove the PAC rejection in the first place, now applied to the
capital-stock margin.

The net effect on the aggregate business-investment IRF is the qualitative story carried forward from
the business-investment chapter: a moderate, rate-sensitive non-mining leg combined with a damping,
rate-insensitive mining leg. Under a 100bp policy tightening (production VAR) aggregate
business-investment growth troughs at $\Delta\ln i^B=-0.261\%$ @Q4, contributing to the headline
output-gap trough of $-0.339\%$ @Q7 — a muted rate channel consistent with the AU DSGE evidence (RDP
2015-07), and a direct consequence of the rejection documented in this appendix: the forward-looking
investment FOC that would sharpen the rate channel is not identified on AU data, so it is not imposed.
