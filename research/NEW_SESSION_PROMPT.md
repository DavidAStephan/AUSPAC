# ⭐⭐ NEXT SESSION — **A WALL FAILED FOR A REASON THAT IS ABOUT THE INSTRUMENT. FIX THE INSTRUMENT FIRST, ON ITS OWN EVIDENCE.**

<!-- twin: endo 317 (aux 65) | orig_endo 252 | exo 109 | param 684 | mod_sha1 96411c2ead07 -->
<!-- flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30, successor to "THE IDENTITY CHECK EXISTS NOW" -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THIS FILE REPLACES ITS OWN PREVIOUS VERSION.** That one's items **C and D are DONE and SEALED**
(§1.-216). What still holds from `research/DEEP_PUSH_dd_twin_M6_STAGE8.md`: **§5 (how to run), §6
(guard repairs), §7 (recovery)** — still accurate, not repeated here. Its §2 (the economics of
batching) and §3 (the pre-authorised defaults, including the STOP LIST §3.9) also still stand.

---

## §0 ⚠ THE TREE IS DIRTY AND DELIBERATELY SO

`CLAUDE.md`: *"Never commit, push, branch or stash unless the user asks. The human commits."*
⭑ §1.-211..-216 are COMMITTED and PUSHED (`fc2546a1`). The tree now carries ITEM E only.
⭑ The `.mod`/`.m` state matches the last battery pair (`NBT4`/`NBT5`) exactly.

---

## §1 STATE — **verify every line before trusting it**

| | value | how to re-verify |
|---|---|---|
| twin joint model | `endo 317 (aux 65) \| orig_endo 252 \| exo 109 \| param 684`, `mod_sha1 96411c2ead07` | `build_joint` count line |
| Check C | **COVERAGE 121/377 = 32.1 %**; SUBST 30, PARTIAL 60, UNADJUDICATED 139; **PORTABLE NOW 11** | `check_coverage.py` |
| Check B | MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0 | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| Check H | **PASS** — 154 residual-free eqs, 140 evaluated, 7 pinned, 14 NOEVAL | `check_identity_histories.py` |
| ratchets | `TOTALGAP` **99 (AT pin, 15 steps)**, `INSIDE` **12 (AT pin)**, DEFECT **34**, UNPORTED **65** | `check_equivalence.py` |
| guards | `B/C/D/F/H/L/R/S/T/V/Y` PASS; `X` **2 OPEN** by design; `U`/`W` FAIL; **`Z` FAIL at 37** | the §5 sweep |
| Check I | **PASS** — `S02_overview.tex` current, twelfth consecutive step | `check_paper_dims.py` |

⛔ **Check Z is 37 and is NOT to be re-pinned** (G7). It has not moved since §1.-215.

---

## §2 ⭐⭐⭐ THE FIRST ITEM IS A REPAIR TO AN INSTRUMENT, AND IT IS CHEAP

`pf_resid_twin.m:19-21` scales each equation's residual by *"the largest absolute value, over
t−1/t/t+1, of the endogenous variables that actually appear in it"* and guards the degenerate case
with `S(S == 0 | ~isfinite(S)) = 1`. ⛔ **That guard catches only EXACTLY zero.**

At §1.-216 a ported equation (`sup_rec_E`) whose three variables all sit at the solver's noise
level — none of them exactly zero — produced `relres = 2.600e-03` from an absolute residual of
**1.746e-10**, the solver's ordinary floor, **which the same line reports as `ok = true` for the
whole system**. `pf_phase2_probe.m:259` asserted, the probe stopped, and 170 lines of evidence
(LEG B, the terminal-condition table, LEG C, and `rb3a_probe` with them) were lost.

⭐ **This is §1.-95's artefact inverted.** An ABSOLUTE wall is meaningless on a HUGE-scale equation —
that is why §1.-94/-95 replaced it. A RELATIVE wall is meaningless on a NEAR-ZERO-scale one. The
twin now has equations small enough for the second half to bite.

**THE WORK:** widen the degenerate guard from `S == 0` to a **scale FLOOR**, so an equation whose own
variables sit at the solver's noise level is judged ABSOLUTELY rather than relatively.

