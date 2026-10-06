# ROW W0.1 — R70 IN THE INSTRUMENT (the horizon, and the SETTLED clause)
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8b761e73 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0) — the form CLAUDE.md's investigation
     protocol item 5 asks for. THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 92d3165b07fa. Both are recorded so neither is mistaken for the other. -->

<!-- workflow: research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md §3 Phase W0
     ruling: R70, register §1.-468 | clauses: dd_twin/aux/STANDING_CLAUSES.md v9
     snapshot: research/model_build/dd_twin_port/lean/snap_W0.1/ (lr_probe.m.orig 652a30b1, check_lr_neutrality.py.orig 1c3f2757, cmp_lr_verdicts.py.orig b1c485dd)
     model of record: dd_twin/model/consumption_joint.mod 92d3165b07fa — UNTOUCHED by this row -->

**No model change. No battery.** This row changes the *instrument* only: one MATLAB probe, one Python scorer, one
historical comparison script. Nothing in `dd_twin/model/` and nothing in `dynare/` is edited.

---

## 1. The object, read leg by leg

| leg | file:line (before) | what is there today |
|---|---|---|
| the horizon | `dd_twin/probes/lr_probe.m:41` | `T = 400;` — the charter §11.9 horizon |
| the override | `lr_probe.m:45` | `LR_T` env var, integer ≥ 50, sets `T` |
| the token | `lr_probe.m:376` | downgrades to `DIAGNOSTIC — NOT SCOREABLE` when **`LR_T` is set at all** |
| the row format | `lr_probe.m:56` header, `:340` printf, `:325` ABSENT printf | 11 fields: `LRROW \| wall \| arm \| regime \| object \| unit \| required \| tol \| dev@T/2 \| dev@T \| verdict` |
| the verdict | `lr_probe.m:331-336` | `okT = abs(x(T)-rT) <= tolT`; `HDEP` appended when the half-horizon is outside |
| the REPORT list | `lr_probe.m:485` (`RPT`), `:496` (LR4), `:502` (LR3) | no government-debt STOCK, no NFA STOCK — only the cumulated FLOWS `cum_B_G` / `cum_B_ROW` and the commodity-trend `AU_NFA_BAR` |
| the scorer | `dd_twin/aux/check_lr_neutrality.py:57` | `if len(f) < 11: continue` — an 11-field row is parsed, a shorter one is silently dropped |
| the scorer's test | `check_lr_neutrality.py:115` | `ok = abs(devT - req) <= tol + SLACK` — the band, and nothing else |

## 2. The change, stated as five assertions

1. **`T = 200` is the default** (`lr_probe.m:41`). Half-horizon `H = T/2 = 100`.
2. **The token downgrades on `T ≠ 200`, not on `LR_T` being set.** `LR_T=200` is therefore scoreable; `LR_T=800` is
   `DIAGNOSTIC — NOT SCOREABLE`. This is the R70 clause "`LR_T ≠ 200` is DIAGNOSIS ONLY" read literally: the token must
   describe the horizon that was solved, not which knob set it.
3. **A 12th printed field `dev@T-40`**, placed *chronologically* between `dev@T/2` and `dev@T`, so the row reads
   `… \| dev@T/2 \| dev@T-40 \| dev@T \| verdict`. `S = T - 40` (160 at the scoreable horizon).
