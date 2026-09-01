# next_session_2sept.md — THE AUSPAC ENTRY POINT. **PHASE C IS THE HEAD OF THE LADDER.**

<!-- repo-head: see git log (tree CLEAN, pushed) | written: 2026-09-02
     twin: endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158
     REGIME=0 | COVERAGE 137/377 = 36.3 % | guards 16 of 17; Check W REFERRED UP | register §1.-264 -->

<!-- PRODUCTION model stamp (model_facts.py --stamp; its `repo-head` is the vintage of the
     exported model object, NOT this file's head, which is afcd08dc above):
     model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 -->

**Invoke in a NEW session:** *"read and implement research/next_session_2sept.md"*

> ⛔ **THIS IS THE ONE DRIVER.** `research/next_session.md` and `research/NEW_SESSION_PROMPT.md`
> are **pointers to this file**. There is exactly one, because **two prose drivers is how a ruling
> silently disappears** (§1.-244). **Do not create a third; rewrite THIS file at the end of your
> budget** — and if you rename it, reduce the old name to a pointer in the same commit.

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

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it is the work.** A previous driver shipped
with a **false §2** that a ten-minute measurement refuted (§1.-258(5)), and a previous §3
recommended building something that **aborted on its own control** (§1.-259).

| | value | re-verify with |
|---|---|---|
| head | PHASE C STEP 1 commit, tree **CLEAN and pushed** | `git status && git log --oneline -5` |
| twin | `endo 345 (aux 67) \| exo 119 \| param 701 \| mod_sha1 8e8a1d545158` | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **137/377 = 36.3 %** | `python3 dd_twin/aux/check_coverage.py` |
| guards | **17 guards.** `X` 1 OPEN (`S4:beta_ct`, the CORRECT state); `Z` FAIL **28** (pinned by design); ⚠ **`W` FAIL — the SEALED record, REFERRED UP at §1.-264(9), NOT a defect to fix** | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`C1B`, 0 ABORTS.** PILOT ALL PASS; BGP walls **0.013 / 0.022 / 0.020** all three pairs | `dd_twin/C1B.done` |
| PF | PHASE-0 and PHASE-2 **PASS**; `pf_monetary_irf` TIER-1 walls **PASS**; `pf_e2_e3` **ALL WALLS PASS** | `dd_twin/parity/pf_*_report.txt` |
| ratchets | **TOTALGAP 100, INSIDE 11** | `python3 dd_twin/aux/check_equivalence.py` |
| register | latest **§1.-264** | `research/open project issues.md` |

## 1.1 ⛔⛔ WHAT IS AND IS NOT TRUE — THE SENTENCES MOST LIKELY TO BE COPIED WRONG

- **G10 is DECLARED MET** for its stated scope (§1.-254(1)). **It is NOT a claim the port is
  finished.** Coverage 35.5 %. **THE PORT DOES NOT CONVERGE TO 100 %.**
- ✅ **PHASE B IS LANDED** (§1.-262): `e_level` and `pcm_aud_level` are live **WITH the PPP
  anchor**. Anything saying `e_level` is blocked, or needs a ruling, or that the twin has no VA
  deflator, is **stale**.
- ✅ **`pi_ib`'s dropped ECM leg is PAID** (§1.-258). ⛔ But `pi_ib` is **still `PARTIAL`, for a
  NEW reason** — its ECM target is 67.8 % the ruled-permanent DFD-for-VA substitute. **Do not
  quote the old reason.**
- ⛔ **`theta_rer` CANNOT BE LANDED ALONE. IT WAS TRIED AND REVERTED** (§1.-263). See §3.
- ⛔ **ONE REAL REGRESSION IS STILL OPEN:** `eps_pibar_au/policy_rate_ann_pp`, tiers 23 → 123.
  Cause named: the CPI is downstream at `rho_pc = 0.6609` with **21.62 % of its core weight on the
  FROZEN `AU_PI_M`**. **It ends when the twin gains an import-price block — that is PHASE C.**
- **R6 stands:** a PF path certifies **EXISTENCE only**, never parity or uniqueness.
- ⚠ **The parity record was RE-SEALED at §1.-262** against `PHB2`. **Do not unseal on your own
  initiative** — it is a register decision, and §1.-257 records the protocol if one is taken.

## 1.2 ✅ NOTHING IS WAITING ON THE PRINCIPAL

Both standing decisions were executed on 2026-09-01: **Check W is re-frozen** (§1.-262(6)) and
**the `s_bar` base is fixed** — which turned out to need no ruling at all, only this repo's own
`au_pcom_norm`. **The remaining blockers are scoping questions, not rulings.**

---

# §2 THE CEILING — A BRACKET, NOT A NUMBER

`research/coverage_ceiling_2026-09-01/FINDINGS_D3_THE_HONEST_CEILING.md`. **Do not restore the
"packet ceiling" framing that preceded it.**

An earlier driver conflated the **packet's yield** (which genuinely collapses — PQ1 measured step
2 at zero) with the **port's ceiling** (which does not). The strict-contamination model that would
make the ceiling low is **refuted by 82 counterexamples already pinned PORT**. The repo's own rule
(`coverage_map_pin.txt:54`) is ***"the inventory is per equation"***.

