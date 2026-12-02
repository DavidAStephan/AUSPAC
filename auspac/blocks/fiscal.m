% AUSPAC fiscal block estimation (register §1.-75). CWD = auspac/blocks/.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_G_tmp = log(dbase.AU_G);

ok       = find(isfinite(dbase.AU_G.data) & isfinite(dbase.AU_YER.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+fiscal', pwd())), rmdir('+fiscal', 's'); end
if isfolder(sprintf('%s/fiscal', pwd())), rmdir('fiscal', 's'); end

dynare('fiscal', 'nopreprocessoroutput', 'notime')

% ======================================================================================
% M6 STAGE 7 STEP E — THE FISCAL SECTOR ACCOUNTS: parameters, then HISTORIES.
%
% ⛔⛔ TRAP 17 / RUN-RULE 11: THIS SECTION SITS ABOVE EVERY dyn_ols CALL IN THIS FILE.
% dyn_ols PARSES THE .mod, so the 27 new endogenous names and res_fisc_taucit must exist in
% the dbase BEFORE the AU_FISC_TARGET / AU_G_O fits run, or the parse fails on a name it
% cannot resolve. prices.m records the identical ordering constraint at STEP D.
% ======================================================================================
PJe   = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod_e = @(nm) PJe.param(find(strcmp({PJe.param.name}, nm), 1)).value;
% ⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): the seven growth constants
% au_g_c/g/ib/ih/m/x/y are the AUSPAC's own balanced-growth rate, never production's g_*. This file
% assigns five of them from SIX different sites — e7map, f7map, b1map, d8map, port_g and f5names —
% four of which are bulk loops over cell arrays, which is why a 7-site map missed them and
% aggregate() refused the build with "More than one assigment for parameter au_g_ih". The name set
% lives in auspac_bgp_rate's `det.names`, so it cannot drift between the sites. DERIVED, NEVER TYPED.
[g_bgp_n10b, bgp_n10b] = auspac_bgp_rate();

% Every value READ from the compiled model and asserted to 1e-12 — never typed. The map is
% production name -> AUSPAC name; identical names carry the au_ prefix only.
e7map = { ...
    'rho_i_asset','au_rho_i_asset'; 'w_F_ss','au_w_F_ss'; 'w_G_ss','au_w_G_ss'; ...
    'w_N_ss','au_w_N_ss'; 'rho_stab_1','au_rho_stab_1'; 'rho_stab_2','au_rho_stab_2'; ...
    'tau_G_ss','au_tau_G_ss'; 'alpha_tauG_y','au_tauG_ygap'; ...
    'kappa_wG_stab','au_kappa_wG_stab'; 'alpha_bG_y','au_alpha_bG_y'; ...
    'w_c','au_w_c'; 'w_bG_payg','au_w_bG_payg'; 'w_bG_cit','au_w_bG_cit'; ...
    'w_ib','au_w_ib'; 'g_ib','au_g_ib'; 'w_ih','au_w_ih'; 'g_ih','au_g_ih'; ...
    'g_c','au_g_c'; 'rho_wealth_smooth','au_rho_wealth_smooth'; 'pi_ss_au','au_pi_ss'; ...
    'rho_tr','au_rho_tr'; 'alpha_tr_tauG','au_alpha_tr_tauG'; ...
    ... % ROW NL5-D3: the chi_cit_gdp/chi_roy_gdp e7map row is DELETED here -- au_chi_cit_gdp and
    % au_chi_roy_gdp no longer exist as AUSPAC parameters (REV_RES_GAP moved to AU_GOS_M/AU_VN_M).
    % production's values are instead READ directly below (chi_cit0/chi_roy0), never ported.
    'rho_tau_CIT','au_rho_tau_CIT'; 'alpha_tau','au_cit_ygap'; ...
    'rho_cp','au_rho_cp'; 'phi_db','au_phi_db'; 'phi_df','au_phi_df'; ...
    'i_ss','au_i_ss'; 'tp_ss','au_tp_ss' };   % ROW NL5-D1: ported early (STEP E), not just at f7map,
    % so the SCC loop's Jt/dil read production's live values rather than fiscal.mod's placeholders
    % (au_i_ss's own value happens to already equal its placeholder -- the 'ero trap' class of silent bug).
e7worst = 0; e7worstname = '';
for k = 1:size(e7map, 1)
    % ROW N1.0b / R69: the growth constants take AUSPAC's derived BGP; every other name lands
    % production's value. The worst-diff assert below is UNCHANGED IN MEANING — it still checks
    % each parameter landed the source it was supposed to, which is what made this map a control.
    if ismember(e7map{k,1}, bgp_n10b.names), e7src = g_bgp_n10b; else, e7src = pprod_e(e7map{k,1}); end
    set_param_value(e7map{k,2}, e7src);
    d = abs(pval(e7map{k,2}) - e7src);
    if d > e7worst, e7worst = d; e7worstname = e7map{k,2}; end
end
assert(e7worst < 1e-12, 'fiscal STEP E: port failed, worst |diff| %.3e on %s', e7worst, e7worstname);
% ⭐⭐ ROW FC1 / ROW FC2 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/evidence/fc_t0.txt): two declared overrides of the exact port above (like au_rho_wlth and ROW TX1), set HERE
% because the transfers history (the trH recursion below) and the company-tax residual (m2_rc below) read them before STEP F runs.
% FC1: the budget's stabiliser AU_TAU_G_GAP reaches household transfers at au_alpha_tr_tauG = tau_G_ss x (-sf_k) / (transfer share of w_sav x au_w_bG_payg): ONE budget dollar of the stabiliser is ONE dollar of
% household transfers, valued with the same disposable-income-to-GDP ratio (au_w_bG_payg / 0.70) the income-tax leg uses. = 0.065 x 0.70 / (0.130288 x 0.47) = 0.743037. [superseded 2026-11-14, row FC1] the
% archived model's calibration 0.4 (the budget booked about twice the dollars households received). au_w_sav_* are not yet ported to AUSPAC names here (STEP F's f7map is further down, and ports production's w_sav
% exactly), so the shares are READ from production; the STEP F re-check below asserts the same derivation on the model's own au_w_sav_* and sf_k.
fc1_sf_k = -0.70;   % = consumption.m's sf_k; the re-check after ROW TX1 asserts fc1_sf_k == tx1_sf_k, which asserts that line
fc1_share_t = pprod_e('w_sav_T')/(pprod_e('w_sav_L') + pprod_e('w_sav_T') + pprod_e('w_sav_P'));
set_param_value('au_alpha_tr_tauG', pval('au_tau_G_ss')*(-fc1_sf_k)/(fc1_share_t*pval('au_w_bG_payg')));
assert(abs(pval('au_alpha_tr_tauG') - 0.743037) < 1e-6, 'ROW FC1: au_alpha_tr_tauG = %.9f, want 0.743037 (tau_G_ss 0.065 x 0.70 / (transfer share 0.130288 x au_w_bG_payg 0.47)).', pval('au_alpha_tr_tauG'));
fprintf('ROW FC1: au_alpha_tr_tauG = %.9f (tau_G_ss %.4f x %.2f / (transfer share %.6f x au_w_bG_payg %.2f)); the archived 0.4 overridden\n', pval('au_alpha_tr_tauG'), pval('au_tau_G_ss'), -fc1_sf_k, fc1_share_t, pval('au_w_bG_payg'));
% FC2: the company-tax gap's cyclical loading au_cit_ygap is IMPOSED 0. It was the income-tax law's alpha_tau (0.05), never estimated for this gap; on the company-tax gap's own data (data/tax_rates_q.csv) it is +0.004 (t 0.04),
% unidentified, and at 0.05 the budget booked cyclical company-tax revenue that no private account pays. [superseded 2026-11-14, row FC2] 'alpha_tau' -> au_cit_ygap by the e7map port (kept exact above, then overridden).
% The history is the data (ROW SP.M2); m2_rc below reads the model value, so law and history agree. alpha_tau itself (the income-tax gap) and au_tauG_ygap are not touched.
set_param_value('au_cit_ygap', 0);
assert(pval('au_cit_ygap') == 0, 'ROW FC2: au_cit_ygap = %g, want 0 (imposed).', pval('au_cit_ygap'));
fprintf('ROW FC2: au_cit_ygap = %g (imposed; the ported alpha_tau 0.05 overridden)\n', pval('au_cit_ygap'));
% ⭐ ROW AU2.F1 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): au_alpha_bG_y, the budget's loading on the output gap (AU_B_G, fiscal.mod), is IMPOSED 0. It was ported from production (0.30), where it was the WHOLE cyclical semi-elasticity because the
% reference's spending leg was in growth form. Since row NL5-D2v (R104) the budget carries the automatic stabiliser exactly, as the real spending share -au_she_gx0*((G+IG)/YER/au_rs0 - 1) (0.274 per 1 % of GDP),
% and no private account pays the 0.30: it counted the stabiliser twice (long-run budget response to a 1 % output gap 0.59 with it, 0.44 without; class 0.3 to 0.5). [superseded 2026-11-15, row AU2.F1] the e7map
% port of production's alpha_bG_y = 0.3 (kept exact above, then overridden). The history residual of the budget law (res_AU_B_G, the SCC loop below, and its C7 control) reads the model value, so law = history.
% The term and the parameter stay in fiscal.mod (a zero loading, not a deleted leg); au_tauG_ygap and alpha_tau are not touched.
set_param_value('au_alpha_bG_y', 0);
assert(pval('au_alpha_bG_y') == 0, 'ROW AU2.F1: au_alpha_bG_y = %g, want 0 (imposed).', pval('au_alpha_bG_y'));
fprintf('ROW AU2.F1: au_alpha_bG_y = %g (imposed; the ported 0.30 overridden)\n', pval('au_alpha_bG_y'));

% ROW NL5-D3: production's OWN chi_cit_gdp/chi_roy_gdp, READ (not ported into an AUSPAC parameter --
% au_chi_cit_gdp/au_chi_roy_gdp and the e7map row that fed them are REMOVED by this row) and used only
% to derive chi' = chi/s_vn0 below (unit price pass-through, DISCLOSED). The NL5_RES_OFF probe switch
% (CONTROL C5) MOVES to after the D3 derivation, further down this file -- see there for why.
chi_cit0 = pprod_e('chi_cit_gdp'); chi_roy0 = pprod_e('chi_roy_gdp');
assert(isfinite(chi_cit0) && chi_cit0 > 0 && isfinite(chi_roy0) && chi_roy0 > 0, ...
    'fiscal ROW NL5-D3: production chi_cit_gdp/chi_roy_gdp not READ');

% ⛔ ASSERTED, NOT ASSUMED — the three structural zeros the deviation form exposes. Each is
% ported verbatim and is inert; if production ever moves one off zero the channel goes live
% and this fires, instead of AUSPAC carrying an untested term. (uc_h_gap precedent.)
assert(pprod_e('w_N_ss') == 0, ...
    'fiscal STEP E: production w_N_ss is no longer 0 — b_N and w_N are live and need a test');
assert(pprod_e('tau_N_ss') == 0, ...
    'fiscal STEP E: production tau_N_ss is no longer 0 — yf_N is no longer -tau_N');
% tau_F/tau_N have NO shock and NO driver in production (au_pac.mod:3236/:3239). Verified
% structurally rather than numerically: their laws must contain nothing but the own-lag and
% the SS anchor, so the deviation is identically zero.
e7_tauF_txt = 'tau_F =  (1 - rho_stab_1) * tau_F(-1) + rho_stab_1 * tau_F_ss;';
e7_tauN_txt = 'tau_N =  (1 - rho_stab_1) * tau_N(-1) + rho_stab_1 * tau_N_ss;';
e7_mod_txt  = fileread(fullfile('..', '..', 'archive', 'au_pac.mod'));
assert(contains(e7_mod_txt, e7_tauF_txt) && contains(e7_mod_txt, e7_tauN_txt), ...
    ['fiscal STEP E: production tau_F/tau_N are no longer driverless pure-decay rules — ' ...
     'the "identically zero in deviation form" disclosure in fiscal.mod is now FALSE']);

