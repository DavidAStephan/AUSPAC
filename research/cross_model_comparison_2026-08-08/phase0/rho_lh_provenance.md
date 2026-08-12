<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# rho_lh / i_lh mortgage-rate equation — estimation provenance

**VERDICT: ESTIMATE-STANDS** — genuine, highly significant smoothing (t = +20.65) estimated on
the RBA F5 **new-loan standard variable rate** (FILRHLBVS, quarterly mean of monthly), the same
series the model's DSR builder uses; artefact present and values match the compiled model
exactly. The never-impose-against-a-significant-estimate doctrine protects rho_lh = 0.7996.
Caveats below (DW = 0.56; the omega split rests on an insignificant 10y coefficient) are
re-estimation *refinements*, not grounds to overturn.

## 1. The live equation and parameters

- Equation [stated]: `dynare/au_pac.mod:3188`
  `i_lh = rho_lh*i_lh(-1) + (1-rho_lh)*(omega_lh*i_au + (1-omega_lh)*i_10y + spread_lh) + eps_lh;`
- Compiled values via `model_facts.py` [stated]:
  - `rho_lh = 0.7996`, assigned `dynare/au_pac.mod:1819`
  - `omega_lh = 0.8829`, assigned `dynare/au_pac.mod:1820`
  - `spread_lh = 0.6851` (%/q), assigned `dynare/au_pac.mod:1825`

## 2. The artefact — FOUND

- Estimator [stated]: `data/pac_blocks/estimate_mortgage_anchor.m` (roadmap T0.3 / G3,
  2026-06-11). Unconstrained OLS `i_lh = a0 + a1*i_lh(-1) + a2*cash + a3*i10`, mapped to the
  model form via `rho_lh = a1`, `omega_lh = a2/(a2+a3)`, `spread_lh` = mean residual blend
  gap (`estimate_mortgage_anchor.m:28-35`).
- Results artefact [stated]: `data/pac_blocks/results_mortgage_anchor.txt` (duplicate
  `results_mortgage_anchor.matport.txt`, byte-identical content):

  ```
     const            = +0.1941 (t=+4.34)
     i_lh(-1)  rho_lh = +0.7996 (t=+20.65)
     cash      a2     = +0.1280 (t=+3.21)
     i_10y     a3     = +0.0170 (t=+0.50)
     R2=0.949 DW=0.56 N=127   a1+a2+a3=0.945 (model constraint = 1)
     std(eps) = 0.0882
  => rho_lh=0.7996  omega_lh=0.8829  spread_lh=0.6851 %/q
  ```

- Artefact-to-model match [stated]: 0.7996 / 0.8829 / 0.6851 equal the compiled values to all
  four printed decimals. This is the writeback source; no other candidate artefact for these
  three parameters exists in `research/`, `dynare/`, or `data/` (searched `rho_lh|omega_lh|
  spread_lh|i_lh|mortgage` across `.m/.txt/.md`; the only other estimator touching rho_lh,
  `estimate_financial_persistence.m:51-60`, estimates the *old* 10y-only spread-AR law and
  is superseded by the blended-anchor re-estimation).

## 3. Which rate series — NEW-LOAN STANDARD VARIABLE RATE (SVR), not outstanding-average

- The estimator loads `data/au_mortgage_rate_q.csv`, column `mortgage_rate_ann_pct`
  (`estimate_mortgage_anchor.m:21`), /4 to %/q.
- `data/DATA_DICTIONARY.md:172` identifies it as **FILRHLBVS (RBA F5, "Lending rates; Housing
  loans; Banks; Variable; Standard; Owner-occupier")**, monthly→quarterly mean [stated], but
  flags the CSV as "orphaned from its generator" (no committed builder), and
  `data/PROVENANCE_GAPS.md:13` speculated a possible F5→F6 (outstanding) splice ~2019.
- **Verified directly against the raw** `data/abs_rba/rba_f5_data.csv` (FILRHLBVS = 4th
  field; header confirms Series ID / Type=Original / % p.a.) [stated]:
  - 1993Q1: raw Jan/Feb/Mar = 9.92/9.92/9.92 → CSV 9.92 ✓
  - 2021: raw flat 4.52 → CSV 4.52 for 2020Q2–2022Q1 ✓
  - 2024Q1/Q2: raw 8.77 → CSV 8.77 ✓
- **No F6 splice** [inferred, strong]: the 2022–2024 tail (6.27 → 7.27 → … → 8.77) is the
  advertised SVR trajectory; the F6 outstanding-average rate was far lower over that window
  (~6.3% by 2024 vs 8.77 here) and flat-at-4.52 through 2020–21 is the SVR signature (the
  outstanding average kept drifting down with fixed-rate refinancing). The PROVENANCE_GAPS
  splice question is resolved: the CSV is pure F5 FILRHLBVS quarterly means, 1993Q1–2024Q4
  (128 obs; estimation N=127).
- Internal consistency [stated]: the household DSR builder uses the *same* series
  (`data/build_household_dsr_q.m:12,73` — "RBA F5 mortgage rate (FILRHLBVS)"), so i_lh and
  the DSR it feeds are on one rate concept.

## 4. Is rho_lh significant?

**Yes, overwhelmingly**: t = +20.65 on `i_lh(-1)` [stated, artefact]. Even discounting for
the residual autocorrelation flagged by DW = 0.56 (OLS t-stats inflated under serial
correlation), the headroom is enormous — this is not a marginal coefficient. The smoothing is
estimated on the SVR itself, i.e. it is *bank repricing/administered-rate* smoothing on the
advertised rate, not the mechanical stock-averaging smoothing an outstanding-average series
would build in. Half-life of pass-through ≈ 3.1 quarters at rho = 0.7996.

## 5. Caveats (for any future P5 refinement pass — none blocks the verdict)

1. **DW = 0.56** [stated]: strong positive residual autocorrelation; a HAC re-read of the
   t-stats would be cheap insurance (cf. `report_hac_tstats.m` pattern in `data/pac_blocks/`).
2. **omega_lh rests on an insignificant leg** [stated]: a3 (10y) t = +0.50. The 0.8829 split
   is a2/(a2+a3) with a3 statistically zero — the data cannot distinguish 0.88 from 1.0
   (pure cash-anchor). Direction (omega >> 0, variable-rate repricing) is firmly identified
   via a2 t = +3.21; the exact 10y share is not.
3. **Constraint gap** [stated]: unconstrained a1+a2+a3 = 0.945 vs the model-imposed 1 — a
   ~5.5% long-run pass-through shortfall absorbed by the imposed form.
4. **Slowest-of-5 context** [inferred]: the cross-model comparison flagged rho_lh as the
   slowest mortgage pass-through among the reference set (`research/
   cross_model_comparison_2026-08-08/SYNTHESIS.md`). That is a genuine AU SVR estimate, not a
   series artefact — a quarterly-mean of monthly repricing plus administered-margin behaviour
   plausibly delivers rho ≈ 0.8. Do not impose a faster stylised rho against t = 20.65.
5. **Sample ends 2024Q4** [stated]: FILRHLBVS appears discontinued/empty in the newest raw
   rows; any future re-estimation must decide the successor series (F6 outstanding vs
   Securitisation-System new-loan rates) *before* touching rho_lh.
