# next_session.md — THE AUSPAC ENTRY POINT. STAGE A IS LANDED; THE KEYSTONE IS NEXT.

<!-- repo-head: af98139f + this commit (tree CLEAN) | written: 2026-09-01
     twin: endo 336 (aux 67) | exo 116 | param 690 | mod_sha1 dfa3b24663f3
     REGIME=0 | COVERAGE 133/377 = 35.3 % | guards 15 clean, W referred up -->

**Invoke in a NEW session:** *"read and implement research/next_session.md"*

> ⛔ **THIS IS THE `prompt.md`, AND IT LIVES HERE ON PURPOSE.**
> `research/NEW_SESSION_PROMPT.md` is a pointer to this file. There is exactly **one** driver,
> because **two prose drivers is how a ruling silently disappears** (§1.-244). Do not create a
> second one; rewrite **this** file at the end of your budget.

---

# §0 ORIENTATION — READ IF YOU ARE NEW TO THIS REPO

**AUSPAC** is an Australian replication of the **FR-BDF / ECB-MC** family of semi-structural
**polynomial adjustment cost (PAC)** macro models, multi-industry, with a belief/expectations
layer. **MATLAB R2026a + Dynare 7.0. There is no R here.** Full conventions: `CLAUDE.md`.

| | what it is | status |
|---|---|---|
| `dynare/` | **PRODUCTION.** The monolith `au_pac.mod`, three regimes, the RDP | ⛔ **READ-ONLY.** A finding *about* it is a finding; an edit is out of scope |
| `dd_twin/` | the **TWIN** — production ported into an ECB-familiar `dd`/perfect-foresight structure | the active programme |

**Where truth lives:** model state ⇒ the **compiled model** (`python3 dynare/aux/model_facts.py`);
measurements ⇒ **the artefact the claim cites**; rulings ⇒ **`research/open project issues.md`**.
⚠ **Staleness is this project's dominant failure mode.** Every trap in §7 is a variant of it.

---

# §1 WHERE THINGS STAND — VERIFY BEFORE YOU TOUCH ANYTHING

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it is the work.** The previous driver
shipped with a **false §2.1** that a ten-minute measurement refuted (§1.-258(5)).

| | value | re-verify with |
|---|---|---|
| head | latest commit, **tree CLEAN** | `git status && git log --oneline -4` |
| twin | `endo 338 (aux 67) \| exo 117 \| param 691 \| mod_sha1 493fea9ad729` | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **134/377 = 35.5 %** — +1 from PHASE B's `pcm_aud_level` (§1.-262(5)) | `python3 dd_twin/aux/check_coverage.py` |
| guards | **17 guards, SIXTEEN CLEAN.** `X` 1 OPEN (`S4:beta_ct`, correct); `Z` FAIL **28** (pinned OPEN by design). **`W` is GREEN — re-frozen against `PHB2` at §1.-262(6)** | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`C0AR`, 0 ABORTS** (the C0 revert, bit-identical to `PHB2`). PILOT ALL PASS; BGP walls **0.013 / 0.022 / 0.020** | `dd_twin/C0AR.done` |
| PF | PHASE-0 and PHASE-2 **PASS**; `pf_monetary_irf` TIER 1 walls **PASS**; `pf_e2_e3` **ALL WALLS PASS** | `dd_twin/parity/pf_*_report.txt` |
| ratchets | **TOTALGAP 100, INSIDE 11 — neither moved in STAGE A** | `python3 dd_twin/aux/check_equivalence.py` |
| register | latest **§1.-263** | `research/open project issues.md` |

## 1.1 ⛔⛔ WHAT IS AND IS NOT TRUE — THE SENTENCES MOST LIKELY TO BE COPIED WRONG

- **G10 is DECLARED MET** for its stated scope (§1.-254(1)). **It is NOT a claim the port is
  finished.** Coverage 35.3 %. **THE PORT DOES NOT CONVERGE TO 100 %.**
