<!-- model-sha1: c730f81ac6362e07b03b8def6f9796e2f1f9b1e9 | model_facts --check: FRESH (verified 2026-08-03) | reviewer lens: algebra-units (adversarial) -->

# REVIEW — DESIGN_SPEC (nominal-P×Q go-live), lens: SECOND-ORDER ALGEBRA & UNITS

**Verdict: REJECT.** Not because the spec is sloppy — its §0.4 decomposition is correct, its
nonlinearity census is correct, and its units bridge is correct (I re-derived all three
independently and confirm them below). It fails because the object it proposes to build a
production diagnostic around, and to headline in a memo, **is not the Divisia index it is
called**: `piQ` drops a *first-order* aggregation term that the spec never derives, and the
spec's own §0.4 computes the exact quantity that measures it and then decides (D12) not to
assert on it. Separately, W1 duplicates two currently-passing standing gates the spec never
mentions, with a *contradictory* expected constant.

Everything below is worked from `dynare/au_pac.mod`, from the **compiled** model
(`dynare/au_pac/model/json/modfile.json`, built 2026-08-03 08:08, i.e. post-closure-rescale),
and from `model_facts.py`. No MATLAB was run.

---

## 0. The one thing that had to be settled first: what Dynare actually compiles

The spec's §0.2 treats the trending levels as a *comment-level assertion* ("the `.mod` comments
assert the drift offsets cancel at SS. The driver does not trust this"). That framing is too
weak, and it left me unable to check the trend-subtraction asymmetry from the spec alone. The
real mechanism is a declaration the spec never cites:

```
au_pac.mod:2055   log_trend_var(log_growth_factor = 0)         LT_RW;
au_pac.mod:2056   var(log_deflator = LT_RW)  ... p_Qm_level p_Qdw_level;
au_pac.mod:2060   log_trend_var(log_growth_factor = pi_ss_au)  LT_P;
au_pac.mod:2061   var(log_deflator = LT_P)   ... p_Qg_level pQ_level_nm pQ_level ...;
```
`[stated: au_pac.mod:2055-2061]`

So `pQ_level`, `pQ_level_nm`, `p_Qg_level` carry the LT_P trend (`pi_ss_au`); `p_Qm_level`,
`p_Qdw_level` carry LT_RW (growth 0). Dynare **detrends the model itself**. The compiled `piQ`
RHS is:

```
pQ_level - (pQ_level(-1) - pi_ss_au)
+ 0.01*( share_Qdw_nom(-1) *(p_Qdw_level  - p_Qdw_level(-1))
       + share_Qnmk_nom(-1)*(p_Qg_level   - (p_Qg_level(-1)   - pi_ss_au) - pi_ss_au)
       + share_Qm_nom(-1)  *(p_Qm_level   - p_Qm_level(-1))
       + share_Qnm_nom(-1) *(pQ_level_nm  - (pQ_level_nm(-1)  - pi_ss_au) - pi_ss_au) )
```
`[stated: modfile.json, eq tag 'piQ', line 2461]`

**Verdict on the asymmetry: it is CORRECT, and it is not an asymmetry at all.** The
`-pi_ss_au` on the nm/nmk legs and its absence on the m/dw legs is exactly the LT_P-vs-LT_RW
split: Dynare's detrender inserts `+pi_ss_au` on every LT_P lag, and the hand-written
`- pi_ss_au` cancels it, leaving `Δp̃` with SS = 0 on all four legs. The LT_RW legs need no
subtraction because their trend is already zero. The base term detrends to
`Δp̃Q + pi_ss_au`, matching `piQ^ss = pi_ss_au` (au_pac.mod:3871). `[derived from the compiled RHS]`

**Consequence for the spec:** §0.2 should cite `:2055-2061` as the *reason*, not the `.mod`
prose as an *assertion to be distrusted*. And A1 is not the live risk the spec makes it —
`check_trend_consistency_report.txt` (run **2026-08-03 07:35:31**, current `.mod`) already
records `maxres=4.441e-16` in both configs `[stated]`. The "trending rework broke the fixed
point" block in W3.4 is already falsified.

