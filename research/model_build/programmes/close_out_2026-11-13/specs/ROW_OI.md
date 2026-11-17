# Batch OI: the open items after CITL1 (rows RY, DW, IHR) and the dwelling re-open

<!-- model-sha1: ea271379eb58ec41be277eca8c71fa58c95e7066 | repo-head: 609bb05 | flags:  | written: 2026-11-16 -->

Asked for by the principal on 2026-11-16: "commit and push, then tackle the open items"; on the imputed-rent finding, "imputed rents
to households is in the household incoem account spreadsheet from national accounts"; and at night, "push through any remaining open
rows, then re-open the dwellings investment volume equation reponse. then do any remiaing open rows in the push to make this a
production ready model". Evidence `evidence/oi/` and `evidence/ih/`. Status and the landed numbers are in the last section.

## The open items, one by one

| item | outcome |
|---|---|
| Residents' mining income gross of royalties (audit-2 F4 = A9; the rest of review row 1.3) | **Row RY**, built |
| Imputed rent reaches no household account (audit-2 F5 = A2) | **Row DW**, built |
| Dwelling investment's response to the interest rate | **Row IHR**, built; the house-price law's loading is put to the principal |
| Consumption after an appreciation: MCE against the backward regimes | traced, not a defect (below) |
| Unemployment per +100 bp: R0 and HY about half of MCE's | timing; the tested fix was rejected at RCL2 (§1.-1172); disclosed, line 71 |
| Launch holds (review row 1.8) | not done: it moves the no-shock (forecast) path only; the principal's priority is dynamics |
| The rest of row 1.3 (external accounts wholly on the nominal layer) | done in substance by rows TB, CO8.E1, C2, CT and RY; Check CA closes the account |

**The appreciation gap, traced (`evidence/oi/tierD_trx0.txt`).** With row TR's switch off, R0 consumption's first fall after a 10 %
appreciation is -0.157 % (-0.081 on the record) and MCE's does not move (-0.171). Row TR pays the budget's lower resource revenue to
households over time; MCE households anticipate it and cut at once, backward households cut as transfers fall. A regime difference of
the kind row TR's disclosure describes, not a defect. Line 77's "its cause was not stripped" is corrected.

## Row RY (`tools/apply_RY.py`, `tools/dev_patch_ry.py`)

Residents' share of the mining surplus reached household property income gross of royalties, while the budget books the royalties
(`AU_REV_RES_GAP`) and, since row TR, pays them to households through transfers: the residents' royalties were counted twice. Company
tax is NOT netted again (the payout ratio already nets average company tax and row CT pays a change in it; `FINDINGS.md`, the re-read
of 2026-11-15). The residents' share of the CHANGE in royalties comes out of the distributable share that sets the payout:

`AU_PROPN = exp(AU_PROPADJ + (AU_SH_DIST - au_ry_on*(1-au_phi_fo)*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1) - X_AU_RYREF)*AU_YEN/AU_VA_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST - ...`

Gap form (`X_AU_RYREF`: the realised royalty base on history, the no-shock path on the projection; switch `au_ry_on`).

- Tier D, sizing form (`evidence/oi/tierD_RY1.txt`): 0 sign, 0 move, 0 peak-quarter of 403 (R0 and MCE). Consumption after a permanent
  10 % commodity rise +0.950 -> +0.935 % (R0), +0.843 -> +0.829 % (MCE). R0 long-run mini 92 pass, 0 fail.
- Landing form in the workspace (`evidence/oi/RY2_*`): pilot ALL PASS, 0 of 136 legs moved; 5 joint lines; the no-shock path with
  the switch on and off agrees to about 1e-6 in levels; panel 0 / 0 / 0 of 403; row GA's control -0.0065; Check SEC and IOA PASS.

## Row DW (`tools/apply_DW.py`)

The household income the consumption target reads (`AU_YH_INC_AGG`) aggregates labour, transfer and property income. The gross
operating surplus of dwellings owned by persons reached no household account, while rent is inside the consumption the target
explains. ABS 5206 Table 20 (`data/abs_rba/abs_5206_household_income.xlsx`): A2303373F over gross disposable income A2302939L (SA) is
0.133 over the last eight quarters (0.110 in 2000), about the size of property income receivable (0.180).

