<!-- written 2026-10-07 by the DB4.4 reading agent; every number is a pointer to the cited page or report line -->
<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 16c0272 | flags:  | written: 2026-10-07 -->

# DB4.4 — Australian monetary / exchange-rate / terms-of-trade evidence against the AUSPAC class table

Scope. Part A reads three RBA documents in `references/` and one peer model's equation listing; Part B copies the published
AUSPAC class table and its band file; Part C sets them side by side. **Nothing here is computed**: every AUSPAC cell is copied
from `auspac/probes/class_table_report.txt` (run stamp 2026-10-07 21:50:51, tag L48P) with its quarter stamp as printed, and
every Australian number is `[stated]` (printed in the text) or `[read]` (read off a figure axis, ±1 gridline) with page cited.
Page convention: RBA Bulletin pages are the printed 9–20 (PDF 1–12); the two RDPs cite the **printed** page with the PDF page in
parentheses. Repo convention (§1.-732): the two de-named peers are "a peer Australian model" / "the Treasury-family model".
Bands are **warnings, not blockers** (CLAUDE.md ruling 2026-08-18): OUTSIDE obliges a re-check and a disclosure, never a retune.

## Part A — the Australian evidence

### A1. RBA Bulletin, April 2025, "Monetary Policy Transmission through the Lens of the RBA's Models" (`RBA_mon_transmission.pdf`)
Shock: +100 bp cash rate for one quarter, then each model's own policy rule (Graph 1–7 footnotes, pp.11–14) `[stated]`.
- Peak timing and range across the suite: "the peak impact of policy occurs after around one to two years ... the peak effect
  range from ¼ to 1 per cent for GDP, and ⅛ to ½ percentage points for inflation" (p.11) `[stated]`.
- GDP, Graph 1 p.11 `[read]`: MARTIN trough ≈ −0.45 % at Q3–4, back near 0 by Q12; DINGO trough ≈ −0.5…−0.6 % at Q6–7,
  still ≈ −0.35 % at Q20; Murphy ≈ −0.2 % Q4–8; Beckers (2020) SVAR ≈ −1.0 % at Q3. Graph 4 p.13 (MARTIN contributions)
  `[read]`: trough ≈ −0.45 % at Q3; Graph 5 p.13 (DINGO) `[read]`: trough ≈ −0.5 % at Q6–7.
- Inflation (year-ended, trimmed mean for MARTIN/DINGO/Beckers), Graph 2 p.11 `[read]`: MARTIN ≈ −0.10 ppt at Q6–8;
  DINGO ≈ −0.15 ppt at Q4; Murphy ≈ −0.17 ppt at Q6; Beckers ≈ −0.5 ppt at Q5. Graph 7 p.14 (underlying, contributions)
  `[read]`: MARTIN ≈ −0.10 ppt at Q6–7; DINGO ≈ −0.16 ppt at Q4.
