# RDP Paper Re-sweep: 2026-07-24b Vintage

**Date:** 2026-07-24  
**Scope:** IRF delta update (24a → 24b) + rho_wtH/alpha_wtH_u parameter changes + narrative additions  
**Build status:** SUCCESS (zero LaTeX errors; pre-existing layout warnings only)

---

## Files Touched

1. `main.tex` (abstract)
2. `sections/S01_intro.tex`
3. `sections/S02_overview.tex`
4. `sections/S03_expectations.tex`
5. `sections/S05_households.tex`
6. `sections/S06_investment.tex`
7. `sections/S09_trade.tex`
8. `sections/S10_fiscal_monetary.tex`
9. `sections/S11_properties.tex`
10. `sections/S12_conclusion.tex`
11. `tables/tab_monetary_irf.tex`
12. `tables/tab_s11_regime_comparison.tex`
13. `tables/tab_s11_peer_comparison.tex`
14. `appendix/A_pac.tex`
15. `appendix/D_parameters.tex`
16. `appendix/F_solution.tex`

---

## Numbers Changed (old → new)

### Monetary 100bp — VAR regime

| Variable | Old | New | File(s) |
|---|---|---|---|
| yhat_au trough | -0.333 @Q7 | -0.369 @Q8 | main.tex, S01, S02, S03, S05, S06, S09, S10, S11, S12, A_pac, F_solution, tab_monetary_irf, tab_s11_regime_comparison, tab_s11_peer_comparison |
| ln_Q trough | -0.358 @Q7 | -0.407 @Q9 | S02 (table row), S11 (eq+table), S03, F_solution, tab_monetary_irf, tab_s11_regime_comparison |
| i_10y @Q15 | -0.014 | -0.017 | S11 table note |
| i_10y @Q40 | (implicit) | -0.003 | S11 table note (added) |

### Monetary 100bp — Hybrid regime

| Variable | Old | New | File(s) |
|---|---|---|---|
| yhat trough | -0.3803 @Q6 | -0.415 @Q8 | S01, S02, S03, S10, S11, S12, A_pac, F_solution, tab_monetary_irf, tab_s11_regime_comparison |
| ln_Q trough | -0.449 @Q19 | -0.558 @Q17 | S03, S11, tab_monetary_irf, tab_s11_regime_comparison |

### Monetary 100bp — Full-MCE regime

| Variable | Old | New | File(s) |
|---|---|---|---|
| yhat trough | -0.374 @Q6 | -0.410 @Q7 | S01, S02, S03, S10, S11, S12, A_pac, F_solution, tab_monetary_irf, tab_s11_regime_comparison |
| ln_Q trough | -0.425 @Q7 | -0.493 @Q10 | S03, S11, tab_monetary_irf, tab_s11_regime_comparison |

### Sec 11.4 Peer Comparison Range

| Old | New | File(s) |
|---|---|---|
| -0.333% to -0.380% | -0.37 to -0.41% | S11_properties.tex:485 |

### Commodity 10% boom

| Variable | Old | New | File(s) |
|---|---|---|---|
| yhat peak | +0.175 @Q37 | +0.246 @Q39 | main.tex, S01, S02 (table+text), S09 (×3), S11 (×3), S12, tab_s11_peer_comparison |
| yhat early dip | -0.082 @Q9 | -0.083 @Q10 | S09, S11 (×2), S12 |
| ln_Q peak | +0.514 @Q43 | +0.599 @Q43 | S02 (table+text), S09, S11 (×2), S12 |
| wealth_gap | -0.271 @Q76 | -0.321 @Q74 | S05_households.tex:609 |
| prop_H | +0.409 @Q5 | +0.410 @Q5 | S05_households.tex:610 |
| ph_gap | -0.253 @Q10 | -0.254 @Q10 | S05_households.tex:609 |

### Foreign Demand 1pp

| Variable | Old | New | File(s) |
|---|---|---|---|
| ln_Q peak | +0.071 @Q46 | +0.079 @Q46 | S02 (table), S11 (text+figure note), S09 |
| yhat peak | +0.042 @Q4 | +0.043 @Q4 | S02 (table), S11 (text+figure note), S09 |

### Supply Multipliers

| Variable | Old | New | File(s) |
|---|---|---|---|
| +1% pop @Q40 | +0.735 | +0.713 | S11_properties.tex:98 |
| +1% hours @Q40 | +0.789 | +0.799 | S11_properties.tex:104 |

### Parameter Table (AppD)

| Parameter | Old | New | File |
|---|---|---|---|
| rho_wtH value | 0.500 | 0.766 | D_parameters.tex:284 |
| rho_wtH status | Cal | Est (t_NW=13.98, ABS 5206, fix-fleet B9) | D_parameters.tex:284 |
| alpha_wtH_u value | 0.300 | 0 | D_parameters.tex:286 |
| alpha_wtH_u status | Cal | --- (wrong-signed; zeroed, see text) | D_parameters.tex:286 |

---

## Narrative Additions

1. **S05_households.tex** — Updated "The labour and transfer processes are calibrated." to explain that rho_wtH = 0.766 (estimated, ABS 5206, fix-fleet B9) and alpha_wtH_u = 0 (wrong-signed, zeroed).

