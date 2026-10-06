# NEXT SESSION — architecture deep dive: what is carried in what term, and the `ll`/`dd` solve

<!-- model-sha1: d80309afd0d0eab4a64b9939ea978bffd9b7bd2d | repo-head: 20dd1653 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Scoping doc for the session after register §1.-63. **Investigation, not implementation** — see
§7. Read this first, then the recovery commands in §5, then start.

---

## 1. Why this, why now

§1.-63 removed `-sigma_nm*(rKB_hat - rKB_hat(-1))` from `dln_ib_star_bar`: a stationary term
sitting in a trend accumulator, double-counting the user cost in the one object the pins, the RDP
and the nominal shares all report. The fix was one line and the battery passed clean.

But the *defect class* is architectural, not local. It exists because AUSPAC de-drifts everything
and therefore needs re-trending accumulators (`ln_IB = ln_IB_star + ln_ib_level`), where ECB-MC —
which works in levels with `diff(log(.))` in the equations — has **no such construct at all** and
so cannot have the bug. Two of the four star legs are still wrong (`ln_C_star`, `ln_IH_star`).

★ **The connection nobody has written down:** the `_star` accumulators *are* the merged Phase-0/3
scaffolding of the paused `ll→dd` conversion. `ln_IB_star = ln_IB_star(-1) + dln_ib_star_bar +
g_ib` is exactly the Fix-C construct. So the question "what belongs in a star leg?" and the
question "is AUSPAC `ll` or `dd`?" are the **same question**, and the §1.-63 defect is what it
looks like when the answer is left implicit.

★★★ **AND THE SCAFFOLDING IS LIVE, NOT DORMANT — found while writing this doc, 2026-08-20.** The
archived resume doc describes the six Phase-3 drift params as sitting at **0** *(that description
is [superseded])*. Measured against the compiled model they are all at **0.75 %/q**:

```
g_y 0.75 | g_c 0.75 | g_ib 0.75 | g_ih 0.75 | g_x 0.75 | g_m 0.75 | g_g 0.75
```

So every one of them has been flipped to `g_y`, the twelve consumers are actively subtracting a
real drift, and the star accumulators carry a genuine BGP trend rather than a placeholder. **The
`ll→dd` conversion is further along in production than any surviving document says.** Establishing
**when, in which commit, and under what adjudication** those six moved is a prerequisite for
everything below — §4.3 is not "is this half-built scaffolding a liability" but "this is load-bearing,
and what does it already commit us to".

## 2. Settled — do NOT re-litigate

Verify each against the source before relying on it, but do not re-open:

- **`ll → dl` does not fix the VAR instability.** REFUTED 3/4 lenses, 2026-06-06. The pure-VAR
  transition has `max|eig(T)| = 1.000000`, **zero** roots > 1; the −12% swing is a bounded
  resonant transient, not explosiveness. `ll→dl` cannot remove a root that does not exist. The
  cure was the insulated belief VAR (landed).
- **The genuine `dd` conversion is BK-terminal.** 2026-06-07: *every* genuine trending-target
  conversion breaks Blanchard-Kahn. Phase 5 Trade → `n_exp=6` via `tb_gap`/`nfa_gdp` going I(2).
  Belief-regen: 4 of 5 PAC hosts are `ll`-retentions; VA-price executed and verified BK-infeasible
  (the `dd` forward weight 0.6846 is ~100x the tolerated speed). **Root cause: MCE jumpers +
  unit-root accumulators = a tight saddle at `max|eig| = 1.08708`, and strong trending
  cointegration pushes a root past it.** Recorded conclusion: *"AUSPAC is fundamentally `ll`"*, and
  genuine ECB-MC `dl` needs a re-architecture (replace MCE jumpers with VAR-expectation; rework
  `nfa_gdp`), not an incremental phase.
- **Phases 0–3 ARE merged to main** and are bit-identical infrastructure: `g_tfp/g_pop/g_prod/g_y`
  (P0), the `de_level` FX PPP companion (P1), the `ln_G`/`dln_G_rep` scaffold (P2), and the
  keystone P3 — six per-component drift params `g_c/g_ib/g_ih/g_x/g_m/g_g` (documented as 0
  **[superseded]**; live at 0.75, see §1) plus **12
  consumers** de-drifted to `(dln_* - g_*_comp)`: `yhat_dom, iad, iad_e, b_F, b_G, b_H, dln_k,
  dln_k_dw, MAPU_hat, ln_x_level, ln_m_level, ln_G`. Left alone as drift-robust: `c_gap, ib_gap,
  ih_gap`.
