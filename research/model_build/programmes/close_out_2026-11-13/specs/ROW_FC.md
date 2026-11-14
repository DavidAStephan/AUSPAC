# Batch FC: the fiscal closure (rows FC1, FC2, FC3, GA2, AF1)

<!-- model-sha1: 634281e35e8f9ce02e967b8089f81861208a2891 | repo-head: ebdbbf1 | flags:  | written: 2026-11-15 -->

Status 2026-11-15: LANDED on the light record FCL1 (joint 634281e35e8f; register §1.-1176; ruling R438, agent-recommended and
PROVISIONAL, on the principal's "Implement the decisions you recommend then continue working on any aspects of the model you think
need more work"). The landing's results are in the register entry, disclosure line 74 and `LOG.md`.

## The defect (Opus flow-of-funds audit of the fiscal block, 2026-11-14; each item verified against the compiled model)

The budget `AU_B_G` (a fraction of quarterly GDP) books four revenue gaps, the resource revenue gap, an automatic term on the output
gap and the stabilising instrument `AU_TAU_G_GAP`, a transfers ratio that rises with the deficit and with net debt. Following each
booked dollar to the private account that pays or receives it:

| # | flow | what the model did | size |
|---|---|---|---|
| 1 | the stabiliser, `AU_TAU_G_GAP` | reached household transfers at `au_alpha_tr_tauG` 0.40 [superseded 2026-11-15, row FC1] | households paid about 52 % of each budget dollar |
| 2 | the cyclical part of the GST and company-tax gaps | loaded 0.05 a quarter on the output gap [superseded 2026-11-15, row FC2], the income-tax law's value, never estimated for them | the budget's long-run response to a 1 % output gap about 0.84 % of GDP (0.3 to 0.4 in the class); nobody paid the cyclical part |
| 3 | the GST gap in the consumer-price law | a fraction in a per-cent-a-quarter equation, no ×100 | the price route of a GST change 100 times too small |
| 4 | government interest | paid to no private account | small (the government's rate is a slow average of the 10-year gap); NOT fixed |
| 5 | company tax | does not lower household property income | NOT fixed (needs a ruling on incidence) |

## The rows

- **FC1** (`auspac/blocks/fiscal.m`). `au_alpha_tr_tauG = au_tau_G_ss*0.70 / ((au_w_sav_t/Σw)*au_w_bG_payg) = 0.743037`, DERIVED:
  one budget dollar of the stabiliser is one dollar of household transfers, at the disposable-income-to-GDP ratio the income-tax leg
  uses (R229's 0.70). Set before the transfers recursion reads it; asserted to 1e-6; re-checked after the row TX1 block.
- **FC2** (`fiscal.m`, `auspac/blocks/prices.m`). `au_tau_gst_y = 0`, `au_cit_ygap = 0`, IMPOSED.
- **FC3** (`auspac/blocks/prices.mod`, `prices.m`). The consumer-price term is `au_pc_gst*100*AU_TAU_GST_GAP`; the history twins and
  the estimation offset carry the same bridge; one EXPECTED row in `auspac/aux/unit_bridges_pin.txt`. The block re-estimates.
- **GA2** (`auspac/model/apply_review_rows.m`). `au_ga_theta = 1.2` under row GA's rule (GDP back on its no-shock path 25 years
  after a sustained +1 % of GDP in government consumption; control arm `fisc_1pct_sustained_endo`, R0, exchange rate free).
- **AF1** (`apply_review_rows.m`, `auspac/probes/io_account_probe.m`, `auspac/aux/check_io_account.py`,
  `auspac/scenario/scenario_run.m`, `fiscal.m`). `au_ags_cx` computed in the build on the launch quarter (0.512049) and held
  exactly by Check IOA S6 (wall 1e-6 unchanged); two provenance tags; the scenario report's government row is net debt in pp of
  annual GDP.

Apply scripts (each takes `--root <tree>` and refuses if already applied): `tools/apply_AF1.py`, `tools/apply_FC.py`,
`tools/apply_GA2.py`.

## Evidence

| file (under `evidence/`) | what it shows |
|---|---|
| `fc_t0.txt` | Tier 0: GST loading -0.016 (t -1.2; 0.05 rejected, t -4.9); company tax +0.004 (t 0.04); income tax +0.010 (t 0.1, left alone); transfers pass-through 0.08 (t 0.6) in the law's form, 0.33 (t 5.5) static |
| `FC1a_tierD_R0.txt` | FC1 alone, R0: 5 sign, 21 move of 208; consumption after a permanent commodity rise +0.94 %, past R383's 0.72 |
| `FC2a_tierD_R0.txt` | FC2 alone, R0: 1 sign, 9 move |
| `FCall_tierD_R0_MCE.txt`, `paths_R0_MCE_FCall_record_then_variant.txt` | the rows together, R0 and MCE; permanent commodity rise consumption +0.66 / +0.58 % |
| `FC_sustained_G_control_R0.txt` | year-25 GDP against `au_ga_theta`: 3.7 -0.31, 2.47 -0.16, 1.5 -0.04, 1.2 -0.006, 1.0 +0.02, 0 +0.14 |
| `FC_landing_form_panel_diff.txt`, `paths_R0_MCE_FC_landing_form.txt` | the landing form built by the apply scripts in the dev workspace (pilot PASS), R0 and MCE |
| `FCL1.out`, `t3_close/landing_tail_FCL1.log`, `t3_close/sweep_FCL1_tail.txt` | the light battery and its tail |
| `W1_only_FCL1.txt` | wall W1 alone on the landed joint: 3.398e-13 |
| `gsus_FCL1/` | the sustained-spending control on the landed model: year-25 GDP +0.018 % |

## What the landing did not settle

- HY was not read before the battery (the dev tier runs R0 and MCE). The battery's HY cells are read in the register entry.
- The forward walls other than W1 and the long-run probe were not run on this joint.
- After government spending, R0 and HY consumption troughs at Q53 to Q54, more than ten years after the spending has faded. The
  stabiliser's rule is unchanged and recovers debt slowly through transfers; no strip was run to attribute the timing.
- Exports after government spending are short of their comparator band again (-0.16 to -0.18 % against an edge of -0.28): the cost
  of the smaller loading.
