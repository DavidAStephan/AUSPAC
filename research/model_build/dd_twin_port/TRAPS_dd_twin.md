# TRAPS — the dd-twin canonical registry (T11, §1.-235; 2026-08-31)

<!-- Consolidates the trap lore the drivers have carried since M6. THE NUMBERS ARE KEPT
     (existing citations stay valid); each entry names its source. The definitions for
     29-42 live verbatim in the M6-era driver vintages (see §3) — recover with
     `git log -S "<n>. " -- research/sessions_archive/NEW_SESSION_PROMPT.md` when a citation needs the
     full text. Drivers henceforth cite THIS file plus any session-new traps. -->

## §1 THE RUN-RULES (DEEP_PUSH_dd_twin_M6_STAGE8.md §5, rules 1-22 — still the canonical
## text there; the one-line forms:)

1. Never launch a battery detached; poll the `.done` TOKEN, not the exit code.
2. The block-check ABORT COUNTER (line 2) is the only line that cannot lie — read it first.
3. A diff against a stale artefact always passes — snapshot BEFORE, mtime-check AFTER.
4. A `.done` token can outlive its own run — evidence only if newer than `<TAG>_pilot.log`.
5. Fresh tag per launch; a block-check tag POISONS a later battery's abort grep.
6. One MATLAB at a time; guards/greps/pins run off the critical path.
7. Never edit a `.m`/`.mod` while a battery runs; if it happens, finish, don't seal, rerun.
8. A `.mod` fix without its `.m` replication costs a whole battery — two encodings, one law.
9. The seal is two full runs whose token blocks differ only in the tag — verify mtimes AND
   abort counts, and the abort count must MATCH baseline, not be zero.
