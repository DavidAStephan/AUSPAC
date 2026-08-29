# ⛔⛔ NEXT SESSION — **AUDIT THE 28 UNARGUED `PORT` CLAIMS, THEN BREAK THE `nmk` CYCLE.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 296 (aux 64) | orig_endo 232 | exo 105 | param 650`, `mod_sha1 81c2819b66fc` | repo-head: 6d8b112b, tree CLEAN | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THIS FILE REPLACES ITS OWN PREVIOUS VERSION** (the STAGE-7 driver, `e4cc5365`..`662c0e94`).
Read that only via `git log` for history. Live workflows: `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`,
`WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 — **with §2's corrections below, which refute the
STAGE-8b framing in the first of them.**

⛔ **READ §5 BEFORE RUNNING ANYTHING** and **§2 BEFORE SCOPING ANYTHING.** Every rule and trap below
was paid for with an aborted block, a wasted battery or a false conclusion.

---

## §0 ⭐ THE TREE IS CLEAN AND EVERYTHING IS PUSHED

Three commits landed 2026-08-29, `e4cc5365` → **`6d8b112b`**, tree **clean**, pushed to `origin/main`:

| commit | contents |
|---|---|
| `e5a18608` | six sealed steps — G2, 8a, I, J, K, **L1** (132 files) |
| `662c0e94` | **L2** — `dln_k` measured, `dln_c` named |
| `6d8b112b` | **L3 / L4a / STAGE 8b tranche 1** — closure closed, a false `PORT` corrected, 8b scoped |

⭑ **Commit at every landable step; the human pushes.** The backlog habit that produced a
132-file commit is broken — keep it broken.

---

## §0.5 ⚖ THE GATES — **EVERY ONE HAS A PRE-AUTHORISED DEFAULT. DO NOT STOP FOR ANY OF THEM.**

| # | question | ⭑ **TAKE THIS AND KEEP GOING** |
|---|---|---|
| **G10** ⚖ | `COVERAGE = 100 %` is unreachable as written | ⭑ **Report the five classes separately, as now** (PORT, SUBST, PARTIAL, DDFORM, MINT). |
| **G12** ⚖ | Tier C of the non-market block | ⭑ **STAYS OUT.** Land Tier A/B and score on the two `eps_g` legs. |
| **G19** ⚖ | Do the ratchets BIND or DISCLOSE? | ⭑ **DISCLOSE — and MOOT for its original cause.** `TOTALGAP` and `INSIDE` have sat at pin for **eight** consecutive steps. |
| **G20** ⚖ | `tau_GST_gap`'s unit class | ⭑ **ALREADY PORTED AND DISCLOSED** (STEP D). Nothing owed. |
| **G23** ⚖ | The one-lag seam in the live consumption target | ⭑ **DO NOT FIX INSIDE A PORT STEP.** Unchanged. |
| **G24** ⚖ | Can `beta_ct` be re-tried? | ⭑ **NO — still OPEN, still refused.** Re-try only when the `pv_yh` chain replaces the twin's 7-state reduced form. **STEP L3 sharpened why** (§2.3). |
| **G26** ⚖ | Re-define the NAIRU shock on `res_AU_USTAR`? | ⭑ **NOT IN A PORT STEP — RAISE IT.** §6.3. Changes what the twin is scored on for 13 legs. |
| **G27** ⚖ **NEW** | The `AU_DLN_KAGG` / `AU_KB_NM` choice | ⭑ **DECIDE IT WHEN `dln_k_nm` LANDS, NOT BEFORE** — and **never leave both live**. §3.3. |

⭐ **ANSWERED, DO NOT RE-OPEN:** **G21** (withdrawn), **G22**, **G25**, and **the one-hop closure**
(§2.1 — it is *closed*, not merely advanced).

---

## §1 STATE — **verify every line. Every driver in this series has had one stale by the time it was read.**

| | value | how to re-verify |
|---|---|---|
| repo head | **`6d8b112b`, tree CLEAN** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 296 (aux 64) | orig_endo 232 | exo 105 | param 650`, `mod_sha1 81c2819b66fc` | `build_joint` count line |
| Check C | **COVERAGE 112/377 = 29.7 %**; SUBST 24, PARTIAL 57, DDFORM 13, **MINT 11 + MINT-PARTIAL 1**, **UNADJUDICATED 159** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`); **F3: 231 block laws, 0 leaked** | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **99 (AT pin)**, `INSIDE` **12 (AT pin)**, DEFECT **33**, UNPORTED **66** | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **2 OPEN** (`S4:hpac_structural`; `S4:beta_ct` by design); `Z`(36)/`U`/`W` **FAIL** | the sweep in §5 |
| production guards | **E/G/I/J/M/N/P**, appendix B and 4.8 **PASS** | untouched; re-run only if you touch `dynare/` |
| one-hop closure | ⭐ **CLOSED** — 33 rows, 8 USEFUL, and **all 8 are §7's traps or already-adjudicated** | the code in §3.4 |
| STAGE 8b | **39 unadjudicated · 25 reachable in 6 waves · 14 blocked, 11 of them on ONE cycle** | the code in §3.3 |

⭐ **`documentation/rdp/sections/S02_overview.tex` IS CURRENT, FOR THE SEVENTH CONSECUTIVE STEP.**
Before the streak the gate caught five consecutive stale vintages. **Every step that changes a
variable, shock or parameter count fixes that sentence in the same commit.**
⚠ **Do not predict `aux`.** Twice now the only wrong number in a pre-registration was a guess at a
preprocessor outcome. State it as unknown; it costs nothing.

---

## §2 ⛔⛔ MEASURED CORRECTIONS — **read before re-scoping anything**

### 2.1 ⭐ THE ONE-HOP CLOSURE IS **CLOSED**. DO NOT RE-DERIVE IT.

Re-measured after STEP L3: **33 rows, 8 USEFUL** — and every one of the 8 is either a §7 trap or
already adjudicated. **There is no cheap portable row left in it.** The last two,
`pQ_level_nm_cyc` and `ln_QN_cyc`, were **REFUSED on impossibility, not preference**: the first
needs a **VA deflator the twin's panel does not contain**, the second the **five-way VA potential**
the twin does not carry. Building either would breach §8's *"no object substituted for a missing
one"*, and neither would have had a consumer.

### 2.2 ⭐⭐⭐ A `PORT` CLAIM IN THE PIN WAS **FALSE**, AND **28 MORE HAVE THE SAME SHAPE**

`ln_lambdaN | AU_PROD_TR | PORT` carried a note reading, in full, **`labour-augmenting productivity
trend`**. Tested against the pin's own definition of `PORT` — *the twin carries THE SAME OBJECT with
production's coefficients* — it failed on **every clause**:

- production's is `rho_lambdaN*ln_lambdaN(-1) + (1-rho_lambdaN)*ln_lambdaN_LR`, an **AR(0.95) toward
  a random walk on two shocks**; the twin's `AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L` is an **ex-post
  identity with no parameter and no shock**;
- **`rho_lambdaN` has ZERO occurrences in `consumption_joint.mod`**;
- production's enters the **CES** as labour augmentation; **the twin's CES has no labour-augmenting
  term at all**, and `AU_PROD_TR` feeds the **wage and price** block.

⇒ downgraded to `SUBST`. ⛔ **COVERAGE is the programme's headline number and it was overstated by
a claim nobody had ever argued.** **28 other `PORT` rows carry a note under 80 characters** (§3.1).

### 2.3 ⭐⭐ WHERE `ln_QN_cyc`'s COUNTERPART ACTUALLY LIVES — MEASURED

Production uses `ln_QN_cyc` in **exactly one place**, `c_hat`'s income term. **The twin carries that
whole composite** as `AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*AU_QNM_CYC) - w_nm_g*AU_G`,
term for term at production's own values — **`phi_fo_w_qn_m = 0.0826 = phi_fo*w_qn_m = 0.7 × 0.118`
exactly**, `w_nm_g = 0.577098` exactly. The twin writes it in **levels** where production **de-drifts**.
⇒ **the concept is present; the de-drifted scalar is not**, and that is one of the two named reasons
`beta_ct` was refused. It is a sharper statement of G24 than the register carried.

### 2.4 ⭐⭐⭐ **STAGE 8b IS MOSTLY NOT A PORTING JOB** — this refutes the workflow's own framing

`M6_STAGES_6_TO_8.md` §3.2 scopes 8b as *"~40 rows, 3–5 batteries"*, as though it were a port.
**Measured: of wave 0's THIRTEEN rows only FIVE were ports.** The other eight need **sector VA
objects the twin does not have** — the pin's own `dln_y_star` note says it: *"a two-way
mining/non-mining split and NO non-market, agriculture or dwellings-VA objects."*
⇒ agriculture VA, non-market VA, dwellings VA and **sector wage inflation** (`pi_w_m`, `pi_w_nmk`)
are **model-building and data questions, not ports.** Scope them that way or the stage will look
like failure when it is actually out of scope.

### 2.5 ⚠ TWO LATENT PROBLEMS RECORDED AND NOT FIXED

1. **`yhat_dom → AU_YHAT_DOM PORT` may be overstated.** Production's `yhat_dom` reads
   `w_c*(dln_c - g_c)` — the **full** `dln_c`, **including** the rent leg
   `chi_csup*s_crent*(yhat_dw_gap - yhat_dw_gap(-1))` with **`chi_csup = 1`, `s_crent = 0.217552`,
   neither zero** — while the twin's `AU_YHAT_DOM` reads the **rent-free** growth. ⛔ Not re-pinned:
   re-classifying on an inference is trap 32's shape. **Read `AU_YHAT_DOM`'s other legs first.**
   ⭐ `AU_Q_NM_DEM_L`'s `PORT` is **not** in question — `supply.mod:684` carries production's
   `iad`-form rent term.
2. **The mining companion carries a leg production's does not.** `mining.mod` has ONE `AU_DPCOM`
   that is **both** the live law **and** an `eqtags` member of `esat_mining`. Check B reads `ib_m`
   100 % **only because a NON-MEMBER regressor contributes nothing to the mint.** ⛔ **The day
   `AU_YHAT_US` becomes a member, the twin's mint silently gains a leg production lacks.**

---

## §3 THE WORK

### 3.0 ⛔⛔⛔ THE PRE-FLIGHT — six items, each paid for

1. **READ THE COEFFICIENT, NOT THE TEXT.** `python3 dynare/aux/model_facts.py <param>` for every
   coefficient in the row. **Six measured cases, both directions** (§4).
2. **COUNT READERS *NOW*.** A sink is a property of a graph and **a port changes the graph** —
   re-measure after every step that adds a reader (trap 31).
3. **CHECK SUBSTRING SHADOWING IN BOTH DIRECTIONS** against `twin_model_object.json` **before typing
   a name.** ⚠ Variable containment in the *harmless* direction is fine (`AU_U_GAP` ⊃ `AU_U`); the
   direction that bites is a **short new name contained in existing ones** — `AU_DLN_K` was rejected
   as a substring of `AU_DLN_KM` **and its fifteen lag states**.
4. **PER-LEG SWITCH FROM THE START** if the step wires more than one leg into one equation.
5. ⭐ **IF THE EQUATION IS A PAC HOST, EVERY NEW TERM MUST BE `param*var`** (rule 12). **Check
   whether it IS one** — exports and the price block are *plain* ECMs in both files, and that is
   what made `x_gap`'s substitution legal.
6. ⭐ **ADD THE NAME TO THE BLOCK'S `cherrypick(...)` LIST IN THE SAME EDIT AS THE EQUATION** (rule
   27). Check F's F3 is the backstop, not the method.

### 3.1 ⭐⭐⭐ STEP 1 — **AUDIT THE 28 UNARGUED `PORT` CLAIMS. MATLAB-FREE, NO BATTERY, HIGHEST VALUE IN THE PROGRAMME.**

`ln_lambdaN` was a `PORT` claim with a 30-character note and it was **false** (§2.2). **28 further
`PORT` rows carry a note under 80 characters.** Reproduce the list:

```python
import collections
rows=[]
for l in open('dd_twin/aux/coverage_map_pin.txt'):
    if '|' not in l or l.startswith('#'): continue
    p=[x.strip() for x in l.split('|')]
    if len(p)>=4 and p[2] in ('PORT','SUBST','PARTIAL','DDFORM','MINT','MINT-PARTIAL'): rows.append(p)