- Cash-rate path, Graph 3 p.11 `[read]`: MARTIN falls below baseline to ≈ −30 bp by Q6–7 (the text, p.12, says MARTIN's small
  inflation effect "largely reflects the fact that MARTIN predicts the cash rate would fall more quickly and even drop below
  its original level" `[stated]`); DINGO decays monotonically, ≈ 0 by Q16–20.
- Exchange-rate channel: "At the peak of the GDP response, the exchange rate channel accounts for around one-quarter to
  two-thirds of the GDP response in DINGO and MARTIN, and around one-third to two-thirds of the response of inflation"
  (p.14) `[stated]`; "net trade explains most of the decline in GDP over the first year ... in MARTIN"; imports RISE in MARTIN
  and FALL in DINGO (p.12) `[stated]`.
- Consumption: MARTIN cash-flow channel "decreases by about 0.15 per cent" (p.15) `[stated]`; La Cava, Hughson and Kaplan
  (2016): +100 bp for one year → 0.1–0.2 % fall in aggregate household expenditure (p.15) `[stated]`. Asset-price and
  savings/investment channels ≈ one-quarter of MARTIN's peak GDP response; housing price + dwelling investment "a little less
  than one-quarter" (p.15) `[stated]`.
- NOT in this document: any exchange-rate magnitude (% AUD per 100 bp), any unemployment response, any ToT shock. `[stated-absent]`

### A2. Rees, Smith and Hall (2015), RDP 2015-07, "A Multi-sector Model of the Australian Economy" (`rba-dsge.pdf`; = "RSH")
- Monetary shock scaled so the median cash-rate response is 100 bp on impact (§4.1 p.24 / PDF 32) `[stated]`. "Output follows a
  hump-shaped pattern, decreasing by 0.6 per cent at its trough, before returning to steady state after five years. The
  response of consumption is around half as large as the response of GDP, while the contraction in investment is much larger.
  The nominal and real exchange rates both appreciate ... Import volumes also contract ... export volumes ... increase on impact,
  before decreasing below their baseline level after 10 quarters" (p.24) `[stated]`; "peak contraction in activity occurring
  after one year" (p.26 / PDF 34) `[stated]`.
- Figure 2 p.25 (PDF 33) `[read]`: GDP −0.6 % at Q3–4; consumption ≈ −0.3 % at Q4; investment ≈ −3 % at Q3–4; inflation
  (quarterly, ppt) ≈ −0.2 ppt at Q0–1; cash rate +1.0 ppt decaying to ≈ 0 by Q10; real exchange rate ≈ +1.2 % APPRECIATION
  on impact (RSH convention: positive = appreciation), ≈ +0.2 % by Q10; exports +0.4 % impact → −0.3 % by Q20; imports ≈ −0.7 %
  at Q3.
- Exchange-rate (risk-premium) shock: "an initial 10 per cent appreciation of the nominal exchange rate" (§4.2 p.27 / PDF 35);
  "Aggregate output contracts by around 0.3 per cent over the first two quarters, before returning to its steady state over the
  subsequent two years"; consumption and investment both INCREASE, hump peaking after six to eight quarters; the cash rate is
  lowered; the appreciation "lowers annualised inflation by 0.4 per cent on impact" (p.27) `[stated]`. Fn 12: one s.d. =
  3.4 % appreciation `[stated]`. Figure 4 p.28 (PDF 36) `[read]`: GDP −0.3 % at Q1–2; consumption ≈ +0.3 % at Q6; investment
  ≈ +1.7 % at Q6; cash rate ≈ −0.28 ppt at Q4–5; real exchange rate ≈ +8 % impact, ≈ 0 by Q15; exports ≈ −2.5 % at Q2–3;
  imports ≈ +1.2 % at Q5.
- Resource-price shock: "a temporary 10 per cent increase in resource prices (in foreign currency terms)" (§4.3 p.30 / PDF 38;
  fn 14: one s.d. = 5.7 %) `[stated]`. "The increase in resource prices causes a 1.5 per cent appreciation of the real exchange
  rate ... after five years it remains 1 per cent above its steady-state value"; "Investment ... peaking after six quarters";
  "The peak in consumption ... is not reached even after five years"; "a temporary increase in resource prices has almost no
  effect on CPI inflation" (p.31 / PDF 39) `[stated]`. Figure 6 p.30 `[read]`: GDP ≈ +0.33 % at Q2–3, ≈ 0 by Q20; consumption
  rising to ≈ +0.24 % at Q20; investment ≈ +0.37 % at Q6; inflation ≈ +0.01…0.02 ppt; cash rate ≈ +0.12 ppt at Q4–5; real
  exchange rate +1.5 % → +1.0 %; exports ≈ +1.6 % at Q2; imports ≈ +0.9 % by Q15–20. Figure 7 p.32 (PDF 40) `[read]`: resource
  investment ≈ +7 % at Q5; non-resource tradeable investment ≈ −2.5 % at Q6.
- Scenario, resource prices −10 % for three years (§5.1 p.37 / PDF 45) `[stated]`: the nominal exchange rate "initially
  depreciates by around 1.5 per cent ... reaching around 2.5 per cent below its initial level after three years"; output is
  "around 0.1 per cent higher" with the endogenous depreciation than without; exports 0.5 % lower after one year without it.
  Figure 8 p.36 (PDF 44) `[read]`: GDP ≈ −0.38 % (endogenous FX) / −0.45 % (constant FX) at Q3; inflation ≈ −0.03 / −0.12 ppt;
  cash rate ≈ −0.17 / −0.29 ppt at Q11.
- Resource-price pass-through to domestic resource prices: P_z,t = (S_t P*_z,t)^½ (P_z,t−1)^½, "half of any change in overseas
  resource prices feeds into domestic resource prices in the quarter ... around 95 per cent flows through within the first
  year" (p.10 / PDF 18) `[stated]`. No import-price-to-CPI pass-through elasticity is printed. `[stated-absent]`
- Unemployment: the model has no unemployment variable (p.53 lists "involuntary unemployment" as future work). `[stated-absent]`

### A3. Gibbs, Hambur and Nodari (2018), RDP 2018-04, "DSGE Reno" (`dsge-aus.pdf`; RSH + a housing sector)
- Monetary, +100 bp: "GDP decreases by around 0.4 per cent at its peak, which occurs five quarters after the shock ... more
  persistent in our model than in RSH" (§4.1 p.27 / PDF 33) `[stated]`; "housing investment ... declines by around 2.5 per cent,
  similar to Lawson and Rees (2008)"; imported-goods prices decline "substantially on impact ... due to the exchange rate
  appreciation" (p.28 / PDF 34) `[stated]`. Figure 9 p.28 `[read]`: GDP −0.4 % at Q5 (RSH variant ≈ −0.4 % at Q3–4, faster
  return); annualised inflation ≈ −0.3 ppt at Q1–2 (RSH ≈ −0.25 ppt), ≈ 0 by Q15. Figure 10 p.29 (PDF 35) `[read]`: housing
  investment ≈ −2.5 % at Q5–6; other sectoral investment ≈ −1 % at Q6–8. Figure 11 p.29 `[read]`: imports inflation ≈ −0.63 ppt
  on impact, tradeable ≈ −0.35, non-tradeable ≈ −0.25 at Q2. SVAR check (p.32 / PDF 38): total investment growth −4 ppt,
  housing VA growth −0.6 ppt `[stated]`.
