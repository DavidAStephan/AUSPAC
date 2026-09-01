# next_session.md — THE AUSPAC ENTRY POINT, AND THE DRIVE TO THE TWIN'S FINAL SHAPE

<!-- repo-head: 4f411283 (tree CLEAN, pushed) | written: 2026-09-01
     twin: endo 333 (aux 67) | exo 116 | param 688 | mod_sha1 37693375f9ac
     REGIME=0 | COVERAGE 133/377 = 35.3 % | guards 16 of 17 clean -->

**Invoke in a NEW session:** *"read and implement research/next_session.md"*

> ⛔ **THIS IS THE `prompt.md` YOU ASKED FOR, AND IT LIVES HERE ON PURPOSE.**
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

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it is the work.** Earlier drivers have
shipped with false premises; the ones that were true were true *because someone checked*.

| | value | re-verify with |
|---|---|---|
| head | `4f411283`, tree CLEAN and pushed | `git status && git log --oneline -6` |
| twin | `endo 333 (aux 67) \| exo 116 \| param 688 \| mod_sha1 37693375f9ac` | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **133/377 = 35.3 %** — ⛔ **UNCHANGED by the AU_PQ split, and that is a RULING (§1.-256(6)), not a slip** | `python3 dd_twin/aux/check_coverage.py` |
| guards | **17 guards, SIXTEEN CLEAN.** `X` 1 OPEN (`S4:beta_ct`, the CORRECT state); `Z` FAIL **28** (all pinned OPEN by design) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`PQ1F`, 0 ABORTS.** PILOT ALL PASS; BGP walls **0.013 / 0.022 / 0.020** all three pairs | `dd_twin/PQ1F.done` |
| PF | PHASE-0 and PHASE-2 **PASS**; **`pf_monetary_irf` TIER 1 STRUCTURAL WALLS PASS**; **`pf_e2_e3` ALL WALLS PASS** | `dd_twin/parity/pf_*_report.txt` |
| ratchets | ⚠ **TOTALGAP 100, INSIDE 11** — deliberately below the old 99/12, case in `equivalence_pin.txt` | `python3 dd_twin/aux/check_equivalence.py` |
| register | latest **§1.-257** | `research/open project issues.md` |

## 1.1 ⛔⛔ WHAT IS AND IS NOT TRUE — THE SENTENCES MOST LIKELY TO BE COPIED WRONG

- **G10 is DECLARED MET** for its stated scope (§1.-254(1)) with its ceiling ruled. **It is NOT a
  claim the port is finished.** Coverage 35.3 %. **THE PORT DOES NOT CONVERGE TO 100 %.**
- ⭐ **`pf_monetary_irf`'s DIRECTION leg and `pf_e2_e3`'s walls are CLOSED** (§1.-256). Older
  documents say they fail. **Do not copy that sentence.**
- ⛔ **ONE REAL REGRESSION IS OPEN:** `eps_pibar_au/policy_rate_ann_pp`, tiers 23 → 123. Cause is
  named: the CPI is now downstream at `rho_pc = 0.6609` with **21.62 % of its core weight on the
  FROZEN `AU_PI_M`**. **It ends when the twin gains an import-price block — §3 PHASE C — and not
  before.** Do not chase it on its own.
- **R6 stands:** a PF path certifies **EXISTENCE only**, never parity or uniqueness. No pin,
  battery item or conformance verdict may cite a PF path where a stochastic object exists.
- ⚠ **The parity record was RE-SEALED at §1.-257.** `freeze_parity_record.py` will refuse the next
  re-take. **Do not unseal on your own initiative** — it is a register decision.

---

# §2 ⭐⭐⭐ WHAT "FINAL SHAPE" ACTUALLY MEANS — READ THIS BEFORE PLANNING ANYTHING

**The instruction that produced this file was: *"finish as much of the workflow as possible to get
the twin dd-form into its final shape."* Taken naively that means "drive coverage up". THAT IS THE
WRONG TARGET, AND THIS PROJECT HAS NOW MEASURED WHY.**

## 2.1 THE OBJECTS PACKET'S CEILING IS AN UPPER BOUND CONDITIONAL ON *PORT*, AND IT HAS A MEASURED COUNTEREXAMPLE

`research/t9_2026-08-31/FINDINGS_T14_THE_OBJECTS_PACKET.md` gives the greedy build order:

| step | object | today | +rows | ceiling | status now |
|---|---|---|---|---|---|
| 1 | `ln_Leff_cyc` | SUBST | +8 | 39.0 % | ⛔ **REFUSED by ruling** §1.-254(3) |
| 2 | `pQ_level_nm` | SUBST | +7 | 40.8 % | ⭐ **BUILT by PQ1 — and delivered ZERO** |
| 3 | `pv_yh` | UNADJ | +6 | 42.4 % | ✅ landed (T16) |
| 4 | `dln_y_star_ag` | UNADJ | +5 | 43.8 % | ⛔ out of scope, Tier C §1.-186 |
| 5 | `pQ_level` | SUBST | +11 | 46.7 % | inherits the deflator SUBST |
| 6 | `e_level` | UNADJ | +10 | 49.3 % | ⭐ **THE KEYSTONE — see §2.3** |
| 7 | `pi_m` | UNADJ | +9 | 51.7 % | behind `e_level` |
| 8 | `pQ_level_nm_cyc` | SUBST | +6 | 53.3 % | ⭐ **NOW CONSTRUCTIBLE** |
| 9 | `p_M_ne_level` | UNADJ | +6 | 54.9 % | behind `e_level` |
| 10 | `p_M_e_level` | UNADJ | +7 | 56.8 % | behind `e_level` |
| 11 | `p_X_level` | UNADJ | +6 | 58.4 % | behind `e_level` |
| 12 | `dln_y_star_nm` | UNADJ | +4 | 59.4 % | ⛔ out of scope, Tier C §1.-186 |

⛔⛔ **STEP 2 IS THE MEASURED COUNTEREXAMPLE AND IT IS THE MOST IMPORTANT FACT IN THIS FILE.**
Stage PQ1 **built** `pQ_level_nm` — the object is endogenous and hosts the price PAC equation —
and **COVERAGE MOVED BY ZERO.** Why: coverage counts **PORT ONLY**, and the twin's VA deflator is
`dfd_ipd`, an **EXPENDITURE** deflator standing in for a **VALUE-ADDED** price under a
substitution §1.-245(7) ruled **PERMANENT**. A row whose input is a substitution **inherits that
verdict** (`coverage_map_pin.txt`, the `pQ_level_nm_cyc` row states the rule). ⇒ **steps 2, 5 and
8 — the whole deflator spine, +24 nominal rows — can never reach PORT**, and neither can anything
downstream of them.

⇒ **DO NOT PLAN AGAINST 53.3 % OR 59.4 %.** Subtract the refused (step 1), the out-of-scope
(steps 4, 12) and the permanently-substituted spine (steps 2, 5, 8) and the honest PORT ceiling is
far lower. ⚠ **DO NOT TRUST MY ARITHMETIC ON THAT EITHER** — the `+rows` are closure increments
and are not additive once you remove middle steps. **Re-derive it** (`make_coverage_inventory.py`,
then read the `blocker` column) and **write the number you get into the register.** That
re-derivation is itself a worthwhile deliverable.

## 2.2 SO THE TARGET IS FIDELITY, AND IT IS DEFINABLE

**FINAL SHAPE = every remaining disclosed defect is either CLOSED or RULED, and every frozen state
is either LIVE or RULED PERMANENT — with coverage reported as whatever it happens to be.**

That is achievable, unlike 100 %, and PQ1 is the template: it bought **zero** coverage and closed
**two walled PF failures plus a named OPEN pin defect**. **Judge a stage by what it closes, not by
the count.**

**The exit test for "final shape" — eight parts, all mechanically checkable:**
1. `PILOT GATE: ALL PASS` and all three BGP walls pass.
2. Guard sweep: every failure **adjudicated in its pin with a reason**; none silenced.
3. Check **F**: every frozen state is LIVE or carries an EXPECTED verdict naming its milestone.
4. Check **X**: zero OPEN, or each OPEN carries a ruling.
5. Check **Z**: every DEFECT row carries a written, **true** verdict (they are pinned OPEN by
   design — the test is that each description matches the live number, which Check Q enforces).
6. `pf_monetary_irf` / `pf_e2_e3` / `pf_gates_twin` tokens each either PASS or carry a named,
   attributed miss.
