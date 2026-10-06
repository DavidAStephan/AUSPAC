# ⛔⛔ WORKFLOW — M5: THE QUASI-INDUSTRIES, AND THE FOUR STATES THE LIVE TWIN CANNOT MOVE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 7b42b4589b87 | repo-head: d7b82d99 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M5_QUASI_INDUSTRIES.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT
FIRST.** Then, in `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/`:
`FINDINGS_M4_STEP_C.md` (the frozen-state audit and Check F),
`SCOPING_M4_DATA_SEARCH.md` (**the data search — read before believing any `DATA:` claim**),
`FINDINGS_M4_STEP_A.md` (why the `eps_s` leg inverted), and `DECISION_RULE_M4C.md` (the
pre-registration to imitate).

---

## §0 STATE — verify every line before trusting it

- Repo head **`d7b82d99`**, tree **CLEAN at that commit**. M3 STAGE C and M4 A/B/C are **landed**.
- Check B **MEAN(LIVE) 98.3 %**: `c` **99.63** (MISSING 0), `pQ_nm` **95.13**, `ib_m` 100.00.
  MEAN(RESYNC) 99.6 %. Sign **32/32**. COVERAGE **27/377**.
- **Thirteen guards.** `B/S/V/C/L/R/T/F` PASS. ⛔ `U` FAIL, `W` FAIL, `X` FAIL(2), `Y` 1 hit,
  `Z` FAIL(32) — **all pre-existing; none was created by M4.**
- `TOTALGAP` **103**, `INSIDE` **8**, `DEFECT` **30** — ⛔ **left failing for the principal since
  §1.-176 and re-pinned by nobody. Do not re-pin them as a side effect of anything.**
- ⚠ **Verify all of the above yourself.** Every driver in this series has had a §0 line that was
  stale by the time it was read; §1.-178(13) is the case where a stale hash propagated as identity.

---

## §1 ⭑⭑⭑ THE ONE MEASUREMENT THAT SHOULD DRIVE THIS MILESTONE

**Check B says the twin reproduces 95–100 % of production's belief vector. Check F says the twin
CANNOT MOVE up to 11.5 % of it.** `python3 dd_twin/aux/check_frozen_states.py`:

| block | REPRODUCED | ⛔ IRF-INERT |
|---|---:|---:|
| `ih` | 99.98 % | ⛔ **11.52 %** |
| `pQ_nm` | 95.13 % | ⛔ **10.58 %** |
| `c` | 99.63 % | 4.59 % |

⭑ **A frozen state's h contributes EXACTLY 0.000e+00 to any IRF** — measured, eleven variants,
`dd_twin/probes/m4a_hprobe.m`. So this is not a modelling nicety: **it is the difference between a
coefficient being right and the model being able to use it.**

⭑⭑⭑ **AND TWO INDEPENDENT LINES OF EVIDENCE NOW POINT AT THE SAME WORK.**
`FINDINGS_M4_STEP_A.md` diagnosed the `eps_s/consumption_pct` **tier-1 sign inversion** to
`AU_Y_GAP`'s expectation loading, and showed constructively (`VX_reroute`, −0.656 @Q10) that
**restoring transmission — not coefficients — recovers the leg.** The states that need to start
moving are the same `AU_YHAT_NMK_GAP` / `AU_YHAT_DW_GAP`. **Fixing the frozen states and fixing
the inverted leg are one job.**

---

## §2 THE WORK

### 2.1 ⭑⭑⭑ THE SUPPLY-SIDE PREREQUISITE — DO THIS FIRST, AND IT IS NOT OPTIONAL
`SCOPING_M4_DATA_SEARCH.md` §2 establishes, `[stated]`:
* the **actual** for `yhat_nm` is **already in the repo, unused since 2026-07-23** —
  `data/division_gva_splits.csv`, column `q_market_exag`, ABS 5206 Table 6 SA chain-volume GVA,
  **1974Q3 → 2025Q4**, whose exclusion list is exactly production's non-mining-market partition;
* the **potential** (`ln_QN_nm`) is **genuinely absent** and is the real blocker.

⇒ **M5 opens on a NON-MINING POTENTIAL, not on the industry equations.** That is the standing
programme's §6 item 1 (supply / CES / potential) arriving as a prerequisite rather than a phase.
⛔ **First act: TEST whether `q_market_exag` reconciles with production's `Q_nm`.**
`SCOPING_M4_DATA_SEARCH.md` §4.2 explicitly does **not** claim it does — the exclusion lists match,
the levels are **untested**. **If they do not reconcile, that is the finding and M5 re-scopes.**

