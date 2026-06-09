# NEXT-SESSION HANDOFF — AUSPAC → ECB-BASE rebuild, Phase: fix HYBRID/MCE expectations (2026-06-07)

> ## ★ THIS PHASE IS RESOLVED (2026-06-07, commits `645fd92` + `04c6448` on `ecbbase-p0`)
>
> **The premise below was STALE.** REGIME=1 is **not** BK-broken: Dynare `check()` gives `n_exp=5`, max|eig|=1.087,
> order+rank verified (the `n_exp=6` predated the NFA fix `256b67e`). Two real issues were found & handled:
> 1. **Masked BGP-drift SS regression** (commit `37d5cd6` left `steady_state_model` inconsistent → REGIME=1/2 could
>    not compute a SS; REGIME=0's gate is blind to it). **FIXED** in `645fd92` (drift primitives + Fix-C de-drift of
>    the gap accumulators + `dln_G_rep` double-drift), REGIME=0 **bit-identical**.
> 2. **Full MCE is BK-determinate but IRF-CATASTROPHIC** on the trending-`dl` core (`yhat_au −4.1%`, `s_gap −99%`,
>    nfa diverging) — the forward UIP jumper sums the persistent (`λ_i=0.9576`) rate gap. Intrinsic, not a bug.
>
> **VERDICT (empirical):** full MCE is **not achievable** on trending-`dl` targets without a catastrophic IRF.
> Shipped end-state (`04c6448`): **VAR (REGIME=0) = production**; **O2 = the ECB-MC selective-MCE option**
> (`-DREGIME=1 -DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0`; SANE `yhat −1.41%/s_gap −0.39%` but observationally
> ≈ the VAR); **full MCE = a diagnostic-only regime**. (O1 = demote UIP only is NOT sane: `yhat −6.5%`.) `check_bk.m`
> rewritten = general BK + IRF-magnitude bound (O2 PASS, full-MCE FAIL). Gates: REGIME=0 `check_bk_var`; REGIME=1/2
> `check_bk` (default O2). Full write-up: memory `project_ecbbase_rebuild` + `ECBBASE_REBUILD_ROADMAP.md` STATUS block.
>
> **NEXT candidates:** P1 NFA-in-levels-share refinement · P2 supply/potential trending + deflator `dl` · the genuine
> levels-SS solve (incl. the deferred growth-neutrality cascade on `dln_*_star_bar`/`dln_pop_bar`) · paper write-up
> of the MCE verdict & the 3-regime IRF comparison. `main` UNCHANGED (legacy `edim==5` hybrid).

---

Paste the "READY-TO-PASTE PROMPT" at the bottom into a fresh session. The rest is the detail it points to.
(NB: the prompt below is now HISTORICAL — see the RESOLVED banner above.)

---

## 0. ONE-LINE STATUS

AUSPAC now has a **working, BK-safe, balanced-growth-consistent trending-levels-target `dl` model with VAR-based
expectations** (REGIME=0), on branch **`ecbbase-p0`**. `main` is untouched (legacy REGIME=1 hybrid, the old production
model). **Next phase: re-establish the HYBRID/MCE forward-looking expectations (REGIME=1/2) on top of this new VAR-`dl`
core** — currently REGIME=1 is BK-broken (n_exp=6). This is the genuinely-hard expectations work the user deferred until
the VAR-`dl` model worked.

Goal (standing): rebuild AUSPAC so the **ECB-BASE authors would not be surprised** by what they find. Coefficient policy:
**impose theory targets, estimate/calibrate the dynamics** ("nothing calibrated" rule is RETIRED).

---

## 1. WHAT TO READ FIRST (in this order)

**Repo-root docs (the rebuild story):**
1. `ECBBASE_REBUILD_ROADMAP.md` — ★ THE master plan. §0 corrected keystone, §0b P0-probe + FULL-P0 results, §1 target
   architecture, §2 phased roadmap (P-NEG1..P-FINAL), §3 BK-blocker resolutions, §4 reuse-vs-rebuild, §5 open questions.
