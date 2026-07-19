# Style brief: FR-BDF (WP736) as structural template for AUSPAC RDP

Source: Lemoine, Turunen, Chahad, Lepetit, Zhutova, Aldama, Clerc & Laffargue (2019),
"The FR-BDF Model and an Assessment of Monetary Policy Transmission in France",
Banque de France Working Paper #736, October 2019. ~140pp.
All page citations below are physical PDF pages as returned by the Read tool.

---

## 1. Overall section architecture

The paper runs to 7 numbered sections plus one appendix. The table of contents occupies
pages 5–6 of the PDF.

```
1  Introduction                                               p. 7  (PDF p.7)
2  Bird's-eye view of the model                              p. 8  (PDF p.8)
     2.1  Role of expectations in PAC framework
     2.2  Expectations formation
     2.3  Supply, value added price and labour market
     2.4  Demand components and their deflators
     2.5  Financial block
     2.6  Accounting framework and public finances
     2.7  Long run of the model
     2.8  Estimation
3  Expectation formation and the polynomial adjustment costs  p. 15
     3.1  Expectations formation
          3.1.1  Specification of the expectation satellite model (E-SAT)
          3.1.2  Estimation of the core of E-SAT
          3.1.3  Estimation results and impulse responses
     3.2  Microfoundations for the PAC framework
          3.2.1  Cost functions and rational error-correction equations
          3.2.2  Constraint for ensuring growth neutrality
     3.3  Computation of present values
          3.3.1  PV of expected changes in the target in PAC equations
          3.3.2  PVs with a constant discount factor
4  Model specification and estimation                         p. 29
     4.1  Estimation approach
     4.2  Notation
     4.3  Supply block
          4.3.1  Theoretical framework of market branches' supply
          4.3.2  Equilibrium of the supply of market branches
          4.3.3  Long run output in FR-BDF
     4.4  Value added price of market branches
     4.5  Labour market
          4.5.1  Labour supply
          4.5.2  Labour demand
     4.6  Demand block
          4.6.1  Household consumption
          4.6.2  Business investment
          4.6.3  Household investment
          4.6.4  External trade
     4.7  Demand deflators (6 sub-blocks)
     4.8  Financial block (5 sub-blocks)
     4.9  Trends
     4.10 Accounting framework and public finances
     4.11 Model changes for conditional projections within BMPE exercises
5  Main model properties under VAR-based expectations         p. 102
     5.1  Long run convergence in unconditional simulations
     5.2  Impulse responses (7 shocks)
6  Monetary policy transmission under different expectation assumptions  p. 116
     6.1  Alternative MCE version
     6.2  Monetary policy shock
     6.3  Forward guidance
     6.4  Asset purchase programmes
7  Conclusion                                                 p. 131
A  Appendix                                                   p. 136
     A.1  Stability conditions, E-SAT model
     A.2  Implications for the term premium, E-SAT model
     A.3  Additional figures
```

### Key architectural observation: E-SAT placement

The E-SAT satellite (their expectations VAR) is introduced in **Section 3, not Section 4**.
It appears **before** the main model specification. Section 3 occupies pp. 15–28 of the
paper body (PDF pp. 19–32). The logic: agents use E-SAT to form expectations; the PAC
microfoundations then show how those expectations enter behavioural equations; the
behavioural equations themselves come in Section 4. This is the canonical FR-BDF/FRB-US
ordering and should be replicated in AUSPAC RDP.

#### What Section 3 (E-SAT) contains

- **Section 3.1.1** (PDF p.19–20): Specification. The core of E-SAT is stated as a
  system of **8 structural equations** (IS curves for France and EA, Phillips curves,
  Taylor rule, long-run anchor processes). The equations are set out in a single
  displayed block — not individually numbered — written in lag-operator form
  `(1 − λL)x_t = ...`. The A and B matrices of the VAR representation
  (`AZ_t = BZ_{t−1} + ε_t`) are displayed explicitly as full 9×9 matrices.

