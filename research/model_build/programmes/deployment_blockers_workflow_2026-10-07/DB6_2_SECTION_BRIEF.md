<!-- written 2026-10-09 for row DB6.2 (ruling R193, register §1.-777): the shared brief every section-writing agent receives -->
# DB6.2 — brief for writing one main-text section of the RDP for the MODEL OF RECORD (the dd model, `auspac/`)

You write ONE LaTeX section of the AUSPAC Research Discussion Paper (`documentation/rdp/`, built with tectonic; preamble
`documentation/rdp/preamble.tex`, bibliography `documentation/rdp/refs.bib`). The paper used to describe the archived levels model
(`archive/au_pac.mod`, "the feature reference"); that text has been moved verbatim to `documentation/rdp/appendix/reference/R*.tex`
(Appendix~\ref{app:reference}). The main text must now describe the model of record: the dd-form joint model
`auspac/model/consumption_joint.mod`, built from the blocks `auspac/blocks/<block>.mod/.m`.

## Sources (read them; every number you write must come from one of them)
- `documentation/AUSPAC_MODEL_DESCRIPTION.md` — GENERATED from the compiled model: §0 what the model is, §1 every equation by block in its
  Dynare text with an economics paragraph per block, §2 the variable glossary, §3 every parameter with value and provenance class, §4 the
  minted belief loadings. This is the primary source for equations and notation.
- `auspac/blocks/<block>_block_report.txt` — the estimation report of each block: estimates, t-statistics, samples, which coefficients
  are ESTIMATED / HELD / ported, and (since row DB2.2) `ANCHOR TEST` lines: native estimate against the carried value.
- `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db2/provenance.tsv` and `anchor_tests.md`.
- `auspac/probes/class_table_report.txt` — the standard shocks' responses in the three regimes (R0, MCE = the "PF" column, HY), with
  the class bands. Quote a response as "about X" with the regime named, from this file only.
- `auspac/scenario/DISCLOSURES.txt` (36 numbered lines) and `auspac/KNOWN_LIMITATIONS.md` — the standing disclosed properties; cite a
  disclosure by its number ("disclosure 11").
- `research/open project issues.md` — the register; read it for RULINGS (R-numbers, §1.-N entries), never for parameter values.
- The archived section for your area under `documentation/rdp/appendix/reference/` — for tone, economics the dd model kept, and the
  estimation history of ported coefficients. Do not copy its numbers: they are the reference's.
- `python3 auspac/aux/model_facts.py <name>` gives a parameter's live value; `--like <substr>` searches. USE IT for every parameter
  value you quote (a pre-commit guard, Check G, fails any added line quoting a value the compiled model does not carry).

## What the section must contain
1. For each block in your area: the behavioural equation(s) rendered in LaTeX faithfully from the Dynare text (map variable names to
   readable math notation and define the notation once; keep the model's own names in `\texttt{}` beside the math the first time), the
   target (for PAC hosts: the composite target and its components and kinds dd/dl/ll), the adjustment dynamics (error-correction speed,
   lags), the expectation term (R0: the belief-VAR PAC expectation; MCE/HY: the m=1 forward recursion, Appendix~\ref{app:solution}),
   and the identities that close the block.
2. Provenance, honestly: for each coefficient that matters, its value, whether it is ESTIMATED on Australian data (with t and sample
   from the block report), PORTED from the reference or the class, CALIBRATED, or IMPOSED, and — where the block report prints one — the
   anchor test (the data reject / do not distinguish the carried value). The project's coefficient policy: impose theory targets,
   estimate speeds and short-run dynamics, calibrate only where unidentified, and disclose.
3. The block's key responses from the class table (one short paragraph, regime named, band named).
4. Disclosed limitations: cite the DISCLOSURES lines and register rulings that bear on the block.
5. One closing paragraph "Relation to the feature reference": what the dd block keeps, changes or drops relative to the levels model,
   pointing to Appendix~\ref{app:reference}.

## Rules
- Write ONLY your file. Do not edit any other file, do not run MATLAB, do not build the paper (another session builds it).
- LaTeX: `\section{...}` for your section, `\subsection`/`\subsubsection` below it. Use only the macros in `preamble.tex` (`\gap`, `\trend`,
  `\PV`, `\tgt`, `\secm`, `\secnm`, `\secnmk`, `\secdw`, `\secag`) and standard amsmath; escape underscores inside `\texttt{}`.
  Cite only keys that exist in `refs.bib` (grep it); write no new bib entry.
- Labels: every label you define must start with your prefix (given in your task) — `sec:dd_<area>`, `sec:dd_<area>_<sub>`,
  `eq:dd_<area>_<name>`, `tab:dd_<area>_<name>`. Never define a label that already exists in `documentation/rdp/` (grep `\label{`).
  You may reference: `app:pac`, `app:equations`, `app:variables`, `app:parameters`, `app:data`, `app:solution`, `app:oos`, `app:record`,
  `app:reference`, `sec:properties`, and the other new sections' top labels `sec:dd_overview`, `sec:dd_expectations`, `sec:dd_supply`,
  `sec:dd_households`, `sec:dd_investment`, `sec:dd_labour`, `sec:dd_prices`, `sec:dd_trade`, `sec:dd_fiscal_monetary`.
- No dimension counts (number of equations, variables, parameters) except the block's own equation count from the description.
- Evidence discipline: say what is ESTIMATED versus assumed; if you cannot find a number, write the sentence without it rather than
  guessing; never present an inference as a measured fact. A comparator band is a comparison, not a requirement.
- Voice: academic third person, RDP style, like the archived sections; no bullet-heavy prose; no "we built"/"the session" language;
  no register jargon in the reader's face (a ruling may be cited as "ruling R203" in a footnote, not explained at length).
- Length: about 250–450 lines of LaTeX for a block section (the overview and expectations sections may be longer).

## Report back (your final message)
The file path and line count; every label you defined; every parameter value you quoted with the `model_facts.py` value you checked it
against; every response number with its class-table line; and any claim you could not verify (listed, not written into the file).
