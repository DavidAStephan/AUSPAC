<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-587 (pre-registration written BEFORE any Tier 0 number of the candidate; controls from L136A) -->
# ROW F1 — the fiscal cluster's first object: the G host's growth momentum

## 1. Object — re-aimed by P0.6's measurement (a choice of what to measure, flagged for the principal)
The workflow's F1 aimed at "the accelerator vs user-cost legs of the business-investment target". P0.6 (`evidence/eps_g_decomp_L135A.txt`,
§1.-585) measured that the user-cost leg is minor (−0.21 of the −2.14 late lobe) and that the late lobe (own lags, PAC expectations,
the accelerator's reversal) follows a GDP cycle whose source is **the shocked variable's own law**:

`fiscal.mod:323-327` (compiled `consumption_joint.mod:2772`):
`diff(log(AU_G)) = au_g_g/100 + au_ecm_pac_g*(AU_G_O(-1) − log(AU_G(-1))) + au_g_pac_L1*(diff(log(AU_G(-1))) − au_g_g/100) + res_AU_G`

With the target fixed, x_t = (1 + L1 − ecm)·x_{t−1} − L1·x_{t−2} = 1.80·x_{t−1} − 0.85·x_{t−2}: complex roots (modulus 0.922, period
28.7 q). A one-quarter `res_AU_G` makes G peak +4.36 % @Q6 and trough −1.38 % @Q20. GDP goes +1.04 @Q5 → −0.57 @Q16, and the class
table's argmax lands on the late lobe for business investment, imports and CPI.

**Provenance of the two speeds** `[stated]`: production's `rho_g = 0.85` and `b0_g = 0.05` (`au_pac.mod:1474, 1483`), which
production itself calls "calibrated structural devices: a behavioural level-EC is data-rejected" (`au_pac.mod:3090`). Ported 1:1 at
P66 (`fiscal.m:744`). **Estimated today on the twin's own history** (`dd_twin/data/dbase_updated.mat`, 1995Q3–2026Q1, T = 123,
OLS + Newey-West(4), with a constant): momentum −0.154 (t −1.44), ECM −0.0054 (t −0.44), R² 0.02. Pre-2020 (T = 97): momentum −0.210
(t −1.95), ECM +0.025 (t 0.53). **Neither is significant.** The momentum's point estimate has the opposite sign to the ported 0.85.

**The class's G shock** `[read]`: FR-BDF 2026 §4.4 — "an increase … equal to 1 % of GDP on impact, decaying thereafter with
persistence calibrated at ρ = 0.9" (an AR(1) in the LEVEL, no growth momentum). ECB-MC WP3119 Fig 13 — a permanent/sustained +1 % of
GDP. Neither family's G path overshoots below baseline.

## 2. The change — ONE parameter
`au_g_pac_L1`: 0.85 → **0**. Ground: the momentum is data-rejected (insignificant, wrong-signed point estimate). It is the term that
makes the roots complex, and the class form has none. `au_ecm_pac_g` stays at production's 0.05 (unidentified: t −0.44). This row does
not move it; the imposed value is kept and disclosed, per R89. With L1 = 0 the host is x_t = 0.95·x_{t−1}: one real root, no cycle.
Tag: **IMPOSED (disclosed)**, the family form with the data's rejection cited. It is not "estimated": the estimate is insignificant.
Built in `fiscal.m` (the port overwrite, `port_g`), so the history residual `res_AU_G` is re-derived by the block, the report prints
the new provenance, and `aggregate()` carries it.

## 3. Reads the change adds or alters, and every shock that reaches them
The change alters no read. It changes G's own dynamics, so it reaches every arm that moves `res_AU_G` or `AU_G_O`:
- **eps_g** (the arm itself): the G path, and through it every class leg;
- **every arm that moves G's target** `AU_G_O = const + au_g_share·AU_QN_GC_TARGET` (potential-linked): the supply/LR arms
  (population, participation, hours, efficiency, NAIRU), eps_tot_perm and eps_wdr (through potential), eps_pibar_au/permanent
  (through the price level only if the target is nominal — it is real, so expected nil `[inferred]`), and eps_i/eps_s/eps_c/eps_tp
  (through potential's cyclical path, expected second-order);
- **the no-shock baseline** (G's projection under the rebase add-factor): calibration YUP/NADD/MUP must be re-closed
  (`run_unconditional.sh`) before the mini.

## 4. Bars (pre-registered; the control is the record L135A, read from P0.6 and the class table)
| # | bar | control (record) | kind |
|---|---|---|---|
| B1 | eps_g G path: no undershoot below baseline beyond 5 % of its peak (R0) | 32 % undershoot | the object |
| B2 | eps_g **imports_pct** argmax POSITIVE (D3 AGREE+ regained) in R0 and HY | −0.56 / +0.36 / −0.64 (R0/MCE/HY) | workflow F4's bar, now F1's |
| B3 | eps_g **business_investment_pct** argmax POSITIVE (the early lobe dominates) in ≥ 2 regimes | −1.77 / −1.10 / −2.30 | workflow F1's bar (the row is SPLIT in class_bands, so this is a D2 read, not D3) |
| B4 | eps_g **cpi_inflation_yy_pp** argmax POSITIVE in ≥ 2 regimes | −0.10 / −0.03 / −0.08 | workflow F2's bar |
| B5 | eps_i gdp, business investment, CPI y/y: each moves < 0.02 (pp or %) in R0, and all stay INSIDE in every regime | R0 −0.5556 / −2.2639 / −0.0549 (L136A; all INSIDE in all three regimes; the CPI cell is 0.001 from its edge −0.054) | "eps_i cells stay inside" |
| B6 | D0: no NEW row; LR arms' AU_G settled at Q200 | 21 standing | wall |
| B7 | D3: no sign LOST; D5 walls; D2′ no new implausible cell | 13 standing | walls |

Bars B2–B4 are the workflow's own, taken over unchanged; none has been re-set. B1's 5 % is a statement about the object (a class
G shock does not overshoot). The control fails it (32 %), so it can discriminate.

## 5. Kill clauses
A NEW D0 row; a LOST D3 sign; any D5 wall; a shrinking row set; an unadjudicated D2′ implausible cell. B2–B4 are the row's aim, not
kill clauses: missing them is a no-improvement verdict (revert or keep on the principal's ground), never a silent pass.

## 6. Sensitivity, measured and NOT the candidate
`au_ecm_pac_g` 0.10 (= 1 − FR-BDF's ρ 0.9) with L1 = 0 is measured at Tier 0 beside the candidate, so the effect of the unidentified
ECM value is visible. It is not built in this row.

## 7. Cadence
Tier 0 by parameter override (`tools/f1_t0.m`, R0) → build (`apply_F1.py --root`) → pilot → Tier 0 on the built model → calibration
(`run_unconditional.sh`) → mini → full battery (landing).
