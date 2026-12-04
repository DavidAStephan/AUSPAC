<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-03 -->
# OE1 STAGE SPEC: imports, the sample and a growth-neutral shift term in the target (programme OB, register §1.-1238)

Record: joint b7e77fdc54fb (light RDRL1). `model_facts.py --check`: FRESH. Nothing below was run in MATLAB.
Marks: [stated] = read in code or an artefact (file:line); [scout] = my own read-only Python read of `auspac/data/dbase_updated.mat`
(`tools/oe1_scout.py`, revision 2, which now also prints the break-date reads at +-2 quarters, K9's read and the simulated critical
values; its self-check reproduces the shipped constant and both speeds to 1e-16), to be reproduced by the MATLAB probe before anything
rests on it; [inferred] = reasoning, not read.

Revision 2 (2026-12-03), after the verifier's STOP: every finding checked against the source; all six accepted (one fact in finding 2
had changed since the read, section 11). Changed: section 2's test level and the break-date fragility (new K10), the run list (18 arms in
every long-run read, one DEV_SET call per pair, T2 always run), K7's numeric test, the identity control (K8), one band in section 5,
and the paths.

**The four findings the row turns on.**
1. Candidates (b) and (c) give speeds of about 0.30 against 0.1515 shipped [scout]. They differ in what they say about 2022-26.
2. In the joint model the two are the same change. The baseline re-bases the import target at its launch-window distance
   (`auspac_baseline.m:357-365`, mode 'T'; :441-472), so a constant or a step that is 1 through the window cancels; only the two speeds reach a
   simulation [inferred; asserted in run W1].
3. That change was already sized on the previous record (RVT6, 12-02): on a 10 % appreciation imports go from +2.43 to +3.84 % and GDP
   from -1.32 to -1.82 % in R0 [stated, `rdp_review_rows_2026-12-02/evidence/RVT6.out`]. Both move further from their comparison ranges.
4. (c)'s speed and lag depend on the break date within two quarters of either date rule's choice (2021Q3 to 2023Q1): from (0.3343, 0.0804) at 2021Q4 to (0.2369, 0.1328) at
   2023Q1, the lag adopted at some dates and held at others, and the stability test failing at 2022Q3 and 2023Q1 [scout, section 2].
   Unless the probe reads it differently, K10 sends (c) to the principal with the pairs side by side.

## 1 Object

All lines `auspac/model/consumption_joint.mod` unless another file is named; values from `model_facts.py` (compiled).

| leg | equation | file:line |
|---|---|---|
| host | `diff(log(AU_M)) = au_g_m/100 + au_ecm_pac_m*(AU_M_O(-1)-log(AU_M(-1))) + au_m_pac_L1*(diff(log(AU_M(-1)))-au_g_m/100) + diff(AU_IAD_L) - AU_G_IAD + res_AU_M` | :3224; block `imports.mod` `AU_IMP_ECM` |
| target | `AU_M_O = res_AU_M_O + au_imp_tar_const + AU_IAD_L*au_m_abs + AU_RPM_NE_GAP*au_gamma_m_ne_w + AU_RPM_E_GAP*au_gamma_m_e_w + chi_m_cyc_w*AU_YHAT_NM_DEM(-1)` | :3227; block `AU_IMP_TARGET` |
| index | `AU_IAD_L` = weighted log sum of nine demand components + `res_AU_IAD_L` | :3230 |
| relative prices | `AU_RPM_NE_GAP = (AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L)/100`, same for `_E` (percent levels, visible /100, fraction) | :3236, :3239 |
| de-drifted index | `AU_IAD = diff(AU_IAD_L) - AU_G_IAD` | :3527 |

| parameter | compiled value | status | source |
|---|---|---|---|
| `au_ecm_pac_m` | 0.1515060431 | ESTIMATED (R89), t 3.59, T 124; t against the ported 0.048: +2.45 | `imports_block_report.txt:14-15` |
| `au_m_pac_L1` | 0.1454836544 | ESTIMATED (R89), t 2.21; t against the ported 0.0804: +0.99 | `imports_block_report.txt:16-17` |
| `au_g_m` | 0.5536810776 %/q | BGP rate (R69); enters the host as `/100` | `imports.m:108-112` |
| `au_imp_tar_const` | -0.5089133768 | ESTIMATED: the mean of log M less the rest of the target over 1995Q2..2026Q2 [scout: exact] | `imports.m:196-198` |
| `au_m_abs` | 1 | IMPOSED (principal, 2026-08-20); free estimate 1.0975 | `imports.m:8-11`, report :30 |
| `au_gamma_m_ne_w`, `au_gamma_m_e_w` | -0.7935240865, -0.0149917859 | DERIVED from ported values | `imports.m:117-118` |
| `chi_m_cyc_w` | 0.857633 | IMPOSED | `imports.mod` (parameter block) |

Estimation as shipped [stated, `imports.m:184-229`]: target constant by `dyn_ols` with every slope imposed; then OLS of
`y = dlog M - au_g_m/100 - (dIAD_L - AU_G_IAD)` on `[AU_M_O(-1) - log M(-1), dlog M(-1) - au_g_m/100]`, no constant, classical t. A
coefficient with |t| < 1.96 keeps its PORTED value (0.048, 0.0804) and the other is re-fitted conditional on it (`:215-220`).

Readers of `AU_M` and `AU_M_O` [stated, grep of the joint]:
- `AU_TB_GAP` :2831 reads the gap `AU_M_O - log(AU_M)` directly, times `AU_SHE_M`; `AU_TB_EFF` :2849 and `AU_NFA_GDP` :2843 follow
  (`au_theta_nfa` 0.0118);
- the GDP identity `AU_YER` :3665; `AU_Q_NM_DEM_L` :3533 (`au_w_m` 0.23, `au_phi_msub` 1); `AU_YHAT_DOM` :3563 (`au_ldsh_m` 0.2419);
  `AU_Q_DIV_L` :3614; `AU_MN_L` :3038; `AU_EN_M` :3785, `AU_YEN` :3788; the household terms-of-trade term :2513 and :2777 (`AU_M(-1)`).
- The host is not a PAC host: nothing is minted from the speeds (`imports_block_report.txt:6-8`). The same two parameters appear in
  `consumption_joint_mce.mod`, `_hyb.mod`, `_pf.mod` and are named in `auspac/model/pf_termpe.m` and `auspac/parity/phase_attribution.m`
  [stated, grep; how those two scripts use them: not read].
- Baseline: `res_AU_M_O` is set to the launch-window (12 q) mean distance of log M from the target, less the window mean of
  `AU_Y_GAP` plus YUP (`auspac_baseline.m:357-365` for the list; :376 `ybar`, :433 `ybar = ybar - yup`, :441-444 D, :465-466
  `D = D - ybar; af = D`, :472 `X0 += af*res_decay^t`), and
  `AU_G_IAD` is projected at the balanced-path rate (`:972-980`). On history `AU_G_IAD` is 0.0075 (`imports_block_report.txt:25`).