- ⭐ **`pi_ib`'s DROPPED ECM LEG IS PAID** (§1.-258(1)). Anything saying *"the twin has no VA
  deflator"* or *"the ECM leg cannot be written"* is **stale** — corrected in place at the sites.
- ⛔ **`pi_ib` IS STILL `PARTIAL`, FOR A NEW REASON.** Not a dropped leg any more — its ECM target
  is **67.8 % the ruled-permanent DFD-for-VA substitute**. The alternative reading (PORT, coverage
  134) is written into `coverage_map_pin.txt` to be challenged. **Do not quote the old reason.**
- ⛔ **ONE REAL REGRESSION IS STILL OPEN:** `eps_pibar_au/policy_rate_ann_pp`, tiers 23 → 123.
  Cause named: the CPI is downstream at `rho_pc = 0.6609` with **21.62 % of its core weight on the
  FROZEN `AU_PI_M`**. **It ends when the twin gains an import-price block — §3 PHASE C.**
- ⭐⭐⭐ **PHASE B IS LANDED** (§1.-262) — `e_level` and `pcm_aud_level` are ported **WITH the PPP
  anchor**, not T18's branch (i). It took **two attempts**: the first aborted because `AU_S_BAR`
  sat on a raw-log base ~85 pp off production's `pcom_bar = 0` SS. **The fix was not a decision —
  it was this repo's own `au_pcom_norm`, the "ONE DECLARED NORMALISATION", applied to the one
  family member that lacked it.** ⚠ Anything saying `e_level` is blocked or needs a ruling is
  **stale**.
- ⛔ **THE PREVIOUS DRIVER'S §2.1 WAS WRONG AND IS REPLACED BY §2 BELOW.** It said the honest PORT
  ceiling is *"far lower"* than 53.3 %. **It is far HIGHER.** See §2.
- **R6 stands:** a PF path certifies **EXISTENCE only**, never parity or uniqueness.

## 1.2 ✅ BOTH STANDING DECISIONS ARE EXECUTED — NOTHING IS WAITING ON THE PRINCIPAL

1. **Check W is RE-FROZEN** against `PHB2` (§1.-262(6)), protocol per §1.-257: unseal → freeze →
   `--seal`, `--register` on both passes. **`no drift: the frozen record matches the live reports
   line for line.`** The §1.-258 vintage stays recoverable in git.
2. **The `s_bar` base is FIXED** — and it needed no ruling: `au_pcom_norm` is this repo's own
   "ONE DECLARED NORMALISATION", already carried by three equations, and `AU_S_BAR` was the only
   place a raw commodity log level was scaled without it.

⇒ **The next session starts with no open principal decision.** The remaining blockers are
scoping questions (PHASE C, PHASE E's `piQ` substitution, D1's probe design), not rulings.

# §2 ⭐⭐⭐ THE CEILING, RE-DERIVED — THE PREVIOUS DRIVER CONFLATED TWO QUANTITIES

`research/coverage_ceiling_2026-09-01/FINDINGS_D3_THE_HONEST_CEILING.md`. **Read this before
planning anything, and do not restore the old §2.1.**

| quantity | what it is | verdict |
|---|---|---|
| the **packet's yield** | what *those twelve objects* deliver | ⭐ the old §2.1 was **RIGHT** — PQ1 measured step 2 at **zero** |
| the **port's ceiling** | how many of 377 rows can **ever** be PORT | ⛔ the old §2.1 was **WRONG** — far **HIGHER** than 53.3 % |

For the old claim to hold, contamination would have to **propagate** over the reference graph.
⛔⛔ **The strict transitive closure is refuted by 82 counterexamples sitting in the tree** — it
declares 82 equations unreachable that are **pinned PORT today**. The repo already says why
(`coverage_map_pin.txt:54`): ***"the inventory is per equation"***. A row is SUBST when the
substituted object **is its content**; it stays PORT when the substitution is one input among
several and the equation's own form and constants are production's.