⛔ **ARGUE IT ON ITS OWN EVIDENCE AND DO NOT LAND IT UNDER A PORT.** A change to a wall is exactly the
change that must not ride along with the thing it would let through. Pre-register it, pick the floor
from measurement (what IS the twin's noise level, per equation class?), and show a negative control:
**a floor loose enough to hide a real 1e-3 disagreement must fail.**
⭑ The row it unblocks is recorded verbatim in `coverage_map_pin.txt`, equation included:
`AU_SUP_REC_E = au_phi_sup_rec*(au_w_qn_nm*AU_EPS_Q + au_w_qn_nmk*AU_EPS_NMK);` — worth **+1
COVERAGE** and nothing else, so it is the *test case*, not the reason.

---

## §3 THE WORK AFTER THAT

### **A — `ln_N_nmk` (au_pac.mod:2501), the nmk chain's last row**
⭐ Its whole upstream chain is now live (`AU_DLN_Q_NMK` landed at §1.-216). ⛔ **It is the ONE
IRF-moving row of the chain** — it feeds `ln_n_level` at `share_n_nmk = 0.31` — so it gets **its own
battery, never batched** (§2 of the deep-push driver). It reads `dln_lambdaN`, a SUBST, so it is
**PARTIAL at best**; land it and class it honestly (default 3.2). ⛔ **G12 keeps Tier C — the wiring
into `ln_n_level` — OUT.**

### **B — the `AU_NMK_RESID` data-layer move. ⛔ THE PRINCIPAL'S CALL, NOT A PORTER'S.**
`supply.mod:723` still drops production's `- theta_dem_nmk*yhat_nmk_dem(-1)`, and `dln_Q_nmk_dem`
is still PARTIAL. ⭑ **The object now EXISTS** (`fiscal.mod` [D2]); what blocks the restore is that
`AU_NMK_RESID` is built in `fiscal.m`, so it is absent from a COLD dbase when `supply.m` runs.
**Route:** move `AU_NMK_RESID` and `AU_POT_TREND` into `build_dbase.m` beside their only input
`AU_NMK_TREND`, then relocate the nmk chain to `supply.mod`. **Cost: a DATA-LAYER change — the class
built and reverted at §1.-213 — for EXACTLY ZERO numerical content (`theta_dem_nmk = 0`) and one
coverage point.** `fiscal.m`'s CONTROL C-D4 fires the day someone takes it.

### **C — ⛔ `pi_ih` IS NOT A PORT, AND THE SCOPING IS DONE. DO NOT RE-DERIVE IT.**
§1.-217 re-derived it as this file's previous version asked. `p_IH_star_level` (:2319) has **exactly**
`p_IB_star_level`'s VA-deflator blocker, so that half is symmetric — but **`alpha_pih = 0.256` where
`alpha_pib = 0`**. The `alpha_pib*piQ` leg §1.-216 could OMIT as a true zero is here one of the
equation's LARGEST loadings, and the twin has no `piQ`: its single inflation rate is the
CPI-for-VA-deflator SUBSTITUTION at `coverage_map_pin.txt:99`. ⇒ **landing `pi_ih` means writing that
substitution at a LIVE 0.256 weight — a modelling decision, not a port, and the principal's.**
⭑ Whoever takes it should take the WHOLE question at once: `pi_m_ne` (:3042), `pi_m_e` (:3052) and
`pi_x` (:3081) all read `piQ` too, at `alpha_pm_ne`/`alpha_pm_e`/`alpha_px`. One ruling settles four
rows; four separate substitutions is how a disclosed weakness becomes an undisclosed one.

---

## §4 ⚠ STILL SOMEONE'S NEXT STEP — six carried forward, all still true

1. ⭐⭐ **`AU_IAD` AND `AU_IAD_E` ARE STRUCTURALLY EXOGENOUS** (`supply.mod:824`) — Check F's class one
   level down, and Check F cannot see it. Blocks `ln_d_iad_e`. **Worth its own step and a new Check F leg.**
2. ⚠ **`read_pin()` IS LAST-WRITER-WINS AND `ln_QN_gc_target` IS PINNED TWICE** (L119/L157). Both
   `PORT` today. **Make it blocking, from a clean tree.**
3. ⚠ **PRODUCTION'S `pcm_f_level` MAY CARRY A LATENT 100×**. Ported verbatim; `dynare/` is READ-ONLY.
   **The principal's call, and it is written down.**
4. ⭐⭐ **`AU_IB_NM_TARGET`'s ZIMIC WEDGE IS 14.9 % AND NOBODY OWNS IT.** Check H's largest pinned row;
   `AU_HH_TARGET` (1.8 %) and `AU_IH_TARGET` (1.1 %) are the same class and much smaller.
5. ⭐⭐ **THE TWIN'S ToT → UNEMPLOYMENT SIGN IS A 0.5 % NEAR-TIE.** `eps_tot_perm/unemployment_*` has
   `twin_lobe_ratio = 0.995` against `cert_lobe_ratio = 0.422`. **Fixing the leg means fixing WHY the
   lobes are tied, not chasing the sign.**
6. ⭑ **`AU_PCOM_GAP` is `CONVENTION` at rel = 1.00** — `consumption_joint.mod` defines it as the
   difference of two series `build_dbase.m:868` sets EQUAL, while `mining.m:300-317` deliberately
   gives it variation. Both halves justified in code and contradictory. **Recorded, not resolved;
   it belongs to whoever owns the mining PAC estimator.**

---

## §5 ⛔ THE TRAPS — carried forward, plus three this session earned

`DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§7 remain the reference. Still live: never write `ABORTED`
into a block report; never use MATLAB `contains` for a name control; *"it must move"* is the wrong
control for anything whose only driver is an unfired shock; **a tag differing only in CASE is not a
fresh tag**; `dq` is not a smallness test; **a NaN at t=1 in a window-gate list shifts the whole
sample**; **`pval` is useless above a block's own compile — use `pprod`**; **on a leg with
`lobe_ratio → 1` the reported sign is not a stable statistic**; **a comment asserting an invariant is
a falsifiable claim about the code.**

**Added 2026-08-30 (items C/D):**

14. ⭐⭐⭐ **BEFORE PORTING AN EQUATION, ASK WHAT ITS OWN SCALE WILL BE.** The twin's PF correctness
    test is RELATIVE, and an equation all of whose variables sit at the solver's noise floor will
    trip it however correct the port is. ⭑ **Check every variable in a new equation for an O(1)
    anchor.** At §1.-216 six of seven rows had one (`AU_YHAT_US`, `AU_YSTAR_L`, `AU_PIBAR`) and the
    seventh — a combination of two identically-zero shocks — did not, and it was the only one that
    failed. **This is checkable in seconds from the dbase, before the first edit.**
15. ⛔⛔⛔ **A MEASUREMENT YOU HAVE ALREADY TAKEN IS NOT EVIDENCE UNLESS YOU APPLY IT — AND THIS IS THE
    SECOND CONSECUTIVE STEP TO GET THE PARAMETER COUNT WRONG THIS WAY.** §1.-212(7) recorded it at D2
    (`au_g_y` already declared in four blocks); §1.-216(13) repeated it (FIVE of eleven names already
    declared at `supply.mod:283/296` — **lines read and quoted earlier in the same session**).
    ⭑ **Before predicting `param`, grep the other twelve blocks for every new name and subtract.**
    It costs one command and it has now cost two pre-registrations.
16. ⭐⭐ **A GUARD THAT READS A BUILD ARTEFACT IS STALE EXACTLY AS LONG AS THAT ARTEFACT IS.** Check D
    parses the COMPILED joint model, so it kept reporting a shadow pair after the rename until the
    blocks were re-run. ⭑ **Re-run the block before believing a guard's verdict on a name you just
    changed** — and prefer **renaming to pinning** whenever a clean sibling name exists
    (`au_piss_us` → `au_piss_au`), because a rename removes the hazard and a pin only records it.

---

## §6 NON-NEGOTIABLES — unchanged
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing**, with
predictions, kill clauses and **a control shown to FAIL** — and **run a negative control's count
before writing it into the pre-registration**. **Record a kill as fully as a landing.** **Amend a
mis-specified clause the moment you find it — before the result** — and then **honour the stopping
rule you wrote**.
⛔ **`dynare/` is READ-ONLY.** ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **The STOP LIST** (`DEEP_PUSH_dd_twin_M6_STAGE8.md` §3.9) stands.
⛔ **NO OBJECT SUBSTITUTED FOR A MISSING ONE** (§8). **Inertness never justifies a refusal;
IMPOSSIBILITY does — and §1.-216 adds the third case: a WALL does, and it is not the porter's call.**
⭑ **`documentation/rdp/sections/S02_overview.tex` MUST BE FIXED IN THE SAME COMMIT** as any step
that changes a variable, shock or parameter count. Current for **eleven** consecutive steps.
