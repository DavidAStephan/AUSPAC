<!-- model-sha1: 97c796fbd5f2c71402505eb9e8b2c064931eac97 | repo-head: 3c28165 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- Reviewer note: working-tree HEAD at review time is 98e6558d; model_facts --check FRESH. -->

# Adversarial review — SD_GAP_SPEC.md, lens: decomposition-economics

**Verdict: REVISE.** I re-derived every algebraic claim in the spec from `au_pac.mod` and the
compiled object rather than reading the spec's derivations, and the mathematical core came
through intact — F1, F2, the F3 recursion, the whole W2 import-deflator proof, the complete
M4 Level-B regrouping (all six G-groups, coefficient by coefficient), and W3's
`share_iv_nom = 100*iv_gap`. That is a genuinely strong spec and §"What survived" below is
long so nobody re-derives it.

It fails on five things that are not algebra: two asserts/acceptance criteria that will fire
spuriously and send the main session hunting a bug that does not exist; a benchmark that is
not like-for-like in a way that moves the headline number by a factor of two; an adjudication
rule that cannot adjudicate what it claims to; and a headline mechanism (`×2.294`) that is a
special case being quoted as the general one. Separately, the single most relevant comparator
evidence is sitting in this repo unused, and it changes the remedy menu.

---

## 0. What I did

Worked the algebra from `dynare/au_pac.mod` at the current tree; pulled all 30 relevant
parameter values through `dynare/aux/model_facts.py`; re-ran `sd_gap_data_benchmark.py` and
then interrogated the underlying ABS series myself; read `check_identities.m`,
`check_nl.m:405-440`, `irf_prepost.m:50-125`, `check_weight_closure.py`, and Dynare 7's
`stochastic_solver/dyn_first_order_solver.m`; diffed every OLD block the spec asks the main
session to replace against the file. No MATLAB, no dynare, no commits, no `.mod` edits.

---

## 1. BLOCKING

### B1 — The M3/M4 reconstruction asserts will fire spuriously, with a misleading diagnosis attached

`gates/check_identities.m:56-58` (which M0 says to copy verbatim) is:

```matlab
rng(12345); H = 6000; burn = 1000;
Y = zeros(n,H); for t=2:H, Y(:,t) = T*Y(:,t-1) + R*(stdv.*randn(ne,1)); end
Y = Y(:,burn+1:end);
```

`H` is the **total**, not the retained length; `Y(:,1)=0` exactly (no shock is drawn at
t=1); the retained sample is columns 1001:6000 and its first column is **not** zero. The spec
then specifies `F_k(t) = (1−theta_E)·F_k(t−1) + leg_k(t)` with `F_k(1)=0` and asserts
`max_t |Σ_k F_k − sd_gap| < 1e-8`.

If the implementer runs the leg filters on the retained `Y` — which is the natural reading of
"copy the harness verbatim" — then at the first usable index the residual is
`|sd_gap(1) − ΔD(1)| = O(1..7)`, decaying as `0.9^t`. It reaches 1e-8 only after
`ln(5e-9)/ln(0.9) ≈ 181` quarters. `max_t` includes those quarters, so **the assert fires**,
and the spec's own text tells the reader what that means: *"if it fires, the SPEC's derivation
or the transcription is wrong"*. It would not be. That is the worst failure mode available —
a false alarm with a confident wrong diagnosis bolted to it, on a run that costs a MATLAB
compile.

Fix (one sentence in M0/M3/M4): **run the leg recursions across the FULL simulated path
including the burn-in**, where `Y(:,1)=0` matches `F_k(1)=0` exactly, then evaluate the
assert over the retained window only. Same for M2: `sd(t−1)` at retained `t=1` refers to a
discarded column, so M2 must start at retained `t=2` or run on the full path.

### B2 — "ALL other fields bitwise identical" is unattainable for this edit; the stated premise is false

W3 argues: *"no new lag/lead ⇒ no new predetermined state ⇒ nspred unchanged ⇒ irf_prepost's
QZ-reorder noise mode is not triggered"*, and W4 step 5 makes it an acceptance criterion:
*"ALL other fields bitwise identical (no state resize — stricter than the E1 episode). Any
non-bitwise field outside those two families = FAIL."*

