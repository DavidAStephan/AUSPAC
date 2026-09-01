# FINDINGS — THE `AU_PQ` SPLIT (stage **PQ1**), EXECUTED AND LANDED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin BEFORE: endo 330 (aux 65) | exo 115 | param 683 | ef004854ab30 -->
<!-- twin AFTER:  endo 333 (aux 67) | exo 116 | param 688 -->

Prereg: `PREREG_AU_PQ_SPLIT.md`, written before any edit. Spec: `../deflator_2026-09-01/DESIGN_AU_PQ_SPLIT.md`.
**Read §5 first if you are short of time: two of this stage's most useful outputs are a REFUTED
PREDICTION and a REFUTED CONTROL, both mine.**

---

## §1 WHAT LANDED

`AU_PQ_NM` (ABS 5206 T5 DFD IPD, the §1.-245(7) ruled substitute) is now **endogenous** and hosts
the price PAC equation. `AU_PQ` keeps the duties that ARE a CPI's (`AU_PIBAR`, `AU_PI_GAP`,
`AU_HH_DIR`) and gains production's own `pi_c` law (`au_pac.mod:3063`) as the new `AU_CPI`.
`AU_RW_L` and `AU_W_O` moved to the VA deflator. Five coefficients PORTED via `pprod`, never typed.

**Disclosed debts, unchanged:** `b_ECM_pc` DROPPED (no `p_M_ne_level` — verified, §0.1) ⇒ `pi_c`
lands PARTIAL · production's leg is `pi_m_ne`, the twin's is the composite `AU_PI_M` · **`AU_PI_M`
is a frozen varexo, so 21.62 % of the CPI's core weight cannot move on any shock**.

## §2 THE RESULT — TWO DISCLOSED FAILURES CLOSED

| instrument | E1A (before) | PQ1 (after) |
|---|---|---|
| ⭐⭐⭐ `pf_monetary_irf` | **DIRECTION leg FAILED — "a REGRESSION"** | **TIER 1 STRUCTURAL WALLS PASS** |
| ⭐⭐ `pf_e2_e3` | WALLS MISS | **ALL WALLS PASS** |
| shock battery TIER-1 structural miss | 13 legs | **10** |
| **DEFECT** (equivalence) | 33 | **28** |
| ATTRIBUTED-UNPORTED | 66 | 72 (`pQ` 3→6) |
| pilot gate / BGP walls / parity 1,3 / cutover | PASS | **PASS** |

⭐ **The PF monetary IRF is the cleanest evidence, because only one leg moved.** Prices went
`+0.0309 %/q @Q1 (sign FALSE)` → `−0.0104 %/q @Q9 (sign TRUE)`; rel-miss `1.3245 → 0.8907`. The
other **seven legs are unchanged to the 3rd–4th decimal**. A monetary tightening used to RAISE
prices on impact; it no longer does.

⭐⭐⭐ **AND THE REPO PREDICTED ITS OWN RESULT.** `equivalence_pin.txt:138` carried
`DEFECT | eps_s | cpi_inflation_qtr_pp | OPEN` — *"cert −0.5816 @Q1 vs twin +0.1855 @Q2 … its
impact response is small and wrong-signed … **Port item UP-pQ**"* — and `:139` said the
`policy_rate` defect *"inherits the worse Taylor input … the rule reacts to the wrong-signed twin
CPI"*. PQ1 is UP-pQ. The CPI leg went `+0.1854 → −0.0583` (right-signed) **and the policy-rate leg
flipped with it**, `+0.1830 → −0.1753`, exactly as the pin said it would.

## §3 THE COSTS, STATED PLAINLY

⛔ **A REAL REGRESSION.** `eps_pibar_au/policy_rate_ann_pp`: cert **+0.1505** @Q25; twin
**+0.0653 @Q19 (tiers 23)** → **−0.0552 @Q38 (tiers 123)**. The sign tier is now missed.
**Mechanism, attributable and already disclosed:** `AU_PIBAR` moves immediately on a target shock
while the CPI is now downstream — smoothed at `rho_pc = 0.6609` with 21.62 % of its core weight on
the FROZEN `AU_PI_M` — so `AU_PI_GAP` sits negative longer and policy eases. It is debt (3) of the
`.mod`'s own disclosure, arriving where it was predicted to arrive.

