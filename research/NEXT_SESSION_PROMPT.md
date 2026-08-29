# ⛔⛔ NEXT SESSION — M6 STAGE 7 **STEP G**: THE `c_hat` LIVE-TARGET WIRING. It is an ARCHITECTURE step, not a port, and §3 tells you why. Then STAGE 8, then STAGE 6.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 275 (aux 63) | exo 100 | param 632`, `mod_sha1 400c7573e58a` | repo-head: 6928a6c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Invoke in a NEW session:** *"read and implement research/NEXT_SESSION_PROMPT.md"*

Successor to **STEP E** (fiscal sector accounts, §1.-198), **STEP F** (household income/wealth
chain, §1.-199) and **STEP H** (four financial rows, §1.-200) — all DONE and all **uncommitted**.
⭐ **All three are reproducibility-SEALED** (rule 9): two batteries each, 136 legs identical
run-to-run, token blocks differing only in the tag name. Earlier drivers remain the
record: `git show 6928a6c0:research/NEXT_SESSION_PROMPT.md`.
`WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`, `WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 and
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` are live — ⛔ **but see §2: that workflow now has THREE
statements this programme has measured to be false, and one of them is in the previous driver I
wrote myself.**

⛔ **READ §5 BEFORE TOUCHING ANYTHING.** Rules 14–16 are new and each one was paid for.

---

## §0 STATE — verify every line. Every driver in this series has had one stale by the time it was read.

