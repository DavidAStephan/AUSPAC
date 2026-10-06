<!-- model-sha1: 97c796fbd5f2c71402505eb9e8b2c064931eac97 | repo-head: 3c28165 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- NOTE: the stamp's repo-head field records the head at model-object export time; the working
     tree HEAD at spec time is 98e6558d. model_facts --check reports FRESH (mod_sha1 matches the
     current au_pac.mod), so the object answers for the current tree. [stated] -->

# SD_GAP_SPEC v2 — sd_gap diagnosis + import-deflator identity + share_iv_nom (2026-08-03)

**Revision of `SD_GAP_SPEC.md` after three adversarial math reviews (REVIEW_identity-algebra.md,
REVIEW_decomposition-economics.md, REVIEW_closure-consequences.md — all REVISE). This file is
self-contained and SUPERSEDES v1 in full; v1 is retained as history only. Every blocking and
non-blocking review item is disposed of one row each in §"Review resolutions" at the end; where
reviewers disagreed, the adjudication is recorded there and at the point of design.**

**Role contract.** This spec is followed verbatim by implementers and attacked by reviewers.
Implementers may create/edit any `.m`/`.py` file named here. **No implementer touches
`dynare/au_pac.mod`** — every `.mod` change is a MAIN-SESSION-ONLY literal old→new block
(house style: `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/DESIGN_SPEC_v2.md` §"Main-session .mod
edits"; leading whitespace is a single TAB on every line **except M1d, whose block uses the
`steady_state_model` block's own four-space indent** — CC-R1). No MATLAB runs except serially
in the main session (W4 order). No commits.

**OLD-block verbatim re-verification (required by the revision brief).** Every
MAIN-SESSION-ONLY OLD block below (M1a, M1b, M1c, M1d, M3, M4a, M4b) was re-diffed
byte-for-byte — tabs/spaces included, via `sed -n | cat -et` — against the working-tree
`au_pac.mod` at HEAD 98e6558d on 2026-08-03 by the designer of this v2. The M1c substring
occurs exactly once (`grep -c` = 1). [stated]

---

## 0. Findings that shape the design

Parameter values below are from `python3 dynare/aux/model_facts.py` (compiled object, FRESH),
never prose. All three reviewers independently re-derived and CONFIRMED: F0, the F3 recursion,
F2's cancellation, the full M4 Level-B regrouping including G6, the W2 import-deflator proof
(plus a fifth premise, detrending-survival, that v1 omitted), F1's reference graph, M7's
ruling, F8, F9, and `share_iv_nom = 100*iv_gap` as the correct first-order object. Those are
settled; do not re-derive.

- **F0 [stated]** `sd_gap = yhat_E − yhat_au` (au_pac.mod:3486); `yhat_au = ln_Q − ln_QN` is a
  genuine equation (:2388, confirmed IA-S1), so `sd_gap ≡ ln_Q_E − ln_Q` identically, and both
  accumulators sit in the same LT_Y group (:2048) so the identity survives detrending.
  Measured (E14 post-rescale, `research/model_build/accounting_identities/weight_closure_2026-08-02/E14_measurement_pair.md`):
  std(sd_gap)=2.0692, std(yhat_au)=2.4668, ratio 0.839, max|sd_gap|=7.4744%,
  corr(yhat_au,yhat_E)=0.897. Harness: `gates/check_identities.m`, rng(12345), H=6000,
  burn=1000, REGIME=0.

- **F0b [stated, DE-X3] — the sharper already-measured headline:** std(yhat_E)=3.9684 vs
  std(yhat_au)=2.4668 — **the expenditure gap is 61% more volatile than the production gap**
  (internally consistent: √(3.9684²+2.4668²−2·0.8965·3.9684·2.4668)=2.070 ≈ std(sd_gap)). In
  the accounts the two GDP measures have essentially the same cyclical volatility. This needs
  no benchmark ratio to interpret and leads the memo headline.

- **F1 [stated]** The whole GDP-E block is **report-only by reference graph**: `ln_Q_E`,
  `yhat_E`, `sd_gap`, `ln_Q_div`, `yhat_div` appear ONLY in their own equations (:3470–3486),
  declarations (:198–201), the LT_Y group (:2048), the steady_state_model block (:4102–4106),
  the stoch_simul list (:4674), and comments (:132, :2817). `theta_E` appears at :625 (decl),
  :1547 (assignment, value 0.1 compiled), :3472 only. Verified independently by all three
  reviewers. Consequence: nothing outside these five variables can move when the block is
  perturbed.

- **F2 [stated; qualified per IA-N3]** Inventories contribute zero to sd_gap **as an
  accounting leg**: `ln_Q` carries the `iv_gap` LEVEL (:2778); `ln_Q_E`/`ln_Q_div` accumulate
  `(iv_gap − iv_gap(−1))` (:3472/:3480), and in ΔD the terms cancel term-for-term. The
  prompt's "level-vs-change asymmetry" candidate is a non-driver. Qualification: F5's
  measured `eps_iv → sd_gap −0.0263` is a **general-equilibrium** effect
  (iv_gap → yhat_au → behavioural expenditure legs), not an aggregation leg — the two
  statements are consistent.

- **F3 [derived; assert in W1; amplification claim revised per DE-B5/IA-N2]** Exact
  discrepancy dynamics: with `D ≡ ln_Q_div − ln_Q = yhat_div − yhat_au`,

      sd_gap(t) = (1 − theta_E)·sd_gap(t−1) + ΔD(t)

  (re-derived independently by all three reviewers). sd_gap is an AR(1−theta_E)=AR(0.90)
  filter of the per-quarter growth wedge ΔD. **The amplification is frequency-dependent**:
  gain `|1 − 0.9·e^{−iω}|^{−1} ∈ [0.526, 10]`, with **DC gain 1/theta_E = 10** at ω=0 and
  the white-noise reference `1/√(1−0.9²) = 2.294`. Which point in that band applies is an
  empirical property of ΔD's autocorrelation — **M6 measures it**; v1's "a ~0.90 pp/q wedge
  suffices" is withdrawn as an assertion (it would make the growth wedge between two GDP
  measures larger than the volatility of Australian GDP growth itself — exactly the kind of
  number to measure, not assume). EC half-life ln(0.5)/ln(0.9) ≈ 6.6 q.

