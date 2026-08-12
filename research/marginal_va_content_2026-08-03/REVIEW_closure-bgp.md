<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# REVIEW — MARGINAL_SPEC.md, lens: **closure / BGP** (adversarial)

**Reviewer role:** adversarial math reviewer. Every derivation below was worked from
`dynare/au_pac.mod` at the stamp above and from the compiled object via
`dynare/aux/model_facts.py` (`--check` = FRESH, 411 endo / 93 exo / 642 param). No MATLAB or
Dynare was run. No file in `dynare/` was edited.

**VERDICT: REVISE** (designer said ADOPT-WITH-CONDITIONS).

I attacked the closure/BGP core on six fronts and **failed to break it on five**. The algebra
of the cyclical-excess add-on is correct: BGP is preserved, the permanent-uniform-shift
protection is genuinely inherited, the potential reference variable is *exactly* right at
order 1 (not merely "close"), the unit classes are consistent with no bridge, and the
division-satellite telescoping survives. That is a real result and I state it separately in
§7.

But the design fails on the sixth front, and the failure is not a closure failure — it is an
**absorption-accounting failure that the closure lens exposes**. The spec's central
no-double-count certificate (K3, §2.2, "never-double-counting at any horizon") is **false as
stated**, because `yhat_dw_gap` (au_pac.mod:2408) already routes demand into dwelling-services
VA at `beta_dw_c = 0.0530`, and the design's own §1.5/§2.1 premise — that dwellings is a
supply-only sector that "cannot expand at the margin" — is contradicted by a comment in the
model itself (au_pac.mod:3484: *"dwellings DOES carry a lagged `beta_dw_c` demand feed, so
'demand-blind' is true of mining and ag, not of dwellings"*). Three further blocking defects
follow from the same oversight (the loop-gain census, the Check H semantic, the gate
thresholds). All are fixable without abandoning the design; the corrected uplift is 1.1462–
1.1577 rather than 1.1820, i.e. the idea survives at ~85–90% of its claimed strength.

---

## 1. What I re-derived from scratch (the three tasked questions)

### 1.1 The governing recursion (derived, not quoted)

From au_pac.mod:3522 / :3524 / :3534, with `kappa_mqc = 0` compiled [stated, model_facts]:

```
dln_Q_nm_dem_t = F_t − θ·yhat_{t−1} + w_qn_nm·g_qnm        F_t ≡ Σ_j (de-drifted demand legs)
ln_Q_nm_dem_t  = ln_Q_nm_dem_{t−1} + dln_Q_nm_dem_t
yhat_t         = ln_Q_nm_dem_t − w_qn_nm·ln_QN_nm_t + w_qn_nm·eps_q_t
```

Differencing the third line and substituting the first two gives the object that governs
every claim in the spec:

```
  (★)   yhat_t = (1−θ)·yhat_{t−1} + F_t − w_qn_nm·( ΔlnQN_nm,t − g_qnm )
```

This is the correct reduced form and the spec never writes it down. Three consequences fall
straight out:

* **BGP.** At SS, `F = 0` (every leg is `(dln_j − g_j)` and `SS(dln_j) = g_j` — verified
  individually: `dln_c = g_c` at :3934, `dln_y_star_nm = g_qnm` at :4093,
  `dln_y_star_nmk = g_y` at :4094) and `ΔlnQN_nm = g_qnm`, so `yhat = 0` for **any** `m_j`.
  The drift is carried solely by the `+w_qn_nm·g_qnm` offset, which contains no `m_j`.
  ⇒ **Spec claim (a) CONFIRMED.** BGP survives any `m_j` and any `m_j_marg`.
* **Production configuration (θ = 0.05 > 0).** (★) is a stable AR(1) in `yhat` forced by
  stationary growth deviations. Every permanent wedge drains to zero. Confirmed empirically:
  all six BASE rows of `dynare/gates/check_trend_consistency_report.txt` are
  `SETTLED-ZERO` at O(1e-4) except `eps_tot_perm` [stated].
* **Stress configuration (θ = 0).** (★) telescopes:
  `yhat_∞ = Σ_j w_j m_j δ_j − w_qn_nm·ΔP`, where `δ_j` is the settled de-drifted **level**
  shift of demand component *j* and `ΔP` that of `ln_QN_nm`. Under a **uniform** permanent
  shift (`δ_j = ΔP = δ ∀j`) this is `δ·(Σ_j w_j m_j − w_qn_nm)`, which vanishes **iff**
  `Σ_j w_j m_j = w_qn_nm`.
  ⇒ **Spec claim (b) CONFIRMED.** The Check H (a) closure is exactly what protects permanent
  uniform shifts, and nothing else in the equation does that job.

### 1.2 The cyclical-excess split — worked end to end for a permanent +1% productivity shock

With the E4 add-on, (★) picks up one extra forcing term
`a_t ≡ χ·w_c·(m_c_marg − m_c)·[ (dln_c − g_c) − (dln_y_star_nm − g_qnm) ]`.
Write `c ≡ w_c·(m_c_marg − m_c) = 0.052855408052` [derived from compiled `m_c`, `n_c`,
`omega_pc`, `w_c`; arithmetic reproduced exactly].

Cumulating `a_t` at θ = 0 is path-independent because both bracket factors are exact
differences of I(1) levels:

```
Σ_t a_t = χ·c·( δ_c − Δ∫(dln_y_star_nm − g_qnm) ) = χ·c·( δ_c − ΔP )
```

using `∫(dln_y_star_nm − g_qnm) ≡ ln_QN_nm_cyc` (au_pac.mod:2700) and, critically,
`Δ ln_QN_nm_cyc = Δ ln_QN_nm` at order 1 — which I verify independently in §1.3. So the new
settled wedge is

```
  (★★)   yhat_∞^new = [ Σ_j w_j m_j δ_j − w_qn_nm·ΔP ] + χ·c·( δ_c − ΔP )
```

**Uniform case (`δ_c = ΔP`): the add-on term is identically zero for any `m_c_marg`.**
⇒ **Spec claim §1.3(b) CONFIRMED.** The add-on is self-closing; the marginal contents inherit
no constraint from the permanent-uniform test. The 3c28165b phantom wedge is **not** reopened.
The blanket ×1.3023 rescale would have added `δ·0.3023·w_qn_nm` here, and the spec is right to
reject it.

**Non-uniform case — quantified against the live gate report** (the spec only bounds it a
priori; I measured it). `check_trend_consistency_report.txt` prints the decomposition
directly for `eps_gprod` at THETA0:

| | Q200 |
|---|---|
| `dem = ln_Q_nm_dem` | +0.6939885 |
| `pot = w_qn_nm·ln_QN_nm` | +0.8030585 |
| `yhat_nm_dem` | −0.1085223 |

⇒ `ΔP = 0.8030585/0.583 = 1.37746`. If the demand basket settles uniformly, `δ_c = δ_dem =
0.6939885/0.583 = 1.19037`, giving `add-on = c·(1.19037 − 1.37746) = −0.00989`, i.e. the
gprod THETA0 wedge worsens `−0.10852 → −0.11841` (**+9.1%**). Under the more conservative
`δ_c ≈ 1.0` (consumption tracking GDP rather than market potential) the add-on is `−0.01995`
and the wedge goes to `−0.12847` (**+18.4%**). The same arithmetic on `eps_wdr`
(dem +0.0817724, pot +0.0945872 at Q200) gives add-on `−0.00116`, `−0.012472 → −0.013634`
(**+9.3%**).

So the true, measured cost is a **~9–18% systematic worsening of every THETA0 settled wedge,
all in the same (negative) direction**. That is well inside the spec's a-priori bound of 0.053
per 1pp of `|δ_c − ΔP|` — the bound holds. It is **not** inside any threshold that could
falsify the design. See F5.

### 1.3 Is `dln_y_star_nm − g_qnm` the right reference? — **YES, exactly, at order 1**

This is the question the tasking flagged as silently wedge-reopening, so I did not take the
spec's word. `yhat_nm_dem` nets `w_qn_nm·ln_QN_nm`, the **nonlinear CES level** (:2696), while
the add-on references the **linear growth** `dln_y_star_nm` (:2608). Differentiating the CES
at the SS intensive point (`k* = 1`, so the CES share weights collapse to `alpha_nm` /
`1−alpha_nm`):

```
d ln_QN_nm = α·d ln_K_nm + (1−α)·d(ln_N_eff + ln_lambdaN) + kappa_xq·d ln_wdr_dd
```
and from the level accumulators (:2682, :2684, :2686):
```
d ln_K_nm   = dln_k_nm + g_y
d ln_N_eff  = dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y
d ln_wdr_dd = dln_wdr − g_world
```
⇒ `d ln_QN_nm = g_y + α·dln_k_nm + (1−α)·(dln_pop_bar+dln_lambdaN+dln_emprate+dln_lfp_star+dln_h_star) + kappa_xq·(dln_wdr − g_world)`
which is **term-for-term identical** to `dln_y_star_nm` (:2608), given `g_qnm` resolves to
`g_y` (:1755, `g_qm = g_y`, Σw = 1; both compiled at 0.75 [stated]). **No residual, no
approximation at order 1.** The 2nd-order CES curvature wedge under `check_nl` is real and
the spec discloses it (§2.5) — and it is the *same* wedge class already carried by
`ln_QN_nm_cyc`, which is used identically at :2250/:2343/:3567.

The non-market mirror checks out too, and this one is *not* obvious. `yhat_nmk_dem` nets
`w_qn_nmk·ln_QN_nmk` (:2712). Differencing that level equation:
`d ln_QN_nmk = kappa_qk_g·(dln_k_g(−1)+g_y) + nmk_trend + eps_y_nmk + (1−kappa_qk_g)·(g_y + dln_y_star(−1) − g_y)`
using `ln_K_g = ln_K_g(−1)+dln_k_g+g_y` (:2629) and `ln_QN_cyc = ln_QN_cyc(−1)+(dln_y_star−g_y)`
(:2508). Collecting: `= kappa_qk_g·g_y + kappa_qk_g·dln_k_g(−1) + (1−kappa_qk_g)·dln_y_star(−1) + nmk_trend + eps_y_nmk`,
which is exactly `dln_y_star_nmk` (:2621) rearranged. **Identical.** E5's reference
`dln_y_star_nmk − g_y` is correct and the SS drift matches (:4094).

⇒ **Reference-variable attack: FAILED. The spec is right.**

### 1.4 Units — checked, not assumed

The spec asserts "no /100 bridge needed". Verified: `g_c = g_qnm = g_y = 0.75` (all compiled)
and each appears **only** as the de-drifting offset of its own term, so both bracket factors
are pure SS-zero deviations of the same (log-deviation) class. The dimensionless
`χ·w_c·(m_c_marg−m_c)` multiplies a same-class quantity into a same-class accumulator. The
model's genuine `/100` bridges (`g_y/100` at :2503, :2568, :2661) appear only where a %/q
drift must become a rate — none is required here. ⇒ **Units attack: FAILED.**

### 1.5 Mechanical verification of the edit blocks

All eight OLD blocks E1–E8 verified by python exact-substring count against the current
`dynare/au_pac.mod`: **count = 1 for every block** (E1 `m_x/m_xnr` at :859-860; E2
`n_x/theta_dem_nmk` at :523-524; E3 :1796; E4 :3522; E5 :3579; E6/E7/E8 :3550/:3552/:3554).
The spec's exactly-once claim holds.

Division-satellite telescoping (E6–E8), verified numerically from the compiled object:
`o_cst_c + o_gds_c + o_svc_c = 0.52791439203400005` vs `m_c = 0.527914392034` (Δ = 5e-17), and
`s_div_cst + s_div_gds + s_div_svc = 1.000000` exactly. Hence
`Σ_d (o_d_c/m_c)·(m_c_marg−m_c) = (m_c_marg−m_c)` and the `−s_div_d·(recovered aggregate)`
term (which now legitimately contains the add-on) still nets to zero, leaving
`Σ_d tilt_d = (1−θ)·Σ_d tilt_d(−1) ≡ 0`. **The `yhat_sat_sum_rep` trap is preserved.**
⇒ **Satellite attack: FAILED.**

### 1.6 No new algebraic loop (the bitwise-identity premise)

The spec bets that chi = 0 is bitwise-inert because no new state is added. I checked the
stronger risk — a new *contemporaneous* cycle, which would change Dynare's incidence structure
and hence the ordering even at χ = 0. `dln_y_star_nm(t)` depends on `dln_k_nm(t)` (:2589) →
`dln_k(t)` (:2503) → `dln_ib(t)`, and the investment hosts (`ln_ib_level_nm` :2354,
`ln_ib_level_m` :2554) read only lags of `yhat_nm_dem` and lagged PAC expectations. The
remaining arguments (`dln_pop_bar`, `dln_lambdaN`, `dln_emprate`, `dln_lfp_star`,
`dln_h_star`, `dln_wdr`) are exogenous/lag-driven. So `dln_y_star_nm(t)` is fully determined
by date-t exogenous and dated-(t−1) endogenous information: **no new contemporaneous cycle**,
even though `b2_pQ` (:2322) and `b5_n` (:2364) do read `yhat_nm_dem` contemporaneously.
The bitwise expectation is defensible [inferred]. ⇒ **Ordering attack: FAILED.**

---

## 2. BLOCKING FINDING F1 — `beta_dw_c` breaks the K3 no-double-count certificate

**The design's economic premise is contradicted by the model, in writing.**

au_pac.mod:2408:
```
yhat_dw_gap = rho_dw * yhat_dw_gap(-1) + psi_dw * ph_gap(-1) + beta_dw_c * yhat_nm_dem(-1) + eps_q_dw;
```
compiled `beta_dw_c = 0.0530`, `rho_dw = 0.945`, `psi_dw = 0` [stated, model_facts]; and
`ln_Q_dw = ln_QN_dw + yhat_dw_gap` (:2770) enters `ln_Q` at `w_qn_dw = 0.0928` (:2778).
au_pac.mod:3484 states the point explicitly: *"dwellings DOES carry a lagged beta_dw_c demand
feed, so 'demand-blind' is true of mining and ag, not of dwellings"*.

MARGINAL_SPEC §1.5 / §2.1 classify dwellings as `s_j` "supply-only VA … cannot expand at the
margin" and reroute its content share pro-rata into market + non-market + imports. **The
model already routes demand into dwellings.** So the same marginal consumption dollar is
absorbed twice: once by the uplift (as if dwellings absorbed nothing), once by `beta_dw_c`.

**Quantified.** The gain of the dwellings GDP contribution to a sustained `yhat_nm_dem` is
`w_qn_dw·beta_dw_c/(1−rho_dw) = 0.0928 × 0.0530 / 0.055 = 0.08942545` (call it `g_dw`;
integral/long-run basis). Redo the spec's §2.2 absorption sum per marginal $1 of consumption
with this channel restored:

| leg | spec §2.2 | with `beta_dw_c` |
|---|---|---|
| market VA | 0.744443 (m+n at margin) | 0.744443 |
| realized import response (measured, adding-up report Part 2) | 0.224 | 0.224 |
| **dwellings** | **omitted** | `g_dw × m_c_marg = 0.0894 × 0.6240 = 0.0558` |
| **total absorption** | **0.968 ≤ 1 ✓** | **1.0242 > 1 ✗** |

With the *assumed* `omega_pc = 0.2162` instead of the measured import response, total is
**1.0164 > 1**. Baseline (no uplift) is **0.9010 < 1**. So the design does not merely fail to
prove absence of double-counting — **it over-absorbs by 1.6–2.4% on an integral basis**, and
the spec's §2.2 headline ("never-double-counting at any horizon", "K3 makes the exact
ceiling") is **false**: K3 is not the ceiling because `beta_dw_c` sits outside the partition it
certifies.

**Why the harness as specified would not catch it.** The Q8 realized dwellings/market ratio is
0.0092/0.3533 = 0.026, far below the integral gain 0.0894 (`rho_dw = 0.945` ⇒ half-life ≈ 12q).
So at Q8 the double-count is ≈ 0.0014 — invisible. The spec's test (iii) adjudication threshold
is **Q8-only** ("wedge magnitude at Q8 reduced to ≤ −0.19"). The overshoot appears at Q20–Q100.

**Required fix (one of):**
1. **Recalibrate the uplift for the channel that already exists.** Solve absorption = 1 for
   the uplift `u`: `u·(m_c(1+g_dw) + n_c) + ω = 1` ⇒
   `u* = 1.157746` (ω = `omega_pc`) or `u* = 1.146225` (ω = measured 0.224), versus the spec's
   `u = 1.182038`. Equivalently `m_c_marg ∈ [0.605109, 0.611191]` and
   `n_c_marg ∈ [0.116779, 0.117953]` instead of 0.624015 / 0.120428. K1/K2/K4 must be restated
   on the new denominator `D_c' = m_c(1+g_dw) + n_c + ω`, and K3 becomes
   `m_c_marg + n_c_marg + g_dw·m_c_marg + ω/D_c' = 1` — a *provable* certificate rather than a
   partial one.
2. Or set `beta_dw_c = 0` and route dwellings' content through the uplift only (this is a
   closed-item-adjacent parameter change and needs its own justification; the register does not
   list `beta_dw_c` as closed, but it is estimated/calibrated in-model at :1751).
