<!-- reviewer: adversarial math review — lens CLOSURE & AGGREGATION CONSISTENCY | written: 2026-08-03 -->
<!-- model_object stamp read at review time: mod_sha1 c730f81a… (model_facts --check FRESH); repo tip 3c28165b -->

# REVIEW_closure — adversarial review of DESIGN_SPEC.md (nominal-P×Q go-live)

**Mandate:** refute, not bless. Everything below was re-derived from `dynare/au_pac.mod`,
`dynare/+au_pac/dynamic_resid.m` and `dynare/aux/model_object.json` (via `model_facts.py`),
not from the spec's own statements. No MATLAB/Dynare was run; no `.mod` was edited.

**VERDICT: REVISE.** Four blocking items. Two of them (B1, B2) would produce a *numerically
wrong headline* that every downstream assertion in the spec would happily certify as PASS —
A5 in particular is written in the same ambiguous terms as the bug it is supposed to catch.

The spec's core structural claims survive the attack: the nonlinearity census (§0.1) is
complete, the VA-sum decomposition (§0.4) is algebraically correct, the `L ≡ 0` lift result
is correct, the P3 negative control is valid, and the "no BK gates" ruling (W3.4) is correct
as specced. Those are recorded below with the derivations, because a review that only lists
failures cannot be audited either.

---

## Summary table

| id | severity | one line |
|---|---|---|
| **B1** | BLOCK | W1.6's "raw levels ⇒ subtract `pi_ss_au`" branch is wrong — Dynare has already consumed the trend; it would inject a spurious `−0.00625 × share` into the nm and nmk legs. |
| **B2** | BLOCK | `share_Qnm_nom` is built on **potential** nm VA and omits `+100*yhat_nm_dem`; that mis-weighted variable is the **live** Divisia weight for 58.3 % of GDP, so `divisia_corr` mixes reweighting with a demand-gap × inflation leak. |
| **B3** | BLOCK | Check (j)'s block extractor as worded terminates at the first `;` *before* comment stripping; `piQ_dom` already trips this — its hash would cover comment text, leaving the equation unguarded and the check comment-fragile. |
| **B4** | BLOCK | §0.3's "the only shared object is `w_qn_nm`" is false — Check H and the overlay share **eight** parameters; the memo sentence in W4.1 §4 would be wrong. |
| N1 | fix | A1 is defined twice, on two different objects (`static_resid` vs `dynamic_resid`). |
| N2 | fix | §0.2 mis-attributes the trend cancellation to hand-written offsets; it is Dynare `log_deflator` detrending. Misdirects the W3.4 A1-failure narrative. |
| N3 | fix | "Σ = 1.0000 exact" is false in floating point (Σw_qn = 0.9999999999999999); and check (i) silently changes `--tol` from relative to absolute. |
| N4 | fix | Nothing bounds the **cross-basis** wedge `w_qn` vs `w_pq`; that is the closure drift Check H genuinely cannot see. |
| N5 | fix | P1's `0.1*randn` is unit-blind and unguarded against `Inf/NaN` in the two `exp()` rows; single-scale evidence is weak. |
| N6 | corroborated | Nonlinearity census independently confirmed complete by three mechanical scans. |
| N7 | fix | W3.4's "`divisia_corr` near-zero for `eps_i`" does not follow — under B2 it is likely the *largest* leak case. |
| N8 | fix | W3.1 preconditions omit Check G (`check_prose_staleness.py`), which W4's two new prose docs will hit at pre-commit. |
| N9 | answers | The four designer open questions, answered. |

---

## Part 1 — what I verified and could not break

### 1.1 The VA-sum decomposition (§0.4) is algebraically correct

`ln_Q` (**au_pac.mod:2766**):

```
ln_Q = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk
     + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag
```

The overlay (**:2775-2783**) forms `share_Qi_nom = 100*w_qn_i*(vol_i − ln_Q) + w_qn_i*(price_i − pQ_level)`
with the *same* volume variables `ln_Q` uses, and `Σ_i w_qn_i = 1`. Hence

