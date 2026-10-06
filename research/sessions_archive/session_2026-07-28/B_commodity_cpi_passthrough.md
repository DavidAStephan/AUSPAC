# B — Commodity → CPI pass-through: why K6 fires, and whether the model or the criterion is wrong

**Session** 2026-07-28 · **HEAD** `21cbf1b` · **Register items** §4.3 / §5.20 (the K6 successor)
**Deliverable owner** commodity→CPI pass-through diagnostician

---

## 0. Headline — five findings, in the order they change the decision

1. **The flip is 100 % the FX route, and 86 % of that route is one leg.** An exact,
   self-asserting, machine-precision decomposition of `pi_au` Q1 attributes the entire
   `+0.1116 → −0.1082 %/q` move to the FX/import-price channel, whose Q1 semi-elasticity is
   **`∂pi_au(Q1)/∂e_level(Q1) = +0.095601` pp per pp, EXACTLY constant across every
   `beta_s_news`** (four rows, 6 dp). Of that 0.0956, **0.0826 (86 %)** runs through
   `b_sr_pm → pi_m_ne → omega_pc → pi_c → pi_au_core`. The direct commodity and demand legs are
   not involved in the flip at all. `[stated]`

2. **The too-fast-ERPT hypothesis is CONFIRMED — but only *downstream of the border*, and the
   distinction is the whole finding.** The model's **import-price** impact ERPT
   (`b_sr_pm = 0.5494`) is *not* too fast: a fresh 0/8-lag distributed lag on this repo's own data
   gives **0.5027 (full, t = −17.1)** and **0.4815 (1993Q2+, t = −13.0)**; the committed value sits
   1.6–1.8 HAC se above — **not rejected**. The model's **consumer-price** impact ERPT is
   **0.0956** against a data estimate of **0.0284 (full, se 0.0120 → 5.6 σ)** and
   **0.0011 (1993Q2+, se 0.0066 → 14.6 σ)**. **The defect is the fully contemporaneous
   `omega_pc * pi_m_ne` term in `pi_c`: a long-run I-O import cost share used as an impact
   elasticity, with no distribution lag.** `[stated]`

3. **K6 is NOT mis-specified, and I was asked to be willing to reach the opposite conclusion.**
   A local projection of AU consumer-price inflation on the *world US$* commodity surprise — the
   exact empirical counterpart of `eps_pcom`, with the AUD free to appreciate endogenously — gives
   an **impact response of `+0.0290 %/q` per pp, HAC t = +3.70** on headline CPI in the decisive
   1993Q2+ window (`+0.0303`, t = +3.79 full sample). **A negative impact CPI response is rejected
   by the data at 4.6–5.0 σ.** K6 encodes a *verified* prior, not an unverified one. **COMFX stays
   dead on K6, and the register's §5.20 disposition survives this pass intact.** `[stated]`

4. **A fix exists, is designed, and is MEASURED — and it is gate-SAFE, contrary to the prior
   expectation.** A Koyck pipeline on the consumer import-cost leg (one new parameter `phi_pc`,
   one new state, weights summing to 1 so the long run and the steady state are untouched) was
   built as a gated measurement variant and run in all three regimes. At `phi_pc = 0`
   it reproduces the committed model **exactly**; at `phi_pc = 0.75` it moves the **HYBRID gate
   from 1.087599 to 1.087582 — headroom INCREASES 0.000444 → 0.000461**, and headroom is
   **monotonically increasing in `phi_pc`** across the whole `[0, 0.95]` grid. Full-MCE moves
   +0.000002. `n_exp = nfwd` throughout. **The stability worry is empirically refuted.**
   With the fix, **K6 goes silent in all three regimes** at the estimated `beta_s_news = 0.1829`
   (`pi_au` Q1 = **+0.0588 / +0.0592 / +0.0660** for R0 / HYBRID / full-MCE). `[stated]`

5. **And I still recommend DEFER.** Not because the fix is unsafe on stability, but because the
   blast radius is large and lands in the paper's headline pins: the **monetary → CPI trough moves
   −19.1 % in REGIME=0** (`−0.0640 → −0.0518 %/q` in pin convention) **and −28 % in full-MCE**,
   the commodity `s_gap` peak moves **−4.211 % @Q13 → −4.435 % @Q14**, ≥17 committed pins move,
   `phi_pc` is a genuinely new degree of freedom whose 95 % CI is **[0.48, 1.00]**, and the change
   alters the *evidence base* (not the value) of the CLOSED `alpha_s_pi = 0.01` calibration.
   **Scope is given in §7. Do not land this in a single pass.**

---

## 1. Method and provenance

**⚠ The task context's "tree CLEAN at HEAD `21cbf1b`" was already false when this pass started.**
`git status` shows `dynare/au_pac.mod` **modified** by a concurrent agent (the `eps_u_meas`
measurement-shock addition, +32/−1). Everything below was measured against **that** working-tree
state, and `au_pac_b2erpt.mod` was forked from it. **Incidental cross-validation of that agent's
spectrum-neutrality claim: it holds.** My `ERPTLAG=0` builds reproduce every committed pin and gate
to full printed precision on the modified file — `pi_au` Q1 `+0.11163`, `s_gap` Q1 elasticity
`−0.018837`, `s_gap` peak `−4.2112 % @Q13`, `piQ` Q1 `+1.40912`, and max|eig| **1.000000 /
1.087599 / 2.216785** exactly. `[stated]`

