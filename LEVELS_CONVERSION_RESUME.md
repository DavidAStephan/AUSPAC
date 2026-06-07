# ll→dd LEVELS CONVERSION — RESUME / HANDOFF (paused 2026-06-07)

**Purpose:** everything needed to continue the `kind=ll → kind=dd` (levels + balanced-growth) conversion of
AUSPAC next session. Read this first, then `NEXT_PROJECT_levels_conversion_workplan.md` (the master plan) for
per-block detail. Memory file: `.../memory/project_levels_conversion.md`.

---

## 0. ONE-LINE STATUS

**Phases 0–3 MERGED to `main` (all bit-identical infrastructure). Phase 4 designed + analyzed, NOT committed —
paused at a demote/defer fork.** Live model healthy: `edim=5, max|eig|=1.08708, max|SS|=0, solved`. Every phase so
far held the monetary IRF **bit-identical** (`yhat_au −0.0370%@Q13`).

The conversion was run as an **ultracode** sequence: one design→adversarial-verify **workflow per phase**, then the
edits applied in the main loop, gated against `check_bk.m` + the live IRF baseline, then merged. The adversarial
critics caught a real issue every single phase (see §5). **Continue in the same style.**

> ### ★★★ SESSION UPDATE 2026-06-07 — Phase 5 (Trade) + belief-regen = GATED; ECB-MC `dl` goal NOT achievable. READ `BELIEF_REGEN_FINDINGS_2026-06-07.md`.
> The conversion has hit its honest terminal state: **every genuine trending-target (`dl`/`dd`) conversion breaks Blanchard-Kahn.**
> - **Phase 5 Trade:** exports genuine-dd → `n_exp=6` via `tb_gap`(:2374 raw level)/`nfa_gdp`(:2376) I(2) (proven: `check_nonfa`→5). Imports already-dd-in-levels (free I(1) `ln_d_iad_ne`) but drift-gated. Only a bit-identical deterministic `g_x=g_y` scaffold (Design-3) is BK-safe — NOT IRF-moving. NOT committed (user chose belief-regen instead).
> - **Belief-regen (5 PAC hosts):** only VA-price was a candidate; consumption (unit elasticity → edim 5→7), housing (wrong-signed GN), business-inv (PAC rejected on AU data), employment (forward-jumper `pv_u_gap` BK fail + needs structural `ln_lfn` add) are all `ll`-retentions.
> - **VA-price executed + verified BK-infeasible:** (a) Dynare `trend_component_model` needs an ALL-I(1) companion → the rich ~18-state stationary belief can't be a dd object (mint in `dynare/aux/aux_pQ_nm_dd.mod`: GN +0.0115367, h_pq_star 0.6846). (b) a strong cointegration of `pQ_level_nm` to its only AU-estimated I(1) target `pcm_aud_level` → `n_exp=6` (bumping `theta_rer` 0.0067→0.30 alone fails BK at max|eig|=1.08785). The dd forward weight 0.6846 is ~100× the tolerated speed.
> - **Root cause:** MCE jumpers + unit-root accumulators = a tight saddle (the 1.08708 resonance at the edge); strong trending cointegration pushes a root past the threshold. AUSPAC is fundamentally `ll`. **Genuine ECB-MC `dl` needs a model RE-ARCHITECTURE** (replace MCE jumpers w/ VAR-expectation; rework `nfa_gdp`) — a separate, user-gated rebuild, not an incremental phase. **`au_pac.mod` UNCHANGED this session** (verified bit-identical, gate PASS). The hybrid `ll` is the terminal state.

---

## 1. WHAT'S DONE (merged commits on `main`)

| Phase | Commit (merge) | What it installed | Result |
|---|---|---|---|
| **0 Scaffold** | `3a1b4e6` | `g_tfp/g_pop/g_prod/g_y` params (PERCENT/q); hardened `check_bk.m` assert-gate; `report_levels.m` (offline `ln_X+g·t` reconstruction) | bit-identical |
| **1 Financial/UIP** | `bb580be` | `de_level` FX PPP-drift companion (Fix-C, reporting-only) | bit-identical |
| **2 Fiscal** | `01c73a1` | `ln_G`/`dln_G_rep` device-F scaffold. **Finding:** fiscal real drift `dln_g=g_y` BK-infeasible standalone → deferred to P3 | bit-identical |
| **3 de-drift infra** | `ff51773` | 6 per-component drift params `g_c/g_ib/g_ih/g_x/g_m/g_g` (=0) + **12 consumer de-drifts** to `(dln_*−g_*_comp)` | bit-identical |

