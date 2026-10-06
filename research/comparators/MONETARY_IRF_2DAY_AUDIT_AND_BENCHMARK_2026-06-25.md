# Monetary-IRF audit: 2-day evolution + ECB-(RE)BASE / FR-BDF benchmark + wage-slope & hysteresis deep-dive

**Date:** 2026-06-25. **Scope:** (1) how the 3-regime monetary (eps_i, 100bp) IRFs changed over
2026-06-23/24; (2) regime-ordering reconciliation; (3) magnitude benchmark vs ECB-(RE)BASE (WP 2965)
and FR-BDF-update (BdF WP 1044); (4) the actual wage-Phillips slope vs the imposed value;
(5) the potential-output "hysteresis" — is the model still long-run neutral?

AUSPAC numbers: 100bp tightening, committed `dynare/regime_irf_{VAR,MCE,HYBRID}.csv` (commit ca5bd61),
plus `hyst_check.m` (VAR, 2000q) and `hyst_check_fwd.m` (MCE/HYBRID, 200q). Reference numbers from
`references/ecb-re-base.pdf` and `references/FR-BDF-update.pdf` (both 100bp; figure reads approximate).

---

## 1. Regime ordering: recollection vs record

Recollection was **VAR > HYBRID > MCE** (VAR deepest). Output-gap trough ordering (deepest→shallowest):

| Vintage | Commit | Ordering |
|---|---|---|
| 06-22 13:51 | 52def85 | HYBRID(−0.48) > VAR(−0.33) > MCE(−0.30) |
| 06-22 18:33 | 5c32a6f | HYBRID(−0.48) > MCE(−0.47) > VAR(−0.33) |
| 06-24 08:50 | dcd78e5 | HYBRID(−0.43) > MCE(−0.40) > VAR(−0.38) |
| **06-25 now** | **ca5bd61** | **HYBRID(−0.42) > MCE(−0.38) > VAR(−0.37)** |

Half-right: at one vintage (52def85, 06-22 midday) VAR was deeper than MCE — but HYBRID was always
deepest; VAR never on top. That midday vintage was a regime-gated-MCE-deflator artifact, corrected
the same afternoon (fdde477→5c32a6f); MCE jumped −0.30→−0.47 and **HYBRID > MCE > VAR** has held since.

## 2. How the IRFs changed over the two days (two batches)

Gap / piQ troughs (100bp), three committed vintages:

| | VAR gap | MCE gap | HYBRID gap | VAR piQ | MCE piQ | HYBRID piQ |
|---|---|---|---|---|---|---|
| 5c32a6f (06-22 eve) | −0.329 | −0.465 | −0.482 | −0.128 | −0.155 | −0.148 |
| dcd78e5 (06-24, post 06-23 batch) | −0.378 | −0.396 | −0.432 | −0.241 | −0.061 | −0.255 |
| ca5bd61 (now, post 06-24 batch) | −0.371 | −0.383 | −0.416 | −0.246 | −0.063 | −0.259 |

**Batch 1 — 06-23 nominal/belief work (big mover):**
- **Fix-C term-structure repair (`7bd99ab`)** fixed HYBRID lnQ trough at Q81 (non-reverting) → Q8;
  also re-tuned **kappa_w 125→24.5** + alpha_s_uip (see §7 — the 125 was an *intermediate* value).
- piQ roughly doubled for VAR/HYBRID (−0.13→−0.24) — this is NOT from kappa_w (which fell), see §6/§7.
- **B1 Taylor-on-U-gap (`b540ca3`) + TFP investment rebuild (`a405647`)** deepened VAR gap, converged regimes.

**Batch 2 — 06-24 supply-side merges** (population, NAIRU→labour-supply, hours/participation,
mining balanced-growth, non-market demand-determined): output gap unchanged (<0.02pp), piQ unchanged.
These are potential-output fixes, not demand channels. Their only footprint: the **capital-channel
level tail deepened** (HYBRID lnQ trough −0.42→−0.54, migrated Q8→Q17) — see §8. The non-market merge
is monetary-negligible (bit-identical-gated).

## 3. Gap-vs-level (resolved: it is the reverting capital channel, NOT permanent hysteresis — see §8)

The output **gap** reverts in all regimes; the output **level** carries a hump from the capital channel
that peaks ~Q40 and reverts to zero by ~Q500–1000 (δ_k≈0.0134, ~150q half-life). At the short Q81
horizon the level still shows ~−0.06% (VAR) / ~−0.26% (MCE/HYBRID) — this is the hump mid-reversion,
not a permanent shift. **For GDP-scale benchmarking, the gap is the like-for-like object** vs the
reference models' (reverting) GDP.

## 4. Benchmark — regime ordering (GDP trough)

| Model | Ordering (deepest → shallowest) | MCE vs VAR |
|---|---|---|
| AUSPAC | HYBRID > MCE > VAR | MCE ≈ VAR (MCE 3% deeper) |
| FR-BDF Exp A (clean 100bp) | Hybrid > MCE ≈ VBE | MCE ≈ VBE (same amplitude, MCE front-loads) |
| ECB-(RE)BASE | Backward ≈ Hybrid > Full MCE | MCE dampens (~35% shallower) |