- **F4 [derived from compiled weights + Check H; corrected per IA-B4/CC-R7/IA-N1]** The
  impact pass-through wedge: Σ w_e·m_e = w_qn_nm and Σ w_e·n_e = w_qn_nmk hold EXACTLY
  (weight closure, Check H). A uniform 1% impulse to all six expenditure components **and
  `dln_ib_m`** (premise — holding mining capex fixed the number is 0.2285, the 0.0036 gap
  being exactly G6's coefficient) moves `ln_Q_E` by 1% but `ln_Q` by w_qn_nm + w_qn_nmk =
  0.7679% on impact. The uncovered coefficient 0.2321 = w_qn_m + w_qn_dw + w_qn_ag is an
  **IMPACT coefficient, not the structural wedge**, because the three sectors are NOT
  uniformly demand-blind:
  - **mining** (:2402): `q_m_gap = rho_qm·q_m_gap(−1) + psi_qm·pcom_gap + psi_qm_wd·yhat_us(−1)
    + eps_q_m`, with **psi_qm = 0 compiled** — the pcom price leg is dead; the only outside
    feed is foreign activity `yhat_us(−1)`. No domestic demand feed. [stated]
  - **agriculture** (:2738): `yhat_ag_gap = rho_ag·yhat_ag_gap(−1) + eps_ag`, rho_ag = 0.6766
    — pure weather AR. No demand feed. [stated]
  - **dwellings** (:2408): `yhat_dw_gap = rho_dw·yhat_dw_gap(−1) + psi_dw·ph_gap(−1) +
    beta_dw_c·yhat_nm_dem(−1) + eps_q_dw` with compiled beta_dw_c = 0.053, rho_dw = 0.945,
    psi_dw = 0 — a **live lagged demand feed** with long-run multiplier
    beta_dw_c/(1−rho_dw) = 0.964 (half-life ≈ 12 q). Since yhat_nm_dem is itself the
    w_qn_nm-weighted market demand gap, dwellings closes roughly
    w_qn_dw·0.964·(≈w_qn_nm) ≈ 0.05 of the 0.2321 wedge at long horizons [derived,
    order-of-magnitude — M4's measured split adjudicates]. v1's "no demand feed" claim was
    FALSE for dwellings and is withdrawn.
  Whether the resulting sd_gap volatility is acceptable is what W1 adjudicates against F6.

- **F5 [stated]** Per-shock wedge peaks already on record (E14 run, 1-std, ×100):
  eps_q → sd_gap −0.3313 (vs yhat_au +0.2733); eps_pcom −0.1849; eps_i −0.0932;
  eps_g +0.0417; eps_iv −0.0263. **Note the tension with F4 (DE-X2): the two largest
  measured drivers are SUPPLY shocks with no expenditure counterpart** (eps_q enters
  yhat_nm_dem at +w_qn_nm·eps_q, :3524, VA appearing from nowhere; eps_pcom drives mining
  VA with no absorption/export residual tying exports to it). F4 is a demand-side thought
  experiment; F5 points at definitional/supply wedges. **Neither is pre-committed as "the
  structural core" — G3/G5's measured shares decide** (memo and register drafts carry
  placeholders, not the F4 sentence).

- **F6 [stated; rewritten per IA-B3/DE-B3/CC-R9 — verified by this designer's own re-run of
  the extended `sd_gap_data_benchmark.py`, output 2026-08-03]** The data counterpart is
  **reachable** (item D) and is now a **PANEL of four comparators**, not one number.
  ABS 5206 SA CVM, 1993Q2–2026Q1, n=132, repo raw files
  (`data/abs_rba/abs_5206_vol.xlsx`, `abs_5206_industry_gva.xlsx`), columns located by
  series ID: SD(E)=A2304116K, SD(P)=A2303471K, GDP=A2304402X, GNE=A2304113C, X=A2304114F,
  M=A2304115J, GVA=A2303469X, TLS=A2323353V.
  - **Sign (corrected):** ABS convention is SD(x) = GDP − components(x) — verified:
    P-side max|GDP−(GVA+TLS+SD(P))| = 340 $m on ~500,000. Hence
    **SD(E)−SD(P) = GDP(P)−GDP(E)**, and the model counterpart of the data series is
    **−sd_gap**. Irrelevant for std/max; load-bearing for mean/correlation use. The E-side
    does NOT add up in chain volumes (residual to 12,907 $m — chain non-additivity), which
    motivates comparator (2).
  - **(1) published-SD** `100·(SD(E)−SD(P))/GDP`: std **0.5151**, mean −0.0207, max 1.6205;
    **ACF(1..4) = −0.009/−0.137/−0.187/−0.191 — essentially WHITE**, against the model's
    AR(0.90) sd_gap: the persistence mismatch is itself a first-order finding. Sub-period
    thirds std 0.5395/0.6464/0.2941 → model/data **3.20×–7.03×** (full-sample 4.02× — the
    v1 point estimate, no longer quoted alone). Post-supply-use-balancing ⇒ a LOWER bound
    on the unreconciled E-vs-P distance; the pre-balancing counterpart is not published
    **[assumed-absent]**.
  - **(2) chain-volume direct** `100·ln((GNE+X−M)/(GVA+TLS))` — the object ln_Q_E − ln_Q
    actually corresponds to: raw std **1.4941** (trending, +0.0338/q — independent data
    evidence that the free E-vs-P wedge drifts), detrended std **0.7567**, max 2.6273 →
    model **1.38× (raw) / 2.73× (detrended)**.
  - **(3) scale-free** (CC-R9 — controls for the model's overall over-volatility:
    data HP(1600) cycle std of 100·ln GDP = 1.0117 vs model std(yhat_au)=2.4668):
    discrepancy/cycle ratio **model 0.839 vs data 0.509 → 1.65×**.
  - **(4) innovation (like-for-like, DE-B3):** the data series being white, its std IS its
    innovation std; the model counterpart is **std(ΔD) vs 0.5151** — measured by M6, the
    single sharpest comparison, deliberately left to the run.
  Headline usage: "the model's discrepancy is **~1.4×–7× the ABS counterpart depending on
  comparator** (scale-free ~1.7×), with a persistence structure (AR 0.90 vs white) the data
  do not show". Caveats: measurement error (data) vs specification distance (model);
  balancing; and the accounts' E-vs-P bridge includes taxes-less-subsidies which the model
  does not carry (F10). A yardstick panel, never a calibration pin.

- **F7 [stated]** Import-deflator identity (item C): `w_m_ne + w_m_e = 0.95 + 0.05 == 1.0`
  exactly in binary64; the three level accumulators and `pi_m` are all in unconditional code
  (@#if census verified independently by two reviewers); all three levels are in the same
  LT_P trend group (:2061) with SS = 0. Full proof at W2 — the "two different import
  deflators" parked item is a **non-issue**. (Extra evidence, CC-A5: :2328 `pcost_nm_rel`
  already uses the ne/e composite while :2434/:2441 use `p_M_level` — the model already
  treats them as interchangeable in live equations.)

- **F8 [stated]** `dynare/pins/CURRENT_IRF_PINS.txt` contains **0** lines matching
  `sd_gap|yhat_E|ln_Q_E|yhat_div|share_` (110-line file; also 0 for `iv_gap|p_M_`). No
  pinned IRF reads anything this spec touches.

- **F9 [stated; scope corrected per CC-C1]** Check H hashes comment-stripped equation text
  (`eq_rhs_text_block` splits on `//` BEFORE scanning for `;` — so comment-only `.mod` edits
  are hash-safe and comment semicolons cannot truncate a block). Check G
  (`check_prose_staleness.py:161`) scopes to `.md` files under the prose dirs — **`.mod`
  comments are out of Check G's scope entirely**; the Check-G-relevant files in this pass
  are `SD_GAP_MEMO.md` and `register_entry_draft.md`. Check E's `CLAIM_RE` does not match
  any comment drafted here (verified CC-A11).

- **F10 [stated for the absence; DE-X4]** `au_pac.mod` contains **no
  taxes-less-subsidies-on-products bridge** (zero grep hits for basic price / purchasers /
  taxes less subsidies). `ln_Q` is a basic-prices GVA index; `ln_Q_E` a purchasers'-prices
  final-expenditure index; the accounts' E-vs-P bridge IS that wedge (~10% of GDP),
  normalised away here by both weight sets summing to 1 (imposition, not construction).
  One line in the benchmark caveats and the memo's structural-asymmetry list; magnitude
  [inferred], out of scope to model in this pass.

- **F11 [stated; DE-X1]** Comparator evidence in-repo: `memory/reference_peerb_model.md`
  (code-verified) — PEER-B defines GDP as a weighted **average** of measures (real ⅔E+⅓P),
  discrepancies **frozen**, check identities non-binding; its non-commodity VA is a pure
  demand identity and commodity exports are a supply residual (`xgs = y − absorption`).
  **No comparator in the repo's reference set lets a free E-vs-P wedge float.** AUSPAC's
  wedge is intrinsic to **its choice not to close the identity** — a weaker and more
  accurate claim than v1's "intrinsic gross-vs-VA", and the M4b comment draft says so.
  FR-BDF / ECB-MC / ECB-BASE / PEER-A reference notes say nothing about E-vs-P
  reconciliation ⇒ **[assumed-absent]**.

- **F12 [inferred, strong; IA-N4/CC-R8 — M6 confirms, not discovers]** The free wedge `D`
  is I(1) **a priori**: cumulating ΔD, G4 contributes partial sums of stationary zero-mean
  series (θ_dem·Σ yhat_nm_dem(−1) + θ_dem_nmk·Σ yhat_nmk_dem(−1)) with nothing in D to
  offset them; equivalently `ln_Q_div` is a free accumulator error-correcting to nothing.
  So ":3477 bounded" can only ever be "bounded BY theta_E". Comparator (2)'s data trend
  drifts the same way. sd_gap itself CANNOT inherit the unit root: ΔD→0 ⇒ sd_gap→0 by F3.

- **F13 [stated for the equations; IA-N8 — measured in M6, NOT fixed here]** A basis
  convention inside `ln_Q_E` the leg census cannot see: the C/IB/IH legs accumulate only
  cyclical levels (`(dln_c−g_c) = Δln_c_level`, :2490/:2493/:2496 — the `ln_C_star` trend
  split, :2821–:2836) while G/IG/X/M carry full de-drifted levels (no star split). The same
  convention is used by `dln_Q_nm_dem`/`dln_Q_nmk_dem` (:3512/:3569), so it is model-wide,
  not sd_gap-local — **measure (one M6 REPORT line), do not "fix"**.

**Verdict shape (pre-registered, falsifiable by W1's numbers; revised per DE-X2/DE-X5).**
":3469 small" — expected **FALSE** on any comparator (0.839 of the gap's own std; 1.4×–7×
the ABS panel; yhat_E 61% more volatile than yhat_au). ":3478 bounded" — expected **TRUE
only via theta_E** (F12). ":3478 intrinsic gross-vs-VA" — **OPEN between three readings**,
decided by M4/M6's measured shares, and the spec deliberately does NOT pre-commit:
(a) F4's basis/pass-through wedge (intrinsic to the deliberate sector design);
(b) F5/G5's definitional supply wedges (eps_q/eps_nmk VA with no expenditure counterpart —
the one census leg that is a candidate mis-specification rather than a design consequence);
(c) **DE-X5's theta_E-persistence reading: if M6 finds std(ΔD) ≈ 0.5–0.9 with low
autocorrelation, then essentially ALL of the excess vs comparator (1) is theta_E's
persistence (DC gain 10 vs a white data series) and NONE is the aggregation wedge — the
verdict flips to "the wedge is data-like; the FILTER is not". Pre-registered as a possible
outcome.** The numbers win.

---

## W1 — sd_gap decomposition diagnostic

**File:** `dynare/diagnostics/sd_gap_decomp.m` (new). A script (repo style), run as
`/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "sd_gap_decomp"` with
CWD = `dynare/` (startup.m puts diagnostics/ on the path — do not prefix the invocation).
Report: self-locating `fullfile(fileparts(mfilename('fullpath')),'sd_gap_decomp_report.txt')`.
Concurrency: owns `dynare/au_pac/` — NEVER run concurrently with any other gate/pin script.

**M0 — harness (revised per IA-B1/IA-B2/DE-B1/CC-R4).** Copy `gates/check_identities.m`'s
solved-decision-rule construction (`dynare au_pac.mod -DREGIME=0 nograph`; `assert_ss_resid`
tol 1e-6 fatal; T,R scattered from `oo_.dr.ghx/ghu` via `dr.order_var`/klag — do NOT
hand-roll a backward solve; 11 always-on leads), **but do NOT copy its truncation**:

```matlab
rng(12345); H = 6000; burn = 1000;
E = zeros(ne,H); E(:,2:H) = randn(ne,H-1);   % column-major fill == check_identities' sequential
                                             % in-loop randn(ne,1) draws: IDENTICAL rng stream (IA-B2)
Yf = zeros(n,H); for t=2:H, Yf(:,t) = T*Yf(:,t-1) + R*(stdv.*E(:,t)); end
ret = burn+1:H;                              % retained window: ALL reported statistics; NO assert
                                             % may include t<=burn's transient-free start only --
                                             % filters run on the FULL path where Yf(:,1)=0 exactly
```

`Yf` is the full pre-truncation path (`Yf(:,1)=0` exactly — no shock drawn at t=1); every
`F_k`-type recursion below runs over `t=2:H` from a zero initial state, so it matches the
path's own zero start and the reconstruction is exact at every t; **statistics and asserts
are evaluated on `ret` only**. (v1 seeded filters at the first retained column, where
sd_gap ≠ 0, making the reconstruction assert fire spuriously for ~180 quarters with a
misleading "derivation is wrong" message — the single worst defect all three reviews found.)
Header stamp: timestamp, compiled dims, mod sha1 (`shasum -a 1 au_pac.mod`), live
`theta_E`/`theta_dem`/`theta_dem_nmk`/`beta_dw_c`/`rho_dw`/`psi_dw` read from `M_.params`
at run time; plus the M5 orthogonality premise line "Sigma_e diagonal: no corr statements
in the .mod" (IA-S11).

**M1 — control reproduction (ASSERT).** Print std(yhat_au), std(yhat_E), std(sd_gap), ratio,
corr, max|sd_gap| on `ret`, exactly as check_identities prints them (×100 = pp).
`assert(abs(100*std(sd)-2.0692) < 5e-3, 'sd_gap control does not reproduce E14. FIRST suspect: rng stream misalignment (E must be drawn as E(:,2:H)=randn(ne,H-1) AFTER rng(12345), nothing drawn before it); SECOND: harness diff vs gates/check_identities.m; THIRD: mod/vintage. The E14 pin itself is not in question.')`

**M2 — recursion + iv-cancellation (ASSERT).** Verify F3 on the full path:
`max_{t in ret} |sd(t) − (1−theta_E)·sd(t−1) − ΔD(t)| < 1e-8` (recursion evaluated for
t=2:H; asserted on ret — every lag exists). Verify F2: recompute ΔD from the 12 Level-A
legs (no iv term) and assert equality with `Δ(yhat_div − yhat_au)` to 1e-8 on ret —
simultaneously the iv-cancellation proof and the Level-A transcription check. **Tolerance
1e-8 uniformly** (DE-M4: same class as the identities gate's own 1e-8; expected magnitude
~1e-12).

**M3 — Level-A leg decomposition (ASSERT reconstruction; REPORT shares + shut-offs).**
Algebraic term-by-term wedge accounting, filtered: sd_gap is linear in ΔD (F3) and ΔD is
the signed sum of the 12 aggregator legs, so filtering each leg with the same
AR(1−theta_E) recursion gives an exact additive decomposition of the sd_gap PATH.

Legs of ΔD (full-path deviation series; `d̃x` = simulated deviation of the growth variable;
`Δv = v(t)−v(t−1)`):

    E-side  (from :3480):  L1=+w_c·d̃ln_c   L2=+w_ib·d̃ln_ib   L3=+w_ih·d̃ln_ih
                           L4=+w_gc·d̃ln_g  L5=+w_gi·d̃ln_ig   L6=+w_x·d̃ln_x   L7=−w_m·d̃ln_m
    VA-side (from :2778):  V1=−w_qn_m·Δln_Q_m
                           V2=−(w_qn_nm·Δln_QN_nm + Δyhat_nm_dem)
                           V3=−w_qn_nmk·Δln_Q_nmk
                           V4=−w_qn_dw·Δln_Q_dw
                           V5=−w_qn_ag·Δln_Q_ag

For each leg k: `F_k(t) = (1−theta_E)·F_k(t−1) + leg_k(t)`, F_k(1)=0, t=2:H.
ASSERT `max_{t in ret} |Σ_k F_k − sd_gap| < 1e-8`. REPORT on ret: signed variance shares
`β_k = cov(sd,F_k)/var(sd)` (ASSERT Σβ_k within 1e-6 of 1), std(F_k), **and the shut-off
statistic `std(sd_gap − F_k)` per leg (DE-B4)** — "what would the discrepancy be if leg k
contributed nothing"; unlike β_k it handles the leg correlations correctly and is the
quantity the remedy menu needs. Note in the report that E-vs-VA net pairs are not
well-defined at Level A; point to Level B.

**M4 — Level-B structural regrouping (ASSERT reconstruction; REPORT shares + shut-offs).**
Substitute `yhat_nm_dem` (:3524, :3512) and `yhat_nmk_dem` (:3575, :3569) into V2/V3
(potentials cancel inside the brackets; the nmk substitution rides :2720
`ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk`). ΔD regroups EXACTLY (all coefficients and
signs re-derived independently by all three reviewers) into:

    G1  uncovered demand content:  +w_c (1−m_c −n_c )·d̃ln_c
                                   +w_ib(1−m_ib−n_ib)·d̃ln_ib
                                   +w_ih(1−m_ih−n_ih)·d̃ln_ih
                                   +w_gc(1−m_g −w_nm_g)·d̃ln_g
                                   +w_gi(1−m_ib−n_ib)·d̃ln_ig
                                   +w_x (1−m_x −n_x )·d̃ln_x
    G2  imports:                   −w_m·d̃ln_m
    G3a supply-driven sector VA:   −w_qn_m·Δln_Q_m − w_qn_ag·Δln_Q_ag       (genuinely demand-blind: F4)
    G3b dwellings VA:              −w_qn_dw·Δln_Q_dw                        (carries the beta_dw_c demand feed)
    G4  reconciliation ECs:        +theta_dem·yhat_nm_dem(−1) + theta_dem_nmk·yhat_nmk_dem(−1)
                                   +kappa_mqc·Δqn_m_abs                     (kappa_mqc = 0 compiled: leg dead, kept, SAY SO in the report)
    G5  sector shock wedges:       −w_qn_nm·Δeps_q − w_qn_nmk·Δeps_nmk      (from stored E)
    G6  mining-capex netting:      +( w_ib·m_ib + w_ib·n_ib − w_ib·phi_mcapex_dom )·w_ib_m·dln_ib_m

G3 is split per IA-B4/CC-R7 — v1's single "supply-driven" label mislabelled dwellings.
**G3b sub-split (dwellings demand-vs-shock attribution):** re-run the :2408 recursion twice
from zero on the full path with parameters from `M_.params`:
`dwD(t) = rho_dw·dwD(t−1) + psi_dw·ph_gap(t−1) + beta_dw_c·yhat_nm_dem(t−1)` (behavioural
feeds) and `dwE(t) = rho_dw·dwE(t−1) + eps_q_dw(t)` (shock; eps_q_dw = stdv_j·E(j,t));
ASSERT `dwD + dwE == yhat_dw_gap` (<1e-8 on ret), then report V4's three filtered
components (−w_qn_dw·Δln_QN_dw potential / −w_qn_dw·ΔdwD demand-fed / −w_qn_dw·ΔdwE
shock-fed) with β and shut-off each.

All parameters from `M_.params` at run time. Filter each G-leg as in M3; ASSERT
reconstruction < 1e-8 on ret (proof the hand-algebra was transcribed correctly; on failure
report the residual path's argmax neighbourhood). REPORT: β and `std(sd_gap − F_G)` by
group and by component within G1; static coefficient prints
`Σ_G1 = 0.4585113458`, `G1+G2 = 0.2285113458`, `w_qn_m+w_qn_dw+w_qn_ag = 0.2321`, **with
the explicit line (DE-M2): "G1+G2 differs from 0.2321 by 0.0035887 = EXACTLY G6's
coefficient w_ib·w_ib_m·(m_ib+n_ib−phi_mcapex_dom) — the uniform-impulse convention moves
dln_ib_m, G1 holds it at zero; NOT a closure failure"** (IA-N1's premise stated where the
number is printed).

**M5 — per-shock variance decomposition + peaks (REPORT-ONLY).** Exact per-shock
unconditional variance by impulse summation with **row-vector propagation (CC-C3): never
form `T^k`** — initialise `v' = e'` (e = sd_gap's declaration-order row selector), then for
k = 0..K (K=4096): accumulate `contrib_j += (v'·R(:,j)·σ_j)²` for all j in one pass, then
`v' ← v'·T`. Report the truncation tail (last-term magnitude vs Var_j). **Tail wording
(IA-N5):** a fat tail is evidence of SLOW STABLE MODES (a root at 0.999 retains 0.017 of
its amplitude at K=4096), NOT proof of a unit root — sd_gap cannot inherit one, since
ΔD→0 ⇒ sd_gap→0 by F3; if the tail is not <1e-12·Var_j, REPORT loudly and name the slow
modes. Table: top 15 shocks by share of Σ_j Var_j, plus Σ_j Var_j vs the M1 sim variance
(ratio expected [0.95,1.05]; MC noise — REPORT, don't assert). Per-shock IRF peak table
(H=400, ×100) for {E14's seven} ∪ {top 10 by variance share}: yhat_au / yhat_E / sd_gap /
yhat_div−yhat_au — **built from T,R recursions reading endo rows directly** (DE-M6:
`ln_Q_div`/`yhat_div` are not in the stoch_simul list, so `oo_.irfs` has no entry for
them; the decision rule covers all endogenous regardless).

**M6 — theta_E separation: the FREE wedge vs the filtered one (REPORT-ONLY + asserts noted).**
On ret: std(D), std(sd_gap), std(ΔD), the **measured amplification std(sd_gap)/std(ΔD)
placed inside the [0.526, 10] frequency band with the white-noise reference 2.294 and DC
gain 10 named** (F3); ΔD ACF(1..4); half-life from live theta_E. **The like-for-like data
line (F6 comparator 4): print std(ΔD) beside the ABS 0.5151 (white ⇒ its std is its
innovation std).** **I(1) detectors (replaced per CC-R8 — v1's demeaned block-std was a
null test: block-demeaning removes the level, leaving distribution-identical within-block
stats):** (a) un-demeaned per-block RMS of D, 5 blocks; (b) variance ratios
`VR(k) = Var(D_t − D_{t−k})/(k·Var(ΔD))` for k ∈ {1,4,8,20} — VR flat ≈1 for I(0)-like,
growing toward 2−2·ACF for I(1). Pre-registered expectation: **D IS I(1) (F12) — these
confirm, not discover.** Also REPORT: (i) F13's star-split line —
`std(w_c·ln_C_star + w_ib·ln_IB_star + w_ih·ln_IH_star)` on ret deviations and its corr
with sd_gap (measure only; model-wide convention, no fix here); (ii) open-question-5
evidence — corr/std of `share_E_sum_nom` vs sd_gap, with the note (IA-N9) that a LOW
correlation is the EXPECTED result (the share sum differs from 100·(ln_Q_div−ln_Q) by the
star terms, the whole price block, and the free-vs-EC difference) — do not read it as
noise; (iii) DE-X5's flip test verdict line: "std(ΔD) vs comparator (1): [filled] ⇒ the
excess is {aggregation-wedge / theta_E-persistence / mixed}".

**M7 — theta_E=0 stress arm: RULED NOT RUN (decision; confirmed by all three reviews).**
By F1 the GDP-E block has no readers, and with theta_E=0 :3472 becomes character-identical
to :3480 from the same zero SS — so `ln_Q_div` IS the theta_E=0 arm, carried inside the
production solve on the identical shock draw at zero re-solve cost (a re-solve would also
add a unit root to the spectrum for no diagnostic gain, DE §4). M6 therefore IS the stress
arm. The script prints this ruling and the F1 reader list so the report is self-justifying.

**Acceptance criteria (W1).**
1. Asserts M1, M2, M3, M4 (incl. the dwellings sub-split reconstruction) all pass. Any
   failure = the DIAGNOSTIC or vintage is wrong (per assert messages), never the E14 pins.
2. Report contains: both share tables with shut-off columns, the G3b sub-split, the shock
   table + tail, M6's detector panel + flip-test line + star-split + share_E_sum lines,
   the M7 ruling, and the header stamp.
3. REPORT-ONLY numbers are never asserted (shares may be negative or >1 for signed legs).

---

## W2 — the import-deflator identity (item C): PROVEN, close the parked item

**Claim.** `p_M_level ≡ w_m_ne·p_M_ne_level + w_m_e·p_M_e_level` on every path in every
regime. The register's "two different import deflators … contributes to the share_E_sum_nom
price wedge" is **false**; the scouted hypothesis is **confirmed** (independently re-proved
by all three reviewers, including the detrending-survival premise v1 omitted: `pibar_au`
enters all three recursions with coefficient exactly 1, so the detrended composite
reproduces `p_M_level`'s recursion iff Σw = 1 — it does, exactly).

**Proof.** Premises, each verified [stated]:
(P1) `p_M_level = p_M_level(−1) + (pi_m − pibar_au) + pi_ss_au` (:2423); ne/e analogues
(:3396/:3385); `pi_m = w_m_ne·pi_m_ne + w_m_e·pi_m_e` (:3392); all four in unconditional
code — full-file @#if census: every conditional block closes before these equations, and
none of the five symbols appears inside any branch.
(P2) `w_m_ne + w_m_e = 0.95 + 0.05 == 1.0` exactly in IEEE-754 binary64.
(P3) All three levels in the same `log_deflator = LT_P` group (:2061), SS = 0
(:4030/:4050/:4052).
(P4) No other equation assigns any of the three levels (full-file grep; the only other
assignments are steady_state_model rows).

Let `d = p_M_level − (w_m_ne·p_M_ne_level + w_m_e·p_M_e_level)`. Subtracting the weighted
recursions from (P1): `d(t) = d(t−1) + [pi_m − (w_m_ne·pi_m_ne + w_m_e·pi_m_e)] −
(1−(w_m_ne+w_m_e))·(pibar_au − pi_ss_au) = d(t−1)` — the second bracket vanishes because
its COEFFICIENT is exactly zero (robust to pibar_au's endogeneity and any branch touching
it, DE §4). With d(0)=0 (P3): **d ≡ 0**. `share_m_nom`'s composite and `ln_MN`'s
`p_M_level` are one random variable written two ways.

**Do NOT re-point `share_m_nom` to `p_M_level`:** zero dynamic benefit, needless Check H (j)
re-pin. The composite stays (keeps the ne/e split visible).

**Mechanical guard: a new identity row in `gates/check_identities.m`.** Home adjudicated in
v1 (identities gate contract-fit; path already simulated; not check_nl) — stands.
**Rationale corrected per CC-C2:** premise P2 is ALREADY guarded parameter-level by Check H
sub-check (i).4 (`w_m_ne+w_m_e = 1`, tol 1e-9); id(6)'s marginal value is guarding **P1/P4
(the recursion FORM — no new assignment, no @#if branch, same trend group)**, which no
parameter check can see. **Arming (adjudication DE-M3 vs CC-A11): armed from the first
run.** DE-M3 asked print-first-arm-second ("gate on an unmeasured quantity"); CC-A11
answered the measurement question analytically — the residual is a STATIC function of the
state (QZ row-error δ'Y(t−1)+δ_R'e(t)), not an accumulator, so it sits at ~1e-12 over
H=6000 and cannot walk. Adopted: arm now; step 6's acceptance additionally inspects the
printed magnitude (~1e-12 expected; >1e-9 = implementation error, not a model finding).

Implementer edit (gates are implementer-editable; only the monolith is not). **Anchors by
content, not line number (CC-C4):** insert after the `fprintf('(3) max|yhat_au - ...` line
and before the `% --- (5)` block:

```matlab
% (6) import-deflator composite identity (register close 2026-08-03, research/model_build/accounting_identities/sd_gap_2026-08-03 W2):
%     p_M_level == w_m_ne*p_M_ne_level + w_m_e*p_M_e_level identically. Marginal guard value is the
%     recursion FORM premises (single unconditional assignment each; same LT_P group; zero SS) -- the
%     weight-sum premise is already Check H (i).4. Drift-row style: zero in exact arithmetic; the
%     residual is a STATIC function of the state (QZ row-error), it does NOT accumulate over H.
id6 = gv('p_M_level') - (P('w_m_ne')*gv('p_M_ne_level') + P('w_m_e')*gv('p_M_e_level'));
fprintf('(6) max|p_M_level - (w_ne*p_M_ne + w_e*p_M_e)| = %.3e   (import-deflator composite identity)\n', max(abs(id6)));
```

and in the `chk = max(abs([id1 id2 id3]),[],'all') < 1e-8;` line change the concatenation to
`[id1 id2 id3 id6]` and the printed label to `(1)-(3),(6)`.

**MAIN-SESSION-ONLY .mod comment (M3 edit)** — comment-only, hash-safe (F9), Check E-safe,
out of Check G's scope (F9). **Wording per IA-N6** (v1's "contributes NOTHING to the
share_E_sum_nom price wedge" was imprecise — the import leg always contributes the ordinary
`w_m·(p_M_level − pQ_level)` basis term; what is zero is the deflator-misalignment slice):

**OLD** (au_pac.mod:2803, single TAB indent):
```
	share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);
```
**NEW**:
```
	share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);   // NOT a second import deflator: the ne/e composite here IS p_M_level identically (weights sum to one exactly, so the composite obeys def_p_M_level's own LT_P recursion from the same zero SS) -- proven research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC_v2.md W2, drift-row-guarded as gates/check_identities.m identity (6). This leg's share_E_sum_nom contribution is the ordinary w_m*(p_M_level - pQ_level) basis difference, not a deflator misalignment
```

**Register correction**: `register_entry_draft.md` (this folder, updated with this v2) —
the parked item moves to §5 as CLOSED. **CC-R10 applied there:** the claim that the
share_E_sum_nom price wedge "is the w_pq-vs-w_qn cross-basis legs, already bounded by
Check H check (i)" is deleted — check (i)'s wedge bound covers only the four VA-side legs;
share_E_sum_nom's price residual is an expenditure-deflator-vs-VA-deflator wedge
(`w_c·p_C + w_ib·p_IB + w_ih·p_IH + (w_gc+w_gi)·p_Qg + w_x·p_X − w_m·p_M − pQ_level`) that
**nothing currently bounds**.

**Acceptance criteria (W2).** Identity (6) prints ≤ 1e-9 (expect ~1e-12) on the first
post-edit check_identities run and the (1)-(3),(6) gate passes; the M3 comment applies as a
literal replacement; register draft used verbatim or edited by the user only.

---

## W3 — `share_iv_nom` (item B): DECISION = YES, via the LOW-RISK design (IA-B5 adopted)

**Design adjudication (IA-B5 vs the v1 fold-in that DE/CC verified).** v1 folded
`share_iv_nom` into `share_VA_sum_nom`. DE-A/CC-A7–A9 confirmed that design correct (the
sum has no readers; the check_nl netting is an exact no-op) — but IA-B5 exhibited a design
with the identical payoff and strictly smaller blast radius, and the brief requires adopting
it or rebutting it. **Adopted.** Keep `share_VA_sum_nom` byte-identical (equation, hash,
name-semantics, piQ's disclosed-omission comment all untouched) and add:

    share_iv_nom      = 100*iv_gap;
    share_GDP_sum_nom = share_VA_sum_nom + share_iv_nom;   // the trap: residual = cross-basis price wedge alone

What this buys vs the fold-in: **no `check_nl.m` payload patch** (its (B)/(C) legs read
`share_VA_sum_nom`, unchanged), **no piQ comment edit** (the :2470–2472 disclosed-omission
text stays exactly true — the five-sector sum is still `share_VA_sum_nom`), **no moved
Check H hash** (two NEW entries only), and names stay honest (`share_VA_sum_nom` still sums
VA). Cost: +2 statics instead of +1 (dims 411 → **413** endo compiled; 365 original + 48
aux; 93 exo / 642 params unchanged) and one more reporting equation. v1's ripples 1
(check_nl) and M2 (piQ comment) are DELETED from this pass; review items CC-C8/CC-C9/IA-N11
are thereby moot.

**The deflator question, answered (phrasing per CC-C7).** The model has no inventories
deflator and none is needed: **under the model's normalisation** (the flow level is
absorbed into potential; `iv_gap` is a pure deviation entering `ln_Q` at weight 1) the iv
steady-state nominal share is ZERO, so at first order its share deviation is the volume
flow valued at base prices, `100·iv_gap` (visible fraction→pp bridge). Any deflator's price
deviation would multiply the zero SS share — second order by construction. (This is a
property of the normalisation, not an economic claim — actual AU inventories average a few
tenths of a percent of GDP, whose product with a price deviation is still invisible next to
`100·iv_gap`.) Verified independently: DE §4 ("the price term multiplies zero and is
genuinely second-order"), IA-S9, CC-A8 (`Σ w_qn_i = 1` exactly ⇒ the five-leg volume sum is
`−100·iv_gap` ⇒ adding `+100·iv_gap` leaves the cross-basis price wedge alone, which is the
±0.0014 equal-and-opposite pair bounded by Check H (i).5).

### MAIN-SESSION-ONLY .mod edits (M1a/M1b/M1c/M1d) — apply in one pass with M3/M4

**M1a — declarations** (au_pac.mod:217–218, single TAB indent):

OLD:
```
	share_Qag_nom
	share_VA_sum_nom
```
NEW:
```
	share_Qag_nom
	share_VA_sum_nom
	share_iv_nom
	share_GDP_sum_nom
```

**M1b — equations, appended AFTER the untouched share_VA_sum_nom** (au_pac.mod:2798–2799;
OLD block verbatim incl. the full trailing comment):

OLD:
```
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero); NOT ~0 while iv_gap is open
```
NEW:
```
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero); NOT ~0 while iv_gap is open
	[blockname='',name='share_iv_nom']
	// Inventories nominal-share leg (parked register item CLOSED 2026-08-03 by adoption, research/model_build/accounting_identities/sd_gap_2026-08-03):
	// under the model's normalisation the iv flow enters ln_Q at weight one with a ZERO steady-state nominal share
	// (iv_gap is a pure deviation; the flow level is absorbed into potential), so its first-order share deviation is
	// the volume flow alone valued at base prices -- 100*iv_gap (visible fraction -> pp bridge). Deliberately NO
	// price leg: the model carries no inventories deflator, and any deflator's price deviation would multiply the
	// zero SS share, i.e. enter only at second order. SS=0.
	share_iv_nom = 100*iv_gap;
	[blockname='',name='share_GDP_sum_nom']
	share_GDP_sum_nom = share_VA_sum_nom + share_iv_nom;   // GDP-basis trap variable: with the inventories leg added, the residual is the w_pq-vs-w_qn cross-basis price wedge alone (the equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs, bounded by Check H (i).5; nmk/dw wedges zero). share_VA_sum_nom is deliberately UNTOUCHED -- design adjudicated vs the fold-in in research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC_v2.md W3
```

**M1c — stoch_simul list** (au_pac.mod:4674; the three-name substring is unique, grep -c 1):

OLD:
```
share_Qag_nom share_VA_sum_nom share_x_nom
```
NEW:
```
share_Qag_nom share_VA_sum_nom share_iv_nom share_GDP_sum_nom share_x_nom
```

**M1d — steady_state_model** (au_pac.mod:4244–4245; **four-space indent — this block's own
convention, NOT a tab**; CC-R1/DE-M1 — the block assigns every endogenous explicitly and
v1 omitted this edit entirely):

OLD:
```
    share_Qag_nom    = 0;
    share_VA_sum_nom = 0;
```
NEW:
```
    share_Qag_nom    = 0;
    share_VA_sum_nom = 0;
    share_iv_nom      = 0;
    share_GDP_sum_nom = 0;
```

### Ripple consequences (implementer work, before the battery)

1. **`gates/check_nl.m`: NO EDIT** (design change above). Its payload reads
   `share_VA_sum_nom`, which is byte-identical. The post-edit run (W4 step 7) is a pure
   regression check: census stays {piQ, ln_QN_nm, u_meas_bev} = 3 and the (A)/(B)/(C)
   cumulants must equal the committed report at printed precision.
2. **`diagnostics/irf_prepost.m`** (edits per IA-B6/DE-B2/CC-R2/CC-R3):
   a. **New-field allowance:** env `IRF_PREPOST_EXPECT_NEW` = comma-separated variable-name
      prefixes; fields matching `^<name>_` may appear in the POST set only (each named
      prefix must contribute ≥1 new field, else FAIL; baseline-only fields always FAIL).
      This pass: `IRF_PREPOST_EXPECT_NEW=share_iv_nom,share_GDP_sum_nom`.
   b. **`EXPECT_FAM` = `{}` for this pass** (currently hardcoded to the E2 families
      `{'share_Qnm_nom_','share_VA_sum_nom_'}`, and the code hard-FAILs any named family
      showing no change — under this design NO existing family changes, so a non-empty
      EXPECT_FAM would fail spuriously). Generalise the two places that index it
      (`famchanged(1)`,`famchanged(2)` in the summary print) to loop/strjoin so an empty
      cell is legal.
   c. **Acceptance criterion = the tool's existing tier: every common field BITWISE OR
      < NOISE_TOL=1e-9 (PASS), anything ≥ NOISE_TOL outside expected families = FAIL.**
      v1's "ALL other fields BITWISE identical (no state resize — stricter than E1)" is
      DELETED as wrong physics: `share_iv_nom`/`share_GDP_sum_nom` are static, `nstatic`
      grows, and Dynare 7.0 `dyn_first_order_solver.m:135-137` recomputes
      `[Q,~]=qr(jacobia(:,index_s)); aa=Q'*jacobia` (and `:278 fu=Q'*jacobia`), perturbing
      every ghx/ghu entry at round-off — a **jacobian/QR resize**, not only a state resize,
      destroys bitwise identity. Also update the `:98` hardcoded noise-tier explanation
      string (currently E1-specific "share_Qag_nom(-1) new predetermined state") to name
      the general mechanism: "jacobian/QR resize (static-block QR refactors when nstatic
      changes; state resizes likewise)".
   d. Step 3's save **overwrites the E1–E4 `irf_prepost_baseline.mat`** — harmless
      (diagnostic artefact, its report is the record), say so in the report header (CC-C5).
3. **Check H** (`dynare/aux/check_weight_closure.py`) — procedure per CC-R6/CC-R5/DE-M5:
   a. (step 1, implementer) add `"share_iv_nom": PENDING_SENTINEL` and
      `"share_GDP_sum_nom": PENDING_SENTINEL` to `OVERLAY_EQ_HASHES` — check (j) then FAILs
      loudly until re-pinned, which is the file's own fix-first-pin-second discipline;
      `--print-eq-hashes` iterates dict keys, so without the sentinel entries it can never
      print the new hashes. Bump the docstring's "SHA-256 over 16 nominal-P*Q overlay
      equations" and check (j)'s label to **18**.
   b. (step 12, main session, post-.mod-edit) `--print-eq-hashes` (this path returns BEFORE
      the freshness gate — safe pre-export) → paste the two measured hashes; **verify
      `share_VA_sum_nom`'s hash is UNCHANGED** (it must be — the equation is untouched;
      movement = mis-applied edit, STOP); update the pin-time mod_sha1 comment.
   c. (step 14, after export_model_object) the FULL Check H run — `require_fresh` exits 2
      on a stale object, so the full run is only valid post-export (CC-R5; v1 had it
      before the export and would have aborted).
   Check (i) is parameter-level — no change; `share_iv_nom` adds no parameter and touches
   no closure leg (CC §D).
4. **`export_model_object`** after the final compile of the edited tree (memory hazard: it
   stamps the CURRENT sha over LAST-compile values — the battery's last compile must be the
   edited tree). Dims become **413/93/642** (365 original endo + 48 aux); docs quoting
   411/412 are historical records.
5. **Pins**: F8 — zero pinned names touched. repin_irf still runs (register §3 doctrine)
   with `AUSPAC_PIN_VINTAGE` SET (unset ⇒ silent back-dating, 2026-07-30 lesson);
   acceptance = pin file unchanged (`git diff --stat` empty). Any movement = order-1
   inertness violated = FAIL.

---

## W4 — verification protocol (main session, strictly serial)

Battery ruling: M1a–d is an **equation change** ⇒ full register §3 battery (incl. item 6,
the C18 fan — CC-R11; v1 omitted it) + irf_prepost pre/post pair + Check H (j) re-pin.
M3/M4a/M4b are comment-only and ride the same pass. Pins: 0 affected names (F8) ⇒ pins
must NOT move. The `derive_nominal_pins`/`derive_supply_pins` skip is register-sanctioned
(§3 item 5 "Optionally") when the pin diff is empty.

```
# 0  preflight (no MATLAB)
python3 dynare/aux/model_facts.py --check                      # FRESH required
python3 research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py    # v2 panel; reproduces F6 numbers

# 1  implementers land: diagnostics/sd_gap_decomp.m (W1); gates/check_identities.m id(6) (W2);
#    diagnostics/irf_prepost.m EXPECT_NEW + EXPECT_FAM={} + noise-string edits (W3.2);
#    check_weight_closure.py PENDING sentinels + 16->18 docstring/label (W3.3a; Check H now
#    FAILS BY DESIGN until step 12 -- expected, the file's own convention). No .mod edits yet.
#    NO check_nl edit (W3.1).

# 2  W1 diagnostic on the PRE-edit tree (the measured diagnosis; serial MATLAB run 1)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "sd_gap_decomp"
#    -> diagnostics/sd_gap_decomp_report.txt; asserts M1-M4 pass; fill memo Sections 2-5

# 3  pre-edit IRF baseline (run 2; overwrites the E1-E4 baseline -- harmless, noted)
IRF_PREPOST_MODE=save /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"

# 4  MAIN SESSION applies the .mod pass: M1a, M1b, M1c, M1d, M3 (verbatim above) and
#    M4a/M4b (sd_gap block comment corrections -- wording finalised from step-2 numbers;
#    drafts in W5 below / memo Section 7). Any old-block mismatch = STOP, re-read, never force.

# 5  post-edit compare (run 3)
IRF_PREPOST_MODE=compare IRF_PREPOST_EXPECT_NEW=share_iv_nom,share_GDP_sum_nom \
  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"
#    PASS = new families share_iv_nom_* / share_GDP_sum_nom_* present (>=1 field each);
#    EVERY common field bitwise OR < NOISE_TOL=1e-9 (the tool's tier -- NOT strict bitwise;
#    static-block QR refactors when nstatic changes). Any field >= NOISE_TOL = FAIL.

# 6  identities gate incl. NEW id(6) (run 4)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_identities"
#    PASS: (1)-(3),(6) < 1e-8 AND printed id(6) magnitude ~1e-12 (>1e-9 = implementation
#    error, not a model finding); sd_gap control block re-prints matching step 2

# 7  nonlinear gate, UNEDITED, as a regression check (run 5)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl"
#    PASS: census 3; (A)/(B)/(C) cumulants == committed report at printed precision

# 8  stability gates -- ALL THREE, serial (runs 6-8)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"

# 9  GN + fragility (runs 9-10; check_gn_residuals from repo root per register Section 3)
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare');addpath('dynare/gates');check_gn_residuals"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"

# 10 C18 fan -- register Section 3 item 6, unqualified (run 11)  [CC-R11]
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_uncertainty_bands"

# 11 repin with the vintage var SET; expect a no-op diff (run 12)
AUSPAC_PIN_VINTAGE=2026-08-03 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "repin_irf"
git diff --stat dynare/pins/CURRENT_IRF_PINS.txt        # MUST be empty; any diff = FAIL
#    (empty => derive_nominal_pins/derive_supply_pins skip is register-sanctioned)

# 12 Check H re-pin, TEXT-ONLY path (no MATLAB; pre-export is safe -- returns before the
#    freshness gate)  [CC-R5/CC-R6]
python3 dynare/aux/check_weight_closure.py --print-eq-hashes
#    -> paste share_iv_nom + share_GDP_sum_nom hashes over their PENDING sentinels;
#       VERIFY share_VA_sum_nom hash UNCHANGED; update the pin-time mod_sha1 comment

# 13 model object AFTER the last compile of the edited tree (run 13)
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare/paper'); export_model_object"
python3 dynare/aux/model_facts.py --check                      # FRESH, dims 413/93/642

# 14 Check H FULL run (needs the fresh object; would exit 2 before step 13)
python3 dynare/aux/check_weight_closure.py                     # all checks incl. (j)@18 PASS

# 15 prose guards (advisory now; Check E/G fire at commit)
python3 dynare/aux/check_structural_claims.py
python3 dynare/aux/check_prose_staleness.py --all

# 16 finalise SD_GAP_MEMO.md + register_entry_draft.md from run artifacts only
# 17 (post-commit, user-initiated) bash dynare/aux/check_tier3_sync.sh  -- needs a CLEAN tree
```

**Adjudication.** Steps 2, 5, 6, 7, 11, 12, 14 are hard gates (criteria inline). Steps
8–10 PASS = unchanged verdicts vs current committed reports. The memo's diagnosis verdict
(W1) is a measurement, adjudicated by the user against §0's pre-registered verdict shape,
with the F6 PANEL as the yardstick. Anything a reviewer raised that needs MATLAB to settle
(std(ΔD) and its ACF; the G3/G5 vs G1 shares; the shut-off stats; VR(k); the star-split
std) is a W1/M6 measurement, not a design assumption. Expected artifacts:
sd_gap_decomp_report.txt, irf_prepost_report.txt (+ new baseline), refreshed gate reports,
unchanged CURRENT_IRF_PINS.txt, updated model_object.json (413), updated
check_weight_closure.py hashes (18 pinned).

---

## W5 — docs

- **Memo:** `SD_GAP_MEMO.md` (this folder) — updated alongside this v2 (benchmark §6 now
  carries the verified panel; §3/§4 gained shut-off columns and the G3a/G3b split; §5 the
  new detectors and the flip test; §7 the redrafted comments below). `{{TO-FILL}}` numbers
  come from run artifacts only.
- **Register drafts:** `register_entry_draft.md` — updated alongside this v2 (headline
  de-pointed from 4.0× to the panel; the ×2.294 assertion replaced by the frequency band;
  the F4 pre-commitment replaced by placeholders; CC-R10's false Check H parenthetical
  deleted; W3-ALT design recorded; PEER-B remedy added).
- **M4a/M4b comment drafts** (measurement-conditional — the main session finalises wording
  against step-2 numbers before applying; both are comment-only, hash-safe, Check-E-safe):

**M4a** OLD (au_pac.mod:3468–3469, single TAB indent):
```
	// Full-coverage import-netted expenditure-GDP LEVEL minus the same aggregate potential ln_QN -> reconciles up to a
	// small stationary discrepancy sd_gap. Report-only. Uses the FULL govt weight w_g (expenditure concept), unlike yhat_dom.
```
DRAFT NEW (fix also CC-C6: the equation uses w_gc+w_gi, not a literal w_g):
```
	// Full-coverage import-netted expenditure-GDP LEVEL minus the same aggregate potential ln_QN -> reconciles up to the
	// statistical-discrepancy gap sd_gap: stationary BY the theta_E error-correction and NOT small -- std comparable to
	// the output gap's own, ~1.4x-7x the ABS E-vs-P counterpart depending on comparator (panel:
	// research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py; legs: diagnostics/sd_gap_decomp_report.txt). Report-only.
	// Govt enters as w_gc + w_gi (= w_g by Check H (g)) -- the full expenditure concept, unlike yhat_dom's market slice.
```
**M4b** OLD (au_pac.mod:3477–3478, single TAB indent):
```
	// ln_Q_div - ln_QN. Report-only. yhat_div does NOT match the production gap yhat_au (gross-vs-VA wedge; the
	// expenditure Divisia can't see supply-driven gaps), so sd_gap is the intrinsic, bounded gross-vs-VA discrepancy.
```
DRAFT NEW (fix IA-B4: name which sector has which feed; F11: "choice not to close"; F12):
```
	// ln_Q_div - ln_QN. Report-only. yhat_div does NOT match the production gap yhat_au: a gross-vs-VA basis wedge
	// (the expenditure Divisia can't see supply-driven VA -- eps_q/eps_nmk enter market/non-market VA with no
	// expenditure counterpart; mining reads foreign activity only and ag is weather; dwellings DOES carry a lagged
	// beta_dw_c demand feed). sd_gap is bounded BY theta_E, not intrinsically: yhat_div-yhat_au is the FREE wedge
	// (I(1): ln_Q_div error-corrects to nothing) that theta_E disciplines -- AUSPAC's choice not to close the
	// E-vs-P identity (PEER-B instead averages the measures). Attribution: diagnostics/sd_gap_decomp_report.txt.
```

---

## Genuinely open questions (not decided by this spec; revised)

1. **Remedy question** (out of scope by design): if the user judges the measured excess too
   large, the menu is now FOUR options (DE-X1 added the family-precedent one):
   (i) raise theta_E — no longer a strawman: against a WHITE data counterpart, theta_E's
   DC gain of 10 is itself the leading suspect, and theta_E→1 gives sd_gap = ΔD exactly,
   matching the data's zero memory (DE-X5); (ii) demand-feed the genuinely demand-blind
   sectors (mining/ag only — dwellings already has one; the live dwellings question is the
   SPEED, rho_dw = 0.945); (iii) PEER-B-style weighted-average headline GDP measure with
   frozen discrepancies (the closest AU comparator's actual device); (iv) accept and
   re-document. **Adjudicating evidence (corrected per DE-B4): NOT the β shares alone —
   the intrinsic and mis-specified hypotheses predict the same β's for G1, because they
   are claims about the same coefficient. The shut-off stats std(sd_gap − F_k), the
   G5-vs-G1/G3 ordering, and M6's std(ΔD)-vs-0.5151 line are what discriminate; nothing
   discriminates design-from-defect within G1 except the external yardstick (F6 panel).**
   Do not choose before the numbers exist.
2. **Is D I(1)?** Answered a priori YES (F12); M6's un-demeaned RMS + VR(k) confirm and
   quantify; if confirmed, `ln_Q_div` joins the near-unit-root list (45 at last count) in
   the M5 tail discussion and ":3477 bounded" keeps the "BY theta_E" wording.
3. **Tier-3 timing**: clean tree required; runs post-commit (step 17). Owed, not skipped.
4. **Benchmark semantics**: the panel replaces v1's single ratio; if the user wants a
   tighter conceptual match still, HP-filter BOTH sides of comparator (2) — a small
   extension of `sd_gap_data_benchmark.py`, not of the model.
5. **share_E_sum_nom ≈ sd_gap (:2817 comment)**: separate falsifiable claim, deliberately
   NOT bundled; M6 prints corr/std with the EXPECTED-LOW note (IA-N9: the star terms +
   price block + free-vs-EC difference sit between the two objects; a low corr is the
   predicted outcome, not noise).
6. **F13 star-split convention** (IA-N8): model-wide, measured in M6, out of scope here.
7. **IA-N10's LT_YEN observation** (`:2078 log_growth_factor = g_y + pi_ss_au/100` applies
   the /100 bridge to one addend): flagged for the record by the reviewer, out of scope,
   not investigated. Parked here so it is not lost.

---

## Review resolutions

Every blocking (B/R/X) and non-blocking (N/M/C) item from the three reviews, one row each.
IA = REVIEW_identity-algebra, DE = REVIEW_decomposition-economics, CC = REVIEW_closure-consequences.
Dispositions: ADOPTED (design changed as asked), ADOPTED-AMENDED (changed, with a recorded
difference), MOOT (eliminated by another adopted change), NOTED (recorded, no design change
needed). No item is rebutted-in-full; where reviewers disagreed the adjudication column says
who prevailed and why.

| item | disposition | where / how |
|---|---|---|
| IA-B1 (filter seeding vs burn) | ADOPTED | M0/M2/M3/M4: recursions run t=2:H on the FULL path from zero state (Yf(:,1)=0 matches F_k(1)=0); asserts/stats on ret only. Same fix as DE-B1/CC-R4. |
| IA-B2 (rng stream alignment) | ADOPTED | M0: `E=zeros(ne,H); E(:,2:H)=randn(ne,H-1)` (column-major == sequential draws); M1 assert message names stream misalignment first. |
| IA-B3 (benchmark sign + chain-volume comparator) | ADOPTED-AMENDED | F6 panel: sign corrected (SD(E)−SD(P)=GDP(P)−GDP(E); model counterpart −sd_gap); chain-volume comparator (2) computed and reported (1.38×/2.73×). AMEND: no single comparator "leads" — IA wanted chain-volume first, DE wanted std(ΔD), CC wanted scale-free; adjudicated to a four-comparator PANEL with the range as headline. All numbers verified by this designer's own re-run of the extended script. |
| IA-B4 (dwellings demand feed) | ADOPTED | F4 rewritten (impact-only 0.2321; per-sector feeds with :2402/:2408/:2738 cites; psi_qm=0); M4 splits G3a/G3b + dwellings dwD/dwE sub-split; M4b draft names which sector has which feed. Same as CC-R7. |
| IA-B5 (share_GDP_sum_nom alternative) | ADOPTED | W3 redesigned: share_VA_sum_nom untouched; new share_iv_nom + share_GDP_sum_nom; no check_nl patch, no piQ edit, no moved hash; dims 413. Adjudication vs DE/CC (who verified the fold-in but did not compare designs): IA's risk dominance argument wins — identical payoff, strictly smaller blast radius. |
| IA-B6 (bitwise criterion) | ADOPTED | W3.2c + W4 step 5: NOISE_TOL=1e-9 tier is the criterion; "stricter than E1" deleted; :98 string generalised to jacobian/QR resize. Same as DE-B2/CC-R2. |
| IA-N1 (uniform-impulse premise) | ADOPTED | F4 states the dln_ib_m premise; M4 prints 0.2285 vs 0.2321 with the G6 label (with DE-M2). |
| IA-N2 (×2.294 = white-noise benchmark) | ADOPTED | F3/M6: frequency band [0.526,10], DC gain 10, white reference 2.294; M6 measures. Merged with DE-B5. |
| IA-N3 (F2 vs F5 wording) | ADOPTED | F2 qualified: zero as accounting leg; eps_iv effects are GE. |
| IA-N4 (D is I(1) analytically) | ADOPTED | New F12; M6 confirms-not-discovers; ":3477 bounded"→"bounded BY theta_E" in M4b. |
| IA-N5 (M5 tail misinference) | ADOPTED | M5 reworded: fat tail = slow stable modes; sd_gap cannot inherit a unit root (ΔD→0 ⇒ sd_gap→0). |
| IA-N6 (W2 comment precision) | ADOPTED | M3 NEW text: "NOT a second import deflator … ordinary w_m·(p_M_level−pQ_level) basis difference". |
| IA-N7 (line-citation drift) | ADOPTED | F4 cites gap equations :2402/:2408/:2738 (not the :2762 potential / :2740 identity). |
| IA-N8 (star-split basis inside ln_Q_E) | ADOPTED | New F13 + M6 REPORT line (std + corr with sd_gap); explicitly measure-don't-fix (model-wide convention). |
| IA-N9 (open q5 expected answer) | ADOPTED | Open q5 + M6: low corr is the PREDICTED result; memo carries the note. |
| IA-N10 (units audit; LT_YEN observation) | NOTED | Units audit clean — no change needed; LT_YEN flag parked as open q7 so it is not lost. |
| IA-N11 (check_nl print delta) | MOOT | No check_nl edit under W3-ALT (IA-B5 adopted); step 7 is a pure regression comparison. |
| DE-B1 (burn-in mismatch) | ADOPTED | = IA-B1/CC-R4; M0 block quotes the failure mode so the main session is never misdirected. |
| DE-B2 (bitwise unattainable, QR resize) | ADOPTED | = IA-B6/CC-R2; the dyn_first_order_solver.m:135-137 mechanism is cited in W3.2c. |
| DE-B3 (benchmark not like-for-like) | ADOPTED | F6: ACF panel (white), thirds range 3.20×–7.03× replaces the 4.02× point, std(ΔD)-vs-0.5151 as comparator (4) wired to M6, balancing caveat, sign fix. Verified by re-run. |
| DE-B4 (β shares cannot adjudicate) | ADOPTED | Shut-off statistic std(sd_gap−F_k) added per leg (M3), per group + G1 components (M4); open q1 rewritten — the same-coefficient argument is quoted and the adjudication claim withdrawn. |
| DE-B5 (×2.294 special case) | ADOPTED | = IA-N2; F3, memo §1/§5, register draft all carry the band, not the point. |
| DE-M1 (steady_state_model line) | ADOPTED | = CC-R1; M1d with four-space indent (house-style exception stated in the role contract). |
| DE-M2 (0.2285 vs 0.2321 gap) | ADOPTED | M4 report line labels the 0.0035887 gap as exactly G6's coefficient. |
| DE-M3 (arm id(6) on run 2) | ADOPTED-AMENDED | Adjudicated against CC-A11: the residual is a static function of the state (~1e-12, cannot accumulate), so the "unmeasured quantity" concern is answered analytically; armed from run 1, with step 6 additionally inspecting the printed magnitude (>1e-9 = implementation error). Disagreement + rationale recorded in W2. |
| DE-M4 (1e-10 vs 1e-8) | ADOPTED | Uniform 1e-8 across M2/M3/M4 (same class as the gate's own tolerance); expected magnitudes ~1e-12 noted. |
| DE-M5 (docstring 16→17) | ADOPTED-AMENDED | Under W3-ALT it is 16→**18** (two new equations; share_VA_sum_nom hash verified UNCHANGED instead of moved). W3.3a. |
| DE-M6 (yhat_div not in oo_.irfs) | ADOPTED | M5 explicitly builds peaks from T,R row recursions; noted the stoch_simul absence is harmless for gv()/row(). |
| DE-X1 (PEER-B comparator) | ADOPTED | New F11; remedy (iii) added to open q1; M4b carries "choice not to close / PEER-B averages"; FR-BDF/ECB-MC/ECB-BASE/PEER-A marked [assumed-absent]. |
| DE-X2 (F4 vs F5 direction) | ADOPTED | F5 carries the tension note; verdict shape lists three readings; memo/register drafts carry placeholders, not the F4 sentence. |
| DE-X3 (61% volatility headline) | ADOPTED | New F0b; memo §1 leads with it. |
| DE-X4 (taxes-less-subsidies bridge) | ADOPTED | New F10; benchmark caveat (c); structural-asymmetry list. |
| DE-X5 (theta_E is a first-order suspect) | ADOPTED | Verdict shape (c) pre-registers the flip outcome; M6 prints the flip-test line; open q1 remedy (i) reframed from "mechanical shrink" to live candidate. |
| CC-R1 (missing SS assignment) | ADOPTED | M1d (four-space indent, OLD block byte-verified). |
| CC-R2 (bitwise wrong physics) | ADOPTED | = IA-B6/DE-B2; register draft's :51-52 claim fixed in the updated draft. |
| CC-R3 (EXPECT_FAM hardcoded) | ADOPTED-AMENDED | Under W3-ALT no existing family changes, so EXPECT_FAM=`{}` (not `{'share_VA_sum_nom_'}`); the famchanged summary print generalised to tolerate an empty cell. W3.2b. |
| CC-R4 (burn-in) | ADOPTED | = IA-B1/DE-B1. |
| CC-R5 (Check H full run vs stale object) | ADOPTED | W4 split: step 12 text-only re-pin (returns before the freshness gate) / step 14 full run after step 13's export. |
| CC-R6 (--print-eq-hashes cannot print new keys) | ADOPTED-AMENDED | PENDING_SENTINEL entries for BOTH new equations at step 1; print → paste → verify share_VA_sum_nom unchanged; docstring/label 16→18. W3.3. |
| CC-R7 (dwellings feed; psi_qm; citations) | ADOPTED | = IA-B4, plus psi_qm=0 (pcom leg dead; mining reads yhat_us(−1) only) and corrected cites in F4. |
| CC-R8 (I(1) detector null test) | ADOPTED | M6: un-demeaned per-block RMS + VR(k), k∈{1,4,8,20}; a-priori I(1) stated (F12). |
| CC-R9 (over-volatility confounder) | ADOPTED | F6 comparator (3): scale-free 0.839 vs 0.509 = 1.65× — computed in the extended script and verified; propagated to register draft, memo §6, M4a draft (which now quotes the panel range, not 4.0×). |
| CC-R10 (register mis-states Check H (i)) | ADOPTED | Parenthetical deleted in the updated register draft; W2 records that the share_E_sum_nom price wedge is an expenditure-vs-VA-deflator object nothing bounds. |
| CC-R11 (C18 fan omitted) | ADOPTED | W4 step 10; the derive_* skip stays (register-sanctioned "Optionally"). |
| CC-C1 (Check G safe for the wrong reason) | ADOPTED | F9 corrected: .mod comments are out of Check G scope (`check_prose_staleness.py:161` verified); the in-scope prose is the memo + register drafts. |
| CC-C2 (id(6) rationale vs Check H (i).4) | ADOPTED | W2 guard rationale rewritten: marginal value is P1/P4 recursion-form guarding; P2 already parameter-guarded. |
| CC-C3 (never form T^k) | ADOPTED | M5 specifies row-vector propagation `v' ← v'·T`, one pass for all shocks. |
| CC-C4 (line-number drift in gate edit) | ADOPTED | W2 anchors by content (the `(3)` fprintf line; the `chk = max(abs(...))` line). |
| CC-C5 (baseline overwrite) | ADOPTED | W3.2d + W4 step 3 comment: E1–E4 baseline overwritten, harmless, stated in the report. |
| CC-C6 (stale "FULL govt weight w_g") | ADOPTED | M4a NEW: "w_gc + w_gi (= w_g by Check H (g))". |
| CC-C7 (SS-share is a normalisation) | ADOPTED | W3 deflator paragraph and the M1b comment both phrase it as the model's normalisation, not an economic fact. |
| CC-C8 (s_iv extraction line) | MOOT | No check_nl edit under W3-ALT. |
| CC-C9 (piQ comment rewrite loses info) | MOOT | No piQ comment edit under W3-ALT — the existing :2470–2472 text remains exactly true. |

**Cross-reviewer adjudications, summarised.** (1) *W3 design*: IA-B5's two-variable design
adopted over the v1 fold-in DE/CC verified — identical economics, strictly fewer ripples;
DE/CC's verifications of the fold-in's correctness are not contradicted, just not needed.
(2) *Benchmark headline*: IA (chain-volume), DE (innovation std), CC (scale-free) each
proposed a different "right" comparator; adjudicated to a panel with the 1.4×–7× range as
the quotable summary and DE's std(ΔD) line as the sharpest single test, deferred to M6's
measurement. (3) *id(6) arming*: DE-M3's two-stage arming declined on the strength of
CC-A11's analytical bound; the mitigation is the step-6 magnitude inspection. (4)
*Tolerances*: DE-M4's 1e-8 uniformity adopted over v1's mixed 1e-10/1e-8.
