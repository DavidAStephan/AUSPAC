<!-- model-sha1: 8a4325e931fd0b4c9b6187e88db5a7262c43ff26 | repo-head: 6c36705d | flags:  | written: 2026-10-21 -->
# SCOPING SP.M1 — household and government balance sheets and fiscal flows on data (R291 queue item 6; audit M1)

Written 2026-10-21 from a read-only inventory (a delegated sweep of `auspac/` and `data/`; claims cite file:line; [unverified] where the sweep could not
check). Not a prereg.

## How the histories are built today
Two recursion loops in `auspac/blocks/fiscal.m`: the fiscal sector accounts E7 (:321-387, written :423-432) and the household chain F7 (:603-639, written
:641-648). Each seeds every state at its steady state (0) one quarter before its window (~1993Q3..2026Q1) and runs the PORTED law forward on data inputs
(output gap, rates, demand volumes) with every residual zero (:433, :649-653): history reproduces the model by construction. No household or government
stock/flow data are read anywhere in `auspac/` (no reader of E2, 5232, 5512, the DSR file). Data today: only AU_TAU_PAYG_GAP (5206 income tax ÷ compensation,
consumption.m:304-318) and AU_TLS/AU_TLS_N (5206 product taxes, build_sector_layer.m:250-257). AU_TAU_PROP_GAP / AU_TAU_STAMP_GAP are zeros (dwelling.m:188-191).

## Objects, data and readers (abridged; units per the inventory)
| sub-row | object (joint .mod line) | history today | data in the repo (series) | live readers |
|---|---|---|---|---|
| M1a household | AU_D2Y_GAP (2961) debt/income | law (fiscal.m:622) | RBA E2 BHFDDIT (rba_e2_data.csv); BHFDDIH housing | DSR, WEALTH |
| M1a | AU_DSR_GAP (2982) | law (fiscal.m:629-630) | data/au_household_dsr_q.csv (provenance DISPUTED: PROVENANCE_GAPS.md:15 vs build_household_dsr_q.m:10-15); rebuildable from 5206 A2302926A + A2302927C ÷ A2302939L | HH_COR (au_c_dsr, ported) |
| M1a | AU_WEALTH_GAP (2988) | law (fiscal.m:635-638) | 5232 A83722648X net worth (1988Q3-2025Q4) | HH_TARGET (au_c_w) |
| M1a | AU_FWSTOCK_GAP (2985) | law (:631-632) | 5232 A83722657A financial assets | WEALTH |
| M1a | AU_DEP_INC_GAP (2943), AU_I_DEP_GAP (2940) | law (:606-608, :623) | 5232 A83722680X deposits; 5206 A85125541J interest received; deposit RATES need RBA F4 (download) | HH_COR (au_c_dep) |
| M1b government | AU_W_G_GAP (2892) net worth | law (:361) | 5232 A3407213K / A3422327R / A3416768J (1988Q2-2025Q4) | TAU_G, B_G, CP_GAP |
| M1b | AU_B_G (2880) balance | law (:352-359) | 5512 GFS net lending (workbook without IDs; coverage [unverified]) — likely a NEW download | TAU_G, W_G, B_ROW |
| M1b | AU_TAU_G_GAP (2874), AU_TAU_CIT_GAP (2922), AU_TAU_GST_GAP (2601) | laws | 5206 A2302777J income taxes; A2323360T company tax; A2302784F GST (from 1998) | B_G; RKB_GAP (CIT); PQ_HAT/PI_C (GST) |
| M1c transfers | AU_TR_H_REAL_GAP (2967) | law (:617-619) | 5206 A2302919C social assistance; A85125546V other transfers | HH_COR (au_c_trwb), YH |
| constructs | _RES twins, TR_H_FISC, structural zeros, YF_*, B_ROW, B_F/W_F, GOV_DEBT_RES | — | no data concept | — |

## Order and design notes for the preregs
1. **M1a first** (the consumption block's own drivers: wealth, debt, DSR, deposit income): overlay each with its data GAP on the law's own definition
   (each is a deviation from a steady state; the inventory marks several units [unverified] — the prereg must fix each object's unit and gap definition
   from its equation before Tier 0). The DSR file's provenance must be settled by a rebuild from raw 5206 before use.
2. **M1b** government net worth (5232) and the tax ratios (5206); the balance AU_B_G needs a GFS/5206 net-lending series (download) — or the identity
   B_G = ΔW_G (+ revaluations) on history, to be decided in its prereg.
3. **M1c** transfers (5206).
The fiscal E7/F7 loops are JOINT recursions (closed-form solves, :360); an overlay must keep each loop's other states consistent (a residual per law, the
H2a pattern). The ported coefficients that read these objects (au_c_w, au_c_dsr, au_c_dep, au_c_trwb) were estimated in production on the old pipeline's data
(`data/pac_blocks/estimate_*`); R89 re-estimation is a separate decision per object.

## RULING R293 (principal, 2026-10-21: "Gap vs a statistical trend")
Asked with the evidence: RBA E2 household debt/income 71.6 % (1993Q1) → 164.7 % (2007Q4) → 177.0 % (2025Q4), i.e. 2.86 → 6.59 → 7.08 quarters of income
against the model's d2y_ss 5.9098; assets/income 529.5 % → 1102.0 %. Options were (A) re-pin the steady states to the post-2007 plateau with a trend dummy,
(B) keep the model's SS (history gaps −3.0 → +1.2, launch gap +1.17), (C) each gap against a statistical trend of its own data. **Ruled (C):** the household
gaps (D2Y, DSR, WEALTH, FW) are measured against a statistical trend of their data; the steady states and the coefficients stay. Prereg default: HP filter,
λ = 1600, two-sided, on each data ratio in the law's own unit; a linear-trend version reported beside it.