### 2.2 THEN THE TWO QUASI-INDUSTRY STATES
`au_pac.mod:2285` / `:2288`, verbatim, once their drivers exist:
```
yhat_nmk_gap = rho_nmk*yhat_nmk_gap(-1) + beta_nmk_xed*yhat_us + beta_nmk_c*yhat_nm_dem(-1) + eps_nmk;
yhat_dw_gap  = rho_dw *yhat_dw_gap(-1)  + psi_dw*ph_gap(-1)    + beta_dw_c *yhat_nm_dem(-1) + eps_q_dw;
```
⚠ `ph_gap`'s data is **cleared** (`house_price_spliced_ext.csv`, 267 obs to 2026Q1) but it is a
**LEVEL**; production builds the gap as `ph_gap(-1) + dln_ph` (`:3209`) and the normalisation is a
**choice the twin must make and disclose**.
⚠ `yhat_us` enters **CONTEMPORANEOUSLY** in the live law and **lagged** in the belief one. **Read
both; do not assume the belief form.** (§1.-177(3) and §1.-179(7b) are both this class.)

### 2.3 ⛔ THE TWO THAT ARE **NOT** M5, AND WHY
* **`AU_G_GAP`** — refused at M4 STEP C on a **unit question**, not on cost
  (`FINDINGS_M4_STEP_C.md` §4.2): `dln_g`'s steady state is `g_g = 0.75` (PERCENT) while the same
  equation adds a **log-level** EC term, and `phi_g_belief*b_g_gap` enters the **FRACTION**
  `b_yhat_nm` with **no bridge**. Worth **under 1 %**. ⭑ **Settling it is a written scoping answer,
  not a guess made mid-step** — and it is cheap, so it is a good warm-up.
* **`AU_PI_M`** — needs production's live import-price composite (`au_pac.mod:3056`). ⚠ **It will
  ALSO hit M4 STEP B's provenance wall**, and so will `piQ`: `rho_piQ` is satellite-only. The
  §1.-180 ruling already covers it.

---

## §3 SMALLER ITEMS, EACH INDEPENDENT
1. ⛔⛔ **CHECKS U AND W HAVE BEEN FAILING, UNREPORTED, FOR MONTHS** (§1.-179(6)). Both are
   **stale-prose** guards: `U` on RDP/README IRF and dimension claims, `W` on four frozen parity
   reports whose **verdict tokens** drifted. ⭑ **Check I fails on the same family** —
   `S02_overview.tex` claims **300 parameters** against a live **440**. **These are one job**, and
   fixing one in isolation makes the section look current when it is not.
2. **Check X S4** — structural-zero count **124** against a pin of **100**. The debt predates
   §1.-178 and **the pin has deliberately not been raised**. It needs adjudication, not a re-pin.
3. **Check Y's `fiscal.m:36`** — carried, unadjudicated, for six sessions.
4. **`tau_GST_gap`** — `pQ_nm`'s only remaining MISSING state, **4.84 %**. Not M4 work; nobody has
   scoped it.
5. ⭑ **`run_step.sh`'s abort token can cry wolf** (§1.-180(8)): it greps `dd_twin/${S}_*.log`, so
   an earlier failed run sharing the tag prefix prints a **false** `BLOCK ABORTED`. Recorded, not
   fixed. **Judge by the per-log abort counts.**
6. **HD-2** — `house_price_history_long.csv`'s pre-2003Q3 source is **undocumented**
   (`PROVENANCE_GAPS.md` §2). ~40 % of the twin's panel would rest on it if `ph_gap` lands.

## §4 WHAT IS **NOT** IN THIS MILESTONE
⛔ **No re-estimation** (§1.-136; that is M8). ⛔ **The `AU_Y_GAP → yhat_nm` substitution is NOT
retired by §2.1 alone** — an actual is not a gap. Do not claim it. ⛔ **Neither `TOTALGAP` nor
`INSIDE` is re-pinned.**

