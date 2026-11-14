# CO8 SPEC: the external accounts on the nominal layer (review row 1.3 proper)

<!-- model-sha1: a10fb0a316cfc105667be443bd15b695ed10731d | repo-head: 8552556 | flags:  | written: 2026-11-13 -->

Status: SPEC. Nothing was run or edited. No MATLAB/Dynare: a full battery was running. Every line number refers to
`auspac/model/consumption_joint.mod` (R0 joint, light record NTL2) unless another file is named. Every value is from
`model_facts.py` (FRESH, a10fb0a316cf) or from the equations. Measurements are R0 numbers from probe reports on disk:
`auspac/probes/extra_arms_report.txt` (NTL2, 2026-11-13 03:20),
`research/audits_reviews/dynamics_review_2026-11-10/evidence/night_2026-11-12/dump_NTL1.txt` (NTL1. NTL2 differs from NTL1
only on `AU_PBW_DEV`, which is zero on these arms: register §1.-1173), and `auspac/probes/lr_neutrality_report.txt` (GA1F1
8a3b96fdc25d, **before** row TB). Tags: [stated] means read in code or a report; [inferred] means my algebra or arithmetic on those;
[assumed-absent] means I looked for it and did not find it.

---

## 0. Verdict in one paragraph

Only one dynamic equation reads the external block: the real exchange rate's net-foreign-asset leg,
`-au_s_nfa*100*(AU_NFA_GDP(-1)-AU_NFA_BAR(-1))` (:2557). Its gain is 0.01125 % of the real rate per % of quarterly GDP, or
0.05 in the long run. Everything else in the block (`AU_CA_GAP`, `AU_GNI_GAP`, `AU_B_ROW`) has no reader. So a leg of the
current-account identity matters for dynamics only through the net-foreign-asset stock it leaves behind, at that gain.
Measured against that test:
- **One step is worth doing: E1.** Pay the foreign owners out of the sector layer's own mining surplus, net of company tax
  and royalties, instead of the fixed weight times the A$ price at the equilibrium real rate. It moves net foreign assets by
  1 to 6 % of quarterly GDP on the commodity, bulk-price and exchange-rate arms, and the real exchange rate by up to about
  0.3 % in the long run. It also makes the income leg the nominal layer's own object.
- **The guard, E5, goes with E1.** It is what makes "exact" checkable.
- **E2 is optional.** It values the net position on the equilibrium real rate as well as the gap. It is one term and moves the
  real rate by 0.05 % or less.
- **E3 and E4 change levels or persistence only, or cannot be specified honestly with what the repo holds. Do not do them now.**
  E3 is growth dilution of the level plus interest at the live rate. E4 replaces the ported stock error correction θ with
  accounting dilution. Section 4 gives the reasons.
- **The stability condition holds with a wide margin** in every variant except one combination that should not be built
  (section 5).

---

## 1. What ships now, leg by leg

### 1.1 Trade balance: on the nominal layer, in deviations only (row TB)

| object | equation | class |
|---|---|---|
| resource exports, nominal | `AU_EN_X_RES = AU_X_RES*exp((AU_P_XRES_L+AU_P_STAR_L+AU_PADJ_XRES)/100)` :3514 | $ level |
| farm exports, nominal | `AU_EN_X_AG = AU_X_AG*exp((AU_P_XAG_L+...)/100)` :3517 | $ level |
| non-resource exports, nominal | `AU_EN_X_NR = AU_X_NR*exp((AU_P_XNR_L+...)/100)` :3520 | $ level |
| XD deflators | `AU_P_XRES_L` :2773, ECM to `AU_P_XRES_STAR_L` :2776, which reads `AU_P_BULK_XD_L` :2797 (= S_GAP+S_BAR+P_QNM+100(PCOM+PBULK_W+XUSD)); `AU_P_XAG_L` :2782 to :2785; `AU_P_XNR_L` :2791 to :2794 | percent (P_*_L) |
| total exports | `AU_EN_X = AU_EN_X_RES+AU_EN_X_AG+AU_EN_X_NR` :3523 | $ |
| imports, nominal | `AU_EN_M = AU_M*exp((AU_P_M_L+AU_P_STAR_L+AU_PADJ_IMP)/100)` :3529; `AU_P_M_L` :2809 | $ |
| nominal GDP | `AU_YEN` :3532 (expenditure sum scaled by YER/Σvolumes) | $ |
| trade-balance ratio | `AU_TBN_GDP = 100*(AU_SHE_X-AU_SHE_M)` :3592; `AU_SHE_X = AU_EN_X/AU_YEN` :3553, `AU_SHE_M` :3556 | % of GDP (×100 visible) |
| what NFA reads | `AU_TB_EFF = AU_TB_GAP+au_tbn_on*(AU_TBN_GDP-AU_TB_GAP-X_AU_TBNREF)` :2626, `au_tbn_on = 1` :2318 | % of quarterly GDP |

[stated] With `au_tbn_on = 1`, `AU_TB_EFF = AU_TBN_GDP - X_AU_TBNREF`. `AU_TB_GAP` (:2614) cancels algebraically, so it lives
only on the reference pass and on history (`apply_review_rows.m:215-216`: `AU_TB_EFF` equals `AU_TB_GAP` on history). Row NF's
receipts leg `+100*au_phi_fo*au_wqn_m*(AU_PCOM_AUD_BAR-au_pcom_aud_norm)` inside `AU_TB_GAP` is therefore **dead in deviations**
[inferred from :2626]. In deviations the trade leg is exactly the nominal layer's trade balance.

