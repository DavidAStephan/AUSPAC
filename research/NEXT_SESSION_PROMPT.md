# ⛔⛔ NEXT SESSION — FINISH STAGE 7, THEN RUN STAGE 8 END TO END. **NOTHING IN HERE BLOCKS ON A RULING.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 275 (aux 63) | exo 100 | param 636`, `mod_sha1 6c6ad151a220` | repo-head: 172480d5 CLEAN | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Invoke in a NEW session:** *"read and implement research/NEXT_SESSION_PROMPT.md"*

Successor to **STEP G** (§1.-201). ⭐ **The tree is CLEAN and pushed at `172480d5`** — the first
clean start in this series. `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`,
`WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 and `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` are live,
with the corrections in §2.

⛔ **READ §5 BEFORE TOUCHING ANYTHING**, and **§3.0 before scoping anything**. Rules 18–20 and traps
31–33 are new and each was paid for with a battery or a false result.

---

## §0.5 ⚖ THE GATES — **EVERY ONE HAS A PRE-AUTHORISED DEFAULT. DO NOT STOP FOR ANY OF THEM.**

`M6_LONG_RUN.md` §2 stop-list item 3 is the authority: *record a new gate row with a proposed
default, take the default, continue — and only stop if taking it would be irreversible or would
touch `dynare/`.* Nothing below is either.

| # | question | ⭑ **TAKE THIS AND KEEP GOING** |
|---|---|---|
| **G19** ⚖⚖ | Do the ratchets **BIND** or **DISCLOSE**? STEP G moved them (`TOTALGAP` 99→100, `INSIDE` 12→11). | ⭑ **DISCLOSE.** STEP G stays. ⛔ **If the principal has since said BIND**, the revert is one line — set `g7_refused = g7map(:,2)'` in `consumption.m`, or run with `AUSPAC_S7G_OFF=all` — and everything else in this driver is unaffected. |
| **G24** ⚖ | Is three-quarters of a composition tilt better than none? | ⭑ **KEEP THE THREE.** `S4:beta_ct` stays **OPEN** in `twin_structure_pin.txt` and is re-tried only when STAGE 8a replaces the pv chain. |
| **G25** ⚖ | `ln_c_level`'s `PORT` line is false. Land STEP G2, or demote to `PARTIAL`? | ⭑ **LAND G2** (§3.1). Demoting costs COVERAGE 94→93 and breaks Check C's ratchet, which G7 forbids re-pinning. |
| **G10** ⚖ | `DDFORM` can never become `PORT`, so `COVERAGE = 100 %` is unreachable as written. | ⭑ **Report `PORT` and `DDFORM` separately, as now.** Unchanged since M6 opened; it changes no work. |
| **G20** ⚖ | `tau_GST_gap`'s unit class inside production (six FRACTION readings to two PERCENT). | ⭑ **PORT VERBATIM AND DISCLOSE.** M8. ⚠ **But see §2.4 — its sibling G21 was WITHDRAWN when someone finally measured it.** If you have ten spare minutes, measure G20 the same way. |
| **G23** ⚖ | The one-lag seam in the live consumption target. | ⭑ **DO NOT FIX INSIDE A PORT STEP.** Record it; it is a live change with IRF consequences and deserves its own measurement. |

⭐ **ANSWERED, DO NOT RE-OPEN:** **G22** — no second `consumption` pass; measured, not ruled
(§1.-201(6)). ⚖ **WITHDRAWN: G21** — there is no 100× seam inside production's `b_H`.

---

## §0 STATE — verify every line. **Every driver in this series has had one stale by the time it was read, and the last five were caught by a GATE, not by a reader.**

