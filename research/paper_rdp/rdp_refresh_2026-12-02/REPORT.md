<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# RDP refresh to the model of record, 2026-12-02

The paper's main text (Sections 1-12, the abstract) and Appendices A, E and F were brought from the compiled model 77c2f1ad9268 (2026-10-09)
to 547db798bba7 (commit 9694741ec) by workflow wf_3819838c-83a: per unit a writer, an independent verifier and a fixer (36 agents).
Not in scope: Appendix G (forecast validation), the frozen reference appendix (appendix/reference/), the generated Appendices B-D and tables.

After the run: `documentation/rdp/build.sh` builds (407 pages, no undefined reference or citation); Checks I, P, TT, S10T, SB, U, F and G
(on the whole of every edited file) PASS; guard sweep 44 PASS / 1 allowed. Overfull lines in the hand-written files: 96 (80 before).

Known limit: the Section 11 scoreboard table is generated from ISDL1 (2026-11-07), the newest battery that scored every line with NO KILL;
light batteries print no scoreboard and the full batteries since (HHF2, UFF1) end on the pinned D0 rows. The prose says so.

## S02

Verifier: FIX with 5 finding(s); fixer applied 5, rejected 0.

I rewrote documentation/rdp/sections/S02_overview.tex so it describes the compiled model 547db798bba7. Structure, length and every \label are unchanged; the header comment now carries the new model stamp and sources. The block table has the current equation counts (36/12/13/31/10/4/68/16/7/65/34/5/64/81/25, total 471) and updated descriptions. The notation paragraph now gives the dd model's percent-class unemployment and exchange-rate gaps. The balanced-growth paragraph uses the current coherence-probe rates (0.5531 potential, 0.5533 GDP), and the long-run probe is described as eighteen arms, sixteen of them walled. The PAC-host table carries the current error-correction speeds (dwelling 0.15, mining 0.03, hours 0.30, price 0.05; consumption 0.12 and business investment 0.07 unchanged), new target descriptions, and a provenance note rewritten from disclosures 30, 37, 42, 60, 68 and 90. The policy rule now reads lagged CPI inflation against the target path, with phi_pi 0.0815 and a long-run response of about 1.02. The exchange-rate paragraph was rewritten for the FR-BDF real-spread form. Transmission now runs through the three household balance-sheet stocks and the Australian-dollar mining cash flow. The MCE description adds the growth-neutrality term on the four spending hosts, and the HY description names the forward real-interest sum. The headline table, the four response paragraphs and the in-band counts (20/19/20 of 40) were re-read from the class table of 2026-12-01. Several cells now sit outside their bands and are stated plainly with sizes: monetary CPI, fiscal CPI and policy rate, the exchange-rate CPI, unemployment and policy rate, and the commodity GDP, real exchange rate and CPI. The feature-reference section and the coefficient-policy paragraph were updated: provenance counts come from model description section 3, the stale disclosure-32 list was removed, and register and ruling identifiers ("Ruling R9-P", "since row PC1", "since a recent revision") were dropped from the text. Check G reports 'added prose agrees with the live model'. Check I passes on S02 but currently FAILS on another agent's file, S05_households.tex:21 ('36 equations' read as a model-wide count; the live count is 378).

Unverified or removed for want of a source:

- 'On the 100-basis-point response the two forms' expectation terms differ by at most about 1e-4 per quarter (disclosure 9)': disclosure 9 measured this on the AUL1 record (2026-11-15), not on 547db798bba7.
- 'Mining investment's EC is calibrated at the upper end of the interval a PAC-consistent fit identifies (disclosure 30)': that interval (0.010-0.030) was measured on an earlier record (row SP.K5).
- Balanced-growth probe figures (0.5531, 0.5533, components within about 0.001 pp) come from bgp_coherence_probe_report.txt run 2026-11-27, before the current joint.
- The long-run probe description (18 arms, 16 walled) comes from lr_neutrality_report.txt on joint 662c5b76bc38 (2026-11-27), not the current joint.
- 'The hours belief system's forcing carries the live target's market-share bridge' (disclosure 71(c)): the companion parameter is not in the joint model, so model_facts cannot confirm it.
- 'Calibrated at the top of its Australian interval' for business investment EC 0.07 rests on disclosure 42; the model description section 3 classes au_ecm_pac_binv as ESTIMATED-AU, which disagrees.
- 'A large part of the fiscal unemployment fall on impact is public-sector hiring' (disclosure 15): the disclosure's fraction ('about three-quarters') was measured on an older record, so I kept the claim qualitative.
- The data sample '1995Q1 to the June quarter 2026 vintage' was kept from the earlier text; I did not re-verify it.
- Removed: the old claim that a permanent commodity windfall leaves the external position close to unchanged. Disclosure 95 reports NFA settling at -33% of quarterly GDP after +10% commodity prices on an earlier record, so the claim was not sourced.
- Removed: the claim 'the smoothing's confidence interval contains the calibrated value when estimated without ELB quarters' (not in disclosure 33); replaced by disclosure 33's stated reason.
- Removed: the disclosure-32 list of calibrated legs (UIP loading, NFA loading), which no longer matches the active exchange-rate branch.
- The scoreboard table in S11 (generated, not mine) says 20/20/20 of 40 in band, while the class table report and tables/tab_s11_auspac_three_regime.tex say 20/19/20. S02 uses 20/19/20. The S11 scoreboard source (ledger ISDL1.done) is stale.
- Check I currently FAILS on documentation/rdp/sections/S05_households.tex:21 ('36 equations' read as a model-wide count; the live count is 378). That file belongs to another agent; I did not touch it.

## S03

Verifier: FIX with 4 finding(s); fixer applied 4, rejected 0.

I rewrote documentation/rdp/sections/S03_expectations.tex and documentation/rdp/appendix/A_pac.tex so they describe the compiled model 547db798bba7. I checked every equation against AUSPAC_MODEL_DESCRIPTION.md and the generated consumption_joint_mce.mod and consumption_joint_hyb.mod, and every printed parameter value with model_facts.py. Check G passes on both files and Check I passes.

In S03:
- The PAC host table is updated: dwelling speed 0.15, mining 0.03 with lag 0.1970, hours 0.30, price 0.05 with lag 0.5847, the new growth-neutrality values, and kind dl for every gap component, including the dwelling hat. Consumption's income-tax component is removed.
- The minted-loading table is re-read from model description section 4.
- The 10-year belief present value is a new displayed equation. It reads current-quarter states and the realised current rate gap at weights 0.03/0.97, so the R0 yield now moves on impact.
- The exchange rate now reads FR-BDF's discounted real-rate spread (AU_PV_FRB) by partial adjustment in all three regimes. The UIP loading 0.0185 and its anchor story are gone.
- Expected inflation (belief state plus wedge) is described in the consumption and dwelling real rates and in their expectation slots.
- The MCE recursion now carries its own growth-neutrality loading in four hosts, with the closed form given.
- The monetary table is re-read from class_table_report.txt. Year-ended CPI is outside its band in all three regimes, and the text says by how much.
- The wedge table is removed (label tab:dd_expectations_wedge deleted; nothing outside S03 referred to it). Its source was measured on an older model, before the MCE growth-neutrality change.
- Audit-trail wording (row names, register numbers, rulings) is removed from the text.

