<!-- Filed verbatim by the orchestrator from the ladder-analyst's return, 2026-09-06 (the analyst has no Write tool). V1 read pending. -->
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: bdd831ad | twin: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 (twin_model_object.json:4,10-16, generated 2026-09-05T19:29:58) | written: 2026-09-06 -->
<!-- ladder row 4c-H3 (Phase 4c LIVE-INSTRUMENT: the hybrid exhibit promoted from PRINTED to WALLED, with its own pin rows). Battery tag L38A. Analyst (Opus) spec. No .mod equation changes. UNBLOCKED by §1.-329 (WORKFLOW_STATUS.md:90-91). -->
# STAGE SPEC — ladder row **4c-H3**: the HYBRID exhibit WALLED (eight sign legs + `fx_ok` + two `HY` pin rows)

Battery tag **L38A** (closing pass **L38B**; revert **L38R**). `≤250 lines`.

---

## §0 THE OBJECT

**What exists today** (all `[stated]`): row 4c-H1 landed at §1.-329 (`WORKFLOW_STATUS.md:90`) a probe,
`dd_twin/probes/hybrid_exhibit_probe.m`, that builds `consumption_joint_hyb.mod` via
`build_joint_mce(struct('mode','hybrid','fin',true))` and **prints** eight legs, `fx_ok` and an
`fx_phase` ratio. It is explicitly forbidden from touching either ratchet
(`hybrid_exhibit_probe.m:15-17`), and C8 asserted it did not (`hybrid_exhibit_report_L36P.txt:99-105`).
This row turns that print into a **battery leg with walls**.

**The two exhibits, leg by leg** — production's REGIME=2 beside the twin's hybrid:

| leg | production `file:line` | twin today | unit class | base |
|---|---|---|---|---|
| 10y | `au_pac.mod:2832-2835` `i_10y_eh = pv_i + tp + cp_gap` | `consumption_joint_hyb.mod` `AU_I10Y_GAP = (1/40)*(AU_I_GAP+…+AU_I_GAP(+39)) + res_AU_I10Y` (`hybrid_exhibit_report_L36P.txt:28`) | **PERCENT `%/q`** both sides; the `×4` to `pp ann` is a REPORTING bridge | — |
| FX | `au_pac.mod:2876-2899`, `PVMODE_iuip==1` branch | `AU_S_GAP:2110` reads `AU_I10Y_GAP` through `au_s_uip` — the twin forwards UIP **only through the 10y** (§1.-321) | FRACTION-class name, reported as `%` after `dg()` | launch-zero; the IRF is shocked−baseline so every base cancels |
| PAC hosts | production's own m=1 recursion | **UNCHANGED, backward** — the rewrite is skipped, `PE_MCE_*` count 0 (`report:46`) | — | ECM-zero-at-launch, untouched |
| `pv_r_lh` | inert at `alpha_c_r = 0` | **not built** (SYNTHESIS `§7 4c:340` "record, do not build") | — | — |

**Unit classes.** `AU_I_GAP` and `AU_I10Y_GAP` are both PERCENT `%/q`; the Form-A average sums like
terms and **creates, moves and folds no `/100` or `*100` bridge**. `fx_ratio` is a ratio of two `%`
numbers and is **dimensionless** — the one instrument in this ladder with no `/100` question
(`fx_phase_pin.txt:9-12`). The `HY` pin rows carry the same objects as the `R0`/`PF` rows.

**No equation, no parameter, no data regressor, no OLS range, no cherrypick entry, no `dyn_ols`
call, no PAC additive term, no history is created.** The brief's PAC-grammar, one-parameter-
one-variable, `dyn_ols`-substring and launch-quarter rules are therefore **not engaged** — stated so
the coder does not look for them. The **substring rule does bite once**, on the pin tags: see E6.

