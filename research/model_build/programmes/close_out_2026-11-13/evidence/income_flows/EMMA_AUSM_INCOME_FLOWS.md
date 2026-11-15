# How EMMA and AUS-M carry the flow of incomes, read against AUSPAC

<!-- model-sha1: 0894983795b04f00fd9ed454f64e52d65758a22a | repo-head: 6a1e1c4 | flags:  | written: 2026-11-15 -->

Asked for by the principal on 2026-11-15 ("read the EMMA or AUSM model details for ways to handle the flow of incomes in a
macro-econometric model"). Sources, all in the repository: `references/emma/14.incblock.prg`, `9.hhblock.prg`,
`16b.netlendingblock projection.prg`, `11.pubblock.prg`, `emma.pdf` (section on household consumption; the fiscal rule, eq. 15);
`references/ausm/AUS-M Doc - Equation Listing EV.txt` (C1, C5, C15, D17 to D29, G1 to G3, G6). Everything below marked [stated] is
read from those files; what it implies for AUSPAC is [inferred] and is not built.

## What the two models do

| question | EMMA (Treasury) | AUS-M (Outlook Economics, TRYM lineage) |
|---|---|---|
| Income in the consumption function | NON-PROPERTY income after tax: compensation of employees + gross mixed income + social benefits + other secondary income - tax on that base, unit elasticity (`ynpiz`, `eq_cons`) | after-tax labour income plus benefits (`ynz`, C15) |
| Property income | not an income flow in consumption: it enters "in capitalised form as wealth", housing and non-housing net worth over income (`emma.pdf`, eq. 2a) | the same: private wealth `vmz` at market value (capital x the share-price index, net of foreign-held equity and foreign debt, plus government debt held, plus housing), C1 and C5 |
| A direct terms-of-trade term in consumption | none | yes: world mining export prices relative to world consumer prices, `c5con` in C5, estimated, on top of the routes below |
| Where a public windfall goes | the personal income tax RATE moves against a net-debt target (level and change of the debt gap; TRYM's rule, 0.007 and 0.12; held constant in this vintage's projection file), so the windfall reaches households as lower tax on labour income, slowly | the same rule on the labour tax rate `rtn` (G1) |
| Company tax base | operating surplus by industry NET of depreciation (`ytb_bu`) | capital income net of depreciation by industry and of interest paid overseas (`ykz`, G6) |
| What foreign owners receive | dividends = business disposable income (surplus + interest received - interest paid - company tax) less the retained earnings that fund investment, smoothed (0.85 / 0.15), split by EQUITY SHARE of households, government and the rest of the world; no mining-specific ownership | foreign-held equity x the after-tax capital income yield on the market value of capital (D17): net of tax and of depreciation |
| Interest | every debt position is a stock with a who-to-whom rate: households, business, government and the world each pay and receive `stock(-1) x rate` (`YDEZ_*`) | government interest to the private sector and overseas, private interest overseas (D19 to D21) |
| Closure | four sector accounts (households, government, business, world): gross disposable income, saving, net lending and financial stocks, with identities the code CHECKS: primary balances sum to GDP less net income abroad (`ypib_check`), secondary balances sum (`ysecondaryb_check`), net lending sums to zero (`ynlz_check`), each sector's transactions equal its net lending (`trans_check_*`) | stock-flow identities for each overseas and government position (D22 to D29) |

## What this says about AUSPAC's open rows

1. **The public share of a commodity windfall (finding F3; the term `au_c_tg` in the consumption target).** Both models return it
   through the budget's instrument and so through MEASURED household income, at the pace of the fiscal rule. Neither nets the
   resource-driven part of the instrument out of household income, as AUSPAC's transfer law does (`AU_TAU_G_GAP - AU_TAU_G_RES`), and
   neither pays it through an add-on to the consumption target at about 55 cents in the dollar. AUS-M's direct terms-of-trade term is
   an estimated extra, not a replacement for the budget route. This supports the candidate row (transfers read the whole stabiliser;
   the target's add-on off), and it supports reading its size as what the accounts imply.
2. **Foreign owners paid gross of depreciation (finding C2).** Both models pay owners out of income net of depreciation and tax.
   EMMA goes further: owners receive what is left after retained earnings fund investment. AUSPAC pays `au_phi_fo` of the after-tax
   mining surplus at once.
3. **Residents' mining income (finding F4, re-read).** Neither model passes operating surplus to households as income one for one.
   EMMA and AUS-M carry profits to households only as capitalised wealth. AUSPAC (FR-BDF's form) carries property income as a flow
   that moves in proportion to the distributed surplus, and its wealth term has no market-value equity (`AU_WEALTH_GAP`: house
   prices, the dwelling stock, debt, a saving-accumulated financial stock), so profits are counted once. No change indicated.
4. **Household and government interest (finding D4; government interest paid to no private account).** Both models book interest
   who-to-whom from stocks. AUSPAC books government interest in the budget and household interest only as a first difference in the
   consumption host; neither is anyone's income. In EMMA's and AUS-M's consumption functions the receipts would not enter the income
   term anyway (property income is capitalised), so the gap matters for the ACCOUNTS (who holds the debt, the external income
   balance) more than for consumption.
5. **The instrument: an account that must close.** EMMA's four sector accounts with coded adding-up checks are what would have caught,
   mechanically, the three defects this programme found by reading: the stabiliser half paid (row FC1), the stabiliser's resource
   part paid to no account (F3), and government interest received by nobody. AUSPAC walls the product account (Check IOA), the
   sector volumes (Check SEC) and the external stock (Check CA), but not the allocation of income: no identity says that household,
   government, business and foreign disposable income sum to national disposable income. A probe that builds that table on any
   simulated path, with the unallocated residual printed, is the natural next instrument.

## A first income account on the commodity arm (the landed model, R0, a permanent 10 % commodity-price rise, year 20)

Read from `totperm_income_account_YTL1.txt` (`tools/irf_vars.m`, shock less no-shock, the record YTL1). Dollar differences are
converted to shares of nominal GDP with the GDP level the resource-revenue identity implies (about $2,465bn a quarter at year 20)
[inferred]; household transfers are converted with the transfer weight in household income and an assumed household income share of
60 % of GDP [inferred]. A table of orders of magnitude, not an identity that closes.

| flow, % of quarterly GDP | change |
|---|---|
| GDP, income side | +1.48 |
| of which the mining surplus | +1.34 |
| of which compensation of employees | +0.10 |
| paid to foreign owners (`AU_OWN_N`) | +0.71 |
| public share: company tax and royalties (`AU_REV_RES_GAP`) | +0.29 |
| left with resident mining companies | about +0.34 |
| household property income (`AU_PROPN`) | +0.13 |
| the budget's payout booked (`AU_TAU_G_GAP`) | +0.42 |
| of which reaches households as transfers | about +0.12 |
| of which the consumption target's add-on is worth, in consumption | about +0.14 |
| booked as paid, received by no account | about +0.16 |

The last row is finding F3 in numbers: about two fifths of the payout the budget books on this arm reaches nobody.

## The two candidate rows, read in the dev tier (2026-11-15 evening; nothing applied)

- **Transfers read the whole stabiliser, the target's add-on off** (`tools/dev_patch_tg.py`, `TG_ROWS=TR` with the add-on's coefficient `au_c_tg` switched off as a test
  value, the live value is 1; `evidence/tg/tierD_TR.txt`): consumption after the permanent commodity rise R0 +0.704 -> +1.013 %, MCE +0.661 -> +0.878 %; R0
  GDP +0.667 -> +0.761 %; 0 sign and 21 move cells of 403, all on the commodity arms. Both are over the plausibility bar of 0.72, so
  the row is NOT landed: it is the principal's decision.
- **Foreign owners paid net of depreciation** (`TG_ROWS=C2`; `evidence/tg/tierD_C2.txt`, `totperm_nfa_long_*.txt`): no class cell
  moves (0 sign, 0 move, 3 peak-quarter shifts of 403; the long-run mini unchanged). Net foreign assets after the permanent
  commodity rise settle at +1.3 % of GDP instead of -1.1 to -1.5 % (year 50 to 100, R0), with the real exchange rate 0.1 % stronger.
  Tested and kept unapplied for the next batch.

