# FINDINGS P61 — STEP 5 under R3 (dwelling host speeds and legs): ✅ LANDED on pass 2, after a T5 restatement

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P61): 7132b81aad4b… | repo-head: d1e7a1f3 | written: 2026-08-24, before P62 launched -->

Rule `DECISION_RULE_P61.md` (+ §4 amendment written between the passes); evidence `p61_step/`
(pass 1 under `pass1/`; twin object 139/82/53/48/276; `p61_code.patch` cumulative).

## §1 SCORED
| | outcome |
|---|---|
| P61-A | ✅ every chain wall on pass 2; `DWELLING BLOCK: PORTED` (`b0_ih` 0.5397, `b1_ih` 0.291, `b3_ih` on `diff(AU_Y_GAP)`, `kappa_ih_pop` on `diff(AU_POP_L)`, `au_ih_dy` retired) |
| P61-B | ✅ PF PHASE-2 3.872e-14 |
| P61-C | `DEFECT 19` (unchanged in count): **two PINNED dwelling DEFECTs RETIRED** — `eps_wdr`/IH (+0.12 → −0.057, cert −0.017) and `eps_tot_perm`/IH (+0.16 → −0.045, cert −0.017 class) — and two appeared: `eps_s`/IH (−1.62 @Q9 → **+0.63 @Q31**, cert −1.17 @Q4) and `eps_pibar_au`/IH (−0.048 → +0.016). `eps_c`/C and `eps_ustar`/u_gap moved to INSIDE. |
| P61-D | ✅ dims 139 (+1), params 276 (+2) |

**Pass 1 K1** on PARITY 2 T5a/T5b: both walls encoded the dwelling host's OLD GDP-growth leg
(`au_ih_dy`, now retired) — the T4/T6 class. Restated to the object the block imposes,
`au_ih_ygap_sr·(dlogY(1) − dY*(1))` (the population leg is zero on a ToT shock), same 1e-9 wall;
pass 2 reads `ALL WALLS PASS`.

## §2 THE HOUSING DEFECT SET ROTATED — and it names a portable object
With production's speeds, the twin's dwelling response on the FX and anchor shocks now goes the
*wrong* way (an appreciation RAISES `AU_IH`) while the world-demand and ToT ones come right. The
mechanism production has and the twin lacks is the **house-price / IH-deflator legs** `a_ih_ph`
(0.0434) and `a_ih_pnew` (0.1736) in the target and `c_eg` (0.5481) in the host (`UP-housing`
"ex PD-3"): an appreciation lowers house prices and the relative price of new dwellings in
production, and that is what makes IH fall. The twin's bridge carries no house-price series — but
ABS does; §1.-140(1) makes this a PORT item (a companion state), not a permanent difference.
Recorded as the housing row's remaining object, to be scheduled after the R3 §5 order.
