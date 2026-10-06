# SESSION REPORT — Long-horizon items 4.1 + 4.2 (2026-07-25)

**Scope:** NEXT_STEPS register items 4.1 (fraction-class native re-estimation, B13) and
4.2 (capital-share reconciliation, D25). Executed as a multi-stream session: design streams
(A1 sigma_q, A2 kappa_w/Leg D), a master edit plan (A3), implementation streams (bridges,
pruning, docs), a full gate battery, and this final verification pass.

**Tree state: DIRTY, deliberately.** No commits were made — the human commits. 21 tracked
files modified + 3 untracked additions (manifest in §6). Verified against HEAD `0943d68`.

Evidence tags: `[stated]` = directly in code/output on this tree; `[inferred]` = reasonable
read; `[assumed-absent]` = flagged because nothing addresses it.

---

## 1. Item 4.1 — Fraction-class native re-estimation (B13)

### 1.1 Phase 1: Taylor-rule seam bridges — LANDED

Both cross-class seams in the policy block are now NATIVE with explicit ×100 bridges
`[stated]`:

- `beta_u = 0.644` (was literal 64.4); Taylor rule now reads
  `beta_u * (100*u_gap(-1))` (au_pac.mod L2179).
- `beta_u_belief = 0.099` (was literal 9.90); belief policy rule now reads
  `beta_u_belief*(100*b_u_gap)` (au_pac.mod L1949).

These are algebraic identities, IEEE-exact: `0.644*100 == 64.4` and `0.099*100 == 9.90`
both TRUE in double precision (asserted in MATLAB at edit time by the implementing stream;
independently re-verified in this pass) `[stated]`. Consequence: **zero numerical change
anywhere** — `check_bk_var_report.txt` regenerated bit-identical to the committed baseline
(`git diff` empty) `[stated]`, and `CURRENT_IRF_PINS.txt` is untouched after a full
`repin_irf` run (`git diff` = 0 lines, header included) `[stated]`.

Audit-trail comments at both calibrations record the full history (B1 percent-derived
0.644 → seam-riding ~1/100 strength → M2 rescale to 64.4 → B13 Phase 1 visible bridge)
`[stated]`. The shock-block units-doctrine note (au_pac.mod ~L4245) carries a dated
UPDATE paragraph describing the change `[stated]`.

### 1.2 Phase 2: kappa_pi_belief — ADJUDICATED-DEFERRED

The A3 plan established the in-equation bridge would be a no-regen identity (B13's
regen-cascade claim was wrong) `[stated in A3]`, but `kappa_pi_belief = 5.1182` is
guard-pinned by `check_belief_sync.m` Tier 1a to the frozen companion vintage
(`aux_consumption.mod` kappa_pi — insulated belief-VAR generator, no-touch) `[stated]`.
Literal UNCHANGED; only its comment and the doctrine note were upgraded. Re-express only
inside the next deliberate belief regen.

### 1.3 Phase 3: sigma_q — CLOSED with a KEEP verdict (value stays 0.0042)

The owed IV/SVAR identification was designed (A1_sigma_q_iv_design.md), pilot-tested, and
found **INFEASIBLE with in-repo data**. Verdict by mechanical application of the
pre-written A1 §5 decision rule — all four promotion conditions FAIL (one suffices for
KEEP):

- **P1 relevance FAIL:** max first-stage F = 6.01 across all in-repo instrument candidates,
  vs the >10 gate (Montiel Olea–Pflueger effective-F 23.109 not approached) `[stated in A1
  pilot]`.
- **P2 exclusion FAIL:** every candidate is invalidated by au_pac.mod's own wiring —
  commodity has 5+ direct channels into the belief block (incl. `gamma_oil_belief`,
  `alpha_prop_com`), world demand is already the `delta` leg + trade block, TWI/term-spread
  are endogenous or foresight-priced `[stated: verified against the model equations]`.
- **P3/P4 FAIL:** AR 95% set [−0.090, +0.095] contains 0; 2SLS spans [−0.062, +0.084] with
  sign flips `[stated in A1 pilot]`.
- The recursive-Cholesky SVAR cross-check is sign-unstable (cumulative ynm/i ratio +0.29
  pre-COVID p=2 vs −0.20 4-var) so it cannot arbitrate `[stated in A1]`.

