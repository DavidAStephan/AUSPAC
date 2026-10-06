# Investment equations: AUSPAC vs FR-BDF vs ECB-BASE — scoping the capital over-accumulation

*2026-06-23. The branch `feat-tfp-potential-fix` (state C: actual capital, deepening accepted) over-accumulates capital under a permanent productivity shock — `ln_K_nm` rises +1.32% (not +1%), K/Y drifts up permanently, so `ln_QN_nm` overshoots to +1.07 and dwellings to +1.56 (GDP ~1.14). This scopes the AUSPAC investment block against FR-BDF (wp736) and ECB-BASE (WP2315) to find why they DON'T drift and what AUSPAC should adopt. Equation refs verified against `dynare/au_pac.mod` + the reference text extracts.*

---

## 0. TL;DR

- **The defect is in the TARGET, not the dynamics.** AUSPAC's desired-capital target keys off an OUTPUT object (`ln_QN_nm_cyc`, the non-mining potential level), and that output **includes the capital contribution** (`potential = effective-labour + α·k*`). So a productivity shock that deepens capital raises potential → raises the investment target → accumulates more capital → raises potential again. **Nothing pins K/Y**, because the user cost (`rKB_hat`, a WACC gap) reverts to ~0 and there is no exogenous capital-output anchor.
- **FR-BDF and ECB-BASE both pin K/Y — by different devices AUSPAC lacks:**
  - **FR-BDF:** `K* = (α/μ)^σ · user_cost^(−σ) · Q`, and the **real interest rate is exogenous in the long run** (small open economy) → the user cost is nailed → K/Q is pinned by the FOC. The output term's *trend* is exogenous (trend efficiency, labour force, hours, NAIRU); the output **gap** enters only the short-run accelerator.
  - **ECB-BASE:** `K* = S^K · Y / UC`, where the **capital-output share `S^K` is an exogenous HP-filtered trend** — it mechanically pins K/Y. Plus the **capital gap is imposed = 0 in the Phillips/marginal-cost block**, so deepening can't self-amplify through inflation/the gap.
- **Highest-leverage fix for AUSPAC (both refs agree):** re-anchor the desired-capital target so K/Y is pinned by an *exogenous* object — either ECB-BASE's exogenous capital-output share, or FR-BDF's real-rate-anchored FOC — and relegate the output *gap* to the short-run accelerator only. This severs the capital→output→capital loop. (It is a target reformulation, IRF-moving; the user-cost-loading patch I tested does NOT work — see §6.)

---

## 1. The defect (from the investigation)

Long-run (Q2000) response to a permanent 1% labour-augmenting TFP shock:
- `ln_K_nm` = **+1.32** (want +1.0); `k* = K − effective-labour` = **+0.32** ⇒ `ln_QN_nm = 1 + α·0.32 = 1.07`.
- Investment settles at **1.32**, but its own CES target `ib_hat` is only **1.10** — investment **overshoots its target by 0.22**.
- Side-effects of the same loop: employment permanently +0.22, `u_gap` −0.145, policy rate permanently +0.094 (breaks monetary neutrality). Dwellings: housing investment over-responds (+1.64) via Tobin-Q/income.

So two faults: **(F1)** the target tracks capital-inclusive output (self-reinforcing), and **(F2)** the ECM/PAC lets investment overshoot the target.

---

## 2. Side-by-side comparison

