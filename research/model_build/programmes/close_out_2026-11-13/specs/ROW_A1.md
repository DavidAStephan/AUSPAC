# Batch A1: the consumption target in the reference models' form (row A1) and the public-absorption loading (row GA3)

<!-- model-sha1: 9bb1eb6492e2616ef4e4683ee4c41467ebfd2714 | repo-head: 6a1e1c4 | flags:  | written: 2026-11-15 -->

Status 2026-11-15: LANDED on the light record YTL1 (joint 0894983795b0, register §1.-1178, ruling R440, disclosure line 76; see `LOG.md`). Asked for by the principal on
2026-11-15, on the two decisions put after the AUL1 landing: "implement what you recommend on those decisions. on target variables,
when in doubt, refer to ECB/FRBDF models for their targets. do either of them iclude potnetial output?"

## What the reference models do

All three include potential (long-run) output in the consumption target, and in one role only: it is the denominator of the income
ratio whose present value households form, and it is added back.

| model | target | source |
|---|---|---|
| FR-BDF | `c* = a0 + PV(yH - ybar) + ybar + a1*(rLH - (ibar - pibar))`: the present value of the ratio of real household disposable income to long-run GDP, plus long-run GDP. One propensity, no wealth | `references/wp736.pdf` eq. 59-60 (section 4.6.1); unchanged in `references/FR-BDF-update.pdf` eq. 33-34 |
| ECB-BASE | `log(YP) = log(Omega_bar*X_bar) + (1-beta)*E sum beta^i (Omega_gap + X_gap)`: the average income-to-GDP ratio times potential output, plus the present value of the ratio's gap and of the output gap. Split by income type, with wealth | `references/ecb-base.pdf` eq. 5 and B.42-B.46 |
| ECB-MC | `DE_HH_EDIR = DE_H_HH_Y_DIR*DE_T_YER*exp(DE_G_HH_Y_VDIR/100 + DE_G_VYER/100)`: the same, coded | `references/ecb-mc.pdf` Appendix E |

`ybar` in FR-BDF is long-run output: the production function at trend labour and efficiency and the ACTUAL capital stock (section
4.3.3). None of the three adjusts it for ownership, and none adds a second supply term. Because the same output divides the ratio and
is added back, the long-run target is actual household income; `ybar` only sets how fast a change is counted (a change in `ybar`
passes at once, a change in the ratio through the expectation).

## The defect (audit 2, finding A1)

AUSPAC's target is `AU_HH_TARGET = AU_PV_YH + AU_HH_OCOR_L + ...` (`auspac/model/consumption_joint.mod`, the `AU_HH_TARGET` equation).
`AU_HH_OCOR_L` adds back `log AU_HH_YPOT`, household potential (potential output `AU_YSTAR_L` with a foreign-owned mining correction).
`AU_PV_YH` is the present value of `AU_YH_RATIO = AU_YH_DIS_REP - X_AU_YHREF` (row CT, R404), and the legs of `AU_YH_DIS_REP` are real
incomes over the EFFICIENCY-LABOUR trend `AU_ELS_L` (`AU_WB_L`, `AU_PROP_H_REAL_GAP`). So in deviations from the no-shock path the
target is actual income plus the change in `log AU_HH_YPOT - AU_ELS_L`: capital per efficiency unit of labour and the mining
correction, counted on top of income. `auspac/model/apply_income_ratio_gap.m` states the intended form (`c* = const + ybar +
PV(yH - ybar) + ...`); the ratio was not taken from the `ybar` it adds back.

## The rows

- **A1** (`auspac/model/apply_review_rows.m`, `auspac/parity/auspac_baseline.m`). `AU_YH_RATIO = ... + au_cty_on*(AU_YH_DIS_REP -
  X_AU_YHREF - au_hy_on*AU_HYDEEP)`, `AU_HYDEEP = log(AU_HH_YPOT) - AU_ELS_L - X_AU_HYREF`. Gap form on row KD's pattern: `X_AU_HYREF`
  is the realised term on history and the all-terms-off no-shock path on the projection, so `AU_HYDEEP` is zero on history and on the
  no-shock path; the host's target history, its estimates and the launch do not move. Gate `au_hy_on` (0 restores the model before
  the row). Household potential keeps its mining correction: it now divides the ratio as well, so it cancels in the long run.
- **GA3** (`auspac/model/apply_review_rows.m`). `au_ga_theta` re-calibrated under row GA's own rule, read on this batch's landing
  form (the lesson of AUL1: the control was read before a host re-estimated).

Apply script: `tools/apply_A1.py --root <tree> [--ga <value>]` (refuses if applied). Workspace test: `tools/a1_ws_test.sh grid` then
`tools/a1_ws_test.sh final <value>`. Evidence: `evidence/a1/`.

## Not in the batch

- F4 (residents' mining income gross of company tax and royalties): dev-tier size -0.05 on consumption after a permanent commodity
  rise (`evidence/a1/tierD_A1F4.txt`). At source it needs the fiscal block's derived tax shares inside the sector-layer build, which
  runs before the block. Recorded.
- F3 (the resource sub-account's stabiliser is paid to no account; the public share reaches households through the target's
  trading-gain term at a coefficient of one, review row 1.4) and C2 (foreign owners paid gross of depreciation): recorded.
