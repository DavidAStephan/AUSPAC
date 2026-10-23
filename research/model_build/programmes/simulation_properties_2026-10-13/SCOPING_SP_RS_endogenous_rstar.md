<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: 6411a8fe | written: 2026-10-23 -->
# SCOPING SP.RS — an endogenous neutral rate (RULING R320, register §1.-974)

## The object today
`consumption_joint.mod`: `AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF`; the rule `AU_I_GAP = 0.9615·AU_I_GAP(−1) + 0.0416·AU_PI_GAP(−1) − 0.0273·AU_U_GAP(−1)`;
the real anchor `AU_IBAR = au_lam_ibar_dom·AU_IBAR(−1) + (1 − au_lam_ibar_dom)·au_iss_dom + res_AU_IBAR` — an AR(1) toward a constant, moved only by its
own residual: r̄ is EXOGENOUS in simulation (its history is the anchor path saved since SP.M4). An exogenous r̄ cancels in deviations from the no-shock
path (R9-P), so only an r̄ that responds inside the model can move an IRF.

## The landing bar (R197, §1.-743) and its control, measured now
`comparator_arms_probe` (COMPARM_REGIMES=R0, arm `fisc_1pct_sustained_fxfix`, evidence `evidence/sp_rs/auspac_ddform_sprs_ctl.csv`), record SPM8L1:
**sustained G +1 % of GDP: output gap +0.781 pp @Q99** (+0.562 at the IR10 measurement, disclosure 7), policy rate +0.333, business investment −0.667,
consumption −0.275. **R197's bar: the Q99 gap below 0.39, no new D3 loss, C-Q1 met.** Reported beside it (not bars): LD1 (+0.339 @Q200, SP.T2), D2′ (MCE
commodity consumption 0.743), the permanent world-demand gap (+0.012 @Q99, `wdr_1pct_permanent`).

## Survey (SP.RS0, 2026-10-23; the seven references in references/, read by a delegated reader with page citations)
**No class source has a neutral rate that moves endogenously with permanent demand or saving shifts [stated].** Each is one of:
- a calibrated CONSTANT: ECB-BASE eq. (48) p.37, `i_t = Φ_i i_{t−1} + (1−Φ_i)(π̄ + r̄) + (1−Φ_i)Φ_Π π̂_t + Φ_ΔΠ Δπ + Φ_y Δŷ_t` with π̄+r̄ = 3.2 (Table D.15
  p.101: Φ_i 0.8, Φ_Π 1.9, Φ_y 0.5 on the CHANGE in the gap); the RBA DSGE rule (eq. 28 / A32, intercept = steady-state R; Table 4: ρ 0.86, φ_π 1.37, φ_y 0.12);
- an exogenous AR(1): FR-BDF 2019 eq. (94) p.85, ı̄ with λ 0.91 (E-SAT 0.985), rule eq. (93) p.84 in (i − ı̄) form; FR-BDF 2026 eqs. (10)/(13) p.22,
  λ_ı̄ 0.985 calibrated (Table 3.2.1); ECB-BASE's satellite WAPRO (B.64) p.83, `r̄_t = (1−ρ_r̄) r̄_ss + ρ_r̄ r̄_{t−1} + e^r̄_t`;
- ABSENT, the rate exogenous: ECB-MC (Appendix E p.80; "partialization", p.28); ECB-(RE)BASE uses ECB-BASE's rule (p.6).
ECB-BASE fn 48 p.65: in the full model "attractors are assumed to slowly converge to the model-consistent steady state" — no equation printed.
**How the class closes a permanent demand rise [stated]:** ECB-BASE, "reduced real income balances which is a result of elevated prices and interest
rates" (p.50); (RE)BASE, excess demand lifts prices and tightens rates, crowding out (p.25); FR-BDF, "very slow price-competitiveness mechanisms" (p.6);
fiscal spending error-corrects to a share of potential (ECB-BASE eqs. 22–23). None asserts that a permanent demand shock leaves no gap; ECB-MC leaves
exports "permanently elevated" with policy off (p.32).
**Consequence for R197:** its "sourced form" has no endogenous instance; ECB-BASE's eq. (48) with a constant (or exogenous) r̄ cancels in deviations.

## Why the class's own channel is idle in AUSPAC (measured on the control)
On `fisc_1pct_sustained_fxfix` (R0): output gap +0.78 pp from Q20 to Q99, but CPI inflation +0.001 pp ann from Q40 (VA inflation the same) and the price
LEVEL settles +0.18 % — a permanent gap produces no lasting inflation under the price-level-path anchor (R196, §1.-742: "the design"; disclosure 17), so the
rule's inflation leg never leans on it; the rate's +0.33 pp is the unemployment leg (−0.71 × u-gap −0.12 = +0.085 %/q). Potential falls −0.12 % by Q99
(capital crowd-out), widening the gap.

## Ruling (R321, §1.-975): "Close SP.RS, keep disclosed" — no row; disclosures 4, 7, 33 and S10 updated with the numbers above.
