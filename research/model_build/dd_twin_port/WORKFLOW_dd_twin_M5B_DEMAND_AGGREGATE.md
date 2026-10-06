# ⛔⛔ WORKFLOW — M5 STEP B+C: `yhat_nm_dem`, AND THE TWO STATES THE WHOLE MILESTONE IS FOR

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: 48fe95d5 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M5B_DEMAND_AGGREGATE.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT
FIRST.** Then, in `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/`:
**`SCOPING_M5_STEP_B.md`** (the term-by-term weighing — **this driver is its §5**),
`FINDINGS_M5_STEP_A.md` (what landed, and the prediction that failed first),
`FINDINGS_M5_GOVT_INVESTMENT.md` (where public GFCF actually sits),
`DECISION_RULE_M5A.md` (the pre-registration to imitate).

---

## §0 STATE — verify every line before trusting it

- Repo head **`48fe95d5`**, tree **CLEAN**. M5 SCOPING, STEP A, and the STEP B scoping are landed
  and pushed (`52f909df`, `04753060`, `48fe95d5`; register §1.-183/-184/-185).
- Twin joint model: **`endo 162 (aux 55) | exo 60 | param 444 | mod_sha1 f291f1c96d92`**.
- Check B **MEAN(LIVE) 98.4 %** (pin 98.3), **sign 32/32**. **COVERAGE 27/377 = 7.2 %.**
- Check F: **4 of 15** core states frozen — `AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP`, `AU_G_GAP`,
  `AU_PI_M`. SHARE `ih` **11.52** · `pQ_nm` **10.58** · `c` **4.59**.
- **Thirteen guards.** `B/S/V/C/L/R/T/F` PASS. ⛔ `U` FAIL, `W` FAIL, `X` FAIL(2), `Y` 1 hit,
  `Z` FAIL(32) — **all pre-existing; none was created by M5.**
- `TOTALGAP` **103**, `INSIDE` **8** — ⛔ **left failing for the principal since §1.-176 and
  re-pinned by nobody. Do not re-pin them as a side effect of anything.**
- ⚠ **Verify all of the above yourself.** Every driver in this series has had a §0 line stale by
  the time it was read — M5's own §0 named the wrong head commit.

---

## §1 ⭑⭑⭑ WHY THIS IS ONE STEP AND NOT TWO

`SCOPING_M5_STEP_B.md` §0.1, measured: `dln_Q_nm_dem` reads `dln_k_dw_use`, and
```
:2527  dln_k_dw_use = dln_k_dw + chi_csup*(yhat_dw_gap - yhat_dw_gap(-1));      chi_csup = 1
```
⇒ `ln_Q_nm_dem` reads **`yhat_dw_gap`** → which reads **`yhat_nm_dem`** → which reads
**`ln_Q_nm_dem`**. **A closed loop.** `FINDINGS_M5_SCOPING.md` §5's "B then C" ordering is
**superseded**; no smaller unit closes. ⭑ *The standing programme's §6 warning, arriving
concretely: a macro model is not a DAG.*

**What the step delivers:** `AU_YHAT_NMK_GAP` and `AU_YHAT_DW_GAP` **endogenous** — the frozen set
**4 → 2**, and the inert |h| share falling by up to **~10 pp on `ih` and `pQ_nm`**. It is also
`FINDINGS_M4_STEP_A.md`'s named repair for the `eps_s/consumption_pct` tier-1 inversion
(`VX_reroute`, −0.656 @Q10). **Both lines of evidence point here.**

---

## §2 THE WORK — and most of it is already measured

### 2.1 ⛔ TWO GATES FIRST. **DO NOT START THE PORT UNTIL BOTH ARE ANSWERED.**

**GATE 1 — the `iad_e` residue (1.1 %), a PRINCIPAL'S RULING.** `SCOPING_M5_STEP_B.md` §3.3. The
import term collapses **exactly** onto aggregate `AU_M` by production's own identity `:2988`,
leaving only the `iad_e` half of one composite at `w_m*w_m_e = 0.0115`. ⛔ **The energy-import
VOLUME series is NOT in the repo** — swept: `abs_5206_vol.csv` carries only `Imports of goods and
services`, and `import_content_au.csv`'s `mu_energy`/`mu_nonenergy` are **content coefficients, not
volumes**. ⇒ **the one place in `dln_Q_nm_dem` where a `DATA:` row might genuinely be earned.**
Two routes: build an energy import-content index, or carry `iad` for both and record 1.1 % against
the equation as `PARTIAL`. **Ask; do not choose.**

**GATE 2 — does the non-market block come with this step?** `SCOPING_M5_STEP_B.md` §4.2/§4.3:
production routes public GFCF **three ways on two axes**, and routes 2 and 3 (`ln_QN_g`, and
`dln_k_g → ln_K_g → ln_QN_nmk` at `kappa_qk_g = 0.1079`) land in a **non-market block the twin does
not have**. `AU_YHAT_NMK_GAP` is exactly that block's state. ⇒ **either `ln_K_g` joins this rule,
or the step ports route 1 only and says so.** **A scope question, not a session's call.**