| | value | how to re-verify |
|---|---|---|
| repo head | **`172480d5`, tree CLEAN** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 275 (aux 63) | exo 100 | param 636`, `mod_sha1 6c6ad151a220` | `build_joint` count line |
| Check C | **COVERAGE 94/377 = 24.9 %**; SUBST 19, PARTIAL 56, DDFORM 13, **UNADJUDICATED 195** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **100** (pin 99), `INSIDE` **11** (pin 12), DEFECT **37**, UNPORTED **63** | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **2 OPEN** (`S4:hpac_structural` pre-existing; **`S4:beta_ct` OPEN BY DESIGN** — a refused port is an unpaid debt); `Z`(40)/`U`/`W` FAIL | the sweep in §5 |
| production guards | Checks **E/I/J/M/N/P**, appendix B and 4.8 **PASS** | untouched; re-run only if you touch `dynare/` |

⚠ **`documentation/rdp/sections/S02_overview.tex` has now gone stale FIVE consecutive times** and the
gate caught it every time. **Every step that changes a parameter count must fix that sentence in the
same commit.** The file's own comment argues the honest reading: it is a derived quantity living in
prose, and only the gate has ever kept it true.

---

## §1 ⭐ THE PLAN — ordered, with the measurement that sets the order

STAGE 7's portable set is nearly exhausted. **The remaining programme is: finish 7, then STAGE 8
(the big one), then STAGE 6 (small and mostly blocked).** Do them in this order and stop at whatever
you reach — **each numbered step below is independently landable and independently committable.**

| # | step | rows | batteries | why here |
|---|---|---|---|---|
| **1** | **STEP G2** — `ln_c_level`'s three cash-flow legs | 1 eq | 1–2 | pre-registered, states present, and it makes a **false `PORT` line true** |
| **2** | **THE ONE-HOP TRANCHE** — ~36 rows, block by block | ~36 | 3–5 | the largest cheap COVERAGE gain left; §3.2 has the list |
| **3** | **STAGE 8a** — the `MINT` relation for the belief VAR | 12 | **0** | ⭐ **a guard change, so it RIDES NOTHING** (§1.-78) — no battery, do it while MATLAB is busy |
| **4** | **STAGE 8b** — the quasi-industries | ~40 | 3–5 | `ln_N_nmk` is the best-evidenced row in the programme |
| **5** | **STAGE 8c** — nominal shares + tilt satellites | 24 | 1 | mostly reporting-only; port last within 8 |
| **6** | **STAGE 8d** — the documentation and guard debt (U, W, I, X) | — | 0–1 | ⛔ **ONE JOB, not four** |
| **7** | **STAGE 8e** — the sweep, then the M7 driver | — | 2 | full battery **twice**, re-freeze the parity record |
| **8** | **STAGE 6** — trade | 36 (2 portable) | 1 | expected mostly `BLOCKED`; last for that reason |

⭐ **IF YOU GET ONLY TWO THINGS DONE, DO 1 AND 3.** Step 1 removes a false claim from the record;
step 3 costs no MATLAB at all and unblocks 12 rows that Check C structurally cannot pass today.

---

## §2 ⛔⛔ MEASURED CORRECTIONS TO STANDING DOCUMENTS — read before re-scoping anything

1. ⛔⛔ **`M6_STAGES_6_TO_8.md` §3.1's acceptance clause is REFUTED** (§1.-198): the sector accounts
   were **not live in the twin** — 0 of 136 legs moved. ⭐ **STEP G turned part of it live**
   (`AU_B_G` now reaches `c_hat`), so the clause is *conditionally* true for a reason it did not give.
2. ⛔ **`M6_STAGES_6_TO_8.md` §3.3's `nfa_gdp` blocks `wealth_gap` row is WRONG** (§1.-199):
   `kappa_nfa = 0` exactly; `wealth_gap` was never STAGE 6's and is ported.
3. ⛔⛔ **`M6_STAGES_6_TO_8.md` §3.2's STAGE-8d table quotes DEAD NUMBERS.** It says Check I claims
   *"50 exogenous, 50 shocks, 300 parameters; live 76/76/529"*. Live is **275 / 212 / 63 / 100 / 636**
   and Check I currently **PASSES**. ⭐ **Re-read every number in that table from the tools before
   acting on it** — the U and W items are probably stale in the same way.
4. ⛔⛔⛔ **`fiscal.mod:382`'s `[stated]` unit inference is REFUTED, and with it G21** (§1.-201(3)).
   Production's `ln_*_level` are **plain logs**; only the drift constant is %/q and it cancels
   (`au_pac.mod:71`, `:2353`). Eight 100× factors were removed. ⭐ **A gate row raised off an
   inference is not evidence** — G21 stood two weeks on one, and it was wrong.
5. ⛔⛔ **`check_coverage.py`'s own headline `PORTABLE NOW` is 5× too low.** It counts
   `blocker == 'NONE'` — the **text-parsed** column §4 documents as failing in both directions —
   and returns **9**. A one-hop closure over the reference graph, with rule 15's three corrections
   applied, returns **44** (§3.2). ⭐ **Do not scope from that number.** Fixing or annotating the
   guard's line is a cheap, real improvement and belongs in STAGE 8d.

---

## §3 THE WORK

### 3.0 ⛔⛔⛔ BEFORE ANY PORT STEP — THE FOUR-MINUTE PRE-FLIGHT THAT STEP G PAID FOR

Run all four. Each one has cost this programme a battery or a false conclusion.

1. **READ THE COEFFICIENT, NOT THE TEXT.** `python3 dynare/aux/model_facts.py <param>` for every
   coefficient in the row. A structural zero makes a "blocked" row portable and a live coefficient
   makes a "sink" live — **six measured cases, both directions** (§4).
2. **COUNT READERS *NOW*, NOT WHEN SOMEONE ELSE COUNTED.** `grep -c` the state in
   `dd_twin/model/consumption_joint.mod`. A sink is a property of a graph and **a port changes the
   graph** — STEP G's own "six sinks" claim was false because STEP G had just added a reader (trap 31).
3. **CHECK THE PARAMETER NAME FOR SUBSTRING SHADOWING** before you type it. `a_c_w` is a substring of
   `alpha_c_wb`, and Dynare's OLS parser resolves by `strfind`. One line of Python against
   `twin_model_object.json` catches it; Check D catches it only after a compile.
4. ⭐ **IF THE STEP WIRES MORE THAN ONE LEG, PUT IT BEHIND A PER-LEG SWITCH FROM THE START.**
   `AUSPAC_S7G_OFF` in `consumption.m` is the working precedent. The four probes that attributed
   STEP G's failure cost ten minutes; the batteries that failed to attribute it cost five.

### 3.1 ⭐ STEP 1 — STEP G2, ALREADY PRE-REGISTERED

`research/dd_twin_m6_2026-08-29/PREREG_M6_S7G2_HOST_CASHFLOW.md`, written and **not executed**.
Production's `ln_c_level` (`au_pac.mod:2134`) carries three LIVE legs the twin's host lacks, and all
three states landed at STEP F:

```
+ alpha_DSR*((DSR_gap - DSR_gap(-1))/100)                     alpha_DSR = -0.1006
+ alpha_dep*((dep_inc_gap - dep_inc_gap(-1))/100)             alpha_dep = +0.05
+ alpha_c_wb*(w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))        0.18 x 0.171875
```

⭐ **`AU_DSR_GAP` and `AU_DEP_INC_GAP` are read by NOTHING in the joint model today** — live states
with real production coefficients, sitting inert. That is Check J's class one level up, on a **live
host leg**, where neither Check J nor the twin's Check F looks.

⛔ **THE PREREG'S CONTROLS WERE WRITTEN BEFORE STEP G MEASURED THAT A FAITHFUL PORT CAN BE
EXPLOSIVE.** Amend it: **wire the three legs behind a per-leg switch and probe them one at a time
before landing all three** (§3.0 item 4). ⚠ `alpha_DSR < 0` on a **difference** of a persistent state
is a real stability question; if BK or PF fails, that is the leg to suspect first.
⭑ Write the differences **explicitly**, never as `diff()` — production writes the first two that way
itself, and §1.-73's `pac_host_probe` records that a second `diff()` in a PAC host crashes the
preprocessor. The host already carries two.
⭑ Units: production divides both by 100 ⇒ both are **PERCENT**; the twin's `AU_DSR_GAP` /
`AU_DEP_INC_GAP` are built on percent rate gaps, so **the `/100` carries over verbatim, no new bridge**.

**When it lands**, `ln_c_level`'s `PORT` line becomes true. Say so in `coverage_map_pin.txt` and
delete the ⛔ block above it — **that block is a live indictment and must not outlive its cause.**

### 3.2 ⭐⭐⭐ STEP 2 — THE ONE-HOP TRANCHE. **44 rows measured, ~36 available, and here they are.**

Reproduce the closure (do not re-derive it — rule 15):

```python
import csv
rows = list(csv.DictReader(open('dd_twin/aux/coverage_inventory.csv')))
names = {r['eq_name'] for r in rows}
done  = {r['eq_name'] for r in rows if r['relation'] in ('PORT','PARTIAL','SUBST','DDFORM')}
for r in rows:
    if r['relation'] != 'UNADJUDICATED': continue
    if not [x for x in r['reads'].split() if x in names and x not in done]:
        print(r['eq_name'], r['line'], r['n_reads'])