3. Or exclude dwellings content from the rerouted slice entirely — but see F2: on the model's
   own weights that leaves almost nothing to reroute.

Do **not** ship v1 with both channels live and the K3 proof as written.

## 3. BLOCKING FINDING F2 — the size of `s_c` is a mixed-basis residual, and ~80% of it is the sector that is *not* rigid

The uplift's entire magnitude is `1/(1−s_c)` with `s_c ≡ 1 − m_c − n_c − omega_pc = 0.154004`.
`s_c` is **never measured**; it is the residual of two different accounting bases (the spec
concedes this in open question 5, but does not show the relevant number). Two independent
routes put the true rigid-VA content of consumption near **0.21**, not 0.154:

* **io_bridge's own rows** (`data/io_bridge_coefficients.csv`, raw nominal-basic-price basis):
  `1 − m_c(0.535742) − n_c(0.081823) = 0.382435`; subtract the builder's own leakage row
  `w_nm_m = 0.171851` ("import+tax leakage per $ of consumption") ⇒ rigid VA ≈ **0.210584**.
* **Model weights:** dwelling-services VA is essentially all consumed, so its content per $ of
  C ≈ `w_qn_dw/w_c = 0.0928/0.55 = 0.168727`; plus modest mining (fuel/electricity) and
  agriculture (food) content ⇒ ≈ 0.21 [inferred].

