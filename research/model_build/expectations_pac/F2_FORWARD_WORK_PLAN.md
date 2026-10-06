# F2 (ECB-MC residual-gap re-architecture) — FORWARD WORK PLAN

**Status:** ✅ F2-FULL COMPLETE, REFINED & MERGED TO MAIN 2026-06-14. Final ratified calibration: **monetary
−0.321%** (near paper −0.36%), **commodity +0.72%** (in benchmark), **gap PROPERLY STATIONARY** (all 69 shocks
revert; trend-cointegration fix `theta_dem=0.05`, `67e51a8`), both gates PASS, max|eig|=1.0. ALL user calls made:
commodity magnitude = keep de-muted; belief = cointegrating gap (exact belief=realized infeasible, intrinsic);
de-muting level = keep theta_dem=0.05 (gap vol 3.46× vs data = informational de-muting cost, IRF-irrelevant).
Commit chain: scaffold→`kappa_xq`→carve B→THE FLIP `4461291`→smoothed commodity `957e4de`→eps_q/ln_q_nm_real
`68df67d`→belief-overshoot finding `6628a61`→**trend cointegration `67e51a8`**. REMAINING (deferred, user call):
paper §7 re-pin to −0.321% (dropped — tokens); optional vestigial-diagnostic cleanup (yhat_E/sd_gap, harmless).
This is the single document to resume from.