```
volume part of share_VA_sum_nom = 100*[ Σ_i w_qn_i·vol_i − ln_Q ]
                                = 100*[ (ln_Q − yhat_nm_dem − iv_gap) − ln_Q ]
                                = −100*(yhat_nm_dem + iv_gap)                       ✔ matches §0.4
```

Price part, after substituting `pQ_level` (**:2184**)
`= w_pq_nm·pQ_nm + w_pq_m·(p_Qm + L) + w_pq_nmk·p_Qg + w_pq_dw·(p_Qdw + L)`, `L := pQ_level_nm − pQ_level_nm_cyc`:

| leg | coefficient | measured (model_object.json) |
|---|---|---|
| `pQ_level_nm` | `w_qn_nm + w_qn_ag − w_pq_nm` | `0.6043 − 0.6057 = −0.001400000000000068` |
| `p_Qm_level` | `w_qn_m − w_pq_m` | `0.118 − 0.1166 = +0.0013999999999999985` |
| `p_Qg_level` | `w_qn_nmk − w_pq_nmk` | `0.0` exactly |
| `p_Qdw_level` | `w_qn_dw − w_pq_dw` | `0.0` exactly |
| `L` | `−(w_pq_m + w_pq_dw)` | `−0.20939999999999998` |

**§0.4 is confirmed in sign and magnitude.** `share_Qag_nom` correctly rides `pQ_level_nm`
(**:2783**), which is why the nm and ag price weights combine.

### 1.2 `L ≡ 0` in deviations — confirmed, and it survives the *nonlinear* solve

`pQ_level_nm_cyc` (**:2331**) is `cyc = cyc(-1) + (pQ_level_nm − pQ_level_nm(-1) − pi_ss_au)`,
which is exactly linear and forces `ΔL ≡ pi_ss_au` **regardless of `pQ_level_nm`'s path**.
Therefore `L_nl(t) = L_lin(t) = L(0) + t·pi_ss_au` and `dev(L) ≡ 0` in both arms. The spec
uses this only in deviation space; it is in fact stronger than the spec claims (it holds
path-by-path, not just to first order). No break found.

### 1.3 The nonlinearity census (§0.1) is complete — three independent mechanical scans

Over the model block **au_pac.mod:2134-3842**:

1. `exp( | log( | sqrt( | ^ | **` → exactly two equations: `ln_QN_nm` (**:2684**, CES) and
   `u_meas_bev` (**:3053**).
