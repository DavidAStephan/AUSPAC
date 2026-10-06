<!-- model-sha1: 0dcb3b66ceb1791874a29290bb5fbffee6696a25 | repo-head: c2e1ae9 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-01 -->

# A2 deep-dive — PAC targets that aren't clean cointegrations

**Question (as an ECB reviewer would put it):** your adjustment-cost targets error-correct to
stationary gaps rather than trending levels; no growth-neutrality correction exists for them;
`trend_component_model` rejects your potential-output trend because it is an accumulator whose
increment enters contemporaneously; and your theory target's trend is a composite CES potential.
Why, what does it cost, and why not adopt the ECB form?

> **ADOPTION ADDENDUM (same day, later session pass):** stages 1–2 of the closure scorecard
> (§6) were ADOPTED into `au_pac.mod` on 2026-08-01 by principal instruction: the ib anchor is
> now the capital-inclusive `ln_QN_nm_cyc`, and `c_hat` is a pure structural cointegration
> (`rho_c_aux=0`, LR content preserved leg-by-leg). Gates 3/3 PASS at each stage; pins
> regenerated at the 2026-08-01 vintage (new VAR monetary peak −0.3846 % @Q8); `kappa_c_gn`
> re-minted INVARIANT; `h_pac_c` regenerated (own-lag → 0). §1–§4 below describe the
> PRE-adoption model and are retained as the record of why; the register (§1.-3, §4.9) is the
> authoritative post-adoption state. Items 3+4 were NOT adopted (merged, estimation-gated, §4.9).

