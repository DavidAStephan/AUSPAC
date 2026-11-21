<!-- model-sha1: 78f8eede4933cb42e362f067d3f4b17c3f9f7566 | repo-head: 0f8cc97 | flags:  | written: 2026-11-19 -->
# Household block, stage 3: the design (a SPEC for a ruling; nothing built)

The principal, 2026-11-19: "yes, do those three in your recommended order" (the short-run check; this design with calibrated propensities;
then the deeper econometrics). Companion notes: `HH_FRAMEWORK.md` (the review), `evidence/a3/hh/account/` (stage 1, the account on
history), `evidence/a3/hh/stage2/` (stage 2, the estimates). Design principle (the principal): consumption on NON-PROPERTY income plus
wealth; interest paid and received move household net lending and so next period's wealth; nominal interest is not real income.

## 1. The account (identities; every weight a data share)

Lines are the ABS household income and capital accounts (5206 Table 20, 5232 Table 33), which close to $2m on history (stage 1).

    non-property income   YNP = labour income (employees + mixed income) + secondary income receivable - secondary income payable
    net property income   NPI = dividends + interest received + imputed interest - interest paid
    dwelling surplus      GOSD
    disposable income     GDI = YNP + NPI + GOSD
    saving                S   = GDI - C
    net lending           NL  = S + net capital transfers - household capital formation

In the model's gap form (log deviations from the no-shock path), with the tax as a rate on labour income and shares of YNP from the
latest eight quarters (labour 88.3, secondary receivable 16.6, secondary payable 27.4, YNP 77.5 % of disposable income):

    ynp_gap = 0.786 x labour_gap + 0.214 x transfers_gap - 0.354 x tax_rate_gap          (the three weights: (88.3-27.4)/77.5, 16.6/77.5, 27.4/77.5)

and net lending as a share of non-property income, each coefficient the item's share:

    nl_gap = ynp_gap x 1 + npi_flow + gosd_flow - (C/YNP) x c_gap - (IH/YNP) x ih_gap     (C/YNP 1.083; household capital formation / YNP 0.168)

This ONE object replaces the saving gap `AU_S_H_GAP` (whose income weights sum to 1.315 against 0.826 on consumption) and is the
household leg of the sector balances in place of `AU_B_H` (section 6, the second step).

## 2. The balance sheet: three stocks, each an accumulation identity

Stocks as ratios to ANNUAL non-property income (stage 1, 2026Q2: net liquid assets -0.83, illiquid financial assets 3.87, housing 6.70).

    net liquid assets   NLA(t) = NLA(t-1)/(1+g) + [NL - transactions in illiquid assets] / (4 YNP)        no revaluation: deposits and loans are nominal
    illiquid financial  IFA(t) = IFA(t-1) x (1+rev_F)/(1+g) + transactions / (4 YNP)                       rev_F: the equity and bond revaluation the model has
    housing             HA(t)  = HA(t-1) x (1+rev_H)/(1+g) + (dwelling investment - depreciation) / (4 YNP)  rev_H: the house-price law

g is NOMINAL income growth. That is the whole inflation correction: inflation erodes net debt through the denominator, and nominal
interest paid lowers net lending in the numerator, so only the real part of interest reduces the ratio. No separate inflation term.

Transactions in illiquid assets are mostly contractual: employer superannuation contributions (inside compensation of employees) and the
imputed interest attributed to fund members (9.8 % of disposable income), which is income that is never cash. Rule proposed: a share of
labour income plus all imputed interest, the share set so the stock's transactions match Table 34 on history (about 10 % of income).
The ABS errors-and-omissions item (4.5 % of income, positive) is held at its history mean; it drops out of the gap form. [calibrated, to disclose]

Data check that the split is the right one (stage 1): deposits and debt move by transactions (other changes under 1 % of income a
quarter); illiquid assets move half by transactions, half by revaluation.

## 3. The consumption target

    c* = constant + permanent non-property income + gN x NLA + gI x IFA + gH x HA + the real-rate term

- **Permanent non-property income, unit coefficient**: homogeneity, imposed in every model of this family; the model's present
  construction (household potential income plus the present value of the income ratio) is kept, with `ynp_gap` in place of total
  disposable income. Stage 2 found expected income growth the one robust long-run term (t 2.2 to 4.2), which supports keeping it central.