```
⭑ **Only equation-name reads count as blockers.** A shock is **declared at port time, not found**,
and a non-shock exogenous name must be checked against the twin with **underscores normalised**
(`pi_w_gap` → `AU_PIW_GAP`, not `AU_PI_W_GAP`).

**Take them in BLOCK batches, one battery per batch** — a batch that shares a `.mod` shares a
compile, and a battery costs ~20 minutes either way.

| batch | rows | notes |
|---|---|---|
| **supply / potential** | `ln_pot_trend` `:2476` (reads nothing) · `u_star_gap` `:2714` · `lfp_star_gap` `:3450` · `dln_h_star` `:2720` · `ln_nmk_resid` `:2479` · `dln_n_3` `:2749` | ⭐ **start here** — cheap AR(1)s and identities, and `ln_pot_trend` has **zero reads** |
| **prices / trade prices** | `p_oil_usd_level` `:2651` · `p_fuel_usd_level` `:2657` · `pcm_f_level` `:2620` · `ln_P_star` `:2614` · `pQ_level_nm_cyc` `:2220` · `def_p_IB_star_level` `:2313` · `def_p_IH_star_level` `:2320` | ⚠ check each against the **spine** block (§3.3) before starting |
| **investment / capital** | `dln_k` `:2366` · `ln_K_m` `:2411` · `ln_K_dw` `:2529` · `ln_IB_star` `:2593` · `cf_ibm_gap` `:2387` · `ln_QN_cyc` `:2371` | |
| **financial** | `s_LB_firms` `:2845` · `s_BBB` `:2848` · `rp_k` `:2777` | ⭐ **`s_LB_firms` + `s_BBB` are the two of three blockers left on the corporate credit chain** (§1.-200); landing both unblocks `i_LB_firms`/`i_BBB` next |
| **nominal / reporting** | `ln_MN` `:2912` · `ln_IBN` `:2917` · `ln_IHN` `:2919` · `dln_G_rep` `:2643` · `dln_y_star_dw_rep` `:2536` · `sup_rec_E` `:3124` · `ln_d_iad_e` `:3024` | reporting-only; cheap, and they still need a named twin equation to pass S2 |
| **gaps / demand** | `g_dem_gap` `:2645` · `x_gap` `:2964` · `cn_gap` `:3088` · `yhat_nonfarm` `:3144` · `pi_w_m` `:2449` · `pi_w_nmk` `:2452` | ⚠ `g_dem_gap` carries the **`AU_G_GAP` 100× question** already settled as *no faithful choice exists* (§1.-176) — read that ruling first |

⛔ **FOUR OF THE 44 ARE OFF-LIMITS AND FOUR MORE ARE TRAPS:**
- `b_g_gap`, `b_s_gap`, `b_yhat_dw_gap`, `b_yhat_us` — **the insulated belief VAR, a CLOSED item.**
  They belong to STAGE 8a's *guard* change, not to a port.
- `dln_lambdaN` `:2673` and `ln_lambdaN_LR` `:2667` — **look cheapest of all and add SUBST, not
  COVERAGE.** The twin's `AU_PROD_TR` is *measured trend labour productivity*; production's
  `ln_lambdaN` is *labour-augmenting technical progress*. Porting them re-litigates a settled
  substitution (the `rw_gap` pin adjudicates `AU_RW_L` SUBST partly *because* of it).
- `dln_pop_bar` `:3333` — **already correctly present** (§1.-199), pinned with a proof from both
  production files. A dependency scan will keep offering it; the pin says why not.
- `dln_wdr` `:2956` — **already REFUSED as a coverage row** (Check C S2, §1.-190): the twin's world
  demand is observed data with no law.

⚠ **`dln_c` `:2353` appears portable and belongs to STAGE 8b, not here** — it is the row whose
`(dln_c − g_c)` cancellation refuted G21, so port it *with* the quasi-industries and *with* that
measurement in hand.

### 3.3 ⛔ WHAT STAYS BLOCKED — do not re-open

| blocker | blocks | class |
|---|---|---|
| `i_10y` **LEVEL** via `wacc` (74.94 %) | `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k` | ⛔ **CLOSED RULING** (R-B3); `PARTIAL` permanently |
| the `b_*` belief-VAR states | `pv_yh`, `pv_r_lh_gap` ⇒ `dln_c_star_bar`, `ln_C_star`, `ln_C`, `dln_ih_star_bar` | **STAGE 8a** |
| `pQ_level_nm` / `p_IB_level` + the seven absent deflator LEVELs | `rp_k`, `pi_c` | ⛔ **spine-blocked** (§1.-193) |

⭐ **`pv_yh` is now the blocker that matters most.** It is why `c_hat` stays `PARTIAL` **and** one of
the two named reasons `beta_ct` could not be carried (§1.-201(2)). **STAGE 8a is no longer just a
coverage step — it is what would let G24 be re-tried.**

### 3.4 ⭐ STEP 3 — STAGE 8a, AND IT COSTS NO MATLAB

The insulated belief VAR is **12 equations, `au_pac.mod:2075`–`:2109`**, reproduced verbatim in
`dd_twin/blocks/belief_core_eqns.inc` — but **the core is never cherrypicked**, so Check C's S2 can
never resolve them and they sit `UNADJUDICATED` forever.
⛔ **Mapping them to the same-named JOINT equations is a CATEGORY ERROR**: joint `AU_YHAT_NM` is the
**LIVE** law (`:2278`), not `b_yhat_nm` (`:2075`).
⇒ **Build a `MINT` relation whose S2 resolves against `belief_core_eqns.inc`.** It is a guard change,
so it **rides nothing** (§1.-78) and needs **a negative control that FIRES**, exactly as `DDFORM` got.
⚠ `AU_G_GAP` and `AU_PI_M` have **no joint equation at all** — that is Check F's frozen pair, a
**different** fact, and must not be folded in.

⭐ **Do this while a battery is running.** It is the highest value-per-minute item in the programme.

### 3.5 STEPS 4–8 — read `M6_STAGES_6_TO_8.md` §3.2/§3.3 for the row lists, **and §2.3 above before you trust its 8d table.**

⭐⭐⭐ **`ln_N_nmk` IS THE BEST-EVIDENCED ROW IN THE REMAINING PROGRAMME** (§1.-192). Production's
`ln_n_level` (`:2196`) is a four-sector composite whose non-market leg carries `share_n_nmk = 0.31` —
the sector government spending drives. The twin's aggregate employment host has no non-market leg,
and that is the **measured** reason a spending increase RAISES unemployment in the twin
(`eps_g/unemployment_*`: certified −0.385, twin +0.142). ⛔ **G12 still holds — expect Tier C
`BLOCKED`** — but land Tier A/B and **score it on those two legs**.

**8d is ONE JOB, not four.** Checks U, W and I plus Check X's open items: fixing one alone makes the
section look current when it is not. ⛔ **Re-freeze Check W's parity record only together with an
adjudication of all three of its regressions** (`pf_monetary_irf`, `tot_parking`,
`PF BATTERY: ABORTED`) — STEPS E, F, H and G each confirmed the three unchanged and added none.

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASS, MEASURED SIX TIMES — READ BEFORE SCOPING

> **`coverage_inventory.csv`'s `blocker` column is parsed from equation TEXT and does not read
> coefficient VALUES. It fails in BOTH directions.**

| # | case | text says | the VALUE says | cost / gain |
|---|---|---|---|---|
| 1 | `i_lh` | blocked by `i_10y` | `omega_lh = 1` ⇒ the leg is ×0 | freed the whole housing block |
| 2 | `ph_eq` | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` | became a 3-row chain |
| 3 | STEP E's own P1 | `b_N`/`w_N`/`yf_N` read `i_N` ⇒ PARTIAL | `w_N_ss = 0` ⇒ PORT | **killed a pre-registered prediction** |
| 4 | driver §3.3 | `nfa_gdp` blocks `wealth_gap` ⇒ STAGE 6 | `kappa_nfa = 0` | **a row was in the wrong STAGE** |
| 5 | `dln_ib_star_bar` | reads `yhat_au` | `lambda_hyst = 0` | identically zero; PORT |
| 6 | `dln_ih_star_bar` | 3 legs blocked | `lambda_hyst = 0` kills 2 | blocked on **one** leg |