⭐ **THE HONEST ANSWER IS A BRACKET:**
- **floor — reached today: `133/377 = 35.3 %`**
- **HARD CEILING: `344/377 = 91.2 %`** — 33 rows can never be PORT by an **existing written
  ruling** and no propagation assumption (6 ruled seeds + 12 MINT + 15 DDFORM).
- the realistic ceiling is below that and **is not computable** — it turns on **125 unadjudicated
  per-equation judgements**.
- **the deflator spine's true cost is 32 rows**, not the whole downstream cone: 30 UNADJUDICATED +
  2 SUBST direct readers, **none currently PORT**. **96 of the 125 unadjudicated rows are not one
  hop from the spine at all.**

⇒ **Plan against the bracket and against defects CLOSED. Never against a packet ceiling.**

## 2.1 THE TARGET IS FIDELITY, AND IT IS DEFINABLE

**FINAL SHAPE = every remaining disclosed defect is either CLOSED or RULED, and every frozen state
is either LIVE or RULED PERMANENT — with coverage reported as whatever it happens to be.**

STAGE A is the template alongside PQ1: it bought **zero** coverage and closed **one named dropped
leg**, **one of `e_level`'s two blockers**, **five stale verdicts** and **three stale pins**.
**Judge a stage by what it closes, not by the count.**

**The exit test — eight parts, all mechanically checkable:**
1. `PILOT GATE: ALL PASS` and all three BGP walls pass.
2. Guard sweep: every failure **adjudicated in its pin with a reason**; none silenced.
3. Check **F**: every frozen state is LIVE or carries an EXPECTED verdict naming its milestone.
4. Check **X**: zero OPEN, or each OPEN carries a ruling.
5. Check **Z**: every DEFECT row carries a written, **true** verdict.
6. `pf_monetary_irf` / `pf_e2_e3` / `pf_gates_twin` tokens each PASS or carry a named miss.
7. The RDP's twin sections quote live numbers (Check U green).
8. `research/open project issues.md` has an entry for every ruling the session made.

---

# §3 THE LADDER — PHASE B IS NOW THE HEAD OF IT

## ✅ PHASE B — LANDED (§1.-262). `e_level` + `pcm_aud_level`, **PPP anchor included.**

Two attempts. The first aborted on its own control (`B-C2`, launch PPP residual **72.686**, not
0); the second landed at `endo 338 | exo 117 | param 691`, **0 of 136 legs moved** except the one
reading `s_bar`, by **1.021e-14**. **Coverage 133 → 134.**

⭐ **THE TWO FIXES, BOTH WORTH REMEMBERING:**
1. **`AU_S_BAR` now carries `au_pcom_norm`** — this repo's own "ONE DECLARED NORMALISATION",
   already used by `AU_REV_RES_GAP`, `AU_NFA_BAR` and the property-tax leg. `AU_S_BAR` was the
   **only** raw commodity log level scaled by 100 without it. **`financial.mod:384` had predicted
   the failure** — *"that invariance does NOT survive into a target equation"* — and the PPP
   anchor is that equation.
2. **`AU_E_L` is seeded so the PPP disequilibrium is EXACTLY ZERO at launch**, reproducing
   production's SS where all five objects are 0. ⛔ **Seeding at 0 — the price-LEVEL accumulator
   convention — is the WRONG convention for an equation carrying an ERROR-CORRECTION term,
   because there the base sets the TARGET.** That is what the first attempt got wrong.

⚠ **NOTHING LIVE READS EITHER OBJECT YET.** This phase makes PHASE C **portable**; it does not
start it.

## ⭐⭐⭐ PHASE C — THE TRADE-PRICE BLOCK. **UNGATED (PHASE B LANDED) AND NOW THE HEAD OF THE LADDER.**

⛔⛔ **DO NOT START WITH `theta_rer` ALONE — THAT WAS TRIED AND REVERTED** (§1.-263). The price
PAC's dropped `theta_rer*(pcm_aud_level(-1) − pQ_level_nm_cyc(-1))` leg at **0.0067 live** is
**portable and was ported faithfully** — the PAC grammar accepted the fold, all four controls
passed, and the leg is **not inert** (contribution 2.90e-03/q, 114 of 136 legs moved). ⛔ **But it
flipped `eps_tot_perm/cpi_inflation_qtr_pp` AWAY from the certificate** (cert +0.1965; twin
+0.0084 → −0.0096) and grew Check Z 28 → 29.