- **Section 3.1.2** (PDF p.21): Estimation methodology. Bayesian. The prior
  distributions and posterior moments are given in **Table 3.1.1** (PDF p.23):
  columns = Prior distribution | Mode | St Dev | Mean | 10% | 90%. This is the
  principal Bayesian parameter table. A separate **Table 3.1.2** shows posterior
  variance decomposition (in %). **Table 3.1.3** shows calibrated vs. estimated
  long-run anchor parameters.

- **Section 3.1.3** (PDF p.24–26): Estimation results and IRFs for E-SAT itself.
  **Figure 3.1.1** shows the time series used for E-SAT estimation (6-panel,
  raw data + long-run expectations overlay, blue dashed / orange solid). The VAR
  IRFs to an interest rate shock and an EA output gap shock are shown in
  **Figures 3.1.2** and **3.1.3** respectively. Each is a multi-panel grid of
  line plots (5 panels for Fig 3.1.2, 4 panels for Fig 3.1.3), horizon 100
  quarters, y-axis in annualised percentage points or percentage. No confidence
  bands are shown for E-SAT IRFs.

The E-SAT VAR is **not** presented as a standalone appendix; it is fully integrated
into the body text as the first substantive technical chapter.

---

## 2. Per-equation presentation pattern

Every behavioural block in Section 4 follows a **strictly uniform template**:

### Step 1: Variables table (always first)

Each sub-section opens with a numbered table listing all variables used. Format:

```
Table X.X.X: Variables used in section X.X.X

Notation    Description
──────────────────────────────────────────────
x_t         Full English description, units in parentheses
...
E-SAT       See Table 4.2.1
```

Examples: Table 4.6.1 (consumption, PDF p.58), Table 4.6.8 (business investment,
PDF p.64), Table 4.5.4 (labour demand, PDF p.53), Table 4.3.1 (supply, PDF p.35).
The E-SAT row always cross-references Table 4.2.1 rather than re-listing VAR variables.

### Step 2: Target equation

A bold-face subsection heading "**Target**" introduces the long-run desired level.
A short paragraph describes the theoretical derivation. A single numbered displayed
equation gives the target. Example (consumption, eq. 59, PDF p.57):

```
c*_t = α_0 + PV(y_H)_{t|t−1} + α_1(r_{LH,t} − (ī_t − π̄_t))     (59)
```

Coefficient values from the estimation are stated directly in the prose: "estimated
as −0.16 and −0.95 respectively" — they are **not** put in a table for the target
equation when the target is calibrated or has a small number of free parameters.
If the target has OLS-estimated coefficients those get their own table (e.g.,
Table 4.6.14 for household investment target, PDF p.69).

### Step 3: Short-run (PAC) equation

A bold-face subsection heading "**Short run equation**" introduces the ECM/PAC.
One paragraph of verbal description is followed by the displayed equation. Example
(consumption, eq. 61, PDF p.58–59):

```
Δc_t = β_0(c*_{t−1} − c_{t−1})
        + β_1 Δc_{t−1}
        + PV²(y_H − ȳ)_{t|t−1}
        + α_1(PV(r_{LH})_{t|t−1} − (PV(ī)_{t|t−1} − PV(π̄)_{t|t−1}))
        + (1−β_1)(Δ(ȳ_t) − Δ(y_{H,t} − ȳ_t))
        + β_2 Δȳ_t + β_3(Δr_{LH,t} − (Δī_t − Δπ̄_t))
        + β_4 δ_{prime}                                               (61)
```

Immediately following the equation, a small table gives OLS estimates:

```
Table X.X.X: Coefficients and standard errors of the short run equation for ...

Coefficient    Estimate    s.e.
β_0            0.12        0.05
β_1           −0.08        0.09
...
R² = 0.54
```

Three columns only: **Coefficient** (symbol), **Estimate** (numeric), **s.e.** (numeric).
R² is given below the table rule, not in a separate row. No t-statistics, no sample
dates, no information criteria in the table itself — those appear in prose if at all.
Sample dates are stated in surrounding text.

