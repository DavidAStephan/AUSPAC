<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: 947d917 | flags:  | written: 2026-12-03 -->
# The RDP review, text side: workflow design (2026-12-03)

The external review of 2026-12-02 (`documentation/rdp/feedback-auspac-*.md`, 358 comments) was answered on the model side by the batch
committed as 947d9170b (register §1.-1236). The principal set that pass to modelling, empirical and technical issues and skipped
paper-only edits (TRIAGE.md). This pass handles the rest: wording, notation, facts in the text, disclosure of rulings, narrowing of
claims that lack a test, and a copy-edit for grammar and style.

## The work list

`worklist.json` (built by `tools/locate_quotes.py` then `tools/build_worklist.py`, reproducible) holds every comment with:
- where its quote sits in the paper sources (340 of 358 located automatically, the rest by hand: data tables and the forecast appendix);
- the model workflow's verdict and one-line fact (RULINGS_MEMO.md §6; 126 comments were never read there);
- what the batch did (`batch`);
- a **bucket**, which limits what an editor may do.

| bucket | n | what the editor may do |
|---|---|---|
| TEXT-FACT | 140 | correct the description, after checking the memo's fact against the source |
| TEXT | 89 | presentation: clarity, notation, definitions, cross-references, captions, grammar |
| DISCLOSE | 46 | state a ruled design choice or a known defect, with its reason and consequence |
| NARROW | 43 | narrow a claim with no test on this build to what is shown; no new number |
| MODEL-SYNC | 15 | the batch changed what the sentence describes (slope D1, exchange-rate history D2, real dilution D3, FEER calibration D4, MCE labour leg D5, fiscal /100, provenance classes): **off by default** |
| OWED-RUN | 10 | needs the phase-close battery or a probe: at most say which record a figure is from |
| FORECAST | 6 | forecast validation, not taken up: wording only |
| PRINCIPAL | 4 | D7, D8, D11 open: disclose neutrally, choose nothing |
| VERIFY-FIRST | 4 | 233, 271, 304, 320 touch the model: check against the compiled model first |
| CLARIFY | 1 | the referee misread: make the text unmistakable |

Units (one per file group, disjoint files, so agents run in parallel with no worktrees): FRONT (abstract, S01, S12) 23 comments,
S02 30, S03 23, S04 23, S05 32, S06 20, S07 18, S08 28, S09 28, S10 27, S11 22, A (PAC appendix) 17, EG (data and forecast appendices)
24, FH (solution and record appendices) 15. GEN, which covers the generated appendices, has 28 comments and edits nothing.

## The workflow (`workflow.js`)

1. **Units**, as a pipeline with no barrier: for each unit,
   - an **editor** answers every comment within its bucket, then copy-edits the whole file for grammar, Australian spelling, the RBA voice
     of DESIGN.md §1 and the removal of audit-trail voice. It must not change numbers, equations, labels, citations or table cells, or
     re-wrap untouched lines. It returns one disposition per comment (EDITED, DISCLOSED, NARROWED, DEFERRED, DECLINED or ROUTED), with a
     one- or two-sentence response to the referee, the source of any fact, and what is still owed;
   - an **independent verifier** reads `git diff 947d9170b` and tries to refute each disposition. It flags unsourced facts or numbers,
     meaning changes, touched labels or tables, broken LaTeX, and lazy declines;
   - a **fixer** runs only if the verifier found something.
2. **Generated** (in parallel with 1): one agent routes the 28 generated-appendix comments. Each goes to a main-text sentence, becomes a
   proposed change to `make_dd_appendices.py`, or is declined or deferred. It edits nothing.
3. **Consistency** (the one barrier: it needs every unit's results). It applies the cross-file requests (notation table, definitions in
   other sections) and harmonises the terms the units standardised, then an independent verifier and a fixer check that pass.

Size: about 44 agents, above the default guide of 10, and comparable to the 36 of the refresh at bf1ff926c. It needs no MATLAB, so it
can run beside a battery. Arguments: `{model_sync: false, copyedit: true}`; `units: [...]` runs a subset, such as one unit as a pilot.

## After the run (main session, `tools/post_checks.sh`)

- **Builds:** both papers build with no undefined reference.
- **Paper checks:** Checks I, P, F and G pass on every changed file, and the guard sweep passes.
- **Labels:** none removed.
- **Number guard** (`tools/number_guard.py`): it lists every number the pass added that no removed line carried. Each must match a
  sourced disposition or be reverted.
- **Abridged markdown:** re-generated with pandoc, with the title and abstract re-added.
- **Records:** `RESPONSE_TO_REVIEW.md` gives all 358 comments with their dispositions and responses, written from the workflow's return.
  `REPORT.md` and register entry §1.-1237 record the run.
- Nothing is committed until the principal asks.

## Not in this pass

- **Numbers:** the main text describes 547db798bba7 and the generated tables b7e77fdc54fb. The principal's rule (11-13) holds prose
  numbers until the model settles, so refreshing the response numbers is the phase-close step, after the full battery (memo §5.1).
- **Model reads:** the runs owed in memo §5.2 to §5.6.
- **Forecast validation:** Appendix G gets wording only.