Directionally the spec is right that its choice is *conservative* (larger `D_c` ⇒ smaller
uplift) — that claim survives. But the composition is the problem: **~80% of the rigid content
is dwellings**, the one sector the model makes demand-responsive (F1). On the design's own
premise ("reroute only what cannot expand"), the reroutable slice is mining + agriculture
≈ 0.045, which would support an uplift near **1.05**, not 1.18. The spec's 1.18 is defensible
only under the *reverse* reading — that dwellings' content is largely rigid and `beta_dw_c`
captures a small part of it — which is exactly the reading F1's fixed point formalises.

**Required:** the spec must state which reading it adopts, cite `w_nm_m = 0.171851` and
`w_qn_dw/w_c`, and derive `s_c` from a stated composition rather than presenting a
mixed-basis residual as if it were the supply-only content. As written, §2.1's table column
`s_j` ("0.1540", "0.00066", "≤0.123") is presented as measured content and is not.

## 4. BLOCKING FINDING F3 — the loop-gain census in §1.6 is factually incomplete

§1.6: *"All behavioural readers of the identity gaps (a_pQ_y, a_n_y, b2_pQ, b5_n, b3_ib) see at
most a 1.18× larger gap response"*. Grep of `yhat_nm_dem` in the current `.mod` gives **seven**
live behavioural readers, not five:

