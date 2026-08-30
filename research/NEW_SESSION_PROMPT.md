# ⛔⛔ NEXT SESSION — **FIX THE LAG-BLIND SCOPING TOOL, THEN TAKE THE 8b TAIL THAT WAS NEVER BLOCKED.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` | repo-head: 34b8fead, tree CLEAN | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THIS FILE REPLACES ITS OWN PREVIOUS VERSION** (the "audit the 28 / break the nmk cycle" driver,
`24d00c63`). Read that only via `git log`. **Its §3.2 and §3.3 were WRONG and this file says why.**
Live workflows: `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`, `WORKFLOW_dd_twin_M6_LONG_RUN.md`
§0/§2/§4/§6 — with §2's corrections below.

⛔ **READ §5 BEFORE RUNNING ANYTHING** and **§2 BEFORE SCOPING ANYTHING.**

---

## §0 ⭐ THE TREE IS CLEAN. THREE COMMITS, NOT PUSHED.

| commit | contents |
|---|---|
| `7626fdb2` | **STAGE 8 STEP 1** — the 28 unargued `PORT` claims audited; 8 false; COVERAGE 112 → 104 |
| `e33fdcc5` | **STAGE 8b TRANCHE 2** — `AU_Q_NMK_DEM_L`, sealed; the `nmk` cycle refuted |
| `34b8fead` | register §1.-205 / §1.-206, and the §1.-202..204 gap recorded |

⭑ **Commit at every landable step; the human pushes.**

---

## §1 STATE — **verify every line.**

