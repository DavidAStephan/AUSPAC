<!-- model-sha1: 97c796fbd5f2c71402505eb9e8b2c064931eac97 | repo-head: 98e6558d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- model_facts --check reports FRESH against the current au_pac.mod. No MATLAB/dynare was run
     for this review (hard rule 1); every model-state claim is from au_pac.mod text I read,
     dynare/aux/model_object.json via model_facts.py, or Dynare 7.0 source I read. -->

# REVIEW — SD_GAP_SPEC, adversarial lens: **closure consequences**

**VERDICT: REVISE.** I worked the algebra independently and could not break the spec's
mathematical core — F0–F3, the M4 Level-B regrouping, the W2 identity proof, and the M7
"don't re-solve" ruling all survive a hostile re-derivation, and several are better than the
spec claims (details in §A). What does not survive is the **execution layer**: ten concrete
defects, of which three (**R1, R4, R5**) will hard-fail on first run, two (**R2, R3**) will
produce a *spurious FAIL verdict on the inertness gate* — the single most dangerous failure
mode here, because it looks like the edit broke the model — and two (**R7, R11**) are wrong
facts about the model that the headline diagnosis and the drafted `.mod` comments both rest on.

---

## A. WHAT SURVIVED MY ATTACK — do not re-derive these

I attacked each of these and failed. Recorded so the designer/implementers need not redo them.

### A1. F0/F3 — the recursion is exact, and I re-derived it from scratch [stated]

From `au_pac.mod:3472` and `:3480`, the two accumulators differ **only** in the `-theta_E*(ln_Q_E(-1)-ln_Q(-1))` term (I diffed the two lines term by term; the seven expenditure legs, `(iv_gap-iv_gap(-1))` and `+g_y` are byte-identical). Hence with `A ≡ ln_Q_E − ln_Q_div` and `D ≡ ln_Q_div − ln_Q`:

    A(t) = A(t−1) − theta_E·sd_gap(t−1)
    sd_gap(t) = A(t) + D(t) = [sd_gap(t−1) − D(t−1)] − theta_E·sd_gap(t−1) + D(t)
              = (1 − theta_E)·sd_gap(t−1) + ΔD(t)                      ∎

`1/sqrt(1−0.9²) = 2.29416`, `2.0692/2.29416 = 0.9019`, `ln(0.5)/ln(0.9) = 6.58` — all three
arithmetic claims check. F3 is correct.

### A2. F2 — inventories genuinely cancel [stated]

`ln_Q` (:2778) carries `iv_gap` as a **level**; `ln_Q_div` (:3480) accumulates
`(iv_gap − iv_gap(−1))`, so `Δln_Q_div` contributes `iv_gap(t) − iv_gap(t−1)` — the identical
object. The cancellation in `ΔD` is term-for-term, not approximate. The prompt's
"level-vs-change asymmetry" candidate is dead. F2 correct.

### A3. M4's Level-B regrouping is EXACT, including every sign — this is the spec's strongest part [stated]

I re-derived all six G-groups from `:2778`, `:3512` (`dln_Q_nm_dem`), `:3524` (`yhat_nm_dem`),
`:3569` (`dln_Q_nmk_dem`), `:3575` (`yhat_nmk_dem`) and `:2720` (`ln_Q_nmk = ln_QN_nmk +
yhat_nmk_dem/w_qn_nmk`). Every coefficient and every sign matches the spec, including:

- the potential-cancellation `w_qn_nm·Δln_QN_nm + Δyhat_nm_dem = dln_Q_nm_dem − kappa_mqc·Δqn_m_abs + w_qn_nm·Δeps_q` (and its nmk analogue, which needs the `/w_qn_nmk` scaling at :2720 to work — the spec got that right);
- G4's **positive** `+theta_dem·yhat_nm_dem(−1)` (the EC enters `dln_Q_nm_dem` with a minus and `ΔD` negates the demand aggregate — two sign flips);
- the non-obvious **G6** `w_ib·w_ib_m·(m_ib + n_ib − phi_mcapex_dom)·dln_ib_m`, which collects the mining strip from *both* demand aggregates and the C4 add-back from only one.