Also settled here: `pQ_level_nm_cyc` compiles to `cyc(-1) + pQ_level_nm - (pQ_level_nm(-1) -
pi_ss_au) - pi_ss_au` = `cyc(-1) + Δp̃nm`, identical dynamics to `p̃nm` with the same SS,
so the lift `(pQ_level_nm - pQ_level_nm_cyc) ≡ 0` in the stationary model. **Spec §0.2's
`[derived]` lift claim is CONFIRMED** `[derived from modfile.json 'pQ_level_nm_cyc']`.

---

## 1. The units bridge: (1/100) is EXACTLY right — confirmed

Asked directly by the brief, so I state it affirmatively rather than by omission.

Let `S_i` be sector *i*'s nominal VA share (a fraction), `w_i` its SS value.

- Volume leg. `ln_Q_i`, `ln_Q` are fraction-class log levels. `∂S_i/∂ln Q_i = S_i`, so the
  share deviation contribution is `w_i·(ln_Q_i − ln_Q)` *as a fraction*; ×100 gives pp.
  The overlay writes `100*w_i*(ln_Q_i - ln_Q)` ✔.
- Price leg. `p_*_level` are percent-class, i.e. **already** 100×log. So
  `w_i·(p_i_level − pQ_level)` is `100·w_i·Δlog` = pp with **no** further ×100. The overlay
  writes `w_i*(p_i_level - pQ_level)` ✔.

⇒ `share_*_nom` is in **pp of GDP**, i.e. `share_i = 100·(S_i − w_i)`. `[derived]`

Divisia correction dimension check:

```
[share_i(-1)] · [Δp̂_i]  =  pp · (%/q)  =  100·(fraction) · (%/q)
(1/100) ·      that      =      (fraction) · (%/q)  =  %/q  =  [piQ]   ✔
```

**The (1/100) bridge is exact and visible, satisfying the two-class doctrine.** It is the one
place in this design where the units are unambiguously right. The overlay form
`100*w*(vol dev) + w*(price dev)` is likewise the correct first-order share deviation, and it
is **unaffected by the closure rescale** — `m_i`/`n_i` appear nowhere in the overlay
`[stated: modfile.json RHS of all 14 overlay equations]`. Spec §0.3's verdict is correct as far
as it goes; see B2 for what it misses.

I also re-derived §0.4 from scratch and **confirm it exactly**:

```
Σ_{i∈5} share_i = 100[Σ w_qn_i·ln_Q_i − ln_Q]                                  (Σw_qn = 1)
                + [Σ w_qn_i·p_i − pQ_level]
ln_Q = Σ w_qn_i·ln_Q_i + yhat_nm_dem + iv_gap                          (:2766, compiled)
⇒ volume part = −100·(yhat_nm_dem + iv_gap)                                       ✔ §0.4
price part    = (w_qn_nm+w_qn_ag − w_pq_nm)·p̃nm + (w_qn_m − w_pq_m)·p_Qm − (w_pq_m+w_pq_dw)·lift
              = −0.0014·p̃nm + 0.0014·p_Qm + 0                                     ✔ §0.4
```
Numerically: `0.6043 − 0.6057 = −0.00140`, `0.1180 − 0.1166 = +0.00140` — equal and opposite
to 13 digits `[derived]`. `Σw_qn = 1 − 1.1e-16`, `Σw_pq = 1.0`, `Σw_E − w_m = 1.0`,
`w_m_ne + w_m_e = 1.0` — all four partitions hold `[derived from model_facts values]`.

So §0.4 is right. **The problem is what §0.4 is *for*.**

---

## 2. B1 (BLOCKING) — `piQ` omits a FIRST-ORDER Divisia term

### Derivation

Write the *absolute* sector VA inflation `π_i(t)` and its detrended part
`π̂_i = π_i − pi_ss_au`. Reading the compiled legs and remembering that `pQ_level` lifts the
driftless m/dw slices onto the common anchor (:2184), all five sectors have `π_i^ss = pi_ss_au`,
and the four compiled legs are exactly `π̂_i`. Agriculture's deflator is imputed as
`pQ_level_nm` (:2782), so `π̂_ag = π̂_nm`.

Let `s_i = share_i` (pp), so `S_i = w_qn_i + s_i/100`, and `Σ_{i∈5} w_qn_i = 1`. The exact
Divisia (chained-Laspeyres) GDP-deflator inflation is

```
piQ_true(t) = Σ_{i∈5} S_i(t−1)·π_i(t)
            = Σ w_qn_i·pi_ss_au                                   = pi_ss_au
            + Σ_{i∈5} w_qn_i·π̂_i(t)
            + (pi_ss_au/100)·Σ_{i∈5} s_i(t−1)
            + (1/100)·Σ_{i∈5} s_i(t−1)·π̂_i(t)
```

