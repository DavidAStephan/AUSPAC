# WORKFLOW — the industry / GDP(E) module from IG2 onward (register §1.-536)
<!-- written 2026-09-23 at the end of the session that landed IG0 (L117B) and IG1s (L118A). Model of record consumption_joint.mod
     md5 dd2caa585727 (_mce 2f59c5616299, _hyb c82a0ef649b5), head c883f1b5 with everything since UNCOMMITTED. -->

**Written for:** the session that continues this module cold. It SUPERSEDES `WORKFLOW_INDUSTRY_GDPE_MODULE.md` §4 for the rows below; that
document's §0 (rulings P-1…P-8), §3 (design principles) and §5 (standing rules) still bind. Read §§0–3 here before touching anything.

---

## 0. Rulings and findings that bind (do not re-litigate)
| id | what | source |
|---|---|---|
| P-1…P-7 | the principal's goals; the invariant is **discrepancy ≡ 0 in simulation**, TLS IO-weighted on final demand | §1.-527 |
| P-8 | **market non-mining GVA is the demand residual** — RULED by the principal | §1.-529 |
| TLS basis | TLS uses the PURCHASERS'-price `tlsp_*` bridge rows, **never `tax_*`** (basic-price, intermediate taxes only, 0.8 % of GDP) | §1.-530 |
| W1 | the residual scale floor is **WITHDRAWN**; do not rebuild it — a near-zero identity failing the relative wall is the wall working | §1.-529 |
| rent device | ruling (A) **WITHDRAWN**: PEER-A's `cnr = con − cre` split is already in the market-demand accumulator in growth form; `ROW_IG1A_SPEC.md` is superseded | §1.-534 |
| IG1 | effectively COMPLETE with IG1s: the seam fix landed; the remaining drift is inherited capital dynamics (dwellings −0.44 pp, mining −0.62 pp), not an aggregation error (fixed weights = −15 %) | §1.-533, §1.-535 |
| stop points | **stop and ask before IG5 and before IG7** (unchanged) | workflow §8 |

## 1. V0 — verify before the first edit (report the table to the principal)
| item | value at writing | verify with |
|---|---|---|
| model of record | `consumption_joint.mod` **dd2caa585727**; `_mce` 2f59c5616299; `_hyb` c82a0ef649b5 | `md5 -q dd_twin/model/consumption_joint*.mod` |
| head / tree | c883f1b5; §1.-523…-536 and the IG0/IG1s edits UNCOMMITTED on top | `git log --oneline -1; git status --short` |
| last scored battery | **L118A** (IG1s). Next tag **L119A** | `ls -t dd_twin/*.done \| head -1` |
| D0 | OPEN — 12 standing rows, no new failure | `python3 dd_twin/aux/check_lr_neutrality.py` |
| D1–D5 | PASS; scoreboard NO KILL | `python3 dd_twin/aux/check_three_regime.py` |
| guards | only **Z** (45) and **Q** (32) fail | `zsh dd_twin/aux/run_guard_sweep.sh` |
| calibration | stamped dd2caa585727: YUP −0.00127173539579, NADD −0.00355566555505 | `python3 dd_twin/aux/check_rebase_calibration.py` |
| discrepancy | wall-in-waiting FAILS: max \|SD\|/GDP 9.354e-03, drift **+0.651 pp** Q1→Q200 | `zsh dd_twin/run_sector_probe.sh`; section (D) of `probes/sector_layer_report.txt` |
| machine | 1-min idle sleep; hold `caffeinate -dimsu` for the session | `pgrep -fl caffeinate` |
| `dynare/` | untouched | `git status --short dynare/` |