Since G3/V-legs use the *simulated* `Δln_Q_dw` etc., the M3/M4 reconstruction asserts are
sound as algebra even where the *interpretation* is wrong (see R7).

### A4. F4's arithmetic (not its evidence) is right [stated]

From `model_object.json`: expenditure partition `w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m − 1 = 0.0`
**exactly** in binary64; VA partition `−1.11e−16`. Using the **full-S** closure convention
(`check_weight_closure.py:457-462`, the one with the `(1−w_ib_m)` mining strip and the
`phi_mcapex_dom` add-back), `Σ w_e·m_e = w_qn_nm` and `Σ w_e·n_e = w_qn_nmk`, so the impact
wedge is `1 − 0.7679 = 0.2321 = w_qn_m + w_qn_dw + w_qn_ag` exactly.
*Footnote worth adding:* this holds under the convention that "uniform" also moves
`dln_ib_m`. Holding mining capex fixed gives `1 − 0.58614 − 0.18535 = 0.2285`. State the
convention or the number is ambiguous at 0.0036.

### A5. W2's proof survives, and there is extra evidence the spec missed [stated]

I checked all four premises independently:
- **P1/P4**: `grep` for all three names returns exactly three assignments — `:2423`, `:3385`, `:3396` — all in unconditional code, all of the form `X = X(-1) + (pi_X − pibar_au) + pi_ss_au`, and `pi_m = w_m_ne*pi_m_ne + w_m_e*pi_m_e` at `:3392`. No other equation assigns any of them.
- **P2**: `w_m_ne + w_m_e − 1.0 = 0.0` exactly (binary64).
- **P3**: all three in the same `LT_P` group (`:2061`), SS = 0 at `:4030`, `:4050`, `:4052`.

The proof also goes through in **detrended** space (which is what `oo_.dr` simulates): each
equation's `+pi_ss_au` is consumed by its own `LT_P` deflator, and the weighted sum of the
detrended recursions reproduces `pi_m − pibar_au` *because* `Σw = 1`. So `d ≡ 0` in both
spaces. **Extra evidence the spec did not cite:** `au_pac.mod:2328` (`pcost_nm_rel`) already
uses the `ne/e` composite while `:2434`/`:2441` (`p_IB_star_level`, `p_IH_star_level`) use
`p_M_level` — the model *already* treats them as interchangeable in live equations. Item C is
a non-issue. **Confirmed.**

### A6. M7's ruling (no theta_E=0 re-solve) is correct and is a good call [stated]

`:3480` is `:3472` with the `theta_E` term deleted, term for term. `ln_Q_div` *is* the
theta_E=0 arm, on the identical shock draw, at zero re-solve cost. Combined with F1 (which I
verified by exhaustive grep: `ln_Q_E`/`yhat_E`/`sd_gap`/`ln_Q_div`/`yhat_div` appear only in
their own equations, the `:198-201` declarations, the `LT_Y` group `:2048`, the SS block
`:4102-4106`, `stoch_simul` `:4674`, and comments; `theta_E` only at `:625`, `:1547`,
`:3472`), the ruling is airtight.

### A7. The single most important blast-radius question — and the spec is right [stated]

**`share_VA_sum_nom` has no readers.** `piQ` (`:2479-2482`) reads the five *individual*
`share_Q*_nom(-1)`, **not** the sum. I grepped every occurrence of `share_VA_sum_nom`: `:218`
(decl), `:2471` (comment), `:2798-2799` (own equation), `:4245` (SS), `:4674` (stoch_simul).
Folding inventories in therefore **cannot** touch `piQ`, `check_nl`'s payload, or any dynamic
equation. This is the load-bearing safety property of W3 and it holds.

### A8. The `share_VA_sum_nom` residual identity [stated]