**Phase 3 is the keystone:** it defused the `yhat_dom` showstopper. Every consumer of an expenditure `dln_*` now
reads `(dln_* − g_*_comp)` with the params at **0** (so today's model is unchanged). Each later block flips **its own**
param to its `host_ss` when it converts, and `yhat_dom` + all 12 consumers auto-de-drift → **Phases 4–8 are now
safe and NON-atomic.** The 12 de-drifted consumers: `yhat_dom, iad, iad_e, b_F, b_G, b_H, dln_k, dln_k_dw, MAPU_hat,
ln_x_level, ln_m_level, ln_G`. Left ALONE (drift-robust, net `dln_*_star − dln_*`): `c_gap, ib_gap, ih_gap`.

---

## 2. THE SS CONSTRUCT (Fix-C) — the one mental model you need

- **Growth companion** carries the genuine drift: `dln_X = g_X + (stationary cyclical)` → **nonzero SS** (this is
  what makes it `dd`).
- **I(1) level** cumulates ONLY the stationary part: `ln_X = ln_X(-1) + (dln_X − g_X)` → static residual EXACTLY 0,
  eigenvalue modulus exactly 1.
- **NEVER put the drift in the level law** (`ln_X = ln_X(-1) + g_X` → `−g_X` residual → singular Jacobian → FAIL).
- Reported balanced-growth level is reconstructed **offline**: `ln_X_reported(t) = ln_X(t) + g_X·t` (`report_levels.m`).
- **F3 (critical arithmetic):** a `dd`-PAC host's increment SS = `GN·g/(1−ΣAR_lags)`, **NOT** `g`. Each block's
  de-drift param `g_*_comp` must be set to THAT host_ss when the block converts — never to `g_y` (over-subtracts).

**UNITS: the live model is PERCENT per quarter.** `pi_ss_au=0.625`, `i_ss=1.0491`, `g_y=0.75`, `g_prod=0.40`,
`g_pop=0.35`, `g_tfp=0.22`. The workplan's decimal figures (`g_y≈0.0075`) are **100× too small** — do not chain off them.

---

## 3. THE GATE (run after every live edit)

```sh
# BK / steady-state gate (hardened: asserts solved + edim==5 + #explosive==5 + max|eig|<=1.08719 + max|SS|<1e-8)
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "check_bk"
#   PASS = "check_bk GATE PASSED." exit 0. The report is dynare/check_bk_report.txt.

# Monetary IRF (yhat_au response to a 100bp eps_i shock) — the IRF gate reference
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "extract_irf_numbers"
#   reads dynare/irf_numbers_for_paper.txt
```

**IRF baseline (must hold within 2× / no sign flip for an IRF-moving phase; bit-identical for a scaffold phase):**
`yhat_au −0.0370%@Q13 · s_gap −0.9941%@Q8 · ln_Q −0.0601%@Q15 · pi_au −0.0238%@Q8 · pi_w −0.0324%@Q8 · pi_c −0.0299%@Q8`.

**Gate-design note (Phase 0):** the workplan §5/R1 *global* static-residual gate `max|evaluate_static_model|<1e-8` is
**empirically BROKEN** for this deviation-form PAC model — it returns `max|resid|=5.83` on the GOOD model (nominal-pin
& balance eqs `b_H/b_F/b_G/piQ/ln_P_star` carry residuals by construction). `check_bk.m` ships the **structural-assert
gate** instead. The dd-correct residual gate (gating ONLY the dd level-accumulator subset, excluding those eqs) is
**deferred** to when the first genuine dd accumulator lands.

---

## 4. WHAT'S NEXT — Phases 4–8, with HONEST expectations

**META-INSIGHT (the most important strategic fact):** AUSPAC is **largely already dd-ready** — price levels are Fix-C
accumulators of `(pi−pibar)`, deflator equations are already levels-ECMs to cointegrating gaps, and Phases 0–3 added
the trend params + de-drift infra. The remaining *genuine* host conversions are either **belief-regen-gated** or
**honest `ll`-retentions**. A hybrid `dd`/`ll` model is the **blessed terminal state**. Don't force conversions.

### Phase 4 — Deflators — PAUSED AT FORK (analyzed, not committed)
- **Bucket A** (6 deflator ECMs `pi_c/pi_ib/pi_ih/pi_m_ne/pi_m_e/pi_x` + 7 price levels + 6 `p_*_star` targets):
  **ALREADY dd** → no-op. A genuine "already there" win.
- **Bucket C** (`g_pq=pi_ss_au=0.625` param): bit-identical scaffold.
- **Bucket B** (the would-be IRF-moving `+GN·g_pq` on the VA-price host `pQ_level_nm`): **IRF-NEUTRAL graft.**
  - Re-mint against the live AR structure (`b0_pQ=0.258, b1_pQ=0.304, beta_pac=0.98`) →
    **`GN=+0.0115367` RIGHT-SIGNED** (recorded in `dynare/scratch_levels/mint_deflators_live.mod`; NOT the toy 0.0918).
    Unlike housing (`−0.0054` wrong-signed), the SIGN is fine.
  - **BUT** `GN·g_pq` is a constant → SS shift only → does not move IRFs. What makes the host genuinely `dd` (moves
    IRFs) is the **BELIEF**: a `trend_component_model` with h-loadings on the coint gap. The live belief
    `pac_expectation_pac_pQ_nm` is a **`var_model`** (19 stationary gaps) → grafting GN onto it does NOT make it dd.
    Same "can't graft GN onto an `ll` PAC" lesson as housing.
  - **VERDICT:** deflator-ECM block is done; the VA-price host conversion is **gated on the belief regen** (a
    separate larger project: `NEXT_PROJECT_belief_regen_phase.md`). Keep VA-price `ll` for now.
- `g_prod` activation is NOT a Phase-4 item — it's SS-breaking (leaks into production legs + labour) → it belongs to
  the Production/Labour phase and requires the GAP-1 fix first.

### Phase 5 — Trade (exports, imports) — **the recommended next step**
- `dln_x` (`name='dln_x'`, ~:2394) `= b0_x*x_gap(-1) + b1_x*dln_x(-1) + b2_x*yhat_us + b3_x*s_gap + eps_x` and `dln_m`
  (~:2403) use **DIRECT ECMs, NOT `pac_expectation`** → **no belief regen needed.** Likely genuinely convertible.
- To convert: flip `g_x` / `g_m` from 0 to the block's `host_ss`, trend the targets (exports↔`ln_wdr` world demand,
  unit elasticity; imports↔absorption+penetration), keep the dl-migration's structural targets. The de-drift infra
  (Phase 3) already protects `yhat_dom`/`ln_x_level`/`ln_m_level`/`iad`. **This is the first plausibly IRF-moving win.**
