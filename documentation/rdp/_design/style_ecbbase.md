# ECB-BASE Style Brief
## ECB WP2315 — Angelini, Bokan, Christoffel, Ciccarelli, Zimic (September 2019)
### Secondary reference for AUSPAC RDP rewrite

---

## 1. Overall paper architecture

**Page citations are to the WP2315 PDF page numbers (footer numbering), not the ECB page sequence.**

### Top-level structure (p. 8)

The paper has four main numbered sections plus appendices:

| Section | Title | PDF pages |
|---------|-------|-----------|
| 1 | Introduction | 6–8 |
| 2 | A brief overview of the model | 8–12 |
| 3 | Model structure | 12–44 |
| 4 | Model properties | 45–54 |
| 5 | Conclusion | 55 |
| App. A | General model features (PAC derivation, Base VAR) | 59–65 |
| App. B | Block-specific features (sector-by-sector derivations) | 66–[~90] |
| App. C | Residuals for forecasting | [~91–98] |
| App. D | All tables and charts | 99–114 |

**Key architectural move:** All estimation tables and all figures (IRFs, convergence paths, forecast charts) are banished entirely to Appendix D. The main text references them by number (e.g. "see Table D.1", "Figure D.3") but contains no tables or figures itself. This keeps the main text to a clean narrative flow.

### Section 2: bird's-eye overview (pp. 8–12)

Section 2 is a four-subsection overview that a reader can consume in ~5 pages before any equations appear:

- **2.1 Basic structure** (p. 8–10): prose only. Three paragraphs on Demand, Supply, Financial blocks. No equations.
- **2.2 Expectation formation** (p. 10–11): explains VAR vs model-consistent expectations, which version is implemented here, why. No equations.
- **2.3 Parametrization and estimation** (p. 11–12): four estimation principles (calibration / iterative OLS / 2-step Engle-Granger / Bayesian). Names PAC. No equations.
- **2.4 Model properties and validation** (p. 12): one paragraph explaining the validation philosophy (steady state, IRFs, pseudo-recursive forecast evaluation).

This overview section is a strong readability device absent from FR-BDF (wp736). **Worth stealing for the RDP.**

### Section 3: Model structure (pp. 12–44)

Organised as three sub-blocks:

- **3.1 The demand block** (pp. 12–21): 3.1.1 Household consumption, 3.1.2 Investment (business + residential), 3.1.3 Government, 3.1.4 Trade
- **3.2 The supply block** (pp. [~22–34]): Production function, labour, WAPRO wage-price system
- **3.3 The financial block** (pp. 35–44): Interest rates / term structure, Property income and wealth, House prices, NFA

Each sub-section uses the **three-part micro-template** stated explicitly at p. 13:
> "for a clear exposition we structure individual blocks in three parts: first, we provide theoretical foundations when available or a literature-based motivation and setup; then we translate the theoretical model into an econometric or empirical counterpart, which also specifies data, observable and derived variables; and finally we briefly present calibration and estimation results."

### Section 4: Model properties (pp. 45–54)

Three subsections:

- **4.1 Long-run convergence to steady state** (pp. 45–46): Table D.26 benchmarks steady-state ratios; Figure D.2 shows convergence paths.
- **4.2 Impulse response functions to selected shocks** (pp. 46–50): four shocks — monetary policy, term premium, world demand, cost-push. Each has a dedicated subsection (~1 page narrative + pointer to Appendix D figures).
- **4.3 Forecasting with ECB-BASE** (pp. 50–54): add-factors, pseudo-recursive RMSE evaluation, inflation expectations scenario.

---

## 2. Per-equation presentation pattern

### Notation convention (stated explicitly at p. 13)

> "uppercase letters representing variables in levels, lowercase letters represent log transformations, while Greek letters are reserved for parameters and coefficients. Variables with the hat accent represent gap measures expressed as log differences."

This is declared once at the top of Section 3 and then relied on throughout.

### The three-part micro-template in practice

Each behavioural block applies the following sequence. Two worked examples follow.

---

#### Example A: Household consumption (pp. 14–16)

**Part 1 — Theory and Setup** (italic label in text, p. 13)

Displays the lifetime optimisation problem in full:

$$\max \left\{ V = \mathbb{E}_t \sum_{j=0}^{D} \beta^j \frac{C_{t+j}^\gamma}{\gamma} \right\} \tag{1}$$