- **The three propensities are CALIBRATED; the data here do not identify them** (stage 2: no wealth term significant in any form or
  sample; liquid assets -0.05 in 1990-2007, +0.26 with s.e. 0.19 in 2000-2019). Proposed values, each argued from a published Australian
  estimate and from what it implies at today's ratios:

  | | proposed | implies | source and reasoning |
  |---|---|---|---|
  | gN, liquid assets net of debt | 0.15 | 16 cents a year per dollar; a sustained +1 pp in rates lowers consumption about 0.10 % a year, cumulating until saving restores the stock | between the cross-country range 0.10 to 0.16 (Muellbauer 2012, RBA conference) and Williams' Australian 0.20 (2010); the 2000-2019 point here is +0.18 to +0.26 |
  | gI, illiquid financial assets | 0.035 | 3.7 cents per dollar on average; a 10 % revaluation of equities and superannuation raises consumption 1.4 % | RBA (May, Nodari and Rees, Bulletin March 2019, state panel 1988Q3-2018Q3): elasticity 0.12 to stock-market wealth, about 15 cents per dollar, slow and insignificant inside a year. Directly held equities are 0.96 of annual income of the 3.87; at 0.125 on them and 0.01 on superannuation and the rest (locked until retirement; Williams imposed 0.01) the weighted value is 0.035 |
  | gH, housing | 0.024 | 2.6 cents per dollar; a 10 % rise in house prices raises consumption 1.6 % | the same RBA study: elasticity 0.16 to housing wealth, about 3 cents per dollar, half of it inside two quarters, stable across sub-samples. 0.16 / 6.70 = 0.024. Williams' 0.06 was estimated with housing at 4 to 5 times income and conditional on credit conditions; at 6.7 times it would give an elasticity of 0.40 |

  Read on the RBA page itself on 2026-11-19 (rba.gov.au/publications/bulletin/2019/mar/wealth-and-consumption.html). The present model for
  comparison: 0.1 on a log net-worth gap, about 1 cent per dollar on every component alike, debt included; so these values roughly
  TRIPLE the model's response to asset prices (0.30 to a 10 % rise in all asset values against 0.10). That is the published Australian
  evidence, not a neutral re-arrangement, and it is the largest single judgement in this design. MARTIN (RDP 2019-07, core equations,
  read the same day): income and net wealth restricted to sum to one, a 100 bp cut raising long-run consumption 0.05 % (imposed small),
  and a LEVEL SHIFT in 2007Q1 for "an observed shift in the household saving rate", the same instability stage 2 found.
- **REVISED after item 1's fourth pass (2026-11-19, `evidence/a3/hh/stage2/HH_STAGE2_PASS4_REPORT.txt`): gN at 0.15 is NOT proposed.** With a
  shift in saving behaviour allowed for (a 2007Q1 step, as MARTIN carries), on 1990-2025 the long-run coefficient on liquid assets net of
  debt is -0.04 (s.e. 0.05) and 0.15 is rejected (t -3.8; -2.4 to -3.3 in the variants), while 0.035 on illiquid assets and 0.024 on
  housing are not rejected (t -0.6, -0.6). Debt rose while saving fell before 2007, so without a measure of credit supply the debt term
  picks up borrowing to consume: that is the identification problem the credit-conditions index exists for, and this test does not solve
  it. But the rule here is not to impose a value against the data's test of it. PROPOSED INSTEAD: ONE propensity on net financial wealth,
  liquid and illiquid alike, gN = gI = 0.035 (against the liquid-assets estimate: t -1.5, not rejected), gH = 0.024. The accounts still
  carry the three parts, so a different gN is one parameter away. CONSEQUENCE, stated plainly: the cash-flow effect of interest is then
  small again (a sustained +1 pp lowers consumption about 0.025 % a year, cumulating), because that effect IS gN; the design still
  changes the income measure, the accounting, and the response to asset prices.
- **The real-rate term** stays as it is until item 1 (ported; stage 2 found no direct real-rate effect in any form, t under 1).

## 4. What happens to interest, dividends and imputed income