7. The RDP's twin sections quote live numbers (Check U green).
8. `research/open project issues.md` has an entry for every ruling this session made.

## 2.3 ⭐⭐⭐ AND THE FRONTIER HAS A SINGLE KEYSTONE — THIS IS THE STRUCTURAL FINDING

Read from `coverage_inventory.csv`'s `blocker` column, **not** inferred:

```
e_level  ──gates──▶ pcm_aud_level, p_fuel_aud_level, p_oil_aud_level   (all three: UPSTREAM:e_level)
                        │
                        ▼
              p_M_ne_star_level, p_M_e_star_level, p_X_star_level
                        │
                        ▼
                 pi_m_ne, pi_m_e, pi_x        (each ALSO needs piQ)
                        │
                        ▼
        p_M_ne_level, p_M_e_level, p_X_level ──▶ pi_m   (packet steps 7, 9, 10, 11 = +28 nominal)
```

⇒ **`e_level` gates the entire trade-price family.** And `e_level`'s own blockers are
`pQ_level_nm_cyc` — ⭐ **which PQ1 just made constructible** — and `pcm_aud_level`, which is
**mutual with it through one leg only: the PPP anchor** (`au_pac.mod:39` sets `PPPANCHOR = 1`).

⚠ `pi_m_ne` / `pi_m_e` / `pi_x` **also** read `piQ`, which is behind the substituted spine. The
twin's standing convention substitutes `100*diff(log(AU_PQ))` for `piQ` (see the `pi_ib` row in
`coverage_map_pin.txt`). **That is a SUBST, so these rows land PARTIAL at best — plan for
fidelity, not for PORT.**

---

# §3 THE LADDER — RUN IT IN THIS ORDER, EACH PHASE LANDS OR REVERTS ALONE

⭐ **PHASES A and D need no permission and no new data. PHASE B needs a RULING. PHASE C is the
payoff and is gated by B.** If you only get through A and D, that is a good session.

## PHASE A — THE THREE THINGS PQ1 UNBLOCKED. CERTAIN, CHEAP, DO THESE FIRST.

**A1. `pQ_level_nm_cyc` — the de-drifted VA-deflator companion.** Packet step 8.
`au_pac.mod:2220` = `pQ_level_nm_cyc(-1) + (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au)`. It needs
**only** `pQ_level_nm`, which now exists as `AU_PQ_NM`. Residual-free; its history must satisfy its
own law to 1e-12 before the model runs (the `T13-C1` / `E-C6` idiom). ⛔ It can only reach
**SUBST** — it inherits its input's verdict — **so do not price it in coverage.** Its value is
that it is **one of `e_level`'s two blockers**, which is why it comes first.

**A2. `pi_ib` and `pi_ih`'s DROPPED ECM LEGS.** `p_IB_star_level` (`au_pac.mod:2313`) is
`omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level`, and `p_IH_star_level` (`:2319`) is the same
shape. `coverage_map_pin.txt:556` records `AU_P_M_L` paying **half** that debt, the other half
being the VA deflator **the twin now has**. `b_ECM_pib = 0.07` — **not zero**, so this is a real
dropped leg, not a cosmetic one. ⚠ `prices.m`'s ITEM C paragraph was corrected at §1.-256 to say
this is now **NOT-YET-WRITTEN** rather than impossible — **do not re-read it as closed.**

**A3. HYGIENE — two stale pin lines, five minutes.** `check_frozen_states.py` reports
`AU_YHAT_NMK_GAP` and `AU_YHAT_DW_GAP` as **"NO LONGER FROZEN -- it went live; prune its pin
line"**. Prune them. A pin that outlives its claim is the §1.-166 decay the guards exist to catch.

## PHASE B — ⚖ `e_level`, THE KEYSTONE. IT NEEDS A RULING BEFORE IT NEEDS CODE.

`e_level` (`au_pac.mod:2627`) is the nominal FX **level** — a random-walk accumulator of the gap
change plus `s_bar` plus a PPP anchor. The twin carries `AU_S_GAP`, a **gap**, and no level.

`research/t16_2026-09-01/FINDINGS_T18_E_LEVEL_SCOPING.md` already scoped it and ruled that the
choice **"belongs to a data decision, not to an agent"**:
- **(i) PARTIAL, PPP leg dropped** — buildable today, and PARTIAL counts for *reachability*. ⛔ But
  it removes production's **only level anchor on a random-walk accumulator**, leaving the twin's
  nominal FX level with no long-run tie to relative prices. That is a **live-channel change**.