With `Σ w_qn = 1`, the volume part of the five share legs is `100·(ln_Q − iv_gap) − 100·ln_Q =
−100·iv_gap` exactly (the `+100*yhat_nm_dem` fix at `:2791` is what makes this work). Adding
`+100·iv_gap` zeroes it, leaving the cross-basis price wedge alone — which is
`(w_qn_m−w_pq_m) = +0.0014` and `(w_qn_nm+w_qn_ag−w_pq_nm) = −0.0014`, equal and opposite.
W3's central claim is correct.

### A9. M2's piQ-omission rewrite is the right first-order object [stated]

Independently: `S_i(−1) − w_pq_i = share_i_nom(−1)/100 + (w_qn_i − w_pq_i)`, and
`π_i = pi_ss_au + dev`, so the first-order composition term is
`(pi_ss_au/100)·Σ_{5 sectors} share_i_nom(−1)`. Post-fold that is
`share_VA_sum_nom(−1) − share_iv_nom(−1)`. The spec's replacement text is correct.

### A10. Every MAIN-SESSION-ONLY OLD block is verbatim [stated]

I byte-checked all six against the current file: M1a `:217-218`, M1b `:2796-2799` (including
the 300-char trailing comment), M1c's `:4674` substring (unique — the declaration block has
the names on separate lines), M2 `:2470-2472`, M3 `:2803`, and the memo's M4a `:3468-3469` /
M4b `:3477-3478`. All match, tab indent included. **This part of the spec is clean.**

### A11. Guards, counts and mechanics I verified [stated]

- **F8 pin count**: `CURRENT_IRF_PINS.txt` is 110 lines; `grep -c -E "sd_gap|yhat_E|ln_Q_E|yhat_div|share_"` = **0**. Also 0 for `iv_gap|p_M_`. Correct.
- **F9 hash-safety**: `eq_rhs_text_block()` does `line.split("//",1)[0]` **before** scanning for `;` (`check_weight_closure.py:317-321`). The M3 comment contains a `;` ("identity (6); this leg") but only after `//`, so it is stripped — **hash-safe, confirmed**. The M2 comment is likewise safe.
- **Check E safe**: `CLAIM_RE` (`check_structural_claims.py:53-57`) matches only `feeds nothing (live)` / `feeds no dynamics|live` / `is reporting-only` / `is read by nothing` / `is never read`. "contributes NOTHING to …" does not match.
- **F6 reproduces**: I ran `sd_gap_data_benchmark.py` — `n=132`, std 0.5151, mean −0.0207, max 1.6205. The script locates columns by series ID and fails loudly, per its docstring. Good.
- **M5 validity**: no `corr` statements anywhere in the `.mod`, so `Sigma_e` is diagonal and per-shock variance summation is exact.
- **Dims**: `model_object.json` counts are `endo 411 / orig_endo 363 / aux 48 / exo 93 / param 642`. 412/93/642 post-edit is right.
- **Line refs**: `check_identities.m:60` is the `(3)` fprintf and `:69` is the `chk = …` line; `check_nl.m:81-84` is the `idxs` struct, `:414` is `s_va`, `:429-430` are `Bvec`/`Cvec`. All accurate.
- **id(6) residual will not accumulate.** I checked this because it looked like a trap: `d(t)` is a *static* function of the state (`δ'Y(t−1) + δ_R'e(t)` where `δ` is the QZ row-error), not an accumulator, so it stays at ~1e-14·|Y| ≈ 1e-12 over H=6000. The `<1e-8` gate is safe.

---

## B. BLOCKING FINDINGS

### R1 — the `steady_state_model` edit is missing entirely; W3's `.mod` pass is incomplete

`steady_state_model;` (`:3858`) … `end;` (`:4282`) is a **full-assignment** block: every
overlay share is explicitly set (`:4240-4247`). W3 specifies M1a (declaration), M1b
(equation), M1c (stoch_simul) — and **no assignment for `share_iv_nom`**. Add it, noting the
block indents with **four spaces**, not the tab the spec's house-style note prescribes:

**M1d — steady_state_model** (au_pac.mod:4244-4245, four-space indent):

OLD:
```
    share_Qag_nom    = 0;
    share_VA_sum_nom = 0;
```
NEW:
```
    share_Qag_nom    = 0;
    share_iv_nom     = 0;
    share_VA_sum_nom = 0;
```