### Step 4: Expectations block

A bold-face heading "**Expectations**" introduces the policy functions and auxiliary
equations used to compute present-value terms. These are given as further numbered
tables, one per expectation term. The tables have the format:

```
Table X.X.X: Coefficients of the policy function [and auxiliary equation] for ...

VAR model [variable]    Policy function    [Auxiliary equation]
                        PV(x)_{t|t−1}      x_t
────────────────────────────────────────────────────────────────
ŷ_{t−1}                 0.035
ī_{t−1} − ī̄_{t−1}       −0.101
...
Note: standard errors in brackets. R² = 0.90 for auxiliary equation.
```

Each row is a VAR-state variable. Standard errors appear in brackets in the cell,
not in a separate column. The note at the bottom of the table reports the R² of
each auxiliary equation.

### Step 5: Dynamic contributions figure

A bold-face heading "**Dynamic contributions**" followed by discussion of Figure X.X.X.
Every behavioural equation gets exactly one dynamic-contributions chart.

**Chart format** (uniform across all equations):
- Chart type: **stacked bar chart** with an overlaid **solid blue line** (the actual
  growth rate of the LHS variable).
- x-axis: calendar time (quarterly, labelled in years, e.g. "1998 2000 2002 ...").
- y-axis: percentage points of the quarter-on-quarter growth rate of the LHS variable.
  Both left and right axis tick marks are shown (mirror axis).
- Legend: multi-item colour legend below the chart. Each term in the short-run
  equation gets its own colour/bar. The actual outcome is always shown as a solid
  blue line (never a bar) regardless of sign.
- No confidence intervals on the dynamic contributions charts.

Examples:
- Figure 4.6.1 (consumption, PDF p.63): 10 legend items including "Consumption target",
  "Change in interest rate gap", "Expectation of interest rate gap",
  "Expected change of income-output ratio", "Change in long run output",
  "Change in output gap", "Prime dummy", "Residual", "Change in target for
  income-output ratio", "Consumption growth" (blue line).
- Figure 4.5.2 (wage inflation, PDF p.52): 8 legend items including "Consumption
  inflation", "Nominal efficient minimum wage", "Unemployment expectations",
  "Long-run anchor of inflation", "Efficiency trend", "Residual", "Wage inflation"
  (blue line).
- Figure 4.6.2 (business investment, PDF p.68): 9 legend items including "User cost
  of capital", "Business output growth", "Expected business output growth",
  "Expected user cost of capital", "Growth of potential output",
  "Trend growth of user cost of capital", "Residual", "Investment growth" (blue line).

---

## 3. IRF presentation (Section 5)

### Structure

Section 5.2 presents **7 impulse responses** (PDF pp. 108–117):
1. Short-term interest rate shock (+100bp annualised, one period)
2. Term premium shock (+100bp)
3. Foreign demand shock (+1%, persistence ρ=0.9)
4. Government spending shock (+1% of GDP, persistence ρ=0.9)
5. Oil price shock (+10%)
6. Cost-push shock (+1% VA price on impact)
7. Labour efficiency shock

### Panel layout (Figures 5.2.1–5.2.7)

Each IRF figure is a **5-row × 3-column = 15-panel grid** of small line plots.
The standard panel set for a demand shock (e.g. Figure 5.2.1, PDF p.109) is:

```
Row 1:  Real GDP (% dev) | Real private consumption (% dev) | Real business investment (% dev)
Row 2:  Real household investment (% dev) | Real exports (% dev) | Real imports (% dev)
Row 3:  Trade balance/GDP (pp dev) | Unemployment rate (pp dev) | Consumption price inflation (y-o-y, pp dev)
Row 4:  VA price inflation (y-o-y, pp dev) | Wage inflation (y-o-y, pp dev) | Short-term nominal rate (y-o-y, pp dev)
Row 5:  Long-term nominal rate (y-o-y, pp dev) | Nominal eff. exchange rate (% dev) | Real eff. exchange rate (% dev)
```

