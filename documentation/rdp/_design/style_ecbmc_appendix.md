# ECB-MC (WP3119) Style Brief: Appendix Conventions for the AUSPAC RDP

**Source:** Angelini, Bokan, Ciccarelli, Lalik & Zimic (2024), "The ECB-Multi Country Model: A semi-structural model for forecasting and policy analysis for the largest euro area countries," ECB Working Paper No 3119.

**Purpose of this document:** Concrete formatting rules for the AUSPAC RDP technical appendix. Every claim below is keyed to a specific page in WP3119.

---

## 1. Overall Appendix Architecture

The paper has **six appendices** (pp. 34-84), lettered A through F. Their roles and page ranges are:

| Appendix | Title | Pages | Role |
|---|---|---|---|
| A | The model's structure | 34-54 | Mathematical derivations, numbered LaTeX equations, sub-block structure |
| B | VAR expectations | 54-58 | Matrix algebra for VAR, estimation (Gibbs) |
| C | Estimation results of selected blocks | 58-62 | Parameter tables with Est./SE columns per country |
| D | Basic Model Elasticities | 63-67 | IRF figures only, no equation text |
| E | List of Model Equations | 68-80 | **Full code-style equation dump** (Dynare/EViews syntax, Germany block only) |
| F | List of Model Variables | 81-84 | **Two-column variable glossary table** (symbol + description) |

The main text (pp. 5-33) has **four numbered sections** (Introduction, Overview, Forecasting, Conclusion) and defers all structural details to the appendix. The sentence bridging them is (p. 15, fn. 7): "A selected sample of the estimated coefficients is reported in the Appendix where we also report the full list of model equations and variables."

---

## 2. Appendix E — List of Model Equations (pp. 68-80)

### 2.1 Opening statement

Appendix E opens with a single-paragraph preface (p. 68):

> "As a way of example of the model structure and its richness, in the next pages we report the full list of equations of the German block (DE). The other country-blocks are structurally identical (possibly with minor country-specific characteristics reflected in some equations) and differ clearly in the parameter estimates."

**Implication for AUSPAC:** The equation listing is explicitly framed as a *representative* block (Germany only), not a full multi-country dump. The AUSPAC version can follow the same convention: list one representative model run (e.g., the single-country core) and note that the industry-split blocks are structurally analogous.

### 2.2 Organisation by block — the table of contents (p. 69)

Appendix E begins with a hyperlinked **table of contents** listing the block names as a bulleted outline:

```
Model Blocks
  • Business
  • Closure
  • Consumption
  • Country-premium
  • Financial-nfa
  • Hicp
  • Houseprice
  • Inventories
  • Labour
  • Nfa
  • Price
  • Production
  • Property-income
  • Residential
  • Trade
  • Wage
  • Wapro
  • Wealth
The list of Exogenous Variables
```

**Rule:** Block names are ALL-CAPS bold headings in the rendered output (e.g., **BUSINESS**, **CONSUMPTION**, etc.). Each block occupies its own headed section, separated by a horizontal rule. There is no sub-numbering within each block — the headings are flat labels.

### 2.3 Equation format within each block

Equations are presented in **code-style syntax**, not mathematical LaTeX. The format used throughout pp. 69-80 is:

```
VARIABLE_NAME = rhs_expression
    + continuation_line
    + continuation_line
    +res_VARNAME
```

Key formatting rules observed:

- **Left-hand side:** All-caps variable name with country prefix (e.g., `DE_BUSINESS_PAC_PE`, `DE_HH_CON`). The `=` sign directly follows the variable name.
- **Continuation lines:** Indented with `+` or `-` operators at the start. Long PAC expectation sums wrap across many lines (e.g., the `DE_BUSINESS_PAC_PE` block spans ~30 continuation lines on p. 69).
- **Residuals:** Every behavioural equation ends with `+res_VARNAME` (e.g., `+res_DE_BU_ITR`, `+res_DE_HH_COR`). Definitional identities have **no residual term**.
- **Differences:** First differences are written as `diff(log(X))` or `dlog(X)`, not `Δ`.
- **Lags:** Written as `X(-1)`, `X(-2)`, etc. in EViews/Dynare convention.
- **Expectations:** PAC expectation terms are expanded in-line as large sums of VAR coefficients multiplied by lagged VAR variables, e.g.:
  ```
  DE_BUSINESS_PAC_PE = hl_pac_business_eq0_var_U2_A_YED_lag_1*U2_A_YED(-1)
      +hl_pac_business_eq0_var_U2_G_YER_lag_1*U2_G_YER(-1)
      ...
  ```
  The prefix `hl_pac_<block>_eq0_var_<varname>_lag_<k>` encodes the block, equation index, variable name, and lag.

### 2.4 Distinguishing behavioural equations from identities

There is **no explicit typographic marker** (bold, italic, box) separating behavioural equations from identities within a block. The distinction is implicit:

- **Behavioural equations:** Have a `+res_VARNAME` terminator and typically a `diff(log(...))` or PAC-form left-hand side.
- **Identities / definitional equations:** Use simple arithmetic linking levels, e.g.:
  ```
  DE_BU_ITN = DE_GO_ITR+DE_BU_ITR+DE_HH_IHR
  DE_IVN = DE_YEN-DE_HH_CON-DE_GO_CON-DE_ITN-DE_XTN+DE_MTN+res_DE_IVN
  ```
  Some identities also carry a `+res_` term when they serve as accounting closures that absorb residuals; these are distinguishable only by their purely additive structure (no lags, no ECM terms).

**Rule for AUSPAC:** Use the same convention — no special marker. Readers infer identity vs. behavioural from structural form.

### 2.5 Parameter values in Appendix E

**No numerical parameter values appear in Appendix E.** All estimated parameters are represented by symbolic names (e.g., `de_ecm_snr`, `de_bu_ir_pac_de_bu_ir_l1`, `gamma_business`). Numerical estimates are reserved for:
- Appendix C (selected parameter tables, pp. 58-62): presented in separate tables with Est. and SE columns.
- In-line in Appendix A for calibrated constants that are imposed (e.g., `0.975*DE_HGPDR(-1)`, `0.9375*DE_Q16_S_RPPD(-1)`).

**Exception:** Calibrated constants that are pure numbers (not estimated) appear directly in the equation code in Appendix E. For example (p. 76):
```
DE_Q16_S_RPPD = (log(DE_S_RPPD)-log(DE_S_RPPD(-1)))*100/16+0.9375*DE_Q16_S_RPPD(-1)
DE_HH_U_IHR = 400*(0.034+DE_HH_L_IHN/400-DE_EHIC/400-DE_S_TIH/4-DE_Q16_S_RPPD*0.4/100)
```
These are pure mechanics/unit conversions, not behavioural parameters.

### 2.6 Exogenous variable list (p. 80)

After the equation blocks, Appendix E ends with a section titled **"The list of Exogenous Variables"** formatted as a three-column inline table: `Exogenous Variable Name    Description    Blockname`. In the actual PDF the description column is minimal (many entries left blank), and blockname is omitted for most. This is a flat alphabetically-sorted list of variable codes, one per line.

---

## 3. Appendix F — List of Model Variables (pp. 81-84)

### 3.1 Opening statement (p. 81)

> "In the next pages we provide the full list of variables of the German block (DE) with a brief description."

Again Germany-only, one representative block.

### 3.2 Table format

The glossary is a **two-panel table** (two side-by-side pairs of columns) filling each page. The column structure per panel is:

| Variable | Description |
|---|---|
| `DE_A_C_CEN` | Annual Growth of compensation per employee nominal |
| `DE_A_C_CER` | Annual Growth of compensation per employee real |
| ... | ... |

