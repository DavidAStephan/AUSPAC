# Programme A3: design briefs for the thirteen findings of audit 3 (common instructions for a design agent)

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

You are a DESIGN agent for one group of findings from `research/model_build/programmes/close_out_2026-11-13/evidence/audit3/`
(read `SYNTHESIS.md` and the part report named in your task first). The principal has ruled (R448, register §1.-1184) that all
thirteen findings are to be tested and fixed. The main session owns MATLAB and the live tree; you prepare the design so the main
session can run it. Read `CLAUDE.md` at the repo root: its rules bind you.

## Hard limits
- NO MATLAB, no Dynare, no battery, no `run_*.sh`. One MATLAB runs at a time on this machine and the main session has it.
- Do NOT edit anything under `auspac/`, `archive/`, `data/`, `documentation/` or the register. Do NOT commit, stash, checkout, branch.
  Read-only git (`git show`, `git log`, `git diff`) is fine.
- Write ONLY: your spec `research/model_build/programmes/close_out_2026-11-13/specs/a3/<GROUP>.md` and scripts under
  `research/model_build/programmes/close_out_2026-11-13/tools/a3/`. Scratch copies go in
  `/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/a3_<GROUP>/`.

## Where things are
- The live model: `auspac/model/consumption_joint.mod` (GENERATED; joint 124cabfbb2df). Its sources: `auspac/blocks/<block>.mod` and
  `<block>.m` (estimation), `auspac/model/build_joint.m`, `auspac/model/apply_review_rows.m` (text patches applied to the generated
  joint: every "ROW xx" there is a landed review row, most in GAP FORM with a switch parameter and an `X_AU_...REF` reference exogenous
  filled on history in that file and on the projection in `auspac/parity/auspac_baseline.m`). Model state: `python3
  auspac/aux/model_facts.py <name>` (never grep a value from prose). Parameter provenance: `auspac/aux/provenance.tsv`.
- Rulings and history: the register `research/open project issues.md` (quote it in shell; huge: grep, do not read whole).
  Disclosures: `auspac/scenario/DISCLOSURES.txt` (numbered lines; long lines). Rulings are SOFT barriers (principal 2026-11-12): a
  closed ruling means "double-check, re-test, record", not "do not touch"; but you must FIND and CITE every ruling, kill clause and
  earlier test that bears on your items (grep the parameter names, the equation names and the finding's words), with what was measured.
- Reference models: FR-BDF 2019 (wp736), FR-BDF 2026, ECB-BASE (WP2315), ECB-MC, ECB-(RE)BASE. The memory notes
  `/Users/davidstephan/.claude/projects/-Users-davidstephan-Documents-AUSPAC/memory/reference_*.md` say where the PDFs / extracted
  texts are; `find . -iname "*wp736*" -o -iname "*2315*" -o -iname "*frbdf*" | head` also helps. The principal's standing ruling (R440):
  on a PAC target's definition, build the form the reference models use; ask only where they disagree.
- Policy: impose theory targets, estimate speeds and short-run dynamics, calibrate only where unidentified and disclose; never impose
  a stylised fact against a significant estimate. Unit classes (percent vs fraction) need a VISIBLE /100 or *100 bridge.
- Walls that block: forward wall W3e (each PAC host's two late roots must be <= 0.99288; open by ruling on the price host `AU_PQ_NM`
  ONLY; the consumption host `AU_HH_COR` sits at 0.986 and the dwelling host at 0.989 on the record), W2 (price expectation ratio
  8.4e-03 against 1e-2), the long-run neutrality rows (`auspac/probes/lr_neutrality_report.txt`, pin `auspac/aux/lr_pin.txt`,
  tolerance 0.05 at Q200), Check SEC S3 (sector responses to a global efficiency rise within 0.85..1.15).

## The dev tier (Tier D) patch interface: what you must deliver per fix
`DEV_MCE=1 DEV_PATCH=<script.py> DEV_SET="p=v,..." zsh auspac/run_dev.sh <label>` copies the live joint to a workspace, applies DEV_SET
(rewrites existing parameter assignment lines) and THEN runs `python3 <script.py> <path to workspace joint>`, then runs every class shock
in R0 and MCE against the record. So:
- A patch script takes the joint path as `sys.argv[1]`, edits the text, asserts every anchor occurs exactly once, prints what it did.
  Examples to copy the idiom from: `research/model_build/programmes/close_out_2026-11-13/tools/dev_patch_ry.py`, `dev_patch_ihr.py`,
  `dev_patch_audit2.py`. A NEW parameter must be declared (insert after the line `parameters`) and assigned (insert before the line
  `model;`) inside the patch, and its value read from an environment variable with a default so the main session can sweep it.
  A NEW endogenous variable needs a declaration after the line `var` and an equation with a `[blockname='',name='X']` tag line.
- In the dev tier a patch may shift the no-shock path (the tier reads deviations from the variant's own no-shock path). Say whether
  yours does, because the LANDING form must be gap form (no move of history, estimates or the no-shock path) or a re-estimation.
- VALIDATE each patch: copy `auspac/model/consumption_joint.mod` to your scratch folder, run the patch on the copy, confirm it exits 0,
  and show the `diff` of the changed lines in your spec. A patch that was not run on a copy is not delivered.

## What the spec must contain, per finding
1. The finding in one paragraph, with the CURRENT equation(s) quoted from the joint (name tag and line) and from the block source
   (`file:line`), and every parameter's live value and provenance.
2. History: each ruling, disclosure line and earlier test that bears on it (register section numbers), and what was measured then.
3. The reference models' form, with equation and page numbers, read from the PDFs/texts (say `[not read]` if you could not open one).
4. The proposed fix (one preferred, alternatives ranked), as algebra with unit bridges visible; whether it changes the no-shock path;
   what the landing form would be (which source file(s), which switch, which reference exogenous, re-estimation needed or not).
5. The Tier D patch script path(s), the env variables, the exact `run_dev.sh` command lines to run (with `DEV_CERTS` if a subset of
   shocks is enough; shock names are those in `auspac/probes/class_table_report.txt` `ARM` lines, e.g. `eps_i, eps_g, eps_c, eps_s,
   eps_tot_perm, eps_wdr, eps_pQ_nm, eps_eff_bar, eps_pop_bar`), and WHAT TO READ: which cells, the expected sign and rough size, and
   what result would reject the fix.
6. Any DATA test needed first (a regression in the block's own frame): deliver it as a MATLAB script draft under `tools/a3/` that the
   main session can run (model it on `tools/ih_target_t0.m`: CWD and paths, `get_series` / the dbase the block reads, plain OLS with
   t-statistics, a text report written to `evidence/a3/`). State the decision rule BEFORE the result (e.g. "include if |t| >= 1.96
   against zero and the sign is the theory's; otherwise close by measurement and disclose").
7. Risks: which wall each fix is likely to touch and why.
Mark every claim `[stated]` (you read it in code or a report), `[inferred]`, or `[assumed-absent]`. Do not present arithmetic as a run.
Keep the spec under 400 lines. Finish with a 15-line summary: per finding, the fix, the command, the decision rule.