**What does NOT change, and the measurement that says so.** `consumption_joint.mod`
(`mod_sha1 6d584195df63`), `consumption_joint_mce.mod` (restored fin-OFF, asserted by C-H9),
`pf_monetary_irf.m`, `monetary_irf.m`, `pf_solve_twin/_ramp/_pereq`, `pf_termpe`, `pf_exhibit_setup`,
every `.mod` equation, every scoring script, the `R0`/`PF` rows of both pins, `FIN_DEFAULT = false`,
R-B3(a)/R1. Asserted by C-H8/C-H9/C-H10, not assumed.

### QUESTION 1 — is `fx_phase` 0.338312 a phase property or a terminal-condition artefact?

**The fact.** At L36P the hybrid path gave `fx_phase ratio 0.338312`, **hump `+0.040054 % @Q200`**,
trough `−0.118392 % @Q8` (`hybrid_exhibit_report_L36P.txt:80-81`) against the PF pin `0.000000`
(`fx_phase_pin.txt:35`). **Q200 is `T` exactly** — the last simulated column, where the only binding
terminal condition is the `AUX_ENDO_LEAD_*` chain held **flat** beyond `T+1`
(`pf_solve_twin.m:152-193`; `a.ipe` empty, `report:49`). A hump *at* the boundary is prima facie the
boundary. That is a hypothesis, not a verdict.

**The measurement (pre-registered, four runs, same model, same shock, same baseline).**

| run | horizon | terminal | reports |
|---|---|---|---|
| A | `T = 200` | flat (default) | the exhibit **of record**; hump/hump_q/trough/trough_q/ratio |
| B | `T = 300` | flat | same five |
| C | `T = 400` | flat | same five |
| D | `T = 200` | `opt.leadterm='ar'`, `opt.leadrho` = the Taylor own-lag persistence **READ from `dd_twin/blocks/financial_block_report.txt`**, never typed (C3's idiom) — the report-only alternative that already exists at `pf_solve_twin.m:172-177` | same five |

`pf_solve_ramp` propagates `opt` to **every rung** (`pf_solve_ramp.m:16-17`), so `leadterm`/`leadrho`
travel correctly `[stated]`.

**THE RULE THAT DECIDES, written before the data.** Let `hq(T)` be the hump quarter and `r(T)` the ratio.
1. **TERMINAL ARTEFACT** iff `hq(T) ≥ T − 2` for all of A/B/C **and** run D's ratio falls below
   `0.5 × r(200)` while D's **trough** moves by less than 5 % of A's. (The hump tracks the last
   column, and changing the terminal FORM at fixed `T` kills it while leaving the economics.)
2. **PHASE PROPERTY** iff `hq(T)` is stable at an interior date (same quarter ±2 across A/B/C, and
   `hq < T − 10` in all three) **and** `|r(400) − r(300)| < 0.01`.
3. **UNDECIDED** otherwise.
Runs B/C/D are for this question **only**: their leg peaks are printed and **never walled** — walling
a leg at a horizon the exhibit does not publish would convert a horizon change into a leg change.

**What the answer changes, and what it does not.** In **all three** outcomes the `HY` row of
`fx_phase_pin.txt` carries the **full-path ratio at the exhibit's own `T = 200`** — the same object as
the `R0` and `PF` rows, one file one object, no format change. What the classification changes is the
**disclosure written beside it** and whether the leg gates:
- TERMINAL ARTEFACT → the row is written, **gates**, and the header records that it guards the
  published peak sign *at this exhibit's `T`*; a future `T` change re-poses it by adjudicated re-pin
  (the **R17** class, named, not re-opened here).
- PHASE PROPERTY → written, gates, disclosed as structural.
- UNDECIDED → **the `HY` row of `fx_phase_pin.txt` is NOT written this stage**, the ratio is PRINTED,
  `fx_phase_ok` is forced `true` for `HY` with a printed `DEFERRED` line, and the row is filed for the
  principal. This is the pre-declared fallback and it is why nothing here can be tuned toward a value.

### QUESTION 2 — what does a `HY` row of each pin assert?

- **`fx_q1_pos_pin.txt | HY`** — the Q1 element of the hybrid path's `irf.S` (measured `−0.0377 %` at
  L36P, `report:77`) may not **GROW** past `pinned + tol`, `tol = 2*options_.dynatol.f` READ from the
  solver. It asserts: *the hybrid's FX impact stays an appreciation at Q1 and its positive dust does
  not grow.* Field 4 carries production's REGIME=0 Q1 `+3.735e-05` as fixed context — the file header
  already fixes that convention (`fx_q1_pos_pin.txt:15`, and `fx_phase_pin.txt:27-31` for the sibling).