### 1.2 Primary income: a gap object (rows NF, SP.H5R, BW)

`AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP) - AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100 + res_AU_INC_OUT_GAP` (:2617), in % of GDP.

- **The owners' leg.** The weight is `au_phi_fo*au_wqn_m` = 0.7 × 0.118 = 0.0826 (:1523, :1553). It multiplies 100 × the log A$ commodity price
  **at the equilibrium real rate**, `AU_PCOM_AUD_EQ = AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W` (:3424; ruling R288/R289, SP.H5R,
  §1.-924/-925), plus the bulk wedge (row BW) and the mining output **gap** `AU_QM_GAP`. It has unit price elasticity, no
  trend volume (`AU_QM_TREND` is absent), it is gross of company tax and royalties, and it does not see `AU_S_GAP` [stated].
- **The sector layer's own objects** say something else [stated: :3457, :3622, :3112]:
  - `AU_VN_M = AU_Q_M*exp((AU_P_QM_L+...)/100)`, at 9.0 % of GDP at launch (67.84 / 751.69, dump no-shock Q1).
  - `AU_GOS_M = AU_VN_M - AU_COE_M`, at 8.2 % of GDP.
  - The government takes `AU_REV_RES_GAP = 100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-..)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-..)`,
    with company tax 0.1208 and royalties 0.0988.
  - Households get `(1-au_phi_fo)*AU_GOS_M` **gross of tax** through `AU_GOS_DIST` (:3634).

  So the three claims on a mining surplus gain do not sum to one (finding A6) [stated].
- **Interest on the stock** is **present**: `+au_chi_nfa_i*(au_i_ss+au_tp_ss)/100*AU_NFA_GDP(-1)` (sign through −INC_OUT).
  - It runs at a **fixed nominal steady-state rate**: 0.5 × (1.0491+0.3) = 0.6746 %/q, which is half the steady-state long rate
    (`archive/au_pac.mod:1299`: "fraction of the long rate").
  - It applies to the NFA **deviation from its sample mean**, not to the level. `AU_NFA_GDP` is −NIIP in % of quarterly GDP, less
    its 1993Q1+ mean (`auspac/blocks/financial.m:986-1000`; `data/build_bop_nfa_q.py`). The mean is −197.9, and the 2026Q1 level is −96.0
    (`data/bop_nfa_q.csv`: nfa_pct − nfa_lev) [stated].
  - There is **no live-rate leg** and no leg on the level [stated].

### 1.3 The stock

`AU_NFA_GDP = AU_TB_EFF + AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1) - AU_INC_OUT_GAP + au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1)) + res_AU_NFA_GDP` (:2620)

- **Open-loop root**: ρ_N = 1 − θ + χ(i_ss+tp_ss)/100 = 1 − 0.025 + 0.006746 = **0.981746** [inferred from :1548, :1507, :1508, :1550].
- **Growth dilution: absent as accounting.** θ = 0.025 is the reference's "stock-EC on NIIP/GDP, stationary"
  (`archive/au_pac.mod:1300`). Trend nominal growth is g_n = `au_g_y`+`au_pi_ss` = 0.5537+0.625 = 1.1787 %/q, which corresponds
  to 1−e^(−g_n) = 0.01172. θ therefore holds about 0.0117 of dilution plus about 0.0133 of non-accounting reversion [inferred].
  Dilution of the **level** when nominal GDP jumps (level × Δln YEN) is absent [stated].
- **Valuation: present on the gap only.** `au_nfa_reval` = 0.45 % of quarterly GDP per 1 % real depreciation, on
  ΔAU_S_GAP. ΔAU_S_BAR (the FEER, the commodity part and GA) is not valued [stated :2620, :2587].
- **The anchor**: `AU_NFA_BAR = ρ_N*AU_NFA_BAR(-1) + res_AU_NFA_BAR` (:2611). Its history is the HP trend of the data (R314). It is
  autonomous on the projection and zero in every deviation [stated].
- **History**: `res_AU_NFA_GDP` and `res_AU_INC_OUT_GAP` absorb the data. With 'rebase' carry the projection residuals are not
  necessarily zero, but they are identical across arms [inferred from the auspac_baseline carry; read at the guard, S1].
- **Launch, no-shock path**: `AU_NFA_GDP` +98.8 at Q1 (dump). NFL1's no-shock path runs +110 → +2.5 at Q199 [stated §1.-1163].

### 1.4 The current account and its readers

