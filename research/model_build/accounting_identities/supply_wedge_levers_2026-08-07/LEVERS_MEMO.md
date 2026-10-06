<!-- model-sha1: 766091eebe5bb1abbe35fa9acf1b5eb5f276600e | repo-head: d265103d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-07 -->

# The two remaining supply-family-wedge levers, measured — both fail to pay

**Context.** Register §1.-18 fifth-pass addendum: after Package A (`d265103d`) and the
doors rejection, the residual supply-family wedge (eps_pcom / eps_s / eps_cn / eps_m_ne,
the re-exposed doorless export supply content) has **no inventory-door remedy on either
side**. The named remaining levers — all principal's rulings — were (1) re-opening
kappa_mqc-class absorption strength, (2) the §1.-5 sd_gap remedy menu, (3)
acceptance-and-documentation. This pass **measures (1) and (2)** so the ruling is made on
numbers. Nothing is adopted; the tree carries only this folder. Census:
`census_supply_wedge_levers.m` → `CENSUS_SUPPLY_WEDGE_LEVERS.txt` (one compile, REGIME=0;
baseline arm asserted == the tracked `wedge_ec_attribution_report.txt` summary, parsed at
runtime, PASSED exactly: p4+ 2.1710 / non-EC 0.2158).

## Lever 1 — kappa_mqc-class absorption strength: MEASURED ~DEAD

The live class members are `chi_ivmcap` (Stage O-CAP capacity absorber) and `chi_ivm`
(gap-keyed sibling), both at the I-O-tied point 1.0 (absorb exactly the mining domestic
share). Strength >1 = over-absorption: the falsifiable-expenditure-claim discipline that
carried O-CAP past the `sup_rec_E` prohibition no longer holds there. Ray, re-solved per
arm (`resol`), both tracked metrics recomputed with the tracked scripts' own arithmetic:

| arm | p4+ total | vs base | non-EC res | vs base | det |
|---|---|---|---|---|---|
| BASELINE (I-O-tied) | 2.1710 | — | 0.2158 | — | OK |
| cap 1.25 | 2.1625 | −0.4% | 0.2088 | −3.2% | OK |
| **cap 1.50** | 2.1545 | −0.8% | **0.2079** | **−3.6%** | OK |
| cap 2.00 | 2.1443 | −1.2% | 0.2288 | **+6.0%** | OK |
| cap 3.00 | 2.1707 | −0.0% | 0.3324 | **+54.1%** | OK |
| gap 1.50 (chi_ivm) | 2.1710 | −0.0% | 0.2157 | −0.0% | OK |
| joint 1.50/1.50 | 2.1545 | −0.8% | 0.2083 | −3.5% | OK |

Three facts kill the lever:

1. **The best point buys 0.008pp** (non-EC 0.2158→0.2079 at cap 1.50) — and the gain is
   confined to eps_pcom (−7.4%) and eps_cn (−7.4%). **eps_s and eps_m_ne — half the
   supply-family four — do not move at any strength** (eps_s 0.1017 and its non-EC 0.0239
   are bit-flat across the whole ray): their wedge is not reachable from the mining
   capacity margin at all, confirming the DOORS_REJECTION reading.
2. **The honest cost scales faster than the gain**: eps_ib_m p4+ +7.5% / +15.1% / +30.1% /
   +60.3% along the ray — the capex shock booking domestic absorption of capacity it did
   not build. By cap 2.00 the non-EC total is WORSE than baseline; by 3.00 it is +54%.
   The curve inverts exactly where the I-O discipline is left behind.
3. **The gap-keyed member (`chi_ivm`) is inert on the metric** (−0.0%): the q_m_gap term's
   absorption is already saturated at the I-O share; strength there moves nothing.

**Verdict offered: do not re-open.** −3.6% of the non-EC residual is not worth breaking
the one discipline (I-O-tied, falsifiable) that distinguishes O-CAP from the prohibited
`sup_rec_E`-class metric-zeroing, plus a +15% eps_ib_m cost and an adoption battery.

## Lever 2 — the §1.-5 menu: THE PREMISE IS STALE

theta_E enters exactly one equation (`ln_Q_E`, :3017; report-only per :1312, Check-E
enforced), so the theta_E counterfactual is EXACT by re-filtering the simulated sd_gap
innovation — asserted (refilter at theta_E0 reproduces the simulated path < 1e-10).
Harness = `sd_gap_decomp.m`'s own stream (rng(12345), H=6000, burn=1000).

| theta_E | std(sd_gap) | ACF1 | ×ABS-std | std(yhat_E) |
|---|---|---|---|---|
| **0.10 (live)** | **0.2822** | 0.969 | **0.55** | 3.8196 |
| 0.20 | 0.2009 | 0.944 | 0.39 | 3.7232 |
| 0.50 | 0.1139 | 0.848 | 0.22 | 3.6549 |
| 1.00 | 0.0722 | 0.606 | 0.14 | 3.6345 |

- **The §1.-5 diagnosis (std 2.0692 = 4.02× the ABS comparator, 2026-08-03) no longer
  describes the model.** The Stages A–O cascade took it 2.0692→0.3350 by 2026-08-05
  (documented pin history in `sd_gap_decomp.m`), and at the Package A vintage it is
  **0.2822pp = 0.55× the ABS published-SD comparator (0.5151)** — the model's reconciled
  discrepancy is now SMALLER than the accounts'. std(yhat_E)/std(yhat_au) = 3.82/3.62 =
  1.05 (was 1.61). The menu's motivating defect — "too volatile" — is gone on the level
  margin.
- **What remains mismatched is persistence only**: model ACF1 0.969 vs the data's white
  −0.009. Raising theta_E buys ACF (0.606 at θ=1) but pushes the level further BELOW the
  data (0.14×). The innovation std(dD)=0.0722 is now well UNDER the data's 0.5151 — the
  2026-08-03 "aggregation-wedge, innovation already too big" finding has inverted.
- **PEER-B ⅔E+⅓P** (menu iii) is a pure reporting rescale: headline−ln_Q = (2/3)·sd_gap at
  any theta_E, ACF unchanged. Nothing left for it to fix.

**Verdict offered: menu item (iv) — accept and re-document.** The documentation is now
the defect: §1.-5's numbers, and the .mod comments' framing, describe a 7× larger object
than the model produces. (i) raise-theta_E is no longer supported by the yardstick that
motivated it; (ii) demand-feeding mining/ag collides with closed rulings and now lacks a
level-side motivation; (iii) is redundant.

## Consequence

All three named levers are now measured: absorption strength ~dead (this memo),
inventory doors dead on both sides (DOORS_REJECTION.md), the §1.-5 menu's premise stale.
**The disclosed theta_dem reconciliation is the remaining honest description of the
supply-family wedge**, and acceptance-and-documentation is the option the measurements
support. The ruling stays the principal's; adoption of ANY arm above owes the full §3
battery + repin, none of which is triggered by this measurement-only pass.