- **floor — reached today: `134/377 = 35.5 %`**
- **HARD CEILING: `344/377 = 91.2 %`** — 33 rows can never be PORT by an existing written ruling
  (6 ruled seeds + 12 MINT + 15 DDFORM), with **no** propagation assumption.
- the realistic ceiling sits below that and **is not computable** — it turns on ~123 unadjudicated
  **per-equation** judgements.
- **the deflator spine's true cost is 32 rows**, not the whole downstream cone.

⭐ **THE ADJUDICATION RULE, now written into `coverage_map_pin.txt` (§1.-262(5)):** a **DIRECT**
read of a ruled substitute demotes (`pi_ib`, `e_level`); an **INDIRECT** one does not (`pibar_au`,
`pcm_aud_level`). That is D3's measured non-transitivity turned into a rule.

## 2.1 FINAL SHAPE, AND THE EXIT TEST

**FINAL SHAPE = every remaining disclosed defect is either CLOSED or RULED, and every frozen state
is either LIVE or RULED PERMANENT — with coverage reported as whatever it happens to be.**

**Judge a stage by what it closes, not by the count.** ⭐ And by what it *measures*: the two
reverted stages of 2026-09-01 (§1.-259, §1.-263) each produced a finding worth more than the code.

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

# §3 THE LADDER

## ⭐⭐⭐ PHASE C — THE TRADE-PRICE BLOCK. **THE HEAD OF THE LADDER, AND IT IS ALREADY SCOPED.**

**It closes three named things:** Check F's remaining frozen `AU_PI_M`; the standing
`eps_pibar_au/policy_rate` regression (§1.1); and PQ1's dropped `b_ECM_pc` leg.

### 3.1 ⛔⛔ [REFUTED 2026-09-02 — §1.-264(1). THE HEADING IS WRONG; THE TABLE UNDER IT IS RIGHT.]

> ⛔ **THE INFERENCE BELOW WAS REFUTED BY PHASE C STEP 1 AND THE WRONG VERSION IS KEPT VISIBLE.**
> The *measurement* — the twin carries **no import-price data at all** — is **true and was
> re-verified**. The *conclusion* drawn from it, "⇒ PHASE C's first step is a `build_dbase.m`
> change", is **false**, and `prices.m:322` already said so: *"NO DATA ... the history is
> GENERATED BY THE PORTED LAW with `res_AU_PI_IB` identically zero."* `pi_m_ne` / `pi_m_e` are
> **fully model-determined endogenous equations**, exactly as `pi_ib` is. **STEP 1 touched no
> data file**, and the ABS 6457 files remain unused and valid — they matter only to a stage that
> **estimates** these coefficients rather than **porting** them.

### 3.1 [as written] START WITH THE DATA LAYER, NOT A `.mod` — THIS IS MEASURED, NOT ASSUMED

The vintage check the last driver demanded is **done and it passes**. Both files reach **2026-Q1**:

| file | dataflow | series | span | rows |
|---|---|---|---|---|
| `data/abs_6457_mpi_fuels.csv` | `ABS:ITPI_IMP` | **one** (`6013004`) | 1981-Q3 → **2026-Q1** | 179 |
| `data/abs_6457_epi_ores_coal.csv` | `ABS:ITPI_EXP` | **two** (`8093745`, `8093751`) | 1990-Q1 → **2026-Q1** | 290 |

