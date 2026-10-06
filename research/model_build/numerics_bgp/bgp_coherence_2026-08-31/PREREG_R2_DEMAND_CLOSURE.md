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

---

# ADDENDUM — THE AUTHORIZED RE-LAND (P2, battery `R2B`; written 2026-08-31 BEFORE the re-land edit, repo-head 19a136a6)

## THE AUTHORIZATION (quoted; the ONE sanctioned pin move)
> *"commit and push, then write a new session prompt.md where you implement your
> recommendations on the rulings (remembering the overall objectives)"*
Ruled IN — **R2 trade → option (a)**: accept the one-leg certificate-band cost of the
demand→potential closure at full strength (`au_binv_ylev = 0.05/w_qn_nm`, t½ ≈ 46 q) **and
re-pin the two ratchets to the post-closure values — a principal-authorized re-pin, executed
by the session, citing this block.** (NEW_SESSION_PROMPT.md 2026-08-31 §"THE AUTHORIZATION".)

## THE EDIT — exactly what the revert removed (both sites carry markers)
`au_binv_ylev` declared in `business_inv.mod`; host leg `+ au_binv_ylev*AU_YHAT_NM_DEM(-1)`
(after the `au_binv_ygap*diff(...)` leg, where the marker sits);
`set_param_value('au_binv_ylev', 0.05 / pprod('w_qn_nm'))` in `business_inv.m` — CALIBRATED,
disclosed, production's own b5_n pattern (`au_pac.mod:2257`). P1 (trend-ON terminal PE)
landed first, so the PF battery can score the half-life the R2 run could not.

## PREDICTIONS (scored after `R2B`; the parent prereg's P1 kill still governs)
- **R2B-1 (the land):** param 685→686, `au_binv_ylev` reads back 0.05/w_qn_nm ≈ 0.0806 off
  the compiled joint (control C2), pilot ALL PASS — all as measured at R2.
- **R2B-2 (the regression is EXACTLY the known one):** `eps_c/business_investment_pct`
  ≈ +0.735 vs cert +0.615, leaving the band; `TOTALGAP` 99→100, `INSIDE` 12→11; plus the two
  near-zero govt-consumption sign flips (±0.01–0.03), each adjudicated individually via
  `diff_legs.py` against the pre-land snapshot. **KILL: anything BEYOND that predicted set is
  NOT covered by the authorization — stop, report, do not re-pin.**
- **R2B-3 (the favourable side reappears, recorded):** two `eps_s` policy-rate legs flipped
  toward cert (+0.18→−0.18, DEFECT→ATTRIBUTED at R2); `eps_tot_perm` capex peak ≈ Q48
  (was Q124).
- **R2B-4 (the half-life, unscored at R2):** W3's `AU_YHAT_NM_DEM` deviation DECAYS —
  Q190/Q50 < 1 — with realized t½ in **30–80 q** (ratio in [0.039, 0.297] under exponential
  decay; measured on the later segment Q100→Q190 if the two segments disagree, disclosed).
  ONE resize licensed on a miss; a second miss is a kill (the parent P1 clause).
- **R2B-5 (the ONE pin move, only after R2B-2/-4 adjudicate clean):**
  `equivalence_pin.txt` TOTALGAP → measured post-closure value, INSIDE likewise, each with a
  dated comment quoting the authorization block. Nothing else moves (G7 otherwise intact).
- **Controls:** C2 read-back (above); C3 Check A GREEN (`theta_dem` untouched); C1 (inertness)
  was shown at R2 and the revert was verified bit-identical (R2REV) — not re-run.

## R2B RUN 1: ABORTED AT THE PILOT — attributed, fixed, one retry (`R2B2`)
`pac.estimate.nls` died at "Cannot evaluate the Sum of Squared Residuals on the initial
guess" (business_inv.m:257): `au_binv_ylev` was declared in the .mod and present in the host
equation but UNINITIALIZED at estimation time — the re-land had placed its
`set_param_value` in the post-NLS port section (where the revert marker sits), not in the
pre-NLS P62 block where `au_binv_kacc`/`au_theta_kq` live. Fixed by mirroring the kacc
pattern exactly: a .mod placeholder init (`au_binv_ylev = 0.0806; // SET by business_inv.m`)
plus the authoritative `set_param_value('au_binv_ylev', 0.05/pprod('w_qn_nm'))` in the
pre-NLS block; the duplicate post-NLS set removed. (Whatever the original R2 run did at this
seam, its logs were overwritten by later batteries; the marker comment alone under-specified
the edit — recorded so the next re-land from markers checks WHERE the set must live.)

## RESULTS — battery `R2B2` (2026-08-31, 0 aborts): **KILLED AGAIN — THIS TIME BY THE HALF-LIFE CLAUSE, WITH THE SLOPE MEASURED. THE RE-PIN WAS NOT EXECUTED.**
Evidence archived: `R2B2_landed_evidence/` (legs CSV, pf_gates, coherence, pf_monetary, diff).

