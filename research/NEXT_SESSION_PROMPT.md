# ⛔⛔ NEXT SESSION — M6 STAGE 7, THE REST. Then STAGE 8, then STAGE 6.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 219 (aux 62) / exo 81 / param 547 | repo-head: e42bd9bf | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Invoke in a NEW session:** *"read and implement research/NEXT_SESSION_PROMPT.md"*

**Successor to `research/WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`**, whose `s_bar` step and STAGE 7
STEPS A/B/C are **DONE** (§1.-195, §1.-196). ⭑ **That file is NOT superseded as a record** — its
gates, its stage order and its §3.2/§3.3 work-lists remain binding and are referenced here by
section. `WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 and the standing
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` are live.

⛔ **READ §4 BEFORE TOUCHING ANYTHING.** Two of its four items were paid for in the last session
and both cost a wasted battery.

---

## §0 STATE — verify every line. Every driver in this series has had one stale by the time it was read.

| | value | how to re-verify |
|---|---|---|
| repo head | `e42bd9bf` (pushed) | `git log --oneline -1` |
| twin joint model | `endo 219 (aux 62) \| exo 81 \| param 547` | `build_joint` count line |
| Check C | **COVERAGE 69/377 = 18.3 %**; SUBST 19, PARTIAL 26, DDFORM 13, **UNADJUDICATED 250**, PORTABLE NOW 14 | `check_coverage.py` |
| Check B | MEAN(LIVE) **98.4 % / 98.3 % / sign 32-32** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **100** (pin 99), `INSIDE` **11** (pin 12), DEFECT 35, UNPORTED 65 | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` 2 OPEN; `Z`/`U`(8)/`W` FAIL, all pre-existing | the sweep in §4 |

⚠ **THE RATCHETS ARE FAILING AGAIN AND THAT IS DELIBERATE, NOT A REGRESSION TO CHASE.** `s_bar`
took both to their pins; STAGE 7 STEP C gave it back, **on a measurement**: mean `|twin − cert|`
across the nine dwelling legs improved **0.3712 → 0.3095 (a 17 % cut)** while the verdict counters
worsened. ⭐ **§1.-178 taught "read the VERDICTS, not the totals"; its converse is that A VERDICT
COUNTER IS NOT A DISTANCE MEASURE.** See §5 — it is the principal's, and it is one isolated line.

---

## §1 ⚖ GATES — all carried from `M6_STAGES_6_TO_8.md` §1 unchanged: **G2, G5, G6, G7, G10, G12, G13, G14, G16, G18.**

⭑ **G15 (the stage order) is PARTLY DISCHARGED**: `s_bar` and STAGE 7's first block are done; the
order **STAGE 7 → STAGE 8 → STAGE 6** stands and was re-verified last session with a corrected
instrument (§2). **G17 is CLOSED** — `s_bar` landed.

| # | question | ⭑ **DEFAULT** |
|---|---|---|
| **G10** ⚖ | ⭑⭑⭑ **STILL THE PRINCIPAL'S, STILL NOT TAKEN SILENTLY.** `DDFORM` rows can never become `PORT`, so `COVERAGE = 100 %` is unreachable as written. | Proposed **(a) done reads `PORT + DDFORM`**. Until ruled, `DDFORM` adds to nothing and no acceptance test may cite it. |
| **G19** ⭑⭑ **NEW** | **DOES A RATCHET BIND, OR DISCLOSE?** STEP C improved mean distance-to-certificate by 17 % and moved `TOTALGAP`/`INSIDE` the wrong way. | ⭑ **DEFAULT: DISCLOSE.** G6 and §1.-164's anti-scoreboard ruling both point that way, and the session took it. ⛔ **If the principal rules BIND, the row to revert is `au_ih_ceg` — one parameter, one line in `dwelling.mod`'s host.** Do **not** re-open it on your own judgement. |

---

## §2 THE MEASUREMENT THAT SETS THE ORDER — reproduce it, do not re-derive it

⛔⛔ **THE CLOSURE METHOD IN `M6_STAGES_6_TO_8.md` §2 IS UNDER-DESCRIBED AND A SESSION
REIMPLEMENTING IT FROM THAT TEXT GETS THE WRONG ANSWER.** Measured last session
(`STAGE7_SCOPING.md` §1): as literally written it returns **31** where the driver's own figure was
**38**, and adding SCC collapse alone returns **40**. ⭐ **Both fixes are needed:**

1. **Collapse strongly-connected components first**, then run the fixpoint over SCCs — a plain
   fixpoint can never admit a **simultaneous block**, and the sector accounts are one.
2. **Measure twin availability for production-EXOGENOUS names.** Treating an unknown name as
   available fails **optimistic** — it reports blocked rows as portable. ⭐ **Seven of the eight
   such names are ABSENT from the twin, every one a deflator LEVEL** (`p_C_level`,
   `p_C_star_level`, `p_IB_level`, `p_IB_star_level`, `p_IH_level`, `p_IH_star_level`,
   `p_M_level`); only `pi_w_gap` is present.

A working implementation is in `STAGE7_SCOPING.md` §1's method note. **Current counts:**

| stage | rows left | portable | binding blocker |
|---|---:|---:|---|
| **STAGE 7** | 62 | ⭐ **47** | `i_10y` LEVEL (closed ruling), the `b_*` belief VAR, `pi_c`/`rp_k` (spine) |
| **STAGE 8** | 84 | see `M6_STAGES_6_TO_8.md` §3.2 | G12 Tier C; G11's guard change |
| **STAGE 6** | 36 | **6 constructible, only 2 can ever be `PORT`** | ⛔ the spine |

---

## §3 THE WORK, IN ORDER

### 3.1 ⭐⭐⭐ FIRST — `tau_GST_gap`: A MILESTONE, ALREADY SCOPED, WITH ITS 100× QUESTION NAMED

It is **`pQ_nm`'s ONLY remaining MISSING belief state, worth 4.84 % of |h|** — the one row left in
STAGE 7 that moves **Check B** rather than only COVERAGE. Full scoping in
`research/dd_twin_m6_2026-08-28/STAGE7_SCOPING.md` §6. **Do not re-derive it.**

⭑ **IT IS A ZIMIC SPLIT AND PRODUCTION SAYS SO IN ITS OWN COMMENT** (§6 trap 1):

| law | file | form |
|---|---|---|
| **BELIEF** `var_tau_GST_gap` | `dynare/aux/aux_pQ_nm.mod:208` | `rho_tau_GST*tau_GST_gap(-1) + eps_tau_GST` — ⭐ **a PURE AR(1) reading NOTHING** |
| **LIVE** | `au_pac.mod:3345` | `+ alpha_tau*yhat_au(-1)`, the automatic-stabiliser leg |

`:3345`'s own comment: *"belief stays AR(1) → documented seam, no regen"*. **Port BOTH, to their
two homes.** The belief leg adds **no core dependency at all** — strictly easier than M4 STEP B's
`var_pi_m`, which needed `s_gap`/`s_gap_lag` already present.

Constants `[stated]`: `rho_tau_GST = 0.90`, `alpha_tau = 0.05`, `a_pQ_GST = 0.05`, frozen literal
`h_pac_pQ_nm_var_tau_GST_gap_lag_1 = 0.0144757242650596`. `alpha_tau` needs **NO bridge**
(`yhat_au` and `AU_Y_GAP` are both FRACTION).

⛔⛔ **THE OPEN QUESTION IS A 100× AND ITS TWO LIVE READERS DISAGREE.** `b_G`'s `w_c = 0.55` leg
implies FRACTION (else 1pp ⇒ 55 % of GDP); `pi_c`'s `alpha_GST = 0.05` **and** the satellite's own
`stderr 0.10` on `eps_tau_GST` imply PERCENT (else 1sd = a 10pp GST change). ⇒ **one of
`w_c`/`alpha_GST` is a DERIVED COEFFICIENT HIDING A 100** — the §1.-163/-164 class, which Check R
cannot catch. ⛔ **`b_G` is also a STAGE-7 row, so getting it wrong corrupts two equations in
OPPOSITE directions — a compensating pair, the hardest kind to find.**
⭐ **PRE-REGISTER PERCENT** (two of three readings, and the shock `stderr` is the least deniable),
**predict a Check B ratio in `(0.5, 2.0)` against the frozen literal, and let the run refute it.**
⛔ Reading the class off the ratio afterwards is tuning to the scoreboard.

### 3.2 THE FISCAL SECTOR ACCOUNTS — **PORTABLE AS BLOCKS**, confirmed by the SCC pass

`b_G` · `tau_G` · `w_G` is one simultaneous block and `tau_G_res` · `w_G_res` another; both are
**portable together and only together**. With them: `tau_F`, `tau_N`, `b_F`, `b_N`, `w_F`, `w_N`,
`tr_H_fisc`, `rev_res_gap`, `gov_debt_res`, `tau_CIT_gap`, `cp_gap`, and the four reporting-only
`yf_*` (G13: port last, still adjudicate).
⛔ `i_F`/`i_G`/`i_H`/`i_N` and `i_dep` **inherit `i_10y`'s PARTIAL** — see §3.4.
⭑ `cp_gap` is the sovereign premium and the AU half of `alpha_s_rlong`'s missing leg; landing it
does **NOT** unblock that leg (`i_10y_eh` is the closed ruling) — named so the next reader does not
re-hope.

### 3.3 THE HOUSEHOLD INCOME / WEALTH CHAIN — 47's remainder

`wt_H_real_gap` · `tr_H_real_gap` · `prop_H_real_gap` · `s_H_gap` · `yh_inc_agg` · `yh_dis_rep` ·
`fwstock_gap` · `to_gap` · `d2y_gap` · `DSR_gap` · `dep_inc_gap` · `BLR_hat` · `MAPI_hat` ·
`MAPU_hat` · `dy_bar_gap` · `dln_ib_star_bar` · `dln_ib_1` · `dln_ih_1` · `s_COE` · `pi_Q_dw` ·
`p_Qdw_level`.
⭐ **Most of these became portable ONLY because STEP A landed `i_lh`, `ph_gap` and `dln_ph`** — the
count went 38 → 47 without a single new data series. **Check the blocker column before assuming any
is still blocked, and read §4.3 before trusting it.**

### 3.4 ⛔ WHAT STAYS BLOCKED IN STAGE 7, AND WHY — do not re-open these

| blocker | blocks | class |
|---|---|---|
| `i_10y` **LEVEL** via `wacc` (**74.94 %**) | `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k`, the credit chain, `i_F/i_G/i_H/i_N`, `i_dep` | ⛔ **CLOSED RULING.** `i_10y` **IS** `i_10y_eh` (`chi_i10y_u = chi_i10y_pv = 0`) and `i_10y_eh` is R-B3 (§1.-89, KILLED at K6 §1.-101). ⭑ **NOT data — no search closes it and none should be attempted.** These can only ever be `PARTIAL`. |
| the `b_*` belief-VAR states | `pv_yh`, `pv_r_lh_gap` (⇒ `dln_c_star_bar`, `ln_C_star`, `ln_C`, `dln_ih_star_bar`) | **STAGE 8a** — the insulated belief VAR is a CLOSED item; these are its `pv_*` readers |
| `pQ_level_nm` / `p_IB_level` | `rp_k` | ⛔ **spine-blocked** (§1.-193) + a deflator LEVEL absent from the twin |
| `nfa_gdp` | `wealth_gap` | STAGE 6 |

---

## §4 ⛔ HOW TO RUN — **items 3 and 4 were paid for last session and each cost a battery**

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~12 min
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
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `equivalence_legs.csv` first and check the after-image's mtime is newer before believing any diff.
3. ⛔⛔⛔ **NEW — A `.done` TOKEN CAN OUTLIVE ITS OWN RUN, AND IT FAILS RATHER THAN PASSES.** `run_step.sh` removes the token at start and writes it at end, so when two invocations overlap the OLDER one writes a token **after** the newer removed it — and its contents (`PF BATTERY: ABORTED`, …) read like a catastrophe in the run **still executing**. ⭐ **THE TOKEN IS ONLY EVIDENCE IF IT IS NEWER THAN `<TAG>_pilot.log`.** Checking `[ -f <TAG>.done ]` is not enough.
4. ⛔⛔⛔ **NEW — `pgrep -x MATLAB_maca64` IS NOT A SAFE "IS A RUN FINISHED" TEST.** `run_step.sh` launches MATLAB **seven times sequentially**, so between legs there is **no MATLAB process at all** and `pgrep` reports "safe to launch" mid-run. ⭐ **Wait for MATLAB absent CONTINUOUSLY (60 s), or use a FRESH TAG per launch.** ⚠ **A traceback whose line number no longer matches the file is this class's signature** and is worth more than the error text.
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. A `build_dbase.m` change needs the full pilot.
6. ⭑ **ONE MATLAB AT A TIME** — but guards, greps, inventory work and adjudication are MATLAB-free and belong **off** the critical path.
7. ⭑ **Judge by report tokens, not exit codes.** The pilot log always carries **one** intentional abort (§1.-73).
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every stage boundary** and record both.
10. ⭑ A stage with no model change needs no battery — say so rather than running one for form.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`**, so a new regressor is a new `dyn_ols` dependency even when the estimate is only a comparator. Build histories **above** every `dyn_ols` call.
12. ⭑⭑ **Write a difference as TWO ADDITIVE REGRESSORS sharing one parameter**, never `p*(A − B)`.