⛔⛔ **AND THE FACT THAT SETS THE ORDER: THE TWIN CARRIES NO IMPORT-PRICE DATA AT ALL.**
`AU_PI_M`'s history is **GENERATED**, not observed — `belief_core_dbase.m:112-125` runs
*production's own belief law* on the twin's FX gap:
`x(t) = rho*x(t-1) + (1-rho)*pi_ss_au + b_pm_s_belief*((AU_S_GAP(t-1) − AU_S_GAP(t-2))/100)`.
`build_dbase.m` has **no** import-price series; `model_data_quarterly.csv` has **no** such column.
⇒ **PHASE C's first step is a `build_dbase.m` change, which triggers the full-battery rule on its
own.** Land the **series alone** first and prove it moves nothing — the §1.-251 idiom that made
PQ1's attribution exact.

### 3.2 ⚠ [DISSOLVED 2026-09-02 — §1.-264(2). THE WARNING IS SOUND AND DESCRIBES NO STEP TAKEN.]

> ⛔ The index-vs-deflator differencing warned about below is **a construction PHASE C never
> performs.** `pi_m_ne` is not recovered as a residual of `pi_m` and `pi_m_e`; it is production's
> own equation (`au_pac.mod:3042`), driven by `pcm_aud_level`, `pibar_au`, `piQ` and an ECM.
> **No differencing, no object-class mismatch, no decision.** PHASE B's pattern a second time.
> ⭑ The decisions PHASE C **did** take are different ones and are recorded in
> `research/phase_c_2026-09-02/PREREG_PHASE_C1_IMPORT_PRICE_BLOCK.md` §2: the `piQ`
> substitution, and the ECM **level base**.

### 3.2 [as written] THE MODELLING DECISION TO NAME IN THE PREREG, BEFORE IT BITES

The imports file is the **ENERGY leg only**, so `pi_m_ne` must come from the **complement** at
`w_m_ne = 0.95` / `w_m_e = 0.05` (both compiled). The only *total* import price on hand is
`pi_m_obs`, an **ABS 5206 implicit price DEFLATOR** (chain-weighted, carries composition effects),
while the energy leg is a **6457 fixed-basket price INDEX**. **Differencing two different object
classes to recover the 95 % leg is a modelling decision, not a data step. State it, or it becomes
the next §1.-259.**

### 3.3 ⛔ AND LAND `theta_rer` **INSIDE** THIS PHASE, NEVER BEFORE IT

The price PAC's dropped `theta_rer*(pcm_aud_level(-1) − pQ_level_nm_cyc(-1))` leg at **0.0067
live** is **portable and was ported faithfully** — the PAC grammar accepted the fold, all four
controls passed, the leg is **not inert** (2.90e-03/q), and **114 of 136 legs moved**. ⛔ **But it
flipped `eps_tot_perm/cpi_inflation_qtr_pp` AWAY from the certificate** (cert +0.1965; twin
+0.0084 → −0.0096) and grew Check Z 28 → 29, so it was **reverted on its own kill clause**.

⭐ **THE REASON IS STRUCTURAL AND IT IS PHASE C's ORDERING RULE:** in production that RER term sits
in a price equation that **also** carries the import-price channel (`pi_c` / `pi_m_ne`) and a
`piQ`-based error correction. **The twin has none of them**, so the term enters with **no
counterweight** and pushes CPI the wrong way on exactly the shock that moves `pcm_aud_level` most.
⇒ **Land it together with `p_M_ne_level`/`pi_m_ne`, and use
`eps_tot_perm/cpi_inflation_qtr_pp` as PHASE C's own acceptance test.**

⭑ **Nothing from that attempt is wasted** — the fold, the `au_pq_rer` name (`au_theta_rer` is a
**substring of `au_theta_rer_com`**, Check D), the `/100` bridge, controls CR-1..CR-4 and the
**PAC-grammar proof** are in `research/e_level_2026-09-01/PREREG_PHASE_C0_THETA_RER.md` §5-§8,
liftable verbatim.

