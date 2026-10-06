# FINDINGS P53 — the host wage-bill leg: K1 FIRED on PF PHASE-2, and the stage has now failed twice (S-4)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P53 compile, third encoding): see p53_killed/ | repo-head: 0f27270f | written: 2026-08-24 -->

Rule `DECISION_RULE_P53.md` (pre-registered, not edited). Evidence: `p53_killed/` (the chain reports and
the PF phase-0/2 reports of the killed pass).

## §1 THREE ENCODINGS OF ONE OBJECT — two preprocessor/solver classes re-met before the run

1. `alpha_c_wb*(diff(log(AU_HH_DIR(-1))) - diff(AU_YSTAR_L(-1)))` — **preprocessor abort** (§1.-73's
   Path-B class, `pac_host_probe`: two `diff()` terms in a PAC host; reproduced a fourth time).
2. `alpha_c_wb*diff(log(AU_HH_DIR(-1)/exp(AU_YSTAR_L(-1))))` — compiles (136 endo: three preprocessor
   auxiliaries), chain passes, but the **PF seed solve** returns `relres = Inf` on the unary-op
   auxiliary `eq#97{AU_HH_DIR,AU_YSTAR_L} @Q3` (pf_phase2's seed assertion): the PF seed cannot
   initialise that auxiliary.
3. `AU_WB_L = log(AU_HH_DIR) - AU_YSTAR_L` (declared identity) + `alpha_c_wb*diff(AU_WB_L(-1))` — the
   `business_inv` host's `diff(AU_Y_GAP(-1))` precedent. Compiles (136 endo), chain passes with IRFs
   bit-identical to encoding 2 (monetary consumption −0.622216 @Q10), PF phase-0 PASS — and **PF
   PHASE-2 FAIL**.

## §2 WHAT FAILED, PRECISELY — read from `p53_killed/pf_phase2_report.txt`

- LEG B (200q solve from the twin's history): converged, relative residual **7.145e-16** (wall 1e-10).
- The terminal-condition fixed point: relres 1.871e-11, PASS. LEG C horizon insensitivity: PASS
  (7.9e-07 relative). The `AU_PQ @Q125 relres Inf` line is the probe's own NEGATIVE CONTROL (a solve
  stopped at 3 iterations), which fires as designed.
- The correction table: rows 4–5 (MCE-own aux init; terminal PE) converge in 6 iterations, relres
  6.9e-16. **Rows 1–3 (the cold flat-aux-init baseline solve) do NOT converge — 201 iterations,
  residual `Inf`** — where at the P52 seal they converged in 7 (`p52_killed/pf_phase2_report.txt`).
- The verdict flips on ONE check: `ROW 1 == ROW 2 … residual+wall delta NaN : false` — the
  relabelling identity fed two divergent rows (`Inf − Inf`). It is inside `allpass`; the token reads
  FAIL; **K1 fired. No wall was touched.**

**Diagnosis (derived, not yet measured by a probe):** `AU_WB_L` is a LEVEL at ≈ −5.7 (log of
`COE/PQ` in $bn over the CPI index, less log potential). The cold path zero-initialises its lag
auxiliary, so the first-period `diff(AU_WB_L(-1))` reads ≈ +5.7 and the host is kicked by
`0.18 × 5.7 ≈ +1.0` (a 100 % consumption impulse) — the §1.-88 class, *cold flat guesses diverge*.
The MCE-own initialisation (rows 4–5) sets the auxiliary consistently and converges at once. The
`business_inv` precedent survived the same path only because `AU_Y_GAP` is mean-zero. A P54 that
re-centres the level (`AU_WB_L` less its launch value — a constant, no economics) targets exactly
this and is cheap, **but the stage has failed twice (P52 K3, P53 K1) and driver §4(5) makes the next
move a RULING, not a third approach.** See `RULING_NEEDED_S4.md`.

## §3 WHAT P53 DID SHOW BEFORE IT WAS KILLED (chain reports in `p53_killed/`)

- P53-A ✅ mint byte-identical to P52 (every `h_pac_consumption_*` and `au_c_tw_*`).
- P53-C ✅ every chain wall: PILOT GATE ALL PASS; PARITY 2 ALL WALLS PASS (T4 restated 3.146e-04,
  T7 −0.00827); PARITY 3 WALLS PASS (`ln_C` −1.061 @Q24, sign TRUE); CUTOVER ALL WALLS PASS.
- P53-D ⭑ monetary consumption −0.622 % @Q10 vs certified −0.728 @Q10: **the Q10 = Q10 phase pass
  survives the host leg**, magnitude 82.05 → 85.52 % of certified.
- P53-E ✗ dims: 136 endo, not 133 — the lag-difference auxiliaries (recorded; not model content).
- The equivalence battery was NOT reached (the PF battery aborts at pf_monetary_irf's phase-2
  precondition), so P53-B is UNSCORED.

## §4 STATE LEFT BEHIND

The record was unsealed for the second cycle and P53's PF reports were written over P52's live copies;
with the pass killed, **`dd_twin/` and `documentation/` are restored to HEAD (`0f27270f`, the committed
P51 state, sealed, Check W PASS)** — the §1.-90 precedent for a killed pass. Everything P52/P53
produced lives here: the two rules, `FINDINGS_P52.md`, this memo, `p52_killed/` (P52's eleven sealed
reports + its equivalence report and legs CSV), `p53_killed/`, and `p52_p53_code.patch` (the complete
code diff of both passes — `git apply` re-creates the P53 tree; P52 alone is the patch minus the
`alpha_c_wb`/`AU_WB_L` hunks). ⚠ Queued again: the `monetary_irf.m:460` stale `b2_c` bullet fix
(inside the patch) — it needs a seal cycle to land.
