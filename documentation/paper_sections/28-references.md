## References

Adjemian, S., Bokan, N., Darracq Pariès, M., Müller, G., and Zimic, S. (2024). "ECB-(RE)BASE: Heterogeneity in Expectation Formation and Macroeconomic Dynamics." *European Central Bank Working Paper* No. 2965. (Cited as "ECB-(RE)BASE" / "ECB WP 2965." The model-consistent variant of ECB-BASE by the same ECB-BASE/Dynare-PAC team; runs bounded full and hybrid model-consistent expectations with the monetary shock dampening. Its three present-value-resolvent-bounding devices — trend pulled out of every PV sum, no explicit real-rate Euler channel, term-premium/foreign block kept exogenous — are the diagnostic basis for the bounded full-MCE and HYBRID regimes.)

Adjemian, S., Brayton, F., and Zimic, S. (2024). "Solving Semi-Structural Models with Dynare." Dynare reference manual and workflow notes for the `pac_expectation` / `cherrypick` / `aggregate` pipeline used to build `dynare/au_pac.mod` from per-block auxiliary `.mod` files.

Adolfson, M., Laséen, S., Lindé, J., and Villani, M. (2007). "Bayesian Estimation of an Open-Economy DSGE Model with Incomplete Pass-Through." *Journal of International Economics*, 72(2), 481–511.

Angelini, E., Bokan, N., Ciccarelli, M., Lalik, M., and Zimic, S. (2025). "The ECB-Multi Country Model: A Semi-Structural Model for Forecasting and Policy Analysis for the Largest Euro Area Countries." *European Central Bank Working Paper* No. 3119. (Cited throughout as "ECB-MC" / "wp3119." The multi-country semi-structural PAC sibling of ECB-BASE; its Appendix E (German `DE` block) equations and Appendix F variable definitions are the per-domain template for the wealth/income→consumption arc, the five-way value-added split, and the gap-as-residual convention.)

Australian Bureau of Statistics (2024). "Australian National Accounts: Capital Stock and Capital Consumption (Tables 47, 48)." Cat. No. 5204.0. Annual factor-share series used for CES supply-side estimation.

Australian Bureau of Statistics (2024). "Australian National Accounts: Finance and Wealth (Household Balance Sheet)." Cat. No. 5232.0. Quarterly household financial-asset and net-worth series; source for the financial-wealth gap.

Australian Bureau of Statistics (2024). "Australian National Accounts: National Income, Expenditure and Product." Cat. No. 5206.0. Quarterly, seasonally adjusted. Expenditure aggregates, CVM volumes, and the Household Income Account income-decomposition series.

Australian Bureau of Statistics (2024). "Job Vacancies, Australia." Cat. No. 6354.0. Quarterly count of job vacancies (persons, seasonally adjusted); the survey was suspended 2008Q3–2009Q3. Obtained via the OECD/FRED mirror series `LMJVTTUVAUQ647S` (the ABS SDMX endpoint being unreachable at build time). Source for the labour-market vacancy / Beveridge buffer-stock block (with unemployment and employment from Cat. No. 6202.0); `estimate_beveridge.m`.

Australian Bureau of Statistics (2024). "Labour Force, Australia." Cat. No. 6202.0. Monthly/quarterly, seasonally adjusted. Unemployment rate, employment, participation and hours series underlying the four-margin effective-labour-supply block and the Beveridge-block tightness construction.

Australian Bureau of Statistics (2024). "Residential Property Price Indexes: Eight Capital Cities." Cat. No. 6416.0. Used for the housing-price gap from 2003Q3, spliced to a long-history series back to 1959Q3.

Australian Bureau of Statistics (2024). "Wage Price Index, Australia." Cat. No. 6345.0. Quarterly index, SA Private+Public All industries. Legacy wage-inflation observable; the current wage-Phillips curve is estimated on the AENA average-earnings-per-employee measure (compensation of employees from Cat. No. 5206.0 divided by employment from Cat. No. 6202.0).

Australian Bureau of Statistics (2025). "Private New Capital Expenditure and Expected Expenditure, Australia." Cat. No. 5625.0. Quarterly chain-volume measures, SA, by industry; mining vs non-mining capex split.

Ballantyne, A., Sharma, T., and Taylor, T. (2024). "Assessing Full Employment in Australia." *RBA Bulletin*.