⭐ **THE REASON IS STRUCTURAL AND IT SETS PHASE C's ORDER:** in production that RER term sits in a
price equation that **also** carries the import-price channel (`pi_c`/`pi_m_ne`) and a `piQ`-based
error correction. **The twin has none of them**, so the term enters with **no counterweight** and
pushes CPI the wrong way on exactly the shock that moves `pcm_aud_level` most.
⇒ **Land `theta_rer` INSIDE PHASE C, together with `p_M_ne_level`/`pi_m_ne` — and use
`eps_tot_perm/cpi_inflation_qtr_pp` as PHASE C's own acceptance test.**
⭑ **Nothing is wasted:** the fold, the `au_pq_rer` name (`au_theta_rer` is a substring of
`au_theta_rer_com` — Check D), the `/100` bridge, controls CR-1..CR-4 and the PAC-grammar proof
are all in `research/e_level_2026-09-01/PREREG_PHASE_C0_THETA_RER.md` §5-§8, liftable verbatim.

### PHASE C's DATA IS SCOPED — read this before opening a `.mod`

⭐ **THE VINTAGE CHECK THE DRIVER DEMANDED IS DONE, AND IT PASSES.** Both files reach **2026-Q1**,
matching the panel exactly — **no vintage gap**:

| file | dataflow | series | span | rows |
|---|---|---|---|---|
| `data/abs_6457_mpi_fuels.csv` | `ABS:ITPI_IMP` | **one** (`6013004`) | 1981-Q3 → **2026-Q1** | 179 |
| `data/abs_6457_epi_ores_coal.csv` | `ABS:ITPI_EXP` | **two** (`8093745`, `8093751`) | 1990-Q1 → **2026-Q1** | 290 |

⛔⛔ **AND THE THING THAT ACTUALLY DETERMINES PHASE C's FIRST STEP: THE TWIN CARRIES NO
IMPORT-PRICE DATA AT ALL.** `AU_PI_M`'s history is **GENERATED**, not observed —
`belief_core_dbase.m:112-125` runs *production's own belief law* on the twin's FX gap:
`x(t) = rho*x(t-1) + (1-rho)*pi_ss_au + b_pm_s_belief*((AU_S_GAP(t-1) − AU_S_GAP(t-2))/100)`.
`build_dbase.m` has **no** import-price series and `model_data_quarterly.csv` has **no** such
column. ⇒ **PHASE C's first step is a DATA-LAYER change (`build_dbase.m`), not an equation** —
and that triggers the full-battery rule on its own.

⚠ **AN OBJECT MISMATCH TO DISCLOSE BEFORE IT BITES:** the imports file is the **ENERGY leg only**,
so `pi_m_ne` must come from the complement at `w_m_ne = 0.95` / `w_m_e = 0.05` — and the only
*total* import price on hand is `pi_m_obs`, an **ABS 5206 implicit price DEFLATOR** (chain-weighted,
carries composition effects), while the energy leg is a **6457 fixed-basket price INDEX**.
Differencing two different object classes to get the 95 % leg is a real modelling decision, not a
data step. **Name it in the prereg.**

⚠ `pi_m_ne`/`pi_m_e`/`pi_x` also read `piQ`, behind the substituted spine ⇒ **PARTIAL at best.**
⚠ `load_abs_csv_col` is DAY-first, and a Trend-vs-SA mismatch has masqueraded as a constrained
estimate here before.

## PHASE E — `pi_ih`. ⛔ **THE OLD DRIVER CALLED THIS A "DROPPED ECM LEG". THAT IS WRONG.**

