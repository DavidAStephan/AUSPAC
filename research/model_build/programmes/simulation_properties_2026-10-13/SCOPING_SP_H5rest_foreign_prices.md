<!-- model-sha1: 6780f56a54b538fda0d0698442de2ae69da18e5c | repo-head: fc36b8ae | flags:  | written: 2026-10-20 -->
# SCOPING SP.H5-rest — the oil, fuel and foreign-manufactures prices and the nominal exchange rate on data (queue item 3, R291; audit H5 remainder)

Written 2026-10-20 while SPH3L1 runs; a read of the code and a Tier 0 sketch, not a prereg. Every claim cites file:line; measurements are marked.

## The four objects (all LAW histories today, no data)
| object | law (joint .mod) | history built at | reads it |
|---|---|---|---|
| AU_P_OIL_USD_L | `= (-1) + 100*AU_DPCOM + 100*ΔAU_PCOM_BAR` (no residual) | mining.m:251-260 (cumulated) | AU_P_OIL_AUD_L = oil + AU_E_L → the export-price law's short-run leg (au_b_sr_px); food star (au_food_omega 0, inert) |
| AU_P_FUEL_USD_L | `= (-1) + au_beta_fp*(100*AU_DPCOM + 100*ΔAU_PCOM_BAR) + res` (beta_fp 0.9253, archive: "fuel-import price pass-through of the commodity index (gate G4, t 6.1)") | mining.m:251-260 | fuelaud → the fuel import price law AU_PI_M_E (PARKED family, R282/R283) |
| AU_PCM_F_L | `= (-1) + au_beta_pcmf_us*(AU_PIBAR_US(-1) - piss_us)/100 + 100*au_beta_pcmf_com*AU_DPCOM(-1) + res` (archive: US trend inflation 1:1 imposed; commodity share 0.10 calibrated) | mining.m:251-260 | AU_PCM_AUD_L = PCM_F + AU_E_L → the non-fuel import price law (PARKED); the PPP leg of AU_E_L |
| AU_E_L | `= (-1) + ΔS_GAP + ΔS_BAR − λ_ppp*(PCM_AUD(-1) − PQ_NM_CYC(-1) − S_BAR(-1)) + res` | prices.m:446-457, "NO DATA … production's e_level is a MODEL-DETERMINED object" | AU_PCM_AUD_L, AU_P_OIL_AUD_L, the mining VA price law (AU_PI_Q_M), fuel AUD |

## Findings (measured 2026-10-20 on the record's dbase, 1995Q1..launch)
1. **The oil history double-counts the commodity price.** On history AU_PCOM_BAR = AU_PCOM_L (the "bar = level" convention, build_dbase.m:996), so
   100·ΔPCOM_BAR = 100·DPCOM and the oil law adds the commodity change TWICE: sd of Δoil 12.75 = 2 × 6.37 (the commodity's). Against REAL Brent (FRED
   POILBREUSDM over US CPI, the H5 real-price treatment): corr 0.45, sd 12.75 vs 14.54, drift +21.0 log points. **The double count is HISTORY-ONLY**
   (checked 2026-10-21 against the equations): in simulation AU_DPCOM is the commodity price's CYCLICAL growth (joint .mod:2300, the US/China gaps
   and an AR) and the convergence to the trend is a separate EC term in AU_PCOM_L (:2294), so a permanent shock enters oil ONCE (through ΔBAR) — the
   archive's own form (:2374-2376, :3085). On history build_dbase.m:997 sets AU_DPCOM = Δ AU_PCOM_L (the total change) and BAR = level, so the
   cumulation counts each change twice. The data overlay replaces exactly that history; no specification ruling is needed.
2. AU_E_L is a law history although the nominal TWI is in `data/abs_rba/rba_f11_exchange.csv`; with the real TWI (F15, landed SP.P6) and the data CPI, the
   PPP identity implies a data history for the foreign price too: PCM_F_data = log nominal TWI-rate convention + domestic price − real TWI (the
   trading-partner price the real TWI is built on).

## Candidate design (for the prereg; choices marked ⚖ need the principal or a default stated)
- oil = 100·log(Brent / US CPI) (FRED, foreign: allowed), res added; ⚖ the simulation double count (finding 1).
- fuel = the 6457 SITC-3 fuel import price (A$) in US$ at F11's A$/US$ rate, deflated by US CPI (real, as oil), res exists.
- e_level = the nominal TWI (F11), res_AU_E_L = data − law (exists, zero today).
- PCM_F = the trading-partner price implied by nominal TWI, the CPI and the real TWI (consistent with the PPP leg by construction), res exists.
- ⚠ The fuel and PCM_F levels drive the PARKED import-price laws; their histories change (the parked laws' own coefficients do not). SP.H2a-R found the
  import history's consumption-price launch channel was what failed W3e — measure in the screen, do not predict.