- **(ii) FULL port** — needs `pcm_aud_level`, which is mutual with `e_level` through the PPP leg.

⭐⭐ **WHAT CHANGED SINCE THAT RULING, AND WHY YOU SHOULD RE-PUT THE QUESTION:** T18 was written
when **both** of `e_level`'s blockers were open. **PHASE A1 closes one of them.** So the decision
the principal was asked to make is not the decision that now faces them. ⇒ **Do A1, re-derive
`e_level`'s blocker set from the regenerated inventory, and put the question again with the new
facts.** Do **not** build (i) unilaterally — T18's ruling stands until it is replaced.

## PHASE C — THE TRADE-PRICE BLOCK. THE PAYOFF, AND IT CLOSES THREE NAMED DEBTS.

Gated by PHASE B. Packet steps 7, 9, 10, 11 (+28 nominal, **expect far less as PORT**).

⭐ **WHY IT IS WORTH IT EVEN AT ZERO COVERAGE — it closes three things by name:**
1. **Check F's `AU_PI_M`**, the twin's remaining frozen belief state.
2. **The `eps_pibar_au/policy_rate` regression** PQ1 opened — its named cause is exactly this.
3. **PQ1's dropped `b_ECM_pc` leg**, which needs `p_M_ne_level` and nothing else.

⭐ **THE DATA EXISTS — VERIFIED, NOT ASSUMED.** `data/abs_6457_mpi_fuels.csv` is
`ABS:ITPI_IMP` (the International Trade Price Index, imports — the **energy** leg);
`data/abs_6457_epi_ores_coal.csv` is the export side; `data/prepare_trade_price_data.m` already
builds `pi_m_obs` / `pi_x_obs` into `data/trade_price_data.mat`. Production's split weights are
compiled and readable: **`w_m_ne = 0.95`, `w_m_e = 0.05`**. ⇒ `pi_m = w_m_ne*pi_m_ne +
w_m_e*pi_m_e` is constructible with the energy leg measured and the non-energy leg as the
complement. ⚠ **Check the ABS series' vintage and units before you build** — `load_abs_csv_col` is
DAY-first, and a Trend-vs-SA mismatch has masqueraded as a constrained estimate here before.

## PHASE D — STANDING WORK, ANY TIME, NO PERMISSION NEEDED

- **D1. Check X's `S4:beta_ct`.** §1.-255(5): what is settled is *why the 2026-08-29 probe
  exploded*, **not** whether the leg can be carried. Its other named substitute — the estimated
  dd-trend `AU_HH_OCOR_L` standing in for de-drifted `ln_QN_cyc` — is **untouched**. Scope that.
  ⛔ **`beta_ct` stays at ZERO and Check X stays OPEN until the substitute is measured.**
- **D2. The 28 Check Z DEFECTs.** Each carries a written verdict. Check Q keeps the *numbers*
  fresh; nothing keeps the *reasoning* true. Re-read a handful against the live legs and correct
  any whose story no longer holds. §1.-245 found **9 of 20** describing a leg the model no longer
  had, two **denying the defect they now carry**.
- **D3. Re-derive the honest coverage ceiling** (§2.1) and put the number in the register.

---

# §4 PROTOCOL — THE MECHANICS THAT COST PQ1 THREE BATTERIES

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

⚠⚠ **A `.done` FILE IS NOT PROOF THIS RUN PRODUCED IT.** PQ1 read a stale token from a previous
aborted pass and briefly believed the baseline did not solve. **`stat` the token against `date`
before you read it.** The file's own header says so and I read past it.

⚠ **`pgrep -f "run_step.sh <TAG>"` MATCHES YOUR OWN MONITOR SHELL.** A wait-loop written that way
either never exits or reports RUNNING forever. Poll the `.done` **mtime** instead.

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.** A full `run_step.sh` is
**~50 minutes**; budget for three, because the first two usually find your own mistakes.