| # | site | reader | coefficient |
|---|---|---|---|
| 1 | :2194 | `piQ_hat` | `a_pQ_y` |
| 2 | :2305 | `n_hat` | `a_n_y` |
| 3 | :2322 | `pQ_level_nm` | `b2_pQ` (contemporaneous) |
| 4 | :2354 | `ln_ib_level_nm` | `b3_ib` |
| 5 | :2364 | `ln_n_level_nm` | `b5_n` (contemporaneous) |
| **6** | **:2405** | **`yhat_nmk_gap`** | **`beta_nmk_c = 0.12`** — missed |
| **7** | **:2408** | **`yhat_dw_gap`** | **`beta_dw_c = 0.0530`** — missed |

Readers 6 and 7 are not dead ends: `yhat_nmk_gap` and `yhat_dw_gap` are arguments of the frozen
`h_pac_*` h-vectors of **every** PAC host — `h_pac_c_var_yhat_dw_gap_lag_1 = 0.0062373`,
`h_pac_ih_var_… = 0.0149346`, `h_pac_pQ_nm_var_… = 0.0138898` (:992/:1018/:1043) — so they close
back into `dln_c`, `dln_ih`, `pQ`, i.e. straight back into the leg being amplified. A further
output→output accelerator sits outside the census entirely: `iv_stock = (1−lambda_iv)·iv_stock(−1)
+ psi_iv·yhat_au(−1)` with `psi_iv = 0.1978` (:3465), and `iv_gap` enters `ln_Q` directly.