- **`fx_phase_pin.txt | HY`** — `max(hump,0)/max(|trough|,eps)` over the whole `T=200` path, `tol 0.02`
  (the PORT from `check_bk_var.m:176`). It asserts: *the published hybrid monetary FX peak stays an
  appreciation* — the late hump may not grow relative to the trough depth until the sign flips.

---

## §1 THE CHANGE

Every anchor is verbatim and must be asserted to occur **exactly once in its own file** before replacement.

**E1 — `dd_twin/model/build_joint_mce.m`, the trailing-newline fix** (verifier note, 2026-09-06:
`consumption_joint_hyb.mod` has no trailing newline). **Mechanism**: in `hybrid` mode `nrw = 0`, so the
`end;` re-append at `:204` — which is what terminates the `mce` file with a newline — is skipped
(`build_joint_mce.m:200-205`) `[inferred, strong]`. Anchor (`:229`):
```
fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);
```
→
```
% ROW 4c-H3: 'hybrid' mode skips the `end;` re-append at :204, which is what terminates the
% mce file with a newline -- so consumption_joint_hyb.mod ended without one. A NO-OP on the
% 'mce' path, and C-H8's byte-identity is what says so.
if ~endsWith(txt2, newline), txt2 = [txt2 newline]; end
fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);
```

**E2 — NEW `dd_twin/parity/hyb_monetary_irf.m`, the hybrid parity leg.**
**Decision: a NEW parity script, not the probe promoted.** `hybrid_exhibit_probe.m` is the landed
record of 4c-H1's measurement and its contract is *printed-only, no pin touched* (`:15-17`), asserted by
a control that LANDED (C8). Mutating it into a pin writer would rewrite a landed exhibit's contract.
The probe stays byte-identical; the new script is built **from its construction**:
- **E2.1** preconditions: `assert` CWD = `dd_twin/model` (probe `:22`); **assert the standing
  `PF PHASE-2 PROBE: PASS` token** (`pf_monetary_irf.m:29-31`) — a hybrid exhibit built on a terminal
  condition in question would be a fabricated number.
