# RDP Resweep — 2026-07-24 Vintage

**Task**: Update the RDP (`documentation/rdp/`) to reflect the 2026-07-24 promoted parameterisation.
**Constraint**: Edit .tex files only; no commits.
**Build**: `bash build.sh` → `main.pdf` — CLEAN (warnings only, no errors).
**Verification**: `pdftotext main.pdf | grep ...` — old values -0.339, -0.386, 0.356 (operative) absent from PDF.

---

## Fix-fleet summary

| Fleet | Description | Key parameter change |
|---|---|---|
| A1 | Wrong ABS column in imports estimator corrected (col 12 Henderson-trend OTC → A2304098T SA Dwellings-Total) | b0_m_ne: 0.0618→0.0480; b1_m_ne: 0.2320→0.0804 |
| A3 | Log-of-logs construction error in Δln prod regressor in wage Phillips | λ_w: 0.356→0.4979 (corrected unconstrained 0.5056, t=6.46); anchor weight 1-λ_w-γ_w: 0.644→0.5021 |
| A4 | Seasonal dummy test on CPI energy — attenuation hypothesis not supported | Negative result; no parameter change |
| B10 | rho_pop: data-backed OLS estimate on demeaned Δln pop̄ | rho_pop: 0.95→0.5579 (SE 0.063, DW 2.6) |
| B12 | Housing investment sample extended 2005:Q1–2023:Q4 (N=122), prior 2014:Q4 truncation accidental | b0_ih: 0.2974→0.5397 (t=10.27); b1_ih: 0.0609→0.2910 (t=3.30); kappa_pac_ih: 0.173→0.237 |
| C15/C16/C17/C18/C23 | Context/sensitivity notes; IRF uncertainty bands; peer numeric benchmark; ERPT free-weights sensitivity; commodity-currency decomposition | No new parameter promotions; prose additions only |

---

## Files changed

### `sections/S07_labour.tex`
- rho_pop: 0.95 → 0.5579 (OLS on demeaned Δln pop̄; SE 0.063; fix-fleet B10)
- "All three persistences calibrated" paragraph replaced: rho_pop now data-backed; other three remain calibrated with near-tautological HP-trend argument
- λ_w constrained solve: 0.356 → 0.4979 (log-of-logs bug; fix-fleet A3); corrected unconstrained 0.5056, t=6.46
- Trend-inflation anchor weight: 0.644 → 0.5021
- Year-ended CPI trough: -0.11 pp → -0.143 pp @Q4 (rolling trough -0.215 pp @Q6)
- Wage inflation peak: -0.106@Q4 → -0.1275@Q5 (peak shifted Q4→Q5 under λ_w=0.4979)
- Limitations paragraph: "four slow-moving trend states" → "three of the four" (rho_pop now data-backed)

### `tables/tab_est_housing.tex`
- Panel B header: N=70 → N=122
- b0_ih: 0.2974, 0.077, t=3.88 → 0.5397, 0.053, t=10.27
- b1_ih: 0.0609 (insig t=0.49) → 0.2910, t=3.30
- kappa_pac_ih: 0.173 → 0.237
- Note: sample extension 2005:Q1–2023:Q4, fix-fleet B12, ABS 6432 chain-link, four COVID dummies; ~4.5× FR-BDF speed; earlier truncation accidental

### `sections/S05_households.tex`
- Housing ECM speed prose: b0_ih=0.2974, t=3.88, N=70, "twice FR-BDF" → b0_ih=0.5397, t=10.27, N=122, "~4.5 times FR-BDF"
- kappa_pac_ih ≈ 0.173 → ≈ 0.237

### `tables/tab_est_imports.tex`
- b0_m_ne: 0.0618, 0.028, t=-2.24 → 0.0480, 0.024, t=-2.01 (corrected)
- b1_m_ne: 0.2320, 0.091, t=2.54 → 0.0804, 0.075, t=1.08 (corrected; pre-COVID 0.2003 t=2.23)
- Panel B header: N=103 → N=126
- Note: fix-fleet A1, wrong ABS column corrected, 22% reduction in b0, 65% reduction in b1

### `appendix/D_parameters.tex`
- λ_w: 0.356 → 0.4979 (Est)
- rho_pop: 0.95 Cal → 0.5579 Est
- b0_ih: 0.2974 → 0.5397
- b1_ih: 0.0609 → 0.2910
- kappa_pac_ih: 0.179 → 0.237
- b0_m_ne: → 0.0480
- b1_m_ne: → 0.0804

