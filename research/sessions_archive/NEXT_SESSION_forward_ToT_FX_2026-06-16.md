# NEXT SESSION — Forward terms-of-trade term in the clean-UIP `s_gap` (Option A)

**One-liner:** give the forward (HYBRID/MCE) exchange rate a commodity/terms-of-trade appreciation channel so a commodity boom *appreciates* the AUD on impact (it currently *depreciates* it — wrong sign), calibrated to the RBA DSGE benchmark, leaving the production VAR regime byte-identical.

**Status:** SCOPED, not implemented. Self-contained — a fresh session needs only this doc + `dynare/au_pac.mod`.
**Repo:** branch `main`, tip `2210ba8` (all audit fixes W1–W9 + the W1 `piQ_dom` commodity fix already in). Working tree clean except regenerated gate-report `.txt` artifacts. **Branch first** before editing (don't commit straight to `main` until gated).

---

## 1. Why (the audit finding this fixes)
A world commodity-price shock should, under forward-looking financial markets, appreciate the AUD on impact (a commodity-currency / terms-of-trade effect) — confirmed by **RBA DSGE `references/rba-dsge.pdf` §4.3** (temporary +10% resource price → **+1.5% real appreciation, prolonged**; aggregate demand *expands*; non-resource tradeables contract = Dutch disease; cash rate +0.14ppt).

AUSPAC fails this **only in the forward regimes**:
- **VAR (production, REGIME=0):** commodity → `s_gap` **−5.47%** (appreciation, correct sign, gradual peak @Q4) — via the *backward belief-companion* `pv_i_uip`'s estimated loading on `dln_pcom`.
- **HYBRID/MCE (REGIME=2/1):** commodity → `s_gap` **+0.50%** (DEPRECIATION, WRONG sign, jumps @Q1). The forward "clean ECB one-period UIP" `s_gap` dropped the commodity channel; it's dominated by the PPP term `alpha_s_pi·(pi_au_gap−pi_us_gap)` (commodity → AU inflation → depreciation). The rate→UIP appreciation is dead because the commodity→CPI pass-through is small+transient and the Taylor response is weak/lagged (verified: even `STRONG_TAYLOR` α_i=1.04 barely helped; making the shock permanent via `rho_pcomgap→0.999` did nothing — it's a *missing-channel* problem, not calibration/persistence).

**Convention (verified):** negative `s_gap` = AUD **appreciation** (a 100bp `eps_i` tightening drives `s_gap` strongly negative — standard UIP).

The RBA DSGE has **no ToT term in its FX equation** — its appreciation emerges from the real GE. AUSPAC is semi-structural (reduced-form FX with no goods-market relative-price GE), so a reduced-form ToT term is the *appropriate* device — and it's exactly what AUSPAC's own VAR belief-companion already encodes. We add it to the forward branch only.

---

## 2. The change (one term + one parameter)
**Edit site (forward branch only):** the `@#if PVMODE_iuip == 1` ("`@#else`") branch of the `s_gap` block. Find it by grepping the stable anchor:
```
grep -n "clean ECB one-period UIP jumper" dynare/au_pac.mod      # currently line ~2268
```
Current:
```
s_gap = − alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap − pi_us_gap)
        − alpha_s_rlong*( … ) + eps_s ;
```
**Add** the ToT term:
```
s_gap = − alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap − pi_us_gap)
        − theta_tot*(pcom_gap/100)                              ← NEW (commodity-currency appreciation)
        − alpha_s_rlong*( … ) + eps_s ;
```
- Sign: `pcom_gap>0` (boom) → `−theta_tot·(…)` makes `s_gap` more negative → appreciation. ✓
- `/100` converts percent-class `pcom_gap` (Q1≈+10 for a 10% shock) to fraction-class `s_gap` — **units-clean; this is the recurring ×100 trap, do not omit it.**
- **DO NOT** add the term to the VAR branch (`@#if PVMODE_iuip == 0`, ~line 2266) — that regime already appreciates via the belief-companion; adding it would double-count.
- **DO NOT** touch `alpha_s_pi` (the PPP loading; an in-code comment warns it flips the commodity-currency sign at ~0.10 — leave it; `theta_tot` is additive and calibrated to dominate).

