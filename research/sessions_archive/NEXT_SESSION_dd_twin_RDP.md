# ✅ COMPLETE — this driver was RUN TO COMPLETION at §1.-133 (2026-08-23)

> **All five falsifiable criteria in §1 hold.** Completion report
> `research/paper_rdp/dd_twin_rdp_2026-08-23/RDP_COMPLETE.md`; rules `DECISION_RULE_P40…P46`, none edited
> after its run; register entry **§1.-133**. ⛔ **Nothing was committed — the tree is dirty and
> reported.**
>
> ⚠ **The document below is left UNCHANGED as the record of what was asked**, including its §2
> table — whose `eps_pop_bar` row names `AU_POP_L`, a counterpart that **cannot carry the certified
> normalisation** (its base is exactly `0.000e+00`). That is a finding, not an erratum, and it is
> recorded in the completion report rather than corrected here.

# ⛔⛔ RUN-TO-COMPLETION DRIVER — the LAST piece: full IRF parity, then the RDP rewrite

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY — §1.-119..132 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_RDP.md"*

Successor to `NEXT_SESSION_dd_twin_FINISH.md`, which is **marked COMPLETE** — the port itself
finished at **§1.-132**, all seven of its falsifiable DONE criteria met. Standing ledger:
`research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`.

**Read first, in order:** §0 and §1 here — then `research/model_build/dd_twin_port/dd_twin_finish_2026-08-23/PORT_COMPLETE.md`
(especially its §6, *what a reader must not conclude*), then register **§1.-132 … §1.-125**, then
`dd_twin/README.md` once per fresh context.

---

## §0 WHERE THIS STARTS — and the one thing that has changed about how you may work

The dd/PF twin is **authoritative** (§1.-130). The ll model is the **certified reference vintage**,
archived in place and runnable, `git hash-object 81152876c356c591092d579de017fe671ace2b20`. The
parity record is **SEALED**.

⛔⛔ **AND THE SEAL CHANGES THE RULES OF ENGAGEMENT. READ THIS BEFORE TOUCHING ANYTHING.**
`dd_twin/parity/frozen_parity_record/MANIFEST.txt` reads `SEALED: yes`. **Check W now FAILS (exit 1)
on ANY drift between a live battery report and its frozen copy** — proved, not assumed: §1.-130
appended one line to a live report and watched it fail, then restored it byte-for-byte.

**So any change that moves a battery number is no longer a quiet re-run. It is a ruled act, and the
protocol is:**

1. **Establish first that the change is worth breaking a seal for**, and record why.
2. **Pre-register** the change and its expected effect on each of the eleven tokens.
3. `python3 dd_twin/aux/freeze_parity_record.py` **refuses while sealed** — that refusal is the
   guard working. Unsealing is a deliberate edit to `MANIFEST.txt`'s flag, recorded in the register.
4. Re-run the battery, **read what moved before re-freezing**, re-freeze, **re-seal**.
5. The register entry names every token that changed and why.

⭑ **The default for this whole driver is that NOTHING moves a battery number**, because rewriting a
paper and comparing IRFs against a certified record are both **read-only** with respect to the twin.
If you find yourself needing to unseal, stop and ask whether you have wandered into a model change.

## §1 ⛔ WHAT "FINISHED" MEANS FOR THIS PIECE — falsifiable, five criteria

**None of them is "all green".** The twin is not all green and will not be: phase is RED on four
legs, `W3e` is RED, `CHECK X` reports two OPEN items, and all of that is **already adjudicated and
disclosed**. Do not re-open it.

1. **IRF PARITY IS COMPLETE.** Every one of the **ten** certified standard shocks either has a
   twin-vs-certified comparison with a measured attribution for every leg, **or** carries a recorded
   **null-port verdict** naming what the twin does not have. ⬜ **Six to compare, one to null-port —
   see §2.**
2. **THE PAPER DESCRIBES THE MODEL IT DOCUMENTS.** Every section `S01…S12` is either **rewritten**
   for the dd/PF twin, or carries a written **retention verdict** (the content is form-invariant and
   survives unchanged) or a **retirement verdict** (naming what stops existing, as §1.-127 and
   §1.-130 did for the guards). ⬜
3. **THE THREE DEFERRED CONSUMER CHECKS ARE RE-POINTED AND GREEN** — `check_appendix_tables`,
   `check_appendix_b`, `check_paper_dims`. §1.-127 deferred them here on purpose: re-pointing them
   while the paper still described production would have turned them red **for a reason that is not
   a defect**. Re-point each **as its section lands**, never before. ⬜
4. **THE PAPER BUILDS.** `documentation/rdp/build.sh` completes, and **you check the build, not the
   diff** — ⚠ the paper can silently NOT BUILD (2026-07-31). ⬜
