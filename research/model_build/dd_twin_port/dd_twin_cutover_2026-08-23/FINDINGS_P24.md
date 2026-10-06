# FINDINGS P24 — the twin's IRF/claim guard, and what the flip left behind

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + P24 working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule: `DECISION_RULE_P24.md`, pre-registered before any edit or run, **not edited after**.
Driver `research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md` §3(1). Register chain §1.-118.

---

## §1 VERDICT

**Delivered:** the twin's live prose corrected at the generator, and **CHECK U** built
(`dd_twin/aux/check_twin_irf.py` + `twin_irf_pin.txt`) — the twin's Check P analogue, with a
second section for declared defaults, both sections **seen failing** on a planted defect.
**Battery: eleven of eleven tokens unchanged. Every achieved solve residual bit-identical.**
**Stopped at** the ⛔ stage-6 wall memo — no wall chosen, per driver §2.

---

## §2 ⭑⭑⭑ THE FINDING THAT MATTERED, and it was not an IRF number

The driver expected stale **IRF numbers**. The sweep found those were the *smallest* class. What
it actually found was that **§1.-118's convention flip and §1.-88's trend flip each left behind a
trail of prose stating the OPPOSITE of the live default**, and that the trail ran straight through
the evidence the next ruling reads.

**⛔⛔ THE WORST ONE IS IN THE STAGE-6 RATIFICATION'S OWN EVIDENCE.** The §6.2 exhibit —
`pf_monetary_irf_report.txt`, the artefact the principal reads when ratifying the 5e-2 wall —
closed its attribution with:

> *"These close at stage 3 (the belief-layer STATE port) ... it is the measured pre-stage-3 record."*

**Stage 3 closed at §1.-100 and the misses did not close.** The ratification would have been taken
against a document promising the gap was temporary. In the same paragraph:

> *"Business investment additionally has no term-structure channel into its target (parity-1
> attribution, unchanged)."*

**False, and §1.-97 had already corrected it in the parity-1 report this sentence cites as its
source** — the chain `AU_I_GAP → AU_I10Y_GAP → AU_RKB_GAP →` the target is live at every link.
⚠ **This is the §1.-97 stale claim resurfacing in a second file**, and Check T is blind to it by
its own stated limit: the phrase names no `AU_*` variable inside its window.

**⚠⚠⚠ THE TRANSFERABLE LESSON: A REPORT'S ATTRIBUTION PARAGRAPH IS WHERE A RULING IS ACTUALLY
DECIDED, AND IT IS THE LEAST-GUARDED TEXT IN THE PROJECT.** Every wall in this exhibit was green
or measured-and-attributed; every number was live; and the paragraph that tells the reader *what
the numbers mean* was two rulings out of date in opposite directions.

---

## §3 THE FULL LEDGER — 16 corrections, at the generator

| # | site | claim | why false |
|---|---|---|---|
| 1 | `pf_monetary_irf.m` §6.2 attribution | *"These close at stage 3 ... pre-stage-3 record"* | stage 3 CLOSED §1.-100; misses did not close |
| 2 | `pf_monetary_irf.m` §6.2 attribution | *"business investment has no term-structure channel"* | §1.-97 measured the chain live at every link |
| 3 | `twin_baseline.m:108` | *"DEFAULT `'none'`"* | `res_carry = 'hosts'` since §1.-118, **80 lines below** |
| 4 | `twin_baseline.m:126` | *"`'none'` (default) ... the shipped convention"* | same |
| 5 | `twin_baseline.m:150` | *"`res_window` (default 1 ... bit-identical when unused)"* | `res_window = 12` since §1.-118 |
| 6 | `twin_baseline.m:160` | *"THE DEFAULT IS `'none'`, AND IT IS THERE BY A SECOND KILL"* | the kill (LEG B) is VOID (§1.-114) |
| 7 | `twin_baseline.m:174` | *"`'hosts'` remains available ... until the ship question is settled"* | the ship question was settled §1.-118 |
| 8 | `monetary_irf.m:155` | *"all residuals zero except the shock"* | the baseline carries them since §1.-118 |
| 9 | `cutover_package.m:51` | *"all residuals zero except the shock"* | same |
| 10 | `cutover_package.m:255` | *"WHAT §6 STILL OWES"* — §6.2/6.3/6.5 listed OWED | all three DELIVERED at §1.-86 |
| 11 | `cutover_package.m:257` | *"the twin is BACKWARD only ... the single largest remaining piece"* | the PF twin was built at §1.-80 |
| 12 | `monetary_irf.m:244` | *"the magnitude is 3.6 % of certified"* | live pair on its own line 50 gives **42.3 %** |
| 13 | `monetary_irf.m:455` | *"prices miss sign"* | WALL P8 in the same report reads `: true` |
| 14 | `pf_monetary_irf.m:41` | *"LEG C 1.183e-04"* | LEG C moved twice since; live **7.539e-05** |
| 15 | `pf_monetary_irf.m:44` / `pf_e2_e3.m:36` / `pf_exhibit_setup.m:18` | *"trend-OFF"* / *"DEFAULT FALSE"* | trend-ON ruled §1.-87, executed §1.-88 |
| 16 | `tot_parking.m` T7-D block | *"WALL T7 ... still FAILS"*, *"attempted twice and killed twice"*, *"killed on LEG B"* | T7 PASSES; five attempts; LEG B VOID |

