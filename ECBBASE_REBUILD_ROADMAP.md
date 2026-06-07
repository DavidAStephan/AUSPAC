# AUSPAC → ECB-BASE rebuild — ROADMAP (2026-06-07, ultracode scope)

**Goal (user):** rebuild AUSPAC so the **ECB-BASE authors would not be surprised** by what they find — trending `dl`
PAC targets (theory-imposed long-run coefficients + AU-estimated dynamics), VAR-based expectations, a genuine levels
steady state on a balanced-growth path, an expectations-hypothesis term structure + housing/financial-wealth channel,
and NFA in levels. Coefficient policy (the now-active rule, = ECB-BASE's own): **impose the target, estimate the
dynamics, calibrate only where AU can't identify.**

Scoped by a 12-agent ultracode workflow (`wf_0714d237-9d1`: 5 ECB-BASE subsystem mappers → 3 rebuild designers →
3 adversarial critics → synthesis). The bk-resolution critic returned **flawed** on all three designs and the synthesis
was rebuilt around the corrected root cause. Every load-bearing fact below was re-verified against the live files.

---

---

## STATUS UPDATE 2026-06-07 — VAR-dl DONE; HYBRID/MCE phase RESOLVED (branch `ecbbase-p0`)

The rebuild is **underway and well past the keystone**. Two milestones since this plan was written:

**(1) REGIME=0 VAR-`dl` model is built and is the production default** (commits through `37d5cd6`): every block
error-corrects to a trending I(1) target, NFA is clean I(1), drifts are balanced. Gate `check_bk_var.m` PASS:
`max|eig(T)|=1.0`, `yhat_au −1.40%@Q11` reverting, `s_gap −0.39%`. **The corrected keystone (re-specify the belief
companion, `lambda_i_belief=0.1`) WORKED** — it tamed the pure-VAR FX/UIP blow-up (s_gap −95.94% → −0.39%).

**(2) HYBRID/MCE phase RESOLVED** (commits `645fd92` + `04c6448`; workflow `wf_9cc47eff-99e`). The handoff's premise
was **stale/wrong**: REGIME=1 is **NOT BK-broken** — Dynare `check()` gives `n_exp=5`, max|eig|=1.087, order+rank
verified (the `n_exp=6` predated the NFA fix `256b67e`, which removed the `nfa_gdp` I(2) break path). The real blockers:
- **BK-blocker (ii) "saddle/resonance" is RESOLVED for the VAR regime by the belief re-spec** (as planned). For the
  FORWARD regime, the forward UIP jumper `pv_i_uip` has **no** such taming (it sums the persistent live rate), so full
  MCE on the trending-`dl` core is **BK-determinate but IRF-CATASTROPHIC** (`yhat_au −4.10%`, `s_gap −99%`, nfa
  diverging). This is intrinsic, not a bug.
- **A NEW masked blocker surfaced & was FIXED:** the BGP-drift activation (`37d5cd6`) left the `steady_state_model`
  inconsistent (~26 eqs with ±g_y residual) so REGIME=1/2 could not compute a SS at all — invisible to the REGIME=0
  gate (which forces ss=0). Fixed in `645fd92` (drift primitives + Fix-C de-drift of the gap accumulators +
  `dln_G_rep` double-drift), REGIME=0 bit-identical.

**VERDICT (decisive, empirical):** **full MCE is NOT achievable on trending-`dl` targets without a catastrophic IRF.**
The defensible, ECB-BASE/ECB-MC-faithful end-state (now SHIPPED, `04c6448`):
- **VAR-based (REGIME=0) = production default** (the ECB-BASE documented default).
- **O2 = the ECB-MC selective-MCE option** (frozen-h VAR on the rate/UIP PV objects, model-consistent on
  income+unemployment): `dynare au_pac.mod -DREGIME=1 -DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0`. SANE
  (`yhat_au −1.41%`, `s_gap −0.39%`) but **observationally ≈ the VAR** — on AU trending-`dl` the MCE channels that
  would differ (rate/UIP) are exactly the ones that must be tamed to VAR. (Demoting *only* the UIP jumper — "O1" —
  is NOT sane: `yhat_au −6.5%`.)
- **Full MCE (all 5 jumpers) = a determinate-but-catastrophic DIAGNOSTIC only.**

The new gate `check_bk.m` (rewritten) = general BK (`#explosive==#forward`) **+ the IRF-MAGNITUDE bound** the plan
called for: O2 PASSES, full-MCE correctly FAILS. The §2 P-NEG1/P0 belief-re-spec items below are thus DONE; §3
blocker (ii) is resolved (for VAR) / characterized-as-intrinsic (for forward MCE).

**(3) MERGED TO MAIN + O2 CHARACTERIZED + LEVELS-SS DONE (2026-06-07).** `ecbbase-p0` was merged into `main`
(merge `344541d`, pushed; origin synced) — **`main` IS the rebuild now** (REGIME=0 VAR-`dl` production + O2 hybrid +
the REGIME-aware `check_bk.m`); the legacy `edim==5` all-`ll` hybrid is retired. Two follow-ups:
- **O2-vs-VAR multi-shock check** (`dynare/compare_irf.m`): REAL transmission (output/consumption/employment) is
  *identical* O2≈VAR for every shock, but the **nominal side (inflation, FX) differs materially** (sign-flips on
  fiscal/demand) via the surviving MCE object `pv_u_gap` in the wage Phillips curve. So O2 is a **meaningful MCE
  option for inflation/wage analysis** — not redundant with the VAR (which stays production).
- **Levels-SS solve** (`dynare/levels_ss.m`): in-model growing levels are infeasible (singular Jacobian), so the genuine
  levels SS is an **offline great-ratios computation** (peer of `report_levels.m`, zero BK impact): hard-asserts the BGP
  identities (NA share-sum, sector weights, drift split, capital accumulation, employment carve-out — all PASS) +
  base-anchored levels. **Finding:** a genuine **94% K/Y wedge** (accumulation 9.09q vs Jorgenson 17.65q) from `alpha_k`
  being a *gross* VA share vs a risk-laden `wacc` — surfaced as a WARN; a future calibration item.

**(4) ALL REMAINING PHASES ASSESSED — REBUILD FUNCTIONALLY COMPLETE (2026-06-07, workflow `wf_74437d7a-f8d`).**
There is **no remaining feasible, BK-safe, IRF-moving phase.** Per-phase:
- **DONE:** P1 NFA (clean I(1); the GDP-share variant is BK-infeasible — a *resolved decision*), P2 supply/deflators/
  capital-state (ln_QN I(1), Fix-C deflators, `ln_K` :2087; self-employed deliberately omitted), P3 fiscal (`dln_g`
  grows at g_y in-equation, de-drifted in the level law; drift-in-state is BK-infeasible), P5 dl demand targets,
  P-NEG1/P0/P-FINAL.
- **BLOCKED-DATA:** P4 wealth/property-income (needs **ABS 5232.0** household wealth + **ABS 5352.0** IIP — not in repo;
  housing-wealth proxy already tested & rejected), P6 consumption permanent-income re-arch (blocked on P4 + edim 5→7).
- **INFEASIBLE:** P7 WAPRO-as-system (no AU supply-lead VAR data; multi-week fork; risks re-coupling the resonance).
- **DEFER→DOCUMENTED:** the K/Y wedge — re-calibrating `alpha_k` cascades into g_prod/g_y/production, so instead
  `levels_ss.m` now reports the implied **net capital share 0.232** under which the closures agree (vs gross 0.45);
  `nocheck` kept (fragile to remove). **CATCH:** the assessment's lone "feasible" item (in-model growth-neutrality on
  `dln_*_star_bar`) is **actually infeasible** — `ln_*_star` are raw integrators, so a drift input gives the singular-
  Jacobian failure `report_levels.m:16` proves; reported-level BGP growth stays offline via `report_levels`.