- **R2B-1 HELD.** Param 685→686, pilot ALL PASS, C2 read-back `au_binv_ylev` = 0.08576 =
  0.05/0.583 off the compiled joint. ⚠ DISCLOSED: the R2 RESULTS block above quotes "0.0806",
  which is 0.05/0.6203 — production's compiled `w_qn_nm` is 0.5830 (`model_facts`,
  `au_pac.mod:1525`), so 0.0806 was a prose error in the R2 record; the FORMULA is what was
  authorized and what ran, both times.
- **R2B-2 HELD — the verdict-change set is EXACTLY the predicted five** (diff_legs vs the
  pre-land snapshot; 115 value moves besides): eps_c/business_investment_pct +0.644→+0.735053
  (R2's precise value), INSIDE→ATTRIBUTED — TOTALGAP 99→100, INSIDE 12→11; the two near-zero
  govt-consumption flips (eps_c −0.0135→+0.0133; eps_s +0.0288→−0.0353, the eps_s magnitude
  a shade above the quoted ±0.01–0.03 range, same legs); and the two favourable eps_s policy
  flips. Check Z 36→38 = the two govt flips, precisely.
- **R2B-3 HELD.** eps_s/policy_rate_ann/qtr +0.18→−0.18, DEFECT→ATTRIBUTED (toward cert);
  eps_tot_perm capex peak Q124→**Q48**; bonus: pf_monetary went 8-of-8 → 7-of-8 outside band.
- **⛔ R2B-4 MISSED — THE KILL.** The W3 park does NOT decay: AU_YHAT_NM_DEM deviation
  Q50 2.477e-3 → Q190 2.937e-3, **ratio 1.186** (pre-closure 1.265; level −8.7% @Q190).
  No realized t½ exists in-window. W3d7 attribution: the potential side RESPONDS (−3.8e-4 →
  −6.4e-4, ratio 1.672 — the capital chain transmits) but at 1/6 the demand side's magnitude,
  and the demand side keeps growing (2.86e-3→3.57e-3, 1.251); the gap's flow decelerates
  (0.155) toward a plateau, not a closure. W3d8: the surviving demand leg is CONSUMPTION
  (step ratio 0.874 — barely dying); exports/imports/govt legs die (0.01–0.08).
- **⛔ P3-A (parent P3) ALSO MISSED**: the coherence probe's sector-VA wedge is **0.2714 vs
  0.2717** pre-closure — unchanged to the third decimal — and |sector VA − sector POTL|
  WIDENED 0.1032→0.1118. Investment growth (+0.589→+0.621) and sector potential
  (+0.393→+0.406) rose in LOCKSTEP: on the no-shock path AU_YHAT_NM_DEM is nearly driftless
  (production's gap is driftless by construction — the §1.-220/Check-A record), so the level
  leg adds ≈ a constant to capex growth and cannot see the VA wedge at all. Economy pair
  0.0143→0.0122 (inside its wall either way).
- **THE RESIZE LICENSE — DECLINED ON A MEASURED SLOPE, not consumed.** Trap 35 demands the
  mechanical check over prose arithmetic; the mechanical check EXISTS AND RAN — the battery
  pair c = 0 (PE1) vs c = 0.05 (R2B2) measures the marginal effect directly on both objects:
  park level −0.28e-3 @Q190 per 0.05 of c ⇒ reaching the 30–80 q window needs c ≈ 0.44
  (9× "full strength"; the band leg scales to ≈ +1.4 vs cert +0.615, and a 0.75-sized level
  coefficient would dominate a host whose estimated speeds are ~0.1); sector wedge −0.0003
  per 0.05 ⇒ c ≈ 45. No defensible calibration reaches either criterion, so a resize run
  could only confirm a slope that is already measured. **Second-miss arithmetic is therefore
  settled at measurement: KILL.**
- **R2B-5 NOT EXECUTED.** The principal's re-pin authorization was premised on the t½ ≈ 46 q
  arithmetic; the measurement refutes the premise, the kill clause the driver kept alive
  ("PREREG_R2_DEMAND_CLOSURE.md P1 still governs") fires, and no pin moves. The ratchets
  return to pin by the revert (confirmed in battery `R2C`).

**THE FINDING FOR THE PRINCIPAL** (this is Ruling-2's decision, reopened with new numbers):
the level-leg closure design works as transmission (capital chain alive, favourable policy
flips, park level reduced) but is an order of magnitude too weak as CLOSURE at any sane
strength, and it is BLIND to the sector-VA growth wedge — the actual remaining BGP violation
— because that wedge is not carried by the demand-gap level the leg reads. Options now:
(b) accept a generational closure speed at some strength with its band cost; (c) the
capital-anchor variant (untried); or treat the sector-VA wedge as BGP3/M8 territory (a VA
aggregation/trend seam, not a demand-gap phenomenon) and re-scope. The park itself remains
the §1.-103/T7 option-B/C question.