- Commodity-price shock, +10 %: "real GDP increases to be around 0.35 per cent above its baseline level. The increase is similar
  to that predicted by the RSH model. The response of inflation, though, is larger in our model, at least initially, but
  quickly decays to near zero"; "resource investment around 3 per cent above baseline" at three years; "In the housing sector,
  investment falls moderately. This contraction reflects a mild increase in the cash rate" (App. B p.45 / PDF 51) `[stated]`.
  Figure B1 p.45 `[read]`: GDP +0.35 % at Q2–3; annualised inflation ≈ +0.15…0.2 ppt at Q2 (RSH ≈ +0.08), ≈ 0 by Q10. Figure B2
  p.46 (PDF 52) `[read]`: resource VA ≈ +1.6 % at Q3; housing investment ≈ −1.5 % at Q8–10. Figure B3 p.47 `[read]`: imports
  inflation ≈ −0.3 ppt on impact ("the appreciation in the nominal exchange rate", p.46 `[stated]`). No exchange-rate magnitude
  is printed for this shock. `[stated-absent]`
- Exchange-rate shock, 10 % nominal appreciation (App. C p.48 / PDF 54) `[stated]`: GDP decline "slightly larger and more
  persistent" than RSH, driven by net exports; inflation decline slightly larger than RSH; the cash rate is lowered and housing
  investment peaks "at around 3 per cent". Figure C1 p.48 `[read]`: GDP ≈ −0.6 % (with housing) / −0.5 % (RSH) at Q2, ≈ 0 by
  Q10; annualised inflation ≈ −0.8 / −0.65 ppt on impact, ≈ 0 by Q8. Figure C2 p.49 (PDF 55) `[read]`: resource VA ≈ −1.4 % at
  Q3; housing investment ≈ +3 % at Q7.