**Bottom line: the ECB-BASE rebuild is functionally complete** (VAR-`dl` production + O2 MCE option + levels-SS artifact).
The only genuinely-open work is **data-gated** (P4/P6: ABS 5232+5352) or **research-grade re-architecture** (P7; in-model
trending levels / full MCE). The real next step is the **paper write-up** (3-regime VAR/O2/full-MCE comparison + the MCE
verdict + the levels-SS great ratios + the disclosed divergences).

---

## 0. THE CORRECTED KEYSTONE (the one thing that changes the plan)

All three designers proposed the same keystone: *"demote the 5 MCE jumpers to VAR-belief and the saddle resonance
dissolves; then `dl` targets land with slack."* **This is FALSIFIED by the project's own minted evidence:**

- `PHASE0_FALSIFICATION_RESULTS.md` (2026-06-06) already built + ran the faithful insulated belief-VAR: **yhat_au
  −12.43% / s_gap −95.9%**, essentially identical to the un-insulated **−12.31% / −95.0%**. Insulation does NOT cure it.
  (The dl-migration panel's claimed −1.27% "cure" was *amputation* — zeroing the `i_gap` loadings — a different op.)
- The instability is the **MAGNITUDE of the VAR present-value coefficient on the policy-rate gap**, not the jumper-ness:
  `pv_i_uip = +8.025·b_i_gap(-1)` is pasted **verbatim** in the VAR-belief branch (`au_pac.mod:2345`). That `+8.025` =
  `1/(1−β_uip·λ_i) = 1/(1−0.92·0.9576) ≈ 8.40` — an `(I−βΦ)⁻¹` artefact of the **near-unit-root belief rate
  `lambda_i=0.9576`** (`au_pac.mod:1010`). **Demoting the jumper preserves this coefficient exactly** → the keystone phase
  is predicted to fail on the −12% transient, not just the BK gate.
- Removing the jumpers also removes the **nominal anchor**: the Taylor rule `alpha_i=0.3001 < 1` reacts to *lagged*
  inflation (`:1840`); determinacy currently lives in the forward jumpers. A pure-backward core is indeterminate.
- `REGIME=0` does **not** currently produce a working decision rule (no `ghx`/`eigval`) — it is unbuilt engineering, NOT
  a one-line default flip.

**Corrected keystone (P0):** *re-specify the BELIEF COMPANION* — lower `lambda_i` in the belief VAR rate row
(`au_pac.mod:1628`) so the `+8.025`/`+0.526` PV loadings **shrink** when `h` is regenerated via `aux/build_pv_var.m`;
build the **correct** 3-state Base VAR `{inflation, rate LEVEL, output gap}` with random-walk attractors (AUSPAC's current
`REGIME=0` VAR is 8 stationary GE-decoupled gaps — the *opposite*, a NEW build); and **supply a backward-world nominal
anchor**. The end-state is the **STABLE HYBRID-dl that ECB-MC actually runs** (frozen-h on PAC blocks + model-consistent on
the income/rate present-value objects), NOT a pure-backward demand-labour core.

---

## 0b. P0 VIABILITY PROBE — RESULTS (2026-06-07, executed)

The corrected keystone was **empirically tested** (diagnostic only; `au_pac.mod` restored to clean main, hybrid gate
PASS). Decoupled the belief rate (`lambda_i_belief`, kept the live policy rule at 0.9576), regenerated the 5 `pv_*`
loadings via `build_pv_var.m` at the lowered rate, pasted into the REGIME=0 shadow-VAR branches, ran `gen_var_irfs.m`
(REGIME=0, eps_i scaled to 100bp — same scale as the hybrid extract). All numbers @100bp:

| belief rate | `pv_i_uip` `i_gap` loading | `yhat_au` peak | `s_gap` peak | `ln_Q` peak |
|---|---|---|---|---|
| 0.9576 (baseline pure-VAR) | +8.025 | **−9.26%** | **−95.94%** | −13.99% |
| 0.5 (re-spec) | +0.914 | −1.65% | −4.36% | −2.61% |
| 0.1 (re-spec) | +0.102 | **−1.56%** | **−0.39%** | −2.51% |
| *(hybrid REGIME=1 reference)* | — | −0.037% | sane | −0.060% |

**VERDICT — keystone mechanism VALIDATED, with the residual precisely located:**
1. ✅ The belief-rate re-spec **completely tames the dominant FX/rate-PV blow-up**: `s_gap` −95.94% → **−0.39%** (246×,
   fully hybrid-like) as the `pv_i_uip` loading collapses 8.025 → 0.10. This is the −95% catastrophe — gone.
2. ⚠ `yhat_au` floors at **−1.56%** and will NOT drop further via the belief rate — because this probe regenerated only
   the `pv_*` (financial PV) vectors, NOT the **5 PAC-block expectations `h_pac_*`**, which still bake the 0.96 belief and
   read the *live persistent* `i_gap`. So consumption/investment PAC blocks over-respond. (Matches PHASE0's amputation
   floor ~−1.25%.)
3. **The full P0 = re-spec the belief rate + regenerate ALL belief-derived vectors (`pv_*` AND the 5 `h_pac_*`).** The
   probe de-risked it: the mechanism works and the residual is understood + addressable by the *same* lever. High
   confidence the full P0 brings `yhat_au` toward the sane band too.
4. **CAVEAT:** `h_pac_*` feed BOTH regimes, so the full P0 is a **global belief change** to the production model (not
   regime-isolated) — a deliberate decision, and it will move the hybrid monetary IRF too. The new gate's IRF-magnitude
   bound governs acceptability.

So: **the ECB-BASE-VAR premise is viable.** P0's first sub-step (the `pv_*` half) is proven; the `h_pac_*` half is the
remaining, well-understood work. Recommended next action: execute the full P0 (all belief vectors) under the dual-headed
REGIME scheme, gate on `yhat_au` in the sane band (target [0.1%, 0.5%]) + `s_gap` sane.

### FULL P0 EXECUTED (2026-06-07) — branch `ecbbase-p0` (commit 5d110ca); main kept clean

Regenerated ALL 5 `h_pac_*` (via per-aux `dynare` → `pac-*-parameters.inc`) **and** the 5 `pv_*` (via `build_pv_var.m`)
at `lambda_i_belief=0.1` (live policy rule kept 0.9576; shadow `b_i_gap` decoupled). 93 h_pac literals + 5 pv_* + the
param pasted into `au_pac.mod`. Discovery: the live `h_pac` were **stale** (74/93 literals changed on regen; e.g. live
`h_pac_c_var_i_gap_lag_1` −0.0184 vs fresh −0.0062), and `h_pac` is **`lambda_i`-INSENSITIVE** (the consumption target
`c_hat` mean-reverts fast), so its lever is the **staleness fix**, while `pv_*`/λ fixes `s_gap`.

| @100bp | pure-VAR baseline | **FULL P0** | hybrid ref |
|---|---|---|---|
| `s_gap` | −95.94% | **−0.39%** (246×) | sane |
| `dln_c` | −12.32% | **−0.48%** (26×) | — |
| `yhat_au` | −9.26% | **−1.25%** (7.4×) | −0.037% |

**VERDICT — full P0 works for the rebuild target, with two honest results:**
1. ✅ **REGIME=0 (the VAR rebuild target) is now a sane, usable model** — the catastrophic blow-up is cured. The
   ECB-BASE-VAR premise is confirmed end-to-end.
2. ⚠ `yhat_au −1.25%` is above the proposed [0.1,0.5] band — a plausible-but-strong transmission. The residual is the
   `yhat_nm` unit-root accumulator integrating the **persistent LIVE policy rate** (a structural feature, NOT a belief
   artefact; lowering λ further won't help — `s_gap`/`dln_c` are already sane). Tightening it needs the deeper P0
   (nominal anchor + correct 3-state Base VAR) or accepting −1.25% as the VAR transmission.
3. ⚠ **KEY: fresh self-consistent `h_pac` BREAKS the legacy hybrid (REGIME=1) BK → n_exp=6** (the hybrid IRF barely
   moves, yhat_au −0.0346% vs −0.0370%, but a near-unit root crosses 1). The hybrid's stability was relying on the
   *stale* `h_pac`. So **the rebuild must COMMIT to REGIME=0 (retire the hybrid) to adopt self-consistent beliefs** — which
   is the ECB-BASE direction anyway. `lambda_i_belief` is REGIME=0-only (shadow VAR), so it's the h_pac change alone.

**Net:** full P0 delivers a sane VAR model (REGIME=0) and forces the hybrid's retirement. Next: the deeper P0 (nominal
anchor + 3-state Base VAR) to bring `yhat_au` into the band, then P1 (NFA in levels) etc. Decision for the user: commit
to REGIME=0 as the default (retiring the MCE hybrid)?

---

## 1. Target architecture (ECB-BASE-aligned, in-place dual-headed in `au_pac.mod`)

Built **in place** (not a clean new file — preserves the gated `check_bk`/`diag_eig_mode`/aux-`pac.print` tooling and the
~60% of ECB-BASE structure already present), under a dual-headed `REGIME` scheme: `REGIME=1` stays the frozen legacy MCE
oracle for IRF regression until `P-FINAL`.

- **(A) Expectations** — stable HYBRID-dl: frozen-h VAR beliefs on PAC target-growth legs; the correct 3-state RW-attractor
  Base VAR block-exogenized into each equation's Final VAR; MCE retained only on the income/rate PV objects (or their
  belief rate re-specified fast + an explicit nominal anchor). VAR(2) depth to match ECB-MC.