- **Terminology has drifted between memories and must be pinned before use.** `project_levels_conversion`
  calls production `kind=ll`; `project_levels_vs_gaps_audit` calls it `kind='dl'`; the workplan uses
  `ll → dd`. **First deliverable is a definition table** — these are not interchangeable and at
  least one existing document is using the wrong label.

## 3. Question A — what is carried in what term

ECB-MC App E (wp3119, the coded DE block) shows a strict division of labour, read first-hand at
§1.-63:

| role | ECB-MC object | rule |
|---|---|---|
| the quantity | `DE_BU_ITR` | ONE variable: behavioural LHS, GDP component, nominal base, aggregate, capital-PIM input |
| the economics | `DE_BU_OITR` (`O`-prefix target) | user cost, permanent income, output — **all** long-run content |
| the dynamics | `de_ecm_pac_business` + PAC lags + `..._PAC_PE` | speeds, estimated |
| the trend | `DE_BU_OITR_T` | a **growth rate**, entering **only** the GN correction; a pure residual-driven random walk |

★ They *define* an endogenous user-cost trend `DE_T_BU_Y_Q_ITR = 0.95*lag + 0.05*dlog(desired K/Y)`
and **read it nowhere**; the used twin `_100` is a pure random walk. They had the object AUSPAC put
in its star leg and declined to wire it in.

**What to produce:** the same table for AUSPAC, per PAC block (c, ib_nm, ib_m, ih, n_nm, p), naming
for each: the quantity object, the target, the dynamics, the trend/GN carrier, and the reported
object — and flagging every case where one variable is doing two jobs. Specific things known or
suspected to be wrong:

- `ln_C_star` (`kappa_inc = 1` on `pv_yh`) and `ln_IH_star` (`kappa_ih_inc = 0.03`) still carry
  stationary content. **Is `kappa_inc = 1` a deliberate permanent-income statement or the same slip?**
  ECB-MC puts its permanent-income content (`DE_HH_EDIRL`, `DE_HH_EDIRP`) in the *target*
  `DE_HH_OCOR`, so there is no family precedent for the star-leg placement either way.
- AUSPAC discharges growth-neutrality **inside** the PAC block (`kappa_c_gn*(dln_y_star(-1)-g_y)`,
  and the analytical `kappa_pac_ib/ih/n`), which is the right place and mirrors ECB-MC's GN
  correction. Confirm no block carries GN in two places.
- `ib_hat` is a *gap* target at `sigma_nm` plus a `theta_kq` Tobin-q leg; ECB-MC's is a *level*
  target at **unit** elasticity. Different parameterisation, same topology. Is the split
  defensible per block, or is it porting residue?
- `sigma_ibm = 0`: mining investment is rate-inert, so the user-cost channel reaches 79% of BI.
  Intended or unfinished?

## 4. Question B — `ll`/`dd` and how the model is solved

**The mental model to recover and re-verify (Fix-C, deviation-anchored balanced growth):** Dynare
7.0 has no model-side deflator and `stoch_simul(order=1)` linearises around a **fixed** point, so
there can be no live growing fixed point. The construct is: growth companions carry the genuine
drift (`dln_X = g_X + cyclical`, **nonzero** SS — this is what makes it `dd`); I(1) accumulators
cumulate **only** the stationary part (`ln_X = ln_X(-1) + (dln_X - g_X)`, static residual exactly
0, eigenvalue modulus exactly 1); the BGP is reconstructed **offline** as `level + g*t`.
⚠ **Never put the drift in the level law** (`ln_X = ln_X(-1) + g_X`) → singular Jacobian.

**What to work out:**

1. **Where exactly does the saddle bind?** `max|eig| = 1.08708` was the pre-1.-57 number; the live
   HYBRID pin is now **1.093447126** and MCE **2.221546778**. The determinacy margin line in
   `check_bk` says 40.4% consumed, 13.77% of level left. **Re-derive which structural feature
   sets that ceiling** and whether the 2026-06-07 "trending cointegration pushes a root past it"
   verdict still holds at the current vintage — that verdict is 2.5 months and many promotions old.
2. **What would the re-architecture actually cost?** The recorded prerequisites are (a) replace MCE
   jumpers with VAR-expectation and (b) rework `nfa_gdp`. AUSPAC now ships REGIME=0 backward VAR as
   production, so (a) may be *already substantially true* in the production regime — is the
   BK obstacle only binding in R1/R2? **This is the highest-value question in the whole document.**
