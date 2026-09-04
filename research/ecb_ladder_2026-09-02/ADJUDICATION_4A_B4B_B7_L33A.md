<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: edba5d55 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
# ADJUDICATION — rows 4a-B4b + 4a-B7 (+ row 1.8 DISCLOSURE), closing battery **L33A**

Evidence read directly: `dd_twin/L33A.done` (56 lines), `dd_twin/parity/equivalence_report.txt`, `dd_twin/L33A_pf.log`. Instrument-internal numbers (MJ body, controls) are `[stated by the coder's build report]`; I have no Bash and did not re-run them.

## §5 OUTCOME

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `vectors examined: 14`; `states classed:` line unchanged | 14; unchanged | **HIT** [stated-coder] |
| P2 | out-of-scope `54 → 0`; reconciliation assert holds | 0; holds | **HIT** [stated-coder] |
| P3 | findings `4 → 2`, exactly `{AU_I_GAP_LAG, AU_HD_GAP}`; E3 provenance shows AU_HD_GAP 0.0 in both dwelling components | exactly those two; `dwelling_c1 n/a` / `dwelling_c2 0.000e+00` | **HIT** — and this is the measured ground for E6's prose fix [stated-coder] |
| P4 | pin `99 → 123` (+24: c3 4 / c4 3 / c5 17), 0 removed, names as listed | 99→123, +24, 0 removed, names = P4 | **HIT** [stated-coder] |
| P5 | one new near-miss line `consumption_c4 AU_S_GAP 1.3634e-03` (±1e-7), tagged NOT-global-best | `1.363398e-03` | **HIT** (|Δ| 2e-9) [stated-coder] |
| P6 | MJ sweep line byte-identical | `CHECK MJ: PASS (0 unexplained finding(s), 0 new zero, 0 un-zeroed)` — `L33A.done:54` | **HIT** [stated] |
| P7 | comment edit ⇒ `consumption_joint.mod` byte-identical, `mod_sha1 6d584195df63`, 0 of 145 legs | `L33A.done:34` counts+sha unchanged; `git diff --stat` EMPTY; `equivalence_legs.csv` **byte-identical** to `_BEFORE_4A_B4B_B7.csv` | **HIT** [stated] |
| P8 | MCE `.mod` sha changes exactly once (`3f215fe3e871` → new), `:2045` back to the perceived law, one `M` | exactly one `M`, the `:2045` line; sidecar `PRODUCER rb3a_probe \| FORM fin-OFF \| SOURCE mod_sha1 6d584195df63 \| ANCHOR off \| built 2026-09-05T07:53:32` | **HIT** — and the sidecar is the evidence the committed bytes came out of the battery's own build, not a hand-edit [stated] |
| P9 | rb3a token unchanged (K0 untouched); three `pf_termpe` own-rate lines unchanged; PILOT ALL PASS | `L33A.done:27` `RB3A PROBE: PASS through K6`; `L33A_pf.log:525-528` AU_IB_NM 0.020 / AU_IH 0.173 / AU_PQ_NM 0.000, all **OWN**, byte-identical to L32B; `:14` PILOT ALL PASS | **HIT** [stated] |
| P10 | sweep gains exactly ONE line (MF PASS); Check O moves; **every other line byte-identical** | 56 vs 55 lines, `check_mce_form CHECK MF (MCE form): PASS`; Check O `26/63 → 32/64` (= the rewritten P10's pre-docs value); **one further move: `CHECK X: 1 OPEN/FAIL — S4:beta_ct` → `CHECK X: PASS (19 adjudicated EXPECTED)`** | **HIT with one exception, ATTRIBUTED** — see below |
| P4b | twin lobe ratio ≥ 0.95 only `eps_g/unemployment_{rate,gap}_pp` 0.9775, `t1b_sign_ok 1`; no leg re-scored | `biphasic_legs.csv` **byte-identical** to `_BEFORE_4A_B4B_B7.csv` | **HIT** — clause 3 vacuous by byte-identity |

**The P10 exception, attributed.** The Check X move is **row 1.8's DISCLOSURE closing** (`S4:beta_ct` adjudicated into `check_twin_structure`'s verdict file, 19 EXPECTED), riding this battery by design. Host = the verdict file, mechanism = an adjudication line, **not** the model: `mod_sha1` unchanged, `equivalence_legs.csv` and `biphasic_legs.csv` byte-identical, `INSIDE 18 / TOTALGAP 107` at pin (`equivalence_report.txt:1001`). **ATTRIBUTED, not unattributable.** No INSIDE/TOTALGAP move exists to attribute.

