# ROW N1.10c — THE RESOURCE-EXPORT *USE* IDENTITY GAINS THE LABOUR LEG N1.2 GAVE THE *TARGET*.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7f89cca9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-20
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin on the N1.10 (L107A) build. -->

## 1. The prediction, written before the build (it is `research/model_build/dd_twin_port/lean/ROW_N1.10.md` §5, register §1.-487)

The demand accumulator `AU_Q_NM_DEM_L` is homogeneous — its legs sum to exactly `au_w_qn_nm` = 0.583, computed from the compiled
weights — **only if every use-side term cumulates the full supply expansion**. `AU_X_RES_USE` read `eta_xm*diff(AU_QNM_CYC)`, the
*capital* leg of mining capacity alone, while ROW N1.2 had made the resource-export **target** read capacity as
`AU_QNM_CYC + AU_QM_TREND + (1−kappa_qk_m)*(AU_ELS_L − AU_QM_TREND)`. So the use side cumulated +0.51 % for a +1 % rise in resource
exports, and the accumulator over-stated non-mining demand by

    w_x · w_x_res · (m_xoth − m_xres) · 0.49  =  0.25 × 0.5158 × 0.4695 × 0.49  =  **+0.0297 pp**

against a **measured** parked `AU_YHAT_NM_DEM` of +0.028…0.030 pp in all three regimes. R0 and HY ignore it; MCE's live employment
target turns it into a parked u-gap, policy rate, user cost and a −0.15 % investment target. Switched off in MCE (a diagnostic on
`au_m_xres`) it cut `AU_RW_L` 0.255 → 0.114.

## 2. The change (`apply_N1_10c.py`, 6 anchors, 3 files; pilot gate ALL PASS; **Check H PASS**)

`AU_X_RES_USE += au_eta_xm*au_xres_leff*(diff(AU_ELS_L) − diff(AU_QM_TREND))`, `au_xres_leff = 1 − kappa_qk_m` **READ**. Zero on the
bgp baseline (both drift at one rate). `data/build_dbase.m` builds the same term on history, where `AU_QM_TREND`'s slope is
`g_qm/100`, so the identity's history stays exact — which is why this **changes the dbase history** of `AU_X_RES_USE` and of
everything that cumulates it (`AU_IAD`, `AU_Q_NM_DEM_L`, `AU_YHAT_NM_DEM`), and why it is its own row.

## 3. Result — mini `N110c` (4 arms × 3 regimes, T = 200, 222 s)

| wall failures | R0 | HY | MCE |
|---|---|---|---|
| `eps_eff_bar` | 0 → 0 | 0 → 0 | **7 → 2** |
| `eps_pop_bar_B` | 0 → 0 | 0 → 0 | **7 → 1** |
| `eps_s`, `eps_pibar_perm` | unchanged | unchanged | unchanged |

- **The prediction held:** R0's parked demand gap **+0.028 → +0.0027 pp** (the implied +0.0297 removed; the remainder is the slower
  dwelling/farm legs).
- MCE `eps_eff_bar`: real wage **+0.255 → −0.013** (PASS), GDP +0.935 → **+0.970**, consumption +0.919 → **+0.965**, investment
  +0.871 → **+0.973**. **The five MCE/`AU_HH_COR` rows R72 had adjudicated as exposures are gone** — they were the residual, as read.
- What remains is the capital **stock** alone: `AU_K` +0.939, `AU_KB_NM` +0.948 — a hair outside ±0.05 and on a **converging** path
  (0.78 → 0.90 → 0.94), no longer a parked one: u-gap −0.003, demand gap +0.0034 and shrinking. MCE is now merely *slower* than R0
  (R0 `AU_K` 0.82 → 0.97), because investment sits at +0.97…0.98 while the small rate gap unwinds.

## 4. N2.2g re-tested on this build — the trade-off has nearly gone

`DD_TWIN_WAGE_SLACK=ecbmc`, same mini: **R0 143/143 and HY 143/143 byte-identical.** MCE `eps_s` **5 → 2** (both real-wage rows
and `AU_IB` heal); supply arms 2/1 → 2/2 — the single cost is `eps_pop_bar_B`/`AU_KB_NM` +0.954 → +0.929. At L106A the same form cost
**eleven** supply rows (§1.-484); at N1.10 it cost four. ⇒ **N2.2g is a landing candidate again**, on the principal's own 09-19
direction, and is left DEFAULT-OFF here: it is a separate row and a NEW-failure clause fires on that one marginal row.