2. `ECBMC_vs_AUSPAC_mechanics.md` — ★ the AUSPAC-vs-ECB-MC/FR-BDF comparison (PAC eq, expectations, the 3-way
   VAR/MCE/combination option, growth-neutrality, the solver, "how to email the authors"). §3 + §6 are directly relevant
   to the hybrid/MCE phase.
3. `PHASE0_FALSIFICATION_RESULTS.md` — ★ why the pure-VAR blew up (the +8.025 `pv_i_uip` loading from the near-unit-root
   belief rate `lambda_i=0.9576` through `(I-βΦ)^-1`); state-insulation does NOT cure it; the hybrid's MCE saddle is what
   tamed it. Read before touching the jumpers.
4. `BELIEF_REGEN_FINDINGS_2026-06-07.md` — the earlier (incremental) finding that genuine `dd` was BK-infeasible in the
   hybrid (the 3 showstoppers); superseded by the REGIME=0 approach but the BK mechanics are the same ones you'll fight.
5. `LEVELS_CONVERSION_RESUME.md` — the Fix-C mental model (growth companion carries drift; level cumulates only the
   stationary part), the gate recipe, the lessons. The `dl` idiom rests on this.

**Reference PDFs (`references/`):** `ecb-base.pdf` (ECB WP 2315, the target architecture — VAR-based expectations is the
documented default; MCE is an option), `ecb-mc.pdf` (wp3119, the PAC routine paper), `wp736.pdf` (FR-BDF, the original),
`FR-BDF-update.pdf`. `.scratch_refs/ecb_mc_equations.txt` + `ecb_mc_variables.txt` = extracted ECB-MC structure.

**Auto-memory (loaded each session via MEMORY.md; full files in
`/Users/davidstephan/.claude/projects/-Users-davidstephan-Documents-AUSPAC/memory/`):**
- `project_ecbbase_rebuild.md` — ★ the live blow-by-blow of THIS rebuild (every commit + finding). READ THIS FIRST of the
  memory files.
- `project_overview.md` — the ECB-BASE goal + coefficient policy.
- `project_belief_regen_ecbmc_dl.md`, `project_levels_phase5_trade.md` — the incremental-approach findings (gated; the
  BK showstoppers).
- `project_dl_migration_and_var_instability.md` — the pure-VAR bounded-resonance finding.
- `reference_bk_verify_toolchain.md` — the headless MATLAB/Dynare invocation.

---

## 2. CURRENT MODEL STATE (branch `ecbbase-p0`)

This session's commits (newest first), all on `ecbbase-p0` (branched from `main`):
- `37d5cd6` BGP-drift activation (balanced-growth consistency; reporting-only, bit-identical; fixed g_x=NaN).
- `256b67e` NFA stationary-residual fix (tb_gap from cointegrating gaps → nfa_gdp clean I(1)).
- `b29c68d` consumption + housing + employment → trending `dl` (EC to I(1) ln_QN/ln_QN_nm).
- `6c7218a` business-inv → trending `dl` (CES user-cost FOC on I(1) ln_QN_nm).
- `a0eb766` exports → trending `dl` (new I(1) ln_wdr world demand).
- `8a158be` REGIME=0 (VAR) committed default + its gate `check_bk_var.m`.
- `5d110ca` FULL P0 — fresh self-consistent h_pac + pv_* re-specified at `lambda_i_belief=0.1`.

**The model now (REGIME=0):** every PAC/ECM block error-corrects to a TRENDING I(1) target —
exports→`ln_wdr`, imports→`ln_d_iad_ne`, consumption/housing→`ln_QN`, business-inv/employment→`ln_QN_nm`,
VA-price→`pcm_aud_level`, deflators=Fix-C price levels. NFA (`nfa_gdp`) is a clean I(1) (GDP-internal trade-balance gap).
Balanced-growth-consistent offline (reals at `g_y=0.75`, employment at `g_pop=0.35`, nominals at `g_y+π`).