In A_pac:
- The general theory is kept. Reference-only material is labelled as the reference's.
- I added model-of-record notes on minting, growth neutrality (mining's sits on effective-labour growth) and the new MCE growth-neutrality derivation (eq:pac_mce_gn).
- The HYBRID/MCE recursion statement is corrected: only full MCE uses the recursion.
- The reference's Blanchard–Kahn counts and IRF troughs now come from the reference's gate reports and frozen pin file.
- I added a paragraph on the model of record's business-investment specification.

Labels removed: tab:dd_expectations_wedge

Unverified or removed for want of a source:

- Removed: the whole m=1 wedge table (tab:dd_expectations_wedge). auspac/probes/mce_wedge_report.txt was measured on model 9bb1eb6492e2, before row MC7 added MCE growth neutrality, and has not been re-run on the current record. The wedge is now described only qualitatively, citing disclosure 9.
- Removed: the S-ratio before/after numbers for the ll-to-dl switch (evidence/db1 files are not an authoritative source, and the numbers were audit-trail history).
- Removed: the reference IRF claims -0.369/-0.410/-0.415 and business investment -0.265% at Q4 from A_pac; neither is in the frozen pin file. Replaced with the pin-file troughs -0.579/-0.5405/-0.6397.
- Kept but not independently re-derived: the mint discount 0.98 for business investment and dwellings. Block reports print 0.98 for consumption, hours and mining, and the prices block JSON shows 0.98; the business and dwelling values were not found printed in a block report.
- Kept from the archived reference, not re-verified here: tab:chi_pv values, the iterative-OLS robustness numbers, the kappa values, and the business-investment rejection statistics in A_pac. All are labelled as the reference's.
- Native-to-carried speed ratios ('about 1.3 to 2.3') come from the block reports' NATIVE FIT lines. The dwelling native fit there has no trend term, unlike the carried profile estimate.
- The reason the hours host carries no MCE growth-neutrality term (its trend moves with non-market employment) comes from the register (sec. 1.-1225), not from a model artefact.

## S04

Verifier: FIX with 4 finding(s); fixer applied 4, rejected 0.

I rewrote documentation/rdp/sections/S04_supply.tex so that it describes the compiled joint 547db798bba7. Every equation was checked against AUSPAC_MODEL_DESCRIPTION.md §1.4, §1.13 and §1.14, and every parameter against model_facts.py. Check G (check_prose_staleness --files) passes, as does Check I. All 29 existing labels are kept and one is new (eq:dd_supply_gsc). Six things were wrong or missing. (1) The capital equations now include the farm stock fed by scaled farm investment. The mining capital law has its residual and its level recursion, and the history anchoring is described (business, dwelling and non-mining stocks equal the ABS stocks at each June benchmark; mining capital follows the ABS mining stock through its residual). (2) A new equation and paragraph cover the common scale factor exp(g^sc): it scales farm investment, farm inventories and the residual demand item with efficiency plus labour supply, and it now appears in the inventory identity. (3) The mining gap carries a shock, the sector gaps carry the measured cycle on history, and the commodity laws are described as they now are (the Australian-dollar price drives mining investment; a permanent shock moves the trend and the level together; mining capital feeds back on mining investment through a capital-gap term). (4) The industry accounts now cover rents taxed at their own rate, the GST gap in nominal taxes, the farm price as a weighted average of the farm export price and the market price, and compensation as the wage times employees (heads times an employee share). (5) Changed values: gamma_l −2.4698, k0 −0.8506, g_km 0.5537, the supply block's equation count (now sixty-four), and the sector shares, wedge drift and nominal shares from the sector probe of 12-01. (6) The provenance section and table now list the estimated non-market gap law (0.136 and −0.256 with their t-statistics), the heads smoothing (0.95) and the farm-stock run-down (0.48). The text's claims that every LR1/LR2 row passes, the old IRF numbers, and the citations of disclosures 2, 28 (nominal shares) and 70 were stale or wrong. They are replaced. The long-run section now says that the non-mining business capital stock fails on every supply arm, at about 0.91 per cent for a 1 per cent shock (cause: the relative price of capital goods in the user cost). It also covers the net-foreign-asset rows still moving at T=200 but inside tolerance by quarter 400, and the world-demand and commodity responses with their comparator-band misses (below by 0.06 to 0.13 percentage points; above by 0.11 to 0.18). The supply-shock responses come from the current class table and include the efficiency shock. Audit-trail wording (row names, 'since row SP.M9', 'now', ruling footnotes) is removed from the text; provenance is in the %% header.

Unverified or removed for want of a source:

- Three-regime long-run figures (non-mining capital at 0.90 to 0.93 per cent in the forward regimes; LR4 passing in all three regimes) come from auspac/probes/lr_neutrality_report.txt, stamped 2026-11-27 on joint 662c5b76bc38, not 547db798bba7. No three-regime long-run run exists for the current joint. The R0 statements rest on the IHEL1 mini logs, which list failing rows only, not values per row.
- No current-model source for the output gap after a permanent commodity-price rise (the old +0.27 pp and the 'half mining, half crowd-out' attribution). Removed; the text now gives only GDP and the unemployment gap.
- No current-model value for GDP or potential at T=200 after the NAIRU, population and efficiency shocks from the long-run probe. Replaced by class-table peaks or horizon values and by the sector probe's productivity arm.
- 'The run-down rate of the in-transit farm stock is calibrated within the range the data allow but do not pin' is carried over from the old text. The model description only confirms the CALIBRATED class.
- 'Unemployment gap stays slightly negative and inflation slightly above target after a permanent public or private demand rise': the figures behind it (-0.037 pp, +0.035 pp) are from disclosure 98(b) on the LGL1 joint, before row SD. Only the direction is stated in the paper.
- That g^sc is one on history (not only on the no-shock projection) is not checked; the text claims only the no-shock path.
- The 'about 0.6 per cent' real depreciation after an efficiency rise is the class table's peak (+0.587 at Q92, R0), not a value at T=200 from the probe.

## S05

Verifier: FIX with 8 finding(s); fixer applied 8, rejected 0.

I rewrote documentation/rdp/sections/S05_households.tex so that it describes the compiled joint 547db798bba7. Every displayed equation was checked against AUSPAC_MODEL_DESCRIPTION.md §1.1 and §1.3, and the forward-regime forms against consumption_joint_mce.mod and consumption_joint_hyb.mod. Every printed parameter value was checked with model_facts.py.

The largest changes are on the consumption side. The target now reads non-property income as a ratio to household potential income (the FR-BDF, ECB-BASE and ECB-MC form). It reads three household balance-sheet stocks, built from a new household account that is shown in full as an equation group. It also carries a net-foreign-asset term (au_c_nfa 0.0197). The old net-worth gap now acts only through its reference path. The trading-gain add-on is held on its reference path, so a commodity windfall reaches households through the budget's transfers. Income tax enters once, through after-tax income, with a total loading of −0.70. The three cash-flow legs of the host are imposed at zero. The wage leg nets out the trend step (switch au_cwg_on). The inflation leg of the expectation reads the belief inflation gap. The MCE form gains its growth-neutrality loading.

On the dwelling side the speed is 0.15, estimated with a target trend in the fit. The target gains a dwelling-stock term (au_ih_k 1.5). The belief state carries a user-cost real-rate pair (±0.0156) deflated by expected inflation, with the ex-ante form in MCE. The belief component is kind dl. The house-price law is re-estimated (ρ 0.5050, λ 0.1129) with a calibrated rate loading of −0.47 and housing-demand loading of 0.5246. The housing user-cost equation, the property-tax gap and the reporting lag are gone from the model, so they are gone from the text.

The response numbers come from the current class table, and all the relevant bands are now inside. The text says plainly that the commodity-arm consumption response is about four times the comparator's five-year figure. The limitations subsection was rewritten around disclosures 37, 76, 77, 80, 83, 86, 87, 93 and 9. Both provenance tables and the notation table were updated. The file's %% header now cites the model, the date and the sources.

Check G passes on the file ("added prose agrees with the live model"). Check I passes after the block equation count was written in words. That rewording was needed because the regex reads "36 equations" as a whole-model claim.

One label was deleted: eq:dd_households_uc, because the equation no longer exists. A grep shows no reference to it anywhere in documentation/rdp. The label eq:dd_households_wealth now sits on the household-account equations. Every \ref in the file resolves.

Other sections are now stale against the current model. S01_intro.tex:90 says consumption "carries a household debt-service channel", and S10_fiscal_monetary.tex:391 calls the debt-service ratio "read by consumption"; both host legs are imposed at zero. S10_fiscal_monetary.tex:498 says financial wealth revalued on the ten-year yield reaches consumption; it now acts through the illiquid-financial-assets stock instead.

The tracked auspac/aux/host_roots_pin.txt still gives the dwelling roots as 0.936 and 0.214, the values at the old speed of 0.05. The paper prints 0.80 and 0.25, which follow from speed 0.15 and lag 0.20 and match register §1.-1202. The h_pac constants printed in the block reports also differ from the compiled values. The paper quotes only the compiled loadings and does not print the constants.

Labels removed: eq:dd_households_uc (the housing user-cost equation AU_UC_H_GAP is no longer in the model; grep -rn 'ref{eq:dd_households_uc}' documentation/rdp finds no reference)

Unverified or removed for want of a source:

- Kept, inferred from the class table's LEAD lines: after government spending consumption first rises about 0.21 per cent in Q2 in R0 and HY (I read LEAD as the earlier lobe)
- Kept, an inference: after the efficiency shock the dwelling overshoot comes from the dwelling stock adjusting to the higher efficiency-labour trend
- Kept from the dwelling block report and the register, not re-run: house-price fit t-statistics, rate-loading free estimate -0.39 (t -1.51), the description of -0.47 as the largest loading the acceptance test admits, dwelling speed likelihood sets and ratios, accelerator estimates
- Kept from disclosure 37 (old SP.D4 evidence): the consumption speed range 0.04-0.14 and the rejection of 0.2006
- Kept from the evidence file HH_SR_T0.txt, measured on joint ee2f442d6f41 before the household-account change: output-gap leg 0.18, labour leg 0.10, transfers -0.022 (t -2.9)
- Kept from disclosure 82: cash-flow estimates +0.0040 (t 1.04) and -0.0018 (t -0.23)
- Kept from disclosure 93, written on an earlier record (EML3): the net foreign asset half-life of about 100 quarters and still moving after the commodity rise
- Kept from disclosure 9, measured on the earlier record AUL1: the size of the order-one recursion's difference from the native order-m form
- Removed: the real-rate semi-elasticity estimates (-0.0175, t -2.11; -0.0237, t -3.38); no current artefact found
- Removed: the FR-BDF 2026 (0.11, 0.19) and ECB-BASE (0.096) dwelling speed comparators; no artefact checked
- Removed: the imported-fuel scenario numbers for consumption and dwellings; not in the class table and not re-run
- Removed: register §4 item 4.11 (one-signed anchor residual before 2019), measured on the 2026-10-06 model
- Removed: the limitation that household potential income over-subtracts the foreign-owned mining slice; register §1.-1178 says the correction now cancels in the long run
- Removed: the stamp-duty and property-tax data-history description; not re-verified
- Removed: the consumption tail past Q100 being unsettled (disclosure 49 measured on FWVL1)
- Discrepancy, not fixed (outside my files): auspac/aux/host_roots_pin.txt gives dwelling roots 0.936/0.214, the old speed 0.05; the paper prints 0.80/0.25, computed from 0.15/0.20 and matching register §1.-1202
- Discrepancy: the h_pac constant terms in the block reports (consumption 0.00582, dwelling 0.00543) differ from the compiled values (0.00474, 0.00408); the paper quotes neither
- Other sections now stale (not mine to edit): S01_intro.tex:90 and S10_fiscal_monetary.tex:391 (consumption's debt-service channel is at zero); S10_fiscal_monetary.tex:498 (financial wealth reaches consumption through the illiquid-assets stock, not the financial-wealth gap)

## S06

Verifier: FIX with 5 finding(s); fixer applied 5, rejected 0.

I rewrote documentation/rdp/sections/S06_investment.tex so it describes compiled joint 547db798bba7, and updated the header comment (model, date 2026-12-02, sources). Every displayed equation was checked against documentation/AUSPAC_MODEL_DESCRIPTION.md §1.2, §1.4 and §1.11, and every value against model_facts.py, which reported FRESH. Check G passes ("added prose agrees with the live model") and Check I passes (28 claims). The section's structure and every \label are kept. One new label was added: eq:dd_investment_pvh.

Non-mining host:
- The trend target now carries the CES capital part of non-mining market potential, with its weight imposed at 1, in gap form.
- The composite target adds a stock term on the Tobin's-q gap at 0.75. This loading is calibrated inside the window the forward walls admit; the data's free estimate is 0.36 (s.e. 0.46).
- The belief state reads the level non-mining market output gap in gap form.
- The written-out belief expectation reads the user-cost gap and the belief state less their no-shock-path references. It also reads the level output gap.
- The minted loadings and the derived trend constant were re-quoted.
- Tobin's q now enters the target, not the host, whose pull stays at 0.
- The block count is now twelve, including the final-demand identity.

User cost:
- I corrected a_i in the table, which said 0.068 "Calibrated"; the compiled value is 0.109, imposed at 1−ρ.
- The data-history OLS figures are now the report's −0.024 and 0.929.
- w_c was added to the table.

Mining host:
- Speed 0.03 (calibrated), lag 0.197, commodity leg 0.315, stock-gap loading 0.0544 with its constant −3.672, and growth-neutrality loading 0.2688, which now applies to labour-trend growth.
- The expectation constant is derived from model growth, and the other loadings were updated.
- The expectation slot now reads only the immediate commodity part of the equilibrium real exchange rate. It nets out the trade term and the slower commodity part; the switched-off legs are covered in a footnote.
- The native fits and the profile-likelihood result (disclosure 90) were added. The block count is now thirty-one.

Responses were re-read from class_table_report.txt, which carries the 2026-12-01 run stamp:
- monetary −1.34 / −1.18 / −1.39 (R0 / MCE / HY)
- term premium −1.66 / −1.46 / −1.64, disclosed as two to three and a half times the comparators
- trend-inflation belief +3.0
- commodity +2.42 / +2.43 / +2.66
- world demand −0.14 / −0.10 / −0.10, outside its band and of the opposite sign
- government spending, outside its band in R0 and HY
- appreciation −1.3

Limitations:
- The stale public-absorption sentence and the stale MCE-recursion figures were removed.
- New paragraphs cover the standing no-shock gaps (disclosures 105–107), the long-run composition of capital, and the growth-neutrality term in MCE (disclosure 100).

I spelled out the equation counts in words because Check I misreads numerals as whole-model claims.

Unverified or removed for want of a source:

- The long-run composition figures (0.90-0.93 of proportional; 0.97-0.99 with world demand) come from auspac/probes/lr_neutrality_report.txt, whose run stamp is 2026-11-27 on joint 662c5b76bc38, not 547db798bba7. No full long-run probe has run since; the light batteries do not run it.
- The statement that removing the stock term and the capital scale one at a time attributes the long-run capital shortfall to the two together comes from strips recorded in register §1.-1187, not from a listed measurement artefact.
- The footnote saying the PAC-consistent speed profile (0.002 to 0.070; FR-BDF's 0.096 rejected, LR 8.5) was computed on the flow target, before the stock term and the capital scale, is inferred from register dates (§1.-870, October, against §1.-1187, November). The interval itself is printed in the block report.
- The mining-episode replications (RMSE 22.5 against 54 per cent; the surge under-predicted by 62 per cent) were kept from the old text. I did not re-trace them to an artefact. The claim that they predate the calibrated 0.03 speed is inferred.
- The 'about -2.1 per cent by quarter 16' announced-rate-rise figure (disclosure 21) and the -0.08 per cent value-added-price GDP figure (disclosure 10) are old measurements still carried by the disclosures. They were not re-measured on 547db798bba7.
- The +0.086 standing user-cost gap and the 'about nine times' persistence multiplier (disclosure 106) were measured on RFL1. Disclosure 107 says row IBR left the user-cost level unchanged.
- Removed as unsourced or stale: the earlier OLS t-statistics (3.88, 35.74); the profile likelihood set [0.051, 0.100] and its T log ratio 2.73; the PAC-consistent lag interval -0.35 to -0.05; the old BIC-based 'removed double count' history; disclosure 28 as the citation for the user-cost persistence (that line does not state it); disclosure 70 and the public-absorption crowding-out sentence (au_ga_on is 0); and the old minted-loading values and monetary response history.

## S07

Verifier: FIX with 4 finding(s); fixer applied 4, rejected 0.

I rewrote documentation/rdp/sections/S07_labour.tex (the only file edited) so it describes model 547db798bba7. Every equation and value was checked against AUSPAC_MODEL_DESCRIPTION.md §1.5, §1.6, §1.13 and §1.14 and against model_facts.py. Estimates come from the employment, wages and supply block reports (run 2026-12-01), responses from class_table_report.txt (run 2026-12-01 19:57), and disclosure numbers were checked item by item in DISCLOSURES.txt.

Employment changes:
- The hours error-correction speed is now 0.30, calibrated inside the native 95 per cent interval (native 0.157, s.e. 0.102). The reference's 0.5034 is rejected at t = -3.39. With the lag at 0.40, the host's complex root pair has modulus 0.66 and a period of about 13 quarters.
- The short-run growth leg reads the change of the non-mining demand gap, not the aggregate gap.
- The hat's expectation term applies its non-mining-gap loading to the live market gap, measured from its no-shock path.
- In MCE the hours host has no growth-neutrality term, and the text gives the reason (disclosure 100).
- The coefficient table is corrected: the real-wage leg is 0, not -0.138; the hours-per-worker slope is 0.091, calibrated at the point estimate with t = 1.93; the hours persistence is 0.823; the free trend elasticity is 0.977; conditional fits are added. Variable names are updated (pe_l_*, AU_DLN_L3, esat_l), and the launch distance is now in hours.

Wage changes:
- The Phillips slope is 917.03, the reference's slope re-expressed on the simulated regressor: about 0.183 per cent a quarter per point of unemployment gap, up from 0.058. The block's own estimate is 0.219 (t 1.96).
- The lag and indexation estimates are refreshed (0.032, t 0.38, rejecting the reference at t = -5.56; indexation 0.233, t 1.90).
- The wage-inflation gap the price block reads is measured against the target path.
- The text states the principal's ruling: one Phillips curve, with a markup on the other side.

Responses:
- Monetary unemployment is now inside the class band in all three regimes (+0.12, +0.20 and +0.12 pp). The "lower bound" caveat is removed.
- MCE fiscal sits 0.03 pp beyond its band.
- Appreciation unemployment is plainly disclosed as outside its comparator: +0.58, +0.94 and +0.57 pp against 0.35.
- The NAIRU arm and cost-push numbers are refreshed.

I removed the audit-trail voice (row names, rulings, register numbers and the footnotes that carried them) and dropped numbers I could not source. All labels are kept. Check G passes after rewording one false positive on the beta_w line, and Check I passes.

Unverified or removed for want of a source:

- Statement that the forward regime's larger unemployment response traces to the calibrated hours speed acting on model-consistent expectations: register §1.-1203 item (7) says 'EXPLAINED, the calibrated hours speed (Tier D LEC1)'; I did not open the LEC1 evidence
- Two-lobed unemployment: the second lobe at 0.26-0.33 of the first is from disclosure 16, measured on the RCL2 record (2026-11-12), not on 547db798bba7; the text says 'where it was last measured'
- Launch swing attribution to the momentum term and the add-factor being an order of magnitude smaller (disclosures 6 and 36) were measured on older records; I removed the size numbers and kept the qualitative claim
- Fiscal hiring share: disclosure 15's 'about three-quarters' is from an older record (RV3.7); the paper now says only 'much of the impact'
- Employee-share figures (about 0.85 to 0.92), compositional drift -0.07, and adjusted-share trend +4 vs +12 pp with half-lives 8 vs 26 q come from register §1.-915 (tools/sp_h7_t0.py), not re-run. The old paper's 0.83 to 0.91 was replaced with the register's 0.852 to 0.916
- Removed: the wage loading on perceived trend inflation +1.24 (s.e. 1.69); the wage host's dominant root 0.94; the claim that ECB-MC's slack coefficient corroborates the slope; the 'per employed person 0.142, t 1.72' estimate; the old monetary/fiscal/NAIRU response numbers
- The Okun projection value (au_l_hat_okun, -1.441 in the employment block report) lives only in the block, not the compiled joint, so model_facts cannot confirm it; the paper describes it without a value

## S08

Verifier: FIX with 7 finding(s); fixer applied 7, rejected 0.

I rewrote documentation/rdp/sections/S08_prices.tex so it describes the compiled model 547db798bba7. I checked every equation against AUSPAC_MODEL_DESCRIPTION.md §1.7, every parameter value against model_facts.py, every estimate against prices_block_report.txt (run 2026-12-01), and every response against class_table_report.txt (run 2026-12-01). Check G (check_prose_staleness --files) and Check I (check_paper_dims) both pass. No guard parses S08.

**VA price host.**
- Coefficient table: speed 0.05, calibrated at FR-BDF (was 0.2577); lag 0.585 (was 0.3037); unit-labour-cost leg imposed at 0 (was 0.3488); real-exchange-rate leg 0.0013, the reference's long-run loading rescaled to the new speed (was 0.0067); derived anchor term 0.382 added.
- Native-fit notes rewritten from the current report: the native speed 0.025 rejects the calibrated 0.05 (t −2.46). The old text said the fit could not distinguish the speed from FR-BDF's.
- GST loading in the belief equation set to 0 (was 0.05).
- Expectation loadings corrected: the target-growth expectation loads only on a constant and lagged growth, and the belief loadings are −0.048, 0.014, 0.006, 0.003 (was −0.224, 0.079…).
- The MCE-versus-native difference is now about 5e-5 (disclosure 9); it was 8e-6.

**Deflator chain.**
- Rows FR-BDF trend fits added: the business-investment and non-energy import speeds (0.191 and 0.157) are estimated with linear and kinked target trends that stay out of the laws.
- The deflator table is rebuilt with the current estimates. It drops the old single export row and the placeholder energy-import row, and adds three export deflators by type with their DOLS weights. The non-resource export relation fails Engle–Granger at 5 per cent and its speed is weakly identified; the text says so.
- The mining VA deflator is now written out as an equation: it reads the real A$ commodity price with the bulk-price wedge, and its long-run elasticity is imposed at the accounting value 1.288.
- The government deflator now reads the efficient wage (FR-BDF eq. 92). The Baumol drift text and the "0.09 pp a quarter" claim are removed, and the history residual it is imposed against (+0.21 per cent a quarter) is disclosed.

**CPI.**
- The consumption-deflator equation is rewritten to the model's form: input–output content weights 0.080/0.177/0.229, the dwelling level as the cumulated gap on the target path, and the GST short-run (0.399, estimated) and long-run (1, imposed) legs.
- The rent component reads the target path, not the anchor.
- The dwelling VA price equation is now shown, relative to the market price (ρ 0.591, wage loading 0).
- Residual terms are added to the energy and food laws. Mining wage inflation is listed as a reporting equation.

**Exchange rate.** Fuel and oil are converted at the total real rate with the cross-rate wedge (new equation).

**Responses.** The table and prose are refreshed. All three monetary CPI troughs now lie beyond the class band, and MCE sits on the RBA band's far edge. Appreciation, fiscal and commodity responses are all outside their bands: the commodity response rises on impact, then falls below baseline in R0 and HY. Cost push now lowers GDP by about 0.15 per cent and raises unemployment.

**Removed audit trail.** All row names, register numbers, rulings and "until/now" wording are gone from the paper text (provenance is in %% comments). The block count is 68 equations. Every old \label is kept, and three new ones are added: eq:dd_prices_mining, eq:dd_prices_qdw, eq:dd_prices_fuel.

Unverified or removed for want of a source:

- The long-run claim that every wall row of the permanent inflation-target arm passes in all three regimes rests on auspac/probes/lr_neutrality_report.txt, whose header names joint 662c5b76bc38 (2026-11-27), not 547db798bba7
- Disclosure 32's calibrated-leg sensitivity numbers are from older records, and calibrated_leg_sensitivity_report.txt is on 662c5b76bc38. I removed the old range -0.08 to -0.21 and kept only a qualitative statement: the CPI trough moves nearly in proportion to the demand leg while real responses barely move
- The MCE derivation giving a negative anchor coefficient is from disclosure 60 (WPL1 record); I kept the sign but printed no value
- The statement that the dwelling-investment deflator's time trend sits in the law's history residual comes from register §1.-1201 (read on an earlier joint), not from a current artefact
- Removed: register item 4.10's one-signed host residual. It was measured on the earlier price-level form of the host and is not re-measured under the markup target
- Removed: the claim that the nominal layer's mining and export price levels drift far from history (marked superseded inside disclosure 28)
- Removed: the import-volume speed 0.128 (it belongs to the imports block), and the old history-residual means +1.45 and -3.0 per cent a quarter for the dwelling and export deflators
- Removed: the clause that at the unrestricted mining elasticity a commodity rise lowered market-sector profits by more (no current artefact)
- The forecast-evaluation sentence (price-block re-estimation fails at every origin 2019Q2-2024Q2) is quoted from KNOWN_LIMITATIONS §4, which reports an evaluation run on an earlier record
- KNOWN_LIMITATIONS §3 still cites the Baumol drift (R110) as a reason for the ten-year use limit; the paper follows disclosure 5 and the compiled model instead

## S09

Verifier: FIX with 6 finding(s); fixer applied 6, rejected 0.

I rewrote documentation/rdp/sections/S09_trade.tex so it describes the compiled model 547db798bba7. The header now names that model, the 2026-12-02 date and the sources; register and ruling provenance appears only in the %% comments. The largest change is the exchange rate. The paper described the RBA-type ECM with momentum, a modified-UIP leg, an inflation-differential leg and an NFA leg. With au_frb_on = 1, all of that sits on a branch with zero weight. The live law (eqs dd_trade_sgap and dd_trade_sprem) adjusts partially at 0.775 towards FR-BDF's discounted expected real interest differential AU_PV_FRB. It keeps the commodity-cycle leg au_s_tot = 3 and adds an AR premium with au_sp_rho = 0.4598. A new equation, dd_trade_pvfrb, gives the forward recursion for MCE and HY, and the prose describes the R0 belief-literal form, including the live policy-rate loading of 6.24 and the re-derived US-gap loading. The equilibrium rate is now written as the commodity trend in two parts plus the FEER trade term. The parts are the immediate 0.214, and a slower part that smooths the trend's change since launch at 0.944 with loading 0.1856, giving a long-run elasticity of about 0.40. The FEER term now carries the mining-capacity weight of 0.186. The public-absorption, private-demand, world-demand and spread-integral legs are described as coded with zero weight, with the reason and a qualitative statement of their cost. In the external position, the stock is now diluted at 0.0118 and revalues on the total real rate. The owners' income is now net of depreciation, and a company-tax-change term was added. The text now covers NFA entering the consumption target at 0.0197, replacing the false 'closed at zero' sentence, and states that the exchange-rate law has no NFA leg. On exports, the non-resource target gains the estimated share trend (-0.4413) and the estimated competitiveness elasticity (0.5357). The new host speeds (0.1853, -0.2213, 0.3007) are significant on all three samples, which retires the old instability claim. The US-cycle leg is imposed at zero, the resource speeds are now 0.8822 and 0.7222, and farm exports are added to the mining-content sum. On imports, the speeds are now 0.1515 and 0.1455, the free elasticity is 1.10, the relative-price loadings are -0.7935 and -0.0150, and the three export weights are listed. I rebuilt the response table and prose from the 2026-12-01 class table. Several responses now sit outside their comparator bands, and the text says so with sizes: the appreciation shock's exports (-1.1), imports (+2.4), CPI, unemployment and policy rate; world-demand GDP (+0.04); and the commodity shock's real rate (-4.0 against a band of 1.0 to 1.5). The commodity-to-AUD paragraph now gives the current impact elasticity (about 0.22) and the long-run response. I removed the stale undershoot footnote, the episode replications (run on the 77c2 record), all row, register and ruling names, and an unsourced ECB-BASE +0.18 figure. Check G reports that the added prose agrees with the live model. Check I passes. Braces and environments balance; nothing was built.

Labels removed: eq:dd_trade_absorption (the public-absorption state equation; the leg has zero weight in the model; grep found no \ref or \eqref to it in documentation/rdp)

Unverified or removed for want of a source:

- NFA after a permanent commodity rise: the text says only that it falls 'well below its no-shock path'. It has not been measured on 547db798bba7; the last measurements are -18.5 on UFF1 (T = 200) and -33.2 at Q800 on UFL1.
- NFA still moving at 250 years after temporary shocks (+0.95, -2.39, +0.78): taken from disclosure 98(g), measured on SDL2 (joint 8340e96bf712), not re-measured on the current joint.
- Removed: disclosure 98(b)'s numbers for the cost of the switched-off legs (-0.037 pp, 0.035 pp a year). They were measured at LGL1 with the integral still on and may not hold after row SD; replaced by a qualitative sentence.
- Inferred mechanisms stated in prose: (1) imports rise after an appreciation because the import target's relative-price terms outweigh the fall in demand; (2) exports fall only about 1.1 per cent because only non-resource exports respond. Both are read from the equations, not attributed by a strip run.
- Commodity impact decomposition ('most of the impact is the first part ... the slower part adds nearly as much again'): inferred from 0.214x10 = 2.14 against the observed 2.25, and 0.1856x10.
- The 0.22-0.27 impact range is the nominal TWI's surprise-based estimate (register 1.-749 and 1.-781), compared here against the model's real-rate impact, with the difference disclosed.
- The class band for the commodity response 'comes from temporary terms-of-trade shocks': taken from the old paper text and from KNOWN_LIMITATIONS' '(temporary-shock) bands'; the band file was not checked.
- au_sp_rho s.e. 0.078 comes from disclosure 95 and register 1.-1210, not from a block report.
- au_theta_nfa is described as the accounting dilution (register 1.-1206), although AUSPAC_MODEL_DESCRIPTION §3 still labels it PORTED.
- au_pcib_rho and au_feer_qm are described as calibrated (register 1.-1205 and 1.-1192); the model description labels them UNCLASSIFIED.
- Removed: the episode-replication paragraph (run on the 77c2f1ad9268 record), the ECB-BASE +0.18 world-demand GDP figure (no source found), and the claim that the belief partner's PAC loadings are of order 1e-4.
- For coordination, not edited (outside my files): S10_fiscal_monetary.tex line ~300 and S08_prices.tex line ~374 still say the equilibrium real exchange rate reads public absorption. In the current model au_ga_on = 0, so that leg carries no weight.

## S10

Verifier: FIX with 4 finding(s); fixer applied 4, rejected 0.

I rewrote /Users/davidstephan/Documents/AUSPAC/documentation/rdp/sections/S10_fiscal_monetary.tex so that it describes the compiled model 547db798bba7. Every value was checked with model_facts.py, and the estimates were taken from the fiscal, policy and financial block reports. Responses come from class_table_report.txt (run 2026-12-01), and each disclosure number cited was checked against DISCLOSURES.txt.

**Fiscal block**
- The government-consumption anchor equation now has the term controlled by au_gk_on, so public capital no longer raises the anchor. The text that said it did has been reversed.
- The public-investment speeds are now estimated: 0.435 (t 4.97) and -0.137 (t -1.55), with a trend in the target gap and real roots.
- The budget's duplicated output-gap leg, au_alpha_bG_y, is zero. So are the GST and company-tax cyclical loadings, with their estimates given.
- The stabiliser's pass-through to transfers is 0.743, derived. The transfer equation now has the au_trx_on term, so the resource windfall reaches households through transfers. The text that said it was netted out has been reversed.
- The income-tax leg of transfers is zero. Consumption's short-run transfers, debt-service and deposit legs are zero.
- A change in company tax now comes off owners' income.
- The public deflator now uses the efficient wage (FR-BDF eq. 92) in place of the Baumol drift.

**Financial block**
- The R0 ten-year yield equation now reads current-quarter states (0.03 + 0.97 x 0.206), so the yield moves on impact (about 0.23).
- The forward ten-year equation now includes the average of the neutral anchor.
- The mortgage and deposit rates now reach households through the household account's interest flows, not a debt-service leg.
- A new subsection covers the US block: the US rule with an inflation response of 1.5 imposed, the output weight estimated at 0.2108, and the anchors.

**Policy and responses**
- The sustained-spending story now says the equilibrium exchange rate does not read public absorption, which leaves a small standing gap.
- The response prose was redone from the current class table, which was badly out of line with the generated table. Responses outside their bands are stated with their size: monetary CPI, fiscal CPI, policy rate, business investment in R0 and HY, exports, and MCE unemployment.

**Clean-up**
- Audit-trail voice is gone: row names, register numbers, rulings, footnotes and the word "now". The provenance went into the %% header.
- Equation counts are updated to 65, 34 and 5.
- I added one section and one equation label; none were removed.

The generated table tab:dd_fiscal_monetary_responses is byte-identical. The prose staleness check (Check G) passes on the file, and the dimension check (Check I) passes.

Unverified or removed for want of a source:

- Kept: rho_kb 0.891 described as 'calibrated at its OLS estimate on the earlier history' (financial report calls it the SP.H2aR4 calibration; the provenance table tags it ESTIMATED-AU)
- Kept: the business-investment companion 'loads the policy-rate gap at the reduced form of its rate leg' (disclosure 71); not re-checked after row IBR changed the business-investment expectation
- Kept qualitatively: 'most of the impact-quarter fall is public-sector hiring' (disclosure 15, measured on an older record, RV3.7)
- Kept qualitatively: calibrated-leg sensitivity is small (disclosure 32); calibrated_leg_sensitivity_report.txt is on model 662c5b76bc38, not 547db798bba7, so no numbers printed
- Kept qualitatively: a permanent public-spending rise leaves a small standing unemployment gap (disclosure 98(b), measured at LGL1 before row SD switched off the spread integral); its size was not printed
- Kept: budget long-run response of about 0.44 per cent of GDP per 1 per cent output gap (disclosure 75, measured at AUL1, several records back)
- Kept: 'the rule closes about half of a deficit within two years' (disclosure 74)
- Removed: the ten-year yield gap's history averages (-0.25 overall, -0.15 at launch), no artefact found
- Removed: Diebold-Mariano t = -0.77 on the two inflation gaps (register only)
- Removed: the debt-rule gearing of 8.4 and R-squared of 0.95 with its footnote (measurements on earlier records)
- Removed: the 0.51 forty-quarter average at the 0.9615 smoothing and the 'estimate that drew the ruling 0.9615'
- Removed: the government consumption share of 0.228 (kept only the 4.4 per cent rise in G from the class table)
- Removed: the term-premium shock's 'GDP -0.02/-0.07, business investment -0.22/-0.56' (stale; replaced by class-table values)

## S11

Verifier: FIX with 9 finding(s); fixer applied 9, rejected 0.

I rewrote documentation/rdp/sections/S11_properties.tex so it describes the compiled model 547db798bba7 (commit 9694741ec). Every response is now taken from the current class table (run stamp 2026-12-01 19:57, P5 mod_sha1 547db798bba7) and the record's light battery IHEL1. The old prose described models 43d1771b820a and 98161965063a and contradicted its own generated tables in many places (for example a GDP trough of -0.28 against the table's -0.32).

I kept the generated cells as they were: tab:properties_dd_monetary, the D rows of tab:properties_dd_scoreboard and the \input of the three-regime table. Checks SB, S10T, P, U, I and G (--files) all pass. All section and table labels are unchanged.

Rewritten:
- Record section: says plainly that the scoreboard table is Check SB's regeneration from ISDL1, which was run on the earlier model 55e9c89c230d. The text gives the record's own lines: D1 pass; D2 inside count 20/19/20; one D2' flag (the MCE policy-rate easing after a 10% appreciation, -0.93 points, 3.3 times the band's far edge); 21 standing D3 disagreements; forward walls W1, W2 and W3e true.
- Long-run table and text: rebuilt from the latest long-run probe run, which is on 662c5b76bc38 (the last full battery, UFF1). The text says this run predates the current model. It reports 1,032 of 1,119 rows passing and 87 failing. It names the non-mining capital stock settling at 0.90 to 0.94 of a supply shock and the slow return of net foreign assets.
- Exchange-rate closure: the text now describes the FR-BDF partial-adjustment exchange rate and the equilibrium rate as the commodity trend in two parts (0.214 and 0.186, long-run 0.40) plus the trade term. It also explains why permanent public or private demand shifts leave a small standing gap.
- Monetary section: rewritten against the current cells. The CPI trough (-0.20 to -0.25) is now outside the class band and is disclosed through the calibrated demand leg of the price law (0.154). The sensitivity exhibit is described as having two inert legs (au_s_uip and au_s_nfa).
- Other shocks: rewritten throughout. The anchor shock is no longer inert (business investment +3% through the user cost's Fisher term). The commodity CPI and policy-rate signs and the cost-push exchange-rate sign are standing D3 disagreements.
- Euro comparison table: rebuilt from the R0 overlays on the record (glance_irfs.json). ECB-MC and ECB-(RE)BASE fiscal rows are dropped because they had no current AUSPAC value.
- Australian table: AUSPAC column brought to the record.
- Scenario numbers: taken from the 2026-12-01 EXAMPLE reports.
- Optimal-control results: removed, because the PHASE_OC reports are on 668810a0e826.
- Audit-trail language: row names, ruling numbers and before/after statements removed.

Two problems for the orchestrator:
1. Check SB will keep regenerating the scoreboard from ISDL1, because full batteries tagged *F<n> do not match its *L<n>.done glob, light batteries print no scoreboard line, and UFF1 reads KILL(S): D0. Its regex also rewrites every \texttt{auspac/ledger/X.done} in the file, so I avoided that form for other records.
2. The long-run probe, the sensitivity exhibit and the MCE/HY comparator overlays have not been run on 547db798bba7.

Unverified or removed for want of a source:

- Long-run neutrality table and LR text come from lr_neutrality_report.txt on model 662c5b76bc38 (UFF1), not 547db798bba7; the probe has not been run on the record (text states it predates the final revisions)
- Calibrated-leg sensitivity numbers (GDP -0.28..-0.33, CPI -0.10..-0.32, unemployment +0.10..+0.11) are on model 662c5b76bc38
- Statement that the AU_KB_NM long-run rows pass with the user cost's relative-price leg switched off rests on register 1.-1228/1.-1231, not an artefact I opened
- 'Under 0.01 pp unemployment gap 250 years after a permanent world-demand or commodity shift' is disclosure 98(g), measured on SDL2 (8340e96bf712), not re-measured on the record
- Disclosure 97's 'R0 exports within 0.01 of one at fifty years after a global efficiency rise' was measured on XNL1, not on the record
- Anticipation tests (D4) passing are from UFF1 (662c5b76bc38), not the record
- MCE no-shock unemployment gap about -0.47 at Q200 is from the LR probe's run on 662c5b76bc38
- Scoreboard table rows (generated by Check SB) are ISDL1 on model 55e9c89c230d; caption and footnote now say so, but the table itself cannot be brought to the record without a Check SB change (it ignores *F<n> full batteries and light batteries print no scoreboard line)
- Removed: all optimal-control example results (loss reductions, plan shapes, mandate-panel ordering, ELB and commodity-scenario results) because PHASE_OC reports are on 668810a0e826
- Removed: ECB-MC fiscal and term-premium rows and the ECB-(RE)BASE sustained-fiscal row of the euro table (only stale Nov-4 AUSPAC values existed); MCE/HY overlay values for non-monetary experiments
- Removed: the amendment count of the production-ready declaration (the declaration file stops at Amendment 77, 2026-11-10)
- Mechanism sentence 'unemployment first rises after an efficiency shock as output follows productivity only gradually' is inferred, not decomposed
- 'Most of the monetary transmission to prices runs through the price law's demand leg' rests on register 1.-1233's Tier D read (R0 CPI at Q12 -0.192 to -0.023 with the leg off, on RFL1) plus the sensitivity exhibit

## EF

Verifier: FIX with 8 finding(s); fixer applied 8, rejected 0.

I rewrote documentation/rdp/appendix/E_data.tex and documentation/rdp/appendix/F_solution.tex so they describe the compiled model 547db798bba7. Every \label is kept and both header comments are updated. The text no longer carries register numbers, row names, ruling numbers or fix dates; provenance moved to %% comments. Check G (check_prose_staleness --files on both) reports that the added prose agrees with the live model, and Check I passes.

Appendix E now states the rule that every history is the actual data for the model's concept, and lists the series built that way: compensation per employee, Labour Account hours, deflators by type, the nominal TWI, the three household balance-sheet stocks, sector gaps and belief states. The house-price splice before 2003 now uses the BIS index; the old file of unknown origin is gone. Capital stocks are tied to ABS 5204 at 29 June benchmarks, and the NAIRU is HP(1e5) of the unemployment rate. Samples, observation counts and the 2020–21 treatment were updated from the block reports. The data-flags section was rewritten: the old audit's flags concerned the archived reference's estimators. It now covers the Original CPI components and the CPI splice, files that end at different quarters, the constructed stocks and US gap, and why the frozen table's notes stay as they are.

In Appendix F, the R0 section now describes how the baseline is launched: price laws re-based, the exchange-rate hold decaying at 0.92 a quarter, the employment add-factor at 0.9, and three scalars calibrated each time the model changes. It also names which objects are forward-looking in HY and which in MCE, and how the MCE growth-neutrality term works. A stale sentence saying the forward hosts have no growth-neutrality term is removed. New text covers the pilot's eleven walls, PF walls W1 to W3e with the current-record numbers, and the negative controls. The long-run section now reports 87 failing rows instead of 'exact'. The identities and units sections are corrected, and a stale disclosure-72 citation is dropped.

Unverified or removed for want of a source:

- The long-run probe figures (1,032/87 rows, capital stock 0.90-0.93, exports 1.06) and the horizon test (LEG C 6.1e-6, LEG B 9e-15) come from the last full battery UFF1 on joint 662c5b76bc38, not 547db798bba7. The text says they are from the most recent full battery; the light batteries since then did not re-run them
- The MCE-versus-native expectation gap is described only qualitatively ('not small for every host'): mce_wedge_report.txt is dated 2026-11-15 (model 9bb1eb6492e2), before the MCE growth-neutrality term, so its numbers were not quoted
- The system-roots and extra-arms reads (2026-11-13) and the shock-scale ladder report (2026-10-08) predate the current joint; only qualitative statements and the ladder's design ranges were kept
- The claim that light batteries are followed by the forward walls W1-W3e holds for the model of record (register 1.-1234, gates stamp 2026-12-01 20:46) but is not a written rule; the text says only that the model of record had them run
- 'Each failing long-run row is pinned and disclosed, and a new failure stops the battery': taken from the D0 doctrine in the register and memory; lr_pin was not read directly
- 'Several price indices and the nominal exchange rate carried as 100 x log': checked for AU_P_*_L inside exp(./100) and for AU_E_L per CLAUDE.md, not for every index
- The foreign competitor price is described as the trading-partner price behind the RBA real TWI (register 1.-1040); the register's 'de-drifted' qualifier was left out because its exact meaning was not checked
- The user-cost regression end-quarter is ambiguous in the financial block report ('one quarter short', inputs end 2025Q4, C4 range to 2026Q1), so the text says only 'a quarter before the other blocks' samples'
- The 2021-22 ABS 5209 IO reference year and ABS 5204 Tables 63/64 were kept from the old text; build_io_bridge.m confirms 2021-22, but the table numbers were not re-checked
- The household-stock flows from ABS 5206 Table 20 and 5232 Tables 33-35 come from register 1.-1194, not from a builder header
- The US-gap vintage difference of 0.07 and 0.20 pp comes from register 1.-769; it is not a measurement on the current model

## FRONT (abstract, S01, S12)

Verifier: FIX with 6 finding(s); fixer applied 6, rejected 0.

I rewrote the abstract in documentation/rdp/main.tex (only the abstract and a new %% provenance comment above it), documentation/rdp/sections/S01_intro.tex and documentation/rdp/sections/S12_conclusion.tex against compiled joint 547db798bba7. Every label is kept. Check G ('added prose agrees with the live model') and Check I (25 claims, all consistent) pass on all three files, and braces and environments balance. Nothing was built.

Abstract: the model of record now leads, with 570/244/880 and five sentences of about 170 words. The class-table numbers are the eps_i GDP trough 0.31–0.34 inside the class band and CPI y/y 0.20–0.25, beyond the class band and at the deep end of the RBA comparator range. The commodity numbers are the real exchange rate at about 4 per cent long run and GDP at about half a per cent, both above comparators. The levels reference is mentioned only as what the model was ported from, so its 430/92/735 counts are gone and Check I now counts 25 claims instead of 28. The '55 years of data' claim and the stale troughs (0.369 reference, 0.42–0.63) were removed.

S01 changes:
- **Motivation:** I removed the unsourced 'quarter of export revenue' figure, changed '80 per cent foreign-owned' to the model's au_phi_fo of 0.7, and softened the mortgage-rate pass-through claim.
- **Lineage and departures:** these now cover the FR-BDF exchange-rate form, the consumption target's non-property income and balance-sheet stocks, and the household account with its three stocks in place of the debt-service channel.
- **Extra-machinery paragraph:** the household debt-service item was removed. It is now three items, and the balanced-growth figures are 0.5531/0.5533.
- **Speeds:** dwelling is now the one host speed estimated (0.15). Consumption 0.12, business investment 0.07, mining 0.03, hours 0.30 and price 0.05 are calibrated, each with its test.
- **Wage slope:** about 0.18 %/q, the reference's slope re-expressed; the Australian estimate of 0.22 falls just short of the threshold.
- **Policy rule:** it now reads the target-path inflation gap, with 0.92/0.0815/−0.0273, a long-run response of about 1.02 and an ex-floor estimate of 0.94.
- **Regimes:** HY's forward objects are the ten-year yield and the exchange rate's real-differential sum. MCE carries a growth-neutrality term on four hosts. The troughs are −0.32/−0.31/−0.34, with MCE shallowest and HY deepest.
- **Commodity contribution:** rebuilt around the equilibrium rate (0.214 plus the slower 0.1856 part, long run about 0.40, mining capacity at 0.186) and the gap (0.775 partial adjustment toward AU_PV_FRB, commodity-cycle leg and premium). The responses are an RER of −2.2 on impact and −4.0 long run against a band of 1.0–1.5, a GDP dip of −0.17 then +0.46/+0.49/+0.53 against 0.33–0.35, business investment +2.4–2.7, consumption about 1 per cent through budget transfers, and CPI of the opposite sign.

S12 changes:
- **Fitness section:** the exact tier is now stated honestly: 87 of 1,119 rows fail, including non-mining capital at 0.90–0.94, on a probe run that predates this model. The in-band counts are 20/19/20 of 40. The monetary paragraph uses the current numbers, with CPI and exports out of band stated with their sizes.
- **Not-fit list:** the reasons are updated from disclosures 5, 33 and 96. The government-deflator drift is gone and the resource-revenue gap is added.
- **Limitations:** the forecast paragraph uses Appendix G's complete run and says both exercises predate this specification. The speeds paragraph is rewritten, and new paragraphs cover the household block's calibrated propensities and the open-economy band misses. The forward-recursion paragraph now covers growth neutrality on four hosts and none on hours. The standing-properties paragraph adds the no-shock gaps from disclosures 105 and 106.
- **Development directions:** rewritten as five open items.

All audit-trail voice was removed: ruling footnotes, row names, and 'since', 'now' and 'before' wording.

Unverified or removed for want of a source:

- Forecast-evaluation figures (6 of 16 cells, significantly worse in 9; unemployment 2.9-4.0x, GDP 1.5-3.5x the AR; 42 of 43 origins) and the episode results are taken from appendix/G_oos.tex and KNOWN_LIMITATIONS §3. They were run on earlier records, and the text says so. I did not re-read their underlying REPORT.md.
- Long-run probe figures (87 of 1,119; GDP 1.008-1.018; non-mining capital 0.90-0.94; the MCE no-shock unemployment gap not closed) come from S11 and disclosure 96. They are on model 662c5b76bc38, not 547db798bba7, and the text says so.
- The MARTIN/DSGE comparison claims in the intro (AUSPAC's trough shallower than MARTIN's, about -0.45; its inflation response about twice MARTIN's; after an appreciation its GDP and CPI responses are larger than the DSGE models' and its demand legs fall where they rise there) come from S11's table, whose AUSPAC column is current. I did not open the underlying au_evidence.md.
- 'Much of its impact is public-sector hiring' (disclosure 15): the disclosure's three-quarters share was measured on an older record, so I state it only qualitatively.
- The commodity-arm consumption response is described as 'some four times the comparator's five-year figure', taken from the S05 writer's summary. I did not check it against the comparator source.
- The claim that the world-demand response is small because the trade term appreciates the exchange rate rests on a Tier D read on an earlier record (register §1.-1233 B, run on RFL1). That read is not a scored battery.
- The TRYM/AUS-M direction cites register §1.-1217 and §1.-1219, which are dev-workspace reads: it reaches internal balance in MCE and passes the walls under the materiality floor, with no R0 equation.
- refs.bib key mckibbin2015dsge (McKibbin, Pedersen and Robinson, RDP 2015-07) may be misattributed: S11 calls RDP 2015-07 DINGO, the multi-sector model. I cited it together with mulqueeney2025transmission as 'the RBA's DSGE models' and did not edit refs.bib. The orchestrator should check that key.
- Removed as unsourced: the share of export revenue from bulk resources ('roughly a quarter'), 'roughly 80 per cent foreign-owned' (replaced by the model's 0.7), the old commodity-to-AUD impact elasticities 0.17 vs 0.22-0.27 (the impact is now 2.2 per cent, and no current data elasticity was found), the 25-origin evaluation figures that conflicted with the complete run, and the dwelling fuel-shock figures 0.09/0.31.
- The abstract is about 170 words against DESIGN's ~100. It was about 330 before.