Dynare 7, `matlab/stochastic_solver/dyn_first_order_solver.m` [stated]:

```
 96:    index_s  = npred+nboth+(1:nstatic);     % Index of all static
135: if nstatic > 0
136:     [Q, ~] = qr(jacobia(:,index_s));
137:     aa = Q'*jacobia;
...
278:         fu = Q' * jacobia(:,innovations_idx);
```

`share_iv_nom` is a new **static** variable, so `nstatic` increments, `index_s` gains a
column, the Householder QR returns a **different orthogonal `Q`**, and `aa = Q'*jacobia`
changes in *every* entry at round-off — as does `fu` at :278. Both `ghx` and `ghu` are
therefore perturbed at ~machine-eps for **every** variable, not just the edited families. On
top of that, inserting the declaration at position 218 shifts every subsequent endogenous
index, changing `dr.order_var` and the QZ input ordering. Bitwise identity is not on offer.

The consequence is not cosmetic: `irf_prepost.m` will print
`OVERALL: PASS (order-1 inert to numerical precision: noise tier engaged)` while the spec's
acceptance criterion says that constitutes a FAIL, and the protocol's step 5 is a hard gate.

Fix: state the acceptance as **PASS at the NOISE_TOL=1e-9 tier**, and note that
`irf_prepost.m:98`'s hardcoded noise-tier explanation ("from the E1 state resize
(`share_Qag_nom(-1)` new predetermined state)") is stale for this edit and should name the
static-block QR instead.

### B3 — The 4.0× data benchmark is not like-for-like, and the mismatch is large enough to move the headline

I re-ran `sd_gap_data_benchmark.py` (reproduces exactly: std 0.5151, mean −0.0207, max
1.6205) and then characterised the series from the same two workbooks [stated, computed
2026-08-03]:

| property of `100·(SD(E)−SD(P))/GDP`, 1993Q2–2026Q1, n=132 | value |
|---|---|
| ACF(1), ACF(2), ACF(3), ACF(4) | **−0.009**, −0.137, −0.187, −0.191 |
| linear trend slope | −0.00024 /q (std of detrended = 0.515, i.e. no trend) |
| std, 1993–2004 / 2004–2015 / 2015–2026 | 0.5395 / 0.6464 / **0.2941** |
| std of first difference | 0.7335 |
| std SD(E)/GDP, SD(P)/GDP, corr | 0.3168, 0.2859, −0.459 |

Three problems, in descending order of importance.

1. **Persistence mismatch.** The ABS discrepancy is *white* (ACF(1) = −0.009). The model's
   `sd_gap` is an AR(0.90) filter by construction (F3). Comparing their unconditional
   standard deviations compares a filtered object to an unfiltered one; the 4.02× is
   substantially a statement about `theta_E`, not about the aggregation wedge. The
   like-for-like comparison is **std(ΔD) versus 0.515** (the data series being white, its
   own std *is* its innovation std). M6 already measures std(ΔD); the spec just needs to
   put it against the benchmark instead of only against 2.294.
2. **Sub-period instability.** The ratio is not 4.0 — it is 3.2× to 7.0× depending on the
   window, and the *most recent* third of the sample (nearest the chain-volume reference
   year, hence least contaminated by chain non-additivity) gives the **largest** ratio,
   7.0×. Quote a range with the mechanism, not a point estimate.
3. **Balancing.** ABS's published discrepancy is what survives supply-use balancing; the
   model's is unbalanced. The published 0.515 is a lower bound on the unreconciled E-vs-P
   distance, and the true pre-balancing counterpart is not published ⇒ `[assumed-absent]`.
   The spec's caveat mentions "measurement vs specification" but not balancing.

Also, F6's sign is backwards: ABS convention is `SD(x) = GDP − GDP(x)` (the balancing item
added to the components), so `SD(E) − SD(P) = GDP(P) − GDP(E)`, not `GDP(E) − GDP(P)`.
Irrelevant to std; relevant to any use of the mean or a correlation.