## 2. Where the drift stands (measured, `[stated]`)
No-shock R0, shares of GDP Q1 → Q200 after IG1s: dwellings 8.52 → 8.08, mining 10.65 → 10.03, market 54.49 → 54.64, non-market 17.58 → 17.92,
farm +0.02, TLS 6.41 → 6.31, **SD +0.28 → +0.94 (drift +0.651 pp)**. Evidence: `evidence/ig1_drift_diag_seamfix.txt`, `evidence/ig1_fixedweight_diag.txt`.
- Dwellings: capital catching down to weak recent dwelling investment (the seam part is fixed).
- Mining: capex fell 0.89 %/q over the last ten years; `AU_DLN_KM` launches at −0.19 %/q under one rate (`au_g_km`) — genuine.
- The market-demand accumulator is NOT the cause (actual-share weights move market VA −0.11 pp against +0.65).
- ⇒ Under P-8 the market sector absorbs this remainder, as PEER-A's supply-pool renormaliser `sfsup` does. **The open risk is whether the
  model then closes the demand gap it creates** (~+1.2 % on market VA by Q200 if nothing responds).

## 3. The ladder

### IG2-T0 — the decisive measurement, on a SCRATCH copy, before any build (Tier 0, no landing)
- **Question.** If market GVA is defined as the level residual `AU_YER − AU_TLS − AU_Q_M − AU_Q_NMK − AU_Q_DW − AU_Q_AG`, and
  `AU_YHAT_NM_DEM` is then derived from it, does the closed-loop R0 model keep the no-shock demand gap closed (goal 1), or does the gap drift?
- **How.** A hand-edited scratch copy via `run_r0_diag.sh` with `R0D_MOD` (the N4.1 pattern; `TWIN_SCRATCH_ZERO_FILL=1` for new states).
  Two forms, both measured:
  (a) **direct**: `AU_YHAT_NM_DEM = au_w_qn_nm·(log(market residual) − AU_QN_NM_L − AU_QADJ_NM)`, the accumulator retired from the demand gap;
  (b) **reconciled**: keep the accumulator's dynamics but error-correct it to the residual at production's `theta_E` (READ, 0.1) — MI7_SCOPE's
  Option B transplanted to the market sector.
- **Read:** no-shock `AU_Y_GAP`, `AU_YHAT_NM_DEM`, `AU_U_GAP` at Q20/Q100/Q200 against the current path; `AU_SD` (must be 0 by construction in
  (a)); the policy rate; whether the rebase recalibration (`unconditional_close`) still converges and to what YUP/NADD.
- **Exit.** A one-page result to the principal naming which form keeps goal 1, with numbers. **Stop and report** if NEITHER does: the
  options then are a principal's call (e.g. a market-potential re-base at launch, or accepting a disclosed demand-gap drift).

### IG2 — the exact IO mapping (P-6, P-8) — only after IG2-T0 names a form
- **Build** the chosen form from IG2-T0. `AU_Q_WEDGE` retired in favour of `AU_TLS + AU_SD`; `AU_SD` carried as data on history
  (`res_AU_SD`-style, zero on the projection) — law = history (trap 2); pilot WALL 1 and Check H judge it.