subject to the lifetime budget constraint (eq. 2). Derives the approximate solution for consumption as a fraction of risk-adjusted lifetime wealth (eqs. 3–4). All symbols defined inline immediately after the equation.

**Part 2 — Empirical Specification** (italic label, p. 15)

States the log-linear consumption target (eq. 5):

$$c_t^* = \eta_0 + \eta_T eyh_t^T + \eta_P eyh_t^P + \eta_D hw_t^D + \eta_L eyh_t^L$$

with the constraint $\eta_T + \eta_P + \eta_D + \eta_L = 1$ noted inline. Then states the rule-of-thumb household equation (eq. 6) and the combined aggregate PAC dynamic equation (eq. 7). PAC notation ($a_0$, $a_i$, $d_j$, $\theta$) defined term by term after the display.

**Part 3 — Estimation and Results** (italic label, p. 16)

A single paragraph pointing to "Table D.1" with qualitative commentary: sign of key parameters, economic interpretation, order of magnitude. No table appears in the main text.

---

#### Example B: Business investment (pp. 16–19)

**Theory and Setup**: Firm profit maximisation (eq. 8–9: capital accumulation + Cobb-Douglas), first-order condition yields user-cost expression (eq. 10), target capital stock (eq. 11), target investment (eqs. 12–13).

**Empirical Specification**: Explains how user cost is constructed from observed data (relative prices, financing costs). States the PAC dynamic equation for $\Delta ib_t$ (eq. 14) — same structure as consumption PAC but for investment.

**Estimation and Results** (p. 19): Points to "Table D.3". Two qualitative findings stated: roughly 2/3 of past dynamics carried over, ~16% of target gap corrected per period.

---

### Estimation table format (Appendix D, pp. 99–107)

**Standard PAC/ECM table layout** (e.g. Table D.9, p. 99):

```
Table D.X: [Equation name]

                    Target
Parameter   Description                     Estimate   st.error
---------   ------------------------------- --------   --------
α₀          Constant of target              0.2144     0.0044
β₁          Coefficient of [var1]           0.1165     [blank if calibrated]

                    Dynamic Error Correction Equation
Parameter   Description                     Estimate   st.error
---------   ------------------------------- --------   --------
ρ           EC Coeff. of target             -0.0526    0.0324
β₁          Coeff. of [var1]                0.1165
...

R²                                          0.893
SE                                          0.006
SSR                                         0.001
D-W                                         2.24
```

Rules observed across all tables:
- Two-panel split: **Target** (long-run) above, **Dynamic Error Correction Equation** (short-run) below, separated by a centred section header.
- Columns: Parameter (Greek symbol), Description (plain English), Estimate, st.error.
- Calibrated parameters: st.error column left blank.
- Fit statistics (R², SE, SSR, D-W) appended at the foot of the dynamic panel only.
- For Bayesian system estimates (Table D.16, pp. 101–102): columns expand to **prior dist. / prior mean / prior s.d. / posterior mode / posterior s.d.**
- Table titles use "Estimates for [equation name]" format.
- No t-statistics or p-values reported; standard errors only.

**Steady-state benchmarking table** (Table D.26, p. 107): three-column layout — Variable, Mean (long sample), Mean (estimation sample), Model value — with units as italic annotation in a fourth column.

---

## 3. What ECB-BASE does better than FR-BDF for readability

### 3.1 Upfront bird's-eye overview section (p. 8, Section 2)

FR-BDF (wp736) dives into equations in Section 2 with no dedicated prose overview. ECB-BASE inserts a 5-page Section 2 that explains the model in English before any mathematics. This allows a policy reader to understand the model's logic without parsing equations. **Directly steal this structure: add a "Model overview" section before the block equations.**

### 3.2 Transmission-channel flow diagram (Figure D.1, p. 108)

ECB-BASE includes a blue-box flow diagram of the interest rate block (Figure D.1), showing:

```
3m Policy Rate ──► Base VAR ◄── Long-Term Attractor
                      │
                      ▼
            Expectations + Term Premium
                      │
                      ▼
        Risk-Free Term Structure + Risk Premium
                      │
        ┌─────┬─────┬─────┬──────┬──────┐
        ▼     ▼     ▼     ▼      ▼      ▼
     Cons.  Dep.  Mort.  NFC  Corp.  Equity
     Rate   Rate  Rate  Lend. Bonds  Cost
```

This is a single-block schematic for one sector. It appears in Appendix D, referenced from the text at p. 36. FR-BDF has no comparable channel diagram. **For AUSPAC: consider a similar diagram for the monetary transmission chain (cash rate → term structure → user cost → investment/consumption/house prices).**