The cited evidence does not cover these. The "~8× joint wall" was measured for the pQ/n
identity-gap readers specifically [stated in tasking]; it says nothing about the
`yhat_nm_dem → yhat_dw_gap → h_pac_c → dln_c → yhat_nm_dem` ring or the inventory accelerator.
Given the `rho_ynm` wall (0.95 already explosive) this model has demonstrably thin margins, and
1.18× is applied to the single largest inflow leg (consumption is 90% of the eps_i demand fall
[stated]).

**Required:** rewrite §1.6 with the complete reader list, and make the harness eigen test (v)
report the *closed-loop* margin, not just `max|λ|`. Note that `check_trend_consistency_report`
already shows `n_unit = 45` (BASE) with `max|eig| = 1.00000000` — the model sits on a
45-dimensional unit circle, so "no root > 1+1e-6" is a coarse instrument.

## 5. BLOCKING FINDING F4 — Check H (a) keeps passing while its documented meaning becomes false

`check_weight_closure.check_a` (`dynare/aux/check_weight_closure.py:177-196`) sums **seven
parameter products** — `w_c*m_c`, `w_ib*m_ib*(1−w_ib_m)`, `w_ib*phi_mcapex_dom*w_ib_m`,
`w_ih*m_ih`, `w_gc*m_g`, `w_gi*m_ib`, `w_x*m_x` — and never reads the equation. After E4 it
therefore **still passes, unchanged**. But the property it certifies is documented at
au_pac.mod:1598-1607:

> *"S = the dln_Q_nm_dem coefficient a uniform permanent +1 in ALL demand-growth channels (six
> legs AND dln_ib_m …) picks up … the coefficient a uniform permanent expansion contributes to
> ln_Q_nm_dem equals w_qn_nm exactly, so a permanent LEVEL shift injects no transient wedge
> into yhat_nm_dem."*

After E4 that sentence is **false**: a uniform permanent +1 in all demand channels *with
potential held fixed* now contributes `w_qn_nm + χ·c = 0.635855`, not `w_qn_nm = 0.583`. The
property only survives when potential co-moves. This is precisely the falsifiable-comment class
that CLAUDE.md/Check E govern, and precisely the staleness failure mode the project calls
dominant: a guard that still goes green while the claim behind it has moved.

**Required, before the χ flip:**
* Amend the :1598-1607 comment block to state the closure conditionally ("…injects no wedge
  under a permanent shift that moves demand *and* market potential together; the add-on
  contributes `χ·w_c·(m_c_marg−m_c)·(δ_c − ΔP)` otherwise").
* Add to check (k) an explicit **disclosed** sub-check: `demand-only uniform coefficient =
  Σ_j w_j m_j + χ·w_c·(m_c_marg−m_c)`, printed with its value, so the departure from `w_qn_nm`
  is on the record rather than invisible. A silent pass here is worse than a fail.
* The spec's E3 comment ("Average legs and Check H (a)/(b) closures UNTOUCHED") is true of the
  arithmetic and misleading about the semantics; reword.

## 6. BLOCKING FINDING F5 — the decisive test (W3.ii) cannot fail as specified

W3(ii) FAIL-flags a settled wedge that "exceeds baseline … by more than **0.15 per +1% shock**
(= 3× the a-priori bound 0.053)". Measured against the live report (§1.2), the predicted effect
is **0.010–0.020** for `eps_gprod` and **0.0012** for `eps_wdr`. The threshold is therefore
**7×–125× the predicted effect**. The test the spec calls "the decisive harness measurement"
is a rubber stamp: it will pass whether the design is right, wrong, or mis-signed.

Three further defects in the same test:

* **Sharp prediction is available and unused.** (★★) predicts the change **exactly**:
  `Δwedge = χ·c·(δ_c − ΔP)`. Both `δ_c` and `ΔP` are observable in the same IRF, and the
  gate's own `KX` block already prints `dem`/`pot` at Q1…Q200 (currently for `eps_gprod` and
  `eps_wdr` only). Replace the loose threshold with
  `| Δwedge − χ·c·(δ_c − ΔP) | ≤ 1e-3`, extending the KX block to all six shocks and adding
  the consumption leg `δ_c`. That is a falsifiable test of the algebra, not of a magnitude.
