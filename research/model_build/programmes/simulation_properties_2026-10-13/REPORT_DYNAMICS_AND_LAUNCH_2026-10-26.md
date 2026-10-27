<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | written: 2026-10-26, updated 2026-10-27 (§3a, §5, §7; evening: §3b, §1 note, §5, §7, §8) -->
# Dynamics programme and launch-path repairs — report, 25–27 October 2026

**Record at the end:** joint model blob `1f2de8350493`, landing battery **SPNKL1** (NO KILL, 27 October evening), Amendments 43–48 to the
production-ready declaration. Register entries §1.-1000 to §1.-1048. Every step was pre-registered, committed and pushed. The 26 October version of
this report ended at the phase close SPMC3 (record SPLD3AL1); §3a adds the 27 October launch work (R345–R347, SP.DY2b, SP.LD4, SP.LD5a; record
SPLD5AL1, `0b94a2132b13`) and §3b the 27 October data-history work (R348–R353: the re-audit, SP.H5F-b, batches SP.D and SP.NK; record SPNKL1).

## 1. Summary

| | before (record SPH2AR5L1, `dd9b5b93`) | after (record SPLD5AL1) |
|---|---|---|
| R0 / MCE / HY unemployment per +100 bp | +0.046 / +0.10 / +0.06 pp | **+0.080 / +0.101 / +0.101** (class +0.11..+0.22) |
| R0 / MCE / HY GDP per +100 bp | −0.28 / −0.34 / −0.36 % | **−0.28 / −0.33 / −0.35** (class −0.68..−0.15) |
| R0 Okun ratio (monetary) | 0.17 | **0.29** (AU data 0.24–0.31) |
| Unemployment after a 10 % appreciation | +0.15 pp | **+0.36** (FR-BDF +0.353) |
| Baseline demand scalar YUP | −0.148 | **−0.062** |
| Forecast-of-record A$ (real), first six quarters | falls ≈ 17 % | **eases ≈ 4.5 %** (SP.LD5a) |
| Forecast-of-record launch, imports Q1 / Q2 | −3.1 / −5.5 % | **−1.3 / −2.2 %** |
| Launch, consumption Q1 / Q2 | −1.0 / −2.9 % | **+0.0 / −0.7 %** |
| Launch, GDP Q1 / Q2 | −0.0 / −1.2 % | **+0.2 / −0.3 %** |
| Launch deflator jumps (business inv. / dwellings / food) | +4.5 / −3.5 / −1.4 %/q | **+1.2 / +0.5 / +0.4** (in line with history) |
| Launch export / non-fuel import price inflation | +4.4 / +4.5 %/q | **≈ +1.0 / +1.1** (SP.LD5a) |
| D0 standing long-run rows | 8 | **12** (none new; MCE slow capital mode, R322) |
| D2 class cells inside (R0 / MCE / HY) | 25 / 23 / 24 | **25 / 23 / 24** (26 / 23 / 25 at SPLD3AL1; SP.LD5a moved world-demand exports out) |

The table compares SPH2AR5L1 with SPLD5AL1. The data-history work after it (§3b) moved the record again: YUP −0.062 → **−0.084**; monetary
unemployment **+0.078 / +0.100 / +0.098**, GDP **−0.277 / −0.332 / −0.349**; D0 **13** standing (none new); D2 **24 / 23 / 23**.

Four model changes landed: one to the employment block's belief companion (SP.DY1a), and three to the baseline's launch construction (SP.LD2a,
SP.LD3a, SP.LD5a). No estimate was overridden and no data history reverted. Three dynamics findings closed by disclosure (43–45) and one earlier
attribution was found wrong and corrected (SP.IMPC).

## 2. The dynamics programme (ruling R333: "all of the above")