⚠ **BOTH CHECK-Z RATCHETS FIRED**: `TOTALGAP 99 → 100`, `INSIDE 12 → 11`. The driver §4 requires
"at or better than 99 / 12", so **PQ1 does not meet that bar and I am not pretending otherwise**.
The composition improved (DEFECT −5); TOTALGAP counts a `DEFECT → ATTRIBUTED` move as neutral and
the one `INSIDE → ATTRIBUTED` move as +1, which is `diff_legs.py`'s own warning that **TOTALGAP is
not injective**. The single leg that left INSIDE is `eps_pop_bar/dwelling_investment_pct`
(2.2885 → 2.3198, +1.4 %, rel-miss 0.055 → 0.069, a **tier-3 comparator** band), and its new
verdict is `ATTRIBUTED(unported:housing) · NEAR(chain)` — attributed by the instrument, so prereg
kill clause **K3 ("worse AND unattributable") does not fire**.

## §4 THE FALLBACK WAS RUN AND BOUGHT NOTHING — WHICH IS ALSO A MEASUREMENT

**PQ1b** (revert the wage half, keep the price block) was pre-registered for exactly this and was
run rather than reasoned about. It returns **IDENTICAL ratchets** — TOTALGAP 100, INSIDE 11,
DEFECT 28, UNPORTED 72 — and differs from PQ1 by **0 sign flips and 5th–6th-decimal drift**
(`+0.653466 → +0.653434`), with the same PF verdicts. ⇒ the wage half is **not** what moved the
ratchets, the fallback recovers nothing, and **PQ1 ships on fidelity**: production's `rw_gap` IS
the real PRODUCT wage.

⭐⭐ **AND IT KILLS THE STAGE'S PRE-REGISTERED BIGGEST RISK.** PREREG M4 measured the re-pointed
`AU_RW_L` anchor trending **+13.87 pp** across the sample against **+2.94 pp** on the CPI — 4.7×
worse, on a LEVEL leg, verbatim the §1.-188 refusal criterion. **It moved the battery by ~3e-5
relative.** M6 STAGE 1's ruling is confirmed a second time: **A HISTORY STATISTIC DOES NOT BOUND
AN IRF**, and refusing this leg on the trend alone would have been wrong.

## §5 ⭐⭐⭐ WHAT I GOT WRONG — KEPT VISIBLE

**(a) PREDICTION P7 IS REFUTED, AND SO IS THE DRIVER'S HEADLINE NUMBER.** I predicted coverage
`133 → 150 ± 12`; the driver claimed **"~+24 rows (35.3 % → ~41.6 %)"**. **Coverage is UNCHANGED
at 133/377.** Coverage counts **PORT ONLY**, and `pQ_level_nm → AU_PQ_NM` stays **SUBST**: the data
blocker is paid but §1.-245(7) rules the substitution PERMANENT — `dfd_ipd` is an EXPENDITURE
deflator and `pQ_level_nm` a VALUE-ADDED price. Every row unblocked by a VA deflator inherits that
or lands PARTIAL, and neither counts. **The "+24 rows" figure should be retired.** §3.1's own
framing — *"it is FIDELITY, NOT a coverage number"* — is the half that survives, and §2 is what
fidelity bought. Re-adjudicated in `coverage_map_pin.txt` where it will be read.

