# C1 — Commodity-currency impact-timing mechanism (register §4.3)

**Date:** 2026-07-26 · **Role:** commodity-currency timing designer (math/structure)
**Model state:** HEAD `8e07247`, `dynare/au_pac.mod`, MATLAB R2026a + Dynare 7.0
**Register item:** §4.3 "Commodity-currency impact-timing gap … reopen only with a concrete timing mechanism (`beta_s_tot` itself is closed)"
**Constraint honoured:** `beta_s_tot = 0.0003` is **not touched** by anything in this document. Neither is `theta_rer_com`, `alpha_s_pi`, `alpha_s_nfa`, `rho_s`, or the belief companion.
**Tree state on exit:** dirty with **four new untracked diagnostic scripts** (`dynare/c1_comfx_timing_diag.m`, `c1_comfx_timing_diag2.m`, `c1_comfx_hybrid_check.m`, `c1_comfx_spillover.m`) plus this report. `data/pac_blocks/estimate_rer_commodity.m` was re-run and reproduced `results_rer_commodity.txt` **byte-identically** (git reports no change) — a free replication check on the 2026-06-02 reduced form at the current data vintage. **`au_pac.mod` was not edited.** No commits, no stash, no branch.

---

## 0. Verdict up front

A concrete mechanism exists, it is cheap, and it is **strictly dominating** at the recommended calibration: it closes the *entire* Q1 elasticity gap (0.0188 → 0.0625 against the reduced-form 0.0624) while *reducing* the model's already-excessive Q8/Q13 appreciation and moving the pinned peak by −0.2%.

> **COMFX** — a commodity **news/risk-premium wedge**: an AR(1) state `rp_com` driven by the *growth rate* `dln_pcom` (not the level `pcom_gap`), entered into `s_gap` in **quasi-differenced** form `−(rp_com − rho_s·rp_com(-1))` so that the wedge is *not* re-accumulated by `rho_s = 0.775`. Two parameters (`beta_s_news`, `rho_rp_com`), one new state, **no new shock**, `@#if COMFX` gated, **default 0 → bit-identical**.

**But first, the register's framing of §4.3 is wrong in one load-bearing respect and must be corrected**, because it changes what a valid mechanism has to do.

---

## 1. Diagnosis

### 1.1 The brief's premise — verified and CORRECTED

The task brief says to "verify from C16" that "impact is muted while the eventual response is closer to right."

**That characterisation is false, and C16 itself says so.** [stated — C16-commodity-currency-decomp.md §4, §8, and the ADVREVIEW-FINAL table; re-verified this session by direct re-run]

| Horizon | model elasticity (pp appreciation / pp `pcom_gap`) | RF comparator | verdict |
|---|---|---|---|
| Q1 | **+0.0188** | +0.0624 | undershoots ~3.3× |
| Q4 | **+0.1378** | +0.0624 | **overshoots 2.2×** |
| Q8 | **+0.4153** | +0.0624 | overshoots 6.7× |
| Q13 | **+0.8551** | +0.0624 | overshoots 13.7× |

