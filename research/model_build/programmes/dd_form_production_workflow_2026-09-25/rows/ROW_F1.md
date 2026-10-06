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

---
## 8. RESULT — Tier 0 PASS on its object; KILLED ON L137A (D0, 7 new rows); REVERTED (register §1.-587)

**Tier 0** (`evidence/f1_t0.txt`, override; `evidence/eps_g_decomp_F1_built.txt`, built): B1 PASS (undershoot 31.6 % → 0.4 %);
B2 PASS in R0 (imports argmax −0.558 @Q18 → +0.506 @Q2, inside the band); B3 not met, improved (business investment −1.77 → −1.33;
early lobe +0.76, inside); B4 not met, improved (CPI y/y −0.104 → −0.066); B5 PASS (eps_i cells moved ≤ 0.0013). The ECM = 0.10
sensitivity changed little. Built: pilot ALL PASS; calibration re-closed (YUP −0.00726); **mini 288 / 0 / 0**.

**L137A** (launched 11:42, token 12:12; every stamp ≥ launch): **D0 KILL — 7 NEW failures**; D1 PASS; D2 R0 17 (+1), MCE 20 (−1),
HY 16 (+1); one NEW beyond-2× cell (MCE eps_g/business_investment −1.48, not implausible → disclosure); D2′ PASS; D3 PASS with
**R0 and HY eps_g/imports REGAINED** (the row's aim); D4 anticipation PASS; D5 PASS. Guards: X (S4 `au_g_pac_L1`, a new
zero), U, W, TT, SEC failing only as landing hand acts would have repaid.

**The 7 D0 rows, measured against the record (L136A) at Q100 / Q160 / Q200** `[stated: evidence/f1_reverted_L137A/]`:

| row | record | F1 |
|---|---|---|
| LR3/eps_g/HY/AU_NFA_GDP (tol 0.05) | +0.019 / +0.029 / +0.026 PASS | −0.054 / +0.052 / +0.060 FAIL |
| LR3/eps_g/MCE/AU_NFA_GDP | +0.008 / +0.028 / +0.026 PASS | −0.098 / +0.049 / +0.061 FAIL |
| LR3/eps_g/HY/AU_X (tol 0.01) | settled −0.0008 | MOVING (Q160 +0.0109 → Q200 −0.0018) |
| LR3/eps_g/HY/RER | CONVERGING +0.0016 | MOVING (+0.0426 → +0.0069) |
| LR3/eps_g/MCE/AU_X | settled | MOVING (+0.0098 → −0.0021) |
| LR3/eps_pibar_au/R0/AU_YER | −0.00975 PASS (97.5 % of tol) | −0.01058 FAIL |
| LR3/eps_ustar_B/HY/AU_KB_NM | +0.0127 CONVERGING | −0.0068 MOVING (step 0.0100 = tol) |

**Measured cause.** Five of seven are the eps_g arm's NFA / FX rows in the FORWARD regimes only (R0's NFA row: −0.0037 → −0.0137,
passes). `[inferred from the paths]` Removing the momentum removes the G undershoot whose negative lobe cancelled most of the
cumulative G impulse. The eps_g shock becomes a persistent AR(0.95) demand impulse, and it excites the forward regimes' slow
NFA/FX oscillation, which is already a standing defect with owner N2.2m (LR3/eps_i NFA/GDP +0.126 HY / +0.170 MCE pinned OPEN).
The same persistence doubles the forward 10-y response (+0.07 → +0.15 MCE, +0.08 → +0.17 HY), which deepens business
investment there. The other two rows are floor-marginal members of N2.2's slow-mode family (one at 97.5 % of its tolerance, one
moving by exactly its tolerance).

**Verdict: REVERTED** (a new D0 failure kills). Patch archived at `evidence/f1_reverted_L137A/f1.patch`, with the L137A token, LR
report, class table and cell diff. Tree restored; pilot rebuilt; model 12468d041339; calibration fresh; every guard PASS.

**For the principal** (not taken here; the row stays OPEN):
(a) an R83-style ruling pinning the 7 rows OPEN (owner N2.2/N2.2m) and landing F1. The fix is data-supported, and the rows are a
standing forward-regime mode newly excited, not a new mechanism. Or
(b) N2.2m (the forward NFA return) first, then F1 re-tried unchanged on the new measured cause.
Not done: re-trying with ECM 0.10. It was pre-registered as a sensitivity only, and choosing it after seeing the wall would be
tuning to the wall.

---
## 9. LANDED ON L139A UNDER R96 (register §1.-592)
The principal took option (A) (R96, §1.-591). F1 was re-applied unchanged (`apply_F1.py`): pilot ALL PASS (model 3ba583e66d3c,
the same compile as L137A); calibration YUP −0.00726; mini 288/0/0. **L139A** (launched 14:29, token 15:03): **NO KILL**. D0 28
open, **the 7 L137A rows now R96 FAMILY disclosures** (worst 1.22× tol, eps_g MCE NFA/GDP), no other new row; D1, D2′, D4
anticipation, D5 PASS; **D3 REGAINED eps_g/imports in R0 and HY**; D2 17/20/16 (+1/−1/+1; the MCE fall is eps_g/policy_rate
+0.2296 → +0.2170, 0.003 under the band's 0.22); one new beyond-2× cell (MCE eps_g/business investment −1.48, not implausible,
disclosed); X4's six eps_tp rows ran disclosure-first (CPI and dwelling wrong-signed, as X4b records). Cell diff vs L136A in
`evidence/L139A_ct_diff_vs_L136A.txt` (identical to L137A's). **Hand acts:** lr re-pin (7 rows under the R96 owner), three-regime
re-pin, README §6.2 (business inv −1.8545 → −1.8651, GDP −0.4613 → −0.4621) and parity-1 (104.96 → 104.97 %), Check X
`S4:au_g_pac_L1` EXPECTED, regime table, parity record re-frozen, sector probe (wedge −0.106 pp). Every guard PASS.