### B4 — The spec's own adjudication rule cannot adjudicate

Open question 1: *"W1's G-group shares are exactly the evidence that adjudicates which
[remedy]"*. They are not, and this is checkable before any run.

The G-group **coefficients** are analytic and I computed all of them below without a
simulation. The G-group **variance shares** `β_k = cov(sd,F_k)/var(sd)` are a covariance
attribution over legs that are all driven by the same shocks and are therefore heavily
correlated; they are signed, can exceed 1, and sum to 1 by construction. Critically, the
"intrinsic-by-design" hypothesis and the "weight-basis mis-specification" hypothesis predict
the *same* β's, because they are claims about the *same* coefficient (`1−m_e−n_e`) — one
says it is right, the other says it is wrong. No variance decomposition separates them.

The diagnostic that *does* answer the remedy question is one line away and free, given the
spec's own exact additive reconstruction: report **`std(sd_gap − F_k)`** for each leg and
each G-group — "what would the discrepancy be if leg k contributed nothing". Unlike β_k this
is interpretable, handles the correlation correctly, and is exactly the quantity the remedy
menu needs ("would a demand feed to the supply sectors actually shrink this, and by how
much?"). Add it to M3/M4's REPORT set.

### B5 — The headline's `×2.294` is a special case quoted as the mechanism

F3 and the designer's headline present `1/sqrt(1−0.9²) ≈ 2.294` as the amplification, and
infer *"a ~0.90 pp/q growth wedge suffices"*. That factor holds **only if ΔD is white noise**.
The AR(1−theta_E) filter's gain is frequency-dependent:

    |1 − 0.9·e^{−iω}|^{-1} ∈ [1/1.9, 1/0.1] = [0.526, 10]

with the **DC gain 1/theta_E = 10** at ω=0. Two reasons to think the white-noise case is the
wrong one here: (i) the implied std(ΔD)=0.902 %/q is a quarterly growth wedge *between two
GDP measures* larger than the volatility of Australian quarterly GDP growth itself — not
impossible, but it is exactly the kind of number that should be measured before being
asserted; (ii) ΔD is a weighted sum of persistent growth-rate deviations, so positive
autocorrelation is the prior, which pushes the gain above 2.294.

This matters because the headline's whole claim is "the size is *mechanically explained*".
The honest pre-run statement is: amplification lies in [0.53, 10]; the white-noise reference
is 2.294; M6's ACF(1..4) of ΔD picks the point in that range. Fix F3, the memo §1 headline,
and the register draft's "×~2.3" — that number is going into the permanent record.

---

## 2. MODERATE

| # | item |
|---|---|
| **M1** | The `.mod` edit set omits `share_iv_nom = 0;` in `steady_state_model` beside the other eight `share_*_nom` entries (`au_pac.mod:4240-4245`). Not fatal — I verified 72 of the 411 endogenous variables (24 real + 48 aux) are already unassigned there, so Dynare tolerates it and the zero default is the correct value — but it silently breaks that block's own stated convention ("Nominal P*Q overlay reporting share-deviations: zero at SS"). Add the line. |
| **M2** | M4 prints `Σ_G1 coeffs` and `w_qn_m+w_qn_dw+w_qn_ag` side by side. They differ: `G1+G2 = 0.2285113458` vs `0.2321`. The 0.0035887 gap is **exactly** the G6 mining-capex term `w_ib·w_ib_m·(m_ib+n_ib−phi_mcapex_dom)` (I verified to 1e-13), because F4's "uniform impulse" moves `dln_ib_m` with everything else while G1 holds it at zero. Unlabelled, this will read as a closure failure. Say it in the report line. |
| **M3** | New identity (6) is folded straight into `check_identities`' hard PASS gate on its first-ever run. Risk is low (id1/id2 already involve LT_Y accumulators at the same 1e-8 over the same 5000-period sim and pass), but arming a standing battery gate on an unmeasured quantity inverts the project's own "a gate report is not proof the gate ran" discipline. Print it on run 1, fold it into `chk` on run 2. |
| **M4** | M2's `< 1e-10` is tighter than the gate's own `< 1e-8` for the same class of object (decision-rule identity residuals on trending accumulators over 5000 periods). Use 1e-8 or justify the tightening. |
| **M5** | Check H re-pin: the docstring says "SHA-256 over **16** nominal-P×Q overlay equations" — it becomes 17. The re-pin instruction (W3 ripple 3) mentions only `OVERLAY_EQ_HASHES`. |
| **M6** | `yhat_div` and `ln_Q_div` are **not** in the `stoch_simul` var list (:4674) — harmless for the decision-rule diagnostic, but it means the free-wedge arm has no `oo_.irfs` entry, so M5's per-shock peak table for `yhat_div−yhat_au` must be built from T,R (it is — just flagging that the spec's "peaks table" wording could be read as reading `oo_.irfs`). |

