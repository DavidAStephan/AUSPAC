# AUSPAC RDP Redesign — Master Design Document

**Status:** authoritative. Every drafting/tooling agent must follow this document. Where it conflicts
with the old paper (`documentation/paper_sections/`), THIS document wins on structure/format; the old
paper wins on facts/numbers (it is pinned to the current model, refreshed 2026-07-17).

**Sources of truth**
- Model: `dynare/au_pac.mod` (359 equations; pinned IRFs in `dynare/CURRENT_IRF_PINS.txt`)
- Estimates: `data/pac_blocks/results_*.mat`, curated tables in `documentation/paper_artifacts/`
- Equation/variable inventory: `documentation/rdp/_inventory/mod_chunk_*.md`
- Style briefs: `_design/style_frbdf.md`, `style_ecbmc_appendix.md`, `style_rba_rdp.md`, `style_ecbbase.md`

---

## 1. Document identity

- **Format:** RBA Research Discussion Paper. Title: *"AUSPAC: A Multi-Industry Semi-Structural
  Model of the Australian Economy"*. Placeholder identifier `RDP 2026-XX`.
- **Length target:** 60–80 pp main text + technical appendices (RDP ratio ≈ 3:1 main:appendix,
  but our Appendix B equation listing will be large; that is acceptable — ECB-MC's is 13 pp for
  one country block, ours covers ~359 equations, expect 30–40 pp).