⚠ `pi_m_ne` / `pi_m_e` / `pi_x` also read `piQ`, behind the substituted spine ⇒ **PARTIAL at best.
Plan for fidelity, not for PORT.**

## PHASE E — `pi_ih`. ⛔ **IT IS A FULL PORT, NOT A "DROPPED LEG".**

An older driver called this a dropped ECM leg. **There is no `AU_PI_IH` at all** — `pi_ih` is
`UNADJUDICATED`, blocker `UPSTREAM:p_IH_level,p_IH_star_level,piQ`. It needs `AU_PI_IH`,
`AU_P_IH_L` and `AU_P_IH_STAR_L` at `rho_pih = 0.356`, `beta_pih_m = −0.0318` (**negative** — a
sign no magnitude gate catches), `omega_pih = 0.9626`, `b_ECM_pih = 0.07`. ⭐ STAGE A's
`AU_P_QNM_L` is exactly what `AU_P_IH_STAR_L` also needs, so the marginal cost is **one equation
plus one accumulator**. ⛔ The open decision is `piQ` at `alpha_pih = 0.256` — **live and
material**, where `alpha_pib` is zero. Best candidate is `100*diff(log(AU_PQ_NM))` (non-mining VA
for whole-economy VA), a *narrower* substitution than the standing CPI-for-VA one — **but still a
decision, and better taken after PHASE C gives the block its import-price side.**

## PHASE D — STANDING WORK, NO PERMISSION NEEDED

- **D1. `S4:beta_ct` — scoped and MAPPED, not executed.** ⚠⚠ **Read the dependency map in
  `twin_structure_pin.txt` before building any probe:** `AU_HH_YPOT` is built from **potential
  output, a capacity trend and `AU_G`** — **none of them consumption** — and `AU_G`
  error-corrects to a **supply-side** target, so it sits **outside** the fiscal loop. ⇒ **the only
  feedback path is the long, slow capital chain** (consumption → investment → `AU_K` →
  `AU_YSTAR_L`). **The de-drift probe an older driver specified would perturb a channel that
  reaches the 15.4× fiscal amplifier only through the capital stock: a null result is weak
  evidence and a positive one needs its transmission shown. Design it to discriminate, or it costs
  two batteries and settles nothing.** ⭑ One mechanism is already checked and largely refuted (a
  `log()` blow-up: `w_nm_g = 0.577098` leaves `AU_HH_YPOT` comfortably positive).
  ⛔ **`beta_ct` stays ZERO and Check X stays OPEN until it is measured.**
- **D2. The 28 Check Z DEFECTs — EIGHT corrected so far, SIX of them FALSE about the live model**
  (§1.-261). ⭐ **THE PATTERN TO GREP FOR IN THE REMAINING TWENTY: a verdict that says *ABSENT*
  where the truth is *DOMINATED*, *SUBSTITUTED* or *WEAK*.** Six of eight were exactly that. The
  model to copy is `eps_g/business_investment_pct` — *"the accelerator DOMINATES its weak rate
  channel"*, a relative-strength claim **citing a measurement**. ⚠ Where no measurement exists,
  **say so** rather than inventing a cause.
- **D3. ✅ DONE** — Check S's blind spot is closed (§1.-260), and it needed **no pin**.

---

# §4 PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

⚠⚠ **A `.done` FILE IS NOT PROOF THIS RUN PRODUCED IT.** `stat` the token against `date`.
⚠ **`pgrep -f "run_step.sh <TAG>"` MATCHES YOUR OWN MONITOR SHELL.** Poll the `.done` mtime.
⚠ **A REPORT OLDER THAN THE BATTERY DID NOT RUN IN IT.** Check every stamp — a BGP report stamped
17:14 was nearly read as an 18:09 battery's result on 2026-09-01.

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.** A `run_step.sh` is
**~25 min**; **budget for three** — the first two find your own mistakes. (2026-09-01 spent
**six** batteries across four stages, two of which reverted.)

