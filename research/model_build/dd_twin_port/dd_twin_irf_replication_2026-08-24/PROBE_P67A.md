# PROBE P67A — the `eps_pibar_au` cluster: **R4's attribution is FALSIFIED, and the true lever is in a different block**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: (P66 tree) | repo-head: 764c55ae | written: 2026-08-24, BEFORE any P67 work -->

**PRE-REGISTERED PURPOSE** (R4 §3): *"measurement 1 is an ATTRIBUTION, not yet a measurement.
Inject the anchor anticipation into the PRICE companion alone and read the `eps_pibar_au` cluster.
If the nine move, P67 is the lever measurement 1 claims; if they do not, the attribution is wrong
and the order is re-derived from what the probe shows."*

**RESULT: the attribution is WRONG, and it was settled by READING THE COMPILED MODEL — no run
was needed, and none was spent.** The probe's cheapest leg turned out to be decisive.

## §1 THE PREMISE IS FALSE — `b_pibar_au` DOES NOT EXIST

§1.-149 attributed the `eps_pibar_au` DEFECTs to *"the belief companions' ANTICIPATION of the
target (`b_pibar_au` in every `pv_*`/`h_pac_*`)"*, and R4 measurement 1 inherited it.
**`git grep -c b_pibar_au dynare/au_pac.mod` = 0.** The belief VAR (`:1917–1921`) carries
`b_yhat_nm, b_q_m_gap, b_yhat_nmk_gap, b_yhat_dw_gap, b_i_gap, b_i_gap_lag, b_pi_au_gap, b_u_gap,
b_yhat_us, b_g_gap, b_s_gap` — **no anchor state**.

⭑ **THIS IS THE THIRD FALSE PREMISE OF THIS CLASS IN ONE SESSION** — ledger C-3 (`pibar_au`
asserted exogenous when it is endogenous, §1.-142(4)), P65's `pv_i_uip`-as-the-long-rate, and now
this. Each was a **model-state claim embedded in a ruling or a rule**, and each survived because
nothing checked it against the compiled model. That is CLAUDE.md's own doctrine — *the register
is authoritative for verdicts, never for values or model state* — failing in the same place three
times.

## §2 AND THE ANCHOR'S ONLY BELIEF ENTRY IS NEGLIGIBLE

`pibar_au` reaches the belief block through exactly one law, `b_pi_au_gap` (`:2103`):
`alpha_pc_belief*(piQ(-1) − pibar_au(-1)) + beta_pc_m_belief*(pi_m(-1) − pibar_au(-1))`.
**`alpha_pc_belief` = −0.0002** (compiled). On a +1pp anchor step that contributes ≈ −2e-4 to the
belief inflation gap. **The belief block cannot produce a +0.573 % GDP response from that**, so
P67 is not the lever for these nine DEFECTs and R4 §3's ordering argument does not hold.

## §3 THE TRUE MECHANISM, READ OFF THE EQUATIONS

The certified cluster is dominated by ONE leg: **`eps_pibar_au / business_investment_pct`, cert
`+5.122 % @Q13`** against the twin's `−0.048`. Everything else follows it — GDP `+0.573`,
unemployment through Okun, the policy rate through the Taylor inputs.

Production's Jorgenson REAL user cost (`au_pac.mod:2772–2774`):

```
uc_k = (wacc − pibar_au) + 100*delta_k − (1 − delta_k)*cg_k + chi_rpk*(uc_k_ss/100)*rp_k + alpha_CIT*tau_CIT_gap
uc_k_gap = uc_k − uc_k_ss        (:2783)      rKB_hat = uc_k_gap/100   (:2149)
```

**The FISHER TERM deducts the inflation anchor ONE-FOR-ONE.** A +1pp anchor step cuts the real
user cost by 1pp, `rKB_hat` falls, and non-mining business investment booms. The twin's
counterpart (`financial.mod:166`) is
`AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1) + res_AU_RKB_GAP`
— **no anchor term of any kind**, so a +1pp anchor step moves the twin's user cost by exactly
zero. This is P62's disclosed D2 debt (*"the user-cost channel stays weak … the financial row's
object"*) with the specific missing term now NAMED.

## §4 THE RE-DERIVED ORDER, AND WHAT REPLACES P67A's PLANNED INJECTION

1. **The nine `eps_pibar_au` DEFECTs are the FINANCIAL block's object, not belief's** — one
   missing Fisher term in the twin's user cost. That is **P67B**, below, and it is a one-line port.