---

## 3. SUBSTANTIVE OMISSIONS — the part that changes the diagnosis

### X1 — The best comparator evidence is in this repo and the spec does not use it

The prompt asks how the reference models reconcile expenditure and production GDP. The
repo's own code-verified PEER-B note answers it [stated,
`memory/reference_peerb_model.md:19`, derived from released EViews code]:

> GDP = weighted **average** of measures (nominal ⅓E+⅓P+⅓I; real ⅔E+⅓P), **discrepancies
> frozen, non-binding check identities**

and [`:13`] PEER-B's non-commodities output is a **pure demand identity**
(`gva_nc = in_vnc·d_nc`) while mining/ag **exports are supply residuals**
(`xgs = y − absorption`).

That is decisive for two of the spec's claims:

- **No comparator lets a free E-vs-P wedge float.** PEER-B closes it by *averaging the
  measures* and freezing the discrepancies. AUSPAC's design — one measure live, the other
  report-only with a slow EC — is a distinct choice, and calling the resulting wedge
  "intrinsic" to bottom-up VA construction is not supported by the family. It is intrinsic
  to AUSPAC's *choice not to close it*. That is a different, weaker, and more accurate claim,
  and it belongs in the M4b comment rewrite.
- **The remedy menu is missing its most credible option.** Open question 1 lists three
  remedies (raise theta_E / demand-feed the supply sectors / accept). The fourth — define
  the headline as a weighted average of E and P, PEER-B-style — is the one the closest
  Australian comparator actually uses, mirrors what the ABS itself does, and mechanically
  bounds the wedge without touching the supply-sector design or any closed ruling. It should
  at least be named. (I am not recommending it; I am saying the spec's menu is incomplete in
  a way that biases toward "accept and re-document".)

FR-BDF / ECB-MC / ECB-BASE / PEER-A: the repo's reference notes say nothing about E-vs-P
reconciliation ⇒ `[assumed-absent]`, and the spec should say so rather than leaving the
comparison unmade.

### X2 — F4 and F5 point in different directions, and the headline picks the wrong one

The headline says the wedge's *"structural core"* is that a uniform demand impulse reaches
`ln_Q_E` one-for-one but `ln_Q` at only 0.7679. That is a **demand-side thought experiment**.
The spec's own F5 says the two largest per-shock wedge drivers are `eps_q` (−0.3313, larger
in absolute value than `yhat_au`'s own +0.2733 peak) and `eps_pcom` (−0.1849) — both
**supply** shocks with no expenditure counterpart. Those are different mechanisms and the
spec never reconciles them.

The structural reading I would put up against F4, and which the spec's leg census supports:

- `eps_q` enters `yhat_nm_dem` at `+w_qn_nm·eps_q` (:3524) and `eps_nmk` at `+w_qn_nmk·eps_nmk`
  (:3575) with **no expenditure counterpart at all** — market/non-market VA appears from
  nowhere. That is G5, a pure *definitional* wedge, not a basis difference. It is the one leg
  in the whole census that is a candidate mis-specification rather than a design consequence.