- Pass-through: import marginal cost = S_t P*_f,t / P_t with quadratic price-adjustment costs (eq. 11, p.10 / PDF 16); resource
  pass-through eq. (15) is RSH's half/half form. No numeric pass-through elasticity printed. No unemployment variable. `[stated-absent]`

### A4. A peer Australian model (`references/ausm/`, the equation-listing `.txt`, lines 2938–2951)
Equation F1, the real TWI: `retwi = retwix(+40)*exp{ a1retwi*[10*log((rigl-(fie-fiex)-wrigl-riskp)/100+1)] + a2retwi*{[log(wpxag)-log(wpmgs)-…] − [40-quarter-ahead]} + a3retwi*{[log(wpxmin)-log(wpmgs)-…] − [40-quarter-ahead]} + a4retwi*[…] + uretwi }`
— the real exchange rate loads on the gap between current and 10-year-ahead agricultural (`a2retwi`) and mining (`a3retwi`)
commodity prices relative to world import prices, i.e. a terms-of-trade elasticity in two parts `[stated]`. **The coefficient
values are not printed** in the equation listing, the database listing or the 8-page overview PDF, and **no monetary IRF is
printed** in any of the three files `[stated-absent]`. The repo's own band file carries, from the D audit, a second peer's "+0.5 %
per 1 % ToT" exchange-rate coefficient (`class_bands.txt`, eps_tot_perm/real_exchange_rate_pct source column) `[read]`.

## Part B — the AUSPAC side, copied from `auspac/probes/class_table_report.txt` (L48P, 2026-10-07 21:50:51)
Columns: band (`class_bands.txt` v3) | R0 | PF(MCE) | HY, each "peak @quarter" as printed, verdict as printed. PF/HY cells are
differences from their own no-shock path (R9-P). `cpi_inflation_yy_pp` is year-ended; RER negative = appreciation.

| eps_i (100 bp, 1 q) | band | R0 | PF (MCE) | HY |
|---|---|---|---|---|
| gdp_pct | −0.68..−0.147 | −0.5444 @Q9 INSIDE | −0.4480 @Q7 INSIDE | −0.6693 @Q8 INSIDE |
| consumption_pct | −0.3..−0.12 | −0.6542 @Q10 OUTSIDE | −0.4158 @Q11 OUTSIDE | −0.7080 @Q12 OUTSIDE |
| business_investment_pct | −3.3..−0.67 | −2.1544 @Q11 INSIDE | −1.8126 @Q8 INSIDE | −3.0241 @Q9 INSIDE |
| dwelling_investment_pct | −2.5..−0.64 | −1.0361 @Q7 INSIDE | −0.6403 @Q5 INSIDE | −1.0882 @Q6 INSIDE |
| exports_pct | −0.95..−0.16 | −0.1711 @Q9 INSIDE | −0.2830 @Q7 INSIDE | −0.2171 @Q6 INSIDE |
| imports_pct | −1.52..−0.25 | −0.8238 @Q10 INSIDE | −0.6095 @Q8 INSIDE | −1.0180 @Q10 INSIDE |
| unemployment_rate_pp | 0.11..0.22 | +0.2939 @Q10 OUTSIDE | +0.1345 @Q5 INSIDE | +0.3637 @Q11 OUTSIDE |
| cpi_inflation_yy_pp | −0.157..−0.054 (RBA row −0.25..−0.10) | −0.1660 @Q7 OUTSIDE | −0.1589 @Q7 OUTSIDE | −0.1926 @Q8 OUTSIDE |
| policy_rate_ann_pp | (no band) | +1.0000 @Q1 | +1.0000 @Q1 | +1.0000 @Q1 |
| real_exchange_rate_pct | −2.4..−0.4 | −0.6027 @Q8 INSIDE | −0.8205 @Q7 INSIDE | −0.7346 @Q7 INSIDE |
| i10y_ann_pp | 0.108..0.275 (AU row 0.20..0.40) | +0.2062 @Q2 INSIDE | +0.3936 @Q1 OUTSIDE | +0.3364 @Q1 OUTSIDE |