Supply shocks substitute some panels (e.g. government spending shock adds
"Government consumption/GDP (pp dev)" and "Social transfers/long-run GDP (pp dev)";
the foreign demand shock adds "Foreign demand (% dev)").

### IRF units

- Real quantity variables: % deviation from baseline.
- Ratios (trade balance/GDP, social transfers/LR GDP): pp absolute deviation.
- Inflation rates: year-on-year, pp absolute deviation.
- Interest rates: year-on-year, pp absolute deviation.
- Exchange rates: % deviation.

### IRF horizon

All IRFs use a **50-quarter horizon** (x-axis runs from roughly quarter 4 to quarter
50, with tick labels at 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48). The label
text on x-axis panels is suppressed for all but the bottom row. Each panel has
mirrored left/right axis scales.

### IRF styling

- Single solid blue line per panel. No confidence bands. No legend within each
  panel (variable name is the panel title, set in small roman above the chart box).
- Horizontal zero line visible as grid. Grid lines are light grey.
- Panel titles are given in a small-caps or roman font directly above the plot area,
  e.g. "Real GDP (% deviation)".
- All panels within one figure share identical x-axis range; y-axis is variable-
  specific and auto-scaled with the same scale on left and right.

### IRF computation method (stated in §5.2, PDF p.108)

IRFs are computed as the difference between an "alternative" unconditional simulation
(shock applied at a date far into the future, 2150Q1 in a 2018Q1–2300Q1 baseline)
and the baseline. This avoids contamination from initial-condition effects.

---

## 4. Table and figure styling conventions

### Tables

- **Rules**: Three-line style. Top rule (thick), header-separator rule (thin),
  bottom rule (thick). No vertical rules. Internal rules used sparingly (only to
  separate sub-groups of columns when there are two main column groups, e.g.,
  "Prior distribution" and "Posterior distribution" in Table 3.1.1).
- **Caption format**: "**Table X.X.X:**  Description in sentence case." Caption
  is set flush-left above the table body. Bold table number, colon, then plain text.
- **Numbering**: Hierarchical X.Y.Z using the enclosing section and sub-section.
  E.g. Table 4.6.2 is the second table in section 4.6.
- **Column headers**: Set in **bold** for the first column (Notation, Coefficient,
  VAR model). Subsequent headers are in roman.
- **Footnotes/notes**: Set as "Note:" (or bullet points) below the bottom rule,
  in slightly smaller type. R² values for auxiliary equations are placed as notes.

### Figures

- **Caption format**: "**Figure X.X.X:**  Description in sentence case." Caption is
  set centred below the figure body (unlike tables which have captions above).
- **Numbering**: Same hierarchical convention as tables.
- **Note text**: Additional explanatory notes appear below the caption in smaller
  type, preceded by "Note:".

### Section headings

- Numbered section headings (1, 2, 3...) are set in a serif font, LARGE, with
  section number and title.
- Sub-section headings (4.6.1) are smaller.
- Within a sub-section, **bold lead-in words** ("**Target**", "**Short run equation**",
  "**Expectations**", "**Dynamic contributions**", "**Production function technology**",
  "**Input demand and factor price frontier**") are used instead of further numbered
  headings. This avoids a 4th level of heading numbering.

---

## 5. Notation conventions

Source: Section 4.2, PDF p.30.

### General rules (all stated explicitly in §4.2)