- `AU_CA_GAP = AU_TB_EFF - AU_INC_OUT_GAP` (:2623): **no reader** [stated].
- `AU_GNI_GAP` (:2629): no reader. It carries its own fixed-weight trading gain.
- `AU_B_ROW = -(AU_B_N+AU_B_H+AU_B_G+AU_B_F)` (:3109): a **second** current account built from the sector financial balances,
  with no reader. Its implied steady-state rest-of-world net wealth is 0 (`AU_B_H`'s interest leg uses −(w_G+w_F+w_N), :3079),
  against a data level of −96 % of quarterly GDP [stated].
- **The only dynamic reader of the block is the `AU_S_GAP` NFA leg** (:2557, the same text in MCE :2488 and HY :2472). Its
  coefficients: `au_s_nfa` = 1.125e-4, so ×100 gives 0.01125, and `au_s_rho` 0.775, giving a long-run gain 0.01125/0.225 =
  **0.05 % real appreciation per % of quarterly GDP of NFA** [inferred]. In MCE, `AU_PV_I_UIP` carries its own forward anchor
  (mce :2548), and the NFA leg is the same backward term.

### 1.5 Forward regimes

The six external equations are textually identical in `consumption_joint_mce.mod` (:2524-2534) and
`consumption_joint_hyb.mod` (:2508-2518). `X_AU_TBNREF` is declared in both (mce :2086, hyb :2072). PF reads the X columns
from the base model's `auspac_baseline(2*T)` (`pf_exhibit_setup.m:85,127`). `pf_x_drop.m` and `build_joint_mce.m` carry no
external-block entries [stated].

---

## 2. The gap list, with a dynamics verdict per leg

The yardstick: Δ(real rate, long run) ≈ −0.05 × ΔNFA, and per quarter −0.01125 × ΔNFA(−1).

| # | leg | status | dynamics verdict |
|---|---|---|---|
| G1 | Trade balance | on the nominal layer in deviations (row TB). `AU_TB_GAP` and NF's receipts leg are dead in deviations | **none left**; levels only (the reference path) |
| G2 | Owners' income | gap object: fixed share 0.0826, unit elasticity, A$ at **S_BAR** not S, gap volume only, **gross of tax**; shares do not sum to one | **matters (E1).** eps_tot_perm: own 0.65 now vs 0.45 (Q1) → 0.72–0.76 (Q40–Q120) on the nominal layer; NFA shifts +1 early, −2…−3 late. eps_pbulk: 0.83 vs about 0.66, a permanent CA +0.16 → NFA about +5 by Q120. eps_s: owners fall −0.28…−0.56 for 4 q → NFA trough 1.5–2.5 shallower. eps_qm_trend: owners now see trend volume. Real rate ≤ 0.3 % in the long run |
| G3 | Interest on the stock | fixed steady-state rate on the deviation stock; no live-rate leg, no level leg | **negligible for business-cycle arms** (eps_i: 0.5 × 96 × 0.05/100 ≈ 0.024 %GDP/q at the live 10-year; at the smoothed asset rate, `au_rho_i_asset` 0.983, about 0.0004/q). **Matters for permanent-inflation arms only together with G4** (section 4) |
| G4 | Growth dilution | θ = 0.025 stands in for it (accounting share ≈ 0.0117); level dilution absent | levels or persistence. Replacing θ raises the NFA root to 0.995 (section 5), with an LR3 wall risk. Level dilution moves NFA +0.7…+1.4 on price-level arms (eps_tot_perm, eps_pbulk), which decays, so real rate < 0.05 % |
| G5 | Valuation | ΔS_GAP only | small: eps_tot_perm S_BAR −2.14 → NFA −0.96 once, decaying; eps_eff_bar +0.27. Real rate ≤ 0.05 % (E2) |
| G6 | Anchor `AU_NFA_BAR` | autonomous, zero in deviations | none |
| G7 | `AU_CA_GAP`, `AU_GNI_GAP`, `AU_B_ROW` | sinks; GNI on a fixed weight; B_ROW a second, inconsistent current account | none (no reader). Report in the guard |
| G8 | Residents' share | `AU_GOS_DIST` takes (1−φ)·GOS_M gross of tax (:3634) | **matters, but through consumption, not the external block.** About −0.05 to −0.09 % of GDP of household income on eps_tot_perm [inferred]. This is review row 1.4's channel: E6, deferred |

Three numbers decide G2 [stated, dump_NTL1 eps_tot_perm]:
- `AU_REV_RES_GAP` rises +0.089 (Q1) → +0.29 (Q40–Q120).
- That implies a mining-share deviation Δs = REV/(cit+roy) of 0.80 (Q2) → 1.32–1.39 (Q40–Q80) % of GDP.
- The nominal-layer owners' income is φ(1−cit−roy)·Δs = 0.546·Δs.

Q1 computed directly: 0.7 × 0.879 × 0.738 = 0.45.

---

## 3. The design: an exact stock-flow identity in gap form

**Target identity.** Levels, % of quarterly GDP. N is the level of net foreign assets, R the nominal return on the position (%/q):

N_t = N_{t−1}·(1+R_t/100)·YEN_{t−1}/YEN_t + TB_t − OWN_t + VAL_t

The model works in N^m = AU_NFA_GDP = N − μ, with μ = −197.9 (sample mean). Every step adds one term of the form
`au_X_on*(OBJECT − X_AU_XREF)`. X_AU_XREF is the realised OBJECT on history and the all-terms-off no-shock path on the
projection, the row TB / BW / KD idiom (`apply_review_rows.m:172-201`, `auspac_baseline.m:1106-1160`). So history, residuals and
the no-shock path do not move. Steps are ordered by value to the dynamics.

### E1: the owners' income on the nominal layer (RECOMMENDED, first)

**Equations** (Dynare). They replace the owners' leg in deviations. The interest leg and the residual stay.

```
AU_INC_OUT_GAP =  AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;
AU_OWN_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP);
AU_OWN_N =  100*au_phi_fo*((1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));
```

**Units.**
- `AU_OWN_N` is % of GDP: a ratio of two $ levels, with the ×100 visible.
- `AU_OWN_GAP` is % of GDP: unchanged text.
- `X_AU_OWNREF` is % of GDP.

**Exact shares.** The royalty term is booked on the same object and timing as `AU_REV_RES_GAP` (:3112). So foreign
φ[(1−cit)G − roy·V′], government cit·G + roy·V′, and residents (1−φ)[(1−cit)G − roy·V′] sum to G, the mining GOS share
[inferred, algebra].

**Stated limits.**
- Company tax is levied on GOS without deducting royalties.
- `AU_GOS_M` includes "net other taxes on production" (`simulation/identities/model.inc:215`).

**What is replaced and what stays.**
- Replaced in deviations: the fixed-weight owners' leg. That reopens SP.H5R's equilibrium-rate choice (R288/R289) and R279's
  A$ income object for this leg, as a soft barrier under R435. The test SP.H5R carries goes with it: LR3 eps_pibar_au NFA,
  K4 below.
- Stays as reads: `AU_OWN_GAP` (the old leg, now the reference and history object), `AU_TB_GAP`, `AU_NFA_BAR`, `AU_GNI_GAP`
  (still reads `AU_INC_OUT_GAP`), the interest leg, θ, and the valuation.
- BW's property survives: the bulk wedge reaches `AU_GOS_M` through the mining VA price (`AU_PI_Q_M` :2890 reads
  `AU_PBW_DEV`).

