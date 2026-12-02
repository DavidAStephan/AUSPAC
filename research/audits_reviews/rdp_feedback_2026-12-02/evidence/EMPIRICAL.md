<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# RDP review 2026-12-02: the empirical reads (step 4 of TRIAGE.md)

Runner: one MATLAB session at a time, in the foreground. Three runs of one script, each preceded by checkcode (0 messages other than
alignment and inv() style). The last run is the record. Nothing under `auspac/`, `archive/`, `documentation/` or `data/` was written. No Tier D
run was needed: all six reads are data reads.

- Script: `tools/emp_reads.m`. Output: `evidence/emp/emp_reads.txt`, log `evidence/emp/emp_reads.log`, token `EMP READS: DONE`.
- **Frame** [stated]: the blocks' own. CWD is `auspac/blocks`. The script reads the warm `../data/dbase_updated.mat` (mtime 2026-12-01 19:25,
  the same minute as the joint 547db798bba7; `model_facts --check` FRESH) as a dseries. It reads a temp copy and never writes the original.
  Parameters come from `auspac/aux/auspac_model_object.json`. The CPI components are read through `h2a_pick` and `auspac_cut`, as in
  `prices.m:394`.
- **Every read starts with a self-check.** The script re-fits the shipped coefficient in the same frame before it runs any variant. All seven
  checks reproduce to machine precision [stated, emp_reads.txt]:

  | shipped value | reproduced |
  |---|---|
  | `au_xnr_gamma` 0.535739 | diff 0 |
  | `au_ecm_pac_m` 0.151506, `au_m_pac_L1` 0.145484 | diff 3e-17 |
  | `au_sp_rho` 0.459827 | diff 6e-17 |
  | `AU_RW_L` identity | diff 0 |
  | energy-law residual `res_AU_PI_AU_EN` | diff 9e-16 |
  | `au_pc_en` 0.046470, `au_pc_lvl0`, `au_gstpt_sr` | diff 0 |

  The energy history equals the 0.50/0.35/0.15 CPI blend in every quarter except the seed quarter, 1993Q2.
- **Critical values are simulated, not quoted** [stated]: a Monte Carlo under the null of each test exactly as run, 20,000 draws. At 5 %:

  | test | critical value |
  |---|---|
  | ADF with a constant | -2.85 to -2.88 (T 100 to 134) |
  | ADF with constant and trend | -3.43 (lag 1), -3.40 (lag 4) |
  | Engle-Granger, one estimated slope, constant and trend in the levels regression | -3.68 (T 118 and 126), -3.66 (T 100) |
  | Engle-Granger, constant only | -3.26 (T 118) |