### 3.3 Benchmark comparison IRF panel (Figure D.4, p. 111)

ECB-BASE overlays its own IRFs with three peer-model IRFs (NMCM, NAWM, FRB-US) in a single 3×3 panel using colour-coded line styles:
- ECB-BASE: solid orange/red
- NMCM: solid blue
- NAWM: dashed blue
- FRB-US: dotted blue

This is the single most effective validation device in the paper. It shows sign and size agreement without requiring a separate table. FR-BDF does not include such a comparison. **For AUSPAC: produce a panel overlaying AUSPAC IRFs with MARTIN model IRFs (the natural AU comparator) using the same shock calibration (100 bp monetary shock). This is the single highest-value figure to add.**

### 3.4 Mechanism-shutting-down IRF pairs (Figures D.5 and D.6, pp. 112–113)

ECB-BASE shows two additional monetary shock figures that progressively remove propagation channels:
- Figure D.5: baseline vs. shutting down financial amplification
- Figure D.6: baseline vs. shutting down financial + expectation channels

This "switch-off" technique isolates the contribution of each channel quantitatively and is far more informative than the standard single-IRF. FR-BDF does not do this. **Worth adopting for the AUSPAC paper to illustrate the PAC persistence channel and the VAR expectation channel separately.**

### 3.5 Long-run convergence chart panel (Figure D.2, p. 109)

Six sub-panels showing how key ratios (consumption/GDP, investment/GDP, trade balance/GDP, etc.) converge to steady state over a 300-year simulation horizon. This is a cheap but effective proof that the model has a well-defined balanced growth path. FR-BDF discusses this analytically but does not show it visually.

### 3.6 Calibrated vs estimated distinction in tables

ECB-BASE tables leave the st.error column blank for calibrated parameters (e.g. Table D.9, β₁ = 0.1165, no se) and show se only for estimated ones. This is cleaner than FR-BDF's approach of footnoting calibrated values, because the reader can immediately see at a glance which numbers are imposed.

### 3.7 PAC derivation in standalone appendix (Appendix A, pp. 59–65)

ECB-BASE isolates the entire PAC mathematical derivation — cost function, first-order condition, iterative OLS algorithm, growth-neutrality adjustment, non-optimising agent extension — in Appendix A.1 (pp. 59–62), with the Base VAR structure in A.2 (pp. 63–65). The main text only states the final estimated equation. This is cleaner than FR-BDF where the PAC derivation is embedded in the main text. **For AUSPAC: put the PAC general derivation in a technical appendix; the main text shows only the block-specific estimated form.**

---

## 4. What NOT to import from ECB-BASE

- **Full tables in Appendix D only**: ECB-BASE is a 114-page working paper; it can afford to put all tables in an appendix. An RDP (~50 pages) should keep the key estimation table for each main block in the main text (or a short appendix). Do not move every table out of the body.
- **WAPRO satellite model**: ECB-BASE's WAPRO sub-system adds complexity not present in AUSPAC. Do not import the WAPRO structure; AUSPAC's Phillips curve is estimated directly.
- **Intra/extra-EA trade split**: Irrelevant for Australia.
- **Financial block depth**: ECB-BASE models six separate lending rates, household net financial wealth revaluation, dividends as PAC, etc. AUSPAC's simpler financial block is appropriate; do not expand to match ECB-BASE's financial detail.

---

## 5. Summary: steal list for AUSPAC RDP

| Device | ECB-BASE location | Priority |
|--------|-------------------|----------|
| 5-page prose overview section before equations | §2, pp. 8–12 | HIGH |
| Three-part block micro-template (Theory / Empirical / Results) | §3 passim, stated p. 13 | HIGH |
| Benchmark comparison IRF panel (AUSPAC vs MARTIN) | Fig. D.4, p. 111 | HIGH |
| Transmission channel flow diagram (monetary block) | Fig. D.1, p. 108 | MEDIUM |
| Mechanism-shutting-down IRF pairs | Figs. D.5–D.6, pp. 112–113 | MEDIUM |
| Long-run convergence chart panel | Fig. D.2, p. 109 | MEDIUM |
| PAC derivation in standalone technical appendix | App. A.1, pp. 59–62 | MEDIUM |
| Calibrated vs estimated split in tables (blank se) | Tables passim | LOW |
| Steady-state ratio benchmarking table | Table D.26, p. 107 | LOW |