The model implements

```
piQ_model(t) = pi_ss_au + Σ_{i∈4} w_pq_i·π̂_i(t) + (1/100)·Σ_{i∈4} s_i(t−1)·π̂_i(t)
```

Subtracting:

```
piQ_true − piQ_model =
  (A)  −0.0014·(π̂_nm − π̂_m)                          fixed-weight base wedge   [1st order, tiny]
+ (B)  (pi_ss_au/100)·share_VA_sum_nom(t−1)           COMPOSITION LEAK          [1st ORDER]
+ (C)  (1/100)·share_Qag_nom(t−1)·π̂_nm(t)             omitted ag Divisia leg    [2nd order]
```

Cross-check: (A) reproduces §0.4's price wedge with the same ±0.0014 coefficients, from a
completely different route. That the two derivations agree is my confidence that (B) and (C)
are real and not an algebra slip. `[derived]`

### Why (B) is first-order and why that matters

`share_VA_sum_nom` is a variable with SS = 0 (every level is 0 in the `steady_state_model`,
au_pac.mod:4010-4167). Multiplying it by the **constant** `pi_ss_au/100 = 0.00625` gives a
term that is **linear in a deviation** — it survives at order 1. Substituting §0.4:

```
(B) = 0.00625·share_VA_sum_nom(t−1)
    ≈ −0.625·( yhat_nm_dem(t−1) + iv_gap(t−1) )   [%/q]
```

The `.mod` comment at :2463-2464 claims the correction "is SECOND-ORDER (deviation × deviation)
⇒ identically zero at order=1". That is true of what is *written*. It is **not** true of the
Divisia index the equation is named after. The equation is order-1 inert **because** the
first-order composition term was discarded, not because the reweighting is intrinsically
second-order. The spec inherits this as a scope ruling ("the reweighting is intrinsically
second-order — the reference-faithful activation is a NONLINEAR DETERMINISTIC solve") and never
tests it. **It is false as stated.** (The genuine ruling — no CES/CET endogenisation of *real*
shares — is untouched by this; I am not re-litigating it.)

### Why this blocks the deliverable specifically

W1.6 defines `divisia_corr` as **only** the implemented second-order sum, and W4.1 §3 makes
`divisia_cum = Σ_t divisia_corr(t)` at H=200 "the number the memo headlines". A cumulative
price-level number is precisely where a persistent first-order leak dominates: (B) accumulates
linearly in the impulse while `divisia_corr` accumulates quadratically. Order-of-magnitude, at
a **1-sd** `eps_tot_perm` (σ = 0.05, au_pac.mod:4645): `check_nl_report.txt` records the 1-sd
`piQ` nl−lin gap at `7.854e-07` `[stated]`; scaling `check_trend_consistency_report.txt`'s
`eps_tot_perm|+10` asymptote `yhat_nm_dem = +6.80e-03 %` down by 200 gives
`(B) ≈ 0.00625 × (−100 × 3.4e-07) ≈ −2.1e-07 %/q` — **the same order as the payload**
`[inferred; arithmetic mine, must be measured]`. The memo would headline a second-order number
of the same size as a first-order term the model silently drops.

### Fix

Two of the three legs are free (below). What remains after B2+B3 is
`(B) = −pi_ss_au·iv_gap(t−1)` — inventories have no nominal sector share. Either add an
inventories share leg, or **disclose it in the memo as a named residual**; do not headline
`divisia_cum` as "the reweighting" without it.

---

## 3. B2 (BLOCKING) — `share_Qnm_nom` uses **potential**, not actual, market VA

This is the concrete cause of most of (B)'s magnitude, and it is a plain inconsistency, not
economics.

```
share_Qm_nom   uses ln_Q_m      = ln_QN_m   + q_m_gap                (ACTUAL)   :2774
share_Qnmk_nom uses ln_Q_nmk    = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk  (ACTUAL)   :2778
share_Qdw_nom  uses ln_Q_dw     = ln_QN_dw  + yhat_dw_gap            (ACTUAL)   :2780
share_Qag_nom  uses ln_Q_ag     = ln_QN_ag  + yhat_ag_gap            (ACTUAL)   :2782
share_Qnm_nom  uses ln_QN_nm    = market POTENTIAL                   (POTENTIAL):2776  ← odd one out
```
`[stated: modfile.json RHS of the five VA-share equations + :2631/:2708/:2758/:2728]`

`ln_Q` writes the market contribution as `w_qn_nm*ln_QN_nm + yhat_nm_dem` (:2766), i.e. actual
market log VA is `ln_QN_nm + yhat_nm_dem/w_qn_nm`. The block comment at :2769-2770 defines
`share_i = w_i*(nom_i − nom_GDP)` with `nom_i = real volume + deflator`. The nm share therefore
**should** be

```
share_Qnm_nom = 100*( w_qn_nm*(ln_QN_nm - ln_Q) + yhat_nm_dem ) + w_qn_nm*(pQ_level_nm - pQ_level)
```
i.e. the existing line **plus `100*yhat_nm_dem`**. Four of five shares are right; the largest
(58.3%) is wrong. `[derived]`

This is not cosmetic: it is exactly the `−100·yhat_nm_dem` in §0.4's "residual". The spec calls
that residual "model economics, not port correctness" (W2.3, D12) and declines to assert on it.
**Backwards** — the `yhat_nm_dem` component is a definitional omission in one equation.

**The fix is free in the property the go-live cares about.** After the fix, `share_Qnm_nom`
still has SS = 0, so `share × π̂` is still a product of two SS-zero deviations ⇒ `piQ` remains
order-1 inert ⇒ production remains bit-identical, no repin. `[derived]`

---

## 4. B3 (BLOCKING) — the agriculture exclusion is not justified, and W1.3's P3 entrenches it

The brief's ESTABLISHED FACTS and the spec (§0.1, W1.3, W2.4-3, OQ1) all justify omitting ag
from the Divisia as "ag is OMITTED because it has no dedicated deflator — deferred P0c".

**That justification is contradicted by the model.** `au_pac.mod:2782` already imputes ag's
deflator: `share_Qag_nom = 100*w_qn_ag*(ln_Q_ag - ln_Q) + w_qn_ag*(pQ_level_nm - pQ_level)` —
ag's price **is** `pQ_level_nm`. And the model already has a standing convention for exactly
this, one screen away:

> `au_pac.mod:2170` — *"folds back into the market leg (w_qn_nm + w_qn_ag = 0.6043 = pre-carve
> aux w_qn_nm -- mass sums to 1)"* — used live in `b_pi_au_gap` (:2171) `[stated]`

