<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | written 2026-09-27 by ladder-analyst (read-only), BEFORE any E4b build | R120, R129 | register 1.-664 -->
BUILD AMENDMENT: row NL4-E4b, the CPI aggregate as a Lowe level index
Rulings: R120 (BUILD stands, own row, HY-S mandatory) and R129 (P-rows are predictions unless the spec makes them STOPs).
Governs `apply_NL4E4b.py`, `nl4_e4b_controls.m` and `cpv_e4b.py`. Append to `research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md` after §A2.5.

I edited nothing and ran nothing. Tags: [S] = read or grepped in the current tree, [I] = inferred, [A] = assumed.
- Anchor counts come from `Grep` (multiline where the anchor spans lines) on the current tree.
- That tree carries E3r's uncommitted edits to `supply.m`, `supply.mod` and `build_dbase.m`. No `prices.*` file is modified [S git status], so E3r's fate does not move any anchor below.

### F — findings that change the spec's A2.1–A2.4. Read these first.
**F1. The spec's "res_AU_PQ_C … is CARRIED (trailing-window mean)" is false under the default baseline [S].**
- `twin_baseline.m:272` defaults to `res_carry='rebase'`.
- `:148` zeroes every `res_*` on the projection.
- The carry block at `:490` runs only when `res_carry ∉ {none, rebase}`. The `:538` list is inside it.
- So in every default run (pilot, mini, gates) `res_AU_PQ_C ≡ 0` on the projection, before and after the row.
- C-CARRY is therefore a zero-by-construction reading on the default path. Its only live content is the non-default `TWIN_RES_CARRY=hosts` path. It is a disclosure; no bar applies.

**F2. The spec's base quarter k is ambiguous, and one reading breaks PORT-EXACT [S/I].**
- The spec defines k two ways: "k = last all-finite quarter" (§1 item 3) and "launch base k = the last history quarter, T0: 2025Q4" (§0).
- CPI data reach 2026Q1 (`build_dbase.m:4`). Mining and dwellings end 2025Q4 (`:29`, `:54`, `:237`) [S].
- twin_baseline's launch `last` is the last finite AU_IB_M (register 1.-628; `ydom_launch_shares.m:16-30` asserts the same) [S].
- Whether all four component rates are finite at 2026Q1 cannot be read without MATLAB [A].
- If they are, the literal "last all-finite" base puts R(last) ≠ 0. The launch shares then differ from w at first order, which the spec's own D-b3/D-b4 call PARTIAL.
- **Fix:** base at `kL` = the last finite `dbase.AU_IB_M` (read at `prices.m:1861` [S]), and run the law on to `kE` (the last all-finite quarter).
- C-E4b (i) is then tested at kL, and at twin_baseline's own `last` (C-LAUNCH). Both implement the spec's §0 wording; neither is a new bar.

**F3. The spec's variable names collide in `prices.m` [S].**
- `PJ` is the production model_object struct (`prices.m:45`; `pprod` at `:46` captured it).
- `R`/`L` are loop locals at `:683`.
- Every new local takes the prefix `lw_`.

**F4. R101(e) launch rebase: NOT needed. A rebase would be wrong [I, algebra on stated code].** R101(e) (§1.-620) applies where "an exact form sits at a different launch level". E4b has no such level:
- (a) Nothing reads the CPI level except through a rate. The only AU_PQ readers are joint `:2241` (AU_PIBAR, `diff(log(AU_PQ(-1)))`), `:2244` (AU_PI_GAP, `diff(log(AU_PQ))`) and `:2643` (its own law) [S].
- (b) AU_PI_AU has no lagged reader. Its readers are `:2625` (NONTRAD) and `:2643` only [S]. So the history move reaches the projection only through `AU_LOWE_R_j(last)`, which is 0 by the base choice.
- (c) At launch the shares are w exactly. AU_PQ(last) is data. The only Q1 difference is the within-quarter Jensen term `100·[log Σw e^{π_j(Q1)/100}] − Σw π_j(Q1) ≥ 0`, which is a RATE, bounded by T0's no-shock growth-wedge maximum of 2.29e-4 %/q.
- (d) A launch constant cannot remove a rate term. A constant in the rate law is a permanent inflation bias and would break LR4.
- Contrast E4a's F1: there, an OLS constant shifted a target LEVEL inside the rebase table. Here there is no OLS, no target and no RB row.

