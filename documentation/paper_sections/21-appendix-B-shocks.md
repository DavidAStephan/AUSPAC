## Appendix B: Complete shock list

The production model declares **92 exogenous shocks** ($M_.\mathrm{exo\_nbr}=92$), up from
the 80 of the prior single-arc draft. The growth reflects the structural generations added since
that draft: the leverage/turnover and OTC/stamp-duty housing-credit block ($\varepsilon_{d2y}$,
$\varepsilon_{to}$, $\varepsilon_{stamp}$), the deposit-income channel ($\varepsilon_{dep}$,
$\varepsilon_{dep,inc}$), the four-margin labour-supply rebuild with trend participation and trend
hours ($\varepsilon_{lfpstar}$, $\varepsilon_{hstar}$, $\varepsilon_{uc\_tr}$), the global-
productivity composite ($\varepsilon_{gprod}$), the permanent-FX Dutch-disease terms-of-trade
trend ($\varepsilon_{tot\_perm}$), and — the two most recent additions — the idiosyncratic
fuel-import price shock of the energy-deflator split ($\varepsilon_{pfuel}$) and the vacancy-posting
innovation of the new labour-market Beveridge block ($\varepsilon_v$). Every standard deviation below is transcribed verbatim from the
live `shocks;` block (and cross-checked against the re-pinned `repin_exo_names.txt`). Where a
standard deviation is an OLS residual it is so noted; the remainder are calibrated. Three classes of
historical shock were retired into composites and do not appear: the single-sector aggregate
factor-demand paths ($\varepsilon_m$, $\varepsilon_{pm}$, $\varepsilon_n/\varepsilon_{ib}/
\varepsilon_{pQ}$ at the aggregate, now non-mining-clone-plus-mining composites), and the two COVID
effects (now carried as deterministic dummy *parameters* $b_{covid,*}$, not shocks).

### B.1 The two-class shock-std units doctrine

AU-PAC carries variables in two units classes (Chapter 1, §1.3), and the shock standard deviations
inherit the same split:

- **Percent class (×1):** innovations to rates, inflation rates and price-growth processes
  ($\varepsilon_i$, $\varepsilon_\pi$, $\varepsilon_w$, $\varepsilon_{10y}$, the deflator-inflation
  shocks $\varepsilon_{p*}$, …). Their stds are already in percent per quarter and enter unscaled.
- **Fraction class (×100 for display):** innovations to real-quantity log-deviations, gaps and
  growth deviations ($\varepsilon_q$, $\varepsilon_c$, $\varepsilon_{ib\_nm}$, $\varepsilon_s$,
  $\varepsilon_{ph}$, the vacancy-gap innovation $\varepsilon_v$, the permanent labour-augmenting
  level innovation $\varepsilon_{\lambda N,LR}$, …). (The permanent nominal-FX level innovation
  $\varepsilon_{e\_perm}$ is by contrast *percent*-class — see the units note in §B.11.)

Estimation is performed throughout in percent units. An OLS residual standard deviation estimated in
percent but entering a *fraction*-class equation is divided by 100 in the `shocks;` block (so e.g.
$\varepsilon_c=0.018362$ is the 1.84 %-residual rendered as a 0.0184 log-fraction). The mirror
caveat applies to cross-class transmission *coefficients* estimated percent-on-percent and applied
fraction-on-fraction (e.g. the wage-slack slope $\kappa_w$, the Phillips slope $\kappa_\pi$): these
are implicitly ~100× the literal OLS magnitude, and that re-scaling *is* the published transmission,
disclosed in the relevant block chapters. Of the 92 shocks, **85 carry an explicit `stderr`**; the
remaining **7** are the deliberately zero-variance belief-VAR shadow innovations of §B.12.

### B.2 E-SAT core shocks (8)

