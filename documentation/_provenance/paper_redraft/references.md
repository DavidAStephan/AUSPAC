## References

### Models and methodology

Brayton, F., Laubach, T., and Reifschneider, D. (2014). "The FRB/US Model: A Tool for Macroeconomic Policy Analysis." *FEDS Notes*, Board of Governors of the Federal Reserve System.

Lemoine, M., Turunen, H., Chahad, M., Lepetit, A., Zhutova, A., Aldama, P., Clerc, P., and Laffargue, J.-P. (2019). "The FR-BDF Model and an Assessment of Monetary Policy Transmission to the French Economy." *Banque de France Working Paper* No. 736. (Cited throughout as "wp736" / "FR-BDF".)

Dubois, É., Aldama, P., Bonnet, X., Lepetit, A., Lemoine, M., Mogliani, M., and Zhutova, A. (2026). "FR-BDF Reloaded: An Update of the FR-BDF Model after a Decade of Use." *Banque de France Working Paper* No. 1044. (Cited throughout as "wp1044". Provides the supply-block re-calibration method (§4.2.3), the full set of five PAC equation specifications (Eqs 16, 30, 35, 37, 46) that this paper replicates on AU data via the Phase L2 partial replication of §3.5, and the BI Table 3.5.13 calibration imported via Option 1 of §3.6 / §4.6.2.) Source PDF at [`references/FR-BDF-update.pdf`](../references/FR-BDF-update.pdf).

Adjemian, S., Brayton, F., and Zimic, S. (2024). "Solving semi-structural models with Dynare." Dynare reference manual and workflow notes for the `pac_expectation` / `cherrypick` / `aggregate` pipeline used to build `dynare/au_pac.mod` from per-block auxiliary `.mod` files (§3.4).

Dees, S., Henrot, M., and Vourc'h, A. (2022). "The financial accelerator in the non-financial corporate sector: Evidence and modelling for FR-BDF." *Banque de France Working Paper*. Referenced in §8 (Conclusion) as a candidate v3.0 extension for the cost-of-capital channel.

Bové, M., Boutin-Dufresne, F., and Penalver, A. (2020). "Modelling household debt service in a semi-structural framework." *Banque de France*. Referenced in §8 as a candidate v3.0 extension for the mortgage-rate channel.

Tinsley, P.A. (1993). "Fitting Both Data and Theories: Polynomial Adjustment Costs and Error-Correction Decision Rules." *FEDS Working Paper* No. 93-21, Board of Governors of the Federal Reserve System.

Zimic, S. (2023). "SemiStructDynareBasics: A reference implementation of FRB/US-style PAC models in Dynare." ECB internal documentation and public GitLab repository. https://gitlab.com/srecko/SemiStructDynareBasics

Galí, J., Smets, F., and Wouters, R. (2011). "Unemployment in an Estimated New Keynesian Model." *NBER Macroeconomics Annual*, 26(1), 329-360.

Iskrev, N. (2010). "Local Identification in DSGE Models." *Journal of Monetary Economics*, 57(2), 189–202.

Komunjer, I. and Ng, S. (2011). "Dynamic Identification of Dynamic Stochastic General Equilibrium Models." *Econometrica*, 79(6), 1995–2032.

Adolfson, M., Laséen, S., Lindé, J., and Villani, M. (2007). "Bayesian Estimation of an Open-Economy DSGE Model with Incomplete Pass-Through." *Journal of International Economics*, 72(2), 481–511.

### Australian monetary transmission and data

Reserve Bank of Australia (2024). "Statement on Monetary Policy." Various issues, 2010–2024.

Bishop, J. and Tulip, P. (2017). "Anchoring Inflation Expectations in a Low Inflation Environment." *RBA Research Discussion Paper* 2017-08.

Beechey, M.J. and Wright, J.H. (2009). "The High-Frequency Impact of News on Long-Term Yields and Forward Rates: Is It Real?" *Journal of Monetary Economics*, 56(4), 535–544.

Mulqueeney, J., Ballantyne, A., and Hambur, J. (2025). "Monetary Policy Transmission through the Lens of the RBA's Models." *RBA Bulletin*, April 2025, pp. 9–18.

Beckers, B. (2020). "Credit Spreads, Monetary Policy and the Price Puzzle." *RBA Research Discussion Paper* 2020-01.

Cusbert, T. and Kendall, E. (2018). "Meet MARTIN, the RBA's New Macroeconomic Model." *RBA Bulletin*, March 2018.

Hambur, J., Cassidy, N., and Pugsley, B. (2024). "How Has Australian Monetary Policy Affected the Economy in Recent Years?" *RBA Research Discussion Paper*.

Cassidy, N. and Doyle, M.-A. (2018). "Wage Growth Puzzles and the Phillips Curve in Australia." *RBA Bulletin*, March 2018. Source for the post-2015 RBA wage Phillips-curve discussion (§4.4.1, §8 finding 4).

Bishop, J. and Cassidy, N. (2017). "Insights into Low Wage Growth in Australia." *RBA Bulletin*, March 2017. Companion to Cassidy and Doyle (2018) on AU wage non-responsiveness.

Bishop, J. and Cassidy, N. (2018). "Trends in Potential Output Growth." *RBA Bulletin*. Referenced in §4.2.3 for the trend-GDP-deceleration discussion.

Cusbert, T. (2017). "Estimating the NAIRU and the Unemployment Gap." *RBA Bulletin*, June 2017. Trend potential-output reference, §4.2.3.

Ballantyne, A., Sharma, T., and Taylor, T. (2024). "Assessing Full Employment in Australia." *RBA Bulletin*.

### Data sources

Australian Bureau of Statistics (2024). "Australian National Accounts: National Income, Expenditure and Product." Cat. No. 5206.0. Quarterly, seasonally adjusted.

Australian Bureau of Statistics (2024). "Australian National Accounts: Capital Stock and Capital Consumption (Tables 47, 48)." Cat. No. 5204.0. Annual factor-share series used for CES supply-side estimation.

Australian Bureau of Statistics (2024). "Residential Property Price Indexes: Eight Capital Cities." Cat. No. 6416.0. Used for the housing-price gap (`ph_gap`) from 2003Q3 onward; spliced back to 1959Q3 using a long-history Australian house-price series with chained growth rates anchored at the 2003Q3 overlap.

Australian Bureau of Statistics (2024). "Wage Price Index, Australia." Cat. No. 6345.0. Quarterly index, SA Private+Public All industries — used as the wage-inflation observable in §6.4.

Bank for International Settlements (2024). "Effective Exchange Rate Indices." BIS REER / NEER series for AUD.

Fair Work Commission (2024). "Annual Wage Review." Final decisions 2010–2024. Institutional source for the CPI-indexation channel in AU wage-setting (affects approximately 15% of the workforce — award rates plus award-floor enterprise agreements).

Reserve Bank of Australia (2024). "Statistical Tables: F1 (interest rates), F11 (mortgage rates), G3 (commodity prices)." Quarterly time series, 1976–2024.

Australian Bureau of Statistics (2025). "Private New Capital Expenditure and Expected Expenditure, Australia." Cat. No. 5625.0. Quarterly chain-volume measures, seasonally adjusted, by industry. Mining vs non-mining split obtained via Series IDs A3515875V (mining buildings + structures) and A124798315W (non-mining); used to prepare the Phase L3 mining-vs-non-mining BI hypothesis test referenced in §5.3 and Appendix G. Downloaded artefacts in `data/abs_rba/abs_5625_*.xlsx`; documentation in `data/abs_rba/abs_5625_README.md`.
