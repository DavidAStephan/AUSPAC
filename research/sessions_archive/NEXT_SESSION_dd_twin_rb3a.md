# NEXT SESSION — dd-twin R-B3(a): the financial/FX MCE extension (**the last stage-3 item**)

> **EXECUTED 2026-08-22 — RETIRED.** Outcome: **KILLED at K6** (LEG C 1.510e-03 > 1e-3), option (b)
> permanent, stage 3 CLOSED. Register §1.-101; `research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/{DECISION_RULE,FINDINGS}.md`.
> The standing driver is `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (stages 4/5; D1 is the gating ruling).

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY — §1.-97..§1.-100 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_rb3a.md"* — the
§1.-89..100 delegation continued. This is a **PROBE-FIRST session with MATLAB runs**:
delegated-implement freely, but the deliverable is a **phase-0-style feasibility probe with
kill criteria pre-registered**, and the ⛔ points below are memo-and-STOP.

**Read first, in order:** register **§1.-100** and **§1.-99** (then §1.-98/-97/-96/-95, and the
[dd-twin] chain §1.-89..94 as needed); `dd_twin/README.md` **top-to-bottom once per fresh
context** — it is the trap ledger and its newest entries are all from this chain;
`research/model_build/dd_twin_port/dd_twin_checkpoint_b_2026-08-22/DECISION_MEMO.md` **§3 and the RULING** — that is the
ruling this session executes, and it is the authority for scope; `dd_twin/blocks/financial.mod`
top-to-bottom (the block being changed, and its header already argues the design);
`dd_twin/model/build_joint_mce.m` (the transform being extended). For the template of a
pre-registered pass, `research/model_build/dd_twin_port/dd_twin_ih_port_2026-08-22/DECISION_RULE.md` + `FINDINGS.md`
remain the worked example; for a pre-registered pass that **killed**, read
`research/model_build/dd_twin_port/dd_twin_nnm_port_2026-08-22/FINDINGS.md` — it is the more useful one here.
Memory: `project_dd_twin_trade_classc_2026_08_22` and neighbours.

---

## Where things stand — all `[stated]`, artefacts cited

* **The stage-3 BLOCK rollout is COMPLETE** (§1.-100). All six production PAC blocks have had
  their precondition read from the compiled model and their constructible content ported or
  adjudicated: consumption ported (§1.-95), `ih` ported (§1.-96), **`ib_nm` NULL PORT** (§1.-97),
  `pQ_nm` ported to six components (§1.-97 + §1.-98), `n_nm` ported and **KILLED at K7** (§1.-99,
  a measured debt), **trade NULL PORT** (§1.-100).
* **R-B3(a) is the last stage-3 item and it is already RULED** — the *intent* to extend the MCE
  transform to the financial/FX expectation channels was ratified at §1.-89; **execution waits
  for exactly this probe.** Option (b) — the perceived-AR belief/realized wedge — is the
  **recorded interim state**, and its non-anticipation disclosure is already carried on the
  dated-shock exhibit.
* **Battery tokens as §1.-100 left them**: `PILOT GATE: ALL PASS` · parity 1 MISS-expected ·
  parity 2 `ALL WALLS PASS` (`T_shk` 346, `T_valid` 520) · parity 3 `WALLS PASS` · cutover
  `ALL WALLS PASS` · `PF PHASE-0/2: PASS` (LEG C **1.177e-04** under the unwidened 1e-3) ·
  §6.3 `ALL WALLS PASS` · §6.2 MISS-attributed · `RKB`/`PIGAP`/`UGAP`/`HD CHANNEL PROBE: PASS` ·
  **`CHECK T: PASS`** (`python3 dd_twin/aux/check_twin_claims.py`, MATLAB-free, ~1s).

---

## THE JOB — one probe, and it decides whether anything is built

### §1 — What is actually wrong, measured

`build_joint_mce.m` rewrites **the ten PAC hosts only**, recognised by shape, and asserts it
found exactly ten. The financial block's two forward objects are different shapes and are left
running the **perceived AR companion** under PF. Consequence, measured in
`dd_twin/parity/pf_e2_e3_report.txt` (E3, +100bp announced at Q1 and dated at quarter k):

| impact (Q1) response | k=1 | k=4 | k=8 | k=12 | k=16 |
|---|---|---|---|---|---|
| `ln_C` % | −0.0393 | −0.0273 | −0.0166 | −0.0101 | −0.0061 |
| **`i_10y` pp ann** | **+0.5149** | **0.0000** | **0.0000** | **0.0000** | **0.0000** |
| **`s_gap` %** | **−0.0438** | **+0.0000** | **+0.0000** | **+0.0000** | **+0.0000** |

**The real side anticipates a dated shock and the term structure and FX do not — exactly zero,
for every k > 1.** Production R1's 10y impact declines **0.2755 → 0.1478 pp ann** over the same
ladder. The report already prints the failing line
(`10y IMPACT declines with k … twin-PF false`), so this is a disclosed known, not a discovery.

Second, same vintage and pointing the same way: **the 10y is the one §6.2 leg that OVERSHOOTS**
— twin-PF **+0.5149** pp ann @Q1 against a certified **+0.2753**, relative miss **0.8704**, sign
correct. The twin's non-PAC forward machinery is not production-shaped **in either direction**.

### §2 — The two objects, read from the compiled twin

`dd_twin/blocks/financial.mod`:

```
[name='AU_I10Y_GAP']   AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;
[name='AU_S_GAP']      AU_S_GAP    = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP + res_AU_S_GAP;
```

⚠ **`au_i10y_i0` / `au_i10y_i1` are NOT free parameters and the block says so**: they are the
expectations-hypothesis weights **DERIVED in `financial.m`** from the policy block's estimated
AR(2), because under that law a 40-quarter average expected rate is a fixed linear function of
two states. Live values: `au_i10y_i0` = **0.5149**, `au_i10y_i1` = **0.0000**, `au_s_rho` =
0.9420, `au_s_uip` = 0.3400 (`blocks/financial_block_report.txt`).

**So the twin's 10y is ALREADY a forward object — computed off the PERCEIVED law rather than off
the model-consistent path.** That is the whole of what R-B3(a) changes, and stating it that way
matters: this is not "adding expectations to the FX block", it is **replacing one expectation
operator with another**, and the probe's job is to find out whether the PF harness survives it.

Production's analogue is `i_10y_eh = pv_i + tp + cp_gap` (`au_pac.mod:2833`), with `pv_i` a
VAR-PV of `i_gap`. ⚠⚠ **Read production's own comment on that line before designing anything** —
it records that a CONTEMPORANEOUS premium in the UIP reader *"consumed 91% of the
determinacy-ray margin"*, which is why the FX/UIP leg reads `i_10y_eh` rather than `i_10y`.
**The twin's UIP leg reads `AU_I10Y_GAP` contemporaneously.** A change that makes that object a
jumper puts a contemporaneous jumper inside the FX loop, which is the configuration production
found expensive.

### §3 — TWO CANDIDATE FORMS, and the probe picks between them ON EVIDENCE

Under PF the whole future path of `AU_I_GAP` is available, so the model-consistent EH object is
the equally-weighted 40-quarter average:

* **Form A — explicit leads**: `AU_I10Y_GAP = (1/40)*Σ_{h=0..39} AU_I_GAP(+h) + res_AU_I10Y`.
  Direct, and it changes the model's `maximum_lead` from 1 to 40 in one step.
* **Form B — the recursion**: `X_t = X_{t+1} + (1/40)*(AU_I_GAP - AU_I_GAP(+40))`, algebraically
  identical, one equation, but still carries a 40-lead term.

⚠ **Neither is pre-judged here and the probe must not assume one works.** State which you are
testing, why, and what would refute it, BEFORE the run. ⚠⚠ Note what both do to the harness:
`build_joint_pf`/`build_joint_mce` and `pf_map_twin` were all written against a model whose only
leads are the ten PE states (§1.-80/-81), and **§1.-80's "the variable map is not a bijection in
the direction nobody checked" was found exactly here.** Re-derive, do not assume.

### §4 — THE PRE-REGISTERED RULE (mandatory, before any change)

`research/dd_twin_rb3a_2026-<date>/DECISION_RULE.md`, written before anything is edited and
**not edited after** — defects go in FINDINGS. It must carry:

1. **Which form** (§3) and why, with the alternative recorded as the fallback.
2. **The units map** — `AU_I_GAP` and `AU_I10Y_GAP` are both **percent/quarter**; the ×4 to
   annualised pp is a REPORTING bridge only and lives in the exhibits. Write every bridge
   visible at its own weight (the standing doctrine; §1.-98's `a_pQ_u_w` is the cautionary case).
3. **The ladder**, phase-0 style — compile, map bijection, solve, then the exhibits.
4. **Kill clauses**, and at least these:
   * the PF solve fails its **CORRECTNESS** test — `d.relres` under the 1e-10 RELWALL, never
     Dynare's `status` (§1.-95);
   * ⚠⚠⚠ **the PESTAR terminal-condition fixed point degrades** — CHECK THIS EARLY, NOT AT THE
     END. §1.-99's port passed K0–K6 and died here, because a slower contraction is invisible
     until the terminal solve runs. Read `pf_phase2_report.txt`'s
     *"terminal-condition fixed point … CORRECTNESS relres"* line; the pre-change value is
     **6.621e-16** against a 1e-10 wall, so any move toward the wall is the signal;
   * **LEG C** leaves the unwidened 1e-3 (pre-change **1.177e-04**);
   * the **BACKWARD** battery moves at all — ⚠ the transform is a PF-side object, so
     `PILOT GATE`, `tot_parking`, `cutover_package` and parity 1 must be **content-identical**.
     A backward move means the change leaked, and that is a kill, not a finding;
   * `fx_ok` flips, or the §11.1 ruled property breaks (the 10y must RISE on a tightening).
5. **Predictions you are willing to see refuted.** ⚠ Three sessions running, the prediction that
   failed was the one that reasoned from a coefficient instead of from a persistence or a
   solver property (§1.-97 P-D, §1.-99 P-N4). **Predict the harness behaviour, not just the
   economics.**

### §5 — THE EXIT, and BOTH outcomes are results

* **PASS** ⇒ the dated-shock exhibits anticipate in the term structure and FX, the E3 impact row
  stops reading exactly zero for k > 1, and part of the §1.-79 D2 weak-rate debt is addressed
  where it lives. Re-run §6.2/§6.3 and disclose what moved.
* **KILL** ⇒ **option (b) becomes the recorded PERMANENT stance**, per the §1.-89 ruling: the
  perceived-AR channels are a deliberate belief/realized wedge, production's own
  insulated-belief design read one way. The non-anticipation disclosure then stops being interim
  and is written as a design statement on every dated-shock exhibit. **This is a legitimate
  exit and the ruling pre-committed to it** — do not tune the harness to avoid it.

Either way the finding stays tied to the **§1.-79 weak-rate-channels debt** in the stage-5
pay-vs-disclose memo, and the roadmap ledger's stage 3 closes.

---

## Standing traps this session can hit

* **Judge every run by its report TOKEN**, never the exit code — MATLAB segfaults at teardown
  and exit 137s have happened repeatedly. A report is not proof the gate ran: **diff the
  content**.
* **Never `run()` twin scripts**; call them BY NAME with the folder on the path, CWD = `model/`
  for gates/parity/probes, `blocks/` for estimation. The battery goes through
  `run_parity.m` / `run_gate_only.m` / `probes/run_pf_battery.m`.
* **PF solves**: `tolmode 'relative'`, assert on `d.relres`, `pf_solve_ramp` at every cold solve
  (a cold flat guess DIVERGES trend-ON), PESTAR derived ONCE at the longest reachable horizon.
* `dynatol.f` stays the typed 1e-9. Do not re-loosen it; do not re-introduce a derived absolute
  wall (B1 refuted at §1.-93).
* **`pval` vs `pval_block`**: a block's PERCEIVED companion law is not cherrypicked, so `pval`
  correctly asserts on it — use `pval_block`. It has now taken down three scripts.
* **Run `python3 dd_twin/aux/check_twin_claims.py` (CHECK T) after any prose edit and after any
  block gains or loses a realized law.** It is MATLAB-free and takes a second. ⚠ It reads
  VARIABLE NAMES and a table of capability phrases; **a claim phrased in English is still
  invisible** — extend the CLASS C table when a fossil turns up.
* ⚠⚠ **A whole-file `git checkout` revert is NOT scoped to the change that motivated it**
  (§1.-100): §1.-99's revert also undid unrelated header corrections, and the memo written
  before the revert claimed they survived. **Archive first, revert deliberately, re-verify
  after.**
* The shell CWD persists between calls; use absolute paths or run from the repo root. MATLAB is
  not on PATH: `/Applications/MATLAB_R2026a.app/bin/matlab`, generous timeouts, background +
  poll the log.

## Hard rules — unchanged

Production untouched and authoritative until cutover; **R6** holds — a PF path certifies
EXISTENCE only, never parity or uniqueness. **NEVER commit, push, branch or stash** — the human
commits. One change at a time, measured; rules pre-registered before runs and **not edited
after**; every new wall needs a visibly-failing negative control. **Comparator bands WARN, gate
walls BLOCK** (2026-08-18 ruling). Claims `[stated]`/`[inferred]`/`[assumed-absent]`. Never
impose a stylised fact against a significant estimate — including the twin's own.

## ⛔ The honest expectation to carry in

**This probe is more likely to kill than the block ports were, and the ruling already provides
for that.** The PF harness is where every hard lesson in this migration lives (§1.-80/-81's
map bijection, the absolute-tolerance class, the terminal condition, §1.-99's contraction), and
this change touches it at the lead structure — the one place nothing has been changed since it
was built. **A KILL that is measured, attributed and written up is a complete session**; a PASS
that quietly widened a wall is not. If the evidence starts to say the transform cannot be
extended without a wall redesign, that is a **⛔ re-scoping memo for the principal**, not
something to absorb.