**Sequencing.** E1's commodity numbers scale with the mining VA price's long-run elasticity, 1.37. **Read E1 after CO5 decides
that elasticity**, or re-read E1's bars if CO5 changes it.

**Edit 1: `auspac/model/apply_review_rows.m`.** Insert after line 188 (the ROW TB block's `au_tbn_on` assignment), before
ROW KD. Every anchor appears exactly once in `consumption_joint.mod`, `_pf.mod`, `_mce.mod` and `_hyb.mod` [stated,
counted]. The concatenated `[aow aoe]` also appears once [stated].

```matlab
% ---- ROW CO8.E1 (research/model_build/programmes/close_out_2026-11-13/specs/CO8_SPEC.md; finding A6, review row 1.3 proper). The foreign owners'
% income read a fixed weight (au_phi_fo*au_wqn_m) times the A$ commodity price at the equilibrium real rate, the bulk wedge and the mining output
% gap, gross of tax. It now moves with the sector layer's mining surplus: the foreign share of AU_GOS_M net of company tax and royalties, booked
% on the objects and timing AU_REV_RES_GAP uses, so the foreign, government and resident claims on a mining surplus sum to it. Gap form
% (X_AU_OWNREF: the realised difference on history; the all-terms-off no-shock path on the projection; gate au_own_on): no residual, history or
% no-shock path moves. Reopens SP.H5R's equilibrium-rate owners' leg (R288/R289) under R435, carrying its LR3 eps_pibar_au NFA test.
aow = 'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP)';
aoe = '-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;';
arv = 'AU_REV_RES_GAP =  100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0);';
assert(numel(strfind(txt, [aow aoe])) == 1, 'apply_review_rows ROW CO8.E1: the AU_INC_OUT_GAP equation');
assert(numel(strfind(txt, arv)) == 1 && numel(strfind(txt, 'AU_GOS_M =  AU_VN_M - AU_COE_M;')) == 1, 'apply_review_rows ROW CO8.E1: the resource-revenue law or the mining surplus moved (the shares must book the same objects)');
txt = strrep(txt, [aow aoe], ['AU_INC_OUT_GAP =  AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)' aoe newline newline ...
      sprintf('\t[blockname='''',name=''AU_OWN_GAP'']') newline ...
      sprintf('\tAU_OWN_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP);') newline newline ...
      sprintf('\t[blockname='''',name=''AU_OWN_N'']') newline ...
      sprintf('\tAU_OWN_N =  100*au_phi_fo*((1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_OWN_GAP\n\tAU_OWN_N\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_OWN_GAP / AU_OWN_N not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_own_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_own_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_OWNREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_OWNREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_own_on = 1;   // ROW CO8.E1: the owners'' income on the nominal layer, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_own_on not assigned');
```

**Edit 2: the history, the same file.** Insert inside `if nargin >= 2 && ~isempty(root)`, before the line that begins
`db.AU_ABS_L = dseries(` (line 218, which saves `dbase_updated`). The parameter literals are read from the joint text, as
ROW 2.2 does at :137. All five are numeric assignment lines, each appearing once (:1521, :1523, :1553, :1890, :1892) [stated].

```matlab
    assert(all(ismember({'AU_GOS_M', 'AU_VN_M', 'AU_YEN', 'AU_PCOM_AUD_EQ', 'AU_QM_GAP'}, db.name)), 'apply_review_rows ROW CO8.E1: dbase_updated lacks a mining-surplus or owners'' history');
    pv = @(n) str2double(regexp(txt, ['(?<![A-Za-z0-9_])' n '\s*=\s*([-0-9.eE+]+)\s*;'], 'tokens', 'once'));
    pp = cellfun(pv, {'au_phi_fo', 'au_wqn_m', 'au_pcom_aud_norm', 'au_chi_cit_gos', 'au_chi_roy_vn'}); assert(all(isfinite(pp)), 'apply_review_rows ROW CO8.E1: an owners'' parameter is not a numeric literal in the joint');
    og = pp(1)*pp(2)*(100*(db.AU_PCOM_AUD_EQ.data - pp(3)) + 100*db.AU_QM_GAP.data);   % AU_PBW_DEV is zero on history (ROW BW)
    vy = db.AU_VN_M.data./db.AU_YEN.data; on = 100*pp(1)*((1 - pp(4))*db.AU_GOS_M.data./db.AU_YEN.data - pp(5)*[NaN; vy(1:end-1)]);
    ox = on - og; ox(~isfinite(ox)) = 0;   % ROW CO8.E1: X_AU_OWNREF is the realised difference, so the term is zero on history
    db.AU_OWN_GAP = dseries(og, db.dates(1), 'AU_OWN_GAP'); db.AU_OWN_N = dseries(on, db.dates(1), 'AU_OWN_N'); db.X_AU_OWNREF = dseries(ox, db.dates(1), 'X_AU_OWNREF');
    fprintf('apply_review_rows ROW CO8.E1: owners'' histories written (gap object last %.4f, nominal layer last %.4f, reference last %.4f)\n', og(end), on(end), ox(end));
```

Also append `, CO8.E1` to the final `fprintf` at :222.

**Edit 3: `auspac/parity/auspac_baseline.m`.**
- After line 1119, the `jtb` line, add:
```matlab
    jow = find(strcmp(exon, 'X_AU_OWNREF'), 1); if ~isempty(jow), gnm{end+1} = 'au_own_on'; end   % ROW CO8.E1: off on the reference pass
```
- After line 1156, the `end` of the `if ~isempty(jtb)` fill, add:
```matlab
        if ~isempty(jow)   % ROW CO8.E1: the owners' income on the nominal layer less the gap object, the same quarter
            oq = sref.AU_OWN_N.data - sref.AU_OWN_GAP.data; X0(:, jow) = oq(ilast + (1:T));
            fprintf('auspac_baseline ROW CO8.E1: X_AU_OWNREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jow), T, X0(T, jow));
        end
```

**`build_joint_mce.m`, `pf_x_drop.m`: no edit.** `X_AU_OWNREF` keeps its reader in MCE and HY, because the
`AU_INC_OUT_GAP` text is copied verbatim, like `X_AU_TBNREF`. No belief or forward object enters. PF gets the column from the
base model's baseline (`pf_exhibit_setup.m:85,127`) [inferred from the row TB precedent; confirm that the generated
`_mce.mod` and `_hyb.mod` each contain the three new lines once, Check RC style].