5. **NO PUBLISHED NUMBER IS UNGUARDED.** Every IRF number in the rewritten paper is covered by a
   **Check P analogue** reading the twin's own pin file, with an explicit claim registry so an
   unguarded claim shows up as a **visible registry gap rather than silence**. ⬜

⚠⚠ **AND WHAT THIS EXPLICITLY DOES NOT REQUIRE**, stated so no session chases it: the twin's
magnitudes matching production (measured permanently absent, §1.-119/-120); phase matching
(§1.-125 — two legs unreachable at any speed); `W3e` going green (§1.-128, ships disclosed);
`AU_PIW_GAP` being fixed (a Stage-5 debt with a ruling of its own).

## §2 ⭑⭑⭑ THE IRF COMPARISON — the centrepiece, and it is concretely scoped

The certified battery is `research/comparators/standard_shocks_2026-08-19/csv/` — **ten shocks**, each a full
200-quarter path **per regime** across 16 series, with `shock_index.csv` giving each one's
normalisation (`target_size`, `impulse_R0/R1/R2`). **Three are compared. Six are not. One cannot be.**

| certified shock | description | twin counterpart | status |
|---|---|---|---|
| `eps_i` | 100bp monetary tightening | `res_AU_I_GAP` | ✅ **parity 1** + §6.2 PF |
| `eps_g` | govt consumption +1 % of GDP at peak | `res_AU_G` | ✅ **parity 3** |
| `eps_tot_perm` | commodity prices +10 % PERMANENT | `res_AU_PCOM` | ✅ **parity 2** |
| `eps_c` | household consumption +1 % of GDP at peak | `res_AU_HH_COR` | ✅ **DONE §1.-133** |
| `eps_s` | 10 % exchange-rate APPRECIATION | `res_AU_S_GAP` | ✅ **DONE §1.-133** |
| `eps_pibar_au` | inflation target +1 pp | `res_AU_PIBAR` | ✅ **DONE §1.-133** |
| `eps_ustar` | NAIRU −1 pp | `AU_UBAR` (exogenous level) | ✅ **DONE §1.-133** — GDP sign PASSES |
| `eps_pop_bar` | population +1 % PERMANENT | ⛔ `AU_POP_L` **cannot normalise** — use `AU_POP_L`+`AU_NSUP_L`+`AU_LSUP_L` | ✅ **DONE §1.-133** |
| `eps_wdr` | world demand +1 % PERMANENT | `AU_WDR_L` | ✅ **DONE §1.-133** |
| `eps_ibar_us` | world interest rate +1 pp | ⛔ **NONE** | ✅ **NULL PORT WRITTEN §1.-133** |

⛔ **`eps_ibar_us` HAS NO TWIN COUNTERPART — verified, 0 matches for a world interest rate in
`consumption_joint.mod`.** That is a **null-port verdict**, written the way §1.-100 wrote trade's
and §1.-127 wrote Check N's: **name what the twin does not have**, say whether the question survives,
and give a **falsifier**. It is not a gap to be quietly skipped and not a failure.

### How each comparison must be built

* ⛔ **DO NOT RE-RUN PRODUCTION.** It is the **archived certified reference vintage** and the sealed
  parity record is anchored to it. The CSVs *are* that vintage's output. Re-running would create a
  **third** artefact that could disagree with both the CSVs and the pin file. ⭑ **Instead, verify the
  anchor**: assert `git hash-object dynare/au_pac.mod` still equals
  `81152876c356c591092d579de017fe671ace2b20`. If it ever differs, the CSVs are stale and *that* is
  the finding.
* **Read BOTH certified artefacts and cross-check them**, as `monetary_irf.m` already does: the CSVs
  carry paths and peak quarters, `dynare/pins/CURRENT_IRF_PINS.txt` carries magnitudes. **Two
  independently generated certified artefacts must agree; if they ever stop, that is itself a
  finding.**
* **Normalise the twin's shock to the certified `target_size`**, read from `shock_index.csv` — never
  typed. Parity 1's pattern.
* **Use the three-tier verdict structure §1.-120 ruled**, unchanged: **TIER 1 STRUCTURAL** (sign,
  direction legs) **BLOCKS**; **TIER 2 PHASE** (peak quarter) **BLOCKS**; **TIER 3 MAGNITUDE** is a
  **printed comparator with no flag**. ⛔ Do not invent a fourth tier and do not re-litigate the
  demotion.
* **Every leg gets a measured attribution or it is not done** — that is criterion 1, and it is the
  same standard §1.-125 held phase to.