short=[r for r in rows if len(r[3])<80]
print(len(rows),'pin rows;',len(short),'with a note under 80 chars')
print(dict(collections.Counter(r[2] for r in short)))
for r in sorted(short,key=lambda x:len(x[3])):
    if r[2]=='PORT': print(f"  {r[0]:<26} {r[3]}")
```

**For each, apply the pin's own definition and answer three questions from the EQUATIONS:**
1. Does the twin carry **the same object**, or a differently-constructed one?
2. Does the twin carry **production's coefficients** — and does the production parameter even
   **exist** in `consumption_joint.mod`? (`rho_lambdaN` occurring **zero** times settled `ln_lambdaN`.)
3. Are the two read **in the same place for the same purpose**?

⭐ **START WITH `ln_K | AU_K | PORT | aggregate capital accumulator`. It is already known to be
doubtful:** production's `ln_K` is **reporting-only with ZERO readers** across all 377 equations and
is business capital at `delta_k`; the twin's `AU_K = AU_KB + AU_KH` is **two-stock, includes
dwellings at `delta_h`, and feeds the CES**. Production's CES reads `ln_K_nm`, whose twin counterpart
is `AU_KB_NM`. **Expect a downgrade.**

⛔ **A DOWNGRADE IS A RESULT, NOT A FAILURE.** Report each one as prominently as a gain, and expect
COVERAGE to **fall**. A coverage number nobody has argued is worth less than a smaller one that is
true. ⚠ `check_coverage.py`'s S3 ratchet is `COVERAGE >= 26`, so downgrades will not trip it — **do
not re-pin it in either direction** (G7).

### 3.2 STEP 2 — **BREAK THE `nmk` CYCLE.** It gates 11 of STAGE 8b's 14 blocked rows.

```
dln_Q_nmk_dem :3182  ->  ln_Q_nmk_dem :3184  ->  yhat_nmk_dem :3186  ->  (back to ln_Q_nmk)
```

⛔ **PORT IT AS A BLOCK, NOT ROW BY ROW — a macro model is not a DAG** (CLAUDE.md; 303 production
equations sit in one simultaneous block). Landing it unblocks `ln_Q_nmk`, `dln_Q_nmk`, `ln_N_nmk`,
`ln_Q`, `ln_Q_E`, `yhat_E`, `sd_gap`, `ln_Q_nonfarm`, `dln_prod_nf` — **the whole tail of 8b**.

⭐⭐⭐ **`ln_N_nmk` IS STILL THE BEST-EVIDENCED ROW IN THE REMAINING PROGRAMME** (§1.-192).
Production's `ln_n_level` is a four-sector composite whose non-market leg carries
`share_n_nmk = 0.31` — the sector government spending drives. The twin's aggregate employment host
has no non-market leg, and **that is the measured reason a spending increase RAISES unemployment in
the twin** (`eps_g/unemployment_*`: certified **−0.385**, twin **+0.142**). ⛔ **G12 holds — expect
Tier C `BLOCKED`**; land Tier A/B and **score it on those two legs**.

### 3.3 STAGE 8b's REMAINING SHAPE — re-measure, do not trust this table

```python
import csv
rows=list(csv.DictReader(open('dd_twin/aux/coverage_inventory.csv')))
by={r['eq_name']:r for r in rows}; names=set(by)
done={n for n,r in by.items() if r['relation'] in ('PORT','PARTIAL','SUBST','DDFORM')}
rng=[(2411,2493),(2497,2501),(2506,2520),(2525,2546),(2552,2552),(3142,3148),(3183,3189),(3124,3136),(2446,2452)]
tgt={r['eq_name'] for r in rows if r['relation']=='UNADJUDICATED' and any(a<=int(r['line'])<=b for a,b in rng)}
wave={}; rem=set(tgt); w=0
while True:
    cur=[n for n in rem if all((x not in names) or (x in done) or (x in wave) for x in by[n]['reads'].split())]
    if not cur: break
    for n in cur: wave[n]=w
    rem-=set(cur); w+=1
