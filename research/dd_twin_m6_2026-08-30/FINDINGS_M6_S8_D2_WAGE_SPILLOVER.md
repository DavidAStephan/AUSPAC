# FINDINGS — **D2: the mining-investment wage spillover. The twin's CPI response to a permanent terms-of-trade shock was pointing the WRONG WAY, and one absent leg was why.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 23a8a7a13680 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Pre-registration: `PREREG_M6_S8_D2_WAGE_SPILLOVER.md`, written before any edit to `dd_twin/`.
Driver: `NEW_SESSION_PROMPT.md` §3 row **D2**. Batteries `DQB1` (result) and `DQB2` (seal).

---

## §1 ⭐⭐⭐ THE HEADLINE

Production's wage Phillips curve (`au_pac.mod:2707`) carries
`kappa_spill*share_n_m*(100*(dln_ib_m − dln_k_m))` at **0.3908 × 0.02**, neither zero. The twin's
`AU_WAGE_PC` carried every other term and not this one. It is now ported.

**The measured consequence is not the 0.064 pp/q the leg is worth on history. It is a SIGN.**

| leg | certified | twin BEFORE | twin AFTER | verdict |
|---|---|---|---|---|
| `eps_tot_perm / cpi_inflation_qtr_pp` | **+0.196527 @Q1** | **−0.014700 @Q3** | **+0.012065 @Q8** | `DEFECT` → `ATTRIBUTED(unported:pQ)` |

A **permanent terms-of-trade improvement was LOWERING CPI inflation** in the twin, where production
says it raises it. The missing leg is exactly the channel by which a commodity boom reaches
consumer prices — a mining capex surge above the mining capital stock bids up aggregate wages, and
wages feed the price host. With the leg absent, the only surviving routes were disinflationary.

⭑ **CLAUDE.md's standing warning is that a wrong SIGN passes every magnitude gate.** This one had:
`|twin| = 0.0147` is a perfectly sane magnitude, the IRF reverts, the nominal block is in band, and
the leg sat as an unadjudicated `DEFECT` while nothing tested its sign against certified.

⚠ **It is a repair, not a fix.** +0.0121 is **6 %** of certified +0.196527. The remaining 94 % is
`unported:pQ`, which is where the verdict now correctly points.

---

## §2 THE EDIT

`dd_twin/blocks/wages.mod`, one term in `AU_WAGE_PC`:
```
+ au_wage_mspill*(diff(log(AU_IB_M)) - au_g_y/100 - AU_DLN_KM)
```
`au_wage_mspill = kappa_spill*share_n_m = 0.007816`, READ from `model_object.json`, never typed.

**Two unit facts, both asserted by `wages.m` rather than assumed:**

1. ⭑ **NO NET BRIDGE.** Production's `pi_w` is **percent** and its leg carries an explicit `*100` on
   a fraction bracket; the twin's LHS `diff(log(AU_W))` **is** `pi_w/100`. The two cancel exactly, so
   the coefficient is `kappa_spill*share_n_m` **unrescaled**. A `/100` here would have been 100×
   wrong and a `*100` 10 000× — the seam this repo has hit repeatedly.
2. ⭑ **THE DE-DRIFT IS REQUIRED.** Production's `dln_ib_m` has SS 0 (`:2401` puts the drift in the
   level); the twin's `diff(log(AU_IB_M))` has SS `au_g_y/100`. `mining.mod:329` already de-drifts it
   in exactly this way inside the PIM, and that is the form reused. Without it the leg would add a
   **constant +5.862e-05 to steady-state wage growth** — a growth-neutrality break.

---

## §3 ⚖ TWO AMENDMENTS MADE BEFORE THE RESULT, AND BOTH WERE NEEDED

**A1. ⛔ `pi_w` IS NOT A PAC HOST, AND THREE DOCUMENTS SAY IT IS.**
`NEW_SESSION_PROMPT.md` §3, `DEEP_PUSH_dd_twin_M6_STAGE8.md` §4 and register **§1.-211(8)** all say
*"⛔ `pi_w` **IS a PAC host** ⇒ rule 14: every new term must be `param*var`; `p1*p2*A` and `p*(A−B)`
are REJECTED"*. **Measured `[stated]`:**
* `wages.mod` contains no `pac_model` and no `pac_expectation`; its only `var_model` is
  `eqtags = ['AU_W_O']`, which does not contain `AU_WAGE_PC`.
* The **whole joint model** has exactly **one** PAC host, `pac_mining`
  (`consumption_joint.mod:1745`/`:1749`). The wage equation at `:2040` is an ordinary equation.
* `wages.mod`'s own header has said so since rule P58: *"WHY THIS BLOCK IS NOT A PAC HOST ANY MORE"*.