- Per-block-mint checklist when flipping `g_x`/`g_m` (DEFERRED bookkeeping from Phase 3): also update the
  `steady_state_model` values of the static drift carriers — `dln_x_nonres → g_x/(1-w_x_res)`, `dln_ib_1/dln_ih_1 →
  g_*`, `dln_*_star → matching host_ss` — and keep `dln_*_star` and `dln_*` drifts EQUAL at the phase boundary
  (the `c_gap/ib_gap/ih_gap` canary; verify each is mean-reverting in simulation, not just residual=0 at SS).

### Phase 6 — Consumption — belief-regen-gated (`pac_expectation_pac_c`, ~:1661). Largest host re-point.
### Phase 7 — Business investment — belief-regen-gated (`pac_expectation_pac_ib_nm`) + R²=0.09 → **expected `ll`-retention.**
### Phase 8 — Production + Labour — **expected `ll`-retention.** GAP-1: the multi-sector `dln_y_star` (~:2136) is NOT
Harrod-neutral under live coefficients (weighted sum ≈0.0042 ≠ `g_y`); `g_prod` activation is SS-breaking. The CD core
`ln_QN` (~:1915) stays a stationary-potential accumulator unless the sector drifts are re-pinned to sum to `g_y`.

**The belief regen** (`NEXT_PROJECT_belief_regen_phase.md`) is the gate for ALL the `pac_expectation` hosts (VA-price,
consumption, business-inv, non-market): convert each belief from `var_model` (stationary, no GN) to
`trend_component_model` (trending target, mints a finite GN, h-loadings on the coint gap). Until then those hosts stay `ll`.

---

## 5. LESSONS / GUARDRAILS (the adversarial critics earned their keep every phase)

- **P0:** the R1 residual gate is broken on this model (max|resid|=5.83) → use structural asserts, defer dd-residual gate.
- **P1:** a GN graft / companion that feeds nothing live is IRF-neutral; write honest comments (the "matches prototype"
  provenance was false — the live construction is new & safer).
- **P2:** never put a drift constant in a level law (`ln_G = ln_G(-1) + dln_g + g_g` FAILS); use `ln_G(-1)+(dln_g−g_g)`.
- **P3:** the completeness critic caught 3 missed consumers (`ln_x_level`, `ln_m_level`, `ln_G`) — **always run an
  independent exhaustive re-grep of every consumer; a miss is a latent break in a later phase.**
