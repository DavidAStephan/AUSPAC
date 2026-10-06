<!-- model-sha1: 5ecbaa3e4bf5a3f8c940be66e6e0c44be81f60a9 | repo-head: 0ad4def | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->
<!-- STALENESS DISCLOSURE: dynare/aux/model_object.json is STALE at write time (it stamps mod_sha1 9a997c5a,
     generated 2026-08-08T20:47:33; the working tree hashes 5ecbaa3e). Parameter values quoted below were read
     with `model_facts.py --allow-stale` and are therefore AS OF the 9a997c5a export, not the working tree.
     The tree was being mutated by concurrent agents during this run (`git status` showed dynare/au_pac.mod,
     dynare/aux/model_object.json and the gate reports modified). This agent regenerated NOTHING in dynare/. -->

# F3 — mining hurdle-rate re-test: does a SLOW REAL 10-YEAR rate move mining capex?

**Verdict: REJECT.** The comparator specification is now nested and it does not survive. `sigma_ibm = 0`
stands. The re-test is nevertheless informative in a way the original was not — see §5.

## 1. What was tested and why

`au_pac.mod:1486` sets `sigma_ibm = 0.0` with the comment *"dropped (rate-insensitive)"*. The evidence
behind that is run (a) of `data/pac_blocks/estimate_mining_investment_ecm.m`: the mining ECM with the
**instantaneous domestic policy-rate gap** (`au_irate − au_irate_bar`, `dataset.csv`) gives
`a2 = +3.3305 (t = +0.90)` — wrong-signed and insignificant — implying `sigma_ibm = −31.36` [stated,
`data/pac_blocks/results_mining_investment_ecm.txt`].

Both Australian comparators make a different claim (`investment_capital.md` F3):

| model | hurdle object |
|---|---|
| PEER-A | `RRMINT = 0.95·RRMINT(−1) + 0.05·[(real long rate + risk + δ)·P_I/P_gva]` — deliberately sluggish |
| PEER-B | mining `cc` includes the **real 10-year rate** (`references/peerb/7.investblock.prg:193,344`) |

Run (a) never nested that: it used the *short* rate, *nominal-gap* form, *instantaneously*. This script
nests it — same ECM algebra, one regressor swapped.

## 2. Specification (identical algebra to the incumbent)

```
dln_ibm(t) = c + a1·comgap(t−1) + a2·HURDLE(t−1) + a3·ibm_gap(t−1) + b1·dln_ibm(t−1) + b3·dln_pcom(t)
```

Model mapping from `ib_m_hat = theta_ibm_cf·cf/100 − sigma_ibm·rate/100` (`au_pac.mod:2411`):
`b0_ibm = −a3`, `theta_ibm = −a1/a3`, **`sigma_ibm = a2/a3`**. `a3 < 0`, so the hurdle-rate **sign test is
`a2 < 0`** (higher real hurdle ⇒ slower capex growth ⇒ `sigma_ibm > 0`).

Hurdle, in PEER-A form and in gap space:

```
i10q   = AU 10y govt yield, %/yr → /4 → %/q          [percent class, matching i_gap]
piE    = expected inflation, %/q  (primary: 4q trailing mean of pi_c)
r10    = i10q − piE
r10gap = r10 − HP1600-trend(r10)                      (as au_irate_bar is built)
h(t)   = rho·h(t−1) + (1−rho)·r10gap(t)               (unit long-run gain; rho gridded 0 … 0.98)
```

Primary build runs `r10`, the HP gap and the smoother on the **full 1971Q2–2026Q1 history** and then
aligns to the ECM keys, so a `rho = 0.95` smoother (≈13q half-life) is fully burnt in by 1987Q3.
A per-sample zero-IC variant is reported as robustness (§4a of the results file) and changes nothing.

**Sample 1987Q3–2025Q4, N = 151** — versus N = 125 for the original policy-rate diagnostic, which
`dataset.csv` truncated to 1993Q1+. This test therefore has *more* power than the one it re-opens.

### Data and disclosures

- **Mining capex, commodity index**: identical loads to the incumbent estimator (`mining_investment_quarterly_cvm.csv`;
  RBA i02 A$ index).