| | value | how to re-verify |
|---|---|---|
| repo head | **`34b8fead`, tree CLEAN** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` | `build_joint` count line |
| Check C | **COVERAGE 104/377 = 27.6 %**; SUBST 29, PARTIAL 60, DDFORM 15, MINT 11 + MINT-PARTIAL 1, **UNADJUDICATED 157** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **99 (AT pin, 9th step)**, `INSIDE` **12 (AT pin)**, DEFECT **33**, UNPORTED **66** | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **2 OPEN** (by design); `Z`(36)/`U`/`W` **FAIL** | the sweep in §5 |
| production guards | **E/G/I/J/M/N/P**, appendix B and 4.8 **PASS**; Check I re-verified 2026-08-30 | untouched |

⭐ **`S02_overview.tex` IS CURRENT** (297/233/64/105/659), eighth consecutive step.
⚠ **Do not predict `aux`.** It has been the only wrong number in a pre-registration twice — and this
session got `param` wrong too, by exactly the declaration that had already cost a block check (§4.3).

---

## §2 ⛔⛔ MEASURED CORRECTIONS — **the previous driver was wrong about the shape of STAGE 8b**

### 2.1 ⭐⭐⭐ THERE IS NO `nmk` CYCLE, AND THE CLOSURE TOOL IS **LAG-BLIND**

The previous driver's §3.2 — *"BREAK THE `nmk` CYCLE ... it gates 11 of 14 blocked rows ... PORT IT
AS A BLOCK, a macro model is not a DAG"* — **was false**. The only edge closing
`dln_Q_nmk_dem -> ln_Q_nmk_dem -> yhat_nmk_dem -> dln_Q_nmk_dem` is
`- theta_dem_nmk*yhat_nmk_dem(-1)`, and it fails **twice**:

1. **`theta_dem_nmk = 0`** (`au_pac.mod:1678`, already in production's ratcheted Check-J zero set);
2. **it is a LAG** — predetermined, never a simultaneity. ⭐ **The stronger reason: it holds at any
   coefficient value.**

⭐⭐⭐ **THE TOOL DEFECT.** `make_coverage_inventory.py:178` builds `reads` with a plain token scan
that keeps **no lag information**. `reads` drives `blocker`, `wave` and Check C's `PORTABLE NOW`.

| STAGE 8b | as the tool reports it | **lag-aware** |
|---|---|---|
| reachable | 25 | **36** |
| blocked | 14 | **3** |

**One lag-blind edge was reporting twelve rows blocked** — the whole "tail of 8b".
⚠ **The genuinely affected set across the WHOLE inventory is SIX**: `de_level`, `dln_Q_nmk_dem`,
`dln_m_e`, `dln_m_ne`, `e_level`, `inc_out_gap`. (An earlier count of "20, 16 of them self-lags" was
published mid-session and **withdrawn**: the inventory already excludes self-references, and five of
the eleven raw hits are `pv_*` rows blocked on `b_*` MINT states, correctly excluded regardless.)

### 2.2 ⭐⭐ THE CORRECTED 8b MAP — **re-measure with the code in §3.1, do not trust this table**

| wave | rows |
|---|---|
| **W0** (11) | `dln_Q_nmk_dem`✅done `dln_k_nm` `dln_y_star_ag` `dln_y_star_dw` `dln_y_star_m` `ln_nmk_resid` `ln_pot_trend` `pi_w_m` `pi_w_nmk` `sup_rec_E` `yhat_div` |
| W1 (7) | `ln_K_nm` `ln_QN_ag` `ln_QN_dw` `ln_QN_m` `ln_QN_nmk` `ln_Q_E` `ln_Q_nmk_dem`✅done |
| W2 (6) | `ln_QN_recon` `ln_Q_ag` `ln_Q_dw` `ln_Q_m` `yhat_E` `yhat_nmk_dem` |
| W3–W6 (10) | `dln_Q_ag` `dln_Q_m` `ln_Q_nmk` `sd_gap` · `dln_Q_nmk` `ln_N_ag` `ln_N_m` `ln_Q` · `ln_N_nmk` `ln_N_nonfarm` `ln_Q_nonfarm` · `dln_prod_nf` |
| **BLOCKED (3)** | `dln_y_star_nm` (needs `dln_k_nm` + `dln_wdr`, §1.-190's standing refusal) · `ln_QN_nm_cyc` (needs `dln_y_star_nm`) · `pi_Q_m` (needs `e_level`) |

⛔ **`ln_QN_nm_cyc` is UNADJUDICATED because STEP 1 removed a FALSE mapping** (§2.3). Its plausible
counterpart is `AU_QN_NM_L`; that adjudication has not been argued and must not be assumed.

### 2.3 ⭐⭐⭐ EIGHT `PORT` CLAIMS WERE FALSE — AND **FOUR WERE REFUTED BY THE PIN ITSELF**

COVERAGE **112 → 104**. The pin was contradicting itself in four places, and in one case naming the
**wrong production equation**: `AU_QNM_CYC` is `ln_QN_m_cyc` (**MINING**), not `ln_QN_nm_cyc`.
⭐ **The generalisable rule this produced: a contradiction detector must be run BROAD, every hit
read, and only then narrowed.** `PORT`+`SUBST` is a contradiction; `PORT`+`DDFORM` is the documented
growth/level fusion and `PORT`+`MINT` is the belief namespace — 11 of 13 broad hits were by design.

### 2.4 ⛔⛔ **TRAP 42's METHOD NEEDS A CORRECTION** — the name-grep would have caused SIX false downgrades

Trap 42 offers *"grep the joint model for production's PARAMETER"*. **The twin systematically renames
and PRE-MULTIPLIES**: `lambda_i` occurs zero times yet `au_taylor_rho = 0.9576` is exact;
`au_taylor_pi_r = (1-lambda_i)*alpha_i_live` to 8 dp; `au_n_ygap_sr = b5_n/w_qn_nm`;
`au_binv_ygap = b3_ib/w_qn_nm`. ⇒ **run the test on VALUES against the 650 compiled twin parameters.**
Name-absence proves absence **only when no twin parameter holds the value either** — the form in
which it correctly killed `rKB_hat` and `ln_lambdaN`.

---

## §3 THE WORK

### 3.1 ⭐⭐⭐ STEP 1 — **MAKE THE SCOPING TOOL LAG-AWARE.** MATLAB-free, highest leverage left.

`make_coverage_inventory.py`'s `reads` column is the programme's scoping instrument and it is wrong.
**Additive fix** (do not change `reads` itself — downstream and the pin's history depend on it):
emit **`reads_contemp`** alongside it and compute **`blocker`** and **`wave`** from the new column.

```python
def split_reads(rhs, lhs):                     # a name is CONTEMPORANEOUS only if some
    c = set()                                  # occurrence is NOT followed by (-k)
    for m in re.finditer(r'\b([A-Za-z_]\w*)\b(\s*\(\s*-\s*\d+\s*\))?', rhs):
        if not m.group(2) and m.group(1) != lhs: c.add(m.group(1))
    return c
