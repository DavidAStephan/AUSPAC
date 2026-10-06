# PREREG — **LADDER ROW 2.1, SECOND PASS (2.1a): THE `theta_rer` FOLD ALONE, UNDER THE CORE-OBJECT KILL CLAUSE. THE `AU_PI_M` COMPOSITE (T5) IS RE-SEQUENCED TO PHASE 3.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE: the restored post-1.7 state (battery L21R = L17B's model, mod_sha1 e3072754ea41, endo 357 (aux 67) | exo 121 | param 715 | coverage 146/377) -->
<!-- BEFORE snapshot: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_2_1.csv (the same legs, asserted identical by L21R) -->

## §0 WHY THIS STAGE EXISTS — THE JOINT STAGE'S OWN MEASUREMENT SPLIT IT
`PREREG_2_1_PI_M_THETA_RER_JOINT.md` §7: the joint stage (`L21B`) was reverted on ONE away-flip,
`eps_pibar_au/real_exchange_rate_pct` (+0.0086 → −0.0105 against +0.9186), and three measurements
attribute that flip to the COMPOSITE half — `theta_rer` alone (C0A) never moved that leg; the composite
alone (C2B) flipped it to −0.0102; the joint stage to −0.0105. The leg is ~1 % of certified in every
state because the twin lacks the UIP present value that produces production's +0.92 (rows 3.1/3.2), so
the composite is re-sequenced to Phase 3 exactly as row 1.3 was (§1.-280(3)).

What is left of row 2.1 is the fold, whose ONLY kill at C0A (§1.-263(3)) was `eps_tot_perm/cpi`
+0.0084 → −0.0096 — a leg §1.-272 has since shown compares the twin's CORE against production's HEADLINE,
and which the joint stage measured going to **−0.0487 @Q1 against production's core −0.0610 @Q1**.
Under the SYNTHESIS §7.3 row 2.1 re-pointing, C0A's kill was a CORE-correct sign. **So the fold is
re-landed ALONE, with the clause it was killed on evaluated on the object it should always have been.**