- **AU 10y**: `data/fred_IRLTLT01AUQ156N.csv`. ⚠ **DISCLOSURE** — an Australian series taken from FRED/OECD-MEI,
  contrary to the ABS/RBA-for-AU sourcing policy. Used because (i) it is the repo's canonical `au_i10` path
  (`data/DATA_DICTIONARY.md:166` — it already drives every blended rate anchor) and (ii) the in-repo RBA F2
  file (`FCMYGBAG10D`) starts **2013-05-20**, 26 years short of the mining-capex sample. Cross-checked against
  RBA F2 over the 52 common quarters: **mean diff +0.0009 pp/q, max |diff| 0.0252 pp/q, corr 0.9999** [stated].
- **Inflation**: `A2303940R` (ABS 5206 HFCE IPD) via `get_series_yq` — the model's own `pi_c` object.
- **US/world real long rate**: no US 10y series exists in the repo (`data/fred_*.csv` has no long-rate file),
  so the "projects are financed at the *world* cost of capital" variant could **not** be tested
  [assumed-absent].

## 3. Results

**Replication first.** Restricted run reproduces the committed estimator to 4 dp
(`b0_ibm = 0.1269`, `theta_ibm = 0.9949`, `b1 = 0.0742`, `b3 = 0.0986`) [stated]. The policy-rate diagnostic
re-run on today's longer `dataset.csv` vintage (N = 129 vs the committed 125) still gives
`a2 = +4.8388 (t = +1.29)`, wrong-signed, `sigma_ibm = −45.34` — the original verdict is vintage-robust.

**Headline grid** (real 10y hurdle, `piE` = 4q trailing `pi_c`):

| rho | a2 | t(a2) | NW t | implied sigma_ibm | R² | N |
|---|---|---|---|---|---|---|
| 0.00 | −3.0744 | **−0.95** | −0.97 | +22.80 | 0.134 | 151 |
| 0.50 | −3.4628 | −0.84 | −0.90 | +25.45 | 0.132 | 151 |
| 0.70 | −3.0302 | −0.56 | −0.56 | +22.68 | 0.130 | 151 |
| 0.80 | −2.2358 | −0.31 | −0.28 | +17.14 | 0.129 | 151 |
| 0.90 | −1.7126 | −0.14 | −0.11 | +13.39 | 0.128 | 151 |
| **0.95 (PEER-A)** | −5.1102 | **−0.21** | −0.15 | +39.94 | 0.128 | 151 |
| 0.98 | −16.8712 | −0.28 | −0.19 | +131.94 | 0.129 | 151 |

Three things to read off:

1. **The sign is right everywhere.** `a2 < 0` at every rho, in the primary build and in the per-sample
   zero-IC build. That is a genuine improvement on the policy-rate diagnostic, whose coefficient was
   wrong-signed and whose implied `sigma_ibm = −45` was, in the incumbent estimator's own word, "absurd".
2. **Nothing is significant.** Best |t| over the whole grid is **0.95** (at `rho = 0`, i.e. *no* smoothing),
   NW-HAC t = −0.97. At PEER-A's own 0.95 the t-stat is −0.21.
3. **Smoothing makes it monotonically worse**, which is the exact opposite of the comparator claim. The
   claim was "mining discounts at a long real rate *through a multi-year smoother*"; in AU data the
   smoother is what kills the estimate.

**Robustness (full detail in `results_mining_hurdle_rate.txt`):**

- **Nominal 10y gap** (§2): wrong-signed (`a2 > 0`) at every `rho > 0`. So it is not "the long end" doing the
  work — such right sign as exists comes from the *real*-ness.
- **piE variants** (§3): only the trailing-MA expectations give the right sign at `rho = 0`; contemporaneous
  `pi_c` (+0.24, t = +0.12) and an HP trend-inflation anchor (−0.30, t = −0.08) give essentially zero.
- **Horse race, 1993+ common sample** (§4c): hurdle alone t = −1.32; policy-rate alone t = +1.29; jointly
  t(hurdle) = −1.28 and t(policy) = +1.25. Neither displaces the other and neither is significant — there is
  no collinearity artefact hiding a result.
- **Subsamples** (§4d): the boom era carries whatever signal exists — `sigma = +34.3 (t = −0.79)` for 2004Q1+
  versus `+2.6 (t = −0.11)` pre-2004 — but N = 85 and it is still insignificant.