**F5. C-E4b (iii) is near-tautological** (the vectorised form re-computes the loop's own formula), E3r's K-ID class. Disclosed, not relied on. The independent evaluation is Check H (Python, against the compiled joint).

**F6. HY-S's arm for E4b is not defined.** HY-S is the token `HY NO-SHOCK REFERENCE … : true` (spec :161, `lr_probe.m:334`). The arm is set here, before the build, to `eps_pibar_perm`, the row's own LR4 wall arm.

**F7. C-PV is derived mechanically, and the admissible set is EMPTY [S grep].** See §3 C-PV.

### §0 THE OBJECT
**The current form** (`prices.mod:1692-1695`; joint `:2714-2715` on the on-disk E3r blob f417e293c319) [S]:
- `AU_PI_AU = Σ w_j π_j`, residual-free.
- Weights: `au_cpi_w_food` 0.17, `_en` 0.07, `_rent` 0.065 on `(AU_PIBAR + AU_PI_Q_DW)`, core 0.695 (T0:12) [S].

**Units:**
- AU_PI_AU, AU_PI_AU_FOOD/EN/CORE, AU_PIBAR and AU_PI_Q_DW: PERCENT (%/q). The rent leg sums AU_PIBAR + AU_PI_Q_DW [S]; AU_PI_Q_DW's steady state is 0 [A].
- AU_LOWE_R_j: FRACTION (log relative level).
- res_AU_PQ_C: FRACTION (`prices.m:2754`) [S].

**Steady states and bases:**
- AU_PI_AU's steady state: au_pi_ss + AU_PITAR_DEV [I].
- AU_LOWE_R_j base: **launch-zero at kL.**
  - The four are unit-root relative levels tied by the identity Σ w e^{R} ≡ 1, which the law preserves exactly [I, algebra].
  - Their steady-state value is path-dependent (the Lowe basket), not unique.
  - They enter only lagged (`(-1)`), so no terminal condition is read in the PF regimes [I].
  - The existing level accumulators (AU_P_FOOD_L etc.) are unit roots already [S :1649], so this adds no new class.

**Bases the row does not touch:** the component levels' ECM-zero-at-launch (`prices.m:1112-1121`) and au_pcom_norm. Neither is involved.

**Data regressors:** none. Nothing is estimated on these objects. The prices host's OLS range is 1996Q2..2025Q4 (`prices_block_report.txt:3`) and does not read them [S].

**What the row does NOT change:**
- the weights (`port_ag`, AG-C4);
- AU_PQ data and AU_PI_GAP history (`build_dbase.m:140,337`, from data CPI [S]);
- the Taylor rule, the h-vectors and belief layer (closed), the rebase doctrine;
- `rebase_calibration.txt`, held under R102 (`rebase_calibration_HOLD.txt` [S]);
- the COVERAGE count (D-b4).

### §1 THE CHANGE (apply_NL4E4b.py, `--root`; scratch dry run first, per E4a)
Sentinel: `ROW NL4-E4b` occurs 0 times under `dd_twin/`, and `AU_LOWE` occurs 0 times [S]. The script refuses a second run.

| # | file | anchor (verbatim) | count | action |
|---|---|---|---|---|
| E1 | prices.mod | whole line `AU_PI_AU_NONTRAD` (:302, regex `^AU_PI_AU_NONTRAD$`) | 1 | insert after it 4 lines: `AU_LOWE_R_FOOD` / `AU_LOWE_R_EN` / `AU_LOWE_R_RENT` / `AU_LOWE_R_CORE`. No comments, no `;`, no brackets |
| E2 | prices.mod | the 3 lines :1693-1695, `  AU_PI_AU = au_cpi_w_food*AU_PI_AU_FOOD + au_cpi_w_en*AU_PI_AU_EN` … `+ (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*AU_PI_AU_CORE;` | 1 | replace with the spec's 4-line Lowe law (A2.1 §1 item 2, verbatim), then the 4 tagged R laws (below) |
| E3 | prices.mod | `  // au_pac.mod:2293 -- the CPI as a structural aggregate. RESIDUAL-FREE, as production's is.` (:1686) | 1 | insert ABOVE it: `  // [superseded] NL4-E4b 2026-09-27: the linear aggregate is now the Lowe level form below` |
| E4 | prices.m | :1634-1635 `piau   = port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...` / `       + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data) + ag_core_w*picore;` | 1 | the history by the law (below) |
| E5 | prices.m | `dbase.AU_PI_AU          = dseries(piau,   dbase.dates(1), 'AU_PI_AU');` (:1639) | 1 | insert after it: `lw_nm = {'AU_LOWE_R_FOOD','AU_LOWE_R_EN','AU_LOWE_R_RENT','AU_LOWE_R_CORE'};` and `for jl = 1:4, dbase.(lw_nm{jl}) = dseries(lw_R(:,jl), dbase.dates(1), lw_nm{jl}); end`. Placed above the first estimator call (`:2007/:2011`, trap 17) [S] |
| E6 | prices.m | :1794-1798 AG-C3 (`ag3 = piau - (port_ag…` through `…own weighted sum (max %.3e)', max(abs(ag3)));`) | 1 | C-E4b (below). `ag3` has no other reader [S] |
| E7 | prices.m | `fprintf(fid, '  CONTROL AG-C3 (AU_PI_AU equals its own weighted sum): PASS\n');` (:2564) | 1 | the C-E4b report line (all seven arms and kL/s0/kE dates) |
| E8 | prices.m | `     'AU_RER_PQ_GAP'}, false);` (:2867) | 1 | insert before it: `     'AU_LOWE_R_FOOD', 'AU_LOWE_R_EN', 'AU_LOWE_R_RENT', 'AU_LOWE_R_CORE', ...` |
| E9 | prices.m | `                'AU_XN_L', 'AU_CN_L', 'AU_IHN_L', 'AU_PI_AU_TRAD', 'AU_PI_AU_NONTRAD'};` (:2892) | 1 | insert before it: the same 4 names plus `...`. The A-C7 two-way guard (`:2894-2904`) then asserts each name has an equation and ≥ 2 quoted occurrences |

**E2's R laws:** `[name='AU_LOWE_R_FOOD']` / `AU_LOWE_R_FOOD = AU_LOWE_R_FOOD(-1) + (AU_PI_AU_FOOD - AU_PI_AU)/100;`
- Likewise `_EN` (AU_PI_AU_EN), `_RENT` (`(AU_PIBAR + AU_PI_Q_DW - AU_PI_AU)/100`) and `_CORE` (AU_PI_AU_CORE).
- Bridges: `100*log(`, `/100` inside each `exp`, and `/100` on each R law.
- LHS bare; `model;` is nonlinear (`prices.mod:826`) [S].

**E4's body** (`lw_` names; UNITS comment: PJ PERCENT, R FRACTION):
```
lw_PJ = [pifd, pien, Bq + dbase.AU_PI_Q_DW.data, picore];
lw_W  = [port_ag.au_cpi_w_food, port_ag.au_cpi_w_en, port_ag.au_cpi_w_rent, ag_core_w];
lw_lin = lw_PJ*lw_W';                          % the linear aggregate, kept only for C-E4b (vi)/(vii)
lw_fin = all(isfinite(lw_PJ),2); lw_kE = find(lw_fin,1,'last');
lw_s0 = find(~lw_fin(1:lw_kE),1,'last') + 1; if isempty(lw_s0), lw_s0 = 1; end
assert(lw_s0 >= 2 && all(lw_fin(lw_s0:lw_kE)) && ~any(lw_fin(1:lw_s0-1)), 'prices ROW NL4-E4b: component rates not one contiguous block (s0 %d kE %d)', lw_s0, lw_kE);
lw_kL = find(isfinite(dbase.AU_IB_M.data),1,'last');   % the twin_baseline launch (register 1.-628)
assert(lw_kL >= lw_s0 && lw_kL <= lw_kE, 'prices ROW NL4-E4b: launch %d outside [%d,%d]', lw_kL, lw_s0, lw_kE);
lw_X0 = -sum(lw_PJ(lw_s0:lw_kL,:),1)/100;
lw_R = nan(numel(Bq),4); lw_R(lw_s0-1,:) = lw_X0 - log(lw_W*exp(lw_X0)');
piau = nan(size(Bq));
for t = lw_s0:lw_kE
    piau(t) = 100*log(lw_W*exp(lw_R(t-1,:) + lw_PJ(t,:)/100)');
    lw_R(t,:) = lw_R(t-1,:) + (lw_PJ(t,:) - piau(t))/100;
end
```
- R is NaN before s0−1 and is generated by its law, never flat-filled.
- s0−1 precedes AU_PI_AU's first finite quarter, so twin_baseline's `obs`/`firstinv`/`last` (`:133-136`) cannot move [I]. C-LAUNCH asserts it.

**E6: C-E4b, whole series. Each arm must hold, else `assert` and the pilot aborts:**
- (i) max|lw_R(kL,:)| ≤ 1e-12.
- (ii) max|e^{R}·w − 1| ≤ 1e-12 on every finite row.
- (iii) law re-evaluation ≤ 1e-12 (F5: tautological, disclosed).
- (iv) K-HOM: the construction re-run with c = 0.3 added to all four rates moves piau by exactly c on s0..kE, to 1e-12.
- (v) Jensen: min over s0−1..kE of [log(e^{x}·w) − x·w] ≥ −1e-15, where x = X0 + cumsum(PJ/100).
- (vi) arm L: max|piau − lw_lin| on s0..kE ≥ **1.145e-4** %/q, with the max printed. It reads 0 on an unpatched build.
- (vii) `isequal(isfinite(piau), isfinite(lw_lin))`: the finite mask is unchanged (the spec's own statement).

**Check T phrase hygiene** [S `check_twin_claims.py:84-109`]:
- No new comment line in `prices.m`/`.mod` may contain a CLASS D/X/R phrase (`has no`, `there is no`, `nothing reads`, `is absent`, `held fixed`, `is exogenous`, `no reader` …) on a line naming an AU_* variable, unless the line carries `[superseded]`.
- E3's line is skipped by `SUPERSEDED_RE` (:151). No existing candidate's 3-line window (:306) crosses the insertion point, so no pin hash moves [I].

**Check V / Check X / Check D:**
- No parameter is added, so Check V has no new tag and Check D no new substring risk.
- X-S2 (`check_twin_structure.py:20-31`): the 4 new variables are read by their own lag and by AU_PI_AU, so they are not "declared-unread". No pin act [I].

**New files:**
- `research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4b_controls.m`: C-LIVE, C-LAUNCH, C-NS, C-CARRY, C-W3.
- `cpv_e4b.py`, built on the cpv_e4a template.
- `evidence_E4b/pre/`: every block's `parameter-values.inc` and `parameters.inc`, the block reports, the joint, `dbase_updated.mat`, and `NL_TAG=E4bpre nl_baseline_snap`. The snapshot names the E4b-start state: L162A plus E3r if E3r lands.

### §2 PREDICTIONS (all are predictions under R129 unless §4 names them)
Whole-model, before the table:
- mod_sha1 changes. Joint: endo +4, exo +0, params +0 [I].
- Every `parameter-values.inc` and `parameters.inc` is byte-identical. The mint files change stamps only [I].

| # | prediction | what else would produce it |
|---|---|---|
| P0 | Scratch dry run: E1–E9 each apply once; the sentinel refuses a rerun | — |
| P1 | Pilot ALL PASS by its log. C-E4b (i)–(vii) pass. kL = 2025Q4 [I, T0:70]. kE printed (2025Q4 or 2026Q1 [A]). Arm L on history ~1e-3..1e-1 %/q [I: 30 years of energy/food relative-price drift] | arm L = 0 means the history stayed linear (C-E4b fires) |
| P2 | Check H PASS. The 6 owned rows (AU_PI_AU, AU_LOWE_R_×4, AU_PI_AU_NONTRAD) are clean at < 1e-10 (`check_identity_histories.py:60`). H3 unchanged (no NOEVAL). `--negative` fires. None of the six is pinned today [S] | a NOEVAL means R was not written to dbase (E5 missing) |
| P3 | C-LIVE (joint `[blockname='',name='AU_PI_AU']` line, order-free): `log(` 1, `exp(` 4, each `AU_LOWE_R_<j>(-1)` 1, and `AU_PI_AU_FOOD*au_cpi_w_food` 0 (1 today, joint :2715 [S]). Each `[name='AU_LOWE_R_<j>']` line exists (0 today) | a byte-identical mini is also what a build that never compiled produces; C-LIVE and mod_sha1 tell them apart |
| P4 | C-PV PASS with 0 parameter moves anywhere. The dbase diff moves exactly {AU_PI_AU, AU_PI_AU_NONTRAD, res_AU_PQ_C} and adds 4 series [I] | 0 moves is also what a non-applied edit produces; P3 separates |
| P5 | HY-S (`LR_REGIMES=HY LR_ARMS=eps_pibar_perm`, :334) true. C-HY (`LR_REGIMES=MCE,HY LR_ARMS=eps_c`, :244 and :334) true. Both are calibrated on the pre tree first (must read true) | false = the §1.-648 class |
| P6 | C-NS on the R0 no-shock path: max\|AU_PI_AU − Σw π_j\| ≈ 2.3e-4 %/q (±50 %), against the bar ≥ 1.145e-4 [I: T0 PE 2.29e-4, T0:44] | 0 = a dead Lowe form; this control is what separates it |
| P7 | No-shock against E4bpre: Q1 ΔAU_PI_AU ∈ [0, 2.29e-4] %/q (PE sign ≥ 0 by F4(c)); Q1 Δlog CPI ≤ 2.3e-6; max\|ΔAU_PI_AU\| ≤ 5e-4 %/q; policy rate ≤ 0.1 bp; GDP ≤ 0.002 %. The sign of 100ΔJ after Q1 is a measured disclosure (spec P4) | GE feedback through AU_PIBAR (:2241) |
| P8 | C-CARRY: default-path res_AU_PQ_C = 0 exactly, pre and post (F1). The 'hosts'-mode carried window mean moves by −mean_w(ΔJ), printed. The history mean of res_AU_PQ_C moves by +J(s0−1)/N ≥ 0 if kE = kL [I, algebra] | — |
| P9 | Mini: 0 new unpinned rows; every arm solves; LR1/LR2 exact. LR4 `AU_PI_AU` and `cpi_infl` dev@T within ±1e-3 of pre in R0, MCE and HY [I: SS algebra exact; the second-order term Σ(s_j−w_j)(π_j−π̄) → 0 at T]. Reference margin is about 0.049 against tol 0.05 (L161A-era +1.000166 / +0.999406 / +0.999601, `evidence_L161A/mini_E1E2d_lr_report.txt:1584,1620,1656` [S]) | "unchanged" is also what a dead form produces; P6 separates |
| P10 | Arms: \|ΔAU_PI_GAP\| ≤ 1.5 % of each arm's own response; the largest is eps_tot_perm (T0 0.91 %) | — |
| P11 | pf_phase2 PASS; gates-only ALL WALLS PASS. W3E-R: every host within ±3.6e-4 of its E4b-start ρ, and all PASS at 0.99288. On L162A, HH_COR is 0.98825, margin 0.0046 (`pf_gates_twin_report.txt:173-179` [S]). Even adding E3r's +7.8e-4 bound, the margin is ≥ 10× E4b's bound [I] | the wall decides; a FAIL is not re-read |
| P12 | Guard sweep clean: Checks T, V, X (S2 at its pin), D, H, S/F (endo +4). `rebase_calibration` prints STALE (hash moved; held under R102): disclosed | an S2 +4 means an R law was not written |
| P13 | D3: CPI cells move ≤ 1 %. Before the build, the builder lists every CPI class cell (`probes/class_table_report.txt`, vintage read off its stamp) with \|peak\| < 1 % of its own scale [A] | — |

**P4b (fragile pairs).** These are pairs in `dd_twin/parity/biphasic_legs.csv` with lobe ratio ≥ 0.95 [S]:
- `eps_ustar | cpi_inflation_qtr_pp`: twin ratio 0.99941, `t1b_sign_ok` 0, T1b-NEGL.
- `eps_s | business_investment_pct`: cert ratio 0.9715, sign_ok 1, LOBE-ORDER.
- `eps_g | business_investment_pct`: cert ratio 0.9878, sign_ok 1.
- `eps_g | govt_investment_pct`: cert ratio 0.9785, sign_ok 1.

The file belongs to the parity battery retired at §1.-580, and no T1 label is scored at this row. **Under the refined 3(b), an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.**

### §3 CONTROLS (each can be seen to fail; the whole series)
Gate order: apply → pilot (by its log; C-E4b runs inside it) → Check H → C-LIVE, C-LAUNCH → C-PV → HY-S + C-HY → C-NS, C-CARRY and C-Q1 (disclosure) → 16-arm mini → pf_phase2 → gates-only (W3E-R) with C-W3 → guard sweep.

1. **C-E4b (i)–(vii)** (E6). Negative: arm (vi) reads 0 on the pre tree.
2. **Check H** (P2). Negative: `--negative` must fire.
3. **C-LIVE** (P3). Negative: every arm is inverted on the pre joint.
4. **C-LAUNCH** (new file). It reads `[init,~,~,last] = twin_baseline(T)` pre and post, and requires:
   - `last` unchanged;
   - `init.dates(1)` unchanged;
   - `max_j |init{AU_LOWE_R_j}(last)| ≤ 1e-12`.
   - Negative: the same read at `last−1` exceeds 1e-8.
   - This is F2's implementation of spec (i) and the mask statement, not a new bar.
5. **C-PV** (`cpv_e4b.py`), derived mechanically before the build (F7). Method:
   - (a) The moved-history closure is seeded with {AU_PI_AU, AU_LOWE_R_*}. It adds every series whose construction reads a member, by grep over `dd_twin/**/*.m` and every `simulation/**/*.inc`, iterated to a fixpoint. That gives {AU_PI_AU, AU_PI_AU_NONTRAD (prices.m:1746), res_AU_PQ_C (prices.m:2764)}. No other block `.m` or `.inc` names any of them [S grep: only `prices.m`, `simulation/estimation/prices/*.inc`, `twin_baseline`, probes and comments].
   - (b) A block is admissible iff its estimator inputs intersect the closure. Estimator inputs are its estimation `model/endogenous/exogenous.inc` names plus its `.m`'s `dbase.X` reads. Only prices qualifies, and its estimators (`pac.estimate.nls` :2011/:2027 on AU_PRICE_PAC) read none of the closure.
   - (c) Admissible blocks may move only their `<- ESTIMATED` names (grepped from `<block>_block_report.txt` at run time; prices has none [S]), identity complements, and own `h_pac_<h>_*`/`pac_<h>_*` re-mints.
   - ⇒ **Allowed parameter moves = ∅.** Every block's `parameter-values.inc` and `parameters.inc` is byte-identical. Only prices' `model.inc` and `endogenous.inc` may change.
   - (d) After the build, a whole-range, NaN-aware, bitwise diff of `dbase_updated.mat` pre vs post measures M. The admissible set is recomputed on M by (b), which is the E4a lesson (direct grep missed indirect readers). Any M beyond P4 is disclosed as a prediction miss.
   - Anything else → STOP.
   - Negatives (`--selftest`, each must STOP): a byte change in employment's inc; an extra prices parameter; `h_pac_pq_component1_constant` moving; the closed `au_ecm_pac_w` moving in wages; a deleted block; `au_pc_lvl0` moving (a prices constant built from history that must not move, built from AU_P_C_L [S :1990]).
   - The dbase diff's own negative: an injected move in AU_PI_GAP is listed.
6. **HY-S and C-HY** (P5). Both are calibrated true on the pre tree first; the false branch is on record (§1.-648).
7. **C-NS** floor ≥ 1.145e-4 on the post no-shock path. Negative: 0 on the pre path.
8. **C-Q1** (`NL_TAG=E4b NL_REF=E4bpre`): **the spec sets no Q1 bound for E4b, so C-Q1 carries no STOP.** P7 is disclosed.
9. **C-CARRY** and **C-W3** (ε per window from the gates' E(M)/E(L1)/E(L2)): disclosure only.

The coder's digest must print:
- every C-E4b arm and the kL/s0/kE dates;
- the Check H owned rows and H3;
- the C-LIVE counts and C-LAUNCH;
- the C-PV verdict with the moved-series list M;
- the HY-S and C-HY tokens;
- C-NS;
- the P7 table at Q1/4/8/20/40/100/200;
- the mini score;
- the LR4 rows in all three regimes;
- pf_phase2;
- W3E-R per host (ρ1, ρ2, before and after).

### §4 KILL CLAUSES (the spec's A2.4, with E4a's per-row gates)
1. PILOT ABORTED by its log (including any C-E4b assert); HY-S or C-HY false; a PF own-rate REFUSAL on any host; or Check H FAIL on an owned row → **STOP** (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → **REVERT**. Check Z growing unadjudicated also falls here.
3. Per row: pf_phase2 FAIL, gates-only with any wall FAIL, or W3E-R FAIL/VOID on any host → **REVERT**. **The LR4 AU_PI_AU wall in any regime → REVERT.** The spec's clause 3, verbatim: "Own battery: a new D0 outside R96/R99; a lost D3 sign; any D5 wall (W3E-R FAIL/VOID); a D2′ implausible cell; LR1/LR2 not exact; (E4b) the LR4 AU_PI_AU wall → REVERT."
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
   - The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
4. Any §3 control fails → **STOP**. This includes C-E4b, C-LIVE, C-LAUNCH, C-PV (any parameter move, any `h_pac_*` move, or a negative that does not fire), the C-NS floor, and Checks V, X, T or D.
5. Check H breaks an identity this row does not own → fix the construction, never the pin.

Comparator bands are warnings. Only the gate walls block.

### §5 RISKS
- **R-LR4 (low).** Exact at the steady state by algebra; the recorded margin is about 0.049. The only threat is non-convergence of the components by T, which is second order in (s_j − w_j) [I].
- **R-HH_COR (low).** E4b's direct worst case is |Δρ| ≤ (1/50)·ln(1.0091/0.9909) = 3.6e-4, about 8 % of the 0.0046 margin. Combined with E3r's 7.8e-4 bound it is still ≤ 25 % of the margin [I]. A permanent commodity move shifts R_j permanently. That rescales both late windows about equally, so ρ moves at second order [I].
- **R-Q1 (none by F4).** No launch-level object exists.
- **R-HY (the reason R120 mandates HY-S).** This is the first exp/log in the CPI loop. The Newton Jacobian becomes state-dependent but is smooth [I]. HY-S runs before the mini.
- **R-k (F2).** If kE > kL, the literal spec would base at kE. E4 plus C-LAUNCH prevent it.
- **Landing hand acts** (under §1.-663, the agent applies and discloses them):
  - coverage `pi_au | AU_PI_AU` PORT → PORT-EXACT (D-b4, R105). The count does not move.
  - the `[superseded NL4-E4b]` mark on the spec's A2.1 "CARRIED" sentence (F1).

Files:
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/prices.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/prices.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/twin_baseline.m (read only; :148, :272, :490, :538)
- /Users/davidstephan/Documents/AUSPAC/dd_twin/model/consumption_joint.mod (:2241, :2244, :2625, :2643, :2714-2715)
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/check_identity_histories.py
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/check_twin_claims.py
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/check_twin_structure.py
- /Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_probe.m (:244, :334, :619-622)
- /Users/davidstephan/Documents/AUSPAC/dd_twin/gates/pf_gates_twin_report.txt (:173-179)
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/biphasic_legs.csv
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/cpv_e4a.py (template)
