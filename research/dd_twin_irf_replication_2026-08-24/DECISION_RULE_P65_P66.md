# DECISION RULES P65 (FINANCIAL / FX) and P66 (FISCAL) — STEPS 9 and 10 under REORDER_RULE_R3 §5

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P62 ran; each §0 finalised from the previous step's result BEFORE its run -->

**PRE-REGISTERED BEFORE THE RUNS.** Protocol `REORDER_RULE_R3.md` §2.

## P65 — the FX equation as production's backward form (`au_pac.mod:2878`), the EH map kept

```
s_gap = rho_s·s_gap(-1) − alpha_s_uip·pv_i_uip + alpha_s_pi·(pi_au_gap − pi_us_gap) − beta_s_tot·pcom_gap
      − alpha_s_rlong·((real 10y gap)_AU − (real long)_US) − (1−rho_s)·alpha_s_nfa·(nfa gap)
```
Production's `s_gap` is FRACTION; the twin's `AU_S_GAP` is PERCENT (`100·log`) → every coefficient
carries `×100` on the s side; `pv_i_uip` (a discounted AVERAGE of the rate differential, `(1−β)`
prefactor) ↔ the twin's `AU_I10Y_GAP` (the EH average of expected policy rates, %/q) — the same
object class, foreign leg absent; `pcom_gap` (PERCENT level) ↔ `100·(AU_PCOM_L − AU_PCOM_BAR)`.

| production | value | twin | port |
|---|---|---|---|
| `rho_s` | 0.775 | `au_s_rho` | **0.775** (native 0.942) |
| `alpha_s_uip` | 0.0185 | `au_s_uip` on `AU_I10Y_GAP` | **1.85** (native 0.34 — the twin's UIP was 5× weaker than production's) |
| `alpha_s_pi` | 0.01 | `au_s_pi` (NEW) on `AU_PI_GAP` | **1.0** (`pi_us_gap` absent) |
| `beta_s_tot` | 0.0003 | `au_s_tot` (NEW) on `(AU_PCOM_L − AU_PCOM_BAR)` | **3.0** (= 0.0003·100·100) — the CLOSED item, ported not re-litigated |
| `alpha_s_rlong` | 0.02 | `au_s_rlong` (NEW) on `(AU_I10Y_GAP(-1) − AU_PI_GAP(-1))` | **2.0** (US leg absent) |
| `alpha_s_nfa` | 0.000844 | — | S-3 (no NFA in the twin) |
| `AU_RKB_GAP` law | (production: `rKB_hat` on a WACC user cost) | stays ESTIMATED | disclosed (UP-ib_nm D2) |
| the EH map `au_i10y_i0/i1` | derived from the rule's ρ | unchanged | re-derives from the ported `au_taylor_rho` |

Predictions: chain + PF PASS; `fx_ok` (appreciation on a tightening) still true — the UIP sign is
unchanged and 5× stronger; Check Z `financial` 8 falls; the `eps_wdr`/RER DEFECT (production's
world-demand/ToT leg) moves via `au_s_tot` on the commodity gap only if `eps_wdr` moves `AU_PCOM_L`
(it does through `AU_DPCOM`'s US-gap leg? no — `eps_wdr` is world demand, not the US gap: predicted
NOT retired; recorded for the belief row).

## P66 — government consumption as production's ECM (`au_pac.mod:3098`, `phi_g` = 0)

`dlog G = g_g/100 + rho_g·(dlog G(-1) − g_g/100) + b0_g·(AU_G_O(-1) − log G(-1))`, `AU_G_O = c + AU_YSTAR_L`
(production's target cumulates POTENTIAL growth — the ledger's C-2: the old share rule read ACTUAL
GDP). `rho_g` 0.85, `b0_g` 0.05, `g_g` 0.75 READ. No PAC, no mint. `eps_g` stays `res_AU_G`.
`pe_eval_names` drops `pac_expectation_pac_g`; `build_joint_mce`'s host-count floor lowered with
the reason (six of production's ten "hosts" are not PAC blocks).

Predictions: chain + PF PASS; PARITY 3's crowding-out legs move (the G target no longer chases the
boom); Check Z `fiscal` 10 falls; the `eps_g` DEFECTs on IB/imports are ib_nm's and trade's.

Kill clauses for both (R3 §2): K1, K2, K4, K6.
