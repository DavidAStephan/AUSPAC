<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-585 -->
# ROW P0.6 — the fiscal-cluster instrument: an R0 decomposition of eps_g

**Instrument.** `tools/p06_epsg_decomp.m` (R0, T = 200, ~60 s) → `evidence/eps_g_decomp_L135A.txt` (2026-09-25, model
12468d041339). The arm is the class table's own: `res_AU_G`, two-pass normalised on `g_gdp_pk` so G's GDP contribution peaks at
+1 % of GDP (realised 1.00000, impulse 0.0147). Every block is an exact identity of the compiled equations, evaluated on the two
paths and differenced, and **every block's closure prints 0.0000**: GDP by expenditure, the G host, the business-investment host
law term by term, the user cost's inputs, the import absorption index and the import host, headline CPI by component, core CPI by
leg, and the Taylor rule by input.

**Control.** The class legs the probe computes equal the L135A class table's R0 cells: GDP +1.039 @Q5, business investment −1.7749
@Q15, imports −0.5577 @Q18, CPI y/y −0.1043 @Q21, policy rate +0.4081 @Q14, unemployment −0.5729 @Q9. `[stated]`

## What it measured `[stated: evidence/eps_g_decomp_L135A.txt]`

1. **The eps_g response is a damped ~29-quarter cycle, and its source is the shocked variable's own law.** The G host
   (`fiscal.mod:325-326`, speeds ported from production's `b0_g` 0.05 and `rho_g` 0.85) is, for a fixed target,
   x_t = 1.80·x_{t−1} − 0.85·x_{t−2}. Its roots are **complex (modulus 0.922, period 28.7 q)**. A one-quarter residual makes G peak
   **+4.36 % @Q6** and trough **−1.38 % @Q20**, an undershoot of 32 % of the peak. The fiscal target `AU_G_O` moves ≤ 0.04 %: this is
   momentum, not a fiscal rule. GDP follows: +1.04 @Q5, **−0.57 @Q16**, −0.52 @Q20, while G's own GDP contribution is −0.31 @Q20. The
   native fit printed in `fiscal_block_report.txt:18-19` is ecm −0.0039, L1 −0.132, against the ported +0.05 / +0.85.
2. **Business investment:** the early lobe is **+0.69 % @Q4-6, inside the class band (+0.58..+1.32)**. The class-table argmax is
   the late lobe (−2.14 @Q16 on non-mining; −1.77 total @Q15). The late lobe, cumulated by term at Q16: own lags −0.95, PAC
   expectations −0.97, accelerator −0.49 (the output-gap reversal), level gap +0.67, capital gap −0.17, **user cost −0.21**. The
   user-cost leg is minor and the 10-y rate does not move (the twin's R0 10-y reads nothing from eps_g). Mining investment 0
   (commodity-only cash flow).
3. **Imports** are the absorption index almost one-for-one. At Q16, C −0.18, non-mining IB −0.30, G −0.06 (G is already below
   baseline), plus the target's cyclical term. **The early lobe is +0.47 @Q6, inside the class band (+0.41..+1.13)**; the argmax is
   the late lobe −0.56 @Q18.
4. **CPI:** +0.046 @Q12 then −0.097 @Q20 (y/y), almost all the core's domestic-VA leg following the output-gap cycle. **The exchange
   rate barely moves** (`AU_S_GAP` ≤ 0.08 %), and the import-price leg is ≤ 0.007. The workflow's `[inferred]` story (rate → appreciation
   → CPI down) is **refuted**: the CPI sign is the late lobe of the same cycle, and its early lobe is small (+0.05, below the class's
   +0.147).
5. **Policy rate:** +0.381 of the +0.381 @Q12 is the **unemployment-gap input**; the inflation input is +0.003. The u-gap moves
   −0.57 pp @Q9 on GDP +1.0 (Okun ratio ~0.55; class −0.19..−0.44).

## What it implies for Phase P1 `[inferred — a choice of what to measure, not a prediction]`
- F1 as written ("the accelerator vs user-cost legs of the business-investment target") targets the wrong object. The user-cost leg
  is small, and the accelerator reverses because GDP reverses. **P1's first object is the G host's second-order dynamics**: the speeds
  are production's, and the native fit rejects the momentum term. Under R89 (R-CUT lifted) these are speeds to estimate. Re-running
  this probe after that row shows how much of BI/imports/CPI's late lobe survives.
- F2 (CPI) and F4 (imports) are downstream of the same cycle. F3 (the rate) is the u-gap, which is L1's (Okun) object.

**Verdict: RULED (instrument built and run on the record).**