**Tier D form, `DEV_PATCH=co8_e1_tierD.py`.** Tier D patches only the joint and does not rebuild `dbase_updated`. So inline the term
with a parameter literal (the RE idiom, §1.-1165). It has the same deviations as the landing form:
```
AU_INC_OUT_GAP =  (1-au_own_on)*au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP)+au_own_on*(100*au_phi_fo*((1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1))-au_own_ref)-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;
```
- Declare `au_own_on` = 1 and `au_own_ref` = literal from the env var `CO8_OWNREF`. DEV_SET runs before DEV_PATCH, so it cannot set
  a parameter the patch declares.
- The literal is (OWN_N − OWN_GAP) at the launch quarter. An estimate from the dump's Q1 levels is about **1.1** [inferred:
  OWN_N ≈ 70 × (0.879 × 61.708 − 0.0988 × 67.839)/751.69 = 4.43; OWN_GAP ≈ 2.628 + 0.0067 × 99 ≈ 3.30, if the Q1 residual is ≈ 0].
- Replace it by the MATLAB read of `dbase_updated` when the machine is free.
- A wrong literal shifts only the no-shock NFA level. That is second order in the differenced IRFs; Tier D cannot see it, the screen does.
- Run `DEV_MCE=1 DEV_LR_ARMS=eps_s,eps_pibar_au,eps_i,eps_c,eps_eff_bar,eps_pop_wdr,eps_tot_perm`.
- Then run the extra-arms probe on the **patched** workspace joint. `evidence/night_2026-11-12/run_extra.sh` copies the LIVE joint:
  apply the patch after its `cp`. Use `EXTRA_ARMS=eps_pbulk,eps_pcom_tr,eps_qm_trend,eps_c,eps_i`.

### E5: Check CA, the identity guard (build WITH E1; no model change)

This follows Check IOA's pattern (`auspac/aux/check_io_account.py`).
- **Dump.** A probe `auspac/probes/ca_account_probe.m`, called by `run_sector_probe.sh` after `io_account_probe`, CWD
  `auspac/model`, T = 200. It writes `auspac/probes/ca_account_dump.csv` with an md5 header.
- **Arms**: base, eps_i, eps_c, eps_s, eps_pibar_au, eps_tot_perm (res_AU_PCOM_BAR+res_AU_PCOM_STEP, log 1.1) and eps_pbulk
  (AU_PBULK_W +0.10 level).
- **Columns**: AU_NFA_GDP, AU_TB_EFF, AU_TBN_GDP, AU_EN_X, AU_EN_M, AU_YEN, AU_INC_OUT_GAP, AU_OWN_GAP, AU_OWN_N, AU_GOS_M,
  AU_VN_M, AU_REV_RES_GAP, AU_GOS_DIST, AU_S_GAP, AU_S_BAR, AU_CA_GAP and AU_B_ROW, plus the exogenous columns res_AU_NFA_GDP,
  res_AU_INC_OUT_GAP, X_AU_TBNREF and X_AU_OWNREF.

