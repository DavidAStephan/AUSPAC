# Reframing draft (item 3): motivation built on what the model can do

Status: DRAFT text, not applied to the paper. No new numbers: every figure below is already in main_rw.tex, W01_intro.tex or W08_conclusion.tex.
Open-economy responses are unchanged; only the framing moves.

## The problem in one paragraph
The abstract and Section 1 open with commodity prices and the exchange rate and present the commodity experiment as a headline result. Table 1 and
Section 8 then advise against using the model for exchange-rate, terms-of-trade and world-demand scenarios (17 of 60 open-economy responses inside the
published range; none after world demand). The new framing keeps the industry structure as the paper's reason for existing but says what it is
for: (a) how domestic policy is transmitted, (b) the qualitative sequence after a commodity shock. The commodity experiment stays, labelled an
illustration of mechanism with calibrated magnitudes. Table 1 and 'Responses outside the range' are unchanged and now agree with the opening.

Claims used, each already supported in the paper: mining investment follows the Australian-dollar commodity price with no direct link to domestic
rates (W01); resource exports follow mining output, not the exchange rate (W02, W08); 70 per cent of the mining surplus after depreciation, tax and
royalties leaks abroad / foreign ownership (W02, W01 comment `au_phi_fo`); non-market employment accounts for the larger part of the fall in
unemployment after a fiscal expansion (W06a, M1_fiscal_u.txt: non-market sector share of the fall in unemployment; the draft says "most", to be checked
against W06a lines 36-39 before applying); the long-run exchange-rate response is calibrated (elasticity 0.40, set to restore internal balance, W06b).

---

## 1. Abstract (replaces the body of `\begin{abstract}...\end{abstract}` in main_rw.tex)

```latex
This paper documents AUSPAC, a quarterly semi-structural model of the Australian economy in the tradition of FRB/US, FR-BDF and
ECB-BASE.  Behaviour is described by long-run targets taken from theory and by gradual, forward-looking adjustment towards them, and
expectations can be formed from a small VAR or be consistent with the model.  Production is divided into five industries, which
changes how domestic policy is transmitted: mining investment does not respond to domestic interest rates, resource exports do not respond
to the exchange rate, much of the income from mining accrues to non-residents, and employment in the non-market sector absorbs part of a
fiscal expansion.  The model is offered for scenarios in which monetary and fiscal policy depart from a baseline projection.  A 100 basis point
rise in the cash rate for one quarter lowers GDP by about 0.35 per cent after two years and year-ended inflation by 0.13 to 0.20 percentage points
at its peak, depending on how expectations are formed, within the range reported for the Reserve Bank's models.  A permanent rise in commodity
prices illustrates the industry mechanism: output first falls as the exchange rate appreciates and later rises as mining capacity expands.  The
size of the exchange-rate response is calibrated and differs from comparable models, so we do not recommend the model for exchange-rate,
terms-of-trade or world-demand scenarios.  Four of the six adjustment speeds are calibrated, and forecast accuracy is mixed.
```
Notes: drops "about 4 per cent", "half a per cent" and "up to 0.3 per cent" from the abstract (they stay in Section 1 and Section 7); adds the
within-range clause (W01, citing mulqueeney2025transmission). "Four of the six" and "forecast accuracy is mixed" retained. Length about 190 words against
about 175; if the abstract must stay near 150, delete the "much of the income ... fiscal expansion" clause's last two items.
The keywords "commodity currency" and the JEL code F41/Q33 could stay (the model does contain the channel); suggest keeping Q33, dropping the keyword
"commodity currency" for "industry structure".

## 2. Introduction, paragraphs 1 and 2 (replace the first two paragraphs of Section 1)

