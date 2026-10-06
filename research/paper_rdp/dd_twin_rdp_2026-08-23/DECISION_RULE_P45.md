# DECISION RULE P45 — STAGE 3: the paper, and the framing question the authority split already settles

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT TO THE PAPER.** Successor to `DECISION_RULE_P44`, which is not
edited. Driver §3 **STAGE 3**, and driver §1 criteria **2, 3, 4 and 5**.

---

## §0 THE FRAMING QUESTION, AND WHY IT IS NOT MINE TO CHOOSE

Driver criterion 2 says *"THE PAPER DESCRIBES THE MODEL IT DOCUMENTS"*, and driver §3 says to
*"rewrite `S01…S12`, section by section"*. Read alone, that says: make the RDP describe the twin.

⛔ **BUT `HANDOVER.md` §5 ALREADY SETTLES WHAT THE TWIN MAY BE THE AUTHORITY FOR, AND IT IS NOT
THE PAPER'S QUANTITATIVE CONTENT.** In its own words:

> **Authoritative:** the dd-form structure and its six PAC blocks; the perfect-foresight solution
> and every PF exhibit; the parity record as **evidence**; the twin's own estimates.
>
> **NOT authoritative** — *"and this list matters more in six months than the one above"*:
> **response magnitudes** (no blocking test), **response phase** (RED on all four legs),
> **regime uniqueness** (existence only), and anything the four OPEN guard gaps would have caught.

**STAGE 1 HAS NOW MEASURED THE SIZE OF THAT.** 81 of 83 magnitude comparators outside the retained
band; 71 of 74 decidable phase legs missed; 10 sign misses. **A paper that presented the twin's
IRFs as AUSPAC's properties would be publishing, as the model's headline results, numbers the
project itself says are not authoritative** — and `PORT_COMPLETE.md` §6 forbids exactly that
conclusion in points 2 and 3.

⭑ **SO THE VERDICT PER SECTION IS DERIVED, NOT CHOSEN, BY ONE TEST:**

> **Does this section make a claim the twin is AUTHORITATIVE for?**
> **YES** → it must be **REWRITTEN or AMENDED** for the dd/PF form.
> **NO** → it documents the **certified reference vintage**, which still exists, is still runnable,
> and is still the only authority for that claim → **RETENTION**, with its provenance made
> explicit.

⚠⚠ **AND THE PAPER IS MISSING ONE THING ENTIRELY, WHICH IS THE REAL DEFECT.** Since §1.-130 AUSPAC
is carried in **two forms**, and **the paper does not say so anywhere.** A reader today is told the
model is the ll model, full stop. That silently overstates the ll model's standing and hides the
twin completely. **That absence — not the IRF numbers — is what criterion 2 actually catches here.**

## §1 WHAT THIS PASS WRITES

1. ⭑ **A NEW SUBSECTION IN `S02_overview.tex`: "The Two Model Forms, and What Each Is
   Authoritative For."** The one genuinely new piece of content. Carries the authority split in
   `HANDOVER.md`'s own words, the parity record as the bridge, and — stated plainly rather than
   buried — **that the twin has no blocking test that its responses are the right size.**
2. **`S03_expectations.tex` — AMEND.** The driver names it, and the twin *is* authoritative here:
   **build-time minting** and **diagonal AR(1) companions** replace the frozen-literal splice, and
   §1.-97's *every cross-state h in the twin is exactly zero* is a headline property, not a
   footnote.
3. **`S11_properties.tex` — a PROVENANCE statement, NOT a rewrite of its numbers.** Every IRF in
   §11 is computed on the reference vintage and stays there. What is added is which model each
   number comes from, and what the twin does and does not reproduce — sized from Stage 1.
   ⛔ Its *Optimal-Control Forecast Mode* subsection gets a **written DEFERRAL verdict**: the twin
   has no forecast or optimal-control mode, and the content documents a reference-vintage
   capability that still exists.
4. **`S09_trade.tex` / `S10_fiscal_monetary.tex` — SCOPE NOTES.** The driver: *"the rewrite must
   carry the absences with them."* Each gets the measured absence for its block.
5. **`S01_intro.tex` and `S12_conclusion.tex`** — a pointer in, and a disclosed limitation out.
6. **A PER-SECTION VERDICT LEDGER**, `RDP_SECTION_VERDICTS.md`, covering **S01–S12 and appendices
   A–G**, each with REWRITE / AMEND / RETENTION / DEFERRAL and a reason. Criterion 2 in full.
7. **Criterion 3 — the three deferred consumer checks.** Each follows its section: an appendix that
   RETAINS keeps its pointer at the reference vintage, and the check must then be **GREEN**.
   ⚠ **TWO ARE RED RIGHT NOW, BEFORE I TOUCH ANYTHING** (§2), and that must be resolved, not
   inherited.

## §2 ⛔ A PRE-EXISTING RED FOUND WHILE BASELINING, RECORDED BEFORE IT IS TOUCHED

Run at the start of Stage 3, on an untouched paper:

* `check_paper_dims.py` (Check I) — **PASS**, 36 claims.
* `check_appendix_tables.py` — **4.8 FAIL**: *"endo name/order mismatch vs dynare JSON; param
  name/order mismatch; `rho_pv_anchor` in dynare JSON but not model_object.json"*.
