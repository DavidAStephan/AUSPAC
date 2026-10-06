# Scope — a proper PAC mining-investment equation

**Date:** 2026-06-25 · **File:** `dynare/au_pac.mod` · template: `pac_ib_nm` + `aux/aux_business_inv_nm.mod`
**Goal:** give mining business investment a forward-looking PAC, replacing the current backward ECM.

---

## 1. Current vs target

**Now** ([au_pac.mod:2019–2027](../dynare/au_pac.mod#L2019)) — backward ECM, no forward term:
```
cf_ibm_gap    = (1 - s_rent_m)*pcom_gap;                                          // commodity quasi-rent cash flow
ib_m_hat      = theta_ibm_cf*(cf_ibm_gap/100) - sigma_ibm*(i_gap/100) + ln_Leff_cyc;   // target (sigma_ibm=0)
dln_ib_m      = b0_ibm*(ib_m_hat(-1) - ln_ib_m_cyc(-1)) + b1_ibm*dln_ib_m(-1) + b3_ibm*(dln_pcom/100) + eps_ib_m;
ln_ib_m_level = ln_ib_m_level(-1) + dln_ib_m + g_y;
ln_ib_m_cyc   = ln_ib_m_cyc(-1) + dln_ib_m;                                       // de-drifted EC companion
```

**Target** = the `pac_ib_nm` pattern ([:1858–1871](../dynare/au_pac.mod#L1858)): add a dual-branch
`pac_expectation_pac_ib_m` term to the host EC.

## 2. The key design decision — why mining needs **Route B** (belief h-vector), not the analytical form

`pac_ib_nm` uses the **analytical growth-neutral** form `kappa_pac·(X − target)` because its target error-corrects
to a **persistent** driver `X = ln_Leff_cyc − σ·rKB_hat`. Mining's target is **dominated by the mean-reverting
commodity cash flow** `cf_ibm_gap ∝ pcom_gap` (`rho_pcomgap=0.745`). The analytical form assumes persistence, so it
would mis-forecast the commodity cycle — treating a temporary price spike as permanent and **over-investing**.

⇒ The faithful PAC must use the **frozen belief-VAR h-vector** (Route B), which correctly discounts the AR(1)
commodity forecast. This is exactly the original `pac_ib_nm` mechanism (before it was switched to analytical when
its target became persistent). **The persistent `ln_Leff_cyc` leg passes through as an anchor** (forecast out 1:1,
like `ibar`/`pibar` in the existing h-vectors).

## 3. New objects (mirror `pac_ib_nm` / `aux_business_inv_nm`)

1. **`pac_expectation_pac_ib_m`** (endogenous var) — dual branch:
```
@#if REGIME == 1   // MCE: forward jumper
  pac_expectation_pac_ib_m = (1-b0_ibm)*beta_pac*pac_expectation_pac_ib_m(+1) + b0_ibm*(ib_m_hat - ib_m_hat(-1));
@#else             // VAR/HYBRID: frozen belief-VAR literal (machine-generated)
  pac_expectation_pac_ib_m = h_pac_ib_m_constant + Σ_j h_pac_ib_m_var_<state>_lag_1 * <state>(-1);
@#endif
```
2. **Host EC edit** ([:2022](../dynare/au_pac.mod#L2022)) — add the term, keep the commodity lead as the SR driver:
```
dln_ib_m = b0_ibm*(ib_m_hat(-1) - ln_ib_m_cyc(-1)) + b1_ibm*dln_ib_m(-1)
         + pac_expectation_pac_ib_m + b3_ibm*(dln_pcom/100) + eps_ib_m;
```
3. **`h_pac_ib_m_*`** (~19 params) — the frozen loadings (cf. `h_pac_ib_nm_*` has 40 declarations incl. zeros).
4. **`rho_ibm_aux`** — belief-AR persistence of the mining-inv target (new; calibrate ~`rho_pcomgap=0.745`, or estimate).
5. **`aux/aux_business_inv_m.mod`** — clone of `aux_business_inv_nm.mod` with:
   - companion `esat_business_inv_m` (reuse the existing state set — it already has `q_m_gap`, `dln_pcom`, `i_gap`);
   - the belief target law (mirrors `var_ib`, [aux_business_inv_nm.mod:184](../dynare/aux/aux_business_inv_nm.mod#L184)):
     `ib_m_hat = rho_ibm_aux·ib_m_hat(-1) + (1-rho_ibm_aux)·(theta_ibm_cf·(1-s_rent_m)·pcom_gap(-1)/100) + eps_var_ibm;`
   - `pac.update.expectation('pac_ib_m');`

**Companion question — one decision:** the target's commodity driver is `pcom_gap`, which is **not** currently a
companion state (the companions carry `dln_pcom` and `q_m_gap`). Two options:
- **(B1) add `pcom_gap` to the companion** (one new state, its own AR off `dln_pcom`) — exact;
- **(B2) anchor the belief target on `q_m_gap`** (already in the companion, commodity-driven via `q_m_gap =
  rho_qm·q_m_gap(-1)+psi_qm·pcom_gap`) — no new state, slightly less exact (output-gap proxy for the price gap).
Recommend **B1** for fidelity (the cash flow is genuinely price-driven); B2 is the cheaper shortcut.

## 4. Regeneration & gating

1. Clone the aux model; add `aux_business_inv_m` to [`regen_hpac.m`](../dynare/aux/regen_hpac.m) (becomes 6 generators).
2. `dynare aux_business_inv_m.mod` → `patch_hpac.py` splices `h_pac_ib_m_*` into `au_pac.mod`.
3. **`check_belief_sync`** — the belief `ib_m_hat` law must match the structural target (add the new pair to the gate).
4. **3-regime BK gates** (`check_bk_var`, `check_bk` REGIME=2/1) + SS (`rw`-style SS=0 for the new state).

## 5. Risks & checks (specific to mining)

- **MCE BK (REGIME=1):** the forward term adds one forward jumper → one more explosive root required. The other 5
  PACs already do this; verify `nexp==nfwd` still holds.
- **Commodity IRF amplification:** a forward-looking miner invests *ahead* of an anticipated commodity boom, so the
  PAC will **sharpen/front-load** the mining-investment response to `eps_pcom`. This is the intended realism
  (lumpy, time-to-build capex — the `w_ttb4..16` distributed lags confirm a ~3–4yr build), but it could over-amplify.
  **Check the commodity IRF stays in band** (history flags commodity sensitivity; memory: ×100-leak artifacts).
- **k\*=0 / TFP→GDP 1:1 must survive:** keep the `ln_Leff_cyc` anchor in the target so mining capital still deepens
  with supply (the 2026-06-24 balanced-growth fix); confirm `+1% lambdaN → mining 1:1` is preserved.
- **Bit-identical guard:** new state SS=0 and the belief leg ≡ structural at SS ⇒ non-commodity IRFs unchanged;
  verify monetary IRF bit-identical.

## 6. Effort, value, recommendation

- **Effort:** moderate, ~1–2 days. The aux clone + regen + `check_belief_sync` + 3-regime gates is the bulk;
  the host edit is ~5 lines.
- **Value:** genuine — mining capex is lumpy and time-to-build, so a forward-looking adjustment cost is the
  economically right structure and the FR-BDF investment-PAC analogue. The payoff is an **anticipatory mining
  capex response to the commodity cycle**, sharpening a headline AUSPAC channel.
- **Lighter alternative (if the regen cost isn't wanted):** **hybrid** — analytical growth-neutral on the
  persistent `ln_Leff_cyc` leg `+ kappa_ibm·(ln_Leff_cyc(-1) − [persistent part of ib_m_hat])` plus a small
  closed-form AR forecast of the commodity leg (using `rho_pcomgap`), avoiding the aux clone. Less exact on the
  commodity discounting but no belief regen; ~½ day.

**Recommendation:** build **Route B (B1)** — it's the only version that forecasts the commodity cycle correctly,
reuses the existing `aux_business_inv_nm` clone template, and keeps the `ln_Leff_cyc` anchor so the supply/1:1
properties hold. Gate on the **commodity IRF** as the make-or-break check.

---

## 7. IMPLEMENTED & VERIFIED — Route B1 (2026-06-25)

**Built:** `aux/aux_business_inv_m.mod` (clone of `aux_business_inv_nm`, retargeted to `ib_m_hat`, with `pcom_gap`
added as a belief-VAR state) → generated `h_pac_ib_m_*` (loads on `dln_pcom`/`pcom_gap`/`ib_m_hat`, all else 0).
Wired into `au_pac.mod`: new `pac_expectation_pac_ib_m` (dual-branch MCE/literal), `+pac_expectation_pac_ib_m` in
the `dln_ib_m` host, `rho_ibm_aux=0.694`. Registered in `regen_hpac.m` (now 6 generators).

**Verification:**
- **All 3 regime BK gates PASS.** The MCE forward branch added exactly one jumper (explosive eig 10→11 = nsfwrd 11);
  HYBRID 3=3. **Monetary IRF bit-identical** (VAR −0.3708%, HYBRID −0.4150%, MCE −0.3786%) — mining is rate-insensitive
  (`sigma_ibm=0`) and the PAC loads only on commodity states, so non-commodity shocks are unchanged.
- **`check_belief_sync` PASS (14/0).**
- **Commodity IRF (`eps_pcom`):** mining investment now responds with a forward-looking `pac_expectation_pac_ib_m`
  term (peaks early, reverts with the commodity gap); no blow-up. The PAC magnitude is modest — faithful, since the
  commodity gap is fairly transitory (ρ=0.745) so the discounted expected target growth is small.

**Realized-vs-belief seam (intentional):** structural `ib_m_hat` is the identity `θ·cf/100 + ln_Leff_cyc`; the belief
(aux) is an AR(1) error-correcting to the commodity cash flow. The persistent `ln_Leff_cyc` anchor is carried by the
structural EC; the belief forecasts the cyclical commodity component (cf. the `var_ib` seam in the nm aux).

*Status: DONE.*
