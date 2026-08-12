<!-- model-sha1: 97c796fbd5f2c71402505eb9e8b2c064931eac97 | repo-head: 98e6558d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# REVIEW — SD_GAP_SPEC.md, lens: IDENTITY ALGEBRA (adversarial)

**Verdict: REVISE.** Six blocking items. The core algebra of the spec is *correct* — I
re-derived F0, F3, F2, the whole M4 Level-B regrouping and the W2 import-deflator proof from
`au_pac.mod` and the compiled object without using the spec, and got the spec's answers,
including the non-obvious G6 coefficient. What breaks is (i) two asserts that will fire
spuriously and mislead the main session, (ii) one pre-registered *finding* (F4's "no demand
feed") that is factually false for dwellings, (iii) the data benchmark's identity statement
and choice of comparator, and (iv) a lower-risk design for W3 that the spec does not consider.

`model_facts --check` = FRESH (`mod_sha1=97c796fb…`); every parameter value below is from
`python3 dynare/aux/model_facts.py`, never from prose or a grep. All `.mod` citations are
`file:line` against the working tree at HEAD `98e6558d`.

---

## 1. WHAT SURVIVED (do not re-derive these)

**S1 — `sd_gap ≡ ln_Q_E − ln_Q` (F0). CONFIRMED [stated].** `:3486 sd_gap = yhat_E − yhat_au`;
`:3474 yhat_E = ln_Q_E − ln_QN`; and — the premise the spec asserts only from the `:2777`
*comment* — there is a genuine equation `:2388 yhat_au = ln_Q − ln_QN`. Same `ln_QN`, so the
identity is exact. Both `ln_Q` and `ln_Q_E` sit in the same `LT_Y` group (`:2048`), so the
identity also survives Dynare's detrending and is valid on the deviation paths the diagnostic
will use.

**S2 — the F3 recursion. CONFIRMED, re-derived independently [stated].** `:3472` and `:3480`
are character-identical except the `− theta_E*(ln_Q_E(-1) − ln_Q(-1))` term, so both carry the
same increment `X(t)`. Then
`ln_Q_E(t) − ln_Q(t) = (1−θ_E)·sd_gap(t−1) + [X(t) − Δln_Q(t)]` and `X(t) − Δln_Q(t) = ΔD(t)`
with `D = ln_Q_div − ln_Q = yhat_div − yhat_au`. Hence `sd_gap(t) = (1−θ_E)sd_gap(t−1) + ΔD(t)`
exactly. `theta_E = 0.1` compiled.

**S3 — F2's inventories cancellation. CONFIRMED [stated].** `ln_Q` (`:2778`) carries the
`iv_gap` LEVEL; `ln_Q_E`/`ln_Q_div` carry `(iv_gap − iv_gap(-1))`. In `ΔD = Δln_Q_div − Δln_Q`
both become `iv_gap(t) − iv_gap(t−1)` and cancel term-for-term. The prompt's
"level-vs-change asymmetry" candidate is indeed a non-driver of `sd_gap` (see N3 for the one
qualification the spec owes).

**S4 — the M4 Level-B regrouping is algebraically EXACT; no term is silently dropped.
CONFIRMED [stated].** I re-derived it from `:2778`, `:3512`, `:3524`, `:3569`, `:3575`, `:2720`
without reading M4 first, and obtained G1–G6 verbatim. The two load-bearing intermediate steps
both check out: (a) `:2720 ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk` ⟹
`w_qn_nmk·ln_Q_nmk = w_qn_nmk·ln_QN_nmk + yhat_nmk_dem`, which is what makes V3's substitution
legal; (b) the potentials cancel inside both brackets, leaving
`w_qn_nm·Δln_QN_nm + Δyhat_nm_dem = dln_Q_nm_dem − kappa_mqc·Δqn_m_abs + w_qn_nm·Δeps_q`
(sign of the `kappa_mqc` leg in G4 is right; `kappa_mqc = 0` compiled, so that leg is
identically zero — worth saying in the report). G6's coefficient
`w_ib·w_ib_m·(m_ib + n_ib − phi_mcapex_dom)` is exactly what falls out of the C4 strip/add-back
asymmetry between `:3512` (add-back present) and `:3569` (absent). This is the part of the spec
I most expected to break and could not.

**S5 — F4's 0.2321 is EXACT, not approximate, and I initially thought it was wrong.
CONFIRMED [stated].** The naive six-leg sums are `Σ w_i·m_i = 0.586139` and `Σ w_i·n_i =
0.185349`, neither of which equals `w_qn_nm = 0.583` / `w_qn_nmk = 0.1849`; the closure legs in
`check_weight_closure.py` check_a/check_b carry the mining-capex strip and the C4 add-back. Under
a uniform impulse (all six components **and** `dln_ib_m` at +1), G6's coefficient cancels the C4
mismatch identically and
`ΔD = (Σ_6 w_i − w_m) − S − S_nmk = 1 − w_qn_nm − w_qn_nmk = 0.2321 = w_qn_m + w_qn_dw + w_qn_ag`.
Premise noted at N1.

**S6 — W2's import-deflator proof. CONFIRMED, including two premises the spec does not
verify [stated].**
- (P2) `(0.95+0.05).hex() = 0x1.0000000000000p+0`, `== 1.0` → `True`.
- (P1/P4) I ran a full-file `@#if`-nesting census: `p_M_level` (`:2423`), `p_M_e_level`
  (`:3385`), `pi_m` (`:3392`), `p_M_ne_level` (`:3396`) each have **exactly one** model-block
  assignment, all at conditional depth 0; the only other assignments are `steady_state_model`
  rows (`:3977`, `:4030`, `:4048`, `:4049`, `:4050`, `:4052`). No regime/COMFX branch can break
  the chain.
- (P3) all three levels in the `LT_P` group (`:2061`), SS 0; the SS block sets
  `pi_m = pi_m_ne = pi_m_e = pi_ss_au`, itself consistent only because the weights sum to 1.
- **Premise the spec omits and which I checked:** the identity must survive Dynare's
  *detrending*, because the proposed gate row runs on deviation paths. It does — each detrended
  deviation obeys `d̃p(t) = d̃p(t−1) + d̃π(t) − d̃pibar_au(t)`, and `pibar_au` enters all three with
  coefficient exactly 1, so the composite reproduces `p_M_level`'s recursion iff
  `w_m_ne + w_m_e = 1`. It does. `d̃ ≡ 0`. Identity (6) is a legitimate assertable drift row and
  ~1e-12 is the right expectation. The parked register item **is** a non-issue.

**S7 — M7's "theta_E = 0 not run" ruling. CONFIRMED, and it is the right call [stated].** With
`theta_E = 0`, `:3472` becomes character-identical to `:3480` and both start from SS 0, so
`ln_Q_E ≡ ln_Q_div`. I re-verified F1 independently: `ln_Q_E`, `yhat_E`, `sd_gap`, `ln_Q_div`,
`yhat_div` appear only at declarations `:198–201`, the `LT_Y` group `:2048`, their own block
`:3470–3486`, `steady_state_model` `:4102–4106`, `stoch_simul` `:4674`, and two comments
(`:132`, `:2817`). `theta_E` appears only at `:625`, `:1547`, `:3472`. So `yhat_div` **is** the
`theta_E = 0` arm, on the identical shock draw, at zero re-solve cost.

**S8 — F8.** `grep -cE 'sd_gap|yhat_E|ln_Q_E|yhat_div|share_' dynare/pins/CURRENT_IRF_PINS.txt`
= 0 over 110 lines. Pins are untouched. **CONFIRMED.**

**S9 — `share_iv_nom = 100*iv_gap` is the correct first-order object [stated].** Using
`Σ w_qn_* = 0.118+0.583+0.1849+0.0928+0.0213 = 1.0000` exactly and `:2778`, the volume part of
`share_VA_sum_nom` collapses to `100·(ln_Q − iv_gap) − 100·ln_Q = −100·iv_gap`, so the current
`:2799` comment is right and the fold-in leaves the price wedge alone. The "no price leg
because the SS nominal share is zero ⟹ any deflator enters at order ≥ 2" argument is sound, and
the `×100` fraction→pp bridge is visible and matches the sibling equations. Check-(j) trip and
re-pin correctly called out (`check_weight_closure.py:126-127` strips comments before hashing,
so the comment-only edits M2/M3/M4 are hash-safe — F9 confirmed).

**S10 — anchors and mechanics.** `check_identities.m` line 60 is the `(3)` fprintf and line 69
is `chk = max(abs([id1 id2 id3]),[],'all') < 1e-8` — the W2 edit's anchors are correct as of
this tree, and `[id1 id2 id3 id6]` concatenates four 1×5000 row vectors legally. The E14 pins
are `std(·)*100`, i.e. pp (`check_identities.m:65-68`), so M1's
`abs(100*std(sd) − 2.0692) < 5e-3` is the right bridge and the F6 comparison of 2.0692 pp
against 0.5151 pp is class-consistent (see N10 for the full units audit).

**S11 — M5's orthogonality premise holds.** The `.mod` declares **zero** `corr` statements, so
`M_.Sigma_e` is diagonal and `Var_j = Σ_k (e'T^k R(:,j)σ_j)²` is a valid decomposition. Worth
printing as a header premise, because `check_identities.m:52` draws independent `randn` from
`sqrt(diag(Sigma_e))` and would be silently wrong if a correlation were ever added.

---

## 2. BLOCKING

**B1 — M3/M4's reconstruction asserts will fire spuriously: the leg filters are seeded
`F_k(1)=0` on a path where `sd_gap(1) ≠ 0`.** M0 says to copy `check_identities.m`'s harness
verbatim, and that harness truncates (`Y = Y(:,burn+1:end)`, `:53`); on the truncated window
`Σ_k F_k(t) = sd_gap(t) − (1−θ_E)^(t−1)·sd_gap(1)` with `sd_gap(1)` a draw of order 0.02, so the
residual only falls under `1e-8` at `t ≈ 1 + ln(1e-8/0.02)/ln(0.9) ≈ 139` — the assert fails by
six orders of magnitude and the spec's own instruction ("any failure = the diagnostic or vintage
is wrong") sends the main session hunting a non-existent algebra error. **Fix:** run the leg
recursions from `t = 1` of the *untruncated* H=6000 path (where `Y(:,1)=0` ⟹ `sd_gap(1)=0` and
the reconstruction is exact for every t), then discard the burn only for reported moments; and
index M2's recursion assert `t = 2:end`.

**B2 — the rng stream must be drawn exactly as `check_identities` draws it, or M1's assert
fires.** M0 says "store the drawn shock matrix `E (ne×H)`". `check_identities.m:52` draws
`randn(ne,1)` inside `for t=2:H`, i.e. `H−1` draws with iteration `t` consuming the `(t−1)`-th
block. `E = randn(ne,H)` mis-aligns the stream by one column and reproduces nothing. **Fix:**
specify `E = zeros(ne,H); E(:,2:H) = randn(ne,H-1);` (column-major fill gives the identical
stream) and state that M1's assert message must name stream misalignment as the first suspect.

**B3 — F6's stated identity is sign-inverted, and it picks the loosest of the two available ABS
comparators, so the "4.0×" headline does not survive [stated, computed from the repo raw
files].** (i) ABS 5206 defines the discrepancies so components **plus** the discrepancy equal
GDP: I verified `max|GDP − (GVA + taxes-less-subsidies + SD(P))| = 340 $m` on ~500,000 $m
(n=132) and `mean[GDP − (GNE + X − M + SD(E))] = +3,147 $m`. Hence `SD(E) = GDP − GDP(E)`,
`SD(P) = GDP − GDP(P)`, and **`SD(E) − SD(P) = GDP(P) − GDP(E)`** — the negative of what F6 and
`sd_gap_data_benchmark.py`'s docstring assert. Confirmed empirically:
`corr(SD(E)−SD(P), ln(GDP_E/GDP_P)) = −0.31` in levels, **−0.977 in first differences**. `std`
and `max|·|` are unaffected; the reported `mean = −0.0207` has the wrong sign for the model's
orientation. (ii) Substantively: the published SD series close the *current-price* identity; in
chain volumes they do not (the E-side residual above reaches 12,907 $m ≈ 2.3% of GDP). The
direct chain-volume counterpart of `ln_Q_E − ln_Q` — `100·ln((GNE+X−M)/(GVA+taxes))`, same two
repo files, same 1993Q2–2026Q1 window, n=132 — gives **raw std 1.4941 pp** (mean −1.0187, range
−5.83…+1.12), **linearly detrended std 0.7567 pp, max|·| 2.6273**, first-difference std 0.7113.
Model/data is then **1.38× (raw) or 2.73× (detrended)**, not 4.0×. **Fix:** correct the identity
statement's sign, report both comparators, and lead with the chain-volume one — it is the object
the model's Divisia-vs-VA construction actually corresponds to. (Bonus: the chain-volume
comparator is itself strongly trending, which is independent data evidence for open question 2.)