- **How the pandemic quarters are handled** is reported three ways, because it changes the answers:
  - all quarters;
  - the 2020-21 *rows* dropped (WP1's mask);
  - the 2020-21 *levels* set missing, so that no row reads them.

  ⚠ Dropping the rows only still lets the 2022 rows read 2021 levels, and in the export test that alone inflates the statistic, -5.81 against
  -4.46 [stated]. The "levels missing" form is the clean one.

---

## E1. Comment 175: is the non-resource export target cointegrated?

The block's own levels regression (`exports.m:102-108`):

`log X_NR - au_xnr_wdr*WDR_L = c + gamma*RER_PQ_GAP + tau*trend (+ eight 2020-21 dummies)`, 1995Q1..2026Q2.

The residual is taken **without** the dummies' fitted values, which is the gap the model carries (`AU_X_NR_GAP`). The test is Engle-Granger
with one estimated slope, constant and trend; the 5 % critical value is -3.68.

| fit | gamma (NW8 t) | ADF(4), all quarters | ADF(4), 2020-21 levels missing | ADF(1), same | ADF, AIC lag |
|---|---|---|---|---|---|
| the block (8 dummies), shipped | 0.536 (5.82) | -3.41 | **-4.46** | -5.10 | -5.10 (p=1) |
| no dummies | 0.458 (4.01) | -3.68 | **-3.90** | -4.53 | -4.53 (p=1) |
| to 2019Q4 | 0.618 (11.38) | -3.21 | -3.21 | -3.89 | -3.89 (p=1) |

**Reading** [stated; the interpretation inferred]:
- With the pandemic quarters' levels left out, the shipped target is cointegrated at 5 % (-4.46 against -3.68), and so is the undummied fit.
- With 2020-21 in the levels, the residual sits at or short of the critical value.
- On the pre-2020 sample it rejects at the AIC lag (1) but not at four lags.

So the support is real but depends on the sample and the lag. It is not a robust 5 % rejection across every choice.

The block's own Tier 0 (`close_out_2026-11-13/evidence/a3/tr_exports_t0.txt`, 11-17, row XT) printed ADF(4) -3.85 against an approximate
-3.78, residual built with the dummies' fitted values. Same verdict.

The elasticity moves from 0.458 to 0.618 across the three fits, as the reviewer says. The pandemic dummies matter to the elasticity (0.458
against 0.536).

**For the block report and the paper:** print the "levels missing" ADF and the full-sample one beside it, with the simulated critical value. The
Tier D sensitivity the verifier proposed (`au_xnr_gamma` 0.458 and 0.618) was not run here. ⚠ It moves a slope on a level term with the
constant unmoved, so read deviations only.

## E2. Comments 206 and 254: the import target gap and the import ECM

**The gap** `AU_M_O - log AU_M` (`imports.m`). Every slope is imposed and only the constant is estimated, so the DF test with a constant
applies (5 % critical -2.86 / -2.85).

| sample | ADF(1) | ADF(4) | ADF with trend (1) / (4); critical -3.43 / -3.40 |
|---|---|---|---|
| block range 1995Q1..2026Q2 | -2.52 | -2.27 | -3.43 / -3.02 |
| 2020-21 levels missing | -2.23 | -1.86 | -3.28 / -2.45 |
| to 2019Q4 | **-3.34** | **-2.93** | -3.65 / -3.01 |

The gap ends at **-0.118** in 2026Q2: imports are 12 % above target.

**Reading** [stated; the interpretation inferred]:
- On the full sample a unit root is not rejected, with or without the pandemic, and leaving a trend free does not rescue it (the borderline
  -3.43 is at lag 1 only).
- Before 2020 the gap is stationary.

The reviewer's concern holds, and it comes from 2022-26, not from 2020-21.

**The ECM** (`imports.m:207-213`; OLS with classical t, which is the block's convention; NW4 also printed):

| sample / form | speed (t) | own lag (t) | intercept (t) |
|---|---|---|---|
| the block, shipped | 0.1515 (3.59) | 0.1455 (2.21) | none |
| ex 2020Q1-2021Q4 (= one dummy per quarter) | 0.1464 (3.40) | 0.1992 (2.62) | none |
| with an intercept | 0.1515 (3.70) | 0.0981 (**1.49**) | +0.00631 (**2.94**) |
| ex 2020-21 + intercept | 0.1563 (3.77) | 0.1115 (1.44) | +0.00739 (3.30) |
| to 2019Q4 | **0.3278** (6.08) | 0.0971 (1.25) | none |
| to 2019Q4 + intercept | 0.3124 (5.63) | 0.0775 (0.98) | +0.00258 (1.14) |
| 2003Q1 on, ex 2020-21 | 0.1366 (2.59; NW4 1.66) | 0.2107 (2.41) | none |

**Reading** [stated; the interpretation inferred]:
- The eight pandemic quarters do not decide either coefficient (0.146 against 0.152).
- Two other things do:
  1. The speed halves when 2020-26 is added (0.33 before).
  2. Once an intercept is allowed, it is significant and the lag falls below the block's own 1.96 rule.

The intercept is mean import growth the equation's imposed drifts do not carry. The equation subtracts `au_g_m/100` = 0.00554 from import
growth, whose history mean is 0.01461, and `AU_G_IAD` (mean 0.00750) from index growth, whose mean is 0.00837. The pre-2020 intercept is
insignificant (t 1.14), so the drift too is a 2020-26 feature [inferred].

The pattern of a non-stationary gap, a halved speed and a significant intercept, all arising after 2019, suggests a level shift in the import
share that the target does not carry [inferred, not tested].

**Ruling question for the principal (imports block):** sample (to 2019Q4 or full), intercept, and whether the target needs a share term.
The verifier's Tier D proxy `DEV_SET="au_ecm_pac_m=0.3278,au_m_pac_L1=0.0971"` was not run here. Imports are not a PAC host, so nothing is [superseded] (trial settings, or the record before this review, joint 547db798bba7)
minted and a DEV_SET is a valid read. ⚠ The 2026Q2 launch gap of -0.118 is "load-bearing" (R127): a faster speed closes it faster on the
no-shock path, so read deviations only.

## E3. Comments 111 and 85: the historical exchange-rate gap and its law

**What holds on history** [stated]:
- `AU_PV_FRB = X_AU_FRBREF` exactly (max difference 0).
- `AU_PCOM_L = AU_PCOM_BAR` exactly.
- So the law's interest and commodity-cycle brackets are both zero on history. The premium's history is `S - 0.775*S(-1)`, and its AR(1)
  through the origin reproduces `au_sp_rho` 0.4598 (se 0.078).

**Unit root in the gap.** DF with a constant; 5 % critical -2.87 / -2.85.

| sample | sd | AR1 | ADF(1) | ADF(4) (= AIC lag) |
|---|---|---|---|---|
| 1993Q1..2026Q2 | 10.79 | 0.944 | -2.35 | -1.48 |
| 1995Q1 on | 10.16 | 0.936 | -2.37 | -1.59 |
| to 2019Q4 | 11.32 | 0.943 | -2.45 | -1.67 |

**Comment 85's test.** The history gap rebuilt with other commodity loadings on the equilibrium, using `financial_anchors.m`'s norm, the mean
of the finite `AU_PCOM_BAR`, which equals `au_pcom_norm`:

| loading | sd | ADF(1) | ADF(4) | gap at 2026Q2 | premium AR(1) |
|---|---|---|---|---|---|
| 0.214 (the record) | 10.79 | -2.35 | -1.48 | -18.64 | 0.460 |
| 0.30 | 9.20 | -2.93 | -1.85 | -17.10 | 0.406 |
| 0.3996 (the projection's long run) | 8.43 | -3.56 | -2.35 | -15.32 | 0.389 |

`AU_S_GAP` regressed on `100*AU_PCOM_BAR` loads -0.190: the record's gap still carries 0.19 of the commodity level.

**The gap law in level form**, NW8, n 133. The law imposes beta = 1 on `-(1-0.775)*(PV_FRB - mean)`:

| form | estimate | se | t against the imposed value | t against 0 |
|---|---|---|---|---|
| `S - 0.775*S(-1)` on the term | beta -0.320 | 0.623 | -2.12 (against 1) | -0.51 |
| + the lagged quasi-difference | beta -0.152 | 0.423 | -2.72 (against 1) | n/a |
| free: `S = c + rho*S(-1) - load*(PV - mean)` | load +0.0001 (rho 0.947, se 0.032) | 0.124 | -1.81 (against the law's 0.225) | n/a |

**Reading** [stated; the interpretation inferred]:
- The record's history gap is not stationary at any lag. It becomes stationary at lag 1, but not at lag 4, only when built with the
  projection's own commodity loading. This is consistent with comment 85: the 0.214-on-history versus 0.40-on-projection split leaves commodity
  level in the gap.
- That split also moves `au_sp_rho` (0.460 against 0.389) and the launch gap (-18.6 against -15.3). Of these, only `au_sp_rho` reaches
  deviation IRFs.
- The interest leg has no support on history: the point estimate is about zero or negative, and the imposed unit loading is rejected at
  5 % (t -2.1 to -2.7).
- It is FR-BDF's UIP form (R478), a theory target the coefficient policy allows. What is owed is the disclosure that the data reject its size,
  beside `au_sp_rho`.
- The commodity-cycle leg (`au_s_tot` 3) cannot be tested on history: the cycle is identically zero there (comment 180).

This repeats the verifier's Python read in the block frame. The numbers agree up to rounding: sd 10.79 here against 10.75, and t against 1
of -2.12 here against -2.08; the ADF values, premium AR(1)s, launch gaps and loadings match.

## E4. Comment 264: the markup gap `AU_RW_L = AU_PQ_O - log AU_PQ_NM`

The test follows WP1's rule (`va_price_ulc_scope_2026-11-07/tools/wp1_t0.m`): ADF with a constant, 4 lags, 1995Q1 on, excluding 2020-21. The
unit vector is imposed, so the DF critical value applies (-2.85).

| sample | ADF(0) | ADF(1) | ADF(2) | ADF(3) | ADF(4) | AIC lag |
|---|---|---|---|---|---|---|
| WP1's rule (2020-21 rows dropped) | -3.11 | -3.15 | -3.07 | -3.18 | **-2.88** | 0 |
| 2020-21 levels missing | -3.10 | -3.12 | -2.70 | -2.63 | -2.44 | 0 |
| 1995Q1 on, all quarters | -3.22 | -3.14 | -2.61 | -2.61 | -2.18 | 0 |
| to 2019Q4 | -2.38 | -2.33 | -2.18 | -2.27 | -1.91 | 0 |

The free vector (Engle-Granger, constant) has slope 0.968; ADF(4) on its residual is -2.45 against a critical -3.26.

**Reading** [stated; the interpretation inferred]:
- By WP1's exact rule the current gap is at the 5 % border (-2.88 against -2.85).
- At the AIC lag (0) it rejects in every sample that includes 2022-26 (-3.10 to -3.22).
- It does not reject at four lags once the 2020-21 levels are kept out, nor on the pre-2020 sample at any lag, nor with the vector free.

Disclosure 60's "-2.48, not cointegrated" was computed on the row-WP3 target, before capital deepening was netted (row KD). On the current
target the evidence is mixed: lag 0 or 1 rejects, lag 4 does not, and the pre-2020 data do not.

The paper should quote this table, not the older -2.48. It should also say the wage-side evidence is a level coefficient conditional on the
imposed unit vector. No model change; R423 stands.

## E5. Comment 70: seasonality of the quarterly CPI inputs

**The inputs.** `100*dlog` of ABS 6401 ORIGINAL series, 1994Q1 on; F(3, ~126) on centred quarter dummies, 5 % critical about 2.68 [stated]:

| series | F | p | share of variance | Q1..Q4 effect, pp | F, ex 2000Q3 and 2020Q2-Q3 |
|---|---|---|---|---|---|
| headline CPI | 1.62 | 0.19 | 3.7 % | +0.02 -0.06 +0.17 -0.13 | 1.02 |
| food | 0.91 | 0.44 | 2.1 % | +0.17 -0.22 -0.03 +0.08 | 0.88 |
| electricity | 4.86 | 0.003 | 10.4 % | +1.46 -1.43 +1.23 -1.27 | 4.46 |
| automotive fuel | 1.28 | 0.29 | 3.0 % | -0.34 +1.51 +0.03 -1.21 | 2.69 (p 0.049) |
| gas | 18.40 | 0.000 | 30.5 % | +1.03 -1.14 +2.00 -1.88 | 18.55 |
| the energy blend the law reads | 2.40 | 0.071 | 5.4 % | +0.50 +0.08 +0.75 -1.33 | 2.63 (p 0.053) |

**The energy law** (`prices.m:1317-1319`). `au_en_rho` 0.1518 and `au_en_ecm` 0.0317 are PORTED from the reference, not estimated in this
block. Its residual at the ported values carries a strong quarter pattern: F 7.67, p 0.000, 15.4 % of variance, effects +1.85 -1.15 +0.37
-1.07. Re-fitted freely in the law's own form (`au_en_omega` held), NW4, n 130:

| fit | rho (t) | ecm (t) | dummies |
|---|---|---|---|
| no constant (the law's form) | 0.205 (3.54) | 0.026 (1.32) | none |
| + constant | 0.202 (3.48) | 0.038 (1.74) | none |
| + constant + quarter dummies | 0.206 (4.30) | 0.032 (1.57) | Wald/3 7.14 |
| no constant + quarter dummies | 0.208 (4.37) | 0.022 (1.16) | Wald/3 7.11 |

**The consumption-deflator energy leg** (`prices.m:2421-2454`, reproduced exactly):

| fit | `au_pc_en` (t) | own lag | quarter dummies |
|---|---|---|---|
| shipped | 0.0465 (4.50) | 0.0946 | none |
| + quarter dummies (GST impact held) | 0.0476 (4.61) | 0.0862 | Wald/3 1.44, not significant |
| energy leg seasonally adjusted | 0.0475 (4.71) | 0.0867 | none |

The HFCE deflator inflation (ABS 5206, SA) has no quarter effect (F 0.23), and neither does the fit's residual (F 0.84).

**Reading** [stated; the interpretation inferred]:
- Headline CPI and food carry no residual seasonality.
- Electricity and gas do, strongly, and the energy blend is borderline (p 0.05 to 0.07).
- The seasonality sits in the energy law's history residual. The law's coefficients barely move with quarter dummies: rho 0.202 to 0.206,
  ecm 0.038 to 0.032, and the ported values are not re-estimated here at all.
- `au_pc_en` moves by 2 % (0.0465 to 0.0476).
- Residuals are zero on the projection, so no deviation IRF is touched [inferred]. What remains is the historical energy residual and the
  launch quarter: 2026Q2 is a Q2, -1.15 pp in that residual. That is a forecasting matter, outside the standing priority.

The paper should state the treatment: original series; headline and food not seasonal; the energy residual seasonal and absorbed in
`res_AU_PI_AU_EN`. No model change.

## E6. Comment 221(a): the commodity drift on the current series

The test is the mining block's form, `AU_PCOM_BAR = AU_PCOM_BAR(-1) + drift`. On history `AU_PCOM_BAR = AU_PCOM_L` exactly [stated], and
`AU_PCOM_L` is the real US$ price (row SP.H5).

| sample | drift, per quarter | t | NW4 t |
|---|---|---|---|
| 1995Q1 on (the mining range rule), n 126 | +0.00333 | 0.59 | 0.41 |
| 1993Q2 on, n 133 | +0.00333 | 0.62 | 0.43 |
| 2003Q1 on, n 94 | +0.00709 | 0.95 | 0.67 |

The real A$ price, `AU_PCOM_AUD_L`, gives +0.0028 to +0.0042 per quarter (NW4 t 0.41 to 0.48).

**Reading** [stated]: on the series the model uses, the drift is not significant, so zero drift is not imposed against a significant estimate.

The "+0.010012/q and SIGNIFICANT" in `auspac/blocks/mining.mod:298` and `mining_block_report.txt` belongs to the superseded nominal A$ series
(§1.-82, before row SP.H5). It should be corrected in the block source, the block report and the paper. That is an edit under `auspac/`, not
made here. Comment 221(b), a profile with a smoothed trend, needs the comment-58 tool and was not run.

---

## Not done (this runner's limit of six)

| comment | why not | cheapest next step |
|---|---|---|
| 181 (high) | Needs the prices block's conditional PAC NLS re-run on annual-only and pre-M6 deflator data. That is a block re-estimation, beyond a data read. The verifier's indicator read (AR1 of quarterly VA inflation runs from -0.14 to +0.91 across indicators that all meet the same annual totals) already shows the lag is not identified independently of the indicator [stated, `verify_prices_181_indicator_read.txt`]. | the block's NLS in a clone with the alternative deflator CSV; then a screen, not Tier D (`au_pq_pitar` is derived from L1) |
| 107 | posted-rate law re-fit plus two Tier D reads | one OLS on `AU_I_LH`, then `DEV_SET` reads |
| 119, 124 | PAC-consistent (EC, L1) grid (`sp_k_pacnls.m`) and native-aggregate fits: block NLS | one block-frame MATLAB session |
| 126 | the user-cost OLS with the Fisher term tied | one OLS, block frame |
| 58, 221(b) | mining speed profile (`tr_pac_t0.m`) with an extended grid | one block-frame run |
| 29 | raw ABS 5206 industry table, chain-volume non-additivity | Python on the raw table |
| 75 | belief-law RMSE and coefficient-equality tests | one script over the `AU_BS_*` laws |
| 110 | consumption speed profile with and without the realised gain | block NLS |
| 180 | depends on a history trend that does not exist (85's rebuild) | none until then |
| 141, 45 | one-sided HP / real-time gaps (forecast-side) | the verifier's `verify_provenance_hp_realtime.py` extended |
| 211, 239, 193 | data and provenance reads with no model consequence for properties | paper disclosures |
| 115 | bootstrap over companion coefficients | optional |

## Ruling questions this produces (each carries its test)

1. **Imports (206, 254)**, E2. The gap has a unit root on the full sample (ADF -2.52) but not to 2019Q4 (-3.34). The speed is 0.33 before
   2020 and 0.15 with 2020-26. An intercept is significant (t 2.94) and kills the lag. Options:
   - (a) keep and disclose;
   - (b) estimate to 2019Q4;
   - (c) a share term or intercept in the target.

   Test: Tier D `DEV_SET="au_ecm_pac_m=0.3278,au_m_pac_L1=0.0971"` against the NULL control (IHEL1, 0 of 208 cells), deviations only. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
2. **Exchange-rate history (85, 111)**, E3. Building the history equilibrium with the projection's own two-part commodity law would make the
   gap closer to stationary and move `au_sp_rho` from 0.460 to about 0.39. Test: Tier D `DEV_SET="au_sp_rho=0.389"`. The interest leg's unit [superseded] (trial settings, or the record before this review, joint 547db798bba7)
   loading is rejected on history (t -2.1): disclose it, as it is a theory target.
3. **Export target (175)**, E1: disclose. Cointegrated at 5 % with the pandemic levels left out (-4.46 against -3.68), not with them in
   (-3.41), and only at lag 1 before 2020.
4. **Markup gap (264)**, E4: disclose the current table in place of the older -2.48. R423 stands.
5. **Seasonality (70)** and **commodity drift (221a)**, E5 and E6: paper and block-report corrections only.