print(f"{len(tgt)} unadjudicated | {len(wave)} reachable in {w} waves | {len(rem)} blocked")
```

Measured 2026-08-30: **39 unadjudicated, 25 reachable in 6 waves, 14 blocked.**

| wave | rows |
|---|---|
| **W0** (10) | `dln_y_star_m` `dln_k_nm` `dln_y_star_dw` `pi_w_m` `pi_w_nmk` `ln_pot_trend` `ln_nmk_resid` `dln_y_star_ag` `sup_rec_E` `yhat_div` |
| W1 (6) | `ln_QN_m` `ln_QN_m_cyc` `ln_K_nm` `ln_QN_nmk` `ln_QN_ag` `ln_QN_dw` |
| W2–W5 (11) | `ln_Q_m` `ln_Q_ag` `ln_Q_dw` `ln_QN_recon` · `dln_Q_m` `dln_Q_ag` · `ln_N_m` `ln_N_ag` · `ln_N_nonfarm` |

⛔ **`dln_k_nm` IS WHERE STEP L2's NAMED HAZARD LANDS (G27).** Production reaches non-mining capital
by **subtracting** mining from an aggregate; **the twin already has it DIRECTLY and exactly as
`AU_KB_NM`**, which feeds the sector CES. STEP L2 ported production's aggregate recursion as
`AU_DLN_KAGG` **unwired**, and **measured that the two forms are NOT equivalent**: corr **+0.6904**,
`mean|diff| = 0.472 %/q` against an sd of 0.36–0.41, **means differ in sign**, because production
**fixes** `I/K` at `0.020900` while the twin's runs **0.012527–0.029594**. ⇒ **Choose one. Never
leave both live.**

⛔ **`ln_pot_trend` STAYS DEFERRED UNTIL ITS READERS EXIST.** Its blocker is a **unit class**
(production's `g_y` is %/q, the twin's log-levels are plain logs) and **its only readers are
`ln_QN_m`/`ln_QN_nmk`/`ln_QN_dw`** — so there is nothing to check a 100× choice against until W1
lands. **Land W1's potentials first, then `ln_pot_trend`.**

⛔ **`dln_wdr` / `ln_wdr` stay UNADJUDICATED** on §1.-190's standing refusal. Not re-opened.

### 3.4 THE CLOSURE CODE — for re-measuring only, not for finding work (§2.1)

```python
import csv, re
src = open('dynare/au_pac.mod').read().split('\n')
eqs = {}; i = 0
while i < len(src):
    m = re.search(r"\[[^\]]*?\bname='([^']+)'", src[i].split('//')[0])
    if m:
        nm = m.group(1); body = []; j = i + 1
        while j < len(src):
            code = src[j].split('//')[0]
            if code.strip(): body.append(code)
            if ';' in code: break
            j += 1
        eqs[nm] = '\n'.join(body); i = j
    i += 1