**REGIME structure** (`au_pac.mod:3-33`, macro `@#define REGIME`, now default **0**):
- `0 = VAR` : 5 PV objects (pv_yh, pv_r_lh_gap, pv_u_gap, pv_i, pv_i_uip) are frozen-h VAR-belief expressions reading the
  shadow belief-VAR `b_*` states; fully BACKWARD (n_exp=0). THE WORKING MODEL.
- `1 = HYBRID` : the 5 PV objects are model-consistent forward jumpers with `(+1)` leads; expects n_exp=5. **NOW BROKEN**
  (n_exp=6) under the self-consistent fresh h_pac + the trending targets.
- `2 = MCE` : jumpers + model-consistent PAC blocks (Part C, not built).
- Per-object switches `@#if PVMODE_{yh,ugap,i,iuip,rlh} == 0` select VAR vs jumper per PV object.

**Key params/mechanisms:**
- `lambda_i_belief = 0.1` (NEW, au_pac.mod ~:1011) — the belief-VAR policy-rate persistence, DECOUPLED from the live
  Taylor rule `lambda_i = 0.9576`. Used in the shadow VAR `b_i_gap` (~:1629) + the pv_* h-vectors were regenerated at
  this value via `aux/build_pv_var.m` (this is what tamed the FX/UIP blow-up: pv_i_uip i_gap loading 8.025 → 0.10).
- The 5 `h_pac_*` PAC-expectation vectors were REGENERATED fresh (self-consistent) from the 5 aux files
  (`aux/aux_{consumption,housing_inv,pQ_nm,business_inv_nm,employment_nm}.mod` — each runs `dynare aux_X.mod` →
  `model/pac-expectations/pac_X-parameters.inc`). The LIVE h_pac (pre-session) were STALE.
- Phase-3 de-drift infra: every consumer reads `(dln_* - g_*)`; the g_* params (g_c/g_ib/g_ih/g_x/g_m/g_g now = g_y;
  g_world=g_y) carry the BGP drift; levels are Fix-C driftless. Adding/removing drift is bit-identical in REGIME=0.

**GATES (run from `dynare/`):**
- REGIME=0 (the working model): `/Applications/MATLAB_R2026a.app/bin/matlab -sd <repo>/dynare -batch "check_bk_var"` —
  asserts backward (max|Jp1|<1e-10) + bounded T (max|eig(T)|≤1) + SANE IRF (|yhat_au|<2%, |s_gap|<5%) + mean-reversion +
  max|SS|<1e-8. CURRENT PASS: max|eig(T)|=1.0, max|SS|=0, **yhat_au −1.4043%@Q11 (→+0.01%@Q200, reverts), s_gap −0.3856%@Q2**.
- REGIME=0 IRFs: `matlab -sd dynare -batch "gen_var_irfs.m"` (builds T=-J0\Jm1, propagates; shock list includes eps_wdr).
- REGIME=1 (legacy hybrid): `matlab -sd dynare -batch "check_bk"` (the OLD edim==5 forward-BK gate) — currently FAILS
  (n_exp=6). On `main` it PASSES (edim=5, max|eig|=1.08708) with the stale h_pac.
- Toolchain: MATLAB R2026a + Dynare 7.0-arm64 (`addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`
  before `dynare`; `matlab` NOT on PATH). `nograph` valid, `noprint` not for the aux.

---

## 3. THE NEXT PHASE — fix HYBRID/MCE expectations