What the data show [scout unless marked]:
- The gap `AU_M_O - log M`: ADF(1) -2.52, ADF(4) -2.27 on the block range; -3.34, -2.93 to 2019Q4. Equal to E2 [stated,
  `research/audits_reviews/rdp_feedback_2026-12-02/evidence/emp/emp_reads.txt:35,38`; critical values -2.86 / -2.85 at T 126,
  -2.88 / -2.85 at T 100, `:6-10`].
- Yearly means of the gap: within +-0.05 from 1998 to 2019 (2018: -0.039, 2019: -0.032), then 2022: -0.092, 2024: -0.083, 2026: -0.111.
  Imports over the index rose 0.09 log points between 2019 and 2026; the relative-price leg explains 0.02 of it.
- The speed is not stable on the shipped target: the coefficient on (gap(-1) x after-2019) is -0.39, t -4.74. After 2019 there is no
  error correction left.
- Launch (2026Q2): gap -0.1184; 12-quarter mean -0.0913; so the re-based gap at launch is -0.0271 (imports 2.7 % above the re-based
  target). R127 recorded the same object as +0.0351 on the 09-27 vintage (`nonlinear_scope_2026-09-26/DECISIONS_2026-09-27.md:32`).

## 2 Candidates

Every number here is [scout] on the block's own rows (1995Q2..2026Q2, 124 ECM rows).

| | target | sample | joint OLS: speed (t), lag (t) | after the R89 two-step | t of the speed against 0.1515 | gap ADF(1) / ADF(4) | gap at launch |
|---|---|---|---|---|---|---|---|
| (a) shipped | as is | full | 0.1515 (3.59), 0.1455 (2.21) | 0.1515, 0.1455 | 0 | -2.52 / -2.27 | -0.118 |
| (b1) | as is, constant on the full sample | ECM to 2019Q4 | 0.3278 (6.08), 0.0971 (1.25) | 0.3319, 0.0804 | +3.27 | -3.34 / -2.93 (to 2019Q4) | -0.118 |
| (b2) | constant to 2019Q4 (-0.5222) | all to 2019Q4 | 0.2986 (5.18), 0.1544 (1.97) | 0.2986, 0.1544 | +2.55 | -3.34 / -2.93 (to 2019Q4) | -0.132 |
| (c) | `+ au_imp_tar_shift*AU_M_SHIFT`, a step from 2022Q1 (the least-squares date), shift +0.1044 | full | 0.2998 (5.35), 0.1059 (1.68) | 0.3037, 0.0804 | +2.64 | -4.00 / -3.97 (full sample) | -0.029 |

- **(b)** is the fit to 2019Q4. Two forms, because the brief does not say whether the constant is cut with the speed. (b1) leaves a
  constant fitted on a sample the speed is not fitted on, and its pre-2020 gap has mean +0.013. (b2) is the consistent form; its lag sits
  on the 1.96 line (1.97), so a data revision can flip the pair to (about 0.31, 0.0804).
- **(c)** is a level shift in the target. `AU_M_SHIFT` is 0 before the break and 1 from it; the projection holds it at 1.
- At the least-squares date 2022Q1 the speed is stable under (c): the after-2019 interaction has t -0.04 (shipped target: -4.74). The
  same step with the ECM cut at 2019Q4 gives 0.2895 (t 5.01), against (b2)'s 0.2986 [scout, one-off read in the scratchpad from the
  script's own functions; the probe re-reads it in S2]. **This holds at 2022Q1 and not across nearby dates** (next table).
- **Break-date fragility** [scout, `oe1_scout.py` lines 43-44; the date with the smallest sum of squares is 2022Q1, the date with the
  smallest ADF(1) is 2022Q3]:

| step from | delta | ADF(1) / ADF(4) | joint OLS: speed (t), lag (t) | after R89 | S3: after-2019 t |
|---|---|---|---|---|---|
| 2021Q3 | +0.0950 | -3.88 / -3.58 | 0.2995 (5.68), 0.1158 (1.87) | 0.3036, 0.0804 | +0.08 |
| 2021Q4 | +0.1008 | -3.75 / -3.92 | 0.3316 (6.16), 0.0979 (1.60) | 0.3343, 0.0804 | +1.67 |
| **2022Q1** (least squares) | +0.1044 | -4.00 / -3.97 | 0.2998 (5.35), 0.1059 (1.68) | 0.3037, 0.0804 | -0.04 |
| 2022Q2 | +0.1042 | -3.96 / -4.07 | 0.2856 (5.24), 0.1252 (2.00) | 0.2856, 0.1252 | -0.73 |
| **2022Q3** (smallest ADF) | +0.1041 | -4.41 / -4.01 | 0.2566 (4.75), 0.1311 (2.06) | 0.2566, 0.1311 | **-1.97** |
| 2022Q4 | +0.1009 | -4.23 / -4.31 | 0.2578 (5.04), 0.1371 (2.18) | 0.2578, 0.1371 | -1.78 |
| 2023Q1 | +0.0998 | -4.40 / -4.19 | 0.2369 (4.69), 0.1328 (2.08) | 0.2369, 0.1328 | **-2.48** |

  The step size is steady (0.095 to 0.104) and every date clears the gap test (below). The ECM is not steady: the lag's t crosses
  1.96 between 2022Q1 and 2022Q2, so R89 flips between holding the lag at its ported 0.0804 and adopting about 0.13, and the speed
  ranges from 0.24 to 0.33. S3 fails at 2022Q3 (just) and at 2023Q1. So "one speed of about 0.30 on all the data" is true at the
  least-squares date only. K10 (section 7) turns this into a pre-registered verdict.