**B4 — F4's supporting claim "mining, dwellings and agriculture VA have no demand feed" is FALSE
for dwellings, and materially so [stated].** `:2408
yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + psi_dw*ph_gap(-1) + beta_dw_c*yhat_nm_dem(-1) + eps_q_dw`
with compiled `beta_dw_c = 0.053`, `rho_dw = 0.945` (`psi_dw = 0`): a live lagged market-demand-gap
feed with long-run multiplier `0.053/(1−0.945) = 0.964` — essentially one-for-one at long
horizons, half-life `ln(0.5)/ln(0.945) ≈ 12` quarters. So 0.2321 is an **impact** coefficient and
`w_qn_dw = 0.0928` of it closes behaviourally. Mining and agriculture *do* survive the claim
(`:2402 q_m_gap` reads only `pcom_gap`, `yhat_us(-1)` and its own lag; `:2738 yhat_ag_gap =
rho_ag*yhat_ag_gap(-1) + eps_ag`). Consequences to fix: (a) F4's citation `:2762` points at
`dln_y_star_dw_rep = kappa_qh*dln_k_dw(-1)`, the dwellings **potential**, which does not support
a claim about the dwellings **gap**; (b) M4's group label "G3 supply-driven sector VA" mislabels
its dwellings component — split G3 into G3a (mining + agriculture) and G3b (dwellings); (c) the
M4b comment draft ("demand reaches the mining/dwellings/ag VA legs only behaviourally") is about
to be written into the monolith and must say which sector has which feed, since the current text
would be as falsifiable-and-wrong as the text it replaces.

