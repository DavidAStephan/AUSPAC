<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 9e5ba48a39e6 | written 2026-09-02 -->

# C — Expectations regimes: the twin against production and against the ECB family

**Scope.** The three expectation regimes of `dynare/au_pac.mod` (REGIME=0 backward belief-VAR,
REGIME=1 full MCE, REGIME=2 HYBRID) and their analogues — where they exist — in `dd_twin/`.
Six questions: VAR expectations, MCE, hybrid, the ECB-(RE)BASE regime ordering, defects, and
what closing the gap would take.

**Evidence grading.** `[stated]` = read directly off code, a compiled parameter
(`dynare/aux/model_facts.py`), or a tracked report. `[inferred]` = arithmetic or a chain of
reasoning I performed on `[stated]` inputs; the arithmetic is shown so it can be checked.
`[assumed-absent]` = I searched and did not find it.

**No MATLAB was run.** Every number below is read from a tracked artefact or from the compiled
`dynare/aux/model_object.json` via `model_facts.py`. Twin numbers come from the 2026-09-02
16:36–16:50 battery run (`dd_twin/gates/pilot_gate_report.txt`, `dd_twin/probes/pf_phase*_report.txt`,
`dd_twin/probes/rb3a_probe_report.txt`, `dd_twin/parity/pf_*_report.txt`). Production IRF numbers
come from `dynare/pins/CURRENT_IRF_PINS.txt` (2026-08-20 vintage), which per `CLAUDE.md` is the
authoritative IRF record.

---

## 0. Executive orientation — the two models are in different *spaces*, and that is the root cause

Production is a **gap-space** model. Every PAC target (`c_hat`, `ih_hat`, `ib_hat`, `n_hat`,
`piQ_hat`, `ib_m_hat`) is stationary with SS = 0 (`au_pac.mod:2140`, `:2176`, `:2145`, `:2245`,
`:2116`), and every host LHS is a de-drifted level (`ln_c_level`, `pQ_level_nm_cyc`, …). The trend
is added back outside the PAC block (`dln_c = Δln_c_level + g_y`, `:2353`). `[stated]`

The twin is a **dd/levels** model. Every PAC target is a composite `AU_*_TARGET` = an I(1) `kind dd`
trend component **plus** `kind ll` stationary gap components, and the host LHS is
`diff(log(AU_X))` on the raw level (`dd_twin/blocks/consumption.mod:384-419`, `:791-796`). `[stated]`

Almost every finding below is a consequence of that one difference:

| consequence | production | twin |
|---|---|---|
| growth-neutrality | a **deviation** term, `kappa_c_gn*(dln_y_star(-1)-g_y)` — zero at BGP (`au_pac.mod:2134`) | Dynare's native `pac_*_growth_neutrality_correction` on the **level** of trend growth — *non-zero* at BGP |
| the PAC expectation at BGP | zero | a constant ≈ the trend drift |
| the m=1 MCE recursion's argument | `Δ(stationary target)`, mean zero | `Δ(trending target)`, mean = g |
| terminal condition for a PF solve | the terminal steady state (`SCOPING_pf_mode.md` D5) | must be *derived*; the twin has **no balanced growth path** (§1.-72) |

The twin's own `pf_phase2_report.txt` states this in as many words: production's REGIME=1 recursion
"works there because production's targets are GAP-SPACE objects whose changes are mean-zero.
ECB-MC gets to the same place by its growth-neutrality correction … The twin is in dd/LEVELS and has
neither device." `[stated]`

---

## 1. VAR expectations — is the twin's backward regime a legitimate ECB-BASE / REGIME=0 analogue?

### 1.1 Verdict

**Yes for the mint; qualified for the expectation TERM; no for three of the six PAC hosts.**

Three separate claims must be kept apart, and the twin's own gate reports conflate them in their
headline lines:

1. **The h-vector is reproduced bit-exactly.** `pilot_gate_report.txt` WALL 5 / WALL 5b: the six
   Design II mint units reproduce production's frozen `h_pac_*` literals as a **bijection**,
   worst |diff| 4.716e-17 (consumption, 24/24), 6.939e-17 (business_inv_nm 23/23), 4.667e-17
   (housing_inv 21/21), 4.705e-17 (employment_nm 22/22), 4.163e-17 (pQ_nm 23/23), 4.597e-17
   (business_inv_m 23/23). `[stated]` This is a strong result and it is exactly what
   `DESIGN_II_RATIFICATION.md` predicted analytically: adding the trend leaves the companion's
   gap block **block-diagonal**, so the `kind ll` component's h *is the same `hVectors.m`
   computation production already ran.