* **`eps_tot_perm` is already `DRIFTING`** at THETA0 (`yhat_nm_dem = +0.3675341`, slope
  `+2.783e-4 %/q`). The spec's flag fires only on a `SETTLED→DRIFTING` **class change**, which
  cannot happen on a row that is already drifting — yet this is the row where `(δ_c − ΔP)` is
  largest and positive (a ToT boom raises consumption far more than market potential), so the
  add-on both enlarges the wedge and **drifts**. Add a drift-slope-increase flag.
* **The "per +1% shock" normalisation is undefined for `eps_tot_perm`,** whose impulse is
  `+10` in **percent class** (`check_trend_consistency.m:75`) while `eps_lambdaN_LR`/`eps_gprod`/
  `eps_wdr` are `+0.01`. Dividing the tot row by 10 makes a 0.034 absolute worsening read as
  0.0034. State the normalisation explicitly per row.

## 7. NON-BLOCKING findings (must be documented, need not block)

* **N1 — the potential reference has no I-O justification.** The content being rerouted is
  dwellings/agriculture/mining VA, but the bracket nets **market** potential
  `dln_y_star_nm`. Under the design's own economics ("rigid content grows with its own
  capacity") the correct reference is a supply-only composite
  (`w_qn_m·dln_y_star_m + w_qn_dw·dln_y_star_dw + w_qn_ag·dln_y_star_ag`, renormalised) — which
  is **equally closure-safe** (it also cumulates to δ under a uniform shift, so §1.3(b) is
  unaffected) but differs materially on non-uniform shocks and on cyclical dynamics.
  `dln_y_star_nm` is chosen because it makes the market mirror's algebra exact; that is a
  normalisation, and it should be disclosed as one rather than presented as the natural
  reference.
* **N2 — GDP(P) now responds *negatively* to potential at fixed demand.** From (★★), holding
  `δ_c = 0` and raising `ΔP` by δ moves the market VA contribution by `−χ·c·δ = −0.0529δ`. In
  production (θ = 0.05) this drains, but during any transition where potential leads demand
  (every positive supply shock, since consumption adjusts through PAC/ECM) the channel
  transiently *subtracts* from measured GDP(P). Economically odd; bounded and disclosed is
  fine, undocumented is not.
* **N3 — the delivered reduction will undershoot the −0.165 prediction.**
  `dln_y_star_nm` contains `alpha_nm·dln_k_nm` (:2608→:2589→:2503), which is endogenous to
  investment. Under `eps_i` investment falls, so `pgd < 0` and the bracket is smaller than the
  raw consumption impulse. Sign is *stabilising* (negative feedback), so this is a
  prediction-accuracy issue, not a stability one — but the spec's predicted Q8 wedge −0.165
  (which I reproduce exactly from its stated inputs: `0.0961×0.5688 + 0.01854×0.5688` off the
  −0.2303 base) assumes `pgd = 0` and is therefore an **upper bound on the improvement**.
  State it as such so W3(iii)'s "≥60% of the predicted improvement" criterion is not adjudicated
  against a number that was never attainable.
* **N4 — division-satellite attribution.** `o_svc_c/m_c = 0.838473`, so 84% of the rerouted
  rent/farm/mining content is attributed to **market services** in the tilt satellite. Correct
  by the stated convention and report-only, but the satellite's entire purpose is attribution;
  disclose in the E6–E8 comment.
* **N5 — mining reroute patches a modelling omission.** `psi_qm = 0` compiled means
  `q_m_gap` (:2401) reads only foreign activity. Rerouting mining's consumption content is a
  reduced-form substitute for the missing domestic-demand leg. Aggregate GDP(P) comes out
  right; sectoral composition comes out wrong (mining flat, non-mining market over-responding).
  The structural alternative (`psi_qm > 0` on domestic activity) is never considered in the
  spec and should at least be named and declined.
* **N6 — `w_nm_m` should be cited.** The io_bridge row directly relevant to the elastic
  denominator (`w_nm_m = 0.171851`, "import+tax leakage per $ of consumption") is never
  mentioned; `omega_pc = 0.2162` is used instead. The spec's conservatism claim survives
  (larger denominator, smaller uplift), but the comparison belongs in §2.2.

