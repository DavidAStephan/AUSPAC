<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: f7e52ca8 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# STAGE SPEC — ladder rows 4a-B4b + 4a-B7 (two INSTRUMENT rows, one spec, one closing battery `L33A`) — analyst (Opus); orchestrator V1-checked (correction: P10's Check O counts are read from the LIVE token — the ledger already stands at 27/64 after §1.-310 and the 4a-B7 filing, so a LAND of both rows predicts 29/64, not 28/64)

Prepared 2026-09-04. Twin state: `endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63`, battery of record **L32B**, head `f7e52ca8`, tree clean. No model equation, no coefficient, no pin except the two this spec names. Marks: `[stated]` = read from code/data below; `[inferred]` = derived; `[unverified]` = the analyst had no Bash and could not run git — the orchestrator verified: `consumption_joint_mce.mod` occurs 0 times in `dd_twin/parity/frozen_parity_record/MANIFEST.txt` and in no file under `dd_twin/aux/`; `rb3a_probe.m:49/51/57` carry `txtOff`/`k0a`/`k0b`; `build_joint_mce.m:62` `FIN_DEFAULT = false`.

---

## §0 THE OBJECT

**A. Check MJ's scope (row 4a-B4b).** `dd_twin/aux/check_minted_loadings.py`:
- `:85` `LINE_PAT = re.compile(r'^h_pac_([a-z_0-9]+)_var_([A-Z0-9_]+)_lag_1\s*=\s*([-\d.eE+]+);')` [stated]
- `:103-109` assigns `component1`/`component2` to vectors and **skips + counts** `_component[3-9]` [stated]
- `:151-153` a finding = a state whose **best ratio over all vectors** (`best[st]`, a max) is `< REL_THRESH = 1e-3`; ratio = |coef| / largest **same-unit-class** |coef| in that vector; a vector whose same-class dominant is 0.0 contributes no ratio at all (`:142` `not dom.get(cl)`) [stated]
- `:226-228` a verdict line for a state that is no longer a finding prints `no longer weightless -- verdict line is stale, remove it` and does **not** fail [stated]
- `:171-191` Section 2 = the exactly-zero SET ratchet over `minted_loadings_pin.txt` (99 entries, lines 6–104) [stated]
- `:260-262` `fail = findings or new or gone`; under `--repin`, `fail = findings` only [stated]

The out-of-scope data, verbatim (`dd_twin/simulation/estimation/consumption/parameter-values.inc`):
- `:114` `h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1 = 0.1434602626031178;` — **percent** class; it is the ONLY non-zero loading in component5, so it is its own vector's percent dominant [stated]
- `:101` `h_pac_consumption_component4_var_AU_YH_RATIO_lag_1 = 0.08853166091318004;` — **fraction** class; it is component4's fraction dominant (next largest `AU_YHAT_NM` 0.02067) [stated]
- `_component[3-9]_var_` occurs **54 times, in consumption's `.inc` only**; no other block has components beyond 2; mining has one `simple` vector [stated]

Unit classes are unchanged (`CLASS`, `:67-76`); components 3/4/5 introduce **no new state name** (the same 18 states as c1/c2), so `assert_class_completeness` cannot newly ABORT [stated].

**B. The prose (row 4a-B4b(iv)).** `dd_twin/blocks/dwelling.mod:315-316`:
```
  // ⚠ AU_I_GAP and AU_HD_GAP remain COMPANION MEMBERS — they predict, they just no longer
  // decompose the target.
```
Measured falsifier: `dwelling/parameter-values.inc:41` and `:60` both give `h_pac_ih_component1|2_var_AU_HD_GAP_lag_1 = 0;` — AU_HD_GAP predicts **nothing** in either component. AU_I_GAP does (`:63` −0.003563276) [stated].

