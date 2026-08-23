# DECISION RULE P46 — I quoted a retired parameter, and chasing it found a guard gap with a live instance

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT.** Successor to `DECISION_RULE_P45`, which is **not** edited.

---

## §0 P45 SCORED

| # | verdict |
|---|---|
| **P45-A** | ✅ **HOLDS.** `build.sh` exit 0 after every edit; `main.pdf` 1.77 MiB; **zero undefined references**. |
| **P45-B** | ⚠ **HALF-REFUTED, AND USEFULLY.** Check P stayed PASS. **Check I went FAIL** on four claims — my new §2.7 states the *twin's* dimensions and Check I had **no concept of a second model** (*"claims 129 endogenous; live [378, 430]"*). Not a defect in the paper; a guard asking the wrong authority. **RE-SCOPED, not weakened** (§1.-127's move for Checks J and M), with a live control: writing production's `430` into the twin's sentence now yields `[FAIL] … live [129, 80] [twin_model_object.json]`. |
| **P45-C** | ⛔ **REFUTED. Check G fired on a line I added, and it was right.** |
| **P45-D** ⭑ | ✅ **ANSWERED, in the good direction.** The `REGIME=0` recompile turned **both** red checks green. My stated worry — that B6's five `pv_anchor_*` names were *authored into the appendix* from an old vintage, leaving B6 red for a real reason — **was wrong**: they were in the stale JSON only. Hash verified identical before and after (**K5 holds**). |
| **P45-E** | ✅ **HOLDS.** 6 RETENTION against 1 REWRITE. |

## §1 ⛔ MY ERROR, AND HOW I MADE IT

I wrote, in the S10 scope note and the verdict ledger, that production's fiscal-demand rule is
*"counter-cyclical at `phi_g = -0.1`"*. **The compiled model has `phi_g = 0`**:

```
phi_g = 0;   // RETIRED 2026-08-18 (register 1.-60, principal-directed; was -0.1 calibrated-untested).
```

⚠⚠ **HOW: I COPIED THE VALUE OUT OF REPO PROSE INSTEAD OF LOOKING IT UP.** It came from
`shock_battery.m`'s own frozen attribution registry, which I had written from a register paragraph
dating to §1.-57 — **before the retirement**. CLAUDE.md's investigation protocol step 1 is *"Start
from the model — `model_facts` for values"*, and its taxonomy says prose is **never authoritative**
for a parameter value. **I did not run `model_facts.py`, and this is the exact failure mode this
project names as its dominant one.**

**Four sites, all mine:** `dd_twin/parity/shock_battery.m:150`; five occurrences in
`shock_battery_report.txt` (generated from it); `S10_fiscal_monetary.tex:29`;
`RDP_SECTION_VERDICTS.md:46`.

## §2 ⭑⭑⭑ AND CHASING IT FOUND SOMETHING BIGGER, WHICH IS NOT MINE

**`documentation/rdp/tables/tab_fiscal_demand.tex:13` publishes `$\phi_g$ … -0.10` — in a table
whose own sentence says it "records the live values" — against a compiled `0`.** The surrounding
prose (`S10:120`, `S10:148`) describes a **live counter-cyclical stabiliser** *"shaving spending
when the output gap is positive"* and *"delivering mild countercyclical automatic stabilisation"*,
of a channel that has been **exactly zero since 2026-08-18**.

⛔⛔ **AND NOTHING COULD HAVE CAUGHT IT, BECAUSE CHECK G DOES NOT READ THE PAPER.**
`check_prose_staleness.py:244` is `path.endswith(".md") and path.startswith(("research/",
"documentation/"))` — **`.md` only.** So:

| guard | reads |
|---|---|
| Check F | the pin file's **provenance** |
| **Check G** | parameter **values** — **in `.md` only** |
| Check I | **dimensions** in the paper |
| Check P | **IRF numbers** in the paper |
| Check E | structural claims in `au_pac.mod` |

> ⭑⭑⭑ **NO GUARD READS A PARAMETER VALUE IN THE PAPER.** That is *precisely* the gap shape
> CLAUDE.md records as Check P's own origin — *"Check F reads the pin file's provenance, Check G
> parameter values, Check I dimensions; **none reads an IRF number in prose**"* — recurring one
> file-type over. **It has a live instance, published, five days stale.**

## §3 WHAT THIS PASS DOES

1. **Correct my four sites**, with the live value **read from `model_facts.py`**, not from prose.
2. **Correct the pre-existing table and prose.** ⚠ P45's rule 2 said *"NO PRODUCTION NUMBER IN THE
   PAPER IS CHANGED … this pass has no measurement that supersedes any of them."* **That clause is
   too broad and is corrected here rather than reinterpreted in place**: it was written to stop me
   substituting *twin* numbers for *production* ones, which remains forbidden. It was never meant to
   protect a published value **the compiled model contradicts** — CLAUDE.md's taxonomy is explicit
   that the compiled model is authoritative for parameter values and prose never is.
   ⭑ The retirement is **dated and cited at the site**, not silently overwritten.
3. **Build the guard.** Extend Check G's scan to the RDP's `.tex`. Its **blocking** form judges only
   the lines a commit **ADDS**, so no historical line is retroactively blocked; the `--all`
   advisory form gains the paper.

## §4 THE PREDICTIONS

| # | prediction | band |
|---|---|---|
| **P46-A** ⭑ | **OPEN — THE ONE THAT MATTERS AND I CANNOT DERIVE IT.** How many **additional** stale parameter claims does Check G report once it reads the paper's `.tex`? CLAUDE.md records **561** across `research/` and `documentation/` today, so the base rate is not low — but most of those are `.md` history. `phi_g` was found by accident, from one scope note. **I do not know whether it is alone or the first of many, and that is the single most useful number this pass can produce.** No band. |
| **P46-B** | The `.tex` extension does **not** turn Check G's **blocking** form red on this pass's own added lines once the four sites are corrected. | blocking exit 0 |
| **P46-C** | The paper still builds and Checks I/P/appendix-tables/appendix-b stay green. | all exit 0 |
| **P46-D** | Re-running `shock_battery` after the registry correction moves **no measurement** — the edit is attribution prose. | 0 numeric diffs |

## §5 THE KILL CLAUSES

* **K1** — a battery token moves, or Check W drifts. **S-1.**
* **K2** — the paper stops building. Revert; **check the BUILD**.
* **K3** — the `.tex` extension turns Check G's **blocking** form red on **pre-existing** lines.
  That would mean it is not add-only, contradicting its own docstring ⇒ **revert the extension**
  and report the finding without the guard.
* **K4** — ⛔ **I correct a paper number without `model_facts.py` output for it.** That is the very
  error §1 records. **Every correction cites its lookup.**
* **K5** — the same stage fails twice with different approaches. **S-4.**

## §6 DONE

1. Four sites corrected, each against a `model_facts.py` lookup.
2. The pre-existing `phi_g` defect corrected, dated and cited at the site.
3. Check G reads the paper; **P46-A answered, whatever the number is.**
4. Tokens, guards, build all verified. Nothing committed. `au_pac.mod` not edited.