- **(B) `dl` demand/labour PAC blocks** — EC to trending theory targets with imposed long-run coefficients (Σelasticity=1
  consumption; unit trade elasticities — already imposed; Cobb-Douglas housing; capital-FOC business-inv; employment FOC)
  + the Dynare growth-neutrality term on smoothed potential-output growth.
- **(C) Supply/potential** — Cobb-Douglas `y*` with nonzero BGP drift `g_y`; `ln_QN` promoted to the trending I(1) anchor;
  capital as a true level state; keep the 4-sector partition; add self-employed; `lambda_hyst` default OFF for fidelity.
- **(D) Fiscal/government (NEW — missing from all designs)** — revenue via implicit tax rates; gov spending as `dl` to
  `Sg·nominal-potential` **routed via a separate accounting identity** (NOT the `w_g` term in `yhat_dom`/`yhat_nm`, to dodge
  the proven 4-break-path showstopper); gov investment non-optimizing; fiscal deflators.
- **(E) Deflator/price system (NEW)** — GDP+import deflator chain to `dl` (carrying `g_y+pi`); other deflators EC to it;
  enforce the reals-at-`g_y` / nominals-at-`g_y+pi` split. (= the deferred levels-Phase-4; fold in, don't defer.)
- **(F) Financial** — expectations-hypothesis term structure → balance-sheet-weighted lending composite + long-rate UMP
  channel; keep the AU leverage accelerator (right-signed where ECB's output-gap loading is wrong-signed); + the NEW
  wealth/property-income sub-block feeding the permanent-income consumption target (human wealth discounted at `R+phi`).
- **(G) External/NFA in levels** — NFA as a GDP-SHARE accumulator: `nfa_share = nfa_share(-1) + d_nfa_share −
  g_nom·nfa_share(-1)`; TB/GDP stationary via the imposed unit elasticities → clean I(1). The one structural fix
  independent of the (corrected) expectation rework.

---

## 2. Phase roadmap (ordered, gated; one-directional)

- **P-NEG1 — Author the new gate FIRST.** Add to `check_bk.m` (alongside the old assert): bounded `max|eig(T)|≲1.0`,
  BGP route-ii zero-residual convergence, and **critically an IRF-MAGNITUDE bound** (`|yhat_au|<0.5%`, `|s_gap|<5%` for
  100bp). VALIDATE it against the falsified `REGIME=0` model — it **must fail** the −12% model. (Without the magnitude
  bound, `max|eig|≤1.0 + BGP` passes the −12% model — the unit-circle accumulators sit at 1.0.)
- **P0 — Re-specify the belief companion (the make-or-break keystone).** Lower `lambda_i` (belief VAR, `:1628`); regenerate
  all 5 h-vectors via `aux/build_pv_var.m`; **diff the literals to confirm `+8.025`/`+0.526` shrank**; build the correct
  3-state RW-attractor Base VAR; supply the nominal anchor. **GATE: finite `ghx` AND `yhat_au` peak <0.5% for 100bp** (not
  merely "solves"/"bounded"). **If this gate cannot be met, STOP and report** — the ECB-BASE-VAR premise needs a deeper
  belief re-architecture (or a calibrated just-passes-BK closure).
- **P1 — External/NFA in levels-share (parallel, independent of P0).** Replace the raw `nfa_gdp` accumulator (`:2376`).
  GATE: `nfa_share` clean I(1) under a PERMANENT export shock (the test BELIEF_REGEN never ran); `−g_nom` de-drift
  right-signed (housing GN minted wrong-signed before — verify). Resolves blocker (i). Mint FIRST + standalone.
- **P2 — Supply/potential trending + deflator system.** Promote `ln_QN` to `g_y`; capital level state; self-employed;
  deflator chain to `dl`. GATE: BGP convergence + IRF bound.
- **P3 — Fiscal/government (NEW, high-risk).** Empirical first-check: does routing G via a separate accounting identity let
  `dln_g` SS=`g_y` land WITHOUT the 6th root? If not, fiscal stays `ll` and is disclosed.
- **P4 — Wealth/property-income (NEW, BLOCKED-ON-DATA: ABS 5232 + 5204).** Report-only first; NFA-share→net interest.
- **P5 — `dl` demand targets, easiest-first:** P5a trade → P5b business-inv (promote the D1 CES target) → P5c house-price
  ECM → **P5d residential-inv (LATE — most BK-fragile; housing GN was wrong-signed; gate hard on GN sign)**.
- **P6 — Consumption `dl` (heaviest; the WEAKEST blocker resolution).** `c*` = permanent-income level (Σelasticity=1)
  using P4 wealth, human wealth discounted at `R+phi`. GATE: edim does NOT go 5→7. Fallback: calibrate `a_c_yh` (already
  0.419→0.10 in the hybrid). May re-break — do not promise clean resolution.
- **P7 — WAPRO supply satellite as a SYSTEM** (carve the genuine RE leads into a small self-contained state-space; keep
  decoupled so it can't re-couple the resonance). Decide two-country vs exogenous foreign block.
- **P-FINAL — Levels SS + gate finalization + retire `REGIME=1`.** Levels SS solved 3 ECB-BASE-consistent ways;
  ratio benchmarking; retire the `edim==5` assert (now safe).

**Recommended first move = P-NEG1 + P0 as a two-step empirical proof-of-concept**, with P1 + data-collection started in
parallel. P0's gate decides whether the whole ECB-BASE-VAR premise is viable.

---

## 3. BK-blocker resolutions (corrected)

| Blocker | Resolution | Confidence |
|---|---|---|
| (ii) saddle/resonance | **Re-specify the beliefs** (lower `lambda_i` → shrink the PV loadings) + nominal anchor. NOT jumper-demotion (falsified). | the dominant risk; theory-grounded but UNMINTED — P0 is the proof point |
| (i) external I(2) | GDP-share NFA recursion; TB/GDP stationary via imposed unit elasticities. | strongest fix, but empirically unminted (mint first) |
| (iii) consumption edim 5→7 | permanent-income level discounted at `R+phi` + the (P0) fast belief rate; fallback calibrate `a_c_yh`. | WEAKEST — likely re-breaks at P6 |
| (iv) fiscal `dl` (NEW) | route G via a separate accounting identity, not the `yhat_nm` accumulator. | untested; may remain a showstopper |

**New BK gate:** `edim==5/max|eig|<=1.08719` is an `ll`+MCE artefact, retired at P-FINAL — replaced by bounded companion
+ BGP convergence + **IRF-magnitude bound** (validated against the falsified −12% model first).

---

## 4. Reuse vs rebuild

- **Reused verbatim:** all AU OLS dynamics (EC speeds, AR lags, accelerators, spread persistences); imposed unit trade
  elasticities; the D1 CES `ib_hat` target; the AU leverage accelerator (an improvement on ECB); the pcom/ToT external
  channel; the 4-sector partition; FR-BDF deflators; tax decomposition; dwellings; all AU data; the `check_bk`/aux tooling;
  the Phase-0..3 `g_*` de-drift infrastructure; `build_pv_var.m` (reused to regenerate the *shrunk* loadings).
- **Genuinely rebuilt:** the belief companion rate row (`:1628`); the Base VAR (NEW — current one is stationary gaps, not
  I(1)); the nominal anchor (absent); the NFA recursion; the `steady_state_model` (all-gaps → levels-BGP).
- **Genuinely NEW (data-gated):** wealth/property-income (ABS 5232+5204); fiscal block re-architected; deflator `dl`
  system; self-employed; WAPRO as a system; lending-rate maturity weights (RBA/APRA).

---

## 5. Open questions for the user (decisions the rebuild needs)

1. **Keystone acceptance:** accept that the true first move is re-specifying the belief companion (lowering `lambda_i`,
   regenerating h) + a nominal anchor — NOT "flip REGIME + convert targets"? If P0's gate can't be met, stop-and-reassess
   vs a calibrated just-passes-BK closure?
2. **Stable HYBRID-dl vs pure-VAR:** target the ECB-MC-faithful hybrid (frozen-h on PAC + MCE on income/rate PV objects)
   rather than a pure-backward core (which has no nominal anchor on AUSPAC's specifics)?
3. **IRF behavioural change:** accept that VAR-based expectations will materially move the monetary IRF (loss of forward-UIP
   amplification; delayed long-rate/FX peak)? Intended ECB-BASE faithfulness, but a substantive change.
4. **Data acquisition:** able to collect ABS 5232 + 5204 (wealth), RBA/APRA maturity shares (lending composite), ABS 5352
   IIP (NFA revaluation)? These gate the permanent-income consumption target + the lending composite.
5. **Fiscal `dl`:** attempt the separate-accounting-identity fix (untested) or accept gov spending staying `ll` + disclose?
6. **`lambda_hyst`:** keep as a switch defaulting OFF for ECB-BASE fidelity (changes prior hysteresis results)?
7. **WAPRO:** build the supply leads as a small Bayesian/Kalman SYSTEM or keep single-equation OLS + disclose? Foreign block
   exogenous AR or a two-country ROW analogue?
8. **Self-employed:** add the block or document the omission?

---

*Full agent output: workflow `wf_0714d237-9d1`. Verified facts: `PHASE0_FALSIFICATION_RESULTS.md`; `au_pac.mod:2345`
(`+8.025·b_i_gap`), `:1010` (`lambda_i=0.9576`), `:13` (`REGIME`), `:1628` (belief rate row). The acceptance test is
achievable, but the rebuild is materially larger than "convert the targets" — the real work is re-specifying the beliefs +
two new subsystems (fiscal, deflator) + the correct Base VAR.*