- **Two panels per page** — left panel and right panel each with Variable + Description columns. This gives approximately 4 columns total per page.
- **No unit column, no source column, no endog/exog flag.**
- **Ordering:** Roughly alphabetical by variable code within the DE prefix. No grouping by block.
- **Descriptions:** Plain English, often long (multi-line cells for complex NA variables). For example: `DE_CEN` gets a multi-sentence description citing the SNA/ESA accounting standard (p. 82).
- **No separation** between endogenous and exogenous variables — they are interleaved alphabetically.

### 3.3 Exogenous vs. endogenous distinction

Exogenous variables are **not typographically distinguished** in Appendix F. The separate exogenous list at the end of Appendix E (p. 80) provides the only explicit segregation, and it is by code name only (no description there).

**Rule for AUSPAC:** Either (a) follow ECB-MC exactly — one alphabetical table, no separation — or (b) add an "Endo/Exo" flag column, which ECB-MC does not use but which would be a clear improvement for the RDP audience.

---

## 4. How the Main Text Cross-References the Appendix

The cross-referencing pattern in WP3119 is **light and delegating**:

1. **Section 2.1 overview** (p. 8): "We report here the main characteristics of each block and in the appendix a more detailed account of the main equations, as well as a full list of model equations and variables."

2. **Footnote 7** (p. 15): "In an interactive web-type page of the model we will also report a list of codes from the ECB's Data Portal indicating, when available, the time series used for estimation... A selected sample of the estimated coefficients is reported in the Appendix where we also report the full list of model equations and variables."

3. **Within-section cross-references to Appendix A subsections** are used frequently in the main text. For example (p. 48): "see figure 2 in section 2.1" and (p. 50): "Real housing capital, KH, is specified in the Residential Investment block in Section A.1.2." The format is `Section A.1.2` (capital A, dot-separated sub-numbering).

4. **Cross-references to Appendix B** for VAR details: "For detailed exposition of the VAR setup and the estimation, please see Appendix B." (p. 18)

5. **Cross-references to Appendix C** for estimation results: done inline within Section 2 for the specific tables (Tables 1-5).

**Pattern:** Main text describes the economic motivation and gives the key LaTeX equations (in Appendix A). The code-level equation list (Appendix E) and the variable glossary (Appendix F) are referenced only once, generically, in fn. 7. They are treated as reference material, not as objects the reader is directed to read sequentially.

**Rule for AUSPAC:** Cross-reference the technical appendix generically in the introduction/overview section. Use `Section A.x.y` format for specific within-appendix navigation. Reserve the equation listing for reference appendix material, not inline narrative.

---

## 5. Calibrated vs. Estimated Parameters — Conventions

WP3119 states the general rule explicitly (p. 14):

> "The general rule is that the parameters of the target variables are mostly calibrated based on theory and micro evidence, while the coefficients of the dynamic adjustment are data driven and are estimated."

### 5.1 Marking in Appendix A (theoretical appendix)

In Appendix A, parameters are displayed symbolically in LaTeX equations (eqs. 5-65) with no inline calibrated/estimated flag. The distinction is stated in surrounding prose.

### 5.2 Marking in Appendix C (estimation results tables)

Appendix C Tables 1-5 (pp. 59-62) use the following convention:

- **Asterisk (*) on an estimate** denotes calibrated (not estimated). Table note: "Estimates with a \* are either calibrated or follow by construction identities."
- Two sub-tables per equation: **Target** (long-run parameters) and **Dynamic PAC Equation** (short-run parameters).
- Columns: `Parameter | Description | DE Est. | DE SE | FR Est. | FR SE | IT Est. | IT SE | ES Est. | ES SE | NL Est. | NL SE`
- No colour coding. No separate "Calibrated" column — the asterisk on the point estimate serves as the flag.

**Rule for AUSPAC:** Use the asterisk-on-estimate convention. A table note reading "Parameters marked \* are calibrated (not estimated)" is sufficient.

### 5.3 Marking in Appendix E (code listing)