**Key new finding — the evidence undermined the in-file JUSTIFICATION, not the value:** the
provenance comment's cited ESAT "percent-native posterior 0.0555 even under a
0.0648-pinning prior" is prior-dominated (posterior sd 0.0047 vs effective prior sd 0.005;
loosening the prior to lam=0.5 drives it to 0.0306), and the unrestricted HAC projection
slope is 0.0016 (se 0.0155, t=0.10) `[stated in A1]`. Under invalid instruments the AR set
is a confidence set for the wrong parameter, and under systematic stabilisation the
projection slope and sigma_q are different structural objects — so none of this replaces
the value; it is disclosure material.

**Disclosure obligations K1–K3 EXECUTED** `[stated]`: the au_pac.mod:1066 provenance
comment is rewritten — sigma_q reclassified CALIBRATED → **IMPOSED**, pinned by the
transmission-consistency inversion `sigma_q = LR*(1−lambda_q)/25` with LR* = 0.3250%
(units chain: 100bp = 0.25 in b_i_gap units since au_irate = cash/4; sigma_q_model =
pct-native/100; LR% = 77.375·sigma_q_model). The AR-set caveat and the open metric
ambiguity are recorded in-file.

**K4 EXECUTED** `[stated]`: `dynare/forecast_eval.m:28` carried a stale AND un-bridged
vintage (`sigma_q = 0.0648` percent-native sitting where a model-unit number belongs — a
100× units bug; `lambda_q = 0.6959`, `delta = 0.1989`). Re-pinned to the current vintage
(0.6769 / 0.0042 / 0.0033) with a dated comment.

**Open (human, zero-data):** the sustained-gap-LR (0.325%, current pin) vs
shock-IRF-trough (live pin −0.3694%; belief companion trough only −0.19%, matching it
would roughly double sigma_q) metric ambiguity — A1 §6.3. **Unblocking data:** ASX 30-day
interbank futures announcement-window surprises, or SMP forecast vintages (Romer–Romer);
implementation recipe for `estimate_belief_is_iv.m` is in A1.

### 1.4 kappa_w: measured regime differentials — B13's +94% closed form REFUTED

The owed regime measurement was executed model-level (new
`dynare/aux/diag_pv_u_scale_regime.m`: exact MA/IRF covariance slope of solved `pv_u_gap`
on solved `u_gap` off `oo_.dr`, MATCH6 shock set, H=800) `[stated]`:

| Regime | lambda_model | kappa_w·lambda | vs R0 |
|---|---|---|---|
| 0 (VAR) | 0.106617 | 37.4973 | — |
| 2 (HYBRID) | 0.121606 | 42.7689 | **+14.1%** |
| 1 (full-MCE) | 0.078787 | 27.7092 | **−26.1%** |

