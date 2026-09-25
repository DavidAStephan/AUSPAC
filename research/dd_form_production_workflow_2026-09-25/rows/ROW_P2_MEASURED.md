<!-- twin mod_sha1: 5c9fa636ec65 (record after L1, battery L140A) | written 2026-09-25 | register §1.-595 -->
# Phase P2 rows X1, X2, X3, X4b, X5 — measured on the record (no model change)

Instruments: `tools/x_bi_decomp.m` → `evidence/x_bi_decomp.txt` (the business-investment host, the user cost and the relative price
of capital; eps_s / eps_wdr / eps_tp at the class table's sizes; R0; every closure 0.0000) and `tools/x3_wdr_decomp.m` →
`evidence/x3_wdr_decomp.txt` (eps_wdr by expenditure; closure 0.0000). Class cells from L140A. All numbers `[stated]`.

## X1 — eps_s (10 % appreciation) → business investment +2.56 (R0) and consumption
- Business investment is BIPHASIC. It first FALLS, −2.73 % @Q6 (the class's SPLIT band is −2.6..+1.7; FR-BDF −0.72, ECB-MC −0.62..−2.60).
  A late rebound, +3.14 % @Q16 on non-mining, is the argmax. The rebound is the host's own dynamics: at Q16 own lags +1.34, the
  level-gap ECM +0.17 (+1.16 @Q12), PAC expectations +0.81, accelerator +0.55. **The workflow's `[inferred]` route — cheaper
  imported capital lowering the user cost — is REFUTED:** the relative-price leg is −0.017 pp at most, and the capital-LOSS term
  RAISES the user cost (+0.084 pp @Q2).
- The host's speeds are production's (ECM 0.096, L1 0.33, L2 0.11). The twin's own NLS identifies none of them (ECM t 1.07, L1 −0.17
  t −1.85, accelerator t −0.16), so R89 keeps them. **Verdict: RULED (measurement)**, no data-identified lever.

## X2 — eps_wdr → business investment −0.31 (OPPOSED to AGREE+)
- Downstream of X3: GDP peaks +0.08 @Q5 and is negative Q20–Q40, so the accelerator (−0.13 @Q20), the PAC expectations (−0.14)
  and a user-cost rise from the appreciation's capital loss (−0.14) outweigh the level gap. **Verdict: RULED (measurement)** — follows X3.

## X3 — eps_wdr → GDP +0.01 at Q200 (class +0.105..+0.21)
- Permanent +1 % world demand: NON-RESOURCE exports +0.76 % peak / +0.52 % long run — **inside the class's +0.34..+0.95**; resource
  exports (≈ 52 % of exports, `au_w_x_res` 0.516) are supply-determined and do not respond (R74(e), a disclosed AUSPAC departure);
  total exports +0.32 peak / +0.23 LR. The real exchange rate appreciates −0.59 % permanently, and imports +0.20 %; net exports leave
  GDP +0.08 @Q5 and +0.012 @Q200 — the long run is supply-determined, as LR neutrality requires.
- **Verdict: RULED — the band re-read.** The class bands come from economies without a resource-export half; the comparable object
  (non-resource exports) sits inside. Disclosed: the aggregate GDP and exports cells stay outside by construction of the export mix.

## X4b — the term-premium transmission (CPI wrong-signed; real legs 5–13× FR-BDF)
- Business investment −5.29 % @Q8 (R0) = user cost −2.01 + capital gap −1.75 + own lags −2.07 + PAC −0.56 + accelerator −0.43 + level
  gap +1.53. `AU_Q_GAP` falls −6.3 % on a +0.19 pp/q user cost: `au_theta_kq/au_uc_k_ss` = 0.8255/2.474, a user-cost ELASTICITY of
  0.83 on a 2.47 %/q (≈ 10 % p.a.) user cost — units verified, inside the empirical 0.4–1 range; ECB-MC's 4-year shock gives
  −1.95..−3.85. Magnitude disclosed, not a defect.
- **The CPI sign is the cost channel:** on impact the non-mining VA deflator RISES (+0.030 @Q1) through the price host's user-cost leg
  `au_pq_uck_sr` (production's `gamma_uck_nm` 0.1878, ported), which, under the flat AU demand-side Phillips curve (F2), outweighs the
  demand channel. Whether the data support the cost channel is a price-block estimate — **Phase P6 (prices)**.
- **Verdict: RULED (measurement)**; the lever (the cost-channel coefficient) moves to P6.

## X5 — eps_i 10-y impact in HY / MCE (+0.31 / +0.39 vs +0.22..+0.251)
- In the forward regimes `AU_I10Y_GAP` is the pure expectations-hypothesis average of the next 40 quarters of `AU_I_GAP`
  (`consumption_joint_mce.mod:2284`); nothing damps it — `beta1_tp = 0` is CLOSED (CLAUDE.md), and the premium reads only the US term
  premium. The impact is the persistence of the rule's rate path (smoothing 0.9576). R0 +0.206 is inside.
- **Verdict: RULED (measurement).** The one data-supported lever is the rule's own smoothing (conditional estimate 0.950, t 55;
  F3 → Phase P6, policy block).