Guard `auspac/aux/check_ca_account.py` (Check CA). It runs nothing. Notation: d(x) = x_arm − x_base, ρ_N, v and χi* = χ(i_ss+tp_ss)/100
are read from the compiled object, and θ likewise.

- **S0.** The dump is complete, its md5 matches the live joint, and `model_facts` is fresh. Otherwise NOT MEASURED, never a pass.
- **S1, levels on every path.** NFA_t − (1−θ+χi*)NFA_{t−1} − TB_EFF_t + (INC_OUT_t + χi*·NFA_{t−1}) − v·ΔS_GAP_t − res_NFA_t = 0,
  wall 1e-10. Also res_AU_NFA_GDP and res_AU_INC_OUT_GAP must be identical across arms, wall 1e-12: a shock moves no residual.
- **S2, deviations tied to the nominal layer (the substance).** The residual is
  d(NFA_t) − ρ_N·d(NFA_{t−1}) − d(TBN*_t) + d(OWN*_t) − v·d(ΔS_GAP_t) [− v·d(ΔS_BAR_t) after E2], where TBN* = 100(EN_X−EN_M)/YEN and
  OWN* = 100φ((1−cit)GOS_M/YEN − roy·VN_M(−1)/YEN(−1)) are **recomputed from the dumped $ levels**, not read from the
  model's own ratios. Wall |res| ≤ 1e-8 (% of quarterly GDP) on every arm and quarter. Before E1 the owners' part is REPORT: it
  prints d(OWN_GAP) − d(OWN*), the gap object's departure.
- **S3, decomposition (REPORT)** per arm at Q4, Q20, Q120 and Q200: trade, owners, steady-state interest, valuation, **the θ flow
  labelled NON-ACCOUNTING**, the accounting dilution it stands for (−(1−e^{−g_n})·d(N)), and the legs E3 would add (level
  dilution, live interest), so the omissions are printed, not hidden. Also d(AU_B_ROW) against d(AU_CA_GAP).
- **S4, shares (REPORT now, WALL after E6).** On eps_tot_perm and eps_pbulk: d(OWN*) + d(AU_REV_RES_GAP) + resident share
  [(1−φ)·d((1−cit)G − roy·V′)] = d(100·GOS_M/YEN), wall 1e-8. Also print what `AU_GOS_DIST` actually books (gross).
- **S5.** The text of `AU_NFA_GDP`, `AU_INC_OUT_GAP`, `AU_OWN_GAP`, `AU_OWN_N`, `AU_TB_EFF` and `AU_CA_GAP` is identical in R0, MCE
  and HY, so the R0 proof covers the forward regimes (Check IOA S3).
- **S6, negative control.** Recompute S2 with φ × 1.01; it must FAIL.
- **Stated limit.** S2 proves the bookkeeping, not the shares' values (φ, cit, roy), and not the θ flow's economics.

### E2: valuation on the full real rate (OPTIONAL, second)

- Anchor (once in all four `.mod`) [stated]: `+au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1))+res_AU_NFA_GDP;`
- Replacement: `+au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1)+au_vb_on*(AU_S_BAR-AU_S_BAR(-1)-X_AU_VBREF))+res_AU_NFA_GDP;`
- Declare `au_vb_on` (= 1) and `X_AU_VBREF`. History: `sb = db.AU_S_BAR.data; vb = [NaN; diff(sb)]; vb(~isfinite(vb)) = 0;
  db.X_AU_VBREF = dseries(vb, ...)`.
- Baseline: `jvb` with gate `au_vb_on`; fill `sb = sref.AU_S_BAR.data; X0(:, jvb) = sb(ilast+(1:T)) - sb(ilast+(0:T-1));`.
- Units: both are percent, so no bridge.
- Value: eps_tot_perm NFA −0.96 at Q1, decaying; eps_eff_bar +0.27; real rate ≤ 0.05 %. Exact, cheap, and nearly invisible.
  Take it in the same batch as E1 only if the guard's S2 should include it. Otherwise drop it.

### E3: level dilution plus live-rate interest (DO NOT DO NOW)

`+au_dl_on*((AU_NFA_GDP(-1)+au_nfa_mu)*(exp(log(AU_YEN(-1)/AU_YEN)+(au_g_y+au_pi_ss)/100)-1)+au_chi_nfa_i*(AU_NFA_GDP(-1)+au_nfa_mu)*(AU_I10Y_GAP+AU_PITAR_DEV)/100-X_AU_DLREF)`,
with `au_nfa_mu = -197.9`.

Why not:
1. With χ = 0.5, a permanent inflation-target rise (LR4 eps_pibar_perm, +0.25 %/q) dilutes the liability ratio by about
   N·0.0025 ≈ +0.25…+0.5 %GDP/q, but the interest leg offsets only half. The result is NFA about +2…+9, and the real rate
   −0.1…−0.45 % **permanently**: inflation stops being neutral for the real exchange rate [inferred].
2. The honest form needs the net position split into nominal debt (diluted, nominal interest) and equity (revalued with prices,
   not diluted). The split is in ABS 5302 but not in the repo [assumed-absent].
3. On business-cycle arms it moves NFA by less than 0.2 and the real rate by less than 0.002 %.

So it changes levels or the long run on arms that already have their own walls, for the wrong reason.

### E4: θ → accounting dilution (DO NOT DO)

