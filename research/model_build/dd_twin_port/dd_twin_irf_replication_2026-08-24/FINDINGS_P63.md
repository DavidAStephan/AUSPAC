# FINDINGS P63 — STEP 7 under R3 (mining: host speeds, the commodity BAR/GAP split, the time-to-build capacity chain, P52's φ_fo income slice): ✅ LANDED on pass 3, after two harness-side amendments

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P63): c2734cd098ef… | repo-head: d1e7a1f3 | written: 2026-08-24, before P64 launched -->

Rule `DECISION_RULE_P63.md` (+ §4 and §5 amendments written between the passes); evidence
`p63_step/` (pass 1 under `pass1/`, pass 2 under `pass2/`, pass 3 = the landed tree at top level;
twin object 161/82/53/49/301; `p63_code.patch` cumulative). ⚠ The working session crashed after
pass 3's parity re-run completed; `P63.done` was regenerated from the live reports at closeout —
every token identical except PARITY 2, which the re-run (post-restatement) reads `ALL WALLS PASS`
(`P63_parity_rerun.log`, 14:50; the 14:48 capture had raced the re-run and read the stale
`WALL FAILURE` line).

## §1 SCORED

| | outcome |
|---|---|
| P63-A | ✅ every chain wall on pass 3; `MINING BLOCK: PORTED` (`b0_ibm` 0.1269 / `b1_ibm` 0.0742 / `b3_ibm` 0.0986 on `diff(AU_PCOM_L)`; target already production's at `theta_ibm` 0.9949); PARITY 2 `ALL WALLS PASS` on the restated `T_ec = 217` clock (T1 reads the TREND `AU_PCOM_BAR`, exact; the level converges at `lambda_pcom` 0.1; same walls, same tolerances — the T4/T6 class) |
| P63-B | ✅ PF PHASE-2 PASS — terminal fixed point absolute 5.139e-11, CORRECTNESS relres **3.566e-14** (wall 1e-10), with 17 new declared states + the pure-identity lag chain |
| P63-C | `DEFECT 19 → 23`: the pinned `eps_tot_perm/exports_pct` DEFECT **RETIRED** (cert +1.73 @Q200; the `w_x_res·ln_QN_m` capacity leg now has a state to read — predicted); **five appeared, all `eps_tot_perm`** — consumption, dwelling, policy ×2, RER — one object: production closes a permanent ToT boom with consumption **RISING** +0.34 % (the ToT real-income / belief-anticipation object) while the twin books a permanent −0.07 % output gap (potential up via mining capital, consumption down via the φ_fo slice) and its nominal side drifts down. Attributed `consumption-remainder` / P65 financial / P67 belief — all unlanded rows (R3 satisfied). UNPORTED 88 → 84 [housing 6→5, wages 3→2, policy 13→11, financial 8→7, exports 12→13; rest unchanged] |
| P63-D | dims 161/82/53/49/301: endo +20 / exo +1 / param +21 vs the rule's +19/+1/+20 — the §4 amendment added `AU_YHAT_US`'s realized law (`res_AU_YHAT_US` inverts on history; exo→endo plus its AR constant), exactly the delta |
| P63-E | ✅ the eleven battery tokens unchanged; `PF GATES` stays `WALLS MISS — MEASURED, ATTRIBUTED` (W3e's price-PE miss is standing, false at HEAD and at P62 — not a regression) |

## §2 WHAT THE STEP MEASURED (beyond the predictions)

1. **The capacity chain PARKS** (`p63_park_probe.m`, backward model, +10 % trend): `AU_QNM_CYC`
   0.0475 @Q200 with a 3.7e-5/q tail, `AU_IB_M` +9.48 % exact from Q100. The mining model is sound;
   what does not park after the boom is the twin's **nominal side**, and that is the five new
   DEFECTs' object, not mining's.
2. **W1 chain-B's `Inf` was the SEED-ACCEPTANCE criterion, not a solve failure**: the warm seed
   read `ok = false` at relres 3.22e-11 — *inside* the 1e-10 correctness wall — and the exhibit
   fell back to the known-divergent cold guess. §1.-95 applied (`dynatol.f` is a STOPPING rule,
   `relres` the CORRECTNESS test): the exhibit accepts the seed by correctness; chain-B 3.00e-12,
   A-vs-B 1.2e-13.
3. **Two pre-registered restatements, both the T4/T6 class** (walls re-pointed at the object the
   port changed, tolerances untouched): PARITY 2's clock `T_ec` 105 → 217 (the level's `0.9^t`
   convergence is now the binding horizon); W3a/W3b read the TREND `AU_PCOM_BAR`. The §1.-82
   drift control now injects on `res_AU_PCOM_BAR` (the transitory residual would have been a
   permanent-drift category error).

## §3 GUARDS AT CLOSEOUT

Check V **PASS** after adjudication: P63 left the 14 time-to-build constants (`au_g_y`,
`au_w_ttb4..16`) untagged — READ from production per the rule's §1, now pinned `PORTED` in
`provenance_pin.txt` with the tag owed to `blocks/mining.m`'s report writer at its next
regeneration. Check T **PASS** after adjudicating 9 candidates (P58/P60/P61/P63 comment edits;
6 SCOPED, 3 TRUE) and pruning the 2 advisory-stale `phase_attribution` pins. Check X **PASS**
(3 adjudicated EXPECTED). Check W **FAIL-on-drift — expected and correct** while the sealed
record is frozen under R3 (the seal cycle runs once, at final acceptance). `equivalence_pin.txt`
untouched at 14.