**New parameter** `theta_tot` — declare in the `parameters` block (near `beta_s_tot`/`alpha_s_uip`, ~line 470) and assign a value (near `beta_s_tot = 0.0003`, ~line 1107):
```
theta_tot = 0.20;   // forward commodity/ToT appreciation loading (clean-UIP s_gap); /100 form. Calibrated to RBA ~1.5%/10%.
```
**No** new vars, **no** new shocks, **no** SS change (`pcom_gap=0` at SS → term=0), **no** regen (s_gap forward branch is a jumper, not a PAC target; `pcom_gap` is a pre-existing stationary exogenous state, not a new belief-VAR state).

### Why contemporaneous `pcom_gap` is already the "forward" term
In the jumper regime, `pcom_gap` jumps on impact (Q1≈+10) then decays at `rho_pcomgap=0.745` (Q8≈+2.6, Q16≈+0.25), so `s_gap` appreciates on impact and decays with the ToT — the RBA shape. For an exogenous AR(0.745) driver, the expected-ToT PV `Eₜ Σβʲ pcom_gap` is *proportional* to contemporaneous `pcom_gap`, so a PV object would be equivalent up to rescaling — use the contemporaneous term (simpler, no new `pv_*` object).

---

## 3. Calibration procedure
**Target:** MCE/HYBRID `s_gap` impact ≈ **−1.5%** (×100 display) for a +10% commodity shock (RBA §4.3).
**Inputs (measured 2026-06-16):** `pcom_gap` Q1 = +10.0 (peak +11.3 @Q2); current MCE `s_gap` Q1 = +0.509% (deprec).
**PE start:** to move `s_gap` from +0.509% to −1.5% (×100), the term must contribute ≈ −0.020 (fraction) at Q1; with `pcom_gap`=10, `theta_tot·(10/100)=0.020` ⇒ **`theta_tot ≈ 0.20`**.
**Then sweep in GE** (the term feeds trade→import-price→`pi_au_gap`→PPP feedback): re-solve `stoch_simul` over `theta_tot ∈ {0.15, 0.20, 0.25, 0.30}` in REGIME=1, read the commodity-`s_gap` impact, pick the value giving ≈ −1.5%. Use the proven sweep pattern (mirror `dynare/probe_w1_sweep.m`): compile once with `-DREGIME=1`, loop `M_.params(idx_theta_tot)`, call `stoch_simul(M_,options_,oo_,{'s_gap'})`, read `oo_.irfs.s_gap_eps_pcom * (10/std(eps_pcom)) * 100`.

> Note `pcom_gap`/`s_gap` may not be in the production `stoch_simul` var_list — request them explicitly in the probe's `stoch_simul(...,{'s_gap','pcom_gap','yhat_au',...})` call.

---

## 4. Toolchain (copy-paste)
MATLAB R2026a + Dynare 7.0; Dynare matlab dir `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`.
```
# 3-regime BK gate (run from repo root):
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"          # REGIME=0 VAR (production)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"              # REGIME=2 HYBRID (default)
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"   # REGIME=1 MCE
```
Commodity / monetary IRF probes: clone the one-off pattern used this session (a `probe_*.m` in `dynare/` that does `dynare au_pac.mod $DYN_FLAGS nograph nolog`, then reads `oo_.irfs.<var>_eps_pcom` (scale `10/sqrt(M_.Sigma_e(idx_eps_pcom,idx_eps_pcom))`) and `oo_.irfs.<var>_eps_i` (scale `0.25/std`)). Delete the probe after use.

---