⭐ **BEFORE SPENDING A BATTERY — COMPILE-CHECK THE BLOCK AND SYNTAX-CHECK THE `.m`:**
```
cd dd_twin/blocks && matlab -batch "addpath('<dynare>/matlab'); dynare('prices','nopreprocessoroutput','notime')"
cd dd_twin/model  && matlab -batch "addpath('<dynare>/matlab'); dynare_config; build_joint; build_joint_mce()"
matlab -batch "r=checkcode('dd_twin/blocks/prices.m','-string'); disp(r)"
```
⛔⛔ **NEITHER PROVES THE EQUATION REACHED THE JOINT MODEL — see §7.1.** `build_joint` reads the
**cherrypicked artefact**, which only the block's `.m` regenerates.

⚠ **Trap 63:** `dd_twin/data/dbase_updated.mat` can be TRUNCATED by a single-block check **and by
a mid-pilot abort**, and it is **gitignored**, so `git status` stays clean. ⇒ **after any
single-block check OR any aborted battery, a `git checkout` is NOT enough — run a full battery.**

**Preserve at every landed commit:** PILOT ALL PASS · the three BGP walls · the guard sweep with
every failure adjudicated · `Z`'s set not growing unadjudicated · `X` justified · **TOTALGAP/INSIDE
at 100/11**.

**Every new document** opens with `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update evidence packs
**by ADDENDUM not by edit**, update MEMORY, and **commit + push per LANDED stage, on the green
state, with the register entry in the same commit.** ⭐ **Leave the next session a file whose §1
is true.**

---

# §5 HOW TO RUN A STAGE — THE PREREG DISCIPLINE

⭐ **PREREG FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md` with a `model-sha1`
stamp, **predictions with bands in the units the instrument reports**, explicit **kill clauses**,
and **at least one control that can be SEEN TO FAIL**.

⚠⚠ **CHECK YOUR CONTROL CAN ACTUALLY SEE THE THING IT TESTS.** Trace it to the line that computes
its verdict.

⚠⚠⚠ **AND CHECK THAT A CONFIRMED PREDICTION HAS ONLY ONE EXPLANATION.** A control once predicted
*"0 of 136 legs move"* and **got exactly that, for the wrong reason** — the equations were
**absent from the joint model**, not merely unread (§1.-258(3)). **Ask what else would produce
this number.**

⛔⛔⛔ **AND HONOUR YOUR OWN KILL CLAUSE.** §1.-263 built a faithful port, measured it working, and
**reverted it** because it tripped a clause written before the data. **Adjudicating past your own
kill clause — especially on a SIGN FLIP — is the move §G forbids.** A stage that trips a stopping
condition is **REVERTED, NOT SHIPPED, and the ladder CONTINUES.** The one case that ends the
session: **the revert does not restore the green state.**

**Snapshot `dd_twin/parity/equivalence_legs.csv` before any edit** and `diff_legs.py` against it.
⛔ **Expect guards to fire. Each is right to.** Across 2026-09-01, Checks **S, F, T, V, U** and
**Z** each caught a real defect in a stage's own work. Adjudicate in the pin **with a reason**.

---

