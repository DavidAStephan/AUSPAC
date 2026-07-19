# Style Brief: RBA Research Discussion Paper Format

**Template source:** Rees, Smith and Hall (2015), "A Multi-sector Model of the Australian Economy",
RBA Research Discussion Paper 2015-07. All page citations below refer to the PDF page numbers of
that document (cover = p. 1, abstract = p. 5, main text begins at p. 10 of the PDF / p. 1 of the
main text).

---

## 1. Front Matter

### Cover page (PDF p. 1)
- Large RBA logo (blue wave graphic) at top right.
- Series label: "Research Discussion Paper" in large serif type (left-aligned, three lines).
- Paper title in large serif type immediately below.
- Author names on a single line, comma-separated, "and" before last author.
- RDP identifier: format `RDP YYYY-NN` (e.g. `RDP 2015-07`), small caps, no label "No".

### Legal/contact page (PDF p. 2)
- Standard boilerplate paragraph: purpose of the Discussion Paper series, disclaimer that views are
  those of the authors.
- Enquiries block: Phone / Facsimile / Email / Website, indented.
- Copyright notice and ISSN (Online) at foot of page.

### Internal title page (PDF p. 3) — this is page iii of front matter; the page shown in the PDF
- Title centred, bold.
- Authors centred, bold, below title.
- "Research Discussion Paper / YYYY-NN" centred.
- Month YYYY centred.
- Department and institution centred: "Economic Research Department / Reserve Bank of Australia".
- Acknowledgements paragraph (full prose, justified), below a blank line: thanks colleagues,
  disclaims RBA views, notes authors are solely responsible for errors.
- Author email addresses in a single line: `Authors: surname1 at domain rba.gov.au ...`
- Media Office email at foot.