## §5 HOW TO RUN IT
```
zsh dd_twin/run_block_check.sh <block> <tag>       # block -> build_joint -> Check B, <1 min
zsh dd_twin/run_step.sh <tag>                      # the full battery, ~15 min
python3 dd_twin/aux/check_frozen_states.py         # CHECK F — the inert-share ratchet
python3 dd_twin/aux/check_frozen_states.py --negative   # ... and it must FAIL
python3 dd_twin/aux/diff_legs.py <before.csv>      # LEG VERDICTS, never the totals
python3 dd_twin/aux/nc_m4b_control.py              # M4 STEP B's control, still re-runnable
```
⛔⛔ **`consumption` IS HEAD-OF-CHAIN and `run_block_check.sh consumption` IS INVALID** — it saves
`dbase_updated.mat` from `dbase.mat` and drops every later block's series. **Use `run_pilot.m`.**
⭑ **`build_joint` must run before Check B is read.** ⭑ **A shared-file change means EVERY core
block must be re-run first.** ⭑ **Snapshot `equivalence_legs.csv` BEFORE the battery** so
`diff_legs.py` has a before-image.

## §6 THE TRAPS THESE FOUR STEPS PAID FOR — read before touching anything
1. ⛔⛔⛔ **AN ABSENCE CLAIM IS A CLAIM, AND IT NEEDS A SEARCH.** `frozen_states_pin.txt` shipped
   with *"the twin has no house-price index"* — **refuted by P69 months earlier**, inside a guard
   whose purpose is to stop unexamined claims. And `division_gva_splits.csv` sat unused for five
   weeks because an absence verified for **exports** (no mining/agriculture columns) was carried as
   an absence for **`yhat_nm`** (whose column it has). ⭑ **Before writing `DATA:`, `ls data/`.**
2. ⛔⛔ **A STALE ARTEFACT LOOKS EXACTLY LIKE A RESULT.** M4 STEP B's first `prices` run aborted
   while `prices_block_report.txt` still read `PORTED` and Check B still scored the previous mint.
   **Judge by the run's own abort count and log SIZE first, then read the artefact.**
3. ⛔⛔ **DIFF THE LEG VERDICTS, NOT THE TOTALS.** `TOTALGAP` is **not injective**: M3 STAGE C
   inverted a tier-1 sign with `TOTALGAP` and `INSIDE` both unchanged. `diff_legs.py` exists for
   this and sorts sign flips first.
4. ⛔⛔ **A COMPENSATING PAIR MUST LAND WHOLE.** M4 STEP B found `AU_S_GAP` labelled `fraction`
   when it is `percent` — inert only because nothing read it. The `/100` in the equation and the
   `x100` in Check B's bridge had to land **together**; either alone is worse than neither.
5. ⛔ **CLASSIFY FROM THE EQUATION THE INSTRUMENT READS.** `pi_m`'s BLOCKED row cited the **LIVE**
   law for a row built from the **BELIEF** block — the same error M3 STAGE B fixed for two other
   states. §2.2 above carries the same hazard (`yhat_us` contemporaneous vs lagged).
6. ⛔ **A CONTROL MUST SURVIVE THE CHANGE IT AUTHORISES, AND MUST NOT FAIL ON ITS OWN ROUNDING.**
   Check F's first version compared 2-dp pins at full precision and failed on a share that had not
   risen.
7. ⚠ **`system('git show …')` FROM MATLAB HANGS AT 0 % CPU** — git's pager waits on a tty `-batch`
   never gives. Use `git --no-pager … > file < /dev/null`. **A hang and a slow compile are
   indistinguishable from the log; `ps -o %cpu` separates them.**
8. ⚠ **PRODUCTION IS READ-ONLY *AND NEVER WRITTEN*.** A negative control that edits a satellite
   and restores it byte-identically still violates this. Use `DD_TWIN_SAT_FILE` onto a temp copy.

## §7 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY, never run, never written**. **Do NOT re-estimate during the
port** (§1.-136; that is M8). **Do NOT substitute an object for a missing one** — a missing object
is a blocker and the block **stops**; §2.1 exists precisely because writing an invented live law to
un-freeze a state would be inventing specification to move a scoreboard. **Pre-register before
editing** (P3.a), with a control that runs BEFORE anything is scored and is shown to FAIL on a
negative control. Comparator bands are WARNINGS; gate walls BLOCK. Mark claims `[stated]` /
`[inferred]` / `[assumed-absent]`. **Record a kill as fully as a landing, and report what got WORSE
as prominently as what improved. When a measurement refutes something you published, WITHDRAW IT
IN THE RECORD.** **Never commit, push, branch or stash unless the principal asks.**