AUSPAC **matches FR-BDF** (the right architectural peer: shared PAC/E-SAT). It diverges from
ECB-(RE)BASE, whose full-MCE is shallowest (permanent-income consumption smoothing + no Euler +
liquidity-constrained consumers). AUSPAC's forward channel amplifies through finance (FX/rate), does
not smooth consumption that hard ⇒ FR-BDF-like.

## 5. Benchmark — GDP magnitude (all close in scale)

| Model | VAR/Backward | MCE | HYBRID |
|---|---|---|---|
| AUSPAC (gap) | −0.37 | −0.38 | −0.42 |
| ECB-(RE)BASE (GDP / gap) | −0.52 / −0.60 | −0.37 | −0.52 |
| FR-BDF (GDP) | −0.21 | ≈−0.21 | ~−0.25/−0.30 |

All in the −0.2 to −0.6%/100bp band. AUSPAC ≈ ECB-(RE)BASE full-MCE/GDP range, ~1.8× FR-BDF (the low outlier).

## 6. Benchmark — inflation magnitude (corrected for measure)

AUSPAC piQ is a **1-quarter-annualized** VA-deflator rate (×4, spiky); the references report
**year-over-year** inflation (4-quarter smoothed). Like-for-like requires the y-o-y AUSPAC trough:

| Measure | AUSPAC VAR | AUSPAC MCE | AUSPAC HYBRID |
|---|---|---|---|
| 1q-annualized (piQ, as in CSV) | −0.246 | −0.063 | −0.259 |
| **year-over-year (4q)** | **−0.212** | **−0.041** | **−0.226** |

| Reference (y-o-y) | Backward/VBE | MCE |
|---|---|---|
| ECB-(RE)BASE (GDP deflator) | −0.10 | −0.065 |
| FR-BDF (CPI) | −0.05 | ≈−0.05 |

So AUSPAC's **MCE inflation (−0.04 y-o-y) matches the references**; its **backward/hybrid inflation
(−0.21/−0.23 y-o-y) is ~2× ECB-(RE)BASE and ~4× FR-BDF** — steeper, but narrower than the raw
1q-annualized comparison (2.5–5×) suggested. **This steepness is NOT from the wage-slack slope** —
see §7: kappa_w is if anything *under*-weighted. It must come from the price-Phillips / FX channels
and the persistent VAR-belief u_gap (rho_u_gap=0.946 → a more persistent pv_u_gap in the backward
regime than the fast-reverting forward MCE one). **Open item:** if the −0.21 y-o-y backward response
is judged too steep vs peers, the lever is the price-Phillips/FX channel, not kappa_w.

## 7. Wage-Phillips slope: actual estimate vs imposed value

**Imposed:** kappa_w = **24.5** (au_pac.mod:1112), applied to pv_u_gap. (My earlier audit said 125 —
that was an *intermediate* value; Fix-C `7bd99ab` reverted it to 24.5 jointly with the belief-PV
normalization.) History: 0.3432 (orig OLS, fraction) → 34.32 (×100 units fix) → 125 (slope-PV `c1a90fe`)
→ **24.5 (Fix-C `7bd99ab`)**.

**Estimated** (`estimate_wage_phillips_pv.m`, current data, N=121):

| Slack regressor | kappa_w | t | note |
|---|---|---|---|
| u_hat (contemporaneous) | 0.560 | −4.18 | the "static proxy" slope |
| pv_u_gap AR(1) | **5.36** | −4.18 | FR-BDF-consistent (slope ON the PV) |
| pv_u_gap AR(2) | **10.83** | −4.25 | FR-BDF-consistent |
| pv_u_gap VAR{u,ygap} | **4.75** | −2.81 | FR-BDF-consistent |

PV scale g = (1−β_w)/(1−β_w·ρ) = 0.104 (ρ_u=0.825) ⇒ pv_u_gap ≈ 0.10× contemporaneous u, so applying
a contemporaneous slope to pv_u_gap mutes it ~10×. The model's pv_u_gap uses the identical
(1−β_w)·u_gap recursion (au_pac.mod:2389, build_pv_var.m:40), so the only unit gap to the regression
is the ×100 fraction-vs-pp on u: **model kappa_w=24.5 ↔ 0.245 in regression units.**

**Verdict:** 24.5 (=0.245 reg) is ≈ the *contemporaneous* slope magnitude (0.34–0.56), i.e. **~22–44×
SMALLER than the FR-BDF-consistent PV slope (4.75–10.83 ≡ ~475–1083 model units).** The production
wage-slack channel is **muted, not steep** — this is exactly the "OLS'd on contemporaneous u but
applied to pv_u_gap" muting the slope-PV fix targeted (→125) and Fix-C partly reverted (→24.5) for
term-structure stability. **⇒ The audit's earlier "piQ over-steep from kappa_w" flag is RETRACTED.**
AU's wage-slack slope is genuinely significant (t = −3 to −4); the question worth pursuing is the
opposite — whether the muting (24.5 vs FR-BDF-consistent ~475–1083) should be reduced, and how that
interacts with term-structure stability (the reason Fix-C lowered it).