2. **P67 (belief) keeps its own grounds and loses this one.** Its remaining objects are real and
   unchanged: the `UP-belief` tier-3 row, the perceived/realized wedge, and — added at P65 — the
   FX block's `alpha_s_uip` leg on `pv_i_uip`. It is **no longer the largest single lever**, so it
   moves BEHIND the cheap financial fix.
3. **R4 §3's order is amended:** `P67B (Fisher user cost) → P68 supply → P67 belief → P69 housing
   → P70 consumption-remainder`. P67B first because it is one line and owns nine DEFECTs.

## §5 P67B — PRE-REGISTERED

**The object.** `AU_RKB_GAP` gains production's Fisher term. Production deducts `pibar_au` from a
LEVEL user cost and then takes a gap against `uc_k_ss`, so in gap terms the contribution is
`−(pibar_au − pi_ss_au)`. Both sides are `%/q`, so the map is **1:1 with no unit bridge**:

```
AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1)
           − au_rkb_fisher*(AU_PIBAR − au_pi_ss) + res_AU_RKB_GAP
```
`au_rkb_fisher = 1` (production's coefficient on `pibar_au` is exactly 1, read from the equation,
not fitted) and `au_pi_ss` = `pi_ss_au` = 0.625, READ from `model_object.json`, never typed.

**Predictions.** P67B-A chain + PF walls PASS. P67B-B the `eps_pibar_au` business-investment leg
moves from `−0.048` toward the certified `+5.122` — **direction predicted, magnitude NOT**: the
twin's `AU_KB` is TOTAL business capital and its investment host is P62's, so a full match is not
expected. P67B-C GDP, unemployment and the policy legs on that shock follow business investment's
sign. P67B-D `financial` and `ib_nm` counts fall; **DEFECT falls from 28**, count not predicted.
⚠ **What would FALSIFY it:** if the cluster does not move, the Fisher term is not the mechanism
and §3's reading is wrong — recorded as such, not re-explained.

**Kill clauses (R3 §2): K1, K2, K4, K6.**


---

# P67B SCORED — the mechanism is CONFIRMED and the magnitude is NOT

Run on the P66 tree; twin `d62d3438fb25`; evidence `p67b_step/`.

| | prediction | outcome |
|---|---|---|
| P67B-A | chain + PF walls PASS | ✅ (T7 carried from P66, ruled at §1.-157) |
| P67B-B | the IB leg moves toward cert, direction only | ✅✅ **and better than predicted on phase** |
| P67B-C | GDP, unemployment, policy follow IB's sign | ⛔ **FALSE — they did not** |
| P67B-D | `financial`/`ib_nm` fall; DEFECT falls from 28 | ⚠ partly: DEFECT **28 → 27**, but `ib_nm` **9 → 10** and `financial` unchanged at 8 |

**P67B-B, the headline.** `eps_pibar_au / business_investment_pct`:
**cert `+5.122021 @Q13` vs twin `−0.048` → `+0.184294 @Q13`.** The sign is FIXED and
**`dq = +0` — the peak quarter is EXACT, Q13 against Q13.** A one-line Fisher term recovering
production's peak quarter dead-on is not a coincidence; §3's reading of the mechanism is right.
The leg leaves the DEFECT list (→ `ATTRIBUTED(unported:ib_nm)`).

**And the magnitude is 28× short (ln-ratio −3.325), which is why P67B-C failed.** At the twin's
+0.18 the leg contributes almost nothing to GDP, so GDP stays at `−0.033` against `+0.573` and
unemployment and the policy legs stay DEFECT with it. **P67B-C is recorded FALSE, not
re-explained.** The residual is `ib_nm`'s and the financial row's: production's `uc_k` is a full
Jorgenson WACC — corporate spreads, the smoothed capital-gains term `cg_k`, `rp_k`, `alpha_CIT` —
and `rKB_hat` is a BELIEF-COMPANION PV of it, where the twin now has a real 10y gap plus this one
Fisher term. `ib_nm` rising 9 → 10 is that debt becoming visible, not a regression.

**What this settles for the order.** The Fisher term was worth doing — one line, sign and phase
recovered on the cluster's dominant leg — but it does NOT retire the nine. The remaining
`eps_pibar_au` gap is a MAGNITUDE gap in the user-cost channel, and it is now sharply localised:
production's WACC composition (financial) and `rKB_hat` as a belief PV (P67). **P67 regains part
of the claim P67A took from it** — not through a `b_pibar_au` state, which does not exist, but as
the PV wrapper around the user cost. Recorded so the next order re-derivation starts from the
measurement rather than from §1.-149's prose.
