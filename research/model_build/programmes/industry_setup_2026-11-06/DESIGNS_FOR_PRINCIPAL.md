<!-- model-sha1: fb811527c9e70f86582608980ee3102ea26351b3 | repo-head: 5b593f1 | flags:  | written: 2026-11-06 -->
# Programme IS: what needs the principal (2026-11-06)

Each item below is a choice, not a defect with a single fix. Each comes with a recommendation; nothing here is built. Findings are from `research/audits_reviews/industry_setup_review_2026-11-06/REVIEW.md`.

## 1. IS7's Tier 0 bar (a ruling on a bar after its result)
IS7 splits consumption's product-tax content at the rent line (0.0963 non-rent, 0.0194 rent, blend 0.0807). It passed P0, P2 and P3, and failed P1, the allowed set of histories that may move (PREREG_ISB Addendum B):
1. AU_TLS lost 1993Q1, because the rent series has no value there. This is a construction defect. The fix is to carry the first rent share back one quarter.
2. AU_GDPI_N moved 5.4e-5. GDP(I) = COE + GOS + AU_TLS_N, and AU_TLS_N was allowed, so this is mechanical. My P1 list omitted it.

**Recommendation:** admit AU_GDPI_N to P1 as the identity consequence of AU_TLS_N, fix defect 1, and re-run IS7 into the next landing batch.

## 2. M9: the mining value-added price converts a REAL US$ commodity price with the NOMINAL exchange rate
The law reads `100*ΔAU_DPCOM + ΔAU_E_L + 100*ΔAU_PCOM_BAR`, where AU_PCOM_L is the real US$ index (SP.H5) and AU_E_L the nominal TWI. On history, the estimation regresses mining deflator inflation on the same mix (prices.m, SP.H2b3). This is the real-vs-nominal seam that broke LR4 in CN1. The area also carries R204–R206, SP.H5, R368 and RX1.

**Options:**
- (a) Read the real A$ commodity price, ΔAU_PCOM_AUD_L (= real US$ + the real TWI + the cross-rate wedge), plus the domestic inflation target. The law's homogeneity term `(ρ+α0+α1−1)·ΔAU_PQ_NM_CYC` must be re-derived for a real regressor, and the FY elasticity re-estimated.
- (b) Keep the nominal form and make the price nominal: US$ nominal = real US$ + US inflation. That adds AU_PI_US (exogenous at its target) and a nominal cross-rate wedge, and re-estimates.
- (c) Disclose only.

**Recommendation:** (a). The model already carries AU_PCOM_AUD_L for mining investment, so one object serves both. It needs a Tier 0 on every LR arm (the BC2.U lesson) before any build.

## 3. M2: agriculture is inside market capital and AU_IB_NM, but not inside market VA or hours
k_market = all − dwellings − O − P − Q (`data/build_market_sector_capital.m:39`). Agriculture is 5.0 % of it in 2025 and 9.7 % in 1993. AU_IB_NM (ABS private non-mining investment) includes about 4.2 % agriculture, and there is no quarterly ABS farm GFCF.

**Options:**
- (a) Take agriculture out of both. Capital comes from 5204 Table 63, column A. Investment uses an annual farm share of 5204 GFCF by industry, interpolated quarterly and removed from AU_IB_NM. The non-mining investment host is re-estimated on the ex-farm series.
- (b) Take it out of capital only, and scale AU_IB_NM's accumulation by (1 − s_ag).
- (c) Disclose, and fix the false comment at build_dbase.m:658-667.

**Recommendation:** (c) now, (a) as its own row. (b) is inconsistent: the host would target an ex-farm capital stock while investing farm dollars.

## 4. M3: the dwelling value-added price has no level anchor
`AU_PI_Q_DW = ρ·AU_PI_Q_DW(−1) + φ·AU_PIW_GAP + res` (ρ 0.6848, φ 0.0967). A wage-level shift passes through only 0.31, so a permanent price-level shock leaves dwellings' relative price permanently lower, and the difference lands in the market margin. No LR wall tests sector relative prices.

**Options:**
- (a) Add an error-correction on the dwelling price relative to the CPI (or rents), estimated, with the unit long-run imposed (the coefficient policy).
- (b) Add an LR wall on sector relative prices first (a disclosure ratchet), then decide.
- (c) Disclose.

**Recommendation:** (b), then (a). The wall will show whether other sectors share the property: the non-market price's 0.54 falls under the closed R110 (Baumol) and must not be re-chased.

## 5. M6: the quarterly sector deflators carry their interpolation indicators' commodity loadings
`data/build_industry_deflators_q.py` interpolates each financial year with the GDP IPD for market prices, and the IPD includes mining. Market price q/q correlates −0.20 with A$ commodity prices, against +0.02 at financial-year frequency. The price PAC host and two price residuals are fitted on these series, including 4 extrapolated quarters.