```
⚠ Check C's **S1 freshness leg** compares committed vs regenerated, so the CSV must be regenerated
and committed in the same step. ⚠ Adding a column changes every row — **diff the `blocker` and
`wave` columns specifically** and report how many rows change class. ⭐ **Pre-register the expected
count from the lag-aware closure (36/3 in 8b) so the regeneration is a CHECKED prediction.**

### 3.2 STEP 2 — **THE `nmk` TAIL.** It was never blocked. Three named obstacles, all real.

Order: `ln_nmk_resid` → `ln_QN_nmk` → `yhat_nmk_dem` → `ln_Q_nmk` → `dln_Q_nmk` → `ln_N_nmk`.

1. ⭐⭐ **`ln_QN_nmk` is the pivot, and the twin does NOT need `ln_pot_trend` for it.** Production's
   `(1-kappa_qk_g)*(ln_pot_trend + ln_QN_cyc(-1))` re-adds a trend to a de-drifted cycle; in the
   twin's raw-levels world that composite **is** `AU_YSTAR_L(-1) + au_g_y/100`. ⛔ But `AU_YSTAR_L`
   is **SUBST** for `ln_QN_cyc`, so `ln_QN_nmk` inherits it — **an adjudication, not a port.**
   `au_kappa_qk_g` and `AU_K_G_L` are already live (`fiscal.mod`); ⭐ `AU_K_G_L` currently has
   **zero readers** and this is the port that gives it one.
2. ⛔⛔ **`yhat_nmk_dem` and `yhat_nmk_gap` SHARE production's `eps_nmk`** — `au_pac.mod:3187` says
   so. **The twin's container forbids one shock in two equations**; it needs a **shared carrier**
   (the `AU_EPS_Q` pattern from M5 STEP D). **Give this its own step.**
3. **`ln_N_nmk` reads `dln_lambdaN`** (SUBST) ⇒ PARTIAL at best, and it is the **only IRF-moving row
   in the chain**: it is what would give the twin's employment aggregate the non-market leg whose
   absence is a plausible cause of the twin's understated response. ⛔⛔ **AND THE MOTIVATION AS EVERY PREVIOUS DRIVER STATES IT IS FALSE — RE-MEASURED FROM `parity/equivalence_legs.csv` ON 2026-08-30.** They say *"a spending increase RAISES unemployment in the twin (certified −0.385, twin **+0.142**)"*; **`+0.142` appears nowhere in the artefact.** `eps_g/unemployment_gap_pp` is **certified −0.384994 @Q6 against a twin −0.117094 @Q5** — **the SIGN IS RIGHT.** The real defects are different and there are two: the magnitude is **~30 % of certified**, and the path is **biphasic**, carrying a late POSITIVE lobe `+0.108 @Q17` production does not have. ⭐ This SHARPENS the case for the row rather than weakening it — a missing non-market employment leg plausibly causes a too-small response and a spurious late lobe, and was never a plausible cause of a sign inversion that is not there. **Pre-register against −0.117 @Q5 and the +0.108 @Q17 lobe, not against a sign flip.** ⛔ **G12 keeps its Tier C wiring OUT.**

### 3.3 STEP 3 — **THE TWO LIVE FINDINGS STEP 1 RECORDED AND DID NOT ACT ON.** Each needs its own battery.

1. ⭐⭐ **`AU_Q_GAP` READS THE WRONG CAPITAL STOCK.** `business_inv.mod:349` uses `log(AU_KB)` —
   **total** business capital — where production's accelerator (`au_pac.mod:2230`) reads **`ln_K_nm`**,
   non-mining. **The twin already carries it exactly as `AU_KB_NM`** (`supply.mod:423`). A
   one-symbol fidelity gain in a live channel. ⛔ IRF-moving.
2. ⭐ **`pi_w`'s MINING-WAGE SPILLOVER IS PORTABLE, LIVE AND ABSENT.**
   `kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))` at **0.3908 × 0.02**, neither zero; both names
   occur **zero** times in the twin while `AU_IB_M` and `AU_DLN_KM` are both live. ⛔ IRF-moving.

### 3.4 AFTER

| # | step | note |
|---|---|---|
| 4 | **STAGE 8c** — nominal shares + tilt satellites (~24) | G13: mostly reporting-only |
| 5 | **STAGE 8d** — documentation and guard debt (**U, W, X**) | ⛔ ONE JOB. ⭐ Check W's three are now **twelve** consecutive confirmations — that IS the argument to adjudicate |
| 6 | **STAGE 8e** — the sweep, then the M7 driver | |
| 7 | **STAGE 6** — trade (36 rows, 2 portable) | |

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASSES — READ BEFORE SCOPING

### 4.1 The `blocker` column is TEXT, not VALUES — **now SEVEN measured cases, both directions**

| # | case | text says | the VALUE says |
|---|---|---|---|
| 1 | `i_lh` | blocked by `i_10y` | `omega_lh = 1` ⇒ ×0 |
| 2 | `ph_eq` | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` |
| 3 | STEP E's P1 | `b_N`/`w_N`/`yf_N` read `i_N` | `w_N_ss = 0` ⇒ PORT |
| 4 | driver §3.3 | `nfa_gdp` blocks `wealth_gap` | `kappa_nfa = 0` |
| 5 | `dln_ib_star_bar` | reads `yhat_au` | `lambda_hyst = 0` |
| 6 | `dln_ih_star_bar` | 3 legs blocked | `lambda_hyst = 0` kills 2 |
| **7** | **`dln_Q_nmk_dem`** | **blocked by `yhat_nmk_dem`, a "cycle"** | **`theta_dem_nmk = 0` — and the edge is a LAG** |