- Mining VA (`ln_Q_m`) is supply-determined and exports (`dln_x`) are behavioural; there is
  **no absorption/export residual identity** tying them, which is precisely the device PEER-B
  uses (`xgs = y − absorption`). So a commodity supply shock raises `ln_Q` by
  `w_qn_m·Δln_Q_m` and raises `ln_Q_E` by `w_x·Δd̃ln_x` with nothing forcing the two to
  match. This is invisible to F4's uniform-demand framing.

Concretely: the memo's §1 "one-paragraph diagnosis" and the register draft's "structural
pass-through wedge is …" sentence are pre-committed to F4. They should be written after
G3/G5's measured shares, not before.

### X3 — The sharper, already-measured indictment the spec buries in a table

From the spec's own memo §2 pins: **std(yhat_E) = 3.9684 vs std(yhat_au) = 2.4668 — the
expenditure gap is 61% more volatile than the production gap.** (I verified internal
consistency: with corr = 0.8965, `sqrt(3.9684² + 2.4668² − 2·0.8965·3.9684·2.4668) = 2.070`,
matching std(sd_gap)=2.0692 to 4 d.p.)

In the accounts, GDP(E) and GDP(P) have essentially the same cyclical volatility — their
difference has std 0.515 against a GDP gap of order 1.5–2%. A model whose two GDP measures
differ in volatility by 61% is a more legible and less contestable finding than "sd_gap is
0.84× the output gap", it needs no benchmark ratio to interpret, and it is **already
measured**. Put it in the headline.

### X4 — A missing leg the 12-leg census structurally cannot see

`au_pac.mod` contains **no taxes-less-subsidies-on-products bridge** anywhere (verified by
grep: zero hits for basic price / purchasers / taxes less subsidies). `ln_Q` is a
basic-prices **GVA** index (`w_qn_*` are GVA shares, :1652-1754); `ln_Q_E` is a
purchasers'-prices **final-expenditure** index. In the national accounts the E-vs-P bridge
*is* that wedge (~10% of GDP). AUSPAC normalises it away — both weight sets sum to 1, and the
2026-08-02 `s_m`/`s_n` closure rescale absorbs whatever residual the io_bridge left — so it
is arguably handled, but it is handled by *imposition*, not by construction, and any
differential movement between the tax wedge and GVA is unmodelled. It also means the F6 data
comparator includes a bridge the model has no counterpart for. `[inferred]` on the magnitude;
`[stated]` on the absence. One line in the spec's structural-asymmetry list, and one line in
F6's caveat.

### X5 — What theta_E = 0.10 actually does, stated correctly

The spec asks and half-answers this. For the record, derived:

- The EC **is** binding: `sd_gap` is stationary *because of it*. A one-off permanent level
  shift `δ` in D produces `sd_gap(t) = δ·0.9^t` → 0, i.e. the EC fully absorbs permanent
  wedges, transiently, at a 6.578-quarter half-life.
- But a *sustained growth* wedge (ΔD with mean μ) settles at `sd_gap → μ/theta_E = 10μ`. The
  DC gain of 10 is the number that characterises theta_E=0.10, not the half-life.
- Combined with B3's finding that the ABS discrepancy has **zero** persistence (ACF(1) =
  −0.009): the data say the E-vs-P discrepancy has no memory at all, while AUSPAC's has a
  6.6-quarter half-life. That makes `theta_E` a **first-order suspect**, not the "mechanical
  shrink that papers over the F4 wedge" the spec's open question 1 frames it as. `theta_E → 1`
  gives `sd_gap = ΔD` exactly — no memory — which is the data's own autocorrelation
  structure. `[inferred]`, conditional on M6's std(ΔD); if std(ΔD) lands near 0.5–0.9, then
  essentially *all* of the 4× excess is theta_E's persistence and *none* of it is the
  aggregation wedge, and the spec's entire verdict shape flips.

That is the single most consequential thing the run can discover, and the spec does not
pre-register it as a possible outcome.

---

## 4. What survived my attack — do not re-derive

Every item here I worked independently from the current `au_pac.mod` / compiled object, not
from the spec's derivation. All `[stated]` unless marked.