* `check_appendix_b.py` — **B1 FAIL** (`compiled eqs=433, expect endo=430`) and **B6 FAIL**
  (5 missing: `pv_anchor_i`, `pv_anchor_rlh`, `pv_anchor_ugap`, `pv_anchor_uip`, `pv_u_gap_mce`).

**DIAGNOSED, NOT CHASED.** Both read `dynare/au_pac/model/json/`, **not** `model_object.json`.
Those artefacts are dated **2026-08-20 13:06** and carry **433 endo / 736 param** against the live
`.mod`'s **430 / 735** — a **stale build**, from a vintage that still had the `pv_anchor_*`
equations. CLAUDE.md names this exact class (*"they then fail spuriously … the fix is not to
adjudicate the findings — recompile the production regime first"*).

⭑ **THIS IS NOT MINE AND IT IS NOT THE PAPER'S.** The paper is consistent with `model_object.json`
(4.2–4.7, 4.9 and B2–B5 all pass). **The verdict is recorded here so that a green at the end of
this pass is not mistaken for a red I fixed, and a red is not mistaken for one I caused.**
⚠ **THE REMEDY IS A PRODUCTION RECOMPILE**, which is the documented fix and is **not** an edit
(non-negotiable 2) and **not** an IRF re-run (non-negotiable 4) — it regenerates **gitignored
derived files** to match a `.mod` whose hash is verified unchanged. **P45-D is that call.**

## §3 THE RULES OF THE REWRITE

1. ⛔ **NO TWIN NUMBER GOES INTO THE PAPER UNGUARDED.** Driver criterion 5. Every twin figure
   written into a `.tex` gets a **Check U** registry entry in the same edit, so an unguarded claim
   is a **visible registry gap**, never silence. Check U's Stage-1 extension (§1.-133) is the
   guard, and it carries a **proved visible-failing control**.
2. ⛔ **NO PRODUCTION NUMBER IN THE PAPER IS CHANGED.** They are the reference vintage's, they are
   guarded by Checks P/I/G, and this pass has no measurement that supersedes any of them.
3. **RETENTION IS A VERDICT, NOT A SKIP**, and each one states *what* it retains and *why the twin
   is not the authority for it.* A retention that does not say so is silence with a label on it.
4. **THE PAPER MUST BUILD, AND THE BUILD IS WHAT IS CHECKED** — not the diff (⚠ 2026-07-31: the
   paper can silently NOT build). **Baseline established before any edit: `build.sh` completes,
   `main.pdf` 1.75 MiB.**
5. **Comparator bands stay WARNINGS** (2026-08-18). Nothing is tuned toward one.

## §4 THE PREDICTIONS

| # | prediction | band |
|---|---|---|
| **P45-A** | The paper still builds after every edit. | `build.sh` exit 0 |
| **P45-B** | **Check I stays PASS** and **Check P stays PASS** — this pass adds no production dimension claim and no production IRF number. | both PASS |
| **P45-C** | **Check G** (prose staleness, pre-commit, judges only ADDED lines) fires on **0** of the added lines, because every parameter value written is either read from a guarded artefact or marked. | 0 |
| **P45-D** ⭑ | **OPEN — the one I cannot derive.** Does recompiling production at `REGIME=0` turn `check_appendix_tables` 4.8 and `check_appendix_b` B1/B6 **green**? The stale-artefact diagnosis says yes. But B6's five missing entries are **`pv_anchor_*` names**, and if the appendix *authored* them from a vintage that had them, a recompile fixes B1 and leaves **B6 red for a real reason — a paper describing equations the model no longer has.** I do not know which. **No band, and I am flagging it as the one most likely to turn into a real finding.** |
| **P45-E** | The section ledger lands with **more RETENTIONS than REWRITES** — the twin is authoritative for structure and solution, and most of the paper is neither. | retentions > rewrites |

## §5 THE KILL CLAUSES

* **K1** — any battery token moves, or Check W drifts. **S-1.**
* **K2** — **the paper stops building.** Revert the last edit, and **check the BUILD**, not the diff.
* **K3** — a twin number reaches a `.tex` without a Check U registry entry **in the same edit**.
  ⛔ That is criterion 5 failing, and it is the §1.-56 failure mode: a claim that looks guarded and
  is not. **Revert the edit.**
* **K4** — I find myself **rewriting a quantitative section to quote twin numbers**. ⛔ That
  publishes as headline results numbers `HANDOVER.md` §5 says are not authoritative. **Stop.**
* **K5** — the production recompile (P45-D) changes `git hash-object dynare/au_pac.mod`. Then it
  was **not** a recompile and it is **S-2**. Verify the hash **before and after**.
* **K6** — an honest rewrite of a section needs **new economics**. **S-3: record it, size it,
  move on** (driver §4).
* **K7** — the same stage fails twice with different approaches. **S-4.**

## §6 DONE

1. Every `S01…S12` and appendix carries a written verdict in `RDP_SECTION_VERDICTS.md`.
2. The edits §1 names are made, and every twin number in them is in Check U's registry.
3. The three deferred consumer checks each carry a verdict, and their live state is **reported
   honestly** — green if green, and named with its cause if not.
4. **The paper BUILDS.** Verified by running `build.sh`, not by reading the diff.
5. Tokens and guards unchanged. Nothing committed. Production not edited.