**E4 as a relabel.** Replace −θ·NFA(−1) by the accounting (e^{−g_n}−1)·NFA(−1) and keep an explicit stabiliser
θ_ec = θ − (1−e^{−g_n}) = 0.0133. The root does not change, so nothing moves. Do it in the guard (S3 prints the split), not
in the model.

**E4′, dropping the stabiliser.**
- The open-loop root goes 0.98175 → 0.99495.
- The closed-loop half-life goes from 17–23 q to 29–44 q (section 5 table).
- Permanent-arm NFA levels grow about ×1.5–2.5.
- The LR3 NFA walls on the temporary arms (|NFA(Q200)| ≤ 0.05, settled; R76) likely FAIL. The eps_s NFA trough is −4.65 at
  Q40, and 0.98^160 × 4.65 ≈ 0.2.
- It reopens the ported stock-EC and R76.
- The only dynamics it buys is a slower NFA return feeding the real rate at 0.01125 a quarter.

Not without a ruling.

### E6: the residents' share net of tax (DEFERRED to the household-income row; listed for completeness)

`AU_GOS_DIST = AU_GOS_NM + AU_GOS_AG + (1-au_phi_fo)*AU_GOS_M` becomes
`... + (1-au_phi_fo)*((1-au_chi_cit_gos)*AU_GOS_M - au_chi_roy_vn*AU_VN_M(-1)*AU_YEN/AU_YEN(-1))`, in gap form.

- This is what makes S4 a wall, completing row 1.3's "shares sum to one".
- It moves consumption, not the external block: about −0.05…−0.09 % of GDP of household income on eps_tot_perm.
- `AU_PROPN`'s share form (:3643) and its `AU_PROPADJ` history must be re-derived.
- Coordinate with review row 1.4. **Not part of CO8's landing.**

### Steps NOT to do because they change levels only

- Rewiring `AU_GNI_GAP`, `AU_CA_GAP` or `AU_B_ROW` (no reader).
- Deleting `AU_TB_GAP` (dead in deviations, but it carries the history).
- The `AU_NFA_BAR` anchor.
- E4 (relabel).
- E3 (see above).

---

## 4. Pre-registered Tier D bars

R0 numbers. MCE in brackets where `DEV_MCE=1` reads it. The record is NTL2, or NTL1 for the dump arms.

**E1** (the bars are mine, from section 2's arithmetic, with an effective NFA root of 0.965–0.975 and ignoring the second-order
feedback through the real rate):

| read | cell / path | record | bar |
|---|---|---|---|
| owners' income, eps_tot_perm (dump d(AU_OWN_N)) | Q1 / Q40–Q120 | 0.65 flat | Q1 ∈ [0.40, 0.50]; Q40–Q120 ∈ [0.65, 0.82] |
| NFA eps_tot_perm | Q4 / Q40 / **Q120** | −0.21 / −2.90 / +2.26 | [+0.2, +1.2] / [−4.0, −1.5] / **[−3.0, +1.0]**; abs value ≤ 5 to Q200; settled (Q160→Q200 change ≤ 1.0) |
| NFA eps_pbulk (extra arm) | Q8 / **Q120** | −0.40 / −0.16 | [+0.0, +1.5] / **[+2.0, +8.0]**; settled |
| NFA eps_c | every quarter | Q12 −2.75 | within ±0.3 of record; **Q120 ∈ [−0.3, +0.4]** |
| NFA eps_s | Q8 / Q40 | −1.93 / −4.65 | [−1.0, +1.0] / [−4.3, −3.0] |
| NFA eps_qm_trend (extra arm) | Q200 | −5.27 (still moving) | report only; direction: owners now rise with trend volume |
| class table, R0 and MCE | every cell of eps_i, eps_c, eps_g, eps_tp, eps_pQ_nm, eps_pibar_au and the supply arms | — | 0 sign changes; move ≤ 0.01 |
| class table | eps_tot_perm `real_exchange_rate_pct` | −2.2251 @Q200 (MCE −2.5577 @Q2) | R0 ∈ [−2.25, −2.05] (less appreciation); MCE peak unchanged ±0.02 |
| class table | eps_s `real_exchange_rate_pct`, exports, imports | peak −10 @Q1 | peak unchanged; tail moves ≤ 0.15 |
| LR mini | LR3 NFA rows eps_s, eps_pibar_au, eps_i, eps_c | GA1F1: −0.069 C / −0.011 / −0.021 / −0.004 | no new FAIL; abs(dev@T) ≤ record + 0.02 (eps_s expected smaller) |
| LR mini | LR1/LR2 NFA (report) | ≈ 0 (NFL1) | abs value ≤ 0.5 |

**E2** (if taken): every class cell moves ≤ 0.01, except eps_tot_perm's real rate ≤ 0.05. NFA on eps_tot_perm is lower than E1's
path by 0.96 at Q1, and the gap is ≤ 0.2 by Q40. LR1/LR2 NFA change ≤ 0.3 at T/2 and ≤ 0.05 at T.

**Null control** (screen only; Tier D cannot see it): the no-shock path of every variable is within 1e-6 of the record's, and
`AU_INC_OUT_GAP` on history equals the record's to 1e-10.

## 5. Stability: the closed loop

**The reduced system** [inferred from :2557, :2560, :2620]:
- n_t = ρ n_{t−1} + tb_t + v(S_t − S_{t−1}).
- S_t = (ρ_s+μ)S_{t−1} − μ S_{t−2} − k n_{t−1}, with k = 0.01125, ρ_s = 0.775 and μ = 0.2076.
- tb_t = b(L)S_t, with long-run gain b (% of GDP per % real depreciation; b > 0 is Marshall–Lerner).