| | value | how to re-verify |
|---|---|---|
| repo head | `6928a6c0` **+ an UNCOMMITTED STEP D+E+F tree** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 275 (aux 63) | exo 100 | param 632`, `mod_sha1 400c7573e58a` | `build_joint` count line |
| Check C | **COVERAGE 94/377 = 24.9 %**; SUBST 19, PARTIAL 56, DDFORM 13, **UNADJUDICATED 195** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **100** (pin 99), `INSIDE` **11** (pin 12), DEFECT 35, UNPORTED 65 | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **1 OPEN** (`S4:hpac_structural` — pre-existing, attributed, NOT re-pinned per G7); `Z`(38)/`U`/`W` FAIL, all pre-existing | the sweep in §5 |
| production guards | Checks **E/I/J/M/N/P**, appendix B and 4.8 all **PASS** | untouched; re-run if you touch `dynare/` |

⚠ **THE TREE IS DIRTY AND NOTHING IS COMMITTED. The human commits.** Three steps' work is
uncommitted: STEP D (`tau_GST_gap`), STEP E (27 fiscal rows), STEP F (23 household rows).

---

## §1 ⚖ GATES — carried: **G2, G5, G6, G7, G10, G12, G13, G14, G16, G18, G19, G20, G21.**

**G15 further discharged**: `s_bar` → STAGE 7 A/B/C → D → E → **F**; the order **7 → 8 → 6** stands.

| # | question | ⭑ **DEFAULT** |
|---|---|---|
| **G10** ⚖ | `DDFORM` rows can never become `PORT`, so `COVERAGE = 100 %` is unreachable as written. **STILL THE PRINCIPAL'S.** | Proposed **(a) done reads `PORT + DDFORM`**. Until ruled, `DDFORM` adds to nothing. |
| **G19** ⚖ | **DO THE RATCHETS BIND OR DISCLOSE?** ⭑ **STEPS D, E and F have now ALL failed to exercise it** — each moved `TOTALGAP` by zero, and E and F *could not* have moved it (§2). STEP C (`au_ih_ceg`, one line) remains the only test case. ⭐ **STEP G is the first step in three that WILL move it.** | ⭑ **DEFAULT: DISCLOSE.** |
| **G20** ⚖ | `tau_GST_gap`'s unit class is internally inconsistent *inside production* (six FRACTION readings to two PERCENT). Ported verbatim at D/E/F, never adjudicated. | ⭑ **PORT VERBATIM AND DISCLOSE.** M8. |
| **G21** ⚖ | `b_H` (`:3251`) subtracts a PERCENT from a FRACTION inside one bracket: `w_c*(yhat_au − (dln_c − g_c))`. Both classes MEASURED (§1.-198(6)). | ⭑ **SAME AS G20** — ported verbatim, each leg in its own production class. M8. |
| **G22** ⭑⭑ **NEW** | ⭐ **DOES THE PILOT GET A SECOND `consumption` PASS?** STEP G needs one and the reason is a genuine **CYCLE** (§3.2), not a placement mistake. This changes the pilot's shape. | ⭑ **PROPOSED: yes, option (C) of §3.2, with a cold-start-equals-warm-start acceptance test.** Principal's call. |

---

## §2 ⛔⛔ THREE MEASURED CORRECTIONS TO STANDING DOCUMENTS — read before re-scoping anything

1. ⛔⛔ **`M6_STAGES_6_TO_8.md` §3.1's acceptance clause is REFUTED** (§1.-198). It says *"Expect
   `TOTALGAP` to move — this is the biggest live block left."* The sector accounts **are** the
   biggest block left and are **NOT live in the twin**. Measured: **0 of 136 legs moved.**
2. ⛔ **`M6_STAGES_6_TO_8.md` §3.3's row *"`nfa_gdp` blocks `wealth_gap` — STAGE 6"* is WRONG**
   (§1.-199). **`kappa_nfa = 0` exactly**, a CLOSED item in CLAUDE.md's own list. `wealth_gap` was
   never STAGE 6's and **is now ported**.
3. ⛔⛔⛔ **AND ONE IN THE PREVIOUS DRIVER, WHICH I WROTE.** Its §3.2 says the `c_hat` re-mint
   *"IS A BELIEF-CORE CHANGE AND THE ONLY STEP IN STAGE 7 THAT MOVES CHECK B."* **It is neither.**
   Production's own comment (`aux/aux_consumption.mod:111–117`) and its Check J verdict
   (`aux/zero_loaded_verdicts.txt:16`) both say the income-composition legs are a **DOCUMENTED
   SEAM**: they live **only in the live `c_hat`**, never in the belief companion, and
   `h_pac_c_var_wt_H_real_gap_lag_1 = 0` on **both** sides. ⇒ **STEP G does not touch the belief
   core and does not move Check B. It moves `TOTALGAP`.** See §3.1.

---

## §3 THE WORK — STEP G, and it is the step that finally moves the IRFs

### 3.1 ⭐⭐⭐ WHAT STEP G IS, EXACTLY

Production's **live** consumption target `c_hat` (`au_pac.mod:2140`) carries four
income-composition legs the twin does not have:

```
+ beta_cl*(wt_H_real_gap(-1)   - yh_inc_agg(-1))
+ beta_ct*(tr_H_real_gap(-1)   - tr_H_fisc(-1) - yh_inc_agg(-1))
+ beta_cp*(prop_H_real_gap(-1) - yh_inc_agg(-1))
+ a_c_w  *(wealth_gap(-1)      - yh_inc_agg(-1))
```

⭐ **Every state on the right-hand side now EXISTS in the twin** — `wt_H_real_gap`,
`tr_H_real_gap`, `prop_H_real_gap`, `yh_inc_agg`, `wealth_gap` landed at STEP F;
`tr_H_fisc` at STEP E. **Their weights are live and substantial, measured from the compiled
model:** `beta_cl = 0.5134840981707649`, `beta_ct = 0.273475702191506`,
`beta_cp = 0.0937084573942923`, `a_c_w = 0.11933174224343678`.

⛔ **THE BELIEF COMPANION MUST NOT GAIN THEM.** That is a **Zimic split**, and it is production's
own design, not a simplification: `aux_consumption.mod` carries `wt_H_real_gap` as a **pure sink**
(no companion equation reads it) precisely because `yh_inc_agg` is **host-only**. The frozen
literal `h_pac_c_var_wt_H_real_gap_lag_1 = 0` and `zero_loaded_verdicts.txt:16` both record it as
**EXPECTED**. ⇒ wire the **LIVE** target only. ⚠ **If you re-mint the companion with these states,
you will diverge from production and Check B will tell you — but only after the fact.**

⭑ **RUN-RULE 12 APPLIES THROUGHOUT AND IS NOT OPTIONAL HERE.** Write each difference as
**additive regressors sharing one parameter** — `+beta_cl*wt_H … −beta_cl*yh_inc_agg` — never
`p*(A − B)`. With four legs sharing one `yh_inc_agg` term, the aggregate loading on `yh_inc_agg`
is `−(beta_cl + beta_ct + beta_cp + a_c_w) = −0.9800`, which is worth asserting explicitly.

⚠ **MEASURED API CONSTRAINT, already on file** (`consumption.mod`, 2026-08-20): *"the target
equation of a `pac_target_info` block may contain NOTHING but declared components"*. Each new
regressor must therefore be a **declared component** of the consumption target block.

### 3.2 ⛔⛔⛔ THE BUILD-ORDER CYCLE — SOLVE THIS FIRST, IT IS THE WHOLE DIFFICULTY

`consumption` runs at **PILOT step 3**; the states it must read are built in `fiscal` at **step
7f**. And the dependency is genuinely **cyclic**, not a placement mistake:

- `fiscal`'s household chain reads `AU_HH_COR` **and `AU_HH_OCOR_L`** — *consumption's own
  O-target* — plus `AU_PH_GAP`/`AU_IH_O` (dwelling 7a) and `AU_TAU_GST_GAP` (prices 7c).
- `consumption`'s target would read `AU_WT_H_REAL_GAP` … — *fiscal's* output.

⇒ **No single-pass ordering satisfies both.** And `dyn_ols` **parses the `.mod`** (rule 11), so
`consumption` cannot compile past its first call without those histories.

| option | verdict |
|---|---|
| **(A)** build the chain early in `build_dbase` | ⛔ **impossible on a fresh clone** — the chain reads `AU_I_LH`, `AU_I10Y_GAP`, `AU_IH_O`, `AU_HH_OCOR_L`, `AU_TAU_GST_GAP`, all *estimated block outputs*, not data |
| **(B)** reorder so `fiscal` precedes `consumption` | ⛔ **impossible** — `fiscal` needs `consumption`'s `AU_HH_OCOR_L`. That IS the cycle. |
| **(C)** ⭐ **a SECOND `consumption` pass after `fiscal`**, formalised in `run_pilot` | ⭑ **RECOMMENDED.** Honest, explicit, and testable. Needs G22. |
| **(D)** rely on the persistent `dbase_updated.mat` | ⛔⛔ **DO NOT.** It makes a fresh clone's first run differ from every later one — the silent-fragility class this repo's guards exist to catch. It would "work" on your machine and fail for the next reader. |

⭐ **THE ACCEPTANCE TEST FOR (C) WRITES ITSELF, AND IT IS THE ONE THAT MATTERS:**
`rm dd_twin/data/dbase_updated.mat` (a **COLD START**) must reproduce a warm start
**bit-identically** — same `mod_sha1`, same dims, all 136 legs identical. ⛔ **If you implement (C)
without that test you have not implemented (C), you have implemented (D) with extra steps.**

### 3.3 ⛔ WHAT STAYS BLOCKED IN STAGE 7 — do not re-open

| blocker | blocks | class |
|---|---|---|
| `i_10y` **LEVEL** via `wacc` (**74.94 %**) | `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k`, the corporate credit chain | ⛔ **CLOSED RULING** (R-B3), not data. `PARTIAL` only, permanently. |
| the `b_*` belief-VAR states | `pv_yh`, `pv_r_lh_gap` ⇒ `dln_c_star_bar`, `ln_C_star`, `ln_C`, **`dln_ih_star_bar`** | **STAGE 8a** — closed item |
| `pQ_level_nm` / `p_IB_level` + the seven absent deflator LEVELs | `rp_k`, `pi_c` | ⛔ **spine-blocked** (§1.-193) |

⭐ **`dln_ih_star_bar` is blocked on EXACTLY ONE LEG, not three** (§1.-199): `lambda_hyst = 0`
kills its `kappa_mort` and `kappa_ph_hyst` legs, leaving it exactly
`kappa_ih_inc*(pv_yh − pv_yh(-1))`. Sharper than the previous driver said.
⛔ **`nfa_gdp` is NOT on this list any more** — see §2 item 2.

### 3.4 AFTER STEP G — the remaining STAGE 7 rows, then STAGE 8

Once STEP G lands, STAGE 7's portable set is exhausted apart from the 8 spine/ruling-blocked rows
in §3.3. ⭐ **Re-run the closure before trusting any count** (§5 rule 14 and the method note in
`STAGE7_SCOPING.md` §1 **plus the two corrections in §5 rule 15**). Then **STAGE 8**
(`M6_STAGES_6_TO_8.md` §3.2, 84 rows + guard work), then **STAGE 6** (36 rows, expected mostly
BLOCKED on the spine).

### 3.5 ⭐ A PARALLEL TRACK THAT DOES **NOT** HIT THE CYCLE — 40 ONE-HOP ROWS

If G22 stalls, **STAGE 7 is not the only thing available.** A one-hop closure over the whole
inventory (shocks free, normalised names — see rule 15), **re-measured at the end of STEP F with
the four `b_*` belief-VAR rows already excluded**, returns **36 rows whose every read already
exists in the twin — of which STEP H took FOUR, leaving 32**, none of them in the `consumption`↔`fiscal` cycle: cheap AR(1)s, accumulators
and identities across `supply`, `mining`, `prices`, `wages`, `exports`, `financial` and `policy`.

⛔ **DO NOT TOUCH `b_g_gap`, `b_s_gap`, `b_yhat_dw_gap`, `b_yhat_us`** — the insulated belief VAR
is a CLOSED item and they are STAGE 8a. (They are already excluded from the 36.)

⭐ **THE FOUR `financial` ROWS ARE DONE — that was STEP H** (`tp`, `lev_nfc_gap`, `i_COE`,
`nfa_bar`, §1.-200). ⭑ The next clean cluster is `supply`'s labour/potential objects: `u_star_gap` `:2714`
(`rho_ustar` 0.97), `lfp_star_gap` `:3450` (`rho_lfpstar` 0.97), `ln_lambdaN_LR` `:2667`,
`dln_lambdaN` `:2673` (= `diff(AU_PROD_TR)`, since `ln_lambdaN` is `PORT`→`AU_PROD_TR`),
`dln_h_star` `:2720` (reads `AU_H_STAR_GAP`, `PORT`), `ln_pot_trend` `:2476` (reads only `g_y`).
⛔ **`dln_pop_bar` `:3333` is NOT one of them — see §3.6.**
⛔⛔ **AND NEITHER ARE `dln_lambdaN` `:2673` OR `ln_lambdaN_LR` `:2667`, WHICH LOOK CHEAPEST OF ALL.**
The twin's `AU_PROD_TR` is `AU_YSTAR_L − AU_NSTAR_L` — **measured trend labour productivity** —
where production's `ln_lambdaN` is **labour-augmenting technical progress**. The mismatch is
already measured (M6 STAGE 3 §9) and already recorded: the `rw_gap` pin adjudicates `AU_RW_L`
**SUBST** partly *because* `dln_prod` is substituted by `diff(AU_PROD_TR)`. ⇒ porting them adds
**SUBST, not COVERAGE**, and re-litigates a settled substitution. **Left unadjudicated deliberately
(§1.-200(5)).**

⭑ Sample of the rest, with their production lines: `dln_k` `:2366`, `ln_QN_cyc` `:2371`,
`cf_ibm_gap` `:2387`, `ln_K_m` `:2411`, `pi_w_m` `:2449`, `pi_w_nmk` `:2452`, `ln_pot_trend`
`:2476`, `ln_K_dw` `:2529`, `ln_IB_star` `:2593` (reads `dln_ib_star_bar`, ported at STEP F),
`ln_P_star` `:2614`, `g_dem_gap` `:2645`, `p_oil_usd_level` `:2651`, `dln_lambdaN` `:2673`,
`u_star_gap` `:2714`, `tp` `:2819`, `lev_nfc_gap` `:2842`, `nfa_bar` `:2941`, `dln_wdr` `:2956`,
`cn_gap` `:3088`, `dln_pop_bar` `:3333`, `lfp_star_gap` `:3450`.
⚠ Expect most to be **sinks** like STEPS E and F — run trap 25's grep first and predict accordingly.

### 3.6 ⭐ CHECK X's `AU_DPOP_BAR` DEBT IS PAID — AND IT IS A WORKED EXAMPLE OF THE RIGHT ANSWER

For many runs Check X S3 reported: *"`AU_DPOP_BAR` carries its PERCEIVED AR(1) into the joint model
as if it were the realized law and is NOT in the pin."* ⭐ **Adjudicated EXPECTED at the end of
STEP F, with a proof from BOTH production files**: live `au_pac.mod:3333` and the belief companion
`aux_employment_nm.mod` carry the **same law shape at the same `rho_pop = 0.5579`**, and the twin's
`employment.mod:249` uses that value tagged `// = rho_pop`. There is only ONE law, so no Zimic
rename is warranted — the `AU_PCOM_BAR` case exactly.
⛔ **So `dln_pop_bar` is NOT a portable row: it is already correctly present.** A dependency scan
would have offered it; the pin now says why not.
⚠ **The pin carries its own expiry:** re-verify if production ever de-syncs the two again — that is
precisely what happened for 25 days before §1.-55 — and ⛔ **the sibling `AU_PCOM_GAP` is the
OPPOSITE case and must not be pinned by analogy** (its belief and live laws genuinely differ, which
is why that one DOES carry a rename).