| eps_s (10 % appreciation) | band | R0 | PF (MCE) | HY |
|---|---|---|---|---|
| gdp_pct | −1.42..−0.3 | −1.2462 @Q4 INSIDE | −1.1105 @Q4 INSIDE | −1.2259 @Q4 INSIDE |
| consumption_pct | −0.9..0.3 SPLIT | −0.4252 @Q6 INSIDE | +0.1664 @Q17 INSIDE | −0.4159 @Q6 INSIDE |
| business_investment_pct | −2.6..1.7 SPLIT | +1.6972 @Q6 INSIDE | −1.3148 @Q5 INSIDE | +1.7694 @Q13 OUTSIDE |
| dwelling_investment_pct | −0.65..3 SPLIT | −1.3263 @Q4 OUTSIDE | +0.8676 @Q9 INSIDE | −1.3131 @Q4 OUTSIDE |
| exports_pct | −3.55..−2.25 | −3.0924 @Q4 INSIDE | −3.0710 @Q3 INSIDE | −3.0664 @Q3 INSIDE |
| imports_pct | −2.05..1.2 SPLIT | +0.5042 @Q14 INSIDE | +0.3823 @Q11 INSIDE | +0.5000 @Q15 INSIDE |
| unemployment_rate_pp | 0.353 (point, n=1) | −0.6074 @Q6 OUTSIDE (LEAD +0.1880 @Q2) | +0.4265 @Q4 OUTSIDE | −0.6090 @Q16 OUTSIDE (LEAD +0.1868 @Q2) |
| cpi_inflation_yy_pp | −0.8..−0.386 | −0.8666 @Q3 OUTSIDE | −0.8514 @Q4 OUTSIDE | −0.8522 @Q4 OUTSIDE |
| policy_rate_ann_pp | −0.28..0 | −0.3295 @Q12 OUTSIDE | −0.2507 @Q6 INSIDE | −0.3133 @Q11 OUTSIDE |
| real_exchange_rate_pct | (no band) | −9.9999 @Q1 | −9.9679 @Q1 | −9.9487 @Q1 |