- **P4:** grafting a (right-signed) GN onto an `ll` `var_model` belief is IRF-neutral — genuine `dd` needs the belief regen.
- **Workflow gotcha:** a StructuredOutput schema with an array of long verbatim-code strings (`edits[].old/new`) makes
  the design agent LOOP on validation. Use a **prose `edit_plan`** field instead and derive exact anchors in the main loop.
- **GOTCHA-1:** an h-loading on a trending target must enter as the coint gap `(target(-1)−host(-1))`, never raw
  (raw → 1.367 explosive root). Check belief loadings before any host edit.
- **GOTCHA-2:** don't define an inflation rate independently AND as a level-accumulator increment (singular → info=30).

---

## 6. WHERE TO LOOK (files + current symbols; line numbers drift, grep by `name='...'`)

- **Master plan:** `NEXT_PROJECT_levels_conversion_workplan.md` (8 sections, per-block table, device catalogue).
- **Belief regen project:** `NEXT_PROJECT_belief_regen_phase.md`.
- **Live model:** `dynare/au_pac.mod` (3300+ lines). Key symbols: `yhat_dom` (~:2549, the de-drifted sum), `yhat_nm`
  (~:1811), `yhat_E` (~:2572), `pQ_level_nm` host (~:1741), `pac_expectation_pac_pQ_nm` (~:1738), `pac_expectation_pac_c`
  (~:1661), `dln_x` (~:2394), `dln_m` (~:2403), `ln_QN` (~:1915), `dln_y_star` (~:2136), `pi_c` (~:2505). g_* de-drift
  params declared ~:317, assigned ~:1042.
- **Gate:** `dynare/check_bk.m`. **IRF:** `dynare/extract_irf_numbers.m`. **Offline level reporting:** `dynare/report_levels.m`.
- **Re-mint record:** `dynare/scratch_levels/mint_deflators_live.mod` (VA-price GN=+0.0115367 at live AR speed).
- **Prototypes (feasibility proofs, all PASS):** `dynare/scratch_levels/{bg_full,synth_levels,partial_real,
  lev_monetary_fiscal,lev_deflators,lev_exports,lev_imports,lev_consumption,...}.mod` + `mint_*.mod`.
- **Toolchain:** MATLAB R2026a + Dynare 7.0-arm64. `matlab` NOT on PATH — use the full
  `/Applications/MATLAB_R2026a.app/bin/matlab` path. `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`
  must come before `dynare <file>.mod`. `nograph` is valid; `noprint` is NOT.

---

## 7. READY-TO-PASTE CONTINUATION PROMPT (for next session)

> Continue the AUSPAC `ll→dd` levels conversion using **ultracode** (one design→adversarial-verify workflow per
> phase, then apply + gate + merge in the main loop). **Read `LEVELS_CONVERSION_RESUME.md` first** — it has the full
> status, the Fix-C model, the gate recipe, the IRF baseline, the lessons, and where everything lives. Phases 0–3 are
> merged to `main` (all bit-identical infrastructure; the Phase-3 de-drift infra makes the rest non-atomic). Phase 4's
> deflator-ECM block is already dd and its VA-price host is belief-regen-gated (keep `ll`).
>
> **Do Phase 5 (Trade) next** — `dln_x`/`dln_m` use DIRECT ECMs (not `pac_expectation`), so they should convert to
> genuine IRF-moving `dd` WITHOUT a belief regen: flip `g_x`/`g_m` from 0 to each block's F3 `host_ss`, trend the
> targets (exports↔`ln_wdr` unit-elastic, imports↔absorption+penetration), reuse the `lev_exports.mod`/`lev_imports.mod`
> prototypes + `mint_exports`/`mint_imports` GNs (re-mint against the LIVE `b0_x`/`b1_x` if they differ from the
> prototype, like I had to for deflators), and honor the deferred per-block-mint SS-bookkeeping checklist in §4. Gate
> against the live IRF baseline (within 2× / no sign flip / mean-reverting coint gap), and **pause for me on any
> demote-to-`ll` judgment call**. If Trade also turns out belief-regen-gated or `ll`, say so honestly and propose the
> belief-regen project as the real remaining work.

---

*Generated 2026-06-07 by the ultracode levels-conversion session. The honest terminal state is a hybrid `dd`/`ll`
model; treat demote-to-`ll` as a first-class success, not a failure.*