**There is no `AU_PI_IH` at all** — `pi_ih` is `UNADJUDICATED`, blocker
`UPSTREAM:p_IH_level,p_IH_star_level,piQ`. It is a **full port**: `AU_PI_IH`, `AU_P_IH_L`,
`AU_P_IH_STAR_L`, at `rho_pih = 0.356`, `beta_pih_m = -0.0318` (**negative** — a sign no magnitude
gate catches), `omega_pih = 0.9626`, `b_ECM_pih = 0.07`. STAGE A's `AU_P_QNM_L` is exactly what
`AU_P_IH_STAR_L` also needs, so the marginal cost is one equation plus one accumulator.
⛔ **The open decision is `piQ` at `alpha_pih = 0.256`** — live and material, where `alpha_pib` is
zero. The twin's best candidate is `100*diff(log(AU_PQ_NM))` (non-mining VA for whole-economy VA),
a *narrower* substitution than the standing CPI-for-VA one, **but still a decision.**

## PHASE D — STANDING WORK, NO PERMISSION NEEDED

- **D1. `S4:beta_ct` — scoped, mapped, NOT executed.** One candidate cause remains:
  `AU_HH_OCOR_L` (a **trending level**) standing in for a **de-drifted, netted, normalised**
  composite. ⚠⚠ **BEFORE BUILDING THE PROBE, READ THE DEPENDENCY MAP now in
  `twin_structure_pin.txt`:** `AU_HH_YPOT` is built from **potential output, a capacity trend and
  `AU_G`** — **none of them consumption** — and `AU_G` error-corrects to a **supply-side** target,
  so it sits **outside** the fiscal loop. ⇒ **the only feedback path from consumption back into
  `AU_HH_OCOR_L` is the long, slow capital chain** (consumption → investment → `AU_K` →
  `AU_YSTAR_L`). **The probe as the last driver described it would perturb a channel that reaches
  the 15.4× fiscal amplifier only through the capital stock: a null result would be weak evidence
  and a positive one would need its transmission shown. Design it to discriminate, or it costs two
  batteries and settles nothing.** ⭑ One candidate mechanism is already checked and largely
  refuted (a `log()` blow-up: `w_nm_g = 0.577098` leaves `AU_HH_YPOT` comfortably positive).
  ⛔ **`beta_ct` stays ZERO and Check X stays OPEN until it is measured.**
- **D2. The 28 Check Z DEFECTs — EIGHT corrected, SIX of them FALSE about the live model**
  (§1.-261). Check Q keeps the *numbers* fresh; **nothing keeps the *reasoning* true**.
  ⭐ **THE PATTERN, AND IT IS THE THING TO GREP FOR IN THE REMAINING TWENTY: a verdict that says
  *ABSENT* where the truth is *DOMINATED*, *SUBSTITUTED* or *WEAK*.** Six of eight were that.
  The sibling row `eps_g/business_investment_pct` is the model to copy — *"the accelerator
  DOMINATES its weak rate channel"*, a relative-strength claim **citing a measurement**.
  ⚠ And where the measurement has not been made, **say so** rather than inventing a cause.
- **D3. ✅ DONE — CHECK S's GAP IS CLOSED, AND IT COST NOTHING.** ⭐ **My own scoping was wrong
  about the price:** it predicted *"an adjudicated ratchet over ~21 rows"*. Measured instead —
  **all 18 block-defined names absent from the joint model are `*_tmp` CHERRYPICK RENAME DUMMIES,
  18 renames are declared, and they match ONE FOR ONE.** Resolving `rename='SRC->DST'` before
  testing leaves **exactly zero** findings, so Section 2 needs **no pin at all**.
  `check_cherrypick.py` now reports `ABSENT ENTIRELY` beside `EXOGENOUS`, carries **NC3** (a name
  forced absent must be detected) and **NC4** (a rename dummy must NOT be — without it the section
  is 18 false positives of one class), and `--negative` **replays the real A1A2 defect**: the old
  check saw **1 of 3**, Section 2 sees all 3.

---

# §4 PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