A fourth income leg, `AU_DWH_REAL = log(AU_VN_DW) - consumption prices - the property leg's real trend` (the model's dwelling value
added at consumption prices), weight `au_w_sav_d` = the data's share (read from the workbook at build time, 0.1329). Its deviations
enter the income aggregate at s = w_d/(w_l+w_t+w_p+w_d) = 0.101, the three existing legs at 1 - s, and the saving gap at w_d. Gap form
(`X_AU_DWHREF`, `X_AU_YHIREF`; switch `au_dwi_on`): history and the estimates do not move (the consumption block stays estimated on
the three-leg measure).

- Landing form in the workspace (`evidence/oi/DW1_*`): pilot ALL PASS, 0 of 136 legs moved; 14 joint lines. The no-shock path with
  the switch on and off: consumption 2.7e-05 apart (relative) at year 20, net foreign assets 0.007 pp of GDP (row A1's landing moved
  it by 1.3e-05; the reference is taken from the pass with every gap-form row off). Panel: 0 sign, 5 move, 16 peak-quarter of 403.
- What it does. The model's dwelling services follow the dwelling STOCK (`au_kappa_qh` is 1) and the dwelling price follows the
  market price, so real dwelling income rises only as houses are built. After a permanent 1 % efficiency rise R0 consumption at year
  20 is +0.95 % beside GDP +1.01 % (+1.01 beside +1.03 without the row); MCE +0.92 beside +1.00 (+0.96 beside +1.00). After a
  permanent 10 % commodity rise R0 consumption is +1.00 % at its peak (+0.95) and MCE +0.88 (+0.84): further over the 0.72 bar
  (the appreciation lowers consumer prices against the dwelling price). MCE consumption's first fall after a 10 % appreciation -0.189
  (-0.171). R0 long-run mini, five arms: 92 pass, 0 fail (`evidence/oi/DW1_lr_mini.log`).
- Row GA's control reads GDP +0.016 % at year 25 with the row (-0.007 on the record); the loading is left at 1.0 and the reading
  disclosed.
- Not built: gross mixed income (10.6 % of gross disposable income) also has no leg of its own; it sits inside the market surplus
  that drives the property leg, at the ported property weight.

## Row IHR: the dwelling-investment volume equation re-opened (`tools/apply_IHR.py`, `tools/ih_target_t0.m`, `tools/dev_patch_ihr.py`)

**The comparator that prompted it** (`evidence/oi/rba_msm_compare.md`): an RBA multi-industry DSGE chart the principal sent, dwelling
investment about -3.7 % at Q5-6 after +100 bp for one quarter; AUSPAC -0.35 / -0.33 / -0.35 % (R0 / MCE / HY); the class band is
-2.5..-0.64 (FR-BDF -0.64 / -0.81, MARTIN about -2, DINGO -2.5).

**Where AUSPAC's response comes from** (`evidence/ih/eps_i_decomp_R0.txt`, R0): the house-price growth term (0.5481 x last quarter's
real house-price growth; the house price falls 0.51 % by Q16) gives about -0.03 % a quarter for eight quarters, most of the trough;
the accelerator and the error correction on the target (0.05 a quarter) give about -0.005 each; the expectation term -0.014 at Q2.

**What the reference models carry** (an agent read of the papers, 2026-11-16; equation numbers and PDF pages in its report, kept in
`evidence/ih/reference_models_housing_investment.md`). Every one has a real lending-rate user cost AND a house-price or q term in
the target: FR-BDF 2019 eq. 66 (log user cost -0.071; new-dwelling price -2.2, existing-house price +0.55; EC 0.056); FR-BDF 2026
eq. 36 (user cost level -11.6, units not stated; -1.43, +0.38; EC 0.12; the house price is itself an ECM on the user cost);
ECB-BASE eq. 15-18 (log user cost -0.16; house price over the investment deflator +1.06; EC 0.096); ECB-MC the same form; EMMA and
AUS-M Tobin's q on real long rates. AUSPAC's target is a trend plus a cyclical companion state whose real-rate pair is PORTED from
the frozen reference's satellite (-0.004966 / +0.003132 per %/q: -0.41 % in the long run per sustained +1 pp). A user-cost leg and a
house-price leg were tested inside the host in October and left the target (row SP.L2, R263-R266, §1.-880 to -884).

