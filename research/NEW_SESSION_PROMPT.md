# ⭐⭐⭐ NEXT SESSION — **THE THREE RULINGS ARE MADE. IMPLEMENT THEM IN ORDER: TREND-ON TERMINAL PE, THEN RE-LAND THE DEMAND CLOSURE WITH THE PRINCIPAL'S RE-PIN, THEN ARM THE SECTOR LEG.**

<!-- repo-head: 1cc38a7e | twin: endo 317 (aux 65) | exo 109 | param 685 | mod_sha1 15cf71c83371 | flags: REGIME=0 | written: 2026-08-31 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*
**The standing multi-session plan is `research/WORKFLOW_dd_twin_PRODUCTION_READY.md`** — this
prompt executes its milestones **P1–P3**; the workflow holds everything after.

## ⛔ THE OBJECTIVES, unchanged and controlling
1. *"a working twin … way more important than irf matching production, maybe production has
   errors!"* — **a production-ready dd-form twin with a PF solver, ECB-BASE style.**
2. *"to the degree possible, replicate production however, we should not be afraid of making
   changes where we think there are technical or economic reasons for changing them."*
3. *"a balanced growth path where everything is growing at our assumed pop+prody rates …
   (to a very small degree of precision) growth in potential is the same as growth in
   value-added is the same as the growth in expenditure."*
`TOTALGAP`/`DEFECT`/`INSIDE`/Check Z are DIAGNOSTICS, not the scoreboard. Ratchets move only
under the explicit principal authorization quoted in P2 below — nowhere else (G7).

## ⚖ THE AUTHORIZATION (2026-08-31, the principal's words — quote when acting on it)
The three open rulings were put to the principal with measured numbers (register §1.-225;
`research/bgp_coherence_2026-08-31/PREREG_R2_DEMAND_CLOSURE.md` RESULTS). The principal ruled:
> *"commit and push, then write a new session prompt.md where you implement your
> recommendations on the rulings (remembering the overall objectives)"*
The recommendations thereby ruled IN:
- **R2 trade → option (a)**: accept the one-leg certificate-band cost of the demand→potential
  closure at full strength (`au_binv_ylev = 0.05/w_qn_nm`, t½ ≈ 46 q) **and re-pin the two
  ratchets to the post-closure values — a principal-authorized re-pin, executed by the
  session, citing this block.**
- **Terminal PE → trend-ON**: derive phase-2's PESTAR on the trend-ON baseline (the twin's
  actual BGP), retiring the trend-off derivation that now runs an unanchored disinflation
  spiral. Affected pinned PF legs are re-recorded citing this block.
- **BGP3 → instrumented, not yet changed**: the gov-capital/fiscal-discount 0.75 seams stay
  watched by the coherence probe; scope only after P1–P3 land.