- **Lead-time lag scan** (§6): lags 2, 4, 6, 8, 12 quarters. Nothing revives it; at `rho = 0` the sign flips
  positive from lag 4 onward. The "LNG projects take years from FID" story does not rescue the channel.
- **Live-comgap convention** (§4b): under `rho_com = 0.90` the hurdle degrades further (best t = −0.58).

## 4. Why the *smoothed* version cannot be estimated at all (§5 of the results file)

| rho | sd(hurdle), pp/q | se(a2) | sigma_min detectable at \|t\|=1.64 | implied level effect per +100bp/yr |
|---|---|---|---|---|
| 0.00 | 0.2113 | 3.23 | 39.3 | −9.8 % |
| 0.90 | 0.0554 | 12.50 | 160.3 | −40.1 % |
| 0.95 | 0.0289 | 24.29 | 311.4 | −77.9 % |
| 0.98 | 0.0116 | 61.05 | 783.0 | −195.8 % |

A `rho = 0.95` smoother strips the real-10y gap of 86 % of its standard deviation. The smallest hurdle
elasticity this sample could ever have *called* significant at that rho corresponds to mining capex falling
**78 %** for a permanent 100bp real-rate rise. That is not a test of the PEER-A hurdle; it is a statement that
the PEER-A hurdle is **unidentified in AU data**. The honest reading of the 0.95 row is "uninformative",
not "zero".

At `rho = 0` the test *is* informative, and there the 90 % CI on `sigma_ibm` is **[−16.5, +62.1]** — it
contains zero, and it also contains the model's own non-mining analogue:

> `sigma_nm · a_rKB_uc / (1 − rho_rKB_aux) = 0.5366 · 60 / (1 − 0.162) = **38.4**`
> — the long-run loading of `ib_hat` on a pp/q user-cost gap (`au_pac.mod:2196, 2202`), in exactly the units
> `sigma_ibm` is measured in. [values read via `model_facts.py --allow-stale`; object stamped `mod_sha1 9a997c5a`]
> [inferred: `uc_k_gap` carries spread, δ and capital-gains legs that a raw real-10y gap does not, so this is
> an order-of-magnitude comparison, not a like-for-like one]

So the data cannot distinguish "mining capex is rate-insensitive" from "mining capex is about as
rate-sensitive as non-mining business capex". Both live inside the interval. The incremental R² from the
hurdle is +0.0054 at `rho = 0` and +0.0003 at `rho = 0.95`, on a baseline R² of 0.128.

## 5. What this changes about the standing ruling

The register's `sigma_ibm = 0` is a **calibration**, not an estimate — nothing in this repo ever estimated a
significant zero. What changes is the *quality of the defence*:

- **Before**: "we tested the rate channel and got a wrong-signed, absurd coefficient" — an argument that was
  vulnerable to exactly the F3 objection, because the tested object (instantaneous nominal policy-rate gap)
  was not the object the comparators claim.
- **After**: the comparators' own object has been tested — real, long, smoothed, at six smoothing speeds, six
  lags, four inflation-expectation definitions, two commodity-gap conventions, two subsamples and a horse
  race — and it is **right-signed but never significant**, with the smoothed variants formally unidentifiable.
  `sigma_ibm = 0` is now a *disclosed calibration inside a wide, uninformative confidence interval*, which is
  a much stronger position than "the estimate was absurd".