```latex
Australia's economy differs from the economies for which most semi-structural policy models were built, and the differences change how
domestic policy is transmitted.  The mining industry produces a little over a tenth of output and more than half of exports with less than
2 per cent of the workforce (Figure~\ref{fig:rw_industry}).  It is capital intensive, its investment responds to commodity prices rather
than to the cash rate, its export volumes follow capacity that takes years to build, and most of its profits accrue to non-residents.  When
the Reserve Bank changes the cash rate, a large part of the export sector therefore neither borrows at that rate nor sells at a price that
depends on the exchange rate it moves.  Most household debt, by contrast, is variable-rate mortgage debt, so a change in the cash rate
reaches borrowers' cash flows within months, without their having to refinance \citep{ringo_inframarginal}.  On the fiscal side, the
non-market industries (public administration, education and health) are a large employer, so a rise in government demand raises employment
there first and lowers unemployment by more than the market sector's hiring alone would.  A model that treats production as a single sector
averages over these differences.
% contrib_history.csv, 2026Q2: mining 11.3% of the five industries' chain-volume value added; resource exports 54.2% of exports;
% mining employment 1.5% of employment.  Foreign ownership: au_phi_fo = 0.7 (model_facts).  Resource exports follow mining output: W02 'Industry structure'.
% Non-market employment and the fiscal fall in unemployment: W06a sec:rw_other_wages; evidence/referee_runs/M1_fiscal_u.txt.

This paper documents AUSPAC, a quarterly macroeconometric model of the Australian economy built around that structure.  AUSPAC belongs
to the family of semi-structural models that began with the Federal Reserve Board's FRB/US \citep{brayton2014frbus} and now includes the
Banque de France's FR-BDF \citep{lemoine2019frbdf,dubois2026frbdf} and the European Central Bank's ECB-BASE and ECB-MC
\citep{angelini2019ecbbase,angelini2025ecbmc}.  In these models economic theory determines where each variable is heading in the long
run, and the speed of adjustment is estimated where the data identify it.  Households and firms face polynomial adjustment costs (PAC) in the sense of
\citet{tinsley1993pac}, so that spending, hiring and price setting adjust gradually towards their long-run targets and depend on what
agents expect to happen.  Those expectations are an explicit part of the model.  They can be formed from a small vector autoregression
(VAR) that summarises how the economy has behaved in the past, or they can be consistent with the model's own solution.  We offer the model for
scenarios in which monetary and fiscal policy depart from a baseline projection.  The Australian economy's exposure to commodity prices and the
exchange rate is built into the model, but the size of its open-economy responses is not yet reliable enough to recommend it for questions about
them (Section~\ref{sec:conclusion_dd_fitness}).
```
Notes: paragraph 1 now opens on transmission, not on exports/exchange rate; the sentence that the dollar "moves closely with" commodity prices and the
"squeezes other trade-exposed industries" sentence are removed from the opening (they remain in Section 2 / 6b). The last two sentences of paragraph 2 are
the honest statement. The "non-market ... lowers unemployment by more than the market sector's hiring alone would" sentence must be checked against
W06a lines 34-40 (the cited run shows non-market employment accounting for more than the whole fall at impact and about three-quarters at the peak
quarter; apply only in that qualitative form, no numbers).

## 3. The paragraph on the three adaptations (replaces `\label{sec:intro_contributions}` paragraph; keep the label)

```latex
\label{sec:intro_contributions}
AUSPAC adapts this framework to Australia in three ways, summarised in Figure~\ref{fig:rw_schematic}.  The first, and the most important,
is that production is divided into five industries where the models it follows have a single sector.  Mining output is set by capacity,
which mining investment builds up over several years, and mining investment responds to commodity prices in Australian dollars and has no
direct link to domestic interest rates.  Output of the non-mining market sector, which is nearly three-fifths of the economy, is
determined by demand.  Non-market services follow public demand, the dwellings industry produces housing services from the housing stock,
and agriculture moves largely with the weather.  These choices matter chiefly for domestic policy: they determine which parts of output and
employment respond to the cash rate and to government spending, and how much of the income earned in mining stays in Australia.  The second
adaptation is the exchange rate.  The equilibrium real exchange rate is tied to the trend in commodity prices, and the exchange rate
fluctuates around that equilibrium with expected interest rate differentials and the commodity price cycle.  The third is the household
sector, where consumption depends on income and on a balance sheet of liquid assets net of mortgage debt, other financial assets and
housing.  The first and third adaptations carry the results we recommend for use.  The strength of the link between commodity prices and the
exchange rate is calibrated rather than estimated, and we regard it as work in progress (Section~\ref{sec:conclusion_dd_fitness}).
```
Notes: the old sentence "so that a lasting rise in the terms of trade produces a lasting appreciation" is kept in spirit by "tied to the trend in
commodity prices". If a sentence about the calibration reason is wanted: "The long-run response is set so that the model's long-run balance holds,
not estimated" (W06b: theta_pc restores internal balance; elasticity 0.40).

