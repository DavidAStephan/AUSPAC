# ⛔⛔⛔ DEEP PUSH — **PORT AS MUCH OF THE REMAINDER AS POSSIBLE, UNSUPERVISED.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` | repo-head: 097fbc7c, tree CLEAN | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

**Invoke in a NEW session:** *"read and implement research/model_build/dd_twin_port/DEEP_PUSH_dd_twin_M6_STAGE8.md"*

⛔ **THIS FILE, NOT `NEW_SESSION_PROMPT.md`.** That one is the normal single-topic driver and is
still correct; this one supersedes it **for this session only** because the economics are different.
Everything factual in it holds. If you have already started from it, finish the step you are on and
switch here.

---

## §0 ⭐⭐⭐ THE CONTRACT — **THE PRINCIPAL IS AWAY FOR SEVERAL HOURS. DO NOT STOP.**

1. ⛔ **NOTHING IN §3 IS A QUESTION.** Every gate has a pre-authorised default. Take it and keep going.
2. ⛔ **THE STOP LIST IS §3.9 AND IT HAS FOUR ITEMS.** If you are not on it, you are not blocked.
3. ⭑ **COMMIT AT EVERY LANDABLE STEP. THE HUMAN PUSHES.** Never push, branch or stash.
   A step is landable when it is sealed (§5.9) and the guards are back at baseline (§6).
4. ⭑ **LEAVE THE TREE CLEAN AND COMMITTED AT ALL TIMES.** If you run out of time mid-tranche,
   the last commit must be a coherent state, not a half-edit.
5. ⭑⭑ **WRITE THE HANDOFF AS YOU GO, NOT AT THE END** (§9). A session that runs out of budget with
   six sealed tranches and no handoff has wasted most of them.
6. ⭑⭑⭑ **A REFUSAL IS A RESULT AND SO IS A DOWNGRADE.** Do not manufacture coverage. *"A coverage
   number nobody has argued is worth less than a smaller one that is true."* If a row is impossible,
   **record the impossibility and move to the next** — that is progress, not failure.

---

## §1 STATE — **verify every line before trusting it**