### R2 — "all other IRF fields bitwise identical" is wrong physics and will FAIL spuriously

W3 ripple 2 and W4 step 5 promise: *"no new lag/lead ⇒ no new predetermined state ⇒
irf_prepost's QZ-reorder noise mode is not triggered … ALL other fields BITWISE identical …
Any non-bitwise field outside those two families = FAIL"*, and calls this *"stricter than the
E1 episode"*.

Dynare 7.0, `matlab/stochastic_solver/dyn_first_order_solver.m:135-137`:

```matlab
if nstatic > 0
    [Q, ~] = qr(jacobia(:,index_s));
    aa = Q'*jacobia;
```
and `:277-278`: `fu = Q' * jacobia(:,innovations_idx);`

`share_iv_nom` is a **static** variable, so `nstatic` grows by one, `index_s =
npred+nboth+(1:nstatic)` gains a column, the new equation adds a row, `Q` is a *different*
orthogonal matrix, and `aa = Q'*jacobia` therefore changes in **every row** at ~1e-16
relative — before the QZ pencil is even formed. `ghx`/`ghu` for every variable move at
machine-eps. The E1 lesson generalises: it is a **jacobian/QR resize**, not specifically a
*state* resize, that destroys bitwise identity. `irf_prepost.m`'s own header
(`"unattainable FOR ANY edit that resizes the state vector"`) is the sentence the spec
leaned on and it is too narrow.

**Fix:** keep `irf_prepost.m`'s existing `NOISE_TOL = 1e-9` tier as the criterion for fields
outside the expected families; report the measured max; FAIL only above `NOISE_TOL`. Do not
harden the tool. Propagate the correction to `register_entry_draft.md` line 51-52
("irf_prepost bitwise outside the two expected families").

### R3 — `EXPECT_FAM` is hardcoded to the E1/E2 families and will hard-FAIL this pass

`irf_prepost.m:52`: `EXPECT_FAM = {'share_Qnm_nom_', 'share_VA_sum_nom_'};` and `:106-108`
FAILs if *any* named family shows **no** changed field. This pass changes only
`share_VA_sum_nom_*`; `share_Qnm_nom_*` is untouched. W3.2 tells the implementer to add
`IRF_PREPOST_EXPECT_NEW` but never to update `EXPECT_FAM`. Specify:
`EXPECT_FAM = {'share_VA_sum_nom_'}` for this pass (`share_Qnm_nom_*` then falls, correctly,
into the noise tier of R2).

### R4 — W1's M3/M4 filter initialisation contradicts the harness it copies; the asserts will fire

`check_identities.m:52-54` is `Y = zeros(n,H); for t=2:H, Y(:,t)=T*Y(:,t-1)+R*e; end;
Y = Y(:,burn+1:end);` — the burn-in is **discarded before** `gv` is defined. M3 says
`F_k(1)=0` and asserts `max_t |Σ_k F_k − sd_gap| < 1e-8`. On the truncated sample
`sd_gap(1) = sd_gap(t=1001) ≈ 2e-2 ≫ 1e-8`, and the residual decays only as `0.9^t`
(reaching 1e-8 at t ≈ 145). **The M3 and M4 asserts fire spuriously**, and their error text
tells the operator the *vintage* is wrong.

**Fix:** state explicitly that the `F_k` recursions run over the **full pre-truncation path**
from the zero initial state (i.e. keep `Yfull` alongside `Y`), with all statistics taken on
the post-burn slice only. Same fix protects M2's `t≥2` lag (which otherwise has no `t=0`).

### R5 — W4 step 11 runs the Check H full pass against a stale model object and will exit 2

`check_weight_closure.py:511-513` calls `mf.load_model(); mf.require_fresh(...)` — exit code
**2** on a stale object. The `.mod` changes at step 4; `export_model_object` runs at step
**12**. So step 11's second command (`python3 dynare/aux/check_weight_closure.py`) is
guaranteed to abort on staleness. (The `--print-eq-hashes` half is fine — `:496-509` returns
**before** the freshness gate; it is text-only.)