⭐ **BEFORE SPENDING A BATTERY, COMPILE-CHECK THE BLOCK.** Two minutes:
```
cd dd_twin/blocks && matlab -batch "addpath('<dynare>/matlab'); dynare('prices','nopreprocessoroutput','notime')"
cd dd_twin/model  && matlab -batch "addpath('<dynare>/matlab'); dynare_config; build_joint; build_joint_mce()"
```
⚠ `build_joint_mce` needs `dynare_config` first or it dies on an undefined `rows`.
**The block compiling is NOT proof the joint model will build** — see trap §7.2.

⚠ **Trap 63:** `dd_twin/data/dbase_updated.mat` can be TRUNCATED by a single-block check and is
**gitignored**, so `git status` stays clean. **After ANY single-block check, run a full `run_pilot`.**

**Preserve at every landed commit:** PILOT ALL PASS · the three BGP walls · the guard sweep with
every failure adjudicated · `Z`'s set not growing unadjudicated · `X` justified.
⚠ **TOTALGAP/INSIDE is 100/11, not 99/12.** PQ1 moved it backwards deliberately and made the case
in `equivalence_pin.txt`. **Hold the NEW numbers; do not quietly re-pin again** — a monotone
ratchet moved backwards twice without a written case is how a ratchet stops meaning anything.

**Every new document** opens with `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update the evidence
pack **by ADDENDUM not by edit** (§1.-256 set that precedent — a dated evidence record must not be
rewritten to match a later state), update MEMORY, commit, push.
⭐ **Leave the next session a file whose §1 is true.**

---

# §5 HOW TO RUN A STAGE — THE PREREG DISCIPLINE

⭐ **PREREG FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md` with a `model-sha1`
stamp, **predictions with bands in the units the instrument reports**, explicit **kill clauses**,
and **at least one control that can be SEEN TO FAIL**.

⚠⚠ **AND CHECK YOUR CONTROL CAN ACTUALLY SEE THE THING IT TESTS.** PQ1's CONTROL A justified a
design choice by predicting a wall would break — on an instrument
(`bgp_coherence_probe.m:83`) that runs `res_carry='none'` and **never reads the quantity being
controlled**. Reading the code refuted it in a minute. **Trace your control's instrument to the
line that computes its verdict before you write the prediction down.**

**Snapshot `dd_twin/parity/equivalence_legs.csv` before any edit** and `diff_legs.py` against it.
⛔ **Expect guards to fire. Each is right to.** In PQ1, Checks **B, V, T and D each caught a real
defect in the stage's own work**. Adjudicate in the pin **with a reason**; never silence one.

⛔ **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder CONTINUES.**
The one case that ends the session: **the revert does not restore the green state.**

**Commit discipline:** commit + push **per LANDED stage, on the green state, with the register
entry in the same commit.** Subagents leave the tree dirty and report.

---