rows = list(csv.DictReader(open('dd_twin/aux/coverage_inventory.csv')))
byname = {r['eq_name']: r for r in rows}
twin = set()
for raw in open('dd_twin/model/consumption_joint.mod'):
    for m in re.finditer(r"\[[^\]]*?\bname='([^']+)'", raw.split('//')[0]): twin.add(m.group(1))
names = {r['eq_name'] for r in rows}
done  = {r['eq_name'] for r in rows if r['relation'] in ('PORT','PARTIAL','SUBST','DDFORM')}
for r in rows:
    if r['relation'] != 'UNADJUDICATED': continue
    if [x for x in r['reads'].split() if x in names and x not in done]: continue
    rd = [n for n, b in eqs.items() if n != r['eq_name'] and re.search(r'\b'+re.escape(r['eq_name'])+r'\b', b)]
    lr = sorted({byname[n]['twin_eq'] for n in rd if byname.get(n) and byname[n]['twin_eq'] in twin})
    print(('USEFUL ' if lr else 'INERT  '), r['line'], r['eq_name'], lr)
```
⚠ **`done` must NOT include `MINT`** — a MINT row lives in the *belief* namespace and is not
available as a *live* read. Including it manufactures false portability.
⚠ **"USEFUL" means a live twin consumer EXISTS, not that the port includes the wiring.**

### 3.5 AFTER 8b

| # | step | note |
|---|---|---|
| **3** | **STAGE 8c** — nominal shares + tilt satellites (~24) | G13: mostly reporting-only; still name the twin equation and pass S2 |
| **4** | **STAGE 8d** — documentation and guard debt (**U, W, X**) | ⛔ **ONE JOB, not three** (§6.2) |
| **5** | **STAGE 8e** — the sweep, then the M7 driver | |
| **6** | **STAGE 6** — trade (36 rows, 2 portable) | |

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASS — READ BEFORE SCOPING

> **`coverage_inventory.csv`'s `blocker` column is parsed from equation TEXT and does not read
> coefficient VALUES. It fails in BOTH directions.**

| # | case | text says | the VALUE says |
|---|---|---|---|
| 1 | `i_lh` | blocked by `i_10y` | `omega_lh = 1` ⇒ the leg is ×0 |
| 2 | `ph_eq` | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` |
| 3 | STEP E's P1 | `b_N`/`w_N`/`yf_N` read `i_N` ⇒ PARTIAL | `w_N_ss = 0` ⇒ PORT |
| 4 | driver §3.3 | `nfa_gdp` blocks `wealth_gap` | `kappa_nfa = 0` |
| 5 | `dln_ib_star_bar` | reads `yhat_au` | `lambda_hyst = 0` |
| 6 | `dln_ih_star_bar` | 3 legs blocked | `lambda_hyst = 0` kills 2 |