2. endogenous **/** endogenous → exactly one: `u_gap/nairu_rep` inside `u_meas_bev` (**:3053**).
3. `endo * ( …expression containing an endogenous… )` → exactly one equation: `piQ`, four
   occurrences `share_Q{nm,m,nmk,dw}_nom*(…)` (**:2467-2470**).

So `{piQ, ln_QN_nm, u_meas_bev}` is the whole census `[stated]`, P1/P2's expected set is
right, and D3/D4 (mechanical audit, no allowlist) are the correct design.

### 1.4 P3's expected singleton and its negative control are valid — but for a reason the spec doesn't state

P3 perturbs all three time blocks by the *same* `+0.5`. That zeroes every `Δp̃_i` at the
perturbed point, so `∂piQ/∂share_Qi_nom(-1) = Δp̃_i/100` is **unchanged** from SS. What moves
is `∂piQ/∂p_i(t) = share_Qi_nom(-1)/100 = 0.005`. The `piQ` row therefore still changes, via
the *price* columns, not the share columns. One row, as claimed — but if a future editor
"improves" P3 by perturbing only the lag block, the probe will silently detect **nothing**.
Add that sentence to W1.3.

`share_Qag_nom` appears only in the linear `share_VA_sum_nom` (**:2785**) — grep-confirmed
that `share_*_nom` has no reader outside `piQ` (**:2467-2470**), the `stoch_simul` list
(**:4660**) and a comment (**:2397**). The negative control is genuine.

### 1.5 Production really is bit-identical at order 1 — the SS check the spec skipped

The spec asserts the correction is "a product of two SS-zero deviations". Linearising `x·y`
about `(x̄, ȳ)` gives `x̄·dy + ȳ·dx`, so this needs **`x̄ = 0`**, i.e. `share_Qi_nom` must have
SS **exactly** zero — not merely "be a deviation". Verified: `steady_state_model` sets
`share_Q{m,nm,nmk,dw,ag}_nom = 0` (**:4226-4230**) and `pQ_level = pQ_level_nm = ln_Q =
p_Qm_level = p_Qg_level = p_Qdw_level = ln_Q_m = 0` (**:4010-4011, 4066, 4129, 4138, 4142, 4166**),
and that SS is consistent — `max|static resid @ dr.ys| = 4.441e-16`
(`dynare/gates/check_trend_consistency_report.txt:4`). Claim holds `[stated]`.

**Side-effect that matters for W1.6:** because `ys = 0` for every variable in the Divisia
term, "deviation path" and "raw `Y` level" are *numerically the same vector*. See B1.

### 1.6 W3's "no BK gates needed" — CORRECT as specced

`share_*_nom` are read only by `piQ`, and the order-1 Jacobian entry
`∂piQ/∂share_Qi_nom(-1) = Δp̃_i|_SS = 0`. The share rows are therefore pure sinks in `T`;
they carry no eigenvalue. W1 adds a new `.m` file, W2 adds pure python, W2.4 edits comments
only. No equation or parameter line changes ⇒ `T, R` bit-identical ⇒ BK/stability/Tier-3
unaffected, and repin correctly unnecessary. **The reasoning is sound and the decision is
right.** Caveat: if B2's `.mod` fix is adopted, that is an equation change and the spec's own
escape clause ("anything beyond comment edits ⇒ full §3 battery, no exceptions") binds — it
should be honoured even though the added term keeps `share_Qnm_nom` a static leaf.

---

## Part 2 — blocking findings

### B1 — W1.6's raw-level branch is wrong; the trend has already been consumed by the preprocessor

**What the spec says (W1.6, implementer note):** *"when computed on `Y − ys` deviation paths
the `pi_ss_au` subtraction cancels; when computed on raw `Y` levels it must be applied to the
nm and nmk legs exactly as the equation writes it. Pick deviation paths — simpler and
identical."*

**Why that is false.** `au_pac.mod:2064` declares
`log_trend_var(log_growth_factor = pi_ss_au) LT_P;` and
`var(log_deflator = LT_P) … p_Qg_level pQ_level_nm pQ_level …`. Dynare therefore **detrends
the model**: the generated files are the stationary system, and every lagged occurrence of a
`LT_P`-deflated variable is rewritten as `(lag − pi_ss_au)`. The generated `piQ` residual
(`dynare/+au_pac/dynamic_resid.m:67`, `params(438) = pi_ss_au = 0.625`) reads:

```
residual(60) = y(565) - ( y(737) - (y(326) - params(438))
             + 0.01*( y(89)*(y(727) - y(316))
                    + y(88)*(y(735) - (y(324) - params(438)) - params(438))
                    + y(86)*(y(726) - y(315))
                    + y(87)*(y(736) - (y(325) - params(438)) - params(438)) ) );
```

For the nm leg: `p̃(t) − (p̃(t−1) − π_ss) − π_ss = Δp̃(t)`. **The `− pi_ss_au` written in the
`.mod` is exactly cancelled by the detrending offset.** Same for nmk. The m and dw legs ride
`LT_RW` (`log_growth_factor = 0`, **:2060-2061**) and carry no offset at all. So in the model
the driver actually iterates, **all four legs are plain first differences of the detrended
levels — no `pi_ss_au` anywhere.**

Combine with §1.5: `ys = 0` for all of these, so "deviation path" and "raw `Y`" are the
*identical numbers*. The spec prescribes two different formulas for the same data and calls
them "identical". They differ by

```
error per leg = (1/100) · share_Qi_nom(t-1) · (−pi_ss_au) = −0.00625 · share_Qi_nom(t-1)
```

which, for share deviations of order 0.1 pp, is `≈ −6e-4` pp/q per leg — the same order as,
or larger than, the payload it is meant to measure. It would silently corrupt
`divisia_corr` peak *and* `divisia_cum`, i.e. **the memo headline**.

`A5` does not save this: A5 compares the driver's `divisia_corr` against
`piQ_nl − piQ_lin − Δ pQgap_level`, so A5 *would* fail — but W3.4 classifies an A5 failure as
"driver bug, fix W1.6", which is right by luck rather than by design, and only if the
implementer picked the wrong branch. If they pick the deviation branch A5 passes and nobody
learns the note was wrong; the note then propagates into the next port.

**Required fix (one line):** delete the raw-level branch from W1.6. State: *"all four legs are
plain first differences of the solved paths; the `.mod`'s `− pi_ss_au` is already consumed by
Dynare's `log_deflator` detrending (`au_pac.mod:2064`; see the generated
`dynare/+au_pac/dynamic_resid.m` piQ row). Never subtract `pi_ss_au` in the driver."*
Add a driver-level guard: assert `|divisia_corr(t)|` computed with and without the subtraction
differ by more than `1e-12` only if `share ≠ 0` — or, simpler and better, have the driver read
the correction **by finite difference on the model itself** rather than re-transcribing it.

### B2 — `share_Qnm_nom` uses *potential* nm VA, so the live Divisia weight for 58.3 % of GDP is wrong by the whole demand gap

Compare, sector by sector, the volume variable each share uses against the volume variable
`ln_Q` (**:2766**) attributes to that sector:

| sector | `ln_Q` contribution | share equation uses | agrees? |
|---|---|---|---|
| mining | `w_qn_m*ln_Q_m` | `ln_Q_m` | ✔ |
| **market (nm)** | `w_qn_nm*ln_QN_nm + yhat_nm_dem` | **`ln_QN_nm` only** | ✘ |
| non-market | `w_qn_nmk*ln_Q_nmk` | `ln_Q_nmk` | ✔ |
| dwellings | `w_qn_dw*ln_Q_dw` | `ln_Q_dw` | ✔ |
| agriculture | `w_qn_ag*ln_Q_ag` | `ln_Q_ag` | ✔ |
| inventories | `iv_gap` | *(no share at all)* | ✘ |

`yhat_nm_dem` is GDP-scaled (it enters `ln_Q` unweighted; `piQ_hat` at **:2311** divides by
`w_qn_nm` to reach "own units", confirming the scaling). The market sector's own-unit VA is
therefore `ln_QN_nm + yhat_nm_dem/w_qn_nm`, and the correct share is

```
share_Qnm_nom = 100*w_qn_nm*(ln_QN_nm + yhat_nm_dem/w_qn_nm − ln_Q) + w_qn_nm*(pQ_level_nm − pQ_level)
              = [current expression] + 100*yhat_nm_dem                  ← the missing term
```

**The spec found the symptom and misread it.** §0.4 correctly derives the residual
`−100*(yhat_nm_dem + iv_gap)`, and then W2.3 + D12 classify it as *"diagnostics of model
economics, not of the port"* and decline to assert on it. That is the friendly read. The
adversarial read: `share_VA_sum_nom` is labelled a **closure check** in the `.mod` itself
(**:2785**, "closure check (~0)"), and a closure check that is structurally incapable of
being ~0 is not a diagnostic — it is a failing check whose failure has been re-labelled as
economics.

**Why it is not cosmetic:** the same `share_Qnm_nom` is `share_Qnm_nom(-1)` in the live
Divisia hook (**:2468** — the nm leg). A Divisia reweighting correction is only a
*reweighting* if the share deviations add to zero (`Σ_i S_i = 1 ⇒ Σ_i ŝ_i = 0`). Decompose
`Δp̃_i = Δp̄ + (Δp̃_i − Δp̄)` with `Δp̄` the common cyclical inflation component:

```
divisia_corr = (1/100)·( Σ_{i∈4} ŝ_i )·Δp̄            ← LEAK: not a reweighting
             + (1/100)· Σ_{i∈4} ŝ_i·(Δp̃_i − Δp̄)      ← the genuine payload

Σ_{i∈4} ŝ_i = share_VA_sum_nom − share_Qag_nom
            = −100·(yhat_nm_dem + iv_gap) − 100·w_qn_ag·(ln_Q_ag − ln_Q)
              − 0.0014·pQ_level_nm + 0.0014·p_Qm_level − w_qn_ag·(pQ_level_nm − pQ_level)
```

The leak is `(demand gap) × (common cyclical inflation)` — a product of two deviations, i.e.
**exactly the same second order as the payload**, so it does not vanish in the comparison and
cannot be dismissed as higher-order. With `yhat_nm_dem` of order 0.5 pp of GDP and `Δp̄` of
order 0.1 %/q, the leak is of order `5e-4` pp/q; the spec has no estimate of the payload to
compare it against, which is itself the problem — the memo would headline
`divisia_corr` as "the reweighting" with no evidence that the reweighting dominates.

**Required response (choose one, both stated in the spec):**

1. *Preferred* — MAIN-SESSION `.mod` fix, precisely:
   ```
   au_pac.mod:2778   share_Qnm_nom  = 100*w_qn_nm *(ln_QN_nm - ln_Q) + 100*yhat_nm_dem
                                    + w_qn_nm *(pQ_level_nm - pQ_level);
   ```
   `yhat_nm_dem` has SS `= 0` (**:4095**), so `share_Qnm_nom` keeps SS `= 0`, the `piQ` product
   stays strictly second order, and **order-1 production remains bit-identical**. Optionally add
   `share_iv_nom = 100*iv_gap` (SS `= 0`, **:4112**) into `share_VA_sum_nom` so the closure
   check reduces to the `±0.0014` price wedge alone and the `.mod`'s own "~0" label becomes
   true. This is an equation change ⇒ full §3 battery + Check H re-pin of (j) hashes; it is
   *not* a repin (order-1 IRFs of `share_Qnm_nom` do change, but no pinned IRF variable does —
   confirm against `dynare/pins/CURRENT_IRF_PINS.txt` before asserting that).
2. *If the `.mod` is not touched* — W1.6 must be extended to report the **two-way split**
   (leak vs reweighting) per shock, and W4.1 §3/§5 must state that `divisia_corr` as currently
   wired is *reweighting + demand-gap leak*, with the leak share quoted. The memo may not call
   the raw number "the reweighting".

### B3 — check (j)'s block extractor terminates inside a comment; `piQ_dom` trips it today

W2.2 specifies `eq_rhs_text_block` as *"RHS text from the line after `[name='NAME']` through
the first `';'`, per-line `'//'`-comment-stripped"*. The order of the two operations is not
stated, and it decides the answer. Measured over all 16 target equations:

| equation | block length, `;` found **before** stripping | block length, stripping **first** |
|---|---|---|
| `piQ` (**:2465-2470**) | 9 lines | 9 lines |
| **`piQ_dom` (**:2472-2475**)** | **2 lines** | **3 lines** |
| the 14 `share_*_nom` | 1 line | 1 line |

`piQ_dom`'s preamble comment contains a semicolon — *"Consumed by food/trimmed-mean/pi_c SR**;**
producer-side stays on aggregate piQ."* (**au_pac.mod:2474**). Under the raw-first reading the
extracted "RHS" is **two lines of comment text and no equation**. Consequences:

- the pinned `piQ_dom` hash guards **prose, not the equation** — the very drift class (j)
  exists to freeze is left unguarded;
- W2.4's promise *"Check (j) hashes are comment-stripped, so they survive these edits"* is
  **unenforced**: any future prose edit anywhere in that comment flips (j) to FAIL — a false
  fire, and one that trains the next reader to re-pin reflexively;
- worse, a re-pin under the raw reading would bake the comment into the pin, permanently.

**Required fix:** W2.2 must state the order explicitly — *"strip `//…` from each line FIRST,
then scan the stripped text for the terminating `';'`"* — and the function must **assert the
extracted block contains the LHS name and an `'='`**, raising rather than hashing if it does
not. That assertion turns the whole class of extraction failures (this one and any future
one) into a loud error instead of a silent mis-pin. Add to W2.2's acceptance criteria:
*"`--print-eq-hashes` output for `piQ_dom` must contain the string `piQ_dom =`."*

### B4 — §0.3's disjointness claim is false: Check H and the overlay share eight parameters

§0.3 concludes: *"The overlay is therefore untouched by the rescale; the only shared object is
`w_qn_nm = 0.583`."* Read `check_weight_closure.py:113-151`:

- `check_a` reads `w_c, w_ib, w_ib_m, phi_mcapex_dom, w_ih, w_gc, w_gi, w_x` and `m_*`,
  target `w_qn_nm`;
- `check_b` reads `w_c, w_ib, w_ib_m, w_ih, w_gc, w_gi, w_x`, `n_*`, `w_nm_g`, target `w_qn_nmk`.

The overlay reads `w_c, w_ib, w_ih, w_gc, w_gi, w_x` (**:2795-2801, 2787**) plus `w_qn_nm`
and `w_qn_nmk` (**:2776, 2779**). **Shared set = {w_c, w_ib, w_ih, w_gc, w_gi, w_x, w_qn_nm,
w_qn_nmk} — eight parameters, not one.**

The spec's *conclusion* is right for the 2026-08-03 event (the rescale moved `m_i`/`n_i`
only — confirmed: none of `m_c, m_ib, m_ih, m_g, m_x, n_c, n_ib, n_ih, n_x` appears anywhere
in **:2775-2803**). Its *reason* is wrong, and the reason is what W4.1 §4 puts in the memo.

**Why the distinction bites.** The closure `S = Σ_j w_j·m_j = w_qn_nm` has two sides. A future
closure repair executed on the **expenditure weights** instead of on `m_i` — a perfectly
legitimate option when the ABS expenditure basket is re-based — would keep Check H green
while breaking `w_c + w_ib + w_ih + w_gc + w_gi + w_x − w_m = 1`. That is precisely the drift
proposed check (i) leg 3 catches, so **D10 is well motivated for the right reason, not the
stated one.**

**Required fix:** replace §0.3's last sentence with the eight-parameter statement and the
two-sided-closure argument, and propagate to W4.1 §4 and to `register_entry_draft.md`.

---

## Part 3 — non-blocking, should fix

**N1 — A1 is two different objects.** W1.1(5) says reuse `assert_ss_resid` for A1; W1.2 defines
A1 as `max|dynamic_resid([ys;ys;ys], 0, params, ys)|`. `assert_ss_resid.m` evaluates
`M_.fname.static_resid(oo_.dr.ys, …)` — the **static** file. The nonlinear recursion iterates
the **dynamic** residual, so A1 must be the dynamic one; `assert_ss_resid` is a supplementary
static check reported alongside. Also note `assert_ss_resid`'s own default tol is `1e-6` while
A1 demands `1e-9`; the live measured static value is `4.441e-16`
(`check_trend_consistency_report.txt:4`), so `1e-9` is safe on both — but say which bound
applies to which object.

**N2 — §0.2 mis-attributes the trend cancellation.** The spec says the `.mod` comments assert
the offsets cancel at SS and "the driver does not trust this". The cancellation is not done by
hand-written offsets at all: `au_pac.mod:2018-2065` declares `log_trend_var` / `log_deflator`,
so **Dynare detrends and the generated files are the stationary model** (§1.5, B1). This
matters for W3.4: if A1 ever fails, the spec's prescribed narrative ("the 2026-08-02 trend
rework broke the fixed point") points at hand-written `+pi_ss_au` offsets, when the actual
suspects are the deflator declarations and the `steady_state_model` block. Correct §0.2 and
W3.4's A1 escalation text.

**N3 — "exact" is false, and `--tol` changes meaning.** Measured from `model_object.json`:

```
Σ w_qn_*  = 0.9999999999999999   (dev −1.110e-16)   ← NOT exact
Σ w_pq_*  = 1.0                  (dev  0)
E-side    = 1.0                  (dev  0)
w_m split = 1.0                  (dev  0)
```

Harmless at `tol = 1e-9`, but drop the word "exact" from §0.3. Separately: checks (a)-(g) use
`rel = |S − target|/target`; W2.2 tells check (i) to use the same `args.tol` as an **absolute**
bound. One flag with two meanings inside one script is a future trap — document it in the
`--tol` help string and in the (i) label.

**N4 — nothing bounds the cross-basis wedge; this is the closure Check H cannot see.**
The Divisia's *fixed* weights are `w_pq_*` (inside `pQ_level`) while its *deviation* weights
are `w_qn_*` (inside `share_Qi_nom`). Measured wedges: `−0.0014` (nm+ag) and `+0.0014` (m),
`0.0` for nmk and dw. Check (i) leg 2 only requires `Σ w_pq = 1`, so `w_pq_nm → 0.65` with
`w_pq_m → 0.0573` passes (i) *and* (a)-(h) while the two bases diverge by 0.05. Add:

```
(i).5  Divisia weight-basis wedge:
       |(w_qn_nm + w_qn_ag) − w_pq_nm| ≤ 0.005,  |w_qn_m − w_pq_m| ≤ 0.005,
       |w_qn_nmk − w_pq_nmk| ≤ 0.005,            |w_qn_dw − w_pq_dw| ≤ 0.005
```

Cite `au_pac.mod:1730` as the design intent ("ag VA rides `pQ_level_nm`", `w_pq_nm` was set
`+0.0035` specifically to absorb the ag price slice) — the bound formalises a rule that is
currently only a comment. Cannot false-fire at 0.005 given today's `0.0014` maximum.

**N5 — P1 is unit-blind and unguarded.** `0.1*randn` is 10 pp on a FRACTION-class variable and
0.1 pp on a PERCENT-class one. Two rows evaluate `exp()`: `u_meas_bev = nairu_rep*exp(100*u_gap/nairu_rep)`
(**:3053**) — a draw pushing `nairu_rep` toward 0 gives `Inf`/`NaN`; and
`ln_QN_nm = … log(alpha_nm*exp(…) + (1 − alpha_nm))` (**:2684**) — the log argument can go
non-positive. Require `assert(all(isfinite(g1p(:))), …)` and a halve-and-retry with the scale
recorded in the report. Additionally run P1 at **two scales** (0.1 and 0.01): an identical
differing-row set across scales is the evidence for nonlinearity; two draws at one scale test
only draw-noise, not the threshold. As specced, a row with curvature below the fixed `1e-9`
absolute Jacobian threshold is a silent false negative — and D4 ("no allowlist") makes false
negatives, not false positives, the dangerous direction.

**N6 — census corroborated** (see §1.3). Recorded so the spec's §0.1 table can be cited as
`[stated]` rather than `[derived from a design read]`.

**N7 — W3.4's `eps_i` contrast expectation does not follow.** The spec expects `divisia_corr`
"near-zero for `eps_i`" and would treat a non-small value as an anomaly. Under B2 the leak term
is `(demand gap) × (common cyclical inflation)`, and a 25 bp monetary shock is precisely the
experiment that maximises *both* factors while producing little relative-price dispersion —
so `eps_i` is plausibly the **largest leak / smallest payload** case, i.e. the one most likely
to look like a failure. Either fix B2 first, or restate the W3.4 expectation on the
*reweighting component* `(1/100)Σŝ_i(Δp̃_i − Δp̄)` only.

**N8 — Check G is missing from W3.1.** The preconditions list `model_facts --check`,
`check_weight_closure.py` and `check_structural_claims.py`, but not
`python3 dynare/aux/check_prose_staleness.py`. W4 creates two new prose documents dense with
parameter values, W2.4 adds numeric claims (`±0.0014`) to a `.mod` comment, and this review adds
more. Check G is a pre-commit blocker on lines a commit **adds**. Add it to W3.1 and instruct
authors to mark deliberate historical quotes `[superseded]`.

---

## Part 4 — designer's open questions, answered from the closure lens

**Q1 — should agriculture get a dedicated deflator and join the Divisia (P0c)?**
Low priority as a data project, **but its exclusion is not currently neutral**. Because
`Σ_i ŝ_i ≠ 0` (B2), dropping ag from the four-sector correction does not cancel — the term
`−100·w_qn_ag·(ln_Q_ag − ln_Q)` is one of the leak components, and `w_qn_ag = 0.0213` is a
non-trivial 2.13 % of GDP. Sequence it: **fix B2 first**; once the shares add up, ag's omission
becomes a clean bounded approximation of known weight and P0c can stay parked with a stated
error bound. Note also that ag currently rides `pQ_level_nm` in `share_Qag_nom` (**:2783**) and
that `w_pq_nm` was deliberately inflated by `+0.0035` to carry the ag price slice
(**:1730**) — a dedicated ag deflator therefore requires a *coordinated* change to `w_pq_nm`,
`w_pq_ag` and check (i) leg 2, not just a new series.

**Q2 — should the cumulative-Σ Divisia row become a standing-battery "gate v2" row?**
**No — keep it in the diagnostic**, and for a sharper reason than the spec gives.
`divisia_cum` is a cumulated second-order object that, as wired today, is contaminated by the
B2 leak; promoting it to the standing battery pins a number that will move the moment B2 is
fixed. Revisit only after (a) B2 is resolved and (b) the nonlinear solve has a first
production use. The register §3 note in W4.2 is correct as drafted.

**Q3 — should Check E's grammar learn to parse the reworded `:2771` comment?**
**No — reword only, and delete the claim rather than qualify it.** Check E's test is
transitive: does the variable's reader closure reach a *dynamic* variable? For `share_*_nom`
the closure is `share_Qi_nom(-1) → piQ → piQ(-1) → h_pac` — it **does** reach dynamic
variables, so a parseable "feeds nothing live" claim would correctly FAIL. Teaching Check E to
accept an *order-conditional* exemption ("live only at order ≥ 2") would require it to reason
about the linearisation point, which it cannot do from the reference graph — it would be a
grammar that certifies a claim it cannot verify, i.e. exactly the "superseded tool that still
runs" hazard CLAUDE.md warns about. W2.4 edit 1 already removes the phrase; that is the right
and sufficient fix. Record the ruling so nobody re-proposes the grammar extension.

**Q4 — headline magnitude: 10 % permanent ToT, or a 1-sd impulse?**
**Keep 10 %.** The reported object is second order, so it scales as `impulse²`: a 1-sd
`eps_tot_perm` (order 1-3 % on the historical record) would deliver roughly `(sd/10)²` ≈ 1-9 %
of the 10 % number, pushing `divisia_corr` toward the Newton tolerance (`1e-12`) and making
the headline indistinguishable from solver noise. Report the 1-sd figure only as a secondary
"economically-scaled" row **and only if** the shock sd is cited to a reproducing artefact —
per CLAUDE.md a measurement whose artefact cannot be followed is `[unverified]`, and the
memory record flags that several cited estimates in this repo have no reproducing artefact.
The A6 quadratic band gives a principled way to state the conversion: `divisia_corr(1sd) ≈
divisia_corr(10 %)·(sd/10)²`, quoted with the measured `gap_k/gap1` ratio as evidence the
scaling law holds.

---

## Verdict

**REVISE.** B1 and B2 are arithmetic/specification defects that would put a wrong number in
the memo while every specced assertion reports PASS. B3 is a guard that guards prose. B4 is a
false statement that the spec routes straight into the memo and the register.

What survives: the nonlinearity census, the `§0.4` decomposition, the `L ≡ 0` result, the P3
negative control, the bit-identical-at-order-1 claim (now verified against the
`steady_state_model` rather than asserted), and the "no BK gates, no repin" ruling. The
architecture of W1 (mechanical audit, no allowlist, fatal Newton failure, report-then-error)
is the right design and I could not break it.