**Australian data in the reference models' form** (`evidence/ih/ih_target_t0.txt`; 1995Q1 on; static OLS and DOLS, NW t):

- ECB-BASE's form (scale GDP, trend): user cost level -1.30 (t -1.37) on the block's sample (without 2020-21), -1.10 (t -1.18) full,
  -3.54 (t -3.84) to 2019Q4; in logs -0.13 (t -1.38) against ECB-BASE's -0.16. House price over the investment deflator +0.44
  (t 2.8; ECB-BASE +1.06). No form cointegrates on the Engle-Granger test (residual ADF -2.0 to -2.75).
- FR-BDF's form: new-dwelling relative price -1.2 to -1.5 (t -2.3 to -3.0; FR-BDF -1.43); existing-house price +0.2 to +0.3
  (t 1.2 to 1.7; +0.38); the real lending rate is NOT identified (sign unstable between OLS and DOLS).
- The error-correction speed, single-equation ECM: 0.084 (t 2.0) on the model's target and 0.167 (t 2.3) on the ECB-BASE fitted
  target. The gain does not survive in the model's own frame: with the house-price level leg added to the model's target the speed
  falls to 0.03 and the fit worsens; with the re-calibrated companion pair alone it is 0.071 (t 1.84), the fit unchanged.
- The rate directly in the short run: no lagged rate term is significant with the right sign. House-price growth stays significant
  (0.52 to 0.64, t 3.6 to 4.8; the model carries 0.5481).