The eight core shocks of the Expectation-Satellite (E-SAT) backbone — the AU and US IS, Phillips and
anchor processes that the belief VAR is built around.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_q$ | 0.005356 | frac | AU IS-curve (demand-gap) residual | OLS |
| $\varepsilon_i$ | 0.1105 | pct | Monetary-policy (Taylor-rule) residual | OLS |
| $\varepsilon_\pi$ | 0.4867 | pct | AU Phillips cost-push residual | OLS |
| $\varepsilon_{q\_us}$ | 0.011118 | frac | US output-gap AR residual | OLS |
| $\varepsilon_{\pi\_us}$ | 0.2625 | pct | US inflation-gap residual | OLS |
| $\varepsilon_{ibar}$ | 0.01 | pct | Long-run rate-anchor drift | calibrated |
| $\varepsilon_{\bar\pi\,au}$ | 0.01 | pct | AU inflation-anchor drift | calibrated |
| $\varepsilon_{\bar\pi\,us}$ | 0.01 | pct | US inflation-anchor drift | calibrated |

### B.3 Supply and PAC-behavioural shocks (10)

Innovations to the five PAC behavioural blocks (consumption, non-mining VA-price, non-mining
business and household investment, non-mining employment), the inventory ECM, and the two
permanent supply trends.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_w$ | 0.72 | pct | Wage-Phillips residual (AENA per employee) | OLS |
| $\varepsilon_c$ | 0.018362 | frac | Consumption PAC residual | OLS |
| $\varepsilon_{pQ\_nm}$ | 0.6975 | pct | Non-mining VA-price (cost-push) shock | OLS |
| $\varepsilon_{ib\_nm}$ | 0.027211 | frac | Non-mining business-investment residual | OLS |
| $\varepsilon_{n\_nm}$ | 0.004852 | frac | Non-mining employment residual | OLS |
| $\varepsilon_{ih}$ | 0.013938 | frac | Household (dwelling) investment residual | OLS |
| $\varepsilon_{iv}$ | 0.00432 | frac | Inventory stock-EC residual | OLS |
| $\varepsilon_{\lambda N,LR}$ | 0.001 | frac | Permanent labour-augmenting ($\lambda_N$) level innovation | calibrated |
| $\varepsilon_{gprod}$ | 0.01 | frac | Global-productivity composite (+1% market $\lambda_N$ + world demand) | calibrated |
| $\varepsilon_{\bar{dy}}$ | 0.0005 | frac | Trend-GDP-growth (HP-trend) random-walk innovation | calibrated |

### B.4 Industry-split sectoral shocks (13)

GDP is the value-added-weighted sum of five industry branches — mining, non-mining market
(ex-agriculture), non-market (health/education/government), ownership-of-dwellings and agriculture —
so each branch carries its own utilisation-gap, trend and price innovations. (The commodity-price
shock $\varepsilon_{pcom}$ drives the *transitory* mining cycle; the *permanent* commodity trend is
$\varepsilon_{tot\_perm}$ of §B.11.)

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{pcom}$ | 6.4933 | pct | Commodity-price (A\$ ICP residual) shock | OLS |
| $\varepsilon_{cn}$ | 2.0853 | pct | China industrial-production yoy-gap innovation | OLS |
| $\varepsilon_{q\_m}$ | 0.01797 | frac | Mining utilisation-gap residual | OLS |
| $\varepsilon_{ib\_m}$ | 0.07706 | frac | Mining-investment residual (capex volatile) | OLS |
| $\varepsilon_{y\_nmk}$ | 0.0005 | frac | Non-market potential-growth trend innovation | calibrated |
| $\varepsilon_{nmk}$ | 0.00824 | frac | Non-market utilisation-gap residual | OLS |
| $\varepsilon_{nt}$ | 0.000698 | frac | Care-economy (NDIS) trend innovation, Labour Account | calibrated |
| $\varepsilon_{pdw}$ | 0.3622 | pct | Dwelling rent-deflator shock | OLS |
| $\varepsilon_{q\_dw}$ | 0.00239 | frac | Dwelling utilisation-gap residual | OLS |
| $\varepsilon_{ag}$ | 0.05854 | frac | Agriculture weather/GRAIN innovation (drives $\hat y^{ag}$) | OLS |
| $\varepsilon_{y\_ag}$ | 0.002 | frac | Agriculture potential-growth (GAGU) innovation | calibrated |
| $\varepsilon_{wm}$ | 0.09 | pct | Mining-wage satellite residual | OLS |
| $\varepsilon_{wnmk}$ | 0.1766 | pct | Public-wage follower residual (quarterly WPI) | OLS |

### B.5 Financial shocks (11)