### 4.2 ⭐ AND THE INVERSE: a NON-ZERO coefficient can prove a leg MISSING
`dln_c` is PARTIAL because `chi_csup = 1` and `s_crent = 0.217552` are live; `pi_w` is PARTIAL
because `kappa_spill × share_n_m` are live. **Derive the verdict from values, and assert them, so the
control fires if production ever zeroes them instead of the row sitting at a stale class.**

### 4.3 ⭐⭐ **A JOINT-MODEL ARTEFACT DOES NOT TELL YOU WHAT A BLOCK DECLARES** (trap 35, hit again)
A pre-flight checked `au_n_gi` against `twin_model_object.json`, found it at production's exact
value, and concluded no declaration was needed. **`twin_model_object.json` is the JOINT namespace; a
block compiles against its OWN `.mod`.** The preprocessor refused with `Unknown symbol: au_n_gi` and
**the abort counter was the only line of the block-check summary that did not read green.**
⭐ **Check the BLOCK's `.mod`, not the joint object, before deciding a name needs no declaration.**

---

## §5 ⛔ HOW TO RUN

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~20 min
matlab -batch "run('dd_twin/run_pilot.m')"     # PILOT ONLY, ~2 min — the PROBE tool (rule 20)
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
4. ⛔⛔⛔ **FRESH TAG PER LAUNCH — AND CHECK IT IS FRESH.** `ls dd_twin/<TAG>*` first.
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. ⭐ `consumption` is the exception — it loads the COLD `dbase.mat`.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps and pin edits belong **off** the critical path. ⛔⛔ **BUT THAT DOES NOT LICENSE `.m`/`.mod` EDITS DURING A RUN** (rule 31).
7. ⭑ **Judge by report tokens, and DIFF THE WHOLE TOKEN BLOCK against the previous run's `.done`.** ⭐ That diff has isolated **nine** consecutive steps to **one line each** — the counts line.
8. ⚠ A `tail -1` token summary can capture a partial read. ⭐ **Measured again this session**: the pilot log's tail was a *different probe's* verdict; grep for `PILOT GATE:` explicitly.
9. ⭑ **Run the tree TWICE at every landing.** Two token blocks differing only in the tag is the **seal** — ⚠ **and verify artefact mtimes AND abort counts, or the seal is indistinguishable from an echo** (trap 33). ⭐ **The abort counter is not required to be ZERO — it is required to MATCH the committed baseline.** It is currently **1** in every run (`PF BATTERY: ABORTED`, one of Check W's three).
10. ⭑ **A stage with no model change needs no battery — say so rather than running one for form.** ⭐ STAGE 8 STEP 1 was pin-only and correctly got none.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`.** Build histories **ABOVE every `dyn_ols` call**. ⭐ `supply.m` has **none** — its report says `estimated (dyn_ols): NOTHING`.
12. ⛔⛔ **IN A PAC HOST, EVERY NEW TERM MUST BE `param*var`.** ⭐ **Check whether the equation IS one** — the demand aggregates, exports and the price ECM are not, and `AU_Q_NMK_DEM_L` writes nested parameter products freely because of it.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.**
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SEVEN CASES.** §4.1. ⭐ **And it is LAG-BLIND** (§2.1).
15. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads with `tail -1`.
16. ⛔⛔⛔ **A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.**
17. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY.** Two encodings of one equation set.
18. ⛔⛔⛔ **USE `run_pilot` ALONE AS THE DIAGNOSTIC; THE BATTERY IS NOT ONE.**
19. ⛔⛔⛔ **THE ABORT COUNTER IS LINE 2 OF THE BLOCK-CHECK SUMMARY, AND IT IS THE ONLY LINE THAT CANNOT LIE.** ⭐ **It saved this session**: a green report token, `CHECK B: PASS` and a full fidelity table were all the PREVIOUS run's.
20. ⛔⛔ **NEVER EDIT A `.m`/`.mod` WHILE A BATTERY RUNS.** If it happens: let it finish, do not seal on it, run a fresh pair.
21. ⭑⭑⭑ **A CONTROL MUST BE MEASURED ON CODE, NOT PROSE.** Strip `//` lines before counting **or editing**.
22. ⭑⭑ **RUN A NEGATIVE CONTROL'S COUNT BEFORE WRITING IT DOWN.** ⭐ And prefer a **STRUCTURAL** control to a counted one (trap 40).
23. ⛔⛔ **ONE PARAMETER PER LINE IN A BLOCK REPORT.** ⭐ **NEW, and it hid four SILENT PORTS**: `check_provenance.py`'s `VALLINE` regex is `^\s{2,}(name)\s*=\s*(value)` and matches only the **first** assignment on a line. Four ported coefficients reached the joint model with no provenance tag anywhere.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — **none of these blocks the next session**

1. ⚖ **G26 — THE NAIRU SHOCK ARMS.** Re-defining ARM A on `res_AU_USTAR` would make the twin's NAIRU shock the same shock as production's, but it changes **what the twin is scored on** for 13 legs, and improving a score by changing the test is ruled against at P67D. **Needs a ruling.**
2. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY** — three unattributed regressions, now **twelve** consecutive confirmations. **That is itself the argument for adjudicating them** (STAGE 8d).
3. ⭐ **THE CONSUMPTION RENT LEG.** `chi_csup*s_crent*(yhat_dw_gap − yhat_dw_gap(-1))`, live at `1 × 0.217552` and absent. IRF-moving; own step.
4. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** Production's `i_10y_eh = pv_i + tp + cp_gap`; the twin's object is `pv_i` alone. ⛔ Does not unblock `alpha_s_rlong` (closed R-B3).
5. ⚠ **THE PER-BLOCK `UNPORTED` SUB-RATCHETS PENALISE UNDERSTANDING** — `DEFECT → ATTRIBUTED(unported:X)` raises X while improving understanding. ⛔ Not re-pinned (G7). ⚠ `unported:consumption-remainder` currently reads **2** against a pin of **1**, pre-existing.
6. **G16's data search** — ABS 5204 T45/46, or GOS by industry. **Worth ~85 equations.** ⛔ Do not proxy.
7. ⚖ **SECTOR VA AND SECTOR WAGES ARE OUT OF PORTING SCOPE.** Agriculture, non-market and dwellings VA, and `pi_w_m`/`pi_w_nmk`, need objects and data the twin does not have. **Decide whether they are in the programme at all.**
8. ⚠ **THE REGISTER HAS A HOLE.** §1.-202, §1.-203 and §1.-204 are referenced by commits `662c0e94`, `e5a18608`, `6d8b112b` but were never written. Findings docs exist under `research/dd_twin_m6_2026-08-29/`. **Deliberately not backfilled** — inventing them now would be worse than the gap.

---

## §7 ⛔ TRAPS — earlier drivers' 1–43 remain binding. **The ones this session re-paid or sharpened:**

- **35** ⛔⛔⛔ **HIT AGAIN, HAVING BEEN READ.** A joint-model artefact does not tell you what a block declares. §4.3.
- **41 vs 35** ⛔⛔ **NEW DISTINCTION, AND I GOT IT WRONG FIRST.** "Already live" is trap 41 **in the joint model** and trap 35 **in the block** — and only the block one compiles. I wrote the wrong lesson into two files before correcting it.
- **42** ⛔⛔ **METHOD CORRECTED.** The parameter-name grep is not a disproof; the twin renames and pre-multiplies. Test on **VALUES**. §2.4.
- **43** ⭑⭑ **CONFIRMED AT FULL SIZE.** One object carried **three** incompatible claims in one file — a row, another row, and a comment block. Correcting the row is not enough.
- **34 / rule 19** ⛔⛔⛔ **PAID FOR ITSELF IN ONE MINUTE.** An aborted block left four green tokens and one true number.
- **NEW — A CONTRADICTION DETECTOR MUST BE RUN BROAD FIRST.** Narrowing by guessing would have missed that 11 of 13 hits were by design. §2.3.
- **NEW — A DROPPED LEG NEEDS A SELF-ASSERTING GUARD.** `AU_Q_NMK_DEM_L` drops production's `theta_dem_nmk` leg because its object does not exist yet; `supply.m`'s C3 asserts that absence, so **the day the object is built the control fires**. A dropped term that nothing watches is how a `PARTIAL` outlives its cause.

---

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ **No change to `shock_defs.m`
or the parity harness's shock definitions without a ruling** (G26). ⛔ **No object substituted for a
missing one** — **inertness never justifies a refusal, but IMPOSSIBILITY does, and a row may record
only an impossibility, never a preference.** ⛔ Tier C of the non-market block stays out (G12).
⛔ **CLOSED ITEMS ARE NOT RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa = 0`,
`lambda_hyst = 0`, `a_to_stamp = 1.50`, `theta_cost = 0`, `beta_s_tot = 0.0003`, the insulated
belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** with
predictions, kill clauses and **a control shown to FAIL** — ⭐ **run a negative control's count
before writing it down, and say which parts you are NOT predicting.**
**Record a kill as fully as a landing**, and **amend a mis-specified clause the moment you find it —
before the result, in the document, saying why.**
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself — WITHDRAW IT IN
THE RECORD.** ⭐ **A COVERAGE DOWNGRADE IS A RESULT.**
⭑ **Commit at every landable step.** ⛔ **The human pushes; do not commit, push, branch or stash
unless asked.**