**The fix pattern, in every case where one was available: DERIVE, don't restate.** A corrected
sentence goes stale on the next flip; a derived one cannot.

* `twin_baseline` gained a **fifth output** `desc` — the options **this call actually resolved**.
  Purely additive; every existing four-output call site untouched. `pf_exhibit_setup` returns it
  as `S.bdesc`. Four reports now print the baseline they ran instead of typing one.
* `cutover_package`'s §6 block **reads the three exhibit reports** and prints each one's own
  verdict token. It can now only go stale if an artefact does.
* `monetary_irf`'s price magnitude and its sign/phase word are **computed**.
* `pf_monetary_irf`'s horizon disclosure is **read from `pf_phase2_report.txt`**.

---

## §4 ⚠ NAMED AND NOT DONE — deliberately, and each is a change this pass was not scoped to make

1. **`tot_parking`'s T7-D block is now a TAUTOLOGY.** It was built to run `'hosts'`/12 as a
   counterfactual against a `'none'` wall; §1.-118 made `'hosts'`/12 the default, so both arms
   resolve to the same baseline and it reports that WALL T7 agrees with itself. **Inverting the
   counterfactual to the superseded `'none'` arm is a BEHAVIOUR change** and would have broken
   this pass's own K2. It is labelled a tautology in the report and left computing exactly what it
   computed. *Recommended follow-up: invert it, so the pair stays visible.*
2. **Two probe REPORT strings re-emit a stale default if the probe is re-run**
   (`eff_regime_probe.m:140` *"opts.trend itself stays default-FALSE"*, `pf_wedge520_probe.m:219`
   *"res_carry default still 'none'"*). They differ in kind from a stale comment: a re-run stamps
   them with today's date. Adjudicated **HISTORICAL** in the pin (dated diagnostics, not in the
   battery, out of rule P24 §0.1's predicate) — but that is a judgement, not a non-issue.
3. **A pre-existing `%%` escape bug** prints a literal `%%` into the reports at
   `monetary_irf.m:483/491` and `tot_parking.m:360` (*"consumption 84.79%%"*). Observed, **not
   fixed** — malformed output, not a stale claim, and this pass is scoped to the latter.
