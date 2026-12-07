# ITEM cites: two unchecked RBA attributions

Method: fetched the RBA primary documents (rba.gov.au HTML and PDF; Chapman et al. PDF text-extracted with pdftotext, copy in scratchpad c18.txt). No paper, model or auspac file edited.

## (1) Real exchange rate and terms of trade, "0.60 to 0.98"

Paper sites: sections_rw/W06b_other.tex:270-271 ("below the Reserve Bank's published estimates of 0.60 to 0.98, which use the terms of trade as the regressor"); appendix/detail/D06b_other.tex:267 ("0.2 to 0.58 below the Reserve Bank's published estimates"). Both carry a comment "RBA range carried from S09:433-448 (earlier text), not re-read". Candidate papers are named at W06b_other.tex:180 only.

### What the sources report (long-run coefficient on the log goods terms of trade, log real TWI)
Hambur, Cockerell, Potter, Smith, Wright (2015), RDP 2015-12, "Modelling the Australian Dollar", sample 1986Q2-2014Q4, OLS with Bewley transformation (the paper does not call the coefficient an "elasticity"; with both in logs it reads as one; that reading is mine):
- Table 1 baseline: 0.59 (s.e. 0.05).
- Table 2 (bulks / excluding-bulks split): bulks 0.05 to 0.28; excluding-bulks 0.47 to 1.06 (narrow unweighted 0.58, narrow weighted 0.47, broad unweighted 1.06, broad weighted 0.67).
- Table 3: investment variant 0.53, WYTBD variant 0.39.
- Table 4 (2003Q1-2014Q4): baseline 0.50; 8-quarter-ahead forecast ToT 0.72.

Chapman, Jaaskela, Smith (2018), RBA Bulletin December 2018, "A Forward-looking Model of the Australian Dollar", Table B1 (p. 12), equilibrium relationship, goods ToT:
- 1986Q3-2018Q3 baseline: 0.60 (1% significance); 2003Q1-2018Q3 baseline: 0.46.
- Forward-looking models (8-quarter-ahead forecast ToT): 0.90 (1986Q3-2018Q3), 0.68 (2003Q1-2018Q3).

Older RBA work (Gruen and Wilkinson, RDP 9108, 1991, Tables 2-4, Engle-Granger / Phillips-Hansen): total ToT 0.91, 1.08, 1.06, 1.08 (Table 2); with real interest terms 0.95, 0.97, 1.23, 1.24 (Table 3a). Closest to 0.98 is 0.97 (Table 3a, P-H) and 0.95 (E-G).
Later: RDP 9508 (1995) reports 0.885 (secondary search result, not opened).

### Where "0.60" and "0.98" come from
- 0.60 = Chapman et al. Table B1 baseline (1986Q3-2018Q3), exact. Hambur's baseline is 0.59.
- 0.98: I found NO RBA terms-of-trade coefficient of 0.98. [unverified] Not in RDP 2015-12 or the 2018 Bulletin. The only 0.98 in the paper's own files is the persistence of the gap on the real TWI (D06b_other.tex:254), a different number; a mix-up of the two in the earlier text is possible but is inference. The 1991 RDP has 0.97 (Table 3a), not 0.98.