### Abstract page (PDF p. 5 / front-matter p. i)
- Heading "Abstract" centred, **bold**.
- Body: 5 sentences, approximately 100 words. Fully justified. No bullets. Third person ("This
  paper describes …"). States: what the model is, key extension over prior work, and four things
  the paper does (estimate, describe dynamics, scenario analysis, business cycle sources).
- **No non-technical summary** in this RDP. Abstract only.
- JEL codes and Keywords centred below abstract body, on two separate lines:
  ```
  JEL Classification Numbers: C11, E47, E52
  Keywords: monetary policy, small open economy, Bayesian estimation
  ```
- Acknowledgements do **not** appear on the abstract page; they appear on the internal title page.
- Front-matter pages are numbered with lowercase roman numerals (i, ii, iii).

### Table of contents (PDF pp. 7–8 / front-matter pp. ii–iii)
- Heading "Table of Contents" centred, bold.
- Three levels of hierarchy visible:
  - Level 1: `1.    Introduction` (number + two spaces + title, page number right-aligned)
  - Level 2: `    2.1    Households` (indented ~4 spaces, number + tab + title)
  - Level 3: `        5.1.1    Unanticipated shocks …` (double-indented)
- Appendices listed without section numbers: `Appendix A: The Log-linearised Model`
- References listed last, no number.

---

## 2. Section Numbering and Heading Hierarchy

### Level 1 headings (PDF p. 10 onwards)
Format: `1.    Introduction` — number flush left, **bold**, large font, two spaces between number
and title. No capitalisation of every word beyond first word and proper nouns (sentence case).
Example: "2.    The Model", "3.    Estimation", "7.    Conclusion".

### Level 2 headings
Format: `2.1    Households` — number flush left, **bold**, regular body font size, tab between
number and title. Sentence case. Example: "2.9    Market Clearing, the Current Account and Output".

### Level 3 headings (rare)
Format: `5.1.1    Unanticipated shocks and alternative exchange rate scenarios` — same style as
level 2 but triple-part numbering.

### Appendix headings
Format: `Appendix A:  The Log-linearised Model` — "Appendix [letter]:" flush left, bold, then
title. Sub-sections within appendices use `A.1    Observation Equations` style.

### Typical section lengths
- Introduction (Section 1): ~4 pages of dense prose, ~5–6 paragraphs (PDF pp. 10–13).
- Model section (Section 2, 11 sub-sections): ~12 pages, heavily equation-driven; each subsection
  1–2 pages (PDF pp. 13–25).
- Estimation (Section 3, 3 sub-sections): ~9 pages including two full-page tables (PDF pp. 26–34).
- Dynamics / IRF section (Section 4): ~10 pages, figure-heavy (PDF pp. 34–44).
- Scenario analysis (Section 5): ~4 pages (PDF pp. 44–48).
- Historical decompositions (Section 6): ~6 pages (PDF pp. 48–54).
- Conclusion (Section 7): ~2 pages, no sub-sections (PDF pp. 54–55).

### Prose voice
- Fully **justified** text throughout.
- Academic, precise, third person. Active voice predominates: "We estimate …", "We find …",
  "The model suggests …".
- No bullet points in the main text. All argument developed in paragraph form.
- Narrative is economic, not mechanical: equations are introduced with a sentence explaining
  the economic rationale first, then the equation, then parameter definitions.
- Footnotes are used for technical qualifications and secondary references (21 footnotes appear in
  the main text). Footnote numbering is sequential throughout the paper.
- Sentence introducing a numbered equation ends with no colon; the equation appears on a new line.
  Prose after the equation resumes with "where [symbol] is …" to define each new symbol.

---

## 3. Figure Style

### General conventions (PDF pp. 32–33, 35–36, 42, 58–59)
- Title: "**Figure N: Descriptive Title**" centred, bold, directly above the chart area. For multi-
  page figures: title repeated with "(continued)" in italics on a sub-line, e.g.:
  ```
  Figure 1: Data and One-sided Predictions
  (continued next page)
  ```
- Sub-title: a second line in regular (non-bold) type below the title describes what subset of
  variables is shown, e.g. "Aggregate variables", "Selected sectoral variables".
- **Panel layout:** 2×N grid of sub-panels is the standard. Each panel has a plain-text title in
  the top-left corner of the panel box (no bold, no quotes), e.g. "Output growth", "Cash rate".
- **Axis labels:** y-axis unit label ("%" or "ppt") appears at the top-left of each panel, outside
  the axis, in small type. x-axis shows years only (e.g. "1997", "2005", "2013"). No x-axis label
  word — the tick marks speak for themselves.
- **Right y-axis:** used for dual-scale panels; right-side unit label ("%" or "ppt") at top-right.
- **Legend:** placed inside a panel (not in a separate box below), in small type in italics, with
  a short line sample beside it. Example: "5th and 95th percentiles" (light band), "Median"
  (dark line). For time-series data panels: "Data" and "One-step-ahead predicted values" labelled
  directly on the chart.
- **Source note:** placed immediately below the chart, flush left, preceded by "Note:" in regular
  type followed by a tab. Example: "Note:    All data series were demeaned prior to estimation"
  (PDF p. 33). Source notes only appear when something needs flagging; they are not boilerplate.
- **No figure number at foot of figure.** Title is at top.
- IRF figures (PDF pp. 35–36): x-axis labelled "Quarters" (centred below both columns).
  Uncertainty bands shown as light-shaded region, median as dark line. Bands labelled inside one
  panel only.
- Historical decomposition figures (PDF p. 42): stacked bar chart for contributions, line for the
  level. Category labels placed directly on bars with coloured text matching bar colour; no
  separate legend box.
- Appendix figures use prefix "Figure C1:", "Figure D1:" etc. to indicate which appendix they
  belong to.

---

## 4. Table Style

### Layout (PDF pp. 26, 28, 30–31)
- Title centred in bold above the table: "**Table N: Descriptive Title**" (no period).
- No outer vertical rules. Horizontal rules:
  - One rule at top (above column headers).
  - One rule below column headers (separating header from body).
  - One rule at bottom of table.
  - No interior horizontal rules between data rows.
- **Group rows** (bold, no value): used to separate parameter blocks, e.g. "**Technology and
  policy**", "**Households**", "**Non-traded sector**" — flush left, bold (Table 1, PDF p. 26).
- Column alignment: parameter symbols left-aligned; descriptions left-aligned; numeric values
  right-aligned or decimal-aligned.
- Standard deviation rows grouped under a bold label "**Standard deviations (× 100)**" inside
  the table body (Tables 3–4, PDF pp. 30–31).
- Estimation result tables (Tables 3–4) have two column groups for "Prior distribution" (Shape,
  Mean, Std dev) and "Posterior distribution" (Mode, Mean, 5 per cent, 95 per cent). The group
  labels span their columns without a vertical rule below them.
- Percentiles written as "5 per cent" and "95 per cent" (words, not "%").
- Notes below a table: not used in this RDP (any qualifications go into the prose).

---

## 5. Equations: Numbering and Referencing

### Numbering convention (PDF pp. 14–25, 46–62)
- All display equations are numbered sequentially in the main text with arabic numerals in
  parentheses, flush right: `(1)`, `(2)`, … `(40)`. Numbering is continuous across the entire
  main text (not reset per section).
- Appendix equations restart with a letter prefix: `(A1)`, `(A2)`, … `(A61)` — letter = appendix
  letter, number resets to 1 within each appendix.
- Inline equations are not numbered.

### Placement
- Display equations are centred on the page, with the number right-aligned on the same line as
  the equation baseline (or centred on the tallest element for multi-line equations).
- Multi-line equations are aligned on the equals sign, with the number to the right of the last
  line (see Equations 5, 15, 28, A1).

### Referencing in prose
- Equations cited by number in parentheses, integrated into the sentence: "… as in Equation (1)"
  or "… (Equation (28))" or simply "… the utility function (1)". No "eq." abbreviation.
- Tables cited as "Table 1", "Table 2", figures as "Figure 1", "Figure 2".

### Estimation results reporting
- Calibrated parameters: reported in a table (Table 1) with columns Parameter | Description |
  Value. No confidence intervals. Prose explains the economic rationale for each key calibration
  choice (PDF pp. 27–28).
- Estimated parameters: reported with Prior distribution (shape, mean, std dev) and Posterior
  distribution (mode, mean, 5th percentile, 95th percentile) — all in a single table (Tables 3–4,
  PDF pp. 30–31). Standard deviations are scaled by ×100 and grouped separately.
- Prose narrative summarises the key posterior findings thematically (e.g. "The Phillips curves
  are estimated to be extremely flat …"), without restating every number; it refers the reader to
  the table for the full set.
- Posterior distributions are also shown graphically (Appendix C, PDF pp. 55–57): green =
  posterior, grey = prior; 3×N grid layout.

---

## 6. Bibliography Style

### Format (PDF pp. 60–62)
- **Author(s) Year** format, hanging indent. Each entry starts on a new line.
- Author format: `Surname Initial(s)` — initials immediately follow surname with no comma between
  surname and initials; multiple authors joined by "and": `An S and F Schorfheide (2007)`.
- Year in parentheses immediately after last author name, followed by comma.
- Article title in single quotation marks, sentence case, followed by comma.
- Journal name in italics, followed by volume(issue), then "pp X–Y".
- Book chapter: title in quotes, "in [Editors] (eds), *Book Title*, Publisher, City, pp X–Y".
- Working paper / RDP: title in quotes, then "RBA Research Discussion Paper No YYYY-NN" or
  "Federal Reserve Bank of … Staff Report No N".
- Conference paper: title in quotes, "Paper presented at [event], [location], [date]".
- Forthcoming: journal in italics, no volume/page.
- Example:
  ```
  An S and F Schorfheide (2007), 'Bayesian Analysis of DSGE Models',
      Econometric Reviews, 26(2-4), pp 113–172.
  ```
- No "p." for single pages; always "pp" for ranges, no space between "pp" and the number.
- En-dash (–) used for page ranges throughout.
- References section has no number in the heading; it appears after the last appendix.

---

## 7. Paper Length and Structure

| Component | Main-text pp | Notes |
|---|---|---|
| Abstract + JEL + Keywords | 1 page (i) | |
| Table of Contents | 2 pages (ii–iii) | |
| Main text (Sections 1–7) | 45 pages (1–45) | ~40 display equations |
| Appendix A: Log-linearised model | 7 pages (46–52) | 61 appendix equations (A1–A61) |
| Appendix B: Data sources | 2 pages (53–54) | Bold-face variable definitions |
| Appendix C: Prior/posterior distributions | 3 pages (55–57) | Figures only |
| Appendix D: Smoothed shocks | 2 pages (58–59) | Figures only |
| References | 3 pages (60–62) | ~30 references |
| **Total** | **~65 pages** | |

Ratio: main text is ~69% of total; appendices ~22%; references ~5%; front matter ~4%.

No non-technical summary is present. No online supplementary material is referenced. The paper
has 11 numbered figures in the main text plus 4 appendix figures (C1, D1, D2).

---

## 8. Additional House Conventions

- **Numbers in prose:** spelled out to nine ("one", "two" … "nine"), numerals from 10. Percentages
  written "0.6 per cent" (words "per cent", not "%") in prose; "%" on axis labels only.
- **Dates:** hyphenated ranges use en-dash: "1992:Q1–2013:Q4"; "2007–09".
- **Cross-references:** sections cited as "Section 3", "Section 4"; appendices as "Appendix A".
- **Model variable names in prose:** italicised (e.g. *C_t*, *H_t*). Greek letters set in math
  mode. Parameter names in prose are italicised: *β*, *η*, *σ*.
- **Software disclosure:** mentioned in a footnote, not in the main text ("We use the MATLAB
  package Dynare to estimate the model", fn 8, PDF p. 29).
- **Units for interest rates:** expressed as annualised percentage points in the data but as
  quarterly rates in the model; the observation equation scales by ×400 for interest rates
  (A56, A61) and ×100 for growth rates (A46–A55, A57–A60).