⇒ **WITHDRAWN in all three places.** Rule 14's own escape clause — *"Check whether the equation IS a
host"* — is what settled it, and the direct term-for-term form was taken instead of pre-multiplying.
⭑ The general lesson is the one this programme keeps re-learning: **a constraint asserted in a driver
is a claim about the code, and it is checkable.**

**A2. D2 DOES NOT CLOSE `pi_w`'s `PARTIAL`, AND BOTH DRIVERS SAID IT DOES.**
`coverage_map_pin.txt:105` — written by the very audit that created D2 — names **two** differences.
The second is production's `−kappa_w*pv_u_gap` (`kappa_w = 289.8781`) replaced by the one-lag
`au_w_slack*AU_U_GAP(-1)`, the deliberate belief-architecture row. ⇒ **`pi_w` stays `PARTIAL`;
COVERAGE stays 111.** Stated in the pre-registration as P4 so the step could not be scored against a
payoff it cannot deliver.

---

## §4 RESULTS AGAINST THE PREDICTIONS

| | prediction | outcome |
|---|---|---|
| **P1** | ≥1 of 136 legs moves | ✅ **114 of 136 changed.** The channel is live. |
| **P2** | the largest moves are on **`eps_tot_perm`** | ✅ **EXACTLY.** The **seven largest** `\|Δtwin\|` are all `eps_tot_perm`, and the aggregate improvement is **−0.0319 of a total −0.0315** — i.e. every other shock nets to ~zero. |
| **P3** | small: 0.064 pp/q on history; no `INSIDE → DEFECT`; no gate wall | ✅ on magnitude (report measures **0.0643 pp/q**) and on verdicts — **the only verdict transition in 136 legs is `DEFECT → ATTRIBUTED`**, and `PILOT GATE: ALL PASS`. ⛔ **its "no `dq` move > ~1 quarter" sub-clause is KILLED — see §5.** |
| **P4** | COVERAGE stays 111, `pi_w` stays `PARTIAL`, UNADJUDICATED stays 150 | ✅ all three. |
| **P5** | `param` 662 **→ 664** | ⛔ **KILLED: 663.** See §5. |