**B5 — W3's `share_VA_sum_nom` fold-in is the higher-risk of two equivalent designs; the
alternative removes every ripple. Adopt it or record why not.** As specified the edit
*redefines* an existing variable, which forces (a) the `check_nl.m` payload netting patch
(ripple 1), (b) a moved check-(j) hash *in addition to* a new entry, (c) the M2 piQ comment
edit, and (d) a variable named `share_VA_sum_nom` that no longer sums VA — while remaining the
object piQ's disclosed omission is expressed against. Defining `share_iv_nom = 100*iv_gap` **plus
a new** `share_GDP_sum_nom = share_VA_sum_nom + share_iv_nom` gives the identical trap (residual
= price wedge alone), leaves `share_VA_sum_nom` and its hash untouched, needs **no** `check_nl`
patch and **no** piQ comment edit, and keeps the names honest — at a cost of +2 statics instead
of +1 (dims 413 rather than 412).

**B6 — step 5's acceptance criterion contradicts `irf_prepost.m`'s own adjudicated contract and
will probably FAIL [stated].** W3's rationale and W4 step 5 say "no new predetermined state ⟹
… all other fields BITWISE identical … Any non-bitwise field outside those two families = FAIL",
but `irf_prepost.m`'s header records the opposite ruling — "strict bitwise identity is …
unattainable FOR ANY edit that resizes the state vector, and is replaced by NOISE_TOL=1e-9" —
and its compare mode already tiers bitwise / noise / FAIL. Adding `share_iv_nom` adds a static
variable and an equation, growing `nstatic`; Dynare eliminates the static block with a
factorisation whose pivoting and floating-point operation order change when a column is added, so
the reduced pencil handed to the QZ differs at machine-eps and downstream fields move at
~1e-15…1e-12 — the same noise mode already documented for E1. **Fix:** state the criterion as the
tool's existing tier (bitwise OR `< NOISE_TOL` = PASS) and delete "stricter than the E1 episode",
otherwise a hard gate fails on round-off and the pass gets aborted for nothing.