**Model side.** `dynare/b1_cpi_decomp.m` → `b1_cpi_decomp.txt`. Builds **once** with
`-DREGIME=0 -DCOMFX=1`, then rebuilds the exact backward state space `(T, R)` from
`au_pac.dynamic_g1` for each parameter setting — byte-compatible with the device
`dynare/v_final_verify_k6.m` and `repin_irf.m` use. REGIME=0 is purely backward, so
`x(h) = T·x(h−1)`, `x(1) = R(:,eps_pcom)·10`. Every counterfactual parameter multiplies a **first
difference** that is zero in the detrended steady state, so the steady state is unchanged —
asserted, not assumed: `max|dynamic_resid(ss)| = 4.44e−16` at every setting.

The decomposition is **exact and self-asserting**: the script reconstructs `pi_au` from the
structural coefficients and errors out unless the reconstruction matches the state-space value to
`<1e−10` at every horizon and for every sub-aggregate (`pi_m_ne`, `pi_m_e`, `pi_au_food`,
`pi_au_energy`, `pi_c`). It also asserts `Δpcm_f_level = 0` under `eps_pcom`, without which the FX
attribution would be invalid. **All assertions passed.**

**Data side.** `data/pac_blocks/estimate_cpi_erpt_timing.m` → `results_cpi_erpt_timing.txt`.
All series via `get_series` (single source of truth, per repo doctrine). Surprise construction and
sub-samples follow `estimate_comfx_news.m` verbatim so this pass and Phase-A sit on a common
footing. HAC Newey–West throughout.

**Counterfactual side.** `dynare/au_pac_b2erpt.mod` (a **measurement variant** —
`dynare/au_pac.mod` was **not** edited), `dynare/b2_erptlag_cf.m` → `b2_erptlag_cf.txt`,
`dynare/b3_hybrid_phisweep.m` → `b3_hybrid_phisweep.txt`. **Every Dynare invocation ran in its own
MATLAB process, one at a time**, per the session's hard serialisation rule; the variant compiles
into its own `au_pac_b2erpt/` directory and cannot collide with `au_pac/`. `dynare/au_pac/` was
left rebuilt at the **default** flags (max|eig| 1.000000, n_exp 0) so no stale `COMFX=1` artifact
is left behind.

---

## 2. TASK 1 — the channel-by-channel decomposition

### 2.1 The atoms

`pi_au = w_food·π_food + w_energy·π_energy + w_rent·(π̄ + π_Qdw) + w_core·π_c`, with
`w = 0.17 / 0.07 / 0.065 / 0.695`. Every leg is decomposed recursively through its own inertia
(`rho_food`, `rho_pm_ne`, `rho_pm_e`) into six atoms:

| atom | what it is |
|---|---|
| **FX** | every term proportional to `Δe_level`: `b_sr_pm·Δpcm_aud` (pure FX — `pcm_f_level` is inert under `eps_pcom`), `b_sr_pm_e·Δe`, and the `Δe` half of `delta_food_pcom·(dln_pcom + Δe)` and `delta_energy_pcom·(dln_pcom + Δe)` |
| **COM** | terms proportional to `dln_pcom` (the USD half of the same brackets, plus `b_sr_pm_e·beta_fp·dln_pcom`) |
| **DOM** | `piQ`, `piQ_dom`, `ΔpQ_level_nm`, `pi_g`, `pi_Q_dw` — the domestic VA / demand route |
| **ANCH** | `pibar_au` terms | **EC** | lagged error-correction terms | **GST** | `alpha_GST·tau_GST_gap` |

### 2.2 Q1 attribution, 10 % `eps_pcom`, REGIME=0 (%/q)

| `beta_s_news` | **FX** | **COM** | **DOM** | ANCH | EC | GST | **TOTAL** |
|---|---|---|---|---|---|---|---|
| 0.0000 (= COMFX off) | −0.01801 | **+0.10623** | +0.02341 | 0 | 0 | 0 | **+0.11163** |
| 0.0395 (old committed) | −0.05961 | +0.10623 | +0.02486 | 0 | 0 | 0 | **+0.07148** |
| **0.1829 (estimated)** | **−0.21064** | +0.10623 | +0.03012 | 0 | 0 | 0 | **−0.07428** |
| 0.2163 (corroborating) | −0.24581 | +0.10623 | +0.03135 | 0 | 0 | 0 | **−0.10823** |

**Read it.** `COM` is *frozen* at `+0.10623` — it cannot move, because `dln_pcom` at Q1 is
mechanically `eps_pcom = 10`. `DOM` barely moves. **Only `FX` moves, and it moves by exactly enough
to flip the total.** Q2–Q4 tables are in `b1_cpi_decomp.txt`.

### 2.3 The FX atom's sub-routes at Q1

| `beta_s_news` | core (`pi_c`) | energy (via `pi_m`) | energy (direct) | food (direct) | **FX total** |
|---|---|---|---|---|---|
| 0.0000 | −0.015550 | −0.000489 | −0.001304 | −0.000665 | −0.018008 |
| 0.1829 | **−0.181886** | −0.005720 | −0.015253 | −0.007776 | −0.210635 |
| 0.2163 | −0.212261 | −0.006675 | −0.017801 | −0.009074 | −0.245811 |

**86.4 % of the FX atom is the core route** `b_sr_pm → pi_m_ne → omega_pc → pi_c → pi_au_core`.
The `delta_*_pcom` brackets contribute only 11 %, and that part is *structurally correct*: those
coefficients were estimated on the **A$** commodity index (`GRCPAIAD`, verified in
`estimate_cpi_components.m`), so the model is right to apply them to `(dln_pcom + Δe_level)`.
**There is no units or double-count bug in the direct legs.** `[stated]`