**Ratchets and guards** — `TOTALGAP` **99, AT pin (twelfth consecutive step)**; `INSIDE` **12, AT
pin**; `DEFECT` **33 → 32**; `UNPORTED` **66 → 67** (`pQ` 2 → 3, pin 8, so it does not fire — the
same leg simply moved from one column to the other). **Check Z 37 → 36, an improvement**, and D1's
disclosed `unported:exports 4 → 5` is unchanged. Everything else bit-identical to session start:
`B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `U`/`W` FAIL. **Check I PASS** after `S02_overview.tex` was
corrected 662 → 663 in the same edit.

**Aggregate fidelity:** `Σ|twin − cert|` over the 117 scored legs **37.1492 → 37.1178**
(**−0.0315, −0.08 %**); **63 closer, 48 further, 6 unchanged.** Small, and concentrated exactly where
the mechanism says it should be.

---

## §5 ⛔ WHAT WAS WRONG, RECORDED AS FULLY AS WHAT LANDED

**(1) P5 KILLED, AND I HAD THE EVIDENCE IN HAND.** I predicted `param` 662 → **664** for two new
parameters. Measured **663**: `au_g_y` was **already declared** in `mining.mod`, `financial.mod`,
`fiscal.mod` and `supply.mod`, so the joint model gained **one**, not two. ⭑ The shadowing check I
ran twenty minutes earlier printed `au_g_y already declared? True` **in its own output**, and I wrote
664 anyway. **A measurement you have already taken is not evidence unless you apply it.**

**(2) P3's `dq` SUB-CLAUSE KILLED — AND THE FAILURE IS INFORMATIVE.** I predicted no leg's peak
quarter would move by more than about one quarter. Measured:

| leg | twin value | `dq` |
|---|---|---|
| `eps_tot_perm/policy_rate_ann_pp` | −0.027958 → −0.028076 (**\|Δ\| 1.17e-04**) | **34 → 189** |
| `eps_tot_perm/policy_rate_qtr_pp` | −0.006990 → −0.007019 (**\|Δ\| 2.93e-05**) | **34 → 189** |
| `eps_tot_perm/dwelling_investment_pct` | +0.055670 → +0.059143 | **43 → 10** |

⭑ **These are argmax swaps on near-flat paths, not phase changes**, and the evidence is in the
value column rather than in an assertion: a 1.2e-04 move on a level of 0.028 relocated the peak by
155 quarters. ⚠ **`dq` is therefore NOT a usable smallness test for a leg whose path is flat**, and
a future pre-registration that writes one is testing the argmax operator, not the model. The
dwelling leg is the interesting one — it moved **toward** certified's `@Q8`, from Q43 to Q10.

**(3) NOTHING WAS WITHDRAWN FROM A PREVIOUS SESSION'S MEASUREMENT**, but three documents' *rule 14*
claim about `pi_w` is withdrawn (§3 A1), and `wages.mod` + `wages_block_report.txt` both carried a
**false absence claim** — `"NOT PORTED: no mining capital stock in the twin (S-3(d))"` — which
`mining.m:139` had contradicted in as many words since P63. Both sentences are rewritten, not
supplemented. ⭑ **One more absence claim in this programme dissolved by reading the
other file rather than by building anything** — the pattern is now routine enough to expect.

---

## §6 CONTROLS — five positive, two negative, **all run before the pre-registration was written**

All five fired `true` inside the block run and are printed in `wages_block_report.txt`:

| | asserts | measured |
|---|---|---|
| **C1** | `au_pac.mod:pi_w` still carries `kappa_spill*share_n_m`, comments stripped (rule 19), matched statement echoed | **true**, statement printed |
| **C2** | §6.1's inverse class asserted: **both** production coefficients non-zero, else the leg does not exist | **true** (0.3908, 0.02) |
| **C3** | ⭐ **the PIM identity** — given `mining.mod:329`, the ported bracket is identically `((1−a)/a)·diff(AU_DLN_KM)`, `a = delta_k_m + g_y/100` | **max dev 2.2204e-16** over the twin's own history |
| **C4** | the bracket **moves** (a dead-channel guard) | **sd 0.082256** ⇒ leg sd **0.000643 fraction/q = 0.0643 pp/q** |
| **C5** | ⭐ **the structural debt guard** — `mining.mod` must keep de-drifting by `au_g_y/100`, or this bracket is silently mis-specified | **true**, statement echoed |

**Negative controls, run and their output read before being written down (rule 20):**
* **NC-1** — C3's identity fed the **un-de-drifted** growth fails by **7.5000e-03**, which is
  *exactly* `au_g_y/100`. ⭑ This is what makes C3 a test of the **object** rather than of
  arithmetic: the mis-specification is detected at precisely the size of the drift.
* **NC-2** — C5's regex asked for `au_g_ib/100` instead of `au_g_y/100`: **not found**, so C5
  discriminates rather than matching anything shaped like an equation.

---

## §7 ⭐ THREE THINGS THAT DID **NOT** BREAK, AND ONE THAT WAS PREVENTED

**§6 of the deep-push driver says `V`, `T` and `D` break on every port step and to budget five
minutes.** None of the three broke. The reasons are worth keeping, because they are the recipe:
* **V** — both new parameters were tagged **one per line** under the existing `PORTED (READ from …)`
  header, in the `  name = value   <- production name` form Check V's `VALLINE` regex expects. Every
  new prose line was checked against that regex **before** the run.
* **T** — the new comments make claims about **production's** coefficients and about `mining.mod`,
  not "AU_X has no driver", so nothing new needed adjudication.
* **D** — ⛔ **prevented, not survived.** The natural name `au_w_mspill` **contains the live
  parameter `au_w_m`** (`supply.mod:294`, 0.23) — short-inside-long, which is the direction `dyn_ols`
  resolves by substring, and `wages.m` runs `dyn_ols`. Caught by checking the candidate against all
  662 compiled twin parameter names **before writing the equation**, and renamed to
  `au_wage_mspill`, which has no substring relation in either direction. ⭑ **A shadowing check
  belongs before the first compile, not in the guard-repair budget after it.**

---

## §8 ⚖ WHAT THIS LEAVES

* `pi_w` remains **`PARTIAL`** on the belief-architecture row (`−kappa_w*pv_u_gap` vs the one-lag
  slack term). That is a deliberate architectural difference, not a debt this step could pay.
* `eps_tot_perm/cpi_inflation_qtr_pp` is now right-signed at **6 %** of certified and correctly
  attributed to `unported:pQ`. **The remaining 94 % is a price-block question, not a wage-block one.**
* ⭐ **The `eps_tot_perm` cluster keeps paying.** D1 (the non-mining accelerator reading TOTAL
  business capital) took its gain almost entirely there too — the four improvements §1.-210 names
  by number are all `eps_tot_perm` legs and sum to about **−0.59 of its −0.80 total**. D2 takes
  **−0.032 of −0.032** there. **Two consecutive steps have found their effect concentrated in the
  commodity shock**, which is the transmission the twin reproduces least well and is where the next
  fidelity gain most plausibly sits `[inferred]`.