Term-structure, term-premium, mortgage-rate and credit-spread innovations, the NFC leverage
satellite, and the three RBA-style nowcaster shocks.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{10y}$ | 0.0656 | pct | Term-structure (long-rate) residual | OLS |
| $\varepsilon_{tp}$ | 0.05 | pct | Term-premium shock | calibrated |
| $\varepsilon_{ustp}$ | 0.06 | pct | US 10Y term-premium gap | calibrated |
| $\varepsilon_{lh}$ | 0.0882 | pct | Mortgage-rate (lending-spread) residual | OLS |
| $\varepsilon_{COE}$ | 0.1 | pct | Equity (cost-of-equity) spread shock | calibrated |
| $\varepsilon_{LB\,firms}$ | 0.1 | pct | Bank-lending (firms) spread shock | calibrated |
| $\varepsilon_{BBB}$ | 0.1 | pct | BBB-bond spread shock | calibrated |
| $\varepsilon_{lev}$ | 1.403 | pp | NFC leverage-gap AR residual (reporting satellite) | OLS |
| $\varepsilon_{BLR}$ | 0.05 | — | Bank-Lending-Rate nowcaster | calibrated |
| $\varepsilon_{MAPI}$ | 0.50 | — | Mortgage Asset-Price Indicator nowcaster | calibrated |
| $\varepsilon_{MAPU}$ | 0.30 | — | Mortgage Asset-Price Underwriting nowcaster | calibrated |

### B.6 Trade, deflator and government-demand shocks (14)

The RER-gap and trade-volume innovations, the eight deflator-inflation shocks (including the
idiosyncratic fuel-import price shock of the energy-deflator split), the world-demand trend, and the
government-consumption demand shock.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_s$ | 0.03 | frac | Exchange-rate (RER-gap $s^{gap}$) shock ($\approx$AUD-TWI std 3%) | calibrated |
| $\varepsilon_x$ | 0.01 | frac | Total export ($\Delta\ln x$ ECM) shock | calibrated |
| $\varepsilon_{m\_ne}$ | 0.01 | frac | Non-energy import shock | calibrated |
| $\varepsilon_{m\_e}$ | 0.03 | frac | Energy import shock (more volatile) | calibrated |
| $\varepsilon_{wdr}$ | 0.005 | frac | World-demand (export-market) trend innovation | calibrated |
| $\varepsilon_{pc}$ | 0.15 | pct | Consumption-deflator shock | calibrated |
| $\varepsilon_{pib}$ | 0.5 | pct | Business-investment-deflator shock | calibrated |
| $\varepsilon_{pih}$ | 0.5 | pct | Housing-investment-deflator shock | calibrated |
| $\varepsilon_{px}$ | 0.5 | pct | Export-price shock | calibrated |
| $\varepsilon_{pm\_ne}$ | 0.5 | pct | Non-energy import-price shock | calibrated |
| $\varepsilon_{pm\_e}$ | 2.0 | pct | Energy import-price shock (volatile) | calibrated |
| $\varepsilon_{pfuel}$ | 11.4180 | pct | Idiosyncratic fuel-import price shock (6457 MPI SITC-3 residual vs $\beta_{fp}\,pcom$; refinery margins/composition) | OLS |
| $\varepsilon_{pg}$ | 0.5 | pct | Government-deflator shock | calibrated |
| $\varepsilon_g$ | 0.003 | frac | Government-consumption growth shock | calibrated |

The fuel shock $\varepsilon_{pfuel}$ was carved from the commodity block in the ECB-MC deflator
alignment: the energy-import deflator no longer moves one-for-one with the A\$ commodity price but
carries a large idiosyncratic residual (11.42 %/q, the SITC-3 refined-fuel MPI residual against
$\beta_{fp}\,pcom$). It reaches *only* the energy-import deflator chain, whose GDP-E weight
($w_{m,e}=0.05$) is small, so its aggregate footprint is minor.

### B.7 Fiscal and tax-instrument shocks (5)