| | value | how to re-verify |
|---|---|---|
| repo head | **`097fbc7c`, tree CLEAN** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` | `build_joint` count line |
| Check C | **COVERAGE 104/377 = 27.6 %**; SUBST 29, PARTIAL 60, DDFORM 15, MINT 11+1, **UNADJUDICATED 157** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **99 (AT pin, 9 steps)**, `INSIDE` **12 (AT pin)**, DEFECT 33, UNPORTED 66 | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **2 OPEN** by design; `Z`(36)/`U`/`W` **FAIL** | §5's sweep |
| RDP | `S02_overview.tex` current at 297/233/64/105/659 | `check_paper_dims.py` |

⭐ **`documentation/rdp/sections/S02_overview.tex` MUST BE FIXED IN THE SAME COMMIT as any step that
changes a variable, shock or parameter count.** It has been current for eight consecutive steps.
⚠ **Never predict `aux`.** It is a preprocessor outcome and has been the only wrong number in a
pre-registration three times now. State it as unknown; it costs nothing.

---

## §2 ⭐⭐⭐ THE ECONOMICS — **READ THIS BEFORE PLANNING ANYTHING. IT IS WHY THIS FILE EXISTS.**

A full battery is **~20 min**, and a **seal needs two** (§5.9). So **one sealed landing ≈ 45 min**
including authoring. In four hours that is **five landings, whatever they contain.**

> ⭑⭑⭑ **THEREFORE: THE UNIT OF WORK IS THE TRANCHE, NOT THE ROW.** A tranche of ten rows and a
> tranche of one row cost the SAME. The previous sessions' habit of one row per battery is what has
> made this programme slow. **Batch everything that shares a prediction.**

**The inner loop is cheap; use it.**

| tool | cost | use it for |
|---|---|---|
| a grep / `model_facts.py` / a pin edit | seconds | all adjudication — **never on the critical path** |
| `run_block_check.sh <block> <tag>` | **~1 min** | after EVERY `.mod`/`.m` edit, before anything else |
| `run_pilot.m` | **~2 min** | the real diagnostic — it has caught a cold-dbase death, a removed live parameter and a preprocessor refusal |
| `run_step.sh <tag>` | **~20 min** | ONCE per tranche, then once more to seal |

⇒ **Iterate `.mod` → block check → pilot until clean, and only then spend a battery.** A battery
spent on an edit a one-minute block check would have caught is the single biggest waste available.

**What batches and what does not:**
- ⭐ **BATCH FREELY** rows that share the prediction *"nothing moves"* — inert/unwired ports. Ten
  such rows in one tranche is one seal and one falsifiable prediction (trap 25).
- ⛔ **NEVER BATCH TWO IRF-MOVING CHANGES.** Attribution requires isolation: if two legs move you
  cannot say which change did it, and the whole point of the parity harness is attribution.
  **One IRF-moving change per battery. No exceptions.**

---

## §3 ⚖ PRE-AUTHORISED DEFAULTS — **NONE OF THESE IS A QUESTION**

| # | question | ⭑ **TAKE THIS** |
|---|---|---|
| **3.1** | A row is impossible (no object, no data) | **RECORD THE IMPOSSIBILITY in the pin and move on.** A row may record an impossibility, never a preference. |
| **3.2** | A row would land `PARTIAL`/`SUBST` not `PORT` | **LAND IT ANYWAY and class it honestly.** An argued SUBST beats an unargued PORT. |
| **3.3** | COVERAGE would fall | **LET IT FALL** and report it as prominently as a gain. S3's ratchet is `COVERAGE >= 26`; you have 78 points of headroom. ⛔ **Never re-pin a ratchet** (G7). |
| **3.4** | A ratchet (`TOTALGAP`/`INSIDE`) regresses on a **PORT** step | **DISCLOSE and keep** (G19's standing default). Record it loudly in the findings. |
| **3.5** | A ratchet regresses on a **discretionary IRF-moving** change (§4's Phase D) | ⭑ **REVERT, and record the measurement.** The principal cannot adjudicate and the change is not a port. Keep the measurement — it is the finding. |
| **3.6** | A **gate wall** fails (`pilot_gate`, BK, SANE magnitude, FX sign, identity residuals) | ⛔ **REVERT. Walls block; comparators do not.** Test: does a script compute a pass/fail flag from it? |
| **3.7** | Tier-3 comparator bands are missed | **WARNING, not a blocker.** Re-verify the number, say plainly it sits outside and by how much, keep going. |
| **3.8** | `ln_pot_trend`'s unit class | ⭑ **`AU_..._TREND = AU_..._TREND(-1) + au_g_y/100`** — the twin's own `/100` bridge, on three confirmed precedents (`AU_K_G_L`, `AU_QN_G_TARGET`, `AU_K_DW_G`). ⚠ But **check first whether the reader needs it at all**: in raw levels `ln_pot_trend + ln_QN_cyc(-1)` **is** `AU_YSTAR_L(-1) + au_g_y/100`. |
| **3.9** | **THE STOP LIST** | see below |

### ⛔ §3.9 THE STOP LIST — **four items. Everything else, proceed.**
1. **G26 — re-defining the NAIRU shock arms** on `res_AU_USTAR`. Changes what the twin is *scored on*
   for 13 legs; improving a score by changing the test is ruled against at P67D.
2. **Any change to `shock_defs.m` or the parity harness's shock definitions.**
3. **Anything requiring a WRITE or a RUN in `dynare/`.** Production is READ-ONLY, always.
4. **Re-opening a closed item** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa=0`, `lambda_hyst=0`,
   `a_to_stamp=1.50`, `theta_cost=0`, `beta_s_tot=0.0003`, the insulated belief VAR, the m=1 MCE
   recursion, `beta_ct` (G24), Tier C of the non-market block (G12), `dln_wdr`/`ln_wdr` (§1.-190).

---

## §4 THE PLAN — **in this order. Phases A and B are nearly free; do not skip to D.**

### ⭐⭐⭐ PHASE A — MATLAB-FREE, NO BATTERY, ~45 min. **Highest leverage in the programme.**