- Rejected on the algebra of section 3, read by the probe only: a linear trend in the target (ADF -3.46 / -3.03, not growth neutral); a
  host intercept; the free index elasticity 1.0975 (ADF -3.26 / -2.71; closed by the principal's ruling of 2026-08-20, not reopened).
- A placebo step at 2012Q1 gives ADF -3.02 / -2.80 and leaves the instability (t -3.05): the instrument can fail.

**Which the data favour.** On the gap test, (c): it uses all the data and removes the launch gap. Each date rule is set against its
own critical value [scout, `oe1_scout.py:50-68`, 1,500 draws, T 125, seed 20261203, a driftless random walk with the date searched
over the same rows; fixed lags 1 and 4, not the probe's AIC lag]:

| rule | statistic used | ADF(1): stat, 5 %, 10 % | ADF(4): stat, 5 %, 10 % | at 5 % |
|---|---|---|---|---|
| A: the date of the smallest sum of squares, then ADF there (S1's rule) | 2022Q1 | -4.00, -3.85, -3.59 | -3.97, -3.69, -3.45 | clears |
| B: the smallest ADF over all dates | 2022Q3 (ADF(1)); ADF(4) at its own smallest-ADF date is at most -4.31 (2022Q4) | -4.41, -4.18, -3.89 | <= -4.31, -4.07, -3.82 | clears |

(The first revision set rule A's statistic, -4.00, against rule B's critical value, -4.18, and called it short at 5 %. That was a
mismatch of rules; under each rule's own value the step clears at 5 %. The probe's 20,000-draw values with the AIC lag decide.)
The reservation is no longer the test level. It is the ECM's dependence on the date (the table above and K10).

## 3 Algebra

Write m = log AU_M, M* = AU_M_O, g = `au_g_m/100` (au_g_m is %/q; the host is fraction/q: the visible `/100`), G = AU_G_IAD
(fraction/q, no bridge), lambda = `au_ecm_pac_m`, rho = `au_m_pac_L1`.

    host    dm(t) = g + lambda*(M*(t-1) - m(t-1)) + rho*(dm(t-1) - g) + (dIAD(t) - G(t)) + res
    target  M*(t) = c + 1*IAD(t) + gne*RPM_NE(t) + ge*RPM_E(t) + chi*YHAT(t-1)

All target terms are fraction class: `AU_IAD_L` is a log; the two price gaps carry their `/100`; `AU_YHAT_NM_DEM` is fraction.

**Growth neutrality as shipped.** On the balanced path dIAD = G = g*, relative prices and the demand gap are constant, so dM* = g*. With
g = g* the host gives (1 - rho)(dm - g*) = lambda*(M* - m). A constant gap needs dm = g*, hence gap = 0, for any lambda > 0 and rho < 1.
Changing the two speeds changes no long-run level. [g = projection G: `au_g_m` is `auspac_bgp_rate()` (`imports.m:108`), the projection
sets G from the same derived trend sum (`auspac_baseline.m:977-980`); equality to 1e-12 is asserted by the probe, not read by me.]

**An intercept a in the host.** dm = g + a + lambda*gap + ... On the balanced path dm = g* still holds (growth is neutral in the rate),
but the gap parks at gap* = -a/lambda. With E2's a = 0.00631 and lambda = 0.1515: gap* = -0.0416, imports 4.2 % above target for ever.
- It is the same model as a target constant raised by a/lambda: the intercept is a level statement, not a growth statement.
- `AU_TB_GAP` reads the gap (:2831): -100 x AU_SHE_M x (1 - exp(gap*)) = -100 x 0.2418 x 0.0408 = **-0.99 % of GDP**, permanent
  (AU_SHE_M 0.2418 at 2026Q2 [scout]). `AU_NFA_GDP` (:2843) integrates it against a leak of 0.0118 a quarter.
- So an intercept breaks the zero-gap steady state that every reader of the gap assumes. Not adopted in any form.

**What the intercept is** [scout]. On the block range mean dlog M = 0.01351 and mean dIAD = 0.00833; the host's built-in growth is
g + (dIAD - G) = 0.00554 + 0.00083. The dependent variable therefore has mean +0.0071 a quarter, while the gap has mean zero by
construction. Two parts:
- 0.0020 is a seam: on history G is 0.0075 (the reference model's rate) and g is 0.00554 (R69). With G set to g on history the intercept
  is 0.00435 (t 2.03).
- 0.0052 is import growth above index growth. The target carries it through the falling relative import price; the host's short run
  does not pass it through.
The intercept stays at 0.0062 to 0.0067 (t 2.8 to 3.4) under every target form in section 2, the step included. **A share term does not
remove it.** It bears on the lag only (0.1455 falls to 0.098, t 1.49, when a constant is allowed; E2). This row reports it and does not
act on it: the growth-neutral remedy is a short-run relative-price term, which is zero on the balanced path, and that is OE2's object.

**The shift term (c).** M*(t) = c + delta*SHIFT(t) + ..., SHIFT in {0, 1}, delta a log difference (fraction, no bridge). In projection
dSHIFT = 0, so dM* = g* and the zero-gap steady state is kept. A trend b*t gives dM* = g* + b for ever: the gap parks at b(1 - rho)/lambda
and imports over the index grow without bound, so no balanced path exists. A ramp is admissible only if it ends at a fixed date.

**Why (b) and (c) coincide in simulation.** The baseline sets the add-factor on `res_AU_M_O` to
af = mean over the window of (log M - target) - (mean over the window of `AU_Y_GAP` - YUP) (`auspac_baseline.m:376, :433, :441-444,
:465-466`), and carries it as af*res_decay^t (:472). Any change in the target that is constant over 2023Q3..2026Q2 (a new constant; a
step from 2022Q1, or from any date in K10's window, all before 2023Q3) moves af by the opposite amount, **provided** YUP, the window
(12, `AUSPAC_REBASE_WINDOW` unset) and res_decay (1, :308) are the same in both runs and `AU_Y_GAP`'s history is unchanged. The
data-only part of the launch gap, gap(2026Q2) less its 12-quarter mean, stays at -0.0271 and only (lambda, rho) differ. YUP is
re-calibrated by `run_unconditional.sh` after a change, so after recalibration af also moves by the change in YUP; the identity is read
before it (section 6). Corollary, the known trap: a Tier D edit of `au_imp_tar_const` alone would move the target without
moving D and read as a 10 % jump in imports. The target is therefore never edited in Tier D.

**Launch gap.** Raw gap at launch: (a) and (b1) -0.118, (b2) -0.132, (c) -0.029. Re-based gap, all candidates: -0.0271. Its half-life
falls from about 4.2 quarters to about 2.0, so no-shock imports fall 2.7 % sooner. Largest difference in the no-shock path:
about 0.7 % of imports near Q3 to Q5, about +0.15 % of GDP, gone by Q20 [inferred from the two decay rates and `au_w_m` 0.23].

## 4 Estimation probes

One MATLAB script, `tools/oe1_probe.m`, read-only, CWD = `auspac/blocks`, on a temporary copy of `../data/dbase_updated.mat` (the idiom
of `research/audits_reviews/rdp_feedback_2026-12-02/tools/emp_reads.m:14-24`, but the copy goes under `build/OE1/tmp/`, never the system
temp directory that `tempname()` with no argument uses; section 11.2). The file as the pilot leaves it is the block's frame for
these series: the self-check proves it.

- **Self-check (stop if it fails).** Reproduce `au_imp_tar_const` (mean over 1995Q2..2026Q2), `au_ecm_pac_m` and `au_m_pac_L1` against
  `auspac_model_object.json` to 1e-10; assert the dbase `AU_M_O` equals constant + the four target terms to 1e-12; assert
  `auspac_bgp_rate()` = `au_g_m`. (The block report prints the range as 1995Q1..2026Q2; the fitted target starts 1995Q2 [scout].)
- **S1, stationarity (the statistic that decides).** ADF with a constant on the gap; lag by AIC on the common sample, at most 6
  (`emp_reads.m` `adf_aic`); ADF(1) and ADF(4) printed beside it.
  - (a), (b): the gap on its own sample. Critical value: Monte Carlo under a random walk, 20,000 draws, same T and lag rule (`mc_cv`
    kind 'c').
  - (c): rule A (decides). Break date = the date minimising the sum of squared residuals of the levels regression of
    (log M - other target terms) on a constant and the step, over dates from row 20 to row T-12 of the block range. Critical value:
    the same procedure (date search, then AIC lag) on simulated random walks, T 125, 20,000 draws, seed fixed. Pass = rule A's
    statistic below rule A's 5 % value.
  - (c): rule B (second read). Date = the smallest ADF (AIC lag) over the same dates; its statistic is set against **its own**
    simulated 5 % value (the same draws, the date chosen by smallest ADF), never against rule A's. Both lines are printed with the
    statistic, the rule's 5 % and 10 % values and PASS/FAIL. A rule-A statistic is never compared with a rule-B value or the reverse.
- **S2, speeds.** For (a), (b1), (b2), (c): the joint OLS of `imports.m:209-213`, classical t (the block's convention) with Newey-West(4)
  beside it; the R89 two-step exactly as `:215-220`; T; for each adopted coefficient the t against zero and **the t against the value it
  replaces** (0.1515060431 and 0.1454836544), and against the ported anchors.
- **S2d, the date set (c only).** Let A = rule A's date and B = rule B's date. The date set is {A-2, ..., A+2} united with
  {B-2, ..., B+2} (on the scout: 2021Q3 to 2023Q1, seven dates). At every date in the set print: delta; ADF(1), ADF(4) and the AIC
  ADF; the joint OLS (speed, lag, t); the R89 pair and which coefficient R89 held; S3's t. Assert every date in the set is at most
  2023Q2, the quarter before the 12-quarter launch window (if one is later, the step is not constant over the window and section 3's
  identity changes: print `IDENTITY: STEP INSIDE THE WINDOW`). **Amended 2026-12-03 (provisional decision of the main session, section 11.1):**
  do not stop; read the in-window dates too, mark them, and count any in-window date as a K10 FIRE. (The original stop survives as
  `OE1_WINDOW=stop`.) Print one summary line:
  `K10: <PASS|FIRES> s3_fail=<dates> r89_form=<held at ... ; adopted at ...> speed_range=<min>..<max> inwin=<dates|none>`.
- **S3, stability (c only).** t on gap(-1) x (date after 2019Q4) added to the (c) ECM, at A (the K2 read) and at every date of S2d
  (the K10 read). Pass = |t| < 1.96.
- **S4, the shift.** delta with a Newey-West(8) standard error, printed as a scale only (a levels regression on trending series).
- **S5, reads that decide nothing.** The intercept under each form; the seam read (G set to g on history); a short-run term in the
  change of (M* - c - IAD); the free index elasticity; the free non-energy price elasticity; the ECM excluding 2020-21; the launch gap,
  its 12-quarter mean and their difference under each form.
- **Controls inside the probe.** The placebo step at 2012Q1 must fail S1 and S3. A simulated stationary AR(1) of coefficient 0.83 with
  a planted step of +0.10 at row 108 of 125 must be dated within four quarters and pass S1 in at least 80 % of 2,000 draws; if not, the
  test has no power here and the verdict line says so.

## 5 Predictions

Basis: RVT6 [stated], the pair (0.3278, 0.0971) on record 547db798bba7, against its own null. The candidates' pairs lie at 0.85 to 1.02
of RVT6's change in the speed. Record cells from `auspac/probes/class_table_report.txt` (b7e77fdc54fb); long-run values from
`rdp_review_rows_2026-12-02/evidence/NULL_dev_RDRL1.out`. Every shock reaches the import host through the index or the gap, so none is
"not reached"; arms not listed are predicted to move by less than 5 % of their cell. Cells of a listed arm that the table does not list
are not predicted: they are reported from the panel diff and not scored (RVT6 moved several, for example eps_s dwellings and policy
rate, eps_wdr unemployment, MCE eps_i unemployment).
The bands are for the rule-A (c) pair and for (b2), both at 0.83 to 0.86 of RVT6's change in the speed. The rule-B (c) pair
(scout 0.2566, 0.1311) sits at about 0.60 of it with a lag close to the shipped 0.1455: its moves are predicted at 0.5 to 0.75 of the
rule-A pair's, and are reported, not scored against these bands [inferred].

| arm | cell | record R0 | predicted R0 | record MCE | predicted MCE |
|---|---|---|---|---|---|
| eps_s, 10 % appreciation | imports, peak % | +2.10 | +2.9 to +3.5 (range ends at 1.2) | +1.98 | +2.8 to +3.3 |
| | GDP, trough % | -1.17 | -1.45 to -1.70 (**leaves** -1.42..-0.3) | -1.19 | -1.50 to -1.75 |
| | unemployment, peak pp | +0.51 | +0.62 to +0.72 | +0.85 | +0.98 to +1.15 |
| | consumption %; CPI year-ended pp | -0.34; -0.71 | -0.40 to -0.48; -0.80 to -0.88 | -0.38; -0.84 | -0.48 to -0.58; -0.95 to -1.02 |
| | NFA, % of GDP at Q200 (R0) | -2.15 | -1.95 to -2.35 | not read at T 100 | not read |
| eps_wdr, world demand +1 % | GDP at Q4, % | +0.040 | +0.032 to +0.040 (range starts 0.105) | +0.045 | +0.036 to +0.045 |
| | imports at Q160, % | +0.285 | +0.27 to +0.30 | +0.324 | +0.31 to +0.34 |
| | NFA (report row) | +2.77 at Q200 on the UFF1 report | within 0.15 of the null's value | same | same |
| eps_i, +100 bp | imports, trough % | -0.40 | -0.40 to -0.47 | -0.31 | -0.31 to -0.37 |
| | GDP, trough % | -0.34 | -0.32 to -0.36 | -0.33 | -0.31 to -0.36 |
| | NFA at Q200 (R0) | +0.47 | +0.40 to +0.55 | not read | not read |
| eps_g | imports, peak %; GDP, peak % | +1.01; +1.23 | +1.10 to +1.22; +1.15 to +1.24 | +0.74; +1.18 | +0.85 to +0.95; +1.10 to +1.19 |
| eps_tot_perm | unemployment, peak pp | +0.10 on 547db | up by 20 to 35 % | +0.08 on 547db | up by 50 to 80 % |
| eps_pQ_nm | imports | | 5 to 20 % larger in magnitude (RVT6: -0.2082 -> -0.2335, +12 %) | | **15 to 30 % smaller** in magnitude (RVT6: -0.1363 -> -0.1063, -22 %) |
| eps_pQ_nm | policy rate | | within 15 % | | within 15 % |
| eps_eff_bar | imports; policy rate | | within 15 % | | imports within 15 %; policy rate 5 to 20 % smaller (RVT6: -0.0947 -> -0.0822, -13 %) |
| eps_pop_bar | imports; policy rate; CPI year-ended | | within 15 % | | within 15 %; CPI year-ended 5 to 18 % smaller (RVT6: -0.1808 -> -0.1604, -11 %) |
| eps_c, eps_pibar_au, eps_ustar, eps_tp | all cells | | no cell flagged (none was in RVT6) | | none flagged |

- **Sign legs on +100 bp:** unchanged in R0 and MCE (exchange rate appreciates, unemployment rises, GDP, consumption and CPI fall).
- **Peak-statistic flips to expect** (the panel diff will print SIGN): MCE eps_tot_perm CPI year-ended, MCE eps_wdr CPI (year-ended and
  quarterly), R0 eps_wdr policy rate; RVT6 flagged all of them. Only MCE eps_wdr CPI is a K7 cell; it is exempt only because it is
  predicted to pass K7's numeric test, not by being on this list. K7's test applied to the control pair RVT0 -> RVT6 (547db798bba7):
  MCE eps_wdr CPI year-ended at the null's peak quarter Q6 is +0.0189 -> +0.0113 (same sign), its Q1-Q8 mean +0.0092 -> +0.0051; no
  K7 cell fails [my read of `RVT0_paths.txt` (first panel) and `RVT6_paths.txt`]. **The nearest case:** R0 eps_i imports, Q1-Q8 mean
  -0.0504 -> +0.0090, opposite sign and under the 0.02 floor. Predicted for the rule-A pair: -0.01 to +0.015 (pass); at +0.02 or more
  it is a K7 kill as written.
- **Long run:** no steady-state level moves (section 3). No R0 row newly fails at Q200: RVT6 and its null RVT0 both had 15 fails, the
  same rows [stated, `RVT0.out`, `RVT6.out`]. On b7e77fdc54fb the null has 12 fails over 18 arms, 36 ABSENT
  [stated, `NULL_dev_RDRL1.out:7`]. The rows nearest their tolerance are eps_s `AU_M` (-0.0074 against 0.01 on the UFF1 report), eps_s
  `AU_HH_COR` and `AU_RW_L` (they fail on 547db at -0.0106 and +0.0112, pass on b7e77; RVT6 moved both toward a pass).
- **K10:** predicted to FIRE (section 2's table: S3 fails at 2022Q3 and 2023Q1; R89 holds the lag at three dates and adopts it at four).
  Then the verdict is FOR THE PRINCIPAL, with the pairs side by side.
- **Walls:** W1, W2, W3e unchanged. The host's own root moves from about 0.85 to about 0.70 and no forward host is edited [inferred].
- **HY:** not measured before the landing battery. Predicted as R0 (the class table's HY import cells track R0 within 5 %).
- **Comparison ranges:** eps_s imports moves further out; eps_s GDP is predicted to leave its range in all three regimes; eps_wdr GDP
  moves slightly further below. These are warnings: re-verified, disclosed with the mechanism (the price elasticity -0.79 meeting a speed
  twice as fast), not tuned.

## 6 Controls

- **Null:** `DEV_MCE=1` with no edit on b7e77fdc54fb, all 18 long-run arms (`DEV_LR_ARMS` = the list of
  `rdp_review_rows_2026-12-02/tools/rv_queue1.sh:15`), `DEV_PATHS` to its own file. 0 cells must move; its long-run list is the
  "before" for clause 4 of the adoption rule, and its paths are the "before" for K7. A patch is compared with this null, never with the
  record report. Its long-run line must read `over 18 arms` [stated format, `NULL_dev_RDRL1.out:7`]; its ABSENT count is the one every
  T1 long-run line must repeat.
- **Planted, positive:** the RVT6 pair (0.3278, 0.0971) as one sweep variant. It must move eps_s R0 imports by a factor of 1.4 to 1.7
  and GDP by 1.25 to 1.5. If not, the instrument or the new record differs from RVT6 and the bands of section 5 are void.
- **Planted, identity** (run W1, **read before `run_unconditional.sh`**, so YUP is the record's). `tools/oe1_identity.m` calls
  `auspac_baseline` once on the live tree and once on the W1 workspace, each with `AUSPAC_RES_CARRY=rebase`, the record's YUP, NADD
  and MUP passed in the environment (read from the live `auspac/parity/rebase_calibration.txt`, never typed), `AUSPAC_REBASE_WINDOW`
  unset and `AUSPAC_RES_DECAY` unset. It asserts from the returned `desc` that res_decay = 1 and the window is 12
  (`auspac_baseline.m:308, :332`; the rebase window defaults to it, :369; `desc` carries both, :1306) and prints, at `%.12f`, the Q1 value of the `res_AU_M_O`
  column of the returned exogenous path (= af when res_decay = 1, :472) and of every other row of the re-base list (:357-365); the path is `innov0`, built from X0 at :1074. Pass:
  (i) af(workspace) - af(live) = -(change in `au_imp_tar_const` + delta) to 1e-10, with the two values read from the two compiled
  joints; (ii) every other row's af identical to 1e-12 (so `AU_Y_GAP`'s window mean and YUP did not move); (iii) the data-only launch
  gap, gap(2026Q2) less its 12-quarter mean, computed from each tree's dbase, equal in both to 1e-10 (scout: -0.0271). The printed
  `AU_M D = ...` line of `auspac_baseline` is four decimals and is not used for the 1e-10 test. After `run_unconditional.sh` YUP moves
  and af moves with it; that is not read as a failure. This control is what makes Tier D on the speeds a full read of (c).
- **Probe controls:** section 4 (placebo date; planted step; self-check).

## 7 Kill clauses

DESIGN.md's adoption rule, clauses 1 to 6, applies as written. This row's own:

- **K1.** S1 decides between the forms, on rule A against rule A's own simulated values. (c) below its 5 % value: (c) is the
  candidate. Between 5 % and 10 %: verdict FOR THE PRINCIPAL, with (b2) and (c) set side by side. Not below 10 %: (c) NOT ADOPTED. If
  rule B, against its own values, gives a different 5 % verdict from rule A's, (c) is FOR THE PRINCIPAL and the memo prints both lines.
- **K2.** (c) also needs S3 at rule A's date (|t| < 1.96) and the planted-step control at 80 %.
- **K3.** (b) is a fallback only. The register's own reading is that "the sample cut conflicts with R272" (§1.-1236, register line 638),
  so (b1) or (b2) can be carried only as FOR THE PRINCIPAL, never as a provisional adoption. (b1) is not offered at all if (b2) passes.
- **K4.** R89 as coded: a coefficient is adopted only at |t| >= 1.96 in the adopted form; otherwise it keeps its ported value. No pair
  is typed by hand: the landing reads what `imports.m` prints.
- **K5, R127's test.** The no-shock R0 path of GDP must not differ from the record's by more than 0.5 % at any quarter to Q40 (the
  size that closed NL4-E4a), after recalibration. Over 0.5 %: FOR THE PRINCIPAL. Reported either way with imports and the trade gap.
- **K6.** No host intercept and no trend in the target, whatever the probe prints (section 3).
- **K7, a sign change on a path, defined on the `DEV_PATHS` files before the run.** Cells: shocks eps_i, eps_s, eps_wdr; legs
  `gdp_pct`, `imports_pct`, `unemployment_rate_pp`, `cpi_inflation_yy_pp`, `cpi_inflation_qtr_pp`; regimes R0 and MCE (30 cells).
  For each cell take the null's path x (T0's file) and the candidate's path y (its T1 file) on the grid both carry (Q1, 2, 3, 4, 6, 8,
  12, 16, 20, 24, 32, 40, 60, 80; `auspac/probes/dev_panel.m:91`). Let q* = the grid quarter of the null's largest |x|, and
  C8 = the mean of the grid values Q1, Q2, Q3, Q4, Q6, Q8. **Kill** if (i) y(q*) has the opposite sign to x(q*) and |y(q*)| >= 0.02, or
  (ii) C8(y) has the opposite sign to C8(x) and |C8(y)| >= 0.02. The floor 0.02 is in the leg's own unit (% for GDP and imports, pp
  for unemployment and CPI), fixed now: it is half of the smallest GDP response in the cell set (eps_wdr, +0.039 % at Q4) and about
  the size of eps_wdr's whole CPI response. A SIGN in the panel diff that passes (i) and (ii) is a peak-statistic flip: reported, not a
  kill. Applies to the candidate pairs (rule-A and rule-B (c), (b2)); the planted RVT6 pair is a control. Calibrated on the control
  pair RVT0 -> RVT6: no kill; nearest R0 eps_i imports C8 -0.0504 -> +0.0090 (section 5). The adjudication prints all 30 cells with
  q*, x(q*), y(q*), C8(x), C8(y).
- **K8.** The identity control of section 6, read before `run_unconditional.sh` at the record's YUP, failing on (i), (ii) or (iii) is a
  stop: the build is wrong, not the candidate. Read after recalibration it is not a test (YUP moves af).
- **K9.** A break date that moves by more than four quarters when the last four quarters are dropped: (c) is FOR THE PRINCIPAL.
  (Scout: 2022Q1 either way.)
- **K10, the date set** (S2d). If S3 fails (|t| >= 1.96) at any date of the set, or the R89 form differs across the set (the lag held
  at its ported value at some dates and adopted at others, or the same for the speed), or (amended 2026-12-03, section 11.1) any date of
  the set lies inside the 12-quarter launch window, (c) is FOR THE PRINCIPAL, with every date's
  pair, S3 t and ADF set side by side and the Tier D sizes of the rule-A and rule-B pairs (T1a, T1b). It is not adopted provisionally
  then, whatever K1 says. Predicted to fire (section 2). If K10 passes, the rule-A pair is the candidate and the rule-B read is
  reported only.

Comparison-range exits (section 5) do not kill. The memo must list each cell that leaves a range and say that OE2 reads the price
elasticity that produces them.

## 8 Rulings touched

- **R89** (§1.-579): "Speeds, lags and belief companions are re-estimated block by block on the twin's own composite targets ...; theory
  targets stay IMPOSED with their source; an insignificant estimate keeps the imposed family value (IG7e's rule, disclosed); a
  significant estimate is never overridden." Test carried: |t| >= 1.96 in the equation's own form (K4). Not reopened; applied.
- **Row E1-m** (§1.-603): "Conditional on its held EC speed, the import host's lag is not significant (0.124, t 1.77); production's
  0.0804 stays". It is the two-step this row re-runs; under (b1) and (c) the lag returns to 0.0804.
- **R127** (§1.-663; `DECISIONS_2026-09-27.md:32`): "CLOSED for this programme. Its launch rebase moves the no-shock baseline by about
  0.5 % of GDP, and its history moves are 9x the named-risk bound. ... The imports launch window-versus-launch gap (+0.0351 log) is
  recorded as a load-bearing feature of the record's baseline." Test carried: the size of the no-shock baseline move (K5). This row does
  not change the re-base; it changes how fast the recorded gap closes.
- **R272** (§1.-900): "We need to keep all history as actual data that corresponds to what we want the model to use, not proxies. If the
  model doesn't work on the actual data, calibrate coefs or rework specs using dummies/trends." Test carried: no history series is
  replaced; the remedy is a dummy in the specification. (c) is that remedy; (b) is what K3 holds back.
- **R201** (§1.-772): "KEEP-AND-DISCLOSE every ported EC speed the AU data reject". Not reopened: the import speed is already estimated.
- **R69** (§1.-464): `au_g_*` are the recent-window trend drift. Not reopened; section 3's seam is a reported consequence on history.
- **The unit elasticity** (principal, 2026-08-20, as recorded at `imports.m:8-11`): not reopened; I did not find its register entry.
- **§1.-1236, D11**: option (a) kept on 12-02; "(b) against (c) is the principal's" ("research/open project issues.md" line 638, in
  §1.-1236). D11's analysis is `research/audits_reviews/rdp_feedback_2026-12-02/RULINGS_MEMO.md:366-383`.
- **§1.-544** (the world-demand response; cited at DESIGN.md:35): not reopened and not read by me.

## 9 Run list

| id | kind | min | what it settles |
|---|---|---|---|
Every Tier D call below is its own `run_dev.sh` call with one `DEV_SET` (no `DEV_SWEEP`): `run_dev.sh:87-97` runs the long-run mini after
every sweep variant, and every variant would append to one `DEV_PATHS` file with no variant label (`dev_panel.m:89-93`). ARMS = the 18
arms of `rdp_review_rows_2026-12-02/tools/rv_queue1.sh:15`, passed as `DEV_LR_ARMS` (the default is four arms, `run_dev.sh:57`).

| id | kind | min | what it settles |
|---|---|---|---|
| OE1-P1 | PROBE | 12 | `oe1_probe.m`: self-check, S1 to S5 with S2d, rule A's and rule B's simulated values (20,000 draws each), the probe controls. Fixes the form (K1, K2, K9, K10) and the pairs: rule-A (c), rule-B (c), (b2). |
| OE1-T0 | TIER_D_MCE | 8 | The null on b7e77fdc54fb: `DEV_MCE=1`, no edit, `DEV_LR_ARMS`=ARMS, `DEV_PATHS=evidence/OE1_T0_paths.txt`. The "before" for clause 4 (18 arms) and for K7 (paths). |
| OE1-T1a | TIER_D_MCE | 8 | The rule-A (c) pair: `DEV_MCE=1 DEV_SET="au_ecm_pac_m=..,au_m_pac_L1=.."` from P1, `DEV_LR_ARMS`=ARMS, own `DEV_PATHS`. Section 5; K7; clause 4 at Q200. |
| OE1-T1b | TIER_D_MCE | 8 | The rule-B (c) pair, the same way (skipped, and said so, if P1 prints the same pair as rule A's). K10's side-by-side size. |
| OE1-T1c | TIER_D_MCE | 8 | The (b2) pair, the same way (K3: for the principal only). |
| OE1-T1d | TIER_D_MCE | 6 | The planted RVT6 pair (0.3278, 0.0971), `DEV_SKIP_LR=1`, own `DEV_PATHS`. Section 6's positive control. |
| OE1-T2 | TIER_D | 6 each | Always run (clause 4's Q400 read): `MINI_T=400`, `DEV_LR_ARMS`=ARMS, R0 (`run_dev.sh` phase 1; `MINI_T` reaches `run_mini.sh:54` through the environment [inferred]): T2-null (no edit), T2a (rule-A pair), T2b (rule-B pair, if run in T1). Compare each pair with T2-null by `close_out_2026-11-13/tools/a3/lr_diff.py`; T2-null against the record's `RDRL1_q400_R0_report.txt` (6 FAIL, 36 ABSENT, 18 arms) is a sanity read only. |
| OE1-W1 | WORKSPACE_PILOT | 40 | The rule-A (c) form applied in `~/AUSPAC_devws` (also when K10 fires: the principal needs its walls): pilot and gate; **the identity control (`oe1_identity.m`, section 6) before recalibration**; `run_unconditional.sh` and Check RC; the R0 + MCE panel against the cached record; `run_pf_gates_only` (W1, W2, W3e). Clauses 2 and 3. The rule-B pair is not taken through W1; the memo says so. |
| OE1-N1 | PROBE | 4 | `oe1_noshock.m` on the live tree and on the W1 workspace: the no-shock R0 paths to Q40 and their difference (K5). |

**Asserted before clause 4 or K7 is scored** (the adjudication prints each as a line): T0 and each of T1a to T1c carry `record dev panel
CACHED` (so each paths file holds one panel; assert its line count equals T0's), and a long-run line reading `over 18 arms x 3 regimes`
with the same ABSENT count as T0's (36 on the null of 12-02); each T2 mini log's header reads `T    : 400` and lists the 18 arms
(`run_mini.sh` header format, as `RDRL1_q400_R0.log:3-5`). A line that does not match voids that read; it is not scored as a pass.

Total about 112 minutes (P1 12, T0 8, T1 30, T2 18, W1 40, N1 4). HY and the 18-arm read on the re-estimated model are the landing
battery's.

## 10 Files the coder must produce

All under `research/model_build/programmes/open_economy_beliefs_2026-12-03/`. Nothing in `auspac/` is edited before LAND.

- `tools/oe1_probe.m`: section 4. Writes `evidence/OE1_probe.txt`; last line
  `OE1 PROBE: DONE form=<c|b2|none> verdict=<CANDIDATE|FOR_THE_PRINCIPAL|NOT_ADOPTED> dateA=<q> pairA=<speed>,<lag> dateB=<q> pairB=<speed>,<lag> pairB2=<speed>,<lag> k10=<PASS|FIRES>`.
  Copies the `adf`, `adf_aic`, `ols_nw`, `mc_cv` functions of `research/audits_reviews/rdp_feedback_2026-12-02/tools/emp_reads.m` and
  adds the break-date search to `mc_cv`, with both date rules computed on the same draws. `checkcode` before it runs.
- `tools/oe1_queue.sh`: P1, T0, T1a to T1d, T2 in order, each Tier D call as its own `run_dev.sh` call (section 9); one MATLAB at a time
  (`pgrep -f 'MATLAB_R2026[a]'` guard), `caffeinate -ims`, `pmset -g batt` checked; reads the pairs from P1's last line, never typed;
  copies `$WS/auspac/probes/lr_neutrality_report.txt` to `evidence/<id>_lr_report.txt` after each call (the `rv_queue1.sh:19` idiom);
  writes `evidence/OE1_K7.txt` (section 7's 30-cell table) and the section 9 assertions.
- `tools/oe1_identity.m`: section 6's identity control; last line `OE1 IDENTITY: <PASS|FAIL> daf=<..> expected=<..> others_max=<..> launch_gap=<..>,<..>`.
- `tools/apply_OE1c.py <tree root>`: the (c) form. Anchors, each asserted exactly once:
  - `imports.mod`: the `var`/`varexo` and `parameters` declarations (add `AU_M_SHIFT`, `au_imp_tar_shift`); the target line
    `AU_M_tmp = au_imp_tar_const + au_m_abs*AU_IAD_L + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP`;
  - `imports.m`: `dbase.AU_M_tmp = log(dbase.AU_M);` (build the 0/1 series after it; the date is one named constant with an assert that
    the least-squares date on the block range equals it); `{{'au_imp_tar_const', 'au_m_abs'}}` (:184); `{{'au_imp_tar_const'}}, rangeOLS);`
    (:196-197); the report line `'au_imp_tar_const', pval('au_imp_tar_const'));` (:323); the cherrypick list (:356).
  - After the pilot: assert `AU_M_SHIFT` is an exogenous of the joint, is 1 on every projection quarter, and that the identity control holds.
- `tools/apply_OE1b.py <tree root>`: the (b2) form, built but run only if K1 sends the row there. Anchors: `rangeOLS = max(dbase.dates(ok(1)),
  dates('1995Q1')):dbase.dates(ok(end));` (:31) and the ECM rows (:209-212). It must still write `AU_M_O` on the full range.
- `tools/oe1_w1.sh`: the pattern of `rdp_review_rows_2026-12-02/tools/rv_post.sh` part P2 with the apply script, then `oe1_identity.m`
  (stop on FAIL, K8), then `run_unconditional.sh` and Check RC, before the panel.
- `tools/oe1_noshock.m`: K5. `tools/oe1_scout.py` exists (the analyst's read; not evidence).
- Traps for the build:
  - a new term in the target equation: grep every tool that rewrites or zeroes the `AU_M_O` equation by pattern (`auspac/probes`,
    `auspac/scenario`, `auspac/aux`, `auspac/parity`, `auspac/model/*.m`) and list the hits in the apply script's header;
  - `make_provenance_table.py` rewrites its pin unless called with `--check`;
  - a new exogenous and a new parameter move Check I counts, `param_shadow_pin.txt` and `coverage_map_pin.txt` (LAND, not this stage).

## What I could not determine

- What caused the 2022 level shift. The dbase has one import volume; a goods and services split is not in the block.
- The 5 % critical values of the search as run with the AIC lag (mine are 1,500-draw reads with fixed lags 1 and 4, both rules).
- Whether `dyn_ols` writes the fitted `AU_M_O` outside a shortened range (it matters only for (b2); the apply script must assert it).
- How `pf_termpe.m` and `phase_attribution.m` use the two speeds; how an unlisted exogenous level is projected (comment at `auspac_baseline.m:14` read, not the code).
- Whether a workspace null at Q400 reproduces the live record's Q400 report (`RDRL1_q400_R0_report.txt`: 6 FAIL); anything in HY; the
  record's own dev-panel cells (section 5 uses the class table's).

## 11 Verifier findings not accepted

None rejected. Each of the six was checked against the source and the spec revised in place:
1. 18 arms: accepted [stated, `run_dev.sh:57`, `:87-97`; `dev_panel.m:89-93`]. Section 9 now runs one `run_dev.sh` call per pair with
   the 18-arm list, T2 always, and the adjudication asserts `over 18 arms` and T0's ABSENT count before clause 4 is scored.
2. Test level and fragility: accepted, with one correction of fact. The verifier read that the 1,500-draw simulation was not in
   `oe1_scout.py`; revision 2 of the script carries it (`oe1_scout.py:50-68`) and prints rule A 5 % -3.85 / -3.69 and rule B 5 %
   -4.18 / -4.07 on my re-run of 2026-12-03 (the first revision's -4.09 for rule B at lag 4 is replaced by the printed -4.07). The
   date-set numbers the verifier quotes reproduce exactly (2022Q3: 0.2566, 0.1311, S3 t -1.97). Section 2, S1, S2d, S3, K1, K2 and the
   new K10 carry the fix; T1b runs the rule-B pair.
3. K7: accepted. The numeric test (null's peak quarter, Q1-Q8 mean, floor 0.02) is fixed in section 7 and calibrated on the control
   pair RVT0 -> RVT6, where it kills nothing and leaves the flagged eps_wdr CPI flips as peak-statistic flips.
4. Identity control: accepted [stated, `auspac_baseline.m:376, :433, :465-466, :472`]. The control is now on af at the record's YUP,
   before `run_unconditional.sh`, with res_decay 1 and window 12 asserted; the printed `D =` line (four decimals) is not used for 1e-10.
5. eps_pQ_nm band: accepted [stated, `RVT6.out`]; the MCE imports cell, the MCE eps_eff_bar policy-rate cell and the MCE eps_pop_bar
   CPI cell (-11 % in RVT6, which the first revision missed) are now stated on their own.
6. Paths: accepted [stated, `ls`]; every `rdp_feedback_2026-12-02` path is now `research/audits_reviews/rdp_feedback_2026-12-02/...`,
   and the quote "(b) against (c) is the principal's" is cited to "research/open project issues.md" line 638 (§1.-1236).

### 11.1 Amendments of 2026-12-03 (fix round after the build read; provisional decisions of the main session)

The build read (`evidence/wf1_result.json`, rows[key=OE1].build_findings 1) found that S2d's stop was certain on the data, not on the draws:
rule B's smallest AIC-lag ADF is at 2023Q2 (-5.02, p 2), which is row T-12, the last date the search allows, so {B-2..B+2} contains 2023Q3
and 2023Q4, inside the launch window [stated by the verifier's read-only recomputation; reproduced by the coder's Octave self-test and by the
fix round's Octave self-test of the edited probe, 200 draws, `build/OE1/tmp/test_report.txt`, arithmetic only]. The spec was wrong in two places:
it assumed rule B's date was 2022Q3 (from an ADF(1) read), and its stop would have left the row without a token. The main session decided,
under the principal's "land under provisional rulings":
1. S2d runs in report mode (`OE1_WINDOW=report`, the default of the probe and of `oe1_queue.sh`): the in-window dates are read and marked and
   the probe continues to its token. `OE1_WINDOW=stop` keeps the original stop and is now checked before the simulations.
2. A date of the set inside the launch window makes K10 FIRE, so (c) is FOR THE PRINCIPAL and is not adopted provisionally (K10 above).
   The token gains `inwin=<q,q|none>`; beside the K10 line the probe prints, as a report that decides nothing, K10's read on the dates
   outside the window only.
3. Consequences the memo must carry: rule B's date sits on the search boundary; K10's `s3_fail` and `r89_form` include the two in-window
   dates; the T1b pair is rule B's at 2023Q2 (about 0.2297, 0.1369 in the self-test), not (0.2566, 0.1311) at 2022Q3, so section 5's
   "rule-B at about 0.60 of RVT6" scaling is void and T1b is reported, not scored. Section 2's rule-B column (2022Q3) is superseded by
   the probe's read; it is left as written as the record of what the scout assumed.
Build findings 2 to 5 (relative standalone paths, the stale pilot gate report, K8 (ii)'s bit-for-bit assumption, checkcode outside
`caffeinate`) concern the build, not the spec, and are fixed or read in `build/OE1/` (RUNLIST "Fix round"). K8's 1e-12 bar on leg (ii) is
NOT relaxed: the build only adds a `fail=` field and a diagnostic of the parameters the pilot moved outside the imports block.

### 11.2 Amendment of 2026-12-03 (second fix round, after the independent build read's STOP)

Section 4 said "a temporary copy ... (the idiom of `emp_reads.m:14-24`)", and that idiom's `tempname()` writes to the system temp directory,
which the programme's hard limits forbid. Section 4 now places the copy under `build/OE1/tmp/`; `oe1_probe.m` does so
(`tempname(fullfile(here,'tmp'))`, `onCleanup` delete kept). The other findings of that read (a stale-T1b guard in the queue, the W1-3
parameter list reading only the parameter section, the `OE1_WINDOW=<the decision>` placeholder in `runs/QUEUE.md`, a token hazard in
`run_dev.sh` phase 1) concern the build or the queue, not the spec (RUNLIST "Second fix round").