4. ⛔⛔ **`rb3a_probe` LEAVES THE GENERATED MCE MODEL IN ITS COUNTERFACTUAL STATE — found by
   running it last.** It calls `build_joint_mce(struct('fin', true))` and does not restore, so
   `consumption_joint_mce.mod` keeps `AU_I10Y_GAP` as the 40-quarter forward average against a
   `FIN_DEFAULT` of `false`. **This is the twin's instance of the production hazard CLAUDE.md
   already documents** (*"running the REGIME=1 gate LAST leaves the build artefacts in MCE
   state"*) — same shape, different model, unrecorded here until it happened. Restored by
   re-running the PF battery; **trap written into `dd_twin/README.md`**. ⚠ `git status` was the
   only detector: no gate reads the file, no token moves, and the probe prints `KILL at K2`
   either way. **A tracked generated artefact is a guard; an untracked one would have been
   silent.**
5. **`t7_pair_ok`** in `tot_parking.m` was assigned, commented *"reported"*, and read by nothing;
   its content is also now vacuous. Corrected to a `[superseded]` note rather than deleted.

---

## §5 CHECK U — what it does and what it cannot do

**S1 EXHIBIT NUMBERS** — 11 registry claims, explicit (Check P's doctrine), resolved against the
twin's own generated reports (17 quantities). Tolerance: half a unit in the last published digit.
**S2 DECLARED DEFAULTS** — 6 owning declarations checked unconditionally; a ratchet sweep over
every other default claim under `dd_twin/`, 8 candidates, all adjudicated in `twin_irf_pin.txt`.

**⚠ S2's ratchet found nothing live on its first run, and that is recorded rather than dressed
up.** Every live defect this pass found was either in the file S2a checks unconditionally
(`twin_baseline.m`) or in **report prose S2 cannot see at all**. S2b's value is prospective.

**Two guard bugs were caught by its own controls and are worth carrying:**
* ⚠⚠ **The LEG C read was anchored on `"LEG C"` and picked up a NARRATIVE 4.977e-03 six screens
  above the wall line** — two orders wrong, and entirely plausible. The same loose pattern had
  gone into `pf_monetary_irf.m`. Both are now anchored on the wall line. **A read that looks right
  is the §1.-111 class, and it does not announce itself.**
* ⚠ **The unanchored default regex read the guard's OWN motivating note as a declaration** — the
  note quotes ``a comment still reading `DEFAULT 'none'` ``. Every prose pattern is now anchored on
  its option name.
* ⚠ **The Unicode minus.** Every twin doc writes peaks with U+2212 and arrows with U+2192. A
  registry written with ASCII matched **nothing** and printed five "claim not found" gaps. A guard
  that silently checks zero claims is the failure this file exists to prevent — hence the loud gap
  report and the normaliser.

**Stated limits, in the file:** S1 cannot find an *unguarded* claim (Check P's deliberate trade —
a registry gap is visible, a heuristic's false positives are not); S2 cannot see a claim about
*behaviour* that was true only under the old default; neither reads the model; and neither can
detect a report older than its generator — **run the battery first**.

---

## §6 PREDICTIONS, scored

| | prediction | outcome |
|---|---|---|
| **P-A** | regenerated reports differ in prose and run stamps only | **HELD**, with one stated exception: the price magnitude, which the pass deliberately converted from typed to derived (#12). Every peak, residual, wall and share bit-identical. |
| **P-B** | the typed 3.6 % is really **42.3 % ± 0.2 pp** | **HELD exactly — 42.3 %** |
| **P-C** | *"prices miss sign"* should say **phase** | **HELD** — WALL P10 is the failing one (twin Q37 vs certified Q5) |
| **P-D** | S2 finds ≥4 stale default claims before, 0 after | **HELD** — 6 before (#3–#7, #15), 0 after |
| **P-E** | ⭑ **WITHHELD** — no prediction of the registry's size, because a number predicted from material I am authoring in the same pass is not evidence (§1.-118's P-JJ1 device) | correctly withheld; the registry's **coverage** is stated in §5 instead |

---

## §7 KILL CLAUSES — all five discharged

| clause | result |
|---|---|
| **K1 TOKEN** | **11 of 11 unchanged**, including `PARITY 2 ... ALL WALLS PASS` |
| **K2 NUMBER** | every computed number identical except the one **deliberately derived** (#12), stated as an exception rather than absorbed |
| **K3 REGISTRY** | Check U exits 0 on the corrected tree |
| **K4 CLAUSE 10** | 10 relres readings compared; **9 bit-identical**; the 1 that differs is a **quoted historical figure in prose**, not an achieved residual. No solve regressed. |
| **K5 CONTROL** | both sections **seen failing** on a planted defect, both files restored **byte-identical** — evidence in `check_u_negative_controls.txt` |

---

## §8 METHOD CARRIED FORWARD

* ⭑⭑ **DERIVE, DON'T RESTATE.** Sixteen stale claims, and the ones that had gone stale *twice*
  were all typed. The fix that lasts is a fifth output and a `fileread`, not a better sentence.
* ⚠⚠⚠ **A REPORT'S ATTRIBUTION PARAGRAPH IS WHERE A RULING IS DECIDED.** Guards read numbers;
  rulings read paragraphs. §1.-97 said this about `monetary_irf.m`; it was true again, in the
  file that feeds the next checkpoint, two years of register entries later in model time.
* ⚠⚠ **A FLIP'S PROSE DEBT IS PAID AT THE FLIP OR NOT AT ALL.** §1.-118 correctly marked two
  paragraphs `[superseded]` and added its ⭑⭑⭑ ruling note — and still left the header, the
  enumerated list and the `res_window` line stating the old defaults as current, in the same file.
* ⚠ **A GUARD'S OWN EXPLANATION IS PART OF THE CORPUS IT SCANS.** Writing "the bug was a comment
  reading `DEFAULT 'none'`" put a `DEFAULT 'none'` in the file and the guard read it.
