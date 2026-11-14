# ROW TX1: the income-tax gap in the consumption target, counted four times

<!-- model-sha1: b41b6597d1553fb7538137f57e5f22451b5e367d | repo-head: ebdbbf1 | flags:  | written: 2026-11-14 -->

Status 2026-11-14 evening: LANDED on the light record TXL1 (joint 8f1ba9ae0026; register §1.-1175; ruling R437, the principal: "Land tx1"). The sections below are the record before the landing; the landing's results are in the register entry and in `LOG.md`.

[superseded 2026-11-14, TXL1] Status 2026-11-14: SUPPORTED AT TIER D, NOT APPLIED to the live tree, NOT LANDED. Queued for the next batch landing (one light battery).

## The defect (Opus review, 2026-11-14; every line number is `auspac/model/consumption_joint.mod` on the stamp above)

`AU_TAU_PAYG_GAP` is a FRACTION (household income tax over compensation of employees, less its 1995Q1+ mean; 0.01 = 1 pp). Since row CT
(R404) made the target's income leg disposable income, the gap reaches `AU_HH_TARGET` four times:

| channel | line | long-run loading | status |
|---|---|---|---|
| payable leg of `AU_YH_DIS_REP` (through `AU_YH_RATIO`, `AU_PV_YH`) | 3209, 2378, 2387 | -1.00 | the accounting term, at the wrong scale |
| after-tax labour income, `au_alpha_wth_payg` x labour share 0.758 | 3194, 3206 | -0.303 | reference legacy; kept (R231's host leg reads it) |
| transfers, `au_alpha_tr_payg` x transfer share 0.130, AR 0.5 | 3197 | -0.104 | reference legacy ("net transfer income"); duplicate |
| direct present-value term `au_c_pvtax` | 2375 | -0.133 | R229's term, redundant since row CT |
| wealth-to-income offset | 3218 | +0.097 | target form, not a tax term |
| total | | -1.44 | against about -0.70 (COE over disposable income 0.75 to 0.78; R229 imposed -0.70, SP.F estimated -0.72) |

The host also carries `au_c_tw_tau*pe_c_tau` (belief component 5), an expectation of the duplicate term.

## The fix

1. `au_c_pvtax = 0`, `au_c_tw_tau = 0` (the separate present-value term and its belief partner retire: R229, R230, R373 reopened).
2. `au_alpha_tr_payg = 0` (transfer history has been gross benefits since SP.M1c).
3. The payable leg of `AU_YH_DIS_REP` reads the gap at `au_dis_tax = sf_k - (w_l/sum w)*au_alpha_wth_payg` = -0.70 + 0.758037*0.4 = -0.396785
   (derived and asserted in the block), in the law AND in its history twin. `au_alpha_wth_payg` stays -0.4. Total long-run loading -0.70.
4. Landing form only: belief component 5 (`pe_c_tau`) removed from `consumption.mod` (it is the last component, nothing renumbers),
   the WALL 6 row for component 5 in `auspac/gates/pilot_gate.m` deleted, and the readers updated (`mce_wedge_probe.m`, the report loop
   in `consumption.m`, `provenance_pin.txt`, disclosures 39, 49 and 73 (iii)).

## Tier D evidence (dev tier, NOT SCOREABLE)

Patch `tools/dev_patch_tx1.py` with `DEV_SET="au_c_pvtax=0,au_c_tw_tau=0,au_alpha_tr_payg=0"` (steps 1 to 3; step 4 is inert at the dev tier
because the belief weight is zero).

- R0, all class shocks (`evidence/TX1a_tierD_R0.txt`): 0 sign, 0 band, 2 move of 208 cells (the policy rate after the permanent
  commodity-price shock, +0.032 to +0.039). R0 long-run mini: 91 PASS, 1 FAIL over four arms.
- R0 and MCE, monetary / government / consumption shocks (`evidence/TX1b_tierD_R0_MCE.txt`): 0 sign, 0 move, 0 peak-quarter of 93 cells.
- Paths (`evidence/paths_R0_MCE_TX1_record_then_variant.txt`), in the pre-registered direction and small: consumption after +100 bp
  R0 -0.168 to -0.177 at Q20, MCE -0.234 to -0.245 at Q8; after government consumption R0 +0.170 to +0.186 at Q8, MCE +0.009 to +0.029.
- Not measured: a direct tax shock (no class shock fires `res_c_taupayg`). By the review's arithmetic the long-run response of the
  target to a sustained tax-rate change halves (-1.44 to -0.70) [inferred].
- The no-shock path moves (the gap is +0.025 at launch): the landing needs the recalibration.

## Landing form, tested in the dev workspace (2026-11-14, 14:10 to 14:45; the live tree untouched)

`tools/apply_TX1.py --root <tree>` (Sonnet agent; refuses without `--root`, refuses if already applied, every anchor asserted once).
Applied to `~/AUSPAC_devws`, then:

- Pilot (second attempt; the first aborted on a quote typo in a report string the script wrote, fixed): `PILOT GATE: ALL PASS`; WALL 6
  lists consumption components 2 to 4 and passes.
- The rebuilt joint against the live one: `au_c_pvtax` 0, `au_alpha_tr_payg` 0, `au_dis_tax` -0.3967851099830795 declared and read by
  `AU_YH_DIS_REP`, belief component 5 (`pe_c_tau`, its 20 `h_pac_consumption_component5_*` names, `au_c_tw_tau`) gone.
- R0 class panel against the record (`evidence/TX1_landing_form_R0_panel.txt`): 0 sign, 0 band, 2 move of 208 cells, the same two
  cells and values as the dev-tier patch.
- R0 and MCE dev panel on the monetary, government and consumption shocks (`evidence/TX1_landing_form_R0_MCE_panel.csv`, run by the main
  session): 0 sign, 0 move, 0 peak-quarter of 93 cells against the record, and equal to the dev-tier variant to six digits (MCE
  consumption per +100 bp -0.245315 in both; record -0.234308). The MCE builder handles the removed component.
- NOT tested: HY, the recalibration, the long-run probe, the forward walls.

Owed at the landing: `provenance_pin.txt` (run the generator with `--check` only), `minted_loadings_verdicts.txt`, the claims / coverage /
identity-history / long-run / sector pins as the guards ask, disclosures 39, 49 and 73 (iii), the model-object export, the
recalibration, Check H in a clone. Companion cleanup with no behaviour: `tools/apply_dead_rebase.py --root <tree>` (the dead launch
re-bases in `auspac_baseline.m`, scratch-tested: 33 lines out, one absence assertion in).
