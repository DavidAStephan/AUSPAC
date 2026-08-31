# ⭐⭐⭐ NEXT SESSION — **THE STAGE-2 LADDER IS CLOSED (S1/S2/S10/S3/S5/S7/S8 landed or ruled, S4 EXECUTED — CHECK W PASS ON THE §1.-232 RE-FROZEN RECORD). ONE EXIT-CHECKLIST LEG REMAINS: THE CLEAN-CHECKOUT BATTERY (§1). THEN THE PRODUCTION-READY DECLARATION IS THE PRINCIPAL'S. S6 (porting) BACKGROUND; S9 (re-estimation) PARKED.**

<!-- repo-head: ca113981 + the §1.-231/-232 session (uncommitted, awaiting the principal's commit) | twin: endo 317 (aux 65) | exo 112 | param 680 | mod_sha1 53eca10626e7 | flags: REGIME=0 | written: 2026-08-31 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*
**The standing plan is `research/WORKFLOW_dd_twin_PRODUCTION_READY.md`** — every S-row now
carries a landed/ruled/executed verdict except S6 (BACKGROUND) and S9 (PARKED). Records:
`research/bgp_coherence_2026-08-31/`, `research/s3_exhibits_2026-08-31/` (incl.
S8_TEARDOWN_ACCEPTANCE.md), register §1.-226..-232.

## ⛔ THE OBJECTIVES — status
1. Production-ready dd-form twin with a PF solver — **the exit checklist is 5/6 ✓**; the
   open leg is reproducibility's clean-checkout half (§1 below).
2. Replicate production; deviate only on pre-registered grounds — ✓ standing (every
   deviation carries its prereg/ruling; the S1/S2/S10 rate-series are fidelity repairs).
3. ✅ the BGP triple **0.0005 / 0.0072 / 0.0066 %/q**, ALL THREE pairs walled
   (0.013/0.022/0.020) and passing (§1.-230).

## §0 STATE AT HANDOVER — verify every line
| | value | re-verify |
|---|---|---|
| head/tree | `ca113981` + the §1.-231/-232 session uncommitted (~58 paths). The human commits — ⚠ the SEALED manifest doctrine wants the freeze and its register entry in the SAME commit, which this tree satisfies | `git status` |
| capstone | battery `S12A`: **0 aborts, 136 legs BIT-IDENTICAL to pre-battery**, dims stable, gObs margins identical — the battery is deterministic on this tree | `S12A.done` + mtimes (trap 43) |
| Check W | **PASS** — the record re-frozen+re-sealed from the S12A set (§1.-232; the first freeze mixed vintages: `cutover_package` QUOTES the e2_e3 token — trap 54). Original §1.-122 freeze preserved at `ca113981` | `check_frozen_parity.py` |
| Check Z | FAIL(33) BY DESIGN — the DEFECT ratchet is at ZERO and every line is an adjudicated OPEN defect (S5, §1.-232); 0 unpinned, 0 rises, 0 stale notes; controls fire | `check_equivalence.py` |
| walls | coherence ALL THREE pass; T7 fires-by-ruling (option A §1.-232); W3e fails-with-adjudication (§1.-231); fx_ok/E3a/E3b/E3c pass | probe + tokens |
| sweep | **13 PASS + A GREEN + W PASS**; X 2 by design; Z 33 by design | the sweep |
| not taken, recorded | the AU_PQ/ULC classifier menu (0.683 of wall, nothing gates); the W3e economic floor — both recommended AGAINST at §1.-232 and stay packets if wanted | §1.-232 |
| dead ends | per-leg g_j; R2 closure; capital-transition story; reverting the M6 S3 Okun port; tuning uck/ulc against estimates; re-chasing the park (option A RULED) | §1.-226..-232 |

## §1 THE ONE REMAINING EXIT LEG — the clean-checkout battery
Exit item 6: *"the battery 0-abort on a clean checkout."* This tree's S12A run proves
determinism IN PLACE; the clean-checkout half needs a fresh clone + the data rebuild
(`matlab -batch "cd data; build_from_manual"` etc. per CLAUDE.md; dbase/estimation .mat
are gitignored and rebuilt by `run_pilot`) + `zsh dd_twin/run_step.sh CLEAN1` + the sweep.
On 0 aborts and tokens matching S12A's classes, the checklist is 6/6 and **the
production-ready declaration is the principal's to make** (G10's definition-of-done is
explicitly the one item a session may not take, §1.-191).

## §2 AFTER THAT
S6 porting (COVERAGE 121/377, ceiling ≈ 49 % without the NM deflator — the one named
missing table is ABS 5204 T45/46 industry GVA current prices, a human-with-a-browser
item); S9 re-estimation (the principal opens it; the park/closure questions return there
as estimation questions).

## §5 ⛔ TRAPS — all of DEEP_PUSH §5/§6/§7, driver-29..53, plus:
54. **A frozen record can be internally inconsistent if its members QUOTE each other** —
    cutover_package quotes the e2_e3 token; freezing mixed vintages made the very next
    battery "drift" one line. Freeze from ONE fully-regenerated battery set, never from a
    mixed tree.
55. **A hardcoded provenance line in a freezing tool is future stale prose** — the freeze
    script's own register citation was §1.-122 forever; it is now a REQUIRED --register=
    argument. When a tool writes provenance, make the provenance an input.

## §6 COMMANDS
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_step.sh <TAG>       # full battery ~20 min; READ THE .done ABORT LINES FIRST, THEN MTIMES (trap 43)
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"    # ALL THREE walls (0.013/0.022/0.020)
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'   # refresh ONLY as a register decision; seal in the same commit
```

## §7 NON-NEGOTIABLES
Mark claims `[stated]`/`[inferred]`/`[assumed-absent]`. **Pre-register before editing.**
**Record a kill as fully as a landing.** ⛔ `dynare/` READ-ONLY. ⛔ No ratchet pin moves
without a fresh quoted authorization (§1.-232's delegation is CONSUMED — none stands).
⛔ `theta_dem` LOCKED (Check A). ⛔ The SEALED parity record moves only as a register
decision with `--register=` provenance. ⛔ G10 — declaring "production ready" — is the
principal's alone. ⛔ The human commits — the dirty tree is §1.-231/-232's.