## 4. The paragraph introducing the two headline experiments (replaces "Two experiments illustrate ...")

```latex
Two experiments illustrate how the model behaves (Figure~\ref{fig:rw_headline}).  The first is the one for which we recommend the model.  The
cash rate is raised by 100 basis points for one quarter and then follows the policy rule, which responds to inflation and the unemployment
gap as in the Reserve Bank's MARTIN model \citep{cusbert2018martin}.  Because the rule is inertial, the cash rate is still about three-quarters
of a percentage point above baseline after a year.  GDP falls by about 0.35 per cent after two years.  At their peaks, the unemployment rate
rises by between 0.13 and 0.23 percentage points and year-ended inflation falls by between 0.13 and 0.20 percentage points, the larger figures
applying when expectations are consistent with the model.  These responses are within the range reported for the Reserve Bank's models
\citep{mulqueeney2025transmission}.  The second experiment shows the industry mechanism rather than a magnitude we would defend.  World
commodity prices, measured in US dollars, rise permanently by 10 per cent.  The real exchange rate appreciates at once, and GDP at first falls
as the appreciation reduces exports and diverts spending to imports.  It then rises as mining investment and capacity expand, and is about half a
per cent higher after two decades.  The initial fall is smaller, and the recovery faster, when households and firms anticipate the income to come.
The sequence is the point: the exchange rate moves first, the mining investment that follows the commodity price builds capacity later, and the
income gain is shared with foreign owners.  The long-run appreciation, a little over 2 per cent at once and 4 per cent in the end, is set by a
calibrated elasticity and is larger than the 1.0 to 1.5 per cent that comparable models report for this experiment, so the magnitudes should be
read as illustrative.
```
Notes: all numbers present in the current paragraph (2, 4, 0.35, 0.13 to 0.23, 0.13 to 0.20, about half a per cent, 1.0 to 1.5, three-quarters). The
"up to 0.3 per cent" initial fall is dropped from prose (still in the figure and Section 7); restore if the editor wants it.
Fig. rw_headline panel for the commodity shock could be re-captioned "Illustration of the mechanism (calibrated magnitudes)". The sentence "income gain
is shared with foreign owners" rests on au_phi_fo and the 70 per cent mining-surplus remittance (W02 line 57); confirm wording against W02 before applying.

## 5. The later paragraph on calibration in Section 1 (replace its second half; it currently repeats the caveat for the third time)

```latex
Much of the model is imposed or calibrated.  The long-run targets are imposed from theory.  Of the six adjustment speeds in the PAC
equations, two are estimated on Australian data, those of dwelling investment and non-mining business investment, and four are
calibrated, in most cases because the estimate is imprecise or the model behaves poorly with it.  The responses of the open economy are
the least settled part of the model: the long-run response of the exchange rate to commodity prices uses a calibrated elasticity of 0.40, below
the Reserve Bank's estimates of about 0.5 to 0.6, and the response of output to an exchange rate shock is larger than in MARTIN.  We treat these as
work in progress.  The model's forecasting record against simple benchmarks is mixed (Appendix~\ref{app:oos}).
Sections~\ref{sec:properties} and~\ref{sec:rw_conclusion} set these points out.
```
Notes: this is one of the places item 2 (one caveats place) will also touch; the sentence is kept as the single Section 1 mention and points to Section 8.

## 6. Opening of Section 8 "Four results stand out" (replaces the paragraph and the four results in W08_conclusion.tex before `\subsection{Uses and Limitations}`)

