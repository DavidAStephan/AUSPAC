# Stage 3 — Government debt-stabilising rule (the ECB-MC fiscal keystone): scope

**Why:** the genuine ECB-MC government alignment (and the real lift for the Fiscal block, which the levels-vs-gaps
audit scored 35/100). Stages 1–2 are done (`e583dfb`, `2f3e637`): the EC is estimated-then-disclosed-calibrated
(Stage 1) and govt consumption/investment are split (Stage 2). Stage 3 is the **explicit debt-stabilising rule** —
ECB-MC's keystone (`DE_DB2YEN` debt-to-GDP feedback). **Coefficient policy / gates as the prior stages.**

## ★ KEY FINDING (re-scopes the original workplan): the SFC plumbing ALREADY EXISTS

The original workplan framed Stage 3 as "build government debt from scratch — a fresh near-unit-root accumulator,
HIGH BK-risk like nfa_gdp." **That is wrong.** AUSPAC already has the sectoral financing/wealth block:
- `b_G` (:3541) = government net lending/borrowing (deficit): `−w_gc·(dln_g−g_g) − w_gi·(dln_ig−g_g) + 0.30·yhat_au − (tau_G−tau_G_ss) + (i_G−(i_ss+tp_ss))·w_G_ss` — spending, an automatic stabiliser, taxes, and the interest bill.
- `w_G` (:3553) = government net financial position / DEBT: `w_G = 0.98·w_G(−1) + 0.02·w_G_ss + b_G`, a **bounded-AR accumulator** reverting to `w_G_ss = −1.6` (govt is a net debtor). **Already stationary** (the 0.98 AR).
- `tau_G` (:3535) = govt tax instrument: `(1−rho_stab_1)·tau_G(−1) + rho_stab_1·tau_G_ss − 0.05·yhat_au` — responds to the OUTPUT GAP.
- Plus `tau_GST_gap`/`tau_PAYG_gap`/`tau_CIT_gap` (the tax-rate gaps feeding CPI/consumption/investment), and the household/corporate wealth counterparts `w_H`/`w_N`/`w_F`.

**THE GAP vs ECB-MC — `w_G` is a DEAD-END:** the debt accumulator `w_G` is computed but **feeds nothing downstream**
(verified: no live reference to `w_G`). And `tau_G` responds to the output gap but **NOT to the debt gap**, and
`i_10y = pv_i + tp + eps_10y` has **no sovereign-risk premium**. So debt stabilisation is purely IMPLICIT (the `b0_g`
spending EC + the 0.98 AR on `w_G`); there is no explicit debt-feedback RULE. ECB-MC, by contrast:
- `DE_DB2YEN_DM = 100·DE_GO_MAL/(4·DE_YEN) − de_db2yen_m` (debt-to-GDP, demeaned) + `DE_DB2YEN_DM_SQ` (its square).
- `DE_DF2YEN = 100·DE_GO_B9N/(4·DE_YEN)` (deficit-to-GDP).
- The 10y yield `DE_CP_10Y` loads `DE_DB2YEN_DM` (sovereign premium: debt ↑ → long rate ↑).
- Fiscal instruments respond to the debt gap (the debt-stabilising rule), with a nonlinear high-debt term.

**⇒ Stage 3 = WIRE the existing dead-end `w_G` into a debt-stabilising rule + sovereign premium. Risk is MODERATE
(a new feedback loop on an already-bounded accumulator), NOT the extreme I(2)-breaks-BK risk of trade/NFA.**

## STAGE 3 PLAN (revised, feasibility-ordered)

### 3.1 — Debt-stabilising tax rule (the core; LOW-MED risk) ★
Add a debt-gap term to `tau_G` so taxes rise when debt rises (the ECB-MC `DE_DB2YEN` feedback):
```
tau_G = (1−rho_stab_1)·tau_G(−1) + rho_stab_1·tau_G_ss − 0.05·yhat_au − kappa_debt·(w_G(−1) − w_G_ss);
```
- Sign: `w_G` falls below `w_G_ss` when debt rises (more negative net position) ⇒ `(w_G−w_G_ss) < 0` ⇒ `−kappa_debt·(…) > 0` ⇒ taxes RISE. `kappa_debt > 0`. Uses `w_G(−1)` (lagged) ⇒ no within-period loop.
- SS-neutral (`w_G = w_G_ss` at SS ⇒ term = 0). `tau_G` already feeds `b_G` (taxes) and the household budget `yf_H`/`b_H` ⇒ the debt feedback propagates to demand automatically.
- This makes `w_G` LIVE (no longer a dead-end) and converts the reduced-form stabiliser into an explicit ECB-MC rule.
- **kappa_debt:** calibrate from FR-BDF wp1044 / ECB-MC (the debt-stabilising-transfer-rule speed; ~0.02–0.10 of the
  debt gap per quarter) + disclose; OR estimate from AU data (tax revenue vs lagged debt-to-GDP, ABS 5512 + 5206).

### 3.2 — Sovereign-risk premium: debt → long rate (MED risk) — optional
Mirror ECB-MC `DE_CP_10Y ← DE_DB2YEN_DM`: add a debt term to the term premium `tp` (or `i_10y`):
```
i_10y = pv_i + tp + kappa_sov·(w_G_ss − w_G(−1)) + eps_10y;   // debt ↑ (w_G ↓) → premium ↑
```
- Creates a debt → long-rate → demand/investment → output → debt loop (a second stabiliser + a fiscal-cost channel).
- **kappa_sov:** estimable from AU data (10y yield/spread vs debt-to-GDP — RBA bond yields + ABS 5512); small for
  AU (low default risk), so calibrate modestly + disclose if the estimate is weak. This is the higher-BK-risk piece
  (a financial feedback loop) — add AFTER 3.1 is gated, and consider gating it OFF by default (kappa_sov=0) like kappa_nfa.

