<!-- model-sha1: 566bed8a9f6187fe94ed3b382a61e6c2d56ef650 | written: 2026-10-15 -->
# PREREG SP.G Tier 0 — wealth as a level term (R232; no model change)

Written 2026-10-15 before the run. The principal (R232): "yes" (start SP.G's Tier 0; `WORKFLOW_SP_G_J_consumption_gaps.md`). Record 566bed8a9f61.
Tool `tools/sp_g_t0.m`, output `evidence/sp_g/sp_g_t0.txt`, token `SP_G T0: DONE`.

- **(a) Accounting (R0, the live record):** for each arm (eps_i, eps_g, eps_s, eps_tot_perm, eps_tax, eps_c), the target's wealth term split into
  its wealth piece au_c_w·W_{t−1} and its income piece −au_c_w·yh_agg_{t−1}: peak contribution of each, and the income piece's share of the
  target's peak deviation.
- **(b) Long run:** DOLS (±2, NW 4, ex-2020/21) of ln C − OCOR_L on the rate gaps plus (i) the relative term (W − yh_agg)_{t−1}, (ii) W_{t−1}
  alone, (iii) both W and yh_agg free: coefficients against 0 and against 0.1193; the residual AR(1).
- **(c) Host:** PAC-consistent grid (COVID dummies, the live legs) on the target with the relative wealth term (the record) and with the level
  term at the same au_c_w; then au_c_w free in the level form (the regressor EC·W_{t−1}): t against 0 and 0.1193; BIC.

**Reading rules.** The level form is supported if (b)(iii) does not need the yh_agg piece (its coefficient insignificant or of the wrong sign
for the relative form) and (c) fits at least as well (BIC within 2 or better). au_c_w moves to an estimate only under R89 (|t| ≥ 1.96 against
0); otherwise 0.1193 stays (ported). The build goes to the principal with the reading.