The government-investment growth shock and the four behavioural tax instruments (GST, PAYG, CIT, and
the property-tax rate gap).

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{ig}$ | 0.006 | frac | Government-investment growth shock ($\approx$2× $\varepsilon_g$) | calibrated |
| $\varepsilon_{\tau,GST}$ | 0.001 | frac | GST effective-rate gap | calibrated |
| $\varepsilon_{\tau,PAYG}$ | 0.002 | frac | PAYG effective-rate gap | calibrated |
| $\varepsilon_{\tau,CIT}$ | 0.003 | frac | CIT effective-rate gap | calibrated |
| $\varepsilon_{\tau,prop}$ | 0.0005 | frac | Property-tax effective-rate gap | calibrated |

### B.8 Labour-supply and vacancy shocks (7)

The four-margin effective-labour-supply rebuild (population × participation × hours ×
$(1-u^*)$) carries both cyclical-gap and trend innovations for the NAIRU, participation and hours
margins, plus the population-trend innovation. The seventh member, $\varepsilon_v$, is the
vacancy-posting innovation of the new labour-market Beveridge/vacancy block (default variant 2, the
PEER-A buffer-stock).

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{u^*}$ | 0.1 | pp | Trend-NAIRU innovation (enters effective supply via $1-u^*$) | calibrated |
| $\varepsilon_{lfp}$ | 0.001 | frac | Participation-gap innovation | calibrated |
| $\varepsilon_h$ | 0.005 | frac | Hours-per-worker-gap innovation | calibrated |
| $\varepsilon_{lfpstar}$ | 0.0008 | frac | Trend-participation innovation (ABS 6202) | calibrated |
| $\varepsilon_{hstar}$ | 0.002 | frac | Trend-hours innovation (mirror $\varepsilon_h$) | calibrated |
| $\varepsilon_{\bar{pop}}$ | 0.0005 | frac | Population-trend growth innovation | calibrated |
| $\varepsilon_v$ | 0.089 | frac | Vacancy-posting (unmet labour-demand) innovation — Beveridge block | OLS |

The vacancy shock $\varepsilon_v$ hits the log-vacancy-rate gap $v^{gap}$; its standard deviation
(0.089, the log-vacancy-gap AR residual from `estimate_beveridge.m` / `results_beveridge.txt`) is the
only *estimated* std in this group. The Beveridge block is gated (`@#if BEVERIDGE`, default variant
2) and **recursive at its default activation knobs** ($\kappa_\theta=b_{fill,n}=0$): with the knobs
off it feeds nothing back into the core, so $\varepsilon_v$ moves only the diagnostic
vacancy/tightness/matching objects and the core simulation is bit-identical to the pre-block model.
The shock therefore appears in the census and the `shocks;` block, but its aggregate footprint is
zero until a feedback knob is turned on.

### B.9 Housing, wealth and consumption-arc shocks (12)

The household credit/transaction and wealth/income blocks: the house-price residual, the
debt-service-ratio and leverage/turnover laws, the OTC/stamp-duty instrument, the deposit-spread and
deposit-income channels, and the three income-source plus financial-wealth innovations that drive the
OCOR wealth-anchored consumption target and the stock-flow-consistent saving→wealth loop.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{ph}$ | 0.016239 | frac | House-price residual | OLS |
| $\varepsilon_{DSR}$ | 0.4688 | pp | Debt-service-ratio gap residual (endogenous law) | OLS |
| $\varepsilon_{d2y}$ | 0.5 | (gap) | Debt-to-income (leverage) gap innovation | calibrated |
| $\varepsilon_{to}$ | 0.5 | (gap) | Housing-turnover gap innovation | calibrated |
| $\varepsilon_{stamp}$ | 0.001 | frac | Stamp-duty rate-gap shock | calibrated |
| $\varepsilon_{dep}$ | 0.05 | pct | Deposit-spread innovation | calibrated |
| $\varepsilon_{dep,inc}$ | 0.25 | pp | Deposit interest-income gap residual | calibrated |
| $\varepsilon_{uc\_tr}$ | 0.0005 | frac | Trend real-user-cost innovation | calibrated |
| $\varepsilon_{wtH}$ | 0.012 | frac | Household labour-income gap innovation | calibrated |
| $\varepsilon_{tr}$ | 0.008 | frac | Transfer-income gap innovation | calibrated |
| $\varepsilon_{prop}$ | 0.015 | frac | Property-income gap innovation (ABS 5206) | calibrated |
| $\varepsilon_{fw}$ | 0.020 | frac | Financial-wealth stock-gap innovation (equities volatile) | calibrated |