**F1 — the GDP-E block is report-only.** Full-file grep for
`ln_Q_E|sd_gap|yhat_E|ln_Q_div|yhat_div|theta_E`: the five variables appear only at :132
(a comment), the declarations :198–201, the LT_Y group :2048, their own equations
:3470–3486, the SS block :4102–4106, the `stoch_simul` list :4674, and comments.
`theta_E` only at :625 (decl), :1544–1547 (assignment + comment), :3472. **Confirmed.**
Hence **M7's ruling that a theta_E=0 re-solve is uninformative is correct** — `ln_Q_div` *is*
the theta_E=0 arm carried inside the production solve, on the identical shock draw. (Extra
support the spec could use: theta_E=0 would turn `ln_Q_E` into a unit-root accumulator,
adding a root to the spectrum for no diagnostic gain.)

**F2 — inventories cancel.** `ln_Q` carries the `iv_gap` level (:2778); both accumulators
carry `(iv_gap − iv_gap(−1))` (:3472/:3480). In `ΔD = Δln_Q_div − Δln_Q` the Δiv terms cancel
term-for-term. The prompt's "level-vs-change asymmetry" candidate is a **non-driver**.
**Confirmed.**

**F3 — the recursion.** Derived independently. With `A ≡ ln_Q_E − ln_Q_div`, subtracting
:3480 from :3472 gives `A(t) = A(t−1) − theta_E·(ln_Q_E(t−1) − ln_Q(t−1)) = A(t−1) −
theta_E·sd_gap(t−1)`. Since `sd_gap = A + D` with `D ≡ ln_Q_div − ln_Q`:
`sd_gap(t) = A(t−1) − theta_E·sd(t−1) + D(t) = (1−theta_E)·sd(t−1) + ΔD(t)`. **Exact.**
(The `+g_y` in :3472 and :3480 is common and cancels; both are deviation paths.)

**M3's Level-A leg set is exhaustive.** Checked against :2778 (5 sector legs + iv) and :3480
(7 expenditure legs + iv + drift). Twelve legs, nothing missing, nothing double-counted.

**M4's Level-B regrouping is correct in every coefficient.** I re-derived it from :3512,
:3524, :3569, :3575 and :2720. In particular:

- market bracket: `w_qn_nm·ln_QN_nm + yhat_nm_dem = ln_Q_nm_dem − kappa_mqc·qn_m_abs +
  w_qn_nm·eps_q` ✓ (`kappa_mqc = 0` compiled, so G4's kappa leg is dead but harmlessly kept);
- nmk bracket via :2720 `ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk` ⇒
  `w_qn_nmk·ln_Q_nmk = ln_Q_nmk_dem + w_qn_nmk·eps_nmk` ✓;
- G1's govt pair is right and non-obvious: market uses `m_g = 0.29544`, non-market uses
  `w_nm_g = 0.581727` (not an `n_g`), matching Check H's own leg list;
- **G6 is right, including the sign**: the market leg's C4 add-back rearranges to
  `w_ib·m_ib·d̃ln_ib + w_ib·w_ib_m·dln_ib_m·(phi_mcapex_dom − m_ib)`, and with the nmk leg's
  `−w_ib·n_ib·w_ib_m·dln_ib_m` the net is
  `+w_ib·w_ib_m·(m_ib + n_ib − phi_mcapex_dom)·dln_ib_m = 0.0035886542048` — which is
  **exactly** `0.2321 − 0.2285113458` to 1e-13 (see M2 above). Nice piece of algebra.

**Arithmetic I verified independently:**
`w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1.0` **exactly** in binary64;
`S = Σ w_j m_j = 0.5830000000000651` vs `w_qn_nm = 0.583` (6.5e-14);
`S_nmk = 0.1849000000002331` vs `w_qn_nmk = 0.1849` (2.3e-13);
`Σ_G1 coeffs = 0.4585113457949`; `G1+G2 = 0.2285113457949`;
`w_qn_m+w_qn_dw+w_qn_ag = 0.2321`; half-life `ln0.5/ln0.9 = 6.5788` q.

**W2 — the import-deflator identity. Fully verified; item C closes.** All four premises hold:
- `(0.95 + 0.05).hex() = 0x1.0000000000000p+0`, i.e. `== 1.0` exactly [stated];
- `p_M_level` assigned only at :2423, `p_M_e_level` only at :3385, `pi_m` only at :3392,
  `p_M_ne_level` only at :3396 (full-file grep) [stated];
- I ran the `@#if` census myself over :2350–2445 and :3160–3400: the only conditionals are
  REGIME/BEVERIDGE at :2357–2370 and PVMODE_iuip/COMFX at :3163–3188, **all closed before**
  every one of the four equations. None of the five symbols is inside any branch [stated];
- all three levels in the same LT_P group (:2061) with SS = 0 (:4030, :4050, :4052) [stated].

Then `d(t) = d(t−1) + [pi_m − (w_m_ne·pi_m_ne + w_m_e·pi_m_e)] − (1 − w_m_ne − w_m_e)·(pibar_au
− pi_ss_au) = d(t−1)`, with `d(SS) = 0` ⇒ `d ≡ 0`. Note the second bracket vanishes because
its *coefficient* is exactly zero, so the argument is robust to `pibar_au` being endogenous
and to any regime branch touching it. **The scouted hypothesis is confirmed; the parked
"two different import deflators" item is a non-issue and contributes exactly zero to the
`share_E_sum_nom` price wedge.** The decision not to re-point `share_m_nom` (zero benefit,
would trip Check H (j)) is right. The choice of `check_identities` as the guard's home rather
than `check_nl` is right (contract fit, and the path is already simulated).

**W3 — `share_iv_nom = 100*iv_gap` is the correct object.** The first-order nominal share
deviation of a flow with a **zero** steady-state nominal share is
`d(P_iv·IV)/(P_Q·Q) = (P_iv/P_Q)·dIV/Q + IV_ss·d(P_iv/P_Q)/Q = iv_gap + 0` — the price term
multiplies zero and is genuinely second-order. The `×100` fraction→pp bridge is visible per
the units doctrine. The fold-in claim is also right: since `Σ w_qn_i = 1` and the volume
parts of the five sector legs sum to `ln_Q − iv_gap`, the pre-fold residual is exactly
`−100·iv_gap` + price wedge, so adding `+100·iv_gap` leaves the cross-basis price wedge
alone. **Adopt it.**

**W3.1's check_nl no-op claim is exact**, not approximate: post-fold `s_va_new = s_va_old +
s_iv`, so `(s_va_new − s_iv) ≡ s_va_old` in `Bvec`/`Cvec` (`check_nl.m:429-431`). The
nonlinearity census stays 3 (`share_iv_nom` is linear).

**F8 verified**: `grep -cE 'sd_gap|yhat_E|ln_Q_E|yhat_div|share_' dynare/pins/CURRENT_IRF_PINS.txt`
= 0 over 110 lines. **F9 verified**: `eq_rhs_text_block()` (`check_weight_closure.py:306-331`)
strips `//` before scanning for `;`, so comment-only edits are hash-safe — **and** I checked
that the spec's proposed five-line comment block inside the `share_iv_nom` equation contains
no `;`, so the block extractor still terminates on the equation line. Good catch by whoever
wrote that extractor; good discipline by the spec to check it.

**M5's per-shock variance formula is valid**: there are no `corr` statements in the shocks
block, so `M_.Sigma_e` is diagonal and `Var_j = Σ_k (e'T^k R(:,j) σ_j)²` is the exact
per-shock unconditional variance.

**All four OLD blocks for the main session match the file verbatim** at the cited lines — I
diffed :2796–2799 (M1b, including the full :2799 trailing comment), :2470–2472 (M2), the
`share_Qag_nom share_VA_sum_nom share_x_nom` substring at :4674 (M1c, and it is unique), and
the :213–218 declaration region (M1a). `check_identities.m:60` and `:69` are exactly the
insertion and gate lines W2 names. No mis-targeting risk.

**F6's script reproduces exactly** (0.5151 / −0.0207 / 1.6205), locates columns by series ID
with a Series-Type assertion, and uses repo-local ABS files — ABS-for-Australian-data
doctrine respected. The *script* is fine; B3 is about how its output is being used.

---

## 5. Answering the prompt's adjudication questions directly

**Is the wedge economically defensible?** Not on the evidence available before the run, and
the spec's pre-registered shape is too generous. "Small" is **false** on any reading. "Bounded"
is **true, but only via theta_E** — and given ΔD is a combination of growth-rate deviations
from a system with 45 near-unit roots, `D` is almost certainly I(1) [inferred; M6's block test
decides]. "Intrinsic gross-vs-VA" is the one that needs the most surgery: it is intrinsic to
*this model's decision not to close the identity*, which is a weaker claim than the comment
makes, and the family precedent (PEER-B) is the other way.

**Will the diagnostic tell the hypotheses apart?** Partly. It will cleanly separate the
*definitional* wedge (G5: `eps_q`/`eps_nmk` VA appearing with no expenditure counterpart) from
the *basis* wedge (G1/G2) from the *supply-sector* wedge (G3) — that is real discriminating
power and it is the spec's best feature. It will **not** separate "intrinsic by design" from
"mis-specified" within G1, because those are the same coefficient (B4). Adding the shut-off
statistic `std(sd_gap − F_k)` fixes the remedy question; nothing fixes the design-vs-defect
question except an external criterion, and the only one available (F6) needs the repairs in B3.

**Is theta_E=0.10 binding or trailing?** Binding — it is what makes `sd_gap` stationary at
all, absorbing permanent D shifts with a 6.58-quarter half-life. But its DC gain is
`1/theta_E = 10`, so it amplifies any low-frequency growth wedge tenfold, and against an ABS
counterpart with **zero** measured persistence it is itself the leading suspect (X5).

---

## 6. Blocking list, one line each

1. **B1** — M3/M4: run the leg recursions across the full pre-burn path (`Y(:,1)=0` matches
   `F_k(1)=0`) and assert only on the retained window; as written the reconstruction assert
   fires for ~180 quarters and the spec misattributes it to a derivation error.
2. **B2** — W4 step 5: change the acceptance from "ALL other fields bitwise identical" to
   "PASS at NOISE_TOL=1e-9", because `dyn_first_order_solver.m:135-137` re-does the static
   QR when `nstatic` changes and perturbs every `ghx`/`ghu` entry at round-off.
3. **B3** — F6: replace the "4.0×" point estimate with the 3.2×–7.0× sub-period range, state
   that the ABS series is white (ACF(1)=−0.009) against the model's AR(0.90), add the
   like-for-like std(ΔD)-vs-0.515 comparison, note the post-balancing caveat, and fix the
   `SD(E)−SD(P)` sign.
4. **B4** — Open question 1 and M3/M4: drop the claim that G-group variance shares adjudicate
   intrinsic-vs-mis-specified, and add the shut-off statistic `std(sd_gap − F_k)` per leg and
   per group, which is what the remedy question actually needs.
5. **B5** — F3, memo §1, register draft: state the amplification as the frequency-dependent
   range [0.53, 10] with DC gain `1/theta_E = 10`, and stop asserting `×2.294` (and the
   implied 0.90 pp/q wedge) as the established mechanism before M6 measures ΔD's ACF.
6. **X1** — Cite `memory/reference_peerb_model.md` (GDP = weighted average of measures,
   discrepancies frozen; non-commodity VA a demand identity; commodity exports a supply
   residual), mark the other comparators `[assumed-absent]`, and add the PEER-B-style
   weighted-average closure as a fourth remedy option.
7. **X2** — Do not pre-commit the memo/register "structural core" sentence to F4's uniform-
   demand pass-through; F5's own peaks say the dominant drivers are supply shocks (`eps_q`,
   `eps_pcom`) with no expenditure counterpart, and G3/G5's measured shares must decide.