**C. The two producers (row 4a-B7).** `dd_twin/model/build_joint_mce.m` writes `dst = dd_twin/model/consumption_joint_mce.mod` (`:90`, `:207`). `FIN_DEFAULT = false` (`:62`); `opts.fin` true rewrites exactly one line to Form A (`:158-176`).
- fin-OFF producers: `pf_exhibit_setup.m:60` (the PF battery / every §6.2-§6.5 exhibit) and ~18 `pf_*` probes calling `build_joint_mce()` bare [stated]
- Form-A producers: `rb3a_probe.m:52` (after `:48`'s OFF build; **no restore**) and `rb3a_termcond_probe.m:16` [stated]
- `run_step.sh:14-15` runs the **PF battery first, rb3a second** — so the battery ends with Form A on disk. `README.md:1446-1460` instructs the opposite order ("RUN IT BEFORE THE PF BATTERY, NEVER AFTER"); code and doc disagree [stated]
- HEAD's committed copy is **Form A**: `consumption_joint_mce.mod:2045` contains `(1/40)`, and `au_i10y_i0` survives only at `:457`/`:1287` (declaration/value), not in the equation [stated]. HEAD sha1 `3f215fe3e871`, git-clean (orchestrator-verified 2026-09-04 night).
- **`rb3a_probe.m:50-51,56-57` is the constraint that decides B7's form**: `k0a = strcmp(txtOff, txtRef)` against the ARCHIVE copy, and `k0b = (ndiff == 1)` between the OFF and ON texts. Any provenance line inside the `.mod` that carries a time or a producer name breaks `k0a` on every run; any line that encodes the FORM breaks `k0b` [stated]

**Sealed-record check:** `dd_twin/parity/frozen_parity_record/MANIFEST.txt` seals **eleven report `.txt` files** (`:16-26`) and one `consumption_joint.mod` **sha256** (`:12`). `consumption_joint_mce.mod` is **NOT** in the sealed manifest, and no file under `dd_twin/aux/` mentions it — **no guard hashes it**. Therefore row 4a-B7 is **NOT blocked on R6/R12** [stated; orchestrator-verified].

**What this stage does NOT change:** no `.mod` equation, no parameter, no mint file, no `h`-vector value, no `equivalence_pin.txt` row, no Check H identity, no `REL_THRESH`, no `FIN_DEFAULT`, no run_step.sh ordering. `mod_sha1` of `consumption_joint.mod` is `git hash-object` of the generated file (`export_twin_model_object.m:69`), and block comments do not reach it — `consumption_joint.mod` carries **one** `//` line in total and none of dwelling's prose [stated].

⚠ **TRAP, load-bearing:** `export_twin_model_object.m:57-66` ABORTS `UNREGENERATED` if any `dd_twin/blocks/*.mod` is newer than `consumption_joint.mod`. A comment-only touch of `dwelling.mod` therefore **requires** a `build_joint` re-run (it happens inside `run_pilot.m:199`), after which the bytes must be identical.

---

## §1 THE CHANGE (algebra: none beyond the regex; B7 is a decision)

**E1 (B4b, scope).** In `check_minted_loadings.py`, replace the block at `:103-109` (occurs once):
```python
            if full.endswith('_component1'):
                comp = '1'
            elif full.endswith('_component2'):
                comp = '2'
            elif re.search(r'_component[3-9]$', full):
                skipped_components += 1
                continue
            else:
                comp = None
```
with a single `_component(\d+)$` capture (`comp = mc.group(1)` if it matches, else `None`), and keep a counter of **matched lines** instead of skipped ones.

**E2 (B4b, scope completeness becomes an assertion).** After `load_vectors`, assert `n_matched == sum(len(t) for t in vectors.values())`; on mismatch print `ABORT: <n> h_pac_* loading line(s) matched no vector` and `sys.exit(2)`. This replaces the "skipped: 54" line with a claim that can fail. Header line becomes `component lines out of scope: 0 (scope = _component[0-9]+, row 4a-B4b)`.

**E3 (B4b, per-finding provenance).** For each Section-1 finding print, indented under it, **every** vector the state appears in: `<vector> coef <±%.6e> ratio <%.3e | n/a (no same-class dominant in this vector)>`. This is requirement (ii) in its only form that survives the widening (after E1 there are no out-of-scope loadings left to print), and it is what makes the AU_HD_GAP prose fix mechanical rather than asserted.

**E4 (B4b, verdicts).** `minted_loadings_verdicts.txt`: **DELETE** the `AU_TAU_PAYG_GAP` (`:20`) and `AU_YH_RATIO` (`:22`) lines and re-file them as a `#`-comment history block (`load_verdicts` skips `#`, `:163`). Not "RESOLVED-BY-SCOPE" as a first token: any retained line for a non-finding prints `stale, remove it` forever (`:226-228`), i.e. a permanent false instruction. Keep `AU_I_GAP_LAG` and `AU_HD_GAP` verbatim.

**E5 (B4b, pin).** `python3 dd_twin/aux/check_minted_loadings.py --repin`, with the reason in the commit and in a header line of the pin file: *the set grew by the three consumption components the scope now reads; no channel was switched on or off.*

**E6 (B4b, prose).** `dwelling.mod:315-316` → replace the two lines (occurring once) with:
```
  // ⚠ AU_I_GAP remains a COMPANION MEMBER — it predicts (h_pac_ih_component2_var_AU_I_GAP_lag_1
  // = -0.003563276), it just no longer decomposes the target. AU_HD_GAP is a member whose minted
  // loading is 0.0 in BOTH components (dwelling/parameter-values.inc:41,60) — the diagonal-
  // companion rule of :331-336; production's a_ih_hd lives in the TARGET law, a different object.
```
Comment-only; `mod_sha1` is predicted unchanged (P7).

**E7 (B7) — THE DECISION, in ten lines.** Take **(C) = (B) + a derived-form guard, with the provenance stamp in a SIDECAR, not in the `.mod` bytes**, because:
1. (B) removes the defect at its source: the on-disk and committed copy is always the PF-of-record fin-OFF form, so a reader's sha check is never spuriously dirty.
2. (A) as written cannot be built without rewriting a kill rung: a `PRODUCER`/`built <time>` line breaks `rb3a_probe.m:51`'s `k0a` byte test on every run, and a `FORM:` line breaks `:57`'s `ndiff == 1`. Weakening K0's arithmetic to buy a comment is a worse trade than not writing the comment.
3. The FORM is already **derivable** from the file itself (`(1/40)*(` vs `au_i10y_i0*AU_I_GAP`) — the classifier `classifyMceForm` exists at `pf_gn_wedge_probe.m` (R16, `STAGE_SPEC_4BM4.md:125`). A guard that measures the form needs no stamp to be correct; the sidecar carries producer + time **for the reader only** and is never trusted for the form.
4. Git consequence: the tracked `.mod` changes **once**, Form A → fin-OFF (a restoration to the form of record, not a new form). Nothing hashes it; it is **not** in the sealed manifest, so **no R6/R12 block**.

**E8 (B7, single producer).** In `rb3a_probe.m`, immediately before the verdict print at `:324-331` (after the last use of `bOn`), insert:
```matlab
bOff2 = build_joint_mce(struct('fin', false));           % B7: one producer on disk
assert(strcmp(fileread(bOff2.file), txtOff), 'rb3a_probe: the restored OFF build is not K0''s OFF build');
frep('B7 RESTORE: consumption_joint_mce.mod left in the PF-of-record fin-OFF form (row 4a-B7)\n\n');
```
`rb3a_probe.m` runs straight through (a kill is recorded in `kill`, never thrown, `:44`,`:257`,`:324-331`), so this line is reached on every non-error path. **Disclosed limit:** an ERROR-path abort still leaves Form A on disk; E9 is what catches that.

**E9 (B7, the guard).** New MATLAB-free `dd_twin/aux/check_mce_form.py` — **Check MF**, token `CHECK MF (MCE form): PASS|FAIL — ...` (the row's "CHECK MCEFORM"). Letters in use: B F C V R T S L X Y D Z U W A H O BR Q MJ; MF is free [stated].
- **S1 (derived vs declared).** Derive the on-disk form from the single `^\s*AU_I10Y_GAP\s*=` line; derive the **declared** form by READING `FIN_DEFAULT = (true|false);` out of `build_joint_mce.m:62` (never typed). `false` ⇒ fin-OFF is the form of record. Disagreement ⇒ FAIL, naming the producer that writes the other form (`rb3a_probe.m:52` / `rb3a_termcond_probe.m:16`).
- **S2 (the stamp).** Sidecar `dd_twin/model/consumption_joint_mce.PRODUCER.txt`, written by `build_joint_mce` at `:207` (one line: `PRODUCER <caller> | FORM fin-OFF|Form-A | SOURCE mod_sha1 <12> | ANCHOR on|off | built <ISO>`), **gitignored**. Present and its `FORM` field disagreeing with the derived form ⇒ **FAIL** (a mis-stamp). **Absent ⇒ WARN, never FAIL** — a clean checkout has no sidecar and the T1 clean-clone leg must stay green; S1 is correct without it.
- **S3.** Print the file's `git hash-object` and HEAD's, informational.
- Wire into `run_guard_sweep.sh` `GUARDS[]` **immediately after** the `check_minted_loadings # MJ` entry (one insertion, that anchor occurs once at `:51-53`).

⚠ **S1 FAILS on today's tree** (HEAD is Form A while `FIN_DEFAULT` is false). That is the pre-state measurement the row exists to close, not a control failure (§4 clause 4 does not fire on it). It turns PASS when the L33A battery regenerates fin-OFF.

---

## §2 PREDICTIONS (instrument units; each with "what else would produce this number")

| # | prediction | band | what else would produce it |
|---|---|---|---|
| **P1** | MJ header: `vectors examined: 14` (`consumption_c3/c4/c5` added); `states classed:` line **byte-identical** to L32B's | exact | a regex that matched nothing new would leave 11 — separated by the E2 reconciliation assert and by P3/P4 both moving |
| **P2** | out-of-scope count `54 → 0`; E2's assert holds | exact | a regex that swallowed `_component1` into a catch-all also prints 0 — separated by P1's vector NAMES being printed (`:200`) |
| **P3** | Section-1 findings `4 → 2`, exactly `{AU_I_GAP_LAG, AU_HD_GAP}`; `AU_TAU_PAYG_GAP` best ratio `1.000` in `consumption_c5`, `AU_YH_RATIO` best `1.000` in `consumption_c4` | exact (ratios ±0) | a parser that dropped consumption entirely would also drop findings — separated by P4's +24 zeros and by the two states' *ratio 1.000* (dominant), not merely "absent". **No NEW finding is possible**: `best` is a max over vectors and widening only ADDS vectors [inferred, from `:148-149`] |
| **P4** | `minted_loadings_pin.txt` `99 → 123` entries: `consumption_c3:{AUX_DIFF_10, AU_I_GAP_LAG, AU_TAU_PAYG_GAP, AU_YH_RATIO}` (4), `consumption_c4:{AUX_DIFF_10, AU_I_GAP_LAG, AU_TAU_PAYG_GAP}` (3), `consumption_c5:` all 18 states **except** `AU_TAU_PAYG_GAP` (17) | exact, ±0 | a `--repin` run on a broken parser could write any count — separated by the NAMES being pre-stated here |
| **P5** | near-miss block gains **exactly one** line: `consumption_c4 AU_S_GAP ratio 1.3634e-03`, tagged *NOT the global best* (global best `prices_c2` `1.5894e-03`) | ratio ±1e-7 | any threshold move would also add lines — separated by `REL_THRESH` printed at `:225` and unchanged |
| **P6** | MJ's **sweep line is byte-identical** to L32B's: `CHECK MJ: PASS (0 unexplained finding(s), 0 new zero, 0 un-zeroed)` — all movement is inside the body | exact | a silently-broken MJ also prints PASS — separated by P1–P5, which are read from the full stdout, not the token |
| **P7** | `dwelling.mod` comment edit ⇒ `consumption_joint.mod` **byte-identical**, `mod_sha1 6d584195df63` unchanged, `endo/exo/param` unchanged, **0 of 145 legs move**, `biphasic_legs.csv` identical | exact | "0 of 145" is byte-identical to a battery that never scored legs (§8.1) — **separated by** `legs compared: 145`, the equivalence run stamp and non-empty dated outputs (row 4a-B4's C4) |
| **P8** | `consumption_joint_mce.mod` sha changes **exactly once**: `3f215fe3e871 → <new>`; `:2045` returns to `AU_I10Y_GAP = au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;`; `git status` shows exactly one `M` on that file after L33A | exact | a hand-edit produces the same line — **forbidden**: the file is generated; the coder must show it came out of the battery's own build |
| **P9** | rb3a token unchanged vs L32B (K0 `k0a`/`k0b` untouched — no bytes added to the `.mod`); `PF` battery's three `pf_termpe` own-rate lines unchanged (`AU_IB_NM 0.009 / AU_IH 0.173 / AU_PQ_NM 1.5739e-2` class); PILOT ALL PASS | tokens exact; own-rate ±0 | a rb3a that died early also prints an unchanged old report — separated by the report **mtime** stamps `run_step.sh:58-62` |
| **P10** | guard sweep gains exactly ONE line, `check_mce_form  CHECK MF (MCE form): PASS`; Check O moves from the LIVE pre-battery count (27/64 at head f7e52ca8) by exactly the two rows LANDED (→ 29/64; ±1 on `n` if the docs pass files a new row id); every other sweep line byte-identical; Check Z / TOTALGAP / INSIDE unchanged at their L32B values (READ from the L32B token, never typed) | exact | Check O also moves if a row's status is edited without a battery — separated by S2's `dd_twin/L33A.done` existence test (`check_workflow_status.py:57-60`) |

**P4b — the fragile pairs, stated before the data.** No leg is re-scored by either row (no model change; P7). From `biphasic_legs.csv` at L32B, pairs with lobe ratio ≥ 0.95 are carried forward unchanged: `eps_tot_perm/unemployment_*` (ratio ≈ 0.993, `t1b_sign_ok = 0`, the row-0.7 knife edge) and `eps_g/unemployment_{rate,gap}_pp` (0.9775, `t1b_sign_ok = 1`) [stated from `STAGE_SPEC_4BM4.md:65` and the row-1.9 register entry; the coder must re-read the live csv and print both rows in the DIGEST]. **Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.** Clause 3 is predicted **VACUOUS** (no leg re-scored).

---

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL; each sweeps the whole series, not the range its own loop wrote)

- **C1 (B4b, the both-ways scope control — REQUIRED to run twice).** Copy the tree to `<scratch>/estimation/`, and in the copy set `h_pac_consumption_component2_var_AU_QM_GAP_lag_1 = 1e-12` (leaving c3 `0.06647734` and c4 `0.00325149` intact; c1 is already 0). Run the **pre-edit** script (kept as `<scratch>/check_minted_loadings_PRE.py`) and the **post-edit** script, both with `SIM` patched to the copy. PRE **must report** `AU_QM_GAP` weightless; POST **must not**. Never edit a tracked `.inc`. Verdict line: `:151-153`.
- **C2 (B4b, positive).** On the undoctored tree the post-edit findings set is **exactly** `{AU_I_GAP_LAG, AU_HD_GAP}` (P3) and the E3 provenance block shows `AU_HD_GAP` at `0.0` in `dwelling_c1` (ratio `n/a`) and `dwelling_c2` (ratio `0.000e+00`) — the measured ground for E6.
- **C3 (B4b, MJ's four originals must still fire, unchanged):** C5 synthetic zero (`prices` `.inc` copy, `AU_PIW_GAP = 0` ⇒ UNEXPLAINED + FAIL); C6 every-vector rule (`AU_QM_GAP` not reported on the clean tree); C7 ratchet both ways (remove one pin line ⇒ `no longer zero` FAIL; add a synthetic name ⇒ `NEW zero-valued loading` FAIL); C8 class completeness (fake `AU_FOO` ⇒ `ABORT: no unit class`). All four on scratch copies. Source: `PREREG_4A_B1_B4_B5.md:52`.
- **C4 (B4b, E2 seen to fail).** Delete one `component4` line from a scratch `.inc` **and** stub the vector assignment to drop it ⇒ the reconciliation assert must ABORT. A control that only passes proves nothing.
- **C5 (B4b, regeneration).** After the `dwelling.mod` edit, `build_joint` + compile, then assert `git hash-object dd_twin/model/consumption_joint.mod` == `6d584195df63…` and `git diff --stat` empty on it. Fails if a block comment reaches the generated file.
- **C6 (B7, mis-stamp).** Hand-write a sidecar saying `FORM Form-A` beside a fin-OFF `.mod` ⇒ Check MF **FAIL** (S2). Restore.
- **C7 (B7, wrong form on disk).** Build `build_joint_mce(struct('fin',true))` by hand in a scratch MATLAB call ⇒ Check MF **FAIL** (S1), naming rb3a; then rebuild fin-OFF ⇒ PASS. This is also the retrospective control: **S1 fails on the pre-state tree**, unaided.
- **C8 (B7, the restore is real).** In the L33A `rb3a` log, the `B7 RESTORE` line is present AND the assert did not trip AND the post-battery on-disk form is fin-OFF (Check MF PASS in the same battery's sweep).
- **C9 (whole stage, the §8.1 separator).** `legs compared: 145` + a fresh equivalence run stamp + non-empty dated outputs; the guard-sweep FAILING set may not grow except by Check MF's first (pre-fix) FAIL.

---

## §4 KILL CLAUSES — written before the battery

1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS / **an own-rate REFUSAL on ANY host (`AU_IB_NM`, `AU_IH`, `AU_PQ_NM`)** ⇒ **REVERT** (delete `check_mce_form.py`, restore `check_minted_loadings.py`, `minted_loadings_{pin,verdicts}.txt`, `run_guard_sweep.sh`, `rb3a_probe.m`, `dwelling.mod`, `build_joint_mce.m`, and `git checkout --` the MCE `.mod`). No model equation is edited, so a clause-1 trip means the BASELINE moved and the stage stops for diagnosis.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT** (predicted: none; no leg is re-scored).
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (on a net-positive count too), with these pre-registered qualifications, pasted VERBATIM from `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_4C_CG_K.md:145-146`:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **The R8 block IS IN FORCE for this stage and does NOT empty at it** (only a register entry empties it; Phase 3 / Tranche B is where `eps_pibar_au/real_exchange_rate_pct` is licensed).
4. Any control (C1–C9) fails ⇒ **STOP**. (Check MF's pre-fix S1 FAIL is the measured pre-state, not a control failure.)
5. Check **H** — no row is OWNED by this stage; any Check H row moving ⇒ **fix the construction, never the pin**, and treat it as evidence the baseline moved.

**NOT PROPOSED, SAID PLAINLY.** `REL_THRESH` stays `1e-3`. `FIN_DEFAULT` stays `false` (flipping it is row 4b-M2, BLOCKED on M1/R1). `run_step.sh`'s leg order is **not** reordered — E8's restore makes the order harmless; the README:1446 note is corrected in the docs pass, not the code. No `.mod` equation, no coefficient, no mint, no re-scoring of any leg, no re-opening of `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot`, `lambda_rw_lvl`, `theta_dem`, `alpha_c_r=0`, the +1 PV restriction, the insulated belief VAR, the m=1 MCE recursion, `ln_Leff_cyc`, `s_bar`, `pQ_level`.

---

## §5 APPLY / BUILD LIST (files, anchors, order)

1. `dd_twin/aux/check_minted_loadings.py` — E1 (`:103-109`, occurs once), E2, E3; update the module docstring's SOURCE PATTERN paragraph (`:21-25`) to state the widened scope and cite row 4a-B4b.
2. Run C1 / C3 / C4 on scratch copies (**before** touching pins). Record PRE and POST outputs.
3. `minted_loadings_verdicts.txt` — E4 (delete `:20` and `:22`, add the `#` history block).
4. `--repin` (E5); diff the pin and check it is +24 with the P4 names, nothing removed.
5. `dd_twin/blocks/dwelling.mod:315-316` — E6 (comment only).
6. `dd_twin/model/build_joint_mce.m` — sidecar writer beside `:207` (`fh = fopen(dst,'w')`); the caller name from `dbstack`, the form from `fin.on`, ANCHOR from `opts.anchor`. **No byte enters the `.mod`.** Add the sidecar to `.gitignore`.
7. `dd_twin/probes/rb3a_probe.m` — E8, inserted after `:315`'s block and before `:324`.
8. `dd_twin/aux/check_mce_form.py` (new) + `run_guard_sweep.sh` insertion after the `check_minted_loadings # MJ` entry.
9. Run C6 / C7 (Check MF seen to fail both ways), restore.
10. **Battery `L33A`** — `zsh dd_twin/run_step.sh L33A` with **absolute paths**, from the repo root. Then C5, C8, C9. The MCE file the battery leaves on disk **is** the artefact to commit (do not hand-edit it).
11. DIGEST for adjudication: P1–P10 measured, both `biphasic_legs.csv` fragile rows (P4b), `legs compared:` line, `git status --porcelain`, the L32B-vs-L33A token diff with timestamps stripped.

---

## §6 DOCS (after a LAND verdict, not before)

- **Register `§1.-312`** — one entry covering both rows: the scope widening with the 99→123 pin move and its reason, the two verdict lines deleted (with their text preserved), the `dwelling.mod` prose correction and its measured falsifier, B7's decision (C = single producer + derived-form guard + sidecar; **why option A's in-file stamp was refused**: `rb3a_probe.m:50-57`), the one-time MCE `.mod` form change with both sha1s, the explicit finding that the sealed manifest does **not** hold this file (so no R6/R12), and the code-vs-README ordering contradiction now closed by the restore. `[stated]` / `[inferred]` marks throughout.
- **Ledger** `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` rows **4a-B4b** and **4a-B7** → `LANDED | L33A | §1.-312 | 2026-09-04 | <note>`. Check O S2 requires `dd_twin/L33A.done` to exist and the register entry to be real (`check_workflow_status.py:57-65`).
- **SYNTHESIS addendum `A1.19`** — must **NAME** any new row id it files (Check O S1, `:56`). If the stage files nothing new, say so in one line ("no new row id"). Candidate follow-ons, filed only if the digest justifies them: none foreseen.
- **`dd_twin/README.md:1446-1460`** — rewrite the `rb3a` hazard note: the restore now makes the on-disk form the PF-of-record form on every non-error path, Check MF is the detector (the note's own "git status is the detector here" sentence is superseded — mark `[superseded]`, do not delete), and the error path remains the one uncovered case.
- **`workflow_sep2.md` §1** rewritten; next-session prompt stamped with the L33A triple.
