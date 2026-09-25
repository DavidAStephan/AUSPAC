<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L136A) | written 2026-09-25 | register §1.-588 (pre-registration written BEFORE the build; the Tier 0 override scan below was run first and is quoted as the control and the motivation) -->
# ROW L1 — the Okun over-response: the employment host's legs estimated under R89

## 1. Object
Unemployment over-responds on both class demand shocks. eps_g: −0.573 pp @Q9 (R0; band −0.44..−0.19). eps_i: +0.341 pp @Q12
(R0; band 0.11..0.22). GDP is inside on both, so the object is the employment host, not demand (workflow §2.2 Cluster L). P0.6 and
F1 measured that the policy rate is the u-gap input (+0.378 of +0.381 @Q12 on eps_g). The Okun response therefore also drives the
fiscal cluster's remaining rate, business-investment and CPI legs. That is why L1 runs before F2–F4 (flagged sequencing, §1.-587).

The host (`consumption_joint.mod:2499`):
`diff(log AU_N_MKT) = au_ecm_pac_n·(AU_N_TARGET(−1) − log AU_N_MKT(−1)) + au_n_pac_L1·dlog N_MKT(−1) + L2·… + L3·… + pe_n_o + gn·… + pe_n_hat + au_n_ygap_sr·AU_YHAT_NM_DEM + au_n_dy·diff(log AU_YER) + res`

**The live speeds are production's, and the twin's own NLS disagrees** (`pac.estimate.nls('AU_EMP_PAC')`, 1996Q2–2025Q4,
T = 119; pilot log) `[stated]`:

| param | live (ported) | twin NLS | t |
|---|---|---|---|
| `au_ecm_pac_n` | 0.5034 (b0_n) | 0.0550 | 1.85 |
| `au_n_pac_L1` | 0.2391 (b1_n) | 0.2026 | **2.95** |
| `au_n_dy` | **0, "RETIRED: production has no GDP-growth host leg"** (`employment.m:264`) | 0.5499 | **3.50** |

`au_n_dy` is a significant estimate overridden on a production-parity ground. The charter retired that ground and R89 forbids
the override ("a significant estimate is never overridden").

## 2. The change (R89 applied as written; one build)
- `au_ecm_pac_n` stays **IMPOSED** at production's 0.5034. Its native estimate is not significant at 5 % (t 1.85), so the imposed
  family value is kept and disclosed.
- `au_n_pac_L1` and `au_n_dy` are **RE-ESTIMATED CONDITIONAL on the imposed EC speed** (a second `pac.estimate.nls` with
  `au_ecm_pac_n` held at 0.5034). The unconditional pair was estimated jointly with an EC speed of 0.055 and is not coherent with
  0.5034. Each is **adopted if |t| ≥ 1.96**, else it keeps its imposed value (b1_n, and 0).
- The unconstrained fit stays printed as the comparator. The h-vector and GN correction are re-minted at the live speeds (the
  block's existing re-mint).
- The conditional numbers are not known before the build. The rule decides, not the number.

## 3. Reads, and every shock that reaches them
`au_n_dy` switches on an existing read: `diff(log(AU_YER))` enters the host. It reaches **every arm that moves GDP**, which is every
arm: all demand arms (eps_i, eps_g, eps_c, eps_s, eps_tp, eps_pQ_nm, eps_wdr, eps_tot_perm), the supply/LR arms (eps_pop_bar,
eps_eff_bar, participation, hours, NAIRU), and eps_pibar_au. On the LR arms, GDP growth adds a transitory employment push,
while the long run stays governed by the target (unit elasticity, N1.13), so LR1/LR2 must still settle. The mini covers
LR1/LR2/LR3(eps_s)/LR4, and the full battery covers the rest.

## 4. Control (the record, and the Tier 0 override scan, `evidence/l1_t0.txt`, R0, h-vectors NOT re-minted)
| leg (R0) | record | override "R89 literal" (L1 0.2026, dy 0.5499 unconditional, ecm 0.5034) | override "native all" |
|---|---|---|---|
| eps_g unemployment | −0.573 @Q9 | −0.426 @Q8 | +0.909 @Q26 (a cycle) |
| eps_g policy rate | +0.408 | +0.357 | +0.682 |
| eps_i unemployment | +0.341 @Q12 | +0.297 @Q12 | +0.565 |
| eps_i GDP / BI / CPI y/y | −0.556 / −2.264 / −0.0549 | −0.545 / −2.206 / −0.0578 | — |
| LR pop_bar: employment @Q200 | +0.998 | +0.998 | +1.053 (not settled) |
"Native all" is rejected on the scan: the 0.055 EC speed gives the u-gap a cycle and breaks LR1.

## 5. Bars
| # | bar | control | kind |
|---|---|---|---|
| B1 | eps_g unemployment inside −0.44..−0.19 in ≥ 2 regimes | −0.573 / −0.328 / −0.540 (R0/MCE/HY; MCE already inside) | workflow L1 |
| B2 | eps_i unemployment moves TOWARD the band (0.11..0.22) in ≥ 2 regimes | +0.341 / +0.164 / +0.413 (L136A; MCE inside) | workflow L1 (partial) |
| B3 | GDP cells unchanged (eps_i, eps_g: |Δ| < 0.05) | −0.556 / +1.039 (R0) | workflow L1 |
| B4 | no D0 loss; D3 no sign lost; D5 walls | 21 standing | kill clauses |

## 6. Kill clauses
Standard: a NEW D0 row; a LOST D3 sign; any D5 wall; a shrinking row set; an unadjudicated D2′ implausible cell.
