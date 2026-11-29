<!-- model-sha1: 1545608db3a9274c2e52474e8f61d981f8c2f802 | repo-head: e4561e0 | flags:  | written: 2026-11-28 -->
# How the Australian models set the long-run real exchange rate: the RBA small model, Kulish and Rees, TRYM, the Murphy model and AUS-M

2026-11-28. A companion to `CLOSURE_REPORT.md` (FR-BDF, ECB-BASE, ECB-(RE)BASE) and `ECB_BASE_VS_AUSPAC_EQUATIONS.md`. Written after
rulings R490 and R491 (register §1.-1215 and §1.-1216) so that what was read on 2026-11-28 is not lost.

**Sources read** (text extracted with `pdftotext`; page and equation numbers are the papers' own). The PDFs are in `references/`, which
git ignores, so the URLs are the durable pointer:

| Short name | Paper | Local copy | URL |
|---|---|---|---|
| RBA 2000 | Beechey, Bharucha, Cagliarini, Gruen and Thompson, *A Small Model of the Australian Macroeconomy*, RDP 2000-05 | `references/RBA_rdp2000-05_small_model.pdf` | https://www.rba.gov.au/publications/rdp/2000/pdf/rdp2000-05.pdf |
| RBA 2005 | Stone, Wheatley and Wilkinson, *A Small Model of the Australian Macroeconomy: An Update*, RDP 2005-11 | `references/RBA_rdp2005-11_small_model_update.pdf` | https://www.rba.gov.au/publications/rdp/2005/pdf/rdp2005-11.pdf |
| KR 2015 | Kulish and Rees, *Unprecedented Changes in the Terms of Trade*, RDP 2015-11 | `references/RBA_rdp2015-11_kulish_rees_terms_of_trade.pdf` | https://www.rba.gov.au/publications/rdp/2015/pdf/rdp2015-11.pdf |
| RDP 9608 | RBA RDP 9608, section 2 "The macroeconomic model approach" (on TRYM and the Murphy model) | `references/RBA_rdp9608_trym_murphy_exchange_rate.pdf` | https://www.rba.gov.au/publications/rdp/1996/pdf/rdp9608.pdf |
| DHT 2014 | Downes, Hanslow and Tulip, *The Effect of the Mining Boom on the Australian Economy*, RDP 2014-08 (AUS-M) | `references/RBA_rdp2014-08_ausm_mining_boom.pdf` | https://www.rba.gov.au/publications/rdp/2014/pdf/rdp2014-08.pdf |

**Not found, not read:** the TRYM documentation itself (ABS cat. 1364.0.00.001, 1997, 168 pages: a sales listing with no PDF,
https://www.abs.gov.au/ausstats/abs@.nsf/ProductsbyReleaseDate/3EB4A0639E758CB8CA2570B3007586F6); any "how to run TRYM" manual; Powell
and Murphy, *Inside a Modern Macroeconomic Model* (Springer, 1997); Murphy (1992), "The Steady State Properties of a Macroeconometric
Model"; Douglas, Thompson and Downes (1997), which DHT 2014 cites for AUS-M's exchange-rate calibration. DHT 2014 says full AUS-M
documentation "has not yet been published" and is available on request from Outlook Economics. Everything below on TRYM, the Murphy model
and AUS-M is therefore from the two RBA papers' descriptions, not from the models' own documentation.

Claims are tagged [stated] (the paper says it) or [inferred] (my reading). AUSPAC values are from `python3 auspac/aux/model_facts.py` on
joint 1545608db3a9 and from the programme XN evidence named beside them.

## 1. The short version

1. **TRYM, the Murphy model and AUS-M do not write a long-run level into the exchange-rate equation. They solve for it.** A steady-state
   version of the model, with the dynamics removed, is solved for the real exchange rate that gives internal and external balance. The
   dynamic model then runs uncovered interest parity back from that value. [stated, RDP 9608 section 2.1; DHT 2014 section 2]
2. **The RBA small model writes the long-run level in as an estimated relation** (terms of trade and the real interest differential)
   and needs nothing else, because its output gap is stationary by construction. [stated, RBA 2005 sections 2.1, 2.2, 3.2]
3. **Kulish and Rees treat a permanent commodity-price change as a change of steady state**, compute the new balanced growth path from
   the model, and solve the transition to it. [stated, KR 2015 sections 2 and 4]
4. **AUSPAC has no steady-state model**, so it has been supplying the long-run level by coefficients (0.40 on commodity prices) and by an
   in-model integral. The programme's long-run solver (`xn_solve`, unemployment-gap target) is a steady-state solve done by long simulation.
5. **None of these models poses a permanent demand residual to its exchange rate.** TRYM and AUS-M can pose a permanent change in a
   policy setting or an exogenous, and the steady-state model answers it. That is the well-posed version of the experiment (R491).

## 2. TRYM and the Murphy model (RDP 9608, section 2)

- The exchange rate and the long bond yield equations "reflect orthodox theoretical considerations; they are not estimated behavioural
  equations". [stated]
- "Each of the macro models employs a concept of the equilibrium real exchange rate. This is defined as that rate which achieves
  macroeconomic (that is, simultaneous internal and external) balance; it is calculated by a calibration of the steady-state version of the
  model prior to any dynamic simulation." [stated]
- "In TRYM, for example, adjustment back to the equilibrium rate, following any shock, is assumed to be complete within 40 quarters."
  [stated] The principal's recollection (2026-11-28) is that the steady-state model is re-solved for the real TWI forty quarters ahead and
  the dynamic model is solved with that value as given.
- "After tying down the long-run real equilibrium exchange rate, current and future changes in the real exchange rate are determined by an
  uncovered interest parity condition -- if foreign long (10-year) interest rates are above domestic rates, the current value of the
  exchange rate must be below its equilibrium value. In the long run, the interest differential collapses (either to zero or,
  alternatively, to some constant risk premium)." [stated]
- **Internal balance** is "the underlying level of potential output which is consistent with the NAIRU". **External balance** is "a stable
  ratio of foreign liabilities to GDP (typically stabilised at around 45 per cent, a little higher than the current level)". [stated]
- A terms-of-trade shock "impacts upon the current exchange rate to the extent that it moves the equilibrium exchange rate in the long run;
  the equilibrium exchange rate moves to offset income effects on the current account and restore external balance". [stated]
- Expectations in the financial sector are model-consistent. Equilibrium inflation comes from the steady-state model and a nominal target
  (money growth in TRYM, nominal income in later Murphy versions). In TRYM expected inflation is the average over ten years implied by the
  gap between the current price level and the equilibrium price level at t+40. [stated]
- The paper cites Bayoumi, Clark, Symansky and Taylor (1994): equilibrium rates computed this way varied by 10 to 30 per cent across
  reasonable assumptions, so the concept is best used for large misalignments. [stated]

## 3. AUS-M (DHT 2014)

- AUS-M was developed from TRYM and its macroeconomic properties are "very similar". [stated, Appendix A]
- "Each equation also has a long-run representation, and these are combined to form a steady-state version of the model that is simulated
  to provide forward values for expectation variables." [stated, section 2]
- "The model forecasts converge on a steady state growth path that essentially stems from a small scale CGE growth model." [stated,
  Appendix A]
- "In AUS-M the exchange rate is assumed to gradually move to a level that reconciles the trade balance with the savings and investment
  decisions of households, business and government. This means it increases with the terms of trade, and expected rates of appreciation
  match interest differentials. These effects are calibrated to be consistent with common views, available research and the long-run
  equilibrium implicit in the model." [stated, section 4.2]
- "The long-run elasticity of the exchange rate with respect to the terms of trade ... is 0.8 in AUS-M", against 0.9 in MMRF and 0.6 in
  RBA 2005. [stated, section 4.2]
- The paper estimates the real exchange rate 44 per cent higher in 2013 than without the mining boom. [stated]

## 4. The RBA small model (RBA 2000, RBA 2005)

- **The equation** is an unrestricted error correction, estimated by OLS, deliberately chosen over uncovered interest parity with rational
  expectations (which RBA 2000 notes the Murphy and TRYM models use). [stated, RBA 2000 section 3.2]

| | RBA 2000 (1985Q1 to 1999Q3) | RBA 2005 (1985Q1 to 2005Q1) |
|---|---|---|
| Correction speed per quarter | 0.484 | 0.324 |
| Long-run terms-of-trade elasticity | 0.977 (s.e. 0.136) | 0.629 |
| Long-run semi-elasticity to the real rate differential | about 1.2 | about 1.8 |
| Short-run term | change in the terms of trade, 1.29 | change in commodity prices, 0.607 |
| Other | none | a dummy for 1999 to 2003; lagged change in US share prices |

- Net foreign liabilities were tested in RBA 2000 and dropped as insignificant. [stated]
- RBA 2000 found commodity prices fit worse than the terms of trade in the long-run relation; RBA 2005 uses the goods terms of trade in the
  long run and commodity prices in the short run. [stated]
- RBA 2005 needed a dummy for a four-year divergence and suggests turning the equation off for forecasts until the relation "has indeed
  reasserted itself". [stated, footnote 13]
- **Why it needs no closure term.** RBA 2000's output equation is an error correction on US output; RBA 2005 replaces it with an output-gap
  equation, AR coefficient 0.846, with potential growth exogenous at 3.25 per cent a year and a fixed neutral real rate of 3 per cent. "The
  core autoregressive structure of the output gap equation ... ensures that in steady state the output gap must equal zero." The real
  exchange rate enters the output gap in changes only. After an output shock "the real exchange rate is unaffected". [stated]
- There are no demand components and no external accounts, so a permanent demand shift cannot be posed. [inferred from the equation list]

## 5. Kulish and Rees (KR 2015)

- A small open economy DSGE with three sectors and sector-specific productivity trends, estimated on Australian data 1993Q1 to 2013Q4.
- Commodity prices are stationary around a long-run level: `log k(t) = (1 - rho) log kbar + rho log k(t-1) + u(t)`. A permanent change is a
  one-off shift of `kbar`, which "gives rise to a transition towards a new balanced growth path". [stated, section 2.2]
- The break date and size are estimated with the other parameters, using the Kulish and Pagan (2012) likelihood for forward-looking models
  under structural change. [stated, section 4.2]
- **Estimates:** the long-run level rose 42 per cent in mid 2003 (range 30 to 50); single-equation estimates give about 100 per cent
  because they ignore the general-equilibrium responses of other observables. [stated]
- **Consequences** (Table 4): the real exchange rate appreciates permanently by about 31 per cent, an elasticity of about 0.77
  (`ln 1.31 / ln 1.42`, my arithmetic); the commodity share of exports goes from 35 to 52 per cent; growth rates and inflation are the
  same on both paths. [stated, except the elasticity]
- **Permanent against temporary:** after a permanent rise the exchange rate appreciates on impact by about half the long-run commodity
  change, after a temporary one by about 5 per cent of it; inflation falls about 2 pp briefly after a permanent rise (import prices) and
  rises mildly after a temporary one; the trade balance goes into deficit in the transition because consumption and investment rise by
  more than current income. [stated, section 3]
- **External balance is written in:** steady-state net foreign assets over GDP are set to zero and a debt-elastic risk premium (0.001)
  returns them there. [stated, Table 1]

## 6. Long-run elasticities of the real exchange rate, collected

| Source | Elasticity | To what |
|---|---|---|
| RBA 2000 | 0.98 | terms of trade (goods and services) |
| RBA 2005 | 0.63 | goods terms of trade |
| AUS-M (DHT 2014) | 0.8 | terms of trade |
| MMRF (DHT 2014, Table B1) | 0.9 | terms of trade |
| KR 2015 | about 0.77 | long-run commodity price level |
| AUSPAC as landed (LGL1) | 0.40 | real US$ commodity price trend: `au_theta_rer_com` 0.214 plus `au_pcib_theta` 0.185552 |
| AUSPAC panel regression (XE1) | 0.39 to 0.42 | real US$ commodity price, 1993Q1 to 2026Q2, levels and dynamic OLS |

Commodity prices move more than the terms of trade, so 0.40 on commodity prices may correspond to 0.6 to 0.8 on the terms of trade.
[inferred: AUSPAC's panel carries no terms-of-trade series and the conversion was not computed]

## 7. What this means for AUSPAC

- **The three ways of supplying the long-run level are substitutes:** a coefficient per driver (the RBA small model; AUSPAC's 0.40), an
  in-model integral (EMMA and AUS-M's gradual adjustment; AUSPAC's `AU_SEI_L`), or a pre-solved terminal value (TRYM, the Murphy model,
  Kulish and Rees).
- **The pre-solved terminal value is the anchor "option 1" lacked.** ECB-(RE)BASE's forward nominal parity failed wall W3e's horizon
  witness in three variants (programme XN, `evidence/XF1_*`, `XF2_*`, `XF3_*`) because nothing pinned the level. A terminal real exchange
  rate from a long-run solve is that pin. NOT TESTED.
- **AUSPAC already has a long-run solver:** `research/model_build/programmes/export_level_nfa_2026-11-27/tools/xn_solve.m` with
  `SL_TARGET=ugap` finds the long-run shift of the equilibrium rate at which the unemployment gap returns to zero at Q1000 in R0. It was
  built for rows AB and UF's calibration.
- **TRYM's definition has two parts and AUSPAC's solver uses one.** Internal balance and a stable foreign-liabilities ratio. With one
  instrument both hold only because consumption (through wealth) and the fiscal rule adjust as well. AUSPAC has both channels (`au_c_nfa`,
  the fiscal rule of FR-BDF's form).
- **Open questions before any build:** whether R0's long run equals the forward regimes' long run on the same shock; how the terminal value
  enters `pf_solve_auspac`'s terminal handling; whether the horizon witness then reads invariant; the cost of a two-pass scenario flow.
- **Step 2's candidates** (register §1.-1216; `evidence/XR5.txt`, `XS6a` to `XS6d`) settle the backward-regime equation either way.
