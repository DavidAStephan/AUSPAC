<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-14 -->
# ROW 9.2 — the forward UIP present value in every FIN-ON build (HY now; MCE when 10.4 turns FIN on). Tag `L81A`
Script `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_9_2.py` (3 anchors, dry run OK, applied; build_joint_mce.m == HEAD before). Snapshot `research/model_build/dd_twin_port/lean/snap_9.2/`.
Base = `L78A` (11.14 landed; 8.5/8.3 reverted to HEAD bytes).

## Object
`AU_PV_I_UIP = (1-beta_uip)*((AU_I_GAP-(AU_I_US-AU_IBAR_US)) - AU_PV_ANCHOR_UIP) + beta_uip*AU_PV_I_UIP(+1)`,
`AU_PV_ANCHOR_UIP = rho_pv_anchor*AU_PV_ANCHOR_UIP(-1) + (1-rho_pv_anchor)*(AU_I_GAP-(AU_I_US-AU_IBAR_US))` — production's REGIME=2 branch
(`au_pac.mod:2866-2868`) = WP2965 Eq 10's UIP jumper solved forward; `beta_uip` 0.92 read from `model_object.json`, `rho_pv_anchor` 0.995 read
from its single `au_pac.mod` assignment. R0 keeps 8.4's belief-state literal. Premium `res_AU_S_GAP`, foreign block exogenous (device C).
**Smoke test (scratch B1115, not a class number):** hybrid compiles; HY no-shock ramp 6.9e-16; `res_AU_I_GAP` shock → S_GAP **Q1 −0.2613** (impact jump), trough −0.7276 @Q7.

## Predictions (base L78A: HY `eps_i` RER −0.4921 @Q7)
| # | prediction | a miss means |
|---|---|---|
| U1 | R0 and MCE (fin-OFF) columns **byte-identical at 4 d.p.** to L78A — only the hybrid file changes | the rewrite leaked into another build |
| U2 | HY `eps_i` RER: an **impact appreciation** (Q1 clearly negative) and a larger trough, inside −2.4..−0.4; HY `fx_ok` true | Q1 ≈ 0 ⇒ the forward PV is not reaching AU_S_GAP |
| U3 | D1: every HY arm solves (smoke: no-shock 6.9e-16) | refusal ⇒ adjudicate (terminal/anchor) |
| U4 | ⚠ the risk L80A named: a larger HY FX swing may flip HY exports/labour cells (row 11.17's obstacle). A new HY D3 loss beyond R50/R54 is a kill | kill |
| U5 | HY `fx_phase`/`fx_q1` pins move (disclosure ratchets under R49/R53, not kills); clause 6 NEW 0 | a beyond-2× HY cell is a kill |

## ⛔ ADJUDICATION `L81A` — REVERTED on one knife-edge cell; the port itself measured sound (register §1.-425). Evidence `ROW_9_2_L81A/`.
| # | MET? | evidence |
|---|---|---|
| U1 | **MET** | R0 and MCE columns: 0 of 165 cells changed; HY: all changed |
| U2 | **MET** | HY `eps_i` RER path Q1/2/4/8/12 **−0.2695/−0.4618/−0.6826/−0.7625/−0.6701** (impact appreciation), trough −0.7692 @Q7 INSIDE; HY `fx_ok` true |
| U3 | **MET** | D1 PASS, every HY arm solves |
| U4 | ⛔ **the named risk fired** | D3: HY `eps_g/exports_pct` −0.0177 @Q3 → **+0.0340 @Q21** (the same cell as 8.5's L79A kill) |
| U5 | **MET** | clause 6 NEW 0; D2 15/14/15 unchanged |
**Why that cell (row 11.17 M1, `ROW_11_17/p1117_xg_report.txt`):** the twin's (and production's) G path undershoots (−1.36 % @Q20), so the XDD
crowd-out leg reverses and exports carry a late positive lobe **already at base in R0** (+0.0152 @Q16 vs −0.0176 @Q3, ratio 0.86). Forward UIP
anticipates the later rate cut and adds a +0.05 depreciation, tipping the argmax. Production avoids the lobe because its policy rate rises 5×
more (+0.062 vs +0.0125), appreciating the AUD −0.13 @Q16; the twin's rate barely moves because its unemployment gap moves −0.13 vs −0.385 —
the labour block, row **11.1**. ⇒ REVERTED (build_joint_mce.m == HEAD); re-applied after 11.1. `apply_9_2.py` unchanged.