None is in the target's income. Interest paid and received and cash dividends are in net lending and reach consumption through
liquid assets at gN. Imputed interest and employer contributions accrue to illiquid assets at gI. The dwelling surplus is in income and
in consumption alike and cancels in saving. Residents' mining income (rows CT, RY) becomes a dividend flow into net lending and an
equity revaluation, in place of 11 % of the target's income at unit elasticity: the commodity arm's consumption (D2' not met, R442)
is expected to fall well below its bar. [inferred; a Tier D read at stage 3]

## 5. What is removed

`AU_S_H_GAP`, `AU_FWSTOCK_GAP` (0.95 decay, 1/16 flow weight, 0.1 on the output gap: three ported numbers), `AU_WEALTH_GAP` and its typed
shares, the debt block nothing reads (`AU_D2Y_GAP`, `AU_TO_GAP`, `AU_DSR_GAP`, `AU_DEP_INC_GAP`, `AU_DY_BAR_GAP`, `AU_BLR_HAT`,
`AU_MAPI_HAT`, `AU_MAPU_HAT`), `AU_TGAIN`. The property-income leg leaves `AU_YH_INC_AGG` and `AU_YH_DIS_REP`.

## 6. Order of building (each step a gap-form row with a switch, dev tier first)

1. **The account and the stocks as REPORTING objects** (read by nothing): identities checked on history and on the no-shock path by a
   guard (the Check IOA / Check CA pattern). No class cell can move. A light battery.
2. **The target reads them** (switch `au_hh3_on`): non-property income and the three stock terms in place of total income and the
   wealth gap. Tier D for the class panel, the long-run arms and the forward walls BEFORE any battery: the stock-flow loop adds a slow
   stabilising root (consumption above target lowers liquid assets at about 4 % a quarter of the consumption gap), and the consumption
   host of wall W3e has been near its bar.
3. **One household balance**: `AU_B_H` replaced by net lending in the sector balances (the flow-of-funds block and the rest-of-world
   residual). Its own row: it touches net foreign assets.
4. **Removal** of section 5's objects once nothing reads them.

## 7. Short run (item 3, run 2026-11-19 in the model's own frame: `tools/a3/hh_sr_t0.m`, `evidence/a3/hh/stage2/HH_SR_T0.txt`)

The host's left side net of its error correction and expectation terms, on the three live short-run legs; governing sample ex-2020-21
(one dummy a quarter), T 115, model ee2f442d6f41:

| leg | estimate | OLS t / NW t | imposed | t against the imposed value |
|---|---|---|---|---|
| output gap | +0.180 | 3.2 / 2.4 | 0.08 (R380) | +1.8 / +1.3: not rejected |
| labour-income change, lagged | +0.099 | 1.8 / 2.5 | 0.18 (ported, FR-BDF) | -1.5 / -2.0: borderline |
| transfers change, lagged | -0.022 | -2.9 / -4.3 | +0.031 (derived from 0.18) | -6.9 / -10.3: REJECTED, significant with the opposite sign |

The three legs at their imposed values fit worse than free by BIC +35.8, nearly all of it the transfers leg. Timing does not rescue it:
current-quarter transfers -0.002 (t -0.3); current and lagged together -0.021 and -0.034. An unemployment-change leg adds nothing once
the output gap is in (-0.003, t -1.2, BIC +3.2), so the stage-2 unemployment result is the output-gap leg's information. The speed left
free in this frame (sizing only: the expectation terms are minted at 0.12) is 0.056 (t 4.7; against 0.12, t -5.4).

**Proposed for the short run** (each a row of its own, dev tier first; NOT built): the transfers leg to ZERO by row CF0's rule (keep an
estimate only if significant WITH the theory sign; the negative sign reads as transfers rising in downturns, not as households cutting
spending when paid) and disclosed; the labour-income leg and the output-gap leg stay (neither rejected); no unemployment leg. The speed
is re-examined with the new target at stage 3 step 2, where the expectation terms are re-minted anyway.

## 8. Stated limits and open choices

- gN, gI, gH are literature values, not estimates. Item 1 (a credit-conditions term, forecast-based permanent income, the sample back to
  1988) may narrow them or may not.
- The stock ratios trend on history (debt 0.7 to 1.9 times income since 1988). The gap form reads deviations from the no-shock path, so
  the trend does not enter simulations, but the launch ratios set the size of every stock effect and are a choice (latest quarter proposed).
- R0 and HY need expectation terms for the new target components (audit 2's finding G5: the present wealth leg has none).
- Rows CT, RY, DW, TR and A1 were built on the present income measure and are re-derived, not carried over.
- The standing instruction that targets follow the reference models (2026-11-15) is set aside for this block by the principal's design
  of 2026-11-19; no reference model has this form (FR-BDF: total income, no wealth; ECB: three incomes and total wealth).