### B.10 Foreign / US-bloc shocks (2)

The two remaining United-States-bloc innovations not already in the E-SAT core (§B.2).

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{\bar\imath\,us}$ | 0.01 | pct | US long-run rate-anchor drift | calibrated |
| $\varepsilon_{i\_us}$ | 0.15 | pct | US policy-rate residual | calibrated |

### B.11 Permanent FX, foreign-price and terms-of-trade innovations (3)

Three orthogonal-to-monetary permanent innovations move the FX-bearing price *levels* and the
permanent commodity trend, delivering the permanent exchange-rate pass-through (§D.1 of the manifest:
import 0.571, energy 0.805, export 0.688, consumer 0.143) and the Dutch-disease real-exchange-rate
trend, while leaving the GDP level long-run neutral. $\varepsilon_{tot\_perm}$ drives the
commodity-price trend $pcom^{bar}$ and, via $\bar s$, a permanent appreciation of the RER ($s^{gap}$
@Q200 $\approx +0.07$) without a permanent output loss. Note that $\varepsilon_{e\_perm}$ is
**percent**-class with std **1.0** (a 2026-07-03 units fix): its target $e^{level}$ has percent-class
consumers throughout, so std 1.0 delivers the intended 1% permanent nominal-FX level shift — the
earlier "0.01, fraction" label was the pre-fix mislabelling of the same 1% intent.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{pcm\_f}$ | 1.0 | pct | Permanent foreign-commodity-price level innovation (RW $pcm^f_{level}$) | calibrated |
| $\varepsilon_{e\_perm}$ | 1.0 | pct | Permanent nominal-exchange-rate level innovation (RW $e^{level}$) | calibrated |
| $\varepsilon_{tot\_perm}$ | 0.05 | (perm) | Permanent commodity-price TREND innovation (drives $pcom^{bar}$) | calibrated |

> The $\varepsilon_{tot\_perm}$ std was lowered from a 0.50 placeholder to **0.05**: a permanent
> terms-of-trade shift is rare and small, and the high *observed* commodity persistence is carried by
> the slow transitory reversion ($\lambda_{pcom}=0.10$), not by a large permanent shock. The earlier
> 0.50 over-injected I(1) variance into the real channels and inflated the simulated moments.

### B.12 Belief-VAR shadow innovations (7)

The seven innovation slots of the insulated belief-VAR companion that generates the production-regime
(REGIME=0) and HYBRID-real-leg (REGIME=2) expectations. They are declared in `varexo` but carry **no
explicit `stderr`** (default zero variance) in production simulation: the belief companion is
deliberately policy/GE-decoupled, so under the production VAR it reads these shadow slots rather than
the live gaps.

$$\varepsilon_{var,c},\ \varepsilon_{var,ib},\ \varepsilon_{var,ih},\ \varepsilon_{var,n},\ \varepsilon_{var,pQ},\ \varepsilon_{var,rKB},\ \varepsilon_{var,yh}\quad(\text{std}=0).$$

### B.13 Shock-count reconciliation

The twelve groups above partition the census exactly, with no shock listed twice:

| Group | Count |
|-------|-------|
| B.2 E-SAT core | 8 |
| B.3 Supply / PAC behavioural | 10 |
| B.4 Industry-split sectoral | 13 |
| B.5 Financial | 11 |
| B.6 Trade / deflator / government-demand | 14 |
| B.7 Fiscal / tax | 5 |
| B.8 Labour supply / vacancy | 7 |
| B.9 Housing / wealth / consumption arc | 12 |
| B.10 Foreign / US bloc | 2 |
| B.11 Permanent FX / ToT | 3 |
| B.12 Belief-VAR shadow | 7 |
| **Total** | **92** |

Of the 92, **85 carry an explicit standard deviation** and **7** are the zero-variance shadow
innovations of §B.12. A separate measurement-error `shocks;` block — active only under the
Kalman-smoother / shock-decomposition path (OPS=1) — places measurement-error standard deviations on
the ten observables; it lives in $M_.H$, so the production simulation (OPS=0) is byte-identical with
or without it. For the shock decomposition, the 92 shocks are aggregated into seven reporting groups
(Monetary, Commodity/mining, Foreign/FX, Fiscal, Supply/prices, Private demand, Financial).