- **The demand gap has 13 direct readers** (measured 2026-09-23): `AU_EPS_NMK`, `AU_M_O`, `AU_Q_NM`, `AU_Q_NM_DEM_L`, `AU_TILT_{CST,GDS,SVC}`,
  `AU_YHAT_{CST,GDS,SAT_SUM}_REP`, `AU_YHAT_DW_GAP`, `AU_YHAT_NMK_GAP`, `AU_YHAT_SVC_REP`. Re-grep at V0; the spec adjudicates each (a reader of
  the demand GAP keeps its meaning; a reader of the accumulator's LEVEL does not).
- **The MCE and HY builders** (`build_joint_mce.m`, `apply_*`) must be checked for string substitutions of any equation this row changes —
  N4.3 found a stale `mceform` string that ran a different object for a day.
- **Enforce the discrepancy wall**: sector probe (D) PASS/FAIL becomes a wall (`|AU_SD| < 1e-12·AU_YER` every quarter, no-shock and arms);
  Check SEC fails on it. The leak report's delivery reads 100 % by construction; its employment line stays the Okun test for IG5/IG6.
- **Exit.** SD ≡ 0 to 1e-12 in all three regimes; goal 1 and goal 2 hold (recalibrated); LR1/LR2 unchanged; no new D0; D3 no lost sign.
  ⚠ The class table WILL move on shocks that previously leaked into the wedge (fiscal, world demand, sector gaps): pre-register the direction.
- **Coverage:** `ln_Q | AU_YER` SUBST → DDFORM; `sup_rec_E` re-adjudicated (`AU_SD ≡ 0` IS the reconciliation).

### IG3 — supply delivery with inventory buffers (P-3, P-7) — mining's −0.62 pp belongs here
- Wire `AU_IV_M` and `AU_IV_AG` into `AU_IV_L` (they reach only reporting objects today); set their coefficients from the bridge's
  `mn_*` / `ag_*` rows (domestic use as well as exports). Mining becomes a leak-report ARM (it has none: `AU_QM_GAP` has no own residual — give
  the arm a commodity-price or capacity shock and say which). Export ECMs keep their speeds.
- **Exit.** On the mining arm: exports move at the ECM's speed, inventories carry the rest, SD stays 0. Mining's share of the drift absorbed
  by expenditure, not by the market residual — measure how much.

### IG4 — ownership of dwellings, pure capital (P-5) — REDUCED
- `au_kappa_qh = 1` (production 0.95, its own comment "~1"; PEER-A exactly 1). The consumption rent/non-rent split is DROPPED (§1.-534).
- **Pre-register the real test:** LR1 (population +1 %) still scales dwellings +1 % through the stock; a labour-supply shock leaves OD
  output unchanged. ⚠ With κ = 1 the `AU_ELS_L` leg vanishes, so dwellings' launch catch-down (§2) becomes all capital — re-read the drift.
- Also here (disclosed at §1.-533, not yet fixed): `AU_KDW_L` adds `au_g_y` on history where its state is a deviation from 0.75 — its
  history understates dwelling-capital growth by 0.197 pp/q (absorbed by `AU_QADJ_DW`). Decide with IG4 whether to re-base that history.

### ⛔ STOP — IG5 (industry employment, N = Σ Nᵢ) is a phase: spec it and get the principal's read. IG6 and IG7 as in the original workflow.

## 4. Lessons from the session that wrote this (apply them)
1. **Check a history/projection seam in every smoothed state** that reads an era-dependent rate (`AU_G_QNM` is 0.75 on history, 0.5526 on
   the projection). IG1s fixed `AU_K_DW_G` and `AU_K_G_G`; any new state of the form `X = a·X(−1) + (1−a)·(dlog I − rate)` needs the same
   `X(−1) + rate(−1) − rate` re-expression.
2. **Measure the attribution before choosing a remedy.** Two wrong diagnoses this session (the "slow dwelling investment" was a Q1 spike
   that unwinds; the "fixed-weight accumulator" was −15 %), each caught only by the next measurement. A decomposition script with a control
   that reproduces the model's own series to solver precision is the pattern (`ig1_ih_diag.m`, `ig1_fixedweight_diag.m`).
3. **Cross-check against PEER-A and production before building a "missing" device** — the rent split was already present (§1.-534).
4. **A no-shock-path change re-calibrates the closed baseline** (`unconditional_close`); read any drift only after Check RC is fresh.
5. **Post-landing hand acts** (all needed at L117B/L118A): RDP `S02_overview.tex` counts and coherence numbers, `README.md` §6.2, `make_twin_regime_table.py`,
   `freeze_parity_record.py --refreeze --register=…`, `--repin` on lr and three-regime, Check T pins for new comments.
6. **A battery on a state about to be replaced is wasted** — L117A was stopped after its PF probe once W1's premise was refuted.

## 5. Records each row writes
Register entry (next id **§1.-537**, above §1.-536); ledger row in `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` (new ids need an
addendum in `SYNTHESIS_AND_WORKFLOW.md` naming them — the last is A33); a `ROW_<id>_SPEC.md` beside this file BEFORE the build; memory
`project_dd_form_industry_gdpe_module_2026_09_23.md` updated. **Never commit unless the principal asks; leave the tree dirty and report.**