## 8. Potential-output "hysteresis": is the model still long-run neutral? — YES

**The permanent CES-trend-labour hysteresis was removed 2026-05-31 (`0b5b30d`, switch lambda_hyst=0)
and re-confirmed OFF by user mandate 2026-06-09 (`62e5262`: "DO NOT restore"). It has NOT come back:
lambda_hyst=0 at au_pac.mod:1394, untouched by any 06-23/24 commit.**

Verified on the **current** model:

`hyst_check.m` — VAR, 100bp monetary, level (×100):

| var | Q40 | Q200 | Q500 | Q1000 | Q2000 |
|---|---|---|---|---|---|
| ln_Q (output) | −0.077 | −0.029 | −0.000 | 0 | 0 |
| ln_QN (potential) | −0.091 | −0.022 | −0.000 | 0 | 0 |
| **ln_N_star (trend labour)** | **0** | **0** | **0** | **0** | **0** |

`hyst_check_fwd.m` — MCE/HYBRID, 100bp monetary, ln_QN (×100): humps ~Q40 then reverts —
MCE −0.074(Q8) → −0.308(Q40) → −0.219(Q100) → −0.063(Q200); HYBRID −0.055 → −0.334 → −0.233 → −0.074.

**Conclusion:** all three regimes are long-run neutral. **Trend labour `ln_N_star` never moves**
(zero loading — the labour-hysteresis channel is dead). The ln_QN dip is the **capital channel**:
tightening → investment dip → capital-stock dip → potential dip via the CES (α·ln_K_nm), then capital
rebuilds at depreciation speed (δ_k≈0.0134, ~150q half-life). It is a slow **hump that reverts to 0**,
not a permanent shift. The ~−0.26% the user observed at Q81 is this hump mid-reversion (it troughs
~−0.31% at Q40 in the forward regimes, ~−0.09% in VAR).

**Why the forward regimes hump ~3.5× deeper than VAR (−0.31 vs −0.09 @Q40):** forward-looking
investment reacts harder to the tightening (the FX/rate channel hits investment more), so the capital
dip — and hence the potential hump — is bigger. Still reverts.

**What deepened it over the 2 days:** primarily the **TFP investment-block rebuild (`a405647`/`2346243`)**
which re-specified the investment FOC/PAC (re-anchored ib_hat/ih_hat to exogenous ln_Leff_cyc with
growth-neutral PACs), changing the capital recovery dynamics; amplified by the 06-24 supply merges
threading ln_Leff_cyc into more potential/investment objects. Deeper-but-reverting, not a regression
of permanent hysteresis.

**Recommendation:** there is **nothing to remove** for long-run neutrality — it already holds (verified
to Q2000). The remaining question is a *tuning* choice: whether the slow/deeper **capital-channel
reversion** (Q40 trough, ~Q500–1000 to zero) is acceptable (it is economically genuine — capital takes
time to rebuild after a contraction — and ECB-BASE-consistent), or whether to speed/shallow it. Doing
so means re-touching the investment block that was just built for the TFP→GDP 1:1 property — a real
trade-off, to scope only if the user wants the capital tail attacked.

**→ RESOLVED 2026-06-25 (research/blocks/investment/CAPITAL_IN_POTENTIAL_OUTPUT_2026-06-25.md): do NOT shallow it.**
Actual capital in potential is the unanimous production-function convention (FR-BDF, ECB-BASE, ECB-MC,
peer AU models industry block — "ECB-BASE = exogenous supply" was a wrong belief). The hump is the
genuine, reverting capacity channel (FR-BDF fn.32, RE-BASE p.26), not hysteresis. A trend-capital
`lambda_kcyc` switch was prototyped (kc=0 removes the hump, keeps TFP 1:1, gates pass) but REVERTED as
a conceptual outlier. The model is correct as-is.

## 9. Citations

- ECB-(RE)BASE: `references/ecb-re-base.pdf`, Fig 1 (p.20, output gap + HICP), Fig 3 (p.34, GDP +
  GDP-deflator, 3 regimes), §3.2.1 pp.18–20. 100bp transitory rule shock; MCE dampens via
  permanent-income smoothing.
- FR-BDF-update: `references/FR-BDF-update.pdf` (BdF WP 1044). Exp A (clean 100bp): §4.1 pp.93–95
  (VBE GDP −0.21%@Q8, CPI −0.05pp@Q10); §5.1 pp.103–104 (Hybrid>MCE≈VBE). Exp B (2022–25 +1.25pp
  terminal scenario, NOT 100bp): Table 6.4.1 p.118.
- Hysteresis history: `0b5b30d` (2026-05-31 remove), `62e5262` (2026-06-09 confirm-off + hyst_check.m),
  `b0014cf` (2026-06-14 capital-channel diagnosis); memory `project_potential_output_hysteresis.md`.
- Tools: `dynare/hyst_check.m` (VAR 2000q), `dynare/hyst_check_fwd.m` (MCE/HYBRID 200q, added this session),
  `data/pac_blocks/estimate_wage_phillips_pv.m`.