Bank for International Settlements (2024). "Effective Exchange Rate Indices." BIS REER / NEER series for AUD.

Beckers, B. (2020). "Credit Spreads, Monetary Policy and the Price Puzzle." *RBA Research Discussion Paper* 2020-01.

Beechey, M.J. and Wright, J.H. (2009). "The High-Frequency Impact of News on Long-Term Yields and Forward Rates: Is It Real?" *Journal of Monetary Economics*, 56(4), 535–544.

Bishop, J. and Cassidy, N. (2017). "Insights into Low Wage Growth in Australia." *RBA Bulletin*, March 2017.

Bishop, J. and Cassidy, N. (2018). "Trends in Potential Output Growth." *RBA Bulletin*.

Bishop, J. and Tulip, P. (2017). "Anchoring Inflation Expectations in a Low Inflation Environment." *RBA Research Discussion Paper* 2017-08.

Bové, M., Boutin-Dufresne, F., and Penalver, A. (2020). "Modelling Household Debt Service in a Semi-Structural Framework." *Banque de France*. Candidate v3.0 extension for the mortgage-rate channel.

Brayton, F., Laubach, T., and Reifschneider, D. (2014). "The FRB/US Model: A Tool for Macroeconomic Policy Analysis." *FEDS Notes*, Board of Governors of the Federal Reserve System.

Cassidy, N. and Doyle, M.-A. (2018). "Wage Growth Puzzles and the Phillips Curve in Australia." *RBA Bulletin*, March 2018.

Cusbert, T. (2017). "Estimating the NAIRU and the Unemployment Gap." *RBA Bulletin*, June 2017.