## §1 WHAT IS BUILT — the joint prereg's §1.2 verbatim, nothing else
`prices.mod`: `var AU_RER_PQ_GAP`; `parameters au_pq_rer` (placeholder 0.0067); `[name='AU_RER_PQ_GAP']
AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;`; host `+ au_pq_rer*AU_RER_PQ_GAP(-1)`.
`prices.m`: history `(pcmA - pqcyc)/100` after PHASE B (above every NLS call); controls CR-1..CR-4 (CR-4 in
its BLOCK-LOCAL form, the `L21A` lesson); `au_pq_rer` in `port_new` (NLS holds it), in `port_ok`, and in the
PORTED report lines (Check V); cherrypick and A-C7 list += `'AU_RER_PQ_GAP'`. Pins: `coverage_map_pin`
`pQ_level_nm` note restated (leg present, verdict stays SUBST); `unit_bridges_pin` row `au_pq_rer` factor 1
(both bridges inside the fold). **No composite. No reorder. No `imports.*` edit. No "frozen" restatement
— `AU_PI_M` stays the frozen varexo it is.**

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **L21a-P1** | `endo 358 (aux 67) \| exo 121 \| param 716` (+1 endo, +1 param; C0A's triple was exactly +1/+1 on its own base) | a different triple ⇒ Check S first |
| **L21a-P2** | `CHECK S: PASS`; Check F unchanged (AU_PI_M still its one EXPECTED row) | — |
| **L21a-P3** | ⭐ **MANY legs move** (C0A: 114/136) | 0 ⇒ FAILURE |
| **L21a-P4** | PILOT ALL PASS; BGP walls; PF walls | any ⇒ REVERT |
| **L21a-P5** | coverage **unchanged at 146**: `pQ_level_nm` stays SUBST on the VA-deflator ground | — |
| **L21a-P6** | ⭐⭐ `eps_tot_perm/cpi_inflation_qtr_pp` goes NEGATIVE (C0A: −0.0096 @Q32); judged on the core (production −0.0610 @Q1) that is TOWARD; band [−0.15, −0.001], peak Q1–Q40 | POSITIVE ⇒ REVERT |
| **L21a-P7** | `eps_pibar_au/real_exchange_rate_pct` does NOT invert (C0A precedent: the leg did not change verdict) | inverts ⇒ the attribution in the joint §7 is wrong — REVERT and record |
| **L21a-P8** | the `eps_pibar_au` policy-rate legs stay sign-wrong (the composite closed them, not the fold; C0A left them) — REPORTED | — |
| **L21a-P9** | CR-2: gap range ~0.43, contribution ~2.9e-3/q (reproduced twice already) | inert ⇒ STOP |

## §3 CONTROLS — CR-1..CR-4 as in the joint prereg §3 (CR-4 block-local), `diff_legs.py` against
`equivalence_legs_BEFORE_2_1.csv` read with `biphasic_legs.csv`, and the shadow line present beside the CPI legs.

## §4 KILL CLAUSES — the joint prereg's §4 verbatim, including 3(a) (core object on `eps_tot_perm` only)
and 3(b) (lobe-order ≥ 0.9). Battery **`L21C`**; the RB3A archive refreshed after a green landing and a
closing pass **`L21D`** (the L17A/L17B pattern). Restore, if needed, is a full battery.

---

# OUTCOME — **BUILT, MEASURED, REVERTED ON CLAUSE 3(b)'s OWN NUMBER.** Battery **`L21C`** (0 aborts), restore `L21S`.

## §5 THE PORT WORKED AGAIN — EVERY PREDICTION BUT ONE
`endo 358 (aux 67) | exo 121 | param 716 | mod_sha1 ec514c427a8a` — **L21a-P1 EXACT.** `PILOT GATE: ALL PASS`;
BGP walls 0.013/0.022/0.020; PF phase-0/2 PASS; CR-1..CR-4 PASS (CR-2 range 0.4322, contribution
2.8955e-03/q — the third identical reproduction). Guards: C PASS (coverage 146, L21a-P5), F unchanged, S/D/H/B
PASS; Z 43 → **42**; shock battery TIER-1 sign misses 14 → **13** with 4 UNATTRIBUTED unchanged. **130 of 145
legs moved** (L21a-P3). `eps_pibar_au/real_exchange_rate_pct` did **NOT** invert (+0.0086 → +0.0086-class; L21a-P7
CONFIRMED — the joint stage's §7 attribution of that flip to the composite holds). The `eps_pibar_au` policy-rate
legs stayed sign-wrong (L21a-P8, as predicted: the composite closes them, not the fold).

Five sign flips. TOWARD: `eps_s/policy_rate_{ann,qtr}` +0.179 @Q30 → −0.182 @Q9 (cert −0.361 @Q12; verdict
DEFECT → ATTRIBUTED). Clause 3(a), TOWARD the core: `eps_tot_perm/cpi_inflation_qtr_pp` +0.0100 @Q12 →
**−0.0105 @Q31** (production's core −0.0610 @Q1) and `_yy_pp` +0.0387 → −0.0416 @Q33 — sign right, and the
fold alone gives 17 % of the core's magnitude at a late quarter where the joint stage gave 80 % at Q1.

## §6 ⛔ THE KILL — `eps_s/cpi_inflation_yy_pp`, AND IT IS MARGINAL BY EXACTLY THE NUMBER I WROTE
| | reported | sign-correct lobe | other lobe | instrument |
|---|---|---|---|---|
| before (L21R) | −0.2114 @Q11 | −0.2114 @Q11 | +0.1875 @Q27 | `biphasic FRAGILE cert-fragile`, lobe ratio 0.887 |
| after (L21C) | **+0.1899 @Q26** | −0.1871 @Q11 | +0.1899 @Q26 | `T1:LOBE-ORDER`, lobe ratio 0.986, `t1b_sign_ok 1` |

The certificate is −0.9043 @Q3 and itself fragile (cert lobe ratio 0.83). The twin's quarterly sibling stayed
sign-correct (−0.0509 @Q10). The leg was ALREADY a near-balance of two lobes before this stage; the fold moved
the negative lobe by 0.024 and the positive by 0.002 and the argmax crossed. `biphasic_legs.csv` reads it as a
LOBE-ORDER switch, the class §1.-283(3) pinned OPEN rather than killed. **But §4 3(b) says the sign-correct lobe
must be ≥ 0.9 of its prior size, and it is 0.1871/0.2114 = 0.885.** A number written before the data decides
against the stage by 0.015, and adjudicating past it is the move §6 forbids. **REVERTED.** ⚠ Stated plainly:
this is the most marginal kill the ladder has recorded, the instrument's own verdict is the opposite, and a
future prereg may reasonably set clause 3(b) on the instrument's flag (with its 0.9-of-*current*-lobes ratio)
rather than on a hand ratio to the prior argmax — **but that is a change to make BEFORE the next battery, not a
reading to apply to this one.**

## §7 WHAT THE TWO PASSES OF ROW 2.1 ESTABLISH TOGETHER
1. **The `theta_rer` fold is sound and is now measured three times** (C0A, L21B, L21C) with identical controls;
   its only kills have been CPI-leg argmax movements on fragile paths — the eps_tot_perm one an object mismatch
   (settled by the core clause), the eps_s y/y one a lobe-order switch 0.015 inside my own line.
2. **The composite is the channel that closes the standing `eps_pibar_au` policy sign miss, empties the frozen
   set and lifts coverage to 147** — and the channel that flips the 1 %-of-certified RER leg that is Phase 3's.
3. ⇒ **Row 2.1 lands WITH Phase 3 (T5, with `eps_pibar_au/RER` as acceptance) or, for the fold, WITH row 2.2**:
   STAGE 3b makes the twin's CPI the HEADLINE object, which changes every CPI leg's lobe structure — so the
   fold's next attempt should ride on the object the legs actually certify, not precede it.
4. The ladder continues at **row 2.2** with the disclosed cost the SYNTHESIS named (core weight routes through
   the still-frozen `AU_PI_M` until Phase 3).