**Fix:** move the full Check H rerun to after step 12, or split step 11 into
11a (`--print-eq-hashes` + re-pin, pre-export) and 11b (full run, post-export).

### R6 — `--print-eq-hashes` cannot print a hash for an equation that is not already a dict key

`:505-509` iterates `for name in OVERLAY_EQ_HASHES`. `share_iv_nom` will simply not appear.
The correct procedure — which is exactly the "fix first, pin second" discipline the file
already implements via `PENDING_SENTINEL` (`:127`, `:403-409`) — is:

1. add `"share_iv_nom": PENDING_SENTINEL` to `OVERLAY_EQ_HASHES` (check (j) then FAILs loudly, by design);
2. run `--print-eq-hashes`;
3. paste the measured hashes for `share_iv_nom` **and** `share_VA_sum_nom`, updating the pin-time `mod_sha1` comment;
4. bump the docstring's `"SHA-256 over 16 nominal-P*Q overlay equations"` (`:41`) and check (j)'s label to **17**.

The spec's step 11 ("run `--print-eq-hashes` → update `OVERLAY_EQ_HASHES`") skips step 1 and
is not executable as written. *(I verified the block extractor handles the proposed
five-comment-line preamble correctly: comments strip to whitespace, no `;` leaks, and the
degeneracy test `name in block` passes.)*

### R7 — F4's "mining, dwellings and agriculture VA have no demand feed" is FALSE for dwellings

`au_pac.mod:2408`:
```
	yhat_dw_gap = rho_dw * yhat_dw_gap(-1) + psi_dw * ph_gap(-1) + beta_dw_c * yhat_nm_dem(-1) + eps_q_dw;
```
with the `:2407` comment *"+beta_dw_c = consumption->dwellings demand link"*. Compiled values
(`model_object.json`): `beta_dw_c = 0.053`, `rho_dw = 0.945` ⇒ **long-run multiplier
0.053/(1−0.945) = 0.9636**, i.e. the dwellings sector gap tracks the market gap essentially
one-for-one at long horizons. Scaled by `w_qn_dw = 0.0928`, dwellings VA absorbs ≈ **0.052**
of the 0.2321 impact wedge — about 22% of it. Two related errors in the same sentence:
`psi_qm = 0` **(compiled)**, so `:2402`'s commodity leg is *dead* and the mining gap reads
`yhat_us(-1)` only, not "pcom/yhat_us"; and the cited line numbers are the *identity* lines
(`:2740` is `ln_Q_ag = ln_QN_ag + yhat_ag_gap`, `:2770` is the dwellings identity), not the
gap equations (`:2738`, `:2408`).

Consequences the spec must absorb:
- **0.2321 is an IMPACT coefficient, not the structural wedge.** The cumulative/sustained wedge is materially smaller and the spec's headline over-states the "uncovered" share.
- **G3 is mislabelled** "supply-driven sector VA": its dwellings leg carries a lagged, near-unit-elastic demand pass-through. M4's report must split `−w_qn_dw·Δln_Q_dw` into its `beta_dw_c`-driven and `eps_q_dw`-driven parts, or at minimum state the feed, before any β share is read as "intrinsic by design".
- **Open question 1's remedy menu is wrong for dwellings** — "give mining/dwellings/ag VA a demand feed" is already done for dwellings; the live question there is the *speed* (`rho_dw = 0.945` is very slow), not the existence.
- Only **agriculture** is unambiguously acyclical (`:2738`, pure AR(0.6766) + `eps_ag`).

### R8 — M6's I(1) detector is a null test as specified

*"split the post-burn sample into 5 equal blocks and print std(D) … growing block-std of D
flags the free wedge as I(1)."* MATLAB's `std` **demeans each block**. For a driftless I(1)
`D_t`, write block *j* as `D_{t0} + W_{t−t0}`; the block mean removes `D_{t0}` exactly, so the
demeaned within-block variance depends only on the within-block increments and is
**distribution-identical across j**. The diagnostic cannot detect what it is specified to
detect.