## Controls

| ctl | verdict | deciding line |
|---|---|---|
| C1 both-ways scope | **NOT TRIPPED** — PRE reports `AU_QM_GAP`, POST does not | coder's scratch run, `check_minted_loadings.py:151-153`; **disclosed:** `FILES` restricted to consumption in the scratch copy (AU_QM_GAP carries large c2 loadings elsewhere). Accepted: the control's object is the consumption scope, both arms ran on the same doctored file, and cross-block behaviour is covered by C6 on the **undoctored full tree** |
| C2 positive | NOT TRIPPED — findings exactly `{AU_I_GAP_LAG, AU_HD_GAP}` (= P3) |
| C3 (MJ's four originals: C5 synthetic zero, C6 every-vector, C7 ratchet, C8 class ABORT) | NOT TRIPPED — all four fired then passed | coder's report; C7 see disclosure below |
| C4 reconciliation seen to fail | NOT TRIPPED — ABORT seen on the stubbed copy |
| C5 regeneration | NOT TRIPPED — `git diff --stat consumption_joint.mod` EMPTY, sha `6d584195df63` |
| C6 mis-stamp | NOT TRIPPED — Check MF FAIL on a hand-written `FORM Form-A` sidecar beside a fin-OFF `.mod`, then PASS |
| C7 wrong form on disk | NOT TRIPPED — **pre-fix S1 FAIL naming `rb3a_probe.m:52`** (the retrospective control: nothing about that state was arranged for the test), PASS after |
| C8 restore is real | NOT TRIPPED — `rb3a_probe_report.txt:80` `B7 RESTORE: … left in the PF-of-record fin-OFF form`; MF PASS in the same battery |
| C9 §8.1 separator | NOT TRIPPED — `legs compared` present with a fresh run stamp; the csvs are byte-identical **by `cmp`**, not by an empty scoring pass |

**The C7 label swap, adjudicated plainly.** My spec's §3 prose swapped the two ratchet labels (a removed pin line prints `NEW zero-valued loading`; an un-zeroed loading prints `no longer zero`). **The error is in the spec's prose, not in the instrument**: `check_minted_loadings.py:252-256` prints two distinct labels on two distinct sets (`new` / `gone`), the coder ran both directions and both fired with distinct labels, so the control still **discriminates** and no re-run is owed. Correction carried into the register entry; no pin, no code change.

## Clauses

1. **NOT TRIPPED.** PILOT ALL PASS (`:14`); BGP walls 0.013/0.022/0.020 (`:15`); PF phase0/phase2 PASS, E2/E3 ALL WALLS PASS, pf_gates `WALLS MISS — MEASURED, ATTRIBUTED` (standing), rb3a PASS through K6; **own-rate: all three hosts OWN**, byte-identical (`L33A_pf.log:525-528`). ⚠ Disclosure: `L33A_pf.log:998-1001` shows `REFUSED` for AU_HH_COR/AU_IB_M on a **later, near-zero-drift control leg** (`gObs +2.5e-04`), not the classification of record `[inferred]`; the closing pass should show that block byte-identical to L32B, since the `.done` token diff is only the three items.
2. **NOT TRIPPED.** `CHECK Z: FAIL (43 finding(s))` unchanged, all pinned; `INSIDE 18 / TOTALGAP 107` unchanged; nothing unadjudicated added.
3. **VACUOUS.** No leg was re-scored: `equivalence_legs.csv` and `biphasic_legs.csv` are byte-identical to the BEFORE copies, so no flip, no label change, no `t1b_sign_ok` transition exists. **The R8 block IS IN FORCE for this stage and does not empty at it** — `eps_pibar_au/real_exchange_rate_pct` stays SIGN-NOT-LICENSED (only a register entry empties it).
4. **NOT TRIPPED.** C1–C9 all fired as designed; the two disclosures (C1 scope restriction, C7 prose labels) are documentation-level, not control failures.
5. **NOT TRIPPED.** `CHECK H: PASS` (`:51`); no Check H row is owned by either row.
Comparator warnings, disclosed not clausal: Tier-3 comparators outside band (7 of 7 monetary, 88 of 92 shock battery), Check W FAIL (sealed record vs live reports, standing), Check BR FAIL(1) (T1 `au_s_pi`, by design until row 1.3) — all unchanged from L32B.

## Process finding — the external `git checkout` wipe

Mid-build, an external `git checkout` removed E6 (`dwelling.mod` prose) and the sidecar writer; both were re-applied by the idempotent apply script with grep counts 1/3/1 `[stated-coder]`. **Adjudicated a real process hazard, not a defect of this stage:** a silent wipe would have made the battery measure a different tree than the digest describes. Three independent post-hoc witnesses show the battery ran on the re-applied tree: `CHECK MF … PASS` (requires E9 present), `rb3a_probe_report.txt:80` (requires E8), and the sidecar's `built 2026-09-05T07:53:32` stamp inside the battery window. The rule now in the prompt §D.5 is right; add to it: **re-assert the grep counts AFTER the battery, not only after the re-apply.**

## VERDICT

**LAND** — row **4a-B4b** LANDED, row **4a-B7** LANDED, row **1.8** LANDED (DISCLOSURE) on `L33A`. No clause tripped; the only unpredicted token move is attributed.

## Pins to write

- `dd_twin/aux/minted_loadings_pin.txt` — **123** entries, already written pre-battery by `--repin` as §5 of the spec ordered. **Confirmed correct**: +24, 0 removed, names = P4.
- `dd_twin/aux/minted_loadings_verdicts.txt` — two lines deleted into a `#` history block, already written pre-battery. **Confirmed correct** (MJ prints no `stale, remove it`).
- `dd_twin/aux/twin_structure_verdicts` (Check X's file) — row 1.8's `S4:beta_ct` adjudication, already written. Confirm its note names the disclosure, not a fix.
- **No other pin moves.** `equivalence_pin.txt` (legs byte-identical), `twin_irf_pin.txt` (Check U PASS), `coverage_map_pin.txt` (Check C PASS), `zero_loaded_pin`, `target_convention_pin`, `pf` walls: all untouched. No INSIDE/TOTALGAP re-pin is owed (18/107 unchanged).

## Text to carry

**Register `§1.-317` headline (one entry, three rows).**
> §1.-317 ✅ 2026-09-05: [dd-twin] **LADDER ROWS 4a-B4b + 4a-B7 LANDED, ROW 1.8 CLOSED BY DISCLOSURE — one instrument battery `L33A`, 0 aborts, `mod_sha1 6d584195df63` and `endo 372 (aux 66) | exo 122 | param 738` UNCHANGED, `equivalence_legs.csv` and `biphasic_legs.csv` BYTE-IDENTICAL (`cmp`), so 0 of 145 legs and clause 3 vacuous by construction.** 4a-B4b: Check MJ's h-vector scope widened `_component[12]` → `_component[0-9]+` (11 → 14 vectors, out-of-scope 54 → 0, now an ABORTING reconciliation assert rather than a counter); the two consumption findings DISAPPEARED as pre-stated — `AU_TAU_PAYG_GAP` is its own vector's percent dominant in `component5` (0.1434602626) and `AU_YH_RATIO` its fraction dominant in `component4` (0.0885316609) — leaving exactly `{AU_I_GAP_LAG, AU_HD_GAP}`, whose verdict lines stand; the two resolved verdicts were **deleted into a `#` history block, not marked RESOLVED** (a retained line for a non-finding prints `stale, remove it` forever, `check_minted_loadings.py:226-228`); zero-set pin 99 → **123** (+24, 0 removed, names pre-stated); near-miss gains exactly one line, `consumption_c4 AU_S_GAP 1.363398e-03` (predicted 1.3634e-03), still not the global best (`prices_c2` 1.5894e-03); `dwelling.mod:315-316`'s "they predict" prose corrected for `AU_HD_GAP` (0.0 in **both** components, `dwelling/parameter-values.inc:41,60`) — a comment that does **not** reach the generated `.mod` (`git diff --stat` EMPTY after `build_joint`), though it **does** trip `export_twin_model_object`'s UNREGENERATED tripwire unless the chain is re-run. 4a-B7: the MCE `.mod`'s two producers resolved by **one producer + a derived-form guard + an untracked sidecar**, and **option A's in-file stamp was REFUSED by derivation** — a producer/time line breaks `rb3a_probe.m:51`'s byte test and a FORM line breaks `:57`'s `ndiff == 1`, i.e. it would have silently rewritten a kill rung's arithmetic; `rb3a_probe` now restores fin-OFF after its Form-A leg (`rb3a_probe_report.txt:80`), new **Check MF** (`check_mce_form.py`, wired after MJ in the sweep) derives the on-disk form from the `AU_I10Y_GAP` line and compares it to `FIN_DEFAULT` READ from `build_joint_mce.m:62`, and **failed on the pre-state naming `rb3a_probe.m:52`** — a retrospective control. The committed `consumption_joint_mce.mod` changes ONCE, Form A → fin-OFF (`3f215fe3e871` → new); it is **not** in the sealed frozen-parity manifest (11 report files + one `consumption_joint.mod` sha256), so **no R6/R12 block**. Row 1.8 closed by DISCLOSURE on the same battery: `CHECK X: 1 OPEN/FAIL — S4:beta_ct` → `PASS (19 adjudicated EXPECTED)`, attributed to the verdict file, not the model. Check O 26/63 → 32/64. Two disclosures: the spec's C7 prose swapped the `new`/`gone` ratchet labels (instrument correct, both directions fired distinctly), and C1's scratch run restricted `FILES` to consumption (cross-block cover is C6 on the full tree). Process: an external `git checkout` wiped two edits mid-build; re-applied idempotently, grep-verified 1/3/1, and three post-hoc witnesses show the battery ran on the re-applied tree — the rule is now §D.5, extended to re-assert counts **after** the battery.

**Ledger notes** (`WORKFLOW_STATUS.md`, status `LANDED | L33A | §1.-317 | 2026-09-05`):
- **4a-B4b** — MJ scope `_component[0-9]+` (14 vectors, out-of-scope 0, reconciliation now an ABORT); findings 4 → 2 `{AU_I_GAP_LAG, AU_HD_GAP}`; the two consumption states resolved as dominants (c5 0.1434602626 / c4 0.0885316609), verdict lines deleted into a `#` history block; pin 99 → 123 (+24, 0 removed); per-finding provenance block added; near-miss +1 (`consumption_c4 AU_S_GAP 1.363398e-03`); `dwelling.mod:315-316` prose corrected — comment-only, `mod_sha1` unchanged, 0 of 145 legs; C1–C4 + MJ's four originals all seen to fail then pass.
- **4a-B7** — one producer on disk (`rb3a_probe` restores fin-OFF) + Check MF (derived form vs `FIN_DEFAULT`, sidecar as WARN-only provenance) + untracked `consumption_joint_mce.PRODUCER.txt`; the in-`.mod` stamp REFUSED because it breaks K0's `k0a`/`k0b`; committed MCE file changes once Form A → fin-OFF; not in the sealed manifest, no R6/R12; rb3a PASS through K6 and the three own-rates byte-identical.
- **1.8** — closed by DISCLOSURE on `L33A`: `S4:beta_ct` adjudicated, `CHECK X: PASS (19 adjudicated EXPECTED)`; no model change, no leg move.

**SYNTHESIS `A1.20` sentence.**
> A1.20 (2026-09-05, `L33A`, §1.-317): rows **4a-B4b** and **4a-B7** LANDED and row **1.8** closed by DISCLOSURE on one instrument battery — Check MJ now reads all five consumption components (findings 4 → 2, pin 99 → 123), `consumption_joint_mce.mod` has one producer and a derived-form guard (Check MF) rather than a stamp that would have broken rb3a's K0, and Check X's `S4:beta_ct` is adjudicated; **no new row id is filed by this stage.**

**`README.md:1446-1460` rewrite sentence.**
> ⛔ `rb3a_probe` no longer leaves `consumption_joint_mce.mod` in its counterfactual state: since row 4a-B7 (§1.-317) it rebuilds `build_joint_mce(struct('fin', false))` after its Form-A leg and asserts the result is K0's own OFF text, so the on-disk and committed copy is always the PF-of-record fin-OFF form whatever order `run_step.sh` runs the legs in. `[superseded]` the old note's "`git status` is the detector here, and only because the file is TRACKED" — the detector is now **Check MF** (`dd_twin/aux/check_mce_form.py`, in the guard sweep), which derives the form from the `AU_I10Y_GAP` line and compares it to `FIN_DEFAULT` read from `build_joint_mce.m:62`; the one case it still owns is an **error-path abort** inside the probe, which leaves Form A on disk and which Check MF is what catches.

<!-- orchestrator V4: the clause-1 disclosure (L33A_pf.log REFUSED lines on a later control leg) verified byte-identical to L32B_pf.log -->