```latex
Four results stand out, and they are ordered by how far we rely on them.
The first is the size of monetary transmission.
A 100 basis point surprise rise in the policy rate lowers GDP by about 0.35 per cent after roughly two years and lowers year-ended
inflation by between 0.13 and 0.20 percentage points, depending on the regime (Table~\ref{tab:properties_dd_monetary}).
% class_table_report.txt:433 (eps_i gdp_pct -0.3400 Q9 / -0.3533 Q8 / -0.3612 Q10) and :462 (cpi_inflation_yy_pp -0.1331 / -0.2049 / -0.1442)
Both responses lie within the range reported by the European and Australian models compared in Section~\ref{sec:rw_prop_peer}.
The second is that the three expectation regimes give nearly the same GDP response to the policy rate.
They differ more in the labour market and in prices: in the model-consistent regime unemployment rises sooner and further and inflation
falls by more (Section~\ref{sec:rw_prop_regimes}).
The third is the role of the industry structure (Figure~\ref{fig:rw_industry}), which we regard as the model's main contribution.
Mining investment follows the Australian-dollar commodity price and resource exports follow mining output, so the exchange rate reaches
exports only through the non-resource part.
Exports therefore respond less to monetary policy and to the exchange rate than they do in comparable models.
Mining income accrues largely abroad, and employment in the non-market sector absorbs a large part of a fiscal expansion.
The fourth concerns commodity prices, and it is a result about sequence more than size.
After a permanent rise in commodity prices the exchange rate appreciates first, GDP dips, and GDP then rises as mining investment and capacity
build, while year-ended inflation falls and the policy rate eases as the appreciation passes through (Section~\ref{sec:rw_prop_irf}).
% class_table_report.txt:533 (gdp_pct +0.4785 Q96 / +0.4937 Q75 / +0.5182 Q90), :558 (cpi), :564 (policy rate)
The long-run appreciation, about 4 per cent for a 10 per cent rise, comes from a calibrated elasticity and is larger than in comparable models,
so we do not use the model to say how large the appreciation or the output gain would be (Section~\ref{sec:conclusion_dd_fitness}).
% class_table_report.txt:585 (eps_tot_perm real_exchange_rate_pct -3.9759 / -4.0092 / -3.9651)
```
Notes: reorders so the result the paper stands behind (industry structure) precedes the one it qualifies, and the commodity result carries its own
caveat in one sentence. The caveat then need not be repeated in 'Uses and Limitations', whose paragraph 'Responses outside the range of comparable
models' stays as the single full statement (with its 17-of-60 count). The "non-market sector absorbs a large part of a fiscal expansion" sentence
needs a reference to Section `sec:rw_other_wages`; add `(Section~\ref{sec:rw_other_wages})` if that label exists (it is cited in a W08 comment).

## 7. Wording to add to 'Responses outside the range of comparable models' (first sentence only; the rest unchanged)

Replace "The open-economy responses differ most from those of comparable models." with:
```latex
The open-economy responses, which are the part of the model that is still work in progress, differ most from those of comparable models.  The
reason is that the equilibrium exchange rate's response to commodity prices and the import and export responses to the exchange rate are calibrated
or carried over from the earlier version of the model rather than estimated on Australian data, and they have not been tuned to match published
ranges.
```
Flag: this "reason" sentence is stronger than the sources. W06b gives only the calibration of the commodity-price elasticity (0.40, set to restore
internal balance); the claim for import and export elasticities should be verified against W06b before use, otherwise cut to the exchange-rate half.
Note also that "carried over from the earlier version of the model" is the phrase item (the reader cannot evaluate) wants removed, so prefer
"calibrated".

## 8. Consistency checks for the applier
- Table 1 (tab:rw_uses): no change; now agrees with the abstract and Section 1.
- Section 1 'These properties determine what the model should be used for' paragraph: keep; its last sentence about the exchange rate already says "do not recommend".
- The Section 1 sentence on three regimes: "which matters most for announced policies and for permanent shocks such as the commodity price experiment above"
  still reads correctly.
- Labels kept: sec:intro_contributions. No label is added or removed. No `%` comment from the original is deleted; those quoted above move with their sentences.
- Style brief: no internal vocabulary, no new numbers, one caveat statement in the abstract, one in Section 1, one in Section 8 (the third is the full statement).
- Open check before applying: (a) the non-market employment claim (W06a lines 34-40, M1_fiscal_u.txt), (b) 70 per cent surplus remittance wording (W02 line 57),
  (c) the "reason" sentence in 7.