⭐ **Check X is therefore at ONE open item, `S4:hpac_structural`, and it is ATTRIBUTED rather than
inherited blind:** the `h_pac_*` exactly-zero count was **124 at committed HEAD `6928a6c0`** against
a pin of **100**, and is **125** now — so **124 of 125 predate this whole session**, the one new
entry is `h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1` (**STEP D's**), and **STEPS E and F added
none**. ⛔ **NOT re-pinned (G7)** — taking 100 → 125 would make a pre-existing 24-count drift the
new baseline and destroy the evidence that it drifted, the same reasoning that keeps Check W frozen.

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASS, NOW MEASURED SIX TIMES — READ THIS BEFORE SCOPING

> **`coverage_inventory.csv`'s `blocker` column is parsed from equation TEXT and does not read
> coefficient VALUES. It fails in BOTH directions.**

| # | case | text says | the VALUE says | cost / gain |
|---|---|---|---|---|
| 1 | `i_lh` (`STAGE7_SCOPING.md` §2) | blocked by `i_10y` | `omega_lh = 1` ⇒ leg is ×0 | freed the whole housing block |
| 2 | `ph_eq` (§1.-196) | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` | became a 3-row chain |
| 3 | ⛔ **STEP E's own P1** (§1.-198) | `b_N`/`w_N`/`yf_N` read `i_N` ⇒ PARTIAL | `w_N_ss = 0` ⇒ ×0 ⇒ PORT | **killed a pre-registered prediction** |
| 4 | ⛔ **driver §3.3** (§1.-199) | `nfa_gdp` blocks `wealth_gap` ⇒ STAGE 6 | `kappa_nfa = 0` | **a row was in the wrong STAGE** |
| 5 | `dln_ib_star_bar` (§1.-199) | reads `yhat_au` | `lambda_hyst = 0` | identically zero; PORT |
| 6 | `dln_ih_star_bar` (§1.-199) | 3 legs blocked | `lambda_hyst = 0` kills 2 | blocked on **one** leg |

⭐ **AND THE RULE THAT FOLLOWS, which STEP F used to predict its split EXACTLY (+11, as
pre-registered):**

> **`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**
> `BLR_hat`/`DSR_gap` read the `PARTIAL` `AU_I_LH` and are **PORT**, because `omega_lh = 1` makes
> that object numerically identical to production's. `i_dep` reads `i_10y` at a genuine
> `1 − omega_dep = 0.30` and is **PARTIAL**, and it propagates to `dep_inc_gap`.

⭑ **And its companion, §6 trap 11's boundary:** write a structural zero **OUT** when both objects
exist (`b_N`, `dln_ib_star_bar`, `alpha_wtH_u`); **DROP** it only when one cannot exist
(`i_lh`'s `i_10y` LEVEL, `wealth_gap`'s `nfa_gdp`) — and a dropped leg makes the row `PARTIAL`.

---

## §5 ⛔ HOW TO RUN — rules 14, 15 and 16 are new

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~20-60 min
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
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `parity/equivalence_legs.csv` first and check the after-image's mtime is newer before believing any diff.
3. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** It is evidence only if **NEWER than `<TAG>_pilot.log`**.
4. ⛔⛔⛔ **`pgrep -x MATLAB_maca64` IS NOT A "IS IT FINISHED" TEST** — `run_step.sh` launches MATLAB **seven times sequentially**, so the pid rotates and a young pid means a new STAGE, not a new run. **FRESH TAG per launch.**
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. A `build_dbase.m` change needs the full pilot.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps and adjudication are MATLAB-free and belong **off** the critical path. ⭐ STEP F cleared four guard failures and drafted two documents inside one battery's wall-clock.
7. ⭑ **Judge by report tokens, not exit codes** — and **diff the whole token block against the previous run's `.done`**. STEP E's only difference from `S7D6` was a `1.299e-15 → 1.181e-15` PF `relres`; STEP F's were **two** — a PF absolute `2.910e-11 → 2.183e-11` (machine noise) and `dwelling_block_report.txt` finally ending on a real token instead of prose (rule 16, an improvement).
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every stage boundary** and record both.
10. ⭑ A stage with no model change needs no battery — say so rather than running one for form.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`**, so a new regressor is a new `dyn_ols` dependency. Build histories **ABOVE every `dyn_ols` call** in that file — in `fiscal.m` that means above line 17, not merely "early".
12. ⭑⭑ **Write a difference as TWO ADDITIVE REGRESSORS sharing one parameter**, never `p*(A − B)`. ⭐ STEP G is four such differences sharing one `yh_inc_agg`.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.** **Verify a launch by its ARTEFACT** (`<TAG>_pilot.log` exists **and** MATLAB is up), never by your own echo.
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SIX CASES, BOTH DIRECTIONS.** See §4. Treat it as a hypothesis generator and **read the coefficient before acting on it.**
15. ⛔⛔ **NEW — THE PORTABILITY-CLOSURE METHOD IS UNDER-DESCRIBED IN `STAGE7_SCOPING.md` §1 IN *THREE* WAYS, NOT ONE.** Reimplementing from that text returns **22** where the right answer is **53**. You need: (a) collapse SCCs first; (b) measure twin availability for **NON-SHOCK** exogenous names only — **a shock is DECLARED at port time, not found**, and §1's own count of 8 is the non-shock ones; (c) **normalise underscores** when matching (`pi_w_gap` → **`AU_PIW_GAP`**, not `AU_PI_W_GAP`). ⭑ `iad` is a **ninth** non-shock exogenous name absent from §1's list, and it IS present.
17. ⛔⛔⛔ **NEW, AND IT COST STEP H A WHOLE BATTERY — A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.** `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS run (rule 5), so a read of a series an EARLIER block creates **succeeds in the block check and fails in the pilot**. STEP H read `dbase.AU_I_AU` from above the block that creates it; the block check passed, the battery died at PILOT step 4b and took `PILOT`/`PHASE ATTRIBUTION`/`EQUIVALENCE` with it. ⭐ **A GREEN BLOCK CHECK IS NOT EVIDENCE THAT THE PILOT WILL RUN.** And it is the same warm-vs-cold hazard that makes option (D) unacceptable in §3.2 — it arrived unprompted, one step later.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads every report with `tail -1`, so an appended section makes the token invisible to the summary — a self-inflicted stale-artefact. **Re-emit the token last** (STEP F does this in three blocks), or insert above it.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — none of these is a session's to take

1. **G10, the definition of done.** `DDFORM` can never be `PORT`, so `COVERAGE = 100 %` is
   unreachable as written. Unchanged since M6 opened.
2. **G19 — do the ratchets BIND or DISCLOSE?** ⛔ **Three consecutive steps have now failed to
   exercise it** (D, E, F all moved `TOTALGAP` by zero, and E/F *could not* have). STEP C
   (`au_ih_ceg`) is still the only test case. ⭐ **STEP G is the first step since C that will
   actually move a ratchet — decide before it lands, not after.**
3. **G20 and G21 — TWO candidate 100× seams *inside production*.** `tau_GST_gap`'s unit class
   (six FRACTION readings to two PERCENT) and `b_H`'s FRACTION-minus-PERCENT bracket. Both ported
   verbatim and unit-covariantly; neither acted on. **M8.**
4. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY — three unattributed token regressions.**
   `pf_monetary_irf` (*"TIER 1 STRUCTURAL WALLS PASS; 8 of 8"* → *"STRUCTURAL MISS"*),
   `tot_parking` (*"ALL WALLS PASS"* → *"WALL FAILURE"*), and `PF BATTERY: ABORTED` (first at
   `S7C`). ⭐ **STEPS E and F both confirmed all three UNCHANGED and added none.** Re-freezing
   would make them the new baseline and destroy the evidence that they ARE regressions.
   ⇒ re-freeze **only together with an adjudication of all three**.
5. ⭐ **NEW — G22: DOES THE PILOT GET A SECOND `consumption` PASS?** §3.2. It is the only honest
   way to close a **genuine cycle**, and it changes the pilot's shape.
6. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** `cp_gap` exists twin-side since STEP E. Production's
   `i_10y_eh = pv_i + tp + cp_gap` (`:2833`) while the twin's object is documented
   (`financial.mod:252`) as the analogue of **`pv_i` alone**. A genuine fidelity gain **and a LIVE
   change with IRF consequences** (it feeds `s_gap` and `AU_RKB_GAP`). ⛔ Not taken silently inside
   a port step. It does **not** unblock `alpha_s_rlong` — that is the closed R-B3 ruling.
7. **G16's data search** — ABS 5204 T45/46, or GOS by industry, to complete the income approach
   (COE T48 and CFC T47 are already in the repo). **Worth ~85 equations**; a human with a browser
   closes it. ⛔ **Do not proxy.**

---

## §7 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 and earlier drivers' 17–23 are binding. **24–28 are new.**

24. ⛔⛔⛔ **A ZERO COEFFICIENT MAKES A ROW PORTABLE, AND A TEXT-LEVEL DEPENDENCY SCAN CANNOT SEE IT.** §4, six cases. Its converse is trap 11's boundary: write the zero OUT when both objects exist, DROP it only when one cannot — and a dropped leg makes the row `PARTIAL`.
25. ⛔⛔ **A PORTED BLOCK CAN BE COMPLETELY FAITHFUL AND STILL CHANGE NOTHING — CHECK THE READER GRAPH *BEFORE* PREDICTING.** STEPS E and F ported **50 equations** at 1e-12 fidelity and moved **zero** of 136 legs, because nothing in the twin reads them. ⭐ **The five-minute grep — "is any of these names read by an existing twin equation?" — belongs in every pre-registration**, because it decides which instruments *can* move and therefore which predictions are falsifiable at all. It is also what licensed the sharper claim: a sink is **block-triangular**, so the prediction was "bit-identical", not "same verdicts".
26. ⛔⛔⛔ **NEW — A CONTROL WRITTEN IN THE SAME SITTING AS THE CODE IT GUARDS IS NOT YET EVIDENCE.** STEP F's CONTROL C3 **aborted the block twice, and was wrong both times in a different way**: first the CRITERION (a slope ratio is a poor proxy for stationarity), then the NEGATIVE CONTROL (de-trending by the mean leaves the slope unchanged up to floating point, so a strict `<` was a knife-edge that tripped on rounding). ⭐ **A negative control must fail for a STRUCTURAL reason, never a numerical one.** Third guard this programme has had to fix by running it.
27. ⛔⛔ **NEW — A NAME MATCH IS STILL THE MOST EXPENSIVE MISTAKE AVAILABLE, AND THE THIRD ONE ALMOST LANDED.** `business_inv.mod` already carried `AU_DLN_IB1 = diff(log(AU_IB_NM(-1)))` — the **NON-MINING** lag — where production's `dln_ib_1` lags the **AGGREGATE**. Ported as `AU_DLN_IB_AGG_L1`. ⭑ After `q_market_exag` and `AU_DLN_IB1`, assume every plausible-looking existing name is a different object until you have read its equation.
28. ⛔⛔ **NEW — WHEN PRODUCTION'S OBJECT IS STATIONARY AND THE TWIN'S IS A RAW TRENDING LEVEL, THE COUNTERPART IS THE EC GAP AGAINST THE BLOCK'S OWN O-TARGET — AND YOU MUST MEASURE HOW WELL IT DE-TRENDS.** STEP F's `ln_c_level`/`ln_ih_level` seams. `log(AU_HH_COR) − AU_HH_OCOR_L` works well (sd 0.2725 → 0.0427); **`log(AU_IH) − AU_IH_O` only 1.7×, with ~2.3 sd of residual drift**, because `AU_IH_O` is an ESTIMATED dd-target where production's `ih_hat` is a stationary PAC target. ⇒ `wealth_gap`'s housing-quantity leg carries more low-frequency content in the twin than in production — **a disclosed limit, one of its two grounds for `PARTIAL`**, not a defect to hide.

29. ⛔⛔ **NEW — WHEN A CONTROL SAYS "INERT", THE FIX MAY BE TO *INVERT* THE CONTROL, NEVER TO RELAX IT.** STEP H gave four rows the same *must-fail-if-inert* control; `AU_TP_GAP` returned `std = 0.000e+00` and aborted the block. **Both of `tp`'s drivers are dead on history in the twin** — `beta1_tp = 0` (Check J's founding case) and `AU_USTP_GAP` identically zero by its own pin, which literally names `tp` as its reader. ⇒ tp inherits the *"only a shock can open it"* status and its history is legitimately zero; the assertion now runs the OTHER way (`< 1e-12`), naming which upstream zero would have to change. ⭑ **What makes that defensible rather than a loosened test is trap 21's distinction: the zero is DERIVED FROM TWO INDEPENDENTLY ADJUDICATED ZEROS UPSTREAM.** A zero on a state that genuinely moves is still a failed port, and the other three rows kept their `> 0` controls.
30. ⛔⛔⛔ **NEW — RULE 2 IS NOT A FORMALITY; IT IS THE ONLY THING BETWEEN YOU AND REPORTING AN ABORTED RUN AS A PASS.** After STEP H's pilot aborted, `diff_legs.py` returned *"no leg changed — IDENTICAL"* and `pilot_gate_report.txt` still read `ALL PASS` — **both from artefacts the aborted run never rewrote.** ⭐ **Check the after-image's mtime against the run's START TIME, every time, before believing any diff.**

---

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ No object substituted for a
missing one. ⛔ Tier C of the non-market block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT
RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa = 0`, `lambda_hyst = 0`, `a_to_stamp = 1.50`,
`theta_cost = 0`, `beta_s_tot = 0.0003`, the insulated belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL** — ⭐ **and check the proposed test
CAN move before you pre-register it.**
**Record a kill as fully as a landing.** ⭐ STEP E's P1 was killed by its own adjudication and the
adjudication was **not** tuned back to fit; STEP F then predicted the same split **exactly**,
because the kill had been converted into a stated rule (§4). *That is what a kill is for.*
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself last session —
WITHDRAW IT IN THE RECORD** (§2 item 3 is mine).
⭑ **And do not stop for anything not on the stop list** (`M6_LONG_RUN.md` §2).