> **`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**
⭑ **Trap 11's boundary:** write a structural zero **OUT** when both objects exist; **DROP** it only
when one cannot — and a dropped leg makes the row `PARTIAL`.

⭐⭐ **FIVE ABSENCE CLAIMS HAVE NOW BEEN DISSOLVED BY READING THE EQUATION** — `b_yhat_nmk_gap`,
`q_market_exag`, the government-investment "hard blocker", `cn_gap`, and **`tau_CIT_gap`, which was
not merely portable but ALREADY LIVE** in `fiscal.mod` since STEP E at production's exact
`0.94`/`0.05`. ⇒ **Before scoping any blocker, grep the twin for the object as well as reading
production's equation.**

⭐ **AND THE INVERSE IS ALSO AN ERROR CLASS: a NON-ZERO coefficient can prove a leg MISSING.**
`dln_c` lands `PARTIAL` because `chi_csup = 1` and `s_crent = 0.217552` are **live**, and
`consumption.m`'s control asserts they are non-zero — so the verdict is derived from values, and if
production ever zeroes them the control fires instead of the row sitting at a stale `PARTIAL`.

---

## §5 ⛔ HOW TO RUN

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~21 min
matlab -batch "run('dd_twin/run_pilot.m')"     # PILOT ONLY, ~3 min — the PROBE tool (rule 20)
python3 dd_twin/aux/check_frozen_states.py --negative     # NOTE: --negative, not --neg
python3 dd_twin/aux/diff_legs.py <before.csv>             # LEG VERDICTS, never totals
```
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED.** Poll for `dd_twin/<TAG>.done` — the token, not the exit code.
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `parity/equivalence_legs.csv` first; check the after-image's mtime beats the run's **start time**.
3. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** Evidence only if **newer than `<TAG>_pilot.log`**.
4. ⛔⛔⛔ **FRESH TAG PER LAUNCH — AND CHECK IT IS FRESH.** `ls dd_twin/<TAG>*` first. Tags `S7L1`, `S7L2`, `S7L3` were silently re-used across sessions.
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. ⭐ `consumption` is the exception — it loads the COLD `dbase.mat`.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps, adjudication and pin edits are MATLAB-free and belong **off** the critical path. ⛔⛔ **BUT THIS DOES NOT LICENSE `.m` OR `.mod` EDITS DURING A RUN: a block file is an INPUT to a running battery, not an artefact of it** (rule 31).
7. ⭑ **Judge by report tokens, not exit codes — and DIFF THE WHOLE TOKEN BLOCK against the previous run's `.done`.** ⭐ That diff has isolated the entire IRF cost of **eight** consecutive steps to **one line each**.
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every landing and record both.** Two token blocks differing only in the tag is the **seal** — ⚠ **and verify the second run's artefact mtimes and abort counts, or the seal is indistinguishable from an echo** (trap 33).
10. ⭑ **A stage with no model change needs no battery — say so rather than running one for form.** ⭐ Two of STEP L3/L4a's three pieces were pin-only and correctly got none.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`.** Build histories **ABOVE every `dyn_ols` call** in that file.
12. ⛔⛔ **WRITE A DIFFERENCE AS TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER — A PAC-HOST GRAMMAR CONSTRAINT, NOT A `dyn_ols` ONE.** `p1*p2*A`, `p*A/100` and `p*(A−B)` are all rejected. ⭐ **Check whether the equation IS a PAC host** — exports and the price ECM are not.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.** Verify a launch by its **artefact**.
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SIX CASES, BOTH DIRECTIONS.** §4.
15. ⛔⛔ **THE PORTABILITY CLOSURE NEEDS THREE CORRECTIONS:** collapse SCCs; measure twin availability for **NON-SHOCK** exogenous names only; **normalise underscores**. §3.4 has the code.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads every report with `tail -1`.
17. ⛔⛔⛔ **A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.**
18. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY.** The two files are **TWO ENCODINGS OF ONE EQUATION SET.**
19. ⛔⛔⛔ **RULE 2's REAL FAILURE MODE IS A PROBE THAT ABORTS *AFTER* THE BLOCK HAS WRITTEN ITS ARTEFACTS.** Compute a control's quantities **outside** any switch that can disable it.
20. ⛔⛔⛔ **USE `run_pilot` ALONE (~3 min) AS THE DIAGNOSTIC; THE BATTERY IS NOT ONE.** It has caught a cold-dbase death, a removed live parameter and a preprocessor refusal, each before a 21-minute run.
21. ⛔⛔⛔ **THE ABORT COUNTER IS LINE 2 OF THE BLOCK-CHECK SUMMARY, AND IT IS THE ONLY LINE THAT CANNOT LIE.** When a block aborts, the report token is the **previous** run's. **Read line 2 first, every time.**
22. ⭑⭑⭑ **A CONTROL MUST BE MEASURED ON CODE, NOT ON THE PROSE THAT DESCRIBES IT.** Strip comment lines before counting **or EDITING** — `splitlines` + `~startsWith(strtrim(x),'//')`.
23. ⭑⭑ **A COUNT IN A STANDING COMMENT IS A CLAIM AND DECAYS LIKE ANY OTHER.** Re-measure before asserting.
24. ⛔⛔⛔ **A MATLAB ANONYMOUS FUNCTION CAPTURES ITS WORKSPACE BY VALUE.** A helper defined near the top of a block file **cannot see anything a later step adds to `dbase`**.
25. ⭑⭑ **MEASURE USEFULNESS, NOT JUST PORTABILITY, BEFORE ORDERING A TRANCHE.**
26. ⭑⭑ **RUN A NEGATIVE CONTROL AS A MEASUREMENT *BEFORE* WRITING ITS NUMBER INTO THE PRE-REGISTRATION.** ⭐ **And prefer a STRUCTURAL control to a counted one** (trap 40).
27. ⛔⛔⛔ **A PORTED EQUATION CAN REACH THE JOINT MODEL AS A `varexo` AND EVERY GUARD PASSES.** `aggregate()` carries only the equations named in that block's `cherrypick(...)` list. Measured on `AU_CF_IBM_GAP`: Checks **F, X, V and D all passed and none named it**. ⭐ **CLOSED by Check F Section F3** (231 block laws, 0 leaked, ratcheted, synthetic NC on every invocation) — **but add the name in the same edit as the equation.**
28. ⛔⛔ **A PORT CAN *REMOVE* A LIVE NAME.** Unfolding `theta_ibm` left its only reader in the uncherrypicked belief law: parameters went **+2 −1**. Two artefacts called `pval('theta_ibm')`, including **WALL T3**. ⭑ **Check V catches an untagged LIVE parameter; nothing catches one that STOPPED being live while artefacts still read it.** Grep `pval('<name>')` call sites before retiring a name.
29. ⛔⛔⛔ **A HISTORY MUST BE READ *BELOW* WHERE IT IS WRITTEN, not merely somewhere in the same file.** ⭐ And some series are **not in the cold dbase at all** — `AU_X_O` is the fitted O-target and does not exist until its `dyn_ols` writes it back.
30. ⛔⛔ **RE-USING A TAG THAT A *BLOCK CHECK* USED POISONS THE BATTERY'S TOKEN BLOCK** — `run_step.sh`'s abort grep globs `${S}_*.log`.
31. ⛔⛔⛔ **NEW — NEVER EDIT A `.m` OR `.mod` FILE WHILE A BATTERY IS RUNNING.** Measured: `supply_block_report.txt` was written at 22:18:53 and a `supply.m` edit landed at 22:19:07, so the run used the **previous** file. ⭐ If it happens: **do not kill the run** (a half-written artefact set is exactly rule 2's hazard) — let it finish, **do not seal on it**, and run a fresh pair. If the edit was report text only, **prove** it inert by re-running `export_twin_model_object` and comparing `mod_sha1`, don't assert it.
32. ⛔⛔ **NEW — NAMING AN OBJECT CAN ORPHAN ITS INPUT'S DECLARATION.** Replacing both uses of `diff(log(AU_HH_COR))` in `supply.mod` left `AU_HH_COR` declared-and-unread and **Dynare refused to preprocess**. ⛔ **Remove the declaration; never bypass with `nostrict`.** Check **per file** — `fiscal.mod` kept its own on a second, independent use.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — **none of these blocks the next session**

1. ⚖ **A GUARD FOR THE MIRROR OF CHECK V** — *a parameter that stopped being live while artefacts
   still read it* (rule 28). Two dependants of `theta_ibm` broke; both were found by a crash. The
   test is cheap and MATLAB-free: `pval('<name>')` call sites vs the live parameter set.
2. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY** — three unattributed regressions (`pf_monetary_irf`,
   `tot_parking`, `PF BATTERY: ABORTED`), now confirmed unchanged for **eleven** consecutive steps.
   **Eleven consecutive confirmations is itself the argument for adjudicating them** (STAGE 8d).
3. ⚖ **G26 — THE NAIRU SHOCK ARMS.** STEP K gave the twin production's stationary `u_star_gap`,
   making ARM A's stated justification **false**. Re-defining ARM A on `res_AU_USTAR` would make the
   twin's NAIRU shock **the same shock as production's** — a real fidelity gain in the comparison
   itself — but it changes **what the twin is scored on** for 13 legs, and improving a score by
   changing the test is ruled against at P67D. ⭐ **Needs a ruling, not a default.**
4. ⭐ **THE CONSUMPTION RENT LEG.** `chi_csup*s_crent*(yhat_dw_gap − yhat_dw_gap(-1))` is
   **portable, live (`1 × 0.217552`) and absent** from the twin's consumption growth, while
   `AU_YHAT_DW_GAP` is a live twin state and both parameters are live and used elsewhere. **It is an
   IRF-moving change and needs its own step and battery**, not a port step.
5. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** Production's `i_10y_eh = pv_i + tp + cp_gap` where the
   twin's object is `pv_i` alone. A genuine fidelity gain **and** a LIVE change. ⛔ Does not unblock
   `alpha_s_rlong` (closed R-B3).
6. ⚠ **THE PER-BLOCK `UNPORTED` SUB-RATCHETS PENALISE UNDERSTANDING.** A leg moving
   `DEFECT → ATTRIBUTED(unported:X)` **raises X's count while improving our understanding of it**.
   Worth a ruling on whether that transition should count against a monotone-downward ratchet.
   ⛔ **Not re-pinned** (G7).
7. **G16's data search** — ABS 5204 T45/46, or GOS by industry, to complete the income approach.
   **Worth ~85 equations**; a human with a browser closes it. ⛔ **Do not proxy.**
8. ⚖ **SECTOR VA AND SECTOR WAGES ARE OUT OF PORTING SCOPE** (§2.4). Agriculture, non-market and
   dwellings VA, and `pi_w_m`/`pi_w_nmk`, need objects and data the twin does not have. **Decide
   whether they are in the programme at all before anyone tries to port them.**

---

## §7 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 and earlier drivers' 17–23 are binding. **24–43 below.**

24. ⛔⛔⛔ **A ZERO COEFFICIENT MAKES A ROW PORTABLE AND A TEXT-LEVEL SCAN CANNOT SEE IT.** §4.
25. ⛔⛔ **A PORTED BLOCK CAN BE COMPLETELY FAITHFUL AND STILL CHANGE NOTHING.** ⭐ **And taking an inert row deliberately BUYS something a useful one cannot: it makes "no leg moves" a FALSIFIABLE PREDICTION with a kill clause.** Six steps have now predicted zero movement and got it, on 136 legs, while `mod_sha1` changed each time.
26. ⛔⛔⛔ **A CONTROL WRITTEN IN THE SAME SITTING AS THE CODE IT GUARDS IS NOT YET EVIDENCE.** A negative control must fail for a **STRUCTURAL** reason, never a numerical one.
27. ⛔⛔ **A NAME MATCH IS THE MOST EXPENSIVE MISTAKE AVAILABLE.** Assume every plausible existing name is a different object until you have read its equation. `lfp_star_gap` ≠ `lfp_gap`, one word apart.
28. ⛔⛔ **WHEN PRODUCTION'S OBJECT IS STATIONARY AND THE TWIN'S IS A RAW TRENDING LEVEL**, the counterpart is the EC gap against the block's own O-target — and you must measure how well it de-trends.
29. ⛔⛔ **WHEN A CONTROL SAYS "INERT", THE FIX MAY BE TO *INVERT* IT, NEVER TO RELAX IT** — but only when the zero is derived from independently adjudicated zeros upstream. ⭐ **The `== 0` form belongs to derived zeros; the `> 0` form to live objects with data behind them. Choosing wrong aborts a correct port or passes a broken one.**
30. ⛔⛔⛔ **RULE 2 IS THE ONLY THING BETWEEN YOU AND REPORTING AN ABORTED RUN AS A PASS.**
31. ⛔⛔⛔ **THE READER GRAPH MUST BE RE-MEASURED AFTER EVERY STEP THAT ADDS A READER.** A sink is a property of a graph and a port changes the graph.
32. ⛔⛔ **A GATE ROW RAISED OFF AN INFERENCE IS NOT EVIDENCE.** Read the object's declaration before deferring a seam — **and before RE-CLASSIFYING one** (§2.5.1 is deliberately left unpinned for this reason).
33. ⛔⛔ **"BIT-IDENTICAL TO THE PREVIOUS RUN" IS A STALENESS SIGNAL BEFORE IT IS A FINDING** — ⭐ **including when it is the SEAL you wanted.** Verify artefact mtimes and abort counts.
34. ⛔⛔⛔ **AN ABORTED BLOCK LEAVES FOUR GREEN TOKENS AND ONE TRUE NUMBER.** Rule 21.
35. ⛔⛔ **A JOINT-MODEL ARTEFACT DOES NOT TELL YOU WHAT A BLOCK FILE DECLARES.** A block compiles against its **own** `.mod` — `au_g_ib` had to be declared in `business_inv.mod` although it was long live in the joint model.
36. ⛔⛔ **A REPORT LINE CAN ASSERT A PROVENANCE THAT DOES NOT EXIST.** Read the artefact your code writes, not just the code.
37. ⛔⛔⛔ **KNOWING A TRAP IS NOT APPLYING IT.** Trap 22 was hit three times in one session, then **again in an EDIT SCRIPT** rather than a control.
38. ⛔⛔ **A `×100` AGAINST A `÷100` AT AN IDENTICAL COEFFICIENT IS NOT AUTOMATICALLY A SEAM.** Read the declaration before raising a 100×.
39. ⛔⛔⛔ **WHEN PRODUCTION AND THE TWIN WRITE A CHANNEL IN DIFFERENT FORMS, MEASURE WHETHER THE FORMS ARE EQUIVALENT BEFORE DECIDING WHICH IS THE GAP.** ⭐ **It has now cut BOTH ways**: `dln_emprate` differed by **6.65e-10** (equivalent — the "fix" would have made the twin worse), and `dln_k` correlates only **+0.6904** with `mean|diff|` the size of the series' own sd (**not** equivalent — the twin does not reproduce it).
40. ⛔⛔ **A COUNT-BASED CONTROL ENCODES A FILE'S LAYOUT, NOT THE CLAIM YOU ARE MAKING.** `count(...) == 2` **aborted a correct port**; the true unwired count is three. ⭐ **The fix is a STRUCTURAL control — every code line mentioning the name must be one of the shapes an unwired port has — not a re-numbered one.**
41. ⭑⭑ **AN ABSENCE CLAIM CAN BE FALSE BECAUSE THE OBJECT IS *ALREADY LIVE*.** `tau_CIT_gap` was pinned a `DATA:` blocker while `AU_TAU_CIT_GAP` had been live in `fiscal.mod` since STEP E at production's exact values.
42. ⛔⛔⛔ **NEW — A BARE ONE-LINE PIN NOTE IS A HYPOTHESIS, NOT AN ADJUDICATION.** `ln_lambdaN | AU_PROD_TR | PORT | labour-augmenting productivity trend` was **false on every clause of the pin's own definition**. **28 more `PORT` rows have a note under 80 characters** (§3.1). ⭐ **The cheapest disproof is to grep the joint model for production's PARAMETER: `rho_lambdaN` occurs zero times.**
43. ⛔⛔ **NEW — "ALREADY PRESENT" AND "ALREADY ADJUDICATED" ARE DIFFERENT FACTS.** `dln_pop_bar` was a genuine `PORT` sitting UNADJUDICATED behind a trap-list warning saying *"already correctly present, pinned with a proof from both files"* — that proof was in **`twin_structure_pin.txt`**, not the coverage pin. ⭐ **And trap 23's real shape is that a claim decays in EVERY COPY INDEPENDENTLY**: the `lfp_star_gap` note lived in three artefacts, STEP L1 corrected two, and the third kept printing the false claim **into generated output**, which is the copy a reader is most likely to believe.

---

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ **No change to `shock_defs.m`
or the parity harness's shock definitions without a ruling** (G26). ⛔ **No object substituted for a
missing one** — this is what refused `pQ_level_nm_cyc` and `ln_QN_cyc`, and it is a stronger rule
than "inert is not a reason to refuse": **inertness never justifies a refusal, but IMPOSSIBILITY
does, and a row may record only an impossibility, never a preference.** ⛔ Tier C of the non-market
block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3),
`kappa_nfa = 0`, `lambda_hyst = 0`, `a_to_stamp = 1.50`, `theta_cost = 0`, `beta_s_tot = 0.0003`,
the insulated belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL** — ⭐ **check the proposed test CAN
move before you pre-register it, RUN a negative control's count before you write it down, and say
which parts you are NOT predicting** (`aux` has now been the only wrong number twice).
**Record a kill as fully as a landing**, and **amend a mis-specified clause the moment you find it —
before the result, in the document, saying why.**
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself — WITHDRAW IT IN
THE RECORD.** ⭐ **A COVERAGE DOWNGRADE IS A RESULT.** The programme's headline number is worth less
overstated than it is smaller and true.
⭑ **Commit at every landable step.** ⛔ **The human pushes; do not commit, push, branch or stash
unless asked.**
⭑ **And do not stop for anything not on the stop list** (`M6_LONG_RUN.md` §2).