3. **The P3 scaffolding is load-bearing — what does it already commit us to?** All six drift params
   are at `g_y = 0.75` (§1), so the twelve consumers are actively de-drifting and the star
   accumulators carry a real BGP trend. Find the commit and the adjudication that moved them.
   Then: does that make the *representation* already partly `dd` while the archived docs still say
   `ll`? Does it change the §2 BK verdict, which was reached when they were 0? Recommend
   keep / finish / retire, with reasons.
4. **What does the `ll` representation cost in practice?** The 2026-06-15 audit scored ~62%
   levels with an ~80–85% ceiling and called AUSPAC *"economically a trending-levels PAC model
   wearing gap-model clothing"*, with ~20pp of the 38% gap being **notational** de-drifting whose
   dynamics are bit-identical. **Re-test that "bit-identical" claim** — §1.-63 is a case where the
   notation was NOT innocent.

## 5. Buried artefacts — recover these FIRST

Not in the working tree; the memories reference them as if they were:

```
git checkout 62161e78^ -- dynare/scratch_levels          # 36 Dynare-tested prototypes
git show c8313147^:archive/NEXT_PROJECT_levels_conversion_workplan.md   # 245 lines, master plan
git show c8313147^:archive/LEVELS_CONVERSION_RESUME.md                  # 186 lines, phase status
git show 3a1b4e6 bb580be 01c73a1 ff51773                 # the four merged phases P0-P3
```

⚠ **Recover to a scratch path, do not re-add them to the tree** without a decision — they were
removed deliberately (`62161e78`, `c8313147`).

Live and readable now: `research/audits_reviews/AUDIT_LEVELS_VS_GAPS_2026-06-15.md`,
`research/model_build/dd_twin_port/star_leg_audit_2026-08-20/`, register §1.-63.
Also referenced by the resume doc and worth locating: `BELIEF_REGEN_FINDINGS_2026-06-07.md`.

## 6. Traps

- ⚠⚠⚠ **Reversion is not a test of whether a trend leg is clean.** Cumulate the forcing and ask
  whether you get a trend or a stationary gap. That is the §1.-63 lesson and it generalises.
- ⚠ **`max|SS| = 0` is the WRONG gate for `dd`** — growth companions have nonzero drift SS. And the
  workplan's global static-residual gate `max|evaluate_static_model| < 1e-8` is **empirically
  broken** on the unchanged good model (returns 5.83; `b_H`/`b_F`/`b_G` balance and the
  `piQ`/`ln_P_star` nominal-pin equations carry residuals by construction in a deviation-form PAC
  model). Do not paste it in.
- ⚠ Check E answers *does it contaminate dynamics*, never *is the reported quantity right*.
  `check_nl.m` gates the production-side closure; **`share_E_sum_nom`, the expenditure closure, is
  gated by nothing** and was registering the §1.-63 defect the whole time.
- ⚠ **`DYN_FLAGS` REPLACES the regime flag**; running the REGIME=1 gate last leaves MCE build
  artefacts that make the appendix checks fail spuriously — recompile R0 before items 7–8.
- ⚠ `check_gn_residuals` wants **CWD = repo root**; `make_shock_csvs` needs `-sd dynare`.
- ⚠ Never write `*/` in a `.mod` comment — it blinds Checks M and N.

## 7. Deliverable and constraints

A findings document in `research/architecture_deep_dive_<date>/` with a `model-sha1` stamp,
containing: (i) the pinned `ll`/`dl`/`dd` definition table, (ii) the per-block "what is carried in
what term" map with every dual-role variable flagged, (iii) an answer to §4.2 — whether the BK
obstacle is R1/R2-only at the current vintage — with evidence, and (iv) a keep/finish/retire
recommendation on the P3 scaffolding.

**`au_pac.mod` UNTOUCHED.** This is a read-and-measure pass. Anything IRF-moving is a separate,
principal-gated change with the full §3 battery. The two open star legs (`ln_C_star`,
`ln_IH_star`) are in scope to *adjudicate*, not to change.

Mark every claim `[stated]` / `[inferred]` / `[unverified]`. Several inputs here are 2–3 months
old and predate the §1.-57/1.-60/1.-61 promotions — **re-measure before relying on any of them**,
especially the eigenvalue ceilings and the "bit-identical" claim.