## §0 STATE AT HANDOVER — verify every line
| | value | re-verify |
|---|---|---|
| head | `1cc38a7e`, pushed | `git log --oneline -1` |
| tree | clean after the docs commit | `git status` |
| ratchets | `TOTALGAP` 99 = pin, `INSIDE` 12 = pin, Check Z 36 (standing S3 debts + `consumption-remainder 1→2` disclosed) | `check_equivalence.py` |
| guards | 11 PASS + A GREEN; X 2 OPEN by design; **U/P/I PASS** (tallies at BGP2 vintage: 70/13, multiplier +0.723, param 685); **W FAIL** (standing, §3C) | the sweep |
| coherence | **WALL ARMED 0.05 %/q, economy pair PASSING at 0.0143**; sector leg reported-not-walled (0.27 — P2's object) | `run_bgp_coherence_probe` |
| ⛔ PF battery | **FAILS at phase-2 on AU_PQ's terminal-PE classification** — P1's object. PF-side reports (`pf_gates_twin`, `pf_monetary_irf`, phase-2) are the **BGP1 vintage**; do NOT quote them as current | `BGP2_pf.log`, the drift profile in the error |
| R2 | **reverted bit-identically** (`R2REV`: no leg changed in verdict/peak/VALUE); revert markers at `business_inv.mod` host + `business_inv.m` | the markers |

## §1 P1 — TREND-ON TERMINAL PE (unblocks everything downstream)
`pf_termpe`'s classifier is DESIGNED to read `gR = drift(AU_ELS_L)` — it fails today only
because phase-2 derives PESTAR on the trend-OFF path (`pf_phase2_probe.m:141`, `initH`,
`res_carry 'none', trend false`) where gR = 0 and the mining chain drifts mechanically
(capex growth 0 < `au_g_km` by construction), producing the measured monotone disinflation
+5.9e-3 → tail −4.6e-3 (the profile prints in the error — re-run to reproduce).
**Implement:** derive PESTAR on the trend-ON baseline (the `init`/`a` map at `:113` — the
twin's actual BGP, where real targets drift at g_y* and nominal at g_y* + π_ss and the
dichotomy is real again). Pre-register: predictions for each of the six hosts' classifications
(real: HH_COR? — check each target's construction; nominal: PQ at g_y*+π_ss...), a kill
clause if any host is still ambiguous at 0.45·gap, and the negative control that the OLD
trend-off derivation still fails (the spiral is real, not fixed by accident).
⚠ §1.-85/§1.-112-era pinned PF legs that recorded trend-off-derived numbers: re-record with
the authorization block cited, do NOT silently overwrite. ⚠ The `aH` trend-off solve can stay
as the pinned historical record where it still solves. Battery `PE1`; then the PF-side reports
regenerate and are current again.

## §2 P2 — RE-LAND THE CLOSURE + THE PRINCIPAL'S RE-PIN
Re-apply exactly what the revert removed (both sites carry markers naming this):
`au_binv_ylev` declared in `business_inv.mod`, the host leg `+ au_binv_ylev*AU_YHAT_NM_DEM(-1)`,
`set_param_value('au_binv_ylev', 0.05 / pprod('w_qn_nm'))` in `business_inv.m` — CALIBRATED,
disclosed, production's own b5_n pattern (`au_pac.mod:2257`). Battery `R2B`. Then:
1. **Score the half-life** (unscored last time — the PF battery was blocked): the W3 park's
   `AU_YHAT_NM_DEM` deviation must DECAY, realized t½ in **30–80 q**; ONE resize licensed,
   a second miss is a kill (PREREG_R2_DEMAND_CLOSURE.md P1 still governs).
2. **Verify the regression is exactly the known one**: `eps_c/business_investment_pct`
   ≈ +0.735 vs cert +0.615 leaving the band; expected `TOTALGAP` 99→100, `INSIDE` 12→11,
   plus the two near-zero govt-consumption sign flips (adjudicate each; they were ±0.01–0.03).
   **Anything BEYOND that predicted set is NOT covered by the authorization — stop and report.**
3. **Execute the principal-authorized re-pin**: `equivalence_pin.txt` TOTALGAP → the measured
   post-closure value, INSIDE likewise, each with a dated comment quoting the authorization
   block above. This is the ONE sanctioned pin move; nothing else moves.
4. Expect the favourable side to reappear (eps_s policy-rate flips toward cert; eps_tot_perm
   capex peak ~Q48) — record it.

## §3 P3 — ARM THE SECTOR LEG, CLOSE THE TRIPLE
With P2 landed, re-run `bgp_coherence_probe`: the sector-VA wedge (0.27 pre-closure) should
SHRINK as the gap closes into potential. Measure, then arm the sector leg's wall at
measured×3 headroom (edit the probe's WALL_TOL block — it documents this exact hand-off).
If the wedge does NOT shrink materially, that is a finding about where the closure's capacity
flows — attribute before touching anything (trap: a ratio is not a contribution).

## §4 THEN — the workflow's queue (do not start these before P1–P3 are sealed)
`WORKFLOW_dd_twin_PRODUCTION_READY.md` §M4+: §3C exhibits (pf_monetary DIRECTION, W3e's
AU_PQ/AU_IB_NM jumpers — diff against `frozen_parity_record/`, on the POST-P1 model), then the
principal re-freezes Check W's record; Check Z's 36 standing adjudications; the teardown
segfault (time-boxed, then accept in writing); BGP3 scoping; porting (§3F, COVERAGE 121/377,
ceiling ≈49 % without the NM deflator) as background.

## §5 ⛔ TRAPS — all of `DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§7 plus the new ones
29. **A cross-block guard firing on a ruled change is the guard WORKING** — upgrade it to
    assert the new invariant (both halves), don't delete it (wages C5, BGP2 run 1).
30. **Verify a control's regex OFFLINE before relaunching a 20-minute battery.** C5b's
    `\([^)]*\)` truncated at nested parens and burned run 2. Python-check the exact file text.
31. **A renamed constant hides in port structs, identity controls and report prose** — run 3
    died on `port_w`'s `au_g_y` and the D2/C3 constants. Grep the WHOLE block pipeline
    (.mod, .m, report fprintf) for the old name before declaring the rename done.
32. **Two derivations of "the same" rate can differ** — `au_g_km`'s g_LSUP (dbase_updated,
    0.3747) vs twin_baseline's (dbase_full, 0.3810): +0.0035 %/q residual QNM_CYC drift,
    inside tolerance, DISCLOSED. If it ever matters, unify the read, don't retune.
33. **Print diagnostics INTO a wall's error message** — the drift profile made a failing
    battery run the measurement itself (pf_termpe). A wall that fires without naming its
    object burns a run per question.
34. **The .done token block is the truth; head tokens can be stale from the previous run**
    (BGP2 runs 1–3 showed PASS heads over ABORTED tails). Read the abort lines FIRST.
35. **An approximation's miss is not an implementation's miss** — P3's ±0.02 was my
    constant-excess formula; the seam assert (<1e-9) is the implementation check. Write kill
    clauses on the MECHANICAL check where one exists, not on arithmetic you did in prose.

## §6 COMMANDS
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_step.sh <TAG>       # full battery ~20 min; wait on dd_twin/<TAG>.done
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"        # PF half alone
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"  # the ruling's triple
matlab -batch "run('dd_twin/probes/run_bgp_split_probe.m')"
python3 dd_twin/aux/diff_legs.py <before.csv>   # LEG VERDICTS, never totals
```

## §7 NON-NEGOTIABLES
Mark claims `[stated]`/`[inferred]`/`[assumed-absent]`. **Pre-register before editing** with
predictions, kill clauses, a control shown to FAIL. **Record a kill as fully as a landing**
(the R2 kill + bit-identical revert is the worked example). **Honour the stopping rule you
wrote.** ⛔ `dynare/` READ-ONLY. ⛔ No pin moves outside §2.3's single authorized act.
⛔ `theta_dem` stays LOCKED (Check A). ⛔ The human commits — EXCEPT a session may commit+push
when the principal instructs it in-session, as on 2026-08-31.
