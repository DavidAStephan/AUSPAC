<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | written 2026-09-27 by ladder-analyst, BEFORE any E4a build | rulings R116, R119, R126 (register 1.-659) -->
## SPEC AMENDMENT: row NL4-E4a (R116, R119). Append to `research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md`

I edited nothing and ran nothing. Tags: [S] = read in the tree, [I] = inferred, [A] = assumed. Anchor counts come from multiline `Grep` counts on the current tree. That tree carries E3r's uncommitted edits to `build_dbase.m`, `supply.m` and `supply.mod`.

### F: three findings that change the plan. Read these first.

**F1. T0's "Q1 step = ecm·Δconst" is not the Q1 step in the default baseline [I, algebra on stated code].**
- **What the code does:**
  - `imports.m:192-193` writes the refitted target back as `AU_M_O`'s history, and `:357` saves it [S].
  - `twin_baseline.m` defaults to `res_carry='rebase'` (:272) [S].
  - `res_AU_M_O` is a mode-'T' row of the RB table (:354) [S]. Its add-factor is `af = mean_{12q}(log AU_M − AU_M_O_hist) − ybar` (:432-460) [S].
  - `tgtshift` also puts `af` on the launch state (:462, :975) [S].
- **The consequence:** a constant shift in the target's OLS constant (Δconst) is re-centred away exactly. After E4a the ECM gap the host reads at Q1 moves by `ecm·[s(k) − mean_w s]`, where `s(t) = (V(t) − V(k)) + 0.8576·ΔYNMD(t−1)` and `V` is exact IAD minus linear IAD. It does not move by `ecm·Δconst = −2.5736e-4` [I].
- `PREREG_NL4_WAVE1.md:42` says "the residual no-shock Q1 imports-target step equals Δconst". That is wrong under the default baseline. Mark it `[superseded NL4-E4a]`.
- **The fix proposed in `apply_NL4E4a.py`'s docstring would inject the error, not remove it.** It adds "−Δconst on `res_AU_M_O`", which would introduce a Q1 step of `−ecm·Δconst = +2.57e-4` [I]. **Do not build it.**
- **What satisfies R101(e) and R116:** RW1c's actual mechanism (register §1.-561: the launch-quarter distance replaces the window mean, and the launch state is shifted by the same amount). With it, the row-induced Q1 ECM gap is exactly zero, whatever the constant absorbs [I].
- **The cost:** it also removes the record's own imports window-versus-launch gap. That gap is not measured, so control C-RB0 below isolates it and can STOP the row.
- R116 is followed as written. Whether to revisit R116 in light of F1 would be **ruling R126 (the principal's)**. It is not taken here.

**F2. `N_iad_tw` has one reader outside the equation block [S].**
- Its live readers are `imports.mod:200-206` (the seven `w_iad_*` assignments, which this row removes) and **`imports.m:46`** (`N_full = pval('N_iad_tw')`, CHECK A).
- Every other hit is a research snapshot or the generated `blocks/imports/model/json` [S, whole-repo grep].
- So removing it needs CHECK A rewritten (edit N3). After that edit it is read by no equation, and removing it keeps Check X S2 at its pin [I].

**F3. `apply_NL4E4a.py` has four defects beyond R119's two.**
- **(a) Check V.** The seven primitives `mu_iad_c/ib/ih/g/x/ig` and `om_iad_ibm` become cherrypicked live parameters. Today they are absent from `imports/parameter-values.inc` [S], and the rules that print the equation and cherrypick it make them live after the edit [I]. No block report prints them as tagged value lines [S, grep], so Check V would FAIL with 7 UNTAGGED (`check_provenance.py:89-165`) [I]. Fixed by edit N5.
- **(b) C-IAD arm L cannot fail.**
  - Its `iad_wedge = iad_ex − iad_geo` is not launch-normalised, so the constant c0 (≈ 0.106, see P2) dominates, far above its bar of 1.27e-3 [I].
  - Its bar is also taken from T0's projection maximum, not a history number.
  - Fixed by edit N6.
- **(c) The spec's C-LIVE token is order-dependent.** Dynare reorders operands in the aggregated text (`imports/model.inc:5` `AU_IAD_L*au_m_abs`; `:11` `log(AU_HH_COR)*w_iad_e_c`) [S]. So `log(mu_iad_c*AU_HH_COR` may read 0 on a live build (the E1 lesson, §1.-646). Restated in §3.
- **(d) The launch check is close to tautological.** `iad_launch_d` recomputes the same formula the helper used to set c0. Disclose it, as E3r's K-ID was disclosed.

**T0 disclosures [S, `nl4_e4_t0.txt`/`.m`]:**
- T0 ran on joint blob `1e12cb4958…`, the E1 build, not the record 491d626c. Δconst depends only on the seven data series and the weights, so it is unchanged since then [I].
- T0's E4a K-HOM line reads `false` (1.362) at both T. This is a defect in the control, not in homogeneity: `nl4_e4_t0.m:289-294` compares a launch-normalised wedge with an un-normalised one, so the residual is |ex0 − geo0|.
- The verdict does not gate on K-HOM (`KOK.e4a` reads only K-REP), and Δconst is computed in the history block, independently of K-HOM.

### §0 THE OBJECT
- **Production form:** `AU_IAD_L = Σ w_iad_j log D_j + res` (`imports.mod:235-239`; joint :2781) [S].
- **Exact form:** `log(Σ μ_j D_j) + au_iad_lvl0 + res`.
  - Units are FRACTION throughout: the log level, `au_iad_lvl0` (a log) and the μ (dimensionless). No bridge.
  - Base: `au_iad_lvl0` is chosen so AU_IAD_L(k) equals the linear value at k = 2025Q4 (the last finite `AU_IB_M`; `ydom_launch_shares.m:26-31` asserts the same quarter) [S].
- **Readers:**
  - AU_M SR: `diff(AU_IAD_L) − AU_G_IAD`.
  - AU_M_O LR at `au_m_abs = 1` (`imports/model.inc:2,5`) [S].
  - `AU_TB_GAP` reads `AU_M_O − log AU_M` contemporaneously (joint :2433) [S].
  - History: `build_dbase.m:1060` `dIADL` → M5 fixed point (:1116, :1131) → `AU_Q_NM_DEM_L` / `AU_YHAT_NM_DEM` (:1316) [S].
- **Estimated in `imports.m`:**
  - `au_imp_tar_const` only, by OLS with `au_m_abs` imposed at 1 (:188-196) [S].
  - Speeds by R89 (:203-225). Today both are PORTED: `au_ecm_pac_m` 0.048 at t 1.89, `au_m_pac_L1` 0.0804 at t 1.77 (`imports_block_report.txt:14-15`) [S]. The OLS has no intercept, and E4a moves both of its regressors [S], so **a t crossing 1.96 is a named risk** (STOP, see C-PV).
- **The rebase quantities:**
  - `Dm = log AU_M(k) − AU_M_O(k)` is a FRACTION (a log distance). `af = Dm − ybar` is a FRACTION.
  - `ybar` is AU_Y_GAP's window mean, already subtracted from a FRACTION today; the row does not touch it. That AU_Y_GAP is FRACTION class is [A].
  - T0's 2.57e-4 is FRACTION (dlog M per quarter) = 0.0257 %/q.
- **Unchanged by this row:**
  - `AU_IAD_E_L`, which stays geometric (spec §0).
  - `au_m_abs = 1`, `chi_m_cyc_w`, `au_gamma_m_*`, `au_wm_*`, `w_iad_e_*`, `g_iad_val` (same weights through `iw.*`).
  - `rebase_calibration.txt`, held under R102 (`rebase_calibration_HOLD.txt`) [S].
  - COVERAGE (`ln_d_iad_ne` stays PARTIAL).

### §1 THE CHANGE
Keep the script's E1–E7. All of their anchors occur once on the current tree:

| anchor | file | count |
|---|---|---|
| E1 IW_OLD | `iad_weights.m` | 1 |
| E3 w_iad_* assignment block | `imports.mod` | 1 |
| E4 header comment | `imports.mod` | 1 |
| E4 equation | `imports.mod` | 1 |
| E5 | `build_dbase.m` (with E3r's edits) | 1 |
| E7A | `imports.m` | 1 |
| E7B | `imports.m` | 1 |
| E7C | `imports.m` | 1 |
| E7D | `imports.m` | 1 |
| E7E | `imports.m` | 1 |

- The sentinel `ROW NL4-E4a` and `au_iad_lvl0` occur 0 times under `dd_twin/`, and `iad_exact_level.m` is absent [S].
- E5 keeps the helper's own k. `e3` is built at `build_dbase.m:1183`, after :894, and both helpers assert the same quarter [S].
- Split the script into `--stage rb` (N0) and `--stage model` (everything else) so C-RB0 runs between them.

**N0. `dd_twin/parity/twin_baseline.m`** (joins the file list under R119).
- Anchor, count 1: `        D = D - ybar;   % the uniform cyclical removal (0 unless TWIN_REBASE_YGAP=1)`
- It becomes:
```
        if strcmp(RB{k,1}, 'res_AU_M_O') && ~strcmp(getenv('TWIN_REBASE_MLAUNCH'), '0')   % ROW NL4-E4a (R116/R119): ON by default; '0' disables
            % ROW NL4-E4a: the RW1c mechanism (register 1.-561) on the IMPORT target -- the LAUNCH-QUARTER distance replaces the
            % window mean, so AU_M_O(-1) - log(AU_M(-1)) read at Q1 is -ybar whatever constant the target's OLS absorbs (R101(e)).
            % FRACTION throughout (log levels, a log distance); no bridge.
            Dmw = D;
            Dm  = log(dbase_full{'AU_M'}(last).data) - dbase_full{'AU_M_O'}(last).data;
            assert(isfinite(Dm), 'twin_baseline ROW NL4-E4a: no finite launch-quarter AU_M / AU_M_O');
            fprintf('  %-14s ROW NL4-E4a launch-quarter D = %+.10f replaces window mean %+.10f (diff %+.10f)\n', 'AU_M', Dm, Dmw, Dm - Dmw);
            D = Dm;
        end
        D = D - ybar;   % the uniform cyclical removal (0 unless TWIN_REBASE_YGAP=1)
```
- The block sits inside the RB loop, so YUP/ybar and tgtshift still apply, as for every real-demand target. No other RB row changes.
- It reaches all three regimes through X0 and init, the same route as the existing row [I].
- Check T phrase scan: clean [I].

**N1. `imports.mod` declaration.** This replaces the script's E2.
- Anchor, count 1: `N_iad_tw\nw_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x w_iad_ig\n`
- It becomes: `au_iad_lvl0   // ROW NL4-E4a: the launch-level constant, dd_twin/iad_exact_level.m\n`

**N2. `imports.mod:188-191`.**
- Anchor, count 1:
```
N_iad_tw = mu_iad_c*iad_w_c + mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m)
         + om_iad_ibm*iad_w_ib*iad_w_ib_m
         + mu_iad_ih*iad_w_ih + mu_iad_g*iad_w_gc + mu_iad_x*iad_w_x
         + mu_iad_ig*iad_w_gi;
```
- It becomes: `// ROW NL4-E4a: N_iad_tw (production's N_iad_ne) retired with the seven w_iad_* it normalised; the exact law reads mu_iad_*/om_iad_ibm raw and imports.m CHECK A recomputes the normaliser from the primitives.`
- Also prefix `[superseded ROW NL4-E4a]` to the two-line comment at `imports.mod:164-165` (`// production's N_iad_ne, au_pac.mod:1713. The ig leg…`, count 1).

**N3. `imports.m:46`.**
- Anchor, count 1: `N_full = pval('N_iad_tw');   % includes the ig leg, exactly as production's N_iad_ne does`
- It becomes:
```
N_full = pval('mu_iad_c')*pval('iad_w_c') + pval('mu_iad_ib')*pval('iad_w_ib')*(1 - pval('iad_w_ib_m')) ...
       + pval('om_iad_ibm')*pval('iad_w_ib')*pval('iad_w_ib_m') + pval('mu_iad_ih')*pval('iad_w_ih') ...
       + pval('mu_iad_g')*pval('iad_w_gc') + pval('mu_iad_x')*pval('iad_w_x') + pval('mu_iad_ig')*pval('iad_w_gi');   % ROW NL4-E4a: N_iad_tw retired; the ig leg included, as production's N_iad_ne
assert(abs(N_full - pprod('N_iad_ne')) < 1e-14, 'imports ROW NL4-E4a CHECK A: recomputed normaliser %.17g ~= production N_iad_ne %.17g', N_full, pprod('N_iad_ne'));
```
- `N_iad_ne` exists in `model_object.json` [S].
- Post-apply assertion in the script: `N_iad_tw` occurs 0 times in `dd_twin/{blocks,data,gates,probes,parity,aux}` sources, excluding generated JSON.

**N5. Check V tags.** Append to the script's E7D_NEW:
```
pn_iad = {'mu_iad_c','mu_iad_ib','om_iad_ibm','mu_iad_ih','mu_iad_g','mu_iad_x','mu_iad_ig'};
for k = 1:7
    fprintf(fid, '  %-24s = %.15f   <- PORTED (au_pac.mod io_bridge imp_* row; ROW NL4-E4a: read by the exact AU_IAD_L law)\n', pn_iad{k}, pval(pn_iad{k}));
end
```

**N6. Arm L fix in E7C.**
- Replace `iad_wedge = iad_ex(iad_fin) - iad_geo(iad_fin);` with a launch-normalised `iad_wn = (iad_ex - iad_geo) - (iad_ex(iad_k) - iad_geo(iad_k)); iad_wedge = iad_wn(iad_fin);`. Move the `iad_k = …` line above it.
- Set the bar to `0.5 * 5.36159e-03`. That is T0's history |mean_OLS| of the same launch-normalised wedge, and max|·| ≥ |mean| by construction.
- In the same block, add a Check D loop for `au_iad_lvl0` over `pnames()` in both directions (the C2-C5 idiom at `imports.m:158-166`). A joint grep for 10 candidate substrings found 0 [S].

**N7. The script's own text.**
- Strike the docstring "D6 ANALYSIS" and its "−Δconst" proposal, and the final "NOT BUILT HERE … rebase" prints.
- Point to this amendment.

### §2 PREDICTIONS
mod_sha1 changes at `--stage model` only. Every block's `parameter-values.inc` other than imports is byte-identical. Mint files are stamps only [I].

| # | prediction | what else would produce it |
|---|---|---|
| P0 | T0 as stated: Δconst −0.00536159, ecm·Δconst −2.5736e-4, BUILD [S] | — |
| P1 | Pilot ALL PASS by its log. WALL 10 max\|res_AU_IAD_L\| ≤ 1e-12. CHECK A/B/C/D/E true. C-IAD passes (history = law to 1e-12, same NaN mask, arm L ≥ 2.68e-3, K-HOM ≤ 1e-14) | WALL 10 failing = history ≠ law (`build_dbase` and `imports.m` disagree on c0 or k) |
| P2 | `au_iad_lvl0` = **+0.106 ± 0.001** [I: T0's K-HOM residual 1.362 = \|ex0−geo0\| with μ/N; add log N_iad_ne = −1.4684] | +2.830 = the other sign branch of the same residual (disclose, not a kill) |
| P2b | `au_imp_tar_const` = −0.34243 ± 0.0009 (Δconst plus chi·ΔYNMD, bounded by C-YNMD) [I] | an unchanged constant = the history is still linear (C-IAD also fires) |
| P2c | Both import speeds stay PORTED (t < 1.96) [I, weak: margin 0.07 on b0] | a flip = the history move crossing R89's line; STOP |
| P3 | C-YNMD: max\|ΔAU_YHAT_NM_DEM\|, max\|ΔAU_Q_NM_DEM_L\| ≤ 1e-3, **named risk** (the telescoped range of V × the M5 import loading) [I] | — |
| P4 | HY-S and C-HY read true | false = the §1.-648 class |
| P5 | Mini: 0 new unpinned; LR1/LR2 exact (homogeneity). Named risk: `LR2/eps_ustar_A/HY/AU_KB_NM` moves \|Δ\| ≤ 0.003 [I, weak] | "0 new" is also the not-compiled failure; C-LIVE separates the two |
| P6 | C-RB0: printed Dm − D_window. Terminal \|ΔM\| ≈ \|Dm − D_w\| [I]. No sign or size predicted (unmeasured) | — |
| P7 | C-Q1 (E4a against RB0, held): \|ΔYER\| ≤ 0.05 %, \|ΔM\| ≤ 0.3 %, u-gap ≤ 0.02 pp, Q1 \|ΔdlogM\| ≤ 1e-4 [I, weak: the SR leg V(Q1) − V(k)] | GE amplification |
| P8 | C-Q1M \|Δg\| ≤ 1e-10. NEG-1 fires and reads **not** within ±10 % of 2.57e-4 | a NEG reading ≈ 2.57e-4 = F1 wrong (the window row is not absorbing Δconst) → STOP, diagnose |
| P9 | Check X S2 = its pin (38 at §1.-643; no re-pin). Check V PASS, live set +1 net (−7 w_iad, +7 μ, +lvl0). Check T PASS. Check H owned rows CLEAN (AU_IAD_L, AU_IAD, AU_Q_NM_DEM_L; row names [A]), all others unchanged | S2 +1 = N1–N3 not applied |
| P10 | W3E-R HH_COR within ±5e-4 of its E4a-start value (L162A 0.98825, margin 0.0046) [I, GE only, unbounded]. Other hosts within ±1e-3 | the wall decides; a FAIL is not re-read |

**P4b (fragile pairs).** `biphasic_legs.csv` belongs to the retired parity battery (§1.-580), so no T1 label is scored and no fragile pair is pre-registered. Under the refined 3(b), an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.

### §3 CONTROLS (each can be seen to fail; the whole series)
**Before any build: `evidence_E4a/pre/`.**
- Every `parameter-values.inc`, the block reports, `dbase_updated.mat`, and the AU_YHAT_NM_DEM / AU_Q_NM_DEM_L histories.
- `NL_TAG=E4apre nl_baseline_snap`.
- The E4a-start record is L162A, plus E3r if E3r lands; the snapshot names which.

1. **C-RB0.** After `--stage rb` only (same mod_sha1), run `NL_TAG=E4aRB0 NL_REF=E4apre`.
   - The row-scope bar is P7's bounds on every quarter to Q200. A breach is a STOP: the imports rebase then needs its own row, which is ruling R126 and the principal's.
2. **C-Q1M.** The quantity is `g = au_ecm_pac_m·(AU_M_O − log AU_M)` at `last`, read from the **`init` twin_baseline returns** (R0, all env defaults), in state RB0 and in the post state.
   - Bar: |Δg| ≤ **1e-10** in fraction per quarter. That is 2.6e6 below T0's 2.57e-4 and 10× the backward solver's 1e-11 absolute floor; it is never set below that floor.
   - (a) Wiring: post-state `g + ecm·ybar` = 0 to 1e-12. It must break under `TWIN_REBASE_TGTSHIFT=0`.
   - (b) NEG-1: the same Δg with `TWIN_REBASE_MLAUNCH=0` in both states must exceed 1e-10. If it does not, the control cannot fire: STOP.
3. **C-IAD** as edited in N6, **WALL 10**, and **Check H** (`--negative` fires).
4. **C-PV** (`cpv_e4a.py`, against `pre/`):
   - `imports/parameter-values.inc` and `parameters.inc` may show only these changes:
     - `au_imp_tar_const` changes value;
     - `au_iad_lvl0` is added;
     - `mu_iad_c/ib/ih/g/x/ig` and `om_iad_ibm` are added, each equal to `iad_weights().mu.*` to 1e-15;
     - `w_iad_c/ibnm/ibm/ih/g/x/ig` are removed.
   - Anything else is a **STOP**, in imports or in any other block, including `au_ecm_pac_m` / `au_m_pac_L1` and any `h_pac_*`.
   - Negative controls, each of which must fire:
     - a move in another block;
     - an extra imports parameter;
     - `au_ecm_pac_m` moving;
     - a μ off its primitive by 1e-12;
     - a surviving `w_iad_c`.
   - ⚠ **Risk to flag to the principal before the build (R118 class):** estimators in employment, prices, business_inv, fiscal and supply read `AU_YHAT_NM_DEM` history (`*/model.inc`) [S]. Their direct loadings are ported [S], but host speeds fitted on those histories may move if C-YNMD > 0 [I]. Admitting that (R118's widening) **needs ruling R126 (R118 analogue)**. Without it, the strict rule above stands.
5. **C-YNMD**: pre vs post, whole series, ≤ 1e-3.
6. **C-LIVE** on the joint `[blockname='',name='AU_IAD_L']` line, order-independent:
   - `(mu_iad_c\*AU_HH_COR|AU_HH_COR\*mu_iad_c)` occurs 1 time;
   - `au_iad_lvl0` occurs 1 time;
   - `\bw_iad_(c|ibnm|ibm|ih|g|x|ig)\b` occurs 0 times (each is 1 today).
7. **HY-S** (`LR_REGIMES=HY LR_ARMS=eps_pop_bar_B`) and **C-HY** (`LR_REGIMES=MCE,HY LR_ARMS=eps_c`).
8. **C-Q1**: `NL_TAG=E4a NL_REF=E4aRB0`, P7's bounds. The total against `E4apre` is disclosed.
9. **C-W3**: ε per window. Disclosure only.
10. Then: the 16-arm mini, **pf_phase2 PASS**, and **gates-only: ALL WALLS PASS, W3E-R every host PASS**.
11. Also disclosed: `probes/bgp_probe.m:193` will error (it reads `w_iad_*`; hand-run only).

### §4 KILL CLAUSES
1. PILOT ABORTED by its log; HY-S or C-HY false; a PF own-rate REFUSAL on any host; Check H or WALL 10 FAIL on an owned row → STOP (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → REVERT. Check Z growing unadjudicated also falls here.
3. pf_phase2 FAIL, or gates-only with any wall FAIL (W3E-R FAIL or VOID on any host) → REVERT. At the wave-2 phase battery that scores E4a, any of these → REVERT: a new D0 outside R96/R99; a lost D3 sign; any D5 wall; a D2′ implausible cell; LR1/LR2 not exact. The two sentences below are quoted verbatim:
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."

   The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
4. Any §3 control fails → STOP. This includes: C-RB0 breach; C-Q1M or its NEG not firing; a NEG reading ≈ 2.57e-4; C-PV (including an R89 speed flip); C-YNMD > 1e-3; C-LIVE; Check V, X, T or D.
5. Check H breaks an identity this row does not own → fix the construction, never the pin.

Comparator bands are warnings. A T0-style CLOSE-LOW is a protocol outcome, not a kill.

**Files (added to the spec's list):** `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/twin_baseline.m`, `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/apply_NL4E4a.py`, the new `research/model_build/programmes/nonlinear_scope_2026-09-26/cpv_e4a.py`, and `PREREG_NL4_WAVE1.md:42` (the `[superseded]` mark).

> **Orchestrator notes (1.-659):** (1) the anchor counts above were taken while E3r's edits were on the tree; E3r was reverted (1.-658), so E5 (`build_dbase.m`) is re-counted at build time. (2) R126 (below) settles the two points flagged for a ruling: the rebase is RW1c's launch-quarter mechanism with C-RB0 as its gate, and C-PV admits the R118-class widening.