**Method:** 7-agent verification workflow, 2026-08-01 (facts from the live `.mod` via
`model_facts`; rulings from the register + scoping docs; ECB/Dynare reference side from the
Dynare 7.0 binary + wp736 + the App E/F record; both blocker claims empirically re-tested
against today's Dynare 7.0 preprocessor in scratch). Full agent transcripts:
`.claude/projects/.../workflows/wf_27dff815-e38/journal.jsonl`.

---

## 1. What is actually live (verified against the compiled model)

None of the four behavioural PAC targets is a clean trending-level cointegration, but they are
not all the same object either:

| Block | Host | Target | Target class | GN device |
|---|---|---|---|---|
| Consumption | `diff(ln_c_level)` :2194 | `c_hat` :2210 | AR(1) aux (ρ=0.581 [superseded — 0 since the same-day adoption], unit LR elasticity `a_c_y/(1−rho_c_aux)=1`) anchored to the **de-drifted potential accumulator** `ln_QN_cyc` net of govt + foreign-mining slices | **Minted literal** `kappa_c_gn=0.0718817812118743` on `(dln_y_star(-1)−g_y)` (:4446, live :2194) **plus** h-vector anchor-netting (:2179, M3 fix :2181-2188) |
| Business inv (nm) | `diff(ln_ib_level_nm)` :2316 | `ib_hat` :2221 | AR(1) aux (ρ=0.694) anchored to `ln_Leff_cyc − sigma_nm·rKB_hat` [superseded — `ln_QN_nm_cyc` since the same-day adoption] | **Live analytic kappa**: REGIME=0/2 PAC expectation replaced by `kappa_pac_ib·(target−ib_hat)` (:2311), `kappa_pac_ib = b0_ib(1−ρ)/(1−(1−b0_ib)β_pac ρ)` = 0.0763 (:4453) — an expression, cannot drift |
| Housing inv | `diff(ln_ih_level)` :2241 | `ih_hat` :2247 | AR(1) aux (ρ=0.699) anchored to `ln_Leff_cyc` | Same analytic form, `kappa_pac_ih` = 0.2373 (:4454, used :2236); plus the calibrated demographic accelerator `kappa_ih_pop·dln_pop_bar` |
| Employment (nm) | `diff(ln_n_level_nm)` :2326 | `n_hat` :2274 | The one **genuinely stationary** target — pure AR(1) of gaps (ρ=0.743), by deliberate design (population-double-count fix :2254-2265) | **Exempt by construction** — no trending anchor. ⚠ but it loads `(ln_rw_level(-1)/100)·a_n_rw`, a level reverting only at `lambda_rw_lvl=0.055` (test A2-3) |
| Mining inv | — | `ib_m_hat` | — | **h-vector netting**: target-lag loads only the cyclical proxy (:2500); persistent legs get zero PAC weight. NOT covered by `check_gn_residuals` |

The potential trend the targets anchor on is exactly what A2 says it is: `ln_QN = ln_QN(-1) +
dln_y_star` (:2452) with a **contemporaneous** increment that is a VA-weighted blend of five
sector potentials (:2846, weights 0.118/0.583/0.185/0.093/0.021), where `dln_y_star_nm` carries
contemporaneous endogenous capital growth off the live investment PAC via the PIM (:2554,
:2449), and `dln_y_star_nmk` recursively loads **lagged aggregate** `dln_y_star` (:2567). So the
trend is composite, simultaneous, and recursive. The `.mod` concedes the seam in-code (:2215):
realized targets load I(1) `ln_QN`, beliefs do not; full belief regen on I(1) members is
BK-infeasible.

**"No growth-neutrality correction exists" is false as stated.** The true statement: GN
coverage is *heterogeneous* — one minted, Tier-3-guarded literal (c), two live analytic
expressions (ib/ih), one netting device (mining), two exemptions-by-design (n, pQ). What does
not exist is a *uniform native* GN correction of the ECB-MC published-equation form.

## 2. Why AUSPAC does this (the causal chain, in order of force)

1. **BK necessity, not style.** The literal ECB gap-as-identity with feedback (`rho_ynm=1.0` [superseded] counterfactual — live 0.30,
   pure accumulator) is **explosive** on the AU system: max|eig|=1.0146; live 0.30 passes.
   ⚠ The sweep artefact (`dynare/test_yhat_E.m`) was deleted in `c1ef051` — number survives
   only in prose; recover via `git show c1ef051^:dynare/test_yhat_E.m` (test A2-11 below).
2. **AU data rejects several of the trending structural cointegrations** the ECB form needs:
   - Business-inv PAC: no admissible χ root; headline R²=0.1469, df_full variant ~0.09 —
     artefact fresh at `data/pac_blocks/results_business_inv.txt` (10-Jul-2026). The flat
     "R²=0.09" quote in older docs is the robustness variant, not the headline.
   - House-price levels cointegration: spurious (DW=0.13); gap-frequency income/user-cost legs
     insignificant.
   - Exports: cointegration is real but the genuine LR speed (b0_x=0.051 [superseded] historical estimate — live cyclical 0.3749) couples to a
     near-unit-root mode and flips the monetary IRF wrong-signed — data-confirmed but unusable.
   - Housing dd GN mint: wrong-signed (−0.0054) **at the 2026-06 speed b0_ih=0.4956** — now
     input-drifted (live 0.5397); sign at the promoted speed is untested (test A2-4).
3. **Stability walls per block** (PATH_B table): trade → I(2) NFA (narrowed: the BGP drift
   constraint cured the deterministic leg; residual wall is nominal-CA drift under HYBRID
   jumpers only); employment → forward-jumper divergence via I(1) `u_gap` in `pv_u_gap`;
   VA-price → explosive root at θ_rer=0.30. ⚠ The consumption "unit elasticity breaks BK
   edim 5→7" wall is **superseded** — `a_c_yh=0.419` [superseded] (the ECB unit elasticity (1−rho)·1.0) was live
   2026-06-23 → 2026-08-01 with all gates passing (now 1.0 after the rho_c_aux→0 adoption, LR unchanged); only the untested trending-*target* variant might
   still bind.
4. **Production-mode equivalence.** ECB-MC App E carries 0 forward leads — the family's
   production mode is backward-VAR PAC, which is exactly AUSPAC REGIME=0. The stationary-target
   choice costs fidelity only in the forward-MCE *diagnostic* regimes.

## 3. Why the ECB approach is not a drop-in (both legs re-verified 2026-08-01)

**Mechanical leg — confirmed today.** Dynare 7.0 (arm64, local binary):
- Contemporaneous endogenous increment on a `trend_component_model` target → named error
  ("A trend component model may not have leaded or contemporaneous endogenous variables on the
  RHS"), exit 1. The old `std::optional` crash story remains stale (does not reproduce).
- Trends must be pure RWs; all non-target LHS must be first differences; companion must be
  all-I(1) — AUSPAC's ~18 stationary belief-gap states cannot be members.
- **Composite PAC targets are hard-blocked** with a trend_component aux model
  ("Composite PAC target not allowed with trend component model").
- The 2-state mint idiom still works and reproduces the live literal **bit-identically**:
  fresh mint of `aux_consumption_dd.mod` → 0.0718817812118743 = `kappa_c_gn` at :4446.
- The obvious workaround — lag the increment (`y_star = y_star(-1) + d_star(-1)`) — passes the
  preprocessor **and** the full pac pipeline, BUT the minted h-vector/GN are bit-identical to
  the pure-RW mint even with ρ=0.30 increment persistence: Dynare treats the lagged increment
  as additive outside the companion. **Lagging buys syntax legality, not a GN that reflects the
  composite trend's dynamics.**

**Reference leg — the decisive finding.** FR-BDF and ECB-MC have the *same problem* (their
potentials are also composites: FR-BDF CES eq 24, ECB-MC `T_YER` = Cobb-Douglas over K, trend
productivity, trend participation, WAP, NAIRU) — **and neither solves it inside the machinery;
both avoid it**:
- FR-BDF pre-computes an HP trend-cycle split of the whole composite target *outside the model*
  (wp736 fn 19), forms expectations on the stationary part, and imposes GN as a
  coefficient-sum-to-unity restriction with a single scalar regressor — or drops the GN term
  where expectations are re-expressed in gaps (business inv, §4.6.2).
- ECB-MC feeds `growth=` a single pre-constructed univariate trend-growth state
  (`DE_H_Q_YER400`, a RW/slow-gain updater); accumulators (T_PRO, PIM capital) live outside the
  companions as ordinary identities. Compositeness is collapsed into one carrier before the
  native machinery ever sees it.
- The family also hand-rolls: E-SAT expectations are inverted-VAR policy functions; estimation
  is iterative OLS with h-refresh; ECB-MC's published equations carry ~24 unrolled companion
  terms. The one genuine plumbing difference vs AUSPAC is live h recomputation vs frozen
  literals (guarded here by Tier-3 Leg A/B).

**So the honest answer to the reviewer:** AUSPAC's offline 2-state mint + de-drifted carrier is
the same normalisation the reference models use — they pre-collapse the composite trend into a
univariate carrier exactly as `aux_consumption_dd.mod` does; the difference is that AUSPAC's
carrier is de-drifted (SS=0) because the gap-space architecture is what keeps the AU system
Blanchard-Kahn-determinate (`rho_ynm` sweep), and several of the trending cointegrations the
ECB form presumes are rejected on AU data.

## 4. What it costs (the issues it causes)

1. **Maintenance surface.** The minted literal requires the three-guard apparatus (Tier-3
   Leg B, `check_pac_restrictions` §7, pre-commit B/C) and orchestrator-decided re-splicing —
   the exact class of hand-patched seam `DYNARE_NATIVE_PAC_ROADMAP` notes was patched by hand
   four times.
2. **The :2215 seam.** Realized targets load I(1) `ln_QN`; frozen beliefs do not → a systematic
   PAC expectation error after permanent supply shocks. Currently an admitted, *unquantified*
   concession (test A2-7).
3. **`check_gn_residuals` partially audits dead objects.** Its ih/ib rows sum h-vectors that
   are dead in every regime (live expectation = analytic kappa), and its identity is true by
   construction; mining ib is outside coverage entirely (tests A2-2, A2-9).
4. **Muted cumulative demand transmission.** The damped gap discards part of the cumulative
   demand signal (documented trade-off behind the monetary-response depth; adjacent to the §4.3
   impact-undershoot family).
5. **Forward-regime fidelity ceiling.** Trending forward-MCE scenarios are out of reach without
   the Layer-D re-architecture (parked); the hand-rolled m=1 recursion is the closed substitute.
6. **A governance gap found by this deep-dive:** the register has **no §4/§5 item** for the
   trending-target re-architecture — the "parked" ruling lives only in scoping docs and memory,
   i.e. it is scoping-grade and formally homeless. Minting a §4 item is itself a deliverable.

## 5. The test workflow (ideas, ordered; full specs in workflow journal)

Phase 0 — MATLAB-free reads (do any time):
- **A2-2** Recompute live GN accounting for ih/ib with the analytic kappas vs the dead-h-vector
  rows `check_gn_residuals` prints; check the RDP GN table against it. [cheap]
- **A2-9(i)** Static trace of mining `pac_ib_m` netting: show persistent legs get zero weight. [cheap]
- **A2-11** Recover the deleted `rho_ynm` sweep (`git show c1ef051^:dynare/test_yhat_E.m`) and
  re-run it once so max|eig|=1.0146 has a current artefact instead of prose. [cheap]

Phase 1 — offline mints in scratch (no repo writes):
- **A2-4** Re-mint the housing dd GN at the promoted `b0_ih=0.5397` (frozen mint used 0.4956).
  Does the wrong sign survive? Either way the PATH_B housing row gets re-dated. [cheap]
- **A2-5** ~~Lagged-increment probe~~ **DONE 2026-08-01** (this session): preprocessor accepts,
  pipeline mints, but the mint ignores increment dynamics. Remaining leg: variant C (add one
  stationary companion member → expected reject, isolating the all-I(1) blocker). [cheap]
- **A2-6** Surrogate-fidelity check on `kappa_c_gn`: measure the actual persistence of
  `dln_y_star−g_y` from the solved model and re-mint with an AR-increment target at that ρ;
  bound the surrogate error. (Today's A2-5 caveat suggests Dynare may ignore the increment's
  dynamics in the mint — if so, that is itself the finding: the mint idiom cannot price
  composite-trend persistence, and the bound must be computed analytically.) [moderate]

Phase 2 — one dynamic harness, single serial MATLAB session (never concurrent with gates):
- **A2-1** Permanent-supply-shock closure audit: |target − level| → 0 by H=200 for all four
  blocks; the transient wedge is the measured "cost of stationary targets". [moderate]
- **A2-3** Employment exemption stress: is n_hat's LR response to a permanent productivity
  shock exactly zero, given the `ln_rw_level` loading? The one candidate hole in the GN map. [moderate]
- **A2-7** Price the :2215 seam: wedge path between the frozen h-vector expectation and the
  ex-post realized discounted target-growth sum along the A2-1 path. [moderate]
- **A2-9(ii)** Mining closure under a permanent `pcom_bar` shock. [cheap, batched]

Phase 3 — vintage refresh (own session; panel rebuild required):
- **A2-8** Re-run the trending-target PAC rejections (ib first, then ih) on the 2026Q1 panel
  (132 obs). Survival re-dates the parked ruling; an admissible χ root would upgrade the record
  to "short-sample rejection" — an evidence update, not a production change. ⚠ rebuild
  overwrites gitignored `estimation_data.mat`; re-run the standard rebuild after. [expensive]

Phase 4 — the deliverables:
- **A2-10** RDP defence: the device-taxonomy table (§1 above) + the FR-BDF/ECB precedent (§3)
  as a written answer to A2, every cell backed by a Phase 0–3 artefact.
- **A2-12** Mint a register §4 item for the trending-target re-architecture so the parked
  ruling has a register home (fixes the §4 governance gap).

## 6. Closure experiments (run 2026-08-01, second workflow) — scorecard

Five experiments on scratch clones (repo untouched; REGIME=0 only; all deltas vs a scratch
baseline that reproduced the committed pins to <0.2% rel; harness + artifacts under the session
scratchpad `a2close/`, summary numbers verified against `results.txt` on disk).

| # | Residual difference | Verdict | Key evidence |
|---|---|---|---|
| 1a | Structural levels cointegration, consumption (`rho_c_aux→0`, LR content preserved) | **CLOSABLE-NOW (structure)** | BK PASS, spectrum unchanged (ex-unit 0.987285), supply closure preserved; monetary yhat_au peak −0.3892 vs −0.3694 (~5% deeper), pi_au identical |
| 1a′ | … with ECB-magnitude income legs (β_l=0.82, β_t=0.11, wealth base 0.07; property leg **excluded** — AU estimate significant wrong-signed, per the 2026-06-14 rule) | **CLOSABLE-WITH-WORK — the historical BK wall has FALLEN** | BK PASS (the "sweep-refuted ~0.8 on the 55%-of-GDP block" finding is superseded post-D1/D2); cost: c peak −2.548 vs −1.775 (+44%), yhat_au −0.4428 @Q11 vs −0.3694 @Q8 (+20%, 3q later); pi_au peak unchanged; supply closure intact |
| 1b | Capital-inclusive investment anchor (`ln_QN_nm_cyc`, OITR analog) | **CLOSABLE-WITH-WORK — historical wall did NOT recur** | BK PASS; k* drift −0.0037% @H=200 vs the documented +0.32 (4 orders smaller, closing); monetary near-baseline. Config-confounded: the analytic-kappa expectation (not the old frozen h-literal) is likely what tames the K→Y*→target→K loop. REGIME=1 path :2305 untested |
| 2 | Gap-as-identity (`rho_ynm=1.0` [superseded] counterfactual) | **WALL-STANDS, current-dated** | max\|eig\|=1.015293 (complex pair, ~79q spiral), supply neutrality destroyed (ln_Q +2.12% for a +1% TFP step). NEW: **0.95 also fails** (1.002974) — wall tighter than the deleted artefact implied; mode invisible at H=40, needs H≥200. Replaces the artefact deleted in `c1ef051` |
| 3 | dd-kind member in the belief companion | **CLAIMED WALL REFUTED at mint level** | A mixed **var_model** companion (stationary gaps + diff-target dd member) mints h + GN with zero errors at 3-member, 23-member, and composite-target rungs; GN = 0.0718817812118743 **bit-identical to live kappa_c_gn** in every configuration. The all-I(1) rule is trend_component-only. Adoption = re-open the closed insulated-belief-VAR ruling + re-estimate a diff-form belief law + h-regen cascade |
| 4 | Multivariate expectation for ib/ih (M3 netting device) | **PARTIAL — device proven, magnitudes unresolved** | Netting kills the historical +0.22 permanent overshoot (wedges decay; BK PASS), but the stale-vintage revived h-vectors amplify monetary transmission (ib peak +40%, ih +34%, yhat_au +10%). Needs a re-mint against current targets before attribution |
| 5 | Frozen minted literals vs live recompute | **FROZEN-BY-CHOICE** (principal ruling) | Tier-3 + pre-commit guards re-derive every frozen literal against source on each sync check — drift is structurally detected, so freezing carries no silent-staleness hazard. E3 bonus fact: the GN scalar is companion-configuration-independent |

**Reading of the whole board.** The architecture-level differences (1a-structure, 1b, 3, 4) are
all closable or provisionally closable under the *current* model — the walls that forced the
stationary-target design were properties of the pre-D1/D2, frozen-h-literal era, and two of
them no longer bind. What stands is exactly one wall — the damped gap primitive (item 2), now
with tighter, current-dated evidence — plus a magnitude/repricing question wherever closure
deepens the monetary response (1a′ +20%, 4 +10%), which is a re-pin decision, not a stability
one. Adoption of any of 1a′/1b/3/4 requires: formal register re-opening of the touched rulings
(insulated belief VAR for 3; the :2217-2220 anchor ruling for 1b; the analytic-kappa idiom for
4; coefficient policy for 1a′ since `rho_c_aux=0.581` [superseded] (adopted to 0 same day) is an *estimated* speed being replaced by
an imposed structure), then the full gate battery ×3 regimes + repin cascade. All experiment
verdicts are REGIME=0-scoped; forward regimes untested.

## 7. Corrections this deep-dive feeds back into the record

- `kappa_c_gn` = **0.0718817812118743** — the 0.0608 in the June GN-comparison doc is historical.
- The consumption **edim 5→7 wall row in PATH_B is stale** (unit elasticity adopted 2026-06-23,
  gates pass); only the trending-target variant is untested.
- The exports **I(2) wall is narrower than quoted** (BGP constraint cured the deterministic leg).
- "R²=0.09" for business-inv is the **df_full variant**; headline measured-series run is 0.1469.
- The housing **−0.0054 mint is input-drifted** (b0_ih 0.4956 → 0.5397).
- The **rho_ynm sweep artefact is deleted** (prose-only; recoverable from git).
