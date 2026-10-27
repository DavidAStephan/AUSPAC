#!/usr/bin/env python3
"""apply_SP_N1.py -- ROW SP.N1 (R351/R352, register §1.-1042/-1043; PREREG_SP_NK.md; SCOPE_SP_N1_SECTOR_GAPS.md, design (a); doctrine R272): the sector output gaps carry the MEASURED sector cycle.
Gap history = the two-sided HP(1600) cycle of log sector output LESS capacity (D_k = log AU_Q_k - capacity_k, the capacity being the identity's own gap-free law), so the exogenous add-factor AU_QADJ_k that
build_sector_layer.m derives (log AU_Q_k - law_k) becomes trend-only; AU_Q_k, AU_SD and AU_Q_WEDGE (ABS data) are unchanged bit for bit and the adding-up is exact by construction.
    M   : AU_QM_GAP        = HPc(log Q_M  - [AU_QNM_CYC + AU_QM_TREND + (1-kappa_qk_m)(AU_ELS_L - AU_QM_TREND)])      + NEW res_AU_QM_GAP (exports.mod; production's eps_q_m, data minus law on history, 0 in projection)
    NM  : AU_YHAT_NM_DEM   = w_qn_nm * HPc(log Q_NM - AU_QN_NM_L) + the N1.6c launch-window constant (12 q mean = AU_Y_GAP's); the M5 accumulator keeps running (AU_Q_NM_DEM_L stays the reporting object, theta_dem 0)
    DW  : AU_YHAT_DW_GAP   = HPc(log Q_DW  - [kappa_qh lag(log AU_KH) + (1-kappa_qh) AU_ELS_L])     (kappa_qh IMPOSED 1, supply.m:358/635 -- asserted against the layer's read)    residual res_AU_YHAT_DW_GAP / res_AU_DWS exist
    AG  : AU_YHAT_AG_GAP   = HPc(log Q_AG  - AU_ELS_L)                                                  residual res_AU_YHAT_AG_GAP exists
    NMK : AU_YHAT_NMK_GAP  = HPc(log Q_NMK - AU_QN_NMK_L)  (the capacity law of fiscal.mod on AU_K_G_L and AU_YSTAR_L)   residual res_AU_YHAT_NMK_GAP exists; + NEW res_AU_NMKS (supply.mod, the res_AU_DWS pattern) keeps AU_NMKS = 0 on history
The only DECLARATION changes: varexo +res_AU_QM_GAP (exports.mod) and +res_AU_NMKS (supply.mod); two equations carry the new residual term. Everything behind AUSPAC_N1_GAPS (default ON; '0' = the record = control C0; with the switch
OFF the two new residual terms are still in the .mod and are solved to ~0 by calibrateresiduals).
Edits:
  * data/build_dbase.m   : the HP helper n1_hp (local function), the cycles, AU_QM_GAP; inside the M5 fixed point DW, AGG and YNMD take the cycles (the fixed point collapses to one pass, theta_dem=kappa_mqc=0 asserted); after the loop
                           AGG whole-series; the NMK state at its site (capacity from KGL and AU_YSTAR_L); P1(a) asserts.
  * blocks/exports.mod/.m: +res_AU_QM_GAP varexo and term; the disclosure text restated (`[superseded]`).      * blocks/supply.mod: +res_AU_NMKS varexo and term; comment restated.
  * blocks/fiscal.m      : C-D1 (the eps_nmk inversion < 1e-12) RESTATED -- the scope says it "holds by construction"; it does NOT: with a measured NMK cycle the inversion returns the law's residual (sd ~0.0101), so the
                           exactness assert would abort the pilot at step 7g. ON: a sanity band + printed; the exactness of the residual is enforced by pilot_gate P1(d). OFF keeps the old assert. (Scope gap, said plainly.)
  * gates/pilot_gate.m   : P1(d) after calibrateresiduals: res_AU_DWS = -res_AU_YHAT_DW_GAP, res_AU_NMKS = -res_AU_YHAT_NMK_GAP, AU_EPS_NMK = res_AU_YHAT_NMK_GAP, the AU_QM_GAP law with res_AU_QM_GAP, and AU_DWS/AU_NMKS/AU_C_RDEV
                           = 0 on history (all 1e-9 / 1e-12).
  * data/build_sector_layer.m: P1(b)/(c): the adding-up (|YER - TLS - SD - sum Q|/YER <= 1e-12, AU_Q_WEDGE = TLS + SD), kappa_qh == the build_dbase literal 1, the add-factors are trend-like (sd of the quarterly change
                           of AU_QADJ_k below the gap's own for M, NM, AG; DW printed only; all printed against the T1 values). NB the scope's "within +-10 % of the T1 values" is an N1-ALONE number and is NOT valid once SP.KS has moved the capacities in the same
                           build: it is PRINTED, and the assert is the structural form (add-factor smoother than the gap). Deviation, said plainly.
DEPENDENCY ON SP.KS: the capacities (AU_QN_NM_L from AU_KB_NM, AU_KH, AU_ELS_L from AU_K, the mining capacity from the DN3 stock) are all built in build_dbase.m BEFORE the sites below (stocks ~631-665 / 805-842; N1 reads them from ~1075), so the
combined application reads whatever stocks SP.KS left -- no ordering assert between the FILES is needed, but this script asserts the anchors it needs are the live ones. ORDER of application: N2, N1, KS (disjoint anchors).
Usage: apply_SP_N1.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_N1: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD, XM, XS, SM, FS, PG, SL = 'data/build_dbase.m', 'blocks/exports.mod', 'blocks/exports.m', 'blocks/supply.mod', 'blocks/fiscal.m', 'gates/pilot_gate.m', 'data/build_sector_layer.m'
for rel in (BD, XM, XS, SM, FS, PG, SL): assert 'ROW SP.N1' not in (root / rel).read_text(encoding='utf-8'), 'apply_SP_N1: sentinel present in ' + rel
assert 'ROW SP.DN3' in (root / BD).read_text(encoding='utf-8'), 'apply_SP_N1: SP.DN3 is not in build_dbase.m (the mining capacity reads its stock)'

# ================= build_dbase.m =================
# --- block 1: the cycles and AU_QM_GAP, straight after the record's AU_QM_GAP loop
rep(BD, "end\ndl = @(x) [NaN; diff(log(x))];\n", r"""end
% ⭐⭐⭐ ROW SP.N1 (R351/R352, register §1.-1042/-1043; PREREG_SP_NK.md; SCOPE_SP_N1_SECTOR_GAPS.md design (a); doctrine R272 -- HISTORY = ACTUAL DATA): THE SECTOR OUTPUT GAPS CARRY THE MEASURED SECTOR CYCLE.
% [superseded 2026-10-27, row SP.N1] the gap histories of the record: AU_QM_GAP the AR law run on the US gap from zero (just above), AU_YHAT_DW_GAP / AU_YHAT_NMK_GAP their laws run with zero innovations inside the M5 fixed point,
% AU_YHAT_AG_GAP identically 0, AU_YHAT_NM_DEM the demand accumulator -- so the sector output LEVELS were ABS data while the gaps the PAC expectations read never saw the measured cycle (record corr with the HP cycle:
% mining +0.10, market +0.19, dwellings +0.05, farm 0), the data-minus-law sitting in the exogenous add-factors AU_QADJ_k. Now gap_k = the two-sided HP(1600) cycle of D_k = log Q_k - capacity_k (the identity's own gap-free law;
% Q_k the ABS 5206 sector VA panel, the SAME columns build_sector_layer.m reads), so the add-factors become trend-only and the adding-up is untouched (AU_Q_k, AU_SD, AU_Q_WEDGE are ABS data). HP(1600) is the family's own
% definition: the live gap laws were ESTIMATED on it (estimate_esat_bvar.m:70-71, estimate_nmk_gap.m:7-8, estimate_dwelling_supply.m:135-138, estimate_farm_gap.m:28-30) and Tier 0 recovers rho_qm 0.636 (live 0.635),
% dwellings 0.925 (0.945), farm 0.704 (0.677). The laws now need residuals on history: res_AU_QM_GAP is NEW (exports.mod), res_AU_YHAT_{NMK,DW,AG}_GAP and res_AU_DWS exist, res_AU_NMKS is NEW (supply.mod) -- all solved by
% calibrateresiduals, all 0 in projection. The market gap keeps its N1.6c launch-window normalisation (the loop below, one pass). Capacities are read AFTER SP.KS/SP.DN3 moved the stocks they come from (same build).
% ⚠ HP end point: the two-sided filter is one-sided at the sample end, so the launch cycles are pulled toward 0 and are revised every vintage (the quarterly update re-runs this file). DISCLOSED.
% AUSPAC_N1_GAPS=0 keeps the record (control C0).
n1_on = ~strcmp(getenv('AUSPAC_N1_GAPS'), '0'); n1_wnm = pprod('w_qn_nm'); n1_kqh = 1;   % kappa_qh: IMPOSED 1 (supply.m:358, asserted :635); build_sector_layer.m asserts its own read equals this literal (P1)
if n1_on
    n1_P  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string'), 'sector_va_panel.csv');
    n1_sk = qkey(datetime(n1_P.date, 'InputFormat', 'yyyy-MM-dd'));
    n1_Q  = struct('M', align_on(n1_sk, n1_P.q_mining, mk) / M_PER_BN, 'NM', align_on(n1_sk, n1_P.q_market, mk) / M_PER_BN, ...
                   'DW', align_on(n1_sk, n1_P.q_dwellings, mk) / M_PER_BN, 'AG', align_on(n1_sk, n1_P.q_ag, mk) / M_PER_BN);   % the SAME columns build_sector_layer.m reads, $m -> $bn
    n1_cap = struct('M', AU_QNM_CYC + AU_QM_TREND + (1 - kappa_qk_m)*(AU_ELS_L - AU_QM_TREND), 'NM', AU_QN_NM_L, ...
                    'DW', n1_kqh*[NaN; log(AU_KH(1:end-1))] + (1 - n1_kqh)*AU_ELS_L, 'AG', AU_ELS_L);   % build_sector_layer.m:24-28, the identities' gap-free laws
    n1_c = struct(); n1_tr = struct();
    for n1_f = {'M', 'NM', 'DW', 'AG'}
        n1_k = n1_f{1}; [n1_tr.(n1_k), n1_c.(n1_k)] = n1_hp(log(n1_Q.(n1_k)) - n1_cap.(n1_k), 1600);
    end
    assert(all(isfinite(n1_c.M)) && all(isfinite(n1_c.AG)), 'build_dbase ROW SP.N1: the mining or farm cycle is not finite on the whole panel (the record gap was)');
    AU_QM_GAP = n1_c.M;
    fprintf('build_dbase ROW SP.N1: HP(1600) sector cycles (log Q_k - capacity_k) -- sd M %.4f NM %.4f DW %.4f AG %.4f; launch M %+.5f NM(weighted) %+.5f DW %+.5f AG %+.5f (REPORTED; Tier 0 N1-alone: sd 0.0247/0.0143/0.0047/0.0800, launch +0.0152/-0.0069/-0.0028/-0.0052)\n', ...
        std(n1_c.M, 'omitnan'), std(n1_c.NM, 'omitnan'), std(n1_c.DW, 'omitnan'), std(n1_c.AG, 'omitnan'), n1_c.M(end), n1_wnm*n1_c.NM(end), n1_c.DW(end), n1_c.AG(end));
