<!-- repo-head: 5b59a3c8 (+ uncommitted) | scratch c36 = L92R + 11.24 + 3.5 + 10.4 + 10.2 + 10.2r + this row | NO battery | written: 2026-09-15 -->
# ROW 11.1m — production's LIVE employment target under MCE (referenced, R62 device): the blocker of row 10.2, measured

Evidence: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_1m/` (`pnmce`, `p111d`, `p111m`, `p111p`, `summary.txt`, `pf_gates_twin_report_11_1m.txt`).

## M1 — why forward wage slack cannot be carried: the MCE Okun ratio collapses (`pnmce_summary.txt`, `eps_i` 100 bp, FIN on, 3.5 port)

| | GDP trough | u-gap peak | Okun |
|---|---|---|---|
| production R0 / R1 (`CURRENT_IRF_PINS.txt:21,200`) | −0.636 / −0.599 | +0.333 / +0.288 | 0.52 / 0.48 |
| twin R0 | −0.54 | +0.16 | 0.30 |
| **twin MCE** | −0.52 | **+0.058** | **0.11** |

**Decomposed.**
- The employment TARGET is identical across the twin's regimes (`N_TARGET` −0.10 % @Q6–8).
- R0 overshoots it: the VAR PE term cumulates −0.40 by Q12, so employment falls −0.19 %.
- MCE tracks it: PE −0.08, employment −0.07 %.
- **The target is ~5× too small.** The twin's `AU_N_HAT` reads the damped proxy `AU_YHAT_NM(-1)` (the SATELLITE law). Production's live
  `n_hat` reads `yhat_nm_dem/w_qn_nm` (`au_pac.mod:2199`), about −0.57 here against −0.10. That is row 11.1's object; R0's VAR overshoot happens
  to compensate for it, and MCE exposes it.

## M2 — the port, referenced (scratch only)
- In the 'mce' generator, `AU_N_HAT … + au_nlive*(AU_YHAT_NM_DEM(-1) - X_AU_DEMREF)/au_w_qn_nm*au_n_hat_y`.
- `X_AU_DEMREF` is the drive-off reference, computed with 10.2r's, filled one quarter lagged.
- ⚠ The first draft read `X_AU_DEMREF(-1)`: Dynare makes a lagged exogenous an uninitialised auxiliary, and every configuration DIVERGED at
  rung 12. It now reads the reference contemporaneously and solves at floor residuals in all four drive configurations (`p111d`).

## M3 — result (`p111m`, `p111p`)
- ✅ **Scale matches production.** MCE `eps_i` u-gap **+0.291 @Q9** (production R1 +0.288 @Q10). The wage level falls −0.74 % @Q8 (10.2's wrong
  sign is gone); CPI −0.046 @Q4. 2T no-shock bounded (CPI ≤ 0.73 %/q). W1 4.5e-12, W3e True.
- ⛔ **PF wall W2 FAILS** (a correctness wall; it blocks). After a TRANSITORY tightening consumption is −0.31 % @Q190, and the PE jumpers of
  `AU_HH_COR`, `AU_N` and `AU_PQ_NM` sit at 1.1–2.8e-2 of peak.
- **The parked object is a divergent supply-side loop** [stated from the paths]:
  - non-mining capital −0.16 % @Q8 → **−0.83 % @Q200, still falling**;
  - potential −0.43;
  - the demand gap turns +0.07;
  - the live employment target +0.12;
  - the u gap −0.076;
  - the policy rate held +0.04 through the Taylor rule;
  - a higher user cost then pulls non-mining capital down further [inferred; the user cost was not printed], and the wage level swings to
    +2.0 % @Q40.
- Production carries the same `theta_dem = 0` integrator but its capital–potential chain keeps the loop stable. The twin's potential barely
  absorbs demand (PF gate W3d9, §1.-427): capital is the only live channel, and it moves the wrong way here.

## Verdict
NOT LANDED (scratch). The live target is the right object for MCE: it restores production's monetary unemployment scale and 10.2's wage sign.
It cannot land while the twin's capital → potential → demand-gap → employment → Taylor → user-cost loop diverges after a transitory shock.
**Owner:** the supply side's capital-absorption channel (W3d9's CAPITAL leg; row 11.18's domain), a new row, not a harness fix.
**Rows 10.2 and 11.1m wait on it.**

## Row 11.25 M1 — which feedback diverges (`p1125`; the same 11.1m scratch build, one parameter switched at a time, reference recomputed)

| PF `eps_i` transitory, at Q200 | base (11.1m) | Taylor u leg = 0 | live target off (`au_nlive = 0`) | host `n_ygap_sr` = 0 |
|---|---|---|---|---|
| non-mining capital % | **−0.832, still falling** | −0.017 (reverts) | −0.011 (reverts) | −0.691, still falling |
| policy gap | +0.0415 | +0.0001 | −0.0002 | +0.0336 |
| u gap pp | −0.076 | −0.000 | −0.000 | −0.059 |
| wage level %, Q40 | +2.02 | **+2.92** | −0.26 | +1.88 |

**Stated.**
1. The divergence is the loop **live employment target × Taylor unemployment leg**:
   - the rate is held up;
   - capital and potential fall;
   - the demand gap turns positive;
   - the employment target rises;
   - the u gap is held negative, which keeps the rate up.

   Removing either link reverts every path; the host's short-run gap leg is not in the loop.
2. **The wage-level swing is a SECOND object, independent of the loop:** +2.9 % with the Taylor leg removed. The forward wage PV
   (κ_w 289.9) prices the u UNDERSHOOT (−0.077 pp @Q40), about 7e-4 of PV giving +0.2 %/q of wage growth for ~20 quarters.

Both are owned by row 11.25. Production carries the same links and is BK-stable, so its loop gain is lower somewhere: the capital response to
the rate, or potential's response to capital. **Next measurement:** production's `ln_K_nm`/`i_gap`/`u_gap` at Q40–Q200 on `eps_i` beside
the twin's, before any port.

## Row 11.25 M2 — production's own loop on the same shock (`p1125_prod`, REGIME=0, 100 bp; `dynare/` compiled at REGIME=0, clean)

| `eps_i`, production | Q8 | Q20 | Q40 | Q80 | Q200 |
|---|---|---|---|---|---|
| non-mining capital % | −0.17 | −0.63 | −0.66 | −0.30 | −0.02 |
| demand gap % | −0.45 | −0.02 | −0.001 | +0.012 | +0.001 |
| `n_hat` % | −0.41 | −0.22 | +0.01 | +0.019 | +0.002 |
| u gap pp | +0.24 | +0.06 | +0.01 | −0.003 | −0.000 |
| policy gap | +0.169 | +0.042 | +0.020 | +0.003 | 0.000 |

Production has the SAME links: the live `n_hat` on the demand gap and the Taylor unemployment leg. Its demand gap nevertheless closes by Q20
and stays within ±0.012, so the rate returns and capital recovers.
In the twin's 11.1m build the demand gap drifts to +0.038 @Q80 and +0.07 @Q200, the rate is held +0.024 @Q80, and capital keeps falling.
⇒ **The twin's gain from rate to capital to potential to demand gap exceeds production's.** [inferred; which leg is not yet decomposed]
Production's capital falls MORE early (−0.66 vs the twin's −0.34 @Q40), so the capital leg alone is not the whole story. The candidates are
potential's response to capital (CES: W3d9 measured the twin's potential absorbing ~4 % of a permanent demand shift) and the demand
accumulation's own persistence. **Next:** decompose the twin's `AU_QN_NM_L` vs production's `ln_QN_nm` on capital, and the two demand
accumulations, on this shock.

## Row 11.1m adjudicated fix — share-weight the live target (`p1125b`; scratch)
Production's live `n_hat` drives only the MARKET employment clone, and its u gap reads the share-weighted composite. The market share is
`share_n_nm − share_n_nmk − share_n_ag` = 0.98 − 0.31 − 0.026 = **0.644**, READ. The twin's one aggregate host tracked the live target at
weight 1, so the target now carries `au_n_mkt_w` = 0.644.

| PF `eps_i` | Q8 | Q12 | Q40 | Q80 | Q200 |
|---|---|---|---|---|---|
| u gap pp | +0.181 | +0.179 | −0.023 | −0.032 | −0.025 |
| non-mining capital % | −0.18 | −0.31 | −0.41 | −0.46 | **−0.39 (slowly reverting; was −0.83 and falling)** |
| policy gap | +0.169 | +0.123 | +0.035 | +0.020 | +0.017 |
| wage level % | −0.58 | −0.50 | **+1.43** | +1.27 | +0.03 |
| consumption % | −0.42 | −0.40 | −0.25 | −0.19 | −0.15 |

- ✅ **W2 now PASSES** and W1 is 1.2e-12. The divergence is gone and the loop decays.
- ⛔ **W3e FAILS** on `PE_MCE_AU_N`: terminal/peak 6.8e-02 against the 5e-2 wall under the permanent commodity shock.
- ⛔ The wage level still swings to +1.4 % @Q40 (the forward PV pricing the u undershoot, M1 object 2).
- u peak +0.18: production +0.29, twin R0 +0.16.

**VERDICT (stop rule: build = the live target, fix = the share weight): NOT LANDED.**
Row 10.2 (forward wage slack) stays VAR-based. What remains, each measured:
1. W3e on the employment PE under a permanent shock (the live target's slow hysteresis: capital still −0.39 % @Q200);
2. the forward wage PV pricing the unemployment undershoot into a +1.4 % wage-level swing.

Both belong to **row 11.25**. The share weight is kept in the record as the faithful form of the target for any re-attempt.

---
# Row 11.25 M3–M6 (2026-09-15, scratch; evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_1m/`)