| Convention | Rule |
|---|---|
| Logarithms | **Lower-case letters**. `c_t` = log household consumption `C_t`. |
| Rates / ratios | **Greek letters** or dedicated italic, e.g. `i_t` for interest rate, `wacc_t` for WACC, `τ` for other rates/ratios. |
| Long-run trend ("bar") | Over-bar: `ȳ_t`, `π̄_t`, `ī_t`. |
| Gap ("hat") | Hat: `ŷ_t`, `û_t`, `π̂_t`. Defined as `x̂_t = x_t − x̄_t`. |
| Present value operator | `PV(x)_{t|t−k}`: expectation of discounted future sum of `x`, formed at time `t` using information at `t−k`. Subscript timing is explicit: first index = date of variable, second = information set date. |
| Inflation | `π_{subscript,t}`, e.g. `π_{Q,t}` for VA price inflation, `π_{C,t}` for CPI. Long-run trend = `π̄`. |
| Sector subscripts | Capital letter subscripts: `H` = households, `B` = business, `LH` = household lending, `KB` = business capital, `EA` = euro area. |
| Target | Superscript asterisk: `c*_t`, `I*_{B,t}`, `n*_{S,t}`. |
| Delta (first difference) | `Δx_t = x_t − x_{t−1}`. |
| Non-stationary trend of employment target | Tilde: `n̄*_t` (HP-trend target), `n̂*_t` (gap of target relative to HP-trend). |
| Second-order present value | `PV²(x_t)_{t|t−1}` denotes expectation of an expectation (explicitly noted at PDF p.58). |

### Equation numbering

Equations are numbered sequentially in **Arabic numerals** in parentheses on the
right margin: `(59)`, `(60)`, `(61)`. The numbering is continuous across the entire
paper (not reset by section). Equations in the E-SAT block start at (1)–(8) for the
system block and continue from there throughout.

### Log conventions

Variables expressed in log are lower-case throughout. The paper is explicit that
`c_t = log C_t`. This is done without a "ln" prefix — the lower-case convention
signals the log transformation. Rate and ratio variables (`i_t`, `wacc_t`) are NOT
in logs even when lower-case; the distinction is stated in §4.2.

### Gap notation

The output gap `ŷ_t` is the **deviation from long-run trend**, not a log-ratio or
percentage directly. Stated explicitly in §4.2 and in Table 4.2.1: "Output gap, in
deviation from the long run output." The term "gap" always means `x_t − x̄_t` where
`x̄_t` is the HP-filtered or model-based trend.

---

## 6. Summary of E-SAT coupling to the main model

The E-SAT satellite is not a self-contained chapter that sits apart from the model:
it is the **first** technical block and is referenced continuously throughout Section 4.
Every behavioural sub-section table lists "E-SAT: See Table 4.2.1" as a row in the
variables table, pointing back to the 8 core E-SAT variables. Expectation terms in
all PAC equations are computed via policy functions that are explicitly estimated
against the E-SAT state vector and documented in numbered tables within each
behavioural sub-section. The E-SAT section itself (§3.1.3) presents IRFs of the
satellite model to validate it independently before it is used in the main model.

---

## 7. Checklist: what to replicate in AUSPAC RDP

| Feature | FR-BDF treatment | AUSPAC action |
|---|---|---|
| E-SAT placement | Section 3, before main model | Belief-VAR chapter 3, before model chapter 4 |
| Variables table | Opens every sub-section | Required for each AUSPAC behavioural block |
| Target / Short run / Expectations / Dynamic contributions | Four-step structure, bold lead-ins | Use same bold lead-in headings |
| Estimation table format | 3 columns: Coef symbol, Estimate, s.e. R² below rule | Use exactly this format |
| Policy function tables | VAR state vector as rows, PV terms as columns, s.e. in brackets in cells | Same |
| Dynamic contributions chart | Stacked bars + blue line, y in pp growth rate | Same |
| IRF panels | 15-panel 5×3 grid, 50Q horizon, single blue line, % or pp units | Same |
| Equation numbering | Continuous Arabic, right-margin parenthetical | Same |
| Log convention | Lower-case = log, no "ln" prefix | Same |
| Gap notation | Hat = x minus trend; stated in notation section | State explicitly in §4.2 equivalent |
| Caption placement | Tables: caption above; Figures: caption below | Same |
| Heading depth | Max 3 levels numbered, then bold lead-ins for paragraph structure | Same |