| dimension | **AUSPAC** | **FR-BDF (wp736)** | **ECB-BASE (WP2315)** |
|---|---|---|---|
| **Desired-capital target** | `ib_hat = ρ·ib_hat(-1) + (1−ρ)·(ln_QN_nm_cyc − σ·rKB_hat)`, σ=0.545 (CES FOC form) | `log I*_B = α₀ + q − σ·log r_KB + log(I*/K*)`, σ=0.53 (eq 63) — CES FOC | `K* = S^K·Y/UC`; `IB* = (G^K+δ)·K*` (eq 11–13) — Cobb-Douglas FOC |
| **Output term in the target** | `ln_QN_nm_cyc` = **non-mining POTENTIAL** (which *includes* α·k*, the deepening) | `q` whose **trend = exogenous** (trend efficiency Ē, labour force, hours, NAIRU; eq 43); gap only in the accelerator | `Y`, but **K/Y pinned by exogenous HP-filtered share `S^K`** (fn 11) |
| **What pins K/Y** | **nothing** — user cost reverts to ~0, no exogenous share | **exogenous LR real rate** ⇒ user cost nailed ⇒ K/Q pinned by FOC | **exogenous `S^K` share** ⇒ K/Y pinned mechanically |
| **User cost** | `rKB_hat` = WACC gap (CoE + bond + BBB spreads, anchored to **i_10y**) | `r_KB = [WACC + δ − PV(π_Q)]·(P_IB/P_Q)` (eq 65); WACC blend; real | `UC = RP·[R^ib + δ − cap.gain]` (eq 10); `R^ib` = WACC (3m+10y blend + spread); unit elasticity (−1) |
| **Investment dynamics** | `ΔlnI = b0·(ib_hat−lnI) + b1Δ + b2Δ + PAC + b3·yhat_nm`, b0=0.096 | 2nd-order PAC, β₀=0.085 ECM, fwd PV(Δq̂)−σPV(Δr̂), β₃=0.58 accel on **output-GAP growth** (eq 64) | PAC, a0≈0.16 ECM, fwd Σd·Δib*, θ=0.5 accel on **Δy** (eq 14) |
| **Growth-neutrality** (Σ coeffs = 1 ⇒ actual=target on BGP) | **not imposed** on the PAC h-vectors | **imposed** (eq 8) | imposed (PAC framework) |
| **Capital in POTENTIAL** | actual `ln_K_nm` (deepening feeds potential) | actual K, but "K doesn't deviate much from LR" (fn 32) + price block anchored to MPK | actual `k_t` (eq 41) BUT **capital gap k̂≡0 in the Phillips block** (eq 44) |
| **PIM** | `K=(1−δ)K+I`, δ_k≈0.054/yr | `K=(1−δ̃)K+Ĩ`, δ̃≈15%/yr | `K_{t+1}=(1−δ)K+I`, time-to-build 1q |

---

## 3. Why AUSPAC drifts

`ib_hat` tracks `ln_QN_nm_cyc` = the **non-mining-market potential level**. But potential is itself `effective-labour + α·k*` ([au_pac.mod:2083]), so it **rises with the capital it is supposed to be pinning**. The chain:
```
TFP ↑ → capital deepens (k* ↑) → potential ln_QN_nm_cyc ↑ → ib_hat ↑ → more capital → ...
```
The only brake is `−σ·rKB_hat`, but `rKB_hat` is a WACC **gap** that reverts to ~0 in the LR (and the WACC's i_10y returns to 0 — the term structure doesn't price the persistent policy rate). So there is **no level anchor on K/Y** — it floats, and the loop settles at k*=+0.32. The PAC also lacks the growth-neutrality restriction, so investment overshoots even the (already-too-high) target by 0.22 (**F2**).

---

## 4. Why FR-BDF doesn't drift

The desired capital is the genuine CES FOC `K* ∝ user_cost^(−σ)·Q` (eq 31/63), so **K/Q is *defined* by the user cost**. K/Q stays constant on the BGP because the **real interest rate is exogenous in the long run** ("determined by the exogenous nominal rate and the ECB inflation target", lines 736–7) — a permanent TFP rise lifts trend output and K* one-for-one **at unchanged user cost**, holding K/Q at its FOC level. Crucially the target's output term is built from the **exogenous** trend block (eq 43: trend efficiency, labour force, hours, NAIRU); the output **gap** appears only in the short-run accelerator (β₃, eq 64). Growth-neutrality (eq 8) then forces actual K → K* on the BGP. So FR-BDF has no capital→output→capital loop and no ECM overshoot.

---

## 5. Why ECB-BASE doesn't drift