No distinction between calibrated and estimated parameters is made in Appendix E. All parameters — whether estimated or calibrated — appear as symbolic names (e.g., `de_ecm_snr`, `gamma_business`). The only exception is pure numeric constants (see §2.5 above), which are written as literal numbers.

---

## 6. Main-Text Block Chapter Structure (Appendix A, pp. 34-54)

Each block in Appendix A follows a consistent per-block template:

```
A.x  <Block Name>       (e.g., "A.1 The demand block", p. 34)
  A.x.y  <Sub-block>   (e.g., "A.1.1 Household consumption", p. 34)
    [bold lead-in:]  <Component name>   (e.g., "Business investment:", p. 36)
      [Motivation paragraph]
      [Theory-based target equation — numbered]
      [Short-run PAC/ECM dynamic equation — numbered]
      [Prose explaining key parameters]
```

The three-level hierarchy is:

1. **Block** (A.1, A.2, A.3): demand, supply, financial
2. **Sub-block** (A.1.1, A.1.2, A.1.3, A.1.4): consumption, investment, government, trade
3. **Component** (bold sentence-case lead-in): business investment, residential investment, trade volumes, trade deflators, etc.

Within each component, the standard pattern is:
- First give the **long-run target equation** (e.g., eq. 10 for target capital stock, eq. 11 for target investment, eq. 16 for target imports).
- Then give the **short-run PAC dynamic equation** (e.g., eq. 12 for investment dynamics, eq. 17 for import dynamics).
- Equations are numbered sequentially across the entire appendix (eqs. 5-65 in Appendix A; eqs. 66+ in Appendix B).

Identities are also numbered inline when introduced (e.g., eq. 50 for household wealth, eq. 51 for housing wealth stock, eq. 53 for property income identity).

**No separate "identities" section exists.** Identities are interspersed within the relevant block's sub-section alongside behavioural equations.

---

## 7. Cross-Block Formatting Notes

- **Capital letters for level variables, lower-case for log:** Stated explicitly at p. 34 — "We use capital letters to denote the variables in levels, while small letters refer to logarithmic transformation."
- **Country prefixes:** In Appendix E, every Germany-block variable carries `DE_` prefix. In Appendix A, variables are written generically (no country prefix) since the mathematical derivation is common. This is the key distinction between the theoretical appendix (A) and the code appendix (E).
- **Equation numbering:** In Appendix A, equations are numbered (1), (2), ... sequentially. In Appendix E, there are **no equation numbers** — only variable names serving as labels.
- **Residuals:** In Appendix A prose, residuals are written as $\epsilon_t^C$, $e_t^{ib}$, etc. (LaTeX superscript notation). In Appendix E they appear as `+res_DE_HH_COR`, `+res_DE_BU_ITR` (code notation).

---

## 8. Recommended Adaptation for AUSPAC RDP

| ECB-MC convention | AUSPAC adaptation |
|---|---|
| Appendix E: code listing, Germany block only, no equation numbers | Adopt: code listing using Dynare `.mod` syntax, AUSPAC single-country block, no equation numbers |
| Appendix F: two-panel alphabetical table, Variable + Description only | Adopt as minimum; consider adding Endo/Exo flag column (improvement) |
| No calibrated/estimated marker in code listing | Adopt: no marker in code; use asterisk convention in parameter tables |
| Main text cross-references appendix generically once | Adopt: one bridging sentence in §2 overview pointing to App E/F |
| Asterisk on calibrated estimates in parameter tables | Adopt exactly |
| Identities interspersed within blocks, no separate identity section | Adopt: do not create a separate identity appendix |
| No separate "industry" blocks in ECB-MC (single-country Cobb-Douglas) | AUSPAC departure: add industry-block headings (MINING, NON-MINING-MARKET, NON-MARKET) within the demand and supply sub-blocks of App E |

---

*Brief compiled from direct reading of ECB WP3119, pages 5-84. All page citations are to the PDF page (footer page number). Prepared for AUSPAC RDP design, 2026-07-19.*