---

## 3. NON-BLOCKING (accuracy, wording, and one thing the spec cannot see)

**N1 — F4's premise.** The 0.2321 result requires the uniform impulse to move `dln_ib_m` by +1
too. Holding mining capex fixed, the impact wedge is
`0.2321 − w_ib·w_ib_m·(m_ib + n_ib − phi_mcapex_dom) = 0.2321 − 0.13·0.21·0.131453 = 0.22851`.
State the premise where the number is quoted.

**N2 — F3's ×2.294 is a white-noise benchmark, not an explanation.** `1/√(1−0.9²) = 2.2942` holds
only if `ΔD` is serially uncorrelated. `ΔD` is the first difference of an I(1) object and is
generically autocorrelated. M6 already measures the ACF — so downgrade the *headline* sentence
(and memo §1's draft) from "is a ×2.294 persistence-amplified wedge" to "would be ×2.294 if `ΔD`
were white; M6 measures the true amplification".

**N3 — F2 vs F5 are internally inconsistent as worded.** "Inventories contribute **zero** to
sd_gap" is true of the *accounting legs*; F5's own table records `eps_iv → sd_gap −0.0263`, which
arrives through general equilibrium (`iv_gap → yhat_au → b3_c/b3_ih/phi_g → the expenditure
legs`). Qualify F2 to "zero as an accounting leg; residual `eps_iv` effects are GE, not
aggregation".

**N4 — open question 2 is answerable analytically: `D` IS I(1); M6's block test is
confirmation, not discovery [inferred, strong].** Cumulating `ΔD`, G4 contributes
`θ_dem·Σ_{s≤t} yhat_nm_dem(s−1) + θ_dem_nmk·Σ yhat_nmk_dem(s−1)` — partial sums of stationary
zero-mean series, i.e. driftless I(1) — with nothing in `D` to offset them (the remaining terms
are expenditure `*_level` levels, the m/dw/ag VA levels, `kappa_mqc·qn_m_abs ≡ 0`, and stationary
`eps` wedges). Equivalently and more simply: `ln_Q_div` is a free accumulator with no
error-correction to anything, so `D = ln_Q_div − ln_Q` is cointegrated only by accident. So
`:3477`'s "bounded" must become "bounded by theta_E only" — the M4b draft already says this; this
derivation is its proof. B3's chain-volume data counterpart trends the same way.

**N5 — M5's tail-test misinference.** "if the tail is not `< 1e-12·Var_j` … that would itself be a
finding: sd_gap inherits a unit root" is wrong: a *stable but slow* root does the same thing —
at `K = 4096`, a root at 0.999 leaves `0.999^4096 ≈ 0.017` of its amplitude. Tail failure is
evidence of slow modes. The unit-root question is settled by whether `sd_gap`'s IRF *settles* at
a non-zero value, which it cannot: `ΔD → 0 ⟹ sd_gap → 0` by S2. Reword.

**N6 — precision defect in the W2 `.mod` comment about to be committed.** "this leg contributes
NOTHING to the share_E_sum_nom price wedge" is false as written: the import leg contributes
`w_m·(p_M_level − pQ_level)` to that wedge and always will — the whole expenditure price block is
a `Σ w_e·p_e`-vs-`pQ_level` (w_pq basis) wedge. What contributes nothing is the
*composite-vs-`p_M_level` difference*. Suggested wording: "… contributes nothing to the price
wedge **as a deflator misalignment**: the ne/e composite *is* `p_M_level`, so this leg's
contribution is the ordinary `p_M`-vs-`pQ_level` basis difference, not a second import deflator."

**N7 — line-citation drift.** F4's `:2762` → `dln_y_star_dw_rep` (potential, not gap); F4's
`:2740` → `ln_Q_ag = ln_QN_ag + yhat_ag_gap` (the weather claim is `:2738`). F5's `:3524`, and
`:3512/:3569/:3575`, `:198–201`, `:2048`, `:4102–4106`, `:4674`, `:1547` all check out.

**N8 — a basis inconsistency INSIDE `ln_Q_E` that the spec's decomposition structurally cannot
surface.** [stated] The C/IB/IH legs accumulate only the **cyclical** levels while the G/IG/X/M
legs accumulate the **full de-drifted** levels: `:2490 dln_c = (ln_c_level − ln_c_level(-1)) +
g_y` (likewise `:2493`, `:2496`) so `(dln_c − g_c) = Δln_c_level`, whereas the reported level is
`:2824 ln_C = ln_C_star + ln_c_level` with `:2821 ln_C_star = ln_C_star(-1) + dln_c_star_bar +
g_c` (and `:2830`, `:2836` for IB/IH) — while `:2872 ln_G = ln_G(-1) + dln_g`, `:3445 ln_IG =
ln_IG(-1) + dln_ig`, `:3191 ln_x_level`, `:3194 ln_m_level` have no star split at all. So
`ln_Q_E` differs from the model's own reported expenditure aggregate by
`w_c·ln_C_star + w_ib·ln_IB_star + w_ih·ln_IH_star` (0.74 of the expenditure weight), driven by
`:3096 dln_c_star_bar` (permanent income `pv_yh`, the real long rate, PAYG) and its IB/IH
analogues. [inferred] This is a candidate driver of the `sd_gap` *magnitude* that M3/M4 cannot
see, because they decompose the equations *as written*. Cheap decisive test, one REPORT line in
W1: `std(w_c*ln_C_star + w_ib*ln_IB_star + w_ih*ln_IH_star)` on deviation paths and its
correlation with `sd_gap`. **Caveat that keeps this out of scope for the pass:** the same
`(dln_c − g_c)` convention is used by `dln_Q_nm_dem`/`dln_Q_nmk_dem` (`:3512`/`:3569`), so it is a
model-wide convention question, not an sd_gap-local bug — measure it, do not "fix" it here.

**N9 — open question 5 already has an expected answer, and it is "refuted" [inferred, from N8's
algebra].** `share_c_nom`/`share_ib_nom`/`share_ih_nom` (`:2807–2811`) use `ln_C`/`ln_IB`/`ln_IH`
(star-**inclusive**) while `ln_Q_E` uses the star-exclusive increments, so the volume part of
`share_E_sum_nom` differs from `100·(ln_Q_div − ln_Q)` by `100·(w_c·ln_C_star + w_ib·ln_IB_star +
w_ih·ln_IH_star)` — plus the entire price block, plus the free-vs-error-corrected difference. The
spec is right to keep the `:2817` fix out of this pass, but the memo should record that a *low*
correlation is the expected result, so nobody reads it as noise.

**N10 — units audit: CLEAN, with one out-of-scope observation.** `sd_gap`, `yhat_au`, `yhat_E`,
`iv_gap`, `ΔD` and every G-leg are FRACTION class; `check_identities.m:65-68` prints `std(·)*100`,
so the E14 pins are pp and M1's `100*std(sd)` bridge is right, and F6's 2.0692 pp vs 0.5151 pp is
class-consistent. `share_iv_nom = 100*iv_gap` carries the visible fraction→pp bridge matching its
siblings. `:3208 ln_MN = ln_m_level + p_M_level/100` carries the PERCENT→FRACTION bridge, so no
cross-class defect arises anywhere in the W2 chain. Observation, **out of scope, not
investigated**: `:2078 log_trend_var(log_growth_factor = g_y + pi_ss_au/100)` adds `g_y = 0.75`
to `pi_ss_au/100 = 0.00625`, i.e. applies the `/100` bridge to one addend only. Nothing in this
spec touches `LT_YEN`; flagged for the record, not as a finding.

**N11 — `check_nl` ripple acceptance is an expectation, not a guarantee (moot if B5 is
adopted).** `(s_va_new − s_iv) ≡ s_va_old` exactly in exact arithmetic, but the Newton backsolve's
residual vector gains an element, so iterates can differ at solver tolerance and the cumulants are
sums over H. Have the patched script *print* the (A)/(B)/(C) delta rather than rely on
"equal at printed precision" by eye.

---

## 4. What I could not break

I attacked, in order: the F0 identity (survived); the F3 recursion (survived, re-derived); F2's
cancellation (survived); the completeness of the Level-A leg list (survived — the twelve legs are
exhaustive once the two `Δiv_gap` terms cancel); the M4 regrouping term by term including G6
(survived); F4's arithmetic (survived — and the naive computation that made me think it was wrong
is itself the reason the C4 legs must be in the closure); the W2 proof and all four of its
premises plus a fifth the spec never states (survived); F1's reference graph and hence M7's ruling
(survived); F8's pin claim (survived); and the fraction/percent bridges throughout (survived).
The failures are concentrated in the *operational* layer — assert initialisation, rng stream,
gate criterion — and in three *claims about the world*: the dwellings demand feed, the ABS
discrepancy's sign convention, and the choice of data comparator.