### 3.3 — Make `w_G` a truer accumulator (optional, the most ECB-MC-faithful, HIGHEST risk)
Currently `w_G` has a 0.98 AR (mechanical reversion). The ECB-MC-faithful form drops the mechanical AR and relies on
the 3.1 RULE for stationarity: `w_G = w_G(−1) + b_G` (a true unit-root debt accumulator) — debt is stationary ONLY
because the tax rule error-corrects it. **This is the real BK test** (the rho_ynm/theta_dem-style tuning): too-weak
`kappa_debt` ⇒ debt drifts ⇒ BK fail / non-reversion; strong enough ⇒ reverts. RECOMMEND: keep the 0.98 AR for 3.1/3.2
(belt-and-suspenders, low risk), and only attempt the true-accumulator form once `kappa_debt` is well-calibrated —
treat as a separate sub-step with the full gate suite + a permanent-shock reversion probe.

### 3.4 — Nonlinear high-debt term (optional, low value for AU)
ECB-MC's `DE_DB2YEN_DM_SQ` (taxes respond more aggressively at high debt). Low priority for AU (moderate debt); skip v1.

## BK / risk analysis
- 3.1 alone: LOW-MED. `w_G` is already bounded (0.98 AR); the lagged debt-gap tax term adds a slow stabilising
  feedback (debt → taxes → demand → output → debt). Should be BK-safe at modest `kappa_debt`; gate + permanent-shock
  probe (does `w_G` / `yhat_nm_resid` revert under eps_g/eps_ig and pop/TFP?).
- 3.2: MED (a financial feedback loop debt → long rate → demand). Consider OFF-by-default (kappa_sov=0), like kappa_nfa.
- 3.3 (true accumulator): the genuine ECB-MC form and the real BK gamble — defer until 3.1 is solid; tune the rule
  speed for reversion exactly as rho_ynm/theta_dem were tuned. **This is where the original "high BK-risk" warning
  actually applies** — but only for the true-accumulator variant, not for 3.1/3.2 on the bounded `w_G`.

## Data
- `kappa_debt`: FR-BDF wp1044 debt-stabilising-transfer-rule speed (calibration anchor) OR estimate from AU tax
  revenue vs lagged debt-to-GDP — needs **ABS 5512 Government Finance Statistics (debt) — NOT in repo, download** +
  ABS 5206 taxes (in repo).
- `kappa_sov`: AU 10y yield/spread vs debt-to-GDP — RBA F-tables (yields) + ABS 5512 (debt).
- `w_G_ss = −1.6` already calibrated (the SS net debtor position); re-anchor to the actual AU general-government
  net-debt-to-GDP if the 5512 data are pulled (sanity-check the −1.6 units).

## Recommendation & sequencing
1. **3.1 (debt-stabilising tax rule) first** — wires the dead-end `w_G` into an explicit ECB-MC debt rule, LOW-MED
   risk, calibratable from references (no data download strictly required). The core keystone increment. ~1 session.
2. **3.2 (sovereign premium)** next, gated OFF by default (kappa_sov=0) until estimated; turn on with ratification.
3. **3.3 (true accumulator)** only if full ECB-MC faithfulness is wanted — the real BK gamble; deferred, needs the
   data + careful rule-speed tuning.
After 3.1 the Fiscal block ≈ 55–65 (explicit debt rule replaces the reduced-form stabiliser); 3.1+3.2 ≈ 65–75;
3.3 (if it lands) ≈ 80–85. The IRF will move (the debt feedback changes the fiscal multiplier and persistence) —
ratify each step. Expect the monetary headline to shift a few bp (debt → taxes → demand → output is a slow channel).

## Resume pointer
- **Code anchors:** `tau_G` :3535, `b_G` :3541, `w_G` :3553, `w_G_ss` :1799, `rho_stab_1/2` :1804-1805, `i_10y`
  (pv_i+tp+eps_10y), `tp`/term-premium block, `tau_G_ss` :1802, the household budget `yf_H`/`b_H` (debt→demand
  propagation), `tau_*_gap` :3616-3637.
- **ECB-MC refs:** `.scratch_refs/ecb_mc_equations.txt` (DB2YEN/DF2YEN/B9N/CP_10Y loadings), `ecb_mc_variables.txt`.
- **Data:** ABS 5512 (GFS debt — download), ABS 5206 taxes (in repo), RBA F-tables (10y yields).
- **Memories:** `project_levels_vs_gaps_audit` (the audit + the path), `project_gap_architecture_and_f2` (the
  theta_dem/rho_ynm stationarity-tuning machinery the 3.3 accumulator would mirror), `project_overview` (policy).
- **Order:** 3.1 (tax rule, core) → 3.2 (sovereign premium, gated off) → 3.3 (true accumulator, deferred). The
  reduced-form `b0_g` (Stage 1) + the 0.98 AR on `w_G` already provide stationarity, so 3.1 ADDS the explicit rule
  rather than fixing a drift bug — it is an alignment/interpretability win, not a stability fix.