# §6 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence + sweep (~25 min)
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone (~15 min)
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dd_twin/aux/make_coverage_inventory.py            # regenerate; then read the blocker column
python3 dd_twin/aux/check_cherrypick.py --negative        # replays the real A1A2 defect
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`.
⚠ **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66) — **the exit code is not the verdict;
the report token is.**

---

# §7 TRAPS — `research/TRAPS_dd_twin.md` 1-66, PLUS THESE

**§7.1 ⭐⭐⭐ RULE 15: A NEW EQUATION'S NAME MUST GO IN THE BLOCK'S CHERRYPICK LIST IN THE SAME
EDIT.** Paid **three** times in `prices.m` alone. Omitted, `aggregate()` resolves the name
**EXOGENOUS-FROM-DBASE** — or drops it **entirely** if nothing reads it — and **every wall passes**
while `diff_legs` reports the *expected* `0 legs moved`. ⇒ **after adding any equation, read the
dimension triple and Check S before you read the legs.** ⭑ `prices.m`'s **CONTROL A-C7** is the
local pattern: assert the name is in the `.mod` **and** in the cherrypick list, in the block,
before a battery is spent.

**§7.2 ✅ CHECK S's BLIND SPOT IS CLOSED (§1.-260)** — it now reports `ABSENT ENTIRELY` beside
`EXOGENOUS`, resolving `rename='SRC->DST'` first (all 18 absent names are `*_tmp` dummies, matched
one-for-one, so **no pin to maintain**). `--negative` replays the real defect. ⭐ Still copy A-C7:
Check S fires in the sweep *after* a battery; A-C7 fires in the block *before* one.

**§7.3 ⭐⭐⭐ THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
`diff`/`log` OF ONE.** `aggregate.m:348` splits on `{'diff','log','(',')','+','-','*','/'}` and
demands one token, so `100*diff(log(X))` yields `{'100','X'}`. **Scale factors go on the RHS.**

**§7.4 ⭐⭐⭐ A PAC EQUATION'S ADDITIVE PART TAKES ONLY `<one parameter>*<one variable>`.** Anything
else is *"Unsupported expression in PAC equation"*. **Fold it into its own variable** and put the
bridge inside the fold's definition — proven to work at §1.-263.

**§7.5 ⭐⭐⭐ SET MEMBERSHIP IS NOT COMMENSURABILITY — CHECK THE BASE, NOT JUST THE NAME.** PHASE B
was scoped by verifying every object `e_level` reads **exists**. All did. The port still aborted,
because `AU_S_BAR` sat on a **raw-log base 72.69 pp** off production's SS. ⛔ **A base error is
invisible to every DIFFERENCE-reading consumer**, so it can sit for months and surface only when
the first **level**-reader arrives.

**§7.6 ⭐⭐ THE TWIN HAS *TWO* LEVEL CONVENTIONS.** **Launch-zero** for the price-level accumulators
(`AU_P_M_L`, `AU_P_IB_L`, `AU_P_QNM_L`); **`au_pcom_norm`** — *"THE ONE DECLARED NORMALISATION"*,
`mean(AU_PCOM_L)` — for commodity levels (`AU_REV_RES_GAP`, `AU_NFA_BAR`, the property-tax leg,
`AU_S_BAR`). ⛔ **An equation carrying an ERROR-CORRECTION term needs the base that puts its TARGET
right, which is not automatically its family's.**

**§7.7 ⭐⭐ A NEW LEG CAN BE LIVE IN ITS EQUATION AND MOVE NO IRF — DIFFERENT CLAIMS.**
`AU_PI_IB → AU_P_IB_L → AU_IBN_L` is reporting-only, so STAGE A's ECM leg bit the *history* while
**0 of 136 legs moved**. **Never let "0 legs moved" stand as evidence without first proving the
equation is in the model** (§7.1).

**§7.8 ⭐⭐ RENAMING BEATS PINNING WHEN A CLEAN NAME EXISTS.** `dyn_ols` resolves parameter names by
**substring** (Check D). `au_omega_pib` → `au_pib_wq`; `au_theta_rer` → `au_pq_rer`. ⚠ **Test new
names against EACH OTHER too**, not only against what exists.

**§7.9 ⭐⭐ A PIN THAT OUTLIVES ITS CLAIM IS THE §1.-166 DECAY THE GUARDS EXIST TO CATCH.** ⚠ And
**verify before pruning** — confirm the state really went live rather than taking the guard's word.

**§7.10 ⚠ MECHANICAL ORDERING.** A `set_param_value` loop runs **after** `dynare()`; a report block
sits **inside** its `fopen`/`fclose` window; a `.mod` placeholder sits **inside** the guard's
tolerance. ⭐ **A new leg can force a reordering** — STAGE A's ECM made two loops merge, and
PHASE B had to live in `prices.m` because `financial.m` runs at step 4b, before its inputs exist.

**§7.11 ⚠ THE OLD ONES THAT STILL BITE.** **56** build regexes by concatenation, never `sprintf`;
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
⛔ **Do NOT unseal the parity record on your own initiative** — a register decision (§1.-257).
⛔ **The human commits** unless asked otherwise; subagents leave the tree dirty and report.

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence one.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of 2026-09-01 are a **refuted driver claim** (§2), a **prediction confirmed for the wrong reason**
(§7.1), a **recommendation killed by its own control** (§1.-259) and a **faithful port reverted on
its own kill clause** (§1.-263).

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.**

**The one thing that would waste the next session:** re-opening PHASE B, the `s_bar` base, or
`theta_rer` as a standalone leg. **All three are settled.** **Read §3 and start PHASE C at the
DATA LAYER.**