Three devices:
1. **Exogenous capital-output share `S^K`** (fn 11): `K* = S^K·Y/UC` with `S^K` an **HP-filtered trend** of `(I/Y)·UC` against **potential** output. So K/Y = S^K/UC is pinned to a trend — output gains can't raise the *ratio*. **This is the decisive, mechanical pin AUSPAC lacks.**
2. **Unit (Cobb-Douglas) user-cost elasticity** in the *level* target (−1), real-rate-anchored — stronger than AUSPAC's σ=0.545-on-a-gap.
3. **Capital gap k̂ ≡ 0 in the WAPRO/marginal-cost block** (eq 44, lines 1525–7): temporary capital over/undershoot does NOT move marginal cost, inflation, or the output gap — severing the feedback through which AUSPAC's deepening self-amplifies. (Note ECB-BASE *does* put actual `k_t` in the potential *level*, eq 41 — so the lesson is not "exclude capital from potential" but "don't let the capital *gap* feed inflation/the output gap.")

---

## 6. Recommendations for AUSPAC

**Do NOT** pursue the user-cost-loading patch (tested, reverted): adding the real policy rate to `rKB_hat` barely moved k* (0.32→0.25 even at strong loading) while wrecking the monetary IRF (−0.49→−0.81), because the productivity rate signal (+0.09) is tiny vs the monetary spike (+0.4) and the F2 ECM-overshoot is independent of the user-cost level.

**Highest-leverage (adopt the ECB-BASE pin) — fixes F1:**
- **Re-anchor the desired capital to `K* = S^K · Y* / UC`** with `S^K` an **exogenous trend** capital-output share and `Y*` the **exogenous** (trend-labour/efficiency) component of potential — NOT `ln_QN_nm_cyc` (which embeds α·k*). Mechanically `K/Y = S^K/UC` is then pinned; a TFP shock raises Y\* and K\* in proportion, k*→0, output →1:1. Equivalent FR-BDF form: `K* = (α/μ)^σ·user_cost^(−σ)·Q*` with Q* exogenous-trend.
- Keep the output **gap** in the short-run accelerator only (AUSPAC's `b3_ib·yhat_nm`, FR-BDF's β₃, ECB's θ·Δy) — that's the empirically-fit demand sensitivity and it's stationary, so it doesn't drift.

**Fixes F2 (the ECM overshoot):**
- **Impose growth-neutrality** (Σ of the ECM + PAC + accelerator coefficients = 1, FR-BDF eq 8) on the investment h-vectors, so actual investment = target on the BGP (no permanent gap). Currently AUSPAC's `b3_ib·yhat_nm` accelerator is *additive* and not part of a Σ=1 restriction, which is the likely source of the +0.22 overshoot.

**Housing:** AUSPAC is already close (income unit-elastic + real rate + Tobin-Q + capital-gain momentum). The ECB refinement is the Cobb-Douglas `β1=−1` user-cost / `β2=+1` relative-house-price split (eq 16–18) and anchoring the level (not a gap). The over-response (+1.64) is the same F1 disease: `ih_hat` tracks `ln_QN_cyc` (potential, capital-inclusive) with a weak rate term — re-anchoring to the exogenous-trend income/output object fixes it too.

**Effort / risk:** this is the **(B) investment-block rebuild** flagged earlier — IRF-moving (changes how investment responds to *all* shocks, incl. monetary), needs the h_pac regen + 3-regime gate + moment checks. It is the "right" fix that gets exact 1:1 with actual capital. The cheaper alternative remains **(A) trend capital in potential** (sidestep: potential doesn't use cyclical capital → exact 1:1, monetary −0.53), which is effectively ECB-BASE's device-3 ("keep the capital gap out of the feedback") applied at the potential-output level instead of the Phillips block.

---

## 7. Bottom line

AUSPAC over-accumulates because its investment **target keys off a capital-inclusive output level with no exogenous K/Y anchor** — the one ingredient both FR-BDF (exogenous real rate → FOC) and ECB-BASE (exogenous HP-filtered capital-output share) use to pin the ratio. The dynamics (PAC/ECM/accelerator) are already close to both refs; the fix is in the **target** (anchor K/Y to an exogenous object + impose growth-neutrality), not the user-cost loading. ECB-BASE's exogenous-share `K* = S^K·Y/UC` is the most directly portable pin; FR-BDF's exogenous-real-rate FOC is the alternative. Both are a deliberate investment-block reform (option B), distinct from the cheap trend-capital sidestep (option A).