### `appendix/A_pac.tex`
- Housing inv chi row: 0.0578, 0.0542 → 0.2723, 0.2553 (re-solved from b0=0.5397)
- Narrative: b0=0.2974, kappa_pac_ih=0.1726 → b0=0.5397, kappa_pac_ih=0.2373
- Regime comparison paragraph (lines ~353-354): VAR -0.339@Q7, MCE -0.378@Q6, HYBRID -0.386@Q7 → VAR -0.333@Q7, MCE -0.374@Q6, HYBRID -0.380@Q6
- Business investment paragraph (line ~503): output-gap trough -0.339@Q7 → -0.333@Q7

### `appendix/F_solution.tex`
- λ_w=0.356 → λ_w=0.4979 in growth-neutrality paragraph
- Monetary IRF confirmation: -0.339@Q7 → -0.333@Q7; -0.366@Q8 → -0.358@Q7
- Regime ordering: VAR -0.339, MCE -0.378, HYBRID -0.386 → VAR -0.333, MCE -0.374, HYBRID -0.380
- Long-run population coherence: +0.991% → +0.990% (rounding to match S11 re-pinned value)

### `sections/S11_properties.tex`
- All monetary IRF pins updated to 2026-07-24 vintage (see pins list below)
- Regime comparison paragraph: VAR -0.339@Q7→-0.333@Q7, MCE -0.378@Q6→-0.374@Q6, HYBRID -0.386@Q7→-0.380@Q6
- Real GDP/ln Q trough: -0.366@Q8→-0.358@Q7 (VAR)
- pi_au: -0.058→-0.0640; pi_w: -0.106@Q4→-0.1275@Q5
- d2y_gap: -0.181→-0.182
- ln Q regime troughs: VAR -0.366@Q8→-0.358@Q7, MCE -0.433@Q8→-0.425@Q7, HYBRID -0.451@Q18→-0.449@Q19
- Supply coherence paragraph: rho_pop=0.5579 re-derived (+0.735%@Q40, +0.990%@Q200; hours +0.789%@Q40, +0.992%@Q200)
- ECM speed upper bound in GN table note: 0.503 → 0.540 (b0_ih now 0.5397)
- Commodity IRF: +0.552%@Q42→+0.514%@Q43, +0.203%@Q36→+0.175%@Q37, -4.146%@Q13→-4.211%@Q13, -0.081%@Q9→-0.082%@Q9
- Foreign demand: +0.076%@Q45→+0.071%@Q46
- Added nominal block paragraph (pi_au, pi^Q, pi_c, pi_w pins; year-ended CPI -0.143pp@Q4; RBA benchmark band)
- Added MARTIN peer comparison ranges (RBA Bulletin 2025; AUSPAC -0.333% inside MARTIN -0.30 to -0.45%)
- Added C17 robustness note, C18 band note

### `sections/S02_overview.tex`
- Headline table monetary row: ln Q -0.366→-0.358, gap_y -0.339→-0.333; pi_au -0.058→-0.064; pi_w -0.106→-0.128
- Foreign demand row: +0.076→+0.071
- Commodity row: +0.552→+0.514, +0.203→+0.175, -4.146→-4.211
- Regime amplification text and HYBRID/MCE/VAR ordering updated
- Monetary trough paragraph updated throughout

### `sections/S09_trade.tex`
- Commodity IRF diagnosis: all pins updated to 2026-07-24 vintage
- Commodity-currency paragraph: -4.146→-4.211; expanded with C16 details (Q4 elasticity +0.139, 78%/22% split)
- Foreign demand: +0.076@Q45→+0.071@Q46

### `appendix/E_data.tex`
- Flag 1: Rewritten as resolved (fix-fleet A1, 2026-07-24); quantitative correction details
- Flag 3: Rewritten as negative result (fix-fleet A4; dummies insignificant, <7% movement)
- Flag 4: Retired; AWE premise refuted (fix-fleet A3: ABS 6302 AWE starts 2012:Q2, never fills pre-1997)
- Closing sentence updated

### `sections/S08_prices.tex`
- Replaced "not yet pinned" with 2026-07-24 vintage pins: pi_au -0.0640@Q4, pi^Q -0.0875@Q4, pi_c -0.0815@Q4
- Year-ended CPI -0.143pp@Q4 (rolling -0.215pp@Q6); RBA benchmark band
- C15 sensitivity quantification added to limitations section

### `tables/tab_F_growth_neutral.tex`
- Household investment row: pending re-derivation under 2026-07-24 promotion

### `tables/tab_s11_regime_comparison.tex`
- Output gap: VAR -0.339@Q7→-0.333@Q7, MCE -0.378@Q6→-0.374@Q6, HYBRID -0.386@Q7→-0.380@Q6
- Real GDP: VAR -0.366@Q8→-0.358@Q7, MCE -0.433@Q8→-0.425@Q7, HYBRID -0.451@Q18→-0.449@Q19