**A1. FIX THE LAG-BLIND SCOPING TOOL.** `make_coverage_inventory.py:178` builds `reads` with a plain
token scan that keeps **no lag information**, and `reads` drives `blocker`, `wave` and Check C's
`PORTABLE NOW`. Additive fix — **do not change `reads` itself**, emit `reads_contemp` beside it and
compute `blocker`/`wave` from the new column:

```python
def contemp(rhs, lhs):                       # contemporaneous ONLY if some occurrence
    out = set()                              # is NOT followed by (-k)
    for m in re.finditer(r'\b([A-Za-z_]\w*)\b(\s*\(\s*-\s*\d+\s*\))?', rhs):
        if not m.group(2) and m.group(1) != lhs: out.add(m.group(1))
    return out
```
⚠ Check C's **S1 freshness leg** compares committed vs regenerated — regenerate and commit together.
⭐ **Pre-register the outcome so the regeneration is a CHECKED prediction**, measured 2026-08-30:
**the whole 157-row remainder is reachable in 11 waves with ZERO structurally blocked.**

**A2. THE BLOCKER COLUMN HAS *THREE* FAILURE MODES, NOT ONE. Fix or document all three.**
1. **TEXT, not VALUES** — seven measured cases, both directions (§6.1).
2. **LAG-BLIND** — A1.
3. ⭐ **SHOCK NAMES COUNTED AS UNPORTABLE READS.** **Six** UNADJUDICATED rows list *only* production
   `eps_*` names as blockers. **A production shock maps to a twin `res_*` residual and is never a
   blocker.** Filter `exo` out of the blocker computation.

**A3. FINISH THE `PORT` AUDIT.** STAGE 8 STEP 1 audited the 28 rows whose note was **under 80
characters** and found **8 false**. Run the same three questions over the rows whose notes are
longer but still assert `PORT` without naming a coefficient or a reader. **Same method, and it is
the method that matters:** answer from the EQUATIONS, match production's parameters against **all
659 twin parameter VALUES** (never names — §6.2), and answer clause 3 from the **reader graph on
both sides**. ⭐ Re-run **NC-A** (no twin equation may hold both `PORT` and `SUBST`) after every pin
edit; it must stay at **0**.

### PHASE B — **THE INERT TRANCHE. One battery, one seal, as many rows as it will hold.**

Rows whose port is a faithful identity that **nothing live reads yet**. Prediction: **0 of 136 legs
move**, which is falsifiable precisely because they are unwired (trap 25). Six consecutive steps have
now predicted this and got it.

Candidates measured 2026-08-30 (⚠ **re-measure with the fixed tool; each still needs its own
three-question check**): `ln_pot_trend` `dln_G_rep` `g_dem_gap` `ln_d_iad_e` `tilt_cst` `tilt_gds`
`tilt_svc` `yhat_div` `de_level` `ln_MN` `ln_IBN` `ln_IHN` `ln_P_star` `pcm_f_level`
`p_oil_usd_level` `p_fuel_usd_level`.

