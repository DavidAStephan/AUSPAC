# Batch TR: the public share of a windfall reaches households through the budget (row TR); foreign owners paid net of depreciation (row C2)

<!-- model-sha1: 0894983795b04f00fd9ed454f64e52d65758a22a | repo-head: 050e77c | flags:  | written: 2026-11-15 -->

Status 2026-11-16: LANDED on the full battery TGF2 (joint 651b1b388764; register §1.-1179; ruling R441, agent-recommended and
PROVISIONAL; disclosure line 77). D2' prints NOT MET on the commodity arm (+0.95 / +0.83 / +0.91 % against the bar 0.72) and the
principal's ruling is owed: re-rule the bar or switch the row off. Built and tested in the dev workspace on 2026-11-15 (see
`LOG.md`). The decision was put to the principal on the evening of 2026-11-15 with a recommendation to land; the principal's reply:
"commit and push. then continue working ... run whatever tests/probes you need. we need to continue working towards a completed, ready
to use model, dont pause for review". Landed under an agent-recommended, PROVISIONAL ruling; each row has a switch.

## What the reference models do

`evidence/income_flows/EMMA_AUSM_INCOME_FLOWS.md`. EMMA and AUS-M return a public windfall through the budget's instrument (the
personal income tax rate against a net-debt target), so through MEASURED household income; both pay foreign owners out of income net
of depreciation and tax. FR-BDF's, ECB-BASE's and ECB-MC's consumption targets carry measured income only (`specs/ROW_A1.md`).

## The defect (audit 2, finding F3)

The budget books the public share of a commodity windfall (company tax and royalties) and pays it out through its stabiliser. The
household transfer law nets the resource-driven part of the stabiliser out (`AU_TAU_G_GAP - AU_TAU_G_RES`, ported from the archived
model), and the consumption target carries an add-on in its place (review row 1.4, R434) that scales consumption by the gain over
POTENTIAL OUTPUT. In dollars that passes about 55 cents of each dollar of the public share. On the record YTL1, 20 years after a
permanent 10 % commodity-price rise, the budget books a payout of about 0.42 % of GDP a quarter, of which about 0.12 reaches
households as transfers and the add-on is worth about 0.14 in consumption; about 0.16 reaches no account
(`evidence/income_flows/totperm_income_account_YTL1.txt`; orders of magnitude from converted flows, not a closed identity).

## The rows

- **TR** (`auspac/model/apply_review_rows.m`, `auspac/parity/auspac_baseline.m`). Transfers read the whole stabiliser:
  `(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1) + au_trx_on*(AU_TAU_G_RES(-1) - X_AU_TGRREF(-1)))/au_tau_G_ss` in `AU_TR_H_FISC` and
  `AU_TR_H_REAL_GAP`. The target's add-on is held on its reference path: `au_c_tg*((1-au_trx_on)*AU_TGAIN + au_trx_on*X_AU_TGXREF)`,
  `AU_TGAIN` the term as it stood. Gap form: the two references are the realised series on history and the all-terms-off no-shock path
  on the projection, so history, the estimates and the no-shock path do not move. Gate `au_trx_on` (0 restores the model before the
  row).
- **C2** (`auspac/model/apply_review_rows.m`). `AU_OWN_N` pays the owners on `AU_GOS_M` less
  `au_owd_on*au_delta_k_m*exp(AU_KM_L(-1) + (AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100)`, mining depreciation at the
  business-investment price (17.7 of a surplus of 61.8, $bn a quarter at launch). Switch `au_owd_on`. The owners' history and reference
  path are filled from the same equation.

Apply script `tools/apply_TR.py --root <tree> [--rows TR,C2] [--ga <value>]`. Workspace test `tools/tr_ws_test.sh <label> ...`.
Evidence `evidence/tg/` (dev tier), `evidence/tr/` (the landing form).

## Tests before the battery (the landing form in the dev workspace, `evidence/tr/TRC2_*`)

Pilot ALL PASS, 0 of 136 legs moved; the joint differs from the record's by the rows' lines only (18 lines; no coefficient
re-estimates). The no-shock path with the gates on and off in one tree: consumption 4e-06 and GDP 1e-06 apart (relative). Row GA's
control: GDP -0.007 % at year 25 at the loading 1.0 (-0.005 before the batch): the loading is left. Panel against the record, R0 and
MCE: 0 sign, 16 move, 15 peak-quarter of 403. After a permanent 10 % commodity-price rise consumption is +0.96 / +0.85 % (R0 / MCE;
+0.70 / +0.66 on the record), OVER the plausibility bar of 0.72: the test is reported as it prints, the bar is not moved. After a
10 % appreciation R0 consumption's first fall is -0.08 % (-0.16): the add-on fell with A$ commodity prices in the same quarter, the
budget passes the loss on over time. After world demand consumption is +0.027 / +0.039 % (+0.044 / +0.053). Check SEC and Check IOA
PASS.

## What the size rests on

About +1.0 % of consumption after a permanent 10 % rise is what the accounts imply once the budget's payout is paid to someone: the
national income gain at year 20 is about 0.77 % of GDP (the income-side gain 1.48 less 0.71 to foreign owners), and consumption of
+0.96 % is about 0.53 % of GDP. The bar of 0.72 is three times one comparator's five-year value (+0.24, "still rising").