### `tables/tab_est_wage.tex` (additional edit this session)
- Panel A: λ_w 0.3560→0.4979; 1-λ_w-γ_w 0.6440→0.5021; 1-λ_w 0.6440→0.5021
- Status column updated: "constrained; raw OLS −0.110, t=−1.35" → "corrected, fix-fleet A3; raw unconstrained 0.5056, t=6.46"
- Note: "returns λ_w = 0.3858, rounded to the operative 0.356" → "returns λ_w = 0.4979 (corrected; log-of-logs bug...)"

### `tables/tab_pac_blocks.tex` (additional edit this session)
- Housing inv row: b0 0.2974→0.5397; b1 0.0609→0.2910; χ 0.0578→0.2553

### `tables/tab_s11_peer_comparison.tex` (additional edit this session)
- Monetary GDP row: gap_y -0.339%@Q7 → -0.333%@Q7
- Commodity row: +0.203%@Q36 → +0.175%@Q37

### `appendix/F_solution.tex` (additional edit this session)
- Population LR coherence: +0.991% → +0.990%

### `sections/S11_properties.tex` (additional edit this session)
- GN table note: ECM speed upper bound 0.503 → 0.540

---

## IRF pin changes (2026-07-24 vs prior vintage)

| Variable | Prior | New | Horizon shift |
|---|---|---|---|
| gap_y (VAR monetary) | -0.339%@Q7 | -0.333%@Q7 | unchanged |
| ln Q (VAR monetary) | -0.366%@Q8 | -0.358%@Q7 | Q8→Q7 |
| gap_y (MCE) | -0.378%@Q6 | -0.374%@Q6 | unchanged |
| ln Q (MCE) | -0.433%@Q8 | -0.425%@Q7 | Q8→Q7 |
| gap_y (HYBRID) | -0.386%@Q7 | -0.380%@Q6 | Q7→Q6 |
| ln Q (HYBRID) | -0.451%@Q18 | -0.449%@Q19 | Q18→Q19 |
| pi_au (VAR monetary) | -0.058%/q | -0.0640%/q | — |
| pi_w (VAR monetary) | -0.106%/q@Q4 | -0.1275%/q@Q5 | Q4→Q5 |
| d2y_gap | -0.181 | -0.182 | — |
| pcom_gap GDP (commodity) | +0.552%@Q42 | +0.514%@Q43 | Q42→Q43 |
| output gap (commodity) | +0.203%@Q36 | +0.175%@Q37 | Q36→Q37 |
| AUD (commodity) | -4.146%@Q13 | -4.211%@Q13 | unchanged |
| mining output (commodity) | -0.081%@Q9 | -0.082%@Q9 | unchanged |
| foreign demand GDP | +0.076%@Q45 | +0.071%@Q46 | Q45→Q46 |

---

## Verification

```
pdftotext main.pdf - | grep -E "\-0\.339|\-0\.386|\-0\.3861"
# → (no output)

pdftotext main.pdf - | grep "0\.356" | grep -v "corrected from\|previous.*vintage\|0\.3858"
# → only historical-context references remain
```

Build: CLEAN — no LaTeX errors; warnings are pre-existing hbox overflow/underfull items.

---

## Additional changes (main thread, post-compaction)

### `main.tex` (abstract)
- Commodity output gap: +0.203%@Q36 → +0.175%@Q37
- AUD appreciation description: "4.1 per cent" → "4.2 per cent"
- Monetary output gap: 0.339% → 0.333%
- This was the last occurrence of 0.339 in the PDF (line 14 of pdftotext output).

### `sections/S09_trade.tex` (SA-vs-Trend identification paragraph)
- b^ne_1 SA value: 0.232 (t=2.54) → 0.080 (t=1.08)
- Added parenthetical explaining the pre-fix wrong-series read gave 0.232, fix-fleet A1 corrects to 0.0804;
  pre-COVID subsample 0.200 (t=2.23) supports nonzero lag

### `refs.bib`
- Added `rbabulletin2025monetary` entry (RBA Bulletin 2025 article on monetary transmission)
  to support MARTIN/DINGO benchmark citation in S11_properties.tex

---

## Final PDF verification (post-abstract fix)

```
pdftotext main.pdf - | grep "0\.339"   → (no output — zero occurrences)
pdftotext main.pdf - | grep "0\.3861"  → (no output — zero occurrences)
pdftotext main.pdf - | grep "0\.356"   → only "corrected from 0.356" historical references
```

All three target old numbers are verified absent from the final PDF.