2. **The expectation TERM is not reproduced — it is production's h-vector plus a second,
   production-less component.** The twin's expanded host reads (`model/consumption_joint.mod:1875`):

   ```
   ... + pe_ocor + pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))
       + au_c_tw_i*pe_i_gap + au_c_tw_pi*pe_pi_gap + au_c_tw_yh*pe_yh + au_c_tw_tau*pe_c_tau
   ```

   Only the four `au_c_tw_*`-weighted `pe_*` terms correspond to production's single
   `pac_expectation_pac_c` (`au_pac.mod:2127`). `pe_ocor` + the GN correction are **new objects**
   with no production counterpart in the PAC block; production's counterpart of the GN content is
   the separate host leg `kappa_c_gn*(dln_y_star(-1)-g_y)` (`:2134`). The twin's coverage map
   grades this row `SUBST`, not `PORT` — "5 twin terms for 1 production equation"
   (`dd_twin/aux/coverage_map_pin.txt:50`). `[stated]`

   One genuinely striking cross-check: Dynare's *natively computed* GN correction for consumption
   is **0.0718817812118743** (`model/consumption_joint.mod:1132`) and production's hand-assigned
   `kappa_c_gn` is **0.0718817812118743** (`au_pac.mod:4141`, compiled value confirmed by
   `model_facts.py`) — identical to 16 digits. `[stated]` The two models therefore agree on the
   *scalar*; they disagree on *what it multiplies* (trend-growth level vs trend-growth deviation)
   and *which trend* (the consumption target's own vs aggregate potential output `dln_y_star`).

3. **For `ib_nm`, `ih` and `n_nm` the twin reconciles against DORMANT production objects.**
   Production's *live* REGIME=0 expectation for these three is **not** an h-vector at all — it is
   the analytical FR-BDF growth-neutral kappa form:
   - `pac_expectation_pac_ib_nm = kappa_pac_ib*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1) - ib_hat(-1))` (`au_pac.mod:2226`), `kappa_pac_ib = 0.07626732111449984`
   - `pac_expectation_pac_ih = kappa_pac_ih*(ln_Leff_cyc(-1) - ih_hat(-1)) + kappa_pac_ih*(...)/(1-rho_ih_aux)` (`au_pac.mod:2172-2173`), `kappa_pac_ih = 0.23726185069778935`
   - `pac_expectation_pac_n_nm = kappa_pac_n*( (a_n_y*... + a_n_rw*...)/(1-rho_n_aux) - n_hat(-1) )` (`au_pac.mod:2247`), `kappa_pac_n = 0.2026513937197513` `[stated]`

   The twin's three hosts use `pac_expectation(pac_binv)` / `(pac_ih)` / `(pac_n)`
   (`blocks/business_inv.mod:374`, `blocks/dwelling.mod:449`, `blocks/employment.mod:293`) — i.e.
   the minted h-vector. `[stated]` The twin *knows*: `aux/belief_fidelity_pin.txt:10-16` removes
   all three from the Check B ratchet because "production REGIME=0 runs the analytical `kappa_pac_*`
   form for all three … **Until then these three have NO acceptance test.**" `[stated]`

   This matters because production retired the `ih` h-vector **for being wrong-signed**:
   `au_pac.mod:2166-2168` records that under the frozen anchor `pac_expectation_pac_ih = +0.142`
   against exact-MCE `-0.134` — "the WRONG SIGN" — and that the kappa re-spec cut the IH trough
   error vs exact MCE from 46 % to 8 %. `[stated]` The twin's composite `dd`+`ll` target plausibly
   repairs the same defect by a different route (the trend is now an explicit component rather than
   a mean-reverting belief `ih_hat`), but **nothing in the twin tests that**, and the pilot gate's
   headline "all 5 further companions reproduce their frozen vectors bijectively" reads as a parity
   claim about production's live model when it is a parity claim about three dormant vectors and
   three live ones. `[inferred]`

### 1.2 Host EC form — the twin is right, and the ruling is well grounded

The composite-target host error-corrects on the **target variable**
(`au_ecm_pac_consumption*(AU_HH_TARGET(-1) - log(AU_HH_COR(-1)))`), not on
`pac_target_nonstationary(...)`. `[stated]` Register §1.-74 records why: `pac_target_nonstationary`
resolves to the O-target alone, so the `kind ll` gap components would reach the host **only**
through the forward expectation, whereas production error-corrects to the full target
(`b0_c*(c_hat(-1) - ln_c_level(-1))` with `c_hat` carrying `a_c_i*i_gap`). The measured cost of the
wrong form was a **×8** understatement of monetary transmission (consumption −0.008155 % →
−0.063911 %; business investment −0.001792 % → −0.014842 %; dwelling −0.007242 % → −0.063695 %).
`[stated]` The correction is right and the grammar table in `dd_twin/README.md` (three of four
forms rejected by the preprocessor) is the useful artefact.

A subtle and important corollary the twin recorded and that is worth restating: WALL 5b measures
that five blocks ship the §1.-74 corrected EC form while consumption still ships the §1.-71 one,
**and both reconcile at bit level** — so the minted h-vector is invariant to the host's EC
expression. The §1.-74 defect was a *simulation* defect only; the expectation was always right.
`[stated]`

### 1.3 Growth-neutrality — consistent with ECB-MC in machinery, divergent in the object it loads

- Machinery: the twin uses Dynare's own `pac_*_growth_neutrality_correction`, computed in
  `+pac/+mce/parameters.m` (and `+pac/+update/parameters.m`) as
  `cc = 1/gamma - (Σ ar + d)` with `d = A(1)·A(β)·ι'(I−G)⁻²ι`. It is a function of
  **{EC speed, AR lags, discount} alone** — not of the companion. `[stated]`
  (`DESIGN_II_RATIFICATION.md` §2 measured exactly this: GN = 0.05534 four times across four trend
  idioms on one toy.) This is the ECB-MC convention.
- Object: ECB-MC declares one GN state *per block* inside the companion —
  `DE_H_Q_YER400` for consumption/residential/property-income, `DE_T_Q_YER_100` for business,
  `DE_OS_RPPD_T` for house prices, `DE_Q_TAU` for labour
  (`research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md:41,91,165,195,260,279`). `[stated]` The twin follows
  that shape: `growth diff(AU_HH_OCOR_L(-1))` etc., always the block's **own** dd component at lag 1.
  `[stated]`
- Production does not: `kappa_c_gn` multiplies `(dln_y_star(-1) - g_y)`, **aggregate potential
  output growth**, not the consumption target's own trend, and as a deviation rather than a level.
  `[stated]` That is defensible in gap space (it is a growth-*anticipation* term, zero at BGP,
  not a neutrality correction), but it means production's `kappa_c_gn` and the twin's
  `pac_consumption_component1_pac_growth_neutrality_correction` are the same number attached to
  different economics. `[inferred]`

**Current GN values, twin (`model/consumption_joint.mod:1132,1181,1234,1351,1403,1504`):**

| host | GN correction | note |
|---|---|---|
| consumption | +0.0718817812118743 | = production's `kappa_c_gn` exactly |
| mining | +0.1010934985159645 | simple target, `kind dl` |
| business inv | +0.0606392595621305 | |
| dwelling | **−0.0068778880947509** | **negative** |
| employment | **−0.0015235851584219** | **negative** |
| prices | +0.0116030441554685 | |

A negative `cc` means `Σar + d > 1` for that host — the backward expectation plus the host's own
lags already over-deliver trend growth, and the correction has to subtract. It is arithmetically
legal (Dynare will compute it) but it is worth a sentence in the twin's documentation that two of
six blocks sit on the wrong side of zero, because it is a signature that the EC speed/AR pair and
the companion are pulling in opposite directions. Nothing in the twin flags it. `[inferred]`

### 1.4 Discount factor

Every twin `pac_model` uses **0.98** — `au_beta_discount_consumption` / `_binv` / `_ih` / `_n` /
`_pq` / `_mining`, all 0.98 (`blocks/*/model/json/modfile.json` param_init lines;
`blocks/consumption_block_report.txt:79`, `employment_block_report.txt:106`,
`mining_block_report.txt:46`), and the design2 mint units use `beta_pac` directly. `[stated]`
Production's `beta_pac = 0.98` (`au_pac.mod:1812`). `[stated]` **The PAC discounts match exactly.**

Production's *other* four expectation objects use **different** discounts, and the twin has no
analogue for any of them: `beta_c = 0.95` (`pv_yh`, `pv_r_lh_gap`), `beta_w = 0.98` (`pv_u_gap`),
`kappa_10 = 0.97` (`pv_i`), `beta_uip = 0.92` (`pv_i_uip`) — all read from
`dynare/aux/build_pv_var.m:29` and confirmed compiled. `[stated]`

### 1.5 Hosts that carry a PV in production but no PAC expectation in the twin

`build_joint_mce.m:118-122` records the reduction explicitly: **six** of production's ten "hosts"
were never PAC blocks — wages (re-specified at P58 as production's Phillips curve), exports and
imports (P64, growth-form ECMs), government consumption (P66, ECM). `[stated]` The twin's PF probe
parses exactly **6 PAC hosts** (`pf_phase2_report.txt`). `[stated]`

That is **faithful**, not a gap: production's `AU_W`/`AU_X`/`AU_M`/`AU_G` analogues are not PAC
blocks in production either. `pi_w` is a backward Phillips curve (`au_pac.mod:2707`);
exports/imports/government are ECMs. `[stated]`

But **`pi_w` does carry a PV in production and the twin's substitute is a one-state reduction.**
Production: `- kappa_w * pv_u_gap`, where `pv_u_gap` is a **14-term** belief-VAR literal
(`au_pac.mod:2691`). Twin: `au_w_slack * AU_U_GAP(-1)` with
`au_w_slack = -kappa_w * pv_coef(b_u_gap) * 1e-4` (`blocks/wages.mod:31-33`), i.e. the own-state
loading **only**; `au_w_slack = -0.00183405663053253` (`model/consumption_joint.mod:1514`), which
reproduces `-289.8781 × 0.063269927274 × 1e-4` exactly. `[stated]` The eleven dropped loadings
include `b_yhat_nm` at −0.016876 — **26.7 % of the own-state loading** and the vector's second
largest — so the twin's wage curve has no output-gap channel into slack expectations at all.
`[inferred]`

### 1.6 The complete inventory: every production expectation object and what carries it in the twin

| # | production object | `au_pac.mod` | R0 form | twin carrier | twin form | verdict |
|---|---|---|---|---|---|---|
| 1 | `pac_expectation_pac_c` | :2124-2128 | frozen `h_pac_c_*`, 24 literals, **LIVE** | `pe_ocor` + GN + 4×`pe_*` (`pac_consumption`) | composite dd+ll, mint bijective 24/24 @ 4.7e-17 | **SUBST**; mint exact, term ≠ production's |
| 2 | `pac_expectation_pac_pQ_nm` | :2204-2208 | frozen `h_pac_pQ_nm_*`, **LIVE** | `pe_pq_o`+`pe_pq_hat` (`pac_pq`) | 2 components; Check B REPRODUCED 88.55 % | **SUBST**; live comparator, best-tested block |
| 3 | `pac_expectation_pac_ib_m` | :2392-2396 | frozen `h_pac_ib_m_*`, **LIVE** | `pac_expectation_pac_mining` | **simple** target, `kind dl`; Check B 100.0 % | **SUBST**; live comparator |
| 4 | `pac_expectation_pac_ib_nm` | :2223-2227 | **`kappa_pac_ib` analytic**; h-vector DORMANT | `pe_ibnm_o`+`pe_ibhat` | h-vector form | ⚠ **form divergence**; no acceptance test |
| 5 | `pac_expectation_pac_ih` | :2156-2174 | **`kappa_pac_ih` analytic**; h-vector DORMANT *and retired for wrong sign* | `pe_ih_o`+`pe_ih_hat` | h-vector form | ⚠ **form divergence**; no acceptance test |
| 6 | `pac_expectation_pac_n_nm` | :2234-2249 | **`kappa_pac_n` analytic**; h-vector DORMANT | `pe_n_o`+`pe_n_hat` | h-vector form | ⚠ **form divergence**; no acceptance test |
| 7 | `pv_yh` (β=0.95, 15 legs) | :2751-2756 | belief literal; **LIVE** via `c_hat` (`a_c_yh·a_c_pv` both 1) | **`AU_PV_YH`** | the 15-leg literal **ported verbatim**, reproduced to 4.899e-13 | **PARTIAL — the one exact PV port** |
| 8 | `pv_i` (κ₁₀=0.97, 15 legs) | :2820-2827 | belief literal + 1:1 `ibar` | `AU_I10Y_GAP` | **40-quarter flat EH average off the PERCEIVED policy AR**, weights 0.4854 / **0.0000** | **SUBST — different operator, different law** |
| 9 | `pv_i_uip` (β=0.92, 16 legs) | :2863-2866 | belief literal, rate **differential** | ⛔ **none** | `au_s_uip*AU_I10Y_GAP`, an own estimate (0.3400) on a different object | **ABSENT** (`financial.mod:290-297` discloses it) |
| 10 | `pv_u_gap` (β=0.98, 14 legs) | :2686-2691 | belief literal; read by `pi_w` (R0/R2) | `au_w_slack*AU_U_GAP(-1)` | **1 of 14 loadings** | **SUBST — 1-state reduction** |
| 11 | `pv_r_lh_gap` (β=0.95, 14 legs) | :2758-2761 | belief literal; **only reader `alpha_c_r = 0`** | ⛔ none | — | **correctly ABSENT — it is inert in production** |
| 12 | `pv_u_gap_mce` + `pv_anchor_ugap` | :2694-2698 | R1-only forward jumper | ⛔ none | — | ABSENT (see §2) |
| 13 | `pv_anchor_i` / `_uip` / `_rlh` (ρ=0.995) | :2825/:2867/:2764 | R1/R2-only cycle anchors | ⛔ none | — | ABSENT (see §2/§6) |

---

## 2. MCE — is the PF transform a faithful analogue of REGIME=1?

### 2.1 The recursion itself: form-exact, discount-exact

`build_joint_mce.m:143-146` emits, per host:

```
PE_MCE_<host> = (1-<ec>)*<beta>*PE_MCE_<host>(+1) + <ec>*(<TARGET> - <TARGET>(-1));
```

against production's `pac_expectation_pac_c = -(b0_c - 1)*beta_pac*pac_expectation_pac_c(+1) + b0_c*(c_hat - c_hat(-1))`
(`au_pac.mod:2125`) and its five siblings (`:2157`, `:2205`, `:2224`, `:2235`, `:2393`). `[stated]`
`beta` is **read** from `model_object.json`'s `beta_pac` = 0.98, never typed
(`build_joint_mce.m:104`, asserted in `pf_phase2_report.txt`). `[stated]`

Speeds match production exactly: `au_ecm_pac_consumption = 0.2006` = `b0_c`;
`au_ecm_pac_ih = 0.5397` = `b0_ih`; `au_ecm_pac_binv = 0.096` = `b0_ib`;
`au_ecm_pac_n = 0.5034` = `b0_n`; `au_ecm_pac_pq = 0.2577` = `b0_pQ`;
`au_ecm_pac_mining = 0.1269` = `b0_ibm` (`model/consumption_joint.mod:1028,1285,1187,1352,1411,1149`
vs `model_facts.py`). `[stated]`

**Verdict on the transform proper: faithful, and generated rather than hand-copied, which is the
right doctrine.** The parse is shape-driven and errors rather than shipping a host with no
expectation (`build_joint_mce.m:98-123`). `[stated]`

### 2.2 What happens to the `kind ll` components — no double-count, but a *content* asymmetry

Under the transform the `pe_*` equations are left in place as reporting-only and every expectation
term is stripped from the host by name before `PE_MCE_*` is spliced in
(`build_joint_mce.m:132-139`; `pf_phase2_report.txt` records 6/2/3/3/3/3 terms replaced per host).
So there is **no double-counting**: the `ll` content is not added twice. `[stated]`

The `ll` content is not *lost* either, because the composite target `AU_*_TARGET` contains the gap
components and the recursion runs on `Δ(that target)`. `[stated]` That is exactly production's
construction, where `Δc_hat` carries the gap content.

There is, however, a real asymmetry that the twin's own §6.2 report names: under backward, the
host's expectation weights are the **belief** target's (`au_c_tw_i`, `au_c_tw_pi`, `au_c_tw_yh`,
`au_c_tw_tau`), while its EC term reads the **live** target `AU_HH_TARGET`. Under MCE the recursion
runs on the **live** target only, so the belief/live split — production's own Zimic split — silently
disappears in the forward regime. Production has the same property (REGIME=1 drops the h-vector and
runs on live `c_hat`), so it is faithful; but it means the twin's two regimes differ in *which
target object* drives the expectation, not only in *how* it is formed. `[inferred]`

### 2.3 ⚠ The trending target breaks growth neutrality under MCE — and the two regimes sit on different balanced paths

This is the substantive MCE finding.

In steady growth with `Δtarget = g`, the recursion's fixed point is

  `PE* = ec·g / (1 − (1−ec)·β)`

which is exactly what `pf_termpe.m:12-14` computes and `pf_phase2_report.txt`'s terminal table
tabulates (`AU_HH_COR` ec 0.2006, g 5.560e-3 ⇒ PE* 5.150e-3; check: 0.2006×0.005560/0.216588 =
5.1494e-3 ✓). `[stated]`

Under the **backward** regime, Dynare's `cc` is constructed precisely so that the host's long-run
target-minus-level gap is **zero** when the target grows at g. Under **MCE** it is not: the host's
BGP condition `g = ec·κ + Σar·g + PE` gives

  `κ = [ g·(1 − Σar) − PE ] / ec`,     κ ≡ (TARGET − log X) at BGP

which vanishes only at β = 1. At β = 0.98 it does not. Working the arithmetic from the twin's own
tabulated `ec`, `g`, `PE*` and the joint model's AR lags: `[inferred]`

| host | ec | Σar | g (/q) | PE* (MCE) | κ under MCE |
|---|---|---|---|---|---|
| AU_HH_COR | 0.2006 | 0.0100 | 5.560e-3 | 5.150e-3 | **+0.18 %** |
| AU_IB_M | 0.1269 | 0.0742 | 5.560e-3 | 4.888e-3 | +0.20 % |
| AU_IB_NM | 0.0960 | 0.4400 | 5.560e-3 | 4.679e-3 | **−1.63 %** |
| AU_IH | 0.5397 | 0.2910 | 5.560e-3 | 5.467e-3 | −0.28 % |
| AU_N | 0.5034 | 0.2391 | 5.560e-3 | 5.453e-3 | −0.24 % (−0.51 % at the true drift, §2.4) |
| AU_PQ_NM | 0.2577 | 0.3037 | 1.181e-2 | 1.117e-2 | **−1.14 %** |

(AR lags from `model/consumption_joint.mod:1029,1151,1190-1191,1293,1361,1446`.) `[stated]` for the
inputs, `[inferred]` for κ.

Production is immune because its targets are stationary: `Δc_hat` has mean zero, so PE\* = 0 and
κ = 0 in **both** its regimes. `[inferred]` The twin therefore has a property production does not:
**its R0 and PF baselines are not the same balanced path.** Worked for consumption, the backward
expectation at BGP is `pe_ocor(BGP) + cc·g + Σw·pe_ll(BGP)` =
`(0.006062 + 0.02208×0.00556) + 0.07188×0.00556 + 1.88e-5` ≈ 6.604e-3 (constants from
`consumption_joint.mod:1132` and the `h_pac_consumption_component*_constant` block), against
PE\* = 5.150e-3 — a difference of 1.45e-3, i.e. a **≈1.3 log-percentage-point** difference in the
equilibrium target-minus-level gap between the two regimes. `[inferred]`

Two caveats that keep this honest: (i) the twin has no exact BGP (§1.-72), so "at BGP" means "on the
2T = 400 no-shock path where `pf_phase2`'s four-window table shows dTARGET flat to 0.09 relative";
(ii) IRFs difference a shocked run against a **same-regime** baseline, so this wedge largely cancels
out of the reported IRFs. It does not cancel out of level comparisons, out of the terminal-condition
machinery, or out of any future R0-vs-PF baseline claim — and **nothing in the twin measures it**.

### 2.4 ⚠ The terminal-condition classifier admits only two drift rates, and employment needs a third

`pf_termpe.m:149` classifies each host's drift by snapping it to the nearer of exactly two rates:
`gR` (AU_ELS_L's real BGP drift, 5.560e-3) or `gN = gR + au_pi_ss/100` (1.181e-2), and asserts only
that the distance is under `0.45 × gap`. `[stated]`

`AU_N`'s observed drift is **3.810e-3** — the twin's own four-window table gives
`AU_NSTAR_L 3.810e-3 / 3.810e-3 / 3.810e-3 / 3.810e-3` and `g_tail 3.813e-3` — but it is snapped to
`gR = 5.560e-3` at "distance 0.622, unambiguous". `[stated]` A headcount host in a model with
labour-augmenting technical progress grows at population/participation, **not** at effective labour
supply; 3.810e-3 is a legitimate third BGP rate, not noise. The consequence is a terminal PE\* of
5.453e-3 where the consistent value is `0.5034×0.003810/0.5133 = 3.736e-3` — **46 % too high** —
and an employment-level wedge of −0.51 % rather than −0.17 %. `[inferred]`

The report even prints the discrepancy (`g 5.560e-03  g_tail 3.813e-03`) and the tightest-margin
line names AU_N — but the verdict column reads "unambiguous", because the classifier is asking
"REAL or NOMINAL?" and the right question is "which of the model's several trend rates does this
target follow?".

### 2.5 ⚠ Under "MCE", the term structure, the exchange rate and the wage curve are all still backward

`build_joint_mce.m` rewrites **PAC hosts only** — the parse requires
`diff(log(X)) = ec*(TARGET(-1)-log(X(-1))) … + <expectation term>` (`:98-117`). `[stated]`
Everything else keeps its backward form. The twin's own §6.3 exhibit measures the consequence and
labels it a design statement:

| object | production R1 | twin PF | twin R0 |
|---|---|---|---|
| 10y impact, +100bp at k=1 | +0.2753 pp ann | **+0.4854** | **+0.4854** |
| 10y impact, k=8 | (declines to +0.1478 by k=16) | **+0.0000** | +0.0000 |
| `s_gap` impact, k=8 | anticipates | **+0.0000** | +0.0000 |
| `s_gap` peak | −1.750 % | **−0.1287 %** | −0.1267 % |

(`pf_e2_e3_report.txt` E3 impact table; `CURRENT_IRF_PINS.txt:202,280`.) `[stated]`

So: **the twin's "MCE" regime has a term structure and an exchange rate that are bit-for-bit the
same as its backward regime**, and neither anticipates a dated shock. Relative to ECB-(RE)BASE full
MCE — where the yield curve is forward-looking and the UIP condition is the paper's own headline
channel (WP2965 §2.1) — this is a **defect of scope**, and the twin says so. It is also the reason
the twin's regime fan is generated entirely by six real-side blocks (§4).

Three sub-points worth separating:

- **The 10y operator is wrong in *both* twin regimes, independently of MCE.** `AU_I10Y_GAP =
  au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1)` with `au_i10y_i0 = 0.4854053821887996`,
  `au_i10y_i1 = 0` (`blocks/financial.mod:276`; `model/consumption_joint.mod:1243-1244`). `[stated]`
  Those weights are a **flat 40-quarter average of a perceived AR at `au_taylor_rho = 0.9576`
  with the rule's two reaction legs deliberately excluded** (`blocks/financial.m:28,38`). `[stated]`
  Production's `pv_i` is instead a **geometric PV at `kappa_10 = 0.97` over the belief VAR's own
  transition matrix Φ**, which *does* contain the belief rule's reaction to slack
  (`dynare/aux/build_pv_var.m:5,45`). `[stated]` Check: a flat-40 average of 0.9576^h is
  `(1−0.9576⁴⁰)/(40×0.0424) = 0.486`, matching 0.4854 to three digits — the coefficient *is* the
  no-reaction assumption. `[inferred]` A geometric PV at 0.97 over the same AR would give
  `0.03/(1−0.97×0.9576) = 0.422`. Production's realised R1 10y is +0.2753 pp because the *model-consistent*
  rate path reverts far faster than a no-reaction AR. So the twin's 10y overshoots production's R1
  by **1.76×** and its R0 by **9.3×** (+0.4854 vs +0.052 @Q2, `CURRENT_IRF_PINS.txt:14`). `[inferred]`
- **`au_i10y_i1 = 0` exactly** is a declared-and-weightless channel (`model/consumption_joint.mod:1244`) —
  Check J's class, on the twin side. It is a consequence of the perceived rule being AR(1); harmless,
  but it should carry a verdict rather than sit unremarked. `[stated]`
- **UIP is absent, not merely backward.** `au_s_uip = 0.3400358480286984` on `AU_I10Y_GAP` is the
  twin's **own estimate on a different object**; `financial.mod:290-297` records that loading
  `AU_I10Y_GAP` into the UIP leg once already flipped the ruled §11.1 10y sign, and that
  `alpha_s_rlong` "is STILL NOT PORTED". `[stated]` So the twin has neither production's
  `pv_i_uip` (belief) nor its forward form.

### 2.6 The `omega_pibar = 0` deviation — currently OFF, and the reason it exists is a real finding

`ANCHOR_DEFAULT = false` in `build_joint_mce.m:87`, and `pf_phase2_report.txt` confirms "anchor
override OFF: `au_omega_pibar` keeps production's 0.30 in the forward variant". `[stated]` So the
committed forward twin is **not** deviating from production on this coefficient today; the override
is reachable only via `DD_TWIN_ANCHOR0=1`.

The reason it was built is nevertheless a genuine result about the twin's nominal block:
`build_joint_mce.m:69-84` records that at `au_omega_pibar = 0.30` the no-shock 2T = 400 path has
realised inflation starting at 1.12 %/q, overshooting the 0.625 target and still falling at 0.149
by Q392, with `AU_PQ_TARGET`'s four-window drift spread 1.51 against 0.00–0.05 for the other five
hosts. `[stated]` The current `pf_phase2_report.txt` shows that spread has since fallen to **0.03**
for `AU_PQ_NM`, with the anchor drifting only −0.0059 %/q over 400 quarters. `[stated]` Two
readings are possible — the pathology was fixed by intervening ports, or the measurement moved —
and nothing says which. The override's justification block in `build_joint_mce.m` is a *live
comment quoting stale measurements*, which is exactly the class `CLAUDE.md` warns about for
instrument-resident justifications.

### 2.7 The deleted auxiliaries

The audit brief says 41; the current run says **60 dropped**, 64 MCE-only (6 PE states + 58
renumbered), 66 reconstructed (`pf_phase2_report.txt` LEG A). `[stated]` 41 was the §1.-80 vintage
(`build_joint_mce`'s own §1.-80 note). The mechanism is understood and handled: Dynare numbers
auxiliaries by equation index, the transform adds equations, so the same object has a different
name in the two models, and `pf_map_twin` reconstructs from the MCE model's own
`dynamic_set_auxiliary_series`. **3 of the 8 name-shared auxiliaries had a *different value* under
the MCE model's own definition** — counted, not assumed. `[stated]` This is well handled; the only
residue is that the rb3a probe's K2 leg still scores `false` on a count comparison it cannot pass
by construction (lead auxiliaries are not reconstructable from history), which the report itself
says is correct behaviour. `[stated]`

### 2.8 Could Dynare's native `pac_model(... model_consistent_expectations ...)` replace the hand transform?

**The option exists in Dynare 7.0** — `model_consistent_expectations` appears in
`matlab/write_expectations.m`, `matlab/+pac/initialize.m`, `matlab/+pac/+update/parameters.m` and
`matlab/+pac/+mce/parameters.m`. `[stated]` `+pac/+mce/parameters.m` builds the MCE α-polynomial
via `buildGmatrixWithAlphaAndBeta(params)` from `[ec; ar...; discount]` and — importantly — it
**still applies the growth-neutrality correction under MCE** (the `growth_neutrality_param_index`
branch runs identically for the MCE case). `[stated]`

That is the decisive point for §2.3: **Dynare's own MCE keeps the GN correction; the twin's hand
transform deletes it.** `build_joint_mce.m:132-139` strips terms matching
`growth_neutrality_correction` along with the `pe_*` terms. `[stated]` So the hand transform is a
faithful port of *production's* REGIME=1 (which has no GN term in the recursion because it needs
none in gap space) but is **not** the family's MCE for a trending target.

What switching to native MCE would need:
1. A **stochastic** solve. `+pac/+mce` writes the expectation as a finite α-weighted sum of leads
   of the target, which Dynare solves in the ordinary perturbation loop — that reintroduces the
   BK/determinacy requirement the PF route was chosen to avoid (§1.-68(c) accepted the loss of the
   uniqueness certificate precisely to escape it). `[inferred]`
2. `model_consistent_expectations` support for **composite `pac_target_info` targets**. I did not
   verify this works — `+pac/+mce/parameters.m` reads `pacmodel.components` in the GN branch, which
   is suggestive but not proof, and `pac.print` is already known to crash on a composite target
   (`print_expectations.m:442`). This is a **Phase-0-style probe**, not an assumption. `[inferred]`
3. A per-block `kind`/`growth` declaration that is already there, and the same discount 0.98.
4. It would **not** solve the financial/UIP problem (§2.5): `pac_model` covers PAC hosts only.

**Recommendation:** keep the PF route as the primary (it is the family configuration —
`SCOPING_pf_mode.md` quotes WP2965 and FR-BDF wp736 §6.1.2 that *both* solve MCE deterministically),
but run native `model_consistent_expectations` on **one block** as a cross-check that the hand
recursion and Dynare's α-sum agree — the same discipline the h-vector mint already gets from
WALL 5.

---

## 3. HYBRID — does one exist in the twin? (No.) What should it be?

**No twin hybrid exists.** `dd_twin/parity/pf_monetary_irf.m:11` states it flatly: *"the twin has no
hybrid regime"* — production's R2 is read from the pin file and reported as context only, never
walled. `[stated]` I searched `dd_twin/` for any hybrid build path and found none. `[assumed-absent]`

Worse than absent: **the twin's PF regime is the mirror image of production's R2.** Production
REGIME=2 = *financial forward, real side backward*. The twin's PF = *real side (6 PAC hosts)
forward, financial backward*. Neither twin regime maps to any production regime other than
approximately R1-minus-the-financial-block. `[inferred]`

### 3.1 What production REGIME=2 actually is — and one of its three objects is inert

`au_pac.mod:56-61` sets `PVMODE_i = PVMODE_iuip = PVMODE_rlh = 1`, everything else 0. `[stated]`
But `pv_r_lh_gap` has **exactly one reader** — `alpha_c_r*pv_r_lh_gap` at `:2134` — and
`alpha_c_r = 0` (compiled, `:1251`, a CLOSED register item). `[stated]` So production's HYBRID is
operationally a **two**-object regime (`pv_i`, `pv_i_uip`), and the third forward jumper plus its
`pv_anchor_rlh` companion are carried into the BK determinacy problem for nothing. `[inferred]`

### 3.2 The twin's correspondents, object by object

| production R2 forward object | twin correspondent today | what a twin hybrid would need |
|---|---|---|
| `pv_i` = geometric PV of `i_gap` at κ₁₀ = 0.97 over the belief VAR, + 1:1 `ibar` | `AU_I10Y_GAP`, flat-40 EH over the **perceived** AR (no reaction) | replace with **R-B3(a) Form A** — already built: `AU_I10Y_GAP = (1/40)·Σ_{h=0}^{39} AU_I_GAP(+h) + res_AU_I10Y` (`build_joint_mce.m:150-162`) |
| `pv_i_uip` = PV of the AU−US rate **differential** at β = 0.92 | ⛔ nothing; `au_s_uip*AU_I10Y_GAP` is a proxy on a different object | build `AU_PV_I_UIP` on `(AU_I_GAP − AU_I_US_GAP)`; `AU_I_US` exists and is PORT-graded but recorded INERT (`coverage_map_pin.txt:371`) — its **only** production reader is `pv_i_uip`, so the two land together or not at all |
| `pv_r_lh_gap` | ⛔ nothing | ⛔ **nothing needed** — inert in production (§3.1). Record the verdict; do not build it |

**So the twin hybrid is one line plus one small object.** `build_joint_mce.m` already has the
`opts.fin` switch that does the 10y half. A twin hybrid = **`opts.fin = true` with the PAC-host
rewrite skipped** — a third generator mode, perhaps 20 lines, on machinery that already exists.
That it does not exist is a scope decision, not a technical obstacle. `[inferred]`

### 3.3 ⚠ The R-B3(a) "permanent" stance now rests on a stale instrument leg

This is the sharpest finding in the audit. Register §1.-101 records R-B3(a) as
"**BUILT, MEASURED AND KILLED AT K6 (LEG C 1.510e-03 > 1e-3); OPTION (b) IS THE PERMANENT STANCE**".
`[stated]` The current tracked run (`dd_twin/probes/rb3a_probe_report.txt`, stamp 2026-09-02
16:50:42) reads:

| rung | 2026-08-22 (the kill) | 2026-09-02 (current) | wall |
|---|---|---|---|
| K1 compile | true | true (`orig_maximum_endo_lead` 39, 38 lead auxiliaries) | — |
| K3 seed solve | 6.978e-16 | **2.261e-15** | 1e-10 ✓ |
| K4 PESTAR fixed point | 9.692e-16, 17 iters | **1.298e-15, 2 iters** | 1e-10 ✓ |
| K5 LEG B | 7.114e-16 | **9.098e-16** | 1e-10 ✓ |
| **K6 LEG C** | **1.510e-03 ✗** | **6.881e-08 ✓** | **1e-3, unwidened** |
| P-E1 10y impact toward certified | +0.4020 | **+0.4797** | pass |
| P-E2 anticipation for k>1 | pass | pass (0.4797 → 0.3782 over k = 1..16) | pass |
| §11.1 10y rises on tightening | pass | pass | pass |
| `fx_ok` | pass | pass | pass |
| **verdict token** | KILL at K2 | **"RB3A PROBE: KILL at K0"** | — |

`[stated]` **The current kill is at K0**, whose failing leg is *"the generator is INERT when OFF:
`consumption_joint_mce.mod` byte-identical to the pre-extension tracked file (`before/model/`):
false"* — a comparison against a **2026-08-22 archived snapshot** that the intervening port
(coverage 121 → 146, roughly forty landed stages) has necessarily invalidated. `[stated]` Every
economic and numerical leg passes; the kill criterion that actually mattered, K6 LEG C, passes by
**four orders of magnitude**. `[inferred]`

The report also carries its own correction of §1.-101's *attribution* — §1.-108 measured that
removing the drifting policy gap made LEG C eight times worse (1.240e-02), so the kill was
numerical (a residual-carry cost of 10⁴–10⁵ at the PESTAR fixed point), not structural. `[stated]`
The shipped baseline is now `res_carry = 'none'` for this probe, which is precisely the
configuration under which K6 passes.

⇒ **A "permanent design stance" is standing on (a) an attribution its own report says is struck and
(b) a K0 leg that a stale archive fails.** That is the repo's own dominant failure mode — a
superseded instrument that still runs — wearing an unusually well-documented hat. It should be
re-adjudicated by the principal, not silently flipped; but it should not go on being quoted as
"measured and killed".

---

## 4. The regime ordering: ECB-(RE)BASE, production, and the twin

### 4.1 The three fans, on a 100bp tightening

| | backward | + financial/UIP MCE | full MCE | spread |
|---|---|---|---|---|
| **ECB-(RE)BASE GDP trough** | −0.66 | −0.50 | −0.44 | 33 % — monotone dampening |
| **ECB-(RE)BASE GDP-deflator infl.** | −0.115 | −0.11 | −0.07 | −39 % under MCE |
| **Production, `ln_Q` trough** (pin :276) | **−0.6359** | **−0.7006** (R2) | **−0.5991** (R1) | 15.7 % — **non-monotone**, HYBRID deepest |
| **Production, `pi_au`** (pin :17, :123, :199) | −0.0748 | −0.0750 | **−0.0951** | **+27 % under MCE — wrong direction** |
| **Twin, GDP trough** | **−0.7771** (R0) | ⛔ no regime | **−0.3626** (PF) | **53 % — monotone dampening** |
| **Twin, `pi` (%/q)** | **−0.0314** | ⛔ | **−0.0104** | **−67 % under MCE — right direction** |

(Twin numbers: `pf_e2_e3_report.txt` E2 tables, SR column. ECB numbers:
`research/comparators/ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md` §2.) `[stated]`

**The twin's ordering is ECB-shaped where production's is not.** MCE is shallower on GDP (0.467×
backward), and the inflation response *falls* under MCE (0.331× backward) — both the family
direction. Production's GDP fan is non-monotone (HYBRID deepest) and its inflation response *rises*
under MCE.

⚠ **A correction to the comparison document, which is a vintage behind.** Its §2.1 states AUSPAC's
GDP trough fan as "VAR −0.362 / HYBRID −0.376 / MCE −0.354, spread 4 %, ~8× too compressed". The
authoritative pin (`CURRENT_IRF_PINS.txt:276`, 2026-08-20, two days later) gives **−0.6359 /
−0.7006 / −0.5991, spread 0.1015 pp = 15.7 % of the mean** — so the compression against ECB's 33 %
is roughly **2.1×, not 8×**. The *qualitative* findings (D1 sign reversal, D2 compression) survive;
the multiplier does not. `[inferred]` Per `CLAUDE.md`'s taxonomy, treat that document's numbers as
pointers, not values.

### 4.2 Why the twin fans the way it does — the diagnosis is a short list

The fan is generated **entirely by the six PAC hosts**, because those are the only objects
`build_joint_mce` touches. Everything else is bit-identical between R0 and PF. The evidence is in
the twin's own tables: `[stated]`

| object | twin R0 | twin PF | moved? |
|---|---|---|---|
| `i_10y` impact | +0.4854 pp ann | +0.4854 | **no** |
| `s_gap` peak | −0.1267 % | −0.1287 % | ~no (1.6 %, and only via the real side) |
| `i_gap` impact | +0.2500 | +0.2500 | no |
| `ln_C` peak | −1.3258 % | −0.4683 % | **yes, 0.353×** |
| `ln_IB` peak | −3.7923 % | −2.1079 % | **yes, 0.556×** |
| GDP peak | −0.7771 % | −0.3626 % | **yes, 0.467×** |
| `u_gap` peak | +0.1674 pp | +0.0418 pp | **yes, 0.250×** |
| `pi` peak | −0.0314 %/q | −0.0104 %/q | **yes, 0.331×** |

Four mechanical reasons the twin's fan looks ECB-like and production's does not:

1. **The twin's financial block is regime-invariant, so it cannot generate production's D1
   reversal.** Production's HYBRID-deeper-than-VAR result is entirely a long-rate story: its
   backward 10y is +0.052 pp @Q2 (essentially nothing, and negative through Q8 per the comparison
   doc) while its forward 10y is +0.26–0.28 pp on impact, so switching the financial block forward
   *raises* financing costs and deepens the trough. `[stated]` The twin has +0.4854 in both regimes,
   so that step does not exist for it. Its ordering is ECB-shaped **by omission**, not by
   reproducing ECB's mechanism.
2. **The twin's forward damping is real MCE damping and it is too strong.** 0.467× against
   production's R1/R0 of 0.942 (`−0.5991/−0.6359`) and ECB's 0.67 (`−0.44/−0.66`). `[inferred]`
   The likely cause is that the twin's *backward* side is over-strong rather than its forward side
   being weak: twin R0 GDP −0.7771 vs production R0 −0.6359 (1.22×), against twin PF −0.3626 vs
   production R1 −0.5991 (0.61×). So the twin over-shoots backward and under-shoots forward, and
   the ratio compounds both errors. `[inferred]`
3. **The inflation direction difference is a wage-curve difference, and it is the one place the
   twin's simplification helps by accident.** Production's R1 nominal doubling is attributed in
   the comparison doc to `kappa_w · pv_u_gap_mce`, whose full-MCE object was measured at 3.27× the
   belief literal, so switching the wage curve forward *amplifies* the disinflation. `[stated]`
   The twin has **no** `pv_u_gap_mce` — its wage curve reads `au_w_slack*AU_U_GAP(-1)` in both
   regimes — so no amplification occurs and the inflation response simply follows the (damped)
   real side down. The twin therefore gets the ECB *direction* for the ECB's *reason* (weaker real
   response ⇒ weaker inflation response), while having none of the ECB's forward wage machinery.
   `[inferred]`
4. **FX is 10× too small in both twin regimes** (−0.13 % vs production's −1.32/−1.75 %), so the
   expenditure-switching and import-price channels contribute almost nothing to either regime's
   trough. `[stated]` This is the `pv_i_uip` absence plus `au_s_uip` being an own estimate on a
   different object (§2.5).

---

## 5. Defects

Ordered by consequence within each model. Each is a claim about code, with a line.

### Production

**P1. `pv_u_gap`'s stated purpose is falsified by the compiled model, in the one regime it was
written for.** `au_pac.mod:2686-2690` reads: *"ALWAYS the belief-VAR literal (all regimes since
2026-08-14): the i_10y counter-cyclical premium reads THIS object in every regime, so
`chi_i10y_pv=4.00` [superseded] (the comment's own number) keeps its calibration space (the belief VAR) under full-MCE."* But
`chi_i10y_pv = 0` (compiled, assigned `:1331`), as `:2835`'s own comment states. So under REGIME=1
`pv_u_gap` is a 14-state belief-VAR equation whose only live reader is multiplied by zero — a dead
equation carrying a live justification. Check E cannot see it (the comment asserts the *opposite*
of "feeds nothing live"); Check J §1 sweeps for weightless *states within* a vector, not for a
vector whose consumer's coefficient is zero. `[stated]`

**P2. `pv_r_lh_gap` is inert in every regime, and it costs REGIME=1/2 two forward jumpers.** Its
only reader is `alpha_c_r*pv_r_lh_gap` at `:2134`, and `alpha_c_r = 0` (`:1251`). `[stated]` In
R1/R2 it is a forward jumper plus its `pv_anchor_rlh` companion (`:2763-2765`), i.e. two extra
lead-carrying equations in the BK problem for zero economic content. Production's HYBRID is
therefore a two-object regime described as a three-object regime. `[inferred]`

**P3. A stale comment inside the forward `s_gap` branch.** `au_pac.mod:2887` (COMFX block) reads
*"(undifferenced: this branch carries no `rho_s*s_gap(-1)` term)"*, but the 2026-08-18 symmetric
re-spec restored `rho_s*s_gap(-1)` to exactly this branch — the line immediately above it
(`:2886`) begins `s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip …`. `[stated]` Latent (COMFX = 0),
but it is a wrong statement about the code it sits inside.

**P4. Cosmetic-but-avoidable: one of six MCE recursions is written differently.**
`:2125` is `-(b0_c - 1)*beta_pac*…` where `:2157/:2205/:2224/:2235/:2393` are `(1 - b0_*)*beta_pac*…`.
Algebraically identical; it is the kind of asymmetry that defeats a text-based guard. `[stated]`

### Twin

**T1. Three of six PAC hosts carry an expectation form production has retired, with no acceptance
test.** §1.1(3) above. `ib_nm`/`ih`/`n_nm` are excluded from the Check B ratchet by
`aux/belief_fidelity_pin.txt:10-16` — "these three have NO acceptance test" — while the pilot
gate's WALL 5b headline reads as if all six reproduce production. The `ih` case is the sharpest:
the twin ports a vector production itself measured as **wrong-signed** (`au_pac.mod:2166`).
`[stated]`

**T2. The MCE transform deletes the growth-neutrality correction on a *trending* target.**
`build_joint_mce.m:132-139` strips `growth_neutrality_correction` terms along with `pe_*`. That is
correct for production's gap-space REGIME=1 and **incorrect for the family**: Dynare's own
`+pac/+mce/parameters.m` retains the GN correction under `model_consistent_expectations`, and
ECB-MC's construction "runs the present-value operator on a bounded gap by construction". `[stated]`
The measurable consequence is §2.3's per-host BGP level wedges — up to **−1.63 %** (business
investment) and **−1.14 %** (the price level) — none of which is measured anywhere. `[inferred]`

**T3. The terminal-condition classifier has only two BGP rates and employment needs a third.**
`pf_termpe.m:149` snaps every host's drift to `gR` or `gN`. `AU_N`'s target drifts at 3.810e-3
(the twin's own four-window table) and is pinned at 5.560e-3, making its terminal PE **46 % too
high**. The report prints both numbers on adjacent lines and calls the classification
"unambiguous". `[stated]`/`[inferred]`

**T4. The R-B3(a) "permanent" kill is a stale-archive kill.** §3.3. Every substantive rung passes;
K6 LEG C reads 6.881e-08 against an unwidened 1e-3 wall; the token says "KILL at K0" because a
2026-08-22 `before/model/` snapshot is no longer byte-identical to the regenerated MCE model after
~40 landed port stages. `[stated]`

**T5. The `omega_pibar` override's justification is a stale measurement living inside the
instrument.** `build_joint_mce.m:69-84` cites `AU_PQ_TARGET` four-window drift spread **1.51**;
the current `pf_phase2_report.txt` measures **0.03** for the same object. `[stated]` The override
is OFF, so nothing is wrong in the model — but the reason for its existence no longer reproduces,
and no prose sweep reaches a comment inside a generator (`CLAUDE.md`'s own §1.-270 lesson).

**T6. The twin's 10y expectation operator excludes the policy rule's reaction legs, in every
regime.** `blocks/financial.m:38` states the exclusion; `au_i10y_i0 = 0.4854` is arithmetically
the flat-40 average of `0.9576^h`. `[stated]`/`[inferred]` Production's `pv_i` runs the PV over the
belief VAR's **full** transition Φ, reaction included (`build_pv_var.m:45`). The result is a 10y
that overshoots production's R0 by 9.3× and its R1 by 1.76×, and that cannot fan across regimes.

**T7. `au_i10y_i1 = 0` exactly** — a declared, wired, weightless channel
(`model/consumption_joint.mod:1244`). Benign (the perceived rule is AR(1)) but unverdicted.
`[stated]`

**T8. Two GN corrections are negative** (`ih` −0.0069, `n` −0.0015), meaning `Σar + d > 1` for
those hosts. Legal, but unflagged, and it is the signature of an EC speed / companion mismatch —
the same family of problem the `ih` mint's `b0_ih 0.2974 vs live 0.5397` discount mismatch already
caused once (`belief_fidelity_pin.txt:15`). `[stated]`/`[inferred]`

**T9. Timing seam G23, still open.** The twin's live target reads its pre-existing gap legs
**contemporaneously** where production's `c_hat` lags every regressor
(`blocks/consumption.mod:105`, `:686-688`). Under the PF transform, `Δ(target)` therefore mixes
contemporaneous and lagged components in a way production's `Δc_hat` does not. Raised in the twin,
not closed. `[stated]`

---

## 6. What it would take

### 6.1 Backward / ECB-BASE VAR analogue — closest to defensible today

| # | step | cost | why |
|---|---|---|---|
| B1 | Build the **live** comparator for `ib_nm`/`ih`/`n_nm`: recompute production's expectation from `kappa_pac_*` at the live `b0_*` and score the twin's h-vector against **that**, not against the dormant literal. The route is already named in `belief_fidelity_pin.txt:17-19` ("recompute the comparator from production's compiled values at the live `b0_*`, read-only"). | 1 instrument, MATLAB-free if it reads `model_object.json` | closes the largest untested surface in the backward regime — 3 of 6 blocks |
| B2 | Re-mint `ih`'s design2 companion at the **live** `b0_ih = 0.5397`, not 0.2974. | one parameter, one re-mint | the 2.58× "overshoot" was this discount (`belief_fidelity_pin.txt:15`); it also very likely moves the −0.0069 GN correction back above zero |
| B3 | Restore the missing `pv_u_gap` loadings to the twin's wage curve, at minimum `b_yhat_nm` (−0.016876, 26.7 % of the own-state loading). Either port the vector, or state the omission as a measured cost. | small | the twin's wage curve currently has no output-gap slack channel |
| B4 | Give the twin a Check-J analogue over the **minted** h-vectors (not only over the target's component weights, which WALL 6 covers). `au_i10y_i1 = 0` and the exactly-zero entries in `pe_ocor` should each carry an `EXPECTED`/`OPEN` verdict. | small | Check J's own pattern, applied one level down |
| B5 | Split the pilot gate's WALL 5b headline into "reproduces the frozen literal" and "reproduces production's live expectation term". They are different claims and only the first is currently true for all six. | wording | a gate line that overstates is how a wrong number gets quoted with confidence |

**On re-minting the h-vectors from an Australian-data companion VAR (the ECB-MC route):** ECB-MC
estimates one **shared** core forecasting state and appends, per block, the block's own target growth
and its own GN variable (`ECBMC_APPENDIX_E_F_REFERENCE.md:8-12`). The twin already has the shared-core
architecture (`blocks/belief_core_eqns.inc`, M3 Stage C), so the structural move is done; what is
copied rather than estimated is the *parameter values*. Doing this properly would mean:
- **What it buys:** the twin's expectations would be conditioned on Australian forecasting
  relationships rather than on production's calibrated belief laws, which is the only way the twin's
  IRFs could ever be *better* than production's rather than merely equal to them; and it removes the
  circularity in which the twin's acceptance test is agreement with the model it is replacing.
- **What it costs:** the WALL 5/5b bit-level bijection **dies immediately** — it is a test of
  "did you copy correctly", and once the companion is re-estimated there is nothing to copy. Every
  parity leg would move. The `pv_*` literals would need re-minting from the new Φ
  (`build_pv_var.m` ports directly). `kappa_c_gn` would no longer equal the twin's GN correction.
- **When:** not before B1–B5 and not before the cutover decision. Doing it now would remove the
  only acceptance test the backward regime has while three of six blocks still lack one.
  `[inferred]`

### 6.2 Full MCE / ECB-(RE)BASE analogue — the ordered list

| # | step | why it is first/last |
|---|---|---|
| M1 | **Re-adjudicate R-B3(a).** Repair or retire the K0 leg (regenerate `before/model/` or make K0 compare the *generated diff*, which is what it actually cares about); then read the verdict off K1–K6, which currently all pass. | Everything else in this column depends on whether the 10y may become model-consistent. It is the cheapest step and it is currently blocked by an archive file. |
| M2 | With M1 green, turn `FIN_DEFAULT = true`. The twin's PF then has a forward yield curve and, through it, a forward-looking FX — ECB-(RE)BASE's headline channel. Expect the 10y impact to fall from +0.4854 toward production's +0.2753 (the probe measures +0.4797 already, and P-E1 scores it a pass). | one line; the machinery is written and tested |
| M3 | Build `AU_PV_I_UIP` on `(AU_I_GAP − AU_I_US_GAP)` at β = 0.92 and re-point `AU_S_GAP`'s UIP leg to it, retiring the `au_s_uip`-on-`AU_I10Y_GAP` proxy. `AU_I_US` already exists (`coverage_map_pin.txt:371`) and is inert precisely because this reader is missing. | the twin's FX is 10× too small; this is the single largest magnitude gap in the parity table |
| M4 | **Decide what the MCE recursion should do with a trending target.** Three options: (a) keep the GN correction under MCE, as Dynare's native MCE does — the transform would stop stripping it; (b) run the recursion on the **detrended** target `TARGET − trend` and add the trend back, putting the twin in production's gap space for the forward regime only; (c) accept the wedge and *measure and publish it* per host. Today the twin does (implicitly) none of these — it deletes the correction and does not measure the consequence. | §2.3 / T2. This is the one genuinely open *design* question in the forward regime. |
| M5 | Fix `pf_termpe`'s two-rate classifier: admit the potential-employment drift as a third BGP rate (or derive `g` per host from its own target's law rather than snapping to a global pair). | §2.4 / T3; it is a 46 % error on one host's terminal condition |
| M6 | Build a twin `pv_u_gap_mce` analogue and put the wage curve's slack term forward under PF. | This is what makes production's nominal response double; the twin cannot reproduce *or* refute that story without the object. Note it will likely make the twin's ECB-shaped inflation ordering worse — which is the point of having it. |
| M7 | Cross-check **one** block against Dynare's native `pac_model(... model_consistent_expectations ...)`, as a Phase-0-style probe (does it accept a composite `pac_target_info` target? does the α-sum agree with the m=1 recursion?). Do not migrate on the result; use it as a correctness certificate for the hand transform. | §2.8; cheap, and it is the only independent check the hand recursion can get |

### 6.3 Hybrid / ECB-(RE)BASE "backward with financial and UIP MCE" — smallest job of the three

| # | step |
|---|---|
| H1 | Add a third generator mode to `build_joint_mce.m`: `opts.fin = true`, PAC-host rewrite **skipped**. ~20 lines; both halves already exist as switches. |
| H2 | It needs M1–M3 first (a forward 10y and a forward UIP object). It needs **nothing** for `pv_r_lh_gap` — that object is inert in production (§3.1) and should be recorded as such rather than built. |
| H3 | Wall it the way `pf_monetary_irf.m` walls PF: sign on all eight legs, `fx_ok`, and the R2 column of `CURRENT_IRF_PINS.txt` as the comparator (which the exhibit already parses and prints as context). |
| H4 | The hybrid is the regime that would let the twin **test** production's D1 anomaly (financial-MCE deepening rather than dampening the trough) rather than avoid it by omission. That is its main scientific value, and it is worth more than a third IRF column. |

---

## 7. The eight most consequential findings, ranked

1. **The R-B3(a) model-consistent 10y — recorded as a permanent kill — now passes every substantive
   rung and is killed only by a stale archive comparison.** K6 LEG C reads **6.881e-08** against an
   unwidened **1e-3** wall (it was 1.510e-03 when killed); K1/K3/K4/K5, P-E1, P-E2, the §11.1 10y
   sign and `fx_ok` all pass; the verdict token is "KILL at K0", and K0's failing leg is
   byte-identity against a 2026-08-22 `before/model/` snapshot. The report also strikes §1.-101's
   own attribution. `dd_twin/probes/rb3a_probe_report.txt`. **One instrument repair away from a
   forward-looking term structure.**

2. **Three of the twin's six PAC hosts carry an expectation form production has retired, and by the
   twin's own pin file they have *no acceptance test at all*.** `ib_nm`/`ih`/`n_nm` use minted
   h-vectors; production runs `kappa_pac_ib/ih/n` (`au_pac.mod:2226`, `:2172`, `:2247`). The `ih`
   vector is the one production measured as **wrong-signed** (`:2166`). WALL 5b's headline reads as
   parity against production; it is parity against three dormant vectors.
   `dd_twin/aux/belief_fidelity_pin.txt:10-19`.

3. **Under "MCE", the twin's term structure, exchange rate and wage curve are bit-identical to its
   backward regime.** `build_joint_mce.m` rewrites PAC hosts only. `i_10y` impact is +0.4854 pp in
   *both* regimes; `s_gap` moves 1.6 %; dated shocks are not anticipated by either
   (`pf_e2_e3_report.txt` E3 impact table). Relative to ECB-(RE)BASE full MCE — whose defining
   channel is the forward yield curve — the twin's forward regime is a real-side-only MCE.

4. **The MCE transform deletes the growth-neutrality correction while running the recursion on a
   *trending* target — a combination neither production nor Dynare nor ECB-MC has.** Dynare's own
   `+pac/+mce/parameters.m` retains GN under `model_consistent_expectations`. The consequence is a
   per-host permanent target-minus-level wedge that is zero in the backward regime and nonzero
   under PF: **−1.63 %** (business investment), **−1.14 %** (price level), −0.28 % (dwelling),
   +0.18 % (consumption). Nothing measures it. `build_joint_mce.m:132-139`; `pf_phase2_report.txt`
   terminal table.

5. **The twin's ordering is ECB-shaped, but by omission rather than by mechanism, and its damping
   is ~2× too strong.** Twin GDP −0.7771 (R0) → −0.3626 (PF), ratio **0.467**; ECB 0.67; production
   0.942. Twin inflation −0.0314 → −0.0104 (**0.331×**, the ECB direction) where production's rises
   27 %. The twin over-shoots backward (1.22× production R0) and under-shoots forward (0.61×
   production R1), and it cannot generate production's HYBRID-deepest anomaly because its financial
   block does not fan at all. `pf_e2_e3_report.txt`; `CURRENT_IRF_PINS.txt:276-281`.

6. **Production carries two belief-VAR PV vectors whose only live readers are multiplied by zero,
   and one of them has a live comment asserting the opposite.** `pv_u_gap`'s stated purpose
   (`au_pac.mod:2686-2690`) is that the `i_10y` premium reads it "in every regime, so
   `chi_i10y_pv = 4.00` keeps its calibration space" — but `chi_i10y_pv = 0` (compiled, `:1331`).
   `pv_r_lh_gap`'s only reader carries `alpha_c_r = 0` (`:1251`), which also makes production's
   HYBRID a **two**-object regime described as three, at the cost of two extra forward jumpers in
   the R1/R2 BK problem. Neither Check E nor Check J can see either case.

7. **The twin's 10y expectation operator is structurally the wrong object, in both regimes.**
   `au_i10y_i0 = 0.4854` is a flat 40-quarter average of a perceived policy AR at ρ = 0.9576 **with
   the rule's reaction legs excluded** (`blocks/financial.m:38`); production's `pv_i` is a geometric
   PV at κ₁₀ = 0.97 over the belief VAR's **full** transition matrix
   (`dynare/aux/build_pv_var.m:45`). Result: 9.3× production's R0 10y response and 1.76× its R1.
   The twin's UIP object does not exist at all — `au_s_uip = 0.3400` is an own estimate on
   `AU_I10Y_GAP`, and the FX response is ~10× too small in both regimes.

8. **The comparison document that anchors the ECB regime-ordering narrative is a vintage behind, and
   its headline compression multiplier is wrong by ~4×.** `ECB_SHOCK_COMPARISON_2026-08-18.md` §2.1
   states AUSPAC's GDP fan as spread 4 %, "~8× too compressed"; `CURRENT_IRF_PINS.txt:275-277`
   (2026-08-20) gives spread **15.7 %**, i.e. ~**2.1×** compressed against ECB's 33 %. The
   qualitative findings (D1 sign reversal, D2 compression, the backward-long-rate mechanism) all
   survive; the multiplier does not. Per `CLAUDE.md`'s taxonomy the document is a pointer, and this
   is what happens when a pointer is quoted as a value.

---

### Appendix — artefacts read

Production: `dynare/au_pac.mod` (regime switch :19-61; PAC blocks :2124-2250, :2392-2396;
PV block :2686-2890; parameters :1210-1360, :1812, :1925-1955, :3465-3535, :4141-4146);
`dynare/aux/build_pv_var.m`; `dynare/pins/CURRENT_IRF_PINS.txt`; `dynare/aux/model_object.json` via
`dynare/aux/model_facts.py`.

Twin: `dd_twin/README.md`; `blocks/consumption.mod`, `dwelling.mod`, `business_inv.mod`,
`employment.mod`, `prices.mod`, `mining.mod`, `wages.mod`, `financial.mod`, `financial.m`,
`consumption.m`, `financial_block_report.txt`, `consumption_design2_mint.txt`;
`model/build_joint_mce.m`, `model/pf_termpe.m`, `model/consumption_joint.mod`;
`gates/pilot_gate_report.txt`; `probes/pf_phase0_report.txt`, `pf_phase2_report.txt`,
`rb3a_probe_report.txt`; `parity/pf_monetary_irf_report.txt`, `pf_e2_e3_report.txt`,
`pf_gates_twin_report.txt`, `pf_monetary_irf.m`; `aux/belief_fidelity_pin.txt`,
`belief_fidelity_verdicts.txt`, `coverage_map_pin.txt`; `AG2_pilot.log`.

Research: register §1.-68/-69/-70/-71/-74/-80/-86/-89/-101 in `research/open project issues.md`;
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` §5;
`research/model_build/dd_twin_port/dd_twin_consumption_p2_2026-08-20/DESIGN_II_RATIFICATION.md`;
`research/model_build/numerics_bgp/pf_mode_scoping_2026-08-20/SCOPING_pf_mode.md`;
`research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/{DECISION_RULE,FINDINGS,DECISION_RULE_REOPEN,FINDINGS_REOPEN}.md`;
`research/comparators/ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md`;
`research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md`.

Dynare 7.0: `/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab/+pac/+mce/parameters.m`,
`+pac/+update/parameters.m`, `+pac/initialize.m`, `matlab/write_expectations.m` (read-only).