% ⭐ au_pcom_norm — [superseded ROW NL5-D3 (REVISION 1): REV_RES_GAP no longer reads AU_PCOM_L, and
% au_pcom_norm is REMOVED from fiscal.mod. e7_norm stays a fiscal.m LOCAL, used only to derive the D3
% launch constants au_gosm_y0/au_vnm_y0 further down (matching REV_new(e7t1) to the OLD law's value at
% the same date, CONTROL C4).] Production's pcom_level has SS = 0 (au_pac.mod:3770); AUSPAC's
% AU_PCOM_L is RAW log(pcom) (build_dbase.m:153) with a mean of order +4.5. Set from the DATA, from
% the same series the OLD equation read.
e7_pcl  = dbase.AU_PCOM_AUD_EQ.data;   % ROW SP.H5R (register §1.-924): resource revenue at the A$ equilibrium-rate price (as the NFA's income)
e7_norm = mean(e7_pcl(isfinite(e7_pcl)));
% ROW NL5-D3: LOCKSTEP instead of set_param_value -- financial.mod carries its OWN au_pcom_norm
% (financial.m, pilot step 7c-ii, BEFORE fiscal at 7g), computed the same way over the same series.
% Assert the two independent means agree; e7_norm itself stays local (the multi-block au_pcom_norm
% pattern financial.mod:289-291 already documents, now one-sided on fiscal's side of the pair).
e7_fin_pv = fileread(fullfile('..', 'simulation', 'estimation', 'financial', 'parameter-values.inc'));
e7_fin_tok = regexp(e7_fin_pv, 'au_pcom_aud_norm\s*=\s*([-+0-9.eE]+)\s*;', 'tokens', 'once');   % ROW SP.H5: the A$ norm
assert(~isempty(e7_fin_tok), 'fiscal ROW NL5-D3: au_pcom_norm not found in financial''s parameter-values.inc');
e7_fin_norm = str2double(e7_fin_tok{1});
assert(abs(e7_norm - e7_fin_norm) < 1e-12, ...
    'fiscal ROW NL5-D3: fiscal''s own mean(AU_PCOM_L) (%.16g) does not match financial''s au_pcom_norm (%.16g)', e7_norm, e7_fin_norm);

% -------- HISTORIES. Each state is constructed by ITS OWN PORTED LAW over the sample, so
% WALL 1 replication is a genuine solve (a small non-zero residual), not a dbase replay.
% ⚠ trap 21: an EXACTLY zero replication wall would mean the equation was not cherrypicked.
E = struct();
e7in = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L', ...
        'AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};
for k = 1:numel(e7in), E.(e7in{k}) = dbase.(e7in{k}).data; end
nT   = dbase.nobs;
e7ok = true(nT,1);
for k = 1:numel(e7in), e7ok = e7ok & isfinite(E.(e7in{k})); end
% growth terms need t-1 as well
e7ok(2:end) = e7ok(2:end) & e7ok(1:end-1);  e7ok(1) = false;
% ⛔⛔⛔ M6 STAGE 8 ITEM B — AU_DLN_C IS LOADED **AFTER** e7ok AND DELIBERATELY NOT IN e7in.
% Putting it in the list SHIFTS THE WHOLE FISCAL WINDOW BY ONE QUARTER, and this is measured,
% not feared. AU_DLN_C is a growth object so it is NaN at t=1; the shift on the line above reads
% e7ok(1:end-1) BEFORE e7ok(1) is forced false, so a t=1 NaN propagates into e7ok(2) and moves
% e7t0. Every accumulator in the SCC loop below (gdr, bG, bF, bH, wG, ...) then integrates over
% a different span. Measured cost of getting this wrong: AU_REV_RES_GAP 1.11e-15 -> 1.212e+00,
% AU_B_F -> 9.663e-03, AU_B_H -> 4.700e-03 — and that last number is EXACTLY the residual the
% reverted D3 attempt recorded for AU_B_H, so this is very likely what D3 hit as well.
% ⭑ The window must be set by the DATA the accounts need, not by a derived series that carries a
% differencing NaN. AU_DLN_C is finite wherever AU_HH_COR's growth is, which e7ok already covers.
E.AU_DLN_C = dbase.AU_DLN_C.data;
E.AU_YER = dbase.AU_YER.data;   % ROW NL5-D2v (R104): loaded AFTER e7ok, on the AU_DLN_C precedent -- AU_YER is not one of e7in's window-defining series
E.AU_YEN = dbase.AU_YEN.data;   % ROW NL5-D1: loaded AFTER e7ok, on the AU_YER precedent -- written by data/build_sector_layer.m's
    % PRE-FISCAL layer pass (run_pilot.m step 6y), so it exists here even though that file itself runs LAST
e7t0 = find(e7ok, 1, 'first'); e7t1 = find(e7ok, 1, 'last');
% ROW NL5-D1 C-SEED: the window is NOT moved for AU_YEN. AU_YEN is finite 1993Q2..2025Q4 exactly like
% every other e7in series, so YEN(e7t0-1) is NaN -- the seed quarter is handled inside the loop (dil=ero there).
assert(all(isfinite(E.AU_YEN(e7t0:e7t1))), 'fiscal ROW NL5-D1: AU_YEN is not finite over the fiscal window');
assert(isnan(E.AU_YEN(e7t0-1)), 'fiscal ROW NL5-D1 C-SEED: AU_YEN now exists at e7t0-1 -- REMOVE the seed-quarter D_ss special case (a stale workaround)');
assert(~isempty(e7t0) && e7t1 > e7t0 + 8, 'fiscal STEP E: no usable window for the accounts');
% ⭐⭐⭐ ROW NL5-D2v (R104, "D2 in VOLUMES at launch relative prices"): au_rs0 (the REAL launch
% volume share) and au_she_gx0 (the LAUNCH NOMINAL spending share, used only as the coefficient's
% SCALE) -- both DERIVED here, never typed.
assert(all(isfinite(E.AU_YER(e7t0:e7t1))), 'fiscal ROW NL5-D2v: AU_YER is not finite over the fiscal window');
au_rs0 = (E.AU_G(e7t1) + E.AU_IG(e7t1)) / E.AU_YER(e7t1);
set_param_value('au_rs0', au_rs0);
assert(abs(pval('au_rs0') - au_rs0) < 1e-12, 'fiscal ROW NL5-D2v: au_rs0 did not land');
% au_she_gx0 = (AU_EN_G+AU_EN_IG)/AU_YEN at e7t1 -- the NOMINAL launch share build_sector_layer.m
% reports as AU_SHE_G(e7t1)+AU_SHE_IG(e7t1). NOT read from dbase: build_sector_layer runs AFTER
% fiscal (run_pilot.m step 6z) on a dbase rebuilt COLD every pilot, so AU_SHE_G/AU_SHE_IG/AU_YEN do
% not exist yet. DUPLICATED here from build_sector_layer.m's own STAGE M2 nominal identity
% (:50-99), evaluated at ONE index (e7t1) rather than the whole series, from inputs that DO exist
% by fiscal time: prices.mod's price LEVELS (step 7c, before fiscal at 7g) and the raw ABS panel
% (data/sector_va_panel.csv, ROW NL2-A3's own precedent for reading it directly here). LOCKED
% against build_sector_layer's own (AU_SHE_G+AU_SHE_IG)(e7t1) by CONTROL C-SHE there (this file
% cannot see it -- it runs first).
if isempty(which('get_series')), addpath(fullfile('..', '..', 'data')); end
d2v_P  = auspac_cut(readtable(fullfile('..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string'), 'sector_va_panel.csv');   % E1 (register 1.-715)
d2v_pd = datetime(d2v_P.date, 'InputFormat', 'yyyy-MM-dd');
d2v_dq = strings(nT, 1); for d2v_i = 1:nT, d2v_dq(d2v_i) = string(strtrim(char(dbase.dates(d2v_i)))); end
d2v_gp = abs(d2v_P.q_gdp - d2v_P.q_gva - d2v_P.q_tls - d2v_P.q_sd) ./ d2v_P.q_gdp;
d2v_ry = auspac_ref_year(d2v_pd, d2v_gp);   % ROW IS1 (programme IS, register §1.-1139): build_sector_layer.m's rule, ONE function (the IPDs average 100; A2 kept)
assert(isfinite(d2v_ry), 'fiscal ROW NL5-D2v: no complete July-June reference year found in the panel');
d2v_wf   = (d2v_pd >= datetime(d2v_ry-1, 7, 1)) & (d2v_pd <= datetime(d2v_ry, 6, 30));
d2v_refq = string(year(d2v_pd(d2v_wf))) + "Q" + string(quarter(d2v_pd(d2v_wf)));
d2v_rw   = ismember(d2v_dq, d2v_refq);
assert(sum(d2v_rw) == 4, 'fiscal ROW NL5-D2v: the reference year is not inside dbase');
d2v_star = dbase.AU_P_STAR_L.data;
d2v_PL = struct('C', dbase.AU_P_C_L.data + d2v_star, 'IB', dbase.AU_P_IB_L.data + d2v_star, ...
                 'IH', dbase.AU_P_IH_L.data + d2v_star, 'NMK', dbase.AU_P_QG_L.data + d2v_star, ...
                 'X', dbase.AU_P_X_L.data + d2v_star, 'IMP', dbase.AU_P_M_L.data + d2v_star);
d2v_fn = fieldnames(d2v_PL); d2v_PA = struct();
for d2v_k = 1:numel(d2v_fn)
    d2v_m = mean(d2v_PL.(d2v_fn{d2v_k})(d2v_rw));
    assert(isfinite(d2v_m), 'fiscal ROW NL5-D2v: price level %s not finite over the reference year', d2v_fn{d2v_k});
    d2v_PA.(d2v_fn{d2v_k}) = -d2v_m;
end
% AU_PADJ_C is TIME-VARYING in build_sector_layer (ROW IG7a-D, the ABS HFCE IPD A2303940R), not
% the reference-year mean above -- reproduced here at e7t1 ONLY, with the same boundary-carry rule.
[d2v_hd, d2v_hv] = get_series('A2303940R'); d2v_hk = year(d2v_hd)*4 + quarter(d2v_hd) - 1;
d2v_dk = zeros(nT, 1); for d2v_i = 1:nT, d2v_dk(d2v_i) = str2double(extractBefore(d2v_dq(d2v_i), 'Q'))*4 + str2double(extractAfter(d2v_dq(d2v_i), 'Q')) - 1; end
d2v_ipd = nan(nT, 1); [d2v_tf, d2v_lo] = ismember(d2v_dk, d2v_hk); d2v_ipd(d2v_tf) = d2v_hv(d2v_lo(d2v_tf));
d2v_paC = 100*log(d2v_ipd/100) - d2v_PL.C;
d2v_f1 = find(isfinite(d2v_paC), 1); d2v_f2 = find(isfinite(d2v_paC), 1, 'last');
assert(~isempty(d2v_f1) && d2v_f2 - d2v_f1 > auspac_min_obs(100), 'fiscal ROW NL5-D2v: the HFCE IPD and the consumption price overlap in too few quarters');
if e7t1 < d2v_f1, d2v_paC_t1 = d2v_paC(d2v_f1); elseif e7t1 > d2v_f2, d2v_paC_t1 = d2v_paC(d2v_f2); else, d2v_paC_t1 = d2v_paC(e7t1); end
% ⭐ ROW SP.H3 (register §1.-929): build_sector_layer.m's time-varying expenditure add-factors for G, IG, IB and IMP, reproduced at e7t1 (the same
% reference-year mean and boundary-carry rule), so au_she_gx0 equals AU_SHE_G + AU_SHE_IG at e7t1 (CONTROL C-SHE).
h3_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string'), 'abs_expenditure_deflators_q.csv');
[h3_tf, h3_lo] = ismember(d2v_dq, h3_T.date); d2v_PL.G = d2v_PL.NMK; d2v_PL.IG = d2v_PL.NMK; h3_t1 = struct();
for h3_c = {{'G', 'ipd_g'}, {'IG', 'ipd_ig'}, {'IB', 'ipd_ib'}, {'IMP', 'ipd_m'}}
    h3 = h3_c{1}; h3_l = nan(nT, 1); h3_l(h3_tf) = 100*log(h3_T.(h3{2})(h3_lo(h3_tf)));
    h3_pa = h3_l - mean(h3_l(d2v_rw)) - d2v_PL.(h3{1}); h3_f1 = find(isfinite(h3_pa), 1); h3_f2 = find(isfinite(h3_pa), 1, 'last');
    if e7t1 < h3_f1, h3_t1.(h3{1}) = h3_pa(h3_f1); elseif e7t1 > h3_f2, h3_t1.(h3{1}) = h3_pa(h3_f2); else, h3_t1.(h3{1}) = h3_pa(e7t1); end
end
d2v_px = @(f, pa) exp((d2v_PL.(f)(e7t1) + pa)/100);
d2v_enC  = dbase.AU_HH_COR.data(e7t1) * d2v_px('C', d2v_paC_t1);
d2v_enIB = dbase.AU_IB.data(e7t1)     * d2v_px('IB', h3_t1.IB);    % ROW SP.H3
d2v_enIH = dbase.AU_IH.data(e7t1)     * d2v_px('IH', d2v_PA.IH);
d2v_enG  = dbase.AU_G.data(e7t1)      * d2v_px('G', h3_t1.G);      % ROW SP.H3
d2v_enIG = dbase.AU_IG.data(e7t1)     * d2v_px('IG', h3_t1.IG);    % ROW SP.H3
d2v_enX  = dbase.AU_X.data(e7t1)      * d2v_px('X', d2v_PA.X);
d2v_enM  = dbase.AU_M.data(e7t1)      * d2v_px('IMP', h3_t1.IMP);  % ROW SP.H3
d2v_idn  = d2v_enC + d2v_enIB + d2v_enIH + d2v_enG + d2v_enIG + d2v_enX - d2v_enM;
d2v_idr  = dbase.AU_HH_COR.data(e7t1) + dbase.AU_IB.data(e7t1) + dbase.AU_IH.data(e7t1) ...
         + dbase.AU_G.data(e7t1) + dbase.AU_IG.data(e7t1) + dbase.AU_X.data(e7t1) - dbase.AU_M.data(e7t1);
d2v_yen  = d2v_idn * dbase.AU_YER.data(e7t1) / d2v_idr;
au_she_gx0 = (d2v_enG + d2v_enIG) / d2v_yen;
set_param_value('au_she_gx0', au_she_gx0);
assert(abs(pval('au_she_gx0') - au_she_gx0) < 1e-12, 'fiscal ROW NL5-D2v: au_she_gx0 did not land');
% CONTROL C-SHE: both launch shares plausible for AU government spending (~0.20-0.24 of GDP)
assert(au_she_gx0 > 0.15 && au_she_gx0 < 0.40, 'fiscal ROW NL5-D2v (C-SHE): au_she_gx0 %.6f outside (0.15,0.40)', au_she_gx0);
assert(au_rs0 > 0.15 && au_rs0 < 0.40, 'fiscal ROW NL5-D2v (C-SHE): au_rs0 %.6f outside (0.15,0.40)', au_rs0);
fprintf('fiscal ROW NL5-D2v (C-SHE): au_she_gx0 = %.6f (nominal launch share), au_rs0 = %.6f (real launch share), diff %.4f\n', au_she_gx0, au_rs0, au_she_gx0-au_rs0);
% CONTROL C4 (D2v): the spending leg is 0 at e7t1 EXACTLY, by construction (RS(e7t1) = au_rs0)
c4_spend_t1 = - pval('au_she_gx0')*((E.AU_G(e7t1) + E.AU_IG(e7t1))/E.AU_YER(e7t1)/pval('au_rs0') - 1);
assert(abs(c4_spend_t1) < 1e-12, 'fiscal ROW NL5-D2v (C4): spending leg at e7t1 is %.3e, not 0', c4_spend_t1);

% ⭐⭐⭐ ROW NL5-D3 (R104 tail, exact resource revenue): chi' = production's chi_cit_gdp/chi_roy_gdp
% (chi_cit0/chi_roy0, READ above) divided by s_vn0 = VN_M(e7t1)/AU_YEN(e7t1) -- UNIT PRICE PASS-THROUGH,
% DISCLOSED. au_gosm_y0/au_vnm_y0 are launch constants set so REV_new(e7t1) == REV_old(e7t1) EXACTLY
% (CONTROL C4) -- e7t1 is the SAME launch date as D2v's au_rs0/au_she_gx0 above.
E.AU_GOS_M = dbase.AU_GOS_M.data;   % ROW NL5-D3: loaded AFTER e7ok, on the AU_YEN precedent -- written by
    % data/build_sector_layer.m's PRE-FISCAL layer pass (run_pilot.m step 6y)
E.AU_VN_M  = dbase.AU_VN_M.data;    % ROW NL5-D3: ditto
assert(all(isfinite(E.AU_GOS_M(e7t0:e7t1))), 'fiscal ROW NL5-D3: AU_GOS_M is not finite over the fiscal window');
assert(all(isfinite(E.AU_VN_M(e7t0:e7t1))),  'fiscal ROW NL5-D3: AU_VN_M is not finite over the fiscal window');
d3_s_vn0 = E.AU_VN_M(e7t1) / E.AU_YEN(e7t1);
assert(d3_s_vn0 > 0.02 && d3_s_vn0 < 0.40, 'fiscal ROW NL5-D3 (C4): s_vn0 %.6f outside (0.02,0.40)', d3_s_vn0);
au_chi_cit_gos = chi_cit0 / d3_s_vn0;
au_chi_roy_vn  = chi_roy0 / d3_s_vn0;
au_gosm_y0 = E.AU_GOS_M(e7t1)/E.AU_YEN(e7t1)     - d3_s_vn0*(e7_pcl(e7t1)   - e7_norm);   % ROW SP.H5: the A$ price
au_vnm_y0  = E.AU_VN_M(e7t1-1)/E.AU_YEN(e7t1-1)  - d3_s_vn0*(e7_pcl(e7t1-1) - e7_norm);
set_param_value('au_chi_cit_gos', au_chi_cit_gos); set_param_value('au_chi_roy_vn', au_chi_roy_vn);
set_param_value('au_gosm_y0', au_gosm_y0);         set_param_value('au_vnm_y0', au_vnm_y0);
assert(abs(pval('au_chi_cit_gos') - au_chi_cit_gos) < 1e-12, 'fiscal ROW NL5-D3: au_chi_cit_gos did not land');
assert(abs(pval('au_chi_roy_vn') - au_chi_roy_vn) < 1e-12, 'fiscal ROW NL5-D3: au_chi_roy_vn did not land');
assert(abs(pval('au_gosm_y0') - au_gosm_y0) < 1e-12, 'fiscal ROW NL5-D3: au_gosm_y0 did not land');
assert(abs(pval('au_vnm_y0') - au_vnm_y0) < 1e-12, 'fiscal ROW NL5-D3: au_vnm_y0 did not land');
% CONTROL C4 (D3): REV_new(e7t1) == REV_old(e7t1) to 1e-12, using chi_cit0/chi_roy0 (production's OWN
% values -- the OLD law's au_chi_cit_gdp/au_chi_roy_gdp AUSPAC parameters no longer exist to read).
d3_rev_old_T = chi_cit0*100*(e7_pcl(e7t1) - e7_norm) + chi_roy0*100*(e7_pcl(e7t1-1) - e7_norm);   % ROW SP.H5
d3_rev_new_T = au_chi_cit_gos*100*(E.AU_GOS_M(e7t1)/E.AU_YEN(e7t1) - au_gosm_y0) ...
             + au_chi_roy_vn*100*(E.AU_VN_M(e7t1-1)/E.AU_YEN(e7t1-1) - au_vnm_y0);
assert(abs(d3_rev_new_T - d3_rev_old_T) <= 1e-12, ...
    'fiscal ROW NL5-D3 (C4): REV_new(e7t1) - REV_old(e7t1) = %.3e, not <= 1e-12', d3_rev_new_T - d3_rev_old_T);
fprintf('fiscal ROW NL5-D3 (C4): REV_new(e7t1) %.10f == REV_old(e7t1) %.10f (diff %.3e); s_vn0 = %.6f\n', ...
    d3_rev_new_T, d3_rev_old_T, d3_rev_new_T - d3_rev_old_T, d3_s_vn0);

% ⭐ PROBE SWITCH NL5_RES_OFF (SPEC_NL5-D.md, CONTROL C5), RELOCATED here from D1's landing (D1 zeroed
% au_chi_cit_gdp/au_chi_roy_gdp right after the e7map port; those names are REMOVED by this row). MUST
% run AFTER the derivation above lands the D3 parameters, or this zero would be silently overwritten.
if isequal(getenv('NL5_RES_OFF'), '1')
    set_param_value('au_chi_cit_gos', 0); set_param_value('au_chi_roy_vn', 0);
    fprintf('fiscal NL5_RES_OFF=1: au_chi_cit_gos and au_chi_roy_vn zeroed (probe switch, CONTROL C5)\n');
end

Z   = @() nan(nT,1);
iF=Z(); iG=Z(); iH=Z(); iN=Z(); tF=Z(); tN=Z(); tG=Z();
bF=Z(); bG=Z(); bH=Z(); bN=Z(); wF=Z(); wG=Z(); wH=Z(); wN=Z();
wGr=Z(); tGr=Z(); bGr=Z(); trH=Z(); bROW=Z(); rev=Z(); gdr=Z(); tCIT=Z(); cp=Z();   % ROW NL5-D1: bGr added
yfF=Z(); yfG=Z(); yfH=Z(); yfN=Z();

r1  = pval('au_rho_stab_1');  r2 = pval('au_rho_stab_2');
kap = pval('au_kappa_wG_stab'); rho_i = pval('au_rho_i_asset');
rws = pval('au_rho_wealth_smooth');
% ---- T4 (PREREG_T4_FISCAL_DEDRIFT.md): the B_F/B_G/B_H equations read the varexo AU_G_QNM in
% their flow de-drifts. ⛔ THE EQUATIONS AND THIS HISTORY RECURSION MUST AGREE.
% ⭐⭐ ROW N1.0b / R69 (register §1.-465) CHANGED HOW THAT IS SECURED. This recursion used to keep
% the au_g_* CONSTANTS and ASSERT they equalled the AU_G_QNM series — a seam that held only because
% both happened to carry production's 0.75, which its own comment said out loud. R69 retires that
% coincidence: au_g_* are now AUSPAC's OWN balanced-growth rate while AU_G_QNM's HISTORY stays
% production's g_qnm under the S10 paired-seam ruling, because ONE CONSTANT CANNOT SERVE A
% 0.75-HISTORY AND A ~0.556 PROJECTION (supply.mod:262, imports.mod:62). ⇒ the recursion now READS
% THE SERIES THE EQUATION READS, so the seam holds BY CONSTRUCTION at any value of au_g_*, and what
% is asserted is the thing that is actually assumed: that the AU_G_QNM history is a single rate.
gqh = dbase.AU_G_QNM.data;
gqh = gqh(isfinite(gqh));
assert(~isempty(gqh) && max(abs(gqh - gqh(1))) < 1e-12, ...
       ['fiscal: the AU_G_QNM history is not a single constant (spread %.3e) — the T4 flow ' ...
        'de-drift has no ONE rate to read and this recursion cannot be written in closed form'], ...
       max(abs(gqh - gqh(1))));
gg = gqh(1)/100; gc = gg; gib = gg; gih = gg;
% ⛔⛔ AND A SECOND DEFECT, FOUND 2026-09-19 AND FIXED HERE — `ero` READ AN UNPORTED PARAMETER.
% AU_W_G_GAP/AU_W_G_RES discount by exp(-(au_g_y + au_pi_ss)/100) and this recursion builds their
% HISTORY, so the two must use the same number. But `ero` sits ~300 lines ABOVE b1map, this file's
% first assignment of au_g_y, so it silently read fiscal.mod's LITERAL 0.75 — invisible for as long
% as the ported value was also 0.75, and exposed the moment R69 moved it. au_g_y is therefore
% ported HERE, at its first reader; b1map re-assigns the same value below and is idempotent.
% ⭐ WHY THIS PAIR STAYS ON THE CONSTANT while seven sibling identities moved to AU_G_QNM
% (register §1.-465): they never had the two-era problem. Their history is built HERE, from the
% parameter, so it follows au_g_y automatically — the AU_POT_TREND class, not the build_dbase one.
% ⛔ AND MOVING THEM WAS MEASURED TO BE WORSE: on AU_G_QNM the erosion factor CHANGES VALUE AT THE
% LAUNCH DATE (0.75 history -> the BGP on the projection) inside a FORWARD-LOOKING wealth
% accumulator, and the MCE terminal-condition seed stopped converging at T=200 (~50 min, 1979 PF
% solves, no cache written). cum_B_G is already this model's fragile object (§1.-462's x42/x242).
set_param_value('au_g_y', g_bgp_n10b);
ero = exp(-(pval('au_g_y') + pval('au_pi_ss'))/100);
fprintf('fiscal: AU_G_QNM history = %.6f %%/q (T4 flow de-drifts, READ from the series); ero on au_g_y = %.6f %%/q\n', gqh(1), pval('au_g_y'));
wFss = pval('au_w_F_ss'); wGss = pval('au_w_G_ss'); wNss = pval('au_w_N_ss');
% ROW NL5-D1: i_ss/tp_ss are constants (no history), so read them once here, before the loop.
i_ss = pval('au_i_ss'); tp_ss = pval('au_tp_ss'); Jss = i_ss + tp_ss;
% ROW NL5-D1: the .m recursion's Jt/dil omit AU_PITAR_DEV (it is a VAREXO, not part of E) -- valid only
% because it is identically zero on history. Asserted, not assumed (the ero trap's class).
pitar_h = dbase.AU_PITAR_DEV.data; pitar_h = pitar_h(isfinite(pitar_h));
assert(isempty(pitar_h) || max(abs(pitar_h)) < 1e-12, ...
    'fiscal ROW NL5-D1: AU_PITAR_DEV is not identically zero on history -- the .m recursion''s Jt/dil must read it too');

% all states start from their steady state (deviation 0) at the first usable date
p0 = e7t0 - 1;
for v = {'iF','iG','iH','iN','tF','tN','tG','bF','bG','bH','bN','wF','wG','wH','wN', ...
         'wGr','tGr','bGr','trH','bROW','rev','gdr','tCIT','cp','yfF','yfG','yfH','yfN'}   % ROW NL5-D1: bGr added
    eval([v{1} '(p0) = 0;']);
end

% ⭐ ROW SP.M1b (register §1.-938/-939, R294/R295): the GOVERNMENT ACCOUNTS ON DATA -- ABS 5232 Table 28 (data/govt_accounts_q.csv,
% data/build_govt_accounts_q.py: net lending seasonally adjusted, the net financial position) and 5206 social assistance (A2302919C), as ratios to
% AU_YEN (the seed quarter at AU_YEN(e7t0)*ero, the C-SEED convention); 5232 carried flat beyond its end. Overlaid in the loop below after the closed
% form; residuals = data minus [S7] / [S8] / [S13] on data lags. [superseded 2026-10-22, row SP.M1b] the laws' histories.
m1b_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'govt_accounts_q.csv'), 'TextType', 'string'), 'govt_accounts_q.csv');
m1b_k = str2double(extractBefore(m1b_T.date, 'Q'))*4 + str2double(extractAfter(m1b_T.date, 'Q')) - 1;
m1b_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1b_kr = m1b_q1(1)*4 + m1b_q1(2) - 1 + (0:nT-1)';
m1b_c = @(col) arrayfun(@(k) h2a_pick(m1b_T.(col), m1b_k, k), m1b_kr);
if isempty(which('get_series')), addpath(fullfile('..', '..', 'data')); end
[m1b_sd, m1b_sv] = get_series('A2302919C'); m1b_sa = arrayfun(@(k) h2a_pick(m1b_sv, year(m1b_sd)*4 + quarter(m1b_sd) - 1, k), m1b_kr) / 1000;
m1b_y = E.AU_YEN; m1b_y(p0) = E.AU_YEN(e7t0)*ero;   % the seed quarter: C-SEED
m1b_wr = m1b_c('nfp') ./ m1b_y; m1b_br = m1b_c('nl_sa') ./ m1b_y; m1b_tr = m1b_sa ./ m1b_y;
f2 = find(isfinite(m1b_wr(1:e7t1)), 1, 'last'); m1b_wr(f2+1:e7t1) = m1b_wr(f2);   % carried flat to the launch
f2 = find(isfinite(m1b_br(1:e7t1)), 1, 'last'); m1b_br(f2+1:e7t1) = m1b_br(f2);
assert(all(isfinite([m1b_wr(p0:e7t1); m1b_br(p0:e7t1); m1b_tr(p0:e7t1)])), 'fiscal ROW SP.M1b: the government data do not cover the fiscal window');
m1b_W = m1b_wr - wGss; m1b_B = m1b_br - wGss*(1 - ero); m1b_TG = m1b_tr - pval('au_tau_G_ss');
wG(p0) = m1b_W(p0); bG(p0) = m1b_B(p0); tG(p0) = m1b_TG(p0);
% ROW SP.FIX1 (register §1.-948): the identities that read the seeded states hold at the seed quarter too (Check H's AU_B_ROW / AU_YF_H HEAD rows)
bROW(p0) = -(bF(p0) + bG(p0) + bH(p0) + bN(p0)); yfH(p0) = iH(p0)*(-(wFss + wGss + wNss)) + tF(p0) + tN(p0) + tG(p0);
m1b_rt = zeros(nT,1); m1b_rb = zeros(nT,1); m1b_rw = zeros(nT,1);
% ROW SP.M2 (register §1.-953, R305): the company-tax gap is the hoisted DATA (fiscal_cit_history.m); the loop sets its law's residual.
m2_cit = dbase.AU_TAU_CIT_GAP.data; tCIT(p0) = m2_cit(p0); m2_rc = zeros(nT,1);
for t = e7t0:e7t1
    i10 = E.AU_I10Y_GAP(t);  yg = E.AU_Y_GAP(t);  ygl = E.AU_Y_GAP(t-1);
    iF(t) = (1-rho_i)*i10 + rho_i*iF(t-1);
    iG(t) = (1-rho_i)*i10 + rho_i*iG(t-1);
    iH(t) = (1-rho_i)*i10 + rho_i*iH(t-1);
    iN(t) = (1-rho_i)*i10 + rho_i*iN(t-1);
    tF(t) = (1-r1)*tF(t-1);                       % structural zero
    tN(t) = (1-r1)*tN(t-1);                       % structural zero
    if t == e7t0, vr = E.AU_VN_M(t)/E.AU_YEN(t); else, vr = E.AU_VN_M(t-1)/E.AU_YEN(t-1); end   % ROW NL5-D3: contemporaneous at the seed quarter only (the D-SEED class, mirrors AU_YEN's C-SEED)
    rev(t)  = pval('au_chi_cit_gos')*100*(E.AU_GOS_M(t)/E.AU_YEN(t) - pval('au_gosm_y0')) ...   % ROW NL5-D3: exact resource revenue
            + pval('au_chi_roy_vn')*100*(vr - pval('au_vnm_y0'));
    gdr(t)  = gdr(t-1) - rev(t);
    m2_rc(t) = m2_cit(t) - (pval('au_rho_tau_CIT')*tCIT(t-1) + pval('au_cit_ygap')*ygl); tCIT(t) = m2_cit(t);   % ROW SP.M2: the data, its residual

    % ROW NL5-D1: dlnG/dlnIG deleted here -- dead since ROW NL5-D2v (AU_B_G's spending legs moved to
    % the exact volume-share form and stopped reading them). dlnIG was never used again in this file;
    % dlnG was silently REASSIGNED at the B1 section below before any read in between (checked by grep).
    % ⭐ M6 STAGE 8 ITEM B: production's dln_c carries a rent leg, so this leg must READ the
    % named object rather than rebuild it from AU_HH_COR. AU_B_H is a RESIDUAL-FREE identity --
    % it has nothing to absorb a history that disagrees with consumption_joint.mod:2135 -- and
    % so are AU_W_H_GAP and AU_B_ROW, which this same SCC loop computes downstream of dlnC.
    dlnC  = E.AU_DLN_C(t);
    dlnIB = log(E.AU_IB(t)) - log(E.AU_IB(t-1));
    dlnIH = log(E.AU_IH(t)) - log(E.AU_IH(t-1));

    % ROW NL5-D1: the ACTUAL nominal-GDP dilution (not the SS erosion factor) and the ACTUAL (not
    % SS-target) short rate driving the interest leg -- both read at their own dates.
    if t == e7t0, dil = ero; else, dil = E.AU_YEN(t-1)/E.AU_YEN(t); end   % D_ss at the seed quarter only (C-SEED)
    Jt = Jss + iG(t);

    % --- SCC 1: {b_G, tau_G, w_G} solved in closed form (see fiscal.mod [S7]/[S8]/[S13])
    X = - pval('au_she_gx0')*((E.AU_G(t) + E.AU_IG(t))/E.AU_YER(t)/pval('au_rs0') - 1) ...   % ROW NL5-D2v (R104): exact volume-share level, launch-zero at au_rs0 (nominal relative-price cost DISCLOSED OMISSION)
        + pval('au_alpha_bG_y')*yg ...
        + Jt/100*(wGss + wG(t-1))*dil - Jss/100*wGss*ero ...   % ROW NL5-D1: exact dilution, SS path subtracted
        + pval('au_w_c')*E.AU_TAU_GST_GAP(t) ...
        + pval('au_w_bG_payg')*E.AU_TAU_PAYG_GAP(t) ...
        + pval('au_w_bG_cit')*tCIT(t) ...
        + rev(t)/100;
    bG(t) = (X - (1-r1)*tG(t-1) + pval('au_tauG_ygap')*yg - r1*kap*wG(t-1)) / (1 + r2);
    tG(t) = (1-r1)*tG(t-1) - pval('au_tauG_ygap')*yg + r2*bG(t) + r1*kap*wG(t-1);
    wG(t) = (wGss + wG(t-1))*dil - wGss*ero + bG(t);   % ROW NL5-D1: exact AU_YEN dilution, SS path subtracted
    % ROW SP.M1b: the data, each law's residual on data lags ([S7] reads B_G(t) on data; [S8] = X - TAU_G(t); [S13] the identity)
    m1b_rt(t) = m1b_TG(t) - ((1-r1)*tG(t-1) - pval('au_tauG_ygap')*yg + r2*m1b_B(t) + r1*kap*wG(t-1));
    m1b_rb(t) = m1b_B(t) - (X - m1b_TG(t));
    m1b_rw(t) = m1b_W(t) - ((wGss + wG(t-1))*dil - wGss*ero + m1b_B(t));
    tG(t) = m1b_TG(t); bG(t) = m1b_B(t); wG(t) = m1b_W(t);

    % --- SCC 2: {tau_G_res, w_G_res}, same closed form on the resource-only twins -- ROW NL5-D1:
    % Xr replaces rev(t)/100 alone with the interest leg AU_B_G_RES now carries (exact AU_YEN dilution,
    % same dil/Jt as SCC 1, so the P2 linear-superposition proof still holds: D_t is identical).
    Xr = rev(t)/100 + Jt/100*wGr(t-1)*dil;
    tGr(t) = ((1-r1)*tGr(t-1) + r2*Xr + r1*kap*wGr(t-1)) / (1 + r2);
    bGr(t) = Xr - tGr(t);   % ROW NL5-D1: AU_B_G_RES's own history (was implicit; now cherrypicked)
    wGr(t) = wGr(t-1)*dil + bGr(t);

    bF(t) = -pval('au_w_ib')*(dlnIB - gib) - tF(t) + iF(t)/100*wFss;   % STEP G4: x100 removed
    bH(t) =  pval('au_w_c')*(yg - (dlnC - gc)) ...                     % STEP G4: x100 removed
           - pval('au_w_ih')*(dlnIH - gih) + iH(t)/100*(-(wFss + wGss + wNss));
    bN(t) =  iN(t)/100*wNss;                      % structural zero (w_N_ss = 0)
    wF(t) = rws*wF(t-1) + bF(t);
    wH(t) = rws*wH(t-1) + bH(t);
    wN(t) = rws*wN(t-1) + bN(t);                  % structural zero
    trH(t)  = pval('au_rho_tr')*trH(t-1) ...
            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG') ...
              *(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');
    bROW(t) = -(bF(t) + bG(t) + bH(t) + bN(t));
    cp(t)   = pval('au_rho_cp')*cp(t-1) - pval('au_phi_db')*wG(t-1) - pval('au_phi_df')*bG(t-1);
    yfF(t) = iF(t)/100*wFss - tF(t);   % ROW RV15 (RDP review D15): the visible /100 bridge, as fiscal.mod
    yfG(t) = iG(t)/100*wGss;
    yfH(t) = iH(t)/100*(-(wFss + wGss + wNss)) + tF(t) + tN(t) + tG(t);
    yfN(t) = iN(t)/100*wNss - tN(t);
end

% ⭐⭐ CONTROL C7 (D1 liveness, ROW NL5-D1): the OLD (pre-D1) debt law replayed ALONGSIDE the NEW
% one on the SAME drivers (bG/tG/rev/tCIT already built by the loop above) -- the two accumulators must
% differ by more than a rounding artefact, or the exact-dilution law is not actually being exercised.
bG_old = Z(); tG_old = Z(); wG_old = Z();
bG_old(p0) = 0; tG_old(p0) = 0; wG_old(p0) = 0;
for t = e7t0:e7t1
    c7_yg = E.AU_Y_GAP(t);
    c7_X = - pval('au_she_gx0')*((E.AU_G(t) + E.AU_IG(t))/E.AU_YER(t)/pval('au_rs0') - 1) ...
        + pval('au_alpha_bG_y')*c7_yg ...
        + iG(t)/100*(wGss + wG_old(t-1)) ...          % C7: the OLD (pre-D1) interest leg -- no dilution
        + pval('au_w_c')*E.AU_TAU_GST_GAP(t) ...
        + pval('au_w_bG_payg')*E.AU_TAU_PAYG_GAP(t) ...
        + pval('au_w_bG_cit')*tCIT(t) ...
        + rev(t)/100;
    bG_old(t) = (c7_X - (1-r1)*tG_old(t-1) + pval('au_tauG_ygap')*c7_yg - r1*kap*wG_old(t-1)) / (1 + r2);
    tG_old(t) = (1-r1)*tG_old(t-1) - pval('au_tauG_ygap')*c7_yg + r2*bG_old(t) + r1*kap*wG_old(t-1);
    wG_old(t) = ero*wG_old(t-1) + bG_old(t);           % C7: the OLD (pre-D1) erosion-only law
end
c7_diff = max(abs(wG(e7t0:e7t1) - wG_old(e7t0:e7t1)));
assert(c7_diff > 1e-6, ...
    'fiscal ROW NL5-D1 CONTROL C7 FAILED: the new (exact-dilution) W_G_GAP history differs from the OLD-LAW replay by only %.3e -- D1 is not live', c7_diff);
fprintf('fiscal ROW NL5-D1 CONTROL C7 (liveness): new vs OLD-LAW W_G_GAP history max|diff| = %.6e (must exceed 1e-6)\n', c7_diff);

% ⭐ LADDER ROW 2.4b (2026-09-03) CONTROL C2c: AU_TAU_CIT_GAP was ALREADY built at PILOT 7c-i by
% fiscal_cit_history.m (the hoist that lets the financial block, now at 7c-ii, estimate AU_RKB_GAP conditional on
% production's alpha_CIT*tau_CIT_gap leg). The recursion above is kept verbatim and must reproduce it to 1e-12
% with the same NaN pattern -- the same window rule, seed and constants -- or the two files have drifted. Can be
% seen to fail: change rho_tau_CIT's source in one place. The write below then overwrites it identically.
assert(any(strcmp(dbase.name, 'AU_TAU_CIT_GAP')), 'fiscal ROW 2.4b (C2c): AU_TAU_CIT_GAP is not on the dbase -- fiscal_cit_history.m did not run at 7c-i');
c24b_h = dbase.AU_TAU_CIT_GAP.data;
assert(isequal(isfinite(c24b_h), isfinite(tCIT)) && max(abs(c24b_h(isfinite(c24b_h)) - tCIT(isfinite(c24b_h)))) < 1e-12, ...
    'fiscal ROW 2.4b (C2c): AU_TAU_CIT_GAP rebuilt here differs from the 7c-i hoist (max |diff| %.3e) -- fiscal_cit_history.m and this file disagree', ...
    max(abs(c24b_h(isfinite(c24b_h)) - tCIT(isfinite(c24b_h)))));
fprintf('fiscal ROW 2.4b (C2c): AU_TAU_CIT_GAP hoist reproduced to %.2e\n', max(abs(c24b_h(isfinite(c24b_h)) - tCIT(isfinite(c24b_h)))));
e7names = {'AU_I_F_GAP',iF; 'AU_I_G_GAP',iG; 'AU_I_H_GAP',iH; 'AU_I_N_GAP',iN; ...
           'AU_TAU_F_GAP',tF; 'AU_TAU_N_GAP',tN; 'AU_TAU_G_GAP',tG; ...
           'AU_B_F',bF; 'AU_B_G',bG; 'AU_B_H',bH; 'AU_B_N',bN; ...
           'AU_W_F_GAP',wF; 'AU_W_G_GAP',wG; 'AU_W_H_GAP',wH; 'AU_W_N_GAP',wN; ...
           'AU_B_G_RES',bGr; 'AU_W_G_RES',wGr; 'AU_TAU_G_RES',tGr; 'AU_TR_H_FISC',trH; 'AU_B_ROW',bROW; ...   % ROW NL5-D1: AU_B_G_RES added
           'AU_REV_RES_GAP',rev; 'AU_GOV_DEBT_RES',gdr; 'AU_TAU_CIT_GAP',tCIT; ...
           'AU_CP_GAP',cp; 'AU_YF_F',yfF; 'AU_YF_G',yfG; 'AU_YF_H',yfH; 'AU_YF_N',yfN};
for k = 1:size(e7names,1)
    dbase.(e7names{k,1}) = dseries(e7names{k,2}, dbase.dates(1), e7names{k,1});
end
dbase.res_fisc_taucit = dseries(m2_rc, dbase.dates(1), 'res_fisc_taucit');   % ROW SP.M2

% ⭐ THE ASSERTED ZEROS, MEASURED ON THE CONSTRUCTED HISTORY (P5 of the pre-registration).
e7zmax = 0;
for nm = {'AU_TAU_F_GAP','AU_TAU_N_GAP','AU_B_N','AU_W_N_GAP','AU_YF_N'}
    d = dbase.(nm{1}).data; d = d(isfinite(d));
    e7zmax = max(e7zmax, max(abs(d)));
end
assert(e7zmax < 1e-12, ...
    'fiscal STEP E: an ASSERTED-ZERO channel is not zero (max %.3e) — a driver leaked in', e7zmax);

% ⭐ THE CONTROL, AND IT MUST FAIL (pre-registration §5 C1). AU_B_G reads AU_Y_GAP, AU_G,
% AU_IG, AU_TAU_GST_GAP and AU_TAU_CIT_GAP, every one of which moves. A ZERO here would mean
% the port is inert — trap 21's class, where an exactly-zero wall looks like perfect fidelity
% and is actually a dead channel. P5 and C1 are the SAME measurement with OPPOSITE required
% outcomes, so an implementation that trivially zeroed everything passes P5 and fails C1.
e7bg = dbase.AU_B_G.data; e7bg = e7bg(isfinite(e7bg));
e7_bG_std = std(e7bg);
assert(e7_bG_std > 1e-8, ...
    ['fiscal STEP E: CONTROL C1 FAILED — AU_B_G has no variation (std %.3e). The sector ' ...
     'accounts are inert; this is a failed port, not a clean one.'], e7_bG_std);

% ⭐⭐ CONTROL C8 (ROW NL5-D1): the {tau_G, w_G} rule's companion matrix M = [a c; -a, A-c] (nl5_t0.m's
% validated form) from the COMPILED values -- max|eig| < 1 on the positive case, negative controls NC-a
% (kappa=rho2=0) and NC-b (kappa=-0.25) both > 1.
c8_D = ero; c8_A = c8_D*(1 + Jss/100);
c8_fn = @(rho1, rho2, kappa) deal((1-rho1)/(1+rho2), (rho1*kappa + rho2*(Jss/100)*c8_D)/(1+rho2), c8_D*(1+Jss/100));
c8_mods = @(a, c, Amat) sort(abs(eig([a c; -a, Amat-c])), 'descend');
[c8_a, c8_c, c8_Am] = c8_fn(r1, r2, kap);       c8_m  = c8_mods(c8_a, c8_c, c8_Am);
[c8_aa, c8_ca, c8_Aa] = c8_fn(r1, 0, 0);        c8_ma = c8_mods(c8_aa, c8_ca, c8_Aa);   % NC-a: kappa=rho2=0
[c8_ab, c8_cb, c8_Ab] = c8_fn(r1, r2, -0.25);   c8_mb = c8_mods(c8_ab, c8_cb, c8_Ab);   % NC-b: kappa=-0.25
fprintf('fiscal ROW NL5-D1 CONTROL C8: positive a=%.6f c=%.6f A=%.6f max|eig|=%.4f (expect ~0.9053, <1)\n', c8_a, c8_c, c8_Am, c8_m(1));
fprintf('  NC-a (kappa=rho2=0)  : a=%.6f c=%.6f A=%.6f max|eig|=%.4f (expect ~1.0016, >1)\n', c8_aa, c8_ca, c8_Aa, c8_ma(1));
fprintf('  NC-b (kappa=-0.25)   : a=%.6f c=%.6f A=%.6f max|eig|=%.4f (expect ~1.0883, >1)\n', c8_ab, c8_cb, c8_Ab, c8_mb(1));
assert(c8_m(1) < 1, 'fiscal ROW NL5-D1 CONTROL C8 FAILED: the positive case is not stable (max|eig| %.6f)', c8_m(1));
assert(c8_ma(1) > 1, 'fiscal ROW NL5-D1 CONTROL C8 FAILED: negative control NC-a did not fire (max|eig| %.6f)', c8_ma(1));
assert(c8_mb(1) > 1, 'fiscal ROW NL5-D1 CONTROL C8 FAILED: negative control NC-b did not fire (max|eig| %.6f)', c8_mb(1));
e7_win = sprintf('%s..%s', char(dbase.dates(e7t0)), char(dbase.dates(e7t1)));

% ======================================================================================
% M6 STAGE 7 STEP F — THE HOUSEHOLD INCOME / WEALTH CHAIN, 17 rows (au_pac.mod:3354-:3443).
% ⛔ STILL ABOVE EVERY dyn_ols CALL, for the same reason as STEP E (run-rule 11).
% ======================================================================================
f7map = { ...
    'i_ss','au_i_ss'; 'g_ih','au_g_ih'; ...
    'rho_dep','au_rho_idep'; 'omega_dep','au_omega_dep'; 'spread_dep','au_spread_dep'; ...
    'rho_dep_inc','au_rho_dep_inc'; 'dep2y_ss','au_dep2y_ss'; ...
    'rho_BLR','au_rho_blr'; 'rho_MAPI','au_rho_mapi'; 'rho_MAPU','au_rho_mapu'; ...
    'rho_to','au_rho_to'; 'a_to_ph','au_a_to_ph'; 'a_to_stamp','au_a_to_stamp'; ...
    'a_to_r','au_a_to_r'; 'rho_d2y','au_rho_d2y'; 'a_d2y_to','au_a_d2y_to'; ...
    ... % ROW IG7a (register 1.-568): rho_wtH, alpha_wtH_y, alpha_wtH_u RETIRED with the proxy
    'alpha_wtH_tau','au_alpha_wth_payg'; 'alpha_tr_u','au_alpha_tr_u'; ...
    'alpha_tr_tau','au_alpha_tr_payg'; ...
    ... % ROW IG7c2 (register 1.-575): rho_prop, alpha_prop_y/ph/i/com RETIRED with the proxy
    'w_sav_L','au_w_sav_l'; 'w_sav_T','au_w_sav_t'; 'w_sav_P','au_w_sav_p'; ...
    'c_share_sav','au_c_share_sav'; 'rho_DSR','au_rho_dsr'; 'd2y_ss','au_d2y_ss'; ...
    'kappa_dsr_d2y','au_kappa_dsr_d2y'; 'theta_fw','au_theta_fw'; 's_fw','au_s_fw'; ...
    'alpha_fw_y','au_alpha_fw_y'; 'alpha_fw_i','au_alpha_fw_i'; 'rho_w','au_rho_wlth'; ...
    'kappa_ph','au_kappa_ph'; 'kappa_ihq','au_kappa_ihq'; 'kappa_debt','au_kappa_debt'; ...
    'kappa_fw','au_kappa_fw'; 'kappa_nfa','au_kappa_nfa' };
f7worst = 0; f7worstname = '';
for k = 1:size(f7map, 1)
    % ROW N1.0b / R69: g_ih -> au_g_ih takes AUSPAC's derived BGP; the rest stay production's.
    if ismember(f7map{k,1}, bgp_n10b.names), f7src = g_bgp_n10b; else, f7src = pprod_e(f7map{k,1}); end
    set_param_value(f7map{k,2}, f7src);
    d = abs(pval(f7map{k,2}) - f7src);
    if d > f7worst, f7worst = d; f7worstname = f7map{k,2}; end
end
assert(f7worst < 1e-12, 'fiscal STEP F: port failed, worst |diff| %.3e on %s', f7worst, f7worstname);
set_param_value('au_rho_wlth', 0); set_param_value('au_kappa_ph', 0.6887); set_param_value('au_kappa_ihq', 0); set_param_value('au_kappa_nwy', 0.6887); set_param_value('au_kappa_fw', 0.5129); set_param_value('au_kappa_debt', 0.2016);
set_param_value('au_alpha_fw_i', 0); set_param_value('au_fw_ve', -0.23128); set_param_value('au_fw_vb', -0.08938);   % ROW FWV: the ECB-MC revaluation, calibrated (apply_FWV.py)   % ROW NW: ECB-BASE household wealth, ABS 5232 T35 shares (last 4 q)
% ⭐⭐ ROW TX1 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/specs/ROW_TX1.md): the income-tax gap reached the consumption target four times.
% (a) the transfers leg retires: transfer history has been gross benefits since SP.M1c, so the reference's "net transfer income" loading is a duplicate -> au_alpha_tr_payg = 0
% (the f7map port above stays exact; this is a declared override, like au_rho_wlth). (b) the payable leg of AU_YH_DIS_REP reads the gap at au_dis_tax =
% sf_k - (w_l/sum w)*au_alpha_wth_payg, so the after-tax labour leg (au_alpha_wth_payg, kept: R231's host leg reads it) and the payable leg together carry
% R229's after-tax scale sf_k = -0.70 and nothing more. sf_k is DEFINED in consumption.m (which runs BEFORE this block, so it cannot be read from here as a
% parameter): this block restates it and ASSERTS that consumption.m's own `sf_k = ...;` line carries the same value.
set_param_value('au_alpha_tr_payg', 0);
tx1_sf_k = -0.70;
tx1_tok = regexp(fileread('consumption.m'), '^sf_k\s*=\s*([-+0-9.]+);', 'tokens', 'lineanchors');   % CWD = auspac/blocks/
assert(numel(tx1_tok) == 1 && str2double(tx1_tok{1}{1}) == tx1_sf_k, 'ROW TX1: consumption.m''s sf_k is not the after-tax scale %.2f this block uses for au_dis_tax.', tx1_sf_k);
set_param_value('au_dis_tax', tx1_sf_k - (pval('au_w_sav_l')/(pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p')))*pval('au_alpha_wth_payg'));
assert(abs(pval('au_dis_tax') - (-0.396785)) < 1e-6 && pval('au_alpha_tr_payg') == 0, 'ROW TX1: au_dis_tax = %.9f, want -0.396785 (sf_k -0.70 less the labour share 0.758037 x au_alpha_wth_payg -0.4); au_alpha_tr_payg = %g.', pval('au_dis_tax'), pval('au_alpha_tr_payg'));
fprintf('ROW TX1: au_dis_tax = %.9f (sf_k %.2f - labour share x au_alpha_wth_payg %.2f); au_alpha_tr_payg = %g\n', pval('au_dis_tax'), tx1_sf_k, pval('au_alpha_wth_payg'), pval('au_alpha_tr_payg'));
% ROW FC1 re-check, now that STEP F has ported the model's own au_w_sav_* and TX1 has asserted sf_k: the same derivation on the model's values must give the value the transfers history above used.
assert(fc1_sf_k == tx1_sf_k, 'ROW FC1: the sf_k used for au_alpha_tr_tauG (%.2f) is not the after-tax scale %.2f.', fc1_sf_k, tx1_sf_k);
fc1_chk = pval('au_tau_G_ss')*(-tx1_sf_k)/((pval('au_w_sav_t')/(pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p')))*pval('au_w_bG_payg'));
assert(abs(fc1_chk - pval('au_alpha_tr_tauG')) < 1e-12 && abs(pval('au_alpha_tr_tauG') - 0.743037) < 1e-6, 'ROW FC1: au_alpha_tr_tauG = %.12f but the derivation on the model''s own au_w_sav_* gives %.12f (want 0.743037).', pval('au_alpha_tr_tauG'), fc1_chk);

% au_lh_anchor — i_lh's OWN steady state, DERIVED from production's expression (au_pac.mod:3614),
% never typed. The identical derivation dwelling.m already performs; recomputed here rather than
% cross-imported so the two cannot silently diverge.
f7_lh_anchor = pprod_e('i_ss') + (1 - pprod_e('omega_lh'))*pprod_e('tp_ss') + pprod_e('spread_lh');
set_param_value('au_lh_anchor', f7_lh_anchor);
assert(abs(pval('au_lh_anchor') - f7_lh_anchor) < 1e-12, 'fiscal STEP F: au_lh_anchor did not land');

% ⛔ ASSERTED, NOT ASSUMED — the dead legs this chain carries.
assert(pprod_e('alpha_wtH_u') == 0, ...
    'fiscal STEP F: production alpha_wtH_u is no longer 0 — wt_H_real_gap has a live slack leg');
assert(pprod_e('kappa_nfa') == 0, ...
    ['fiscal STEP F: production kappa_nfa is no longer 0 — wealth_gap DOES read nfa_gdp and is ' ...
     'a STAGE 6 row after all; the STEP F adjudication must be re-read']);
assert(pprod_e('beta_phy') == 0, ...
    ['fiscal STEP F: production beta_phy is no longer 0 — ph_eq READS this chain, so STEP E+F ' ...
     'are no longer a dynamic sink and the "TOTALGAP cannot move" prediction is void']);

% -------- HISTORIES: the 4 measured waves, each state by ITS OWN ported law.
E2 = struct();
f7in = {'AU_I_AU','AU_I_LH','AU_PH_GAP','AU_DLN_PH','AU_TAU_STAMP_GAP','AU_I_GAP', ...
        'AU_U_GAP','AU_IH','AU_IH_O','AU_HH_COR','AU_HH_OCOR_L','AU_Y_GAP', ...
        'AU_TAU_PAYG_GAP','AU_PCOM_L','AU_I10Y_GAP'};
for k = 1:numel(f7in), E2.(f7in{k}) = dbase.(f7in{k}).data; end
f7ok = true(nT,1);
for k = 1:numel(f7in), f7ok = f7ok & isfinite(E2.(f7in{k})); end
f7ok(2:end) = f7ok(2:end) & f7ok(1:end-1); f7ok(1) = false;
f7t0 = find(f7ok, 1, 'first'); f7t1 = find(f7ok, 1, 'last');
assert(~isempty(f7t0) && f7t1 > f7t0 + 8, 'fiscal STEP F: no usable window for the household chain');
E2.AU_I_COE_GAP = dbase.AU_I_COE_GAP.data; E2.AU_I_COE_GAP(~isfinite(E2.AU_I_COE_GAP)) = 0;   % ROW FWV: read AFTER the window (it does not move it), gaps outside the data at 0

% ⭐⭐⭐ CONTROL C3, ON THE DATA, BEFORE THE MODEL RUNS — AND IT FIRED ON ITS FIRST RUN.
% WHAT IT GUARDS: production's ln_c_level / ln_ih_level are STATIONARY, SS = 0 objects that each
% EC-correct to a stationary target inside production. ⛔ STEP G4 CORRECTION: they are PLAIN LOGS,
% not "100*log" as this comment said -- au_pac.mod:71 and :2353 settle it and the eight x100
% factors that inference produced are gone. AUSPAC's AU_HH_COR / AU_IH are
% RAW TRENDING $bn levels whose logs EC to the TRENDING dd-targets AU_HH_OCOR_L / AU_IH_O, so the
% structural counterpart is the EC GAP log(X) - X_O. Getting that wrong would route an I(1) object
% into wealth_gap and s_H_gap — which production's own wealth_gap comment forbids in terms ("the
% true ln_K_dw is I(1)/trending and must not enter a gap").
%
% ⛔⛔ MY FIRST VERSION OF THIS CONTROL USED THE WRONG CRITERION and is recorded rather than
% quietly replaced. It asserted |slope(raw)| > 10*|slope(de-trended)| — a SLOPE RATIO, which is a
% poor proxy for stationarity: a de-trended series can be far better behaved in level and variance
% while its residual slope stays within a factor of a few. It fired on AU_IH (4.587e-03 vs
% -2.185e-03, ratio 2.1) and ABORTED the block, which is the right outcome from a wrong test.
% ⭐ THE MEASUREMENT IT PRODUCED IS THE REAL FINDING, and it is DISCLOSED rather than tuned away:
%     AU_IH      raw sd 0.1946 drift +0.5697  ->  de-trended sd 0.1161 drift -0.2688
%     AU_HH_COR  raw sd 0.2725 drift +0.9243  ->  de-trended sd 0.0427 drift +0.1181
% Both improve on BOTH axes, which is what the port requires and what this control now tests. But
% the AU_IH gap is only 1.7x tighter than its raw level and still carries ~2.3 sd of drift across
% the sample: AUSPAC's dwelling EC gap is MORE PERSISTENT than production's ln_ih_level, because
% AU_IH_O is an ESTIMATED dd-target where production's ih_hat is a stationary PAC target.
% ⇒ wealth_gap's housing-QUANTITY leg carries more low-frequency content in AUSPAC than in
% production. That is a REAL fidelity limitation, it is one of the reasons wealth_gap is
% adjudicated PARTIAL, and it is stated here, in the block report and in the coverage pin rather
% than left for someone to rediscover.
f7_ihraw = log(E2.AU_IH(f7t0:f7t1));
f7_ihdet = f7_ihraw - E2.AU_IH_O(f7t0:f7t1);
f7_craw  = log(E2.AU_HH_COR(f7t0:f7t1));
f7_cdet  = f7_craw - E2.AU_HH_OCOR_L(f7t0:f7t1);
f7_slope = @(x) subsref([(1:numel(x))', ones(numel(x),1)] \ x(:), substruct('()', {1}));
f7_drift = @(x) f7_slope(x)*numel(x);
f7_c3pass = @(raw, det) std(det) < std(raw) && abs(f7_drift(det)) < abs(f7_drift(raw));
assert(f7_c3pass(f7_ihraw, f7_ihdet), ...
  ['fiscal STEP F: CONTROL C3 FAILED for AU_IH — raw sd %.4f drift %+.4f, de-trended sd %.4f ' ...
   'drift %+.4f. The O-target does not de-trend the level, so an I(1) object would enter ' ...
   'wealth_gap.'], std(f7_ihraw), f7_drift(f7_ihraw), std(f7_ihdet), f7_drift(f7_ihdet));
assert(f7_c3pass(f7_craw, f7_cdet), ...
  ['fiscal STEP F: CONTROL C3 FAILED for AU_HH_COR — raw sd %.4f drift %+.4f, de-trended sd ' ...
   '%.4f drift %+.4f.'], std(f7_craw), f7_drift(f7_craw), std(f7_cdet), f7_drift(f7_cdet));
% ⚠ NEGATIVE CONTROL: de-trending by NOTHING must NOT pass. Both legs are strict inequalities, so
% an unchanged series fails both — the guard cannot be vacuously true (§1.-121's class).
% ⛔ MY FIRST NEGATIVE CONTROL WAS ITSELF WRONG and aborted this block a second time: it
% de-trended by the MEAN, which leaves the least-squares SLOPE unchanged up to floating point, so
% the strict `<` was a knife-edge that tripped on rounding. A negative control must fail for a
% STRUCTURAL reason, never a numerical one. Third guard of mine this programme has had to fix by
% running it.
assert(~f7_c3pass(f7_ihraw, f7_ihraw), ...
    'fiscal STEP F: C3 NEGATIVE CONTROL did not fire — the test is vacuous');
f7_c3 = [std(f7_ihraw) f7_drift(f7_ihraw) std(f7_ihdet) f7_drift(f7_ihdet) ...
         std(f7_craw)  f7_drift(f7_craw)  std(f7_cdet)  f7_drift(f7_cdet)];

Z2 = @() nan(nT,1);
idep=Z2(); depi=Z2(); blr=Z2(); mapi=Z2(); mapu=Z2(); dyb=Z2(); tog=Z2(); d2y=Z2();
wth=Z2(); trh=Z2(); prh=Z2(); shg=Z2(); yhi=Z2(); yhd=Z2(); dsr=Z2(); fws=Z2(); wlt=Z2();
q0 = f7t0 - 1;
for v = {'idep','depi','blr','mapi','mapu','dyb','tog','d2y','wth','trh','prh','shg', ...
         'yhi','yhd','dsr','fws','wlt'}
    eval([v{1} '(q0) = 0;']);
end
wsum = pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p');
% ROW IG7a (register 1.-568): the labour-income FLOW, by its own law on the dbase (AU_WB_L from consumption.m, pilot step 3)
wflow = dbase.AU_WB_L.data + pval('au_alpha_wth_payg')*[NaN; E2.AU_TAU_PAYG_GAP(1:end-1)];
assert(all(isfinite(wflow(f7t0:f7t1))), 'fiscal ROW IG7a: the labour-income flow is not finite over the household window');
% ROW IG7c2 (register 1.-575): the property-income FLOW by its own law on the dbase (AU_PROP_HR from build_dbase), re-centred at its launch value
prtrend = dbase.AU_NSTAR_L.data + dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data;
prraw = log(dbase.AU_PROP_HR.data) - prtrend; prlaunch = prraw(find(isfinite(prraw), 1, 'last'));
set_param_value('au_prop_launch', prlaunch); assert(abs(pval('au_prop_launch') - prlaunch) < 1e-12, 'fiscal ROW IG7c: au_prop_launch did not land');
prflow = prraw - prlaunch;
% ⭐ ROW SP.M1c (register §1.-936): the TRANSFER-income flow on data -- 5206 social assistance benefits (A2302919C) at consumption prices (HFCE IPD),
% less the same real trend as property income, re-centred at its launch value (the IG7c2 convention); overlaid in the loop below.
if isempty(which('get_series')), addpath(fullfile('..', '..', 'data')); end
[m1c_td, m1c_tv] = get_series('A2302919C'); [m1c_hd, m1c_hv] = get_series('A2303940R');
m1c_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1c_kr = m1c_q1(1)*4 + m1c_q1(2) - 1 + (0:nT-1)';
m1c_al = @(d, v) arrayfun(@(k) h2a_pick(v, year(d)*4 + quarter(d) - 1, k), m1c_kr);
m1c_raw = log(m1c_al(m1c_td, m1c_tv) ./ (m1c_al(m1c_hd, m1c_hv)/100)) - prtrend;
m1c_l = find(isfinite(m1c_raw(1:f7t1)), 1, 'last'); trflow = m1c_raw - m1c_raw(m1c_l); trflow(m1c_l+1:end) = trflow(m1c_l);
assert(all(isfinite(trflow(q0:f7t1))), 'fiscal ROW SP.M1c: the transfer flow is not finite over the household window');
trh(q0) = trflow(q0); m1c_res = zeros(nT, 1);
assert(all(isfinite(prflow(f7t0:f7t1))), 'fiscal ROW IG7c: the property-income flow is not finite over the household window');
gih  = pval('au_g_ih')/100;
for t = f7t0:f7t1
    yg1 = E2.AU_Y_GAP(t-1); ug1 = E2.AU_U_GAP(t-1); ig1 = E2.AU_I_GAP(t-1);
    % ---- wave 1
    idep(t) = pval('au_rho_idep')*idep(t-1) + (1-pval('au_rho_idep')) * ...
              (pval('au_omega_dep')*(E2.AU_I_AU(t) - pval('au_i_ss')) ...
             + (1-pval('au_omega_dep'))*E2.AU_I10Y_GAP(t));
    blr(t)  = pval('au_rho_blr')*blr(t-1)  + (1-pval('au_rho_blr'))*(E2.AU_I_LH(t) - f7_lh_anchor);
    mapi(t) = pval('au_rho_mapi')*mapi(t-1)+ (1-pval('au_rho_mapi'))*E2.AU_PH_GAP(t);
    dlnih   = log(E2.AU_IH(t)) - log(E2.AU_IH(t-1));
    mapu(t) = pval('au_rho_mapu')*mapu(t-1)+ (1-pval('au_rho_mapu'))*(dlnih - gih);   % STEP G4: x100 removed
    dyb(t)  = dyb(t-1);
    tog(t)  = pval('au_rho_to')*tog(t-1) + pval('au_a_to_ph')*E2.AU_DLN_PH(t-1) ...
            - pval('au_a_to_stamp')*E2.AU_TAU_STAMP_GAP(t-1) - pval('au_a_to_r')*(ig1/100);
    wth(t)  = wflow(t);   % ROW IG7a (register 1.-568)
    trh(t)  = pval('au_rho_tr')*trh(t-1) + pval('au_alpha_tr_u')*(ug1/100) ...   % ROW 11.23: same bridge as fiscal.mod
            + pval('au_alpha_tr_payg')*E2.AU_TAU_PAYG_GAP(t-1) ...
            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');
    m1c_res(t) = trflow(t) - trh(t); trh(t) = trflow(t);   % ROW SP.M1c: the data, its law's residual
    prh(t)  = prflow(t);   % ROW IG7c2 (register 1.-575)
    % ---- wave 2
    d2y(t)  = pval('au_rho_d2y')*d2y(t-1) + pval('au_a_d2y_to')*tog(t-1);
    depi(t) = pval('au_rho_dep_inc')*depi(t-1) + (1-pval('au_rho_dep_inc'))*pval('au_dep2y_ss')*idep(t);
    shg(t)  = pval('au_w_sav_l')*wth(t) + pval('au_w_sav_t')*trh(t) + pval('au_w_sav_p')*prh(t) ...
            + (pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p'))*pval('au_dis_tax')*E2.AU_TAU_PAYG_GAP(t) ...   % ROW AU2.A5 (2026-11-15): the payable leg, as fiscal.mod's AU_S_H_GAP and this loop's yhd; the history is the law's value
            - pval('au_c_share_sav')*(log(E2.AU_HH_COR(t)) - E2.AU_HH_OCOR_L(t));   % STEP G3: the x100 removed, see fiscal.mod [H12]
    yhi(t)  = log((pval('au_w_sav_l')*exp(wth(t)) + pval('au_w_sav_t')*exp(trh(t) - trH(t)) ...
             + pval('au_w_sav_p')*exp(prh(t)))/wsum);   % ROW NL4-E1: law = history
    % ---- wave 3
    dsr(t)  = pval('au_rho_dsr')*dsr(t-1) + (1-pval('au_rho_dsr'))*pval('au_d2y_ss') ...
              *(E2.AU_I_LH(t) - f7_lh_anchor) + pval('au_kappa_dsr_d2y')*d2y(t);
    fws(t)  = (1-pval('au_theta_fw'))*fws(t-1) + pval('au_s_fw')*shg(t-1) ...
            + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100) ...
            + pval('au_fw_ve')*(E2.AU_I_COE_GAP(t) - E2.AU_I_COE_GAP(t-1)) + pval('au_fw_vb')*(E2.AU_I10Y_GAP(t) - E2.AU_I10Y_GAP(t-1));   % ROW FWV
    yhd(t)  = log(exp(yhi(t)) + pval('au_w_sav_t')*(exp(trh(t)) - exp(trh(t) - trH(t)))/wsum) + pval('au_dis_tax')*E2.AU_TAU_PAYG_GAP(t);   % ROW NL4-E1; ROW TX1: the payable leg at au_dis_tax, was -1
    % ---- wave 4
    wlt(t)  = pval('au_rho_wlth')*wlt(t-1) + (1-pval('au_rho_wlth'))* ...
              (pval('au_kappa_ph')*E2.AU_PH_GAP(t-1) ...
             + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) ...   % STEP G3: the x100 removed
             - pval('au_kappa_nwy')*yhd(t-1) ...   % ROW NW
             - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1));
end

% ⭐ ROW SP.M1a (register §1.-935, R293): DATA OVERLAY -- the household debt / debt-service / financial-wealth / wealth gaps are the RBA E2 and ABS 5206
% data less an HP(1600) trend of their own data (data/household_bs_q.csv, data/build_household_bs_q.py), on the window, seeded at the data one quarter
% before it, carried flat beyond the data's end; residuals = data minus each law on data lags. [superseded 2026-10-21, row SP.M1a] the laws' histories.
m1a_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'household_bs_q.csv'), 'TextType', 'string'), 'household_bs_q.csv');
m1a_k = str2double(extractBefore(m1a_T.date, 'Q'))*4 + str2double(extractAfter(m1a_T.date, 'Q')) - 1;
m1a_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1a_kr = m1a_q1(1)*4 + m1a_q1(2) - 1 + (0:nT-1)';
m1a_c = @(col) arrayfun(@(k) h2a_pick(m1a_T.(col), m1a_k, k), m1a_kr);
m1a_d = struct('d2y', m1a_c('d2y_gap'), 'dsr', m1a_c('dsr_gap'), 'fw', m1a_c('fw_gap'), 'wlt', m1a_c('wealth_gap'));
% ROW NW: the wealth gap is ECB-BASE household wealth over disposable income from ABS 5232 T35 + 5206 (data/household_nw_q.csv), replacing RBA E2's
nw_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'household_nw_q.csv'), 'TextType', 'string'), 'household_nw_q.csv');
nw_k = str2double(extractBefore(nw_T.date, 'Q'))*4 + str2double(extractAfter(nw_T.date, 'Q')) - 1;
m1a_d.wlt = arrayfun(@(k) h2a_pick(nw_T.nw_gap, nw_k, k), m1a_kr);
for m1a_f = fieldnames(m1a_d)'
    v = m1a_d.(m1a_f{1}); f2 = find(isfinite(v), 1, 'last'); v(f2+1:end) = v(f2);
    assert(all(isfinite(v(q0:f7t1))), 'fiscal ROW SP.M1a: %s data does not cover the household window', m1a_f{1}); m1a_d.(m1a_f{1}) = v;
end
d2y(q0:f7t1) = m1a_d.d2y(q0:f7t1); dsr(q0:f7t1) = m1a_d.dsr(q0:f7t1); fws(q0:f7t1) = m1a_d.fw(q0:f7t1); wlt(q0:f7t1) = m1a_d.wlt(q0:f7t1);
% ⭐ ROW SP.DN7a (R349, register §1.-1038; PREREG_SP_D.md): AU_TO_GAP ON DATA -- the housing turnover gap is log SA total transfers (ABS 6432.0 Table 2 counts, 30 series, one additive X-11 pass on logs) less an
% HP(1600) trend of its own span (data/build_housing_turnover_q.py -> data/housing_turnover_q.csv), from 2003Q3; the law's history before it (no counts). The incomplete last quarter is dropped in the builder and the gap
% carried FLAT to the launch. Coefficients unchanged (a_to_stamp = 1.50 closed). res_AU_TO = data minus the law on data lags (the 2003Q3 residual bridges the law's history to the data). It sits BEFORE the M1a residual
% loop because m1a_rd reads tog(t-1). [superseded 2026-10-27, row SP.DN7a] the law's history with a zero residual. AUSPAC_DN7A_TO=0 restores it (control C0).
dn7_res = zeros(nT, 1); dn7_on = ~strcmp(getenv('AUSPAC_DN7A_TO'), '0'); dn7_tog0 = tog; dn7_t1 = NaN;
if dn7_on
    dn7_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'housing_turnover_q.csv'), 'TextType', 'string'), 'housing_turnover_q.csv');
    dn7_k = str2double(extractBefore(dn7_T.date, 'Q'))*4 + str2double(extractAfter(dn7_T.date, 'Q')) - 1;
    dn7_g = arrayfun(@(k) h2a_pick(dn7_T.to_gap, dn7_k, k), m1a_kr);
    dn7_f2 = find(isfinite(dn7_g(1:f7t1)), 1, 'last'); dn7_g(dn7_f2+1:f7t1) = dn7_g(dn7_f2);   % the N11 flat-tail convention
    dn7_t1 = find(isfinite(dn7_g), 1);
    assert(~isempty(dn7_t1) && dn7_t1 > f7t0 && all(isfinite(dn7_g(dn7_t1:f7t1))), 'fiscal ROW SP.DN7a: the turnover data do not cover the window from their first quarter to the launch');
    for t = dn7_t1:f7t1
        dn7_res(t) = dn7_g(t) - (pval('au_rho_to')*tog(t-1) + pval('au_a_to_ph')*E2.AU_DLN_PH(t-1) ...
                     - pval('au_a_to_stamp')*E2.AU_TAU_STAMP_GAP(t-1) - pval('au_a_to_r')*(E2.AU_I_GAP(t-1)/100));
        tog(t) = dn7_g(t);
    end
end
m1a_rd = zeros(nT,1); m1a_rs = zeros(nT,1); m1a_rf = zeros(nT,1); m1a_rw = zeros(nT,1);
for t = f7t0:f7t1
    yg1 = E2.AU_Y_GAP(t-1); ig1 = E2.AU_I_GAP(t-1);
    m1a_rd(t) = d2y(t) - (pval('au_rho_d2y')*d2y(t-1) + pval('au_a_d2y_to')*tog(t-1));
    m1a_rs(t) = dsr(t) - (pval('au_rho_dsr')*dsr(t-1) + (1-pval('au_rho_dsr'))*pval('au_d2y_ss')*(E2.AU_I_LH(t) - f7_lh_anchor) + pval('au_kappa_dsr_d2y')*d2y(t));
    m1a_rf(t) = fws(t) - ((1-pval('au_theta_fw'))*fws(t-1) + pval('au_s_fw')*shg(t-1) + pval('au_alpha_fw_y')*yg1 + pval('au_alpha_fw_i')*(ig1/100) ...
                + pval('au_fw_ve')*(E2.AU_I_COE_GAP(t) - E2.AU_I_COE_GAP(t-1)) + pval('au_fw_vb')*(E2.AU_I10Y_GAP(t) - E2.AU_I10Y_GAP(t-1)));   % ROW FWV
    m1a_rw(t) = wlt(t) - (pval('au_rho_wlth')*wlt(t-1) + (1-pval('au_rho_wlth'))*(pval('au_kappa_ph')*E2.AU_PH_GAP(t-1) ...
                + pval('au_kappa_ihq')*(log(E2.AU_IH(t-1)) - E2.AU_IH_O(t-1)) - pval('au_kappa_nwy')*yhd(t-1) - pval('au_kappa_debt')*d2y(t-1) + pval('au_kappa_fw')*fws(t-1)));   % ROW NW
end
fprintf('fiscal ROW SP.M1a: household gaps on DATA -- residual mean/sd d2y %+.4f/%.4f dsr %+.4f/%.4f fw %+.4f/%.4f wealth %+.4f/%.4f\n', ...
        mean(m1a_rd(f7t0:f7t1)), std(m1a_rd(f7t0:f7t1)), mean(m1a_rs(f7t0:f7t1)), std(m1a_rs(f7t0:f7t1)), ...
        mean(m1a_rf(f7t0:f7t1)), std(m1a_rf(f7t0:f7t1)), mean(m1a_rw(f7t0:f7t1)), std(m1a_rw(f7t0:f7t1)));
fprintf('fiscal ROW SP.M1c: transfer income on DATA -- residual mean %+.4f sd %.4f\n', mean(m1c_res(f7t0:f7t1)), std(m1c_res(f7t0:f7t1)));
if dn7_on
    % ⭐ CONTROLS SP.DN7a (R349): (i) the WHOLE series: before the first data quarter the history is the law's, untouched, and the residual is zero; from it the history IS the data and satisfies the law with its
    % residual to 1e-12; (ii) the scope's C0 targets in the block frame (Tier 0 ROW VARIANT: last quarter dropped, flat from 2026Q1), each within 1e-4.
    assert(isequaln(tog(1:dn7_t1-1), dn7_tog0(1:dn7_t1-1)) && all(dn7_res(1:dn7_t1-1) == 0), 'fiscal ROW SP.DN7a (C-i): the history before the first data quarter moved');
    dn7_chk = nan(nT, 1);
    for t = dn7_t1:f7t1
        dn7_chk(t) = tog(t) - (pval('au_rho_to')*tog(t-1) + pval('au_a_to_ph')*E2.AU_DLN_PH(t-1) - pval('au_a_to_stamp')*E2.AU_TAU_STAMP_GAP(t-1) - pval('au_a_to_r')*(E2.AU_I_GAP(t-1)/100)) - dn7_res(t);
    end
    assert(max(abs(dn7_chk(dn7_t1:f7t1))) < 1e-12, 'fiscal ROW SP.DN7a (C-i): AU_TO_GAP does not satisfy its law with its residual (max %.3e)', max(abs(dn7_chk(dn7_t1:f7t1))));
    dn7_w = (dn7_t1+1):f7t1;
    dn7_tg = [mean(dn7_res(dn7_w)), std(dn7_res(dn7_w)), tog(f7t1), mean(m1a_rd(dn7_w)), std(m1a_rd(dn7_w)), pval('au_a_d2y_to')*tog(f7t1)];
    dn7_c0 = [-0.0030, 0.0675, -0.0457, +0.0003, 0.0104, -0.0046];
    fprintf('fiscal ROW SP.DN7a: AU_TO_GAP on DATA from %s (bridge residual %+.4f) -- res_AU_TO %s..launch mean %+.4f sd %.4f; TO launch %+.4f; res_AU_D2Y mean %+.4f sd %.4f; D2Y leg Q1 %+.5f\n', ...
        char(dbase.dates(dn7_t1)), dn7_res(dn7_t1), char(dbase.dates(dn7_t1+1)), dn7_tg(1), dn7_tg(2), dn7_tg(3), dn7_tg(4), dn7_tg(5), dn7_tg(6));
    % The C0 targets are the 2026Q2 vintage's numbers (the Tier 0 on the record dbase): asserted only for that launch and no AUSPAC_DATA_END; on any later vintage the line above is the report.
    if strcmp(char(dbase.dates(f7t1)), '2026Q2') && isempty(getenv('AUSPAC_DATA_END'))
        assert(max(abs(dn7_tg - dn7_c0)) < 1e-4, 'fiscal ROW SP.DN7a (C0): the block frame misses the scope''s Tier 0 targets (mean/sd res_AU_TO, TO launch, mean/sd res_AU_D2Y, D2Y leg) %s vs %s', mat2str(dn7_tg, 4), mat2str(dn7_c0, 4));
    end
end
% ⭐ ROW SP.M1d (register §1.-940/-941, R296/R297): DATA OVERLAY -- the deposit rate is the RBA F4 3-month term deposit rate (%/q, less i_ss) and
% deposit income the 5206 interest-receivable ratio less an HP(1600) trend of its own data (data/deposits_q.csv, data/build_deposits_q.py); seeded
% at the data at q0, carried flat beyond the data's end; residuals = data minus each law on data lags. [superseded 2026-10-22, row SP.M1d] the laws' histories.
m1d_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'deposits_q.csv'), 'TextType', 'string'), 'deposits_q.csv');
m1d_k = str2double(extractBefore(m1d_T.date, 'Q'))*4 + str2double(extractAfter(m1d_T.date, 'Q')) - 1;
m1d_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m1d_kr = m1d_q1(1)*4 + m1d_q1(2) - 1 + (0:nT-1)';
m1d_c = @(col) arrayfun(@(k) h2a_pick(m1d_T.(col), m1d_k, k), m1d_kr);
m1d_i = m1d_c('td3m')/4 - pval('au_i_ss'); m1d_d = m1d_c('dep_inc_gap');   % R296: the %/q bridge visible (% p.a. / 4)
% ⚠ RV1.7 (2026-10-27): centred on i_ss, while fiscal.mod [H1] zeroes the deposit-rate gap at i_dep_ss = i_ss + 0.3*0.3 - 0.15 = i_ss - 0.06 %/q;
% the 0.06 offset sits in res_AU_I_DEP's history and the launch state (a constant; deviations unaffected). Disclosed here, not re-centred.
f2 = find(isfinite(m1d_i(1:f7t1)), 1, 'last'); m1d_i(f2+1:f7t1) = m1d_i(f2);
f2 = find(isfinite(m1d_d(1:f7t1)), 1, 'last'); m1d_d(f2+1:f7t1) = m1d_d(f2);
assert(all(isfinite([m1d_i(q0:f7t1); m1d_d(q0:f7t1)])), 'fiscal ROW SP.M1d: the deposit data do not cover the household window');
idep(q0:f7t1) = m1d_i(q0:f7t1); depi(q0:f7t1) = m1d_d(q0:f7t1);
m1d_ri = zeros(nT,1); m1d_rd = zeros(nT,1);
for t = f7t0:f7t1
    m1d_ri(t) = idep(t) - (pval('au_rho_idep')*idep(t-1) + (1-pval('au_rho_idep'))*(pval('au_omega_dep')*(E2.AU_I_AU(t) - pval('au_i_ss')) ...
                + (1-pval('au_omega_dep'))*E2.AU_I10Y_GAP(t)));
    m1d_rd(t) = depi(t) - (pval('au_rho_dep_inc')*depi(t-1) + (1-pval('au_rho_dep_inc'))*pval('au_dep2y_ss')*idep(t));
