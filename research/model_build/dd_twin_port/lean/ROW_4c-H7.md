<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 371b5d0b | written: 2026-09-07 -->
# ROW 21 (ledger 4c-H7) — C-H8's STRUCTURAL NEGATIVE, EXECUTED — AND THE SENTENCE IT NAMED IS FALSE
Tag: H7P (probe-only; L49A the battery of record — no `.mod`, no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/h7_ch8_negative_probe.m, dd_twin/probes/h7_ch8_negative_report.txt, dd_twin/model/build_joint_mce.m, dd_twin/parity/hyb_monetary_irf.m, research/model_build/dd_twin_port/lean/ROW_4c-H7.md
Snapshot: research/model_build/dd_twin_port/lean/snap_4c-H7/

## Object
`hyb_monetary_irf.m:101-102` has printed beside C-H8, since 4c-H1: *"SEEN TO FAIL (not executed —
structural): inserting one space into the anchor line at `build_joint_mce.m`'s regexp would break (i)
loudly, at the match itself."* §1.-337 named the missing arm as owed and **demoted C-R7**, which
exercises the byte **comparator** and not the regeneration path. §3 Tier A: *"perturb
`build_joint_mce.m`'s own anchor"*.
⭐⭐ **THE ROW TESTS THE SENTENCE'S PREMISE BEFORE ANYTHING ELSE.** The anchor it names is the
`au_omega_pibar` override at `:217`, inside `if opts.anchor` with `ANCHOR_DEFAULT = false` (`:78`) —
and C-H8(i) calls `build_joint_mce()` **with no args**. Every arm runs a **renamed copy** in a temp root
carrying its own inputs, so `root` resolves there and `dd_twin/model/` is never written.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐⭐ **CONTROL, AN ASSERT (C-H7a)** — the **unperturbed** copy in the temp root reproduces the tracked `consumption_joint_mce.mod` **byte-for-byte** | ⛔ if it does not, every negative below measures **my scaffolding** rather than the generator, and the row must stop rather than report — §1.-359's whole failure mode |
| P2 | ⚠ **PREMISE, no band (C-H7b)**: does perturbing the **named** anchor change the no-args output at all? | if it does not, the printed sentence is **false**, and the row's job changes from *executing* the arm to *replacing* it |
| P3 | ⭐ **THE REAL NEGATIVE (C-H7c)** — perturbing an anchor that **is** on the no-args path makes C-H8(i) report **FALSE** | if no perturbation could, C-H8(i) would not discriminate on the regeneration path at all, and §1.-337's demotion of C-R7 would leave it with **no** negative arm |
| P4 | no `.mod` file, no pin, no wall, no leg scored; `dynare/` clean; `consumption_joint_mce.mod` **byte-identical** entry and exit | probe-only row |

## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/h7_ch8_negative_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐⭐ **MET** | arm `pos`: **108115 bytes, byte-identical = 1**, asserted before any negative is read |
| P2 | ⛔ **THE PREMISE IS FALSE** | arm `named`: **108115 bytes, byte-identical = 1** — inert on C-H8's own path |
| P3 | ⭐ **MET, 3 of 3** | `end;`-append (`:209`) → **107186** bytes (**−929**), byte-identical **0**, **no error**; var-declaration (`:202`) → **108020** (**−95**) and silent **under the pre-4c-H7 assert**, **ERROR (loud)** under the fixed one |
| P4 | **MET** | tracked `consumption_joint_mce.mod` untouched; `dynare/` clean; no pin, no wall, no leg |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only; nothing scored). ⚖ **LAND.** Pins: none. ⛔ **THE VERIFIER STOPPED THIS ROW ONCE AND WAS RIGHT:** a byte count I quoted had **no artefact** after the fix, so a **pre-fix arm** was added to measure it. **Settles:**
1. ⛔⭐⭐⭐ **THE SENTENCE WAS FALSE, AND IN THE ONLY WAY THAT MATTERS: IT NAMED A CODE PATH THE CONTROL
   NEVER ENTERS.** The `au_omega_pibar` override is behind `if opts.anchor`, `ANCHOR_DEFAULT = false`, and
   C-H8(i) passes no args — so "would break (i) loudly" describes a branch that does not run, and **perturbing it leaves the output byte-identical.** ⭐ §6.4's discipline applied to a *structural*
   claim rather than a numeric one: **dated, then tested** — `git log -S` puts the sentence at
   **`6bae1e1f` (2026-09-06)**, where `ANCHOR_DEFAULT = false` already, and `-S"ANCHOR_DEFAULT = true"`
   returns **nothing ever**. So unlike §1.-354's half-life prose it is **FALSE, not `[SUPERSEDED]`**.
   Replaced in place, with the withdrawn text quoted.
2. ⭐⭐ **C-H8(i) DOES HAVE A REAL NEGATIVE — IT WAS POINTED AT THE WRONG ANCHOR.** The `end;`-append
   anchor (`:209`) breaks it **silently**: **107186 bytes against 108115, no error at all**, so C-H8(i)
   discriminates on the **regeneration path** — what §1.-337 said C-R7 could not show. **Executed, not
   argued.** ⛔ The var-declaration anchor is **not** a second example of (i) firing: it is caught one
   step earlier by the generator's own assert, which aborts before `ch8a` is computed.
3. ⛔⭐⭐⭐ **AND THE PERTURBATION FOUND A GUARD THAT COULD NOT FAIL FOR ITS STATED REASON.**
   `build_joint_mce.m:203` asserted `contains(txt2, newvars{1})` under the message *"failed to declare
   the MCE variables"* — but the **splice at `:165` already puts `PE_MCE_*` in the text** and `:166`
   already asserts it, so the declaration could be skipped with the assert still passing. **Measured,
   not reasoned, and BOTH STATES ARE ARMS:** `vardc0` restores the pre-4c-H7 assert and ships **108020
   bytes, −95, silently**, `PE_MCE_*` used but never declared; `vardc` runs the fixed assert and
   **ERRORs loudly**. Arm `pos` byte-identical is the control that the fix changes **nothing** live.
4. ⚖ **THE HARNESS IS THE GENERATOR, AND THAT IS ASSERTED RATHER THAN HOPED.** C-H7a stops the probe if
   the unperturbed copy does not reproduce the tracked file; without it, three negative arms would be
   measurements of a temp directory. **Reversal:** re-open 4c-H7 — the `:203` retarget is one line and
   the snapshot holds the prior text.

**Next:** Tier A is closed. Tier B — `5.6g`, then `4b-M1` and `4b-M2`.
