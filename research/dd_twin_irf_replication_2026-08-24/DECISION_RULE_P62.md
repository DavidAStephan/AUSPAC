# DECISION RULE P62 — STEP 6 under REORDER_RULE_R3: the NON-MINING BUSINESS-INVESTMENT host speeds, accelerator and Tobin-q leg

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P60 ran; §0 finalised from P61's result BEFORE the P62 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2.

## §0 BASELINE = THE P61 TREE — see `FINDINGS_P61.md` §1 (written before this run)

## §1 THE OBJECT — `au_pac.mod:2231` (host), `:2147` (target)

```
diff(ln_ib_level_nm) = b0_ib*(ib_hat(-1) - ln_ib_level_nm(-1)) + b1_ib*diff(ln_ib_level_nm(-1)) + b2_ib*diff(ln_ib_level_nm(-2))
                     + pac_expectation + ((yhat_nm_dem(-1) - yhat_nm_dem(-2))/w_qn_nm)*b3_ib
                     + lambda_kacc*((ln_N_eff(-1) + ln_lambdaN(-1)) - theta_kq*rKB_hat(-1) - ln_K_nm(-1))
ib_hat = rho_ib_aux*ib_hat(-1) + (1 - rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1))
```

| production | value | twin | port | derivation |
|---|---|---|---|---|
| `b0_ib` | 0.096 | `au_ecm_pac_binv` | **0.096** | 1:1 |
| `b1_ib` | 0.33 | `au_ib_nm_pac_L1` | **0.33** | 1:1 |
| `b2_ib` | 0.11 | `au_ib_nm_pac_L2` (NEW) on `AU_DLN_IB1(-1)` | **0.11** | the P60 deep-lag encoding: `AU_DLN_IB1 = diff(log(AU_IB_NM(-1)))` declared with observed history; `(-1)` of it is Δib(−2) |
| `b3_ib` | 0.69 on Δ(yhat_nm/w) | `au_binv_ygap` on `diff(AU_Y_GAP(-1))` | `b3_ib / w_qn_nm` = **1.1835** | the twin already carries this regressor (estimated); aggregate→non-mining; both fraction |
| `lambda_kacc` | 0.05 | `au_binv_kacc` (NEW) on `AU_Q_GAP(-1)` | **0.05** | `AU_Q_GAP = AU_ELS_L − theta_kq·AU_RKB_GAP/100 − log(AU_KB) − au_q_gap_launch` — effective labour (production's `ln_N_eff + ln_lambdaN` = the twin's `AU_ELS_L`, same object) less the user-cost term less the capital stock, RE-CENTRED at launch (P57's fix for the level-cold-init class). `AU_RKB_GAP/100` ↔ `rKB_hat` is the block's own existing bridge (`sigma_nm_w = −sigma_nm/100`). ⚠ `AU_KB` is TOTAL business capital (mining + non-mining) — production's `ln_K_nm` excludes mining; disclosed |
| `theta_kq` | 0.8255 | inside `AU_Q_GAP` | **0.8255** | READ |
| `sigma_nm` | 0.5366 | `sigma_nm_w` | already ported | — |
| `rho_ib_aux` | 0.694 | — | **S-3(a)** | target AR (LR 3.27× impact) |
| `tau_CIT_gap` (belief) | | — | **S-3** | no CIT series in the twin (`UP-ib_nm`) |

Re-mint after the port. `au_binv_ygap` moves from ESTIMATED to PORTED.

## §2 PREDICTIONS

- **P62-A** chain walls PASS; `BUSINESS INV BLOCK: PORTED`; WALL 6 `business_inv_nm` rows move with the mint (EC native → 0.096; a SLOWER speed if the native is above it — read, not assumed).
- **P62-B** PF PHASE-2 PASS (no number); the q-gap is a re-centred level (kick sized in the report).
- **P62-C** Check Z: the pinned `eps_g/business_investment` DEFECT (crowding-out: production's user-cost channel dominates the accelerator) is the object this row carries — with `b3_ib` at its ported (larger) value and the q leg, direction not predicted (D2 weak-rate-channel debt stays: `AU_RKB_GAP` is a 10y gap, not a WACC); `ib_nm` count falls.
- **P62-D** dims +2 endo (`AU_DLN_IB1`, `AU_Q_GAP`) + their aux, +4 params.

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6 (`AU_Q_GAP` zero at launch asserted).