**The problem.** REGIME=1 (hybrid) is now BK-broken: `n_exp=6` (one root >1, max|eig|=1.08708). Two compounding causes:
1. **Fresh self-consistent h_pac** (commit 5d110ca): the hybrid's BK-stability had been RELYING ON THE STALE h_pac; the
   self-consistent vectors push a near-unit root over 1. (Verified: lambda_i_belief is REGIME=0-only/inert in REGIME=1,
   so it's the h_pac change alone.)
2. **The trending-target conversions** (a0eb766/6c7218a/b29c68d): the host equations are REGIME-independent, so REGIME=1
   now also has the strong trending cointegrations (exports→ln_wdr, consumption→ln_QN at the UNIT permanent-income
   elasticity 0.419, etc.). These are EXACTLY the conversions that broke the forward saddle in the incremental approach
   (VA-price `theta_rer`=0.30 → n_exp=6; consumption unit elasticity → edim 5→7). The forward MCE jumpers + strong
   trending cointegration are the documented incompatibility.

The NFA fix (256b67e) HELPS REGIME=1 (removes the `nfa_gdp` I(2) break path), but the strong cointegrations + jumpers
remain incompatible.

**The goal.** Re-establish model-consistent (forward-looking / rational) expectations on top of the working VAR-`dl` core,
WITHOUT re-breaking BK — i.e. the ECB-BASE "expectations can be VAR-based OR model-consistent" duality, with a working
MCE/hybrid option. ECB-BASE's documented default is VAR-based (already done); MCE is the alternative the authors support.

**Likely approaches (scope with an ultracode design→verify workflow first):**
- **Stable HYBRID-`dl` (ECB-MC's actual practice, per ECBMC_vs_AUSPAC_mechanics §3):** frozen-h VAR on the PAC blocks,
  model-consistent expectations ONLY on the income/rate present-value objects (pv_yh, pv_r_lh_gap, pv_i, pv_i_uip,
  pv_u_gap). This is NOT full-MCE and NOT pure-backward. The belief-rate re-spec (lambda_i_belief) + the nominal anchor
  (alpha_i>1 forward-dated, OR keep MCE only on the PV objects) are the levers from ECBBASE_REBUILD_ROADMAP §0/§3.
- **Make the trending targets BK-compatible with the jumpers:** the strong cointegrations need the forward saddle to
  absorb them. Test whether the re-specified beliefs (lambda_i_belief, the regenerated h_pac) + the NFA fix are enough to
  restore n_exp=5 in REGIME=1, OR whether the unit-elasticity consumption (the edim 5→7 driver) must be softened in the
  jumper regime (it was calibrated to 0.10 in the old hybrid for exactly this reason; in REGIME=0 it's 0.419/unit).
- **Per-PVMODE bisection:** use the `PVMODE_*` per-object switches to find WHICH jumper(s) spill the 6th root (turn each
  to VAR one at a time), then target the fix. `diag_eig_mode.m` (in `dynare/`) maps an eigenvalue → variable/equation.

**The honest open question:** is a genuinely model-consistent AUSPAC achievable with these trending targets, or is the
hybrid fundamentally limited (the incremental approach concluded genuine-`dd` was BK-infeasible in the forward regime)?
The new VAR-`dl` core + NFA fix + belief re-spec are NEW conditions not present when that conclusion was reached — re-test.
A defensible outcome is "VAR-based is the production default (ECB-BASE-faithful); MCE is a partial/diagnostic regime."

---

## 4. LESSONS / GOTCHAS (hard-won this project)

- **REGIME=0 is BACKWARD** → its gate is `check_bk_var.m` (transition-matrix-bounded + IRF-magnitude), NOT `check_bk.m`
  (edim==5 is a forward-saddle test, applies only to REGIME=1/2). Don't confuse them.
- **The REGIME=0 gate is structurally BLIND to drift/de-drift consistency** (oo_.steady_state is forced all-zero;
  additive drift constants drop from the backward Jacobian). Drift correctness is validated by BIT-IDENTITY (IRF unchanged
  ⇒ every `(dln_*-g_*)` consumer is correct) + the arithmetic (each `ln_X` law: dln_X SS = g_X ⇒ driftless Fix-C). A
  botched de-drift would STILL pass the gate but move the IRF.
- **A finite right-signed growth-neutrality coef is necessary but NOT sufficient** — the killer is always a downstream
  free-accumulator I(2) (the nfa_gdp showstopper) or a strong-cointegration explosive root in the forward regime.
- **GOTCHA-1:** an h-loading / EC on a trending target must enter as the cointegrating GAP `(target(-1)-host(-1))`, never
  raw (raw → explosive root).
- **Workflow gotcha:** a StructuredOutput schema with arrays of long verbatim-code strings makes the design agent LOOP;
  use prose `edit_plan` fields. And ALWAYS `node --check` a Workflow script before launching (a missing `.map()` paren is
  the classic failure).
- **The adversarial critics earned their keep EVERY phase** — they falsified a wrong keystone (the "demote-MCE-jumpers
  dissolves the saddle" hypothesis, refuted by PHASE0_FALSIFICATION) and caught the nfa_gdp I(2) showstopper. Default to
  skepticism; verify against the live files; pre-test on the toolchain in the workflow when possible.
- Evidence dirs from this session (untracked, in `dynare/`): `scratch_nfa_test/`, `scratch_bk_test/` (t1a_* + the
  trending-export BK variants), `aux/aux_pQ_nm_dd.mod` (the dd mint).

---

## 5. WORKING PATTERN

Ultracode is ON: one **design→adversarial-verify Workflow per phase**, then apply + gate + commit in the main loop. Gate
after EVERY edit (`check_bk_var` for REGIME=0; `check_bk` for REGIME=1). Commit each verified step to `ecbbase-p0` with a
detailed message. Keep `main` clean (legacy production). Update the `project_ecbbase_rebuild` memory + `ECBBASE_REBUILD_ROADMAP.md`
as you go. Pause for the user on demote-to-`ll` / accept-IRF-change judgment calls.

---

## READY-TO-PASTE PROMPT

> Continue the AUSPAC → ECB-BASE rebuild using **ultracode** (one design→adversarial-verify Workflow per phase, then
> apply + gate + commit in the main loop). **Read `NEXT_SESSION_hybrid_mce.md` first** — it has the full status, the docs
> to read, the model state, the gate recipe, the IRF baseline, and the next-phase scope. Then read, in order:
> `ECBBASE_REBUILD_ROADMAP.md`, `ECBMC_vs_AUSPAC_mechanics.md`, `PHASE0_FALSIFICATION_RESULTS.md`, and the memory file
> `project_ecbbase_rebuild` (plus `project_overview`, `reference_bk_verify_toolchain`).
>
> **State:** on branch `ecbbase-p0`, AUSPAC is a working, BK-safe, balanced-growth-consistent **trending-levels-target
> `dl` model with VAR-based expectations** (REGIME=0; gate `dynare/check_bk_var.m` PASS: max|eig(T)|=1.0, max|SS|=0,
> yhat_au −1.40%@Q11 reverting, s_gap −0.39%). Every block error-corrects to an I(1) trending target; NFA is clean I(1);
> drifts are balanced (reals g_y, employment g_pop). `main` is the untouched legacy REGIME=1 hybrid.
>
> **This phase: re-establish the HYBRID/MCE forward-looking expectations (REGIME=1/2) on the new VAR-`dl` core.** REGIME=1
> is currently BK-broken (`n_exp=6` via `check_bk`) for two compounding reasons: (1) the fresh self-consistent `h_pac`
> (the hybrid had relied on the stale vectors), and (2) the trending-target conversions (REGIME-independent host changes)
> reintroduce the strong cointegrations + unit-elasticity consumption that broke the forward saddle in the incremental
> approach. The NFA fix removed one I(2) break path. Scope (with a workflow) whether a **stable HYBRID-`dl`** (ECB-MC's
> practice: frozen-h VAR on PAC blocks + model-consistent only on the income/rate PV objects, per ECBMC_vs_AUSPAC §3) +
> the `lambda_i_belief` re-spec + a backward-world nominal anchor can restore `n_exp=5`; use the `PVMODE_*` per-object
> switches + `diag_eig_mode.m` to bisect which jumper spills the 6th root; and decide honestly whether full MCE is
> achievable with these trending targets or whether VAR-based stays the production default and MCE is a partial/diagnostic
> regime. Gate REGIME=0 edits with `check_bk_var`, REGIME=1/2 with `check_bk`; commit to `ecbbase-p0`; pause for me on any
> accept-IRF-change / demote judgment call.