⚠⚠ **A `.done` FILE IS NOT PROOF THIS RUN PRODUCED IT.** `stat` the token against `date`.
⚠ **`pgrep -f "run_step.sh <TAG>"` MATCHES YOUR OWN MONITOR SHELL.** Poll the `.done` mtime.
⚠ **A REPORT OLDER THAN THE BATTERY DID NOT RUN IN IT.** I caught a BGP report stamped 17:14 while
reading an 18:09 battery. **Check every stamp.**

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.** A `run_step.sh` is
**~25 min**; budget for **three** — the first two find your own mistakes. (STAGE A needed two.)

⭐ **BEFORE SPENDING A BATTERY, COMPILE-CHECK THE BLOCK AND SYNTAX-CHECK THE `.m`:**
```
cd dd_twin/blocks && matlab -batch "addpath('<dynare>/matlab'); dynare('prices','nopreprocessoroutput','notime')"
cd dd_twin/model  && matlab -batch "addpath('<dynare>/matlab'); dynare_config; build_joint; build_joint_mce()"
matlab -batch "r=checkcode('dd_twin/blocks/prices.m','-string'); disp(r)"
```
⛔⛔ **NEITHER PROVES THE EQUATION REACHED THE JOINT MODEL — see trap §7.1.**

⚠ **Trap 63:** `dd_twin/data/dbase_updated.mat` can be TRUNCATED by a single-block check and is
**gitignored**, so `git status` stays clean. **After ANY single-block check, run a full `run_pilot`.**

**Preserve at every landed commit:** PILOT ALL PASS · the three BGP walls · the guard sweep with
every failure adjudicated · `Z`'s set not growing unadjudicated · `X` justified · **TOTALGAP/INSIDE
at 100/11**.

**Every new document** opens with `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update evidence packs
**by ADDENDUM not by edit**, update MEMORY, and **report the dirty tree — CLAUDE.md's hard rule is
that the HUMAN commits.** ⭐ **Leave the next session a file whose §1 is true.**

---

# §5 HOW TO RUN A STAGE — THE PREREG DISCIPLINE

⭐ **PREREG FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md` with a `model-sha1`
stamp, **predictions with bands in the units the instrument reports**, explicit **kill clauses**,
and **at least one control that can be SEEN TO FAIL**.

⚠⚠ **CHECK YOUR CONTROL CAN ACTUALLY SEE THE THING IT TESTS.** Trace it to the line that computes
its verdict. (PQ1's CONTROL A predicted a wall would break on a probe that never read the
controlled quantity.)

⚠⚠⚠ **AND CHECK THAT A CONFIRMED PREDICTION HAS ONLY ONE EXPLANATION — this is STAGE A's lesson.**
My CONTROL A-1 predicted "0 of 136 legs move" and **got exactly that, for the wrong reason**: the
equations were **absent from the joint model**, not merely unread. A prediction that a *defect*
also satisfies is not evidence. **Ask what else would produce this number.**

**Snapshot `dd_twin/parity/equivalence_legs.csv` before any edit** and `diff_legs.py` against it.
⛔ **Expect guards to fire. Each is right to.** In STAGE A, Checks **S**, **F**, **T**, **V** and
**U** each caught a real defect in the stage's own work. Adjudicate in the pin **with a reason**.

⛔ **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder CONTINUES.**
The one case that ends the session: **the revert does not restore the green state.**

---