# §6 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence + sweep (~50 min)
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone (~15 min)
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dd_twin/aux/make_coverage_inventory.py            # regenerate; then read the blocker column
python3 dd_twin/aux/check_pin_freshness.py --selftest     # Check Q's five controls
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`.
⚠ **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66) — **the exit code is not the verdict;
the report token is.**

---

# §7 TRAPS THAT WILL BITE — `research/TRAPS_dd_twin.md` 1-66, PLUS THESE

**§7.1 ⭐⭐⭐ MOVING AN OBJECT SILENTLY INVALIDATES EVERY INSTRUMENT THAT NAMES IT, AND MOST DO NOT
CRASH.** PQ1 moved one PAC host and found **three**: `build_joint_mce.m:140` **aborted loudly**;
`check_belief_fidelity.py:104` **returned a BELIEVABLE "88.55 % → 0.00 %"** because its
`diff(log(<host>))` parse still matched a *different* equation; `tot_parking`'s WALL T6 **passed
while measuring the wrong deflator**. ⛔ **A guard that resolves to the wrong object and returns a
plausible number is worse than one that crashes.** ⇒ **after moving any object, grep every guard,
wall and probe for the OLD name.**

**§7.2 ⭐⭐⭐ THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
`diff`/`log` OF ONE.** `aggregate.m:348`'s `getendovar` splits the LHS on
`{'diff','log','(',')','+','-','*','/'}` and demands exactly one token, so `100*diff(log(X))`
yields `{'100','X'}` and the joint model comes out one equation short of its endogenous list.
**The block compiles and cherrypicks cleanly first** — the failure is at `build_joint`. Put the
scale factors on the RHS with visible per-term `/100` bridges.

**§7.3 ⭐⭐ RETIRE A RENAMED NAME, DO NOT RECYCLE IT.** When PQ1 moved the host, `res_AU_PQ` became
`res_AU_PQ_NM`; giving the *new* CPI equation the freed name would have left `twin_baseline`'s
carry set, `tot_parking`'s ledger, two probe mirrors and three delete lists **silently pointing at
a different object**. Retiring makes a missed site fail loudly. ⚠ And **fix the FAMILY in one
edit** — `run_step.sh`, `run_guard_sweep.sh`, `run_block_check.sh` are a family, and so are the
four copies of the `hosts` residual list.

**§7.4 ⭐⭐ A HISTORY STATISTIC DOES NOT BOUND AN IRF.** Confirmed twice. PQ1's re-pointed wage
anchor trended **+13.87 pp** across the sample against +2.94 pp — 4.7× worse, on a LEVEL leg,
verbatim the §1.-188 refusal criterion — and moved the battery by **~3e-5**. **Measure; do not
refuse on the sample statistic.**

**§7.5 ⭐⭐ SOME "ONE RUN" QUESTIONS ARE ARITHMETIC.** PQ1's steady state (weights sum to exactly 1;
`AU_PI_M`'s mean is `pi_ss_au` by construction), its residual mean (+0.0232 predicted, +0.024272
measured) and the refutation of its own control were **all settled without a solve.** Ask whether
the measurement needs a battery before you spend one.

**§7.6 ⚠ CHECK NEW NAMES AGAINST EACH OTHER, NOT ONLY AGAINST WHAT EXISTS.** Check D caught
`au_pc_w_nm` inside `au_pc_w_nmk` — **both introduced in the same edit**, after I had tested all
five candidates against the 688 parameters that already existed. A backward-only collision test is
half a test.

**§7.7 ⚠ MECHANICAL ORDERING.** A `set_param_value` loop must run **after** `dynare()`; a
report-writing block must sit **inside** its `fopen`/`fclose` window; a `.mod` placeholder must sit
**inside** the guard's own tolerance (Check D fired on `0.66` against a compiled `0.6609` at
1.362e-03 vs a 1e-03 threshold). Each of these cost a 50-minute battery.

**§7.8 ⚠ THE OLD ONES THAT STILL BITE.** **56** build regexes by concatenation, never `sprintf` —
and a Python heredoc halves backslashes, so write MATLAB through a *quoted shell* heredoc.
**35/41** a block compiles against its OWN `.mod`. **40** two unit classes (percent vs fraction),
every bridge **visible**. **54/55** freeze from ONE battery set. **58** a guard that refuses your
port **is the finding**.

---

# §8 NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⛔ **`dynare/` IS READ-ONLY.** ⛔ **Closed items stay closed** (register §5): `theta_cost=0`,
`lambda_hyst=0`, `kappa_nfa=0`, `theta_dem` LOCKED, `alpha_c_r=0` **load-bearing**, the imposed +1
PV restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion.
⛔ **`ln_Leff_cyc` IS REFUSED** (§1.-254(3)) — building it would put two disagreeing labour
aggregates in one model. **The refusal is the deliverable.**
⛔ **NEVER TUNE INTO A COMPARATOR BAND.** Comparators oblige you to **re-verify and disclose**;
gate **walls** block. **Test: does a gate script compute a pass/fail flag from it?** If it is only
*printed beside* a number, it is a comparator.
⛔ **Never impose a stylised fact against a significant estimate** — and never the reverse.

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence it. ⚠ And **read it sceptically** — a probe once printed *"the spiral
healed silently"* while its own numbers said the opposite.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of PQ1 are a **refuted prediction** (the driver's own "+24 rows"), a **refuted control**
(CONTROL A) and three self-inflicted build failures — all left in the source.

⭐⭐ **RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT**, and **reason over ALL the legs you measured,
not the one that suggested the hypothesis.** PQ1 closed two walled PF failures *and* opened a real
sign regression. Both are in §1.-256.

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.** A switch has nothing to
revert; a cold clone has nothing to revert *at all*.

**The one thing that would waste the next session:** planning against the objects packet's 53.3 % /
59.4 % ceiling as if it were reachable. **Read §2.1 first.**
