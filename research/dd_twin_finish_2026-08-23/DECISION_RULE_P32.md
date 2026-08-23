# DECISION RULE — PASS 32 (dd-twin STAGE 1, third and final attempt: PHASE)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or run of the third attempt.** ⛔ **NOT EDITED AFTER THE RUN.**
`DECISION_RULE_P30.md` and `DECISION_RULE_P31.md` are **not edited** (driver §0 non-negotiable 5).

---

## §0 ⛔ THE RULING THAT AUTHORISES A THIRD ATTEMPT — driver S-4 requires one, so here it is

Driver §0 **S-4** halts on *"the same stage fails twice with different approaches. Two failures is
data; a third attempt **without a ruling** is thrashing."* A third attempt **with** a ruling is
what §0's delegation provides for. **The ruling, taken on the evidence and recorded before the run:**

> **`C-a` — "every enumerated term must be load-bearing" — tests a property the model does not
> have and was never required to have.** PASS 31 voided three legs on it. The failing terms scored
> **exactly 1.0x**, i.e. dropping them changes the residual by nothing at all, because those terms
> are **identically zero on this shock**. The joint model's own equations say why, and they were
> read, not assumed:
> * `AU_IB_NM_O = res + au_binv_tar_const + au_binv_scale*AU_ELS_L(-1)` (`:693`)
> * `AU_IH_O    = res + au_dwl_tar_const  + au_dwl_scale*AU_ELS_L(-1)` (`:720`)
>
> Both O-targets read **only the exogenous effective-labour trend**, so they cannot respond to any
> shock — **and that is a RULED design, not a defect**: §1.-77 moved the demand channel *out of the
> O-target and into the host*, "which is where production puts it". The drop-one table confirms the
> host channel is the live one (`au_binv_ygap*diff(AU_Y_GAP(-1))` at **19,164,932x**).
>
> **A control that fires on a ruled design property is mis-specified, and the enumeration's
> completeness was never what it was measuring.** Completeness is established by **C-b** (the
> propagated error is 1.7x–17.4x the simulation's own floor) and **C-c** (the peak quarter, the only
> object ruled on, reproduces exactly on all four legs) — both of which passed on **all four legs
> in PASS 31**.