> ## ★★★ HEADLINE (2026-06-13): F2 IS BK-FEASIBLE — the plan's central risk is RETIRED ★★★
> The offline flip probe (throwaway `au_pac_flip.mod`, market term `w_qn_nm·yhat_nm → yhat_nm_resid` at `:2004`)
> **PASSES**: `backward=1`, **`max|eig(T)|=1.000000`** (bounded, NO resonance), monetary **de-mutes 5×**
> (`yhat_au −0.081% → −0.408%`, `ln_Q −0.379% → −0.533%` — toward the paper −0.36%/−0.58% and the un-damped
> target ~−0.63%), and **all 5 non-monetary shocks REVERT**. The §0/§4 pessimism ("irreducible break-risk… a real
> chance F2 cannot be made BK-stable") is **empirically refuted**: the potential-subtraction in the residual
> supplies the level attractor the bare `rho_ynm=1.0` accumulator lacked. The flip even passes WITHOUT belief regen
> (beliefs still read the damped `yhat_nm`), so the dominant feedback is the `b3_*`→`yhat_au` channel and it is
> stable — belief regen (Phase 5) is a refinement, not a feasibility prerequisite (but its added gain must still be
> re-checked at the committed flip).
>
> **One open issue → in-flight audit:** the commodity shock over-amplifies — 1-std `eps_pcom` gives `yhat_au +2.40%`
> (flip) vs `+0.171%` (damped) = **14×** (monetary only 5×), peaking Q37, FAILING the gate's 2% band. Root cause:
> `dln_Q_nm_dem` applies `m_ib` to the FULL `dln_ib` (incl. the commodity-driven mining-capex boom `dln_ib_m`),
> whereas the live `yhat_nm` carves it (`− w_ib·w_ib_m·dln_ib_m`, `:2042`). The I-O judgement (does the market-VA
> construction content of mining capex belong in market demand, or does the live carve over-remove it?) is being
> resolved by a design+verify workflow (`f2-demand-aggregate-audit`). Fix candidates: A no-carve+widen band /
> B `−w_ib·m_ib·w_ib_m·dln_ib_m` / C `−w_ib·w_ib_m·dln_ib_m` (live-match) / D restructure to non-mining inv.
> `dln_ib_m` SS=0 ⇒ any carve is SS-safe and preserves the `Σmᵢwᵢ=w_qn_nm` closure.

---

**(superseded note)** ~~PAUSED 2026-06-13 · `au_pac.mod` UNTOUCHED~~ — au_pac.mod is now edited on `ecbmc-rearch`
(Phase 1 govt closure `77846d8`; m_i verify `e292113`; measurement scaffold `cb261fb`; Phase 2 export-capacity
`57813f9`). Every result is now a real compile/gate, not a param-override re-solve. The single document to resume from.
**Companions:** [ECBMC_REARCH_SKETCH.md](ECBMC_REARCH_SKETCH.md) (the design + §0a obstruction),
[ECBMC_vs_AUSPAC_gap_architecture.md](ECBMC_vs_AUSPAC_gap_architecture.md) (why the gap is built backwards),
[MONETARY_MUTING_AUDIT.md](MONETARY_MUTING_AUDIT.md) (the muting audit). Scripts:
`dynare/{f2_phase0_workflow,rearch_sketch_workflow,audit_workflow}.js`, `dynare/{test_yhat_E,rho_ynm_experiment,decompose_gap_vs_gdp,audit_monetary}.m`.

---

## 0. READ FIRST — the premise correction that changes how F2 must be executed

The original strategy ("de-risk F2 with bit-identical reporting scaffolds first, flip last") **does not work for
F2**, established by the adversarial review of the Phase-0 design (`f2_phase0_workflow` verify pass). Three
reasons, all load-bearing:

1. **A passive reporting residual is blind to the resonance.** The explosive root (`rho_ynm=1.0 → max|eig|=1.0146`)
   is a **feedback** property: it exists only once the residual gap *replaces* `yhat_au` as the **live** state and
   feeds back through `b3_c`, `b3_ib≈0.69`, `beta_i`, the `h_pac_*_var_yhat_nm` belief loadings, etc. In reporting
   mode the gap's feedback gain is 0, so stationarity of a reporting var says **nothing** about the fed-back
   spectral radius. Passive stationarity is **necessary but nowhere near sufficient**.
2. **The de-drifted statistic gives a FALSE PASS.** `yhat_E`-style de-drifted residuals are mechanically
   "stationary-looking" for *transitory* shocks regardless of whether the levels cointegrate — the de-drift masks
   the I(1) drift wedge. The genuine cointegration failure appears under **persistent** shocks: `yhat_E` already
   **drifts** under `eps_g` (+0.14%) and `eps_wdr` (+0.085%) (`test_yhat_E_report.txt`).
3. **The feasibility question is only answerable at the flip**, under `check_bk_var` (NONMON=1) with the
   IRF-magnitude+reversion guard — because `max|eig|≤1` alone passes the broken −95% VAR; the reversion guard is
   what catches a relocated `|eig|=1` non-reverting mode.

**Consequence:** F2 is a genuine *"make the IRF-moving changes, then test BK at the flip"* project with
**irreducible break-risk**. There is no safe scaffold that proves it will work in advance. Plan accordingly.

---

## 1. The obstruction F2 must dissolve (verified, with numbers)

The clean single-aggregate ECB-MC residual `gap = demand-GDP − potential` is obstructed because **demand-GDP
does not reconstruct potential**:

- The market demand aggregate `yhat_dom` (`:2988`) carries **contribution** weights summing to **0.7873**
  (govt enters at the market share `(1−w_nm_g)·w_g = 0.0273`; 88.6% of govt routed to the non-market sector),
  so it drifts at `0.787·g_y`, not `g_y`.
- That 0.7873 is the market sector's **contribution-to-full-GDP** weight; the market **value-added** share is
  `w_qn_nm = 0.6043`. They differ (ratio 1.303) — the gap is intermediate inputs + import content + govt routing.
- **Three of the four GDP sectors are SUPPLY-driven with no demand equation:** non-market
  `yhat_nmk_gap = rho_nmk·(-1)` (`:2021`, *"NO G argument BY DESIGN"*), mining `q_m_gap` (`:2019`, `psi_qm=0`),
  dwellings `yhat_dw_gap` (`:2023`, `psi_dw=0`). They **cannot** be reconstructed bottom-up from expenditure.
- The two scalar fixes both fail: renormalise (÷0.787) → the 6th-root feedback blow-up that breaks BK
  (`project_additive_vs_renorm_narrowing`, the same resonance as `rho_ynm=1.0`); add supply from demand →
  impossible by design.

**So F2 is the *hybrid*:** market sector gets a demand-residual gap (in VALUE-ADDED units, via the I-O bridge),
the three supply sectors keep their gaps and are added back as LEVELS. The hard part is the I-O VA conversion +
giving the persistent-drift legs (govt, exports) a level attractor.

---

## 2. Assets established this session (use these; don't re-derive)

### 2.1 The market-VA-content coefficients `m_i` (I-O bridge) — UNVERIFIED, verify before use
From the grounding agent's re-run of `B = V̂(I−A)⁻¹` with the non-market codes carved out of non-mining:
```
m_c  = 0.5584   // market VA per $ of C
m_ib = 0.6797   // market VA per $ of business GFCF
m_ih = 0.6797   // market VA per $ of housing GFCF
m_g  = 0.3039   // market VA per $ of G (≠ the ad-hoc (1−w_nm_g)=0.1139; use m_g)
m_x  = 0.3800   // market VA per $ of TOTAL exports (resource carve already inside; do NOT also ×(1−w_x_res))
```
**Closure (the whole point):** `Σ mᵢ·wᵢ = 0.5584·0.55 + 0.6797·0.13 + 0.6797·0.06 + 0.3039·0.24 + 0.3800·0.25
= 0.6042 ≈ w_qn_nm = 0.6043` ✅ — so the VA-weighted demand drifts at `w_qn_nm·g_y` and can cointegrate with
the market potential **contribution** `w_qn_nm·ln_QN_nm`. ⚠ **These `m_i` are hard-coded, NOT emitted to
`io_bridge_coefficients.csv`.** Phase 1 prerequisite: add the ~10-line non-market carve-out to
`data/build_io_bridge.py`, regenerate `m_i` from the actual I-O tables, version-control them, and re-confirm the
closure. Do not flip on unverified `m_i`.

### 2.2 The corrected market-demand VA growth (NO import leg, NO inventories, govt at m_g)
```
dln_Q_nm_dem = w_c·m_c·(dln_c−g_c) + w_ib·m_ib·(dln_ib−g_ib) + w_ih·m_ih·(dln_ih−g_ih)
             + w_g·m_g·(dln_g−g_g) + w_x·m_x·(dln_x−g_x);     // de-drifted ⇒ SS=0
```
**Critical differences from `yhat_dom`:** (i) **no `−w_m` import leg** — import leakage is already netted inside
each `mᵢ<1`; an explicit `−w_m` double-subtracts. (ii) **no `iv_gap` term** — stockbuilding is full-GDP, not
market VA. (iii) govt at `m_g`, not `(1−w_nm_g)`.

### 2.3 The residual gap — de-drift BOTH sides (the SS=0 fix from the adversarial pass)
```
ln_Q_nm_dem   = ln_Q_nm_dem(-1) + dln_Q_nm_dem;          // de-drifted, SS=0 (NO +w_qn_nm·g_y — that breaks SS=0)
yhat_nm_resid = ln_Q_nm_dem − w_qn_nm·ln_QN_nm;          // compare against the VA-share potential CONTRIBUTION
```
Both sides de-drifted (SS=0); the residual is stationary **iff the cyclical demand cointegrates with potential**
— which is the open empirical question, NOT guaranteed by the drift match.

### 2.4 The reconstruction check (and what it does/doesn't prove)
```
ln_Q_recon = ln_QN + w_qn_nm·yhat_nm + w_qn_m·q_m_gap + w_qn_nmk·yhat_nmk_gap + w_qn_dw·yhat_dw_gap;
sd_recon   = ln_Q_recon − ln_Q;     // MUST be 0 to machine precision (it's the live :1969 identity restated)
```
⚠ **Mining ×100 trap:** use the **fraction** `q_m_gap`, NEVER the published `ln_Q_m = ln_QN_m + 100·q_m_gap`
(`:2257`, percent, coupling-rescale). The other three sectors are fraction-gap class — do NOT ÷100 them.
**`sd_recon ≡ 0` proves only the aggregation algebra is faithful — it is NOT a feasibility test.** The
feasibility-relevant wedge is the production-vs-expenditure `sd_gap = yhat_au − yhat_E` (`:3012`), which is
nonzero (−0.20 monetary / −0.62 AU-demand / +2.16 commodity) for two code-confirmed reasons: production weights
`w_qn_*` ≠ expenditure weights `wᵢ`, and **`eps_q` enters `yhat_nm` (`:2007`) but bypasses `yhat_dom`/`yhat_E`**.

---

## 3. The corrected phased execution plan

Each phase: gate-tested via `/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"`
(set `NONMON=1` for non-monetary coverage); commit on PASS, **revert on BK break**. Belief-VAR regen
(re-run `aux/*.mod` generators + `build_pv_var.m`, re-freeze `h_pac_*`) is needed at every phase that changes a
state the companion reads (Phases 1–2 and the flip).

### Phase 1 — Government level-EC closure ✅ DONE (commit `77846d8`, 2026-06-13)
**Implemented:** `dln_g = g_y + rho_g·(dln_g(-1)−g_y) + b0_g·(ln_QN(-1)−ln_G(-1)) + phi_g·yhat_au + eps_g`,
`b0_g=0.05` (new param; SS-neutral). **Verified:** `check_bk_var` NONMON=1 PASS (max|eig|=1.0, monetary
−0.081% unchanged, all non-monetary in band); the `eps_g` `yhat_E` drift is FIXED — reverts (peak −0.067%
@Q10 → end +0.0001%), was +0.14% permanent. `b0_g=0.05` is a starting value; sweep 0.02–0.20 before the flip
(too high collapses the fiscal multiplier). Remaining drift: `eps_wdr` (+0.086%) → Phase 2.

> **⚠ Refinement learned at Phase 1 (changes how Phase 2 is measured).** The `eps_g` fix worked because the
> govt level-EC makes the *demand* (`dln_g`) revert, so the demand accumulator `yhat_E` reverts. **`eps_wdr` is
> different:** a permanent world-demand rise *should* leave exports permanently higher (correct open-economy
> economics), so `yhat_E` (demand-only) will ALWAYS drift there — that is NOT the failure. The genuine test for
> Phase 2 is whether the **residual gap = demand − potential** reverts, i.e. whether a matching **potential**
> rise nets out the permanent export demand. So (a) Phase 2 is a POTENTIAL-side fix (not demand-reversion), and
> (b) it can only be validated once the m_i/VA scaffold exists (the residual needs the export VA content `m_x`).
> **Therefore re-order: verify m_i (Phase 3 head) BEFORE Phase 2.** `yhat_E` reversion is the right gauge only
> for demand-reverting fixes (govt); for the export/foreign-trend leg, gauge the residual `ln_Q_nm_dem − w_qn_nm·ln_QN_nm`.

### Phase 2 — Export / foreign-trend reconciliation ✅ DONE (commit `57813f9`, 2026-06-13)
**Implemented (the recommended open-economy route):** added `kappa_xq·(dln_wdr − g_world)` to `dln_y_star_nm`
(`:2250`), so market potential `ln_QN_nm` accumulates `kappa_xq·ln_wdr` and absorbs the permanent export demand.
`kappa_xq = 0.1125` is the **GE fixed point** (raising potential raises the `ib_hat` investment belief → induces
investment demand that is itself capacity; the pure-accounting value `w_x·m_x·(1−w_x_res)·β_x/w_qn_nm = 0.0766`
undershoots). Two-point solve zeroed the drift: the candidate residual `eps_wdr` end-value **+0.0463 → +0.0001**
(fully reverts). `ln_wdr` is MP-exogenous ⇒ the term is **0 under `eps_i`** ⇒ monetary IRF **bit-identical**
(`yhat_au −0.0810%`, `s_gap −0.3844%`). Official gate PASS both modes. **Known transient:** the `eps_wdr` residual
dips −0.068% @Q1 (potential jumps period-1 vs the gradual export ramp) then reverts by Q8 (I(0), gate-passing);
refine the timing only if the committed-flip IRF needs it. The NFA-route alternative was not needed.

### Phase 3 — Verify `m_i` (✅) + flip feasibility probe (✅ PASS) + the commodity carve (in-flight) + strengthen rule / bound edges
- **✅ `m_i` verified** from `build_io_bridge.py` and version-controlled (commit `e292113`); closure `Σmᵢwᵢ=0.6042`.
- **✅ FLIP FEASIBILITY PROBE — PASS** (see the headline banner). The plan staged `diag_eig_mode` on a *candidate*
  flipped Jacobian as the first resonance test; instead the actual offline flip (`au_pac_flip.mod`) was compiled
  and gave `max|eig(T)|=1.0` with full reversion — a stronger, direct verdict than the offline-Jacobian probe.
- **⏳ Commodity-capex carve** (in-flight `f2-demand-aggregate-audit` workflow): resolve the +2.40%/1-std `eps_pcom`
  amplification (mining-capex enters `dln_Q_nm_dem` un-carved). Decide carve A/B/C/D + the gate band, then re-probe.
- **Strengthen the Taylor rule** `alpha_i` 0.30 → ~1.04 — **NOTE the probe passed at `alpha_i=0.30`**, so this is no
  longer a *feasibility* prerequisite; reassess whether it's still wanted (it would mute the de-muted gap somewhat).
- **Bound the relocation-edge loadings** — the probe shows the closed component-EC loop already has SR<1 at the
  current loadings; revisit only if belief regen (Phase 5) pushes `max|eig|` toward 1.
- **Verify `m_i`** from `build_io_bridge.py` (§2.1) — version-control them. ✅ (done, see above)
- **Strengthen the Taylor rule:** `alpha_i` (`i_gap`, `:2035`) **0.30 → ~1.04** — the sub-Taylor rule is a
  stability prerequisite once the gap is un-damped; `rho_ynm` currently substitutes for missing
  level-cointegration AND a too-weak rule.
- **Bound the relocation-edge loadings** (the §4 R1 spectral-radius edges): `b3_c` (`:1780`), `b3_ih` (`:1861`),
  `b3_ib` via `dln_ib_star_bar`, `b2_pQ` (Phillips), `b5_n` (employment), `phi_g`, `psi_iv`, and the
  `h_pac_*_var_yhat_nm` belief loadings — re-estimate/bound so the closed component-EC loop has **spectral radius
  < 1**. **This is the first point the fed-back resonance is testable** (offline, via `diag_eig_mode.m` on the
  candidate flipped Jacobian). If SR ≥ 1 here, the flip will break BK — fix before Phase 5.

### Phase 4 — Trade + NFA atomic refactor (HIGH-RISK LONG POLE / known showstopper)
The trade/NFA block must be refactored **atomically** to avoid `nfa_gdp` going I(2)
(`project_levels_phase5_trade`: trending `ln_wdr` → `n_exp=6`; exports+imports+NFA must move together). This is
the most likely place F2 **stalls**. **Fallback if it stalls:** keep trade as a stationary-residual contribution
to the gap (do not promote the trade levels), accepting a small reporting wedge there — F2 can still ship for
the domestic block.

### Phase 5 — The flip ✅ DONE & GATE-PASSING (commit `4461291`, 2026-06-13)
- **Implemented:** `:2017` market term `w_qn_nm·yhat_nm → yhat_nm_resid` (the un-damped residual). The flip
  PASSES `check_bk_var` both modes: `max|eig(T)|=1.0`, monetary `yhat_au −0.408%`/`ln_Q −0.533%`/`pi_au −0.10%`
  (paper-aligned), commodity `+1.07%` (tamed by `kappa_mqc=5.0`), all 5 non-monetary in band + revert.
- **`eps_q` re-homed** onto `yhat_nm_resid` (`+eps_q`) as the transitory AU-demand shock (+0.945%). The damped
  accumulator `yhat_nm` is KEPT (not deleted) — it is now the belief-only proxy feeding `h_pac`/`b_*`.
- **NOTE on the `:1969`-era plan line above:** it wrote `yhat_au = w_qn_nm·yhat_nm_resid + ...` — that DOUBLE-
  weights; `yhat_nm_resid` is already contribution-scaled (`Σmᵢwᵢ=w_qn_nm`), so it replaces `w_qn_nm·yhat_nm`
  directly (NO extra `w_qn_nm`). The implemented `:2017` is correct.
- **Belief regen — TESTED IMMATERIAL, deferred as cosmetic.** The `b_*` belief VAR (`:1740-1765`) is a
  SELF-CONTAINED block (states feed only each other → generate `h_pac` offline; they feed NO live equation).
  Scaling the live `h_pac_*_var_yhat_nm` gap-loadings up to 3× → `max|eig|` and the monetary/commodity IRFs are
  UNCHANGED. So the gap-belief channel is minor; regen (which would only adjust those loadings + `lambda_q`) does
  not materially change the model and is NOT a feasibility/stability concern either way. The frozen-belief
  approximation (agents assume `lambda_q=0.6959`; realized gap now un-damped) is an acceptable, documented seam.

### REMAINING F2 work (all minor; model is functional + gate-passing NOW)
1. **Paper re-pin** (substantive): §7 IRFs are on the −0.081%/−0.36% vintages → refresh to −0.408%/−0.533%. Do
   AFTER the merge decision (the paper-refresh workflow regenerates tables/charts from the live model).
2. **Cosmetic cleanup** (optional): point the `h_pac` PAC gap-regressors at the realized gap instead of the
   damped `yhat_nm` proxy; update the stale reporting identity `ln_q_nm_real` (`:2030`, uses damped `yhat_nm`);
   document `kappa_mqc`'s dip-then-bump as a known commodity-shape artifact (refine via a blended driver if wanted).
3. **Merge `ecbmc-rearch` → main** — USER CALL.

---

## 4. Risk assessment & the honest verdict

- **Irreducible break-risk at the flip.** The §0a obstruction (contribution-units ≠ VA-units; renormalisation
  amplifies the feedback) suggests the resonance may be **intrinsic** to the gap-as-accumulator-with-feedback +
  the additive-narrowing sector structure. Phase 3's spectral-radius check is the early warning; the Phase-5 gate
  is the verdict. There is a real chance F2 cannot be made BK-stable at a suite-consistent magnitude — that is a
  legitimate outcome to discover, not a failure of execution.
- **Effort:** a structural project ≥ the industry-split, multi-session. Phase 4 (trade/NFA) is the long pole.
- **Belief regen** at Phases 1, 2, 5.

### The fallback — F1 (known to work, if F2 stalls or is abandoned)
The audit's feasible levers, on the CURRENT architecture, gate-verified this session:
1. Restore `rho_ynm` 0.30 → **0.6959** (= belief `lambda_q`; passes the full gate incl. NONMON; monetary gap
   −0.081 → −0.137) — fix the false `:944` comment ("realized==belief") regardless.
2. Strengthen the Taylor rule `alpha_i` 0.30 → ~1.04.
3. Add the Phase-1 govt closure alone (fixes the `eps_g` drift) without the full residual flip.
This moves the gap *toward* the suite and makes it more demand-faithful **without** the obstructed rebuild.
**Must-do independent of F1/F2:** re-pin the paper §7 IRFs to the live model (−0.081% gap / −0.379% GDP) — they
are on the superseded −0.36% vintage (see `MONETARY_MUTING_AUDIT.md`).

---

## 5. Resume checklist
1. `git checkout ecbmc-rearch` (off `main`; `au_pac.mod` == `8cdcd8e`, untouched).
2. Re-run the baseline gate to confirm green: `matlab -sd dynare -batch "check_bk_var"` (expect PASS,
   yhat_au −0.081%).
3. Verify `m_i` (§2.1) via `build_io_bridge.py` BEFORE any flip.
4. Execute Phase 1 (govt closure) → gate → commit/revert. Then Phases 2→3→4→5, each gated.
5. If Phase 3's `diag_eig_mode` spectral radius ≥ 1 or Phase 4 stalls → fall back to F1 (§4) and re-pin the paper.
