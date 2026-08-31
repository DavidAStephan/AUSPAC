# ⭐⭐⭐ NEXT SESSION — **S10 IS LANDED AND OBJECTIVE 3 IS DONE: THE TRIPLE READS 0.0005 / 0.0072 / 0.0066 %/q, ALL THREE PAIRS WALLED AT 3× MEASURED, 0-ABORT BATTERY, RATCHETS AT PIN. WHAT REMAINS IS S3 (§1: the exhibit chain + the SHARPENED AU_PQ/ULC classifier lead) AND THE RECORDED OUT-OF-SCOPE LEADS (§2).**

<!-- repo-head: 7a77744e + the §1.-230 session (uncommitted, awaiting the principal's commit) | twin: endo 317 (aux 65) | exo 112 | param 680 | mod_sha1 53eca10626e7 | flags: REGIME=0 | written: 2026-08-31 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*
**The standing plan is `research/WORKFLOW_dd_twin_PRODUCTION_READY.md`** — S1 §1.-228,
S2 §1.-229, S10 §1.-230 all LANDED. Full record: `research/bgp_coherence_2026-08-31/`
(PREREG_S1_WDR_SEAM.md, PREREG_S2_IAD_SEAM.md, PREREG_S10_ONE_RATE.md — preregs + scored
RESULTS).

## ⛔ THE OBJECTIVES, unchanged and controlling
1. A production-ready dd-form twin with a PF solver, ECB-BASE style.
2. Replicate production; deviate only on pre-registered technical/economic grounds.
3. ✅ **DONE (§1.-230)** — g(potential) = g(VA) = g(expenditure) *"to a very small degree
   of precision"*: **0.0005 / 0.0072 / 0.0066 %/q**, every component within 0.004 of
   g_y* = 0.5560, ALL THREE pairs walled (economy 0.013, sector 0.022, transition 0.020).

## §0 STATE AT HANDOVER — verify every line
| | value | re-verify |
|---|---|---|
| head/tree | `7a77744e` (§1.-229 committed) + the §1.-230 session uncommitted. The human commits | `git status` |
| S10 | the demand identity's ONE rate is the varexo `AU_G_QNM` (%/q, /100 bridges; history ≡ production's 0.75 bit-identical, projection g_y* under `qnm_dedrift_mode` 'bgp' default, Check U-registered); `au_g_qnm` RETIRED; seam + one-rate-premise asserts in `supply.m`; the OTHER g_j stay (prereg §2's STAY rows: host anchors, fiscal pairings, accumulation constants) | seam probe S10/NC-S10 rows |
| PF | BATTERY CLEAN — 0 aborts, phase-2 PASS, terminal relres 1.3e-15, reports FRESH. Standing: pf_monetary DIRECTION (8-of-8 comparators), pf_e2_e3 VOID, W3e 2 hosts, Check W — all S3's | tokens + MTIMES (trap 43) |
| coherence | **ALL THREE WALLS ARMED AND PASS**: economy 0.0005 < 0.013, sector 0.0072 < 0.022, transition 0.0066 < 0.020 (armed at S10 = 3× measured); PB-7 gap drift +0.0038 | `run_bgp_coherence_probe` |
| ratchets | TOTALGAP 99 = pin, INSIDE 12 = pin, Z 36 standing, ESCALATED 7; S10A: 114 value moves, 0 flips, 0 verdict transitions; equivalence category line ≡ S2A's | `check_equivalence.py`, `diff_legs` |
| guards | 12 PASS (incl. U, I) + A GREEN; X 2 by design; W FAIL (standing, S3) | the sweep |
| leads (recorded, not chased) | **AU_PQ gObs 0.361 → 0.683 of the 0.45 wall** (PF drift 1.3732e-02; `au_pq_ygap_sr` reads the now-de-drifted gap LEVEL — the §1.-228(4) ULC-classifier-menu lead, SHARPENED: its BGP-coherent drift is `au_pi_ss/100` = 6.25e-03, absent from pf_termpe's {real, nominal} menu); AU_N 0.622 unchanged; fiscal de-drift flow-gap class (S7's packet); the NMK identity's miniature READD non-homogeneity (`au_g_y·w_qn_nmk`, outside every wall); the economy wall's optional re-arm (26× measured) | `S10A_pf.log` gObs prints |
| dead ends (do not re-open) | moving `au_g_world`'s VALUE (28×-fence); slowing `AU_WDR_L`'s projection (§1.-84); R2 closure; the capital-transition story; per-leg g_j rates (the one-rate premise is ASSERTED in supply.m — production's g_j are one rate) | §1.-226..-230 |

## §1 S3 — the §3C exhibit chain (the next object)
pf_monetary DIRECTION (frozen record as a LEAD — diff against `frozen_parity_record/`),
W3e's two hosts (diagnostics in `pf_gates_twin_report.txt`), pf_e2_e3's k-leg VOID, and the
**AU_PQ/ULC classifier lead, now sharpened by S10's measurement** (giving `pf_termpe` the
ULC-class rate `au_pi_ss/100` is a change to P1-SEALED machinery — present it as a packet
with the S10A numbers: PF drift 1.3732e-02 vs gN 1.1810e-02, distance 0.683 of wall).
Check W re-freeze (S4) follows S3. On S3's completion the production-readiness exit
checklist (workflow M9-M10) is next.

## §5 ⛔ TRAPS — all of `DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§7, driver-29..48, plus:
49. **`@name` in MATLAB names a FUNCTION, not the workspace's anonymous handle** —
    `cellfun(@pprod, …)` aborted S10A run 1 where `cellfun(pprod, …)` was meant. When the
    helper is an anonymous function variable, pass the VARIABLE.
50. **A de-drifted gap LEVEL is a live driver, not just a diagnostic** — S10 flattening
    AU_YHAT_NM_DEM's drift moved every host that reads it (economy pair 8× better,
    AU_PQ's PF margin worse): predict the FEEDBACK of an identity repair through the
    gap's readers, not just the identity's own row.

## §6 COMMANDS
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_step.sh <TAG>       # full battery ~20 min; READ THE .done ABORT LINES FIRST, THEN MTIMES (trap 43)
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"    # ALL THREE walls (0.013/0.022/0.020)
matlab -batch "run('dd_twin/probes/run_bgp_sector_seam_probe.m')"  # seam decomposition + S1/S2/S10 + NC rows
python3 dd_twin/aux/diff_legs.py <before.csv>   # LEG VERDICTS, never totals — snapshot equivalence_legs.csv FIRST
grep "pf_termpe:" dd_twin/<TAG>_pf.log          # the terminal-PE margins, printed on SUCCESS
```

## §7 NON-NEGOTIABLES
Mark claims `[stated]`/`[inferred]`/`[assumed-absent]`. **Pre-register before editing**
(predictions, kill clauses, a control shown to FAIL). **Record a kill as fully as a
landing.** **Honour the stopping rule you wrote.** ⛔ `dynare/` READ-ONLY. ⛔ No ratchet pin
moves without a fresh quoted authorization (none stands). Wall re-arming tighter after a
repair is executable with disclosure; widening is the principal's (the walls sit at
0.013/0.022/0.020 — measured×3, §1.-230(6)). ⛔ `theta_dem` stays LOCKED (Check A). ⛔ The
human commits — the dirty tree is §1.-230's.