⭑ **EXPECT MISSES, AND EXPECT THEM TO BE INFORMATIVE.** The twin's known absences are *named*:
`yh_ratio_hat` (54.6 % of production's consumption expectation), `ih`'s house-price legs, `n_nm`'s
population leg, exports' `w_x_res`/`w_x_ag` (61.6 % of that block's weight). A miss that traces to
one of those is **attributed**; a miss that does not is a **new finding** and matters more.

## §3 THE STAGES — order is load-bearing

| # | stage | why here |
|---|---|---|
| **1** | **The six comparisons + the one null-port verdict** | The paper's §11 cannot be rewritten without them. |
| **2** | **The twin's Check P analogue**, extended to every shock in stage 1 | Build the guard **before** the prose it guards, so no claim is ever briefly unguarded. |
| **3** | **Rewrite `S01…S12`, section by section**, re-pointing the three deferred consumer checks **as each lands** | §1.-127's own doctrine. |
| **4** | **Build, verify, and write the completion report** | ⚠ check the **build**, not the diff. |

**Stage 1 before Stage 3** because a paper section describing an IRF you have not measured is the
stale-claim manufacture this project exists to prevent. **Stage 2 before Stage 3** for the same
reason one step finer.

### Section-by-section notes for Stage 3, from a read of the current paper

* **`S11_properties.tex` is the hard one** (1,031 lines) and its subsections are not alike:
  *Long-Run Neutrality and Identity Verification* — largely **form-invariant**, likely a retention
  verdict with fresh numbers; *Monetary Policy Transmission: The Headline* — **rewrite from parity
  1/§6.2**; *Other Conditional Impulse Responses* — **this is what stage 1 exists to supply**;
  *Comparison with Australian Peer Models* — comparator bands are **WARNINGS, not blockers**
  (2026-08-18 ruling), so re-verify and disclose, never tune; *Optimal-Control Forecast Mode* —
  ⛔ **the twin has no forecast or optimal-control mode; this needs a RETIREMENT or DEFERRAL verdict,
  not a rewrite.**
* **`S03_expectations.tex`** must now describe **build-time minting** and **diagonal AR(1)
  companions**, not the frozen-literal splice — and §1.-97's *every cross-state h is exactly zero* is
  a headline property of the twin, not a footnote.
* **`S09_trade.tex` / `S10_fiscal_monetary.tex`** carry the blocks with the largest measured
  absences; the rewrite must carry the absences with them.
* **Appendix C/D and B** move with `check_appendix_tables` / `check_appendix_b` — **240 twin
  parameters against production's 735** is an **editorial decision**, not a path edit (§1.-127).

## §4 ⛔ THE NON-NEGOTIABLES — carried forward intact, plus two new ones

1. **NO WALL IS WIDENED, RE-SCOPED OR DELETED TO MAKE ANYTHING PASS.** Not the 1e-10 PF wall, not
   SANE/nominal, not reversion, not `fx_ok`, not `W3e`, not `WALL T7`, not any ratchet pin.
2. **PRODUCTION IS NOT EDITED.** Reading it is correct and required; editing it is **S-2**. It is the
   archived reference vintage and must stay runnable.
3. ⭑ **NEW — THE SEALED RECORD IS NOT SILENTLY REFRESHED.** §0's protocol, or nothing.
4. ⭑ **NEW — PRODUCTION IS NOT RE-RUN FOR IRFs.** §2's reasoning.
5. **NOTHING IS COMMITTED, PUSHED, BRANCHED OR STASHED.** The human commits. The tree is already
   dirty with 64 files from §1.-119..132; leave it that way and report.
6. **NO PRE-REGISTERED RULE IS EDITED AFTER ITS RUN.** A clause that turns out wrong is recorded in
   its **successor**. ⭑ This caught four real defects in the last chain — *in my own rules* — and it
   is the single highest-value discipline here.
7. **EVERY NEW WALL NEEDS A VISIBLE-FAILING CONTROL**, preferably **retrospective** (fired against a
   real historical defect, not one written for it).
8. **NEVER IMPOSE A STYLISED FACT AGAINST A SIGNIFICANT ESTIMATE.**

**Halt (and only halt) on:** a battery token moving without a pre-registered rule explaining it
(**S-1**); needing to edit production (**S-2**); a section whose honest rewrite needs **new
economics** rather than migration mechanics (**S-3** — record it, size it, move on); or **the same
stage failing twice with different approaches** (**S-4** — a third attempt needs a *ruling*, not
another try). Otherwise: **decide, record, proceed.**

## §5 THE LOOP PROTOCOL

1. **Verify the baseline before touching anything**: the eleven tokens in §6, plus Checks
   **T/U/V/W/X/Y**. A token that has moved unexplained is **S-1**.