- **E2.2** C-H8 self-test FIRST (the probe's C6, `:60-97`), then `build_joint_mce(struct('mode','hybrid','fin',true))`.
- **E2.3** compile + invariants: `maximum_lead 1`, `orig_maximum_endo_lead == H-1`, `AUX_ENDO_LEAD == H-2`,
  `maximum_lag` unchanged, `PE_MCE_*` count 0 (probe `:213-224`). `H` READ from `financial_block_report.txt`.
- **E2.4** baseline and shock READ from `twin_baseline` / `CURRENT_IRF_PINS.txt` (probe `:181-192`),
  backward reference while the backward model is current.
- **E2.5** the §0 terminal sweep: runs **A/B/C/D**, the five statistics each, and the decision rule
  evaluated **in code**, printing one of `TERMINAL-ARTEFACT` / `PHASE-PROPERTY` / `UNDECIDED`.
- **E2.6** the eight legs at `T = 200` in `pf_monetary_irf.m:215-224`'s exact construction, R1 **and**
  R2 columns READ from the two certified artefacts (probe `:274-314`), never typed.
- **E2.7** **THE WALLS.** `t1_ok` folds, exactly as `pf_monetary_irf.m:256,436,442` folds its own:
  sign of all **eight** peaks vs certified **R1** and vs **R2**; `employment falls` (`irf.N(qn) < 0`);
  `fx_ok` in R10-P's five-term form (`pf_monetary_irf.m:281-286`); `fx_phase_ok` for `HY`.
  **Magnitude vs R1/R2 is TIER 3 — printed, no flag** (the 2026-08-18 ruling; `pf_monetary_irf.m:232-238`).
- **E2.8** the two pin blocks with tag **`HY`**, write-first-then-ratchet, transcribed from
  `pf_monetary_irf.m:302-347` and `:372-434` with two required changes: (i) the `HY` reader is
  **per-line `startsWith(strtrim(l),'HY ')`** with `assert(sum(is_hy) <= 1)` in **both** files — never
  the substring regexp the `PF` Q1 reader uses; (ii) fresh variable names (`hytxt`, not `pintxt`,
  which is already clobbered upstream — the `monetary_irf.m:395` latent defect, not deepened).
  Both rows are written from **this run's measurement**, `%.12e`, never typed.
- **E2.9** restore `build_joint_mce(struct('fin',false))` and assert the `mce` file is byte-identical
  to the entry copy; **deliberately LEAVE `consumption_joint_hyb.mod` on disk** (E5's reason).
- **E2.10** the token line must carry the tier split, never a bare pass (rule P25 K3,
  `pf_monetary_irf.m:502-505`): `HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): TIER 1
  STRUCTURAL WALLS PASS; n of 8 TIER-3 COMPARATORS OUTSIDE BAND`.
Report: `dd_twin/parity/hyb_monetary_irf_report.txt`.

**E3 — `dd_twin/probes/run_pf_battery.m`, the battery.** Anchor (occurs once):
```
    pf_gates_twin;
```
→
```
    pf_gates_twin;
    cd(fullfile(root, 'model'));
    hyb_monetary_irf;   % ROW 4c-H3: LAST, because it compiles a different .mod. It restores
                        % fin-OFF on exit (C-H9) and LEAVES consumption_joint_hyb.mod on disk
                        % on purpose, so Check MF S4 cannot SKIP (E5).
```

**E4 — `dd_twin/run_step.sh:58`, the token list.** Replace the substring (occurs once):
`parity/pf_monetary_irf_report.txt parity/pf_e2_e3_report.txt` →
`parity/pf_monetary_irf_report.txt parity/hyb_monetary_irf_report.txt parity/pf_e2_e3_report.txt`.

**E5 — `dd_twin/aux/check_mce_form.py`: S4 made explicit, two defects closed.**
**(a) S4 could SKIP silently.** `consumption_joint_hyb.mod` is gitignored, so on a clean tree S4 gave
zero coverage — H1's own disclosure (`ADJUDICATION_4C_H1_L36P.md:43`). E3 fixes the *cause*: the
battery now builds the file. **(b) S4's verdict was invisible in the battery token**:
`run_guard_sweep.sh:67` pipes each guard through `grep -E "^(CHECK|\[)" | tail -1`, and S4 prints
`S4 (hybrid form guard): …` — **it matches neither pattern** `[stated]`. Two edits:
- **E5a**, anchor `:179` `        s4_verdict = 'FAIL' if s4_fail else 'PASS'` → same line, then
  `s4_state = s4_verdict` and, guarded by `if s4_fail:`, `fail = True` plus a `reasons.append(…)`.
  S4 FAIL now sets exit 1. **SKIPPED stays exit 0** (`s4_state = 'SKIPPED'` in the else branch) —
  a clean checkout has no hyb file and the T1 clean-clone leg must stay green (S2's precedent, `:20-21`).
- **E5b**, both final prints (`:192` and `:194-195`) gain the suffix ` [S4 hybrid: {s4_state}]`, so
  the sweep's `tail -1` line carries the S4 state.

**E6 — `dd_twin/aux/fx_q1_pos_pin.txt`, header only, NO row typed.** Anchor (occurs once **in this file**):
```
# Rows R0 / PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run
# after this apply -- never typed here.
```
→ same two lines plus:
```
# ROW 4c-H3: a third live tag HY -- the HYBRID exhibit (dd_twin/parity/hyb_monetary_irf.m,
# consumption_joint_hyb.mod, T = 200). SUBSTRING CHECK, BOTH WAYS: the live tags R0 / PF / HY
# are pairwise non-containing, which matters because THIS file's PF reader is a SUBSTRING
# regexp ('PF \| ...') over the joined live text, not a per-line match. The HY reader is
# per-line startsWith('HY ') with an assert of at most ONE live HY row.
# The HY row is written by hyb_monetary_irf.m on its own first run -- never typed here.
```

**E7 — `dd_twin/aux/fx_phase_pin.txt`, header only, NO row typed.** The **same two-line anchor**, asserted
once **in this file** (it also occurs in E6's file; scope each edit to its own path). Appended text: the
`HY` tag and substring note as in E6, plus: *the `HY` row carries the FULL-PATH ratio at the exhibit's own
`T = 200`, the same object as `R0`/`PF`; §0's terminal classification is recorded beside it; a change of
`T` re-poses this pin and takes an adjudicated re-pin (the R17 class), never a widened tolerance.*

**No `.gitignore` edit** — `consumption_joint_hyb.mod` and its sidecar are already ignored at `:324-325`
(§1.-329's E9). Stated so the coder does not add a duplicate.

---

## §2 PREDICTIONS

Units are the exhibit's own. Bands are **±1 %** of the L36P magnitude unless stated: row 2.7 measured the
battery reproducibility floor at **≤ 0.31 %** of any scored leg (§1.-307), so ±1 % is three times the
measured floor and is a *disclosure* band, never a target.

| # | prediction (band) | what else would produce this number |
|---|---|---|
| **P1** | `mod_sha1 6d584195df63`; `endo 372 (aux 66) / exo 122 / param 738` unchanged | a sha-neutral `.mod` edit — impossible; C-H10's token diff also shows no `.mod` |
| **P2 — the eight SIGN WALLS** | all eight sign-correct vs **R1** *and* **R2**, at: consumption **−1.2718 % @Q19**, business inv **−3.3907 % @Q10**, dwelling inv **−0.8146 % @Q6**, prices **−0.0309 %/q @Q13**, unemployment **+0.1530 pp @Q7**, term structure **+0.4437 pp ann** (impact), exchange rate **−0.1184 % @Q8**, GDP **−0.7420 % @Q14** (`report:61-68`); every peak quarter EXACT, every magnitude ±1 % | eight legs bit-identical to `pf_monetary_irf_report.txt` ⇒ the exhibit compiled `consumption_joint_mce.mod`, not the hyb file — the `PE_MCE_* = 0` compile leg separates them |
| **P3 — the 10y** | **+0.4437 pp ann** (±1 %), = **1.7005×** production's R2 pin `+0.2609` — a **COMPARATOR**, disclosed, never a clause | a reading near `+0.26` ⇒ a different policy path, not front-loading; near `+0.51` ⇒ the perceived weights survived and `build_joint_mce`'s equation assert did not run |
| **P4 — `fx_ok`** | **TRUE** at the hybrid site under R10-P's five terms; `Q1/Q2/Q4/Q8/Q12 = −0.0377/−0.0653/−0.0989/−0.1184/−0.1129` (±1 %) | a positive `s_gap` in Q2–Q12 ⇒ the FX block lost its impact channel (the §1.-306 mode) |
| **P5 — `fx_phase`** | run A ratio **0.338312 ± 0.005**, hump `+0.040054 @Q200`, trough `−0.118392 @Q8`. Classification predicted **TERMINAL ARTEFACT**: `hq(300)≈300`, `hq(400)≈400`, and run D's ratio **< 0.17** `[inferred]` | ratios equal across A/B/C with an *interior* hump ⇒ PHASE PROPERTY, and the prediction was wrong — that is the outcome the rule exists to admit |
| **P6 — the pins** | `HY` rows APPENDED to both files, values equal to the run's own measurement to 1e-12; **`R0` and `PF` rows byte-identical and both still HOLD** | **byte-identical to a vacuous pass**: a pin written from this run cannot fail its own ratchet. C-H3 (the synthetic 1.05× self-test) and C-H2 (pin == measurement) separate them — a `true` with C-H3 unreported is not evidence |
| **P7 — Check MF** | `CHECK MF (MCE form): PASS … [S4 hybrid: PASS]` on the sweep line; S4 **never SKIPPED** in a battery run | `[S4 hybrid: SKIPPED]` ⇒ E3 did not run or the exhibit deleted the file — C-H7 separates |
| **P8** | `equivalence_legs.csv`, `biphasic_legs.csv`, TOTALGAP, INSIDE, coverage, Check Z finding count, Check Q, Check U, Check BR **byte-identical / unchanged** | nothing else — no scoring code and no `.mod` byte is touched |
| **P9** | mint files: **stamps only**, Check MJ `0 unexplained / 0 new zero`; Check H rows this stage OWNS: **none**; Check O count **+1** from the live pre-battery token (read it, never typed) | a Check H move ⇒ clause 5, fix the construction |

**P4b — the fragile pairs, stated before the data.** **No leg can move**: no equation, no coefficient,
no scoring script is touched `[stated]`. The only pairs in `dd_twin/parity/biphasic_legs.csv` with
`twin_lobe_ratio ≥ 0.95`:

| pair | lobe ratio | `t1b_sign_ok` today | label |
|---|---|---|---|
| `eps_g/unemployment_rate_pp` (`:115`) | **0.977521152467982** | **1** | `biphasic FRAGILE cert-fragile` |
| `eps_g/unemployment_gap_pp` (`:116`) | **0.977521152467982** | **1** | `biphasic FRAGILE` |

Under the refined 3(b) an `INVERTED` label kills **only if `t1b_sign_ok` changes 1 → 0**. Both stand at
1; a move to 0 on either would kill, and predicting zero leg movement, I predict neither moves.

---

## §3 CONTROLS — each names the line computing its verdict; each can be SEEN TO FAIL

- **C-H1 (independent recomputation).** The digest recomputes `max(path,0)/|min(path)|` from the
  **printed full 200-quarter `irf.S`** and compares to the script's printed ratio; fails above 1e-12.
  Sweeps the whole series, not the window the loop wrote. *Seen to fail:* apply it to the printed
  `W=1:60` sub-path — it must return a different number.
- **C-H2 (the pin is the measurement).** Each new `HY` field 2 equals the printed value to 1e-12.
  **A typed value fails this control.**
- **C-H3 (the ratchet is seen to fail).** The synthetic `[-1 -0.5 1.05]` path (ratio 1.05) must return
  **false** against the `HY` pin and against `0.929477 + 0.02` — `pf_monetary_irf.m:366-371`'s block,
  printed, never gating. If it returns true the instrument is wrong ⇒ clause 4.
- **C-H4 (the SIGN walls are seen to fail).** In the exhibit's own self-test block: negate one leg's
  series in a scratch copy of the leg table and show `t1_ok` going **false**, printed, never gating.
  A wall that has never failed is not a wall (§1.-56).
- **C-H5 (the terminal classification is seen to fail).** Apply §0's rule to a synthetic triple with an
  interior hump at a fixed date and to one with a hump at each `T`; it must return `PHASE-PROPERTY` and
  `TERMINAL-ARTEFACT` respectively. Prints the four real runs' five statistics in full.
- **C-H6 (solve correctness + negative control).** `relres < 1e-10` on **all four** runs' shocked and
  no-shock solves; the `maxit = 3` **COLD** control (guess-free base options — `pf_monetary_irf.m:184`,
  the run-1 lesson) must FIRE. *Seen to fail by construction.*
- **C-H7 (S4 cannot SKIP).** The digest runs `check_mce_form.py` three times: with the hyb file present
  (`[S4 hybrid: PASS]`, exit 0); with it moved aside (`[S4 hybrid: SKIPPED]`, exit 0); on a
  `PE_MCE_`-contaminated copy (`[S4 hybrid: FAIL]`, **exit 1** — the E5a promotion, seen to fail).
- **C-H8 (E1 is inert on the default path).** `build_joint_mce()` no-args writes a file **byte-identical**
  to the entry copy of `consumption_joint_mce.mod`, `info` field-identical via `isequaln`
  (`isequal(NaN,NaN)` is false — the run-1 lesson), sidecar `FORM fin-OFF`. *Seen to fail:* insert one
  space into the anchor line.
- **C-H9 (nothing shipped moved).** `git hash-object consumption_joint.mod` = `6d584195df63…` at entry
  **and** exit; `git status --porcelain -- dd_twin/model` names nothing beyond the two generated,
  gitignored files; the restored `mce` file is byte-identical to entry.
- **C-H10 (pins not widened by deletion, and the token diff).** Both pin files re-printed **verbatim**
  after the run: `R0`/`PF` rows unchanged, `N comment lines skipped, live rows found = K` printed for
  each, the `numel(f)==4` assert result printed, and the `HY`-tag substring test printed **both ways**.
  Token diff against the last green `.done`: only the new `hyb_monetary_irf_report.txt` line, the
  Check MF line's `[S4 hybrid: …]` suffix and the Check O count may differ.
- **C-H11 (the newline).** The hyb file's last byte is `\n`; the `mce` file's bytes are unchanged.
  *Seen to fail:* the L36P artefact on disk today does not end in `\n`.

---

## §4 KILL CLAUSES — written before the battery

1. **Clause 1 — walls / refusals.** `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses /
   any PF exhibit ABORTS / a `pf_termpe` **own-rate REFUSAL on any host** / **any wall false on the
   shipped model, including the eight new sign legs, `fx_ok` at the hybrid site, and the new `HY`
   ratchets** ⇒ **REVERT** (restore from `snapshot_pre_4c_H3/`, delete `hyb_monetary_irf.m`, remove the
   two `HY` rows, restore battery). A new ratchet failing at its own **write** run means the instrument
   is wrong, not the model. Widening a wall inside the stage is the forbidden move.
2. **Clause 2 — Check Z / TOTALGAP / INSIDE.** Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE
   worsens **and** is unattributable ⇒ **REVERT**. Predicted: none — no leg is re-scored (P8). Any
   movement is prima facie evidence a shipped byte changed ⇒ clause 1.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (on a net-positive count too), with these
   pre-registered qualifications, pasted **VERBATIM** from `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_1_9_T20_TARGET_LAG.md:40-41`:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **THE R8 BLOCK IS EMPTY (§1.-323) AND EXEMPTS NOTHING AT THIS STAGE.** It was emptied by register
     entry **§1.-323** at row 3.3; **§1.-324 records that §1.-323 STANDS after the L35B revert** — a
     battery revert does not undo a register entry — member count **0**. The trailing sentence of the R8
     bullet above ("Today the block holds one leg…") is pasted verbatim as required and is
     **[superseded] by §1.-323**. The block does **not** empty *at* this stage; it is already empty when
     this stage opens, and re-admission would take a further register entry (**R16**, filed, not ruled here).
4. **Clause 4 — a control fails ⇒ STOP.** C-H1…C-H11 are **MANDATORY-PRINTING**: a control that did not
   print is a failed control (the §1.-324 precedent). Not argued past.
5. **Clause 5 — Check H.** This stage **owns no Check H row**. Any Check H row moving ⇒ fix the
   construction, **never the pin**, and treat it as evidence the baseline moved.

**NOT PROPOSED, SAID PLAINLY.** `fx_ok`'s R10-P form is not re-opened; `FX_WIN` stays 12; the `PF`/`R0`
pin values are not re-pinned; `FIN_DEFAULT` stays `false`; R-B3(a)/R1 untouched; the m=1 MCE recursion is
skipped, not modified; `alpha_c_r = 0` load-bearing (hence no `pv_r_lh` analogue); `theta_dem` LOCKED;
the insulated belief VAR and the +1 PV restriction untouched. **Comparator bands are WARNINGS**: the R2
column, the 1.7005× 10y ratio, the ECB `−18 %` / FR-BDF `+61…+90 %` financial-step range
(SYNTHESIS `§7 4c:343`) and the class GDP-dampening band are **disclosed, never a clause, never tuned toward**.

---

## §5 APPLY LIST, SNAPSHOT/BEFORE, TAGS

**Tag family `L38*`** — `L38A` the battery, `L38B` the closing pass, `L38R` a revert. **Not `L37*`:**
`L37A` is claimed by row 4a-B3, IN-PROGRESS (`WORKFLOW_STATUS.md:75`).

1. `mkdir research/model_build/dd_twin_port/ecb_ladder_2026-09-02/snapshot_pre_4c_H3/` and copy, **before any edit**:
   `dd_twin/model/build_joint_mce.m`, `dd_twin/probes/run_pf_battery.m`, `dd_twin/run_step.sh`,
   `dd_twin/aux/check_mce_form.py`, `dd_twin/aux/fx_q1_pos_pin.txt`, `dd_twin/aux/fx_phase_pin.txt`,
   `dd_twin/parity/pf_monetary_irf.m` (untouched, snapshotted anyway — the L35R restore lesson).
2. **BEFORE snapshots** of `dd_twin/parity/equivalence_legs.csv` and `dd_twin/parity/biphasic_legs.csv`
   into the same directory (P8/P4b are checked against these, not against memory).
3. Apply E1, E3–E7 through one `apply_4c_h3.py` in the `apply_r10p_wall.py` idiom, `--dry-run` printed
   first, **every anchor asserted exactly once in its own file**. Write E2 by hand; `checkcode` it.
4. Run battery **`L38A`** (`zsh dd_twin/run_step.sh L38A`). One MATLAB at a time.
5. Digest prints: the full 200-quarter `irf.S`; the four runs' hump/hump_q/trough/trough_q/ratio and the
   classification token; the eight legs with both certified columns; `fx_ok`'s five terms; both pin files
   **verbatim** before and after; C-H1…C-H11; the token diff against the last green `.done`; the live
   pre- and post-battery Check O counts; `check_mce_form.py`'s three C-H7 invocations with exit codes.
6. On LAND: `refresh_before.sh L38A` (`research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/`), the pin rows as written by
   the run (never hand-edited), register **§1.-331 or the next free — read the head of
   `research/open project issues.md`, do not assume**, ledger row **4c-H3 → LANDED | L38A | §1.-<n>**,
   row **5.1 → UNBLOCKED**, a dated SYNTHESIS **addendum** (never a body rewrite, the §1.-297 rule)
   recording the terminal classification, then the closing pass **`L38B`**.

---

## §6 WHAT THIS ROW DOES NOT DECIDE

- **R17** — the `FX_Q1_POS_PIN`'s first re-pin on a lagged-10y battery (adjudicated re-pin vs re-derived
  tolerance; `WORKFLOW_STATUS.md:125`). This row **adds** a third row to that file and inherits the
  question; it does not answer it. **This needs ruling R17 and the spec stops there.**
- **R18** — filed 2026-09-06 §1.-328 for row 4a-B3 (`PROVISIONAL_RULINGS.md:20-22`). ⚠ **Number
  collision, disclosed:** `pf_monetary_irf.m:433` and `STAGE_SPEC_4A_B8…:73` also name "R18" for the
  *full-path vs `W=1:60` `fx_phase` verdict* question. That is a **different** question and now needs its
  **own** number. **This needs a ruling and the spec stops there** — 4c-H3 does not renumber it.
- **R1 / R-B3(a) / `FIN_DEFAULT`** — the shipped twin stays fin-OFF and backward; this row builds a
  second exhibit, it does not promote a regime. The principal's.
- **R16** — re-admission of any leg to the R8 block. Filed, not ruled here.
- **4c's scientific question** (production's HYBRID-deepest anomaly D1, SYNTHESIS `§7 4c:342-343`) is
  **enabled** by this row, not answered by it; the financial-step sign against ECB/FR-BDF is Phase 5's.
- **Whether the hybrid's distance from R2 is acceptable.** It is a comparator. `rel-R2` runs
  0.0592 (GDP) to 0.7072 (consumption) at L36P; disclosed, never walled, never tuned toward.