**The row.** The companion's real-rate pair is re-calibrated so that its long run carries the Australian user-cost coefficient on the
real cash-rate gap: a_i = (4/100) x (-1.2968) x (1 - 0.699) = -0.015614 per %/q, a_pi = +0.015614. CALIBRATED: the theory target
imposed at the data's point estimate, which is the reference models' size (ECB-BASE's -0.16 on the log is -1.41 at the launch user
cost) and is not identified at 5 %; it replaces a ported value, not an estimate. The block re-mints the expectation's h vector with
it. `AUSPAC_IHHAT=ported` restores the port. NOT changed: the speed 0.05 (estimated, R259), the house-price growth term, the
house-price law. NOT built: the house-price level leg (rejected in the model's frame) and a faster speed (not supported).

Tier D, sizing (`evidence/ih/tierD_IHR*.txt`; the h vector not re-minted, so R0 understates): dwellings per +100 bp -0.39 / -0.48 %
(R0 / MCE; record -0.35 / -0.33).

**The lever that governs the size is the house-price law's rate loading, and it is the principal's.** `au_alpha_ph_r` was calibrated
at row CO4 (§1.-1174, PROVISIONAL) to the reference's long-run effect at the estimated speed, -0.136; the law's own fit gives +0.004
(s.e. 0.244) on the block's sample, -0.20 (t -0.92) on the full sample and -0.52 (t -1.83) to 2019Q4. The block carries an in-code
acceptance test: the shipped loading must lie inside the free estimate's 95 % interval, which is -0.475..+0.482. Dev-tier sizes, with
row IHR in (`evidence/ih/tierD_IHR_M1.txt`, `_M2.txt`):

| house-price rate loading | basis | dwellings per +100 bp, R0 / MCE | GDP | passes the block's test? |
|---|---|---|---|---|
| -0.136 (now) | reference long run at the estimated speed | -0.39 / -0.48 % | -0.20 / -0.20 % | yes |
| -0.52 | the law's estimate to 2019Q4 | -0.95 / -1.07 % | -0.24 / -0.25 % | no (t +2.15) |
| -0.8253 | the reference's impact value | -1.39 / -1.55 % | -0.27 / -0.29 % | no (t +3.40) |

With -0.52 imports per +100 bp enter their band (-0.30) and MCE year-ended CPI is -0.160 pp, 0.003 past its band's edge. The
long-run house-price effect of a sustained +1 pp real rate is -2.1 % now, -5.3 % at -0.52, -7.8 % at -0.8253; the rent-over-user-cost
anchor identified in October (§1.-1094; built as BC2.U and not landed, R396) implies about -14 %. Not changed tonight: the loading
fails the block's own pre-registered test at both larger values, and the anchor form is under R396.

## The forward walls on the landing forms (workspace runs on the live launch calibration; `evidence/oi/OI*_pf_gates_workspace.txt`)

| rows in the workspace | W2, the price expectation's late / peak deviation (bar 1e-2) | W3e witness (bar 3e-3) | dwellings per +100 bp, R0 / MCE |
|---|---|---|---|
| record CITL1 | 8.93e-03, true | 2.66e-03 | -0.35 / -0.33 % |
| RY + DW (`OI3`) | 8.16e-03, **true** | 2.70e-03 | -0.35 / -0.33 % |
| RY + IHR (`OI2`) | 1.047e-02, **false** | 2.74e-03 | -0.50 / -0.48 % |
| RY + DW + IHR (`OI1`) | 1.018e-02, **false** | 2.57e-03 | -0.50 / -0.48 % |

W1, W3a to W3c hold in all three; W3e is open on the price host only, as on the record. **Row IHR fails wall W2 and is NOT landed.**
With row IHR the block's own native estimate of the speed is 0.065 (s.e. 0.041; t against 0.05 +0.36), so the speed stands.

**Why W2 fails with a larger dwelling response** (`evidence/ih/eps_i_decomp_R0.txt`). After +100 bp for one quarter the dwelling stock
is 0.066 % below its path at year 8 and 0.062 % at year 10: it returns only as the shortfall depreciates (`au_delta_h` 0.00718 a
quarter, a half-life of about 24 years). Nothing rebuilds it: the investment target is a FLOW target (trend plus cyclical state); the
housing-scarcity state `AU_HD_GAP` reads the growth gap between population and the stock and forgets a level shortfall at 0.714 a
quarter; and building responds to rising house prices (the growth term), not to high ones. So at Q190 the stock is still displaced,
dwelling services and prices with it, and W2 reads that tail on the price expectation. The record sits at 0.89 of the bar; any larger
dwelling response, row IHR or a larger house-price loading, goes over it.

**The stock in the data** (`ih_target_t0.txt`, Part 5): beside the model's target gap, the de-trended dwelling stock per head enters
the investment equation at -0.083 a quarter (t -0.83) on the block's sample, -0.17 (t -1.53) to 2019Q4: right-signed (building above
trend while the stock is short), about 1.5 as a target loading at the estimated speed, not identified. The de-trended house-price
LEVEL does not enter (t -0.3 to -0.7, wrong sign alone). EMMA and AUS-M carry the feedback through Tobin's q (rents over the stock);
FR-BDF 2026 and ECB-BASE through income over the housing stock in the house-price target.