- **Voice (RBA RDP conventions, from `style_rba_rdp.md`):** academic third person active ("We
  estimate…"). **No bullet points in main text.** No audit-trail voice — never "the previous
  draft", "superseded", "2026-06-25 fix". History goes to Appendix G (lineage) or is dropped.
  Integers 1–9 spelled out in prose; "per cent" in words in prose, `%` only on axes; en-dash
  ranges (1993:Q1–2023:Q4). Footnotes for technical qualifications.
- **Front matter:** title page; abstract (~100 words, 5 sentences, third person); JEL codes +
  Keywords centred below abstract; full ToC (3 levels). No non-technical summary.

## 2. Build architecture

- **Native LaTeX** (NOT markdown/pandoc). Tree:
  ```
  documentation/rdp/
    main.tex            % document shell: \input each section
    preamble.tex        % class setup, packages, macros (see §7)
    sections/S01_intro.tex … S12_conclusion.tex
    appendix/A_pac.tex, B_equations.tex, C_variables.tex, D_parameters.tex, E_data.tex
    figures/            % vector PDFs from MATLAB (exportgraphics)
    tables/             % generated booktabs .tex fragments, \input from sections
    refs.bib
  ```
- Compile: `tectonic main.tex` (biber-free: use natbib with .bbl or tectonic-supported biblatex —
  tooling agent verifies; fall back to manual thebibliography if needed).
- Generated tables are `\input`-able fragments produced by MATLAB/scripts so numbers stay
  regenerable — same doctrine as the old paper's artifacts.

## 3. Main-text skeleton

| # | Section | Content | Primary old-paper sources |
|---|---------|---------|---------------------------|
| 1 | Introduction | Motivation; the FR-BDF/ECB-MC semi-structural lineage; relation to MARTIN, DSGE-AUS; four contributions (industry split, PAC on AU data, 3-regime expectations, commodity trend/cycle); roadmap | 01, 02 |
| 2 | The model at a glance | Architecture prose overview (ECB-BASE §2 style, near-zero equations); five-way industry split; three expectation regimes; dimensions & stability; **Figure 1: transmission-channel flow schematic** (ECB-BASE Fig D.1 device, TikZ); notation table (FR-BDF §4.2 style) | 02, 03 |
| 3 | Expectations: the belief VAR and PAC | **EARLY, before behavioural blocks (FR-BDF §3 placement).** 3.1 companion belief-VAR specification with the estimated coefficient matrix shown explicitly (FR-BDF §3.1.1 device); 3.2 PAC framework summary + the m=1 MCE recursion (derivation → Appendix A); 3.3 **VAR-block IRFs** (rate shock, world-demand shock); 3.4 the three regimes (VAR / HYBRID / full-MCE) and what changes | 03, 15 (belief parts) |
| 4 | Supply side and potential output | Five-way GVA partition; CES core + factor FOCs; trend/potential; reconciliation identity | 04, 05 |
| 5 | Households | Consumption (permanent income, wealth, HtM); housing investment; housing credit/transactions | 06, 07 |
| 6 | Business investment | PAC spec, wp1044 comparison, the imposed-+1 PV restriction framing | 08, appendix G of old paper |
| 7 | Labour market and wages | Employment PAC; NAIRU/participation; wage Phillips (AENA); Beveridge layer | 05 (labour), 09 (wages) |
| 8 | Prices and deflators | VA-price PAC; CPI (piQ_dom); import/export deflators | 09 |
| 9 | Trade and the open economy | Exports/imports ECMs; FX/UIP + s_gap; commodity trend/cycle + Dutch-disease RER | 10, 11, 12 |
| 10 | Fiscal and monetary policy | Government block + debt rule; Taylor-on-u-gap; term structure | 13, 14, 15 |
| 11 | Model properties | IRF grids per shock (§6 shock list); regime comparison; **peer-model overlay figure** (vs MARTIN/RBA-DSGE where published numbers exist — ECB-BASE Fig D.4 device); optimal-control mode (brief) | 16, 17, 18 |
| 12 | Conclusion | — | 19 |

Appendices:
- **A. The PAC framework** — cost function, FOC, iterative OLS, growth-neutrality, m=1 recursion
  (ECB-BASE App A.1 pattern). Old sections 03, 23, 26 feed this.
- **B. Full equation listing** — ECB-MC App E pattern adapted: grouped by ALL-CAPS block heading
  with mini-ToC; equations **rendered in LaTeX math** (not code), numbered (B1)…(Bn); symbolic
  parameters (no numeric values — those live in Appendix D); behavioural equations end with a
  residual term, identities do not (the ECB-MC distinction). Block taxonomy in §5 below.
- **C. Variable glossary** — ECB-MC App F pattern plus units: long table, columns
  `Symbol | Code name | Description | Units`, alphabetical within Endogenous then Exogenous.
  **Every** variable in the model appears.
- **D. Parameter values** — `Parameter | Description | Value | Status` where Status ∈
  {Estimated (method, sample), Calibrated (source), Imposed (theory)}. RDP calibration-table style.
- **E. Data** — series, ABS/RBA catalogue numbers, transformations. From `data/DATA_DICTIONARY.md`.
- **F. Solution and diagnostics** — BK verification by regime, eigenvalue bounds, units doctrine.

## 4. The per-equation template (main text)

Every principal behavioural equation follows the FR-BDF four-block pattern (bold lead-ins, no
extra heading level), blended with ECB-BASE's split estimation table:

1. **Variables.** Mini-table: `Notation | Description | Units` for symbols in this sub-section.
2. **Target.** Economic rationale prose → displayed numbered long-run equation.
3. **Short-run equation.** Displayed numbered PAC/ECM equation → estimation table, two-panel
   ECB-BASE style: upper panel *Target*, lower panel *Dynamic error-correction equation*;
   columns `Parameter | Description | Estimate | s.e.`; calibrated rows blank s.e.; R², sample
   below the bottom rule (not table rows).
4. **Expectations.** Which PV terms enter, belief-VAR loading, one policy-function table where
   informative (FR-BDF style: state vector rows, s.e. in brackets in cells).
5. **Dynamic contributions.** Stacked-bar decomposition figure of the equation's fitted Δ into
   RHS-term contributions over history, actual outturn as overlaid line (FR-BDF device,
   RBA styling). One per principal equation: consumption, housing inv, business inv, employment,
   VA price, wage Phillips, exports, imports.

Principal-equation set for the full template: the 8 above. Secondary behavioural equations get
blocks 2–3 only. Identities are stated inline or deferred to Appendix B.

## 5. Appendix B block taxonomy

Group the 359 equations under these ALL-CAPS headings (assign by equation name prefix + old-paper
chapter; the equation-database merger implements this):
`EXPECTATIONS AND BELIEFS` (belief VAR, h-vectors, pv_*), `POTENTIAL AND SUPPLY` (CES, trends,
Q^N), `LABOUR MARKET` (n_*, u_*, participation, Beveridge), `CONSUMPTION AND INCOME` (c_*, yh_*,
wealth, property income), `HOUSING` (ih_*, ph_*, credit), `BUSINESS INVESTMENT` (ib_*, K, Tobin-Q,
WACC), `WAGES AND PRICES` (pi_w, piQ, pi_c, deflators), `TRADE` (x_*, m_*, trade prices),
`FX AND COMMODITY` (s_gap, uip, pcom_*, RER), `FISCAL` (g_*, tax, debt), `MONETARY AND FINANCIAL`
(Taylor, term structure, spreads, credit), `NATIONAL ACCOUNTS IDENTITIES` (GDP builds,
reconciliation), `EXOGENOUS PROCESSES` (AR shocks, foreign).

## 6. Figures programme

All figures: MATLAB → `exportgraphics(…,'.pdf','ContentType','vector')`, RBA style per
`style_rba_rdp.md`: centred bold `Figure N: Title` (set in LaTeX caption, not baked into the
image), panel titles plain top-left, y-unit (`%` / `ppt`) top-left outside axis, `Quarters`
x-label for IRFs, direct line labels not legend boxes where feasible, `Note:` below via LaTeX.

- F1: transmission schematic (TikZ, drafted directly in LaTeX).
- F2–F3: belief-VAR IRFs (rate shock; world-demand shock) — small multi-panel.
- F4–F11: dynamic-contribution decompositions ×8 (per §4.5).
- F12–F18: model IRF grids, one per shock: monetary 100bp, term premium 100bp, foreign demand
  1pp, government 1pp, commodity 10%, cost-push 1pp, TFP 1% — 3×4 panels, 40-quarter horizon,
  production-VAR baseline; monetary figure additionally overlays HYBRID and full-MCE lines
  (regime comparison in one panel set).
- F19: peer overlay for the monetary shock (AUSPAC vs published MARTIN and RBA-DSGE responses).
- Numbers must match `CURRENT_IRF_PINS.txt` (H=200 authoritative; NEVER re-derive pins from
  `paper_irf_peaks.txt` — it truncates at 40 quarters).

## 7. LaTeX conventions

- `\documentclass[11pt,a4paper]{article}`; geometry ~2.5cm margins; `amsmath, amssymb, booktabs,
  longtable, graphicx, caption, hyperref, natbib (or biblatex if tectonic-clean), tikz, siunitx`.
- Equations: `equation`/`align`, continuous numbering (1)…(N) in main text; per-appendix (A1),
  (B1)… via `\numberwithin{equation}{section}` reset in appendix. Multi-line: align on `=`.
- Tables: booktabs three-rule; caption ABOVE (`Table N: Title`, bold, centred); no vertical
  rules; decimal-aligned numeric columns (siunitx `S` columns).
- Figure captions BELOW, bold `Figure N: Title`; `Note:` lines flush left beneath.
- Notation (FR-BDF §4.2 adapted — declare once in §2): lower-case = log; bar = trend; hat = gap
  (x̂ = x − x̄); asterisk = target; PV_t(·) = present value on date-t beliefs; Greek = parameters;
  sector subscripts m (mining), nm (non-mining market), nmk (non-market), dw (dwellings),
  ag (agriculture). Map code names → symbols consistently (glossary carries the mapping).

## 8. Fact discipline

Numbers (coefficients, IRF peaks, dimensions) are transcribed from the current pinned sources,
never invented and never taken from the reference papers. Every IRF number cross-checked against
`CURRENT_IRF_PINS.txt`. Every coefficient against `documentation/paper_artifacts/table_*.txt` or
`results_*.mat`. Where the old paper flags something `[GT?]` or `[assumed-absent]`, keep the
flag or resolve it — do not silently launder uncertainty.
