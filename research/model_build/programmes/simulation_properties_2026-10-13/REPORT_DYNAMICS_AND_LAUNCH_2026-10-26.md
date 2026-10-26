<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | written: 2026-10-26, updated 2026-10-27 (§3a, §5, §7) -->
# Dynamics programme and launch-path repairs — report, 25–27 October 2026

**Record at the end:** joint model blob `0b94a2132b13`, landing battery **SPLD5AL1** (NO KILL, 27 October), Amendments 43–46 to the production-ready
declaration. Register entries §1.-1000 to §1.-1035. Every step was pre-registered, committed and pushed. The 26 October version of this report ended
at the phase close SPMC3 (record SPLD3AL1); §3a and the updated §5 and §7 add the 27 October work (R345–R347, SP.DY2b, SP.LD4, SP.LD5a).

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
launch exchange rate) and R347 (the decaying hold, 0.92/q) — the principal's.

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

**Housekeeping:** seventeen of the eighteen example reports carry disclosure 42's previous comparator wording (edited while the examples ran; the count check is unaffected) — they refresh at the next landing. The Mac must stay awake for long runs (lid open, or `sudo pmset -a disablesleep 1`): `caffeinate -i` does not prevent lid-closed sleep, and the overnight runs lost about nine hours to it.

## 8. Where to look

PREREG_SP_DY1/DY1a/DY2/DY2b/DY3/DY4/IMPC/LD2/LD2a/LD3/LD4/LD5a.md and `evidence/sp_*` in this folder; SCOPE_SP_DY2_WEALTH.md;
`auspac/scenario/DISCLOSURES.txt` lines 1, 4, 28, 43–45; `auspac/FORECASTING_MODE.md` (the launch section); the register
`research/open project issues.md` §1.-1000..-1035; `PRODUCTION_READY_DECLARATION_v3.md` Amendments 43–46.