# §6 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence + sweep (~25 min)
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone (~15 min)
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dd_twin/aux/make_coverage_inventory.py            # regenerate; then read the blocker column
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`.
⚠ **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66) — **the exit code is not the verdict;
the report token is.**

---

# §7 TRAPS — `research/TRAPS_dd_twin.md` 1-66, PLUS THESE

**§7.1 ⭐⭐⭐ RULE 15: A NEW EQUATION'S NAME MUST GO IN THE BLOCK'S CHERRYPICK LIST IN THE SAME
EDIT — AND THIS REPO HAS NOW PAID FOR IT THREE TIMES.** STAGE A wrote three equations into
`prices.mod` and did not add them to `prices.m`'s list. `aggregate()` resolved one **EXOGENOUS-
FROM-DBASE** and **dropped the other two entirely**. ⛔ **EVERY WALL PASSED** — PILOT ALL PASS,
three BGP walls, both PF walls — **and `diff_legs` said 136 legs IDENTICAL, which is exactly what
the prereg predicted.** Checks **S** and **F3** named it; the **dimension triple** was the
tripwire (`endo 334 | exo 117 | param 689` where `336/116/690` was due). ⇒ **after adding any
equation, check the joint model actually carries it**, and read the triple.

**§7.2 ✅ CHECK S's BLIND SPOT IS CLOSED (§1.-260) — BUT KNOW WHAT IT NOW COVERS.**
It used to test only `v in joint_exo`, so a name reaching the joint model **nowhere** was
invisible; two of STAGE A's three were in exactly that state. It now reports **`ABSENT ENTIRELY`**
beside `EXOGENOUS`, resolving `rename='SRC->DST'` first (all 18 absent names are `*_tmp` dummies,
matched one-for-one, so there is **no pin to maintain**). `--negative` replays the real A1A2
defect. ⭐ **Still copy `prices.m`'s CONTROL A-C7 in a block you are editing** — it fires in the
block, *before* a battery is spent, where Check S fires in the sweep *after*.

**§7.3 ⭐⭐⭐ THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
`diff`/`log` OF ONE.** `aggregate.m:348`'s `getendovar` splits on
`{'diff','log','(',')','+','-','*','/'}` and demands one token, so `100*diff(log(X))` yields
`{'100','X'}`. **Put scale factors on the RHS with visible per-term `/100` bridges.**

**§7.4 ⭐⭐ AN INDEX'S LOG LEVEL CARRIES AN ARBITRARY BASE.** `AU_PQ_NM` is an index; writing
`100*log(AU_PQ_NM)` into an ECM whose steady state must be zero injects **~460**. The family
convention is an **accumulator normalised to 0 at the launch date** (`AU_P_QDW_LEVEL`/
`AU_PCM_F_L`/`AU_P_IB_L`/`AU_P_M_L`), which makes the gap **exactly 0 at launch by construction**
and calibrates **no** constant. STAGE A's `AU_P_QNM_L` is the worked example.

**§7.5 ⭐⭐ A NEW LEG CAN BE LIVE IN ITS EQUATION AND MOVE NO IRF, AND THOSE ARE DIFFERENT CLAIMS.**
`AU_PI_IB → AU_P_IB_L → AU_IBN_L` is a reporting-only chain, so STAGE A's ECM leg **bites on the
history** (CONTROL A-C4) while **0 of 136 parity legs move**. **Never let "0 legs moved" stand as
evidence of anything without first proving the equation is in the model** (§7.1).

**§7.6 ⭐⭐ RENAMING BEATS PINNING WHEN A CLEAN NAME EXISTS.** `dyn_ols` resolves parameter names by
**substring** (Check D). STAGE A wanted `au_omega_pib`, which sits inside the existing
`au_omega_pibar`; it was named **`au_pib_wq`** instead, on `prices.mod:395`'s own precedent.
⚠ **Test new names against EACH OTHER too**, not only against what exists.

**§7.7 ⭐⭐ A PIN THAT OUTLIVES ITS CLAIM IS THE §1.-166 DECAY THE GUARDS EXIST TO CATCH.** This
session retired **two** frozen-state pins, **two** DEFECT pins and corrected **five** verdicts,
**three of which were false about the live model** — including one denying a leg the twin carries
at its equation's **largest** coefficient. ⚠ **Verify before pruning** — I confirmed both frozen
states had live equations and live readers rather than taking the guard's word.

**§7.8 ⚠ MECHANICAL ORDERING.** A `set_param_value` loop runs **after** `dynare()`; a
report-writing block sits **inside** its `fopen`/`fclose` window; a `.mod` placeholder sits
**inside** the guard's tolerance. ⭐ **And a new leg can force a reordering:** STAGE A's ECM made
`AU_PI_IB` and `AU_P_IB_L` mutually recursive, so their two loops had to **merge**, and
`AU_P_M_L`'s construction had to **move above** them.

**§7.11 ⭐⭐ THE TWIN HAS *TWO* LEVEL CONVENTIONS AND PICKING THE WRONG ONE ABORTS A BATTERY.**
**Launch-zero** for the price-level accumulators (`AU_P_M_L`, `AU_P_IB_L`, `AU_P_QNM_L`);
**`au_pcom_norm`** — *"THE ONE DECLARED NORMALISATION"*, `mean(AU_PCOM_L)` — for commodity levels
(`AU_REV_RES_GAP`, `AU_NFA_BAR`, the property-tax leg, and now `AU_S_BAR`). ⛔ **An equation
carrying an ERROR-CORRECTION term needs the base that puts its TARGET right**, which is not
automatically its family's: PHASE B's first attempt seeded `AU_E_L` at launch-zero and aborted.
(§1.-262(4).)

**§7.10 ⭐⭐⭐ SET MEMBERSHIP IS NOT COMMENSURABILITY — CHECK THE BASE, NOT JUST THE NAME.**
PHASE B was scoped by verifying every object `e_level` reads exists in the twin. All did. The port
still died, because `AU_S_BAR` sits on a **raw-log base 72.69 pp** off production's `pcom_bar = 0`
SS convention, and the PPP anchor is the **first** twin object to read it **as a LEVEL**. ⛔ **A
base error is invisible to every difference-reading consumer**, so it can sit undetected for
months and surface only when the first level-reader arrives. ⇒ **when a port reads something as a
LEVEL, measure its base against production's steady state before scoping.** (Register §1.-259.)

**§7.9 ⚠ THE OLD ONES THAT STILL BITE.** **56** build regexes by concatenation, never `sprintf`;
write MATLAB through a *quoted* shell heredoc. **35/41** a block compiles against its OWN `.mod`.
**40** two unit classes (percent vs fraction), every bridge **visible**. **58** a guard that
refuses your port **is the finding**.

---

# §8 NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⛔ **`dynare/` IS READ-ONLY.** ⛔ **Closed items stay closed** (register §5): `theta_cost=0`,
`lambda_hyst=0`, `kappa_nfa=0`, `theta_dem` LOCKED, `alpha_c_r=0` **load-bearing**, the imposed +1
PV restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion.
⛔ **`ln_Leff_cyc` IS REFUSED** (§1.-254(3)). **The refusal is the deliverable.**
⛔ **NEVER TUNE INTO A COMPARATOR BAND.** **Test: does a gate script compute a pass/fail flag from
it?** If it is only *printed beside* a number, it is a comparator.
⛔ **Never impose a stylised fact against a significant estimate** — and never the reverse.
⛔ **Do NOT unseal the parity record on your own initiative** (§1.2) — it is a register decision.

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence one.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of STAGE A are a **refuted driver claim** (§2), a **prediction confirmed for the wrong reason**
(§7.1) and a **conservative call taken against my own coverage count** (§1.-258(2)).

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.**

**The one thing that would waste the next session:** re-opening PHASE B or the `s_bar` base, or
re-landing `theta_rer` on its own. **All three are settled** (§1.-262, §1.-263). `e_level` and `pcm_aud_level` are live **with the PPP anchor**, and
`AU_S_BAR` carries `au_pcom_norm`.

⭐ **THE TRAP THAT COST A BATTERY IS WORTH MORE THAN THE BATTERY:** the scoping checked that every
object `e_level` reads **EXISTS**, and never asked whether their **level bases were
commensurable**. ***Set membership is not specification equivalence.*** ⭑ And the twin has **two**
level conventions — **launch-zero** for the price-level accumulators, **`au_pcom_norm`** for
commodity levels. **An equation with an ERROR-CORRECTION term needs the base that puts its TARGET
right, which is not automatically the family's.**