### Verdict
"0.60 to 0.98" is not a fair or checkable summary. The recent RBA exchange-rate models (the ones the paper's structure follows) give about 0.46 to 0.90 on the goods terms of trade: 0.59-0.60 baselines, 0.46-0.50 on the post-2003 sample, 0.68-0.90 with forecast terms of trade. A 1986-2014 spread across Hambur specifications is 0.39 to 1.06 (excluding-bulks up to 1.06; the bulks component alone 0.05-0.28).
The model's 0.40 (0.214 + 0.1856) is therefore 0.06 below the lowest baseline (0.46, Chapman 2003-2018) and 0.19-0.20 below the full-sample baselines (0.59, 0.60); about 0.5 below the 0.90 forecast-ToT figure. The commodity-price regressor is also different from the terms of trade (the 0.40 level regression uses real commodity prices), which the text already says.

### Paper changes
W06b_other.tex:270-271, replace
"It is below the Reserve Bank's published estimates of 0.60 to 0.98, which use the terms of trade as the regressor."
with
"It is below the Reserve Bank's estimates for the terms of trade, which are 0.59 to 0.60 in the baseline error-correction models fitted from 1986 \citep{hambur2015modelling,chapman2018forward} and 0.46 to 0.50 when fitted from 2003; they use the goods terms of trade rather than commodity prices as the regressor."
Delete the unverified comment "RBA range carried from S09:433-448 ... not re-read" and replace with "Hambur et al. (2015) Table 1: 0.59 (s.e. 0.05), Table 4: 0.50; Chapman et al. (2018) Table B1: 0.60 / 0.46 (baseline), 0.90 / 0.68 (forward-looking)."
D06b_other.tex:267, replace "This is 0.2 to 0.58 below the Reserve Bank's published estimates." with "This is 0.06 to 0.20 below the Reserve Bank's baseline estimates for the terms of trade (0.46 to 0.60)." (0.46-0.40 = 0.06; 0.60-0.40 = 0.20.)
Also W06b_other.tex:180: change the parenthetical to "\citep{hambur2015modelling,chapman2018forward}".

### Bib entries (refs.bib has none for either; style as the existing @techreport/@article entries)
```
@techreport{hambur2015modelling,
  author      = {Hambur, Jonathan and Cockerell, Lynne and Potter, Christopher and Smith, Penelope and Wright, Michelle},
  title       = {Modelling the {Australian} Dollar},
  institution = {Reserve Bank of Australia},
  type        = {Research Discussion Paper},
  number      = {2015-12},
  year        = {2015},
  month       = oct,
  url         = {https://www.rba.gov.au/publications/rdp/2015/2015-12.html},
}

@article{chapman2018forward,
  author  = {Chapman, Blair and J{\"a}{\"a}skel{\"a}, Jarkko and Smith, Emma},
  title   = {A Forward-looking Model of the {Australian} Dollar},
  journal = {RBA Bulletin},
  year    = {2018},
  month   = dec,
  url     = {https://www.rba.gov.au/publications/bulletin/2018/dec/a-forward-looking-model-of-the-australian-dollar.html},
}
```
The Chapman HTML URL is inferred from the RBA pattern; the PDF https://rba.gov.au/publications/bulletin/2018/dec/pdf/a-forward-looking-model-of-the-australian-dollar.pdf was fetched. Use the PDF URL if unsure. Author names confirmed on the PDF title page; the RDP author list came from the RBA search listing and the Chapman reference list ("Hambur J, L Cockerell, C Potter, P Smith and M Wright (2015)"). Exact month of the RDP (October 2015) is from a search summary: [unverified], drop month if in doubt.
Existing refs.bib has hambur2024monetary (a different Hambur paper, no number) and cusbert2018martin; neither is relevant here.

## (2) Productivity growth 0.7 per cent a year

Paper sites: sections_rw/W04_supply.tex:467-468 ("the RBA's long-run productivity assumption of 0.175 per cent a quarter (0.7 per cent a year)"); sections_rw/W06b_other.tex:496 ("the Reserve Bank's long-run productivity assumption of 0.7 per cent a year"); appendix/detail/D06b_other.tex:639 (0.175 per cent a quarter). No citation at any site.

### Source found
RBA, Statement on Monetary Policy, August 2025, "In Depth: Drivers and Implications of Lower Productivity Growth", https://www.rba.gov.au/publications/smp/2025/aug/in-depth-drivers-and-implications-of-lower-productivity-growth.html. Exact wording (page fetch):
- Summary: "We have lowered our assumption for medium-term 'trend' labour productivity growth ... to 0.7 per cent per annum (previously 1 per cent)."
- Section 4.3: "productivity growth will return to 0.7 per cent by the end of the forecast period, rather than 1.0 per cent".
The page gives month and year only (August 2025); I did not confirm the release day. Search summaries say the 0.7 is in line with the 20-year average of annual non-farm labour productivity growth and has been kept in the August 2026 and November 2026 Statements (search summary, pages not opened: [unverified]).
Scope: the RBA's figure is non-farm labour productivity per hour or worker as a medium-term trend in forecasts; the model's 0.175 per quarter is labour-augmenting efficiency, which equals labour productivity growth on the balanced path (W04 says so). So "the RBA's assumption for trend labour productivity growth" is accurate; "long-run" is slightly stronger than "medium-term trend", so use the RBA's words.
Also seen but not read in full: speech "Why Productivity Matters for Central Bankers", 15 Oct 2025 (https://www.rba.gov.au/speeches/2025/sp-ag-2025-10-15.html); not used.

### Paper changes
W04_supply.tex:467-468: "which we impose at the RBA's long-run productivity assumption of 0.175 per cent a quarter (0.7 per cent a year)" -> "which we impose at the Reserve Bank's assumption for medium-term trend labour productivity growth, 0.7 per cent a year or 0.175 per cent a quarter \citep{rba2025smpaug}".
W06b_other.tex:496: "This is the Reserve Bank's long-run productivity assumption of $0.7$ per cent a year, and it is imposed." -> "This is the Reserve Bank's assumption for medium-term trend labour productivity growth, $0.7$ per cent a year \citep{rba2025smpaug}, and it is imposed."
Optionally add a sentence that the RBA lowered it from 1 per cent in August 2025.

### Bib entry
```
@techreport{rba2025smpaug,
  author      = {{Reserve Bank of Australia}},
  title       = {Statement on Monetary Policy: {A}ugust 2025, In Depth: Drivers and Implications of Lower Productivity Growth},
  institution = {Reserve Bank of Australia},
  year        = {2025},
  month       = aug,
  url         = {https://www.rba.gov.au/publications/smp/2025/aug/in-depth-drivers-and-implications-of-lower-productivity-growth.html},
}
```
(The existing rba2024smp entry is a generic "various issues" record and does not cover 2025.)

## Not done
- Did not open RDP 9508, the 2018 Bulletin HTML page, or the 2026 Statements; the 0.98 could not be traced to any source.
- Did not check the exact release day of the August 2025 Statement or the RDP month.
- Paper not edited, per instructions; the edits above are proposals.