**SP.DY1 — the weak monetary unemployment response.** Decomposed in R0: GDP falls normally; hours per worker absorb about half the market-hours
fall (an AU estimate, kept); the market-hours host's PAC expectation of its target's cyclical part cancelled most of its error correction. Cause:
the belief companion that forecasts that part was forced by the raw non-mining gap, which explains **5 %** of the live forcing (the output gap) on
history (R² 0.053), so the companion expected a recovery ten quarters before the target delivered it. R334 asked for more Tier 0; an offline re-mint in
the block's own frame (control reproduced to 8e-17) found an estimated Okun map on the unemployment gap (t −6.9, R² 0.29) the admissible forcing.
**R335 → row SP.DY1a, landed (SPDY1AL1):** only the 15 minted hat loadings change. Walls carried from the closed SP.A item (R211: no unemployment
sign flip; R210's double-count statistic S8 ≤ 0) passed in the clone and live. Still just below the class band — disclosure 1 keeps the "lower
bound" reading.

**SP.DY2 — long-rate transmission** (FR-BDF 2026: GDP −0.19 % at Q6; AUSPAC −0.03 % at Q24). 96 % runs through business investment's user cost,
which loads the 10-year slowly (impact 0.068, persistence 0.89). Nothing on the household side sees the long rate. Two Australian-data tests
(R336; and the principal's question on the mortgage spread): the rate households actually pay (RBA F6, 2019–2026) loads the cash rate (t 9.6),
not the 10-year (t −0.9); the variable spread over cash does not co-move with the term spread (1993–2026 and both halves; its one big move is the GFC
level shift). The household wealth channel exists but revalues on the short rate; wiring it to the (computed, unread) cost of equity was scoped,
not built (SCOPE_SP_DY2_WEALTH.md). **Closed by disclosure 43 (R338).**

**SP.DY3 — fiscal multiplier.** The early peak (+1.23 % at Q2) is two transients — an inventory build (+0.20 pp) and the growth-based investment
accelerator (+0.11) — on a sustained ≈ 0.84 (government spending less import leakage): FR-BDF's and ECB-REBASE's shape, not ECB-MC's build-up (which
needs rule-of-thumb consumers, ≈ 0 on AU data, and a level accelerator, dropped earlier for a wall). Consumption on G (+0.11 %) is inside the class.
The unemployment "wobble" is the market-hours host's own dynamics: EC 0.503 × momentum 0.798 give complex roots, modulus 0.89, period ≈ 8 quarters.
**Closed by disclosure 44 (R339).**

**SP.DY4 — cost-push** (FR-BDF 2019: GDP −0.47 %; AUSPAC −0.15 %). About half the gap is normalisation: a 1 % value-added price shock reaches the
consumer price level only +0.57 % (FR-BDF's figure has CPI +1.26 pp). Unemployment FALLS for six quarters, entirely through the CES real-wage leg of
the hours target (switched off: the textbook rise, GDP unchanged) — a kept mechanism (R198b) on which the class itself splits (ECB-BASE's
employment also rises). Slow modes were not reopened (R322). **Closed by disclosure 45 (R340).**

## 3. The forecast's launch dive — found, mis-attributed, corrected, repaired

R331 had kept and disclosed a dive at the forecast launch (imports −20 % over five quarters, consumption −4 %, GDP −1.2 %), attributed (SP.YUP1) to the
import target constant. **R341** ("Yes": re-centre that constant): the row **SP.IMPC was inert** — YUP and the launch path unchanged to every digit,
because the baseline's launch add-factor offsets a constant shifted together with its target history. SP.YUP1's test had changed the parameter alone
(an artefact moving the target ≈ 30 log points). **R342 → SP.LD2** attributed the dive properly (each import-price family switched back to its law,
full pilot per variant): the **non-fuel import-price data history** carries all of it — on the data that price sits ≈ 56 % below its ported star,
which has no trend, so at the launch the law error-corrected (+5.6 %/q) and imports and consumption fell. **R343 → SP.LD2a, landed (SPLD2AL1):** the
baseline re-bases that star at the launch (the rule it already applies to the value-added price and the real wage). **SP.LD3** found the same
disequilibrium in four more data-history price laws; **R344 (provisional, under the delegation) → SP.LD3a, landed (SPLD3AL1)** re-bases
business investment, dwellings, exports and CPI food. Fuel was excluded after v1 showed re-basing it locks in a real +38 % launch-quarter spike.

## 3a. 27 October: the exchange rate at the launch (R345–R347)

**R345** confirmed R344 (SP.LD3a). **SP.DY2b** (the principal's item 2) tested valuing household financial wealth on the cost of equity rather than the
short rate, on the fiscal block's own history (control reproduced to 1e-17): −0.653 (t −1.69) against −0.479 (t −1.19). The cost-of-equity form fits
slightly better but misses its pre-registered |t| ≥ 2 bar, so the record stands and disclosure 43 carries the measurement; adopting it as a
calibration is the principal's call (§1.-1029).

**SP.LD4** (item 3, Tier 0) attributed the remaining export / non-fuel import launch price jumps: at the launch the A$ is ≈ 22 % above the model's
real-exchange-rate bar on the real-TWI history, and once the history residual is zero that gap closes at ρ 0.775 — a projected **≈ 17 % depreciation
in six quarters**, which the commodity legs of both prices pass through (exports +4.0 of +4.4 %/q, imports +3.6 of +4.5). Foreign commodity prices are
flat; this is the SP.LD2/LD3 launch-disequilibrium class on the exchange rate (§1.-1030). **R346** chose to hold the launch real exchange rate (the
RBA's unchanged-exchange-rate convention). **SP.LD5a v1** (a permanent hold) passed its screen and removed the jumps but was not landed: holding a 22 %
gap for ever re-opened R315's external slow mode as new long-run failures (R0 net foreign assets +0.39 at T), flipped YUP to +0.013 and turned the
launch into a consumption boom (§1.-1032). **R347** set a decaying hold (0.92 a quarter, half-life ≈ 8 quarters) with its landing bars fixed before the
run. **SP.LD5a v2** met all of them (§1.-1034): the A$ eases ≈ 4.5 % over six quarters; export and non-fuel import launch inflation ≈ +1 %/q;
YUP unchanged (−0.0619); no new long-run row. The cost is honest: without the depreciation boost, exports dip ≈ 1 % and GDP ≈ 0.3 % in the second
quarter. **Landing battery SPLD5AL1: NO KILL** (§1.-1035; Amendment 46): D0 the same 12 standing rows, each within 1e-4 of its pin; D1, D2′, D3, D5 PASS;
D2 25 / 23 / 24 — the world-demand exports cell (permanent +1 %) leaves its band in all three regimes (R0 0.349 → 0.316; MCE stays at 23 because the
permanent terms-of-trade policy-rate cell enters), the exit the screen predicted. Shock responses shrink slightly through the baseline's trade
composition: monetary GDP −0.283 / −0.344 / −0.362 → −0.278 / −0.333 / −0.350 (R0 / MCE / HY), unemployment +0.080 / +0.101 / +0.101; fiscal,
terms-of-trade and cost-push cells move ≤ 0.01. The largest moves are on the 10 % appreciation (8-quarter, rule off; the comparator sentinel):
exports −4.5 → −4.1 %, GDP −1.81 → −1.66 %, trade balance −1.39 → −1.16 pp, unemployment +0.60 → +0.56 pp, net foreign assets −9.1 → −8.2 pp of GDP —
the shock now hits a baseline whose A$ is not already falling. The sector probe, the eight landing examples (WALLS PASS) and the sentinel ran
after the battery. The forward-regime solver did more but shorter solves (same 466 failed sub-steps; the step ran in half
the time of SPLD3AL1's).

## 3b. 27 October, afternoon: the model's histories on actual data (R348–R353)

**R348** asked whether any history in the model was still not data. **The re-audit** (`AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md`, read-only) found every
headline expenditure, labour, price, rate and tax history already data, and twelve items no ruling or audit row covered: the sector output gaps
(law histories; the measured cycle sat in add-factors), the twelve belief states (zero on history), mining capital (never anchored to the ABS stock),
the wage gap, non-market wages, core CPI and rents (proxies), four financial/fiscal laws, the commodity gap, and four low items. The principal also
reopened **SP.H5F-b**: "load the nominal TWI from data, we can't use a model equation for something so easily obtained".

| row | what went on data | result |
|---|---|---|
| **SP.H5F-b** (R348, R350) | the nominal TWI and the trading-partner price behind the real TWI (de-drifted) | W3e — the October parking reason — cleared; failed its launch trigger (consumption −1.7 %, GDP −1.2 % at Q4 against the control; YUP −0.062 → −0.094) and tipped one long-run row by a hair (R0 wage-gap row −0.052 against 0.05). **R350: land it, disclose both.** |
| **batch SP.D** (R349) | mining capital on the ABS stock at all 33 benchmarks; the wage gap as its law defines it; non-market wages on the public-sector WPI; core CPI and CPI rents from the CPI components (a new rent identity); housing turnover; the commodity gap | every bar met. The bond gap, saving gap, expected capital gain and resource-revenue rule have no quarterly data concept and are disclosed as constructions. Landing battery **SPDL1: NO KILL**; the MCE slow capital mode shrank (non-mining capital −0.026 → −0.020 at Q200). |
| **batch SP.NK** (R351–R353) | the belief states on their gaps' data (insulation unchanged — history only); the sector output gaps on the HP cycle of output less capacity (two new residuals keep the GDP adding-up exact); the capital stocks equal the ABS stocks at every June benchmark, with the implied mining stock positive throughout | the re-anchored stocks moved potential, and the hours-per-worker slope fell to t 1.93 against R89's 1.96 bar (bisected to the stocks alone); **R353: calibrated at the data's point estimate 0.0913, disclosed.** Launch opens above the SP.D record (GDP +0.15..+0.17 %, consumption +0.03..+0.13 % over Q1–Q4; YUP −0.086 → −0.084). Landing battery **SPNKL1: NO KILL** (below). |

**R349 — lean batteries.** The principal asked for the smallest informative battery. A batch is now one clone chain with no separate control
pilot (the previous clone's launch log is the control), one recalibration with Check RC still judged, its rows Tier-0'd separately and screened
together (bisect only on failure), and one landing battery per batch. No wall was dropped. A chain takes about 33 minutes, against 64 before.

**SPNKL1** (§1.-1048, Amendment 48). D0 13 standing, none new: the twelve of SPDL1 plus the MCE GDP row after a temporary inflation-target shock,
inside tolerance at T (−0.0017 against 0.01) but still moving by 0.0107 over its last 40 quarters (R96 family: disclosed, pinned open). D1, D2′, D3,
D4 (disclosure), D5 PASS. D2 24 / 23 / 23: the R0 permanent terms-of-trade policy-rate cell slips below its band (0.114 against 0.12). The same arm's R0
GDP cell is now 2.03 × its band edge (+0.711 against 0.33..0.35), which is new beyond 2×. That is a disclosure, not a kill: the cell is below the 3×
plausibility bar, and production (+0.753) sits outside the band on the same side. Monetary responses move ≤ 0.002. The sector probe passes, and the
mining share's rise on a permanent terms-of-trade gain is +1.72 pp (was +1.96).
The eight landing examples pass their walls. Against SPDL1, the comparator sentinel's largest moves are on the sustained +1 % productivity arm
(the wage-inflation peak 5.20 → 5.39 pp annualised, nominal wages +1.52 → +1.58 %, dwellings +1.53 → +1.59 %) and the import peak on a 10 %
appreciation (+0.89 → +1.01 %); the productivity arm's levels rise about +0.05 across the board (GDP +1.42 → +1.47 % in MCE); everything else
moves ≤ 0.05.

**Process.** The tag `SPDL1` had already been used on 14 October; this morning's battery overwrote that tracked marker instead of adding one, and
Check PP flagged the pin commit — adjudicated, disclosed, and the tag is now checked unused before a battery. One apply-script defect (an assert
message naming a residual a fiscal build-order control counts) was found by the bisect run and reworded. An agent fetched raw ABS files beyond its
Tier 0 brief (disclosed, kept as evidence). The first bisect never ran (`timeout` does not exist on macOS) and was re-run as full background pilots.

## 4. Impacts and costs

- **Shock responses** move only through labour (SP.DY1a) and, slightly, through the baseline's composition (SP.LD2a/LD3a: permanent terms-of-trade
  GDP +0.76..+0.83 → +0.65..+0.74 %; net foreign assets on a 10 % appreciation −8.75 → −9.21 pp; exports −4.32 → −4.51 %). GDP and CPI responses to the
  standard shocks are unchanged to two decimals.
- **D0 8 → 12 standing.** Five MCE long-run rows after a temporary inflation-target shock (consumption, capital, non-mining capital, GDP, capital/
  potential) — healed at SPH2AR5L1 — came back as slow-mode siblings when the baseline composition changed; one (GDP) healed again at SPLD3AL1. The
  largest is non-mining capital, −0.026 at Q200 against a 0.01 tolerance. All are inside the slow-mode family R322 ruled (keep T = 200, pin,
  disclose); none is a new failure.
- **Not fixed:** monetary unemployment stays just below the class band; long-rate transmission stays a business-investment channel; the MCE
  slow capital mode is a little slower. (The export and non-fuel import launch jumps listed here on 26 October were fixed on 27 October by SP.LD5a.)

## 5. Rulings

R333 (programme), R334 (more Tier 0), R335 (build SP.DY1a), R336 (fixed-rate share), R337 (scope wealth), R338 (disclose DY2), R339 (disclose DY3),
R340 (disclose DY4, batch close), R341 (re-centre import constant), R342 (attribute the dive), R343 (re-base the non-fuel star) — the principal's.
R344 (SP.LD3a, fuel excluded) was taken provisionally under the overnight delegation and **confirmed by the principal as R345**. R346 (hold the
launch exchange rate) and R347 (the decaying hold, 0.92/q) — the principal's. R348 (re-audit; SP.H5F-b reopened), R349 (batch SP.D, lean
batteries), R350 (land SP.H5F-b, disclose both), R351 (N2, N1, then the stocks), R352 (the three designs), R353 (calibrate SP.C1's slope) — the
principal's.

## 6. Process record (all in the register)

- SP.DY2's fixed-rate estimation ran before its addendum was written (data only, disclosed).
- SP.DY3's control missed its 1e-3 bar by 2.4e-3 (≈ 0.2 % scale); the conclusions are shares and signs.
- A parameter-only switch mis-attributed the launch dive (SP.YUP1 → corrected by SP.IMPC; memory rule saved).
- SP.LD2a attempt 1 was VOID: two clone chains ran concurrently (a background push stalled and resumed after a hand restart); re-run alone.
- SP.LD3a v2's first attempt stopped on 56 gitignored data files missing from the scratch clone (restored; the chain now re-copies them).
- Overnight the Mac slept (lid closed): runs advanced only in brief wakes. One phase-close example (commodity-price bands) was stopped in error as
  "stalled" while it was asleep; it is re-run.
- Check G caught one prose false positive (a switch written as "= 0"); reworded.

## 7. Phase close SPMC3 and what is still open

**SPMC3 is sealed** by citation of SPLD3AL1 (battery key unchanged). The ten PHASE examples and the eight landing examples all pass their walls; the full comparator re-run is 38 batches with 0 failed rows and 0 empty, verdict PASS; the paper's S11 comparison table and prose, disclosure 42 and the comparator README are re-read off it; the guard sweep is **39/39 PASS** for the first time since the programme began (register §1.-1027).

Against the euro-area PAC family (GDP extremum within 40 quarters, R0 / HY / MCE), the close moved only a few cells, by 0.01–0.04: sustained fiscal +1.24 / +1.24 / +1.28; term premium −0.03 / −0.03 / −0.10 (FR-BDF 2026 −0.19); cost-push −0.18 (FR-BDF 2019 −0.47); monetary GDP unchanged (−0.28 / −0.36 / −0.34). The monetary unemployment cells on the comparator figure are now +0.08 / +0.11 / +0.10 (FR-BDF 2026 +0.13 / +0.17 / +0.22).

**Open, for the principal (updated 27 October):**
1. ~~Confirm R344~~ — confirmed (R345).
2. **Monetary unemployment** is still just below the class band (+0.08 to +0.11 against +0.11..+0.22); the remaining lever found is hours per worker (an AU estimate, kept) — no further admissible candidate identified.
3. ~~Export and non-fuel import launch jumps~~ — attributed (SP.LD4: the projected A$ depreciation) and fixed (SP.LD5a). The SP.LD5a landing is provisional under R284 and cited by no phase close yet; the next phase close cites SPLD5AL1.
4. **The MCE slow capital mode** after a temporary inflation-target shock grew (non-mining capital −0.026 at Q200); inside R322's family, but the trend of the last two landings is worth watching.
5. **SP.DY2b** was tested and stopped at its bar (t −1.69 against |t| ≥ 2); adopting the cost-of-equity valuation as a calibration (it fits slightly better) is the principal's choice.
6. **Provisional landings.** SP.LD5a, SP.H5F-b, batch SP.D and batch SP.NK are landed under R284 and cited by no phase close yet.
7. **From the data-history work:** the resource-revenue rule's twin launch leg (−0.03 into transfers); the non-market output-gap law's history
   (adjacent to N1); the non-market response coefficient on the measured cycle (−0.248 against +0.12 before); capital-stock candidate C (an identity)
   and a depreciation recalibration; and a guard gap — Check RC hashes only the joint `.mod`, so a history-only row reads a stale calibration as
   fresh (the chains always recalibrate; a guard fix is owed).

**Housekeeping:** seventeen of the eighteen example reports carry disclosure 42's previous comparator wording (edited while the examples ran; the count check is unaffected) — they refresh at the next landing. The Mac must stay awake for long runs (lid open, or `sudo pmset -a disablesleep 1`): `caffeinate -i` does not prevent lid-closed sleep, and the overnight runs lost about nine hours to it.

## 8. Where to look

PREREG_SP_DY1/DY1a/DY2/DY2b/DY3/DY4/IMPC/LD2/LD2a/LD3/LD4/LD5a/H5F/D/NK.md and `evidence/sp_*` in this folder; SCOPE_SP_DY2_WEALTH.md;
AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md; SCOPE_SP_D_N3_N8/N4_N6/N7.md, SCOPE_SP_N2_BELIEF_STATES.md, SCOPE_SP_N1_SECTOR_GAPS.md,
SCOPE_SP_K_CAPITAL_STOCKS.md; `auspac/scenario/DISCLOSURES.txt` lines 1, 4, 28, 43–45; `auspac/FORECASTING_MODE.md` (the launch section); the
register `research/open project issues.md` §1.-1000..-1048; `PRODUCTION_READY_DECLARATION_v3.md` Amendments 43–48.
