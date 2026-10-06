# Path B — genuine trending-levels (dl) re-architecture: scoping

**Question:** scope the re-architecture from the current hybrid de-drifted (SS=0 gap) form to a genuine trending-levels (dl) model the ECB-BASE authors would recognize.

Date: 2026-06-20 · Method: 2 verification agents against live `main` (`dynare/au_pac.mod`, `aux/`, the ECB-BASE/ECB-(RE)BASE PDFs) + the documented walls (belief-regen, ECB-rebase, levels-migration).

---

## Headline — path B is ~80% done, and the rest is partly upstream-blocked / partly AU-data-rejected

The premise "we're stuck in gap form, far from the dl goal" is **out of date**. Verified against the live model:

1. **The levels REPRESENTATION is essentially complete and bit-identical on main.** Deflators, FX, expenditure quantities (`ln_C/ln_IB/ln_IH`), capital (`ln_K`), employment (`ln_N`), the nominal P·Q hub (`ln_YEN/XN/MN`), all sector potentials, and the CES now read as genuine trending I(1) levels on the `LT_*` blocks (g_y / g_pop / pi_ss_au / driftless `LT_RW`). The BGP constraint (`g_x=g_m=g_world=g_y`) cured the deterministic external I(2). All bit-identical.
2. **Two of the three divergences that made forward-MCE blow up are FIXED and LIVE** (the ECB-(RE)BASE workplan): **D1** consumption real-rate Euler amplifier removed (`alpha_c_r=0`); **D2** clean ECB one-period UIP jumper + normalized `pv_i_uip`. Result: **full-MCE no longer catastrophic** — `yhat −1.43%→−0.37%≈VAR`, `s_gap −99%→−2.51%`; full-MCE now *dampens* and passes its gate. The old "full-MCE catastrophic" verdict is overturned.
3. **Production (REGIME=0) is backward-VAR PAC with external trends + a growth-neutrality device — which is *exactly* the ECB-MC / ECB-BASE operating mode** (ECB-MC App E has 0 forward leads; it's a backward-VAR PAC model). The native Dynare `var_model` / `trend_component_model` / `pac_model` / growth-neutrality infrastructure is present.

So on the things that matter most — the levels representation and the production operating mode — **AUSPAC already reads as a trending-levels ECB-BASE-family model.**

---

## What genuine dl means, and the precise residual

The bar: behavioural equations are PAC error-corrections where the **host trends I(1)** and the **target is a trending structural cointegration** (ECB's `OCOR` = wealth + permanent income + trend; `OITR` = K/Y·YER·(g+δ)), with only the few stationary cyclical gaps theory needs.

**What's correct already (keep):** the cyclical gaps `yhat_au`, `u_gap`, `s_gap`, `pi_au_gap`, `ph_gap` are SS=0 **by design** — a gap *should* revert to zero, and ECB-BASE itself leaves its RER/NFA gaps stationary (random-walk attractors only under VAR-expectations; trends external to every PV sum). These are not the problem.

**The genuine residual gap-form** is narrower than it looks — it is the **behavioural PAC structure**, specifically:
- The PAC **hosts** `ln_c_level`, `ln_ib_level_nm`, `ln_ih_level`, `ln_n_level` are **de-drifted (SS=0)**; their trending partners (`ln_C`, `ln_IB`, `ln_N`…) exist on `LT_*` but as *reporting/accounting* companions, not the behavioural host.
- The PAC **targets** `c_hat`, `ib_hat`, `ih_hat`, `n_hat` are **stationary reduced-form AR-auxes of gaps** — not the trending structural cointegrations ECB uses (`OCOR`/`OITR`/`OIHR`).

That's the dl gap: de-drifted hosts + stationary reduced-form targets, where ECB has trending hosts + trending structural targets.

---

## The two structural frontiers (the walls), and why they're not free

### (C) Live nominal current account → I(2) — *architectural fidelity, not AU economics*
Rebuilding `tb_gap` from raw trending levels (`w_x·ln_x_level − w_m·ln_m_level`) makes `nfa_gdp` (a free accumulator) **I(2)** → n_exp 5→6, BK fail (empirically nominal CA blew `nfa_gdp` +1136%). **Partially disarmed** by the BGP constraint (deterministic increment absorbed); the residual frontier is the actual-nominal-CA under HYBRID forward jumpers. **But C3 (NFA→consumption) is DATA-REJECTED for AU** (financial-wealth MPC wrong-signed/insignificant), so a live nominal CA buys *ECB structural fidelity*, not AU realism. A `−alpha_s_nfa·nfa_gdp` FX-competitiveness stabiliser already landed (the D2 follow-up).

### (D) Native trending-MCE (`trend_component_model`) — *blocked upstream + companion-incompatible*
The native route to trending forward-MCE beliefs is blocked by **two things, neither of which is AUSPAC's economics**:
1. **An upstream Dynare 7.0 preprocessor bug** — `pac_expectation`/`pac_target_info` on AUSPAC's complex multi-sector `ln_QN` target crashes the preprocessor (`std::optional<int>` assertion), even with a dedicated clean accumulator. The *identical* structure compiles in a minimal repro → it's a Dynare bug, not a model error.
2. **Companion incompatibility** — Dynare's `trend_component_model` requires an **all-I(1)** companion VAR, but AUSPAC's PAC beliefs are rich ~18-state **stationary** gap VARs (`b_yhat_nm`, `b_i_gap`…) that cannot be `dd` objects. Only the small cointegrated `{target, belief}` subset can. (Proven in the `aux_pQ_nm_dd.mod` / `aux_housing_trend.mod` prototypes — the GN correction *does* mint, but only on the 2-state subset.)

**The working substitute already ships:** the hand-rolled m=1 MCE-PAC (ECB Eq27, `(1−b0)·β·E(+1) + b0·ΔX_hat`) under `@#if REGIME==1`, which dampens correctly. So the forward-MCE diagnostic regimes *work* without the native machinery.

### Per-block walls for trending the behavioural hosts (if forced)
| Block | Wall when made a trending dl target | Mechanism |
|---|---|---|
| Trade/NFA | `nfa_gdp` I(2) | free accumulator + trending flow → n_exp 5→6 |
| Consumption | edim 5→7 | unit perm-income elasticity amplifies the jumper |
| VA-price | n_exp=6 at θ_rer=0.30 (genuine 0.68 ~100× too strong) | strong-cointegration explosive root |
| Housing | wrong-signed growth-neutrality at the estimated speed | minted GN −0.0054 |
| Business-inv | **PAC-rejected on AU data** (R²=0.09, no χ root) | no AU-estimated trending target exists |
| Employment | forward-jumper divergence | I(1) `u_gap` inside the discounted `pv_u_gap` sum |

Note the pattern: several of these (business-inv PAC-rejected, housing wrong-signed GN) are **AU data rejecting the trending structural cointegration** — the *same* finding as house-price Issue 1. Forcing them would repeat that mistake.

---

## Critical path IF pursuing the residual (native trending-MCE, ROADMAP Layer D)

Only worth it for trending **forward-MCE scenarios** (production is already ECB-aligned). In dependency order:
1. **Per-block clean I(1) accumulator** isolating the PAC target from the multi-sector `ln_QN` (`X_trend = X_trend(-1) + ΔlnQN`) — necessary, proven-insufficient alone.
2. **Minimal-repro + report the Dynare 7.0 preprocessor bug** upstream — the genuine blocker; native is otherwise recipe-derived and feasible-in-isolation.
3. **`trend_component_model` companion per block** (the cointegrated 2-state subset) + `pac_model(growth=g_X)` (GN minting confirmed working) + `model(balanced_growth_test_tol=1e6)` with `ss_ok` (static resid ~2e-16) as the real verification (the multi-sector VA-sum can't pass Dynare's symbolic `balanced_growth_test`).
4. **Re-gate all 3 regimes on the IRF-magnitude bound** (not BK/eig alone — full-MCE passed BK at s_gap=−99%).
5. **Per-block trending hosts** only where the AU data supports the cointegration (skip business-inv/housing where PAC is rejected — keep the BK-safe stationary target, per the Issue-1 lesson).

**Effort:** multi-session, HIGH risk, gated on an upstream Dynare fix. **Value for AU:** low — it changes only the forward-MCE *diagnostic* regimes, which already work via the hand-rolled m=1.

---

## Verdict & recommendation

**The high-value, tractable parts of path B are DONE.** The model on `main` is, in production, a trending-levels backward-VAR PAC model with external trends + growth-neutrality — the ECB-BASE/ECB-MC operating mode — and its forward-MCE now dampens (D1/D2 fixed). "The ECB-BASE authors would recognize it" is **substantially true today**.

**The residual is not worth a full re-architecture right now,** for three converging reasons:
1. **Blocked upstream** — the native `trend_component_model` route hits a Dynare 7.0 preprocessor bug on the complex `ln_QN` target.
2. **Often AU-data-rejected** — several behavioural trending cointegrations (business-inv, housing) are *rejected on AU data*; forcing them repeats the house-price Issue-1 mistake (imposing a trend the data won't identify).
3. **Low incremental value** — it changes only the forward-MCE *diagnostic* regimes; production (REGIME=0) is already ECB-aligned, and the hand-rolled m=1 MCE works.

**Recommended (in priority order):**
1. **Document the achievement** — refresh paper §7.3 (still says "4 regimes / full-MCE catastrophic"; both stale) to the 3-regime taxonomy + the D1/D2 fixes + the trending-levels representation. *This is the highest-value, lowest-risk item — it makes the dl alignment visible.*
2. **Selective cheap host-trending where the AU data supports it** — the pattern just proven on the house price (`uc_trend` in the SS, BK-safe via the `de_level` idiom). Convert behavioural hosts to trending one at a time, bit-identical-first, only where the cointegration isn't AU-rejected.
3. **File the Dynare 7.0 preprocessor-bug minimal-repro upstream** — cheap, unblocks the native route if/when fixed.
4. **Do NOT** force the AU-rejected trending cointegrations, and **do NOT** wire a live nominal CA for AU (C3 data-rejected) — keep them as documented, deliberate divergences (ECB-BASE Layer E).
5. **Park** the full native `trend_component_model` forward-MCE re-architecture behind (3); revisit only if trending forward-MCE scenarios become a specific deliverable.

So: you don't have "a gap model that needs converting." You have a **trending-levels model whose production mode already matches ECB-BASE**, with a narrow residual (behavioural PAC targets that are stationary reduced-forms rather than trending structural cointegrations) that is partly upstream-blocked and partly something the AU data itself rejects. The right next move is to **document what's been achieved**, not to re-architect.

**Cross-references:** `research/comparators/ECB_BASE_ALIGNMENT_ROADMAP_2026-06-15.md` (Layers A–E), `research/comparators/ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md` (D1/D2/D3), `research/model_build/ll_production/LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md` (the bit-identical conversion ledger), `research/comparators/GAP_TERMS_AUDIT_vs_ECBMC_2026-06-20.md` (gap classification), memory `project_belief_regen_ecbmc_dl` / `reference_ecb_rebase_wp2965` / `project_var_dl_nonmonetary_blowup`. Prototypes: `dynare/aux/aux_pQ_nm_dd.mod`, `aux_housing_trend.mod`. Live fixes: D1 `au_pac.mod:1102`, D2 `:2549/:2558`.