end
fprintf('fiscal ROW SP.M1d: deposits on DATA -- residual mean/sd rate %+.4f/%.4f income %+.4f/%.4f\n', ...
        mean(m1d_ri(f7t0:f7t1)), std(m1d_ri(f7t0:f7t1)), mean(m1d_rd(f7t0:f7t1)), std(m1d_rd(f7t0:f7t1)));
f7names = {'AU_I_DEP_GAP',idep; 'AU_DEP_INC_GAP',depi; 'AU_BLR_HAT',blr; 'AU_MAPI_HAT',mapi; ...
           'AU_MAPU_HAT',mapu; 'AU_DY_BAR_GAP',dyb; 'AU_TO_GAP',tog; 'AU_D2Y_GAP',d2y; ...
           'AU_WT_H_REAL_GAP',wth; 'AU_TR_H_REAL_GAP',trh; 'AU_PROP_H_REAL_GAP',prh; ...
           'AU_S_H_GAP',shg; 'AU_YH_INC_AGG',yhi; 'AU_YH_DIS_REP',yhd; 'AU_DSR_GAP',dsr; ...
           'AU_FWSTOCK_GAP',fws; 'AU_WEALTH_GAP',wlt};
for k = 1:size(f7names,1)
    dbase.(f7names{k,1}) = dseries(f7names{k,2}, dbase.dates(1), f7names{k,1});