**Fix (pick one, all cheap):** (a) un-demeaned RMS per block (deviations are zero-mean at the
SS by construction); (b) full-sample std ÷ mean within-block std — ≈1 for I(0), growing with
block count for I(1); (c) the variance ratio `Var(D_t − D_{t−k}) / (k·Var(ΔD))` for
k ∈ {1,4,8,20}.

Related, and worth putting in the spec rather than leaving to the run: **D is almost certainly
I(1) a priori.** `ln_Q_div` (`:3480`) is a free accumulator with no anchor of any kind, and by
F4 a sustained uniform demand impulse moves it 1 against `ln_Q`'s ≈0.77 — so the cumulative
`ΔD` response to at least one shock is non-zero. Open question 2 is largely settled before the
run; M6 should confirm, not discover.

### R9 — the "4.0× the ABS benchmark" headline is confounded by the model's overall over-volatility

F6 compares a **level** std (2.0692) with a **level** std (0.5151) across two objects with
very different cycle scales. Over the identical 1993Q2–2026Q1 sample and the same repo raw
files, an HP(1600) cycle of `100·log GDP` has std **1.0117**, against the model's
`std(yhat_au) = 2.4668` — the model's business cycle is ~2.4× the data's to begin with.
Scale-free:

| | discrepancy std | cycle std | ratio |
|---|---|---|---|
| model (E14) | 2.0692 | 2.4668 (`yhat_au`) | **0.839** |
| ABS 5206, 1993Q2–2026Q1 | 0.5151 | 1.0117 (HP1600 log GDP) | **0.509** |

⇒ **1.65×**, not 4.02×. *(Computed by me this session from `data/abs_rba/abs_5206_vol.xlsx`
and `abs_5206_industry_gva.xlsx`; HP λ=1600 dense solve, n=132. [stated] for the numbers,
[inferred] for the reading: the HP trend is not the model's structural `ln_QN`, so 1.65× is
indicative, not a pin.)*

This is a two-line addition to `sd_gap_data_benchmark.py` and it materially changes open
question 1's adjudication — a 1.65× overstatement is a very different case for "raise
theta_E" than a 4.0× one. The register draft (`:11`, `:25`), the memo (§6), and the M4a
comment draft ("several times the ABS E-vs-P counterpart") all currently carry the
unconditioned 4.0×.

### R10 — the register draft mis-states what Check H guards

`register_entry_draft.md:76-77`: *"The item contributes NOTHING to the `share_E_sum_nom` price
wedge (that wedge is the w_pq-vs-w_qn cross-basis legs, already bounded by Check H check
(i))."* False on both halves. Check (i)'s `CHECK_I_WEDGE_BOUND` covers only the **four VA-side**
`w_qn`-vs-`w_pq` legs (`check_weight_closure.py:374-390`). `share_E_sum_nom`'s price residual
is `w_c·p_C + w_ib·p_IB + w_ih·p_IH + (w_gc+w_gi)·p_Qg + w_x·p_X − w_m·p_M − pQ_level` (the
`pQ_level` terms cancel because the expenditure weights sum to 1) — an **expenditure-deflator
vs VA-deflator** wedge that nothing in Check H bounds. Keep the first clause (which is what
W2 actually proves) and delete the parenthetical.

### R11 — W4 omits `irf_uncertainty_bands` from the battery

Register §3 item **6** (`research/open project issues.md:1699-1701`) is
`matlab -sd dynare -batch "irf_uncertainty_bands"` — the C18 fan, unqualified. W4's eleven
steps do not include it. *(By contrast W4's skip of `derive_nominal_pins`/`derive_supply_pins`
**is** register-sanctioned — §3 item 5 says "Optionally follow with" — so that judgement call
is fine and I withdraw the objection I started to write.)*

---

## C. NON-BLOCKING — accept, note, or fix in passing

1. **"Check G-safe" is true for the wrong reason.** `check_prose_staleness.py:161`:
   `is_prose(path) = path.endswith(".md") and path.startswith(PROSE_DIRS)`. `.mod` comments
   are **out of scope entirely**, so the numeric-value argument is moot. The files that *are*
   in scope are `SD_GAP_MEMO.md` and `register_entry_draft.md`.