⚠ **`ln_MN`/`ln_IBN`/`ln_IHN` read `p_M_level`/`p_IB_level`/`p_IH_level`, which are NOT inventory
equations** — check what they are before assuming availability (trap 35's cousin: the inventory's
name set and the twin's are different questions).
⭐ **Split into two tranches if the first block check is slow to converge** — a ten-row edit that
fails is ten things to bisect.

### PHASE C — **THE `nmk` CHAIN.** One tranche, one seal. Three named obstacles, all real.

`ln_nmk_resid` → `ln_QN_nmk` → `yhat_nmk_dem` → `ln_Q_nmk` → `dln_Q_nmk` (+ `sup_rec_E`, see below).
⭐ `AU_Q_NMK_DEM_L` already landed (`e33fdcc5`), so the demand half is done.

1. ⭐⭐ **`ln_QN_nmk` IS THE PIVOT, AND THE TWIN DOES NOT NEED `ln_pot_trend` FOR IT.** Production's
   `(1-kappa_qk_g)*(ln_pot_trend + ln_QN_cyc(-1))` re-adds a trend to a de-drifted cycle; in raw
   levels that composite **is** `AU_YSTAR_L(-1) + au_g_y/100`. ⛔ But `AU_YSTAR_L` is **SUBST** for
   `ln_QN_cyc`, so the row inherits it — **an adjudication, not a port** (default 3.2: land it as
   PARTIAL/SUBST and say so). `au_kappa_qk_g` and `AU_K_G_L` are already live in `fiscal.mod`;
   ⭐ **`AU_K_G_L` currently has ZERO readers and this port is what gives it one.**
2. ⛔⛔ **`yhat_nmk_dem`, `yhat_nmk_gap` AND `sup_rec_E` ALL SHARE production's `eps_nmk`**
   (`au_pac.mod:3187` says so in its own comment). **The twin's container forbids one shock in two
   equations.** Use a **shared carrier** — the `AU_EPS_Q` pattern from M5 STEP D is the worked
   precedent. ⭐ **Do all three in the same tranche** so the carrier is built once.
3. ⛔ **`ln_N_nmk` IS HELD BACK TO PHASE D.** It reads `dln_lambdaN` (SUBST) so it is PARTIAL at
   best, **and it is the only IRF-moving row in the chain.**

### PHASE D — **THE FIDELITY GAINS. ⛔ ONE BATTERY EACH, NEVER BATCHED.**

⭐⭐ **This is where the twin actually gets better.** If time runs short, **D1 and D2 are worth more
than all of Phase B.**

| | change | why | risk |
|---|---|---|---|
| **D1** | **`AU_Q_GAP` reads the wrong capital stock.** `business_inv.mod:349` uses `log(AU_KB)` — **total** business capital — where production's accelerator (`au_pac.mod:2230`) reads **`ln_K_nm`**, non-mining. **The twin already carries it exactly as `AU_KB_NM`** (`supply.mod:423`). | a **one-symbol** fidelity gain in a live channel | IRF-moving; `lambda_kacc = 0.05` |
| **D2** | **`pi_w`'s mining-wage spillover.** `kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))` at **0.3908 × 0.02**, neither zero. Both names occur **zero** times in the twin while `AU_IB_M` and `AU_DLN_KM` are both live. | closes the `pi_w` PARTIAL found by the STEP 1 audit | IRF-moving; `pi_w` is a PAC host ⇒ **rule 12: every new term must be `param*var`** |
| **D3** | **The consumption rent leg.** `chi_csup*s_crent*(yhat_dw_gap − yhat_dw_gap(-1))`, live at `1 × 0.217552`, absent from the twin's consumption growth while `AU_YHAT_DW_GAP` is a live twin state. | closes `dln_c`'s PARTIAL, and `dln_c` feeds five other rows | IRF-moving |
| **D4** | **`ln_N_nmk` Tier A/B.** Production's `ln_n_level` is a four-sector composite whose non-market leg carries `share_n_nmk = 0.31`; the twin's employment host has **no non-market leg**. ⛔⛔ **THE MOTIVATION AS PREVIOUS DRIVERS STATED IT IS FALSE — I CHECKED THE ARTEFACT AND CORRECTED IT (see the note below).** | ⭐⭐ still the best-evidenced row, on the CORRECTED numbers | needs Phase C first; ⛔ **G12 keeps Tier C (the wiring into `ln_n_level`) OUT** |

⛔⛔ **D4's MOTIVATION, RE-MEASURED 2026-08-30 FROM `parity/equivalence_legs.csv`, AND THE PREVIOUS
DRIVERS WERE WRONG.** They say — and §1.-192 says — *"a spending increase RAISES unemployment in the
twin (`eps_g/unemployment_*`: certified −0.385, twin **+0.142**)"*. **The number `+0.142` appears
nowhere in the artefact.** What it actually holds:

| leg | certified | twin | verdict |
|---|---|---|---|
| `eps_g / unemployment_gap_pp` | **−0.384994 @Q6** | **−0.117094 @Q5** | `ATTRIBUTED(unported:employment)`, `biphasic FRAGILE` |
| `eps_g / unemployment_rate_pp` | −0.31466 @Q5 | −0.117094 @Q5 | same |

⇒ **THE SIGN IS RIGHT, NOT INVERTED.** The twin falls on a spending increase, as it should. Two
things are actually wrong, and they are different defects: **(1) the magnitude is ~30 % of
certified** (−0.117 against −0.385); **(2) the path is BIPHASIC** — the report shows `+0.10787@17`
beside `-0.11709@5`, i.e. **a late POSITIVE lobe production does not have.** That late lobe is
presumably where "+0.142" came from in some earlier vintage, and quoting it as *the* response
misstates both the size and the mechanism.
⭐ **This does NOT weaken the case for D4 — it sharpens it.** The missing non-market employment leg
is a plausible cause of a **too-small** response and of a **spurious late lobe**; it was never a
plausible cause of a sign inversion that is not there. **Pre-register D4 against −0.117 @Q5 and the
+0.108 @Q17 lobe, not against a sign flip**, or the step will be scored on a target that does not
exist. ⚠ **Withdraw the "+0.142" claim wherever you find it** — it is in the previous drivers and in
§1.-192.

⚠ **D4's Tier A/B alone will move nothing** — the object is built but not wired. That is expected and
is still worth landing: it is the last piece before the wiring becomes a one-line decision.

### PHASE E — if everything above lands
`ln_K_nm`, `ln_QN_m`, the sector VA chain (`ln_QN_ag`/`ln_QN_dw`/`ln_Q_*`/`ln_N_*`), `dln_k_nm`.
⛔ **`dln_k_nm` CARRIES G27 AND YOU MUST DECIDE IT:** production reaches non-mining capital by
**subtracting** mining from an aggregate; the twin already has it **directly and exactly** as
`AU_KB_NM`. STEP L2 measured the two forms are **NOT equivalent** (corr **+0.6904**,
`mean|diff| = 0.472 %/q` against an sd of 0.36–0.41, **means differ in sign**, because production
**fixes** I/K at 0.0209 while the twin's runs 0.0125–0.0296). ⭑ **Pre-authorised: KEEP `AU_KB_NM`,
the twin's exact object, and record `dln_k_nm` as the substituted form. NEVER LEAVE BOTH LIVE.**
⚠ **Sector VA and sector wages** (`dln_y_star_ag/dw`, `pi_w_m`, `pi_w_nmk`, agriculture/non-market/
dwellings VA) need **objects and data the twin does not have** — the pin's own `dln_y_star` note says
so. **Record the impossibility (3.1); do not build a substitute (§8).**

---

## §5 ⛔ HOW TO RUN

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
matlab -batch "run('dd_twin/run_pilot.m')"     # PILOT ONLY, ~2 min — THE diagnostic
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~20 min
python3 dd_twin/aux/diff_legs.py <before.csv>  # LEG VERDICTS, never totals
python3 dd_twin/aux/check_frozen_states.py --negative    # NOTE: --negative, not --neg
```
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED.** Poll for `dd_twin/<TAG>.done` — **the token, not the exit code.**
2. ⛔⛔⛔ **RULE 21 IS THE ONE THAT SAVES YOU: THE ABORT COUNTER IS LINE 2 OF THE BLOCK-CHECK SUMMARY AND IT IS THE ONLY LINE THAT CANNOT LIE.** ⭐ **Measured again on 2026-08-30:** an aborted block showed a green report token, `CHECK B: PASS` and a full fidelity table — **all of it the previous run's** — while line 2 read `:1`. **Read line 2 first, every single time.**
3. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `dd_twin/parity/equivalence_legs.csv` **before** launching; check the after-image's mtime beats the run's **start time**.
4. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** Evidence only if **newer than `<TAG>_pilot.log`**.
5. ⛔⛔⛔ **FRESH TAG PER LAUNCH, AND CHECK IT** (`ls dd_twin/<TAG>*`). ⛔ **A tag a BLOCK CHECK used POISONS a later battery** — `run_step.sh`'s abort grep globs `${S}_*.log`. Use a separate series, e.g. `DPb1` for block checks and `DPB1` for batteries.
6. ⭑ **ONE MATLAB AT A TIME.** Guards, greps, pin edits and adjudication are MATLAB-free — keep them **off** the critical path while a battery runs.
7. ⛔⛔⛔ **NEVER EDIT A `.m` OR `.mod` WHILE A BATTERY IS RUNNING.** A block file is an INPUT to a running battery, not an artefact of it. If it happens: **do not kill the run**, let it finish, **do not seal on it**, run a fresh pair.
8. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY.** They are **two encodings of one equation set**.
9. ⭑ **THE SEAL: run the tree TWICE and diff the WHOLE token block.** Two blocks differing only in the tag is the seal. ⚠ **Verify artefact mtimes AND abort counts too, or the seal is indistinguishable from an echo** (trap 33). ⭐ **The abort counter is NOT required to be zero — it must MATCH the baseline.** It is currently **1** in every run (`PF BATTERY: ABORTED`, one of Check W's three standing regressions, now **twelve** consecutive confirmations).
10. ⭑ **That token-block diff has isolated NINE consecutive steps to ONE line each** — the counts line. If more than one line moves, something you did not intend has changed.
11. ⚠ **A `tail -1` can capture a partial read.** ⭐ Measured: the pilot log's tail was a *different probe's* verdict. **Grep `PILOT GATE:` explicitly.**
12. ⭑ **`run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block** — ⛔ so **a block check can pass on a WARM dbase while the full pilot dies COLD.** ⭐ `consumption` is the exception; it loads the cold `dbase.mat`. **Always run the pilot before the battery.**
13. ⭑⭑ **`dyn_ols` PARSES THE `.mod`** — build histories **ABOVE** every `dyn_ols` call. ⭐ `supply.m` has **none** (its report says `estimated (dyn_ols): NOTHING`).
14. ⛔⛔ **IN A PAC HOST, EVERY NEW TERM MUST BE `param*var`.** `p1*p2*A`, `p*A/100` and `p*(A−B)` are all rejected. ⭐ **Check whether the equation IS a host** — demand aggregates, exports and the price ECM are not, which is why `AU_Q_NMK_DEM_L` writes nested products freely. **D2 touches `pi_w`, which IS a host.**
15. ⛔⛔⛔ **ADD THE NAME TO THE BLOCK'S `cherrypick(...)` LIST IN THE SAME EDIT AS THE EQUATION.** A ported equation can otherwise reach the joint model as a `varexo` with **every guard passing**. Check F's F3 is the backstop, not the method.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN** — `run_step.sh` reads every report with `tail -1`.
17. ⭑⭑ **ONE PARAMETER PER LINE IN A BLOCK REPORT.** `check_provenance.py`'s `VALLINE` regex is `^\s{2,}(name)\s*=\s*(value)` and matches only the **first** assignment on a line. ⭐ Packing two and three per line hid **four silent ports** on 2026-08-30.
18. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND KILLS AN `&&` CHAIN SILENTLY.** Verify a launch by its artefact.
19. ⭑⭑ **A CONTROL MUST BE MEASURED ON CODE, NOT THE PROSE DESCRIBING IT.** Strip `//` lines before counting **or editing**. ⭐ Prefer a **STRUCTURAL** control to a counted one — `count(...) == 2` once aborted a *correct* port.
20. ⭑⭑ **RUN A NEGATIVE CONTROL'S COUNT BEFORE WRITING IT INTO THE PRE-REGISTRATION.**
21. ⛔⛔ **A MATLAB ANONYMOUS FUNCTION CAPTURES ITS WORKSPACE BY VALUE.** A helper defined near the top of a block file **cannot see anything a later step adds to `dbase`**.
22. ⛔⛔ **NAMING AN OBJECT CAN ORPHAN ITS INPUT'S DECLARATION** — Dynare then refuses to preprocess. **Remove the declaration; never bypass with `nostrict`.** Check **per file**.

---

## §6 ⚙ THE GUARD-REPAIR RECIPES — **V, T and D BREAK ON EVERY PORT STEP. THIS IS NOT A BUG.**

Four consecutive port steps have broken exactly these three. **Budget five minutes, not an
investigation.** Baseline to return to: **`B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `Z`(36)/`U`/`W` FAIL.**

| guard | why it breaks | the fix |
|---|---|---|
| **V** provenance | every new parameter is a *silent port* until tagged in a block report | in the block's `fprintf(fid,...)` section: **one parameter per line**, each as `  au_x = %+.16g   <- production x`, under a header containing the word **PORTED** |
| **T** twin claims | every new comment making a falsifiable claim needs a verdict | `python3 dd_twin/aux/check_twin_claims.py` prints the exact `TRUE\|SUPERSEDED\|SCOPED  <file>\|<name>\|<hash>` line — append it to `dd_twin/aux/twin_claims_pin.txt` **with the measurement behind it**, not just the word TRUE |
| **D** shadowing | a new parameter name containing an existing one | append `<short><<long> \| EXPECTED \| <reason>` to `param_shadow_pin.txt`. ⚠ **The dangerous direction is SHORT-INSIDE-LONG** (`dyn_ols` resolves by substring) — I called that "harmless" once and was wrong. **Verify the reason from code**, e.g. "this block runs no `dyn_ols`". |
| **C** coverage | `coverage_inventory.csv` goes stale on any pin edit | the check **regenerates it itself** and says `commit it` — just re-run and commit |

⭐ **X's two OPEN items (`S4:hpac_structural`, `S4:beta_ct`) are BY DESIGN. Leave them.**
⛔ **Z, U and W FAIL at baseline. Do not "fix" them** — Z's 36 findings, `pf_monetary_irf`,
`tot_parking` and `PF BATTERY: ABORTED` are standing, adjudicated, and belong to STAGE 8d.

### §6.1 ⭐⭐ THE DOMINANT ERROR CLASS — the `blocker` column, **seven measured cases, both directions**
| # | case | text says | the VALUE says |
|---|---|---|---|
| 1 | `i_lh` | blocked by `i_10y` | `omega_lh = 1` ⇒ the leg is ×0 |
| 2 | `ph_eq` | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` |
| 3 | STEP E's P1 | `b_N`/`w_N`/`yf_N` read `i_N` | `w_N_ss = 0` ⇒ PORT |
| 4 | an earlier driver | `nfa_gdp` blocks `wealth_gap` | `kappa_nfa = 0` |
| 5 | `dln_ib_star_bar` | reads `yhat_au` | `lambda_hyst = 0` |
| 6 | `dln_ih_star_bar` | 3 legs blocked | `lambda_hyst = 0` kills 2 |
| 7 | `dln_Q_nmk_dem` | a **simultaneous cycle** | `theta_dem_nmk = 0` — **and the edge is a LAG** |

⭐ **AND THE INVERSE IS ALSO AN ERROR CLASS: a NON-ZERO coefficient can prove a leg MISSING.**
`dln_c` is PARTIAL because `chi_csup = 1` and `s_crent = 0.2176` are live; `pi_w` because
`kappa_spill × share_n_m` are. **Derive the verdict from values and ASSERT them, so a control fires
if production ever zeroes them rather than the row sitting at a stale class.**

⭑ **Trap 11's boundary:** write a structural zero **OUT** when both objects exist; **DROP** it only
when one cannot — and **a dropped leg makes the row `PARTIAL`**. ⭐ If you drop one, **guard the debt
structurally** so it fires when the missing object arrives (`supply.m`'s control 8b2-C3 is the model).

### §6.2 ⛔⛔ **"PRODUCTION'S PARAMETER NAME IS ABSENT FROM THE TWIN" IS NOT A DISPROOF**
Applied mechanically it would have caused **six false downgrades** on 2026-08-30. **The twin renames
and PRE-MULTIPLIES**: `lambda_i` occurs zero times yet `au_taylor_rho = 0.9576` is exact;
`au_taylor_pi_r = (1-lambda_i)*alpha_i_live` to 8 dp; `au_n_ygap_sr = b5_n/w_qn_nm`;
`au_binv_ygap = b3_ib/w_qn_nm`. ⇒ **test on VALUES against all 659 compiled twin parameters.**
Name-absence proves absence **only when no twin parameter holds the value either**.

---

## §7 ⛔ RECOVERY — **what to do when it breaks and nobody is there**

| symptom | do this |
|---|---|
| block check line 2 ≠ 0 | **the block ABORTED and every token below it is the previous run's.** `grep -iE "error\|ERROR:" dd_twin/<TAG>_block.log` — the preprocessor names the symbol and the line. Fix, **fresh tag**, re-run. |
| `Unknown symbol: <name>` | **trap 35.** The name is live in the JOINT model but **not declared in THIS block's `.mod`**. Declare it there (duplicating a declaration across blocks is normal and Check D adjudicates it). |
| pilot dies but the block check passed | **rule 12 — WARM vs COLD dbase.** The block check ran on the previous block's `dbase_updated.mat`; the pilot runs cold. The missing history is real. |
| a battery regresses a ratchet | apply **3.4** (port ⇒ disclose) or **3.5** (discretionary ⇒ revert). **Either way run `diff_legs.py` and name the legs** — `TOTALGAP` is NOT injective; two legs moving opposite ways leave it unchanged. |
| a gate wall fails | **3.6 — revert.** Then attribute with `run_pilot` and a per-leg switch, not another battery. |
| a run seems bit-identical to the last | ⚠ **that is a STALENESS signal before it is a finding, INCLUDING when it is the seal you wanted.** Verify artefact mtimes and abort counts (trap 33). |
| you edited a `.m`/`.mod` mid-battery | let it finish, **do not seal on it**, run a fresh pair. If the edit was report text only, **prove** it inert by comparing `mod_sha1`, do not assert it. |
| out of time mid-tranche | **revert the uncommitted edit** (`git checkout -- <files>`), leave the tree clean, and write the handoff. **A clean tree and a good handoff beat a half-landed tranche.** |

---

## §8 ⛔ WHAT IS NOT IN SCOPE, EVER
⛔ No re-estimation (that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **`dynare/` is READ-ONLY: never run, never written.**
⛔ **NO OBJECT SUBSTITUTED FOR A MISSING ONE.** This is stronger than "inert is not a reason to
refuse": **inertness never justifies a refusal, but IMPOSSIBILITY does, and a row may record only an
impossibility, never a preference.** It is what correctly refused `pQ_level_nm_cyc` (no VA deflator
in the twin's panel) and `ln_QN_cyc` (no five-way VA potential).
⛔ **Do not re-litigate the stop list (§3.9).**
⛔ **Do not tune the model back into a comparator band** — that would violate *"never impose a
stylised fact against a significant estimate"*.

---

## §9 ⭐⭐ THE HANDOFF — **write it as you go**

Maintain `research/model_build/dd_twin_port/dd_twin_m6_2026-08-30/DEEP_PUSH_LOG.md` and update it **after every landing**:

1. **What landed**, with the counts line before/after and the `mod_sha1`.
2. **What the legs did** — `diff_legs.py` output, verdict by verdict. Never a total alone.
3. **What got WORSE**, as prominently as what improved.
4. **Every refusal and every downgrade**, with the evidence — these are results.
5. **Anything you withdrew.** If a measurement refutes something published — including something you
   wrote earlier this session — **withdraw it in the record and say so.**
6. **What you would do next** and what is genuinely blocked.

At the end, **rewrite `research/sessions_archive/NEW_SESSION_PROMPT.md`** as the successor driver with the corrected
state, and add register entries under `research/open project issues.md` (§1.-207 onward).
⚠ **The register currently has a hole at §1.-202..204** — referenced by commits `662c0e94`,
`e5a18608`, `6d8b112b` but never written. **Recorded deliberately; do not backfill** — inventing
someone else's record is worse than the gap.

## §10 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** with
predictions, kill clauses and **a control shown to FAIL** — ⭐ check the test CAN move before you
pre-register it, **run** a negative control's count before writing it down, and **say which parts you
are NOT predicting**. **Record a kill as fully as a landing.** **Amend a mis-specified clause the
moment you find it — before the result, in the document, saying why.**
⭑ **Commit at every landable step. The human pushes.**