> **`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**
> `BLR_hat`/`DSR_gap` read the `PARTIAL` `AU_I_LH` and are **PORT**, because `omega_lh = 1` makes it
> numerically identical to production's. `i_dep` reads `i_10y` at a genuine `1 − omega_dep = 0.30`
> and is **PARTIAL**, and it propagates.

⭑ **Trap 11's boundary:** write a structural zero **OUT** when both objects exist (`b_N`,
`alpha_wtH_u`, `beta_ct`); **DROP** it only when one cannot (`i_lh`'s `i_10y` LEVEL, `wealth_gap`'s
`nfa_gdp`) — and a dropped leg makes the row `PARTIAL`.

---

## §5 ⛔ HOW TO RUN

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~20-60 min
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
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `parity/equivalence_legs.csv` first and check the after-image's mtime beats the run's **start time** before believing any diff.
3. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** It is evidence only if **newer than `<TAG>_pilot.log`**.
4. ⛔⛔⛔ **`pgrep -x MATLAB_maca64` IS NOT A "IS IT FINISHED" TEST** — `run_step.sh` launches MATLAB **seven times sequentially**. **FRESH TAG per launch.**
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. A `build_dbase.m` change needs the full pilot. ⭐ **`consumption` is the exception**: `consumption.m` loads the COLD `dbase.mat`, so its block check is genuinely cold.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps, adjudication and **STAGE 8a** are MATLAB-free and belong **off** the critical path.
7. ⭑ **Judge by report tokens, not exit codes** — and **diff the whole token block against the previous run's `.done`**. That diff is what caught STEP G's regression in one line.
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every stage boundary** and record both. Two token blocks differing only in the tag name is the **seal**.
10. ⭑ A stage with no model change needs no battery — say so rather than running one for form.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`.** Build histories **ABOVE every `dyn_ols` call** in that file.
12. ⭑⭑ **Write a difference as TWO ADDITIVE REGRESSORS sharing one parameter**, never `p*(A − B)`.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.** Verify a launch by its **artefact**, never by your own echo.
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SIX CASES, BOTH DIRECTIONS.** §4. Read the coefficient before acting on it.
15. ⛔⛔ **THE PORTABILITY CLOSURE NEEDS THREE CORRECTIONS** `STAGE7_SCOPING.md` §1 does not give: (a) collapse SCCs first; (b) measure twin availability for **NON-SHOCK** exogenous names only; (c) **normalise underscores** when matching. §3.2 has the working code.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads every report with `tail -1`. Insert above it, or re-emit the token last.
17. ⛔⛔⛔ **A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.** A green block check is not evidence that the pilot will run.
18. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY.** STEP G4 died at `WALL 1 = 6.742e-04 on AU_U_GAP` (wall 1e-6) because six factors left `fiscal.mod` and stayed in `fiscal.m`. ⭐ **The two files are TWO ENCODINGS OF ONE EQUATION SET; every equation edit is two edits.** `fiscal.m`'s control **E1/E1b** greps both — write the equivalent for any block you touch.
19. ⛔⛔⛔ **RULE 2's REAL FAILURE MODE IS A PROBE THAT ABORTS *AFTER* THE BLOCK HAS WRITTEN ITS ARTEFACTS.** STEP G's first negative control died on an undefined variable in its report section; `pilot_gate` and `monetary_irf` still read `ALL PASS` **with numbers bit-identical to the previous run**, which is exactly what made them convincing. ⭐ **Treat "bit-identical to the last run" as a STALENESS SIGNAL BEFORE it is a finding**, and compute a control's quantities **outside** any switch that can disable it — a control that cannot survive its own probe is not a control.
20. ⛔⛔⛔ **A FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT CAN BE EXPLOSIVE IN THE TWIN, AND ONLY A PER-LEG PROBE TELLS YOU WHICH LEG.** STEP G wired four tilts verbatim; three passed every wall and `beta_ct` alone drove consumption to −27.64 % @Q60. **The cause is never the coefficient — it is what the twin substitutes on the other side of the equation.** Use `run_pilot` alone (~2 min) as the probe; the full battery is not the diagnostic tool.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — **none of these blocks this session**; §0.5 gives every default