This is a defensible closure of F3 as a **re-estimation** question. It does **not** answer F3's underlying
policy worry ("permanently higher world real rates would leave AUSPAC mining capex untouched, which is hard
to defend for LNG-scale projects"), because the data are silent, not negative. That worry is a *calibration*
question and belongs to the orchestrator, not to this estimate.

## 6. Side observation (out of F3 scope — reported, not recommended)

The incumbent estimator builds its `comgap` regressor as an AR(**0.745**) accumulator, matching
`rho_pcomgap` (`au_pac.mod:1481`). But that parameter is now labelled *"legacy; the live EC speed is now
lambda_pcom"*, and the live commodity object is `pcom_level` error-correcting at `lambda_pcom = 0.10`
(`au_pac.mod:1482, 2399`) — i.e. an AR(**0.90**) accumulator. Under the M9 regressor-consistency discipline
("the ECM is always re-estimated on the accumulator the model actually feeds"), the mining ECM's regressor
has drifted away from the model.

Re-running the restricted ECM at `rho_com = 0.90`:

| | a1 comgap(−1) | a3 ibm_gap(−1) | b1 | b3 | R² |
|---|---|---|---|---|---|
| incumbent (0.745) | +0.1262 (t = +2.06) | −0.1269 (t = −2.51) | +0.0742 | +0.0986 | 0.128 |
| live (0.90) | **+0.1365 (t = +3.09)** | −0.1366 (t = −2.78) | +0.0349 | +0.1170 | 0.158 |

⇒ `b0_ibm = 0.1366`, `theta_ibm = 0.9994` (vs 0.9949 — the theta mapping is essentially invariant), `b1 = 0.0349`,
`b3 = 0.1170`. Fit improves and both structural coefficients gain significance. **This is not a writeback
proposal**: it is a separate re-estimation with its own gate cost and its own Route-B1 belief-vector seam
(the `h_pac_ib_m` vector was minted on the current target). Flagging it so the orchestrator can decide
whether to open it as its own item.

## 7. Files

- `research/comparators/cross_model_comparison_2026-08-08/p5/f3_mining_hurdle/estimate_mining_hurdle_rate.m` — the estimator
- `research/comparators/cross_model_comparison_2026-08-08/p5/f3_mining_hurdle/results_mining_hurdle_rate.txt` — full output
- `research/comparators/cross_model_comparison_2026-08-08/p5/f3_mining_hurdle/F3_mining_hurdle_rate.md` — this report

Nothing in `dynare/` was written, regenerated or run. No gate, repin or Dynare compile was executed.

---

## WRITEBACK RECOMMENDATION

| parameter | current value | estimated value | t-stat | recommendation |
|---|---|---|---|---|
| `sigma_ibm` | **0.0** (`au_pac.mod:1486`, calibrated) | +22.80 at `rho = 0`; +39.94 at PEER-A's `rho = 0.95` | **−0.95** (NW −0.97) at `rho = 0`; **−0.21** at `rho = 0.95` | **REJECT — do not write back.** |

**Rationale under doctrine.**

1. *Adopt-only-if-significant.* The best t-statistic over the entire 7-point smoothing grid is 0.95
   (NW 0.97), well short of 1.64. The PEER-A specification exactly as the comparator writes it scores 0.21.
   No lag, subsample, inflation-expectation definition or commodity-gap convention brings it to significance.
2. *Never impose a stylised fact against a significant estimate.* Does not bind — there is no significant
   estimate in either direction. The rule is silent, so the adopt-only-if-significant rule governs.
3. *Calibrate only where unidentified, and disclose.* This clause **is** engaged for the smoothed variants
   (`rho ≥ 0.9` are formally unidentified: `sigma_min` of 160–783). If the orchestrator judges that AUSPAC
   must carry a mining hurdle for scenario credibility — a modelling ruling, not an estimate — then the
   defensible calibration is **not** any number in the table above but the model's own internal analogue,
   `sigma_nm·a_rKB_uc/(1−rho_rKB_aux) = 38.4`, which lies inside the 90 % CI [−16.5, +62.1] and would make
   mining as rate-sensitive as non-mining business capex. That would have to be disclosed as a calibration,
   and it would give the mining block a monetary/long-rate channel it does not currently have — i.e. it
   changes IRFs and triggers the full §3 battery plus a repin, and the Route-B1 `h_pac_ib_m` belief vector
   was minted on the current target (`au_pac.mod:2421` loads `theta_ibm_cf·(1−s_rent_m)·pcom_gap(−1)/100`
   only), so a target respec needs the documented-seam treatment or a regen. **This agent does not recommend
   it**; the evidence supports leaving `sigma_ibm = 0`.
4. *No other parameter is proposed for writeback.* `theta_ibm_cf`, `b0_ibm`, `b1_ibm`, `b3_ibm` were touched
   only as replication checks and reproduce the committed values exactly.

**Register consequence (for the orchestrator, not an edit made here).** F3 can be marked closed as a
re-estimation question with the verdict: *the slow-real-long-rate hurdle claimed by peer AU models has been
nested on the full 1987Q3–2025Q4 mining sample (N = 151) and is right-signed but insignificant at every
smoothing speed; the PEER-A smoother is unidentifiable in AU data; `sigma_ibm = 0` stands as a disclosed
calibration inside a 90 % CI of [−16.5, +62.1].* Anyone re-proposing it should be pointed here.
