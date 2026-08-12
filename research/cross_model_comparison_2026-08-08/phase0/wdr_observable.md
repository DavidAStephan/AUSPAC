<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->
<!-- Phase 0 deliverable for trade F1/F2 of ../trade_external.md. Series builder + raw pulls in this directory. -->

# Candidate `ln_wdr` observable — export-weighted partner import volumes ("demand addressed to Australia")

**Status: BUILT.** 141 quarters, **1991Q1–2026Q1**, written to `phase0/wdr_series.csv`
by `phase0/build_wdr_series.py` (pure Python, no MATLAB, raw pulls cached in
`phase0/raw/`). Nothing in `data/` or the estimation panel was touched; the model was
not edited. This is a Phase-0 candidate series, **not** wired to anything.

## 1. What was built (F1) and how F2 is folded in

Hubrich–Karlsson construction, as in FR-BDF `wdr` (wp736 p.71 fn.50) and ECB-BASE
`wdex` (wp2315 eq. 28):

```
dln_wdr_obs_t = Σ_j  w̃_{j,t} · dlog(M_{j,t})
```

- `M_{j,t}` = partner *j*'s real import volume, quarterly (FRED; foreign-data policy
  allows FRED for all foreign series). Two fallback legs documented in §3.
- `w_{j,t}` = AU **goods-export share** of partner *j*, 3-year trailing average of
  annual shares ending in calendar year *t*−1 (lagged so commodity-price swings in
  export values never enter the weight contemporaneously).
- `w̃` = renormalised at each *t* over the legs with data at *t*.