## M3 — production REGIME=1's own paths (`pr1_paths_summary.txt`; a SCRATCH COPY of `dynare/` compiled at REGIME=1; `dynare/` untouched)
- On `eps_i`, production's u gap peaks +0.26 @Q8–12 and is ≈0 from Q20.
- The wage level falls −1.34 % @Q12 and **overshoots to +0.65 % @Q40** (production has the overshoot too).
- Capital: −0.70 % @Q20 → +0.24 % @Q200. Policy gap ≈0 by Q80.

## M4 — open-loop user-cost impulse (`uc_open_summary.txt`, R0 both)
The twin's target reads `sigma_nm/uc_k_ss·RKB_GAP`; production's `rKB_hat` is `a·uc_k_gap/100`. Normalised to equal user-cost moves (÷40.4):

| per equal impulse | twin | production |
|---|---|---|
| investment @Q4 | −0.184 % | −0.142 % |
| capital @Q12 / Q40 / Q80 | −0.025 / −0.011 / −0.004 % | −0.019 / −0.010 / −0.004 % |

⇒ **The investment/capital block is faithful** (1.3×, same persistence).
**Potential's elasticity to capital is not:** twin 0.49, production 0.35.

## M5 — the CES is un-normalised (stated: `data/build_dbase.m`, "declining to make [a normalisation choice]")
- The twin evaluates `log(AU_KB_NM) − AU_ELS_L` in raw units: launch x0 = −0.709, so the capital elasticity is **0.498** where α = 0.35.
- Production's CES is normalised, so its elasticity equals α.
- **Normalised at launch** (`−au_ces_kl0`, level held by `au_ces_dgam`; scratch) on the 11.1m share build:

| MCE `eps_i` | Q12 | Q40 | Q200 |
|---|---|---|---|
| u gap | +0.19 | −0.013 | −0.002 |
| wage level % | −1.07 | +0.82 | +0.01 |
| capital % | −0.29 | −0.32 | −0.10 |

  Consumption @Q190 −0.04; **W2 PASS**. ⛔ W3e FAILS, employment PE 6.9e-2.

## M6 — production's W3e analogue and the adjudicated fix
- `pr1_w3e`: production R1's own late/peak PAC-expectation ratios under the permanent ToT shock are c 1.4e-2, ih 4.2e-3, pQ 4.7e-3,
  **ib_nm 4.4e-2, n_nm 1.56e-2**, all below 5e-2. **The wall is valid; the twin's 6.9e-2 is twin-own.**
- Production's `n_hat` carries `a_n_rw·(ln_rw_level/100)` (a_n_rw = −0.0159, READ). The twin's target lacked it.
- **Fix: the leg added, referenced like the other live drives** (`pces2`, 3-column reference).
  - `eps_i` is now closest to production yet: u +0.175 @Q8, wage level −1.11 @Q12 → +0.44 @Q40 → +0.02 @Q200.
  - Capital −0.44 @Q20 → −0.02 @Q200; policy 0.000 @Q200; consumption @Q190 1.1e-4 %; W1 1.2e-13; **W2 PASS**.
  - ⛔ **W3e FAILS worse: employment PE 8.6e-2.** The target's drift under the permanent commodity shock is 8.1e-6/q @Q190 and still rising
    (Q190/Q50 −6.8).

## Verdict (stop rule: build = normalised CES, fix = the real-wage leg): NOT LANDED
The MCE monetary transmission with forward wage slack now reproduces production R1's shape on unemployment, wages, capital, the policy rate and
consumption, with every transitory wall passing. **The single remaining wall is W3e:** under a PERMANENT commodity shock the twin's live
employment target keeps drifting at Q190, where production's has settled (its own ratio 1.6e-2).

**Next measurement (not taken).** Decompose that drift into its demand-gap leg and real-wage leg, twin vs production, on the permanent shock.
The candidates are the twin's permanent-shock demand-gap parking (§1.-428's integrator) and a real-wage level that moves the other way from
production's +1.47 %.
**The scratch recipe is complete and archived:** `build_joint_mce_scratch_11_1m.m`, `pf_uref_twin_scratch.m`, `pces.m`.

