# PRE-REGISTRATION — RULING 2: THE DEMAND→POTENTIAL LEVEL CLOSURE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | written: 2026-08-31, BEFORE the R2 edit; sizing to be confirmed against the post-BGP2 park measurement before the edit lands -->

**The principal's rulings:** (i) the decision-memo package (*"ok, implement as you recommend"*) —
option B of §1.-103, implemented on the SUPPLY side; (ii) *"implement what you recommend. the
idea is that we have a production model that has a balanced growth path … growth in potential is
the same as growth in value-added is the same as the growth in expenditure"* — a permanently
parked demand gap is precisely a permanent potential-vs-expenditure LEVEL wedge, so the closure
is the ruling's own requirement applied to the post-shock long run.

## THE DESIGN — production's own pattern, one new leg

The twin's (= production's) specification cannot close a demand-gap LEVEL: the accelerator is
differenced, the capital anchor is labour-only, `theta_dem = 0` compiled and LOCKED (§1.-220 /
Check A — NOT touched here). The closure is added where the economics puts it: **a level
demand-gap leg in the business-investment growth host** —

    + au_binv_ylev * (AU_YHAT_NM_DEM(-1) / au_w_qn_nm)

A LEVEL term in a GROWTH equation is integral control: capex growth stays elevated while the
gap is open, capital accumulates, potential rises until the gap is CLOSED — exact asymptotic
closure, not partial. ⭑ **The pattern is production's own**: the employment host carries exactly
this shape — `(yhat_nm_dem/w_qn_nm)*b5_n` in `diff(ln_n_level_nm)` (`au_pac.mod:2257`) — so the
deviation is "give investment the level leg employment already has", not a new invention.
`theta_dem` stays locked: it erases demand by fiat on the ACCUMULATOR and would absorb
accounting drift; this leg builds capacity through the capital stock and cannot mask either.

## SIZING — calibrated, disclosed (unidentified; the coefficient policy's calibration clause)

Half-life target **30–80 quarters** (a business-cycle-plus closure; fast enough that a permanent
shock's gap is gone within a policy horizon, slow enough not to fight the estimated short-run
dynamics). Decay arithmetic: λ ≈ ε_K·c in sector-gap units (ε_K ≈ CES capital elasticity ~0.3,
pass-through measured 0.713 at W3d8), so **c = au_binv_ylev = 0.05 ⇒ λ ≈ 0.015/q ⇒ t½ ≈ 46 q**.
⚠ The arithmetic is coarse (stock adjustment delay lengthens, demand feedback lengthens): the
REALIZED half-life is measured from the W3 park trajectory after the battery, and ONE resize
iteration is licensed if it lands outside 30–80 q. A second miss is a kill.

## PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| P1 | the W3 permanent-shock park DECAYS: `AU_YHAT_NM_DEM` deviation ratio Q190/Q50 **< 1** (post-BGP2 baseline has it ≈ 1.28 growing), realized half-life 30–80 q | outside after ONE resize ⇒ kill, revert, back to the principal |
| P2 | T7's no-shock mean gap **shrinks by at least a third** (from ≈ −0.077; full wall pass NOT promised — the baseline gap is also launch disequilibrium, res_decay = 1.0 unruled) | grew ⇒ revert |
| P3 | coherence probe: \|g(sector VA) − g(sector POTL)\| **shrinks** (the closure ties them by construction) | grew ⇒ investigate before shipping |
| P4 | deviation legs: verdict changes EXPECTED (permanent-shock Q200 levels move toward reversion); **every sign flip individually adjudicated**; `TOTALGAP`/`INSIDE` **must not leave pin** | either ratchet regresses ⇒ **REVERT** (G7: no re-pin) |
| P5 | monetary/transitory legs ≈ unchanged (a level leg × a gap that reverts in those experiments is second-order) | Tier-1 wall breaks ⇒ revert |

**Controls:** C1 inertness — `au_binv_ylev = 0` reproduces the pre-R2 park ratio (> 1, the
detector fires on the OLD behaviour); C2 the shipped value is read back off the compiled joint;
C3 Check A still GREEN (`theta_dem` untouched — the locked lever stays locked).

**G7:** nothing re-pinned. **`dynare/` READ-ONLY.**

---

# RESULTS — battery `R2` (2026-08-31): **KILLED BY ITS OWN P4 CLAUSE, REVERTED THE SAME DAY.**

The leg landed (`au_binv_ylev = 0.05/w_qn_nm = 0.0806`, param 686, pilot ALL PASS) and the
battery adjudicated:

- **P4's kill FIRED: both ratchets regressed from pin** — `TOTALGAP` 99 → 100, `INSIDE`
  12 → 11. The mechanism is legible and singular: the closure leg over-drives
  `eps_c/business_investment_pct` (+0.644 → **+0.735** against cert +0.615), pushing the leg
  out of the certificate band; its reclassification is the whole TOTALGAP rise. Two near-zero
  `eps_c`/`eps_s` govt-consumption crowding legs also flipped sign to DEFECT (±0.01–0.03).
- **The closure WORKED where it was aimed, recorded so the kill does not erase it**: two
  `eps_s` policy-rate legs flipped TOWARD the certificate (+0.18 → −0.18, DEFECT → ATTRIBUTED)
  and the `eps_tot_perm` business-investment peak moved **Q124 → Q48** — the park decaying,
  which is P1's intended physics. (P1's half-life itself is UNSCORED: the PF battery aborted
  upstream of the W3 park measurement — see the AU_PQ item below.)
- **The measured tension, for the principal**: a resize that keeps `eps_c/business_investment`
  inside its band (~0.025) provably misses the 30–80 q half-life window (t½ ≈ 92 q). The
  calibration CANNOT satisfy both. Options: (a) accept the one-leg fidelity cost and re-pin
  the two ratchets yourself (a principal act, G7 permits it); (b) the slow closure (~0.02,
  gap closes over ~25–30 years); (c) the capital-anchor variant (a demand term in `AU_Q_GAP`
  instead of the host — gentler short-run, partial-not-exact closure). **Reverted per the
  stopping rule; not re-landed without a ruling.** Revert markers left at both edit sites.

**Collateral finding (independent of R2, blocks the PF battery)**: the `pf_termpe` terminal-PE
classifier fails on host `AU_PQ` — and the drift-profile diagnostic shows it is NOT a window
artefact: on the trend-OFF no-shock path the price target's drift declines monotonically
(+5.9e-3 → +3.0e-3 → −0.2e-3 → −3.1e-3 → tail −4.6e-3): **a slow unanchored disinflation
spiral in the trend-off world**, driven by the mining capacity cycle's mechanical drag (capex
growth 0 < g_km by construction when every trend is held flat) feeding slack while the adaptive
inflation anchor follows realized inflation down. The trend-OFF exhibit convention runs the
twin OFF its own BGP — a world the principal's coherence ruling makes increasingly artificial.
Proposed remedy (a ruling: it touches §1.-85/§1.-112-era pinned PF legs): derive the terminal
PE on the TREND-ON baseline, where `pf_termpe`'s own `gR = drift(AU_ELS_L)` read works by
design and real/nominal targets genuinely separate by π_ss.
