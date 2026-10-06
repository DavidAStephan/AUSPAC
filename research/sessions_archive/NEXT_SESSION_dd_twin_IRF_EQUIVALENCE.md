# ⛔⛔ RUN-TO-COMPLETION DRIVER — THE EQUIVALENCE TEST: if the mapping is right, the IRFs must say so

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: post-P50 (read twin_model_object.json's stamp and VERIFY it matches dd_twin/model/consumption_joint.mod before anything) | repo-head: read `git log -1` at session start | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md"*

Successor context: `NEXT_SESSION_dd_twin_FIDELITY.md` is **COMPLETE** (§1.-136..-138; rules
P47–P50). Register entries to read first: **§1.-138**, then **§1.-137**, then
`research/model_build/dd_twin_port/dd_twin_fidelity_2026-08-23/COVERAGE_PORT_PLAN.md`. The principal's standing ruling
is **§1.-136: FULL FIDELITY FIRST** — recreate production in the dd/PF container, re-estimate
later, per block, against that baseline.

---

## §0 THE QUESTION THIS DRIVER EXISTS TO ANSWER — stated falsifiably

⭑⭑⭑ **"If we have mapped production AUSPAC properly, the IRFs from standard shocks must be
(close to) identical."** That sentence is a *test*, and this driver turns it into one that can
actually fail:

> **For every leg of every standard shock, the twin's IRF is either (a) inside the equivalence
> band against the certified production answer, or (b) attributed to a NAMED entry in the
> Permanent-Difference Ledger. A leg that is neither is a MAPPING DEFECT, and finding those
> defects is this driver's product — a defect found is a SUCCESS of the test, not a failure
> of the session.**

⚠⚠ **What "close to identical" can honestly mean today.** The twin is full-fidelity in ONE
block (consumption, §1.-137) plus the `AU_PIW_GAP` law (§1.-138). Until the §1 port order of
`COVERAGE_PORT_PLAN.md` completes, most legs will sit outside any tight band **for recorded
reasons** (native speeds up to 7.9× slower in unported blocks — §1.-134(4); absent wealth/HtM
legs; SUB'd states). So the test runs in two modes, and the mode is not a choice, it is a
date:

| mode | when | what a pass means |
|---|---|---|
| **DIAGNOSTIC** (now) | any session before the port order completes | zero UNATTRIBUTED legs: every miss traces to a ledger entry or an unported block. The count of attributed-to-unported-block legs is the **ratchet** that must fall as each port lands. |
| **CERTIFICATE** (end-state) | after mining/ib_nm/employment/housing/pQ port (one seal cycle each, P48/P49 template) | every leg (a) or (b), with (b) drawn ONLY from ⚖-ratified permanent differences — and the certificate is the twin's admission ticket to the §1.-136 re-estimation phase. |

## §1 WHAT "DONE" MEANS — falsifiable, four criteria

1. **THE HARNESS EXISTS AND IS GUARDED.** A single runner produces, for all ten certified
   shocks, a per-leg verdict table `{INSIDE | ATTRIBUTED(ledger-id) | ATTRIBUTED(unported:blk)
   | DEFECT}`, written to a report with one machine-readable token line; a **Check Z**-style
   guard ratchets the DEFECT count at zero and the unported-attribution count monotonically
   downward, each with a visible-failing control. ✅ §1.-140
2. **THE PERMANENT-DIFFERENCE LEDGER IS A RATIFIED ARTEFACT, NOT PROSE.** One file, one entry
   per named difference (source: `COVERAGE_PORT_PLAN.md` §2–§4's ⚖ items + every `dropped
   companion legs (disclosed)` line in the block reports + the belief-architecture difference),
   each entry carrying: what differs, why it is permanent, which legs it licenses, and the
   register cite. **Put to the principal for ratification** — an unratified entry attributes
   nothing. ✅ RULED §1.-140(1)
3. **THE DIAGNOSTIC RUN IS EXECUTED AND EVERY LEG IS ADJUDICATED.** Zero DEFECT legs, or each
   DEFECT chased to a mapping fix (unit bridge, base normalisation, object mismatch, timing)
   under its own pre-registered rule. ◐ §1.-140 — 14 OPEN, all content, none a mapping fix
4. **THE EQUIVALENCE BAND IS RULED, NOT INHERITED.** The dead 1e-2 wall's premise ("pure form
   change") died at §1.-134. Propose bands from measurement (e.g. sign+phase exact, magnitude
   X% relative — with X derived from what §1.-137's one full-fidelity block actually achieved),
   put them to the principal, and record the ruling. **Do not resurrect the old wall silently
   and do not pick X to make anything pass.** ✅ RULED §1.-140(1)

**Explicitly NOT required:** that the certificate mode passes in this driver's lifetime — that
depends on the port order, which belongs to `COVERAGE_PORT_PLAN.md` sessions.

## §2 THE COMPARISON, PRECISELY — where every prior session's blood went

- **Certified side:** `research/comparators/standard_shocks_2026-08-19/csv/` + `dynare/pins/CURRENT_IRF_PINS.txt`,
  anchored to `au_pac.mod` = `81152876c356c591092d579de017fe671ace2b20`. **VERIFY the anchor
  (`git hash-object dynare/au_pac.mod`); NEVER re-run production for IRFs** (S-2). The pin
  file is read, never hardcoded.
- **Twin side:** the sealed post-P50 joint model, run through the existing exercises —
  `run_parity.m` (monetary/ToT/govt) and `run_shock_battery.m` (the six + null port) already
  compute twin-vs-certified leg tables; **extend them, do not fork them** (their unit bridges,
  base normalisations and attribution registries embody five sessions of trap-payments).
- ⚠⚠⚠ **Standing traps, all previously hit:** derive a certified normalisation base from
  `make_shock_csvs.m`'s `base` switch, never the shock's name (`AU_POP_L` base was exactly 0 —
  §1.-133); percent vs fraction classes need visible bridges (`AU_U_GAP` is percent, `u_gap`
  fraction); the twin's price host is a **CPI object against production's VA deflator** —
  object-match before comparing; `res_carry='hosts'/12` is the ruled projection convention;
  never `run()` twin scripts — call runners BY NAME with their documented CWD; **judge by
  report tokens after the run settles, never exit codes** (MATLAB segfaults at teardown);
  run `rb3a_probe` BEFORE the PF battery if the PF battery runs at all; **a single block
  driver is not a unit of re-run — the chain is** (`run_pilot.m`, §1.-137 F4).
- **This driver is READ-ONLY on the model.** No `.mod` edits, no estimation, no port. If a
  DEFECT's fix needs a model edit, that edit is its own pre-registered rule with the **seal
  protocol** (the record is `SEALED: yes`; `freeze_parity_record.py`'s refusal is the guard
  working; unseal → re-freeze → re-seal in one pass, register entry naming every changed
  token).

## §3 STAGES — order is load-bearing

| # | stage | why |
|---|---|---|
| **1** | ✅ **DONE 2026-08-24 (§1.-139, `dd_twin_irf_equiv_2026-08-24/STAGE1_BASELINE.md`)** — all tokens at §1.-138 values, W PASS, X PASS; anchors hold both sides. Found+fixed: twin object stamped on the pre-P50 compile (re-exported); RDP S02 dims 131/49/264 → **132/50/265** (paper rebuilt, I/U/P PASS). Queued for the next seal cycle: `monetary_irf.m:460` states `b2_c = −0.0137`, live 0. | a moved token invalidates everything downstream |
| **2** | ✅ **RULED 2026-08-24 by delegation (§1.-140(1); ledger §0)** — was: WRITTEN, AWAITING RULING — `PERMANENT_DIFFERENCE_LEDGER.md` (§A eight ⚖ entries, §B unported inventory, §C seven unplaced object differences incl. the FX block the plan omits) + `BAND_PROPOSAL.md` (B-STRICT 0.07/1q certificate, B-CHAIN 0.36/8q diagnostic; four questions §4). **Next session starts by recording the ruling in the ledger's column R and BAND_PROPOSAL §4, then runs P51.** | attribution without a ratified ledger is self-grading |
| **3** | ✅ **BUILT 2026-08-24 (§1.-140)** — `equivalence_battery.m` (all ten shocks, one 15-leg table), `check_equivalence.py` (Check Z, three controls fire), ledger + pin. Was: pre-registered as `DECISION_RULE_P51.md`. Extension of `shock_defs` (three `equiv_only` entries for `eps_i`/`eps_g`/`eps_tot_perm`), reuse of the phase-attribution closure walk; controls: planted DEFECT fails, ratified-entry leg passes, unratified-entry leg fails. | a guard that has never fired proves nothing |
| **4** | ◐ **RUN 2026-08-24 (§1.-140(2)–(4))** — `INSIDE 4; NEAR 9; UNPORTED 93; NULL 18; DEFECT 14`. Every leg adjudicated; the 14 DEFECTs are all SIGN misses chased and found to be CONTENT (none a mapping fix) — pinned OPEN in `equivalence_pin.txt`, Check Z FAILS by design until the ports land. ⭑ `eps_g`/consumption flips sign on the INCOME OBJECT (§1.-140(3)) — plan §3's potential-income leg moves to the front. | the actual test |
| **5** | ◐ `FINDINGS_P51.md` §5 carries the per-block ratchet (employment 15 · policy 13 · exports 11 · imports 10 · fiscal 10 · ib_nm 9 · financial 8 · housing 5 · wages 5 · pQ 4 · consumption-remainder 2 · mining 1) and the 14 OPEN DEFECTs by block. `EQUIVALENCE_COMPLETE.md` NOT written — criterion 3's zero-DEFECT clause belongs to the port sessions. **Next session: start the port order with `check_equivalence.py` as each block's acceptance test; add `financial` and the consumption income-object port to the plan's §1 table.** | this driver's output is the next driver's wall |

## §4 NON-NEGOTIABLES

1. **NO WALL WIDENED, RE-SCOPED OR DELETED to make anything pass** — and no band chosen to
   make anything pass (criterion 4's ruling is the principal's).
2. **PRODUCTION IS NOT EDITED AND NOT RE-RUN FOR IRFs** — the certified CSVs are its output.
3. **PRE-REGISTER every rule before its run** (`research/dd_twin_irf_equiv_<date>/DECISION_RULE_<Pn>.md`,
   numbering continues from P50); include at least one prediction you genuinely do not know;
   **a kill clause may not name its own diagnosis** — kill on the symptom.
4. **An explanation is not a certificate**: ATTRIBUTED is a recorded claim against a ratified
   ledger entry, not a shrug. An attribution the ledger does not license is a DEFECT.
5. **The sealed record moves only under the seal protocol.** Halt on: an unregistered token
   move (**S-1**); needing to edit production or an estimated speed (**S-2**); a stage whose
   honest completion needs new economics (**S-3** — record, size, move on); the same stage
   failing twice with different approaches (**S-4** — a third attempt needs a ruling).
6. **NOTHING IS COMMITTED** unless the principal asks. Report the dirty tree.

## §5 LOOP PROTOCOL

Verify baseline → pre-register → one stage at a time → verify (tokens, guards, paper if
touched, every new guard's failing control) → record (register entry, this file's §3 table
updated in place, memory, findings memo) → re-invoke. When all four §1 criteria hold, write
`research/dd_twin_irf_equiv_<date>/EQUIVALENCE_COMPLETE.md` and a final register entry, then
**stop and say plainly what the test found: the defect list, the attributed list, and the
per-block distance-to-certificate numbers.**