### 2.4 The semi-elasticity is exactly linear — proof the FX route *is* the flip

| `beta_s_news` | FX atom Q1 | `Δe_level` Q1 | ratio |
|---|---|---|---|
| 0.0000 | −0.018008 | −0.188369 | **+0.095601** |
| 0.0395 | −0.059609 | −0.623520 | **+0.095601** |
| 0.1829 | −0.210635 | −2.203283 | **+0.095601** |
| 0.2163 | −0.245811 | −2.571233 | **+0.095601** |

Constant to 6 dp across a 13.6× range of the FX impulse. **`pi_au`(Q1) `= 0.1296 + 0.0956·Δe(Q1)`
in GE, so the flip point is `Δe(Q1) = −1.356 pp`, i.e. an impact appreciation elasticity of
0.1356 pp/pp — which the honestly-estimated `beta_s_news ≈ 0.18–0.22` comfortably exceeds.**
`[stated]`

### 2.5 GE counterfactuals — what the base `+0.1116` pin actually is

| experiment | `pi_au` Q1 | Q2 | Q4 |
|---|---|---|---|
| base, COMFX off | **+0.1116** | +0.0394 | −0.0454 |
| `delta_food_pcom = delta_energy_pcom = 0` | **−0.0001** | −0.0188 | −0.0509 |
| `b_sr_pm = 0` | +0.1268 | +0.0753 | +0.0165 |
| `omega_pc = 0` (with `beta_s_news = 0.1829`) | +0.1046 | +0.0608 | +0.0184 |

**The committed positive impact pin is essentially 100 % the two reduced-form `delta_*_pcom` CPI
component legs** (killing them takes `+0.1116 → −0.0001`; the 1.05× excess over the proximate
`+0.10623` is the live `alpha_s_pi` FX–CPI loop gain). **It is not a demand effect and not a
terms-of-trade income effect.** `[stated]`

**⚠ Fragility of the pin's own foundations, recorded for the register.** Those two legs are
`delta_food_pcom = 0.0346` (t = 2.51, R² = 0.081) and `delta_energy_pcom = 0.0989` (**t = 1.85 —
insignificant at 5 %**, R² = 0.048), estimated on ABS 6401 **Original** components that
`data/DATA_DICTIONARY.md` itself flags `type = inappropriate` (strong uncorrected quarterly
seasonality in fuel/electricity/gas). The pin K6 defends is carried by one marginal and one
insignificant coefficient. §3 nonetheless *corroborates its sign independently*, which is why this
is a caveat and not a retraction.

---

## 3. TASK 2 — is the model's impact ERPT too fast? Split verdict

### 3.1 The repo's own estimates, read rather than assumed

`data/pac_blocks/results_import_price_ecm.txt` (Engle–Granger, T = 223, HAC L = 4):

- `SR Dlog TWI = −0.5494 (t = −15.14)` → **`b_sr_pm = 0.5494`. This is an ESTIMATE, impact-quarter,
  and it is one of the most precisely estimated coefficients in the model.**
- `b_fx (TWI) = −0.9616 (t = −12.56)` long-run, but *cointegration rejected* (EG ADF −2.767); the
  file's own verdict imposes FR-BDF `beta0 = 0.44` → long-run FX pass-through **0.56**.

`results_consumption_deflator_ecm.txt`: `a_m = 0.2038 (t = 4.61)` — a **LEVELS/cointegrating**
import weight; `b_ECM_pc = 0.0888 (t = 9.55)`. **Nothing in the repo ever estimated a
contemporaneous import-cost elasticity for `pi_c`.** `omega_pc = 0.2162` is documented at
`au_pac.mod:1551` as *"import content of HFCE (core-CPI import weight; ABS 5209 I-O,
direct+indirect)"* — **an I-O long-run cost share, used verbatim as an impact-quarter
elasticity.** That is the defect, and it is visible in the source comment. `[stated]`

### 3.2 The model's implied ERPT profile (permanent `eps_e_perm`, exact backward `T,R`)

Cumulative price-level response ÷ the permanent FX move:

| | Q1 | Q2 | Q3 | Q5 | Q9 | Q17 | Q200 |
|---|---|---|---|---|---|---|---|
| non-energy import `p_M_ne` | +0.6137 | +0.9056 | +1.0016 | +0.9488 | +0.7650 | +0.6946 | **+0.5714** |
| energy import `p_M_e` | +0.8887 | +1.2005 | +1.2710 | +1.1599 | +0.9288 | +0.8632 | **+0.8051** |
| consumer `p_C` | +0.1258 | +0.1933 | +0.2221 | +0.2211 | +0.1800 | +0.1587 | **+0.1434** |
| **CPI (cum `pi_au`)** | **+0.1016** | +0.1564 | +0.1816 | +0.1872 | +0.1654 | +0.1600 | **+0.1610** |

**Share of the long run delivered: CPI 63.1 % by Q1, 97.1 % by Q2.** Import prices overshoot to
175 % of the long run by Q3. `[stated]`