4. **The SETTLED clause.** `okS = |x(T) − x(T−40)| ≤ tol`, the **same** `tol` the band uses (`TOLQ`/`TOLG` for wall rows,
   the peak-relative `tolT` for LR3). Verdict: `PASS` iff band **and** settled; `MOVING` when the band passes and
   settlement does not (v9's word, and a FAIL for every count); `FAIL` when the band fails, with ` MOVING` appended as a
   disclosure when settlement also fails. ` HDEP` keeps its existing meaning and position.
5. **`AU_W_G_GAP` and `AU_NFA` join the printed REPORT list.** `AU_W_G_GAP` is the compiled debt-ratio stock
   (`consumption_joint.mod:2613`, `AU_W_G_GAP = AU_B_G + AU_W_G_GAP(-1)*exp(-(g_y+pi_ss)/100)`), FRACTION class, printed
   with a visible `*100` bridge as `%GDP`. `AU_NFA` does not exist yet — N2.1 builds it; until then `lr_obj`'s `has()`
   guard prints it `ABSENT`, which is the designed behaviour and **not** a failure (REPORT rows are never scored).

## 3. The scorer's side

- Parse 12 fields; **refuse an 11-field report**: `status = NOT MEASURED`, exit **2** (cannot read), never a pass and
  never a kill. This is the anti-staleness leg — an old report must not be scoreable at the new wall.
- Recompute **both** conditions from the printed numbers (the file never trusts the probe's word): band from
  `dev@T`/`required`/`tol`, settlement from `dev@T`/`dev@T-40`/`tol`. A printed word that disagrees with the
  recomputation stays a `VERDICT MISMATCH`.
- A failing row's reason line names which leg failed (`band` / `MOVING` / both).

## 4. Reach — every consumer of the `LRROW` line (grepped, not assumed)

| consumer | reached? | disposition |
|---|---|---|
| `dd_twin/aux/check_lr_neutrality.py` | YES, positional `f[:11]` | rewritten to 12 fields; refuses 11 |
| `dd_twin/aux/check_three_regime.py` | YES, **indirectly** — its D0 fixture calls `_lrn._syn` (`:1257`) | `_syn` accepts a 9-tuple (settled by construction: `dev@T-40 = dev@T`) **and** a 10-tuple, so `check_three_regime.py` is **not edited** and must still self-test 22/22 |
| `research/.../N1_3_evidence/cmp_lr_verdicts.py` | YES, positional `f[5..10]` | made **format-aware** (reads 11- and 12-field rows) rather than left to mis-read silently — CLAUDE.md's "make it self-asserting" |
| `dd_twin/aux/STANDING_CLAUSES.md` | mentions `LRROW` in prose only (v9) | no change; v9 already specifies this row |
| the archived reports under `research/` | read by humans, and by `cmp_lr_verdicts.py` | untouched history; all 11-field, all at T = 400 |

## 5. Pre-registered acceptance (workflow §3 W0.1)

| # | test | prediction |
|---|---|---|
| A1 | `python3 dd_twin/aux/check_lr_neutrality.py --selftest` | PASS, **12 of 12** (S1–S10 unchanged, S11 MOVING-inside-band → FAIL, S12 an 11-field report → NOT MEASURED) |
| A2 | `python3 dd_twin/aux/check_three_regime.py --selftest` | PASS **22 of 22**, unchanged and un-edited |
| A3 | the live `lr_neutrality_report.txt` on disk (an 11-field `LR_T=100` diagnostic) scored | `NOT MEASURED`, **exit 2** — it was already NOT MEASURED for want of a token; now it is also unreadable at the new wall |
| A4 | one-arm smoke `LR_ARMS=eps_eff_bar LR_REGIMES=R0` | report header says `T=200, half-horizon 100`; every `LRROW` carries 12 fields; the `dev@T-40` column is populated; token reads `DIAGNOSTIC — NOT SCOREABLE` (LR_ARMS + LR_REGIMES, **not** the horizon) |
| A5 | `cmp_lr_verdicts.py` on two archived 11-field reports | unchanged output |
| A6 | `AU_W_G_GAP` appears as a `REPORT` row in the smoke | present, unit `%GDP`; `AU_NFA` present as `ABSENT` |

**Naming deviation, declared here:** the workflow calls the two new self-tests S10/S11; `S10` is already taken by the
HEALED case (`check_lr_neutrality.py:257`). They are added as **S11** (MOVING) and **S12** (old format). Same two tests.

## 6. Kill clauses

1. Any `LRROW` consumer in §4 breaks — in particular `check_three_regime.py --selftest` ≠ 22/22.
2. `check_lr_neutrality.py --selftest` loses a case (S1–S10 must all still pass; a wall cannot pass by leaving the table
   and neither can a control).
3. The one-arm smoke does not solve at `T = 200` in R0, or prints an 11-field row.
4. Any edit reaching `dd_twin/model/` or `dynare/`.
5. ⛔ **The machine rule (FB.6).** A4 is MATLAB. It is a one-arm, R0-only, backward-solve smoke — not a battery — but if
   the machine is swapping hard the smoke is deferred and A4 is reported **NOT MEASURED**, never guessed.

## 7. What this row cannot see

- Whether `T = 200` is *enough* — that is R70's premise, ruled, not tested here.
- Whether the 40-quarter window is the right window. It is v9's literal text and **provisional**; a register entry
  reverses it. Nothing in this row measures its selectivity against the live model — W0.2's battery is the first read.
- Whether `AU_W_G_GAP` settles. W0.1 only makes it *printable*; N2.3 measures it.

---

# ADJUDICATION — 2026-09-19 (written after the tests, clause by clause)

**Verdict: LAND.** Every pre-registered acceptance met; no kill clause fired.

⚠ **The ledger row reads `IN-PROGRESS`, not `LANDED`, and that is deliberate — the two are not in conflict.**
Check O's S2 defines `LANDED` *in that ledger* as battery-evidenced (`dd_twin/<TAG>.done` must exist), while this
row's own exit (workflow §3 W0.1) is the self-tests plus a one-arm smoke and owes no battery. Rather than bend a
verb or widen the guard as an unplanned side-effect (§1.-353's rule, quoted in `check_workflow_status.py`'s own
docstring), the row waits for W0.2 — the first battery to run the new instrument — and flips to `LANDED | L106A`
there. The code is complete, tested and in the tree now. Instrument only — no model change, no
battery spent, `dynare/` untouched, nothing committed.

## Prediction vs measured

| # | prediction | measured | verdict |
|---|---|---|---|
| A1 | scorer self-test PASS, 12 of 12 | **PASS, 13 of 13** — S11 MOVING, S12 pre-R70 format, **and S13** (a printed PASS the settled leg fails → recomputed FAIL + MISMATCH), a case the settled leg newly makes reachable | **MET** (one case more than pre-registered; S1–S10 all still pass) |
| A2 | `check_three_regime.py --selftest` 22 of 22, un-edited | **PASS, 22 of 22**; `diff` against HEAD is empty — the file was not touched | **MET** |
| A3 | the live pre-R70 report → NOT MEASURED, exit 2 | `⛔ PRE-R70 REPORT FORMAT: 105 LRROW line(s) carry 11 fields … CANNOT READ`, **EXIT=2** | **MET** |
| A4 | one-arm smoke prints T=200 / 12 fields / populated `dev@T-40` / diagnostic token | ran in **13 s**. Header: `T=200, half-horizon 100, settlement window 40 (x(T) vs x(160))` and `this run is AT the scoreable horizon`. **All 38 `LRROW` lines carry exactly 12 fields.** Token: `LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE)`, from `LR_ARMS`/`LR_REGIMES` — **not** from the horizon, which is the whole point of the re-scope | **MET** |
| A5 | `cmp_lr_verdicts.py` unchanged on two archived 11-field reports | output **byte-identical** to the snapshot's, 26 lines | **MET** |
| A6 | `AU_W_G_GAP` a REPORT row, unit `%GDP`; `AU_NFA` ABSENT | `AU_W_G_GAP … %GDP … −0.814824 / −0.824289 / −0.829592 | REPORT`; `AU_NFA … %GDP … REPORT ABSENT` | **MET** |

## Kill clauses — none fired

1. **No `LRROW` consumer broke.** `check_three_regime.py` 22/22 un-edited; `cmp_lr_verdicts.py` byte-identical on
   history; `check_lr_neutrality.py` is the rewritten consumer and self-tests 13/13.
2. **No self-test case lost.** S1–S10 all PASS.
3. **The smoke solved at T = 200 in R0** and printed no 11-field row.
4. **Nothing reached `dd_twin/model/` or `dynare/`.** `git status` shows four files: `lr_probe.m`,
   `check_lr_neutrality.py`, `cmp_lr_verdicts.py`, and `STANDING_CLAUSES.md` (v9, written at adoption, not by this row).
5. **The machine rule held.** A4 is not a battery — one arm, R0 only, backward solve — and it cost 13 s. The machine
   was and is swapping (2.37 GB swap, ~60 MB free pages), so **W0.2's preconditions are not met and W0.2 has not been
   started**; it needs the reboot its own row specifies.

## Two things found while building, both disclosed

**(i) ⚠ A latent defect, fixed here, that would otherwise have read as a D0 KILL at W0.2.** `check_lr_neutrality.py:111`
scores **any** `ABSENT` row as a failure. That is right for a WALL row — a wall cannot pass by leaving the table — and
wrong for a REPORT row, which is never scored at all. It had never fired: `L104A` has **1402 `LRROW` lines and zero
`ABSENT`**. Adding `AU_NFA` (row N2.1 has yet to build it) would have fired it ~42 times, every one a *new* failure
against the pin. Fixed at the source: the probe's ABSENT branch now prints the verdict word `REPORT ABSENT` for a
report-class object, so the scorer skips it exactly as it skips every other REPORT row; a missing WALL object still
prints `ABSENT` and still fails. `walls` is unaffected (neither word was ever counted), so no row-set-shrink kill.

**(ii) Exit 2 was documented and never implemented.** The docstring has promised `2 cannot read` from the start while
every `NOT MEASURED` path returned `0`. W0.1 implements it. Nothing in the battery calls this file's `main()` —
`run_step*.sh` runs the MATLAB probe, and `check_three_regime.py` calls `evaluate()` and reads the **status string**,
which is unchanged (`'NOT MEASURED'`). No caller's contract moves.

## Two V0 lines corrected against the tree

- **The model-hash "discrepancy" the workflow flagged is not one.** `92d3165b07fa` is the plain sha1; `e96abd6e68d8`
  is `git hash-object`, i.e. `sha1("blob <len>\0" + content)`. Two hash functions, one unchanged file. The probe
  stamps the git blob hash (`lr_probe.m:72`). Nothing normalises; the V0 ⚠ is closed.
- **Check TT reads PASS, not stale**, as does the rest of the sweep bar the two by-design failures (Check Z 55,
  Check Q 30 hard-stale). V0's table expected TT stale.

## What was verified on REAL output, not only synthetically

Both new legs were exercised against the smoke's own 12-field report, not just the self-test fixtures:

- **the horizon disclosure** — a pin stamped `T=400` against a `T=200` report prints `⚠ HORIZON CHANGED … DIFFERENT
  INSTRUMENTS` and leaves D0 `OPEN`: **not a kill**, as R70 requires;
- **the settled leg** — forcing one real *passing* row's `dev@T-40` away from its `dev@T` turns it into
  `⛔ NEW FAILURE … MOVING: |dev@T - dev@T-40| = 1.0123 > tol 0.0500` and `D0: FAIL (KILL)`.

On the unperturbed smoke the settled leg reports **0 MOVING** over 25 scored wall rows, so it is not firing
indiscriminately on a supply arm in R0. ⚠ That is one arm in one regime and says **nothing** about how many rows the
clause will move in MCE/HY, where §1.-462's slow mode lives. **W0.2's battery is the first honest read of that**, and
its open count is expected to differ from the T = 400 pin's 356 for two independent reasons — the horizon and the new
leg. Per R70 that difference is **not** a kill.

## Left for the next row

`lr_pin.txt` is **not** re-pinned: it still carries the T = 400 baseline and no `HORIZON` line, so the first live
score will print the horizon-change disclosure. Re-pinning is **W0.2's** exit, by hand, citing §1.-468 — the machinery
to stamp `HORIZON | T=200` into the pin is in place and `--repin` writes it automatically.