The B13 closed form `lambda_HYBRID = (1−beta_w)/(1−beta_w·rho_u_gap) = 0.1888` ("+94%
stronger") is **refuted by measurement**: off by a factor ~2.4 and sign-reversed for the
forward regime `[stated]`. Two structural premises were also falsified: REGIME=2 does NOT
switch `pv_u_gap` forward (au_pac.mod L39–58 sets PVMODE_ugap=0 for REGIME 0 AND 2; only
REGIME=1 uses the forward recursion), so the +14.1% comes entirely from the changed live
u_gap process under forward financial jumpers `[stated]`. The stale +94% figure has been
STRUCK from `research/model_build/programmes/fix_workflow_2026-07-23/B13-fraction-class-scoping.md` §2.2.3/§5
with a dated superseding-correction banner `[stated]`. **kappa_w unchanged at 351.7
throughout** (verified at au_pac.mod L1164, start/mid/end of session) `[stated]`.

### 1.5 Leg D: kappa_w lambda-drift guard — LANDED

`dynare/aux/diag_pv_u_scale.m` upgraded to a function with a deterministic exact/Lyapunov
estimator (replacing the T=30000 Monte-Carlo whose ~0.706% relative sd would false-fire a
tight threshold) and a `--cache` mode writing
`dynare/aux/kappa_w_lambda_cache.txt` `[stated]`:
`lambda_companion = 0.09800361` (bit-identical across two runs),
`kappa_w_effective_now = 34.467870`, offset +0.431% vs the 34.32 target — frozen legacy MC
noise from the 2026-07-04 pin, documented in the cache header so the guard does not fire
on it.

`dynare/aux/check_tier3_sync.sh` gains **Leg D** `[stated]`:
- **D1** drift tripwire: fresh exact lambda vs cache at 1e-6 relative (currently
  0.000e+00, PASS). Falsification-tested — perturbed caches 0.0975 / 0.0900 both correctly
  FAIL `[stated]`.
- **D2** calibration-consistency audit: kappa_w_literal (grep-parsed live from au_pac.mod)
  × fresh lambda vs 34.32, 1% band (currently +0.431%, PASS). Known property `[stated]`:
  D2 uses lambda_fresh, so cache-only edits cannot move it — its threshold logic was
  separately confirmed live via a hypothetical lambda_fresh=0.09 test (OFFTGT fired).
- `AUSPAC_LEGD=0` escape hatch (default ON); `bash -n` clean; Legs A/B/C untouched.
- Leg D is REGIME-INVARIANT by construction (the insulated belief VAR makes the companion
  identical under REGIME 0/1/2); it guards the calibration basis, not any regime's
  realised slope.

**Flagged for human adjudication only (NOT gated, NOT a commit blocker)** `[stated in
cache + B3 results]`: the estimator gap — lambda_model(REGIME=0) = 0.106617 vs
lambda_companion = 0.09800361 (+8.8%, belief-u vs live-u, not regime dependence) implies
the realised REGIME=0 effective slope is ~37.50, not the nominal 34.32. Closing it would
mean re-pinning kappa_w; Leg D deliberately does not test it.

---

## 2. Item 4.2 — Capital-share reconciliation (D25)

### 2.1 Stage 2: pruning — LANDED

`alpha_k`, `gamma_ulc`, `gamma_uck` (dead aggregate objects since the sector split /
Harrod-neutral unification) removed from au_pac.mod: declarations gone, calibrations
replaced by dated D25-Stage-2 tombstones, 4 historical comment references annotated
`[stated: grep shows only tombstones/annotations and the LIVE `_nm` duals
`gamma_ulc_nm=0.3488` / `gamma_uck_nm=0.1878`, which are untouched]`. Dynare "not used"
warning list shrank by exactly these 3 `[stated in compile log]`.

`dynare/levels_ss.m` keeps a local `alpha_k_legacy = 0.45` (gross ABS 5204 T48 share) used
only by the offline Jorgenson K/Y closure and the labour-share report line `[stated]`.

### 2.2 Stage 1 + report regen — LANDED, with two pre-existing bugs fixed

Regenerating `levels_ss_report.txt` exposed two pre-existing defects (neither caused by
this session's edits) `[stated]`:

1. The VA-weight sum-to-1 HARD assert was 4-way, predating the agriculture carve-out —
   fixed to the live 5-way partition (0.1180+0.5830+0.1849+0.0928+0.0213 = 1.0000 exact).
2. The offline `wacc` formula was missing the (1−omega_coe/lb/bbb) term-premium load
   factors carried by the compiled steady_state_model — fixed to mirror it exactly,
   verified bit-equal against `oo_.dr.ys(uc_k)` (diff 7.5e-2 before, 0 after).

Fix (2) moved the Jorgenson K/Y from 17.65q to **18.19q** (accumulation closure 6.22q
unchanged); the correction is propagated consistently to the report, S12, the au_pac.mod
tombstone, and the levels_ss.m header `[stated: all four now read 18.19q — the header was
the last straggler, fixed in-session]`. Report line 9 confirms Harrod-neutral:
`g_lambdaN=0.400 g_prod=g_lambdaN=0.400`; all HARD asserts PASS.

S12 limitation-3 rewritten: alpha_k described as pruned/legacy; the K/Y wedge (18.19 vs
6.22 quarters) framed as "a disclosed calibration tension rather than an outstanding fix",
reflecting the Australian cost-of-capital risk premium `[stated]`. Development-directions
clause dropped the resolved "reconciling the capital-share wedge" phrase (grep = 0)
`[stated]`.

### 2.3 Stage 3: recalibration — REJECTED

Recalibrating the live CES share `alpha_nm = 0.35` toward the net-accumulation reconciler
(measured 0.154) was considered and REJECTED as a **concept error**: the CES share is a
gross factor-payment concept; the reconciler is a net-accumulation object (D25 §5.3)
`[stated in D25 + S12]`. Do not re-open without new ABS sector capital-income data.

### 2.4 RDP sweep

11 tex files updated: bridge-form equations and native-value text in S10/S03/S01/S11,
appendix F (including a genuine factual fix — the effective wage-slack slope was
mis-printed as 0.644, beta_u's number; corrected to 0.34), appendix D, 4 tables. Bare
"64.4" survives only in two prescribed historical mentions; every "9.90" pairs with native
0.099 `[stated: global grep sweeps]`. PDF rebuilt clean, **zero undefined references** in
the fresh build log `[stated]`.

---

## 3. Gate battery (all run on this dirty tree, end of session)

| Gate | Result |
|---|---|
| `check_bk_var` (REGIME=0) | PASS, max\|eig(T)\| = 1.000000, all sub-flags 1; report bit-identical to committed baseline |
| `check_bk` (HYBRID, REGIME=2) | PASS, max\|eig\| = 1.087599 ≤ 1.088043 |
| `check_bk` (full-MCE, REGIME=1) | PASS, max\|eig\| = 2.216785 ≤ 2.221267 |
| `check_gn_residuals` | PASS ×5 blocks, max dev 1.11e-16 |
| `repin_irf` | clean; regime ordering VAR(−0.3694) < MCE(−0.4104) < HYBRID(−0.4149) preserved; `CURRENT_IRF_PINS.txt` diff = 0 lines |
| `derive_nominal_pins` / `derive_supply_pins` | self-asserts PASS (4/4 nominal; supply pop +0.9900, hours +0.9920, CPI trough OK) |
| RDP `build.sh` | Build successful; 0 "undefined" matches in build log |
| Tier-3 (`check_tier3_sync.sh`) | **NOT run** — requires a clean tree; owed at commit time. `bash -n` syntax PASS incl. new Leg D |

All `[stated]` from the gate-battery stream; final-verifier re-checks: pin file and both
check_bk reports show no diff vs HEAD, Leg D present with correct grep-based kappa_w
parsing, bash -n clean.

## 4. Final-verifier spot-checks and fixes

Independently re-verified `[stated]`: both bridge hunks and native literals; IEEE
exactness (0.644·100==64.4, 0.099·100==9.90 TRUE in doubles); pruned objects absent (only
tombstones + `_nm` duals remain); `kappa_w = 351.7` at au_pac.mod L1164;
`sigma_q = 0.0042` at L1066 with the IMPOSED disclosure comment; pin file + gate reports
diff-clean vs HEAD; S12 text matches the plan (with the 18.19q correction); B13 scoping
doc carries the strike banner; NEXT_STEPS 4.1/4.2 already rewritten; forecast_eval K4 and
make_rdp_var_irfs C17 landed.

Two trivial stalenesses found by this pass and **fixed**:
1. `kappa_w_lambda_cache.txt` + its writer (`diag_pv_u_scale.m` --cache block) said
   "au_pac.mod L1157" but kappa_w now sits at L1164 after the session's edits — both
   changed to a line-number-free reference (`grep '^kappa_w'`), consistently, so a future
   `--cache` regen reproduces the file byte-identically. Leg D itself was never affected
   (it greps, it does not use line numbers).
2. au_pac.mod doctrine note (~L4245) still said "sigma_q needs IV/SVAR — B13 Phase 3",
   contradicting the same-session KEEP/infeasible verdict — updated to point at the
   calibration comment and mark Phase 3 CLOSED. Comment-only; no numerical effect.

## 5. OWED ITEMS

1. **Human commit** (agents do not commit). The tree is left dirty on purpose. Include the
   untracked additions: `git add -f dynare/aux/kappa_w_lambda_cache.txt` (the `.gitignore`
   negation `!dynare/aux/kappa_w_lambda_cache.txt` is in place; `-f` is belt-and-braces),
   plus `dynare/aux/diag_pv_u_scale_regime.m` and `research/model_build/ll_production/long_horizon_2026-07-25/`.
2. **Tier-3 full run at commit time on the clean tree**:
   `bash dynare/aux/check_tier3_sync.sh` — first end-to-end run of all FOUR legs.
   Expected: PASS with Leg D/D1 PINNED (lambda 0.09800361, rel dev 0) and D2 gap +0.431%
   < 1% band.
3. **Human adjudication, parked (not commit blockers):**
   - sigma_q sustained-LR (0.325%) vs shock-trough metric ambiguity (A1 §6.3) — would
     roughly double sigma_q if the trough is chosen; zero-data decision.
   - kappa_w estimator gap: realised REGIME=0 effective slope ~37.50 vs nominal 34.32
     (+8.8%, belief-u vs live-u) — closing means re-pinning kappa_w (cache header +
     B3_kappa_w_regime2_results.md).
4. **Dated/data triggers:** sigma_q identification unblocks only on ASX 30-day interbank
   futures announcement surprises or SMP forecast vintages; kappa_pi_belief native
   re-expression only inside the next deliberate belief regen.

Nothing else is open from 4.1/4.2. `[assumed-absent]`: no test or artefact in this session
exercises Leg D inside a full four-leg Tier-3 run — that is exactly what owed item 2
covers.