The working paper (`AUSPAC_WORKING_PAPER.tex:1142`) documents the **level**
("fast and near-complete at the border but low at the consumer … 0.571 / 0.805 / 0.688 / 0.143 /
0.025") and is **silent on the timing**. The timing is the undocumented part, and it is the wrong
part. `[stated]`

### 3.3 The timing test — same distributed-lag form the repo used for `b_sr_pm`, extended to 8 lags

`y_t = c + AR(1) + a·Δlog pQ_t + Σ_{j=0..8} γ_j·Δlog TWI_{t−j}`, HAC NW L = 8.
**TWI up = appreciation; a model coefficient `+g` on `Δe_level` maps to a data `γ_0 = −g`.**

**Harness validation first — it must reproduce `b_sr_pm`:**

| dependent | sub-sample | N | **γ₀ (impact)** | t | cum(0..8) | impact share |
|---|---|---|---|---|---|---|
| IMPORT deflator `A2303729J` | full | 215 | **−0.5027** | **−17.06** | −0.3658 | 1.374 |
| IMPORT deflator `A2303729J` | 1993Q2+ | 132 | **−0.4815** | **−12.99** | −0.3099 | 1.554 |

**Committed `b_sr_pm = 0.5494` sits 1.58 σ (full) / 1.83 σ (1993Q2+) above these — NOT rejected at
5 %. The model's border ERPT is right, and it is right on impact.** The too-fast-ERPT hypothesis
is **refuted at the border**.

**Now the consumer side:**

| dependent | sub-sample | N | **γ₀ (impact)** | t | cum(0..4) | cum(0..8) |
|---|---|---|---|---|---|---|
| HFCE deflator `A2303940R` (SA) | full | 215 | **−0.0284** | −2.37 | −0.0637 | −0.0516 (se 0.0205) |
| HFCE deflator `A2303940R` (SA) | **1993Q2+** | 132 | **+0.0011** | +0.17 | −0.0295 | −0.0066 (se 0.0224) |
| headline CPI `6401 10001` (+seasonals) | full | 141 | +0.0051 | +0.35 | −0.0218 | −0.0109 |
| headline CPI `6401 10001` (+seasonals) | 1993Q2+ | 130 | +0.0152 | +1.42 | −0.0154 | −0.0080 |

**Model impact = 0.0956.** Against the data:

- full-sample HFCE: `(0.0956 − 0.0284) / 0.0120 = ` **5.6 σ**
- 1993Q2+ HFCE (the decisive window per the `theta_cost` / COMFX precedent):
  `(0.0956 + 0.0011) / 0.0066 = ` **14.6 σ**
- headline CPI: wrong-signed in the data at both windows.
- **The model's impact-quarter CPI ERPT alone (0.0956) exceeds the data's entire 8-quarter
  cumulative (0.0516 ± 0.0205) by 2.1 σ.**

### 3.4 Verdict on Task 2

> **The model front-loads consumer ERPT relative to its own data by a factor of 3.4× (full sample)
> and by an amount the decisive window cannot distinguish from "everything" (data impact ≈ 0).
> It does NOT front-load at the border.** The defect is localised to one term:
> `pi_c = … + omega_pc · pi_m_ne` — a long-run I-O cost share serving as an impact elasticity with
> **zero distribution lag**, in a model that otherwise gives every price equation an own-lag or an
> error-correction speed. `[stated]`

**Honest caveat.** `Δlog TWI` is endogenous, so `γ_0` is not a structural ERPT. But the *same*
objection applies to `b_sr_pm`'s own estimate, and the import regression — same data, same
estimator, same sample — recovers a large, precise, correctly-signed impact coefficient. **The
contrast between the two dependent variables is what carries the finding, and that contrast is
robust to the endogeneity both share.** `[inferred, and flagged as the one inferential step here]`

---

## 4. TASK 3 — is the flip even wrong? What the data say

This is the leg I was told to be willing to lose. **I do not lose it: K6 survives.**

### 4.1 The right experiment

The model's `dln_pcom` is the **world US$** price (`p_oil_usd_level = p_oil_usd_level(-1) +
dln_pcom`; AUD conversion is `+ e_level` *inside* the model), and `dln_pcom` is AR(1) with
`rho_pcom = 0.3839`. So the empirical counterpart of `eps_pcom` is **the innovation to the US$
commodity index**, and a local projection of CPI on it lets the AUD appreciate endogenously — the
same GE experiment the model runs. `b_0` is therefore **directly comparable** to the model's
`pi_au` Q1 per unit `eps_pcom` (= the 10 % pin ÷ 10). Surprise: `u_t = Δln pcom^{USD}_t −
ρ̂·Δln pcom^{USD}_{t−1}`, `ρ̂ = 0.5151` (and `0.3839` as a robustness). LP with 2 own lags of `u`,
1 lag of the dependent, HAC L = h+4.

### 4.2 Results — impact quarter

| dependent | sub-sample | ρ̂ | **b₀** | se | **t** | cum(0..4) | cum(0..8) |
|---|---|---|---|---|---|---|---|
| **headline CPI** | full | 0.5151 | **+0.0303** | 0.0080 | **+3.79** | +0.0699 | +0.1040 |
| **headline CPI** | **1993Q2+** | 0.5151 | **+0.0290** | 0.0079 | **+3.70** | +0.0645 | +0.0968 |
| headline CPI | full | 0.3839 | +0.0305 | 0.0081 | +3.78 | +0.0715 | — |
| HFCE deflator | full | 0.5151 | +0.0028 | 0.0058 | +0.49 | +0.0218 | +0.0733 |
| HFCE deflator | 1993Q2+ | 0.5151 | +0.0051 | 0.0054 | +0.94 | +0.0285 | +0.0803 |

**Model comparators (per unit `eps_pcom`):**

| model configuration | `pi_au` Q1 | distance from headline-CPI `b₀` (1993Q2+) |
|---|---|---|
| COMFX = 0 (**committed**) | **+0.01116** | **−2.26 σ** (same sign, magnitude too small) |
| `beta_s_news = 0.1829` (estimated) | **−0.00743** | **−4.61 σ — REJECTED** |
| `beta_s_news = 0.2163` | **−0.01082** | **−5.04 σ — REJECTED** |

### 4.3 Verdict on Task 3

> **K6 is NOT mis-specified as a kill criterion.** The impact CPI response to a commodity shock in
> Australia is **positive and significant** (headline CPI, t = +3.7 to +3.8, in both windows and
> under both surprise constructions). A model delivering `−0.007` to `−0.011` is **4.6–5.0 σ on
> the wrong side of the data**. K6 encodes a *verified* prior. **The register's §5.20 disposition
> — COMFX stays off, dead on K6 — is confirmed by evidence it did not previously have.**
> `[stated]`

**A second, independent finding falls out of the same table, and it points the *opposite* way from
the task's framing.** Even at COMFX = 0 the model is **2.26 σ too SMALL** on the positive impact
response (`+0.0112` vs `+0.0290 ± 0.0079`). **The model's problem at impact is not that its
inflationary legs are too strong; it is that its disinflationary FX leg is too fast AND its direct
commodity legs are too weak.** Both errors push the same way, which is why the base pin survives at
COMFX = 0 only by cancellation.

**Caveats, stated rather than buried.** (i) The RBA ICP surprise is not a clean structural
commodity shock — it co-moves with global energy and global inflation shocks, which biases `b₀`
**upward**; the positive estimate should be read as an upper bound. (ii) Headline CPI is ABS 6401
**Original** with seasonal dummies (the only granularity ABS publishes); the SA HFCE deflator gives
the same **sign** but is insignificant (`+0.005 ± 0.005`). (iii) Even taking the weakest cell (HFCE,
full sample, `+0.0028 ± 0.0058`), `−0.0074` is 1.8 σ away and `−0.0108` is 2.3 σ away. **No cell in
the eight estimated supports a negative impact response.** `[stated]`

---

## 5. TASK 4 — the fix: design, closed-item test, and MEASURED counterfactual

### 5.1 Exact specification

Replace the contemporaneous import-cost leg of `pi_c` with a **Koyck pipeline**:

```
[name='pim_pipe']
pim_pipe = (1 - phi_pc) * pi_m_ne + phi_pc * pim_pipe(-1);

pi_c = (1 - omega_pc)*(w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g)
     + omega_pc * pim_pipe                                            // <-- was omega_pc * pi_m_ne
     + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc;
```

**Properties, each verified rather than asserted:**
- **Weights sum to exactly 1** ⇒ the **long-run** import cost share is unchanged, `omega_pc` is
  untouched, and the long-run consumer ERPT is unchanged (measured: `Q200 = 0.1610` at both
  `phi_pc = 0` and `phi_pc = 0.75`).
- **SS-exact**: `pim_pipe = pi_m_ne = pi_ss_au` at steady state. Steady-state block gains one line.
- **Units**: `pim_pipe` inherits `pi_m_ne`'s **percent class (%/q)** exactly. **No cross-class
  coupling, so no `/100` or `*100` bridge is created or needed** — the whole change lives inside one
  units class. This was checked explicitly given the repo's 100× seam history.
- **`phi_pc = 0` is algebraically identical to the current model** — and is confirmed numerically:
  max|eig| **1.087599** in HYBRID at `phi_pc = 0`, i.e. the committed value to 6 dp.
- **Impact weight = `(1 − phi_pc)`, mean lag = `phi_pc/(1 − phi_pc)` quarters** (2.0 q at 0.667,
  3.0 q at 0.75).

### 5.2 Calibration of `phi_pc` from §3's estimates

The model's impact CPI ERPT is linear in `phi_pc` over the measured grid:
`ERPT(h=0) ≈ 0.0923 − 0.0836·phi_pc` (fits the four measured points 0.0504 / 0.0379 / 0.0295 /
0.0211 at `phi_pc` = 0.50 / 0.65 / 0.75 / 0.85 to ≤0.0002). Inverting against §3.3:

| target | data value | implied `phi_pc` |
|---|---|---|
| HFCE full-sample impact | 0.0284 (se 0.0120) | **0.764** |
| — 95 % CI [0.0049, 0.0519] | | **[0.48, 1.00]** (upper censored) |
| HFCE 1993Q2+ impact | 0.0011 (se 0.0066) | ≥ 1 (unattainable; floor is ≈0.013 from the direct legs) |
| headline CPI impact | +0.005 / +0.015 (wrong-signed) | ≥ 1 |

> **`phi_pc = 0` — the current model — is rejected at 5.3 σ.** The point estimate is **0.76**;
> **0.75 is the conservative (smallest-change) end of the supported range** and is what I measured.
> `[stated]`

### 5.3 §5.18 CLOSED-ITEM TEST — applied explicitly

**No parameter in the fix is a closed item.** I grepped the register: `omega_pc`, `b_sr_pm`,
`b_ECM_pc`, `delta_food_pcom`, `delta_energy_pcom` and the `pi_c` equation return **zero hits** in
`research/open project issues.md`. None appears on the session's closed list. **T1/T2/T3 therefore
do not bind on the change itself** — §5.18 governs extending a *closed value's domain*, and no
closed value's domain is touched.

**But one closed item is materially implicated and must be named.** `alpha_s_pi = 0.01` is CLOSED,
and its closure rationale (`au_pac.mod:1402`) is explicitly *"this leg's loop gain = `alpha_s_pi` ×
**consumer ERPT**"*, ratified by a `diag_sgap_loop.m` sweep **in the VAR regime**. This fix changes
the consumer ERPT by 3.1× and moves the VAR regime numerically (`s_gap` peak
`−4.211 % @Q13 → −4.435 % @Q14`). Under the T2 *spirit* (ratified-domain invariance):

- **I am NOT proposing to change `alpha_s_pi`.** Its value and its domain are untouched. Reading
  T2 to forbid any change that numerically moves a regime where some closed parameter was once
  ratified would forbid all model change; that cannot be the rule.
- **Direction of the disturbance is SAFE.** `alpha_s_pi` was cut 0.05 → 0.01 *because the FX–CPI
  loop was underdamped*. This fix **cuts the loop gain by 3.1×**, so it relieves exactly the
  problem that forced the cut. The closure becomes *more* conservative, not less.
- **What is owed, and it is a principal decision, not an analyst one:** a re-run of
  `diag_sgap_loop.m` under the fix to confirm the lobe symmetry the closure was ratified on, plus
  an explicit principal note that the closure's *evidence base* has moved. **Under no circumstances
  should this pass be cited as grounds to raise `alpha_s_pi` back toward 0.05** — that remains
  closed and this report does not reopen it.
- **T3 — new degrees of freedom: FAILS by construction.** One new parameter (`phi_pc`), one new
  variable, one new state, one new equation. This is a **genuine specification change requiring
  principal sign-off**, not a wiring fix. **I am saying so rather than proceeding, as instructed.**

### 5.4 MEASURED counterfactual — gates

`dynare/au_pac_b2erpt.mod` (variant; `au_pac.mod` **not** edited), one MATLAB process per cell.

| regime | band | committed | `ERPTLAG=0` | `ERPTLAG=1`, `phi_pc = 0.75` | Δ |
|---|---|---|---|---|---|
| VAR (R0) | 1.000001 | 1.000000 | **1.000000** ✓ | **1.000000** | 0 |
| **HYBRID (R2)** | **1.088043** | 1.087599 | **1.087599** ✓ | **1.087582** | **−0.000017 (headroom ↑)** |
| full-MCE (R1) | 2.221267 | 2.216785 | **2.216785** ✓ | **2.216787** | +0.000002 |

`n_exp = nfwd` in every cell (0/0, 3/3, 11/10 — the committed BK signature).

**`phi_pc` sweep against the binding HYBRID band** (`b3_hybrid_phisweep.txt`):

| `phi_pc` | 0.00 | 0.25 | 0.50 | 0.65 | 0.75 | 0.85 | 0.90 | 0.95 |
|---|---|---|---|---|---|---|---|---|
| max\|eig\| | 1.087599 | 1.087597 | 1.087593 | 1.087588 | 1.087582 | 1.087572 | 1.087563 | 1.087547 |
| headroom | 0.000444 | 0.000446 | 0.000450 | 0.000455 | **0.000461** | 0.000471 | 0.000480 | **0.000496** |

> **The HYBRID headroom is MONOTONICALLY INCREASING in `phi_pc` over the whole grid.** Slowing the
> CPI's response to import costs *damps* the model. Full-MCE headroom is flat to 6 dp
> (0.004482 → 0.004480). **The stability objection to this fix is empirically refuted — it is the
> one thing about this change that is unambiguously safe.** `[stated]`

### 5.5 MEASURED counterfactual — the CPI ERPT profile, fixed

At `phi_pc = 0.75` (CPI cumulative ÷ permanent FX move):

| | Q1 | Q2 | Q3 | Q5 | Q9 | Q200 |
|---|---|---|---|---|---|---|
| **current** | 0.1016 | 0.1564 | 0.1816 | 0.1872 | 0.1654 | 0.1610 |
| **fixed** | **0.0304** | 0.0663 | 0.1008 | 0.1526 | 0.1941 | **0.1610** |
| share of LR, current | 0.631 | 0.971 | — | — | — | 1 |
| share of LR, fixed | **0.189** | 0.412 | — | 0.806 (Q4) | — | 1 |

Impact semi-elasticity `∂pi_au(Q1)/∂e_level(Q1)`: **0.092275 → 0.029488**, i.e. **0.0295 against a
data estimate of 0.0284 ± 0.0120** — a 0.09 σ match on the full sample, still 4.3 σ above the
1993Q2+ estimate. **The long run is bit-preserved at 0.1610.**

### 5.6 MEASURED counterfactual — K6

10 % `eps_pcom`, `pi_au` Q1 (%/q), `phi_pc = 0.75`:

| `beta_s_news` | R0 current | R0 fixed | HYBRID current | HYBRID fixed | full-MCE current | full-MCE fixed |
|---|---|---|---|---|---|---|
| 0.0000 | +0.11163 | **+0.11435** | — | — | — | — |
| 0.0395 | +0.07148 | +0.10236 | — | — | — | — |
| **0.1829** | **−0.07428** | **+0.05880** | **−0.07417** | **+0.05917** | **−0.06663** | **+0.06601** |

> **K6 goes silent in all three regimes.** It is also silent at the more conservative `phi_pc = 0.50`
> (R0 `+0.01639`). Sign guard: `s_gap` Q1 elasticity remains **negative** (appreciation) in every
> fixed cell (`−0.207426` HYBRID, `−0.206548` full-MCE) — **SIGN OK**. `[stated]`

**This does NOT authorise activating COMFX.** `K3` (the Q4-elasticity ceiling, 0.170 in C1
convention) was **not** re-tested under the fix and fired in REGIME=0 at this magnitude before it;
and `rho_rp_com` remains **UNIDENTIFIED** under K5′ with a mandatory `[0.35, 0.90]` sensitivity
band. Those are separate gates, unchanged by this pass.

### 5.7 MEASURED blast radius — the honest cost

The CPI block feeds the Taylor rule (`i_gap ← pi_au_gap(-1)`), the PPP leg of `s_gap`
(`alpha_s_pi·(pi_au_gap − pi_us_gap)`), the anchor (`pibar_au ← pi_au(-1)`) and the belief VAR
(`b_pi_au_gap`, `pi_m`, `piQ` all appear in the `pv_i` / `pv_i_uip` literals). Measured, `phi_pc =
0.75`, COMFX inert:

| pin | current | fixed | change |
|---|---|---|---|
| **R0 monetary `pi_au` trough** (pin convention, ×0.25) | **−0.0640 @Q4** | **−0.0518 @Q4** | **−19.1 %** |
| R0 monetary `yhat_au` trough | −0.01478 @Q8 | −0.01452 @Q9 | −1.8 %, **quarter moves** |
| **full-MCE monetary `pi_au` trough** | −0.02168 @Q2 | −0.01557 @Q3 | **−28.2 %, quarter moves** |
| HYBRID monetary `pi_au` trough | −0.02293 @Q3 | −0.02419 @Q4 | **+5.5 %, quarter moves** |
| **R0 commodity `s_gap` peak** | **−4.211 % @Q13** | **−4.435 % @Q14** | **+5.3 %, quarter moves** |
| R0 commodity `pi_au` Q1 | +0.11163 | +0.11435 | +2.4 % |
| R0 commodity `pi_au` Q2 | +0.03942 | +0.05929 | **+50 %** |
| R0 commodity `pi_au` Q4 | −0.04538 | −0.01285 | **−72 %** |
| R0 commodity `piQ` Q1 | +1.40912 | +1.40950 | +0.03 % (inert) |
| R0 commodity `s_gap` Q1 elasticity | −0.018837 | −0.018565 | −1.4 % |

**≥17 lines of `CURRENT_IRF_PINS.txt` reference `pi_au` / `pi_c` / `piQ` / `pi_w`, plus the
per-regime sections, plus every `s_gap` pin (which moves through the live `alpha_s_pi` loop).**
A full `repin_irf.m` regeneration and a paper/RDP resweep are mandatory, not optional.

**Belief-VAR regen: TRIGGERED in substance, and this is the part that makes the change a project
rather than a pass.** The insulated belief VAR is a CLOSED item — its literals are deliberately
frozen — but they were fitted to a DGP whose monetary→CPI trough is 19 % deeper and whose
commodity→CPI Q2/Q4 profile moves by 50–72 %. That exceeds the "small documented seam" tolerance
the insulation rests on. **A principal must decide whether to regen the belief companion or to
document a materially enlarged seam.** `[inferred — I did not measure the belief-VAR fit error;
the trigger claim rests on the size of the DGP move, not on a refitted VAR]`

**Also owed at landing (not run here):** `check_gn_residuals` from the repo root (the new equation
adds a residual row), `check_identities`, `check_bk` / `check_bk_var` / `-DREGIME=1` as the three
official gates on the *edited* `au_pac.mod` rather than the variant, `derive_nominal_pins`,
`derive_supply_pins`, and the four-leg Tier-3 sync.

---

## 6. TASK 5 — DEFER, with exact scope

**DEFER.** Not on stability — §5.4 refutes that objection outright — but on scope. What is missing
is not knowledge of the defect; it is the four pieces of work the defect's remedy drags with it.

**Exact scope of the deferred item (proposed register text):**

> **§4.x — CPI impact-ERPT front-loading (`omega_pc` as an impact elasticity). DIAGNOSED and
> LOCALISED 2026-07-28; remedy DEFERRED, needs principal sign-off.**
> `pi_c` applies the long-run I-O import cost share `omega_pc = 0.2162` contemporaneously and with
> no distribution lag, giving an impact consumer ERPT of **0.0956** against a DL estimate of
> **0.0284 (full, 5.6 σ)** / **0.0011 (1993Q2+, 14.6 σ)** on this repo's own data — while the
> border ERPT `b_sr_pm = 0.5494` is **confirmed correct** (fresh 8-lag DL: 0.5027 / 0.4815, model
> not rejected at 1.6–1.8 σ). Fix designed and gate-measured: a Koyck pipeline `phi_pc`, LR- and
> SS-preserving, **HYBRID headroom improves 0.000444 → 0.000461** and is monotone in `phi_pc`.
> Fails §5.18 T3 (new parameter + new state) ⇒ **specification change, principal sign-off required.**
> Deferred pending, in order:
> 1. **Estimate `phi_pc` properly** — minimum-distance fit of the model-implied cumulative CPI-ERPT
>    profile to the DL profile in `results_cpi_erpt_timing.txt`, with the full joint HAC covariance
>    (the §5.20 precedent: a curve fit to point estimates is not a test). Current calibration
>    `phi_pc = 0.76` [95 % CI 0.48–1.00] is an inversion, not an estimate.
> 2. **Decide the belief-VAR question** — regen the companion, or document the enlarged seam.
> 3. **Full `repin_irf.m` + paper/RDP resweep** — ≥17 pin lines plus per-regime sections plus all
>    `s_gap` pins (they move through the live `alpha_s_pi` loop).
> 4. **Re-run `diag_sgap_loop.m`** and give the principal explicit notice that the `alpha_s_pi = 0.01`
>    closure's *evidence base* (loop gain) has moved — in the SAFE direction (gain ÷3.1).
>    **This is notice, not a reopening.**
>
> **Consequence for §4.3 / §5.20:** COMFX's blocker is now *named and priced*. K6 goes silent under
> the fix in all three regimes (`pi_au` Q1 `+0.0588 / +0.0592 / +0.0660`). **This does not revive
> COMFX** — K3 is untested under the fix and `rho_rp_com` remains UNIDENTIFIED — but it converts
> §5.20's "a separate, larger project" (`au_pac.mod:1515`) from a gesture into a scoped work item.

**What must NOT be done this session:** editing `au_pac.mod`'s `pi_c` equation. The variant
`au_pac_b2erpt.mod` exists precisely so the measurement could be made without it.

---

## 7. TASK 6 — decision rule for the adjudicator

Apply in order; the first matching branch governs.

**A. Is the adjudicator being asked to reverse §5.20 and activate COMFX?**
> **NO — REFUSE.** §4 settles it: the data say the impact CPI response to a commodity shock is
> **positive at t = +3.7** and a negative response is **4.6–5.0 σ** off. K6 is a *verified*
> criterion. COMFX stays off. `beta_s_news = 0.1829` stays inert. **Nothing in this pass authorises
> activation, including the fix in §5.**

**B. Is the adjudicator being asked to land the CPI-timing fix this session?**
> **NO — DEFER, per §6.** It fails §5.18 **T3** (new parameter `phi_pc`, new state `pim_pipe`,
> new equation) and is therefore a **specification change requiring principal sign-off**, not a
> wiring fix. Its measured blast radius includes a **−19 % move in the R0 monetary→CPI pin**, a
> **−28 % move in full-MCE**, a quarter-shift in three trough horizons, and a belief-VAR regen
> decision. **Reject any proposal to land it inside a single pass, however good the stability
> numbers look.**

**C. Is the adjudicator deciding whether the *diagnosis* should land as a register item?**
> **YES — LAND IT, as DIAGNOSED/DEFERRED with the §6 scope.** The diagnosis is measured, not
> argued: an exact self-asserting GE decomposition, a harness validated against `b_sr_pm` at
> t = −17, and three-regime gate measurements that reproduce every committed pin at `ERPTLAG=0`.
> **Also land the two retractable-in-nothing sub-findings:** (i) the committed
> `10% eps_pcom: pi_au peak +0.112 @Q1` pin is **~100 % the two `delta_*_pcom` legs**, one of which
> (`delta_energy_pcom`, t = 1.85) is insignificant and estimated on seasonally-contaminated
> Original data — the pin is real but thinly founded; (ii) at COMFX = 0 the model is **2.26 σ too
> SMALL** on that same impact response, so the model errs in *both* directions at impact and the
> pin survives by cancellation.

**D. Is the adjudicator deciding whether to raise `alpha_s_pi` back toward 0.05, on the grounds
that this pass shows the FX–CPI loop gain is smaller than believed?**
> **NO — REFUSE, and treat the question as out of scope.** `alpha_s_pi = 0.01` is CLOSED. This pass
> **lowers** the loop gain (÷3.1) only *conditional on a fix that has not landed*; on the live model
> the gain is exactly what the closure assumed. The only obligation created here is **notice**
> (§6 item 4), not reopening.

**E. Is the adjudicator asked whether "the model's ERPT is too fast" as a general claim?**
> **PARTIALLY — and the split matters.** **Border ERPT: NO, the model is right** (`b_sr_pm = 0.5494`
> vs measured 0.5027 / 0.4815, not rejected). **Consumer ERPT: YES, decisively** (0.0956 vs
> 0.0284 / 0.0011). **Any future work that "fixes ERPT" by touching `b_sr_pm` is aimed at the wrong
> equation and should be rejected on sight.**

---

## 8. Artifacts

| path | what |
|---|---|
| `dynare/b1_cpi_decomp.m` / `.txt` | exact self-asserting GE decomposition + ERPT profile + GE kills (REGIME=0) |
| `data/pac_blocks/estimate_cpi_erpt_timing.m` / `results_cpi_erpt_timing.txt` | ERPT distributed lag (harness-validated on `b_sr_pm`) + commodity-surprise LP onto CPI |
| `dynare/au_pac_b2erpt.mod` | **measurement variant only** — `@#if ERPTLAG` gated, default 0, `ERPTLAG=0` verified bit-identical to `au_pac.mod` |
| `dynare/b2_erptlag_cf.m` / `.txt` | three-regime counterfactual: gates, K6, pins, blast radius |
| `dynare/b3_hybrid_phisweep.m` / `.txt` | `phi_pc` × {HYBRID, full-MCE} eigenvalue sweep |

**Tree state left dirty, as instructed.** `au_pac.mod` carries **another agent's** uncommitted
`eps_u_meas` change (not mine — see §1); I made **no** edit to `au_pac.mod`. `dynare/au_pac/` was
rebuilt at default flags after my `-DCOMFX=1` run so no stale COMFX build is left behind.
No commit, no stash, no branch.