2. **S11_properties.tex** — Added one sentence after the C18 band text explaining that deeper 24b troughs reflect removing two artificial stabilisers: the short-memory AR (rho_wtH=0.50→0.766) and the wrong-signed unemployment loading (alpha_wtH_u=0.30→0).

3. **S11_properties.tex** — Band text softened from "near the median of a 50-draw parameter-uncertainty band" to "within the 50-draw parameter-uncertainty band" (band was computed at 24a vintage).

---

## UNCHANGED (confirmed not touched)

- All four nominal Q4/Q5 peaks: pi_au -0.0640, pi_w -0.1275 @Q5, piQ -0.0875, pi_c -0.0815
- Year-ended CPI: -0.143 @Q4 / trough -0.215 @Q6
- Fiscal: +0.394 @Q4
- d2y_gap: -0.182 @Q9
- s_gap: -4.211 @Q13 (commodity), -0.624 @Q6 (monetary), -0.531 @Q17 (foreign demand)
- pi_au commodity: +0.112 @Q1
- i_10y peak: +0.019 @Q2
- U-gap peaks: unchanged (+0.105, +0.052, +0.115)
- Term-premium/TFP/cost-push IRF numbers
- ERPT numbers (0.143, 0.571, 0.805, etc.)
- C15/C16/C17 robustness sentences (ordering sentence preserved)
- k_K=0.514 mining capital elasticity (different parameter, not in delta list)
- 2026-07-24 date stamps (kept as-is; no "b" added since no explicit vintage ID strings were quoted as "24a")

---

## Build Output

```
Build successful: /Users/davidstephan/Documents/AUSPAC/documentation/rdp/main.pdf
```
All pre-existing layout warnings (Overfull/Underfull hbox, page boundary annotations) are unchanged from the 24a build. Zero new errors introduced.

---

## Spot-check (pdftotext)

```
pdftotext output.pdf - | grep -E "\-0\.369|\-0\.333|0\.766"
```

Results:
- `-0.369`: PRESENT (monetary trough, multiple locations)
- `-0.333`: ABSENT (not found anywhere in PDF output)
- `0.766`: PRESENT (rho_wtH parameter, S05 + S11 narrative)

Additional spot-checks confirmed:
- `+0.246 @Q39`: PRESENT (commodity yhat peak)
- `+0.599`: PRESENT (commodity ln_Q)
- `-0.415` and `-0.410`: PRESENT (HYBRID and full-MCE troughs)
- `-0.407`: PRESENT (VAR ln_Q trough)

---

## Addendum — verification pass and supplemental corrections (same day)

A second full-audit pass over the diff (against `dynare/CURRENT_IRF_PINS.txt`, header
`2026-07-24b`) confirmed all substitutions above and made seven further corrections,
followed by a rebuild:

1. `sections/S09_trade.tex` — residual "lifts it mildly positive at Q37" -> Q39
   (commodity gap-peak quarter, missed alongside the already-updated +0.246 @Q39).
2. `sections/S11_properties.tex` (tab:monetary_peaks note) — i_10y vintage-history note
   corrected: now reads "-0.017 %/q (2026-07-24b vintage; -0.014 at the 24a vintage)";
   the previous edit had kept "previously -0.015", skipping the 24a value.
3. `sections/S11_properties.tex` (C18 sentence) — dropped "confirming central-tendency
   stability"; now "sits within the 50-draw parameter-uncertainty band (fix-fleet C18;
   the band was computed at the earlier vintage)" per the softening rule.
4. Explicit pins-vintage citations next to changed numbers now quote "2026-07-24b":
   S11 (peaks-table note, commodity + foreign-demand figure notes), S09 (commodity
   paragraph), `tab_monetary_irf.tex`, `tab_s11_regime_comparison.tex`,
   `appendix/A_pac.tex`. Plain fix-fleet date stamps ("2026-07-24") and citations next
   to unchanged numbers (S07 wage pins, S08 nominal pins, S11 nominal-block sentence)
   left as-is. 7 "2026-07-24b" strings in the built PDF.
5. `appendix/B_parts/B03_consumption_and_income.tex` — eq. B.C.8 description no longer
   claims the income gap "responds to the unemployment gap"; now notes rho_wtH=0.766
   estimated and alpha_wtH_u zeroed (countercyclicality via transfer leg, eq. B.C.9).
6. `sections/S05_households.tex` — added "The transfer process remains calibrated."
   (the replaced sentence had covered both processes).
7. Rebuild via `build.sh` (tectonic): SUCCESS, zero LaTeX errors; only the pre-existing
   annotation/layout warnings.

Final spot-checks on the rebuilt PDF (note: pdftotext renders minus as U+2212, so grep
on digits): "0.369" present 25x incl. abstract; "0.333" and "0.358" fully ABSENT (no
vintage-history footnote retains them); "0.766" present 4x (S05, S11 narrative, App D,
B.C.8); "0.175"/"0.514" survive only as k_K=0.514 (mining capital elasticity, correctly
untouched); all unchanged sentinels (nominal Q4/Q5 peaks, year-ended CPI, fiscal +0.394,
s_gap -4.211, pi_au +0.112, d2y -0.182, i_10y +0.019 @Q2, @Q200 supply ratios) intact.
NOT committed, per instruction.
