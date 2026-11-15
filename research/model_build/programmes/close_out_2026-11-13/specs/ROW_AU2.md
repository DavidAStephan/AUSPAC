# Batch AU2: nine rows from audit 2 (counting and closure defects)

<!-- model-sha1: 634281e35e8f9ce02e967b8089f81861208a2891 | repo-head: 6a1e1c4 | flags:  | written: 2026-11-15 -->

Status 2026-11-15: LANDED on the light record AUL1 (joint 9bb1eb6492e2; register §1.-1177; ruling R439, the principal: "Land").
The landing's results are in the register entry, disclosure line 75 and `LOG.md`. The dev-tier and workspace evidence below was taken
before the landing; the battery's R0 and MCE cells equal the workspace landing-form panel's.

Source of every row: `evidence/audit2/FINDINGS.md` (seven reviewers on `specs/AUDIT2_BRIEF.md`, each finding checked against the
compiled model and read in the dev tier). Apply script `tools/apply_AU2.py --root <tree> [--rows ...]`; its diff
`evidence/audit2/APPLY_DIFF_AU2.txt`.

## The rows

| row | defect | change | where |
|---|---|---|---|
| G1 | The dwelling expectation's hat component is `kind ll`: it loads the hat's LEVEL with the sign of the error correction (row DB1.4's defect, never extended to dwellings) | `kind dl`; the block re-mints | `auspac/blocks/dwelling.mod` |
| G2 | Mining's growth-neutrality term multiplies the whole target change, which is mostly A$ commodity-price moves the minted expectation already forecasts | `growth = diff(AU_ELS_L(-1))` (the target's trend part; `au_ibm_leff = 1` asserted) | `auspac/blocks/mining.mod`, `mining.m` |
| G3 | The mining expectation's target slot nets the FEER part of the equilibrium real rate but not the public-absorption part row GA added | the slot nets `au_ga_on*au_ga_theta*AU_ABS_L(-1)` too | `auspac/model/apply_review_rows.m` |
| F1 | The budget carries the automatic stabiliser twice: the exact spending-share leg (0.274 per 1 % of GDP, row NL5-D2v) and the reference's ported 0.30 on the output gap, which no private account pays | `au_alpha_bG_y = 0`, IMPOSED | `auspac/blocks/fiscal.m`, `fiscal.mod` |
| B4 | The CPI rent leg adds the inflation ANCHOR to a dwelling price inflation that is net of the TARGET | the leg adds the target (`au_piss_au + AU_PITAR_DEV`), in the law and its history twin | `auspac/blocks/prices.mod`, `prices.m` |
| B1 | The market price law's exchange-rate loading 0.0067 is ported 1:1 from a law whose speed was 0.2577; the speed is 0.05 since row WP3 and the leg is a pure forcing, so its effect is 5 times the reference's | `au_pq_rer = theta_rer x 0.05 / b0_pQ` = 0.0013 (row CO4's rule); CALIBRATED, not estimated | `auspac/blocks/prices.m`, `prices.mod` |
| A5 | The household saving gap omits the income-tax payable leg disposable income carries, so a tax rise raises financial wealth | the leg added, in the law and its history | `auspac/blocks/fiscal.mod`, `fiscal.m` |
| F6 | The market price's hat reads the GST gap (a fraction) at a ported 0.05 in a percent-class law; a value-added price at basic prices carries no GST | `au_pq_hat_gst = 0`, IMPOSED | `auspac/blocks/prices.m`, `prices.mod` |
| F2 | A GST change is booked as budget revenue but product taxes never read the GST gap, so the extra spending lands in market value added and household property income | `AU_TLS_N` adds `AU_TAU_GST_GAP*AU_EN_C`, in the identity and on history (the nominal discrepancy absorbs it there) | `auspac/simulation/identities/model.inc`, `auspac/data/build_sector_layer.m` |

## Dev-tier evidence (`evidence/audit2/`; R0 unless stated; NOT SCOREABLE)

| file | row | result |
|---|---|---|
| `tierD_G1a.txt` | G1 | dwellings per +100 bp -0.480 -> -0.352 % (MCE -0.338 on the record) |
| `tierD_G2a.txt`, `tierD_G23a.txt` | G2, G3 | business investment after a 10 % appreciation -1.239 -> -0.710 % (MCE -0.693) |
| `tierD_F1a.txt` | F1 | consumption after a permanent commodity rise +0.655 -> +0.540 %, after government spending -0.515 -> -0.572 % |
| `tierD_B4a.txt` | B4 | CPI y/y after an anchor shock +0.120 -> +0.094 pp (MCE +0.100) |
| `tierD_B1a.txt`, `tierD_B1b.txt` | B1 | CPI y/y after a 10 % appreciation -0.814 -> -0.671 (loading 0) / -0.699 pp (0.0013), into the band -0.80..-0.386 |
| `tierD_A5a.txt`, `tierD_F26a.txt` | A5, F6, F2 | no class cell moves |
| `irf_gst_record.txt`, `irf_gst_AU2.txt` | F2 | +1 pp GST: on the record consumption is above the no-shock path from Q8; with F2 below it to Q12 |
| `tierD_AU2all.txt`, `paths_R0_MCE_AU2.txt`, `lr_mini_AU2all.txt` | all, R0 + MCE | solves; 3 sign, 45 move of 403; long-run mini 110 PASS, 5 FAIL (standing slow net-foreign-asset rows) |
| `gsus_AU2/` | F1 against row GA | sustained government spending, year-25 GDP -0.011 % at `au_ga_theta` 1.2: no re-calibration |

## Rulings the batch touches

- F1 replaces a ported coefficient of the reference (`alpha_bG_y`, "cyclical revenue sensitivity", `research/AU_PAC_MODEL_RATIONALE.md`).
- B1 re-scales the reference's `theta_rer`; R433 and disclosure 65 call it "PORTED, a pure error correction".
- G1 completes row DB1.4 (R195), which left dwellings out because four gap terms then shared one expectation (PREREG_DB1_4).
- G2 changes the mining host's growth term (BGP1, register §1.-223).

## What the landing showed and did not settle

- Battery AUL1: CONVERGES in R0, MCE and HY; 4 sign and 51 move cells of 624 against FCL1; INSIDE 16 / 20 / 18 of 40 (16 / 18 / 19).
  Wall W1 alone 2.598e-13. Check SEC, IOA and CA PASS.
- Per +100 bp dwellings -0.353 / -0.334 / -0.350 % (R0 / MCE / HY); after a 10 % appreciation business investment
  -0.90 / -0.89 / -0.88 % and CPI y/y -0.69 / -0.71 / -0.67 pp (inside the band); imports per +100 bp leave their band again
  (-0.226 / -0.227 / -0.230 % against an edge of -0.25).
- After an inflation-anchor shock R0 and HY dwelling investment is now further from MCE (-0.07 / -0.28 / -0.06 %; it was
  -0.16 / -0.27 / -0.15). No strip run.
- Row F1 against row GA: the dev-tier control read -0.011 % of GDP at year 25 with `au_ga_theta` 1.2, but it ran on the parameter
  variant, not on the landing form. On the landed model (`evidence/gsus_AUL1/`) the control reads -0.044 % at 1.2, -0.017 at 1.0,
  -0.004 at 0.9, +0.009 at 0.8: the rule's value is about 0.9. Left at 1.2 and recorded as an open row (a change of the joint
  needs its own battery).
- Pins and verdicts written at the landing: `auspac/aux/unit_bridges_pin.txt` (`au_pq_rer` RULED), `belief_fidelity_pin.txt` and
  its verdicts, `minted_loadings_pin.txt` and its verdicts, Check X S4 and provenance rows for the two imposed zeros.
- Probes outside every battery: `auspac/probes/mce_wedge_probe.m` and `auspac/probes/pf_price_host_rate_probe.m` were updated to the
  new forms (each now reads the growth variable from the joint and asserts it); `auspac/probes/mce_native_xcheck_probe.m` still
  expects an `ll` component on the dwelling host and stops at its own assertion.
- Not run on this joint: the forward walls other than W1, the long-run probe. HY was not read before the battery.

## Not in the batch

- A1 (the consumption target's normalisers), with F4, C2 and F3: a design row for the principal (see `FINDINGS.md`).
- G4 (the consumption inflation-expectation component forecasts realised inflation): needs a companion change in the block.
- B3 (imported energy counted twice in headline CPI), F5 (dwelling surplus reaches no household account), D4 (household interest
  flows), G5 (no expectation component for the wealth leg), D2, D3, E3, E5, E6, C4: recorded.