---
# Row 11.26 M1–M2 (2026-09-15, scratch) — the last wall: the employment target's permanent-shock drift is a WAGE-LEVEL object

## M1 — decomposed (`pr1_drift_summary.txt` ×105: production `pcom_bar` is in percent-log units; `pdrift_*_summary.txt`)

| permanent +10 % commodity, Q190 | twin (full recipe) | production R1 |
|---|---|---|
| employment target growth /q | 7.8e-6, rising (1.2e-5 @Q200) | 3.2e-6, flat |
| demand-gap leg of the target | +0.0082 % | +0.0155 % |
| real-wage leg of the target | −0.0032 % | **−0.0209 %** |
| real product-wage level | +0.31 % (from +0.41 @Q160, falling) | **+1.31 %, permanent** |
| nominal wage level | +0.77 % (from +0.90 @Q160, falling) | **+1.41 %, permanent** |

Production holds its target flat because the real-wage leg (a_n_rw −0.0159) offsets the demand-gap leg. The twin's leg is 6× too small
because its real wage does not stay up.

## M2 — the real-wage leg on production's object (scratch)
- Production's `rw_gap = pi_w − piQ_dom − dln_prod` with `dln_prod = dln_lambdaN`, labour-augmenting technology only. The twin's `AU_RW_L`
  subtracts `AU_PROD_TR = YSTAR − NSTAR`, which includes capital deepening (+0.54 % permanent here).
- Reading the target's leg on `AU_RW_L + AU_PROD_TR` (the exogenous efficiency trend cancels against the reference) gives:
  - `eps_i` unchanged (W1 6.8e-13, W2 PASS, NC1–NC3 fire);
  - **W3e 8.6e-2 → 6.0e-2**, still above 5e-2;
  - the leg still only −0.0018 %, because the twin's **nominal wage level** falls back (+0.70 → +0.59 % over Q160–Q200) where production's holds at +1.4 %.

## Verdict
NOT LANDED. The residual wall is owned by the **wage block's response to a permanent terms-of-trade gain**: its productivity basis
(`AU_PROD_TR` for production's `dln_lambdaN` in `AU_RW_L`, `AU_PIW_GAP` and `au_w_prod_sr`). That is a **SETTLED SUBSTITUTION** (§1.-200(5);
row 2.7 closed at §1.-307; coverage-map rows `ln_lambdaN`/`dln_lambdaN`/`dln_prod`). Delegation does not license reopening it
([[feedback_delegation_not_licence_to_reopen]]).
⇒ **PRINCIPAL QUESTION (§1.-442).**

---
# ROW 10.2m — the MCE forward wage-slack PACKAGE under battery `L96A` (2026-09-15)
Script `apply_10_2m.py` (10 anchors + NEW `pf_uref_twin.m`); snapshot `research/model_build/dd_twin_port/lean/snap_10.2m_L96/`. Base: `L95C` (rows 11.26 + 11.27 landed).
Package:
- 10.2: forward `AU_PV_U`;
- 10.2r: slack referenced to the drive-off no-shock path;
- 11.1m: the live employment target, market-share weighted, with production's real-wage leg, referenced;
- 10.0c: `AU_PV_U`'s terminal as its own fixed point by secant.

Scratch (`c38` = the same base): PF gates ALL WALLS PASS (W1 1.7e-13, W2, W3e 4.07e-2); monetary TIER 1 PASS; E2/E3 PASS; D2′ 0; D3 +6 regained
(22 standing); MCE class count 16 → 19; MCE `eps_i` u +0.186 (inside the band).

## Predictions (before `L96A`)
| # | prediction | a miss means |
|---|---|---|
| M1 | R0 and HY 0 cells changed (every edit is a no-op without X_AU_UREF) | leak ⇒ STOP |
| M2 | compiled MCE `.mod` carries forward `AU_PV_U(+1)`, `X_AU_UREF`/`X_AU_DEMREF`/`X_AU_RWREF`, and the live `AU_N_HAT` | void |
| M3 | D1–D5 PASS; PF phase 2 PASS; W1 ≤ 1e-8, W2 and W3e True | a wall ⇒ REVERT |
| M4 | D2′ 0 implausible; D3 no kill (smoke: 6 regained, 2 R59-immaterial) | ⇒ REVERT |
| M5 | MCE `eps_i` unemployment +0.15..+0.22 (inside the band); the wage level falls then overshoots (production R1 −1.34 → +0.65 %) | a wrong sign ⇒ REVERT |