⚠⚠ **AND `C-a`'s 100x CUT VIOLATED MY OWN `K7`, WRITTEN ONE FILE EARLIER.** K7 forbids "a typed
absolute tolerance on a quantity whose achievable floor has not been measured". `a_pQ_pi_w *
pe_pq_pigap` scored **24.9x** — plainly load-bearing, plainly below a cut I typed without measuring
the distribution of drop-one ratios. **Second instance in two passes of a rule of mine naming a
number it had not earned**, and the first was the subject of the previous rule.

## §1 ⭑⭑⭑ WHAT THE FIRED CONTROL ACTUALLY FOUND, WHICH IS WORTH MORE THAN THE RULING

A third term scored 1.0x and it is **not** covered by the §1.-77 ruling:

```
AU_PIW_GAP = au_piw_ar_L1*AU_PIW_GAP(-1) + res_AU_PIW_GAP        (consumption_joint.mod:768)
```

The wage-inflation gap enters the **price target** at `a_pQ_w_w`, a weight **ported from
production's `a_pQ_w = 0.4367`** (§1.-73) — and it is an **AR(1) in its own residual with no
driver whatever**, at a persistence of **0.0117**, i.e. very nearly white noise. It contributes
**exactly zero** to every shock response the twin can produce.

A mechanical sweep of **every composite-target component in the twin** (`AU_HH_TARGET`,
`AU_IB_NM_TARGET`, `AU_IH_TARGET`, `AU_M_TARGET`, `AU_N_TARGET`, `AU_PQ_TARGET`, `AU_X_TARGET`)
finds **`AU_PIW_GAP` is the only autonomous one.** Every other component of every target reads at
least one other endogenous.

⚠⚠⚠ **THIS IS A LIVE INSTANCE OF THE BLIND SPOT `CLAUDE.md` NAMES FOR CHECK J IN ITS OWN WORDS**:
*"a loading ratio is not a variance contribution, so it catches 'the coefficient is orders of
magnitude too small' and **not** 'the coefficient is fine but the state never moves'."* Here the
coefficient is fine and the state never moves. Check J could not have caught it, Check T does not
ask the question, and **no twin guard asks it either.**

⚠ **Scope, stated so it is not overclaimed**: this is **not** "the twin has no wage→price channel".
Two other paths are live and measured — `AU_PQ_O` reads `AU_W` directly (the trend-ULC target,
§1.-75/-76) and the host carries `au_pq_ulc_sr*diff(log(AU_COE/AU_YER))` at **157,670x** on the
drop-one. What is dead is the **wage-inflation-gap component of the target**, specifically.

## §2 THE CONTROL, CORRECTED — and it is stricter, not looser

* **C-a' EXACT INERTNESS OR LOAD-BEARING.** For every enumerated term: either
  * the term is **EXACTLY zero on this shock** (`max|term| == 0`, machine zero, not "small") — in
    which case it is **NAMED in the report as an inert channel**, with its equation, because that
    is a finding and not a pass; **or**
  * dropping it moves the pointwise residual, and the report prints by how much.

  ⭑ **NO THRESHOLD.** The 100x cut is gone. A term that is small-but-nonzero (the 24.9x case) is
  reported with its ratio and is **not** a failure; a term that is *nearly* zero but not exactly
  zero is **not** granted the inertness exemption. **This is strictly more discriminating than
  100x**, because "exactly zero" is a far stronger claim than "under a cut I chose".
* **C-b PROPAGATION.** Unchanged: propagated error <= 1000x the leg's own **measured** pointwise
  floor. Measured in PASS 31: 1.7x / 10.7x / 1.7x / 17.4x.
* **C-c PHASE FIDELITY.** Unchanged: A0's peak quarter equals the shipped peak quarter **exactly**.
* ⭑ **C-d VERDICT ROBUSTNESS — NEW, AND IT IS THE ONE THAT PROTECTS THE ACTUAL RULING.** Perturb
  the forcing `r` by the leg's own measured floor at **worst-case sign** (`+floor*sign(r)` and
  `-floor*sign(r)`) and re-read **every arm's peak quarter**. If any arm's peak quarter moves, the
  solver floor is large enough to reach the verdict and **the leg is VOID**. No threshold: the
  perturbation size is the measured floor and the test is exact quarter equality.

A leg failing C-a', C-b, C-c or C-d is **VOID** and no ruling is taken from it.

## §3 ⚠⚠⚠ THE `[ENDOG]` FLAG IS DERIVED, NOT TYPED — a defect found in my own PASS 31 probe

PASS 31 classified each target component `[ENDOG]`/`[EXOG-ish]` from a **hand-typed array**. The
mechanical sweep shows two of them were **wrong**: `AU_PI_GAP` reads `AU_PQ` (the price PAC host)
and `AU_YH_RATIO` reads `AU_U_GAP`/`AU_Y_GAP` — both endogenous, both typed `0`. The verdict did
not change (consumption's dominant component `AU_HH_OCOR_L` was correctly flagged, at 86.1 %), but
**a hand-typed classification inside a probe is the restate-instead-of-derive defect this project
names as its dominant failure mode**, and it survived a pre-registered rule.

**PASS 32 DERIVES IT**: `[ENDOG]` means *the component's transitive reference closure, computed
from the joint model's own equations at run time, reaches a twin PAC host*. This is the idiom
`check_structural_claims.py` (Check E) already uses for production — a **transitive reader
closure** — applied in the other direction. The twin's PAC host set is enumerated from the `.mod`,
not typed.

⚠ **`AU_I_GAP` is the one deliberate exception and it is stated, not hidden**: on a *monetary*
shock the policy rate is the **impulse itself** (its peak is Q1), so its Taylor-rule feedback legs
are second-order for this exercise. It is reported with **both** its derived class and that note.

## §4 PREDICTIONS

⚠ **MOST OF THESE ARE CHEAP AND I AM SAYING SO.** PASS 31 already printed the arms and the sweeps,
and **nothing in the model changes between P31 and P32** — only the control clause and the derived
flag. Predicting the arms is therefore near-free and I claim no credit for P-1..P-4.

* **P-1** business investment classifies **(A) SPEED-EXPLAINED -> S-3**: certified Q11 is reached
  at `ec = 0.0848`, 70 % of the way from the twin's speed to production's.
* **P-2** dwelling classifies **(A)**: certified Q7 reached at `ec = 0.1827`, 22 % of the way.
* **P-3** consumption classifies **(C) STAYS BLOCKING AND RED**: Q10 unreachable; the target's
  lateness is 86.1 % `AU_HH_OCOR_L`, derived-`[ENDOG]`.
* **P-4** prices classifies **(C)**: Q5 unreachable at any speed in range; (B1) holds (target peaks
  Q27 >= Q5) but (B3) fails — `AU_PQ_O` at 99.9 % is derived-`[ENDOG]` (it reads `AU_W`, the wage
  PAC host).
* **P-5** Final split **2 (A) / 0 (B) / 2 (C) / 0 VOID**, therefore **ZERO DEMOTIONS**, therefore
  **no token changes and no shipped file edited**.
* ⭑ **P-6 — THE ONLY GENUINELY OPEN ONE. C-d holds on all four legs**: perturbing the forcing by
  the measured floor at worst-case sign moves **no** arm's peak quarter on **any** leg. This has
  not been measured and I do not know the answer. If it fails anywhere, that leg is VOID and the
  Stage-1 exit is reported incomplete for it.
* **P-7** The derived `[ENDOG]` closure reclassifies **`AU_PI_GAP` and `AU_YH_RATIO`** from the
  hand-typed `[EXOG-ish]` to `[ENDOG]`, and changes **no verdict**.

## §5 KILL CLAUSES

* **K1''** A leg fails C-a', C-b, C-c or C-d -> VOID, no ruling taken. All four void -> **Stage 1
  is reported FAILING** and the driver moves to Stage 2 (driver §0 non-negotiable 1: a stage that
  cannot pass its wall is reported failing, not helped).
* **K2** Any of the eleven battery tokens moves -> **S-1**: revert, halt, report.
* **K3** Check T, U, V or W goes red -> revert, halt, report.
* **K4** Three or more legs' A3 land **exactly** on certified -> STOP AND AUDIT before ruling.
* **K5** Anything written outside `dd_twin/probes/` and `research/dd_twin_finish_2026-08-23/`,
  except the single authorised edit in §6 -> revert.
* **K6** CLAUSE 10 (§1.-117): any solve's `relres` worse than pre-change by more than one order.
* **K7** (carried from P31, and it has now caught two of my own clauses) no criterion may be a
  typed absolute tolerance on a quantity whose achievable floor has not been measured. **C-a' and
  C-d carry no threshold at all; C-b and C-c are unchanged from a rule where they passed.**
* ⭑ **K8 — NEW.** If the `AU_PIW_GAP` finding turns out to be **already disclosed** somewhere in
  the register, the block report or `au_pac.mod`, it is **downgraded to a re-statement** and said
  to be one. A finding that was already known is not a finding, and claiming it would be the
  stale-claim manufacture in reverse. **This must be checked before it is written up.**

## §6 WHAT THIS PASS MAY AND MAY NOT CHANGE

**MAY**: rewrite `dd_twin/probes/phase_probe.m` and its report; write under
`research/dd_twin_finish_2026-08-23/`; and — **only if §2/(B) fires**, i.e. only if **P-5 is
refuted** — edit `dd_twin/parity/monetary_irf.m` to demote a leg and re-run parity 1.

**MAY NOT**: widen, re-scope or delete any wall; demote by any route other than (B); touch
production; touch `dd_twin/model/`, `dd_twin/gates/`, `twin_baseline.m`, any tolerance, default or
ratchet pin; **fix `AU_PIW_GAP`** — it is a *finding* this pass, and wiring a dead channel is a
model change that belongs in the debt ledger with a ruling of its own, not in a diagnostic pass;
commit, push, branch or stash.