end
dl = @(x) [NaN; diff(log(x))];
""")
# --- block 2: inside the M5 fixed point
rep(BD, "    YNMD(i0) = nmd_const + QDEM(i0) - m5.w_qn_nm*AU_QN_NM_L(i0);\n", r"""    YNMD(i0) = nmd_const + QDEM(i0) - m5.w_qn_nm*AU_QN_NM_L(i0);
    if n1_on   % ROW SP.N1: the dwelling and farm gaps and the market gap are the MEASURED cycles (the fixed point collapses: nothing in the accumulator reads YNMD while theta_dem = kappa_mqc = 0)
        assert(m5.theta_dem == 0 && m5.kappa_mqc == 0, 'build_dbase ROW SP.N1: theta_dem or kappa_mqc is non-zero -- the accumulator reads YNMD and the one-pass collapse is invalid');
        assert(all(isfinite(n1_c.NM(i0:end))) && all(isfinite(n1_c.DW(i0:end))), 'build_dbase ROW SP.N1: the market or dwelling cycle is not finite from the first accumulator quarter');
        DW(i0) = n1_c.DW(i0); AGG(i0) = n1_c.AG(i0); YNMD(i0) = nmd_const + n1_wnm*n1_c.NM(i0);
    end
""")
rep(BD, "        NMK(t) = m5.rho_nmk*NMK(t-1) + m5.beta_nmk_xed*yus/100 + m5.beta_nmk_c*YNMD(t-1);\n        DW(t)  = m5.rho_dw *DW(t-1)                            + m5.beta_dw_c *YNMD(t-1);\n",
        "        NMK(t) = m5.rho_nmk*NMK(t-1) + m5.beta_nmk_xed*yus/100 + m5.beta_nmk_c*YNMD(t-1);   % [superseded 2026-10-27, row SP.N1] NMK is replaced by the measured cycle below the loop; DW by its cycle on the next line\n"
        "        DW(t)  = m5.rho_dw *DW(t-1)                            + m5.beta_dw_c *YNMD(t-1);\n"
        "        if n1_on, DW(t) = n1_c.DW(t); end   % ROW SP.N1 (the law above is kept as the record path, AUSPAC_N1_GAPS=0)\n")
rep(BD, "        AGG(t)  = m5.rho_ag*AGG(t-1);\n",
        "        AGG(t)  = m5.rho_ag*AGG(t-1);\n        if n1_on, AGG(t) = n1_c.AG(t); end   % ROW SP.N1: the farm gap is the measured cycle, no longer identically 0 (res_AU_YHAT_AG_GAP carries the innovations)\n")
rep(BD, "        YNMD(t) = nmd_const + QDEM(t) - m5.w_qn_nm*qn - m5.kappa_mqc*QABS(t);\n",
        "        YNMD(t) = nmd_const + QDEM(t) - m5.w_qn_nm*qn - m5.kappa_mqc*QABS(t);\n"
        "        if n1_on, YNMD(t) = nmd_const + n1_wnm*n1_c.NM(t); end   % ROW SP.N1: w_qn_nm * the measured market cycle + the N1.6c constant (the loop's launch-window normalisation still sets nmd_const)\n")
# --- block 3: after the loop, before the rent leg: AGG whole-series + P1(a)
rep(BD, "% ⭐ ITEM B: the rent leg as a full vector. DW is COMPLETE by here", r"""if n1_on
    % ⭐ CONTROL SP.N1-P1(a) (offline mirror: tools/sp_n1_t0.py / tools/sp_nk_mirror.py): each gap equals its HP(1600) cycle (the market gap w * cycle + the N1.6c constant), to 1e-10, on its record support.
    AGG = n1_c.AG;   % whole series (finite from the first quarter, as the record's zeros were); inside the loop it was set from i0
    n1_a = [max(abs(AU_QM_GAP - n1_c.M)), max(abs(DW(isfinite(DW)) - n1_c.DW(isfinite(DW)))), max(abs(AGG - n1_c.AG)), ...
            max(abs(YNMD(isfinite(YNMD)) - nmd_const - n1_wnm*n1_c.NM(isfinite(YNMD))))];
    assert(all(n1_a < 1e-10), 'build_dbase ROW SP.N1 (P1a): a gap differs from its HP cycle (M %.2e DW %.2e AG %.2e NM %.2e)', n1_a);
    assert(isequal(isfinite(YNMD), (1:nT)' >= i0), 'build_dbase ROW SP.N1 (P1a): the AU_YHAT_NM_DEM support differs from the record''s (finite from the first accumulator quarter)');
    fprintf('build_dbase ROW SP.N1 (P1a): AU_QM_GAP, AU_YHAT_DW_GAP, AU_YHAT_AG_GAP, AU_YHAT_NM_DEM (w*cycle + const %+.6f) = their HP cycles, max |diff| M %.1e DW %.1e AG %.1e NM %.1e; AU_YHAT_NM_DEM launch %+.5f (N1.6c window mean = AU_Y_GAP''s)\n', ...
        nmd_const, n1_a, YNMD(end));
end

% ⭐ ITEM B: the rent leg as a full vector. DW is COMPLETE by here""")
# --- block 4: the NMK state
rep(BD, "AU_YHAT_NMK_GAP = NMK;  AU_YHAT_DW_GAP = DW;\n", r"""AU_YHAT_NMK_GAP = NMK;  AU_YHAT_DW_GAP = DW;
if n1_on
    % ⭐ ROW SP.N1: the non-market gap STATE = the HP(1600) cycle of log Q_NMK less fiscal.mod's capacity law (AU_QN_NMK_L = kappa_qk_g*AU_K_G_L(-1) + (1-kappa_qk_g)*(g_y/100 + AU_YSTAR_L(-1)) + g_y*kappa_qk_g/100;
    % AU_NMK_RESID is identically 0 on history, asserted). [superseded 2026-10-27, row SP.N1] the law run with zero innovations above. The head quarter(s) before the capacity exists keep the record's seed 0 (outside every
    % estimation window, 1995+). res_AU_YHAT_NMK_GAP carries data minus law and res_AU_NMKS = -res_AU_YHAT_NMK_GAP keeps AU_NMKS (the efficiency state, supply.mod) at 0 on history: measured non-market
    % innovations are NOT read as efficiency (ABS non-market volumes are partly input-based [assumed, not checked]; the IG6 reading is the alternative, scope risk 4).
    assert(all(NMT(isfinite(NMT)) == 0), 'build_dbase ROW SP.N1: AU_NMK_TREND is not zero on history -- the non-market trend residual is not identically 0 and the NMK capacity above is incomplete');   % wording avoids the residual's NAME: fiscal.m CONTROL C-D4 counts it in this file's code lines
    n1_capK = f5.kappa_qk_g*[NaN; KGL(1:end-1)] + (1 - f5.kappa_qk_g)*([NaN; AU_YSTAR_L(1:end-1)] + m5.g_y/100) + f5.kappa_qk_g*m5.g_y/100;
    n1_QK = align_on(n1_sk, n1_P.q_nonmarket, mk) / M_PER_BN;
    [n1_trK, n1_cK] = n1_hp(log(n1_QK) - n1_capK, 1600);
    n1_sup = isfinite(NMK); n1_new = nan(size(NMK)); n1_new(n1_sup) = n1_cK(n1_sup); n1_head = n1_sup & ~isfinite(n1_cK); n1_new(n1_head) = 0;
    assert(nnz(n1_head) <= 3 && isfinite(n1_cK(end)), 'build_dbase ROW SP.N1: the non-market cycle is not finite on the record support (head %d)', nnz(n1_head));
    NMK = n1_new; AU_YHAT_NMK_GAP = NMK;
    assert(max(abs(AU_YHAT_NMK_GAP(~n1_head & n1_sup) - n1_cK(~n1_head & n1_sup))) < 1e-10, 'build_dbase ROW SP.N1 (P1a): AU_YHAT_NMK_GAP differs from its HP cycle');
    fprintf('build_dbase ROW SP.N1 (P1a): AU_YHAT_NMK_GAP = HP(1600) cycle of log Q_NMK - AU_QN_NMK_L: sd %.4f, launch %+.5f (Tier 0 N1-alone +0.0098 / -0.0148; %d head quarter(s) seeded 0)\n', std(NMK(isfinite(NMK))), NMK(end), nnz(n1_head));
end
""")
# --- the HP helper (a local function beside the others)
rep(BD, "function y = align_on(src_keys, src_vals, tgt_keys)\n", r"""function [tr, cyc] = n1_hp(y, lam)
% ⭐ ROW SP.N1 (R352): the two-sided Hodrick-Prescott filter of data/pac_helpers/hp_filter.m (the project convention; trend = (I + lam*D'D)\y, D the (n-2)-by-n second-difference matrix; the SAME algorithm and construction
% as that helper and as the numpy hp() of tools/sp_n1_t0.py), applied to the FINITE quarters of y, which must be one contiguous run. Self-checked: the normal equations hold to 1e-9 (relative).
tr = nan(size(y)); cyc = nan(size(y)); ok = isfinite(y);
assert(sum(ok) > 20 && all(diff(find(ok)) == 1), 'n1_hp: the series is not one contiguous finite run of at least 21 quarters');
x = y(ok); x = x(:); n = numel(x); I = speye(n); e = ones(n, 1); Dm = spdiags([e -2*e e], 0:2, n-2, n);
t = (I + lam*(Dm'*Dm)) \ x;
assert(max(abs((I + lam*(Dm'*Dm))*t - x)) <= 1e-9*max(1, max(abs(x))), 'n1_hp: the HP normal equations do not hold');
tr(ok) = t; cyc(ok) = x - t;
end

function y = align_on(src_keys, src_vals, tgt_keys)
""")

# ================= exports.mod / exports.m =================
rep(XM, "res_AU_X_RES\nAU_Q_M   // ROW IG3: mining output (identities), foreign read\n",
        "res_AU_X_RES\nres_AU_QM_GAP   // ROW SP.N1 (R352, register 1.-1043): production's eps_q_m -- the mining output gap's residual, data minus law on history (the gap is the measured HP cycle), 0 in projection\nAU_Q_M   // ROW IG3: mining output (identities), foreign read\n")
rep(XM, "  // No residual: production's eps_q_m has no AUSPAC series (disclosed).\n  [name='AU_QM_GAP']\n  AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1) + au_psi_qm*(AU_PCOM_L - AU_PCOM_BAR)\n            + au_psi_qm_wd*AU_YHAT_US(-1)/100;\n",
        "  // No residual: production's eps_q_m has no AUSPAC series (disclosed).\n"
        "  // [superseded 2026-10-27, row SP.N1 (R352, register 1.-1043)] the line above: the mining gap's history is now the measured HP(1600) cycle of log mining VA less capacity (data/build_dbase.m), which the\n"
        "  // residual-free law cannot reproduce (residual sd ~0.019), so production's eps_q_m now has a counterpart: res_AU_QM_GAP, solved by calibrateresiduals on history, zero in projection and not carried by any host.\n"
        "  [name='AU_QM_GAP']\n  AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1) + au_psi_qm*(AU_PCOM_L - AU_PCOM_BAR)\n            + au_psi_qm_wd*AU_YHAT_US(-1)/100 + res_AU_QM_GAP;\n")
rep(XS, "fprintf(fid, 'production''s compiled psi_qm = 0); it is not a deterministic path.\\n');\n",
        "fprintf(fid, 'production''s compiled psi_qm = 0); it is not a deterministic path.\\n');\n"
        "fprintf(fid, '[superseded 2026-10-27, row SP.N1 (R352)] \"AU_QM_GAP carries no residual\": it now carries res_AU_QM_GAP (varexo, exports.mod) -- production''s eps_q_m on the MEASURED mining cycle\\n');\n"
        "fprintf(fid, '(data/build_dbase.m: the HP(1600) cycle of log mining VA less capacity); zero in projection. Switch AUSPAC_N1_GAPS=0 reverts the history.\\n');\n")

# ================= supply.mod =================
rep(SM, "res_AU_DWS\nres_AU_IV_STOCK\n", "res_AU_DWS\nres_AU_NMKS   // ROW SP.N1 (R352, register 1.-1043): keeps AU_NMKS = 0 on history when the non-market gap carries the measured cycle (the res_AU_DWS pattern); 0 in projection\nres_AU_IV_STOCK\n")
rep(SM, "  AU_NMKS = au_rho_nmk*AU_NMKS(-1) + (AU_YHAT_NMK_GAP - au_rho_nmk*AU_YHAT_NMK_GAP(-1) - au_beta_nmk_xed*AU_YHAT_US/100 - au_beta_nmk_c*AU_YHAT_NM_DEM(-1));\n",
        "  // [superseded 2026-10-27, row SP.N1 (R352, register 1.-1043)] \"AU_NMKS is 0 on history ... so it carries no residual\": the non-market gap's history is now the measured cycle, so the bracket (= res_AU_YHAT_NMK_GAP) is non-zero\n"
        "  // on history and AU_NMKS would accumulate it as measured 'efficiency'. res_AU_NMKS = - that bracket (calibrateresiduals) keeps AU_NMKS = 0 on history (the res_AU_DWS pattern, ROW IGDW); in projection it is 0, so a shock to\n"
        "  // res_AU_YHAT_NMK_GAP still feeds efficiency exactly as ROW IG6 built it. The inline form is kept (the MCE scale reason above).\n"
        "  AU_NMKS = au_rho_nmk*AU_NMKS(-1) + (AU_YHAT_NMK_GAP - au_rho_nmk*AU_YHAT_NMK_GAP(-1) - au_beta_nmk_xed*AU_YHAT_US/100 - au_beta_nmk_c*AU_YHAT_NM_DEM(-1)) + res_AU_NMKS;\n")

# ================= fiscal.m : C-D1 restated =================
rep(FS, r"""d8_e = d8_eps(d8_ok);
assert(max(abs(d8_e)) < 1e-12, ...
    ['fiscal D (C-D1): the eps_nmk inversion is NOT exact (max |x| %.3e). AU_EPS_NMK is no ' ...
     'longer production''s eps_nmk -- either AU_YHAT_NMK_GAP (supply.mod:887) gained a driver ' ...
     'or a coefficient is not production''s. [D2] and [D5] must not be trusted until it is.'], ...
    max(abs(d8_e)));
""", r"""d8_e = d8_eps(d8_ok);
% ⭐ ROW SP.N1 (R352, register §1.-1043) C-D1 RESTATED. [superseded 2026-10-27, row SP.N1] "the inversion must return MACHINE ZERO" below: true only while AU_YHAT_NMK_GAP's history was its own law run with an unfired shock. The
% history is now the measured HP(1600) cycle of non-market output less capacity (data/build_dbase.m), so the inversion returns the law's residual -- production's eps_nmk on data, which is exactly res_AU_YHAT_NMK_GAP in the
% joint model (supply.mod). The exactness of that identity, and of res_AU_NMKS = -res_AU_YHAT_NMK_GAP, is asserted on the SOLVED residuals in pilot_gate (P1d); here the inversion is bounded and reported, and its power half below
% (a wrong rho breaks it) is unchanged. AUSPAC_N1_GAPS=0 keeps the exactness assert.
n1f_on = ~strcmp(getenv('AUSPAC_N1_GAPS'), '0');
if ~n1f_on
assert(max(abs(d8_e)) < 1e-12, ...
    ['fiscal D (C-D1): the eps_nmk inversion is NOT exact (max |x| %.3e). AU_EPS_NMK is no ' ...
     'longer production''s eps_nmk -- either AU_YHAT_NMK_GAP (supply.mod:887) gained a driver ' ...
     'or a coefficient is not production''s. [D2] and [D5] must not be trusted until it is.'], ...
    max(abs(d8_e)));
else
assert(all(isfinite(d8_e)) && max(abs(d8_e)) < 0.1 && std(d8_e) > 1e-3 && std(d8_e) < 0.03, ...
    'fiscal D (C-D1, SP.N1): the eps_nmk inversion on the measured non-market cycle is out of its sanity band (sd %.4f, max %.4f; Tier 0 sd 0.0101)', std(d8_e), max(abs(d8_e)));
fprintf('fiscal D (C-D1, SP.N1): the eps_nmk inversion = the law residual of the measured non-market cycle: mean %+.5f sd %.5f max|.| %.4f over %d q (exactness is asserted on the solved residuals in pilot_gate P1d)\n', mean(d8_e), std(d8_e), max(abs(d8_e)), numel(d8_e));
end
""")
rep(FS, "fprintf(fid, '  CONTROL C-D1 (eps_nmk inversion EXACT: max |x| %.3e < 1e-12)          : PASS\\n', max(abs(d8_eps(d8_ok))));\n",
        "if n1f_on, fprintf(fid, '  CONTROL C-D1 (ROW SP.N1, restated: the eps_nmk inversion is the law residual of the MEASURED non-market cycle; sd %.5f max %.4f; exactness asserted in pilot_gate P1d)   : PASS\\n', std(d8_eps(d8_ok)), max(abs(d8_eps(d8_ok))));\n"
        "else,      fprintf(fid, '  CONTROL C-D1 (eps_nmk inversion EXACT: max |x| %.3e < 1e-12)          : PASS\\n', max(abs(d8_eps(d8_ok)))); end\n")

# ================= pilot_gate.m : P1(d) =================
rep(PG, "[residuals, info] = calibrateresiduals(dbase(firstinv+2:lastobs), info, M_);\n", r"""[residuals, info] = calibrateresiduals(dbase(firstinv+2:lastobs), info, M_);
% ⭐ CONTROL SP.N1-P1(d) (R352, register §1.-1043; PREREG_SP_NK.md): the NEW residuals are the SOLVED data-minus-law, and the shock-state identities hold on history. Checked on the residuals calibrateresiduals returned:
% res_AU_DWS = -res_AU_YHAT_DW_GAP and res_AU_NMKS = -res_AU_YHAT_NMK_GAP (the efficiency/shock components stay 0 on history, so AU_DWS, AU_NMKS and AU_C_RDEV are 0 and the GDP history is exact), AU_EPS_NMK =
% res_AU_YHAT_NMK_GAP (fiscal C-D1), and the mining gap's law reproduces AU_QM_GAP with res_AU_QM_GAP. Tolerance 1e-9 (the solver's, as WALL 7's old assert); AUSPAC_N1_GAPS=0 skips it (the record has no history residual).
if ~strcmp(getenv('AUSPAC_N1_GAPS'), '0')
    n1g_q = strings(dbase.nobs, 1); for n1g_i = 1:dbase.nobs, n1g_q(n1g_i) = string(strtrim(char(dbase.dates(n1g_i)))); end
    n1g_n = residuals.res_AU_QM_GAP.nobs; n1g_r = residuals.res_AU_QM_GAP.dates; n1g_rq = strings(n1g_n, 1);
    for n1g_i = 1:n1g_n, n1g_rq(n1g_i) = string(strtrim(char(n1g_r(n1g_i)))); end
    [n1g_f, n1g_ix] = ismember(n1g_rq, n1g_q);
    assert(all(n1g_f) && all(n1g_ix > 1), 'pilot_gate SP.N1 (P1d): a residual date is outside the database or has no lagged value');
    n1g_v = @(nm) residuals.(nm).data;
    for n1g_nm = {'res_AU_DWS', 'res_AU_NMKS', 'res_AU_YHAT_DW_GAP', 'res_AU_YHAT_NMK_GAP', 'res_AU_YHAT_AG_GAP'}
        assert(residuals.(n1g_nm{1}).nobs == n1g_n, 'pilot_gate SP.N1 (P1d): %s is not on the same dates as res_AU_QM_GAP', n1g_nm{1});
    end
    n1g_dws = n1g_v('res_AU_DWS') + n1g_v('res_AU_YHAT_DW_GAP'); n1g_nmks = n1g_v('res_AU_NMKS') + n1g_v('res_AU_YHAT_NMK_GAP');
    n1g_eps = dbase.AU_EPS_NMK.data(n1g_ix) - n1g_v('res_AU_YHAT_NMK_GAP');
    n1g_qm  = dbase.AU_QM_GAP.data(n1g_ix) - (pval('au_rho_qm')*dbase.AU_QM_GAP.data(n1g_ix - 1) + pval('au_psi_qm')*(dbase.AU_PCOM_L.data(n1g_ix) - dbase.AU_PCOM_BAR.data(n1g_ix)) ...
              + pval('au_psi_qm_wd')*dbase.AU_YHAT_US.data(n1g_ix - 1)/100) - n1g_v('res_AU_QM_GAP');
    n1g_z = [max(abs(dbase.AU_DWS.data(n1g_ix)), [], 'omitnan'), max(abs(dbase.AU_NMKS.data(n1g_ix)), [], 'omitnan')];
    if ismember('AU_C_RDEV', dbase.name), n1g_z(3) = max(abs(dbase.AU_C_RDEV.data(n1g_ix)), [], 'omitnan'); end
    n1g_w = [max(abs(n1g_dws), [], 'omitnan'), max(abs(n1g_nmks), [], 'omitnan'), max(abs(n1g_eps), [], 'omitnan'), max(abs(n1g_qm), [], 'omitnan')];
    n1g_s = [std(n1g_v('res_AU_QM_GAP'), 'omitnan'), std(n1g_v('res_AU_YHAT_NMK_GAP'), 'omitnan'), std(n1g_v('res_AU_YHAT_DW_GAP'), 'omitnan'), std(n1g_v('res_AU_YHAT_AG_GAP'), 'omitnan')];
    n1g_ok = all(n1g_w < 1e-9) && all(n1g_z < 1e-12);
    frep('SP.N1 P1(d): max|res_AU_DWS + res_AU_YHAT_DW_GAP| %.2e  max|res_AU_NMKS + res_AU_YHAT_NMK_GAP| %.2e  max|AU_EPS_NMK - res_AU_YHAT_NMK_GAP| %.2e  max|AU_QM_GAP law with res_AU_QM_GAP| %.2e (wall 1e-9); max|AU_DWS| %.1e max|AU_NMKS| %.1e (wall 1e-12) : %s\n', ...
         n1g_w, n1g_z(1), n1g_z(2), string(n1g_ok));
    frep('SP.N1 residual sds (REPORTED; Tier 0 0.0193 / 0.0101 / 0.0020 / 0.0557): res_AU_QM_GAP %.4f  res_AU_YHAT_NMK_GAP %.4f  res_AU_YHAT_DW_GAP %.4f  res_AU_YHAT_AG_GAP %.4f\n', n1g_s);
    if ~n1g_ok, allpass = false; end
end
""")
# allpass must exist before: it is set at line 58 (before the inversion) -- asserted by the anchor order in the file
# ================= build_sector_layer.m : P1(b)/(c) =================
rep(SL, "% ⭐⭐ CONTROL C3 (ROW NL5-D1, the layer lockstep): the PRE-FISCAL pass (run_pilot.m step 6y) and the\n", r"""% ⭐ CONTROL SP.N1-P1(b)/(c) (R352, register §1.-1043; PREREG_SP_NK.md): the sector gaps now carry the measured cycle, the add-factors the trend, and the ADDING-UP is untouched. (b) |YER - TLS - SD - sum_k Q_k|/YER <= 1e-12 on
% every quarter and AU_Q_WEDGE = TLS + SD (AU_Q_k are the ABS panel/1000, AU_SD the ABS wedge less the tax identity: ABS data, so they equal the record -- offline tools/sp_nk_mirror.py compares them to the BEFORE dbase to 0.0);
% kappa_qh equals the literal 1 build_dbase.m used for the dwelling capacity (the cycle was cut against that capacity); AU_DWS / AU_NMKS / AU_C_RDEV are 0 on history. (c) the add-factors are TREND-LIKE: the sd of the quarterly
% change of AU_QADJ_k is below that of the gap it was split from (M, NM, DW, AG; NMK keeps its demand-built object -- the scope's risk 6); the T1 values (N1 alone: sd(dQADJ) M 0.0020 NM 0.0010 DW 0.0013 AG 0.0050) are PRINTED
% beside, not asserted +-10 %: in the batch with SP.KS the capacities differ, so they are not the right reference. AUSPAC_N1_GAPS=0 skips.
if ~strcmp(getenv('AUSPAC_N1_GAPS'), '0')
    n1l_ok = isfinite(ygdp) & isfinite(tls) & isfinite(sd) & isfinite(tot);
    n1l_add = max(abs(ygdp(n1l_ok) - tls(n1l_ok) - sd(n1l_ok) - tot(n1l_ok)) ./ ygdp(n1l_ok)); n1l_wd = max(abs(wedge(n1l_ok) - tls(n1l_ok) - sd(n1l_ok)) ./ ygdp(n1l_ok));
    assert(sum(n1l_ok) >= auspac_min_obs(100) && n1l_add <= 1e-12 && n1l_wd <= 1e-12, 'build_sector_layer SP.N1 (P1b): the adding-up breaks (|YER-TLS-SD-sumQ|/YER %.3e, |WEDGE-TLS-SD|/YER %.3e)', n1l_add, n1l_wd);
    assert(kqh == 1, 'build_sector_layer SP.N1 (P1): kappa_qh = %g, but build_dbase.m cut the dwelling cycle against the literal 1', kqh);
    n1l_z = [max(abs(dbase.AU_NMKS.data), [], 'omitnan'), max(abs(dbase.AU_DWS.data), [], 'omitnan')];
    assert(all(n1l_z < 1e-12), 'build_sector_layer SP.N1 (P1d): AU_NMKS / AU_DWS are not 0 on history (%.2e / %.2e)', n1l_z);
    n1l_ds = @(x) std(diff(x(isfinite(x))));
    n1l_g = {'M', dbase.AU_QADJ_M.data, g('AU_QM_GAP'); 'NM', dbase.AU_QADJ_NM.data, g('AU_YHAT_NM_DEM')/wnm; 'DW', dbase.AU_QADJ_DW.data, g('AU_YHAT_DW_GAP'); 'AG', dbase.AU_QADJ_AG.data, g('AU_YHAT_AG_GAP')};
    n1l_r = zeros(1, 4);
    for n1l_k = 1:4
        n1l_r(n1l_k) = n1l_ds(n1l_g{n1l_k, 2});
        % M, NM and AG have an order of magnitude of margin (Tier 0); DW's margin is thin (0.0013 against ~0.0018) and moves with SP.KS's KH, so it is PRINTED, not asserted
        if n1l_k ~= 3, assert(n1l_r(n1l_k) < n1l_ds(n1l_g{n1l_k, 3}), 'build_sector_layer SP.N1 (P1c): sd(d AU_QADJ_%s) %.5f is not below the gap''s own sd(d gap) %.5f -- the add-factor still carries the cycle', n1l_g{n1l_k, 1}, n1l_r(n1l_k), n1l_ds(n1l_g{n1l_k, 3})); end
    end
    fprintf('build_sector_layer SP.N1 (P1b/c): adding-up %.1e, wedge identity %.1e; sd(d AU_QADJ) M %.4f NM %.4f DW %.4f AG %.4f vs the gaps'' own %.4f %.4f %.4f %.4f (Tier 0 N1-alone 0.0020/0.0010/0.0013/0.0050; record 0.0215/0.0140/0.0024/0.0613)\n', ...
        n1l_add, n1l_wd, n1l_r, n1l_ds(n1l_g{1, 3}), n1l_ds(n1l_g{2, 3}), n1l_ds(n1l_g{3, 3}), n1l_ds(n1l_g{4, 3}));
end

% ⭐⭐ CONTROL C3 (ROW NL5-D1, the layer lockstep): the PRE-FISCAL pass (run_pilot.m step 6y) and the
""")
if DRY: print('apply_SP_N1: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_N1: edited', root / rel)