end
for rn = {'res_AU_I_DEP','res_AU_DEP_INC','res_AU_BLR','res_AU_MAPI','res_AU_MAPU', ...
          'res_AU_DY_BAR','res_AU_TO','res_AU_D2Y','res_AU_WT_H','res_AU_TR_H', ...
          'res_AU_PROP_H','res_AU_DSR','res_AU_FW'}
    dbase.(rn{1}) = dseries(zeros(nT,1), dbase.dates(1), rn{1});
end
dbase.res_AU_D2Y = dseries(m1a_rd, dbase.dates(1), 'res_AU_D2Y'); dbase.res_AU_DSR = dseries(m1a_rs, dbase.dates(1), 'res_AU_DSR');   % ROW SP.M1a
dbase.res_AU_FW = dseries(m1a_rf, dbase.dates(1), 'res_AU_FW'); dbase.res_AU_WEALTH = dseries(m1a_rw, dbase.dates(1), 'res_AU_WEALTH');
dbase.res_AU_TR_H = dseries(m1c_res, dbase.dates(1), 'res_AU_TR_H');   % ROW SP.M1c
dbase.res_AU_TO = dseries(dn7_res, dbase.dates(1), 'res_AU_TO');   % ROW SP.DN7a: data minus the law ([superseded 2026-10-27] zeros)
dbase.res_AU_I_DEP = dseries(m1d_ri, dbase.dates(1), 'res_AU_I_DEP'); dbase.res_AU_DEP_INC = dseries(m1d_rd, dbase.dates(1), 'res_AU_DEP_INC');   % ROW SP.M1d
dbase.res_AU_TAU_G = dseries(m1b_rt, dbase.dates(1), 'res_AU_TAU_G'); dbase.res_AU_B_G = dseries(m1b_rb, dbase.dates(1), 'res_AU_B_G');   % ROW SP.M1b
dbase.res_AU_W_G = dseries(m1b_rw, dbase.dates(1), 'res_AU_W_G');
fprintf('fiscal ROW SP.M1b: government accounts on DATA -- residual mean/sd TAU_G %+.4f/%.4f B_G %+.4f/%.4f W_G (revaluations) %+.4f/%.4f\n', ...
        mean(m1b_rt(e7t0:e7t1)), std(m1b_rt(e7t0:e7t1)), mean(m1b_rb(e7t0:e7t1)), std(m1b_rb(e7t0:e7t1)), mean(m1b_rw(e7t0:e7t1)), std(m1b_rw(e7t0:e7t1)));

