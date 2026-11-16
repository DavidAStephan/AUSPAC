# Batch FI: company tax is paid by owners (row CT); interest reaches a private account (row GI)

<!-- model-sha1: 651b1b388764d75df48982caea7a6aa177334fa2 | repo-head: fa05e16 | flags:  | written: 2026-11-16 -->

Status 2026-11-16 evening: **ROW CT LANDED on the light record CITL1** (joint ea271379eb58; register §1.-1181; ruling R443, the
principal: "land"; disclosure line 78). **ROW GI NOT LANDED, CLOSED BY MEASUREMENT** (same entry). The sections below are the
record of the build and the dev-workspace tests as written before the landing; the landed model's numbers are in the last section.

## The two flows (the fiscal flow-of-funds audit of 2026-11-14, `specs/ROW_FC.md` items 4 and 5)

- **Company tax.** The budget books `au_w_bG_cit*AU_TAU_CIT_GAP` of GDP (`AU_B_G`). No private account pays it. Read on the record
  TGF2 (`evidence/fi/base_cit.txt`, R0, the tax gap +1 pp for one quarter, decaying at its own 0.94): the budget improves by 0.18 % of
  GDP, the stabiliser raises household transfers, and consumption RISES, +0.07 % at year 5 and +0.09 % at year 10, while business
  investment falls 0.16 % through the user cost. A company-tax rise should not raise household spending. [stated]
- **Interest.** The budget pays interest on its debt (`AU_B_G`'s interest term) and the country pays or earns interest on its net
  foreign assets (`AU_INC_OUT_GAP`); neither is anyone's income. [stated]

## What the reference models do (read from the papers, 2026-11-16; pages are PDF pages)

- **Interest.** FR-BDF pays every sector its own rate on its own net financial wealth, `YF_j = iF_j*W_j(-1)` (wp736 eq. 116, 119,
  p.97), the rate a 0.983-smoothed 10-year rate (eq. 126; the smoothing AUSPAC's government rate carries). ECB-BASE and ECB-MC make
  household net interest income a ratio to GDP on net foreign assets and a rate spread (ecb-base eq. 56, p.42); government interest
  reaches no modelled account there. None routes government interest who-to-whom. EMMA and AUS-M do (stocks times rates by sector).
- **Company tax.** FR-BDF lowers dividends gradually as firms' after-tax net lending falls (wp736 eq. 123, p.98) [the route is
  inferred from the rule; no corporate-tax equation is printed]. ECB-BASE and ECB-MC key dividends to the surplus BEFORE tax
  (ecb-base eq. 57, p.42), so nobody's income falls there either. EMMA and AUS-M pay owners, foreign owners included, after company tax.

## The rows (`tools/apply_FI.py --root <tree> [--rows CT,GI]`; gap form, each with a switch)

- **CT.** Owners pay the change in company tax: resident owners out of household property income,
  `AU_PROPN = ... - AU_YEN*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP - X_AU_CITREF)*s`, and the foreign owners of mining the rest,
  `AU_OWN_N = ... - 100*au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP - X_AU_CITREF)*(1 - s)`, with
  `s = AU_GOS_DIST/(AU_GOS_DIST + au_phi_fo*AU_GOS_M)`, the resident share of the distributable surplus (about 0.83 at launch).
  One dollar of tax is one dollar off owners' income. `X_AU_CITREF` is the realised gap on history and the no-shock path on the
  projection.
- **GI.** Private net financial assets are national less government, so private net interest income is what the budget pays plus
  what the country earns abroad: `AU_PINT = -(the interest term of AU_B_G) + AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100/100`,
  a fraction of GDP, a new identity. Households receive it as property income, `AU_PROPN = ... + AU_YEN*au_gi_on*(AU_PINT -
  X_AU_PINTREF)`. A deficit financed at home returns its interest to households; one financed abroad does not.

Guards: Check CA and its probe carry row CT's owners' term, a seventh arm (a company-tax impulse) and a negative control (S6d);
both are conditional on the row being compiled, so they pass on the live model today.

## Tier D, the sizing form (`tools/dev_patch_fi.py`, both rows; `evidence/fi/tierD_FI1.txt`)

Against the record's panel (R0 and MCE): 0 sign, 2 move, 2 peak-quarter of 403 cells. The moves: MCE consumption after a
term-premium shock -0.094 % (-0.110 on the record: households now receive the higher interest); R0 long-run consumption after world
demand +0.032 % (+0.027). The R0 long-run mini: 91 pass, 1 fail, as the null control. Row GA's control: GDP -0.005 % at year 25
(-0.011 on the record), so the loading stands. The company-tax arm: consumption +0.02 % at year 5 and +0.04 % at year 10 (+0.07 and
+0.09 before); resident owners pay 0.17 % of GDP at once, foreign owners 0.03 %, and net foreign assets rise.

## The landing form in the workspace (`tools/fi_ws_test.sh FI2`, `evidence/fi/FI2_*`)

- Pilot ALL PASS, 0 of 136 legs moved; the joint differs from the record's by the rows' lines only (14 lines; one equation, two
  exogenous references, two switches; no coefficient re-estimates). Check H passes on the workspace histories.
- The no-shock path with the two switches on and off in one tree: consumption 1.9e-05 and GDP 6e-06 apart (relative); property income
  1e-04. NOT exactly zero: row GI's reference is taken from the pass with EVERY gap-form row off, whose net-foreign-asset path
  differs from the live one by about 0.004 pp at Q1 (the small non-neutralities of the earlier rows), and the row reads that
  stock. A1's landing moved the path by 1.3e-05.
- The R0 and MCE panel against the record: 0 sign, 2 move, 2 peak-quarter of 403 (the two moves of the sizing form).
- Row GA's control: GDP -0.005 % at year 25. The loading is left.
- Check SEC and Check IOA PASS. Check CA, called directly on the workspace dump (the workspace is not a git tree, so the check's
  freshness step cannot run there): the external account closes to 3e-14 on SEVEN arms, the company-tax arm included; the control
  without the owners' company-tax share reads 3.4e-02. Its S5 leg fails in the workspace only, on the hybrid file, which the dev
  tier does not rebuild. (This is how batch TR's Check CA defect was missed: `tr_ws_test.sh` printed the freshness refusal's last
  line and I read past it.)
- The company-tax arm on the landing form (R0, +1 pp of the gap): consumption +0.02 % at year 5 and +0.04 % at year 10.
- **Forward walls alone on the workspace form with BOTH rows (`evidence/fi/FI2_pf_gates_workspace.txt`): the report prints VOID.**
  W1 3.2e-13 and W2 hold. W3e's horizon witness on the consumption host reads 3.11e-03 against its bar 3e-3 (2.66e-03 on the
  record): NOT INVARIANT. The move between the two horizons is unchanged (5.7e-08 against 5.8e-08); the peak of the consumption
  target's response to the commodity rise, which divides it, is 16 % smaller (1.836e-05 against 2.189e-05). [inferred: row GI,
  since row CT's term is identically zero on that arm; row GI was not run alone] Workspace run on the live model's launch
  calibration, not a fresh one.