2. **W2's justification for id(6) is partly already satisfied.** Premise P2
   (`w_m_ne + w_m_e = 1`) is already a Check H pre-commit guard —
   `check_weight_closure.py:367-372`, sub-check (i).4, tol 1e-9. id(6) is still worth adding
   because it guards P1/P4 (recursion *form*, no new assignment, no `@#if` branch), which a
   parameter check cannot see — but say that, rather than the weights-sum argument.
3. **M5 implementation note:** propagate the row vector `v' ← v'T` (4096·n² ≈ 7e8 flops), never
   form `T^k` (4096·n³ ≈ 3e11). The spec's `e'·T^k·R` notation invites the wrong reading.
4. **W2's "fold into the line-69 PASS gate"** — inserting the id(6) block after `:60` shifts
   that line. Reference it as "the `chk = max(abs(…))` line", not by number.
5. **Step 3 destroys the E1–E4 `irf_prepost_baseline.mat`.** Harmless (diagnostic), but say so.
6. **Free fix while M4a is open:** `:3469` says *"Uses the FULL govt weight w_g"* but `:3472`
   uses `w_gc + w_gi`. Equal in value (Check H (g) asserts `w_g == w_gc+w_gi`) but the wording
   is stale.
7. **W3's SS-share argument is an assumption, honestly.** "iv carries a ZERO steady-state
   nominal share" is true of *the model's normalisation* (the flow level is absorbed into
   potential; `iv_gap` is a pure deviation), not of the economy (AU changes-in-inventories/GDP
   averages a few tenths of a percent). The conclusion is unaffected — a 0.004 SS share times a
   price deviation is invisible next to `100·iv_gap` — but phrase it as the model's
   normalisation, not as an economic fact.
8. **`s_iv` must be defined locally** in `payload_decomp` (`s_iv = Ynl1(idx.siv,:)`); the
   ripple text specifies the `idx` entry and the substitution but not the extraction line.
9. **M2's rewrite loses information.** The current comment tells the reader the omission's
   *magnitude* reduces to the inventories slice; the replacement only tells them how it is
   *written*. Consider keeping one clause on magnitude.

---

## D. Summary of the specific questions the prompt posed

| question | answer |
|---|---|
| Does the change interact with `Σ w_j·m_j = w_qn_nm`? | **No.** The closure is parameter-level; `share_iv_nom` adds no parameter and touches no leg. Check H (a)/(b) unaffected. Verified. |
| Does it trip Check H (j)? Does the spec say so, fix-first-pin-second? | **Yes it trips** (`share_VA_sum_nom`'s hash moves). The spec says so and the *order* is right, but the procedure is not executable — see **R6** — and the rerun is mis-ordered against freshness — see **R5**. |
| Does check (i) change? | **No.** All five sub-checks are parameter-level. Verified by reading `check_i()` end to end. |
| Does a new variable resize the state vector? Did the spec anticipate the QZ consequence? | **No new state (it is static) — but the spec drew the wrong conclusion.** `nstatic` grows, and Dynare's `qr(jacobia(:,index_s))` → `aa = Q'*jacobia` perturbs every row. **R2/R3.** |
| Does anything touch piQ's recentred correction or its disclosed omission (B)? | **The equation: no** — `piQ` reads the individual shares, not the sum (**A7**). **The omission's composition: yes**, deliberately, and the spec reasons about it correctly (**A9**), with the `check_nl` (B)/(C) netting a provable no-op since `share_VA_sum_nom_new − share_iv_nom ≡ share_VA_sum_nom_old`. |
| Is W4's battery/pins ruling right? | **Pins: yes** — F8 verified, 0/110 lines match. **Battery: no** — `irf_uncertainty_bands` missing (**R11**); the `derive_*` skip is sanctioned. |
| Do the claimed `grep -c` counts hold? | **Yes.** 110 lines, 0 matches for `sd_gap\|yhat_E\|ln_Q_E\|yhat_div\|share_`, and 0 for `iv_gap\|p_M_`. |
