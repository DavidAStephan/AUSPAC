# STANDING CLAUSES — pasted ONCE, cited thereafter

<!-- Created 2026-09-07 for the LEAN ladder (NEXT_SESSION_PROMPT_LEAN_PRODUCTION.md §1).
     WHY IT EXISTS: clause 3's two sentences were pasted verbatim into every prereg, which is
     ~1.5 KB per row of text that must be diffed by hand each time to prove it is unaltered. Here
     they are pasted ONCE from PREREG_1_9_T20_TARGET_LAG.md:40-41 and every prereg cites this file
     by sha. check_stage.py asserts the citation's sha matches, which is a STRONGER guarantee than
     a hand diff and costs one line instead of thirty.
     ⛔ APPEND-ONLY. Editing clause 3's text takes a register entry, never a quiet fix. -->

## Clause 3 — the sign-flip kill, with its two pre-registered qualifications

⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with
these qualifications — both sentences VERBATIM from `PREREG_1_9_T20_TARGET_LAG.md:40-41`:**

   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**

## R8 block status — read this beside clause 3, every time

⛔ **THE R8 BLOCK IS EMPTY (0 members), emptied by register entry §1.-323 and standing empty per
§1.-324.** A battery revert does NOT undo a register entry (§1.-324 §5); only a register entry can
refill it. ⇒ **the R8 sentence above exempts nothing** until a row proposes such an entry.

## The §1.-299 refinement, carried forward

⚖ A `T1:INVERTED` label is a clause-3(b) kill **only when `t1b_sign_ok` CHANGES 1 → 0** on the
stage (a NEW inversion). An `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on
a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes'
numbers, not a kill. A flip **TOWARD** the certificate (`t1b_sign_ok` 0 → 1) is an IMPROVEMENT: it
obliges the pin row to be re-noted with the word TOWARD, never a kill.

## The other four standing clauses, in one line each

1. **PF / gate walls** — PILOT, BGP, `fx_ok` (R0/PF/HY), the three `fx_phase` ratchets, **PF
   solvability** (`pf_phase0` / `pf_phase2` convergence and their correctness residuals),
   identity residuals, any `pf_termpe` own-rate REFUSAL on any host ⇒ **REVERT**.
   A row that runs no battery reports these **NOT MEASURED**, never "not tripped".
   ⛔ **`BK determinacy` STOOD HERE UNTIL 2026-09-08 AND WAS DEAD TEXT (row 1.2b, §1.-374,
   principal ruling 1).** The twin has **no `stoch_simul` and no `check;` in any `.mod`** and is
   solved only by `perfect_foresight_solver` (`pf_solve_twin.m:254`), so **no twin artefact has
   ever evaluated a Blanchard–Kahn rank condition** — every row that reported clause 1 fully
   measured included a wall that was not, and row 1.2b pre-registered a prediction on it. It is
   REPLACED, not merely deleted, by the determinacy evidence the twin does produce, so the
   clause keeps a live solvability wall rather than losing one.
2. **Check Z growing unadjudicated ⇒ REVERT.** PRINT the count at both ends as evidence; do not
   assert it.
4. **Any control fails ⇒ STOP.** Widening a floor or tolerance inside the measurement is the
   forbidden move; a derived floor is re-derived, never raised. Covers the row's OWN code: a probe
   that mis-reads an arm, silently skips a shock, or reports an empty section is a clause-4 stop.
5. **Check H / residual-free identities.** If a stage breaks an identity it does not own, fix the
   construction, never the pin.
