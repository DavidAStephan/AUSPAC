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

---
## 7. RESULT — built under R89, mini 288/0/0; KILLED ON L138A by ONE D0 row (a knife-edge of R75's ratio); REVERTED (register §1.-588)

**Build** (`tools/apply_L1.py`, 9 anchors). The conditional NLS with the EC speed held at 0.5034 gave **`au_n_pac_L1` 0.5372 (t 4.56)**
and **`au_n_dy` 0.6028 (t 3.77)**, both significant and both adopted by the rule. Pilot ALL PASS; calibration re-closed (NADD
−0.00183 → −0.00768; the GDP-growth leg enters the no-shock path); **mini 288 / 0 / 0**.
**Tier 0 on the built model** (`evidence/l1_t0_built.txt`, R0): eps_g unemployment impact lobe −0.573 → −0.450 @Q3, but its argmax
is now the late lobe +0.459 @Q19 (the record's own +0.50 @Q21, the G cycle's echo); eps_i unemployment +0.341 → +0.318; rate
+0.408 → +0.383.

**L138A** (launched 12:41; every stamp ≥ launch): **D0 KILL — 1 NEW row**, `LR3/eps_pibar_au/MCE/AU_IG`. D1, D3, D4 anticipation
and D5 PASS; D2 +0 / +1 / +0; four new beyond-2× cells (eps_g unemployment R0/HY, the late lobe; not implausible); D3's eps_g
unemployment R0/HY scored R59 IMMATERIAL (lead lobe agrees). Guards B (the employment belief vector, re-minted at the new speeds, no
longer equals production's frozen h — expected, would need adjudication) and T (one unadjudicated claim candidate) failing, plus U/W/TT/SEC
as landing hand acts.

**The D0 row, measured** `[stated]`:
| MCE AU_IG | Q100 | Q160 | Q200 | R75 CONVERGING needs |d200| ≤ 0.5·|d100| |
|---|---|---|---|---|
| record | −0.0340 | −0.0299 | **−0.01686** | 0.496 → CONVERGING (accepted) |
| L1 | −0.0318 | −0.0290 | **−0.01650** | 0.519 → FAIL MOVING |
The terminal deviation **improved**. The row fails because Q100 improved more, and the halving ratio crossed 0.5. It is the
MCE sibling of `LR3/eps_pibar_au/HY/AU_IG`, which R83 pinned OPEN (owner N2.2); `R0/AU_IG` is CONVERGING at 0.503 of its Q100.

**Class-table cell by cell** (`evidence/l1_reverted_L138A/L138A_ct_diff_vs_L136A.txt`): eps_g BI −1.77/−1.10/−2.30 →
−1.66/−1.01/−2.15; eps_g rate −0.02..−0.03 (MCE leaves its band at +0.210); eps_i unemployment R0 −0.023, HY −0.032; eps_i GDP ≤ 0.02.

**Verdict: REVERTED** (a new D0 row kills). Patch at `evidence/l1_reverted_L138A/l1.patch`. Record restored: 12468d041339, pilot PASS,
calibration fresh, every guard PASS.
**For the principal:** (a) extend R83's pin to the slow-mode family's MCE/R0 AU_IG siblings and land L1 — it is R89 applied as
written, both estimates significant; or (b) Phase P4 first.

---
## 8. LANDED ON L140A UNDER R96, ON TOP OF F1 — AND ITS OWN AIM (B1) IS NOT MET (register §1.-593)
Re-applied unchanged on the F1 record (3ba583e66d3c): the conditional NLS reproduced L1 0.5372 (t 4.56) and dy 0.6028 (t 3.77);
pilot ALL PASS (model 5c9fa636ec65); calibration YUP −0.00728, NADD −0.00768; mini 288/0/0. **L140A** (15:14 → 15:49): **NO KILL**.
D0 29 open, the one new row is the L138A row as an R96 family disclosure (MCE eps_pibar_au AU_IG −0.0172, 1.72× tol). D1, D2′,
D4 anticipation and D5 PASS; D3 REGAINED MCE eps_tp/CPI; D2 17/21/16 (MCE +1).
**Cell by cell against L139A** (`evidence/L140A_ct_diff_vs_L139A.txt`):
- **B1 FAILS, and worse.** eps_g unemployment R0 −0.556 → −0.634, MCE −0.305 → −0.592 (INSIDE → OUTSIDE), HY −0.522 → −0.629, all
  now peaking at Q2. The significant GDP-growth leg makes employment move with the GDP impulse on impact.
- B2: eps_i unemployment R0 −0.023, HY −0.032 (toward the band, still outside). eps_s unemployment R0 0.634 → 0.488 and
  HY 0.622 → 0.481, toward the class point 0.353; MCE 0.313 → 0.484, away from it.
- B3: GDP cells move ≤ 0.023 (PASS). Also: MCE eps_s business investment +1.73 → −1.64, back INSIDE; eps_c unemployment larger on
  impact (MCE −0.21 → −0.43).
**Verdict: LANDED under R89** (both estimates significant; a significant estimate is never overridden; no kill clause fired).
**What it teaches** `[inferred]`: the Okun over-response is **not** in the employment host's speeds. The data-estimated host
reacts FASTER. The object moves to the employment → unemployment-gap mapping (`AU_U_GAP = 100·(au_phi_lfp·AU_LFP_GAP −
AU_N_LEVEL)`, the participation response `au_alpha_lfp_u`, and the market-employment share of total employment). A new row (L1b)
should decompose that first.
**Hand acts:** lr and three-regime re-pins; README §6.2 −1.8426 / −0.4521 and parity-1 101.86 %; Check B `n_nm` re-based on L140A
(the comparator is production's h at production's coefficients; R89 moved the twin's); Check T SCOPED verdict (a code comment quoting
the retired parity ground); Check X `S4:au_n_dy` entry retired; regime table; parity record re-frozen; sector probe. Every guard PASS.
