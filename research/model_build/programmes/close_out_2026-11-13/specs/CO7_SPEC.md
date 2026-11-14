# CO7: the farm harvest in an in-transit stock (spec)

<!-- model-sha1: a10fb0a316cfc105667be443bd15b695ed10731d | repo-head: 8552556 | flags:  | written: 2026-11-13 -->

Status: SPEC. Nothing built or run in MATLAB. The model is unchanged (NTL2, joint a10fb0a316cf; `model_facts.py --check` FRESH).
The offline numbers in §4 come from a Python read of ABS data (FS2's own LP construction, `tools/fs2_tier0.py:74-82`, extended).
The script was a scratch file, so §4 tells the coder how to rebuild it as `tools/co7_t0.py`.
Tags: [stated] = read from code, a model object or a run printed here. [inferred] = derived. [assumed-absent] = searched for and not found.

> **Correction (2026-11-13, after the coder's Tier 0, `tools/co7_t0.py` → `evidence/co7_t0.txt`; no MATLAB run had happened yet).**
>
> **(1) `au_ags_cx` is 0.515450, not 0.5452.** The live Check IOA dump (md5 = live joint a10fb0a316cf) gives the farm launch ratio
> xiA 1.042948. My 1.1031 came from `io_account_report.txt`, a stale 2026-11-04 vintage; §7 item 8 had flagged it as unstamped.
> At the live cx: U1 = 1.472 $bn (was 1.462) and impact S0/U0 0.735 (t vs 1 −0.88). ω = 1 is still not rejected (Δχ² 2.80).
> δ | ω = 1 = 0.4805, with profile set [0.173, 1].
>
> **(2) δ ships as CALIBRATED at 0.480509, not ESTIMATED.** The data reject δ = 0 (Δχ² 18.7) but do not pin the speed:
>
> | procedure | δ | 95 % set |
> |---|---|---|
> | diagonal weights | 0.48 | profile [0.17, 1] |
> | bootstrap full-covariance weights | 0.62 | bootstrap [0.13, 0.91] |
> | full covariance, accelerator netted | 0.81 | bootstrap [0.54, 1] |
>
> These are three readings of one weakly identified speed. The §4.2 step-5 rule was underdetermined. It is re-fixed here, and that
> was done AFTER seeing 0.81, which is disclosed. The reasons do not depend on the value:
> - the netting used the uncontrolled GDP LP, which is confounded (1.85 per $, against 0.94 controlled), so it overstates the
>   accelerator and pushes δ up;
> - the full inverse of a cumulative-LP covariance (cond 1.5e3–3e3) mostly fits noisy quarter-to-quarter increments;
> - §5's bars were fixed on the diagonal construction.
>
> **What the choice changes in the model:**
> - δ 0.48 gives the stock a half-life of 1.06 q. The run-down hits market output by −0.01 / −0.065 / −0.072 / −0.064 % at Q2–Q5 and −0.03 % at Q8.
> - δ 0.81 gives a half-life of 0.42 q, and −0.14 % at Q2, then −0.09 / −0.055 / −0.04 %.
> - So 0.81 brings back a one-quarter market dip of 40 % of the original leak, one quarter later.
>
> A read at 0.806 is added (T18). §0, §3.1, §4.2, §5 are amended below. **No band in §5 changes**; T11 and T15's predictions are updated.

## 0. The answer in one paragraph

Use **instrument (a)**: a new endogenous in-transit stock, separate from the exogenous ABS farm-held inventories. **(b) already ships**:
the farm export host reads the harvest in its own quarter with an estimated impact of 0.375 (t 4.12), and its first-quarter shipment
matches the data (0.20 export-$ per $ of farm VA in the model, 0.23 in the data). Raising (b) would go against an estimate. **(c), exports
drawing down the stock, stays out**, because FS2 found the stock term in the export law wrong-signed (κ −0.763, t −1.92). The data
FS2 never read settle the choice. A farm VA innovation shows up on impact in **total** inventories: 0.56 per $ (t 2.49). It sits
mostly in **non-farm** inventories (0.46, t 2.09; farm-held 0.10, t 2.02). FS2 read farm-held stocks only (first-year share −0.008),
and R414 rests on that read. So the design keeps R414's exogenous `AU_IV_FARM` and output-driven exports. It adds a stock that takes
the farm output farm exports have not shipped (ω = 1 imposed, the accounting target, which the data do not reject) and that draws
down at a speed δ that the data bound but do not pin. [corrected 2026-11-13] δ = 0.480509 is CALIBRATED: the diagonal-weight
ω = 1 point; the data reject δ = 0, and the profile set is [0.17, 1]. It was 0.455 at the stale cx.

Two limits:
- **It moves the timing of the leak; it does not remove it.** The stock's draw-down has no use leg, so Σ IV_AGS = 0 and the market
  residual takes the same total later, spread over Q3–Q8.
- **The sustained (structural) leak is untouched.** On a sustained farm gap the other sectors take −0.21..−0.29 per $ (§1.-1150).
  That is the "close the farm account through net trade" option the principal left open.

## 1. What ships now

### 1.1 The legs, with file:line and units (all `consumption_joint.mod`, NTL2) [stated]

| leg | equation | unit class |
|---|---|---|
| farm output | `AU_Q_AG = exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG)` (:3448) | $bn chain volume per quarter |
| farm gap | `AU_YHAT_AG_GAP = au_rho_ag*AU_YHAT_AG_GAP(-1)+res_AU_YHAT_AG_GAP` (:3271); `au_rho_ag` 0.6766 (:2035) | FRACTION (log) |
| trend efficiency | `AU_ELS_L = log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L` (:3226); `AU_EFF_L`, `AU_LSUP_L`, `AU_UBAR` are varexo (:2087, :2100, :2135); `AU_UBAR_EFF = AU_USTAR_GAP+AU_UBAR` (:3337) | log level; `/100` bridge on the PERCENT `AU_UBAR_EFF` |
| farm exports | `diff(log(AU_X_AG)) = diff(AU_X_AG_O(-1))+au_xag_a*(diff(AU_X_AG_O)-diff(AU_X_AG_O(-1)))+au_ecm_xag*AU_X_AG_GAP(-1)+res_AU_X_AG` (:2959); `AU_X_AG_O = log(AU_Q_AG)+au_xag_const+res_AU_X_AG_O` (:2965); `au_xag_a` 0.37508 (:1839), `au_ecm_xag` 0.10176 (:1820), `au_xag_const` −0.73671 (:1840) | $bn (purchasers' prices, FY2024 ref) |
| farm-held inventories | `AU_IV_FARM`, varexo (:2099), projected at trend growth (`auspac/parity/auspac_baseline.m:1009-1010`) | $bn |
| inventories | `AU_IV_L = AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM` (:3304) | $bn |
| non-farm stock law | `AU_IV_STOCK = (1-au_lambda_iv)*AU_IV_STOCK(-1)+au_psi_iv*AU_Y_GAP(-1)+res_AU_IV_STOCK` (:3295); λ 0.2553, ψ 0.1978 | stock / potential output (FRACTION) |
| GDP(E) | `AU_YER = AU_HH_COR + … + AU_X - AU_M + … + AU_IV_L + AU_REST_DEM + res_AU_YER + AU_C_RDEV` (:3409) | $bn |
| product taxes | `AU_TLS = AU_XR_TLS*(… + au_tlsp_inv*AU_IV_L)` (:3598); `au_tlsp_inv` −0.030399 | $bn |
| market output | `AU_Q_NM = AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG` (:3436), the GDP residual | $bn |
| discrepancy | `AU_SD` is varexo (:2132); Check SEC S5 walls \|AU_SD\|/AU_YER < 1e-12 | $bn |
| output gap | `AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP` (:3415), read by 20 equations (consumption, hours, house prices, the tax gaps, the stock law, …) | FRACTION |
| nominal GDP | `AU_YEN = (nominal final expenditure)*AU_YER/(real final expenditure)` (:3532). Inventories are valued at the final-expenditure deflator; `AU_VN_NM` is the nominal residual (:3463) | $bn |
| mining analogue | `AU_BUF_M = AU_Q_M-AU_XR_M*(AU_MN_DOM+AU_X_RES*au_mn_xres_c)` (:2989): mining's unabsorbed output already goes to inventories, exactly | $bn |

### 1.2 The accounting path [stated equations; numbers from `auspac/probes/extra_arms_report.txt` and `sector_layer_report.txt`]

`AU_Q_AG` is supply. `AU_X_AG` ships it with a lag. Domestic farm use sits inside the demand legs at their IO contents and does not
respond to farm supply. Nothing else on the expenditure side reads `AU_Q_AG`. Substituting :3409 into :3436:

ΔQ_NM = ΔC + ΔI + ΔG + ΔX − ΔM + ΔIV_L + ΔREST − ΔTLS − ΔSD − ΔQ_M − ΔQ_NMK − ΔQ_DW − **ΔQ_AG**

On a harvest, ΔQ_AG is the only large term. Everything except farm exports' margin and import content is ≈ 0 in the harvest
quarter, so ΔQ_NM ≈ −(ΔQ_AG − farm content of ΔX_AG) + market content of ΔX_AG.

Measured on `eps_farm` (+10 %, decaying at 0.6766):

| leg | Q1 | Q2 | Q4 |
|---|---|---|---|
| `AU_Q_AG` | +10.52 % | | |
| `AU_X_AG` | +3.82 % | +9.88 % | +4.30 % |
| GDP | +0.042 % | +0.128 % | |
| `AU_Q_NM` | **−0.354 %** | −0.061 % | +0.016 % |
| `AU_GOS_NM` | −1.11 % | | |
| unemployment gap | −0.078 pp | | |

Per $ (sector probe, +1 % one-quarter farm gap, dQ 0.1567 $bn): GDP +0.186 and **other sectors −0.8185** at Q1, against the Check SEC
S6 pin −0.8174 (tol 0.05; `auspac/aux/sector_leak_pin.txt`).

## 2. What programme FS ruled and built; what this touches

**R412 (§1.-1134):** the full block. An exact $bn farm buffer `AU_BUF_AG` on the mining pattern, cleared by a new farm export host.
Decision 2: the unprocessed export bundle. Decision 3: farm inventories on history are ABS data (R272).

**R413 (§1.-1135):** the FS1 data controls re-taken. FS1 passed.

FS2 (`evidence/fs2_tier0.txt`, WORKFLOW Addendum D) **fired the stop condition**:
- FS2-B1: the stock-clearing speed was a −0.037 (t −0.74), wrong-signed; the draw-down κ −0.763 (t −1.92), wrong-signed.
- FS2-B2: the LP first-year share of a farm VA innovation in **farm-held** inventories was −0.008.
- Exploratory: exports error-correct on farm output (θ = 1: a −0.209, t −4.62).

**R414 (§1.-1136), built as FS3 and landed on FSL1 (§1.-1137, Amendment 64):**
- the farm export host error-corrects on farm OUTPUT, θ = 1 imposed (free 1.51 disclosed), speeds estimated;
- farm inventories `AU_IV_FARM` are ABS data on history and **exogenous ("no shock response")**;
- `AU_IV_AG` is retired;
- the non-farm stock law is unchanged.

**Deliberately not built:**
- the exact buffer `AU_BUF_AG` and stock clearing (R412 steps 2, 3, 6, 7; the data rejected them);
- a farm VA price law (WORKFLOW §4).

**IS5 (§1.-1140)** added the Check SEC S6 ratchet on the leak.

**§1.-1150 (2026-11-07, "option 1 for now")** disclosed the structural leak instead of re-specifying. It left one option offered and
not taken: closing the farm account through net trade, "after a MATLAB-free data check of which channel the data favour".
**§1.-546** withdrew the IG3 farm buffer. Its kill, no permanent farm inventory flow on a long-run arm, is a standing rule (WORKFLOW §3).

**What CO7 touches** (R435: rulings are soft barriers; double-check, implement, record):

| ruling | touched? | how, and the test that justifies it |
|---|---|---|
| R414 item 2, "farm inventories exogenous, no shock response" | **YES, in substance** | `AU_IV_FARM` stays exogenous and data. CO7 adds a separate endogenous inventory flow, so **total** inventories now respond to a harvest. **The test:** FS2-B2 read farm-held stocks only. The same LP on total and non-farm inventories (§4.1) gives impact shares 0.562 (t 2.49) and 0.461 (t 2.09); farm-held is 0.101 (t 2.02), and its first-year share −0.008 reproduces FS2 exactly. R414's premise ("farm inventories do not absorb farm output surprises") is true of farm-held stocks and false of where the harvest sits. |
| R412 step 3 (the exact buffer), superseded by R414 | **partly revived** | The unshipped part goes to stocks as R412 intended. But the stock **decays** at δ, and it nets **farm exports only**, not domestic use. Both are required, so it cannot repeat the IG3 failure (§6 K2). |
| R414 item 1 (output-driven exports, θ = 1) | no | `AU_X_AG` is untouched and does not read the stock (FS2's κ stands). |
| R414 item 4 (non-farm stock law) | no | λ, ψ unchanged. Its accelerator does now see a larger harvest output gap (§7). |
| §1.-546 IG3 kill | **walled** | §6 K2 |
| R272 (history = data) | no | gap form: the new flow is exactly zero on history |
| IS5 (Check SEC S6 pin) | **re-pinned by design** | The Q1 leak is predicted to change SIGN (−0.82 → ≈ +0.10). The pin file says to re-pin with the landing row that moves it. |
| §1.-1150 option 1 | partly | Fixes the impact-quarter timing only. The structural leak and its disclosure stay (52 rewritten, §3.5). |
| coefficient policy | applied | ω = 1 is the theory (accounting) target, imposed after testing it (not rejected). δ is a speed, estimated. `au_ags_cx` is an IO normalisation, calibrated and self-asserted (§3.4). |

## 3. The design

### 3.1 Equations (Dynare syntax, R0 joint; the forward joints inherit them)

```
AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM+AU_IV_AGS;

[blockname='',name='AU_S_AGS']
AU_S_AGS =  (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-au_ags_cx*AU_X_AG-exp(AU_ELS_L)*X_AU_AGSREF);

[blockname='',name='AU_IV_AGS']
AU_IV_AGS =  AU_S_AGS-AU_S_AGS(-1);
```

- `AU_S_AGS` ($bn) is the in-transit stock's deviation from its reference.
- U_t = `AU_Q_AG − au_ags_cx·AU_X_AG − exp(AU_ELS_L)·X_AU_AGSREF` is the farm output that farm exports have not carried, relative to
  the reference ratio scaled by trend efficiency.
- **Why the scaling by `exp(AU_ELS_L)`:** on a permanent efficiency, labour-supply or NAIRU shift, domestic farm use grows with the
  economy. Without the scaling, the stock would take ~70 % of a permanent ELS shift as "unshipped" (only ≈ 30 % of farm VA is
  exported: cx·X/Q ≈ 0.545·8.5/15.6) and park a stock of U/δ for good. With it, U is only the export lag. That lag closes, because
  the host carries Δtarget(−1) with unit weight, so even on a growth ramp the steady export gap is zero. The stock then returns to
  zero on every permanent arm [inferred from :2959].
- Exports do not read the stock. ω = 1: every unshipped $ enters the stock first. Draw-down is at δ = `au_ags_d`.

Units: every term is a $bn chain-volume level. `au_ags_cx` converts purchasers'-price farm exports into the farm VA they carry (Check
IOA's own `alpha['xag']`). `X_AU_AGSREF` is a $bn / exp(log-level) ratio. There is no percent–fraction crossing.

**New objects:**
- var `AU_S_AGS`, `AU_IV_AGS`;
- parameters:
  - `au_ags_on`: gate, 1;
  - `au_ags_d`: CALIBRATED at 0.480509 within the data's set, §4 [corrected 2026-11-13; was "ESTIMATED"];
  - `au_ags_cx`: CALIBRATED, an IO normalisation, **0.515450** = xiA 1.042948 × 0.489347 × (1−0.012926)/(1−0.022667), on the live
    Check IOA dump [stated, `evidence/co7_t0.txt` (c)]. [superseded 2026-11-13] 0.5452 came from the stale 1.1031 in
    `io_account_report.txt:3`.
- varexo `X_AU_AGSREF`.

**No-shock and history:**
- On history `X_AU_AGSREF` = the realised `(AU_Q_AG − cx·AU_X_AG)/exp(AU_ELS_L)`, so U ≡ 0 and `AU_S_AGS` = `AU_IV_AGS` ≡ 0. The pilot's WALL 1 cannot move.
- On the projection it is the all-terms-off no-shock pass's value, so the gate-on no-shock path IS that path (C-Q1 = 0).
- The forecast of record does not change, by construction.

**Arms where it is exactly inert** [inferred from the equations; a Tier D null bar]: every arm that shocks none of `AU_EFF_L`,
`AU_LSUP_L`, `AU_UBAR`, `res_AU_USTAR`, `res_AU_YHAT_AG_GAP`, `AU_QADJ_AG`. On those `AU_Q_AG` and `AU_X_AG` are bit-identical to the
no-shock path, so U ≡ 0. This covers eps_i, eps_s, eps_c, eps_g, eps_p, eps_tp, eps_wdr, eps_tot_perm, eps_pibar_au, eps_pfarm and
eps_pcom_tr. Only eps_farm, eps_eff_bar, eps_pop_bar, eps_ustar (and eps_gtrend in the extra probe) move it.

### 3.2 `auspac/model/apply_review_rows.m`: insert after the ROW KD block (after line 201), before `if nargin >= 2 …` (line 202)

Anchor asserted once: the `AU_IV_L` line. It appears exactly once in the live joint (grep count 1). No other review row edits it.

```matlab
% ---- ROW CO7 (programme CO, register 1.-NNNN; the farm-harvest finding of 1.-1173). Farm output is a supply process, the farm export
% host ships a harvest with a lag (R414: impact au_xag_a, EC au_ecm_xag) and farm-held inventories are exogenous (R414), so the part of a
% harvest not yet shipped landed in residual MARKET output (-0.35 % at Q1 for a 10 % harvest; Check SEC S6 -0.82 per $ of farm VA). In
% the ABS data it sits in TOTAL inventories on impact -- 0.56 per $ (t 2.49), mostly NON-FARM (0.46; farm-held 0.10), which FS2 did not
% read (farm-held only). AU_S_AGS is that in-transit stock: farm output less the farm VA content of farm exports (au_ags_cx, Check IOA's
% alpha_xag), net of its reference ratio scaled by trend efficiency, drawn down at au_ags_d; its change AU_IV_AGS enters inventories.
% Farm exports do NOT read it (FS2: the stock term is wrong-signed). Gap form (X_AU_AGSREF: the realised ratio on history; the
% all-terms-off no-shock path on the projection; gate au_ags_on), so no history, estimate or no-shock path moves.
cx_co7 = <CX>; d_co7 = <DELTA>;   % <CX> from Check IOA's alpha['xag'] on the live dump; <DELTA> from tools/co7_t0.py (evidence/co7_t0.txt)
aco7 = 'AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM;';
assert(numel(strfind(txt, aco7)) == 1, 'apply_review_rows ROW CO7: the AU_IV_L equation');
txt = strrep(txt, aco7, ['AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM+AU_IV_AGS;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_S_AGS'']') newline sprintf('\tAU_S_AGS =  (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-au_ags_cx*AU_X_AG-exp(AU_ELS_L)*X_AU_AGSREF);') newline newline ...
      sprintf('\t[blockname='''',name=''AU_IV_AGS'']') newline sprintf('\tAU_IV_AGS =  AU_S_AGS-AU_S_AGS(-1);')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_S_AGS\n\tAU_IV_AGS\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_S_AGS / AU_IV_AGS not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ags_on\n\tau_ags_d\n\tau_ags_cx\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ags_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_AGSREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_AGSREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ags_on = 1;   // REVIEW ROW CO7: the unshipped harvest goes to an in-transit stock, gap form (auspac_baseline sets 0 for one no-shock pass)\n') ...
      sprintf('au_ags_d = %.16g;   // REVIEW ROW CO7: the stock''s draw-down speed, CALIBRATED in the data''s set [0.17, 1] (omega = 1 imposed; tools/co7_t0.py CO7 DELTA)\n', d_co7) ...
      sprintf('au_ags_cx = %.16g;   // REVIEW ROW CO7: farm VA per $ of farm exports = Check IOA alpha_xag (asserted there, S6)\n', cx_co7) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ags_* not assigned');
```

In the history block, insert after the line `fprintf('apply_review_rows ROWS 4.1/BW/KD/TB: reference histories written …` (line 217),
which is unique, and BEFORE `db.save` (line 218):

```matlab
    assert(all(ismember({'AU_Q_AG', 'AU_X_AG', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW CO7: dbase_updated lacks AU_Q_AG, AU_X_AG or AU_ELS_L');
    agx = (db.AU_Q_AG.data - cx_co7*db.AU_X_AG.data) ./ exp(db.AU_ELS_L.data); agx(~isfinite(agx)) = 0;   % REVIEW ROW CO7: the realised ratio, so the stock is zero on history
    db.AU_S_AGS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_S_AGS'); db.AU_IV_AGS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_IV_AGS');
    db.X_AU_AGSREF = dseries(agx, db.dates(1), 'X_AU_AGSREF'); fprintf('apply_review_rows ROW CO7: X_AU_AGSREF history written (last %.6f)\n', agx(end));
```

Update the closing `fprintf` (line 222) to name CO7. `build_joint_pf.m:54` also calls `apply_review_rows(…, root)`: the history write
runs twice and is idempotent, as the existing rows' are [stated].

### 3.3 `auspac/parity/auspac_baseline.m`

(i) After the unique line 1121, `jkd = find(strcmp(exon, 'X_AU_KDREF'), 1); if ~isempty(jkd), gnm{end+1} = 'au_kd_on'; end …`:

```matlab
    jag = find(strcmp(exon, 'X_AU_AGSREF'), 1); if ~isempty(jag), gnm{end+1} = 'au_ags_on'; end   % REVIEW ROW CO7: the in-transit farm stock is off on the reference pass
```

(ii) After the KD fill block, which ends with the unique line `fprintf('auspac_baseline REVIEW ROW KD: X_AU_KDREF filled …` at :1159
and its `end` at :1160:

```matlab
        if ~isempty(jag)   % REVIEW ROW CO7: farm output less the farm content of farm exports, over trend efficiency, the same quarter
            cxa = M_.params(strcmp(M_.param_names, 'au_ags_cx')); assert(numel(cxa) == 1, 'auspac_baseline ROW CO7: au_ags_cx not found');
            aq = (sref.AU_Q_AG.data - cxa*sref.AU_X_AG.data) ./ exp(sref.AU_ELS_L.data); X0(:, jag) = aq(ilast + (1:T));
            fprintf('auspac_baseline REVIEW ROW CO7: X_AU_AGSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jag), T, X0(T, jag));
        end
```

The forward branch (:1167) needs nothing: `pf_exhibit_setup` calls `auspac_baseline` on the BASE model (:85), so the forward runs
receive the R0 reference [stated].

### 3.4 The forward regimes, the guards and the probes

- **`build_joint_mce.m`, `pf_x_drop.m`: NO EDIT.**
  - `build_joint_mce.m` asserts no `AU_IV_L`, `AU_X_AG` or `AU_Q_AG` text [stated, grep].
  - The MCE/HY joints read `X_AU_AGSREF`, so it is not a declared-unused varexo and needs no `pf_x_drop` entry.
  - This is the precedent of rows TB and KD, whose `X_AU_TBNREF` / `X_AU_KDREF` appear in no builder [stated, grep].
  - The coder still greps the generated `consumption_joint_mce.mod` / `_hyb.mod` / `_pf.mod` for the three CO7 lines (bar T8).
- **`auspac/aux/check_io_account.py`:**
  - line 47: `IV_net` subtracts `x['AU_IV_AGS']`; add `IVS=x['AU_IV_AGS']` to the term dict and to the table (line 90-91).
  - line 77: add `r'^\s*AU_S_AGS =.*$', r'^\s*AU_IV_AGS =.*$'` to S3's patterns.
  - **new S6**: `au_ags_cx` equals `xiA*ag['xag']*basis['xag']` at the base path's Q1 to 1e-6 relative. This makes the calibrated
    constant self-asserting (CLAUDE.md: a superseded value must check itself).
  - Rewrite the docstring's "FARM … stay because farm has no export split" (stale since FS3).
- **`auspac/probes/io_account_probe.m:12`**: add `'AU_IV_AGS','AU_S_AGS'` to `V`.
- **`auspac/probes/extra_arms_probe.m:31`**: add `'AU_IV_L','AU_IV_AGS','AU_S_AGS'` to `RAW` ($bn).
- **`auspac/aux/sector_leak_pin.txt`**: re-pin the farm Q1 row at landing, with its header comment rewritten (the leak is now a
  timing remainder, not the whole unshipped harvest).

### 3.5 Hand acts at landing

The usual list (§1.-1137, §1.-1149):
- Check V / PV-TAB: `au_ags_d` ESTIMATED-AU; `au_ags_cx` CALIBRATED (IO normalisation); `au_ags_on` a gate.
- Check I dimensions: +2 endo, +3 params, +1 exo.
- Check DICT, DD-DESC, DD-APP, TT regenerated.
- `check_three_regime.py --repin` only if a D-row moves.
- Disclosure 52 in `auspac/KNOWN_LIMITATIONS.md` rewritten. The impact-quarter leak is closed. The sustained leak stays, with the §4.3 data hint.
- system-roots probe: one new root, 1 − δ.
- Glance republished.

## 4. The offline estimate (Tier 0; coder writes `tools/co7_t0.py`; no MATLAB)

### 4.1 What I measured [stated: a scratch run of FS2's construction]

The innovation e_t is the residual of an AR(2) on Δlog farm VA (`data/sector_va_panel.csv` `q_ag`, 1974Q3–2026Q2). The statistic is
FS2's: Σ_{j≤h} flow_{t+j} regressed on e_t, over Σ_{j≤h}(Q_{t+j} − Q_{t−1}) regressed on e_t. NW(4) t-statistics; 197 obs; levels in $m.

| series (file:column) | h0 | h0..3 | h0..7 |
|---|---|---|---|
| farm-held inv SA (`data/farm_series_q.csv` `iv_farm_sa`) | +0.101 (t 2.02) | **−0.008** (t −0.27) = FS2 | −0.001 |
| non-farm inv SA (`iv_nonfarm_sa` = ABS total SA − farm SA) | **+0.461 (t 2.09)** | +0.326 (t 1.99) | +0.345 (t 1.39) |
| total inv SA (`data/abs_rba/abs_5206_vol.csv` col 118, A2304112A) | **+0.562 (t 2.49)** | +0.319 (t 1.82) | +0.344 (t 1.36) |
| farm export bundle (`x_ag_cvm_sa`, 1985Q3+, n 155), export $ | +0.237 (t 2.85) | +0.583 (t 4.05) | +0.686 (t 3.44) |
| total exports (col 120) | +0.817 (t 2.21) | +1.102 | +1.776 (t 2.41) |
| imports (col 121) | +0.521 (t 1.27) | +0.691 | +1.188 (t 1.09) |
| GDP (col 123) | +1.848 (t 2.51) | +2.676 | +3.608 |
| market VA (`q_market`) | +1.130 (t 2.11) | +1.907 | +2.590 |

Robustness:
- Total inventories h0 +0.562 (t 2.33) with contemporaneous and lagged non-farm GDP growth plus two GDP growth lags as controls;
  +0.635 (t 2.38) from 1986Q3 without controls; +0.700 (t 2.33) from 1986Q3 with them.
- **GDP per $ at h0 is 0.94–1.03 (t 3.0–5.5) once controlled**, against the model's 0.186. The uncontrolled 1.85 is confounded by
  common shocks.

The control reproduces FS2-B2's −0.008 exactly.

**The stock-law fit** (sample where the bundle exists, n 155). S_h is the cumulated total-inventory LP; U_h = dQ_h − cx·dX_h;
diagonal weights only [inferred: ignores cross-horizon covariance]. The model is S_h = (1−δ)S_{h−1} + ω·U_h.
- free: ω 0.58, δ 0.07 (χ² 1.36);
- **ω = 1 imposed: δ 0.455 (χ² 4.11; Δχ² 2.75 < 3.84, not rejected); impact S0/U0 = 0.741 (se 0.303, t vs 1 = −0.85)**;
- profile 95 % set for δ is [0.16, 1.0]; δ = 0 is rejected (Δχ² 16.9);
- on dQ instead of U: ω = 1 gives Δχ² 3.45, weaker. U is kept because it is the unshipped harvest by definition.

### 4.2 Instruction to the coder: `research/model_build/programmes/close_out_2026-11-13/tools/co7_t0.py`

Write to `evidence/co7_t0.txt`, from the repo root, MATLAB-free.

1. **Innovation and statistic** exactly as `farm_stocks_2026-11-05/tools/fs2_tier0.py:74-82`.
   **CONTROL (a wall):** the farm-held first-year share must equal −0.008 ± 0.001. Otherwise stop.
2. **The stacked LP** on the bundle sample:
   - S_h = Σ_{j≤h} IV_tot SA_{t+j} for h = 0..8;
   - dQ_h = Q_{t+h} − Q_{t−1};
   - dX_h = X_AG_{t+h} − X_AG_{t−1} (`x_ag_cvm_sa`).
   - Each is regressed on [1, e_t]. Joint covariance by a **moving-block bootstrap** (block 8 quarters, 2000 draws, the AR(2) re-estimated in each draw).
   - `cx` = the value Check IOA's S6 will assert (read it from `check_io_account.py`'s construction on the live dump, never typed).
3. **Minimum distance** of S_h = (1−δ)·S_{h−1} + ω·U_h with U_h = dQ_h − cx·dX_h, using the bootstrap covariance's inverse (diagonal if singular, disclosed).
   - Report free (ω, δ).
   - **Test ω = 1** with the distance-metric statistic against χ²(1). Report the profile δ̂ | ω = 1 and its bootstrap 95 % interval.
4. **Robustness:** (i) the §4.1 controls; (ii) the 1986Q3+ sample; (iii) **net the non-farm stock law's accelerator out of S_h**, i.e.
   S_h minus the flow the anchors λ 0.2553, ψ 0.1978 imply on the LP's own GDP-gap path. The model will add that accelerator itself,
   so the netted fit is the one adopted [inferred: otherwise counted twice].
5. **[superseded 2026-11-13 by the rule below; the original text is kept as history]**

   **ADOPTION RULE (re-fixed 2026-11-13, after the coder's run, disclosed).**
   - (A) Impose ω = 1 if neither the diagonal Δχ² nor the bootstrap distance-metric statistic rejects at 5 %.
     Measured: 2.80 and 0.11 / 0.13, so PASS.
   - (B) Require δ = 0 rejected at 5 %. Measured: diagonal Δχ² 18.7, so PASS.
   - Then `CO7 DELTA` = the **continuous** minimiser over δ ∈ [0, 1] of Σ_{h=0..8} ((S_h − Ŝ_h(1, δ))/se(S_h))². The data are the LP
     point estimates S_h, U_h on the bundle sample (n 155), un-netted, with cx = the live Check IOA S6 value; se(S_h) is the NW(4)
     LP standard error. This is the line `co7_t0.py` already prints as `CO7 DELTA` (0.480509).
   - Label: **CALIBRATED** (speed weakly identified, set [0.17, 1]).
   - The bootstrap-weighted fit (0.62) and the netted fit (0.81) stay printed as robustness reads, not adoption values.
   - If (A) or (B) fails, STOP as before.

   Original rule:
   - **(A)** impose ω = 1 if the step-3 test does not reject at 5 %;
   - **(B)** adopt δ̂ | ω = 1 (netted) if its 95 % interval excludes 0 and lies within (0, 1]. Write it into `d_co7` with the artefact cited.
   - If (A) fails, STOP and report: shipping ω̂ < 1 is a design change, and the Q1 bars in §5 would be re-fixed before any run.
   - If (B) fails, STOP. Stationarity would not be identified, and calibrating δ is the principal's decision, disclosed.
6. Print the cumulative LP of farm exports, total exports and imports to h = 8, as the read §1.-1150 asked for (§4.3).

### 4.3 What the data say about §1.-1150's open option [inferred, read only]

By h0..7 the farm bundle carries 0.69 export-$ per $ of farm VA, against 1.55–1.78 for total exports (t 2.3–2.4). Imports are
insignificant (t ≤ 1.3). The channel the data favour for the sustained part is OTHER (processed) exports, not food imports.
Confounding is not excluded. This is not CO7's row; it is reported so the open option has its data check.

## 5. Pre-registered bars (Tier D on a pilot-built workspace, then the light battery)

Predictions are first-order, from the shipped equations (my scratch simulation reproduces `AU_X_AG` +3.82 / +9.88 / +4.30 at Q1/Q2/Q4).
Levels: Q_AG 15.59, X_AG ≈ 8.5, YER ≈ 699.5, Q_NM ≈ 380 $bn [inferred; the coder prints the launch levels].
[corrected 2026-11-13] At the live cx 0.515450 and δ 0.480509:
- U1 = 1.472 $bn;
- S = 1.472 / 1.423 / 1.184 / 0.917 at Q1–Q4;
- IV_AGS = +1.472 / −0.049 / −0.239 / −0.267 $bn;
- T1 ≈ +0.045 %, T2 ≈ +0.252 %, T3 ≈ +0.10. Bands unchanged.

[superseded] At δ 0.455 and cx 0.5452: U1 1.462, S 1.462 / 1.430 / 1.208 / 0.949.

| # | bar | prediction | pass if |
|---|---|---|---|
| T1 | eps_farm, `AU_Q_NM` Q1 | −0.354 → **≈ +0.04 %** | within [−0.10, +0.20] % |
| T2 | eps_farm, GDP Q1 | +0.042 → **≈ +0.25 %** (harvest 10.52 % × farm share Q_AG/YER 2.23 % = 0.234, plus export margins) | within [+0.20, +0.30] %; per $ (sector probe) GDP within [0.95, 1.25] (data 0.94–1.03) |
| T3 | sector probe, farm Q1 "other per $" | −0.8185 → ≈ +0.10 | within [−0.05, +0.25]; Check SEC S6 FAILS by design and is re-pinned at landing |
| T4 | stock identity at Q1 | S_Q1 = ΔQ_AG − cx·ΔX_AG (ELS unchanged) | to 1e-9 $bn |
| T5 | stock returns (eps_farm) | S peaks Q1–Q2, half-life ≈ 1.2 q after the harvest fades | \|S_Q80\| < 1e-3·S_Q1 AND \|Σ_{Q1..Q200} IV_AGS\| < 1e-3·S_Q1 |
| T6 | farm exports | unchanged: `AU_X_AG` reads only `AU_Q_AG` | identical to the record to 1e-8 pp at every horizon, every arm, R0 |
| T7 | no-shock and history | S ≡ 0 | pilot WALL 1 PASS; \|AU_S_AGS\| < 1e-10 $bn on the R0 no-shock path; < 1e-8 on the MCE and HY no-shock paths |
| T8 | regimes carry the row | the 3 lines appear in `_mce`, `_hyb`, `_pf` | Check IOA S3 PASS with the 2 new patterns |
| T9 | discrepancy and adding-up | unchanged (`AU_SD` varexo) | Check SEC S5 < 1e-12 and S1 ≤ 1e-8 $bn; Check IOA S1 ≤ 1e-8 $bn on every arm with the IVS column; IOA new S6 PASS |
| T10 | inert arms (§3.1 list), class panel R0 + MCE | U ≡ 0, so no change | every cell \|Δ\| ≤ 1e-8, i.e. **0 sign / 0 move** |
| T11 | ELS arms (eps_eff_bar, eps_pop_bar, eps_ustar) | U1 = cx·X·(dELS − a·dELS) ≈ 0.027 $bn per 1 % at the live cx (+0.004 % GDP), then reverses as exports overshoot | every cell \|Δ\| ≤ 0.01 pp; 0 sign changes on cells with \|record\| ≥ 0.01 |
| T12 | LR mini (R0: eps_pop_bar_B, eps_eff_bar, eps_s, eps_pibar_perm) | S → 0 | 0 new FAIL rows against `lr_pin.txt`; \|S_T\|/YER_T < 1e-6 |
| T13 | extra probe eps_pfarm (farm price) and eps_tot_perm (class) | Q_AG, X_AG unmoved | S ≡ 0 (\|S\| < 1e-10) at every horizon |
| T14 | extra probe eps_gtrend (efficiency ramp) | export gap → 0 (unit Δtarget(−1)) | \|S\|/YER < 1e-4 at every horizon, \|S_Q200\|/YER < 1e-6 |
| T15 | Q2–Q8 on eps_farm (a read, the moved leak) | ΔQ_NM ≈ −0.013 / −0.065 / −0.072 / −0.064 % at Q2–Q5, −0.028 at Q8 (first order, δ 0.4805, live cx) | READ, disclosed; min over Q2–Q12 ≥ −0.15 % |
| T18 | δ sensitivity (a read, added 2026-11-13) | `au_ags_d = 0.806286` in the same workspace: ΔQ_NM ≈ −0.14 % at Q2, −0.09 at Q3 | READ only, disclosed beside T15; not a bar [superseded] (a tested variant's value, not the model's) |
| T16 | total `AU_IV_L` on eps_farm vs data (a read) | Q1 ≈ 0.89 per $ (+ the accelerator from Q2, ≈ +0.35 $bn) | READ against the LP S_h/dQ0 (0.65 at h0, se 0.26) |
| T17 | null control | `au_ags_on = 0` in the same workspace | class panel 0 / 0 against the record; eps_farm report equals the record's to 1e-10 [superseded] (a tested variant's value, not the model's) |

Which class cells could move: only the ELS arms (T11). On those the row adds a transient inventory flow of order 0.004 % of GDP. The
standard shocks do not touch farm output, so their cells must not move at all (T10).

**Route** [stated precedent: `research/audits_reviews/dynamics_review_2026-11-10/evidence/night_2026-11-12/run_ws.sh`]. `run_dev.sh`
with `DEV_PATCH` CANNOT test this row. It patches only the generated joint, and the live `auspac_baseline.m` and `dbase_updated` would
then lack `X_AU_AGSREF` and the `AU_S_AGS` history. Use a CO7 copy of `run_ws.sh`:
1. after the rsync and before the pilot, run `python3 tools/apply_CO7.py $WS`. It edits the WORKSPACE copies of the five files above,
   with anchors asserted once;
2. the pilot (WALL 1);
3. the R0 + MCE dev panel against the cached record panel;
4. the R0 LR mini;
5. `run_sector_probe.sh` and Checks SEC/IOA in the workspace;
6. the extra-arms probe, `EXTRA_ARMS=eps_farm,eps_pfarm,eps_gtrend`.

⚠ **Do NOT use `run_extra.sh` as it is:** it copies the LIVE joint over the workspace joint (its line 3), so it would read the record,
not the row. Then the null control (T17). Then land on `auspac/run_light.sh` with an unused tag (R418), every arm's stocks read
(DESIGN §9), and NFA and capital on the extra arms.

## 6. Kill clauses (a kill stops the row; nothing is tuned to pass)

- **K1 History or baseline moves:** pilot WALL 1 fails, or T7 fails in any regime.
- **K2 Stationarity (the IG3 class):**
  - on eps_pfarm, eps_tot_perm or any inert arm, S ≠ 0 beyond 1e-10 (a wiring error);
  - on eps_gtrend, eps_eff_bar, eps_pop_bar_B or eps_ustar_A, \|S_T\|/YER_T ≥ 1e-6 at the horizon, or any monotone drift in S/YER over Q100–Q200, or a permanent IV_AGS/YER ≠ 0;
  - on eps_farm, T5 fails.
- **K3 Discrepancy and identities:** Check SEC S5 ≥ 1e-12, S1 > 1e-8 $bn, Check IOA S1 > 1e-8 $bn, or IOA S6 (cx) fails.
- **K4 An inert arm moves (T10):** any cell beyond 1e-8. Something other than farm output reaches the row.
- **K5 The purpose is not met:** T1 or T2 outside its band. Report the measured value; do not re-tune ω or δ to hit it.
- **K6 Sign changes:** any sign change on an ELS-arm cell with \|record\| ≥ 0.01, or any T11 move > 0.01 pp.
- **K7 Light battery:** non-convergence in R0, MCE or HY (the R418 wall).
- **K8 Tier 0:** adoption rule (A) or (B) fails (§4.2 step 5). Stop and report to the principal before any MATLAB run.

## 7. What this reading cannot see

1. **Identification.** The LP assumes the AR(2) farm VA innovation is exogenous. GDP's response per $ (0.94–1.85) shows it is
   correlated with common shocks. The inventory shares survive the controls, but a common demand shock that also moves inventories is
   not excluded.
2. **Where the stock is held.** That the non-farm inventory response is grain in the handling and trading chain is [inferred]. ABS
   publishes no commodity split of non-farm inventories [assumed-absent: none in `data/`].
3. **Data construction.** Chain volumes are non-additive: `iv_nonfarm_sa` = total SA − farm SA is approximate (FS1). The bundle (FY2024
   reference), the 5206 volumes and `q_ag` are on different reference years, so ratios are approximate. The farm SA filter is not X-13.
4. **δ is weakly identified** ([0.16, 1]). The Q1 bars T1–T4 do not depend on δ (S_Q1 = U_Q1); T5 and T15 do.
5. **The leak is moved, not removed.** Σ IV_AGS = 0, so the residual market sector takes the draw-down over Q3–Q8 (≈ −0.06 to −0.07 %
   of Q_NM a quarter at δ 0.455). The stock has no use leg because domestic farm use is demand-determined. The **sustained** leak
   (−0.21..−0.29 per $, §1.-1150) is unchanged; §4.3 is its data check, not its fix.
6. **Second-round effects are not predicted.** The harvest's output gap rises about six-fold at Q1 (0.0004 → ≈ 0.0025). Twenty
   equations read `AU_Y_GAP` (:3415), among them consumption, market hours, house prices, the tax gaps and the non-farm stock
   accelerator ψ (≈ +0.35 $bn at Q2 [inferred]). Bars T1–T3 are first-order; their bands allow for this, but no number above includes it.
7. **Nominal.** `AU_YEN` values inventories at the final-expenditure deflator, while farm VA is at the farm price (:3475), so nominal
   market GOS keeps a small price wedge on a harvest. Its Q1 change (now −1.11 %) is read, not walled.
8. **cx's vintage.** The 1.1031 launch ratio comes from `io_account_report.txt`, which carries no model stamp; the IO contents are
   2021-22. IOA S6 is there to make this self-checking.
9. **The forward regimes on eps_farm are not probed.** The extra-arms probe is R0 only. MCE/HY see the row only through the class
   panel (where it is inert) and Check IOA S3's textual identity.
10. **The forecast of record does not move** (gap form). A launch-quarter farm gap still decays into market output on the projection.
11. **Not run.** I ran no MATLAB. Launch levels (X_AG ≈ 8.5 $bn, Q_AG 15.59, YER ≈ 699.5, Q_NM ≈ 380) are read from data and probe
    ratios, not from the launch. I did not open `dbase_updated.mat` (the apply asserts its three series).