Under the model's own convention the nm Divisia leg should read
`(share_Qnm_nom(-1) + share_Qag_nom(-1)) * (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au)`.
**Zero new data required.** A dedicated ag deflator (P0c) is a *refinement*; consistency with
the existing imputation is available today.

Size of the bias. The Divisia's nm weight is understated by
`w_qn_ag/(w_qn_nm+w_qn_ag) = 3.52%` `[derived]`, but the omission is worse than a rescale
because `share_Qag_nom` is driven by an *independent* weather AR(1):
`rho_ag = 0.6766`, `sd(eps_ag) = 0.05854` (fraction) ⇒ `sd(yhat_ag_gap) = 0.0795`
⇒ `sd(share_Qag_nom)` volume part `≈ 100 × 0.0213 × 0.0795 = 0.169 pp`
`[derived from model_facts + au_pac.mod:4610]`. Against a typical nm share deviation of order
`100 × 0.583 × 0.01 = 0.58 pp`, the dropped leg is ~**29%** in RMS terms — not a rounding error.

**And W1.3's Probe P3 makes this worse.** P3 includes `share_Qag_nom` as a "deliberate negative
control ... if perturbing it changes anything, someone wired ag in without updating this
driver", with A3 mandating **FAIL** and "There is NO allowlist". So the driver is specified to
*fail the build* on the correct fix. A guard that fires on a repair is worse than no guard.

Like B2, folding ag in preserves order-1 inertness and bit-identity `[derived]`.

---

## 5. B4 (BLOCKING) — W1 duplicates two passing standing gates, with a contradictory constant

The spec proposes `dynare/diagnostics/solve_backward_nl.m` as a new port of the June driver. It
never mentions that the repo already contains, tracked and passing:

| file | what it does | expected nl rows |
|---|---|---|
| `dynare/gates/check_nl.m` | compiles REGIME=0; `assert_ss_resid`; `max\|Jp1\|<1e-10` backward assert; **the same Newton backward solve** (`backsolve`, :118-134); linearity audit; **quadratic 10×/1× band [80,120]**; 8 shocks incl. `eps_tot_perm`; writes `gates/check_nl_report.txt`; `assert()` | `EXPECT_NLROWS = 2` (:21) |
| `dynare/gates/check_nl_fwd.m` | forward-regime counterpart, stacked-time Newton perfect foresight | `EXPECT_NLROWS = 2` (:16) |

`[stated: both files read in full; both reports present and passing]`

W1.5's `backsolve` signature is a near-copy of `check_nl.m:118`; W1.8's A6 is `check_nl.m:85`
with a tighter band; W1.2's A1/A2 are `check_nl.m:39/46`. The spec's own D2 ("driver recompiles
au_pac itself — owns build dir, serialise") is `check_nl.m:26`.

The lethal part: the spec's §0.1 census (**correct**, see §6) makes the new driver expect
**3** nonlinear rows while both existing gates assert **2** — two tracked guards making
contradictory claims about the same compiled fact, both green. `check_nl.m`'s own header
already records that this constant went stale once before (AUDIT_FINDINGS Finding 5, C5) and
"exactly the stale-default drift" is called out there. CLAUDE.md: *"A superseded tool that still
runs is a hazard... When you supersede something, either delete it or make it self-asserting."*

**The correct shape of W1 is: fix `check_nl.m`** (replace its scoped `pn` probe with W1.3's
random full-vector probe P1, bump `EXPECT_NLROWS` to 3, add the W1.6 payload block), bump
`check_nl_fwd.m` to match, and add only what is genuinely new — the payload isolation and the
sd-normalised shock table. Not a fork.

---

## 6. Confirmed-correct: the nonlinearity census (§0.1) — and `check_nl` is one row blind

I audited this mechanically from the compiled model rather than by perturbation, walking every
`*` in all 411 compiled RHS strings with balanced-paren operand extraction and flagging
`log`/`exp`/`^`/division-by-variable:

```
piQ         :2461  PROD: share_Qdw_nom×p_Qdw_level, share_Qm_nom×p_Qm_level,
                          share_Qnm_nom×pQ_level_nm, share_Qnmk_nom×p_Qg_level
ln_QN_nm    :2682  exp, log      (CES: sigma/(sigma-1)*log(1-alpha+alpha*exp(...)))
u_meas_bev  :3052  exp, div:nairu_rep   (= nairu_rep*exp(100*u_gap/nairu_rep))
TOTAL: 3
```
`[stated: modfile.json, scan reproducible]`

**Spec §0.1 is exactly right, including `u_meas_bev`, and its correction of the June
"gap = the reweighting alone" interpretation is well-founded.** This is the strongest part of
the spec and should be preserved verbatim.

It also proves `check_nl.m` is **under-counting**: its probe list `pn` (:51-52) touches shares,
deflators, `ln_K_nm`, `ln_N_eff` — never `u_gap`/`nairu_rep` — so the `u_meas_bev` row is
invisible to it, and the gate passes at 2. Note the irony visible in its own report: the
argmax-gap *variable* for `eps_i` and `eps_g` **is** `u_meas_bev` (`check_nl_report.txt:9,13`)
while the audit that is supposed to enumerate nonlinear equations does not list it.

---

## 7. B5 (BLOCKING) — the shock table is not sd-normalised, so the headline table is meaningless

W1.4 fixes impulses in raw units. Against the compiled shock block (au_pac.mod:4587/4602/4645):

| shock | spec impulse | compiled σ | **impulses in σ** | quadratic weight (σ)² |
|---|---|---|---|---|
| `eps_tot_perm` | 10.0 | 0.05 | **200 σ** | 4.0e+04 |
| `eps_pcom` | 3.0 | 6.4933 | **0.46 σ** | 0.21 |
| `eps_wdr` | 0.01 | 0.005 | **2 σ** | 4.0 |

`[derived from au_pac.mod shocks block]`

The diagnostic's entire content is a term that scales **exactly quadratically** in the impulse.
Putting these three in one "Headline numbers" table (W4.1 §3) compares payloads that differ by
a factor of ~**1.9e+05** *purely from the impulse choice*. `eps_pcom` is run at *less than one
standard deviation* while `eps_tot_perm` is run at two hundred.

This also makes A6 near-vacuous: `check_nl_report.txt` already records `piQ` ratios of
100.0–100.3 at k=10 across eight shocks `[stated]`, because the `piQ` gap is a *single bilinear
term* and is quadratic by construction. A6 can only fail if the Newton solve is broken — which
A4 already catches.

**Fix:** express every impulse as a multiple of `sqrt(diag(M_.Sigma_e))` read live (as
`check_nl.m:67,72` already does), report at 1σ and k·1σ, and state the raw unit alongside.

---

## 8. B6 (BLOCKING) — W2.2's check (j) would pin the defects as a machine-enforced invariant

W2.2 instructs implementers to land `OVERLAY_EQ_HASHES` with SHA-256 of the **current** text of
`piQ`, `piQ_dom` and the 14 overlay equations. Given B1/B2/B3, that freezes the potential-vs-
actual `share_Qnm_nom`, the ag omission and the 4-leg Divisia into Check H — which then fires
on the repair, exactly like P3.

An equation-text hash is the right instrument for *drift*; it is the wrong instrument to apply
to equations you have not yet audited for correctness. **Sequence: fix B2/B3, adjudicate B1,
then pin.** (This is the same objection the closure session's own SPEC A applied to
`--write-artifact`: a guard must not be self-satisfying.)

Two smaller defects in the same item:

- **(j) function spec is ambiguous.** `eq_rhs_text_block` is specced as "RHS text from **the
  line after** `[name='NAME']` through the first `;`". For `piQ` the line after the tag is a
  `//` comment (au_pac.mod:2462-2464 are three comment lines before the equation at :2466)
  `[stated]`. It must be specced as: *scan forward from the tag; strip `//` per line **first**;
  accumulate stripped text until it contains `;`*. Order matters — a `;` inside a comment
  would truncate. Note also that today `eq_rhs_text('piQ')` returns the **empty string**
  (comment-stripped first line), so any hash pinned with the *old* function is `sha256('')`.
- **(i) checks the wrong invariant.** The four partition sums all hold to 1e-16 `[derived]` —
  they are hand-rounded literals and cannot drift independently. What the Divisia actually
  needs, and what (i) omits, is the *cross-basis* relation:
  `(w_qn_nm + w_qn_ag) − w_pq_nm = −(w_qn_m − w_pq_m)` (currently `−0.0014 = −0.0014` exactly).
  That is the invariant that keeps §0.4's price wedge equal-and-opposite and bounded. Add it.
  Also: (i) is specced to "reuse `args.tol`" as an *absolute* tolerance while that flag is
  documented as *relative* (default 1e-9) — harmless here, but say which you mean.

---

## 9. Smaller algebra/units findings (non-blocking, all concrete)

- **A5 is oversold.** W1.6 claims A5 "replaces proof by Jacobian with proof by identity". It
  does not. `piQ_lin` has zero correction, so
  `piQ_gap = Δ(pQ_level_nl − pQ_level_lin) + corr_nl` holds **identically**, for any set of
  legs the driver transcribes — including the wrong (4-leg) set. A5 tests *transcription*, not
  correctness. Say so, and add the real correctness test: compare `divisia_corr` against the
  **5-leg, un-detrended** Divisia and report (A)+(B)+(C) explicitly.
- **W1.6's implementer note is right for an unstated reason.** "when computed on `Y − ys`
  deviation paths the `pi_ss_au` subtraction cancels" is true — but because Dynare *already*
  detrended and the compiled legs carry the `±pi_ss_au` pairs explicitly (§0), not because of
  anything about deviation paths per se. Cite the compiled RHS so the implementer can check.
- **`share_m_nom` and `ln_MN` use two different import deflators.** `share_m_nom` (:2788) uses
  `w_m_ne*p_M_ne_level + w_m_e*p_M_e_level`; the nominal hub `ln_MN` (:3194) uses `p_M_level`,
  whose own law is an independent accumulator `p_M_level(-1) + pi_m − pibar_au` `[stated:
  modfile.json 'def_p_M_level']`. So `share_E_sum_nom`'s price wedge contains an
  import-deflator inconsistency on top of the expenditure-vs-VA basket difference. W2.3's
  adjudication reference should name it, or the overlay should read `p_M_level`.
- **Dimensions.** The brief and CLAUDE.md say 410 endo; the compiled object says **411**
  (`endogenous` 411 = `orig_endo_nbr` 363 + 48 aux) `[stated: modfile.json]`, and
  `check_trend_consistency_report.txt` (today) prints 411. W1.9's header prints live dims and
  will look like a mismatch. Reconcile before the memo quotes either.
- **§0.5 / W2.4-1 (the `:2771` "Feeds nothing live" comment).** The spec's diagnosis is right
  and I confirm Check E's current output is `claims checked: 2, unparseable (not judged): 2,
  PASS` `[stated: run 2026-08-03]`. The proposed rewording is an improvement, but note the
  reworded text will *also* be unparseable, so the claim stays unguarded either way — see OQ3.
- **W2.4-2** would replace the `:2785` comment with "(residual = −100*(yhat_nm_dem+iv_gap) +
  w_pq-vs-w_qn price wedge...)". Correct arithmetic, wrong word: after B2 that term is not a
  residual, it is a bug. Do not enshrine it in a comment before adjudicating B2.
- **A1 bound.** 1e-9 is 1000× tighter than the project-standard `assert_ss_resid` tol of 1e-6
  and ~1e7× looser than the measured 4.441e-16. Fine, but harmonise with `assert_ss_resid`'s
  documented default rather than inventing a third number.

---

## 10. Answers to the designer's open questions

1. **Ag deflator / P0c priority.** *Reframed.* A dedicated ag deflator is a genuine, low-
   priority data item. But it is **not** what is blocking ag's Divisia leg — `:2782` already
   imputes `pQ_level_nm`, and `:2170` already establishes the fold-in convention. Fold ag into
   the nm leg **now** (free, order-1 inert, ~29% of the payload in RMS); leave P0c parked.
2. **Cumulative-Σ as a gate v2 row.** *Not yet, and not for the reason given.* A cumulative-Σ
   row over an object that omits a first-order term of comparable size would gate the wrong
   number. Once B1–B3 are resolved, the natural home is **`check_nl.m`** (§B4), not a new gate
   row and not a private diagnostic.
3. **Check E grammar.** *Reword is not sufficient, but grammar work is not the answer either.*
   The claim that matters is machine-checkable without NLP: assert that
   `share_*_nom` appear in `piQ` **only inside a product with an SS-zero factor**. That belongs
   in Check H (j) as a structural predicate, not in Check E as prose parsing.
4. **Memo headline magnitude.** *Neither, as posed — the 10% impulse is disqualifying.* At 200σ
   the quadratic payload is inflated ~4e+04× relative to 1σ, which is what makes the second-order
   term look large next to the first-order leak (B1); at 1σ they are the same order. Lead with
   **1σ**, cite `au_pac.mod:4645` for `sd(eps_tot_perm)=0.05`, report the 10-unit arm as a
   clearly-labelled stress arm, and **report (A)+(B)+(C) next to `divisia_cum`** so the reader
   sees what is in the index and what is not.

---

## 11. What would move this to PASS

1. Adjudicate **B1**: either include `(pi_ss_au/100)*share_VA_sum_nom(-1)` in `piQ` (breaks
   order-1 inertness ⇒ full §3 battery + repin), or keep it out and **name it in the `.mod`
   comment, the driver report and the memo** as a disclosed first-order omission with its
   measured cumulative size.
2. Land the two free fixes **B2** (`+100*yhat_nm_dem` in `share_Qnm_nom`) and **B3** (fold
   `share_Qag_nom` into the nm Divisia leg) as MAIN-SESSION-ONLY `.mod` specs — both preserve
   bit-identity, both need Check E/G/H + a confirming `check_nl` run.
3. Rewrite W1 as a **modification of `gates/check_nl.m` and `gates/check_nl_fwd.m`** (probe P1,
   `EXPECT_NLROWS = 3`, payload block), not a new file.
4. Re-spec W1.4 in **σ units**; drop or demote A6.
5. Re-order W2.2: fix first, **then** pin (j); add the cross-basis wedge check to (i); make the
   `eq_rhs_text_block` strip-then-scan order explicit.
6. Delete P3's `share_Qag_nom` negative control (or invert it once B3 lands).

I actively tried to break the spec's own algebra — the (1/100) bridge, the trend-subtraction
asymmetry, §0.4's decomposition, the SS fixed point, and the nonlinearity census — and **all
five survived**. What did not survive is the claim that the resulting object is a Divisia
index, and the process choices built on top of it.
