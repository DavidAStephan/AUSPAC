<!-- model-sha1: a06d580c567d9ff00ea3f99cecd8254848ac59f2 | written: 2026-09-30 -->
# ROW MW2.1 — the user cost's expected capital gain, Tier 0 (register §1.-704)

**Question.** Which candidate for the capital-gains term (`AU_CG_K`, entering `AU_RKB_GAP` at `−au_rkb_cgk`) passes R151 as amended by
R152? Candidates are listed in WORKFLOW §4 MW2.1. Every number below is READ from the cited evidence file on model a06d580c567d.

## 1. What the class does (literature; `evidence/mw2/user_cost_class_spec.md`)
- ECB-MC's code: the same device, a realised, geometrically smoothed change of the investment/GDP-deflator relative price weighted by
  (1 − δ), with a literal smoother 0.975 (half-life ≈ 27 q) (WP3119 PDF p.70) `[stated]`.
- FR-BDF 2019/2026: no relative capital-gain term; expected gains = expected VA inflation (wp736 eq. 65, PDF p.65) `[stated]`. Excluded
  as a candidate by R151/R152(b).
- No reference model estimates the smoothing speed, or forms the gain from a mean-reverting law `[stated]`.

## 2. Is ρ_cg identified? (`evidence/mw2/mw21_rho_cg_profile.txt`, `tools/mw21_rho_cg_profile.py`)
- It cannot be identified in the user-cost equation. Its dependent history `AU_RKB_GAP` is the demeaned real 10-year rate
  (`prices.m:2133`), and the capital-gains term is imposed there (`financial.m:1095-1114`) `[stated]`.
- **Through investment** (reduced-form profile on the pilot's history; the host's own legs as controls; the capital-gains state
  `CG(ρ)` with a free coefficient):
  - Control: `CG(0.85)` reproduces the stored `AU_CG_K` to 0.00e+00 over 132 quarters `[stated]`.
  - The coefficient is insignificant and NEGATIVE at every ρ on the grid 0–0.99: |t| ≤ 1.75 on the full sample, ≤ 1.54 excluding
    2020–21 `[stated]`.
  - The likelihood is flat: the grid's LR set is the whole grid `[stated]`.
  - sup-LR(β = 0) is 3.22 (full) and 2.51 (excl.), against χ²(1) 5 % 3.84, itself a generous bound since ρ is unidentified under the
    null `[stated]`.
- **Verdict: ρ_cg is NOT identified on AU data, and the data show no capital-gains effect on investment at all** `[stated]`. Limit: a
  reduced form, not the PAC host's own NLS. The host's speeds are ported, so this asks only whether the data see the effect.
- ⚠ numpy printed matmul overflow warnings (macOS Accelerate BLAS). Every reported number is finite, and the control is exact.

## 3. Candidate (c)'s speed (`evidence/mw2/mw21_tier0.txt`)
AR(1) of RP_K minus an EWMA trend at weight w:

| w | ρ_rp | t(ρ_rp − 1) |
|---|---|---|
| 0.90 | 0.957 | −1.71 |
| 0.95 | 0.973 | −1.29 |
| 0.975 | 0.980 | −1.08 |

All three are against a Dickey–Fuller 5 % value of about −2.89 `[stated]`: mean reversion is NOT identified, and no class value exists.
**(c) is ineligible** under R151 point 4 and R152(a).

## 4. R151's statistic, R0 (`evidence/mw2/mw21_tier0.txt`, `tools/mw21_tier0.m`)
Cost-push 1 % with the rule off and the nominal rate held; GDP lobe ratio over Q1–Q40. The scratch model with `au_cg_imp` reproduces
the record exactly: control GDP −0.211 / +0.124, and MW1.2's `_neer` arm gives the same.

| candidate | GDP min | GDP max | lobe ratio | IB_NM min / max | eps_i lobe | eligible? |
|---|---|---|---|---|---|---|
| (a) record ρ_cg 0.85 | −0.211 | +0.124 | 0.589 (control) | −1.46 / +1.74 | 0.000 | — |
| (b) ρ_cg 0.90 | −0.161 | +0.068 | 0.422 | −0.97 / +1.21 | 0.000 | not identified |
| (b) ρ_cg 0.95 | −0.105 | +0.005 | 0.046 | −0.36 / +0.57 | 0.000 | not identified |
| **(b) ρ_cg 0.975 (ECB-MC)** | **−0.080** | **+0.000** | **0.000** | −0.09 / +0.26 | 0.000 | **yes (R152(a))** |
| (c) w 0.90 | −0.097 | +0.027 | 0.281 | −0.65 / +0.95 | 0.000 | no |
| (c) w 0.95 | −0.081 | +0.012 | 0.147 | −0.51 / +0.81 | 0.000 | no |
| (c) w 0.975 | −0.074 | +0.005 | 0.072 | −0.44 / +0.75 | 0.000 | no |

- **Bar** (R151 point 2): 0.5 × the control's 0.589 = **0.294**.
- **Side condition:** eps_i's GDP never turns positive within Q1–Q40 in any candidate (lobe 0.000 against the control's 0.000), so it
  holds.

## 5. MW3.1 — R151 applied (mechanical; the rule was fixed before these numbers)
- The eligible candidates are (b) at 0.975 (point 4 as amended by R152(a)).
- It passes the bar (0.000 ≤ 0.294) and the side condition (0.000 ≤ 0.000 + 0.05).
- **Outcome: UC1 builds candidate (b), au_rho_cg 0.85 → 0.975, disclosed as a class calibration (ECB-MC) because AU data do not
  identify it.** The long-run weight `au_rkb_cgk` is unchanged.
- The build is judged by its own prereg STOPs and the standing kill clauses (R151 point 6).

**What the reader should also know (disclosed with the build, not a verdict):**
- The cost-push GDP trough becomes smaller (−0.080 against −0.211), because the investment lead lobe carried most of it. The distance
  to FR-BDF's −0.47 on the trough grows, while the overshoot goes.
- The monetary arm is unchanged to 0.003.
- Not measured here: the MCE/HY forms (R151's statistic is R0), and the class table's D3/D2 cells. Both come at the MW4 battery.