**The slow root.** Since S is fast relative to n, the slow root is λ ≈ ρ − b·k/(1−ρ_s) = ρ − 0.05·b. Valuation acts on ΔS and
drops out of the static gain. **Stationary iff b > 20(ρ − 1).**

| variant | ρ | condition | holds? |
|---|---|---|---|
| now (θ) | 0.98175 | b > −0.37 | yes, for any b ≥ 0 |
| E4′, χ = 0.5 | 0.99495 | b > −0.10 | yes |
| E4′ + E3 with χ = 1 (full long rate on the whole position) | 1.00162 | b > **0.032** | yes if b ≈ 0.2–0.3; **marginal if b < 0.1** |

**Measured b** [inferred]:
- On eps_s (dump_NTL1), the cumulative ΔTBN/ΔS over Q1–Q120 is −7.2/−26.1, so **b ≈ 0.27**.
- The record's NFA tail roots are 0.958–0.977 (eps_c Q40→Q60, eps_s Q60→Q120). A four-state reduced system (lag λ 0.6–0.85)
  reproduces them at b = 0.2–0.3.

**Dominant roots** (scratch computation, `roots.py`) at b = 0.2 and 0.3:
- now: 0.971 / 0.965 (half-life 23 / 19 q);
- E4′ χ = 0.5: 0.984 / 0.979 (44 / 32 q);
- E4′ χ = 1: 0.991 / 0.986 (80 / 49 q);
- no dilution at all: 0.997 / 0.991.

**The condition holds by a factor of 6–8 in every variant.** The combination that must not be built is **E4′ with E3 at χ = 1**.
- With b < 0.1 its root is ≥ 0.9965, which is effectively a unit root on the LR horizon.
- Even with b = 0.2–0.3 it fails the LR3 NFA walls.

E1 does not change ρ or b. It only changes the forcing, so it cannot affect stability [inferred]. The same condition applies in
MCE and HY: the NFA leg of `AU_S_GAP` is the same backward term (mce :2488, hyb :2472), and NFA is predetermined (BK unaffected).

## 6. Kill clauses (E1; the same for E2)

- **K1, non-stationary NFA** on any arm: on eps_tot_perm, eps_pbulk, eps_pfarm, eps_qm_trend, eps_wdr_perm or an LR1/LR2 arm,
  abs(NFA(Q200)) > 3 and abs(NFA(Q200) − NFA(Q160)) > 10 % of abs(NFA(Q200)) with a growing magnitude. A new root ≥ 1 that
  loads on NFA in `system_roots_probe` also counts.
- **K2, history replication broken.** Pilot WALL 1 fails on `AU_INC_OUT_GAP`, `AU_OWN_*` or `AU_NFA_GDP`, or the no-shock null
  (above) fails at the screen, and gap form cannot restore it. Then the row stops and row TB stays the external account
  (Programme CO §6).
- **K3, a sign flip of the real exchange rate on eps_i** in any regime (record −0.56 / −0.54 / −0.61, appreciation), or a lost
  `fx_ok`.
- **K4, a new LR3 FAIL on an NFA row**, eps_pibar_au above all. That is SP.H5R's kill (SPH5L1, §1.-924: +0.37 at T=200), carried
  under R288's reopening.
- **K5**, any convergence failure in R0, MCE or HY (R418).

## 7. What this reading cannot see

1. **b, the trade balance's long-run real-rate response**, is inferred from one arm's cumulative ratio. Nothing in the repo
   measures it directly.
2. **E1's predictions are linear superpositions.** They use an effective NFA root of 0.965–0.975 and ignore the feedback of
   ΔNFA on S and back on trade. They also assume the GOS_M share and the VN_M share move together (COE_M is nearly flat), and
   take the later-quarter shares from `AU_REV_RES_GAP`. Q1 is computed directly.
3. **The level of NFA after E1** on commodity and bulk arms depends on resident behaviour no reading here checks: households
   receive (1−φ)·GOS_M gross of tax (G8/E6), and the fiscal rule saves part of resource revenue (`AU_GOV_DEBT_RES`). A positive
   NFA on eps_pbulk under E1 is the government and residents saving their share. That is defensible, but it is not row 1.3's
   acceptance clause "NFA long-run row unchanged from NFL1 within tolerance". **That clause is incompatible with an exact
   income leg** unless E6 and the fiscal saving are also revisited. Restate it **before** Tier D as "stationary (K1) and abs
   value ≤ 10 % of quarterly GDP" (walls are not widened after a result).
4. **CO5** may change the mining VA elasticity (1.37), and E1's commodity numbers scale with it.
5. **MCE and HY** are predicted only from R0 dumps.
6. **The `res_*` carry** on the projection ('rebase') is unread. S1 will show it.
7. **No debt/equity split** of the position [assumed-absent], which is why E3 is unspecified in substance.
8. **Unmodelled detail**: royalty deductibility for company tax, and net other taxes on production inside `AU_GOS_M`.
9. **The Tier D literal `au_own_ref ≈ 1.1`** is an estimate.
10. **The LR report** on disk is GA1F1 (before row TB). The NFA LR3 rows on TB's record are known only from the Tier D mini
    (§1.-1173: 88 PASS / 4 FAIL, two of them still moving on the appreciation arm).