---

## §5 ⚖ OPEN FOR THE PRINCIPAL — carried, and none of these is a session's to take

1. **G10, the definition of done.** Unchanged and still not taken silently.
2. ⭐ **G19 (§1) — do the ratchets BIND or DISCLOSE?** STEP C is the isolated test case: `au_ih_ceg`, one line.
3. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY.** Its 8d premise is measured wrong (7 reports differ, not 3) and **two tokens are VERDICT REGRESSIONS** — `pf_monetary_irf` *"TIER 1 STRUCTURAL WALLS PASS; 8 of 8"* → *"STRUCTURAL MISS"*, `tot_parking` *"ALL WALLS PASS"* → *"WALL FAILURE"*. `git diff HEAD` on both shows **only the run stamp changed**, so they pre-date the last two sessions and were never attributed. **Re-freezing would make them the new baseline and destroy the evidence that they ARE regressions.** ⇒ re-freeze **only together with an adjudication of those two**.
4. **G16's data search** — ABS 5204 T45/46, or GOS by industry to complete the income approach (COE T48 and CFC T47 are already in the repo). **Worth ~85 equations**; a human with a browser closes it. ⛔ **Do not proxy.**

## §6 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 are binding. **17–20 are new and were paid for last session.**

17. ⛔⛔ **A CHECK PLACED ABOVE THE THING IT CHECKS IS NOT A CHECK.** A 100× guard read `dbase.AU_UC_H_GAP` forty lines before the history block that creates it. ⭑ **§1.-194's lesson in a second costume** — there a `dyn_ols` regressor built too late, here an **assertion**.
18. ⛔⛔ **TRAP 7 IS THE ONE MOST LIKELY TO BITE YOU, AND IT BIT THE AUTHOR WHO QUOTED IT.** Retiring `a_ih_uc_w` **aborted the entire phase-attribution run** because `phase_attribution.m` hardcoded it. ⭐ **WHEN A STAGE RENAMES OR RETIRES ANYTHING, GREP THE WHOLE REPO FOR IT — instruments, prose, README, pins — BEFORE the battery does.**
19. ⚠⚠ **AN INSTRUMENT CAN PARSE NOTHING AND STILL PRINT A CLEAN RESULT.** Control C1's regex expected `[name='…']` where the joint model writes `[blockname='',name='…']`, so it parsed **zero** equations and reported *"NONE"*. ⭐ **Its POSITIVE CONTROL caught it.** ⛔ **Every scan needs a case it must FIND, not only a case it must not.** Note also that variable names occur **inside** `h_pac_*_var_X_lag_1` parameter names — strip those first or every state looks read.
20. ⛔ **A CORRECTED NUMBER IN PROSE GOES STALE AGAIN AT THE NEXT PORT.** The RDP dimension line and the parity tallies were corrected for the `s_bar` vintage and were **wrong one stage later**; the pre-commit **Check I** gate caught the first and Check U the second. ⭐ **Fix prose numbers LAST, after the final battery of the session** — and rely on the mechanical gate, not on the warning comment, because the warning was present, correct, prominent and ignored by its own author.

## §7 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ No object substituted for a
missing one. ⛔ Tier C of the non-market block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT
RE-LITIGATED**, and this session adds one to watch: ⭑ **`i_10y`/`i_10y_eh` (R-B3) is the blocker on
the whole corporate credit chain and it is a RULING, not a data gap.**

## §8 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL**. Comparator bands are WARNINGS; gate
walls BLOCK. **Record a kill as fully as a landing, and report what got WORSE as prominently as
what improved.** **When a measurement refutes something published — including in this document —
WITHDRAW IT IN THE RECORD.** ⭑ **And do not stop for anything not on the stop list**
(`M6_LONG_RUN.md` §2).