---

## 8. WHAT SURVIVED THE ATTACK

I tried to break the following and could not. These are affirmative results, not
"no objection":

1. **BGP is preserved, and for the right reason.** Derived independently: `SS(dln_c) = g_c`
   (:3934), `SS(dln_y_star_nm) = g_qnm` (:4093), `SS(dln_y_star_nmk) = g_y` (:4094); both
   bracket factors are exact SS-zero deviations; `steady_state_model` (:4117) needs no change;
   the drift is carried entirely by the `+w_qn_nm·g_qnm` offset, which is independent of every
   content coefficient. **BGP survives any `m_j` and any `m_j_marg`.**
2. **The closure `Σ_j w_j m_j = w_qn_nm` is indeed the permanent-uniform-shift protection**,
   and nothing else in the equation does that job — proven by telescoping (★) at θ = 0.
3. **The cyclical-excess split genuinely leaves the permanent-uniform case untouched.** The
   cumulated add-on is exactly `χ·c·(δ_c − ΔP)`, identically zero under a uniform shift **for
   any `m_c_marg`**. The 3c28165b phantom wedge is not reopened; the blanket ×1.3023 rescale is
   correctly rejected, and the spec's §1.2 rejection argument is sound.
4. **The potential reference variables are exactly right at order 1 — both of them.** I
   derived `d ln_QN_nm ≡ dln_y_star_nm` from the CES at `k* = 1` and
   `d ln_QN_nmk ≡ dln_y_star_nmk` from the level accumulators, term by term. No silent wedge.
   The non-market mirror is treated correctly and symmetrically; the asymmetry the tasking
   worried about does not exist.
5. **Units are consistent; no `/100` bridge is required.** Verified from the compiled drift
   constants and from where the model's real bridges sit.
6. **The division-satellite ripple E6–E8 is correct.** `Σ_d o_d_c = m_c` to 5e-17 and
   `Σ_d s_div_d = 1` exactly, so the tilt telescoping and the `yhat_sat_sum_rep ≡ 0` trap
   survive.
7. **No new state and no new contemporaneous cycle** — the χ = 0 bitwise-inertness bet is
   defensible.
8. **All eight MAIN-SESSION-ONLY OLD blocks appear exactly once** in the current `.mod`
   (verified by python exact-substring count: 8/8 = 1).
9. **The additive-vs-renorm confrontation (§1.4) is honest and, I judge, correct.** The
   division produces a fixed derived parameter at assignment time from pinned scalars — the
   same pattern as the accepted `phi_mcapex_dom` (:1727) — not a runtime division of a series
   by a shrinking share. The ruling does not prohibit this. The exclusion of exports on
   economic grounds (§1.5) is well argued and consistent with `b_xres = 0`.

---

## 9. CONDITIONS FOR ADOPTION (what REVISE means here)

1. **F1** — restate the absorption certificate including `beta_dw_c`; adopt the fixed-point
   uplift `u* ∈ [1.1462, 1.1577]` (state which ω) or justify keeping 1.1820 against a proof
   that absorption ≤ 1 on an integral basis. K1–K4 restated on the corrected denominator.
2. **F2** — derive `s_c` from a stated composition and cite `w_nm_m`; declare which reading of
   dwellings' rigidity the calibration rests on.
3. **F3** — complete the reader census (7 readers + `psi_iv`); rewrite §1.6; report closed-loop
   margin in test (v).
4. **F4** — amend au_pac.mod:1598-1607 (MAIN-SESSION-ONLY) and add the disclosed demand-only
   coefficient to check (k), **before** the χ flip.
5. **F5** — replace W3(ii)'s 0.15 threshold with the sharp prediction test
   `|Δwedge − χ·c·(δ_c − ΔP)| ≤ 1e-3`; extend the KX block to all six shocks + the C leg; add a
   drift-slope flag for already-drifting rows; define the per-shock normalisation.
6. **F1/N3** — extend W3(iii) adjudication beyond Q8: require the wedge to be smaller in
   magnitude **and not sign-flipped** at Q4/8/12/20/40/100 and on the cumulative sum, and state
   −0.165 as an upper bound on the achievable improvement.
7. N1, N2, N4, N5, N6 — document.

None of these require abandoning the design. The closure/BGP core is correct; the calibration
and the guards are not yet.
