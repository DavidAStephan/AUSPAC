<!-- model-sha1: 78f8eede4933cb42e362f067d3f4b17c3f9f7566 | repo-head: 0f8cc97 | flags:  | written: 2026-11-19 -->
# ROW NI — households' net interest paid lowers their net lending (audit 2 finding D4, in the principal's form)

Asked by the principal on 2026-11-19 (item 3 of the next-steps list after R455), with the design the principal set the same day:
"in a lot of empirical consumption models (like Muellbauer papers) the household consumption is based on non-property income, ie not
including interest paid/received. Those terms double count wealth effects ... and there are issues around inflation. instead ... net
interest paid changes the net lending of the household each period (affecting next period's wealth)". A SPEC, written before any build.

## What the model does now [stated, joint 78f8eede4933]

- **The consumption target's income** (`AU_YH_INC_AGG`, :3228) is labour income (weight `au_w_sav_l` 0.896), transfers (0.154) and
  property income RECEIVABLE (0.132; ABS 5206 A2302916W, which includes interest received, `build_dbase.m`), tied in simulation to
  distributed profits, not to deposit rates. Interest PAID is in no income measure.
- **The cash-flow legs of the consumption host are zero:** `au_c_dsr` and `au_c_dep` IMPOSED 0 by row CF0 (programme A3, audit 3 finding 12,
  R448; `auspac/blocks/consumption.m`): unidentified and wrong-signed on AU data, no reference model carries them. This row does not
  reopen them: in the principal's form interest never enters the consumption equation directly.
- **The interest objects already exist:** `AU_DSR_GAP` (:3237), the debt-service gap, AR 0.29 on `(AU_I_LH - au_lh_anchor - AU_PITAR_EFF)`
  times debt over quarterly income (`au_d2y_ss` 5.91), percent of quarterly income; `AU_DEP_INC_GAP` (:3195), the deposit-income gap on
  `AU_I_DEP_GAP` times deposits over quarterly income (`au_dep2y_ss` 3.19). Both deflate by the inflation TARGET, not by inflation.
- **The stock-flow chain exists:** `AU_S_H_GAP` (the saving gap, :3225) accumulates into `AU_FWSTOCK_GAP` (:3240) at `au_s_fw` 0.0625 with
  5 % decay (ECB-MC eq. 52's stock-flow term, `SCOPE_SP_DY2_WEALTH.md`), which reaches the consumption target through `AU_WEALTH_GAP`
  (`au_kappa_fw` 0.51) and `au_c_w` (0.1). But the saving gap carries no interest flow, and the debt-to-income gap (`AU_D2Y_GAP`) follows
  the terms of trade only, so a rate change never reaches household net lending.
- Related closed row: GI (§1.-1181, R443) routed GOVERNMENT interest to households as property income and was closed by measurement. NI is
  a different flow (households' own debt and deposits) on a different route (net lending, not income). FR-BDF pays each sector a rate on its
  own wealth (wp736 eq. 116, 119, 126, as recorded in §1.-1181).

## The row

`AU_S_H_GAP` gains the real net interest households pay, as a fraction of income, under switch `au_ni_on`:

    - au_ni_on*( (AU_DSR_GAP - AU_DEP_INC_GAP) - au_ni_pi*(au_d2y_ss - au_dep2y_ss)*(AU_PI_GAP - AU_PITAR_EFF_GAP) )/100

with the visible /100 bridge (both gaps are percent of quarterly income; the saving gap is a fraction). The second term is the inflation
correction the principal named: nominal interest compensates for inflation eroding the net nominal debt, so only the REAL part lowers
real net lending; with `au_ni_pi` = 1 the flow is (nominal rate - inflation) x net nominal debt. The exact inflation object (actual
inflation's gap from the target path, or expected inflation) is settled at Tier 0 by reading which the two existing gaps already net.
Gap form: the term is zero on history (both gaps carry their residuals) and on the no-shock path, so no estimate moves. The consumption
target's income measure is NOT changed.

**Not in this row, recorded:** property income receivable stays in the income measure (weight 0.132), although on the principal's
principle a non-property income measure would drop it; rows CT and RY were built on that channel. The debt stock does not accumulate from
borrowing flows (`AU_D2Y_GAP`); the row reads the steady-state ratios.

## Size, before any run [inferred, arithmetic on the model's parameters]

Net nominal debt is 5.91 - 3.19 = 2.72 times quarterly income. A sustained +1 pp a year on both rates is +0.25 %/q, so real net interest
paid rises 0.68 % of quarterly income each quarter. Into the stock: `AU_FWSTOCK_GAP` settles at 0.0625 x (-0.0068) / 0.05 = -0.0085;
`AU_WEALTH_GAP` moves 0.51 x that = -0.0044; the consumption target moves 0.1 x that = **-0.04 % of consumption in the long run per
sustained percentage point**. After the class table's +100 bp shock (a decaying rate) the effect is a fraction of that, against
consumption's -0.29 % (R0). So in this model the channel is SMALL: its size rests on the stock-flow loading and the wealth MPC, both the
reference models' values. That is the principal's design working as specified, not a defect; it means the row changes little unless the
wealth MPC is re-examined (not proposed here; R337 ruled out raising it toward a band).

## Tests (dev tier first)

1. Tier 0 (no MATLAB): the two gaps' units and deflators read off their equations and the data (ABS 5206 household income account:
   interest payable and receivable; RBA debt-service series `data/au_household_dsr_q.csv`), and the 2.72 ratio checked against the data.
2. Tier D, R0 + MCE: the class panel; prediction: consumption after +100 bp a little lower in years 2 to 5 (under 0.01 points), nothing
   else beyond 0.005; the no-shock path unchanged with the switch on and off.
3. A sustained-rate read (R0, 100 years): consumption's long-run move against the -0.04 % above.
**Kill:** the no-shock path moves; a forward wall that holds on the record fails.
