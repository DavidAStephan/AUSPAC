# Style brief for the readability pass on the AUSPAC paper (2026-12-07)

The principal's instruction: "read through the RDP and make it more readable ... make it read more like an RDP not an AI generated
document ... we want this to be a publishable paper". The paper is `documentation/rdp/main_rw.tex` with its sections in
`documentation/rdp/sections_rw/`. This brief is what every section editor works to.

## 1. The reader and the voice

The reader is an economist at a central bank, a treasury or a university who knows what an error-correction model and an impulse
response are, has never seen this codebase, and is reading a Reserve Bank of Australia Research Discussion Paper (think of RDP 2019-07,
"MARTIN Has Its Place", or the Banque de France FR-BDF working paper). They want to know what the model assumes, why, what was
estimated, and how the model behaves. They do not want to know how the model was built, tested, audited or version-controlled.

- Write as the authors of a research paper: plain declarative sentences, "we" where a choice is ours ("we calibrate", "we impose").
- Lead with the economics. Each subsection opens with one or two paragraphs that say, in words, what the equation determines, the
  economic idea behind it, what is specific to Australia, and which model it follows. Then the equations. Then the estimates. Then the
  chart. A reader who skips the algebra should still follow the section.
- One idea per paragraph, and paragraphs of four to seven sentences. Break up the long, comma-chained sentences.
- State a caveat once, where it matters, in one or two sentences. Do not repeat it in other sections and do not stack qualifications.
- Australian spelling; "per cent", "percentage points", "basis points"; "the March quarter 2020"; Title Case for section, table and
  figure titles.

## 2. Vocabulary: internal words never appear in the rendered text

These words describe our build and audit process. A reader has no use for them. Replace or remove them.

