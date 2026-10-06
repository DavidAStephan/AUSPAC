<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 (tree carries uncommitted P1-P3) -->

# P4 SPEC — stock-flow wealth (households F1, ECB-MC GHW/NFW template, gap space)

No belief/h_pac regen needed: neither `fwstock_gap` nor `wealth_gap` is a companion
state (verified against the h_pac_c literal), and the a_c_w/tilt seam is documented.

## Edits

**(1) `fwstock_gap` → linearised accumulation (ECB-MC NFW: saving flow + revaluation).**
```
fwstock_gap = (1-theta_fw)*fwstock_gap(-1) + s_fw*s_H_gap(-1)
              + alpha_fw_y*yhat_au(-1) + alpha_fw_i*(i_gap(-1)/100) + eps_fw
```
- `theta_fw = 0.05` EC (stationarity/BK safety — the nfa_gdp `theta_nfa` pattern);
  persistence 0.95 vs the old free AR 0.802 — the stock now behaves like a stock.
- `s_fw = 0.0625` structural flow-to-stock: (S/Y)/(FW/Y) with FW ≈ 16×qGDP — replaces
  the free `omega_sav=0.1`. A saving boom now accumulates at the accounting rate.
- `alpha_fw_y`/`alpha_fw_i` KEPT as disclosed revaluation proxies (equity-price proxy
  absent; PEER-A's All-Ords endogenisation is out of scope — disclosed).
- ⚠ MCE nominal headroom: persistence 0.802→0.95 deepens the rate→wealth→consumption
  channel; if the MCE CPI bound breaches, lower persistence via theta_fw (0.05→0.10)
  before touching anything else.

**(2) `ih` quantity leg in housing wealth** (a dwelling boom must raise housing
wealth): in `wealth_gap`, housing component becomes
`kappa_ph*ph_gap(-1) + kappa_ihq*ln_ih_level(-1) - kappa_debt*d2y_gap(-1)`
- `kappa_ihq = 0.10` calibrated-disclosed: sustained +1% dwelling investment lifts
  the dwelling stock ~0.1% over the wealth-adjustment horizon (δ_h ≈ 1%/q against
  rho_w=0.9); `ln_ih_level` is the stationary PAC level (EC to ih_hat), used as the
  flow-level proxy for the stock gap — the true `ln_K_dw` is I(1)/trending and
  cannot enter a gap (never-route-I(1) ruling).

Battery + repin; appendix B formula updates (fwstock_gap, wealth_gap entries);
glossary rows (theta_fw, s_fw, kappa_ihq; omega_sav removed).