1. **G19 / G24 / G25 / G10 / G20 / G23** — see §0.5. All six have a default that keeps the session moving.
2. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY** — three unattributed token regressions. Re-freeze only with an adjudication of all three (STAGE 8d).
3. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** Production's `i_10y_eh = pv_i + tp + cp_gap` (`:2833`) where the twin's object is the analogue of `pv_i` alone. A genuine fidelity gain **and** a LIVE change with IRF consequences. ⚠ **STEP G raised the stakes**: `AU_CP_GAP` is downstream of `AU_B_G`, which STEP G made live, so this is no longer an isolated wiring question. ⛔ It does **not** unblock `alpha_s_rlong` — that is the closed R-B3 ruling.
4. **G16's data search** — ABS 5204 T45/46, or GOS by industry, to complete the income approach (COE T48 and CFC T47 are already in the repo). **Worth ~85 equations**; a human with a browser closes it. ⛔ **Do not proxy.**

---

## §7 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 and earlier drivers' 17–30 are binding. **31–33 are new.**

24. ⛔⛔⛔ **A ZERO COEFFICIENT MAKES A ROW PORTABLE AND A TEXT-LEVEL SCAN CANNOT SEE IT.** §4, six cases.
25. ⛔⛔ **A PORTED BLOCK CAN BE COMPLETELY FAITHFUL AND STILL CHANGE NOTHING.** STEPS E and F ported 50 equations at 1e-12 and moved **zero** of 136 legs. **The five-minute reader grep belongs in every pre-registration.**
26. ⛔⛔⛔ **A CONTROL WRITTEN IN THE SAME SITTING AS THE CODE IT GUARDS IS NOT YET EVIDENCE.** **A negative control must fail for a STRUCTURAL reason, never a numerical one.**
27. ⛔⛔ **A NAME MATCH IS THE MOST EXPENSIVE MISTAKE AVAILABLE.** After `q_market_exag` and `AU_DLN_IB1`, assume every plausible-looking existing name is a different object until you have read its equation.
28. ⛔⛔ **WHEN PRODUCTION'S OBJECT IS STATIONARY AND THE TWIN'S IS A RAW TRENDING LEVEL**, the counterpart is the EC gap against the block's own O-target — **and you must measure how well it de-trends.**
29. ⛔⛔ **WHEN A CONTROL SAYS "INERT", THE FIX MAY BE TO *INVERT* IT, NEVER TO RELAX IT** — but only when the zero is derived from independently adjudicated zeros upstream.
30. ⛔⛔⛔ **RULE 2 IS THE ONLY THING BETWEEN YOU AND REPORTING AN ABORTED RUN AS A PASS.**
31. ⛔⛔⛔ **NEW — THE READER GRAPH MUST BE RE-MEASURED AFTER EVERY STEP THAT ADDS A READER.** STEP G called six equations "sinks" *quoting STEP E's own measurement*, and `AU_B_G` had four readers and reached the live `c_hat` — **because STEP G had just opened that path.** A sink is a property of a graph, and a port changes the graph.
32. ⛔⛔ **NEW — A GATE ROW RAISED OFF AN INFERENCE IS NOT EVIDENCE.** G21 stood two weeks as *"a 100× seam inside production"*, reasoned from a unit inference that production's own declaration comment refutes in one line. It cost a real 100× in the twin, in eight places. ⭐ **Before deferring a seam to M8, spend five minutes reading the object's declaration.** **G20 is the remaining row of exactly this shape.**
33. ⛔⛔ **NEW — "BIT-IDENTICAL TO THE PREVIOUS RUN" IS A STALENESS SIGNAL BEFORE IT IS A FINDING.** A probe that changes a live coefficient and returns numbers identical to 16 significant figures has almost certainly not run.

---

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ No object substituted for a
missing one. ⛔ Tier C of the non-market block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT
RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa = 0`, `lambda_hyst = 0`, `a_to_stamp = 1.50`,
`theta_cost = 0`, `beta_s_tot = 0.0003`, the insulated belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL** — ⭐ **and check the proposed test CAN
move before you pre-register it.**
**Record a kill as fully as a landing**, and **amend a kill clause the moment you find it
mis-specified — before the result, in the document, saying why.** STEP G's diagnosis survived only
because that was done.
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself — WITHDRAW IT IN
THE RECORD.**
⭑ **Commit at every landable step.** The tree starts clean; keep it committable. ⛔ **The human
commits — do not commit, push, branch or stash unless asked.**
⭑ **And do not stop for anything not on the stop list** (`M6_LONG_RUN.md` §2).