**F2 (market-share trend) is inside the series by construction** [stated]: the
weights move with AU's actual partner rotation (Japan 47% → 16%, China 3.5% → ~46%
of the covered set, §4), so the "demand addressed to Australia" trend already embeds
the extensive-margin rotation toward fast-growing importers. Mapping this series to
`ln_wdr` + `eps_wdr` as a measurement therefore requires **no share regressor in
`ln_x_eq` and no new trending state** — `beta_x = 1` (au_pac.mod:1320 [stated]) can
stand, and the FR-BDF one-trending-regressor BGP discipline is respected. What this
construction does *not* capture is FR-BDF's β2 non-price-competitiveness effect
(competitor crowd-out *within* each partner's import basket); that residual, if any,
stays in `eps_x` [inferred].

## 2. Exact sources (mechanical re-pull)

All pulls are plain `curl` GETs, cached in `phase0/raw/`; delete that folder to
re-pull. Verified reachable and parsed on 2026-08-08 [stated].

**Partner activity legs — FRED `https://fred.stlouisfed.org/graph/fredgraph.csv?id=<ID>`:**

| partner | FRED ID | what it is | span used |
|---|---|---|---|
| China | `XTIMVA01CNQ667S` + `IR` | goods imports, USD value, NSA, deflated by US import price index (IR, monthly→q mean), dlog, quarter-dummy SA | 1992Q2–2026Q1 |
| Japan | `NAEXKP07JPQ657S` | imports G+S, vol, %q/q SA (OECD QNA) | 1994Q2–2026Q1 |
| Korea | `NAEXKP07KRQ657S` | same | 1960Q2–2026Q1 |
| USA | `IMPGSC1` | real imports G+S, chained, SA level → dlog | 1947–2026Q1 |
| India | `NAEXKP07INQ657S` | imports G+S, vol, %q/q SA | 2004Q3–2026Q1 |
| NZ | `NAEXKP07NZQ657S` | same | 1988Q2–2026Q1 |
| UK | `NAEXKP07GBQ657S` | same | 1955Q2–2026Q1 |
| Germany | `NAEXKP07DEQ657S` | same | 1970Q2–2026Q1 |
| Indonesia | `NAEXKP07IDQ657S` | same | 1990Q2–2026Q1 |

**Weights:**

- 1988–2015: World Bank **WITS** SDMX, AU total goods exports by partner, USD:
  `https://wits.worldbank.org/API/V1/SDMX/V21/rest/data/DF_WITS_TradeStats_Trade/A.AUS.<P>.Total.XPRT-TRD-VL/?startperiod=1988&endperiod=2015&detail=dataonly`,
  `<P>` ∈ {CHN JPN KOR USA IND NZL GBR DEU IDN} [stated].
- 2016–2026: **ABS Data API** (keyless SDMX), monthly merchandise exports AUD:
  `https://data.api.abs.gov.au/rest/data/ABS,MERCH_EXP,1.0.0/TOT.CHIN+JAP+RKOR+USA+INIA+NZ+UK+FGMY+INDO.TOT.M?startPeriod=2015-07`
  with `Accept: text/csv`, calendar-year sums [stated]. ABS for the Australian side
  of the construction, consistent with the data-sourcing policy.
- Shares are computed **within the 9-partner covered set** and renormalised; the
  currency difference (USD vs AUD) is share-invariant within a year [stated].

**Dead ends probed 2026-08-08** (so nobody re-chases them): IMF DOTS legacy API
(`dataservices.imf.org`) is decommissioned — DNS fails; FRED has **no** live China
quarterly import- or GDP-volume series (`NAEXKP07CNQ652S`, `NGDPRSAXDCCNQ` absent;
`CHNGDPNQDSMEI` ends 2023Q3); the OECD-MEI *level* series `NAEXKP07*Q652S` all die
at 2023Q3 while the `657S` growth variants are live to 2026Q1 — which is why the
build runs on growth rates; WITS has no Taiwan partner series [stated].

## 3. Coverage and known warts

- **Covered set ≈ 75–80% of AU exports** [inferred from published totals, unverified
  in-repo]. Excluded for lack of any usable FRED activity leg: Taiwan, Singapore,
  HK, Vietnam, Malaysia, Thailand, rest-of-EU, and all **services** exports
  (goods-export weights only). Exclusion is handled by renormalisation, i.e. the
  assumption is that excluded-partner import growth co-moves with the covered set.
- **Usable start is effectively 1994Q2.** Before that the Japan leg is missing and
  covered weight drops to ~0.47–0.51 (column `covered_weight`); 1991Q1–1994Q1 is
  published in the CSV but flagged by that column. The estimation panel starts
  1993Q2 — its first 4 quarters sit in the thin-coverage zone [stated].
- India enters 2004Q3; China 1992Q2 (columns go empty before entry, weights
  renormalise) [stated].
- **China leg is deflated value, not measured volume**: USD goods-import values
  deflated by the US import price index and quarter-dummy seasonally adjusted
  (Lunar-NY seasonality). Leg std 0.058/q. This is the standard fallback given no
  Chinese volume series exists on FRED; a commodity-heavy deflator would be *wrong*
  here (it would delete exactly the iron-ore quantity signal AU cares about), but
  the IR deflator still under-removes Chinese import price swings in commodity
  episodes [inferred].
- **End-point**: 2026Q1 prints +7.9%/q, the sample max, driven by China raw goods
  imports +22.4% yoy in the FRED source — genuine data (checked against raw file),
  but treat the last observation as revision-prone [stated].

## 4. Weights table (annual shares within covered set, %, from the build)

| year | CHN | JPN | KOR | USA | IND | NZL | GBR | DEU | IDN |
|---|---|---|---|---|---|---|---|---|---|
| 1990 | 3.5 | 47.1 | 9.9 | 15.2 | 1.2 | 8.7 | 6.2 | 4.0 | 4.2 |
| 1995 | 6.6 | 39.2 | 14.7 | 9.6 | 2.9 | 13.5 | 5.4 | 2.8 | 5.3 |
| 2000 | 9.4 | 34.0 | 14.1 | 17.1 | 2.9 | 10.2 | 5.8 | 2.0 | 4.5 |
| 2005 | 17.8 | 31.4 | 12.1 | 10.2 | 7.7 | 9.9 | 5.5 | 1.5 | 4.0 |
| 2010 | 34.3 | 25.6 | 12.0 | 5.4 | 9.6 | 4.7 | 4.9 | 0.9 | 2.6 |
| 2015 | 44.9 | 21.9 | 9.8 | 7.3 | 5.8 | 4.6 | 2.0 | 0.8 | 2.7 |
| 2020 | 53.0 | 15.8 | 8.4 | 6.9 | 3.6 | 3.6 | 5.4 | 1.4 | 1.9 |
| 2025 | 45.2 | 15.6 | 10.6 | 10.3 | 5.3 | 3.4 | 5.5 | 1.0 | 3.1 |

(1988–2015 WITS, 2016– ABS; the applied quarterly weight is the lagged 3-year
average of these, per-quarter values in `wdr_series.csv` columns `w_*`.) [stated]

## 5. Cyclical comparison vs the `yhat_us` proxy

Proxy used: HP(1600) cycle of log `GDPC1` from the repo's own
`data/abs_rba/fred_gdpc1.csv` — the same series the DATA_DICTIONARY records as the
world-demand proxy source [stated]. Note the panel's `yhat_us` observable may use a
different detrending; this comparison is against the US-GDP cycle, not the literal
panel column [inferred]. Full output: `phase0/wdr_compare.txt`.

- **std(wdr cycle) = 4.08% vs std(US GDP cycle) = 1.23% — ratio 3.32** [stated].
  Import volumes are ~3× as volatile as GDP; `b2_x` on `yhat_us` is being asked to
  proxy a signal three times its own size.
- **Contemporaneous correlation only +0.50**; wdr slightly *leads* the US cycle
  (corr with US at t+1: +0.41 vs t−1: +0.35). Growth-rate correlation +0.45
  [stated]. So ~75% of the variance of cyclical demand addressed to Australia is
  orthogonal to the current US gap — consistent with F1's diagnosis that `yhat_us`
  (with insignificant `b2_x = 0.022`, au_pac.mod:1318 [stated]) is the weakest
  world-demand measurement among the five reference models.
- Episodes: GFC trough −11.9%/q (2009Q1), COVID −7.2%/q (2020Q2) with a +6.7%
  rebound — both far sharper than the US GDP gap alone implies [stated].
- **Drift**: mean dlog = **1.31%/q** (≈5.3% p.a., 1991–2026) vs the model's
  `g_world = 0.75` %/q ≡ BGP `g_y` (au_pac.mod:1187, via `model_facts` [stated]).
  The gap is classic world trade-deepening plus the share-rotation trend now inside
  the series. Any adoption must reconcile this drift — e.g. measure `ln_wdr` with a
  non-zero mean on `eps_wdr`, or demean growth to `g_world` and let the EC level do
  the work — **without** making `ln_wdr` a second trending regressor class
  (Phase-5 trending-`ln_wdr` I(2) lesson applies; see trade_external.md F1 risks).

## 6. Adoption path (unchanged from trade F1, now concrete)

Map `ln_wdr_obs_x100` (percent-class log level, 1993Q2 = 0, matching the model's
×100 log convention) to `ln_wdr` with a measurement equation and let `eps_wdr` be
disciplined by data; keep `ln_wdr` exogenous (monetary bit-identity at
au_pac.mod:1322 untouched). No change to `ln_x_eq` is required for F2 (§1). The
series' 1991Q1 start covers the full estimation panel (1993Q2–2026Q1), with the
§3 thin-coverage caveat on the first four panel quarters.

## Files

- `phase0/build_wdr_series.py` — builder (rerunnable, cached)
- `phase0/wdr_series.csv` — the series: `q, dln_wdr_obs` (fraction/q),
  `ln_wdr_obs_x100` (percent-class, 1993Q2=0), `coverage_nlegs, covered_weight`,
  per-partner `w_*` and `dlog_*`
- `phase0/wdr_compare.txt` — comparison stats
- `phase0/raw/` — cached raw pulls (FRED ×10, WITS ×9, ABS ×1)