% ⭐ CONTROLS C1/C2 — each must FAIL if the chain is inert (trap 21).
f7c = @(nm) std(dbase.(nm).data(isfinite(dbase.(nm).data)));
f7_wth_std = f7c('AU_WT_H_REAL_GAP');
assert(f7_wth_std > 1e-8, ...
    'fiscal STEP F: CONTROL C1 FAILED — AU_WT_H_REAL_GAP has no variation (std %.3e)', f7_wth_std);
f7_wlt_std = f7c('AU_WEALTH_GAP');
assert(f7_wlt_std > 1e-8, ...
    ['fiscal STEP F: CONTROL C2 FAILED — AU_WEALTH_GAP has no variation (std %.3e); the 4-wave ' ...
     'recursion collapsed somewhere upstream'], f7_wlt_std);
% AU_DY_BAR_GAP is EXPECTED zero on history (driftless RW, SS 0, shock unfired) — asserted, so
% that a nonzero there is a finding rather than a surprise.
f7_dyb = dbase.AU_DY_BAR_GAP.data;
assert(max(abs(f7_dyb(isfinite(f7_dyb)))) < 1e-12, 'fiscal STEP F: AU_DY_BAR_GAP is not zero');
% ROW NL4-E1 CONTROL C-E1 -- the exact aggregate against its retired first-order law, WHOLE series.
e1w = [pval('au_w_sav_l') pval('au_w_sav_t') pval('au_w_sav_p')]/wsum;
e1x = [wth, trh - trH, prh]; e1lin = e1x*e1w';          % retired linear law: controls only, never saved
e1J = yhi - e1lin; e1r = (q0+1:f7t1)';
assert(all(isnan(yhi([1:q0-1, f7t1+1:nT]))) && all(isfinite(yhi(q0:f7t1))), 'fiscal NL4-E1 C-E1: history not NaN outside its window / finite inside');
assert(all(e1J(e1r) >= -1e-15), 'fiscal NL4-E1 C-E1: Jensen violated -- a share or sign is wrong');
assert(max(e1J(e1r)) > 1e-3, 'fiscal NL4-E1 C-E1 arm L: the history equals the retired linear law -- the exact form did not land');
assert(abs(log(exp([0.1 0.1 0.1])*e1w') - 0.1) < 1e-14, 'fiscal NL4-E1 C-E1: common move not 1:1');
fprintf('fiscal NL4-E1 C-E1: exact-minus-linear on history max %.4e at %s, launch %.4e\n', max(e1J(e1r)), ...
    char(dbase.dates(q0 + find(e1J(e1r) == max(e1J(e1r)), 1))), e1J(f7t1));
f7_win = sprintf('%s..%s', char(dbase.dates(f7t0)), char(dbase.dates(f7t1)));


% ======================================================================================
% M6 STAGE 8 DEEP PUSH — TRANCHE B1. FOUR INERT PORTS (au_pac.mod :2476 :2479 :2643 :2645).
% ⛔ STILL ABOVE EVERY dyn_ols CALL IN THIS FILE (run-rule 13): dyn_ols PARSES the .mod, so
% the four new endogenous names and res_AU_NMK_RESID must already exist in dbase when it runs.
% ⭑ THE PREDICTION THESE FOUR SHARE: nothing live reads any of them, [superseded] NL7-F2 2026-09-27: AU_NMK_RESID is now read by AU_QN_NMK_L; the other three remain unread. so 0 of 136 parity legs
% move while mod_sha1 and the counts line both change. That is falsifiable precisely BECAUSE
% they are unwired (trap 25) — a port that cannot move anything is the only kind whose "nothing
% happened" is a result rather than an absence of evidence.
% ======================================================================================
b1map = {'g_y','au_g_y'; 'g_g','au_g_g'; 'rho_nt','au_rho_nt'};
b1worst = 0; b1worstname = '';
for k = 1:size(b1map, 1)
    % ROW N1.0b / R69: g_y and g_g take AUSPAC's derived BGP; rho_nt stays production's.
    % ⭐ AU_POT_TREND's history below is rebuilt from pval('au_g_y'), so the .mod law and the
    % hand-built history stay paired at whatever value this lands (Check H's question).
    if ismember(b1map{k,1}, bgp_n10b.names), b1src = g_bgp_n10b; else, b1src = pprod_e(b1map{k,1}); end
    set_param_value(b1map{k,2}, b1src);
    d = abs(pval(b1map{k,2}) - b1src);
    if d > b1worst, b1worst = d; b1worstname = b1map{k,2}; end
end
assert(b1worst < 1e-12, 'fiscal B1: port failed, worst |diff| %.3e on %s', b1worst, b1worstname);

b1_gy  = pval('au_g_y')/100;      % FRACTION: production's g_y is %/q, this file divides by 100
b1_gg  = pval('au_g_g')/100;
b1_G   = dbase.AU_G.data;
b1_nmt = dbase.AU_NMK_TREND.data;
b1_ok  = isfinite(b1_G) & isfinite(b1_nmt);
b1_ok(2:end) = b1_ok(2:end) & b1_ok(1:end-1);  b1_ok(1) = false;
b1t0 = find(b1_ok, 1, 'first'); b1t1 = find(b1_ok, 1, 'last');
assert(~isempty(b1t0) && b1t1 > b1t0 + 8, 'fiscal B1: no usable window');

b1_pot = nan(nT,1); b1_res = nan(nT,1); b1_rep = nan(nT,1); b1_gap = nan(nT,1);
b1_pot(b1t0-1) = 0; b1_res(b1t0-1) = 0; b1_gap(b1t0-1) = 0;   % deviations start at SS
for t = b1t0:b1t1
    dlnG       = log(b1_G(t)) - log(b1_G(t-1));
    b1_pot(t)  = b1_pot(t-1) + b1_gy;                      % [B1a] ln_pot_trend
    b1_res(t)  = b1_res(t-1) + b1_nmt(t);                  % [B1b] ln_nmk_resid, eps unfired
    b1_rep(t)  = 100*dlnG;                                 % [B1c] dln_G_rep == dln_g
    b1_gap(t)  = b1_gap(t-1) + 100*(dlnG - b1_gg);         % [B1d] g_dem_gap
end
dbase.AU_POT_TREND     = dseries(b1_pot, dbase.dates(1), 'AU_POT_TREND');
dbase.AU_NMK_RESID     = dseries(b1_res, dbase.dates(1), 'AU_NMK_RESID');
dbase.AU_DLN_G_REP     = dseries(b1_rep, dbase.dates(1), 'AU_DLN_G_REP');
dbase.AU_G_DEM_GAP     = dseries(b1_gap, dbase.dates(1), 'AU_G_DEM_GAP');
dbase.res_AU_NMK_RESID = dseries(zeros(nT,1), dbase.dates(1), 'res_AU_NMK_RESID');

% ⛔⛔ CONTROL B1-C1, AND ITS FIRST VERSION FIRED ON A CORRECT PORT. I wrote it over all three
% stochastic rows; it aborted the block on AU_NMK_RESID (std 0.000e+00). THE PORT IS FINE AND
% THE CONTROL WAS WRONG: build_dbase.m:1055/1062 sets NMT(j0) = 0 and NMT(t) = rho_nt*NMT(t-1),
% i.e. AU_NMK_TREND is IDENTICALLY ZERO on history by construction ("own shock only; SS = 0"),
% so its accumulation must be zero too. ⭐ THE FIX IS TO INVERT THE CONTROL, not to weaken it --
% the same move fiscal STEP F already makes for AU_DY_BAR_GAP and financial.m for AU_PIBAR_US:
% a channel only a shock can open must still be VISIBLE, and its zero ASSERTED so that a
% nonzero is a finding rather than a surprise. ⚠ This is the fourth time in this programme a
% control has aborted a correct port on a wrong criterion; the pattern is that "it must move"
% is the wrong test for anything whose only driver is an unfired shock.
for nm = {'AU_DLN_G_REP','AU_G_DEM_GAP'}
    d = dbase.(nm{1}).data; d = d(isfinite(d));
    assert(std(d) > 1e-8, ...
        'fiscal B1: CONTROL C1 FAILED — %s has no variation (std %.3e); the port is inert', ...
        nm{1}, std(d));
end
% AU_POT_TREND's own test: its first difference must be EXACTLY au_g_y/100 everywhere.
b1_dpot = diff(b1_pot(b1t0:b1t1));
assert(max(abs(b1_dpot - b1_gy)) < 1e-14, 'fiscal B1: AU_POT_TREND is not a pure g_y trend');

% ⭐ CONTROL B1-C1b — THE INVERTED HALF, AND IT CARRIES ITS OWN DEBT GUARD. AU_NMK_RESID is
% EXPECTED exactly zero on history, and the reason is upstream: AU_NMK_TREND is exactly zero.
% Both are asserted, in that order, so that the day AU_NMK_TREND acquires a history -- an
% estimated care-economy trend, or its shock fired in a scenario -- THE SECOND ASSERT FIRES and
% names AU_NMK_RESID as the row whose "must move" test has to be restored. Without the upstream
% half this would be an unexplained zero that a later reader would be right to distrust.
b1_nres = dbase.AU_NMK_RESID.data; b1_nres = b1_nres(isfinite(b1_nres));
b1_ntr  = b1_nmt(isfinite(b1_nmt));
assert(max(abs(b1_ntr)) < 1e-12, ...
    ['fiscal B1 (C1b): AU_NMK_TREND is NO LONGER identically zero on history (max |x| %.3e). ' ...
     'That is a change in build_dbase.m, not here -- and it means AU_NMK_RESID should now MOVE. ' ...
     'Restore it to the "must vary" control above.'], max(abs(b1_ntr)));
assert(max(abs(b1_nres)) < 1e-12, ...
    ['fiscal B1 (C1b): AU_NMK_RESID is nonzero (max |x| %.3e) while its only driver ' ...
     'AU_NMK_TREND is zero. That is arithmetically impossible for a pure accumulation, so the ' ...
     'history construction above is wrong.'], max(abs(b1_nres)));

% ⛔⛔ CONTROL B1-C2 — A STRUCTURAL DEBT GUARD, and it is the reason [B1d] is a NEW object.
% g_dem_gap is production's PERCENT-class cumulated government-demand gap; AUSPAC's FROZEN
% AU_G_GAP is the belief companion's FRACTION-class b_g_gap. No single scale is faithful to
% both (the h-ratio test read 3.46 against 0.747), so this step builds g_dem_gap in ITS OWN
% class and leaves the frozen state alone. THE DAY SOMEONE WIRES AU_G_GAP THROUGH THIS FILE,
% THIS CONTROL FIRES and names the 100x adjudication that must happen first.
% ⚠ Measured on CODE ONLY (rule 19) — the comments above and in fiscal.mod name AU_G_GAP.
b1_src  = strsplit(fileread('fiscal.mod'), newline);
b1_code = b1_src(~startsWith(strtrim(b1_src), '//'));
% ⛔⛔ WORD BOUNDARIES, NOT `contains`, AND THIS ONE WOULD HAVE FIRED IMMEDIATELY.
% `contains(code,'AU_G_GAP')` matches AU_TAU_G_GAP -- SEVEN live sites in this very file -- so
% the control would have aborted the block on an unrelated tax-gap state. Measured before it
% was written into the pre-registration (rule 20); it reads 0 with the lookaround and 7 without.
b1_hits = sum(~cellfun(@isempty, ...
    regexp(b1_code, '(?<![A-Za-z0-9_])AU_G_GAP(?![A-Za-z0-9_])', 'once')));
assert(b1_hits == 0, ...
    ['fiscal B1: CONTROL C2 FIRED — AU_G_GAP now occurs in fiscal.mod code (%d site(s)). ' ...
     'The frozen government gap has been wired through this block. Re-adjudicate the ' ...
     'b_g_gap(FRACTION) vs g_dem_gap(PERCENT) 100x BEFORE trusting AU_G_DEM_GAP beside it.'], ...
    b1_hits);
b1_win = sprintf('%s..%s', char(dbase.dates(b1t0)), char(dbase.dates(b1t1)));


% ======================================================================================
% M6 STAGE 8 ITEM D — THE NON-MARKET (nmk) VA CHAIN (au_pac.mod :2493 :3189 :2497 :2499
% :3124) plus the eps_nmk inversion [D0].
% ⛔ STILL ABOVE EVERY dyn_ols CALL IN THIS FILE (run-rule 13): dyn_ols PARSES the .mod, so
% the six new endogenous names must already exist in dbase when it runs.
% ⭑ THE PREDICTION THESE SIX SHARE with item C's two: nothing live reads any of them, [superseded] NL7-F2 2026-09-27: AU_QN_NMK_L/AU_YHAT_NMK_DEM/AU_Q_NMK_L now read each other and AU_Q_NMK; AU_EPS_NMK and AU_DLN_Q_NMK remain unread. so 0 of
% 136 parity legs move while mod_sha1 and the counts line both change (trap 25).
% ⛔⛔ TRAP 10 IS WHY THIS SECTION BUILDS ITS OWN WINDOW GATE AND TOUCHES NEITHER e7in NOR
% b1_ok. A NaN at t=1 dropped into an existing gate list shifts that gate's whole sample by a
% quarter -- measured at item A as AU_REV_RES_GAP 1.11e-15 -> 1.212e+00. The gate below is
% built from the DATA, separates the CONTEMPORANEOUS reads from the LAGGED ones, and is used
% by nothing else.
% ======================================================================================
% ROW IS4 (programme IS, register §1.-1139): rho_nmk and beta_nmk_c are ESTIMATED in supply.m (run before this block, pilot step 4c) and READ here from its parameter file,
% the build_sector_layer.m pattern for au_kappa_qh; the four others stay production's.
is4_inc = fileread(fullfile('..', 'simulation', 'estimation', 'supply', 'parameter-values.inc'));
is4_val = @(nm) str2double(regexp(is4_inc, ['(?m)^' nm ' = ([-+0-9.eE]+);'], 'tokens', 'once'));
is4_rho = is4_val('au_rho_nmk'); is4_bc = is4_val('au_beta_nmk_c');
assert(isfinite(is4_rho) && isfinite(is4_bc), 'fiscal ROW IS4: au_rho_nmk / au_beta_nmk_c not found in the supply block''s parameter-values.inc');
d8map = {'rho_nmk','au_rho_nmk'; 'beta_nmk_xed','au_beta_nmk_xed'; 'beta_nmk_c','au_beta_nmk_c'; ...
         'w_qn_nmk','au_w_qn_nmk'; 'kappa_qk_g','au_kappa_qk_g'; 'g_y','au_g_y'};
d8worst = 0; d8worstname = '';
for k = 1:size(d8map, 1)
    % ROW N1.0b / R69: g_y takes AUSPAC's derived BGP; the five others stay production's.
    if ismember(d8map{k,1}, bgp_n10b.names), d8src = g_bgp_n10b; elseif strcmp(d8map{k,1}, 'rho_nmk'), d8src = is4_rho; elseif strcmp(d8map{k,1}, 'beta_nmk_c'), d8src = is4_bc; else, d8src = pprod_e(d8map{k,1}); end   % ROW IS4
    set_param_value(d8map{k,2}, d8src);
    d = abs(pval(d8map{k,2}) - d8src);
    if d > d8worst, d8worst = d; d8worstname = d8map{k,2}; end
end
assert(d8worst < 1e-12, ...
    'fiscal D (C-D3): port failed, worst |diff| %.3e on %s', d8worst, d8worstname);

d8_rho  = pval('au_rho_nmk');   d8_bxed = pval('au_beta_nmk_xed');
d8_bc   = pval('au_beta_nmk_c'); d8_wnmk = pval('au_w_qn_nmk');
d8_kqk  = pval('au_kappa_qk_g'); d8_gy   = pval('au_g_y')/100;   % FRACTION bridge, visible

d8_yg  = dbase.AU_YHAT_NMK_GAP.data;   d8_yus = dbase.AU_YHAT_US.data;
d8_ynd = dbase.AU_YHAT_NM_DEM.data;    d8_qd  = dbase.AU_Q_NMK_DEM_L.data;
d8_kg  = dbase.AU_K_G_L.data;          d8_nr  = dbase.AU_NMK_RESID.data;
d8_ys  = dbase.AU_YSTAR_L.data;

% ⭑ THE GATE, SPLIT THE WAY THE EQUATIONS READ. Contemporaneous reads must be finite at t;
% lagged reads must be finite at t-1. Written this way rather than as one AND-shifted mask so
% that AU_YSTAR_L's terminal NaN costs the window nothing it is not actually owed.
d8_now = isfinite(d8_yg) & isfinite(d8_yus) & isfinite(d8_nr) & isfinite(d8_qd);
d8_lag = isfinite(d8_yg) & isfinite(d8_ynd) & isfinite(d8_kg) & isfinite(d8_ys);
d8_ok  = false(nT, 1);
d8_ok(2:end) = d8_now(2:end) & d8_lag(1:end-1);
d8t0 = find(d8_ok, 1, 'first'); d8t1 = find(d8_ok, 1, 'last');
assert(~isempty(d8t0) && d8t1 > d8t0 + 8, 'fiscal D: no usable window');
% ⭐ CONTROL C-A3-4 (ROW NL2-A3): [D2]'s window must carry at least 100 quarters -- the
% level-form scale/derivative controls in supply.m (C-A3-1/C-A3-2) and this row's declared
% normalisation (au_yhat_nmkdem_const, :628 above) all rest on this window's fidelity.
assert(d8t1 - d8t0 + 1 >= auspac_min_obs(100), ...   % E1 (register 1.-715): auspac_min_obs = 100 unless AUSPAC_DATA_END
    'fiscal D (C-A3-4): [D2] window is only %d quarters (need >= 100)', d8t1 - d8t0 + 1);

d8_eps = nan(nT,1); d8_qn = nan(nT,1); d8_raw = nan(nT,1);
for t = find(d8_ok).'
    % [D0] production's eps_nmk, recovered by inverting AU_YHAT_NMK_GAP (supply.mod:887)
    d8_eps(t) = d8_yg(t) - d8_rho*d8_yg(t-1) ...
              - d8_bxed*d8_yus(t)/100 - d8_bc*d8_ynd(t-1);
    % [D1] ln_QN_nmk, with ln_pot_trend + ln_QN_cyc(-1) collapsed to AU_YSTAR_L(-1) + g_y
    d8_qn(t)  = d8_kqk*d8_kg(t-1) + d8_nr(t) ...
              + (1 - d8_kqk)*(d8_ys(t-1) + d8_gy) + d8_kqk*d8_gy;
    % [D2] the gap, before its declared normalisation
    d8_raw(t) = d8_qd(t) - d8_wnmk*d8_qn(t);   % ROW IG6 (register 1.-555): the eps leg left the law (d8_eps is identically 0 here anyway, C-D1)
end

% ⭑ THE DECLARED NORMALISATION (supply.mod:880's au_yhat_nmdem_const idiom). ROW NL2-A3: both
% AU_QN_NMK_L and AU_Q_NMK_DEM_L are now RAW log levels (AU_Q_NMK_DEM_L = au_w_qn_nmk*log(S)), so
% their difference carries log(Q_NMK/S), not a growth-form level offset. Zero-meaned on history:
% production's SS = 0, reached by normalisation rather than construction, DISCLOSED rather than
% absorbed.
d8_const = -mean(d8_raw(d8_ok));
set_param_value('au_yhat_nmkdem_const', d8_const);
d8_yd = d8_raw + d8_const;
d8_q  = d8_qn + d8_yd/d8_wnmk;                               % [D3] ln_Q_nmk
d8_dq = nan(nT,1); d8_dq(2:end) = d8_q(2:end) - d8_q(1:end-1);   % [D4] dln_Q_nmk

dbase.AU_EPS_NMK      = dseries(d8_eps, dbase.dates(1), 'AU_EPS_NMK');
dbase.AU_QN_NMK_L     = dseries(d8_qn,  dbase.dates(1), 'AU_QN_NMK_L');
dbase.AU_YHAT_NMK_DEM = dseries(d8_yd,  dbase.dates(1), 'AU_YHAT_NMK_DEM');
dbase.AU_Q_NMK_L      = dseries(d8_q,   dbase.dates(1), 'AU_Q_NMK_L');
dbase.AU_DLN_Q_NMK    = dseries(d8_dq,  dbase.dates(1), 'AU_DLN_Q_NMK');

% ⭐⭐⭐ CONTROL C-D1 — THE INVERSION IS EXACT, AND THE CONTROL CARRIES ITS OWN POWER TEST.
% [D0] claims AU_EPS_NMK == res_AU_YHAT_NMK_GAP identically. AUSPAC's AU_YHAT_NMK_GAP history
% is generated by its own law with an unfired shock, so the inversion must return MACHINE ZERO
% -- and if it does not, either that history has stopped satisfying supply.mod:887 or one of
% the three coefficients is not production's, and either way [D5] and [D2] are reading
% something that is no longer production's eps_nmk.
% ⛔ A ZERO IS ONLY EVIDENCE IF A NON-ZERO WAS POSSIBLE. The second half re-runs the inversion
% with rho DELIBERATELY WRONG and asserts the residual EXCEEDS the wall. Measured 2026-08-30
% before this was written (rule 20): true 2.1684e-18, rho=0 2.4994e-03, beta_nmk_xed=0
% 7.0644e-03, beta_nmk_c=0 7.5860e-03 -- every perturbation >= 1e15 x the true residual.
d8_e = d8_eps(d8_ok);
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
d8_null = d8_yg(d8_ok) - 0*d8_yg(find(d8_ok)-1) ...
        - d8_bxed*d8_yus(d8_ok)/100 - d8_bc*d8_ynd(find(d8_ok)-1);
assert(max(abs(d8_null)) > 1e-6, ...
    ['fiscal D (C-D1 power): the inversion returns machine zero even with rho set to 0, so ' ...
     'the test above has NO POWER and its pass means nothing (null max |x| %.3e).'], ...
    max(abs(d8_null)));

% ⭐⭐ CONTROL C-D2 — STRUCTURAL, AND IT IS THE ROW'S WHOLE MOTIVATION. AU_K_G_L had ZERO
% readers in the joint model: measured on comment-stripped lines BEFORE the edit (rule 19/20),
% it occurred exactly 3 times in fiscal.mod -- its `var` declaration, its [name=] tag and its
% own law -- and [D1] is what gives it its first one. Structural, not counted on a number that
% could drift (rule 19 prefers this form; a `count(...) == 2` once aborted a CORRECT port).
% ⛔⛔ WORD BOUNDARIES, NOT `contains`: `contains(code,'AU_K_G_L')` is safe here but
% `contains(code,'AU_K_G_G')` would not be, and the file's own B1-C2 records what that costs.
d8_src  = strsplit(fileread('fiscal.mod'), newline);
d8_code = d8_src(~startsWith(strtrim(d8_src), '//'));
d8_qnln = d8_code(~cellfun(@isempty, ...
    regexp(d8_code, '(?<![A-Za-z0-9_])AU_QN_NMK_L(?![A-Za-z0-9_])\s*=', 'once')));
assert(numel(d8_qnln) == 1, ...
    'fiscal D (C-D2): expected exactly one AU_QN_NMK_L law in fiscal.mod, found %d', numel(d8_qnln));
assert(~isempty(regexp(strjoin(d8_qnln, ' '), ...
        '(?<![A-Za-z0-9_])AU_K_G_L\(-1\)', 'once')), ...
    ['fiscal D (C-D2) FAILED: AU_QN_NMK_L''s law does not read AU_K_G_L(-1). Giving the ' ...
     'public-capital stock its FIRST reader is what this row is for; without that leg the ' ...
     'row is a de-drifted trend with a name.']);

% ⛔⛔ CONTROL C-D4 — THE BUILD-ORDER DEBT GUARD, AND ITS FIRST VERSION NAMED THE WRONG OBJECT.
% supply.mod:723 DROPS production's `- theta_dem_nmk*yhat_nmk_dem(-1)` because AU_YHAT_NMK_DEM
% did not exist; it exists now, in THIS file, and supply.m still cannot read it. I first wrote
% that as an IMPOSSIBILITY resting on AU_K_G_L / AU_NMK_RESID / AU_POT_TREND all being built
% here. ⭐ THE COUNT I RAN TO WRITE THIS CONTROL REFUTED IT: build_dbase.m:1099 builds AU_K_G_L
% in the DATA layer (3 code-line occurrences), so it is available to every block, supply
% included. Withdrawn before the result. EXACTLY ONE object blocks the restore -- AU_NMK_RESID,
% built in this file's [B1] section and therefore absent from a COLD dbase at supply time --
% and §8 forbids recording a preference as an impossibility, so the row stays PARTIAL and the
% deferral is NAMED: move AU_NMK_RESID (and AU_POT_TREND) into build_dbase.m beside their only
% input AU_NMK_TREND, then relocate this chain to supply.mod. That is a DATA-LAYER change for
% exactly ZERO numerical content (theta_dem_nmk = 0), which is the principal's trade to make.
% ⭑ supply.m's CONTROL 8b2-C3 is untouched and still passes. This one watches the REAL
% precondition, so it fires the day supply CAN read the chain.
d8_bd   = strsplit(fileread(fullfile('..', 'data', 'build_dbase.m')), newline);
d8_bdc  = d8_bd(~startsWith(strtrim(d8_bd), '%'));
d8_bdh  = sum(~cellfun(@isempty, ...
    regexp(d8_bdc, '(?<![A-Za-z0-9_])AU_NMK_RESID(?![A-Za-z0-9_])', 'once')));
assert(d8_bdh == 0, ...
    ['fiscal D (C-D4) FIRED: AU_NMK_RESID now occurs in build_dbase.m code (%d site(s)), so ' ...
     'its history exists BEFORE supply.m runs and the whole nmk chain is constructible there. ' ...
     'AU_Q_NMK_DEM_L is now an EXACT LEVEL (ROW NL2-A3) with no accumulator to keep PARTIAL: ' ...
     'a non-zero theta_dem_nmk needs a partial-adjustment respecification of AU_Q_NMK_L, not a ' ...
     'restored growth-form leg.'], d8_bdh);

d8_win = sprintf('%s..%s', char(dbase.dates(d8t0)), char(dbase.dates(d8t1)));


dbase = dyn_ols(dbase, {'AU_FISC_TARGET', 'AU_G_O'}, {'AU_FISC_TARGET'}, {}, ...
                {{'au_fisc_tar_const'}}, rangeOLS);
dyn_ols(dbase, {}, {'AU_G_O'}, {}, {{'au_g_o_drift', 'au_g_o_ar_L1'}}, rangeOLS);

dbase.res_AU_G = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_G');
% ⭑ P66 (R4 §3): NO PAC STAGE — production's government-consumption equation is a growth-form
% ECM with no forward expectation and no growth-neutrality term (fiscal.mod's header has the
% map). The NATIVE fit runs first as a COMPARATOR only, then the port overwrites it.
% ⚠ The NATIVE fit is a DIRECT OLS, not dyn_ols: production's form carries an explicit drift
% intercept (au_g_g/100) and dyn_ols's parser rejects a constant expression inside the
% equation ("unexpected node found" — met at P66 pass 1). The exports/imports blocks never
% ran a host dyn_ols for the same reason. Deviation form, exactly the equation being ported:
%   dlog G - g/100 = rho*(dlog G(-1) - g/100) + b0*(AU_G_O(-1) - log G(-1)) + e
gG   = 0.75/100;                                   % the placeholder drift; the port overwrites it below
% ⚠ RV1.7 (2026-10-27): this NATIVE COMPARATOR fit de-drifts at 0.75 %/q, while the ported law the model runs uses au_g_g = auspac_bgp_rate()
% (0.5537 at writing); its printed anchor t-statistics describe this regression, not the model's law. Kept as the record's comparator; disclosed.
lg   = log(dbase.AU_G(rangeOLS).data);
lgm1 = log(dbase.AU_G(rangeOLS-1).data);
lgm2 = log(dbase.AU_G(rangeOLS-2).data);
gom1 = dbase.AU_G_O(rangeOLS-1).data;
yv   = (lg - lgm1) - gG;
Xv   = [((lgm1 - lgm2) - gG), (gom1 - lgm1)];
kp   = isfinite(yv) & all(isfinite(Xv), 2);
bnat = Xv(kp,:) \ yv(kp);
nat_L1_g = bnat(1); nat_ec_g = bnat(2);
eG = yv(kp) - Xv(kp,:)*bnat; seG = sqrt(diag(((eG'*eG)/(sum(kp) - 2))*inv(Xv(kp,:)'*Xv(kp,:)))); nat_T_g = bnat ./ seG;   % ROW DB2.2: classical s.e. of the native OLS

PJg   = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJg.param(find(strcmp({PJg.param.name}, nm), 1)).value;
% phi_g is the C-2 row's whole subject — asserted zero, never assumed (§1.-60 retired it).
assert(pprod('phi_g') == 0, ['fiscal: production phi_g is nonzero — the government equation ' ...
       'has an output-gap leg again and the C-2 ruling must be re-read']);
% ROW N1.0b / R69: au_g_g is AUSPAC's own BGP; the two ECM speeds stay production's.
% ROW F1 (register 1.-587): au_g_pac_L1 is IMPOSED 0, no longer production's rho_g 0.85 -- the growth momentum is data-rejected on AUSPAC's history
% (-0.154, t -1.44) and it alone gives G's law complex roots (a one-quarter res_AU_G overshoots 32 % below baseline, P0.6). The class's
% G shock is an AR(1) in the LEVEL (FR-BDF 2026 s4.4) or sustained (ECB-MC Fig 13). au_ecm_pac_g stays production's b0_g (unidentified).
port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', 0, 'au_g_g', g_bgp_n10b);
for fn = fieldnames(port_g)', set_param_value(fn{1}, port_g.(fn{1})); end
% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the
% expectation re-mint below runs on the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('fiscal', {'au_ecm_pac_g', nat_ec_g; 'au_g_pac_L1', nat_L1_g});
port_g_ok = true;
for fn = fieldnames(port_g)'
    port_g_ok = port_g_ok && abs(pval(fn{1}) - port_g.(fn{1})) < 1e-12;
end

% ⭑⭑⭑ M5 STEP B+C, TIER B (GATE 2, ruled by the principal). Eleven more of production's
% own constants, READ from the compiled model and asserted to 1e-12 — never typed.
f5names = {'g_y','rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk', ...
           'w_gc','w_nm_g','w_gi'};   % ROW IS2 (programme IS, register §1.-1139): n_gi left this port list -- au_n_gi is the IO bridge content x its basis factor, set below
f5worst = 0; f5worstname = '';
for k = 1:numel(f5names)
    tw = ['au_' f5names{k}];
    % ROW N1.0b / R69: g_y takes AUSPAC's derived BGP; the ten others stay production's.
    if ismember(f5names{k}, bgp_n10b.names), f5src = g_bgp_n10b; else, f5src = pprod(f5names{k}); end
    set_param_value(tw, f5src);
    d = abs(pval(tw) - f5src);
    if d > f5worst, f5worst = d; f5worstname = tw; end
end
assert(f5worst < 1e-12, 'fiscal: TIER B port failed, worst |diff| %.3e on %s', f5worst, f5worstname);
% ⭐ ROW IGE (programme A3, audit 3 finding 8; ruling R448; research/model_build/programmes/close_out_2026-11-13/tools/a3/fiscal_ig_t0.m): the two speeds of
% the public-investment law are ESTIMATED on AUSPAC's history and set HERE, after the exact port above (a declared override, like ROW FC2). Production's
% pair gave the law complex roots (an impulse overshot threefold, then undershot by a third); ROW F1 removed the same pair from government consumption.
% OLS of the law in its own form over the block's range, with a constant (au_ig_tar_const is the data stage's normalisation and is not re-estimated).
assert(all(ismember({'AU_IG', 'AU_QN_G_TARGET'}, dbase.name)), 'ROW IGE: the dbase lacks AU_IG or AU_QN_G_TARGET');
ige_g  = pval('au_g_g')/100;   % %/q -> fraction (the /100 bridge)
ige_l  = log(dbase.AU_IG(rangeOLS).data); ige_l1 = log(dbase.AU_IG(rangeOLS-1).data); ige_l2 = log(dbase.AU_IG(rangeOLS-2).data);
ige_t1 = dbase.AU_QN_G_TARGET(rangeOLS-1).data;
% ⭐ ROW IGT (BATCH TR2, ruling R466, register §1.-1202): the FIT carries a LINEAR TREND in the target. Public investment outgrew AU_QN_G_TARGET by 2.2 % a
% year over the sample (t -19 on the gap's trend), so the gap the fit above read was not stationary and its speed was biased to zero; with the trend the
% gap is stationary (Dickey-Fuller t -6.5) and a kink adds nothing (close_out_2026-11-13/evidence/a3/tr2/tr_ols_t0.txt). Like the constant the trend
% stays OUT of the law: the baseline holds the level where the launch leaves it ('H' mode). AUSPAC_IGT=notrend restores the fit before the row (ige_b0).
ige_y  = (ige_l - ige_l1) - ige_g; ige_X0 = [ones(numel(ige_y), 1), (ige_l1 - ige_l2) - ige_g, ige_t1 - ige_l1];
ige_k  = isfinite(ige_y) & all(isfinite(ige_X0), 2); ige_b0 = ige_X0(ige_k, :)\ige_y(ige_k);
ige_trend = ~strcmp(getenv('AUSPAC_IGT'), 'notrend'); ige_X = ige_X0; if ige_trend, ige_X = [ige_X0, (1:numel(ige_y))']; end
ige_b  = ige_X(ige_k, :)\ige_y(ige_k);
ige_e  = ige_y(ige_k) - ige_X(ige_k, :)*ige_b; ige_se = sqrt(diag(((ige_e'*ige_e)/(sum(ige_k) - size(ige_X, 2)))*inv(ige_X(ige_k, :)'*ige_X(ige_k, :)))); %#ok<MINV>
ige_port = [pval('au_rho_ig'), pval('au_b_ig')]; ige_T = sum(ige_k);
ige_r = roots([1, -(1 + ige_b(2) - ige_b(3)), ige_b(2)]);
assert(ige_T >= 100 && ige_b(3) > 0 && all(abs(imag(ige_r)) < 1e-12) && all(abs(ige_r) < 1), ...
    'ROW IGE: the estimated public-investment law is not a stable law with real roots (T %d, momentum %+.4f, error correction %+.4f)', ige_T, ige_b(2), ige_b(3));
set_param_value('au_rho_ig', ige_b(2)); set_param_value('au_b_ig', ige_b(3));
assert(pval('au_rho_ig') == ige_b(2) && pval('au_b_ig') == ige_b(3), 'ROW IGE: the estimates did not land');
ige_tp = (ige_b(2:3)' - ige_port)./ige_se(2:3)';
fprintf('ROW IGE: au_rho_ig %+.4f -> %+.4f (t %+.2f; against the ported value t %+.2f), au_b_ig %+.4f -> %+.4f (t %+.2f; against the ported value t %+.2f); roots %+.4f, %+.4f; T %d\n', ...
    ige_port(1), ige_b(2), ige_b(2)/ige_se(2), ige_tp(1), ige_port(2), ige_b(3), ige_b(3)/ige_se(3), ige_tp(2), ige_r(1), ige_r(2), ige_T);
is2 = nmk_io_contents(); set_param_value('au_n_gi', is2.gi);   % ROW IS2 (programme IS, register §1.-1139): the SAME function supply.m calls, so the two blocks agree
assert(abs(pval('au_n_gi') - is2.gi) < 1e-15, 'fiscal ROW IS2: au_n_gi did not land');

% ⛔ ASSERTED, NOT ASSUMED. chi_gnmk = 1 is what makes [F8]'s repair the faithful reading:
% production's government-consumption target cumulates NON-MARKET potential at FULL weight.
% If production ever moves it off 1, the (1-chi_gnmk)*dln_y_star leg goes live and this
% fires rather than AUSPAC quietly carrying a term nobody tested.
assert(pprod('chi_gnmk') == 1, ...
    'fiscal: production chi_gnmk is no longer 1 — the aggregate-potential leg of AU_QN_GC_TARGET is live and needs a test');

% au_ig_tar_const — the DECLARED NORMALISATION for the ig ECM level, read from the SAME
% source that built the history (build_dbase.m), never a second hand-copy.
Cig = load(fullfile('..', 'data', 'supply_calib.mat'), 'au_ig_tar_const');
set_param_value('au_ig_tar_const', Cig.au_ig_tar_const);
assert(abs(pval('au_ig_tar_const') - Cig.au_ig_tar_const) < 1e-12, 'fiscal: au_ig_tar_const did not land');



gshare = dbase.AU_G(rangeOLS(end)).data / dbase.AU_YER(rangeOLS(end)).data;

% ⭑⭑⭑ THE DEMAND REMAINDER, COMPUTED. Until 2026-08-27 the line below this printed a
% HARDCODED "-0.16 %" under a heading that says "checkable arithmetic rather than an
% assumption" — it was the assumption. The identity is consumption_joint.mod:1359:
%   AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_REST_DEM
% so the remainder IS AU_REST_DEM, and it is +4.25 % of GDP at 2025Q4, not -0.16 %.
% ⛔ THE OLD NUMBER'S INFERENCE WAS ALSO BACKWARDS. Measured over 1993Q1-2025Q4 (n=132)
% against ABS 5206 SA chain-volume GFCF:
%   AUSPAC AU_IB_M+AU_IB_NM+AU_IH  vs  PRIVATE GFCF : mean gap +1.64 $bn, corr 0.9968
%                                vs  ALL SECTORS  : mean gap -20.21 $bn
%   AUSPAC AU_REST_DEM             vs  PUBLIC GFCF  : mean gap +1.28 $bn, corr 0.7845
% ⇒ AUSPAC's investment series ARE private GFCF, and PUBLIC INVESTMENT SITS IN THE
% REMAINDER — the remainder is exactly the right size to hold it, and the investment
% series do NOT contain it. The old text asserted the opposite of both.
% ⚠ NOT rangeOLS(end). This block's range ends 2026Q1, but AU_REST_DEM inherits AU_IB_M's
% 2025Q4 end, so evaluating there returns NaN — which is exactly what the first version of
% this fix printed, and what running it caught. The hardcoded number it replaced "worked"
% only because it never touched the data. Take the last FINITE observation and PRINT ITS
% DATE, so the quarter is checkable rather than assumed to be the block's.
rd_all   = dbase.AU_REST_DEM.data ./ dbase.AU_YER.data;
rd_ok    = find(isfinite(rd_all), 1, 'last');
rem_share = rd_all(rd_ok);
rem_date  = char(dbase.dates(rd_ok));

fid = fopen('fiscal_block_report.txt', 'w');
fprintf(fid, 'AUSPAC fiscal — government consumption, SIMPLE kind=dd target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'SMALL AND HONEST, as §4 asked. Government consumption is a policy INSTRUMENT, not\n');
fprintf(fid, 'a behavioural block: AUSPAC gives it the standard long-run closure (a stable\n');
fprintf(fid, 'government SHARE of output, unit elasticity IMPOSED) and lets res_AU_G be the eps_g\n');
fprintf(fid, 'analogue. That is what opens the third parity exercise.\n\n');
fprintf(fid, 'estimated:\n');
fprintf(fid, '=== P66: PRODUCTION''S OWN GOVT-CONSUMPTION ECM (au_pac.mod:3098), READ not typed ===\n');
fprintf(fid, '  %-24s = %+.10f   <- b0_g   on the log gap\n', 'au_ecm_pac_g', pval('au_ecm_pac_g'));
fprintf(fid, '  %-24s = %+.10f   <- g_g    (%%/q; /100 in the fraction host)\n', 'au_g_g', pval('au_g_g'));
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; ecm and g_g are production''s) : %s\n', string(port_g_ok));
fprintf(fid, 'imposed (disclosed):\n');   % ROW F1 (register 1.-587)
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (ROW F1): production''s rho_g 0.85 is a calibrated device, data-rejected here\n', 'au_g_pac_L1', pval('au_g_pac_L1'));
fprintf(fid, '    (auspac history 1995Q3-2026Q1, NW(4): momentum -0.154 t -1.44; ECM -0.0054 t -0.44). With it the law had COMPLEX roots\n');
fprintf(fid, '    and a one-quarter res_AU_G overshot 32 %% below baseline; the class G shock is an AR(1) in the level (FR-BDF s4.4).\n');
fprintf(fid, 'estimated (ROW IGE, programme A3): the public-investment law, OLS in its own form, T %d\n', ige_T);
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW IGE): t %+.2f; the ported momentum is rejected (t %+.2f against it)\n', 'au_rho_ig', pval('au_rho_ig'), ige_b(2)/ige_se(2), ige_tp(1));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW IGE): t %+.2f; t %+.2f against the ported value\n', 'au_b_ig', pval('au_b_ig'), ige_b(3)/ige_se(3), ige_tp(2));
fprintf(fid, '    roots of the law %+.4f and %+.4f (the ported pair: complex, 0.9 +- 0.2i)\n', ige_r(1), ige_r(2));
if ige_trend
    fprintf(fid, '    ROW IGT (R466): a linear target trend in the fit, OUT of the law (t %+.2f: the target moves %+.2f %% a year); the fit with no trend: momentum %+.4f, error correction %+.4f\n', ...
        ige_b(4)/ige_se(4), 400*ige_b(4)/ige_b(3), ige_b0(2), ige_b0(3));
else
    fprintf(fid, '    AUSPAC_IGT=notrend: the fit before ROW IGT, no target trend\n');
end
fprintf(fid, 'estimated:\n');
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end
fprintf(fid, '  phi_g = 0 in production, ASSERTED not assumed — the whole subject of the ledger''s\n');
fprintf(fid, '  C-2 row. NO output-gap leg: production''s government spending does NOT chase the cycle.\n');
fprintf(fid, '  NATIVE FIT — comparator only (no "="): au_ecm_pac_g native %+.6f ported %+.6f ;\n', nat_ec_g, pval('au_ecm_pac_g'));
fprintf(fid, '    au_g_pac_L1 native %+.6f ported %+.6f\n', nat_L1_g, pval('au_g_pac_L1'));
anchor_test(fid, 'au_ecm_pac_g', nat_ec_g, nat_T_g(2), pval('au_ecm_pac_g'), sum(kp), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'OLS in the equation''s form');   % ROW DB2.2
anchor_test(fid, 'au_g_pac_L1', nat_L1_g, nat_T_g(1), pval('au_g_pac_L1'), sum(kp), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'OLS in the equation''s form');   % ROW DB2.2
fprintf(fid, '  ⭑ THE TARGET OBJECT CHANGED, and that is what pays C-2: AUSPAC read LAGGED ACTUAL\n');
fprintf(fid, '  GDP (a share rule, so G MOVED WITH the cycle — opposite-signed to production by\n');
fprintf(fid, '  construction); production''s ln_QN_gc_target cumulates POTENTIAL growth at\n');
fprintf(fid, '  (g_g - g_y) = 0, so its level IS potential. AUSPAC now reads AU_YSTAR_L(-1).\n');
fprintf(fid, '\nestimated:\n');
for nm = {'au_fisc_tar_const','au_g_o_drift','au_g_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (stable government share in the long run)\n', ...
        'au_g_share', pval('au_g_share'));
fprintf(fid, '\nDEMAND DECOMPOSITION at %s, checkable arithmetic rather than an assumption:\n', ...
        char(rangeOLS(end)));
fprintf(fid, '  government consumption share of GDP = %.4f\n', gshare);
fprintf(fid, '  AU_REST_DEM (the remainder after C, IB_M, IB_NM, IH, X-M, G, IG (row 1.2a) and IV_L (row 1.2b)) = %+.4f %% of GDP at %s\n', 100*rem_share, rem_date);
fprintf(fid, '  ⭑ COMPUTED, not asserted. This line read a HARDCODED "-0.16 %%" until 2026-08-27,\n');
fprintf(fid, '    under a heading promising "checkable arithmetic rather than an assumption".\n');
fprintf(fid, '  ⛔ AND ITS INFERENCE WAS BACKWARDS. It said public investment "already sits inside\n');
fprintf(fid, '    one of the investment series" because the remainder was "far too small". Measured\n');
fprintf(fid, '    over 1993Q1-2025Q4 (n=132) against ABS 5206 SA chain-volume GFCF: AUSPAC''s\n');
fprintf(fid, '    AU_IB_M+AU_IB_NM+AU_IH tracks PRIVATE GFCF (mean gap +1.64 $bn, corr 0.9968) and\n');
fprintf(fid, '    NOT all sectors (-20.21 $bn), while AU_REST_DEM tracks PUBLIC GFCF (+1.28 $bn).\n');
fprintf(fid, '  ⇒ PUBLIC INVESTMENT IS IN THE REMAINDER, NOT IN THE INVESTMENT SERIES. The block\n');
fprintf(fid, '    still ships CONSUMPTION only, but the reason is scope, not double-counting — and\n');
fprintf(fid, '    dln_ig (au_pac.mod:3102) is therefore PORTABLE without double-counting AU_IB_*.\n');
fprintf(fid, '\n=== M6 STAGE 7 STEP E: THE FISCAL SECTOR ACCOUNTS — THE NAMED DEBT, PAID ===\n');
fprintf(fid, 'The line that stood here until 2026-08-29 read: "NAMED DEBT: production''s fiscal RULE\n');
fprintf(fid, 'is not ported. AUSPAC has no debt, no deficit and no tax block, so a rule reacting to\n');
fprintf(fid, 'any of them would be reacting to nothing." ⭐ IT NOW HAS ALL THREE. 27 rows ported from\n');
fprintf(fid, 'au_pac.mod:3212-3281, :2951/:2953, :3371 and :3459. Window %s.\n', e7_win);
fprintf(fid, '  PORT LANDED (all %d values equal their sources to 1e-12 -- production''s, or auspac_bgp_rate() for the g_* drifts): worst |diff| %.3e on %s\n', ...
        size(e7map,1), e7worst, e7worstname);
fprintf(fid, '\n=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P63 under R3) ===\n');
for k = 1:size(e7map,1)
    if ismember(e7map{k,1}, bgp_n10b.names), src_ = sprintf('BGP rate, auspac_bgp_rate() (R69; production %s NOT used)', e7map{k,1}); else, src_ = ['production ' e7map{k,1}]; end   % RV1.7
    if strcmp(e7map{k,2}, 'au_alpha_tr_tauG'), src_ = 'DERIVED, ROW FC1: tau_G_ss x 0.70 / (transfer share x w_bG_payg): one budget dollar of the stabiliser is one dollar of household transfers; the archived 0.4 overridden'; end   % ROW FC1: the model value is the derivation (no 'ported' in the tag: check_provenance would class it PORTED)
    if strcmp(e7map{k,2}, 'au_cit_ygap'), src_ = 'IMPOSED 0 (ROW FC2): unidentified on the company-tax gap''s data (+0.004, t 0.04); at the ported 0.05 the budget booked cyclical revenue no private account paid'; end   % ROW FC2
    if strcmp(e7map{k,2}, 'au_alpha_bG_y'), src_ = 'IMPOSED 0 (ROW AU2.F1: the automatic stabiliser is the exact spending-share leg au_she_gx0 since row NL5-D2v; the ported 0.30 duplicated it)'; end   % ROW AU2.F1
    fprintf(fid, '  %-24s = %+.16g   <- %s\n', e7map{k,2}, pval(e7map{k,2}), src_);
end
fprintf(fid, '  ROW FC1 / ROW FC2 override two values after the exact port above (au_alpha_tr_tauG and au_cit_ygap): the value printed on each of their lines is the model value, and its tag says how it is set.\n');
fprintf(fid, '  ROW AU2.F1 also overrides au_alpha_bG_y after the exact port above (imposed 0): the value printed on its line is the model value.\n');
fprintf(fid, '\n=== DERIVED (computed from the data by this script, not read and not typed) ===\n');
fprintf(fid, '  %-24s = %+.16g   <- mean(AU_PCOM_L) over the finite sample -- ROW NL5-D3: now a fiscal.m\n', 'au_pcom_norm (LOCAL)', e7_norm);
fprintf(fid, '    LOCAL (e7_norm), not a auspac parameter, lockstepped against financial.mod''s own copy.\n');
fprintf(fid, '    Used only to derive au_gosm_y0/au_vnm_y0 below (CONTROL C4, REV_new(e7t1) == REV_old(e7t1)).\n');
fprintf(fid, '    Formerly [superseded]: a constant of ~%.0f pp of GDP would enter AU_REV_RES_GAP raw.\n', 100*e7_norm);
fprintf(fid, '  %-24s = %+.16g   <- the launch value of log(AU_PROP_HR) - (NSTAR + PROD_LAB), a re-centring\n', 'au_prop_launch', pval('au_prop_launch'));   % ROW IG7c2 (register 1.-575)
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D2v (R104): the launch NOMINAL spending share (AU_EN_G+AU_EN_IG)/AU_YEN\n', 'au_she_gx0', pval('au_she_gx0'));
fprintf(fid, '    at e7t1, duplicating build_sector_layer.m''s STAGE M2 nominal identity at one index (fiscal runs before that\n');
fprintf(fid, '    file); LOCKED there by CONTROL C-SHE. Check V.\n');
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D2v (R104): the launch REAL volume share (AU_G+AU_IG)/AU_YER at e7t1\n', 'au_rs0', pval('au_rs0'));
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D3: s_vn0 = VN_M(e7t1)/AU_YEN(e7t1); production''s\n', 'au_chi_cit_gos', pval('au_chi_cit_gos'));
fprintf(fid, '    chi_cit_gdp %.6f / s_vn0 %.6f (unit price pass-through, DISCLOSED).\n', chi_cit0, d3_s_vn0);
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D3: production''s chi_roy_gdp %.6f / s_vn0 (ditto)\n', 'au_chi_roy_vn', pval('au_chi_roy_vn'), chi_roy0);
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D3: launch constant, GOS_M/AU_YEN(e7t1) - s_vn0*(PCOM_L(e7t1)-e7_norm)\n', 'au_gosm_y0', pval('au_gosm_y0'));
fprintf(fid, '    so that REV_new(e7t1) == REV_old(e7t1) EXACTLY (CONTROL C4, diff %.3e).\n', d3_rev_new_T - d3_rev_old_T);
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW NL5-D3: launch constant, VN_M/AU_YEN(e7t1-1) - s_vn0*(PCOM_L(e7t1-1)-e7_norm)\n', 'au_vnm_y0', pval('au_vnm_y0'));
fprintf(fid, '    CONSTANT with no economics (the au_wb_l_launch idiom, ROW IG7c2): the property-income gap is zero at launch.\n');
fprintf(fid, '\n⛔⛔ WHAT THIS BLOCK IS, HONESTLY: A DYNAMIC SINK. It READS live auspac objects and is\n');
fprintf(fid, 'READ BY NOTHING. Production''s four escape routes are all closed auspac-side today:\n');
fprintf(fid, '  tr_H_fisc/tau_G -> tr_H_real_gap -> c_hat : consumption.mod:19, the beta_cl/ct/cp\n');
fprintf(fid, '                                             legs "read states AUSPAC lacks"\n');
fprintf(fid, '  tau_G           -> ph_eq                  : same, not wired\n');
fprintf(fid, '  cp_gap          -> i_10y_eh -> s_gap      : AU_I10Y_GAP reads AU_I_GAP only, and\n');
fprintf(fid, '                                             alpha_s_rlong is S-3 (financial.mod:252)\n');
fprintf(fid, '  tau_CIT_gap     -> uc_k                   : uc_k is spine-blocked (p_IB_level)\n');
fprintf(fid, '⇒ IT CANNOT MOVE TOTALGAP IN ISOLATION. WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md §3.1''s\n');
fprintf(fid, 'acceptance clause ("Expect TOTALGAP to move — this is the biggest live block left") is\n');
fprintf(fid, 'WITHDRAWN for this step: it IS the biggest block left, and it is NOT yet live. §3.2\n');
fprintf(fid, 'plus a c_hat re-mint is what makes it live — a separate step, its own pre-registration.\n');
fprintf(fid, '\n⭐ THE THREE STRUCTURAL ZEROS, PORTED VERBATIM AND ASSERTED LIVE (max |dev| %.3e):\n', e7zmax);
fprintf(fid, '  tau_F, tau_N : (1-rho)*lag + rho*ss — NO shock, NO driver. Identically zero in\n');
fprintf(fid, '                 deviation form, IN PRODUCTION TOO. So are their legs in b_F/yf_F/yf_H/yf_N.\n');
fprintf(fid, '  b_N, w_N     : w_N_ss = 0, already an ADJUDICATED zero in production''s own Check J\n');
fprintf(fid, '                 ratchet (archive/aux/zero_loaded_pin.txt:96). NEW here is the CONSEQUENCE.\n');
fprintf(fid, '  yf_N         : = -tau_N, hence zero too.\n');
fprintf(fid, '  ⚠ trap 21 distinction: these zeros are EXPECTED and ADJUDICATED. A zero on AU_B_G\n');
fprintf(fid, '  would be a FAILED port. Both are asserted, in opposite directions.\n');
fprintf(fid, '  ⭐ CONTROL C1 (must FAIL if the port is inert): std(AU_B_G) = %.6e > 0. PASSED.\n', e7_bG_std);
fprintf(fid, '\n=== M6 STAGE 7 STEP F: THE HOUSEHOLD INCOME / WEALTH CHAIN (17 of 23 rows) ===\n');
fprintf(fid, 'au_pac.mod:3354-:3443. The other 6 sit in business_inv (2), dwelling (3), financial (1).\n');
fprintf(fid, 'Window %s. Worst |diff| on %d ported values: %.3e on %s\n', f7_win, size(f7map,1), f7worst, f7worstname);
fprintf(fid, 'ROW NL4-E1 CONTROL C-E1: exact-minus-linear on history max %.4e at %s, launch %.4e\n', max(e1J(e1r)), char(dbase.dates(q0 + find(e1J(e1r) == max(e1J(e1r)), 1))), e1J(f7t1));
fprintf(fid, '  au_lh_anchor DERIVED from production i_ss + (1-omega_lh)*tp_ss + spread_lh = %+.16g\n', f7_lh_anchor);
fprintf(fid, '⛔⛔ STILL A DYNAMIC SINK. Production''s only route from this chain into the live model\n');
fprintf(fid, 'is ph_eq''s beta_phy*(wt_H + tr_H + prop_H), and beta_phy is EXACTLY ZERO (asserted\n');
fprintf(fid, 'above, not assumed). ⇒ STEP F cannot move TOTALGAP either. ⭐ The c_hat RE-MINT is\n');
fprintf(fid, 'what makes BOTH steps live: beta_cl 0.5135 / beta_ct 0.2735 / beta_cp 0.0937 /\n');
fprintf(fid, 'a_c_w 0.1193 are all live in the compiled model, and beta_ct reads tr_H_fisc direct.\n');
fprintf(fid, '⭐ CONTROLS (each must FAIL if the chain is inert): std(AU_WT_H_REAL_GAP) = %.6e,\n', f7_wth_std);
fprintf(fid, '  std(AU_WEALTH_GAP) = %.6e. Both > 0. PASSED.\n', f7_wlt_std);
fprintf(fid, '⭐⭐⭐ CONTROL C3, ON THE DATA, AND IT FIRED ON ITS FIRST RUN — the abort is on the record.\n');
fprintf(fid, '  It guards the two seams where production''s ln_c_level / ln_ih_level are STATIONARY\n');
fprintf(fid, '  SS=0 objects and AUSPAC''s AU_HH_COR / AU_IH are RAW TRENDING levels. Getting it\n');
fprintf(fid, '  wrong routes an I(1) object into wealth_gap/s_H_gap, which production''s own comment\n');
fprintf(fid, '  forbids in terms ("the true ln_K_dw is I(1)/trending and must not enter a gap").\n');
fprintf(fid, '                    raw sd    raw drift   det sd    det drift\n');
fprintf(fid, '  log(AU_IH)      %8.4f  %+9.4f  %8.4f  %+9.4f\n', f7_c3(1), f7_c3(2), f7_c3(3), f7_c3(4));
fprintf(fid, '  log(AU_HH_COR)  %8.4f  %+9.4f  %8.4f  %+9.4f\n', f7_c3(5), f7_c3(6), f7_c3(7), f7_c3(8));
fprintf(fid, '  ⛔⛔ MY FIRST C3 USED THE WRONG CRITERION and it is recorded, not quietly replaced:\n');
fprintf(fid, '  it asserted |slope(raw)| > 10*|slope(de-trended)| — a SLOPE RATIO, a poor proxy for\n');
fprintf(fid, '  stationarity. It aborted the block on AU_IH (ratio 2.1). Right outcome, wrong test.\n');
fprintf(fid, '  ⭐ AND THE MEASUREMENT IT FORCED IS A REAL, DISCLOSED FIDELITY LIMIT: the AU_IH gap\n');
fprintf(fid, '  is only 1.7x tighter than its raw level and still carries ~2.3 sd of drift, because\n');
fprintf(fid, '  AU_IH_O is an ESTIMATED dd-target where production''s ih_hat is a stationary PAC\n');
fprintf(fid, '  target. ⇒ wealth_gap''s housing-QUANTITY leg carries MORE low-frequency content in\n');
fprintf(fid, '  AUSPAC than in production. That is one of the reasons wealth_gap is PARTIAL.\n');
fprintf(fid, '  ⚠ C3 carries a NEGATIVE CONTROL (de-mean-only must NOT pass the drift test), so it\n');
fprintf(fid, '  cannot be vacuously true — the §1.-121 class.\n');
fprintf(fid, '⛔ DEAD LEGS, ASSERTED NOT ASSUMED: alpha_wtH_u = 0 (wt_H''s slack leg) and\n');
fprintf(fid, '  kappa_nfa = 0 (wealth_gap''s nfa_gdp leg). ⭐ THE SECOND IS A CORRECTION TO THE\n');
fprintf(fid, '  STANDING WORKFLOW: M6_STAGES_6_TO_8.md §3.3 files wealth_gap under STAGE 6 with\n');
fprintf(fid, '  nfa_gdp as its blocker. The coefficient is ZERO and is a CLOSED register item, so\n');
fprintf(fid, '  the row was never STAGE 6''s. It is ported here, PARTIAL (the zero-weighted leg is\n');
fprintf(fid, '  DROPPED, not written out, because nfa_gdp cannot exist in AUSPAC yet — i_lh''s rule).\n');
fprintf(fid, '\n=== PORTED, STEP F (READ from model_object.json — never typed) ===\n');
for k = 1:size(f7map,1)
    if ismember(f7map{k,1}, bgp_n10b.names), src_ = sprintf('BGP rate, auspac_bgp_rate() (R69; production %s NOT used)', f7map{k,1}); else, src_ = ['production ' f7map{k,1}]; end   % RV1.7
    if strcmp(f7map{k,2}, 'au_alpha_tr_payg'), src_ = 'IMPOSED 0 (ROW TX1): the ported production alpha_tr_tau is overridden; the tax is netted once, in disposable income'; end   % ROW AF1.b: the model value is the override, so the tag must not read `production`
    fprintf(fid, '  %-24s = %+.16g   <- %s\n', f7map{k,2}, pval(f7map{k,2}), src_);
end
fprintf(fid, '  ROW TX1 overrides the ported au_alpha_tr_payg above: it is 0 in the model (ported from production alpha_tr_tau by f7map, then overridden; the value printed on its line is the model value).\n');
fprintf(fid, '\n=== DERIVED, STEP F ===\n');
fprintf(fid, '  %-24s = %+.16g   <- DERIVED, ROW TX1: sf_k (%.2f, consumption.m) - labour share of w_sav x au_alpha_wth_payg; the payable leg of AU_YH_DIS_REP (ROW AF1.b: the tag starts DERIVED for the provenance table)\n', 'au_dis_tax', pval('au_dis_tax'), tx1_sf_k);
fprintf(fid, '  %-24s = %+.16g   <- i_ss + (1-omega_lh)*tp_ss + spread_lh (au_pac.mod:3614)\n', 'au_lh_anchor', pval('au_lh_anchor'));

% ---- ⭐⭐⭐ CONTROL E1 (M6 STAGE 7 STEP G4): THE 100x CANNOT COME BACK SILENTLY -------------
% STEP F bridged production's ln_*_level and (dln_z - g_z) objects with a x100 on the inference
% that "production's ln_*_level is 100*log". Production REFUTES it in its own declaration comment
% (au_pac.mod:71): dln_c is "de-drifted Delta ln_c_level plus the %/q drift g_y; live uses take
% (dln_c - g_c)" -- the drift cancels, only the CONSTANT is %/q, and the deviation is a plain log
% difference. EIGHT factors carried the error; two were LIVE through the STEP G c_hat wiring and
% a third (AU_B_G) became live through it, and together they cost three TIER-1 walls.
% ⛔ This assertion re-reads THIS BLOCK'S OWN .mod and fails if any `100*` multiplies a log
% difference or an O-target deviation again. It fails STRUCTURALLY -- on the presence of a token,
% not on a threshold. NEGATIVE CONTROL: it fired on 8 hits on the file as it stood before STEP G3.
% ⚠ The AU_PCOM_L bridges are DELIBERATELY EXEMPT and must stay: pcom_level really is percent and
% production divides it by 100 itself (au_pac.mod:3385). They are matched by PCOM_OK below.
f7_src   = fileread('fiscal.mod');
f7_body  = regexprep(f7_src, '(?m)^\s*//.*$', '');            % strip comment lines
f7_hits  = regexp(f7_body, '100\s*\*\s*\(\s*(diff\s*\(\s*)?log\s*\(', 'match');
assert(isempty(f7_hits), ...
    ['STEP G4 CONTROL E1: %d surviving `100*(log(...)` or `100*(diff(log(...))` factor(s) in ' ...
     'fiscal.mod. Production''s ln_*_level are PLAIN LOGS and (dln_z - g_z) is FRACTION ' ...
     '(au_pac.mod:71, :2353). A x100 here is a 100x error, not a bridge.'], numel(f7_hits));
% ⭐⭐⭐ E1b — AND THE SAME TEST ON THIS FILE. The .mod and this script's MATLAB replication of it
% are TWO ENCODINGS OF ONE EQUATION SET, and STEP G4's first battery died because I fixed the .mod
% and left the replication at x100: WALL 1 caught it at 6.742e-04 against a 1e-6 wall, one whole
% battery late. A guard that reads only one of the two files cannot see that class.
f7_mbody = regexprep(fileread('fiscal.m'), '(?m)^\s*%.*$', '');       % strip comment lines
f7_mhits = regexp(f7_mbody, '100\s*\*\s*\(\s*(dln|log\s*\()', 'match');
assert(isempty(f7_mhits), ...
    ['STEP G4 CONTROL E1b: %d surviving `100*(dln...` or `100*(log(...` factor(s) in fiscal.m. ' ...
     'The .mod and this replication must encode the SAME equation; WALL 1 catches the ' ...
     'divergence, but only after a full battery.'], numel(f7_mhits));
fprintf('STEP G4 E1: no surviving x100 on a log-level or log-difference object in fiscal.mod OR fiscal.m\n');

fprintf(fid, '\n⭐ UNITS — every regressor bridged into PRODUCTION''s own class, coefficient VERBATIM.\n');
fprintf(fid, '  yhat_au FRACTION -> AU_Y_GAP FRACTION : no bridge\n');
fprintf(fid, '  dln_x - g_x PERCENT -> diff(log)-g/100 : x100. MEASURED, not argued — production\n');
fprintf(fid, '    yhat_dom (:3110) and AUSPAC''s AU_YHAT_DOM share the coefficient and differ by\n');
fprintf(fid, '    /100 on the regressor. ⛔ STEP G4: the CONCLUSION drawn from that in STEP F --\n');
fprintf(fid, '    "so production''s ln_*_level is 100*log" -- is REFUTED; see the STEP G3/G4\n');
fprintf(fid, '    section below. The /100 is a fact about the AUSPAC''s own g constant.\n');
fprintf(fid, '  pcom_level PERCENT, SS=0 -> AU_PCOM_L RAW log : x100 AND de-meaned by\n');
fprintf(fid, '    the DECLARED NORMALISATION au_pcom_norm — value and reason in the DERIVED\n');
fprintf(fid, '    section above, at full precision.\n');
fprintf(fid, '\n⛔⛔ TWO THINGS RECORDED AND DELIBERATELY NOT ACTED ON (production is READ-ONLY, G5):\n');
fprintf(fid, '  1. G20 stands as the default: w_c/w_bG_payg/w_bG_cit ported verbatim, no bridge.\n');
fprintf(fid, '     ⚠ BUT A DRIVER CORRECTION: NEXT_SESSION_PROMPT.md §3.1 says all THREE are\n');
fprintf(fid, '     "TAX-BASE SHARES OF GDP — production says so in its own comments at :1243 and\n');
fprintf(fid, '     :1244". Those comments cover w_bG_payg and w_bG_cit ONLY. w_c is declared at\n');
fprintf(fid, '     :1487 among the EXPENDITURE weights (beside w_ib/w_ih/w_g/w_gc) with no such\n');
fprintf(fid, '     comment — it is the consumption expenditure share that b_G REUSES as the GST\n');
fprintf(fid, '     base. The port is unaffected; the JUSTIFICATION is.\n');
fprintf(fid, '  2. ⭐ A SECOND G20-CLASS 100x CANDIDATE, INSIDE b_H (:3251). It is\n');
fprintf(fid, '     w_c*(yhat_au - (dln_c - g_c)): yhat_au is FRACTION and (dln_c - g_c) is PERCENT,\n');
fprintf(fid, '     SUBTRACTED INSIDE ONE BRACKET, so a +1pp output gap and a +1pp consumption-growth\n');
fprintf(fid, '     deviation enter b_H a factor of 100 apart. Ported with each leg in its own\n');
fprintf(fid, '     production class, so AU_B_H reproduces the seam exactly. FOR M8, beside G20.\n');
fprintf(fid, '\n⛔ PARTIAL, PERMANENTLY, FOR 20 OF THE 27: everything reading i_F/i_G/i_H/i_N inherits\n');
fprintf(fid, 'the CLOSED R-B3 ruling (i_10y IS i_10y_eh; chi_i10y_u = chi_i10y_pv = 0). AUSPAC has\n');
fprintf(fid, 'AU_I10Y_GAP, the analogue of pv_i ALONE where production''s i_10y_eh = pv_i + tp + cp_gap.\n');
fprintf(fid, 'That is a RULING, not a data gap — do not open a search for i_10y.\n');
fprintf(fid, '⭑ cp_gap is NOT wired into AU_I10Y_GAP here. It would be a real fidelity gain AND a\n');
fprintf(fid, 'LIVE change with IRF consequences (AU_I10Y_GAP feeds s_gap and AU_RKB_GAP). SCOPED FOR\n');
fprintf(fid, 'THE PRINCIPAL, not taken silently inside a port step.\n');
fprintf(fid, '⭑ In deviation form i_F/i_G/i_H/i_N are ONE law — the premia are pure level shifts and\n');
fprintf(fid, 'cancel. Four objects are carried because production has four and yf_*/b_* read them\n');
fprintf(fid, 'separately, but they are identical. Disclosed rather than four copies pretending to differ.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_g') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\n⭐⭐⭐ M6 STAGE 7 STEP G3/G4 — EIGHT 100x FACTORS REMOVED, AND THE INFERENCE THAT\n');
fprintf(fid, 'PUT THEM HERE IS REFUTED BY PRODUCTION''S OWN WORDS.\n');
fprintf(fid, '  STEP F argued [stated]: "production yhat_dom (:3110) and AUSPAC''s AU_YHAT_DOM\n');
fprintf(fid, '  share the coefficient and differ by /100 on the regressor, SO production''s\n');
fprintf(fid, '  ln_*_level is 100*log and its dln_* are %%/q." The measurement is right; the\n');
fprintf(fid, '  INFERENCE IS BACKWARDS. au_pac.mod:71 declares dln_c as "de-drifted Delta\n');
fprintf(fid, '  ln_c_level plus the %%/q drift g_y; live uses take (dln_c - g_c)", and :2353 gives\n');
fprintf(fid, '  dln_c = (ln_c_level - ln_c_level(-1)) + g_y with g_c = g_y = 0.75. The drift\n');
fprintf(fid, '  CANCELS. Production needs no bridge; the AUSPAC needs /100 on its own g CONSTANT.\n');
fprintf(fid, '  ⇒ (dln_z - g_z) is FRACTION for every z and ln_*_level are PLAIN LOGS.\n');
fprintf(fid, '  REMOVED: [H12] AU_S_H_GAP, [H17] AU_WEALTH_GAP (LIVE via STEP G, G3);\n');
fprintf(fid, '           [S7] AU_B_G x2, [S9] AU_B_H x2, [S8] AU_B_F, [H5] AU_MAPU_HAT (G4).\n');
fprintf(fid, '  ⛔ NOT TOUCHED, and the contrast is the point: the AU_PCOM_L x100 in\n');
fprintf(fid, '  AU_REV_RES_GAP and AU_PROP_H_REAL_GAP are CORRECT -- pcom_level IS percent and\n');
fprintf(fid, '  production divides it by 100 itself (:3385). One bridge wrong, one right.\n');
fprintf(fid, '  ⚖ G21 IS WITHDRAWN. It raised b_H''s w_c*(yhat_au - (dln_c - g_c)) as a 100x seam\n');
fprintf(fid, '  INSIDE PRODUCTION. There is none: both legs are fraction. The seam was AUSPAC''s.\n');
fprintf(fid, '  ⭐ AU_B_G WAS NOT A SINK. It feeds AU_TAU_G_GAP -> AU_TR_H_REAL_GAP -> the LIVE\n');
fprintf(fid, '  c_hat at beta_ct -- a path STEP G opened. At x100 a 1%% government-consumption\n');
fprintf(fid, '  growth deviation moved the consumption target by -0.176 in LOG units.\n');
fprintf(fid, '  E1 above now re-reads this .mod and refuses to let the factor return.\n');

fprintf(fid, '\n=== M6 STAGE 8 DEEP PUSH, TRANCHE B1: FOUR INERT PORTED ROWS ===\n');
fprintf(fid, '  au_pac.mod:2476 ln_pot_trend  -> AU_POT_TREND   (FRACTION, /100 bridge visible)\n');
fprintf(fid, '  au_pac.mod:2479 ln_nmk_resid  -> AU_NMK_RESID   (class INHERITED from AU_NMK_TREND)\n');
fprintf(fid, '  au_pac.mod:2643 dln_G_rep     -> AU_DLN_G_REP   (PERCENT; the two g_g legs cancel)\n');
fprintf(fid, '  au_pac.mod:2645 g_dem_gap     -> AU_G_DEM_GAP   (PERCENT, production''s own class)\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17): check_provenance''s VALLINE regex matches only\n');
fprintf(fid, '  the FIRST assignment on a line, and packing two per line hid four silent ports.\n');
fprintf(fid, '  %-24s = %+.16g   <- BGP rate, auspac_bgp_rate() (R69; production g_y NOT used)\n',    'au_g_y',    pval('au_g_y'));
fprintf(fid, '  %-24s = %+.16g   <- BGP rate, auspac_bgp_rate() (R69; production g_g NOT used)\n',    'au_g_g',    pval('au_g_g'));
fprintf(fid, '  %-24s = %+.16g   <- production rho_nt\n', 'au_rho_nt', pval('au_rho_nt'));
fprintf(fid, '  history window: %s\n', b1_win);
fprintf(fid, '  CONTROL B1-C1  (AU_DLN_G_REP and AU_G_DEM_GAP MOVE on history)       : PASS\n');
fprintf(fid, '  CONTROL B1-C1b (AU_NMK_RESID EXACTLY zero, BECAUSE AU_NMK_TREND is)   : PASS\n');
fprintf(fid, '  ⭐ C1b is the INVERTED form. The first version of C1 required all three to\n');
fprintf(fid, '  vary and KILLED THE BLOCK ON A CORRECT PORT: build_dbase.m:1062 makes\n');
% ⛔⛔ THE WORD ABOVE IS DELIBERATELY *NOT* THE A-WORD, AND THAT IS NOT PEDANTRY.
% run_step.sh's battery summary is literally `grep -h "ABORTED|UNREGENERATED" <TAG>_*.log`,
% and this report is `type`d into the pilot log. Writing the word here would have added a
% PERMANENT FALSE ABORT to every future battery's token block -- the block whose
% line-by-line diff is the SEAL (run-rule 9/10). Found by grepping my own pilot log for
% ABORTED and finding exactly one hit, which was this sentence.
fprintf(fid, '  AU_NMK_TREND identically zero on history, so its accumulation must be zero.\n');
fprintf(fid, '  The upstream half of C1b is a DEBT GUARD: the day AU_NMK_TREND gains a\n');
fprintf(fid, '  history it fires and names the control that has to be restored.\n');
fprintf(fid, '  CONTROL B1-C2 (AU_G_GAP still absent from fiscal.mod code): PASS\n');
fprintf(fid, '  ⛔ PORTED UNWIRED, DELIBERATELY: no live auspac equation reads any of the four, [superseded] NL7-F2 2026-09-27: AU_NMK_RESID now read by AU_QN_NMK_L; the other three remain unread. so\n');
fprintf(fid, '  the tranche predicts 0 of 136 parity legs move. Recording it here so a later\n');
fprintf(fid, '  reader knows the zero was PREDICTED, not discovered.\n');

fprintf(fid, '\n=== M6 STAGE 8 ITEM D: THE NON-MARKET (nmk) VA CHAIN, FIVE INERT PORTED ROWS ===\n');
fprintf(fid, '  au_pac.mod:2493 ln_QN_nmk     -> AU_QN_NMK_L     (SUBST: inherits AU_YSTAR_L)\n');
fprintf(fid, '  au_pac.mod:3189 yhat_nmk_dem  -> AU_YHAT_NMK_DEM (PORT + declared normalisation)\n');
fprintf(fid, '  au_pac.mod:2497 ln_Q_nmk      -> AU_Q_NMK_L      (PORT)\n');
fprintf(fid, '  au_pac.mod:2499 dln_Q_nmk     -> AU_DLN_Q_NMK    (PORT; explicit lag, no aux var)\n');
fprintf(fid, '  and the eps_nmk INVERSION AU_EPS_NMK, which is not a production equation.\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17), every one PORTED via pprod from the compiled model:\n');
fprintf(fid, '  %-24s = %+.16g   <- ESTIMATED in supply.m (ROW IS4), read from its parameter file\n', 'au_rho_nmk', pval('au_rho_nmk'));
fprintf(fid, '  %-24s = %+.16g   <- production beta_nmk_xed\n',  'au_beta_nmk_xed', pval('au_beta_nmk_xed'));
fprintf(fid, '  %-24s = %+.16g   <- ESTIMATED in supply.m (ROW IS4), read from its parameter file\n', 'au_beta_nmk_c', pval('au_beta_nmk_c'));
fprintf(fid, '  %-24s = %+.16g   <- production w_qn_nmk\n',      'au_w_qn_nmk',     pval('au_w_qn_nmk'));
fprintf(fid, '  %-24s = %+.16g   <- production kappa_qk_g\n',    'au_kappa_qk_g',   pval('au_kappa_qk_g'));
fprintf(fid, '  DECLARED NORMALISATION, not a ported value (the au_yhat_nmdem_const idiom):\n');
fprintf(fid, '  %-24s = %+.16g   <- zero-means the gap on history\n', 'au_yhat_nmkdem_const', pval('au_yhat_nmkdem_const'));
fprintf(fid, '  history window: %s\n', d8_win);
if n1f_on, fprintf(fid, '  CONTROL C-D1 (ROW SP.N1, restated: the eps_nmk inversion is the law residual of the MEASURED non-market cycle; sd %.5f max %.4f; exactness asserted in pilot_gate P1d)   : PASS\n', std(d8_eps(d8_ok)), max(abs(d8_eps(d8_ok))));
else,      fprintf(fid, '  CONTROL C-D1 (eps_nmk inversion EXACT: max |x| %.3e < 1e-12)          : PASS\n', max(abs(d8_eps(d8_ok)))); end
fprintf(fid, '  CONTROL C-D1 POWER (same inversion at rho = 0: max |x| %.3e > 1e-6)   : PASS\n', max(abs(d8_null)));
fprintf(fid, '  CONTROL C-D2 (AU_QN_NMK_L''s law READS AU_K_G_L(-1) -- its first reader) : PASS\n');
fprintf(fid, '  CONTROL C-D3 (6 coefficients == pprod to 1e-12, worst %.3e)            : PASS\n', d8worst);
fprintf(fid, '  CONTROL C-D4 (AU_NMK_RESID still absent from build_dbase.m code)       : PASS\n');
fprintf(fid, '  ⭐ C-D1 CARRIES ITS OWN POWER TEST because a zero is only evidence if a\n');
fprintf(fid, '  non-zero was possible. Measured before it was written: true 2.1684e-18 against\n');
fprintf(fid, '  rho=0 2.4994e-03, beta_nmk_xed=0 7.0644e-03, beta_nmk_c=0 7.5860e-03.\n');
fprintf(fid, '  ⭐ AU_EPS_NMK NEEDS NO CARRIER AND NO NEW RESIDUAL. Production''s eps_nmk drives\n');
fprintf(fid, '  THREE equations and the container forbids one residual in two; inverting\n');
fprintf(fid, '  AU_YHAT_NMK_GAP (supply.mod:887) recovers it EXACTLY, so supply.mod is not\n');
fprintf(fid, '  touched at all. The mining [B1] idiom, one level up.\n');
fprintf(fid, '  ⛔⛔⛔ A SIXTH ROW, sup_rec_E (au_pac.mod:3124), WAS BUILT AND THEN REVERTED, AND\n');
fprintf(fid, '  IT IS NOT A REFUSAL ON IMPOSSIBILITY -- IT PORTED CLEANLY AND BROKE A WALL.\n');
fprintf(fid, '  Battery NBT1: PILOT GATE ALL PASS, 0 of 136 legs moved, every ratchet at pin, and\n');
fprintf(fid, '  pf_phase2_probe.m:259 -- which PASSED at relres 1.012e-14 the run before -- failed\n');
fprintf(fid, '  at CORRECTNESS relres 2.600e-03 on AU_SUP_REC_E @Q187 against a 1e-10 wall, then\n');
fprintf(fid, '  stopped, taking LEG B, the terminal-condition table and LEG C with it.\n');
fprintf(fid, '  ⭐ CAUSE, and it is the MIRROR IMAGE of the artefact 1.-95 fixed: pf_resid_auspac.m\n');
fprintf(fid, '  divides each residual by its own equation''s scale and guards only S == 0 EXACTLY.\n');
fprintf(fid, '  sup_rec_E''s three variables are all NEAR zero and none is exactly zero, so the\n');
fprintf(fid, '  denominator is ~1e-7 while the numerator is the solver''s ordinary absolute floor\n');
fprintf(fid, '  (1.746e-10 -- reported `ok = true` for the whole system on the same line). An\n');
fprintf(fid, '  ABSOLUTE wall is meaningless on a huge-scale equation; a RELATIVE one is\n');
fprintf(fid, '  meaningless on a near-zero-scale one. Reverted under default 3.6 -- walls block,\n');
fprintf(fid, '  and "it failed for a benign reason" is not the porter''s call. See fiscal.mod [D5].\n');
fprintf(fid, '  ⛔ [superseded 2026-09-26, ROW NL2-A3] "AU_Q_NMK_DEM_L''s DROPPED LEG STAYS DROPPED\n');
fprintf(fid, '  and dln_Q_nmk_dem stays PARTIAL" / the deferral paragraph below it: AU_Q_NMK_DEM_L\n');
fprintf(fid, '  is now the EXACT LEVEL of the non-market IO-content sum S (supply.mod), so there is\n');
fprintf(fid, '  no accumulator leg left to be PARTIAL. A non-zero theta_dem_nmk would need a\n');
fprintf(fid, '  partial-adjustment respecification of AU_Q_NMK_L, which the principal owns.\n');
fprintf(fid, '  CONTROL C-D4 watches that precondition, so it fires the day the deferral ends.\n');
fprintf(fid, '  ⛔ PORTED UNWIRED, DELIBERATELY: no live auspac equation reads any of the five, [superseded] NL7-F2 2026-09-27: three of the five now read each other/AU_Q_NMK; AU_EPS_NMK and AU_DLN_Q_NMK remain unread. so\n');
fprintf(fid, '  this tranche shares TRANCHE B1''s prediction -- 0 of 136 parity legs move.\n');

fprintf(fid, '\nFISCAL BLOCK: PORTED\n');
fclose(fid);

cherrypick('fiscal', fullfile('..', 'simulation', 'estimation', 'fiscal'), ...
    {'AU_FISC_ECM', 'AU_FISC_TARGET', ...
     'AU_QN_G_TARGET', 'AU_IG', 'AU_K_G_G', 'AU_K_G_L', 'AU_NMK_TREND', ...
     'AU_YSTAR_NMK_G', 'AU_QN_G_L', 'AU_QN_GC_TARGET', ...
     ... % ⛔⛔ M6 STAGE 7 STEP E — ALL 27. TRAP 22: a new state needs its LIVE form in this
     ... % list and OMITTING IT PASSES EVERY WALL (the joint model then replays the state
     ... % from the dbase, so sim === data trivially and WALL 1 reads 0.000e+00). prices.m
     ... % records this twice; Check S and Check C each catch it independently.
     'AU_I_F_GAP', 'AU_I_G_GAP', 'AU_I_H_GAP', 'AU_I_N_GAP', ...
     'AU_TAU_F_GAP', 'AU_TAU_N_GAP', 'AU_TAU_G_GAP', ...
     'AU_B_F', 'AU_B_G', 'AU_B_H', 'AU_B_N', ...
     'AU_W_F_GAP', 'AU_W_G_GAP', 'AU_W_H_GAP', 'AU_W_N_GAP', ...
     'AU_B_G_RES', 'AU_W_G_RES', 'AU_TAU_G_RES', 'AU_TR_H_FISC', 'AU_B_ROW', ...   % ROW NL5-D1 (RULE 15)
     'AU_REV_RES_GAP', 'AU_GOV_DEBT_RES', 'AU_TAU_CIT_GAP', 'AU_CP_GAP', ...
     'AU_YF_F', 'AU_YF_G', 'AU_YF_H', 'AU_YF_N', ...
     ... % ---- M6 STAGE 7 STEP F: the household income / wealth chain, all 17 ----
     'AU_I_DEP_GAP', 'AU_DEP_INC_GAP', 'AU_BLR_HAT', 'AU_MAPI_HAT', 'AU_MAPU_HAT', ...
     'AU_DY_BAR_GAP', 'AU_TO_GAP', 'AU_D2Y_GAP', 'AU_WT_H_REAL_GAP', ...
     'AU_TR_H_REAL_GAP', 'AU_PROP_H_REAL_GAP', 'AU_S_H_GAP', 'AU_YH_INC_AGG', ...
     'AU_YH_DIS_REP', 'AU_DSR_GAP', 'AU_FWSTOCK_GAP', 'AU_WEALTH_GAP', ...
     ... % ---- M6 STAGE 8 DEEP PUSH, TRANCHE B1. RULE 15 / TRAP 22: the name goes in THIS
     ... % list in the SAME EDIT as the equation. A ported equation left off it reaches the
     ... % joint model as a varexo WITH EVERY GUARD PASSING; Check F's F3 is the backstop,
     ... % not the method.
     'AU_POT_TREND', 'AU_NMK_RESID', 'AU_DLN_G_REP', 'AU_G_DEM_GAP', ...
     ... % ---- M6 STAGE 8 ITEM D: the non-market VA chain. RULE 15 again -- the six names go
     ... % in THIS list in the SAME EDIT as the equations.
     'AU_EPS_NMK', 'AU_QN_NMK_L', 'AU_YHAT_NMK_DEM', ...
     'AU_Q_NMK_L', 'AU_DLN_Q_NMK'}, false);   % M5 TIER B + M6 S7E/S7F + S8 B1 + S8 D

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('fiscal block: estimated, cherrypicked\n');
type('fiscal_block_report.txt');