2. **Pre-register** a rule in `research/dd_twin_rdp_<date>/DECISION_RULE_<Pn>.md` with predictions
   and kill clauses, **before** any edit or run. ⭑ **Include at least one prediction you genuinely
   do not know the answer to, and say which it is** — the last chain's most productive passes were
   the ones where a withheld or open prediction did the work.
3. **Work one stage, one change at a time.**
4. **Verify**: tokens; Checks T/U/V/W/X/Y; the paper **builds**; and every new guard's
   visible-failing control.
5. **Record**: a register entry in `research/open project issues.md`, the §3 table updated in place,
   `dd_twin/README.md` given any new trap, memory updated, a findings memo written.
6. **Re-invoke.** When all five of §1 hold, write `research/dd_twin_rdp_<date>/RDP_COMPLETE.md` and
   a final register entry, **then stop and say plainly that it is finished.**

## §6 STANDING TRAPS AND TOKENS

⚠⚠ **`eps_ustar` (NAIRU −1pp) FLIPS THE GDP SIGN** — §1.-77 measured it, and a **half-port
destabilises**. Of the six comparisons this is the one most likely to produce a result that looks
like a bug and is not. Read §1.-76/-77 before running it, and remember **D1: the twin's NAIRU is
gap-identified and circular** — a NAIRU shock in a model whose NAIRU is identified off the gap is
exactly where that debt becomes visible. **Report what you see; do not fix D1 here.**

⚠ **`eps_pop_bar`**: population is **carried twice** in the twin (§1.-96, a disclosed debt), and
`n_nm`'s population leg was **KILLED at K7** on a perceived persistence above the measured kind-ll
ceiling (§1.-99). Both are attributions waiting to be used, not new discoveries.

⚠ **`AU_UBAR`, `AU_POP_L`, `AU_WDR_L` are exogenous LEVELS, not residuals** — shocking them is a
level/permanent perturbation, which matches the certified "PERMANENT" shocks. ⛔ But
`twin_baseline`'s **trend extrapolation deliberately excludes `AU_UBAR`** (it is a rate in pp, and
extrapolating its −0.0326 pp/q drift for 400 quarters puts the NAIRU at −9 %). Read the header.

⛔ **Closed-loop rate forcing KILLS the twin — force the ANCHOR** (§1.-86). Relevant to `eps_ibar_us`
if anyone tries to synthesise a counterpart, and to `eps_pibar_au`.

**Judge by report tokens, never exit codes.** ⚠ A shell `&&` chain that short-circuits leaves no
report while reporting success. **MATLAB segfaults at teardown** (`_pthread_exit` in the trace) —
that is the documented trap, so **judge the report, not the exit code**. ⚠ **Judge a report only
after its run has settled** — a mid-write read shows a truncated, tokenless file. Never `run()` twin
scripts — call **BY NAME** with CWD = `dd_twin/model/`, through `run_pf_battery.m` / `run_gate_only.m`
/ `run_parity.m`. ⛔ **Run `rb3a_probe` BEFORE the PF battery, never after.** **Cold flat guesses
DIVERGE trend-ON** — every live legacy solve is warm-started, and **a probe that reproduces the CALL
but not the SEED is not measuring the shipped object** (§1.-122).

⭑ **A MATLAB *script's* local function does NOT see the script's workspace**, and a bare `catch`
turns a broken probe into a model result. **A baseline draw that reproduces a shipped number cannot
fail — so if it fails, the instrument is broken, not the model.** Make that an `assert`, not an
observation (§1.-131).

**The eleven battery tokens — verify before touching anything, and note the record is SEALED so a
change here is a Check W FAILURE:**
`PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` ·
`PF PARITY … TIER 1 STRUCTURAL WALLS PASS; 8 of 8 TIER-3 COMPARATORS OUTSIDE BAND` ·
`PF E2/E3: ALL WALLS PASS` · `PF GATES … WALLS MISS — MEASURED, ATTRIBUTED` · `PILOT GATE: ALL PASS` ·
`PARITY 1 … TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; 7 of 7 TIER-3 COMPARATORS OUTSIDE BAND` ·
`PARITY 2 … ALL WALLS PASS` · `PARITY 3 … WALLS PASS` · `CUTOVER PACKAGE … ALL WALLS PASS` ·
`RB3A PROBE: KILL at K2`.

**And the six guards:** `CHECK T: PASS` · `Check U PASS` · `CHECK V: PASS` · `Check W PASS` ·
`CHECK X: 2 OPEN/FAIL` ⭑ **(by design — `AU_PIW_GAP` is an unpaid debt; do NOT "fix" this token by
flipping its pin to EXPECTED)** · `CHECK Y: PASS`.