### 2.2 THE EQUATIONS, AND WHAT EACH TERM NEEDS

`au_pac.mod:3150` / `:3152` / `:3156`, then `:2285` / `:2288`. **Every weight in
`SCOPING_M5_STEP_B.md` §1; do not re-derive them, but DO re-verify before use.**

| term | twin object | status |
|---|---|---|
| `w_c*m_cnr` | `AU_HH_COR` | ✅ |
| `w_ib*m_ib` | `AU_IB` | ✅ |
| `w_x*m_xoth` | `AU_X` | ✅ |
| `w_gc*m_g` | `AU_G` | ✅ |
| `w_ih*m_ih` | `AU_IH` | ✅ |
| net mining capex on `dln_ib_m` | — | ⭑ **CANCELS EXACTLY** (`phi_mcapex_dom == m_ib`) |
| `dln_k_dw` | from `AU_IH` + `au_delta_h` (`:2525`) | ✅ |
| `chi_csup*Δyhat_dw_gap` | the loop (§1) | ⚠ closes **within** this step |
| `dln_x_res_use` | `diff(AU_QNM_CYC) + diff(AU_QM_GAP) − AU_XDD/(mn_xres_c*w_x*w_x_res)` (`b_xres = 0`) | ✅ ⚠ `AU_XDD` is itself `PARTIAL` |
| `dln_x_ag_use` | `yhat_ag_gap` is a **pure acyclical AR(1)**, `rho_ag = 0.6766` | ✅ ⚠ `dln_x_ag_cap` UNCHECKED |
| `dln_ig` | `abs_5206_vol.csv` **col 114**, SA/$m/Quarter, to 2026Q1 | ✅ **no double-count** |
| import term | collapses onto `AU_M` by `:2988` | ⚠ **GATE 1** |
| `w_qn_nm*ln_QN_nm` | ⭑ **`AU_QN_NM_L` — LANDED AT STEP A** | ✅ |

⭑ **`AU_QN_NM_L` already exists and nothing reads it.** `twin_claims_pin.txt` carries a `TRUE`
verdict on *"nothing reads AU_QN_NM_L yet"* **with a written expiry at this step** — ⛔ **when it
becomes false, RE-ADJUDICATE that pin; do not carry it.**

### 2.3 ⛔ WHAT IS **NOT** IN THIS STEP
`AU_G_GAP` — **CLOSED** pending a ruling about production (`FINDINGS_M5_SCOPING.md` §4: no bridge
is faithful because the incommensurability is between two production objects). `AU_PI_M` —
§1.-180's provenance ruling stands. **No re-estimation** (that is M8).

---

## §3 SMALLER ITEMS, EACH INDEPENDENT
1. ⛔⛔ **CHECKS U AND W HAVE BEEN FAILING, UNREPORTED, FOR MONTHS**, and **Check I fails on the
   same family** (`S02_overview.tex` claims 300 parameters against a live **444**). **These are
   ONE job** — fixing one in isolation makes the section look current when it is not. **Carried
   since §1.-179; still nobody's.**
2. **Check X S4** — structural-zero count **124** against a pin of **100**. Needs adjudication,
   not a re-pin.
3. **Check Y's `fiscal.m:36`** — carried, unadjudicated, seven sessions.
4. **`tau_GST_gap`** — `pQ_nm`'s only remaining MISSING state, **4.84 %**. Never scoped.
5. ⚠ **`AU_REST_DEM` HOLDS PUBLIC GFCF** (`FINDINGS_M5_GOVT_INVESTMENT.md` §3). Nothing
   double-counts today because it is exogenous — **the moment anything makes it behavioural,
   public investment is in the GDP identity twice.** Recorded while free.
6. ⚠ **`build_dbase.m`'s header states the GDP identity WITHOUT `AU_G`** — stale comment, correct
   identity (`consumption_joint.mod:1359`). One-line fix nobody has made.
7. ⚠ **The twin's fiscal target reads AGGREGATE potential where production reads NON-MARKET**
   (`chi_gnmk = 1`; ~11 % gap, and the missing 11 % **is** the `ln_K_g` channel). §4.3.

## §4 WHAT IS **NOT** IN THIS MILESTONE
⛔ **No re-estimation** (§1.-136; that is M8). ⛔ **Neither `TOTALGAP` nor `INSIDE` is re-pinned.**
⛔ **Check F's SHARE lines are a DOWNWARD ratchet — they should FALL here; do not edit them by
hand.** ⛔ **Production is never run and never written.**

