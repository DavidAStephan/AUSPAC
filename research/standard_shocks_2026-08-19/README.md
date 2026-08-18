<!-- model-sha1: 785d917401a045a928c35b93eeee078f73bbb9f7 | repo-head: 045c0713 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-19 -->

# Standard-shock re-run at the §1.-61 vintage (2026-08-19)

**This folder holds the CURRENT standard-shock artefacts.** Both batteries were re-run end to end
after the §1.-60/§1.-61 promotions (symmetric FX spec, `phi_g` retired, ESAT conditional re-fit,
`kappa_pac_n` employment promotion, `kappa_w` 289.8781). Earlier copies elsewhere in `research/`
are point-in-time records of superseded vintages — see "supersedes" below.

| artefact | what it is | generator |
|---|---|---|
| `STANDARD_SHOCKS.txt` | **10 shocks × 3 regimes**, 9 reported series, Q1–Q120 profiles + peak/@Q | `standard_shocks_run(0/1/2)` → `standard_shocks_report` |
| `auspac_shock_matrix.txt` | **7 shocks × 3 regimes**, ECB-BASE/(RE)BASE-comparable levels + annualised rates | `ecb_shock_matrix.m` |

Shocks covered by the 10-shock battery: `eps_i`, `eps_c`, `eps_s`, `eps_g`, `eps_ibar_us`,
`eps_ustar`, `eps_pibar_au`, `eps_pop_bar` (permanent), `eps_tot_perm` (permanent), `eps_wdr`
(permanent). The ECB matrix additionally carries `eps_tp`, `eps_q_us`, `eps_pQ_nm`, `eps_pcom`.

## Cross-validation (both instruments against the pin file, this run)

`STANDARD_SHOCKS.txt`'s own validation block and `auspac_shock_matrix.txt` agree with
`dynare/pins/CURRENT_IRF_PINS.txt` to the printed digit on the 100bp monetary shock:

| R0, 100bp `eps_i` | standard battery | ECB matrix | pin file |
|---|---|---|---|
| `ln_Q` trough | −0.636 @Q9 | −0.6359 @Q9 | −0.636 @Q9 |
| `yhat_au` trough | — | −0.5789 @Q9 | −0.579 @Q9 |
| RER / `s_gap` | −1.320 @Q8 | −1.3202 @Q8 | −1.320 @Q8 |
| `u_meas_rep` | +0.261 @Q10 | — | +0.261 @Q10 |
| `i_10y` | — | +0.2062 @Q2 | +0.206 @Q2 (×4 ann.) |

Three independent constructions (backward state-space `T,R`; `stoch_simul` `oo_.irfs`; the pin
file's own path) — so this is a genuine reconciliation, not a shared-source restatement. `[stated]`

## What moved since the last committed battery (2026-08-14, `research/mining_pac_2026-08-14/`)

Five promotions separate the two vintages (§1.-57 term structure, §1.-58/-59 investigation,
§1.-60 symmetric FX + `phi_g` + ESAT, §1.-61 `kappa_pac_n`). On the 100bp monetary shock, R0:

- **Real GDP trough −0.402 → −0.636** (the §1.-57 term-structure repair is most of it).
- **RER −0.602 → −1.320**, and the forward regimes now move the currency *more* than the
  backward one (−1.750 / −1.567 vs −1.320) — the family configuration, per §1.-60.
- **`ln_G` +0.927 @Q14 → −0.184 @Q30** (this row from the ECB matrix, whose prior vintage is
  2026-08-18): the endogenous fiscal expansion is gone (`phi_g` = 0), so monetary IRFs are now
  fiscal-exogenous in the ECB-BASE §4.2 sense on the `dln_g` leg.
- **Unemployment 0.268 → 0.261 pp against a much deeper GDP trough**: the unemployment response
  per unit of output falls **0.67 → 0.41 pp per %**, which is the §1.-61 `kappa_pac_n` promotion
  doing what it was promoted to do (the separately-measured employment/GDP trough ratio is 0.66,
  against the R1-exact benchmark's 0.61).
- Permanent shocks unchanged in character: `eps_pop_bar` → GDP 0.93–0.99 at Q120 (growth-neutral
  1.0), `eps_wdr` → 0.19–0.21 (ECB-BASE comparator +0.175).

## Supersedes (kept as historical records, do NOT read as live)

- `research/mining_pac_2026-08-14/STANDARD_SHOCKS.txt` — 2026-08-14 vintage.
- `research/ecb_shock_comparison_2026-08-18/auspac_shock_matrix.txt` — 2026-08-18 §1.-57 vintage
  (and `_BASELINE_prefix.txt` beside it, the pre-§1.-57 run). The ECB comparison narrative in that
  folder's `.md` remains the analytical record; its *numbers* are that vintage's.

## Reproduce

```
matlab -sd dynare -batch "addpath('../research/standard_shocks_2026-08-19'); standard_shocks_run(0)"   # and 1, 2
matlab -batch "addpath('research/standard_shocks_2026-08-19'); standard_shocks_report"
matlab -sd dynare -batch "run('<repo>/research/standard_shocks_2026-08-19/ecb_shock_matrix.m')"
```

⚠ `standard_shocks_run` does **not** restore the production build; `ecb_shock_matrix.m` does.
Recompile REGIME=0 last either way (done in this run — `restore_r0.log`), or the appendix checks
read forward-regime JSON and fail spuriously (the documented battery-order hazard).
