# WORKFLOW — IG5 (industry employment) to a principal's review, with the dwelling-supply-shock question beside it (register §1.-549)
<!-- written 2026-09-23 at the end of the session that landed IG2 (L119B) and IG3 (L120A) and built IG4 (mini only). Model of record
     consumption_joint.mod 0524dac58514 (_mce 960c4d0b0600, _hyb 219514441e7a); head d9973b97 with IG4 + this handover UNCOMMITTED on top. -->

**Written for:** the session that picks this module up cold. Its job is to produce **two things for the principal to review, and to build
nothing**:
1. `ROW_IG5_SPEC.md`, the industry-employment phase (the workflow's STOP point: "IG5 is a phase: spec it and get the principal's read");
2. `DWELLING_SUPPLY_SHOCK_REVIEW.md`, a short measured note on why a dwelling supply shock displaces market GVA one-for-one, with options.

Both go to the principal in one message. **Stop there.** Read §§0–3 before anything else.

---

## 0. What binds (do not re-litigate)
| id | what | source |
|---|---|---|
| P-1…P-8 | the principal's goals; the invariant is **discrepancy ≡ 0 in simulation**; market non-mining GVA is the demand residual | §1.-527, §1.-529 |
| A′ | IG2 as built: `AU_SD` exogenous and 0 on the projection; `AU_YHAT_NM_DEM = w_qn_nm·(log AU_Q_NM − AU_QN_NM_L − AU_QADJ_NM)`; MUP the third calibrated scalar | §1.-539 |
| R81 | `LR3/eps_pibar_au/MCE/AU_NFA_GDP` pinned OPEN, owner Phase N2, **that cell only** | STANDING_CLAUSES v18 |
| IG3 | the resource / non-resource export split; the resource target is the IO identity; the host's speeds are ESTIMATED; farm buffer withdrawn | §1.-545…-547 |
| IG4 | `au_kappa_qh` IMPOSED 1 (ownership of dwellings is pure capital) — **BUILT on the mini, NOT landed** | §1.-548 |
| cadence | the principal's last instruction (for IG4): "don't re-run the whole battery … just the small one". ⚠ Ask whether that stands for later rows; R73 still says a row LANDS only on a Tier 4 token | §1.-548 |
| stop points | stop and ask before IG5 (this document) and before IG7 | WORKFLOW_INDUSTRY_GDPE_MODULE.md §8 |

## 1. V0 — verify before writing (report the table in the first message)
| item | value at writing | verify with |
|---|---|---|
| model of record | `consumption_joint.mod` **0524dac58514**; `_mce` 960c4d0b0600; `_hyb` 219514441e7a | `md5 -q dd_twin/model/consumption_joint*.mod` |
| head / tree | d9973b97 (IG3); IG4 and §1.-548/-549 UNCOMMITTED on top | `git log --oneline -1; git status --short` |
| last scored battery | **L120A** (IG3). IG4 has no battery. Next tag **L121A** | `ls -t dd_twin/*.done \| head -2` (`L119A.done` is an INCOMPLETE run, deliberately uncommitted) |
| D0 / D1–D5 | L120A: D0 OPEN 11 standing, NO KILL | `python3 dd_twin/aux/check_lr_neutrality.py`; `check_three_regime.py` |
| guards | Z (49) and Q (32) standing; **W fails until IG4's landing battery** (the pilot regenerated four sealed parity reports under κ = 1; re-freezing is a post-landing act) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| calibration | stamped 0524dac58514: YUP −0.00509942552916, NADD −0.00247082222906, MUP +0.014301165942 | `python3 dd_twin/aux/check_rebase_calibration.py` |
| discrepancy wall | PASS 3.5e-16 (Check SEC S5) | `zsh dd_twin/run_sector_probe.sh` |
| machine | 1-min idle sleep; hold `caffeinate -dimsu`; check AC vs battery before any long run | `pgrep -fl caffeinate; pmset -g batt` |
| `dynare/` | untouched | `git status --short dynare/` |

## 2. IG5 — the facts the spec starts from (`[stated]`, consumption_joint.mod at 0524dac58514; re-grep at V0)
- **The employment host is a full PAC host.** `diff(log(AU_N)) = au_ecm_pac_n·(AU_N_TARGET(−1) − log AU_N(−1)) + … + pe_n_o + …
  + au_n_ygap_sr·AU_YHAT_NM_DEM + au_n_dy·Δlog AU_YER + res_AU_N` (:2502). `pac_model(… model_name = pac_n)` (employment.mod:183) has a
  Design-II minted h-vector (`blocks/employment_nm_design2*`, `h_pac_n_*`, :1079–). ⚠ Re-targeting it therefore touches the mint, Check B
  (belief fidelity), the growth-neutrality correction and the MCE builder's `mceform` substitution for this exact target. N4.3 (§1.-519) is the
  warning: a stale builder string ran a DIFFERENT employment target in MCE for a day.
- **Target:** `AU_N_TARGET = AU_N_O + AU_N_HAT·au_n_hat_w` (:2508); `AU_N_O = const + au_emp_scale·AU_NSTAR_L(−1) + res` (:2505).
  `AU_N_HAT = ρ·AU_N_HAT(−1) + au_nlive·au_n_mkt_w·(AU_Y_GAP(−1)·au_n_hat_y + au_n_rw·AU_RW_L(−1)) + au_n_hat_pop·ΔPOP̄(−1) + res`, with
  `au_n_mkt_w` = 0.644 (production's market employment share) and the CES real-wage leg `au_n_rw = −σ(1 − ρ)` (N1.14b/N1.15, R79). **The live
  legs already describe MARKET employment scaled by its share.** That is the seam IG5 makes exact.
- **The three leaves are Leontief in sector output:** `AU_NLEAF_M = n_q_m·(log AU_Q_M − ELS) + a3_nem·(log IB_M − KM) + adj`,
  `AU_NLEAF_NMK = n_q_nmk·(log AU_Q_NMK − ELS) + adj`, `AU_NLEAF_AG = n_q_ag·(log AU_Q_AG − ELS) + adj` (:3141–3147). Sector heads
  `AU_N_i = share_i·exp(NSTAR + NLEAF_i)` (:3279–3285); market employment is the RESIDUAL `AU_N_MKT = AU_N − ΣAU_N_i` (:3288).
- **The u-gap** reads the composite `AU_N_LEVEL_AGG = N_LEVEL·au_nmkt_share + Σ share_i·NLEAF_i` at `au_nsec = 1` (:3150, :2988), a
  gap-weighted mix, not an exact sum of heads.
- **Sector wages:** `AU_PI_W_M` and `AU_PI_W_NMK` exist; farm and market read the aggregate wage.

## 3. What `ROW_IG5_SPEC.md` must decide, each with a recommendation and a Tier-0 plan (not a build)
1. **The host.** Market employment `AU_N_MKT` becomes the PAC host, with `AU_N = AU_N_MKT + ΣAU_N_i` an identity (the original workflow's
   design). Or keep `AU_N` as host and make market employment its residual (today). Say what each does to the h-vector (re-mint or keep),
   `pe_n_o`, the growth-neutrality correction, Check B and the MCE/HY builders. **Grep `build_joint_mce.m` / `apply_live_n_target.m` for
   every string that names the employment target before proposing.**
2. **The market target.** The CES FOC on MARKET output: under P-8 `AU_Q_NM` is the demand residual, so the market labour demand reads
   the residual. Check that no circularity is introduced within a quarter, and what `au_n_mkt_w` becomes (1, since the host IS market?).
3. **Data.** Is there an ABS market-employment series (6291 employment by industry) to estimate or check the market host against, or only the
   constructed residual? The data-sourcing rule: ABS for all Australian series. A data row may come first, as at IG3.
4. **The u-gap made exact.** `au_nsec` and the composite retired, and the u-gap from Σ heads against labour supply. Measure the no-shock u-gap
   against the disclosed N2.2g artefact before and after (Tier 0).
5. **Short-run legs.** `au_n_ygap_sr·AU_YHAT_NM_DEM` and `au_n_dy·Δlog AU_YER`: which belong to the market host after the split?
6. **Pre-registered tests (from the original workflow §4):** Okun right-signed on every sector arm (the sector probe's leak report prints the
   u-gap per arm); `AU_U_GAP` reads the sum with no residual sector; the monetary unemployment cell stays inside its class band
   (+0.11…+0.22 pp; read the live cell from `dd_twin/probes/class_table_report.txt`); both goals hold; D3 no lost sign.
7. **Cost and cadence:** a phase (the original estimate is 2–3 days). State which parts can be proven on the mini and which need Tier 3/4,
   and put the cadence question to the principal.

## 4. The dwelling-supply-shock review (`DWELLING_SUPPLY_SHOCK_REVIEW.md`, one page, measured)
**The fact.** In the sector probe's leak report a +1 % dwelling supply gap (`res_AU_YHAT_DW_GAP`) delivers **0.00 to GDP and −1.00 to other
sectors** at Q1: market GVA falls one-for-one. At IG2 (L119B) it read GDP −0.02 / other −1.02, and before IG2 the discrepancy absorbed it
(−1.21). `[stated]`, `dd_twin/probes/sector_layer_report.txt` section (D).

**Why, and it matters for a ruling.** §1.-534 WITHDREW the PEER-A rent device (ruling A) on the ground that the market-demand ACCUMULATOR
already routed rent through dwelling capital (`AU_K_DW_USE·au_s_crent·(au_m_crent − au_m_cnr)` inside `AU_Q_NM_DEM_L`). **IG2 then made that
accumulator a REPORTING object:** market GVA is now the level residual of GDP(E), and consumption does not respond to dwelling SUPPLY. So the
ground on which ruling (A) was withdrawn no longer holds for the level. `[inferred]` from the two entries and the leak line; **measure it**
before writing it as fact.

**What the note must measure (Tier 0, R0, scratch copies only):**
- the leak split on the dwelling arm (GDP / market / TLS) at Q1, Q4, Q20;
- what OD output is in the data (imputed rent, which is consumption): the share of `AU_HH_COR` that is rent, with `s_crent_val` 0.2176 from the
  bridge;
- for each option, the same leak line and the no-shock dwellings share.

**Options to put to the principal (measure each, recommend one):**
- **(a) the rent device after all:** consumption = non-rent host + `AU_C_RENT = xr·exp(AU_KDW_L(−1))` (PEER-A `cre = xrcre·kdw(−1)`), so OD
  output and rent share one driver and a dwelling supply move is delivered to GDP through rent. `ROW_IG1A_SPEC.md` scoped it: data (ABS 5206
  HFCE by purpose, rent) and a re-based consumption host with ten readers.
- **(b) re-cast the dwelling gap shock:** `res_AU_YHAT_DW_GAP` stops being a supply shock (OD output is fixed by the stock) and becomes a
  rent-consumption shock. That is the IG6 pattern for non-market, where `eps_nmk` becomes a leaf-productivity shock.
- **(c) disclose and keep:** a pure dwelling supply shock is a port artefact with no economic counterpart once OD output is κ = 1 capital.

## 5. Lessons from the session that wrote this (apply them)
1. **Level vs drift:** tabulate Q1…Q400 AND the Q1→QT change before calling a gap a drift. A ruling was taken on the wrong one
   (IG2-T0, §1.-537/-538).
2. **One aggregate host cannot carry two contents:** IG3's λ attempts failed until the export split (§1.-544). Look for the same shape in
   employment: one host carrying market and non-market.
3. **A diagnostic in a battery can read a parameter a row removes.** L119A died in `pf_gates_twin.m`'s W3d7. Grep the gate and probe scripts
   for every removed or renamed name before a battery.
4. **Anonymous MATLAB handles capture globals at creation** (`pv = @(n) M_.params(…)` returned a stale λ); a `%` comment on a code line swallows
   what follows it.
5. **History/projection seams** in any ratio or smoothed object: history carries the EXACT object, and a smoothed one is for estimation only
   (§1.-546).
6. **A parameter can be declared in the joint model only through another block's cherrypick** (`au_x_qm_leff`, §1.-546); moving an equation
   can orphan it.

## 6. Records this session writes
Register entry above §1.-549 (next id **§1.-550**); `ROW_IG5_SPEC.md` and `DWELLING_SUPPLY_SHOCK_REVIEW.md` beside this file; memory updated.
**Build nothing. Never commit unless the principal asks; leave the tree dirty and report.**
