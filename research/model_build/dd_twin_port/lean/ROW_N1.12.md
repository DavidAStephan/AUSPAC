# ROW N1.12 / N1.6d / N1.6e / N1.6f — THE TWO PROPERTIES INTEGRATED: a closed baseline by default, production's demand leg in the employment target.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-21 -->
<!-- ⚠ PRODUCTION's stamp. Claims are against the dd-form twin, consumption_joint.mod md5 a2c17099bc84 (the L111A build). Register §1.-492. -->

## 1. Why these four rows are one landing

| row | what | why it cannot land alone |
|---|---|---|
| **N1.12** | production's **demand leg** in the R0/HY employment target (`apply_live_n_target(…,'demand')`; row 12.7's real-wage leg stays out) | on the 'hosts' baseline it parks the u-gap at **+2.16 pp** — a labour market that reads demand cannot sit on a baseline that parks the demand gap at −4.7 % for ever |
| **N1.6d** | `twin_baseline` default `'rebase'`; (YUP, NADD) **READ** from `dd_twin/parity/rebase_calibration.txt` (written by `unconditional_close.m` with the model's MD5); new **Check RC** in the sweep | without N1.12 it changes no verdict; with it, it is required |
| **N1.6e** | `AU_POP_L` extrapolated at the compiled `au_g_pop` on the projection (it was **flat**) | found only because the closed baseline made parked gaps visible: `AU_HD_GAP` −1.23 % (predicted −1.22 %) → **−0.00007** |
| **N1.6f** | stock-flow-consistent rebase — **measured, REJECTED as default**, kept opt-in (`TWIN_REBASE_STOCKFLOW=1`) | launch recession: u-gap +0.58 pp at Q20, policy rate −2.4 pp, `AU_Q_GAP` parks on the other side (+0.095) |

## 2. The transition defect N1.12 fixes (R0, permanent +1 % labour-augmenting productivity; `LR_DUMP=1`)

| | before | after |
|---|---|---|
| unemployment, Q4–Q8 | **−0.23 pp** (falls) | **+0.21 pp** (rises — MCE's sign, the textbook's) |
| policy rate into a −0.67 % output gap | **raised** | **cut −0.10 pp** |
| long run (Q200): GDP / capital / u-gap | +0.980 / +0.997 / −0.002 | unchanged |

Cause, cross-checked against production: `b5_n` = −0.0231 is an *estimated negative* short-run coefficient on the demand gap; production
offsets it through the **target**, which reads `yhat_nm_dem` (`dynare/au_pac.mod:2199`). The twin's target read the damped proxy, so only
the wrong-signed leg operated.

## 3. Measured, integrated state (mini `N16E`, T = 200, default settings) — wall failures per arm

| arm | R0 | HY | MCE |
|---|---|---|---|
| `eps_eff_bar` (LR2) | **0** | 3 | **0** |
| `eps_pop_bar_B` (LR1) | **0** | 4 | **0** |
| `eps_s` (LR3) | 1 | 2 | 6 |
| `eps_pibar_perm` (LR4) | 4 | 16 | 6 |

HY's new rows are `AU_IB` 0.93, `AU_K` 0.91, `AU_KB_NM` 0.89. ⚠ `AU_IB` is **flat at 0.92–0.93 from Q40 to Q200**, with the real policy
rate parked at +0.0126 pp, `AU_Y_GAP` −0.012 and `AU_YHAT_NM_DEM` **+0.0043 — opposite-signed**. The demand accumulator is a fixed-weight
growth integrator with no error correction (`au_theta_dem` = 0, RULED §1.-220); read raw by the employment target it can disagree in sign
with the level output gap. That is the open defect the next row (N1.13) attacks.

## 4. The unconditional solve (no-shock path, Q200)

| | R0 | HY | MCE |
|---|---|---|---|
| output gap, % | −0.24 | −0.34 | +0.27 |
| FX gap, % | +0.005 | −0.07 | +0.12 |
| **u-gap, pp** | **−0.15** | **−0.22** | **+0.32** |

The u-gap reaches zero only at Q400 in R0 and is **wrong-signed in MCE**: NADD is calibrated in R0, where it offsets the accumulator's
no-shock drift (+0.41 % at Q200, still +0.28 % at Q400 while `AU_Y_GAP` ≈ 0); MCE's target is referenced and never saw that drift.

## 5. Reverted in the same session, byte-for-byte
N1.1 third attempt (sector-gap `AU_Y_GAP`): launches at +2.2 % because `AU_YHAT_NMK_DEM` is not launch-normalised (snapshot
`research/model_build/dd_twin_port/lean/snap_N1.1c/`). Restore point for the whole integration: `research/model_build/dd_twin_port/lean/snap_N1.12/`.

## 6. ROW N1.13 — the leg reads the LEVEL output gap (register §1.-493; twin model md5 e41d455a09d1)

`au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y` replaces the raw-accumulator read of §1 (build switch `DD_TWIN_NLEG`, default `ygap`;
`demand` rebuilds N1.12 as a control). One read explained both open defects of §3–§4. Mini `N113` (6 min) + the R0 diagnostic (22 s):

| | N1.12 | **N1.13** |
|---|---|---|
| supply-arm wall failures R0 / HY / MCE | 0 / 3–4 / 0 | **0 / 0 / 1** (MCE `AU_K` 0.9498 vs 0.95, converging) |
| HY `AU_IB` / `AU_K` / GDP at Q200 | 0.931 / 0.910 / 0.957 | **1.037 / 0.983 / 0.991** |
| R0 GDP / non-mining capital at Q200 | 0.980 / 0.997 | **0.987 / 1.0075** |
| no-shock u-gap at Q200, R0 / HY / MCE, pp | −0.15 / −0.22 / +0.32 | **+0.05 / +0.04 / −0.02** |
| R0 no-shock u-gap, worst quarter | −0.55 (Q20) | +0.11 (Q100) |
| calibrated NADD | −0.0082 | **−0.0031** |

⚠ Mini evidence only. The full battery L111A (on the N1.12 state) was killed unscored after three hours; the ONE landing battery runs
when the principal asks to land.

## 7. ROW N3.3 — the consumer-price level anchor (register §1.-494; twin model md5 15c35f3c98d5)

Production's `b_ECM_pc` leg in `AU_PI_C`, launch-normalised (`apply_N3_3.py`). Without it a permanent target change leaves the consumer
price level 2.67 % above every other deflator and the dwelling target reads that. LR4 wall failures, mini `N33`: **R0 4 → 1, HY 4 → 2,
MCE 5 → 7** (MCE's set changes and every row is still converging). R0 at Q200: `AU_IH` +0.47 → 0.00, `AU_KH` +0.41 → 0.00. No-shock
inflation gap +0.0064 → 0.0000. Remaining R0 row: `AU_KB_NM` −0.089, the transition (row N3.4, measured on a scratch copy, not built).