## §5 HOW TO RUN IT
```
zsh dd_twin/run_block_check.sh <block> <tag>       # block -> build_joint -> Check B, <1 min
zsh dd_twin/run_step.sh <tag>                      # the full battery, ~15 min
python3 dd_twin/aux/check_frozen_states.py         # CHECK F — the inert-share ratchet
python3 dd_twin/aux/check_frozen_states.py --negative   # ... and it must FAIL
python3 dd_twin/aux/diff_legs.py <before.csv>      # LEG VERDICTS, never the totals
```
⛔⛔ **`consumption` IS HEAD-OF-CHAIN and `run_block_check.sh consumption` IS INVALID.** Use
`run_pilot.m`. ⭑ **A change to `build_dbase.m` is a SHARED-FILE change ⇒ the FULL pilot re-runs.**
⭑ **Snapshot `dd_twin/parity/equivalence_legs.csv` BEFORE the battery** so `diff_legs.py` has a
before-image. ⭑ **`run_step.sh` detaches** — the wrapper exits immediately and MATLAB keeps
running; wait on `dd_twin/<TAG>.done`, and **judge aborts PER LOG** (the shared tag-prefix grep
cries wolf). ⭑ **Run the whole tree TWICE** — M5 STEP A's second run proved the first run's
2.7e-13 was a one-off, not jitter.

## §6 ⭑⭑⭑ THE TRAPS THIS MILESTONE PAID FOR — read before touching anything
1. ⛔⛔⛔ **AN ABSENCE CLAIM IS A CLAIM AND IT NEEDS A SEARCH — THREE TIMES IN TWO SESSIONS NOW.**
   The house-price index (§1.-182), `q_market_exag` (§1.-183), and government investment
   (§1.-184) were **all** claimed absent and **all** sat in files the repo already held. ⭑ **Before
   writing `DATA:`, `ls data/` — and read the column headers, not just the filenames.**
2. ⛔⛔ **`data/pac_blocks/` IS PROSE, AND MODEL STATE IS NEVER ESTABLISHED BY PROSE.** I quoted an
   estimator comment and published *"a live defect in production"*; **Check G blocked the commit**
   — the compiled value already matched wp1044 and the comment's own line citation had rotted.
   **Check every value from that directory against `model_facts.py`.**
3. ⛔⛔ **A PORTED PARAMETER CAN BE THE WRONG OBJECT FOR THE TWIN'S DATA.** STEP A's P2 failed
   because production's `g_world = 0.75` **defines** `ln_wdr_dd` as SS=0 *in production*, where
   `dln_wdr` is constructed to grow at exactly `g_world` — on the twin's observed series it left a
   **trending** "gap". ⭑ **Porting a value is not the same as porting the object it defines.**
4. ⛔ **A NUMBER THAT CANNOT GO `NaN` IS NOT BEING COMPUTED.** `fiscal_block_report.txt` carried a
   hardcoded −0.16 % for months under a heading promising *"checkable arithmetic rather than an
   assumption"*. My replacement printed `NaN` on its first run — **which is exactly why the
   hardcoded one had survived.**
5. ⛔ **READ THE ESTIMATOR, NOT THE EQUATION.** Production's `.mod` shows a disaggregated
   `m_ne`/`m_e` import block; its estimator fits the **aggregate** and assigns it to `m_ne`.
6. ⚠ **A BLOCK-WIDE COMMON FACTOR LOOKS EXACTLY LIKE A PER-STATE SIGNAL.** Check B's `c` block
   reads 1.27–1.29 on six unrelated states. Reading one of them per-state would have manufactured
   a 100× "defect" **and a compensating pair to fix it**.
7. ⚠ **DO NOT COIN A NAME FOR AN OBJECT THAT DOES NOT EXIST**, even to say it is absent — Check R
   catches it, and the fix is to rephrase, not to pin.
8. ⚠ **THE VERDICT TOKEN MUST STAY LAST.** Every summary reads block reports with `tail -1`;
   appending after the token buries it.
9. ⚠ **YOUR OWN PREDICTIONS CAN BE IN TENSION.** STEP A's P2 (growth within 0.02 pp) and P3 (an
   opening level wedge) **cannot both be tight** — a widening wedge *is* faster growth. **Check
   your pre-registration against itself before you run it.**
10. ⚠ **`system('git show …')` FROM MATLAB HANGS ON ITS PAGER at 0 % CPU.** Use
    `git --no-pager … > file < /dev/null`. **`ps -o %cpu` separates a hang from a slow compile.**

## §7 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY, never run, never written**. **Do NOT re-estimate during the
port** (§1.-136; that is M8). **Do NOT substitute an object for a missing one** — a missing object
is a blocker and the block **stops**; §2.1's two gates exist precisely so that a 1.1 % residue and
a missing non-market block are *ruled on*, not quietly proxied. **Pre-register before editing**
(P3.a), with predictions, kill clauses, and a control shown to FAIL on a negative control.
Comparator bands are WARNINGS; gate walls BLOCK. Mark claims `[stated]` / `[inferred]` /
`[assumed-absent]`. **Record a kill as fully as a landing, and report what got WORSE as prominently
as what improved. When a measurement refutes something you published, WITHDRAW IT IN THE RECORD.**
**Never commit, push, branch or stash unless the principal asks.**