**Options:**
- (a) Use a domestic indicator for market: the non-mining GDP deflator, or the CPI excluding volatile items.
- (b) Plain Denton with no indicator, which is smooth within each year.
- (c) Disclose.

**Recommendation:** (a) with the CPI ex-volatiles, controlled by checking that the FY sums are unchanged and that the commodity correlation falls toward the FY +0.02. It re-fits the price host, so it needs a battery.

## 6. Closed by measurement, for the record
M8, the "mining stocks counted twice", is not borne out (PREREG_ISB Addendum A). The unsold-output buffer is about 1 % of a mining surge. The stock law is the generic inventory accelerator; it adds 0.3 % to the peak GDP effect, and 31–32 % at Q2–Q3, reversing by Q6.

---
# Follow-ups after R416 (2026-11-07): batches C and D
R416 was implemented as two batches. Batch C (IS7, M2c, M3b) LANDED on ISCL1 (§1.-1143). Batch D lands M9(a) alone (ISDL1, running). The items below came out of that work. Each needs the principal; nothing in them is built. Evidence is in `PREREG_ISB.md` Addenda G and J–M.

## 7. M6 was killed at its seam: a redesign
The market deflator interpolated on the domestic final demand deflator lowered its commodity loading (quarterly correlation with A$ commodity prices −0.22 → +0.16). It also moved the no-shock GDP path 0.18 %, against the 0.10 % kill. The cause was the four extrapolated quarters (the 2026Q2 market price +0.78 %) and the financial launch constant au_rpk_launch (−0.431 → −0.061).
- **Options:** (a) re-interpolate only the published FYs and hold the extrapolated quarters at the record's within-year ratio; (b) read the seam bar after the recalibration the screen runs; (c) disclose.
- **Recommendation:** (a). It removes the cause without moving a bar.
- **Same issue elsewhere:** the non-market and dwelling deflators carry the same GDP-IPD indicator. The same fix applies.

## 8. M9b: the oil and fuel A$ prices carry M9's seam
`AU_P_OIL_AUD_L` and `AU_P_FUEL_AUD_L` convert REAL US$ prices (SP.H5F-a) at the NOMINAL TWI, and they feed the export and energy-import price targets. The CPI tradables commodity leg has the same mix, but it is reporting-only.
- **Measured (Addendum J), a one-quarter US inflation impulse (foreign price level +3.57 %), Q200:**

| | record | M9(a) | M9(a) + oil + fuel |
|---|---|---|---|
| mining nominal VA | −4.12 % | −0.02 % | 0 |
| GDP | −0.020 % | −0.041 % | 0 |
| consumption | −0.047 % | −0.113 % | 0 |

- So fixing mining alone doubles a small permanent real effect, and fixing all three makes the shock exactly neutral (launch-preserving form, `tools/m9_all2_dev_patch.py`). The eps_tot_perm and eps_s responses are unchanged (control).
- **Recommendation:** adopt M9b (the oil and fuel conversions at the nominalised real A$ rate, launch level preserved). Also add a foreign price-level arm to the LR battery: no arm tests this neutrality today.

## 9. M3(a): the dwelling price EC is not identified
The data show no error correction toward a constant dwelling-to-market relative price: γ −0.003 (t −0.54). The relative price has trended up about 1.7 % a year; a speed is significant only around a deterministic trend (γ −0.09, t −4.2). Calibrating a speed would impose one about 8.7 se from the estimate.
- **Options:** (i) disclose (Check RP ratchets it); (ii) an EC toward a trend relative price, which needs a BGP ruling; (iii) an EC toward rents or house prices, after a data check.
- **Recommendation:** (i).
- **Separately:** the law's ρ 0.6848 / φ 0.0967 are PORTED (`dwelling.m:282`). The dd history gives ρ 0.35, φ ≈ 0 (t −0.07). A re-estimation row is recommended.

## 10. M2(a): four specification choices (Addendum M)
The farm share of AU_IB_NM falls from 13.2 % (FY1995) to 4.2 % (FY2025). Farm GFCF is annual only. The row touches 11 joint equations and 6 builders.
- **Recommendation:** (1) quarterly history by Denton on AU_Q_AG; (2) farm investment exogenous at its launch share of farm output in projection (the FS3 farm-inventory precedent); (3) AU_IB keeps it, AU_IB_NM ex-farm re-estimated; (4) the non-mining import content. Build as batch E on confirmation.

## 11. W3e, read provisionally six times
FS3 P8, IS P6, IS-B C5, IS7 S6, M9(a) S6 (and RX1 before). Consumption ρ1, against the bar 0.99288:

| FSL1 | ISL1 | ISBL1 | ISCL1 | M9(a) clone |
|---|---|---|---|---|
| 0.99328 | 0.99433 | 0.99664 | 0.99658 | 0.99730 |

- Each reading needs your confirmation or reversal. The trend suggests the bar should be revisited or the consumption tail diagnosed (R404/R407).
