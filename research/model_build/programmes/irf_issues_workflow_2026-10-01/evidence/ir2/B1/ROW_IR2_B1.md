<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.B1, Tier 0, scratch only; nothing built) -->
# ROW IR2.B1 (M7) — two-lobed unemployment and employment paths across shocks

Evidence here: `lobes_R0.md` (6 arms × 6 switch sets), `gdp_vs_u_lobes.md`, `u_identity.txt`, `terms_mon_AU_N_MKT.txt`,
`terms_mon_AU_N_TARGET.txt`, `terms_*_AU_N_HAT*.txt`, `n_hat_legs.txt`; dumps `evidence/probe/b1_*` (each `IR_PROBE: DONE`, model
3ccc44b8…; identity residuals ≤ 1.5e-10). Tools `run_ir2_b1.sh`, `ir2_b1_table.py`.

## 1. The finding on the IR1 instrument `[stated]` (`lobes_R0.md`, base row)
Every arm is two-lobed in unemployment (R0): cost-push −0.40 @5 / +0.30 @10 (ratio 0.76); productivity +0.39 @7 / −0.27 @12 (0.68);
investment −0.44 @3 / +0.49 @14 (1.11); fiscal ρ0.9 −0.42 @7 / +0.18 @13 (0.42); term premium +0.27 @11 / −0.13 @25 (0.49); monetary
+0.29 @10 / −0.14 @23 (0.47).

## 2. Equations
Unemployment `AU_U_GAP = 100(1 − ū)(1 − exp(AU_N_LEVEL − φ·AU_LFP_GAP))` (:3020); market employment host `Δlog AU_N_MKT = ecm·(AU_N_TARGET(−1)
− log N(−1)) + 0.798·Δlog N(−1) + … + pe_n_hat + au_n_ygap_sr·AU_YHAT_NM_DEM + au_n_dy·Δlog AU_Q_NM` (:2531); target
`AU_N_TARGET = AU_N_O + AU_N_HAT` (:2537); `AU_N_HAT = 0.743·AU_N_HAT(−1) + au_n_hat_y(1 − θ_h)·AU_Y_GAP(−1) + au_n_rw·AU_RW_L(−1) + …`
(:2549) with `au_n_rw = −σ_CES(1 − ρ_hat)` = **−0.138** (DERIVED, row N1.14b), `AU_RW_L` the real wage relative to productivity.
(Algebra chose what to measure: the host alone, `z² − 1.295z + 0.798`, has complex roots, modulus 0.89, period ≈ 8 q.)

## 3. Measurement `[stated]`
- **The host's own oscillation is NOT the main source.** With the host's growth lag removed (`au_n_pac_L1` → 0, a counterfactual switch, real roots) every arm
  stays two-lobed (ratios 0.28–0.90). The pre-LB1 lag lowers the ratio on cost-push (0.76 → 0.54), productivity (0.68 → 0.42) and fiscal
  (0.42 → 0.26) but not on term premium, monetary or investment; the ECM speed modulates it (halved 0.69–1.29, doubled 0.26–0.68).
- **Nor is it GDP.** On the monetary, fiscal and term-premium arms GDP is ONE-lobed (no second lobe ≤ h40, `gdp_vs_u_lobes.md`) while
  unemployment is two-lobed; the second lobe sits in MARKET employment (`AU_N_MKT` −0.53 @12 → +0.25 @24 on monetary, with the output
  gap still negative throughout), participation is small (`u_identity.txt`).
- **It is the employment TARGET:** `AU_N_HAT` −0.32 @8–12 → +0.11 @24 (monetary), and its second phase is carried by the REAL-WAGE leg
  (`n_hat_legs.txt`): on monetary / term premium the real wage relative to productivity turns NEGATIVE at h12–24 (−0.33 @20 — prices
  above path while wages lag, the M2 cycle), the leg `−0.138 × AU_RW_L(−1)` turns POSITIVE (+0.047 @20), the hiring target rises,
  unemployment overshoots down; on fiscal / investment the real wage BOOMS at h8–16 (+0.34, +0.65), the leg turns negative and the
  second lobe is a rise in unemployment. The output-gap leg is one-signed throughout.

## 4. Classification `[inferred from 3]`
M7 is ONE mechanism common to the shocks, not six: the model's wage–price cycle (wage persistence, the real-wage level ECM, and the
price host's anchor of cluster A) produces a real-wage swing of the opposite sign in the second phase, and the employment target reads
the real wage with the model's own CES elasticity (N1.14b) — about 8.7× the frozen reference's ported loading (`a_n_rw` −0.0159 per
percent, `archive/au_pac.mod:1231`). LB1's more persistent lag (R153) amplifies it on the cost-push, productivity and fiscal arms.
A property of ruled choices, not a code defect: the CES real-wage leg is **the principal's** (§1.-514, R79) and **R92** closed N1.14 with
it as the model of record; LB1 is R153.

## 5. Candidate menu for IR3.B
| candidate | kind | touches | note |
|---|---|---|---|
| (a) one DISCLOSURES line replacing line 16's FX-only wording: "after most shocks unemployment overshoots in a second, opposite lobe (ratio 0.4–1.1 of the first, R0): the real wage swings the other way in the second phase and the hiring target reads it with the CES elasticity" — numbers per arm from `lobes_R0.md` | disclosure | none | widens line 16 (MW/LB1) |
| (b) revisit the real-wage elasticity of the hiring target | specification / estimate | **reopens N1.14b, R79, R92** | the derived −σ(1−ρ) is a theory target (coefficient policy: impose theory targets) |
| (c) revisit the LB1 lag | estimate | **reopens R153** | measured share is partial and arm-specific |

**Recommendation:** (a). (b)/(c) only on the principal's initiative, each naming what it reopens.
