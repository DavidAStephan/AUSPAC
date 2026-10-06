<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.E5: F8, F9; Tier 0; nothing built) -->
# ROW IR2.E5 (F8, F9) — the nominal reference year; standing residual wedges

## F8 `[stated from the forecast evaluation, §1.-717]`
`build_sector_layer.m:63` and `fiscal.m:164` choose the July–June year minimising the chain-volume additivity gap — the ABS reference year of
the vintage (2025-26 now). For the current vintage it is right (production keeps it); a cut build cannot see it (Amendment A2 re-bases at
the latest complete year under `TWIN_DATA_END` only, inert on the record). The bridge's own DISCLOSED line — the model's mining and export
price LEVELS run far ahead of any plausible data history — is what drifts nominal shares (and SD_N, IR2.E1) away from the reference year.
Classification: robust for production; a disclosure (the price-level drift, with numbers) rather than a fix.

## F9 `[stated]` (`residual_means_model.md/.csv`, `tools/ir2_e5_residuals.m`: the model's inverted history residuals, 48 non-zero series)
Ranked by |naive t| over 1997Q1–2018Q4 (a RANKING; autocorrelation ignored):
- **`res_AU_PQ_NM` (VA price host): mean −0.0234 per quarter, 100 % one-signed, still −0.025 in 2019–26** — the host's equation without its
  residual implies ≈ 2.3 pp more VA inflation per quarter than the data: the standing wedge behind the forecast evaluation's 6–8 % no-
  residual CPI path. It cancels in every IRF (deviations), so it bears on forecasts and the launch, not on M1/M2.
- **`res_AU_HH_OCOR` (consumption target): +0.024, 100 % one-signed** before 2019, ≈ 0 after.
- Smaller one-signed means: `res_b_nhat` (employment-target belief) −0.004; the NFA and income-outflow identities (+1.27, flipping to −5.3
  after 2019); `res_AU_IB_M` +0.029.
- `res_AU_YSTAR_NMK_G` is a constant fill (sd ≈ 0), not a wedge.
Classification: a diagnostic table for the principal (the workflow's stated output), not a fix: the price host and the consumption target
carry systematic mis-specification in LEVEL that the residual carry absorbs in forecasting mode.