[stated — `dynare/c1_comfx_timing_diag.m`, REGIME=0, 10pp `eps_pcom`. The run reproduces `CURRENT_IRF_PINS.txt` exactly: `s_gap` peak −4.211% @Q13, `pi_au` +0.112 %/q @Q1, `yhat_au` +0.246% @Q39. C16's numbers (4.146 @Q13, Q1 0.0188, Q4 0.1385) are from the 2026-07-23 vintage and are now mildly stale; the *qualitative* picture is unchanged.]

So the model does **not** get the eventual response "closer to right". It gets it **badly too big**. The defect is not "missing amplitude at impact"; it is a **phase shift** — the whole commodity→FX response has been displaced from the impact quarter into a 2–4-year build-up.

**Design consequence, and it is the binding one:** any mechanism that adds a *level* term (anything proportional to `pcom_gap`, which is still 12.3pp at Q4, 8.3pp at Q8, 4.9pp at Q13) is re-accumulated by `rho_s = 0.775` and **makes the medium-horizon overshoot worse**. That is the real reason "just raise `beta_s_tot`" is the wrong answer — independent of `beta_s_tot` being a closed item. **The mechanism must be transient by construction.**

### 1.2 Where exactly the impact response is attenuated — exact arithmetic

The `s_gap` equation (REGIME=0 / `PVMODE_iuip == 0` branch, `au_pac.mod:2914`) is

```
s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap - pi_us_gap)
        - beta_s_tot*pcom_gap
        - alpha_s_rlong*( real-long UIP differential, ALL (-1)-dated )
        - alpha_s_nfa*( nfa_gdp(-1) - nfa_bar(-1) )
        + eps_s;
```

Term-by-term at **Q1**, in pp of appreciation (`= −100 × term`); the columns sum to the actual response to machine precision [stated, `c1_comfx_timing_diag.m`]:

| term | Q1 contribution (pp apprec.) | why |
|---|---|---|
| `rho_s*s_gap(-1)` | **0.00000** | no history |
| `−alpha_s_uip*pv_i_uip` | **0.00000** | see below |
| `+alpha_s_pi*(pi_au_gap−pi_us_gap)` | **−0.11163** | **wrong sign at impact** |
| `−beta_s_tot*pcom_gap` | **+0.30000** | `= 100·0.0003·10`, exactly |
| `−alpha_s_rlong*(…)` | **0.00000** | fully `(-1)`-dated |
| `−alpha_s_nfa*(…)` | **0.00000** | fully `(-1)`-dated |
| **total** | **+0.18837** | elasticity 0.01884 |

Three findings fall straight out:

**(a) The only impact-dated commodity→FX channel in the model is `beta_s_tot`, and the term is already contemporaneous.** [stated] The brief's candidate "a t-dated rather than t−1-dated commodity term" is **refuted**: `pcom_gap` enters `s_gap` at date *t*, `pcom_gap_1 = 10.000` for a 10pp shock, and the term delivers exactly `100·0.0003·10 = 0.300pp`. There is no timing-convention bug to fix.

**(b) The UIP present-value channel contributes EXACTLY ZERO on impact, structurally.** [stated] In REGIME=0, `pv_i_uip` (`au_pac.mod:2907`) is the belief-companion VAR-PV literal in which **every** state is `(-1)`-dated; its only date-*t* term is `−0.08·(i_us − ibar_us)`, and `i_us` is unmoved by `eps_pcom` at t=1. So `pv_i_uip(1) = 0.00000` and the UIP leg contributes nothing. This is the mechanical content of "the model's FX cannot respond to commodity news until the monetary-policy lag has run".

**(c) The PPP leg fights the commodity appreciation on impact.** [stated] `alpha_s_pi·(pi_au_gap − pi_us_gap)` is `+`-signed on `s_gap` (up = depreciation). A commodity boom lifts `pi_Q_m` (via `alpha_pQm·dln_pcom`, contemporaneous), hence `piQ`, hence `pi_au_gap = +0.11163 %/q` at Q1 — so the leg *depreciates* the AUD by 0.11163pp, **cancelling 37% of the `beta_s_tot` seed**. Economically this is the PPP leg mis-reading a *terms-of-trade improvement* as a *loss of competitiveness*.

Net: `0.300 − 0.112 = 0.188pp`, elasticity `0.0188`. The gap to the RF is `0.0624 − 0.0188 = 0.0436` pp/pp.

**Within-period GE loop gain = 1.1035.** [stated] Turning `beta_s_tot` off (CF_B0) gives Q1 `−0.1421pp` (depreciation), so `delta_bst(Q1) = +0.3305pp` against a mechanical `0.3000pp`. The extra 10.35% is the same-period loop `s_gap → e_level → pi_Q_m → piQ → pi_au_gap → alpha_s_pi → s_gap`. Any new impact-dated `s_gap` term inherits this multiplier; it is used below for the calibration solve.

### 1.3 What actually carries the medium-horizon response — a new finding that reframes §4.3

Accumulating each flow term through `rho_s` (`s_gap_T = Σ_j rho_s^{T−j}·flow_j`) gives the honest cumulative attribution [stated, `c1_comfx_timing_diag2.m`]:

| cumulative contribution (pp apprec.) | Q1 | Q4 | Q8 | **Q13** | share @Q13 |
|---|---|---|---|---|---|
| UIP-PV (`alpha_s_uip`) | −0.000 | +0.071 | +0.105 | **+0.089** | **2.1%** |
| PPP (`alpha_s_pi`) | −0.112 | −0.011 | +0.157 | **+0.141** | **3.3%** |
| direct `beta_s_tot` | +0.300 | +1.043 | +1.183 | **+0.891** | **21.2%** |
| real-long UIP (`alpha_s_rlong`) | 0.000 | +0.150 | +0.503 | **+0.424** | **10.1%** |
| **NFA / FEER (`alpha_s_nfa`)** | 0.000 | +0.441 | +1.513 | **+2.666** | **63.3%** |
| total | +0.188 | +1.694 | +3.460 | **+4.211** | 100% |

**This table is REGIME=0 (VAR) measured.** [added 2026-07-26, M6 land] Post-M6 (`dynare/au_pac.mod:3081` (`PVMODE_iuip==1` branch of `[name='s_gap']`) wiring fix, `research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md`), the same accumulation exercise run in REGIME=2 (HYBRID) — which now also carries `-beta_s_tot*pcom_gap` — gives direct `beta_s_tot` ≈ **15%** of its own Q13 total and NFA/FEER ≈ **78%**: still more FEER-dominated than REGIME=0, *by design*, because the HYBRID branch deliberately carries no `rho_s` accumulation (see the `s_gap` block comment in `au_pac.mod`), so the direct leg's own cumulative footprint is structurally smaller there. Do not read the 21.2% figure above as a cross-regime constant.

**The `au_pac.mod:1315` claim that "the UIP/monetary-reaction channel carries the transitory commodity appreciation" is refuted.** [stated] The UIP-PV leg carries **2.1%** at Q13. What carries 63.3% is the **NFA/FEER stabiliser**: the commodity boom lifts `tb_gap` (which contains `+ w_x_res·w_x·pcom_gap` directly), `nfa_gdp` integrates the trade balance, and `−alpha_s_nfa·(nfa_gdp(-1) − nfa_bar(-1))` then appreciates the AUD. (C16's `CF_B0` experiment attributed all of this to "endogenous UIP/rate" because it only zeroed `beta_s_tot`; it never isolated the legs.)

**This is the structural statement of the defect:**

> The model's dominant commodity→FX transmission is a **stock-accumulation (FEER/NIIP) channel**, which has *identically zero* impact response and integrates over 3–5 years. The data's dominant channel is a **flow/asset-market channel** — FX markets price terms-of-trade news within the quarter. The model has no flow channel except `beta_s_tot`, which is small by design and half-cancelled by the PPP leg.
>
> The Q1 undershoot and the Q8–Q13 overshoot are therefore **one defect, not two**: the response has been displaced from a fast asset-market channel into a slow stock channel.

### 1.4 The gap is worse — and sign-wrong — in HYBRID and full-MCE

The `PVMODE_iuip == 1` branch (`au_pac.mod:2916`, used by REGIME=1 and REGIME=2) contains **no `beta_s_tot` term at all** and no `rho_s` AR term. [stated, verbatim from the file]

Running the HYBRID IRF confirms the consequence [stated, `c1_comfx_hybrid_check.m`, REGIME=2, Dynare `stoch_simul` IRFs, shock-std units]:

| REGIME=2 | Q1 | Q4 | Q8 | Q13 |
|---|---|---|---|---|
| elasticity | **−0.0134** | +0.0256 | +0.0774 | +0.1594 |

**In HYBRID the AUD *depreciates* on impact after a commodity boom** — only the PPP leg is live at t=1, and it has the wrong sign. Interestingly the HYBRID medium-horizon profile is *much closer* to the RF than REGIME=0's (no `rho_s` accumulation, no NFA blow-out to the same degree), so in the regimes CLAUDE.md designates for IRF/scenario work the defect is **purely and entirely an impact-sign defect**.

*Separate register-worthy finding, not actioned here:* the commodity→FX direct term being present in REGIME=0 and absent in REGIME=1/2 is an undocumented regime asymmetry. Restoring it in the MCE branch would be a *wiring* change, not a change to the closed value 0.0003 — but it is adjacent enough to a closed item that it should go to the principal as its own item rather than be bundled here. The COMFX wedge below fixes the HYBRID sign anyway, and does so with a transient rather than a level term.

**UPDATE 2026-07-26 (M6 landed, adjudicated as a wiring fix).** The claim just above — "the COMFX wedge below fixes the HYBRID sign anyway" — is **true as to sign** (measured `COMFX=1`-only, pre-M6: R2 Q1 = +0.0301) but the implication a reader draws from it, that COMFX makes M6 unnecessary, is **REFUTED**. `COMFX=1` alone left a 2:1 regime inconsistency (+0.0301 in R1/R2 vs +0.0624 in R0 — under-delivering by ~52% in the two IRF/scenario regimes) that reads as a HYBRID-specific under-response, not a fixed sign problem. **M6 and COMFX are complements, not substitutes, addressing two different defects: M6 fixes the regime-CONSISTENCY wiring gap (this section); COMFX addresses the impact-MAGNITUDE gap (§4.3/§5 below).** M6 was landed at `dynare/au_pac.mod:3081` (the `PVMODE_iuip==1` branch of `[name='s_gap']`) (`research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md`): the identical `-beta_s_tot*pcom_gap` term, same closed value 0.0003, was added to the `PVMODE_iuip==1` branch. Post-M6 Q1 elasticities converge across regimes to +0.0188/+0.0184/+0.0195 (was −0.0134 in R1/R2); with `COMFX=1` also on, they converge to +0.0624/+0.0619/+0.0630. Register §4.3's impact-*magnitude* gap (model ~+0.019 vs RF +0.0624 with COMFX off) is **NOT closed by M6** — M6 closes only the cross-regime sign/consistency gap. See `open project issues.md` §1 (M6 entry) and §4.3.

### 1.5 Candidates ruled out by the evidence

| candidate (several from the brief) | verdict | evidence |
|---|---|---|
| t−1-dated commodity term needing to be t-dated | **refuted** | term is already t-dated; delivers exactly `100·beta_s_tot·10` at Q1 [stated] |
| trend/gap split leaking impact into `pcom_bar` | **refuted** | `pcom_bar ≡ 0` for `eps_pcom`; `pcom_gap_1 = 10.000` = the whole shock; C16's CF_D0 ≡ BASE [stated] |
| belief-VAR lag structure delaying the commodity signal | **real but not fixable and not worth fixing** | it is *why* `pv_i_uip(1) = 0` [stated], but the whole UIP-PV leg is only 2.1% of Q13 and its peak per-period flow is 0.031pp. Closing a 0.436pp impact gap through it needs `pv_i_uip ≈ 0.24`, ~15× its entire peak. Also the insulated belief VAR is a **closed item**. |
| predetermined/timing convention putting the response at t+1 | **refuted** | no such convention in the `s_gap` block; all legs are explicitly dated in the source |

---

## 2. Mechanism menu

All are assessed against the binding requirement from §1.1: **add ≈ +0.044 pp/pp at Q1 and ≈ 0 at Q4–Q13.**

| # | mechanism | defensible? | AU data in repo? | precedent | risk | verdict |
|---|---|---|---|---|---|---|
| **M1** | **Commodity *news* wedge in the FX risk premium**: AR(1) state driven by `dln_pcom`, entered quasi-differenced so `rho_s` does not re-accumulate it | **Yes.** A UIP risk-premium wedge is the textbook place for a fast asset-market channel; the quasi-difference is the correct way to add a *level* wedge to an AR(1)-in-levels `s_gap`. Chen–Rogoff commodity-currency: it is *news* that moves commodity currencies at high frequency. | **Yes** — `GRCPAIUSD` (RBA i02 col 4, US$/world, exogenous to AU by construction) + RBA F11 TWI, both already read by `estimate_rer_commodity.m` | FR-BDF/ECB-MC both carry exogenous UIP risk-premium wedges; PEER-A carries a ToT term directly in its RER equation | **Low** — see §5.3: adds one stable, exogenously-forced root; no new feedback loop; no new shock | **PICK** |
| M2 | Raise `beta_s_tot` | — | — | — | — | **FORBIDDEN** (closed) *and* wrong shape: a level term worsens Q4–Q13 |
| M3 | Reduce / re-sign `alpha_s_pi` so the PPP leg stops depreciating on a ToT improvement | Partly — arguably the PPP leg *should* not fire on a relative-price improvement. But it is a *general* PPP leg, not a commodity-conditional one. | n/a (calibrated) | — | **High** — 0.05→0.01 was an explicit *damping* recalibration (`au_pac.mod:1311`, `diag_sgap_loop.m` sweep); moving it re-opens the FX–CPI loop-gain question | **Reject as primary.** Buys only +0.0112 of the needed +0.0436 (26%) and spends stability headroom to get it. Note as a possible *secondary* refinement only. |
| M4 | Mining-equity / valuation channel (commodity → mining market cap → capital inflow → AUD) | Theoretically clean; this is arguably the *literal* micro-foundation of M1 | **No** — [assumed-absent] no equity/market-cap series in `data/` or `DATA_DICTIONARY.md`; nothing to identify it on | — | Medium | **Reject on data.** It is M1 with an unobservable intermediate step. M1 is its reduced form. |
| M5 | Contemporaneous rate-differential (drop the belief lag) in `pv_i_uip` | No — requires re-dating the insulated belief VAR | — | — | Very high | **Reject.** Closed item, and §1.5 shows it cannot deliver the magnitude anyway. |
| M6 | Add the `beta_s_tot` term to the `PVMODE_iuip == 1` branch (fix the HYBRID sign) | Yes as a *wiring* fix | — | — | Medium (adjacent to a closed item) | **LANDED 2026-07-26** (`dynare/au_pac.mod:3081`, `PVMODE_iuip==1` branch of `[name='s_gap']`, adjudicated WIRING not re-litigation, `research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md`). Q1 elasticity R1/R2 −0.0134 → +0.0184/+0.0195, converging on R0's +0.0188; REGIME=0 bit-identical (max\|delta\|=0.000e+00); all three BK gates unchanged to 9dp. Closes the regime-CONSISTENCY gap only — the impact-MAGNITUDE gap (§4.3) is unaffected and stays open. |
| M7 | Re-calibrate `alpha_s_nfa` / the FEER loop to cure the Q8–Q13 *overshoot* | Yes — §1.3 shows the FEER leg is 63.3% of Q13 | Yes in principle | — | Medium | **Out of scope for §4.3** (that item is about *impact*), but this is now the obvious companion item and should be logged: the overshoot has a named owner for the first time. |

### 2.1 Why the quasi-difference, and not just `− beta·dln_pcom/100`

A plain contemporaneous growth term is the obvious simple version. It was tested. It is materially worse [stated, `c1_comfx_timing_diag2.m`]:

| variant (REGIME=0, `beta = 0.0396`) | Q1 | Q2 | Q4 | Q8 | Q13 | peak |
|---|---|---|---|---|---|---|
| BASE | 0.0188 | 0.0453 | 0.1378 | 0.4153 | 0.8551 | 4.2112 @Q13 |
| **naive** `− beta·dln_pcom/100` | 0.0625 | 0.0912 | **0.1751** | **0.4265** | 0.8552 | **4.2118** |
| **quasi-differenced**, `rho_rp = 0.35` | 0.0625 | 0.0767 | **0.1466** | **0.4109** | 0.8532 | **4.2021** |

Both hit the Q1 target (the impact contribution is `beta·dln_pcom_1` either way, so `beta` is identified by impact alone, independent of `rho_rp`). But the naive version is re-accumulated by `rho_s = 0.775`, so it pushes Q4 up 27% and Q8 up 2.7% — worsening the overshoot. The quasi-difference makes the wedge's contribution to `s_gap` **exactly `−rp_com_t`**, decaying at `rho_rp` and immune to `rho_s`; it *reduces* Q8/Q13/peak slightly (the appreciation arrives earlier, so the FEER/NIIP integral has less to build on). **The quasi-difference is what makes the mechanism strictly dominating rather than a trade-off.**

Algebra: with `x_t = rho_s·x_{t−1} − (rp_t − rho_s·rp_{t−1})` we get `x_t = −rp_t` identically. Equivalently, and this is the honest economic reading to put in the `.mod` comment: *the RER's own adjustment persistence applies to the RER net of the risk-premium wedge, not to the wedge itself.*

---

## 3. The specification — COMFX

### 3.1 Equations

New state (fraction class, SS = 0):

```
rp_com = rho_rp_com * rp_com(-1) + beta_s_news * (dln_pcom / 100);
```

`s_gap`, REGIME=0 / `PVMODE_iuip == 0` branch — append:

```
        - ( rp_com - rho_s * rp_com(-1) )
```

`s_gap`, `PVMODE_iuip == 1` branch (REGIME=1 / 2) — append:

```
        - rp_com
```

(That branch has no `rho_s·s_gap(-1)` term, i.e. `rho_s ≡ 0` there, so the quasi-difference degenerates correctly. Writing `− rp_com` rather than `− (rp_com − rho_s·rp_com(-1))` in that branch is the *correct* algebra, not a shortcut.)

**Sign:** commodity price rises → `dln_pcom > 0` → `rp_com > 0` → `s_gap` falls → **AUD appreciates** (model convention: `s` up = depreciation). Same sign as the existing `− beta_s_tot·pcom_gap`. ✔

### 3.2 Units — explicit bridge

- `dln_pcom` is **percent class** (%/q).
- `s_gap` and `rp_com` are **fraction class** (0.01 = 1pp).
- Bridge: the **`/100` on `dln_pcom`** inside the `rp_com` equation. It is visible in the equation, not folded into the coefficient, per the two-class doctrine.
- Consequence, and it is a useful property: with the `/100` written explicitly, **`beta_s_news` *is* the impact pp/pp elasticity contribution** (before the 1.1035 GE loop). `beta_s_news = 0.04` means "4bp of AUD appreciation per 1pp of quarterly commodity-price growth". Directly comparable to the reduced-form growth regression. No hidden 100×.
- `rho_rp_com` is dimensionless.

### 3.3 Parameters

| parameter | proposed | class | status |
|---|---|---|---|
| `beta_s_news` | **0** default; **0.0395** the activation value | fraction per %/q | **calibrated-with-disclosure** as a residual moment-match (§4.2); estimable in principle via §4.1 |
| `rho_rp_com` | **0.35** | dimensionless | estimable from the LP decay profile (§4.1); 0.35 is also the value that minimises the Q4 cost |

**Calibration solve for `beta_s_news`** [stated]: the impact contribution to the elasticity is `beta_s_news × 1.1035` (the measured within-period GE multiplier, §1.2). Verified numerically: `beta_s_news = 0.0396 → Q1 elasticity 0.0625`. Solving `0.0188 + 1.1035·beta = 0.0624` gives

> **`beta_s_news = 0.0395`**

`rho_rp_com` does **not** affect Q1 at all (confirmed: 0.35/0.50/0.65 all give Q1 = 0.0625), only the Q2–Q8 decay. Clean separation of identification.

### 3.4 Gating flag

**`COMFX`**, following the `BEVERIDGE` template exactly:

```
// COMFX: fast commodity-NEWS channel into the FX risk premium. Register 4.3 (impact-timing gap).
//   0 = OFF (DEFAULT) -> BIT-IDENTICAL to production: no new var, no new params, no new equation,
//       no change to s_gap, in ANY regime.
//   1 = ON  -> adds the rp_com wedge (see the s_gap block). Activation is a LIVE IRF-MOVING change:
//       requires the full three-regime BK battery + repin_irf + derive_*_pins + C18 + RDP re-pin.
//   Verify: DYN_FLAGS="-DCOMFX=1" matlab -sd dynare -batch "check_bk"  (and the REGIME=0/1 twins).
@#ifndef COMFX
@#define COMFX = 0
@#endif
```

Default-**off via `@#if`**, not via a zero parameter. This is a deliberate departure from the A1/`theta_cost` pattern: A1 reused an existing variable, so a zero coefficient sufficed. COMFX introduces a *new state*, so a zero-parameter default would still change the model's dimension and append a root to the spectrum. `@#if` excises the block entirely and guarantees literal bit-identity of the preprocessed model.

### 3.5 Exact `.mod` edit sites (line numbers at HEAD `8e07247`)

| # | site | edit |
|---|---|---|
| 1 | after the `BEVERIDGE` `@#ifndef` block, **~line 37** | insert the `COMFX` comment + `@#ifndef/@#define/@#endif` block from §3.4 |
| 2 | `var` block, after `s_bar` at **line 285** | `@#if COMFX == 1` / `	rp_com   // commodity-news FX risk-premium wedge (fraction class, SS=0)` / `@#endif` |
| 3 | calibration section, after `alpha_s_nfa = 0.002;` at **line 1330** | `@#if COMFX == 1` / `parameters beta_s_news rho_rp_com;` / the two assignments + the full disclosure comment / `@#endif` — mirrors the `@#if BEVERIDGE >= 1 parameters xi_match kappa_theta;` pattern at line 1191 |
| 4 | model block, immediately **before** `[blockname='',name='s_gap']` at **line 2912** | `@#if COMFX == 1` / `	[blockname='',name='rp_com']` / the `rp_com` equation / `@#endif` |
| 5 | `s_gap` REGIME=0 branch, **line 2914** | append `- ( rp_com - rho_s * rp_com(-1) )` inside `@#if COMFX == 1` … `@#endif` — note Dynare's preprocessor operates line-wise, so **split the equation across lines** so the gated term sits on its own line before the `;` |
| 6 | `s_gap` MCE branch, **line 2916** | same, with `- rp_com` |
| 7 | `steady_state_model`, after `s_bar = 0;` at **line 3673** | `@#if COMFX == 1` / `    rp_com = 0;` / `@#endif` |
| 8 | *(optional)* `stoch_simul` var list, **line 4358** | do **not** add `rp_com`. Keeping it out means the IRF output object list is unchanged in both gate states, so `repin_irf` and the C18 fan need no structural edit. |

**No `shocks;` block edit** — the wedge is driven by `dln_pcom`, not by a new innovation. This is a real advantage over the `BEVERIDGE`/`eps_v` precedent: no `use_shock_groups=ops` update, no `shock_decomposition` change, no `varobs`/smoother change.

### 3.6 Belief-companion / Tier-3 seam

- `rp_com` is **not** a belief-companion state and appears in **no** `h_pac_*` vector. Per the `:2029` doctrine and the A1 precedent ("belief reads `piQ_hat` + gaps ⇒ no h_pac regen while calibrated"), **no h_pac regeneration is required**. [inferred from the stated doctrine + the fact that no companion equation references `rp_com`]
- `rho_s` and `rho_s_belief` are both untouched, so `check_belief_sync` is unaffected. [stated]
- **Honest seam to disclose on activation:** the belief companion (`b_s_gap = rho_s_belief·b_s_gap(-1) + eps_s`) does not internalise the wedge, so PAC agents' FX forecasts ignore the commodity-news component. This is exactly the insulated-belief-VAR approximation, which is a **closed** item. Disclose it; do not re-litigate it.

---

## 4. Estimation

### 4.1 Primary estimator — local projection of the RER gap on the commodity growth **surprise**

Everything below is buildable from data already in the repo; write it as `data/pac_blocks/estimate_comfx_news.m`.

**Data** (identical sourcing to `estimate_rer_commodity.m`, which already parses all of it):
- `pcom`: `get_series('GRCPAIUSD')` — RBA i02 col 4, **US$/world** commodity index, quarterly average. Using the US$ (not A$) index is the identification argument: it is exogenous to the AUD by construction. Do not substitute `GRCPAIAD`.
- `TWI`: RBA F11 — `rba_f11_pre2009.xls` col 15 spliced with `rba_f11_exchange.xls` col 3, monthly → quarterly average. `TWI` up = appreciation.
- Aligned sample **1982Q3–2026Q2, n = 176** (175 after differencing). [stated — re-run this session]

**Construction:**
```
dln_pcom_t = 100 * Δ ln pcom_t                              % pp, percent class
s_proxy_t  = 100 * ( ln TWI_t − HP_trend(ln TWI)_t )        % pp, UP = APPRECIATION
u_t        = dln_pcom_t − rho_hat * dln_pcom_{t−1}          % the SURPRISE
```
`rho_hat` from an AR(1) of `dln_pcom` on the same sample. **Report both** `rho_hat` and the model's `rho_pcom = 0.3839`, and run the LP with each; if they differ materially, the model's commodity persistence is a separate issue and should be flagged, not silently absorbed.

**Local projection**, `h = 0 … 12`:
```
s_proxy_{t+h} = a_h + b_h * u_t + Σ_{l=1,2} c_{h,l} * u_{t−l} + d_h * s_proxy_{t−1} + ε_{t+h}
```
- `b_0` is the load-bearing coefficient: the **impact** appreciation per 1pp commodity surprise.
- `d_h` (lagged RER gap) is required — without it `b_h` for `h ≥ 1` conflates the impulse with the gap's own persistence.
- **No rate-differential control in the baseline**, and this is defensible rather than lazy: §1.2 establishes that the model's UIP channel contributes *exactly zero* at `h = 0`, so there is nothing to partial out of `b_0`. A `(i_au − i_us)_{t−1}` control matters only for `h ≥ 1` (i.e. for `rho_rp_com`). **[assumed-absent]** the repo has no AU cash-rate and no US policy-rate series (`data/abs_rba/` holds F11 and F2 capital-market yields only; `data/fred_*.csv` holds no US rate). Running the controlled version therefore needs a **new FRED `FEDFUNDS` pull** — allowed by the sourcing doctrine (foreign → FRED) but carrying the documented network-block risk. Spec it as a robustness leg, not a blocker.

**Inference — HAC is mandatory.** The existing `estimate_rer_commodity.m` reports classical `t` on a regression with **DW = 0.49** [stated], so its `t = 3.10` is overstated. There is no shared HAC helper in the repo (`data/pac_helpers/ols_with_se.m` is classical only); write it inline:
```
Newey–West, bandwidth L_h = h + 4     % standard for overlapping-horizon LP
Ω = Γ_0 + Σ_{j=1..L} (1 − j/(L+1)) (Γ_j + Γ_j')
V = (X'X)^{-1} X'ΩX (X'X)^{-1}
```
Report `b_h`, HAC se, HAC t, and N for every h.

**Sub-samples (all three, reported):** full; **1993Q2+** (inflation-targeting — this is the window on which `theta_cost` flipped from "near-significant" to `t = 0.24`, so it is the *decisive* one here too); ex-COVID (drop 2020Q1–2020Q4).

**Expected sign and magnitude** — anchored on the three in-repo reduced forms re-run this session [stated, `data/pac_blocks/results_rer_commodity.txt`, n = 176]:

| in-repo reduced form | estimate |
|---|---|
| `dln_twi ~ dln_pcom` (growth on growth) | **+0.1656** (t = 3.19, R² = 0.056) |
| `HP-gap(ln twi) ~ HP-gap(ln pcom)` | +0.2212 (t = 5.88, R² = 0.166) |
| `s_gap_proxy ~ pcom_gap` (the §4.3 comparator) | +0.0624 (t = 3.10, R² = 0.053, **DW = 0.49**) |
| `ln twi ~ ln pcom` LEVELS | +0.1072 (t = 6.74) — this *is* `theta_rer_com = 0.107` ✔ |

Expect **`b_0 ∈ [0.05, 0.25]`, positive**, most likely near the growth regression's 0.166. Expect the `b_h` profile to decay with an implied AR root in **[0.2, 0.6]**.

**Note the tension, and do not paper over it:** the growth regression says the contemporaneous FX response to commodity news is **0.166**, while the gap regression that defines the register's target says **0.062**. These are point-inconsistent because neither is an impulse response — the gap regression on a persistent regressor with DW = 0.49 mixes horizons. The honest statement is that **the data bracket the impact elasticity in `[0.062, 0.166]` and the model's 0.0188 is below both**. The LP is specified precisely to resolve this properly.

### 4.2 What is estimated vs what is calibrated — required disclosure

`b_0` is the **total** impact response in the data. The model already delivers `0.0188` of it. So `beta_s_news` must be the **residual**, not `b_0`:

```
beta_s_news = ( b_0^LP − 0.0188 ) / 1.1035
```

This is a **moment-match, not a free estimate**, and must be labelled as such. Proposed disclosure wording for the `.mod` comment and the RDP:

> `beta_s_news` is **calibrated by moment-matching, not estimated freely**. The commodity-news elasticity of the AUD is estimated in the data (`estimate_comfx_news.m`, local projection on the AU-exogenous US$ commodity surprise, HAC), but the model already generates part of the impact response through `beta_s_tot` net of the PPP leg (+0.0188 pp/pp at Q1). `beta_s_news` is set to the *residual* required for the model's total Q1 elasticity to reproduce the reduced-form target of +0.0624, after dividing by the measured within-period GE loop gain of 1.1035: `beta_s_news = (0.0624 − 0.0188)/1.1035 = 0.0395`. `rho_rp_com` is separately identified by the *shape* of the estimated impulse profile and is not free. At the conservative target of 0.0624 the calibration sits at the **lower** bound of the in-repo evidence; the growth-on-growth regression implies up to 0.166, so this is a deliberately cautious activation.

**Rigorous alternative (specify, and prefer it if the LP is clean):** minimum-distance/indirect inference. Choose `(beta_s_news, rho_rp_com)` to minimise `Σ_{h=0..6} w_h · ( b_h^LP − elast_h^model(beta, rho) )²`, where `elast_h^model` is produced by the exact superposition machinery already written in `c1_comfx_timing_diag2.m` (§7). This estimates both parameters jointly against the whole profile rather than one moment, and requires no new model machinery.

---

## 5. Predicted effect of activation

All numbers below are **exact model output**, not estimates. They were obtained without editing `au_pac.mod`, by exploiting the fact that **`eps_s` enters `s_gap` additively with coefficient +1**, so adding a forcing sequence `f_t` to `s_gap` is *identical* to feeding `eps_s = f_t` each period: `Y^active = Y^base + Σ_j T^{t−j} R e_s f_j`. This is exact for the linear REGIME=0 system because the commodity block (`dln_pcom ← yhat_us, cn_gap, eps_pcom`) is **fully exogenous to the AU block**, so the wedge cannot feed back into its own driver. [stated, `c1_comfx_timing_diag2.m`]

### 5.1 Commodity IRF, REGIME=0, 10pp `eps_pcom`, at `beta_s_news = 0.0395`, `rho_rp_com = 0.35`

| | Q1 | Q2 | Q4 | Q8 | Q13 | peak |
|---|---|---|---|---|---|---|
| **elasticity BASE** | 0.0188 | 0.0453 | 0.1378 | 0.4153 | 0.8551 | — |
| **elasticity ACTIVE** | **0.0625** | 0.0767 | 0.1466 | **0.4109** | **0.8532** | — |
| RF comparator | 0.0624 | — | 0.0624 | 0.0624 | 0.0624 | — |
| `s_gap` apprec. BASE (pp) | 0.188 | 0.581 | 1.694 | 3.460 | 4.211 | **−4.2112 @Q13** |
| `s_gap` apprec. ACTIVE (pp) | **0.625** | 0.985 | 1.803 | 3.424 | 4.202 | **−4.2021 @Q13** |
| `pi_au` BASE (%/q) | **+0.1116** | 0.0394 | −0.0454 | −0.0560 | −0.0243 | +0.112 @Q1 |
| `pi_au` ACTIVE (%/q) | **+0.0714** | 0.0308 | −0.0306 | −0.0543 | −0.0246 | **+0.071 @Q1** |
| `yhat_au` peak (%) | +0.2461 @Q39 | | | | | +0.2473 @Q39 |

**Direction and magnitude:**
- **`s_gap`**: impact appreciation **3.3× larger** (0.188 → 0.625pp); the gap to the RF closes **completely** at Q1. Medium/long horizons move **down** slightly (Q8 −0.9%, Q13 −0.2%, peak −0.009pp), i.e. the pre-existing overshoot is marginally *improved*. Peak quarter unchanged (Q13).
- **`pi_au`**: the largest pin consequence — the impact CPI impulse falls **36%** (+0.112 → +0.071 %/q). This is the **right direction and is corroborating evidence, not a cost**: it is the AU "exchange rate as terms-of-trade shock absorber" stylised fact. The faster AUD appreciation offsets more of the AUD-denominated commodity/energy price rise on impact. The peak remains positive and remains at Q1.
- **`yhat_au`**: essentially inert — peak +0.2461% → +0.2473% @Q39 (+0.5%), and the max absolute path change anywhere is 0.0003%. The mechanism is a price/FX channel, not a demand channel.

### 5.2 Everything else

| shock | `max|dln_pcom|` | `s_gap` peak BASE → ACTIVE | `pi_au` peak BASE → ACTIVE |
|---|---|---|---|
| `eps_pcom` (10pp) | 1.0e+01 | 4.2112 @Q13 → 4.2021 @Q13 | +0.1116 → +0.0715 |
| `eps_q_us` (1pp) | 3.4e−01 | 0.5512 @Q18 → **0.5503** @Q18 | −0.0073 → −0.0071 |
| `eps_cn` (1pp) | 1.0e+00 | 0.6612 @Q15 → 0.6596 @Q15 | +0.0112 → **−0.0084** |
| `eps_i` (100bp) | **1.0e−15** | 0.6741 @Q6 → **0.6741** (identical) | −0.0640 → −0.0640 |
| `eps_g` | **4.2e−14** | identical | identical |
| `eps_pQ_nm` | **1.7e−15** | identical | identical |
| `eps_tot_perm` (10pp) | **2.7e−14** | — | — |

[stated, `c1_comfx_spillover.m`]

Three consequences:
1. **The wedge is exactly inert for every domestic shock** (machine precision). Monetary, fiscal and cost-push IRFs are untouched even with COMFX on. Very contained blast radius.
2. **Exactly inert for `eps_tot_perm`.** `dln_pcom` is not driven by the permanent shock (`pcom_bar` is), so the wedge cannot touch the permanent Dutch-disease appreciation. **C16's de-double-counting result is preserved by construction** — the wedge is orthogonal to `theta_rer_com`.
3. Only two pinned lines outside the commodity block move at all, both trivially: `1pp eps_q_us: s_gap peak −0.551% @Q18` → −0.550%, and `pi_au peak −0.0073` → −0.0071. `eps_cn` is not pinned; note that its `pi_au` peak flips sign (+0.011 → −0.008), which is again the shock-absorber logic.

### 5.3 Stability judgement — the HYBRID band has ~0.0004 of headroom; is it at risk?

**No, and the argument is structural rather than empirical.** [inferred from block structure; **must be confirmed by running the gates**]

`rp_com` is driven **only** by `dln_pcom`, which in turn is driven only by `yhat_us`, `cn_gap` and `eps_pcom` — all exogenous to the AU block. Nothing in the model feeds back into `rp_com`. The augmented transition matrix is therefore **block-triangular** with `rp_com` in the driven-but-not-driving block, so

> spectrum(augmented) = spectrum(current) ∪ { `rho_rp_com` }

With `rho_rp_com = 0.35`: 0.35 < 1.000000 (VAR gate), < 1.087599 (HYBRID), < 2.216785 (full-MCE). **All three committed max-modulus gate values should be unchanged to machine precision with COMFX=1**, and are *literally* unchanged with COMFX=0 (the block is preprocessed away).

The one thing that could falsify this: if the added `s_gap` term created a new loop. It does not — `− (rp_com − rho_s·rp_com(-1))` is pure forcing, `rp_com` reads nothing endogenous. Contrast with M3 (`alpha_s_pi`), which sits *inside* the FX–CPI loop and genuinely does spend stability headroom. **This is the main reason M1 was picked over M3.**

**Required verification regardless** (register §3 battery, run with `-DCOMFX=1` *and* re-run at default to confirm bit-identity):
```
DYN_FLAGS="-DCOMFX=1"                matlab -sd dynare -batch "check_bk_var"     # expect 1.000000
DYN_FLAGS="-DCOMFX=1"                matlab -sd dynare -batch "check_bk"         # expect <= 1.088043
DYN_FLAGS="-DREGIME=1 -DCOMFX=1"     matlab -sd dynare -batch "check_bk"         # expect <= 2.221267
```

### 5.4 KILL CRITERIA

Distinguish **ABANDON** (delete the block; a channel that cannot be safely activated is dead weight and a staleness trap) from **DORMANT** (keep the block, keep `beta_s_news = 0`, disclose — the `theta_cost` precedent).

| # | trigger | outcome |
|---|---|---|
| **K1** | Any of the three BK gates with `-DCOMFX=1` exceeds its committed value (VAR > 1.000001, HYBRID > 1.088043, full-MCE > 2.221267) | **ABANDON.** The block-triangularity argument (§5.3) would be wrong, which means the specification is not what it claims to be. |
| **K2** | `-DCOMFX=0` is not **bit-identical** to HEAD on all three gates *and* on `repin_irf` output | **ABANDON immediately** — a gating bug, not a calibration question. |
| **K3** | At the calibrated `beta_s_news`, the activated **Q4** elasticity exceeds **0.17** (i.e. > +25% on the base 0.1378) | **ABANDON.** The impact fix would be bought by materially worsening the medium-horizon overshoot, which §1.1 forbids. *Predicted 0.1466 — about 0.023 of headroom.* |
| **K4** | LP `b_0` has HAC \|t\| < 1.96, **or** the point estimate falls below **0.030** on the **1993Q2+** sub-sample | **DORMANT.** The fast channel is not in the inflation-targeting-era data. Set `beta_s_news = 0`, label it `ESTIMATED-DORMANT` exactly as `theta_cost` is, and close §4.3 with that verdict. |
| **K5** | The LP decay implies `rho_rp_com > 0.85` | **ABANDON the news framing.** A persistent response is a *level* channel — i.e. it is `beta_s_tot` in disguise, and `beta_s_tot` is closed. §4.3 would then have to close as "not addressable without reopening a closed item". |
| **K6** | At the calibrated value the commodity `pi_au` Q1 pin turns **negative** | **Re-calibrate down or abandon.** *Predicted +0.112 → +0.071, comfortably positive; this only binds at `beta_s_news ≳ 0.11`.* |

**Do-not-wire threshold:** if the best available `beta_s_news` closes less than half the impact gap (i.e. activated Q1 elasticity < 0.040), the mechanism is not worth the maintenance burden — take K4 (dormant) or drop it. At 0.0395 it closes **100%**, so this does not bind.

---

## 6. Step-by-step implementation recipe

**Prerequisite:** clean tree (Tier-3 git-mutates and restores). Human commits; the implementer leaves the tree dirty.

**Phase A — estimate first, wire second.** (Deliberate ordering: K4/K5 can kill the design before any `.mod` is touched.)
1. Write `data/pac_blocks/estimate_comfx_news.m` per §4.1. Reuse the data-loading block of `estimate_rer_commodity.m` verbatim (`get_series('GRCPAIUSD')`, F11 splice, `qavg`, `hp_trend`). Add the inline Newey–West per §4.1.
2. Run it. Write `data/pac_blocks/results_comfx_news.txt` with `b_h`, HAC se/t, N, for `h = 0..12`, on all three sub-samples, and both `rho_hat` variants.
3. **Evaluate K4 and K5 now.** If either fires, stop and record the verdict against §4.3. Do not wire.
4. Set `rho_rp_com` from the profile (or from the §4.2 minimum-distance fit). Compute `beta_s_news = (b_0 − 0.0188)/1.1035`. Sanity-check it against the menu in §5 and against the 0.0395 conservative anchor.

**Phase B — wire, gated OFF.**
5. Apply edits 1–7 of §3.5 to `au_pac.mod`. **Skip edit 8.** Every hunk must be inside `@#if COMFX == 1`.
6. Write the full `.mod` comment block at edit site 3: the §1.1 framing (phase shift, not amplitude), the §1.3 attribution (NFA 63.3% / UIP-PV 2.1% — this corrects the existing `:1315` comment, which should also be softened), the quasi-difference rationale from §2.1, the unit bridge from §3.2, and the §4.2 disclosure wording verbatim.
7. **Bit-identity gate (K2).** With no flag set:
   ```
   matlab -sd dynare -batch "check_bk_var"                       # expect 1.000000 exactly
   matlab -sd dynare -batch "check_bk"                           # expect 1.087599
   DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"    # expect 2.216785
   matlab -sd dynare -batch "check_gn_residuals"                 # expect 1.11e-16
   matlab -sd dynare -batch "repin_irf"                          # then diff CURRENT_IRF_PINS.txt -> must be EMPTY
   matlab -sd dynare -batch "derive_nominal_pins"                # self-asserting
   matlab -sd dynare -batch "derive_supply_pins"                 # self-asserting
   bash dynare/aux/check_tier3_sync.sh                           # 4 legs
   ```
   Any diff at default ⇒ **K2 ⇒ stop**.
8. **Activation stability gate (K1).** Run the three `-DCOMFX=1` commands in §5.3. Compare to the committed values.
9. **STOP HERE if the deliverable is "gated, default-off, production bit-identical".** That is the recommended terminal state for this session. Report; let the principal decide on activation.

**Phase C — only if the principal authorises activation (`COMFX = 1` as default).** This is a live IRF-moving change and carries the full re-pin cascade:
10. Re-run the §4.1 estimator's decision (K3, K6) against the actual activated IRF, not the superposition prediction.
11. `repin_irf` → `derive_nominal_pins` → `derive_supply_pins` → `irf_uncertainty_bands` (C18 fan) → `C21_fragility_register_run.m` → `check_tier3_sync.sh`.
12. RDP / artifacts re-pin batch (`make_paper_tables`, `make_paper_charts`, `make_rdp_*`). The changed pins are: `10% eps_pcom: s_gap peak`, `10% eps_pcom: pi_au peak`, `1pp eps_q_us: s_gap peak`, `1pp eps_q_us: pi_au peak`.
13. Register: close §4.3 with the verdict; open the two new items flagged in §1.4 (M6, the MCE-branch asymmetry) and §2 (M7, the FEER-driven medium-horizon overshoot).

---

## 7. Artifacts and reproduction

New, untracked, in the working tree:

| file | what it does |
|---|---|
| `/Users/davidstephan/Documents/AUSPAC/dynare/c1_comfx_timing_diag.m` | REGIME=0 baseline IRF; **exact term-by-term decomposition of the `s_gap` equation**; CF_B0 replication; the full `(beta_s_news, rho_rp_com)` activation menu via `eps_s` superposition |
| `/Users/davidstephan/Documents/AUSPAC/dynare/c1_comfx_timing_diag2.m` | `rho_s`-accumulated **cumulative** channel attribution (§1.3); naive-vs-quasi-differenced comparison; `eps_tot_perm` orthogonality; full BASE-vs-ACTIVE paths |
| `/Users/davidstephan/Documents/AUSPAC/dynare/c1_comfx_hybrid_check.m` | REGIME=2 (and REGIME=1 via `C1REG`) Dynare-native commodity IRF — the wrong-sign impact finding (§1.4) |
| `/Users/davidstephan/Documents/AUSPAC/dynare/c1_comfx_spillover.m` | which other shocks the wedge touches (§5.2) |
| `/Users/davidstephan/Documents/AUSPAC/research/sessions_archive/session_2026-07-26/C1_commodity_timing_mechanism.md` | this report |

`data/pac_blocks/results_rer_commodity.txt` was re-run and came back **byte-identical** (no git change) — the 2026-06-02 reduced form replicates exactly at the current data vintage.

*(Other dirty paths in the tree — `dynare/w1_kappa_sweep_*.m`, `data/pac_blocks/results_wage_phillips_constrained_precovid.txt` — are not mine and were present or produced by a concurrent agent.)*

Reproduce:
```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c1_comfx_timing_diag"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c1_comfx_timing_diag2"
C1REG=2 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c1_comfx_hybrid_check"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c1_comfx_spillover"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_rer_commodity.m')"
```

**Validation of the method:** `c1_comfx_timing_diag.m` reproduces three committed pins exactly (`s_gap` −4.211% @Q13, `pi_au` +0.112 %/q @Q1, `yhat_au` +0.246% @Q39), and the `s_gap` term decomposition sums to the actual path at every horizon checked. The superposition prediction is *exact*, not approximate, for the REGIME=0 linear system.

**Not done, deliberately:** `au_pac.mod` was not edited; no gate was run with `-DCOMFX=1` (there is nothing to run it against yet); the §4.1 LP estimator was specified but not written. Phase A must precede Phase B.