**(b) PREREG CONTROL A WAS MIS-DESIGNED, AND IT REFUTES MY OWN JUSTIFICATION.** I carried
`res_AU_PQ_C` on the argument that without it the BGP transition wall would break by ≥ 0.05 %/q.
**`bgp_coherence_probe.m:83` calls `twin_baseline` with `res_carry='none'`** — the probe carries NO
residual and never reads the carry set. Its three walls passed at 0.013/0.022/0.020 with nothing
carried. ⇒ the control I wrote **cannot discriminate**, and this was settled by READING THE CODE,
not by a run (§6's "some 'one run' questions are arithmetic"). The steady state was always safe for
the reason M2 gave: the weight nests sum to **exactly 1** and `AU_PI_M`'s mean is `pi_ss_au` by
construction. The carry is KEPT — on the §1.-118/§1.-120 doctrine that a standing wedge the model
does not represent is carried, `res_AU_PQ_C` carrying the §1.-245(7) ruled-open one — and the false
justification is **deleted from the code with the refutation left in its place**. A carried residual
is inert in any differenced exercise, so it only ever touched the LEVEL exhibits.

**(c) THREE SELF-INFLICTED BUILD FAILURES, each caught by a control and each left in the source.**
`PQ1-E` placed before `dynare()` so `pval` had no `M_` · `PQ1-E` firing on my own rounded
placeholders (`0.66` vs `0.6609`, 1.362e-03 against a 1e-03 threshold) · the provenance block
written after `fclose(fid)`.

**(d) MY COLLISION TEST WAS HALF A TEST.** I checked five candidate `au_pc_*` names against the 688
parameters the twin already had — all clean — and never checked them **against each other**. Check D
did: `au_pc_w_nm` is inside `au_pc_w_nmk`. Pinned on the established `nm/nmk` precedent.

## §6 ⭐⭐ THREE GUARDS WERE POINTING AT THE OLD HOST — AND ONLY ONE OF THEM CRASHED

Moving a PAC host silently invalidates every instrument that names it. This stage found three, and
the difference between them is the lesson:

1. **`build_joint_mce.m:140` ABORTED LOUDLY** — it splices `PE_MCE_<host>` beside `+res_<host>`, and
   the host was `AU_PQ_NM` while its residual was still `res_AU_PQ`. **That assert was the only
   instrument that could see it**: the backward model compiled, the pilot gate passed ALL, and every
   BGP wall passed, because nothing in the R0 path cares what a residual is called. Fixed by
   RETIRING the name `res_AU_PQ` rather than recycling it for the CPI — recycling would leave
   `twin_baseline`'s carry set, `tot_parking`'s T7-D ledger, two probe mirrors and three delete
   lists **silently pointing at a different object**. Nine files, enumerated in one edit (driver §6).
2. **⛔ `check_belief_fidelity.py:104` DID NOT CRASH — IT RETURNED A PLAUSIBLE NUMBER.** It mapped
   `pQ_nm` to host `AU_PQ` and parses `diff(log(<host>)) = ...`, which after the split still matched
   something: the NEW CPI law, which carries no `pe_*` component. It reported **"REPRODUCED weight
   FELL 88.55 % → 0.00 %, right-signed states 11 → 0"** — a catastrophic-looking regression that was
   **entirely instrument**. Repointed ⇒ PASS. **A guard that resolves to the wrong object and
   returns a believable number is worse than one that crashes.**
3. **`tot_parking.m` WALL T6 PASSED WHILE MEASURING THE WRONG THING.** It read `AU_PQ` while the
   unit elasticities it claims to test end-to-end are imposed via `AU_RW_L`, which had moved. The
   residual went `1.265e-04 → 3.267e-03` (25.8×, still inside the 5e-3 wall) — not a regression but
   the CPI-vs-VA wedge surfacing in a mis-targeted wall. Retargeted to `AU_PQ_NM`, **with the CPI
   figure retained beside it as the wedge diagnostic** so the retarget is not taken on trust.

## §7 THE RULE THIS STAGE ADDS

⭐ **THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
`diff`/`log` OF ONE.** `aggregate.m:348`'s `getendovar` splits the LHS on
`{'diff','log','(',')','+','-','*','/'}` and demands exactly one token, so `100*diff(log(AU_PQ))`
yields `{'100','AU_PQ'}` and the joint model comes out one equation short of its endogenous list.
The block compiled and cherrypicked cleanly first — the failure is at `build_joint`, not before.
Written into `prices.mod`; nothing in the repo recorded it.

## §8 UNBLOCKED, NOT DELIVERED — SCOPE KEPT

`p_IB_star_level` and `p_IH_star_level` are `omega*pQ_level_nm + (1-omega)*p_M_level`.
`coverage_map_pin.txt:556` records `AU_P_M_L` paying "HALF that debt", the other half being
"pQ_level_nm — the VA deflator the twin's panel has never carried". **This stage builds that half**,
so `pi_ib`'s and `pi_ih`'s dropped ECM legs stop being IMPOSSIBLE and become NOT-YET-WRITTEN. Also
now constructible: `pQ_level_nm_cyc`. ⛔ **None is built here** — each is a port with its own target,
history and controls. The `prices.m` ITEM C paragraph that read "the twin has NO VA DEFLATOR" was
corrected in place so the next session reads AVAILABLE WORK, not a closed impossibility.