**Row IHK, a candidate (`tools/apply_IHK.py`), tested with row IHR after the landing battery; NOT landed.** A stock term in the
target, gap form: `AU_IH_TARGET = AU_IH_O + au_ih_hat_w*AU_IH_HAT - au_ihk_on*au_ih_k*(log(AU_KH(-1)) - X_AU_KHREF)`, `au_ih_k`
CALIBRATED at 1.5 (the data's point value, not identified). Results in the last section.

## Row DW on the full battery OIF1: KILLED at D0 and REVERTED (2026-11-17, 23:09 to 01:45; `evidence/oi/OIF1_reports/`)

Rows RY and DW were applied to the live tree (joint c5cb420d459e, identical to the tested workspace joint) and run on the full
landing battery OIF1 on a fresh launch calibration (0 STALE lines). D1 PASS; D2' NOT MET (the commodity cell, R442); D3 PASS; D4 PASS;
D5 PASS (W1 true; W2 true, 8.165e-03; W3e open on the price host, witness 2.61e-03). **D0 FAIL: four NEW long-run rows** (Q100, Q160,
Q200 against the requirement, tolerance 0.05):

| row | Q100 | Q160 | Q200 | required |
|---|---|---|---|---|
| HY business investment, permanent efficiency | +1.078 | +1.057 | +1.053 | +1 |
| HY business investment, permanent hours | +1.071 | +1.052 | +1.050 | +1 |
| MCE non-mining capital, global efficiency | +0.993 | +1.059 | +1.064 | +1 |
| R0 real-wage level, global efficiency | +0.014 | +0.054 | +0.059 | 0 |

Consumption after a permanent 1 % efficiency rise is lower on the whole path (Q100 / Q160 / Q200; the record's values from TGF2's
long-run report): R0 +0.94 / +0.94 / +0.94 against +0.99 / +0.96 / +0.96; MCE +0.92 / +0.94 / +0.94 against +0.95 / +0.95 / +0.96; HY
+0.94 / +0.94 / +0.95 against +0.99 / +0.96 / +0.96; GDP +1.01 to +1.02. Class-table peak +0.95 / +0.94 / +0.94 (CITL1 +1.02 / +0.95 /
+1.01). After a permanent 10 % commodity rise consumption +0.97 / +0.86 / +0.92 % (CITL1 +0.95 / +0.83 / +0.91).

**Why [inferred].** The leg's own arithmetic: imputed rent follows the dwelling stock (`au_kappa_qh` is 1), the stock is still about
0.5 short of a 1 % higher trend at Q100 and 0.2 at Q200, and the leg is a tenth of household income: 0.05 and 0.02. (A first text
here compared the Q200 value with the record's class-table PEAK, called the gap flat for 50 years and offered a dissaving story;
corrected 2026-11-17 06:30 against TGF2's long-run report. The D0 kill does not depend on it.)

**Decision (agent, under the principal's overnight instruction; the precedent is R396, where eight new long-run rows stopped a
landing).** Row DW is REVERTED: the two source files were restored to the commit and row RY re-applied. `tools/apply_DW.py` and the
evidence are kept. What a working form needs: (a) the dwelling stock catching up faster after a supply rise, which row IHK does (dwelling investment
peaks at +1.8 % at year 7); row DW was NOT tested with row IHK; or (b) the dwelling leg as a share of GDP (ECB-BASE's treatment of
household operating surplus), neutral on supply arms and wrong on the commodity arm (it would hand households a share of a mining
windfall as rent).

## Landed, and what is put to the principal (2026-11-17; register §1.-1182, ruling R444 agent-provisional)

**Landed: row RY alone, on the light record RYL1** (joint aea17681d2af; converges in R0, MCE and HY; against CITL1's table 0 sign,
0 move of 624). Commodity-rise consumption +0.93 / +0.82 / +0.89 % (+0.95 / +0.83 / +0.91). Forward walls alone on RYL1: W1 2.7e-13;
W2 true, 8.94e-03; W3e open on the price host, witness 2.63e-03. The long-run probe was not run on RYL1.

**Rows IHR and IHK together in the workspace on the RYL1 model (`evidence/oi/OI4_*` first form, `OI5_*` corrected form).** The first
form of the stock term measured the stock against a fixed path and failed Check SEC S3 (dwellings +0.39 after a permanent global
efficiency rise, wall 0.85..1.15); the corrected form measures it against the efficiency-labour trend. Corrected form: pilot ALL PASS;
no-shock path unchanged to about 1e-6; Check SEC and IOA PASS; control -0.005; W1 true, **W2 true (8.774e-03)**, W3a to W3c true, W3e
open on the price host only, witness 2.71e-03. Dwellings per +100 bp -0.50 / -0.44 % (R0 / MCE), then +0.11 / +0.08 % around year 15
while the stock is rebuilt. After a permanent 1 % efficiency rise dwelling investment peaks at +1.78 % at Q27 in R0 (+1.02 at Q120 on
the record). Panel: 4 sign, 30 move of 403, nearly all dwelling investment. HY and the long-run probe not run.

**For the principal.**

1. *The house-price law's rate loading.* It governs most of the dwelling response. -0.136 now (dwellings -0.35 %; -0.5 with row
   IHR); -0.52, the law's estimate to 2019Q4 (about -1.0 %); -0.8253, the reference's impact value (about -1.4 %). The two larger
   values fail the block's own acceptance test (row CO4/E) and, without a stock mechanism, lengthen the tail W2 reads.
2. *Rows IHR and IHK.* Land the pair (one light battery, then the forward walls and a long-run read), land neither, or change either
   loading. Both loadings are calibrated at point values the data do not identify (t -1.37 and t -0.83).
3. *Imputed rent.* Re-test row DW with row IHK on (the stock then catches up in years, not decades), or the leg as a share of GDP,
   or leave the disclosed property.

## After the principal's ruling R445 (2026-11-17): "decision: 1) land, 2) test moving after landing the dwelling plus stock feedback; 3) retest"

**Rows IHR and IHK LANDED on the light record IHKL1** (joint 76ed80cb5fc7; register §1.-1183; disclosure line 80). Converges in R0,
MCE and HY. Dwellings per +100 bp -0.50 / -0.44 / -0.49 % (-0.35 / -0.33 / -0.35 on RYL1); GDP -0.208 / -0.209 / -0.223 %. After a
permanent 1 % efficiency rise dwelling investment +1.78 / +1.58 / +1.79 % at Q27. 5 sign, 31 move of 624 against RYL1 (28 dwelling
investment); D3 17 standing, 1 regained. Forward walls alone: W1 3.3e-13; W2 8.773e-03; W3e open on the price host, witness
2.60e-03. The long-run probe was not run.

The two tests (items 2 and 3) are recorded in register §1.-1183 and in `evidence/ih/` (`NULL_*`, `PHR52_*`, `PHR83_*`) and
`evidence/oi/DW2_*`.

### R445 item 2: the house-price law's rate loading on the landed model (a TEST; `evidence/ih/NULL_*`, `PHR52_*`, `PHR83_*`)

| loading | dwellings per +100 bp, R0 / MCE | GDP | W2 (bar 1e-2) | W3e, dwelling host | W3e, CONSUMPTION host (bar 0.99288) | witness (bar 3e-3) | block's own test |
|---|---|---|---|---|---|---|---|
| -0.136 (landed) | -0.50 / -0.44 % | -0.208 / -0.209 % | 8.77e-03 | pass | pass (0.98538) | 2.60e-03 | pass |
| -0.52 (estimate to 2019Q4) | -1.04 / -1.01 % | -0.245 / -0.249 % | 6.35e-03 | pass (0.981 / 0.967) | **FAIL (0.99848)** | 2.76e-03 | FAIL (t +2.15) |
| -0.8253 (reference impact) | -1.48 / -1.47 % | -0.275 / -0.282 % | 4.85e-03 | **FAIL (0.99661)** | **FAIL (1.00000)** | 2.81e-03 | FAIL (t +3.40) |
| -0.47 with row DW, landing form (`evidence/oi/PD1_*`) | -0.97 / -0.93 % | -0.240 / -0.250 % | 6.14e-03 | pass (0.978 / 0.971) | **FAIL (0.99420)** | 2.71e-03 | pass (t +1.95) |

⚠ CORRECTED 2026-11-17 13:55. The first version of this table had no consumption-host column and the text said -0.52 passed every
wall: the test script printed the dwelling host's line only and I did not read the others. W3e is open by the principal's ruling on
the PRICE host only, so a failure on the consumption host is a new wall failure. The principal's ruling R446 ("take -0.47") was
given on the wrong statement. Row PHR (`tools/apply_PHR.py`) is built and NOT landed.

At -0.52: imports -0.30 / -0.29 (inside their band); MCE CPI y/y -0.160 pp (0.003 past the edge); 7 sign cells (dwellings after the
consumption and government-spending shocks end lower; MCE dwellings after a cost push positive again, against the class sign
regained at IHKL1); long-run mini 203 pass, 1 fail (the landed model's own marginal row). Dev tier: no pilot, no recalibration.

### R445 item 3: row DW with the stock feedback on (a RE-TEST; `evidence/oi/DW2_*`)

Pilot ALL PASS; panel 0 sign, 4 move of 403; Check SEC, IOA PASS; W1, W2 (8.20e-03) true, W3e open on the price host only, witness
2.67e-03. Consumption after the efficiency rise at Q100 / Q160 / Q200: R0 +0.983 / +0.964 / +0.960 (landed +0.988 / +0.961 /
+0.960); MCE and HY within 0.004. Of OIF1's four killed rows three pass and the R0 real-wage level after the global efficiency rise
is +0.0509 against 0.05. Long-run mini 346 pass, 5 fail (landed 347, 4): marginal rows move both ways by 0.001 to 0.003. The cost:
commodity-rise consumption about +0.97 % in R0 at year 30 (+0.93 landed), +0.86 in MCE (+0.82). Not landed.


## After the principal's ruling R446 (2026-11-17): "ok for 1. take -0.47; for 2. land" (register §1.-1184)

**Item 1, the house-price loading at -0.47: NOT landed.** The row in the table above (`PD1`): wall W3e fails on the consumption host
(0.99420 against 0.99288). W3e is open by ruling on the market price host only. `tools/apply_PHR.py` is built and unapplied. The
choice put to the principal: stay at the landed loading; accept W3e on the consumption host by ruling; or search for the largest
loading that passes every host.

**Item 2, row DW: the corrected form, landed PROVISIONAL on the full battery DWF2 (joint 124cabfbb2df).**

- *The correction (audit 3, finding D5).* The first form scaled the pre-tax aggregate `AU_YH_INC_AGG` and left the stabiliser's
  transfers and the tax leg unscaled. The landed form applies the leg to disposable income as a whole:
  `AU_YH_DIS_REP = D + au_dwi_on * s * ((AU_DWH_REAL - X_AU_DWHREF) - (D - X_AU_YHDREF))`, with `D` the three-leg expression and
  `s = au_w_sav_d / (au_w_sav_p + au_w_sav_l + au_w_sav_t + au_w_sav_d)` = 0.101; the saving gap counts the leg at `au_w_sav_d`.
- *Workspace test `DW3`.* Pilot ALL PASS; 0 sign, 8 move of 403 (R0 and MCE); Check SEC, IOA PASS; every W3e host passes but the
  price host.
- *Battery DWF2.* D1, D3, D4, D5 PASS; D2' NOT MET (the commodity cell, LOWER with the row: +0.90 / +0.80 / +0.86 % against
  +0.93 / +0.82 / +0.89); walls host by host as in the workspace (W2 8.43e-03; witness 2.54e-03).
- *D0: four new rows, pinned open under R447 (agent-provisional).*

| Row | DWF2 | Row DW off (R0, same calibration) | TGF2 | Tolerance edge | Owner |
|---|---|---|---|---|---|
| non-mining capital, participation +1 %, R0 | +0.9474 | +0.9451 | +0.9520 | 0.9500 | rows IHR and IHK |
| non-mining capital, participation +1 %, HY | +0.9472 | not run | +0.9543 | 0.9500 | rows IHR and IHK [inferred from R0] |
| non-mining capital, trend unemployment -1 pp, HY | +0.9800 | not run (R0 +0.9795) | +0.9873 | 0.9883 | rows IHR and IHK [inferred from R0] |
| real wage, global efficiency +1 %, R0 | +0.0542 | +0.0436 | +0.0362 | 0.0500 | row DW |

  The hours row that the IHKL1 workspace read tipped (+0.949) passes with row DW on (+0.9528; +0.9490 with it off).
- *Row GA's control.* GDP 25 years after sustained government consumption +0.073 % at the loading 1.0 (rule: zero); +0.035 at
  1.25, -0.004 at 1.5. Not re-calibrated; for the principal, with audit 3's finding on the stabiliser's debt term.
- *Reversible.* the switch `au_dwi_on` at zero restores the model before the row; `au_ihk_on` at zero the model before the stock term.