| eps_tot_perm (+10 % commodity prices, PERMANENT) | band | R0 | PF (MCE) | HY |
|---|---|---|---|---|
| gdp_pct | 0.33..0.35 (temporary comparators) | +0.6392 @Q200 OUTSIDE (LEAD +0.1636 @Q28) | +0.6208 @Q160 BOUNDARY OUTSIDE | +0.4242 @Q138 OUTSIDE (LEAD +0.1078 @Q7) |
| consumption_pct | 0.24..NA | +0.6016 @Q91 INSIDE | +0.6415 @Q15 INSIDE | +0.5961 @Q15 INSIDE |
| business_investment_pct | 0.37..3 | +2.0542 @Q55 INSIDE | +1.7953 @Q43 INSIDE | +1.6456 @Q34 INSIDE |
| dwelling_investment_pct | (#SIGN AGREE−, DINGO) | −0.1421 @Q8 | −0.1280 @Q8 | −0.1371 @Q8 |
| exports_pct | (no band) | +2.2609 @Q200 | +2.1625 @Q160 BOUNDARY | +2.1473 @Q160 BOUNDARY |
| imports_pct | (no band) | +1.8021 @Q114 | +1.8244 @Q160 BOUNDARY | +1.6415 @Q57 |
| unemployment_rate_pp | (#NOBAND) | −0.0917 @Q11 | −0.0699 @Q160 BOUNDARY | −0.0781 @Q160 BOUNDARY |
| cpi_inflation_yy_pp | 0.01..0.1 | +0.1062 @Q2 OUTSIDE | +0.1138 @Q2 OUTSIDE | +0.1057 @Q2 OUTSIDE |
| policy_rate_ann_pp | 0.12..NA | +0.2078 @Q200 INSIDE | +0.1548 @Q160 BOUNDARY INSIDE | +0.1716 @Q160 BOUNDARY INSIDE |
| real_exchange_rate_pct | −1.5..−1 | −2.1435 @Q200 OUTSIDE (LEAD −1.7402 @Q1) | −2.3168 @Q108 OUTSIDE | −2.3381 @Q118 OUTSIDE |

Band sources, as `class_bands.txt` prints them: eps_i gdp = FR-BDF/ECB/MARTIN −0.45/DINGO −0.40..−0.50/RSH −0.60; eps_i cpi
= FR-BDF/MARTIN −0.105/ECB/DINGO −0.157, and the RBA row "year-ended CPI per +100 bp" −0.25..−0.10 from CLAUDE.md; eps_s = RSH,
DINGO, FR-BDF, ECB-MC; eps_tot_perm = RSH and DINGO "TEMPORARY shocks vs AUSPAC's PERMANENT one (weak comparator, disclosed)".
Every OUTSIDE cell above except eps_s/unemployment (R0, HY: "⛔ OPPOSED", AUSPAC-OWN), eps_s/business_investment (HY: AUSPAC-OWN)
and eps_i/i10y (PF: "SPLIT UNKNOWN") is marked INHERITED from the frozen reference in the report.

## Part C — side by side (Australian sources with cite | AUSPAC R0 / MCE / HY). Bands are warnings, not blockers.

### C1. +100 bp cash rate for one quarter
| object | MARTIN (Bulletin Apr-2025) | DINGO (Bulletin Apr-2025) | RSH (RDP 2015-07) | Reno (RDP 2018-04) | AUSPAC R0 / MCE / HY |
|---|---|---|---|---|---|
| GDP, % | ≈ −0.45 @Q3–4 (Gr.1/4 p.11/13 read) | ≈ −0.5…−0.6 @Q6–7 (Gr.1/5 read) | −0.6 @Q3–4 (p.24 stated; Fig 2) | −0.4 @Q5 (p.27 stated) | −0.5444 @Q9 / −0.4480 @Q7 / −0.6693 @Q8 |
| consumption, % | ≈ −0.15 (p.15 stated, cash-flow leg) | n.p. | ≈ −0.3 @Q4 ("half of GDP", p.24; Fig 2 read) | n.p. | −0.6542 @Q10 / −0.4158 @Q11 / −0.7080 @Q12 |
| unemployment, pp | n.p. | n.p. | no variable | no variable | +0.2939 @Q10 / +0.1345 @Q5 / +0.3637 @Q11 |
| CPI inflation y/y, ppt | ≈ −0.10 @Q6–8 (Gr.2/7 read) | ≈ −0.15 @Q4 (Gr.2/7 read) | ≈ −0.2 q-ly @Q0–1 (Fig 2 read) | ≈ −0.3 ann. @Q1–2 (Fig 9 read) | −0.1660 @Q7 / −0.1589 @Q7 / −0.1926 @Q8 |
| business inv., % | n.p. (share only, Gr.4) | n.p. | total inv. ≈ −3 @Q3–4 (Fig 2 read) | non-housing ≈ −1 @Q6–8 (Fig 10 read) | −2.1544 @Q11 / −1.8126 @Q8 / −3.0241 @Q9 |
| dwelling inv., % | n.p. ("stands out", p.15) | n.p. | n.p. | ≈ −2.5 @Q5–6 (p.28 stated) | −1.0361 @Q7 / −0.6403 @Q5 / −1.0882 @Q6 |
| exports, % | net trade = most of yr-1 fall (p.12) | n.p. | +0.4 impact → −0.3 @Q20 (Fig 2 read) | n.p. | −0.1711 @Q9 / −0.2830 @Q7 / −0.2171 @Q6 |
| cash rate path | < 0 by Q6–7, ≈ −30 bp (Gr.3 read) | ≈ 0 by Q16–20 (Gr.3 read) | ≈ 0 by Q10 (Fig 2 read) | n.p. | +1.0000 @Q1 then rule |
| AUD / RER, % | magnitude n.p.; ¼–⅔ of GDP effect (p.14) | same | ≈ +1.2 appreciation impact (Fig 2 read) | n.p. | −0.6027 @Q8 / −0.8205 @Q7 / −0.7346 @Q7 (− = appr.) |

### C2. +10 % terms of trade / commodity prices (RSH and Reno are TEMPORARY shocks; AUSPAC's is PERMANENT)
| object | RSH (RDP 2015-07) | Reno (RDP 2018-04) | peer model (A4) | AUSPAC R0 / MCE / HY |
|---|---|---|---|---|
| GDP, % | ≈ +0.33 @Q2–3 (Fig 6 read), ≈ 0 by Q20 | +0.35 @Q2–3 (p.45 stated) | n.p. | +0.6392 @Q200 / +0.6208 @Q160 / +0.4242 @Q138 (LEAD +0.16 @Q28 / +0.16 @Q26 / +0.11 @Q7) |
| consumption, % | ≈ +0.24 @Q20, still rising (p.31; Fig 6) | n.p. | n.p. | +0.6016 @Q91 / +0.6415 @Q15 / +0.5961 @Q15 |
| business inv., % | total ≈ +0.37 @Q6; resource ≈ +7 @Q5 (Figs 6–7) | resource ≈ +3 @Q12 (p.45 stated) | n.p. | +2.0542 @Q55 / +1.7953 @Q43 / +1.6456 @Q34 |
| dwelling inv., % | n.p. | falls "moderately", ≈ −1.5 @Q8–10 (p.45; Fig B2) | n.p. | −0.1421 @Q8 / −0.1280 @Q8 / −0.1371 @Q8 |
| CPI inflation, ppt | "almost no effect" ≈ +0.01 (p.31 stated) | ≈ +0.15…0.2 ann. @Q2, ≈ 0 by Q10 (Fig B1) | n.p. | +0.1062 @Q2 / +0.1138 @Q2 / +0.1057 @Q2 (y/y) |
| cash rate, ppt | ≈ +0.12 @Q4–5 (Fig 6 read) | "mild increase" (p.45 stated) | n.p. | +0.2078 @Q200 / +0.1548 @Q160 / +0.1716 @Q160 |
| AUD / RER, % | +1.5 appreciation, +1.0 at 5 y (p.31 stated) | magnitude n.p. | form only; coefficients n.p. | −2.1435 @Q200 / −2.3168 @Q108 / −2.3381 @Q118 (LEAD −1.74 @Q1, all) |
| exports, % | ≈ +1.6 @Q2 (Fig 6 read) | n.p. | n.p. | +2.2609 @Q200 / +2.1625 @Q160 / +2.1473 @Q160 |
| unemployment, pp | no variable | no variable | n.p. | −0.0917 @Q11 / −0.0699 @Q160 / −0.0781 @Q160 |

### C3. 10 % nominal appreciation
| object | RSH (RDP 2015-07) | Reno (RDP 2018-04) | AUSPAC R0 / MCE / HY |
|---|---|---|---|
| GDP, % | −0.3 over first two quarters (p.27 stated) | ≈ −0.6 @Q2 (Fig C1 read; RSH variant ≈ −0.5) | −1.2462 @Q4 / −1.1105 @Q4 / −1.2259 @Q4 |
| consumption, % | RISES, ≈ +0.3 @Q6 (p.27; Fig 4 read) | n.p. | −0.4252 @Q6 / +0.1664 @Q17 / −0.4159 @Q6 |
| business inv., % | RISES, ≈ +1.7 @Q6 (Fig 4 read) | non-housing "broadly unchanged" (p.48) | +1.6972 @Q6 / −1.3148 @Q5 / +1.7694 @Q13 |
| dwelling inv., % | n.p. | ≈ +3 @Q7 (p.48 stated) | −1.3263 @Q4 / +0.8676 @Q9 / −1.3131 @Q4 |
| CPI inflation, ppt | −0.4 ann. on impact (p.27 stated) | ≈ −0.8 ann. on impact (Fig C1 read) | −0.8666 @Q3 / −0.8514 @Q4 / −0.8522 @Q4 (y/y) |
| cash rate, ppt | ≈ −0.28 @Q4–5 (Fig 4 read) | lowered, magnitude n.p. (p.48) | −0.3295 @Q12 / −0.2507 @Q6 / −0.3133 @Q11 |
| exports / imports, % | ≈ −2.5 @Q2–3 / ≈ +1.2 @Q5 (Fig 4 read) | n.p. | −3.0924 @Q4 / −3.0710 @Q3 / −3.0664 @Q3 ; imports +0.5042 @Q14 / +0.3823 @Q11 / +0.5000 @Q15 |
| unemployment, pp | no variable | no variable | −0.6074 @Q6 / +0.4265 @Q4 / −0.6090 @Q16 |

### Reading (five lines; every band is a warning, not a blocker — OUTSIDE obliges a disclosure, not a retune)
1. **Monetary, GDP and inflation sit inside the Australian range.** AUSPAC's GDP trough (−0.45…−0.67 %) lies between MARTIN (≈ −0.45) and RSH (−0.6), within the Bulletin's ¼–1 % suite range, and peaks at Q7–9, inside the "one to two years" the RBA states; year-ended CPI (−0.16…−0.19 ppt) is deeper than MARTIN (≈ −0.10) and DINGO (≈ −0.15) but inside the Bulletin's ⅛–½ ppt range and the RBA comparator row −0.25..−0.10; it sits just outside the class band −0.157..−0.054 (INHERITED). The RER appreciation (−0.60…−0.82 %) is below RSH's ≈ +1.2 % but inside the class band.
2. **Monetary, consumption and unemployment are the AUSPAC-side excesses.** Consumption (−0.42…−0.71 %) is 2–4× RSH's ≈ −0.3 and MARTIN's cash-flow ≈ −0.15, and about equal to GDP rather than half of it (RSH p.24); unemployment (+0.29/+0.36 pp in R0/HY) exceeds the FR-BDF band's 0.22, with no Australian source publishing an unemployment IRF to check it against. Both are marked INHERITED from the frozen reference.
3. **Terms of trade: AUSPAC is a permanent shock scored against temporary comparators.** Its impact-quarter numbers are the comparable ones: RER −1.74 % @Q1 against RSH's stated +1.5 % appreciation (the peer model's commodity-price loading is unprinted), inflation +0.10…0.11 ppt y/y against Reno's ≈ +0.15–0.2 (RSH ≈ 0), cash rate rising as in both; the long-run levels (GDP +0.42…+0.64, RER −2.1…−2.3 at Q100–200) have no Australian counterpart at all, and the GDP band's OUTSIDE is the permanent/temporary mismatch the band file itself discloses. Dwelling investment falls, as Reno's does.
4. **Appreciation: AUSPAC's trade legs match, its demand legs disagree in R0/HY.** Exports (−3.1 %) and GDP (−1.1…−1.25 %) are larger than RSH's −0.3 and Reno's ≈ −0.6 but inside the class band; y/y inflation (−0.85…−0.87 ppt) is at Reno's ≈ −0.8 and just outside the band's −0.8 edge. RSH has consumption and investment RISING after an appreciation; AUSPAC's R0/HY consumption falls (−0.42) while MCE rises (+0.17), and R0/HY dwelling investment falls (−1.3) against Reno's +3 %; unemployment flips sign (LEAD +0.19 pp @Q2, then −0.61 pp), the one cell the report marks OPPOSED and AUSPAC-OWN.
5. **What the Australian sources cannot adjudicate.** No RBA document in `references/` prints an exchange-rate magnitude for the monetary shock (only the channel's share, ¼–⅔), an unemployment response to any shock, a ToT-to-AUD elasticity other than RSH's 1.5 %/10 %, or a numeric import-price pass-through; the peer model's listing gives the exchange-rate equation's form and not its coefficients. On those legs the class bands rest on FR-BDF/ECB only and should be read as such.