## 5. Verification gates (success criteria)
1. **3-regime BK PASS.** VAR is byte-identical (branch untouched) → trivially passes; HYBRID + MCE must pass (`n_exp==nfwd`, max|eig| in band — HYBRID band ≤1.088167, current 1.086957; `eps_i` reverts). `pcom_gap`'s eigenvalue (0.745) is already in the model → no new mode → expect no eig change.
2. **Sign flip achieved:** MCE *and* HYBRID commodity `s_gap` now **appreciates ≈ −1.5% and jumps at Q1**, decaying with `pcom_gap`.
3. **Monetary-neutral:** the `eps_i` IRF is essentially unchanged in *all 3 regimes*. (`pcom_gap` is driven by foreign demand `yhat_us`/China `cn_gap` + own AR — NOT by domestic `eps_i` — so the new term ≈0 under `eps_i`. Verify the HYBRID `eps_i` `yhat_au` peak stays ≈ −0.30% and VAR ≈ −0.26%.)
4. **Dutch-disease pattern:** under the commodity shock the appreciation should contract non-resource tradeables (`dln_x_nonres`/non-mining) while mining + domestic demand expand, with aggregate `yhat_au` staying **expansionary** (income effect) — the RBA §4.3 pattern. Confirm `yhat_au` does *not* flip to muted/contraction.
5. SS residual ~1e-13 (the term is 0 at SS); `theta_tot` documented as calibrated-to-RBA.
6. `check_moments.m` ratios O(1) for `s_gap` (no blow-up).

---

## 6. Risks + mitigations
- **`alpha_s_pi` PPP knife-edge (MED):** the new term must dominate the PPP depreciation. Don't change `alpha_s_pi`; confirm the net sign is robust across the sweep.
- **VAR-vs-forward magnitude inconsistency (MED, by design):** forward → −1.5% (RBA) while production VAR stays −5.47%. Regimes will then *agree on sign* (the key win) but differ ~3.6× in magnitude — AUSPAC's VAR appears to **over-appreciate** vs RBA. Do NOT fix the VAR here (it touches production + the belief-companion regen) — note it as a separate follow-up.
- **Over-stiff feedback (LOW):** large `theta_tot` → big appreciation → import-price/CPI feedback. Bounded by the sweep + `check_moments`; halve `theta_tot` if trade/CPI IRFs distort.
- **Units (LOW, guarded):** keep the `/100` form; cross-check the `s_gap` magnitude against −1.5%.

---

## 7. Caveats / alternatives (do NOT silently expand scope)
- This is a **reduced-form patch**, not the RBA's structural mechanism (the RBA has *no* ToT term in its FX — appreciation emerges from the real GE). It replicates the *outcome*, consistent with AUSPAC's semi-structural design and its own VAR regime.
- **Option B** (commodity → current-account/NFA → risk-premium → FX, closer to the RBA's debt-elastic `ν`) is the heavier, more-structural alternative — it needs the **gated W9 external block** live (`kappa_nfa=0` → report-only; has BK/I(2) issues, the reason W9 stayed gated). Out of scope here.
- **Optional extension** the user may request: also recalibrate the VAR's commodity→FX down toward the RBA 1.5% (touches production + the `pv_i_uip` belief-companion `dln_pcom` loading + belief-VAR regen) — a separate, larger task.

---

## 8. Background pointers
- Memory: `[[project_audit_fixes_w1_w9]]` (the W1–W9 implementation + the commodity/MCE-FX audit findings).
- Audit chain this session: mining has *no* forward expectations in any regime (backward AR/ECM/TTB); the forward FX wrong-sign was traced to the missing commodity channel + dead rate-UIP (small/transient commodity-CPI pass-through, weak/lagged Taylor); permanence (`rho_pcomgap→0.999`) and `STRONG_TAYLOR` both failed to fix it → confirms missing-channel, not calibration. RBA DSGE `references/rba-dsge.pdf` §4.3 is the benchmark (1.5% real appreciation/10%, aggregate expansion, Dutch disease) and §4.4 notes commodity is a *modest* FX driver (5% of FX variance; world/risk-premium dominate).
- Effort: **small** (one term + one param + one sweep + 3-regime gate; comparable to W6/W8(f)).