10. A one-line token-block diff is the expected step signature; two moving lines = look.
11. `tail -1` can capture a partial read — grep the token string explicitly.
12. Block checks run on the PREVIOUS block's warm `dbase_updated.mat`; the pilot runs cold.
13. `dyn_ols` parses the `.mod` — build histories ABOVE every call.
14. In a PAC host every new term must be `param*var` — no products, quotients, brackets.
15. Add the name to `cherrypick(...)` in the SAME edit as the equation.
16. Never append report text below a block's final token (`tail -1` reads it).
17. One parameter per line in block reports (`check_provenance`'s VALLINE).
18. In zsh an unmatched glob is a hard error that kills an `&&` chain silently.
19. Measure controls on CODE, not the prose describing it; prefer structural to counted.
20. Run a negative control's count BEFORE pre-registering it.
21. A MATLAB anonymous function captures its workspace BY VALUE at definition.
22. Renaming an object can orphan its input's declaration — remove it; never `nostrict`.

## §2 THE DRIVER SERIES (each with its source vintage)

**22-28 (the BGP2-era driver, commit `1cc38a7e`):**
22. A RATIO is not a CONTRIBUTION — weight the leg before ranking it.
23. Name the object the equation ACTUALLY READS, then measure that object.
24. A date misalignment inside a diagnostic is invisible to Check Y — check alignment.
25. "Exit code 0" from a detached battery means the wrapper forked, not that the run ran.
26. MATLAB forbids chained indexing on a call — `num2cell(x){:}` is a syntax error.
27. A history CONSTANT and a projection RATE are different objects.
28. `pf_solve_fp` seeds the terminal PE from a prior solve and converges to a tolerance —
    a "converged" PESTAR can inherit its seed's vintage.

**29-42 (the M6 S7/S8-era drivers; canonical text in those vintages — `git log -S`):**
the numbers most often re-cited since, with their one-line lessons as re-stated at
`097fbc7c`: **34** an aborted block leaves green tokens + one true number (= rule 2's
class); **35** ⛔ a block compiles against its OWN `.mod` — a joint-model artefact never
tells you what a block declares; **40** TWO unit classes (percent vs fraction) — every
cross-class coupling carries a VISIBLE `/100` or `×100`; **41** "already live" in the
JOINT is not "declared in the BLOCK" (the compiling half of 35); **42** a parameter-name
grep is not a disproof — the twin renames and pre-multiplies; test on VALUES against the
compiled parameter set.

**43-45 (the S1-era driver, `0ab7a0dd`):**
43. A battery abort STALLS downstream regeneration and the token block quotes the stale
    files anyway — after ANY abort line, mtime-check every report before believing it.
44. T = 800 backward solves do not exist (the iterative solver dies past ~Q400); only the
    PF stacked Newton reaches 800 — and Dynare's failure path crashing on
    `dynamic_backward_model_for_simulation` means THE SOLVE FAILED, not a path problem.
45. A classifier that prints only on failure leaves no before-record — get the continuous
    number printed on PASS.

**46-48 (the S2-era driver, `7a77744e`):**
46. Two compensating errors make a walled number look better than the model is — when a
    repair worsens a wall, first ask what second error the old state was netting.
47. A varexo held flat is a de-drift seam waiting to fire — sweep for
    `diff(EXO_LEVEL) − constant` shapes when adding any trend mode.
48. Success-margin prints turn the NEXT marginal failure into a measurement for free.

**49-55 (the S10/S3/close-out drivers, `ca113981`/`e5f605cb`/`cbad22d6`):**
49. `@name` names a FUNCTION, not the workspace's anonymous handle — pass the VARIABLE.
50. A de-drifted gap LEVEL is a live driver — predict an identity repair's FEEDBACK
    through the gap's readers, not just the identity's own row.
51. Decompose the law the SOLVER runs — the MCE model replaces `pe_*_o`/gn/hat with
    `PE_MCE_*`; a leg-sum control on the wrong law fires (and that firing is the point).
52. A max-|.| peak convention can flip a sign leg without any channel flipping — read the
    PATH before calling a sign flip a transmission reversal.
53. mlP = 1: there is no t = −1 column — a lagged-diff deviation at Q1 is 0 by shared
    history; use that instead of fetching a lag that does not exist.
54. Freeze from ONE fully-regenerated battery set — frozen members QUOTE each other, and
    a mixed-vintage freeze "drifts" on the very next battery.
55. A tool that writes provenance takes the provenance as an INPUT (the freeze script's
    `--register=`); a hardcoded citation is future stale prose.

**56-58 (this session's, 2026-09-01, §1.-237..-240):**
56. ⭐ **Writing regex-bearing MATLAB through a Python heredoc HALVES THE BACKSLASHES**, and
    `sprintf` then eats what is left (`\s` is not a sprintf escape), so `\(` becomes a
    capture group and `\+` a quantifier — **the control FIRES ON CORRECT CODE**. Build
    regex patterns by CONCATENATION, and treat a control that fires on a file you just
    wrote as a bug in the control until proven otherwise. (T9 tranche 2, T9B-C3.)
57. **An identity that runs through `log()` or a division can never be asserted `== 0`.**
    Tranche 1's rows are additions of the same doubles and ARE bit-exact; tranche 2's went
    through a log and a divide and measured 9.949e-16. A control that cannot pass on correct
    code is not strict, it is mis-coded — 1e-12 is this project's identity wall. ⛔ Correcting
    it AFTER seeing the number is legitimate ONLY when the pre-registration already said
    "machine precision", and the correction is then written in three places.
58. ⭐⭐ **A guard that refuses your port is the finding.** Two rows died that way in one
    night — `dln_k_nm` on `supply.m`'s L2-C1 (AU_DLN_KAGG must stay unwired; "STAGE 8b must
    CHOOSE") and `i_LB_firms`/`i_BBB` on the closed `i_10y`-LEVEL ruling — and both refusals
    are better records than the ports would have been. ⚠ Note L2-C1's shape: the row would
    itself have been UNWIRED, so nothing economic would have gone wrong *today*; what would
    have gone wrong is that a "ported unwired" claim in the file would have become FALSE and
    the next port would have extended from it.

**59-62 (the T9/T16/U1-era drivers, 2026-08-31/09-01, §1.-241..-244):**
59. `diff_legs` prints the AFTER verdict, not a transition — to count transitions, join the
    before/after CSVs on `(shock, leg)`.
60. `wave` relaxes lag edges; `blocker` does not. They answer different questions, and inferring
    a graph cycle from two `blocker` strings naming each other produced a confident false claim.
61. ⭐ **A REFUSED leg's LAW can still be load-bearing.** `pi_m` is refused as a *regressor* of
    `pv_yh`, but `var_pi_m` is the only route by which two *written* legs get their weights.
62. ⭐⭐ **A binary guard near its threshold reports a CAUSE it cannot see.** `pf_termpe` printed
    *"the spiral healed"* on a 0.79 % move across a boundary it sat 0.28 % from. A knife-edge is
    only a HAZARD if the guard NARRATES a cause when it flips.

**63-66 (the G10 production-readiness run, 2026-09-01, §1.-245..-247):**
63. ⭐⭐⭐ **A SINGLE-BLOCK CHECK TRUNCATES A SHARED, GITIGNORED DATABASE.**
    `dd_twin/data/dbase_updated.mat` is built INCREMENTALLY by every block in sequence, but
    `consumption.m:45` loads **`dbase.mat`, the BASE database**, and `:1141` saves
    `dbase_updated` — and consumption runs FIRST. So `run_block_check.sh consumption` resets the
    shared database to base+consumption and DISCARDS ten blocks' contributions. The file is
    **gitignored**, so `git status` stays clean and nothing shows; the next parity exercise dies
    inside Dynare as `dseries::plus: wrong inputs`, naming nothing. ⇒ **after ANY single-block
    check, run a full `run_pilot` before any exercise that reads the database.** `run_parity.m`
    now asserts it by name (sentinel `AU_G_DEM_GAP`, from `fiscal`, the last block).
64. ⭐⭐⭐ **A RESTRICTION CANNOT BE TESTED ONE ELEMENT AT A TIME.** The `beta_ct` refusal rested
    on a per-leg probe that zeroed the other three income tilts — breaking the SAME adding-up
    restriction in the opposite direction (aggregate loading −0.2735 against production's −1).
    The explosion it recorded is NOT reproducible. The per-leg method that cleanly cleared the
    other three was the WRONG INSTRUMENT for the fourth, because the other three are small and
    that one is not. ⭐ And the companion lesson: **reason over ALL the legs you measured, not the
    one that suggested the hypothesis** — on `monetary_irf` alone the retry looked like a large
    clean win (7.8× closer, reversion restored) while the full battery showed +10 sign misses and
    two broken ratchets.
65. ⭐⭐ **A FIX APPLIED TO ONE FILE IN A FAMILY IS NOT APPLIED TO THE FAMILY.** T1 fixed
    `run_step.sh`'s hardcoded repo root (§1.-233); `run_block_check.sh` carried the identical line
    for a further session, and `BOOTSTRAP.md` had already written the rule it broke — *"If a
    future runner needs the repo root, derive it; never type it"*.
66. ⭐⭐ **A PIN'S VERDICT CAN BE TRUE WHILE ITS NOTE IS FALSE.** `check_equivalence.py` reads that
    a pin LINE exists with a VERDICT and never reads the NOTE. Nine of twenty Check Z notes
    described legs the model no longer had, two DENYING the defect they now carry. **Check Q**
    (`check_pin_freshness.py`) closes it, grading MATCH/DRIFT/STALE; square brackets are the
    superseded-quote channel and the skipped count is printed so it cannot hide a live claim.

## §3 THE STANDING TABLES (by reference, still canonical where they live)
- The guard-repair recipes (V/T/D/C break on every port step): DEEP_PUSH §6.
- The blocker-column error class (zeros both directions, 7 measured cases): DEEP_PUSH §6.1.
- "Name absent ≠ disproof" with the six false downgrades: DEEP_PUSH §6.2.
- The recovery table (what to do when it breaks and nobody is there): DEEP_PUSH §7.
- The environment acceptance (teardown segfault = pthread TLS cleanup, judge by tokens):
  `research/model_build/dd_twin_port/s3_exhibits_2026-08-31/S8_TEARDOWN_ACCEPTANCE.md` (§1.-232).
- A guard firing on a ruled change is the guard WORKING — update the named site, never
  silence the guard (the standing doctrine, every driver).
