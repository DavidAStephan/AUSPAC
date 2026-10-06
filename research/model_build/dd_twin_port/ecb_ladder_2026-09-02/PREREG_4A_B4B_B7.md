# PREREG — **LADDER ROWS 4a-B4b + 4a-B7: Check MJ's scope widens from `_component[12]` to every numbered component (consumption's c3/c4/c5, 54 lines, join the check) and the dwelling.mod AU_HD_GAP prose is corrected; `consumption_joint_mce.mod` is restored to the PF-of-record fin-OFF form on every non-error rb3a path (a sidecar stamp, never a byte in the .mod) and Check MF is built to guard it.**

<!-- python3 dynare/aux/model_facts.py --stamp: <!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 --> -->
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: f7e52ca8 (§1.-308..-311 TIERED LADDER DAY 1, tree CLEAN at task start) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- twin BEFORE (battery of record L32B): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_4A_B4B_B7.csv + biphasic_legs_BEFORE_4A_B4B_B7.csv (copied at task start, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_4a_b4b_b7/ (check_minted_loadings.py, minted_loadings_verdicts.txt, minted_loadings_pin.txt, dwelling.mod, build_joint_mce.m, rb3a_probe.m, run_guard_sweep.sh, .gitignore, consumption_joint_mce.mod at HEAD f7e52ca8) -->
<!-- STAGE SPEC: STAGE_SPEC_4A_B4B_B7.md (analyst Opus; orchestrator V1-checked -- correction: P10's Check O counts are read from the LIVE token, 27/64 -> 29/64, not 28/64) -->

## §0 THE OBJECT

**A. Check MJ's scope (row 4a-B4b).** `dd_twin/aux/check_minted_loadings.py`:
- `:85` `LINE_PAT = re.compile(r'^h_pac_([a-z_0-9]+)_var_([A-Z0-9_]+)_lag_1\s*=\s*([-\d.eE+]+);')` [stated]
- `:103-109` assigns `component1`/`component2` to vectors and **skips + counts** `_component[3-9]` [stated]
- `:151-153` a finding = a state whose **best ratio over all vectors** (`best[st]`, a max) is `< REL_THRESH = 1e-3`; ratio = |coef| / largest **same-unit-class** |coef| in that vector; a vector whose same-class dominant is 0.0 contributes no ratio at all (`:142`) [stated]
- `:226-228` a verdict line for a state that is no longer a finding prints `no longer weightless -- verdict line is stale, remove it` and does **not** fail [stated]
- `:171-191` Section 2 = the exactly-zero SET ratchet over `minted_loadings_pin.txt` (99 entries, lines 6-104) [stated]
- `:260-262` `fail = findings or new or gone`; under `--repin`, `fail = findings` only [stated]

The out-of-scope data, verbatim (`dd_twin/simulation/estimation/consumption/parameter-values.inc`):
- `:114` `h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1 = 0.1434602626031178;` -- **percent** class; the ONLY non-zero loading in component5, its own vector's percent dominant [stated]
- `:101` `h_pac_consumption_component4_var_AU_YH_RATIO_lag_1 = 0.08853166091318004;` -- **fraction** class; component4's fraction dominant (next largest `AU_YHAT_NM` 0.02067) [stated]
- `_component[3-9]_var_` occurs **54 times, in consumption's `.inc` only**; no other block has components beyond 2; mining has one `simple` vector [stated]

Unit classes are unchanged; components 3/4/5 introduce **no new state name** (the same 18 states as c1/c2), so `assert_class_completeness` cannot newly ABORT [stated].

**B. The prose (row 4a-B4b(iv)).** `dd_twin/blocks/dwelling.mod:315-316` claimed both `AU_I_GAP` and `AU_HD_GAP` "predict" while no longer decomposing the target. Measured falsifier: `dwelling/parameter-values.inc:41,60` both give `h_pac_ih_component1|2_var_AU_HD_GAP_lag_1 = 0;` -- AU_HD_GAP predicts **nothing** in either component. AU_I_GAP does (`:63` -0.003563276) [stated].

**C. The two producers (row 4a-B7).** `dd_twin/model/build_joint_mce.m` writes `dst = dd_twin/model/consumption_joint_mce.mod` (`:90`, `:207`). `FIN_DEFAULT = false` (`:62`); `opts.fin` true rewrites exactly one line to Form A (`:158-176`).
- fin-OFF producers: `pf_exhibit_setup.m:60` and ~18 `pf_*` probes calling `build_joint_mce()` bare [stated]
- Form-A producers: `rb3a_probe.m:52` (after `:48`'s OFF build; **no restore** before this stage) and `rb3a_termcond_probe.m:16` [stated]
- `run_step.sh:14-15` runs the PF battery first, rb3a second -- the battery ends with Form A on disk. `README.md:1446-1460` instructs the opposite order; code and doc disagree [stated]
- HEAD's committed copy was **Form A** at task start: `consumption_joint_mce.mod:2045` contained `(1/40)`, sha1 `3f215fe3e871`, git-clean [stated; orchestrator-verified 2026-09-04 night].
- **`rb3a_probe.m:50-51,56-57` is the constraint that decides B7's form**: `k0a = strcmp(txtOff, txtRef)` against the ARCHIVE copy, `k0b = (ndiff == 1)` between OFF and ON texts. Any provenance line inside the `.mod` carrying a time or producer name breaks `k0a`; any line encoding the FORM breaks `k0b` [stated]

**Sealed-record check:** `dd_twin/parity/frozen_parity_record/MANIFEST.txt` seals eleven report `.txt` files and one `consumption_joint.mod` sha256. `consumption_joint_mce.mod` is **NOT** in the sealed manifest, and no file under `dd_twin/aux/` mentions it -- **no guard hashes it**. Row 4a-B7 is **NOT blocked on R6/R12** [stated; orchestrator-verified].

**What this stage does NOT change:** no `.mod` equation, no parameter, no mint file, no `h`-vector value, no `equivalence_pin.txt` row, no Check H identity, no `REL_THRESH`, no `FIN_DEFAULT`, no run_step.sh ordering. `mod_sha1` of `consumption_joint.mod` is `git hash-object` of the generated file, and block comments do not reach it.

⚠ **TRAP, load-bearing:** `export_twin_model_object.m:57-66` ABORTS `UNREGENERATED` if any `dd_twin/blocks/*.mod` is newer than `consumption_joint.mod`. A comment-only touch of `dwelling.mod` therefore **requires** a `build_joint` re-run (inside `run_pilot.m:199`), after which the bytes must be identical.

## §1 THE CHANGE (algebra: none beyond the regex; B7 is a decision)

**E1 (B4b, scope).** `check_minted_loadings.py:103-109` replaced with a single `_component(\d+)$` capture (`comp = mc.group(1)` if it matches, else `None`); the counter now counts **matched** lines, not skipped ones.

**E2 (B4b, scope completeness becomes an assertion).** After `load_vectors`, assert `n_matched == sum(len(t) for t in vectors.values())`; on mismatch, `ABORT: <n> h_pac_* loading line(s) matched no vector` and `sys.exit(2)`. Header line becomes `component lines out of scope: 0 (scope = _component[0-9]+, row 4a-B4b)`.

**E3 (B4b, per-finding provenance).** For each Section-1 finding, print, indented, **every** vector the state appears in: `<vector> coef <±%.6e> ratio <%.3e | n/a (no same-class dominant in this vector)>`.

**E4 (B4b, verdicts).** `minted_loadings_verdicts.txt`: **DELETE** the `AU_TAU_PAYG_GAP` and `AU_YH_RATIO` lines and re-file them as a `#`-comment history block (`load_verdicts` skips `#`). Keep `AU_I_GAP_LAG` and `AU_HD_GAP` verbatim.

**E5 (B4b, pin).** `python3 dd_twin/aux/check_minted_loadings.py --repin`, reason: *the set grew by the three consumption components the scope now reads; no channel was switched on or off.*

**E6 (B4b, prose).** `dwelling.mod:315-316` replaced with the AU_I_GAP/AU_HD_GAP correction (verbatim in the spec, E6). Comment-only; `mod_sha1` predicted unchanged (P7).

**E7 (B7) -- THE DECISION.** Take **(C) = (B) + a derived-form guard, with the provenance stamp in a SIDECAR, not in the `.mod` bytes**: (1) (B) removes the defect at its source -- the on-disk/committed copy is always the PF-of-record fin-OFF form; (2) (A) as written cannot be built without rewriting a kill rung: a `PRODUCER`/`built <time>` line breaks `k0a`, a `FORM:` line breaks `k0b` -- weakening K0's arithmetic to buy a comment is a worse trade than not writing it; (3) the FORM is already derivable from the file itself (`classifyMceForm`, `pf_gn_wedge_probe.m:996`); the sidecar carries producer + time for the **reader only**, never trusted for the form; (4) the tracked `.mod` changes **once**, Form A -> fin-OFF (a restoration, not a new form); nothing hashes it, no R6/R12 block.

**E8 (B7, single producer).** `rb3a_probe.m`, immediately before the verdict print (after the last use of `bOn`): a `bOff2 = build_joint_mce(struct('fin', false))` restore + an assert against `txtOff` + `frep('B7 RESTORE: ...')`. Runs on every non-error path. Disclosed limit: an ERROR-path abort still leaves Form A on disk; E9 catches that.

**E9 (B7, the guard).** New MATLAB-free `dd_twin/aux/check_mce_form.py` -- Check MF, token `CHECK MF (MCE form): PASS|FAIL -- ...`.
- **S1** derives the on-disk form from the `AU_I10Y_GAP` line; derives the declared form by reading `FIN_DEFAULT = (true|false);` from `build_joint_mce.m:62` (never typed). Disagreement -> FAIL, naming the other-form producer.
- **S2** sidecar `dd_twin/model/consumption_joint_mce.PRODUCER.txt`, written by `build_joint_mce` beside `:207` (one line: `PRODUCER <caller> | FORM fin-OFF|Form-A | SOURCE mod_sha1 <12> | ANCHOR on|off | built <ISO>`), gitignored. Present + disagreeing FORM -> FAIL. Absent -> WARN, never FAIL.
- **S3** prints the file's `git hash-object` and HEAD's, informational.
- Wired into `run_guard_sweep.sh` `GUARDS[]` immediately after the `check_minted_loadings # MJ` entry.

⚠ **S1 FAILS on today's tree** (HEAD is Form A while `FIN_DEFAULT` is false). That is the pre-state measurement the row exists to close, not a control failure. It turns PASS when the L33A battery regenerates fin-OFF.

## §2 PREDICTIONS

| # | prediction | band |
|---|---|---|
| P1 | MJ header: `vectors examined: 14`; `states classed:` byte-identical to L32B's | exact |
| P2 | out-of-scope count `54 -> 0`; E2's assert holds | exact |
| P3 | Section-1 findings `4 -> 2`, exactly `{AU_I_GAP_LAG, AU_HD_GAP}`; `AU_TAU_PAYG_GAP` best ratio `1.000` in `consumption_c5`, `AU_YH_RATIO` best `1.000` in `consumption_c4` | exact |
| P4 | `minted_loadings_pin.txt` `99 -> 123`: `consumption_c3` (4: AUX_DIFF_10, AU_I_GAP_LAG, AU_TAU_PAYG_GAP, AU_YH_RATIO), `consumption_c4` (3: AUX_DIFF_10, AU_I_GAP_LAG, AU_TAU_PAYG_GAP), `consumption_c5` (17: all 18 states except AU_TAU_PAYG_GAP) | exact, ±0 |
| P5 | near-miss block gains exactly one line: `consumption_c4 AU_S_GAP ratio 1.3634e-03`, NOT the global best | ratio ±1e-7 |
| P6 | MJ's sweep line byte-identical to L32B's after repin: `CHECK MJ: PASS (0 unexplained finding(s), 0 new zero, 0 un-zeroed)` | exact |
| P7 | `dwelling.mod` comment edit ⇒ `consumption_joint.mod` byte-identical, `mod_sha1 6d584195df63` unchanged, endo/exo/param unchanged, 0 of 145 legs move | exact |
| P8 | `consumption_joint_mce.mod` sha changes exactly once: `3f215fe3e871 -> <new>`; `:2045` returns to `AU_I10Y_GAP = au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;` | exact |
| P9 | rb3a token unchanged vs L32B; PF `pf_termpe` own-rate lines unchanged; PILOT ALL PASS | tokens exact |
| P10 | guard sweep gains exactly one line, `check_mce_form  CHECK MF (MCE form): PASS`; Check O moves from the LIVE pre-battery count (32/64 at head edba5d55, after the five provisional rulings) by exactly the two rows LANDED -> 34/64 (REWRITE-1: the typed 27/64 was stale); every other sweep line byte-identical | exact |

**P4b -- the fragile pairs, READ FROM THE LIVE `dd_twin/parity/biphasic_legs.csv` (byte-identical to `biphasic_legs_BEFORE_4A_B4B_B7.csv`) at verifier read (a), 2026-09-05 (REWRITE-1: the first draft typed the L28B-vintage 0.993 for `eps_tot_perm/unemployment_*`; today that pair reads 0.8838 and is DORMANT in the FRAGILE pin).** No leg is re-scored by either row (P7). Pairs with `twin_lobe_ratio` >= 0.95 (the row-0.7 KNIFE-EDGE definition): `eps_g/unemployment_rate_pp` twin_lobe_ratio 0.9775, `t1b_sign_ok` 1, label none; `eps_g/unemployment_gap_pp` twin_lobe_ratio 0.9775, `t1b_sign_ok` 1, label none. Pairs with `cert_lobe_ratio` >= 0.95 (the certificate's own two-lobe shape, informational): `eps_s/business_investment_pct` cert_lobe_ratio 0.9715 (t1b 1); `eps_g/business_investment_pct` cert_lobe_ratio 0.9878 (t1b 1); `eps_g/govt_investment_pct` cert_lobe_ratio 0.9785 (t1b 1). All carried forward unchanged; the DIGEST must re-read both columns after L33A. Clause 3 predicted **VACUOUS** (no leg re-scored).

## §3 CONTROLS

- **C1** (both-ways scope control): scratch copy, `h_pac_consumption_component2_var_AU_QM_GAP_lag_1 = 1e-12` (c3/c4 intact, c1 already 0); PRE (old scope) must report AU_QM_GAP weightless, POST (widened) must not.
- **C2** (positive): clean-tree post-edit findings = exactly `{AU_I_GAP_LAG, AU_HD_GAP}`; E3 shows AU_HD_GAP at 0.0 in both dwelling components.
- **C3** (MJ's four originals): C5 synthetic zero (`AU_PIW_GAP = 0` in prices ⇒ UNEXPLAINED + FAIL); C6 every-vector rule (AU_QM_GAP not reported on the clean tree); C7 ratchet both ways; C8 class completeness (fake `AU_FOO` ⇒ ABORT). All on scratch copies.
- **C4** (E2 seen to fail): drop one component4 line from the vector assignment while still counting it matched ⇒ reconciliation assert must ABORT.
- **C5** (regeneration): after the `dwelling.mod` edit, `build_joint` + compile; `git hash-object dd_twin/model/consumption_joint.mod == 6d584195df63...`, `git diff --stat` empty on it.
- **C6** (mis-stamp): hand-write a sidecar `FORM Form-A` beside a fin-OFF `.mod` ⇒ Check MF FAIL (S2). Restore.
- **C7** (wrong form on disk): `build_joint_mce(struct('fin',true))` by hand ⇒ Check MF FAIL (S1), naming rb3a; rebuild fin-OFF ⇒ PASS. Retrospective: S1 fails on the pre-state tree, unaided.
- **C8** (the restore is real): in the L33A `rb3a` log, `B7 RESTORE` present, assert did not trip, post-battery on-disk form fin-OFF (Check MF PASS in the same sweep).
- **C9** (whole stage, §8.1 separator): `legs compared: 145` + fresh equivalence run stamp; the guard-sweep FAILING set may not grow except by Check MF's first (pre-fix) FAIL.

## §4 KILL CLAUSES -- WRITTEN BEFORE THE BATTERY

1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS / **an own-rate REFUSAL on ANY host (`AU_IB_NM`, `AU_IH`, `AU_PQ_NM`)** ⇒ **REVERT** (delete `check_mce_form.py`, restore `check_minted_loadings.py`, `minted_loadings_{pin,verdicts}.txt`, `run_guard_sweep.sh`, `rb3a_probe.m`, `dwelling.mod`, `build_joint_mce.m`, and `git checkout --` the MCE `.mod`). No model equation is edited, so a clause-1 trip means the BASELINE moved and the stage stops for diagnosis.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT** (predicted: none; no leg is re-scored).
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (on a net-positive count too), with these pre-registered qualifications, pasted VERBATIM from `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_4C_CG_K.md:145-146`:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **The R8 block IS IN FORCE for this stage and does NOT empty at it** (only a register entry empties it; Phase 3 / Tranche B is where `eps_pibar_au/real_exchange_rate_pct` is licensed).
4. Any control (C1-C9) fails ⇒ **STOP**. (Check MF's pre-fix S1 FAIL is the measured pre-state, not a control failure.)
5. Check **H** -- no row is OWNED by this stage; any Check H row moving ⇒ fix the construction, never the pin, and treat it as evidence the baseline moved.

**NOT PROPOSED, SAID PLAINLY.** `REL_THRESH` stays `1e-3`. `FIN_DEFAULT` stays `false` (flipping it is row 4b-M2, BLOCKED on M1/R1). `run_step.sh`'s leg order is not reordered. No `.mod` equation, no coefficient, no mint, no re-scoring of any leg, no re-opening of any closed item.

Battery **`L33A`** (orchestrator's, item 10 of the spec's §5 build list). This document covers §0-§4 only, per the spec's own note that §5 (OUTCOME) and DOCS follow a LAND verdict.

## §5 OUTCOME (2026-09-05, battery `L33A`; register §1.-317) -- LAND

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `vectors examined: 14`; `states classed:` line unchanged | 14; unchanged | **HIT** [stated-coder] |
| P2 | out-of-scope `54 -> 0`; reconciliation assert holds | 0; holds | **HIT** [stated-coder] |
| P3 | findings `4 -> 2`, exactly `{AU_I_GAP_LAG, AU_HD_GAP}`; E3 provenance shows AU_HD_GAP 0.0 in both dwelling components | exactly those two; `dwelling_c1 n/a` / `dwelling_c2 0.000e+00` | **HIT** -- and this is the measured ground for E6's prose fix [stated-coder] |
| P4 | pin `99 -> 123` (+24: c3 4 / c4 3 / c5 17), 0 removed, names as listed | 99->123, +24, 0 removed, names = P4 | **HIT** [stated-coder] |
| P5 | one new near-miss line `consumption_c4 AU_S_GAP 1.3634e-03` (±1e-7), tagged NOT-global-best | `1.363398e-03` | **HIT** (|Δ| 2e-9) [stated-coder] |
| P6 | MJ sweep line byte-identical | `CHECK MJ: PASS (0 unexplained finding(s), 0 new zero, 0 un-zeroed)` -- `L33A.done:54` | **HIT** [stated] |
| P7 | comment edit ⇒ `consumption_joint.mod` byte-identical, `mod_sha1 6d584195df63`, 0 of 145 legs | `L33A.done:34` counts+sha unchanged; `git diff --stat` EMPTY; `equivalence_legs.csv` **byte-identical** to `_BEFORE_4A_B4B_B7.csv` | **HIT** [stated] |
| P8 | MCE `.mod` sha changes exactly once (`3f215fe3e871` -> new), `:2045` back to the perceived law, one `M` | exactly one `M`, the `:2045` line; sidecar `PRODUCER pf_exhibit_setup | ... | built 2026-09-05T07:58:41` (the M1 probe's PF leg rebuilt it after the battery; bytes unchanged, hash == rb3a's K0 archive) | **HIT** -- and the sidecar is the evidence the committed bytes came out of the battery's own build, not a hand-edit [stated] |
| P9 | rb3a token unchanged (K0 untouched); three `pf_termpe` own-rate lines unchanged; PILOT ALL PASS | `L33A.done:27` `RB3A PROBE: PASS through K6`; `L33A_pf.log:525-528` AU_IB_NM 0.020 / AU_IH 0.173 / AU_PQ_NM 0.000, all **OWN**, byte-identical to L32B; `:14` PILOT ALL PASS | **HIT** [stated] |
| P10 | sweep gains exactly ONE line (MF PASS); Check O moves; **every other line byte-identical** | 56 vs 55 lines, `check_mce_form CHECK MF (MCE form): PASS`; Check O `26/63 -> 32/64` (= the rewritten P10's pre-docs value; **35/64, 14 OPEN, 10 BLOCKED after these docs**, three rows flipping: 4a-B4b, 4a-B7 OPEN->LANDED, 1.8 BLOCKED->LANDED); **one further move: `CHECK X: 1 OPEN/FAIL -- S4:beta_ct` -> `CHECK X: PASS (19 adjudicated EXPECTED)`** | **HIT with one exception, ATTRIBUTED** -- row 1.8's DISCLOSURE closing (Check X's verdict file, not the model) |
| P4b | twin lobe ratio ≥ 0.95 only `eps_g/unemployment_{rate,gap}_pp` 0.9775, `t1b_sign_ok 1`; no leg re-scored | `biphasic_legs.csv` **byte-identical** to `_BEFORE_4A_B4B_B7.csv` | **HIT** -- clause 3 vacuous by byte-identity |

**VERDICT: LAND** -- row 4a-B4b LANDED, row 4a-B7 LANDED, row 1.8 LANDED (DISCLOSURE) on `L33A`. No clause tripped; the only unpredicted token move (Check X) is attributed to row 1.8's own DISCLOSURE.

**Verifier read (a)** (prereg + diff, before the battery), 2026-09-05: **STOP** twice, both **REWRITE-1**'d in place -- P10's typed Check O pre-battery count (`27/64`) was stale against the LIVE head-`edba5d55` count of `32/64` after the five provisional rulings, corrected; P4b's typed `eps_tot_perm/unemployment_*` lobe ratio (`0.993`, an L28B-vintage number) was stale against the live `biphasic_legs.csv` reading of `0.8838` (DORMANT in the FRAGILE pin), corrected. Both corrections are carried in §3/P10 and §3/P4b above. Re-read: **PASS**.

**Verifier read (b)** (adjudication + digest, before LAND), 2026-09-05: **PASS**, with five corrections carried into the docs pass (the sidecar producer/timestamp after the M1 probe's PF leg rebuild; the Check X/O token moves cited to commit `edba5d55` and `twin_structure_pin.txt:154`, not a "twin_structure_verdicts" file; Check O read as **35/64, 14 OPEN, 10 BLOCKED** after these docs; the stale `rb3a_probe.m:43`/"eleven" references corrected; and the ~30 regenerated report/mint `.txt` files noted as battery regeneration).