| internal | write instead |
|---|---|
| the model of record, the dd model, the joint, the compiled model | the model, AUSPAC |
| the feature reference, the reference, the levels-form model, the archived model | "an earlier version of the model"; mention it only where a coefficient's value comes from it |
| ported, ported by value | carried over from the earlier version of the model |
| host, PAC host | PAC equation, or name it: "the consumption equation" |
| minted, the mint | computed (the expectation weights are computed from the VAR's coefficients), implied |
| belief core, belief layer, companion, satellite | the belief VAR (one term; "its core equations" if a subset is meant) |
| loadings (of expectations on states) | weights |
| leg | term, channel |
| kind dd, kind dl | "a trend component" / "a stationary component"; say once what the distinction does, never "kind" |
| launch, data-launched baseline, no-shock path | the baseline; "the baseline projection, which starts from the latest data" |
| live (the live rule, live activity) | "the model's own", "actual" |
| R0 / MCE / HY in running prose | "the backward-looking regime", "the model-consistent regime", "the hybrid regime"; the abbreviations are for tables, figure legends and parentheses after first use in a section |
| wall, walled, gate, battery, probe, arm, row (of a test), scoreboard, pin, ratchet, token, guard, pre-commit, ledger, ruling, register, strip, landing, tier, screen | describe the economics: "simulation", "shock", "test", "tolerance", "check"; or cut |
| class band, class table, inside/outside the band | "the range reported by comparable models"; say which models |
| extremum; lead lobe | peak or trough; initial response |
| disclosed, disclosure, "is disclosed as" | just state the fact ("the speed is calibrated") |
| row names, ruling numbers, register sections, disclosure numbers (R387, IS1, BL1b, §1.-1244, R9-P) | never |
| file paths, script names, `.mod` line numbers, report file names | never in rendered text (they stay in `%` comments) |
| `\texttt{AU\_...}` variable code names and `\texttt{au\_...}` parameter code names | not in running prose. The variable tables (Appendix `app:blocktables`, Appendix `app:variables`) map notation to code. If a sentence only exists to give a code name, cut it. |

"Belief VAR", "PAC", "target", "growth-neutrality correction", "model-consistent expectations" are the paper's own terms and stay.

## 3. Habits that make text read as machine-written: avoid all of them

- The reflexive contrast: "X is measured rather than assumed", "a calculation rather than a further estimation", "comparisons, not
  requirements", "structural differences, not evidence of better fit". Say what is true. Use a contrast only when the reader would
  otherwise assume the opposite.
- The defensive disclaimer: "this is evidence of convergence on the tested paths; it does not establish exact neutrality". If a limit
  matters, state it plainly once: "We test this at a 200-quarter horizon only."
- Sentences about the document or the process: "Every response quoted is read from...", "the tables are regenerated whenever...",
  "this is checked by a guard", "the text says where its value comes from". Cut. One roadmap sentence at the head of a section is enough.
- False precision in prose: "−0.3400 per cent at quarter 9". Write "GDP falls by about 0.35 per cent after two years". Tables carry the
  digits. Round to what an economist would say aloud, usually two significant figures. Never round in a way that changes a comparison.
- Lists of every exception. Give the pattern and the one or two cases that matter; the rest goes to the appendix file (section 5).
- Bold type in running text, em dashes, semicolon chains, "the former/the latter", "respectively" lists of six numbers,
  parenthetical asides inside parenthetical asides, three-item rhetorical lists, and paragraphs that end by restating themselves.
- Stating that something "is reported", "is named", "is listed" instead of reporting it.

A worked example. Before:

> The first property is that the model, simulated backward from the data-launched baseline with no shock, settles on a balanced growth
> path rather than drifting. [...] The output gap (`AU_Y_GAP`, a fraction) is −0.0132 in the launch quarter and stays within 0.001 of
> zero from 2060Q4, about 34 years on. [...] The no-shock projection carries a disclosed swing in unemployment in the first projected
> quarter, from 4.45 to 4.06 per cent, which scenarios do not inherit because they publish deviations from the no-shock path.

After:

> Left to run without shocks, the model converges to a balanced growth path (Figure X). Output and each expenditure component grow at
> about 2¼ per cent a year over the last two decades of a fifty-year projection. The output gap, which starts at −1.3 per cent, closes
> slowly, and the unemployment rate settles at the NAIRU of 4.2 per cent. Inflation returns to the 2.5 per cent target. Unemployment
> falls sharply in the first quarter of the projection, from 4.45 to 4.06 per cent, a starting-point effect that does not affect
> scenario results because those are reported as deviations from this baseline.

Another. Before: "Its speed is calibrated at 0.12, carried from the earlier model and not re-estimated in the consumption block; ... the
value-added price's is FR-BDF's 2026 estimate, which the slower native fit rejects." After: "We calibrate the adjustment speed of
consumption at 0.12. For the value-added price we use the FR-BDF estimate of 0.05; the Australian data prefer a slower speed."

## 4. Things you must not change

- **Mathematics.** Do not alter any displayed equation's content. You may delete an equation only by moving it, with its label, to
  your appendix file.
- **Numbers.** Never introduce a number that is not in the source text, the generated tables, or a file the source's own `%` comment
  cites. Rounding a quoted number is allowed and encouraged in prose. Never recompute.
- **Labels.** Every `\label{...}` in your file must still exist afterwards, in your section file or in your appendix file. Other
  files cite them. Do not rename one. Keep every `\cite` key spelling.
- **Generated tables and figures.** `\input{tables/...}` and `\includegraphics{...}` lines are generated artefacts: move them, never
  edit their files. Lines marked `% EDITOR 2026-12-07` record tables already moved to Appendix `app:blocktables`; refer to those tables
  as "Table~\ref{...} in Appendix~\ref{app:blocktables}" at most once per equation, and delete the marker line when done.
- **Provenance comments.** Lines beginning `%` are the audit trail: they say where each number comes from. Keep each comment next to
  the sentence it supports. When you cut a sentence, cut its comment. When you move text to the appendix file, move its comments too.
  You may add `%` comments. Inline trailing `% ...` comments on a sentence may be moved to the next line.
- **Substance.** Do not change what the paper claims. Keep every statement that a coefficient is calibrated, imposed or carried over,
  every statement that a result is outside the range of comparable models, and every known failure of a test, once each, plainly.
  If you do not understand a sentence well enough to restate it, keep it closer to the original.
- **Other files.** Edit only the files assigned to you. Do not build the paper (the editor builds). Do not run MATLAB. Do not commit.

## 5. Where cut material goes

Material a specialist would want but that slows the body goes to your appendix file, `documentation/rdp/appendix/detail/<name>.tex`
(you create it). Typical candidates: how a data series was constructed; tests of a calibrated value against the Australian estimate;
alternative specifications that were tried; unit-bridge bookkeeping; tolerance settings; long lists of exceptions; notation tables.
Write it as readable appendix prose under `\subsection{...}` headings that mirror the body ("The Non-mining Value-added Price"), in
the same voice and vocabulary as this brief. Do not give the file a `\section`; the editor wraps it. Short points can instead become
footnotes. Process narrative (how something was tested, which run, which commit) is deleted, not moved.

## 6. Figures

- Each chart is discussed where it sits: put the float (`[tbp]`) immediately after the paragraph that first refers to it, and write
  two to five sentences that tell the reader what to see in it. For the historical contribution charts
  (`figures/dd_contrib_*.pdf`), the plotted data are in `figures/contrib_tables/*.csv`: read the CSV and describe what actually drove
  the series in named episodes (the mining boom, the 2008–09 downturn, 2020–21). Keep such statements qualitative unless you quote the
  CSV exactly.
- Captions are Title Case names; notes go under the figure in `\footnotesize`, starting "Notes:" or "Sources:".

## 7. What to hand back

Your final message, in this order: (1) files written; (2) rendered-length change, roughly (lines before and after); (3) every claim
you cut outright rather than moved, in one line each; (4) anything you were unsure of and left close to the original; (5) any label
you moved to the appendix file.