Cusbert, T. and Kendall, E. (2018). "Meet MARTIN, the RBA's New Macroeconomic Model." *RBA Bulletin*, March 2018. (Cited as "MARTIN," the RBA's main full-system macroeconometric model.)

Dees, S., Henrot, M., and Vourc'h, A. (2022). "The Financial Accelerator in the Non-Financial Corporate Sector: Evidence and Modelling for FR-BDF." *Banque de France Working Paper*. Candidate v3.0 extension for the cost-of-capital channel.

Dubois, É., Aldama, P., Bonnet, X., Lepetit, A., Lemoine, M., Mogliani, M., and Zhutova, A. (2026). "FR-BDF Reloaded: An Update of the FR-BDF Model after a Decade of Use." *Banque de France Working Paper* No. 1044. (Cited as "wp1044." Source of the supply-block re-calibration method, the five PAC equation specifications replicated on AU data, and the imported BI calibration.)

Dvornak, N. and Kohler, M. (2007). "Housing Wealth, Stock Market Wealth and Consumption: A Panel Analysis for Australia." *Economic Record*, 83(261), 117–130 (originally *RBA Research Discussion Paper* 2003-07). Source for the Australian marginal-propensity-to-consume-out-of-wealth anchor.

Fair, R.C. and Taylor, J.B. (1983). "Solution and Maximum Likelihood Estimation of Dynamic Nonlinear Rational Expectations Models." *Econometrica*, 51(4), 1169–1185. The extended-path / stacked-time algorithm for solving forward-looking models under perfect foresight; the basis (with the LBJ refinement below) for the dense anticipated-shock policy multipliers in the optimal-control forecast mode (mode 3) and the forward-guidance channel of the HYBRID/MCE regimes.

Fair Work Commission (2024). "Annual Wage Review." Final decisions 2010–2024. Institutional source for the CPI-indexation channel in AU wage-setting.

Galí, J., Smets, F., and Wouters, R. (2011). "Unemployment in an Estimated New Keynesian Model." *NBER Macroeconomics Annual*, 26(1), 329–360.

Guerrieri, L. and Iacoviello, M. (2015). "OccBin: A Toolkit for Solving Dynamic Models with Occasionally Binding Constraints Easily." *Journal of Monetary Economics*, 70, 22–38. (Cited as "OccBin." Piecewise-linear method for occasionally-binding constraints; used for the prototype (`prototype_bev_occbin.m`) that makes the state-dependence of the unemployment response to a common shock visible — the buffer-stock floor binds near full employment and is slack otherwise — which the order-1 solution cannot show.)

Hambur, J., Cassidy, N., and Pugsley, B. (2024). "How Has Australian Monetary Policy Affected the Economy in Recent Years?" *RBA Research Discussion Paper*.

Iskrev, N. (2010). "Local Identification in DSGE Models." *Journal of Monetary Economics*, 57(2), 189–202.

Juillard, M. (1996). "Dynare: A Program for the Resolution and Simulation of Dynamic Models with Forward Variables through the Use of a Relaxation Algorithm." *CEPREMAP Working Paper (Couverture Orange)* No. 9602. (The "LBJ" stacked-time / relaxation solver — Laffargue (1990), Boucekkine (1995), Juillard (1996) — for perfect-foresight paths of models with leads, as implemented in Dynare and used to compute the dense anticipated-shock multiplier matrices in the optimal-control forecast mode and the forward regimes.)

Komunjer, I. and Ng, S. (2011). "Dynamic Identification of Dynamic Stochastic General Equilibrium Models." *Econometrica*, 79(6), 1995–2032.

Lemoine, M., Turunen, H., Chahad, M., Lepetit, A., Zhutova, A., Aldama, P., Clerc, P., and Laffargue, J.-P. (2019). "The FR-BDF Model and an Assessment of Monetary Policy Transmission to the French Economy." *Banque de France Working Paper* No. 736. (Cited throughout as "wp736" / "FR-BDF," the primary architectural reference for the PAC/gap design replicated on Australian data.)

McKibbin, W.J., Pedersen, M.B., and Robinson, T. (2015). "Improving the Macroeconomic Models Used for Monetary Policy at the Reserve Bank of Australia: A Small DSGE Model of the Australian Economy." *RBA Research Discussion Paper* 2015-07. (Cited as "RBA-DSGE." The RBA's small open-economy DSGE model used for the monetary-IRF sign and magnitude comparison.)

Mulqueeney, J., Ballantyne, A., and Hambur, J. (2025). "Monetary Policy Transmission through the Lens of the RBA's Models." *RBA Bulletin*, April 2025, pp. 9–18. (Overview of the RBA model suite, including MARTIN.)

Murphy, C.W. (2020). "Decisions in Designing an Australian Macroeconomic Model." *Economic Record*, 96(314), 252–270. (Cited as "PEER-A," the Murphy/Outlook Economics input-output–based neoclassical-CES + Keynesian model of the Australian economy — the closest AU comparator for the sector-block design, and the source of the buffer-stock labour-market structure (equilibrium vacancy rate, labour demand as employment plus net vacancies, no explicit matching function) that the AU-PAC Beveridge block ports.)

Petrongolo, B. and Pissarides, C.A. (2001). "Looking into the Black Box: A Survey of the Matching Function." *Journal of Economic Literature*, 39(2), 390–431. (The matching-function survey; source of the consensus Cobb–Douglas matching elasticity $\xi_{match}=0.5$ that is *calibrated* in the Beveridge block — an AU estimate is infeasible for want of hires-flow data — and used only to split labour-market tightness into the job-finding and vacancy-filling rates.)

Pissarides, C.A. (2000). *Equilibrium Unemployment Theory*, 2nd ed. Cambridge, MA: MIT Press. (The Diamond–Mortensen–Pissarides search-and-matching framework underlying the free-floating-vacancy variant (`BEVERIDGE=1`) of the labour-market block; the AU-PAC production default is instead the PEER-A buffer-stock variant.)

Reserve Bank of Australia (2024). "PEER-B: The RBA's Economy-wide Multi-sector Macroeconomic Model." (Cited as "PEER-B," the RBA's disaggregated multi-sector model; reference for the demand-determined non-market block and the land/dwellings production-of-rent treatment.)

Reserve Bank of Australia (2024). "Statement on Monetary Policy." Various issues, 2010–2024.

Reserve Bank of Australia (2024). "Statistical Tables: F1 (interest rates), F11 (mortgage rates), G3 (commodity prices)." Quarterly time series, 1976–2024.

Tinsley, P.A. (1993). "Fitting Both Data and Theories: Polynomial Adjustment Costs and Error-Correction Decision Rules." *FEDS Working Paper* No. 93-21, Board of Governors of the Federal Reserve System.

Zimic, S. (2023). "SemiStructDynareBasics: A Reference Implementation of FRB/US-style PAC Models in Dynare." ECB internal documentation and public GitLab repository. https://gitlab.com/srecko/SemiStructDynareBasics