## Row CT alone (`tools/fi_ws_test.sh FI3 --rows CT`, `evidence/fi/FI3_*`)

Pilot ALL PASS, 0 of 136 legs moved; 7 joint lines. The no-shock path with the switch on and off: IDENTICAL (0.0 on twelve
variables over 200 quarters; the reference is an exogenous series, so the term is exactly zero off the company-tax arm). The R0 and
MCE panel against the record: 0 sign, 0 move, 0 peak-quarter of 403. Row GA's control -0.007 % (the record's value). Check SEC and
IOA PASS; Check CA closes to 3.5e-14 on seven arms and its control S6d reads 3.4e-02 (`evidence/fi/FI3_check_CA_workspace.txt`).
The company-tax arm: consumption +0.02 % at year 5, +0.04 % at year 10 (+0.07 and +0.09 on the record). With no standard shock and
no no-shock path moved, the forward walls and the long-run rows are the record's by construction.

## Recommendation (2026-11-16)

Land row CT alone on one light battery. Close row GI by measurement: it moves no standard shock by more than 0.02, no reference
model routes interest that way, and with it the W3e witness fails its bar.

## Not tested before a battery

HY; the full long-run probe. A use limit to disclose with row CT: Australian dividend imputation credits resident shareholders with
company tax paid, so in fact residents bear less of a company-tax change than this row gives them and foreign owners more; the
model has no imputation.

## Landed (2026-11-16 evening; register §1.-1181)

- Light battery CITL1: converges in R0, MCE and HY; the class table is TGF2's cell for cell (0 sign, 0 move of 624). The tax gap
  moves only with its own residual (its cyclical coefficient is zero in the compiled model), so the row is zero on every
  class-table arm.
- The company-tax arm on the landed model, R0 (`evidence/fi/CITL1_cit_arm_on.txt`; `_off.txt` with the switch off): consumption
  +0.02 % at year 5 and +0.04 % at year 10 (+0.07 and +0.09 off); resident owners pay 0.17 % of GDP and foreign owners 0.03.
- Forward walls alone on CITL1 (`evidence/pf_gates_CITL1.txt`): W1 3.2e-13; W3e open by ruling, witness 2.66e-03 against 3e-3,
  TGF2's values. The long-run probe was not run.
