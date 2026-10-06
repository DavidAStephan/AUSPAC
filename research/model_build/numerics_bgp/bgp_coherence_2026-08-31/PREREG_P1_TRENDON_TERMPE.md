# PREREG P1 — TREND-ON TERMINAL PE (the 2026-08-31 ruling, executed)

<!-- repo-head: 19a136a6 | twin: endo 317 (aux 65) | exo 109 | param 685 | mod_sha1 15cf71c83371 | flags: REGIME=0 | written: 2026-08-31, BEFORE the edit -->

## THE AUTHORIZATION (quoted; NEW_SESSION_PROMPT.md §"THE AUTHORIZATION")
> *"commit and push, then write a new session prompt.md where you implement your
> recommendations on the rulings (remembering the overall objectives)"*
Ruled IN: **Terminal PE → trend-ON**: derive phase-2's PESTAR on the trend-ON baseline
(the twin's actual BGP), retiring the trend-off derivation that now runs an unanchored
disinflation spiral. Affected pinned PF legs are re-recorded citing this block.

## WHAT IS ACTUALLY CHANGING (located, not assumed)
`[stated]` The **live** PESTAR (`pf_phase2_probe.m:260-275`) is ALREADY derived on the
trend-ON default baseline (`a`, from `twin_baseline(2*T)` at `:113`) and PASSED in the very
run that aborted (BGP2_pf.log 13:21: seed relres 9.844e-15, fp relres 1.103e-15).
`[stated]` The abort is the **historical trend-OFF** derivation at `:303`
(`pf_solve_fp(2*T, aH, ...)` on the `initH` map, `trend false, res_carry 'none'`), where
`pf_termpe`'s structural classifier reads gR = drift(AU_ELS_L) = 0 and AU_PQ's early
drift (~+2.8e-3 to +5.9e-3 depending on window vintage) is near neither 0 nor 6.25e-3 —
the §1.-225(3) disinflation spiral.
`[stated]` PESTARH has been **all zeros** at every structural-mode run (BGP1 printed
`[0 0 0 0 0 0]`; rows 4 and 5 of the staged attribution were IDENTICAL at LEG C
1.003e-05), so the report prose "Row 5 must still read 8.137e-03" was already superseded
by the 2026-08-30 structural-mode change — 8.137e-03 was the retired tail-mode vintage.
`[stated]` The three exhibits derive their own PESTAR trend-ON via `pf_exhibit_setup`
(`twin_baseline(2*T)` defaults) — NOT touched by this pass.

## THE EDIT (all in `dd_twin/probes/pf_phase2_probe.m`; no model file moves)
1. The historical trend-off SEED solve (`:299`) STAYS — it still solves (the ruling's
   "the `aH` trend-off solve can stay as the pinned historical record where it still
   solves").
2. The trend-off `pf_solve_fp` derivation (`:302-313`) is RETIRED and replaced by the
   **negative control**: the same call inside try/catch, asserting it STILL FAILS with
   the classification error (`contains(ME.message, 'near NEITHER')`), the full error —
   which carries the drift profile — printed into the report. If it does NOT fail, the
   control has failed to fire: `allpass = false` and the report says the spiral healed
   by accident and must be re-attributed before P1 ships.
3. Staged-attribution row 5's `termPE` = the live trend-ON `PESTAR` (was `PESTARH`),
   re-recorded citing the authorization — NOT silently overwritten: the report keeps the
   superseded history (tail-mode 8.137e-03 §1.-85; structural-mode trend-off ≡ 0, BGP1).
4. Report prose updated at the staged-attribution header, the `'derived'`-mode comment,
   and the READING paragraph ("Row 5 must still read 8.137e-03" retired).

## PREDICTIONS (scored after battery `PE1`)
- **P1-A (classification, the acceptance):** the live trend-ON derivation classifies all
  six hosts unambiguously: REAL (g = drift(AU_ELS_L) ≈ 5.560e-3) for AU_HH_COR, AU_IB_M,
  AU_IB_NM, AU_IH, AU_N; NOMINAL (≈ 1.181e-2) for AU_PQ. Basis: target constructions
  (five real-quantity targets; AU_PQ_TARGET is markup over nominal ULC,
  `consumption_joint.mod` — log(AU_W)−AU_PROD_TR) + BGP1's completed terminal table
  (same six classifications) + the 13:21 live fp PASS on the post-BGP2 model.
  **KILL:** any host ambiguous at 0.45·gap on the TREND-ON derivation → the live assert
  aborts the battery → P1 is not landable this way; stop and report (the ruling's premise
  is refuted).
- **P1-B (negative control):** the trend-off derivation still fails, naming
  AU_PQ/AU_PQ_TARGET, with a monotone-declining drift profile (early ≈ +5.9e-3 → tail
  ≈ −4.6e-3, the §1.-225(3) record). NOT failing = control failure → allpass false,
  adjudicate (a model change would have healed the spiral silently).
- **P1-C (row 5 re-record):** row 5 computes finite; LEG C within ×10 of row 4's
  (BGP1: 1.003e-05 for both; a terminal condition shared by shocked/unshocked and T/2T
  largely cancels in the IRF difference). Rows 1–3 keep failing to converge (the §1.-80
  historical record: Inf, 201 iter). ROW1==ROW2 check stays true. A MISS on the ×10 band
  is recorded and attributed, never tuned.
- **P1-D (live legs bit-comparable):** the live seed/fp numbers reproduce the 13:21
  aborted run's: dynatol.f 1.340e-10, absres 2.328e-10, seed relres 9.844e-15
  (AU_HH_YPOT @Q397), fp relres 1.103e-15. Same model, same code path.
- **P1-E (the rest of the battery):** P1 touches no model file, so pilot / rb3a / shock
  battery / phase attribution / export / equivalence tokens sit at their BGP2 values:
  TOTALGAP 99 = pin, INSIDE 12 = pin, Check Z 36 standing. The PF-side reports complete
  for the FIRST time on the post-BGP2 model, so their deltas vs the BGP1 vintage are
  attributable to BGP2's ruled model change (au_g_km), not to P1 — P1's own footprint is
  rows 5, the control block, and prose. Known standing items stay: pf_monetary DIRECTION
  (§3C/M4's object) may fail; Check W stays FAIL (standing).

## STOPPING RULE
0 aborts across battery PE1, P1-A/B pass ⇒ P1 SEALED; PF-side reports current again.
Any abort ⇒ read the .done abort lines FIRST (trap 34), attribute, one retry per
attributed cause; an unattributed second abort stops the session and reports.

---

# RESULTS — battery `PE1` (2026-08-31, 0 aborts) + the `PE1b` PF re-run

- **P1-A HELD.** All six hosts classify unambiguously on the trend-ON derivation: five REAL
  at g = 5.560e-3 (AU_HH_COR, AU_IB_M, AU_IB_NM, AU_IH, AU_N), AU_PQ NOMINAL at 1.181e-2 —
  exactly as pre-registered. **PF PHASE-2 PROBE: PASS.**
- **P1-B HELD.** The negative control FIRES: the retired trend-off derivation still errors,
  naming AU_PQ/AU_PQ_TARGET, drift profile monotone declining +5.90e-3 → +2.82e-3 →
  −0.66e-3 → −3.72e-3 → tail −5.23e-3 (same shape as the §1.-225(3) record; the tail is
  −5.2e-3 here vs the 13:21 vintage's −4.6e-3 — a different converged path's tail, disclosed).
- **P1-C HELD, with a finding.** Row 5 LEG C = 1.134e-05, ×1.13 of row 4's 1.003e-05 (inside
  the ×10 band). Rows 1–3 keep the historical failure (Inf, 201 iter); ROW1==ROW2 true.
  ⭑ FINDING: row 5 now CONVERGES (true, 6 iter, relres 6.892e-16) where every prior vintage
  stalled at 201 — the trend-ON terminal PE is a better boundary condition even for the
  trend-off 2T solve.
- **P1-D HELD.** Live seed dynatol.f 1.340e-10 / absres 2.328e-10 / fp 2.910e-11 /
  fp relres 1.103e-15 — bit-identical to the 13:21 aborted run's live leg. LEG C = 4.586e-11
  (BGP1: 8.739e-11), both at the solver floor.
- **P1-E: one MISS, attributed and fixed under ruled doctrine.** Every non-PF token identical
  to BGP2's (TOTALGAP 99 = pin, INSIDE 12 = pin, Z 36, pilot ALL PASS). But `pf_gates_twin`,
  running for the FIRST time on the post-BGP2 model, came back **VOID**: W1's chain-B solve
  stalls at relres **2.85e-12** — CORRECT (inside the 1e-10 wall by 35×) — and the gate at
  `pf_gates_twin.m:62` (and W2/W3's twins at :88/:126) still read `d.ok && relres`, the
  §1.-95-conflated form. The SAME file's P63 comment already applies the doctrine to the
  seed one line above — the class's "caught in one place, missed in the other". Re-pointed
  all three gates to relres alone (R4-4, the class's next instance after P63/P49; d.ok stays
  printed; NC3 shows the relres wall firing). PF half re-run as `PE1b` to confirm.
  W3e stays false (AU_IB_NM 0.129, AU_PQ 0.977) — the standing §3C item, M4's object, as
  predicted. pf_monetary DIRECTION failed (standing §3C); rb3a KILL at K0 unchanged from
  BGP1; pf_e2_e3 VOID (k-leg stalled) unchanged from BGP1.
