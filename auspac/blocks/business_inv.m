% AUSPAC non-mining business investment block estimation (register §1.-70 Step 4).
% Runs with CWD = auspac/blocks/, after consumption and mining. Cherrypicks to
% ../simulation/estimation/business_inv/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IB_NM_tmp = log(dbase.AU_IB_NM);   % the O-target block is written in logs

% Ranges DERIVED from where every input of this block is observed.
ok       = find(isfinite(dbase.AU_IB_NM.data) & isfinite(dbase.AU_RKB_GAP.data) ...
              & isfinite(dbase.AU_ELS_L.data) & isfinite(dbase.AU_Y_GAP.data) ...
              & isfinite(dbase.AU_YHAT_NM.data) ...
              & isfinite(dbase.AU_HH_COR.data) & isfinite(dbase.AU_IH.data) & isfinite(dbase.AU_G.data) ...
              & isfinite(dbase.AU_IG.data) & isfinite(dbase.AU_X.data));   % §1.-77; AU_YHAT_NM M5 STEP E; ROW SP.K4: final demand ex-BI
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+business_inv', pwd())), rmdir('+business_inv', 's'); end
if isfolder(sprintf('%s/business_inv', pwd())), rmdir('business_inv', 's'); end

dynare('business_inv', 'nopreprocessoroutput', 'notime')

% ---- P62 (R3): production values READ from model_object.json (never typed) ------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
set_param_value('au_ib_nm_pac_L2', pprod('b2_ib'));
set_param_value('au_binv_kacc',    0);   % ⭐ ROW SP.K4 (R242): CALIBRATED 0 -- the ported lambda_kacc 0.05 is rejected (AU -0.035, t -2.35)
set_param_value('au_theta_kq',     pprod('theta_kq'));
% ⛔ R2's au_binv_ylev re-land (2026-08-31, option (a)) was set HERE — before the NLS, or
% the estimator cannot evaluate SSR on the initial guess (measured, R2B run 1) — and was
% KILLED the same day by the half-life clause (R2B2; see business_inv.mod's host comment).
% ⭑ P67C (DECISION_RULE_P67C.md): the CES user-cost bridge is /uc_k_ss, NOT /100.
% production's rKB_hat (au_pac.mod:2153) is rho*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100)
% with a_rKB_uc = 100*(1-rho_rKB_aux)/uc_k_ss DERIVED (:4004), so the 100 cancels and the
% long-run object is uc_k_gap/uc_k_ss — a PROPORTIONAL user-cost gap. AU_RKB_GAP is
% PERCENT PER QUARTER (data/build_dbase.m:29,145), the analogue of uc_k_gap. Both values
% are READ from model_object.json, never typed.
set_param_value('au_uc_k_ss',      pprod('uc_k_ss'));
set_param_value('sigma_nm_w',     -pprod('sigma_nm')/pprod('uc_k_ss'));

% ---- THE BLOCK'S OWN TARGET LAW (production's var_ib) + the companion cross-link. PORTED.
% ⚠ a_rKB_i and a_rKB_CIT are COMPANION-ONLY: model_object.json cannot see them, which is a
% fact about that artefact, not about the model. Read from the READ-ONLY companion via psat().
% ⭑ THE BRIDGE IS *uc_k_ss, NEVER *100 -- the P67C bridge (§1.-163) IN REVERSE. AU_RKB_GAP =
% uc_k_ss*rKB_hat, so a coefficient landing ON AU_RKB_GAP scales UP by uc_k_ss. The /100 form
% would understate it by 100/2.4739 = 40.4x, which is the exact error P67C corrected.
set_param_value('au_rkb_i_belief', psat('aux_business_inv_nm.mod','a_rKB_i') * pprod('uc_k_ss'));
% REVIEW ROW 2.2 (first review E2, register 1.-1172): the belief law's cash-rate loading is the REDUCED FORM OF THE LIVE user-cost law,
%   au_rkb_i10y*(au_rkb_wcash + (1-au_rkb_wcash)*w), w = the weight of the policy-rate gap in the expected long rate (AU_PV_I, 0.2062):
%   (1 - 0.8907)*(0.25 + 0.75*0.2062) = 0.0442. Production's a_rKB_i*uc_k_ss (0.5987) loaded the cash rate about 14 times harder than the
%   live law does, so R0 and HY business investment answered the rate through a law the live model does not have (-0.89 % per +100 bp
%   against MCE's -0.40 %). This block runs BEFORE the financial block, so the value is a literal; apply_review_rows.m asserts it against
%   the joint's own three numbers at every build. AUSPAC_RKBB = 'ported' restores production's loading; a number sets it by hand.
rkbb_env = getenv('AUSPAC_RKBB'); if isempty(rkbb_env), rkbb_env = '0.0442'; end
if ~strcmp(rkbb_env, 'ported')
    rkbb_num = str2double(rkbb_env);
    assert(isfinite(rkbb_num) && rkbb_num >= 0 && rkbb_num < 1, 'business_inv REVIEW ROW 2.2: AUSPAC_RKBB must be ''ported'' or a loading in [0,1)');
    set_param_value('au_rkb_i_belief', rkbb_num);
end
set_param_value('rho_ib_aux_w',    pprod('rho_ib_aux'));
assert(abs(pval('rho_ib_aux_w') + (1 - pval('rho_ib_aux_w')) - 1) < 1e-12 && ...
       pval('rho_ib_aux_w') > 0 && pval('rho_ib_aux_w') < 1, ...
    'var_ib: rho_ib_aux must lie in (0,1) with unit long-run weight -- production changed shape');
assert(pval('au_binv_hat_w') == 1, 'var_ib: the ll component weight must be exactly 1');

% ⚠ A SATELLITE-VS-LIVE DISCREPANCY, RECORDED, NOT ACTED ON (Check N S1's class, and
% archive/ is READ-ONLY so it is production's to adjudicate): the companion carries
% sigma_nm = 0.545 while the compiled model carries 0.5366 -- a 1.6 % difference, far inside
% Check B's 2x band, so it changes no verdict. AUSPAC uses the COMPILED value above, because
% the compiled model is this project's authority on model state. Recorded here so a future
% ratio miss is not misattributed.
sig_sat = psat('aux_business_inv_nm.mod','sigma_nm');
if abs(sig_sat - pprod('sigma_nm')) > 1e-12
    fprintf('business_inv: NOTE sigma_nm satellite %.4f vs compiled %.4f (Check N S1 class, recorded)\n', ...
            sig_sat, pprod('sigma_nm'));
end

% ---- THE SHARED BELIEF CORE. Coefficients are generated literals, asserted anyway, because a
% generated file that stops being regenerated is exactly this repo's staleness hazard.
bcsrc = belief_core_source(pprod);   % ROW BV2 (programme OB, register 1.-1238): the value make_belief_core.py EMITTED (belief_core_est.json's estimate where adopted, else the reference's)
bc_ok = abs(pval('bc_a1_i') - bcsrc('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - bcsrc('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - bcsrc('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - bcsrc('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - bcsrc('okun_coeff')*(bcsrc('w_okun_m')+bcsrc('w_okun_nm')+bcsrc('w_okun_nmk'))*100) < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model -- regenerate with make_belief_core.py');
dbase = belief_core_dbase(dbase, pprod);
% the declared lag state and the q-gap, with observed HISTORY on the dbase
dln_ib = [NaN; diff(log(dbase.AU_IB_NM.data))];
dbase.AU_DLN_IB1 = dseries([NaN; dln_ib(1:end-1)], dbase.dates(1), 'AU_DLN_IB1');
q_raw  = dbase.AU_ELS_L.data - pprod('theta_kq')*dbase.AU_RKB_GAP.data/pprod('uc_k_ss') - log(dbase.AU_KB_NM.data);   % P67C: /uc_k_ss, matching business_inv.mod's AU_Q_GAP. M6 STAGE 8 D1: AU_KB_NM (production's ln_K_nm), NOT the total AU_KB. The SAME bridge is built in both places and CONTROL D1-C1 below now ENFORCES it.
q_launch = q_raw(find(isfinite(q_raw), 1, 'last'));
assert(isfinite(q_launch), 'P62: no finite launch value for the q-gap');
set_param_value('au_q_gap_launch', q_launch);
dbase.AU_Q_GAP = dseries(q_raw - q_launch, dbase.dates(1), 'AU_Q_GAP');

% ======================================================================================
% ⭐⭐ M6 STAGE 8 DEEP PUSH D1 — CONTROLS. The accelerator's capital object is now
% production's ln_K_nm (AU_KB_NM), not the total AU_KB. au_pac.mod:2231.
% ======================================================================================
% ⛔⛔ CONTROL D1-C1 — THE CROSS-FILE BRIDGE CHECK, AND IT MAKES A STANDING COMMENT INTO A
% CHECK. business_inv.mod:345 has warned since P67C that "the same bridge is built twice --
% here and in business_inv.m's q_raw -- and they change together or the launch constant and
% au_binv_kacc decouple." A comment cannot enforce that. This reads the .mod's AU_Q_GAP line
% and asserts it names THE SAME capital object q_raw above reads, so editing either side alone
% now FAILS instead of silently decoupling the launch constant from the equation it centres.
d1_ln   = splitlines(fileread('business_inv.mod'));
d1_code = strtrim(d1_ln(~startsWith(strtrim(d1_ln), '//')));
d1_qg   = d1_code(startsWith(d1_code, 'AU_Q_GAP ='));
assert(numel(d1_qg) == 1, 'D1 (C1): expected exactly one AU_Q_GAP law, found %d', numel(d1_qg));
d1_tok  = regexp(d1_qg{1}, 'log\(\s*(AU_[A-Z0-9_]+)\s*\)', 'tokens', 'once');
assert(~isempty(d1_tok), 'D1 (C1): AU_Q_GAP no longer contains a log(AU_*) capital term');
assert(strcmp(d1_tok{1}, 'AU_KB_NM'), ...
    ['D1: CONTROL C1 FIRED -- business_inv.mod''s AU_Q_GAP measures the q-gap against %s ' ...
     'while q_raw above reads AU_KB_NM. THE BRIDGE IS BUILT TWICE AND THE TWO HALVES HAVE ' ...
     'DECOUPLED: au_q_gap_launch would centre a different series from the one the equation ' ...
     'uses. Change both or neither.'], d1_tok{1});

% ⭐ CONTROL D1-C2 -- the swap is COMPLETE, not partial. AU_KB must be gone from this block's
% code (it was AU_Q_GAP's only site, so a leftover declaration is a Dynare preprocessor error),
% and AU_KB_NM must appear exactly twice: its declaration and the AU_Q_GAP line.
% ⚠ NON-WORD LOOKAROUND, NOT `contains`: AU_KB IS A PREFIX OF AU_KB_NM, so `contains` would
% make this control self-contradictory -- it would find "AU_KB" inside the very line that
% proves the swap succeeded. Same trap that would have misfired both of tranche B1's controls.
d1_kb   = d1_code(~cellfun(@isempty, regexp(d1_code, '(?<![A-Za-z0-9_])AU_KB(?![A-Za-z0-9_])', 'once')));
assert(isempty(d1_kb), ...
    ['D1 (C2): AU_KB still occurs in business_inv.mod code (%s). The swap is partial: either ' ...
     'a read was missed or the declaration was left behind.'], strjoin(d1_kb, ' | '));
d1_nm   = d1_code(~cellfun(@isempty, regexp(d1_code, '(?<![A-Za-z0-9_])AU_KB_NM(?![A-Za-z0-9_])', 'once')));
assert(numel(d1_nm) == 2, ...
    'D1 (C2): expected AU_KB_NM at exactly 2 code sites (declaration + AU_Q_GAP), found %d', ...
    numel(d1_nm));

% ⭐ CONTROL D1-C3 -- the swap changed an OBJECT, not just a name. The two capital histories
% must actually differ, and the recomputed launch constant must actually move. A silent no-op
% here would mean AU_KB and AU_KB_NM are the same series, which would make the whole repair
% meaningless -- and would be worth knowing.
d1_kb_h = dbase.AU_KB.data;  d1_nm_h = dbase.AU_KB_NM.data;
d1_both = isfinite(d1_kb_h) & isfinite(d1_nm_h);
assert(any(d1_both), 'D1 (C3): no overlapping history for AU_KB and AU_KB_NM');
d1_gap  = max(abs(log(d1_kb_h(d1_both)) - log(d1_nm_h(d1_both))));
assert(d1_gap > 1e-6, ...
    ['D1 (C3): log(AU_KB) and log(AU_KB_NM) are the same series to %.3e. The repair is a ' ...
     'no-op, which means AUSPAC''s two capital objects do not differ -- read them.'], d1_gap);
fprintf(['D1 business_inv: q-gap capital AU_KB -> AU_KB_NM (production''s ln_K_nm). ' ...
         'max|log KB - log KB_NM| = %.4f, au_q_gap_launch = %+.6f\n'], d1_gap, pval('au_q_gap_launch'));
assert(abs(dbase.AU_Q_GAP.data(find(isfinite(dbase.AU_Q_GAP.data),1,'last'))) < 1e-12, 'P62: AU_Q_GAP not zero at launch');

% ---- AU_IB_NM_HAT: a CONSTRUCTED companion state, so PAC's NLS needs a history. Run its own
% PORTED law on observed forcing (the AU_Q_GAP idiom), so the .m and the .mod cannot drift.
% ⛔ A ZERO OR CONSTANT SERIES IS NOT AN ACCEPTABLE HISTORY -- it mints a loading of exactly
% zero, Check J's class, and precisely the defect Check B found in mining's belief layer.
rho_ibh   = pprod('rho_ib_aux');
snw       = -pprod('sigma_nm') / pprod('uc_k_ss');          % == sigma_nm_w, rebuilt from source
assert(abs(snw - pval('sigma_nm_w')) < 1e-12, 'AU_IB_NM_HAT history: sigma_nm_w rebuilt differently');
% ⭑⭑⭑ M5 STEP E: THE FORCING IS AU_YHAT_NM, matching the equation, which now reads
% production's own yhat_nm. ⛔ §6 trap 2 -- the equation and the history must agree, and it
% broke WALL 1 at both of the last two steps. A history left on AU_Y_GAP would be a series
% the equation cannot generate.
force_ibh = dbase.AU_YHAT_NM.data + snw * dbase.AU_RKB_GAP.data;
ibh = nan(size(force_ibh));
i0  = find(isfinite(force_ibh), 1);
ibh(1:i0) = force_ibh(i0);                                   % stationary start: no launch transient
for t = i0+1:numel(force_ibh)
    if isfinite(force_ibh(t-1)), ibh(t) = rho_ibh*ibh(t-1) + (1-rho_ibh)*force_ibh(t-1);
    else,                        ibh(t) = ibh(t-1); end
end
dbase.AU_IB_NM_HAT = dseries(ibh, dbase.dates(1), 'AU_IB_NM_HAT');
assert(std(dbase.AU_IB_NM_HAT.data(isfinite(dbase.AU_IB_NM_HAT.data))) > 0, ...
    'AU_IB_NM_HAT has no variation -- it would mint a loading of exactly zero');

% Target: constant estimated, scale elasticity imposed at 1 (in the .mod). The DEMAND
% ACCELERATOR is a HOST leg (au_binv_ygap) and is estimated by NLS with the rest of the
% host — production puts it there too (§1.-77). ⚠ It loads the CHANGE in the output gap,
% not its level: §1.-78 corrected that, and the correction is what makes the baseline
% usable. See the report block and the host equation in business_inv.mod.
% ======================================================================
% ⭑ M6 STAGE 7 STEP F — production's dln_ib_1 (au_pac.mod:2809) and dln_ib_star_bar (:2806).
% ⛔ ABOVE THE dyn_ols CALL (run-rule 11): dyn_ols PARSES the .mod, so both new states need
% histories before it runs.
port_f = struct('au_hyst_lam', pprod('lambda_hyst'), 'au_kappa_ib_y', pprod('kappa_ib_y'));
fnf = fieldnames(port_f);
for k = 1:numel(fnf), set_param_value(fnf{k}, port_f.(fnf{k})); end
f_worst = 0;
for k = 1:numel(fnf), f_worst = max(f_worst, abs(pval(fnf{k}) - port_f.(fnf{k}))); end
assert(f_worst < 1e-12, 'business_inv STEP F: port failed, worst |diff| %.3e', f_worst);
% ⛔ ASSERTED, NOT ASSUMED. lambda_hyst = 0 is a CLOSED register item; if it is ever re-opened,
% dln_ib_star_bar goes live and this fires instead of AUSPAC carrying an untested channel.
assert(pprod('lambda_hyst') == 0, ...
    ['business_inv STEP F: production lambda_hyst is no longer 0 — dln_ib_star_bar is LIVE and needs a ' ...
     'test. ⛔ M6 STAGE 7 STEP L1 ADDED A SECOND REASON THIS MUST FIRE: AU_IB_STAR_L accumulates ' ...
     'AU_DLN_IB_STAR_BAR, whose UNIT CLASS is undetermined while the coefficient is zero. Settle the ' ...
     'percent-vs-fraction bridge BEFORE re-opening lambda_hyst, or the accumulator gains a 100x.']);


% HISTORIES. dln_ib = 100*dlog(AU_IB) EXACTLY (the de-drifted 100*log cancels the g_ib legs).
ib_l   = log(dbase.AU_IB.data);
d_ib   = [NaN; 100*diff(ib_l)];
dbase.AU_DLN_IB_AGG_L1  = dseries([NaN; d_ib(1:end-1)], dbase.dates(1), 'AU_DLN_IB_AGG_L1');
dbase.AU_DLN_IB_STAR_BAR = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_DLN_IB_STAR_BAR');
% P5 / trap 21: the structural zero is ASSERTED, and its live counterpart must NOT be zero.
sb_chk = dbase.AU_DLN_IB_STAR_BAR.data;
assert(max(abs(sb_chk(isfinite(sb_chk)))) < 1e-12, ...
    'business_inv STEP F: AU_DLN_IB_STAR_BAR is not zero — lambda_hyst leaked in');

% ---- ⭐ M6 STAGE 7 STEP L1 (au_pac.mod:2593): the ln_IB_star accumulator, which gives
% AU_DLN_IB_STAR_BAR its FIRST reader. Measured pre-edit: that state occurred three times in
% consumption_joint.mod (var declaration, name tag, own LHS) and ZERO times as a regressor.
% ⛔⛔⛔ IT SITS **BELOW** THE LINE THAT CREATES AU_DLN_IB_STAR_BAR, AND THAT IS NOT COSMETIC.
% The first version of this block sat ABOVE it, beside the lambda_hyst assertion it belongs with
% conceptually. The block check PASSED -- because run_block_check.sh loads a WARM dbase_updated in
% which the previous run had already stored the state -- and the COLD pilot died on
% `dseries::subsref: Unknown public method` at exactly this read. Run-rule 17, and the same
% warm/cold split that cost STEP H a battery. A history must be READ below where it is WRITTEN,
% not merely somewhere in the same file.
% ⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): au_g_ib is the AUSPAC's own balanced-growth
% rate, not production's g_ib. Production's g_y = g_prod + g_pop = 0.75 is a DIFFERENT economy's
% number; AUSPAC projects on the RBA's long-run productivity assumption plus its own derived
% labour supply. AU_IB_STAR_L's history below is rebuilt FROM this parameter, so the .mod law and
% the history stay paired whichever value it takes. DERIVED, NEVER TYPED.
g_bgp_n10b = auspac_bgp_rate();
set_param_value('au_g_ib', g_bgp_n10b);
assert(abs(pval('au_g_ib') - g_bgp_n10b) < 1e-12, ...
    'business_inv STEP L1: au_g_ib did not land AUSPAC''s derived BGP rate (ROW N1.0b / R69).');
% ⭐ CONTROL L1-C5 -- THE ZERO IS DERIVED AND THE PREMISE IS ASSERTED SEPARATELY (the STEP I C2
% idiom, trap 29). AU_IB_STAR_L's history is pure cumulative drift BECAUSE AU_DLN_IB_STAR_BAR is
% identically zero; if that ever stops being true, the PREMISE assertion fires, not the conclusion.
sb_zero = dbase.AU_DLN_IB_STAR_BAR.data;
assert(max(abs(sb_zero(isfinite(sb_zero)))) < 1e-12, ...
    ['business_inv STEP L1 (C5): AU_DLN_IB_STAR_BAR is NO LONGER ZERO on history. AU_IB_STAR_L''s ' ...
     'pure-drift history is DERIVED from that zero — re-read the unit-class disclosure first.']);
l1_n   = dbase.nobs;
l1_ibs = (0:l1_n-1)' * (pval('au_g_ib')/100);
dbase.AU_IB_STAR_L = dseries(l1_ibs, dbase.dates(1), 'AU_IB_STAR_L');
% and the drift must actually be a drift -- a zero g_ib would make the accumulator dead.
assert(pval('au_g_ib') > 0, 'business_inv STEP L1 (C5): au_g_ib is not positive; the accumulator is dead.');
fprintf('STEP L1 business_inv: au_g_ib %.4f %%/q; AU_IB_STAR_L is pure drift over %d obs (AU_DLN_IB_STAR_BAR asserted 0)\n', ...
        pval('au_g_ib'), l1_n);
l1_chk = dbase.AU_DLN_IB_AGG_L1.data; l1_chk = l1_chk(isfinite(l1_chk));
assert(std(l1_chk) > 1e-8, ...
    'business_inv STEP F: CONTROL — AU_DLN_IB_AGG_L1 has no variation (std %.3e); the lag is dead', std(l1_chk));
f_dlnib_std = std(l1_chk);
% ======================================================================

dbase = dyn_ols(dbase, {'AU_BINV_TARGET', 'AU_IB_NM_O'}, {'AU_BINV_TARGET'}, {}, ...
                {{'au_binv_tar_const'}}, rangeOLS);

% Companion pair by SUR. Legitimate here, unlike on the mining block: the O-target's
% growth and the user-cost gap are genuinely different series, so the cross-equation
% residual covariance is nonsingular.
% ⭑⭑ AMENDMENT A2 (M3 STAGE A, 2026-08-26): au_rkb_ar_L1 IS REMOVED FROM THE SUR AND PORTED.
% It was ESTIMATED at 0.2946 where production's companion believes rho_rKB_aux = 0.162 -- a
% 1.8x over-persistence that M2 Amendment 3 disclosed as OWED and did not pay. Two reasons it
% is paid HERE and not deferred to M8:
%   1. ⛔ ESTIMATING A PORTED LAW IS THE §1.-136 VIOLATION. AU_RKB_GAP's equation now carries
%      production's own au_rkb_i_belief*AU_I_GAP(-1) leg, so fitting its own-lag on top of a
%      ported term produces a hybrid that is neither production's law nor a clean native fit.
%      The n_nm port dropped au_i_gap_ar_L1 from its SUR for exactly this reason.
%   2. It was MEASURED as a contributor to this block's one wrong-signed loading. Re-running
%      production's OWN h at AUSPAC's 0.2946 (auspac/aux/regen_prod_h.py) moves h(g_gap)
%      from +0.00061523 to +0.00044308 -- a 28 % erosion of the very loading that came out
%      negative in AUSPAC. ⚠ IT DOES NOT FLIP IT IN PRODUCTION'S ARITHMETIC, so this is a
%      CONTRIBUTOR and NOT a demonstrated sole cause. Recorded as measured, not as diagnosis.
sur(dbase, {'au_ib_nm_o_drift', 'au_ib_nm_o_ar_L1'}, ...
    {'AU_IB_NM_O', 'AU_RKB_GAP'}, 'AU_IB_NM_O', true, rangeOLS);
nat_rkb_ar = pval('au_rkb_ar_L1');
% ⭐ PROGRAMME CO, ROW CO3 (persistence only; 2026-11-13, register §1.-1174): THE COMPANION's USER-COST PERSISTENCE IS THE LIVE LAW's OWN. Amendment A2's port of
% production's rho_rKB_aux (0.162) left the belief expecting any user-cost move to be gone within two quarters while the live law (financial.m, au_rkb_ar_L1)
% keeps it for years, and ROW 2.2's cash-rate loading (au_rkb_i_belief) is the reduced form of the live law only at the live persistence: the minted
% expectation loading on AU_RKB_GAP(-1) was about a fifth of what the live law implies. The live value is ESTIMATED in financial.m (dyn_ols run to a fixed point, about line 1252), which runs AFTER this block,
% so it is READ from the previous export of the compiled object (the idiom of financial.m's ROW 2.4b previous-export read; the seal cycle re-exports it);
% apply_review_rows.m asserts at every build that the joint's own au_rkb_ar_L1 equals the value minted here. On a new data vintage the re-estimate moves, so the first pilot
% stops at that build assert; a second pilot after the model-object export mints the new value. AUSPAC_BIRK=ported restores rho_rKB_aux. No term-premium
% leg is added to the companion (Tier D: it overshoots).
if strcmp(getenv('AUSPAC_BIRK'), 'ported')
    birk_ar = pprod('rho_rKB_aux'); birk_src = 'rho_rKB_aux, PORTED (AUSPAC_BIRK=ported)';
else
    birk_TJ = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json')));
    birk_i = find(strcmp({birk_TJ.param.name}, 'au_rkb_ar_L1'), 1); assert(~isempty(birk_i), 'business_inv ROW CO3: the compiled object has no au_rkb_ar_L1');
    birk_ar = birk_TJ.param(birk_i).value; birk_src = sprintf('the live law''s au_rkb_ar_L1, read from the compiled object (export %s)', birk_TJ.stamp.generated);
    assert(isscalar(birk_ar) && isfinite(birk_ar) && birk_ar > 0 && birk_ar < 1, 'business_inv ROW CO3: the live user-cost persistence %g is not in (0,1)', birk_ar);
end
set_param_value('au_rkb_ar_L1', birk_ar);
assert(abs(pval('au_rkb_ar_L1') - birk_ar) < 1e-12, 'ROW CO3: the companion user-cost persistence did not land');

% PAC host by NLS on the composite target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
% ⭐ ROW SP.K4 (R242-R244): the accelerator's object, the identity AU_DF_G (final demand ex-BI growth less au_g_ib/100), on history.
dfs = dbase.AU_HH_COR.data + dbase.AU_IH.data + dbase.AU_G.data + dbase.AU_IG.data + dbase.AU_X.data;
dbase.AU_DF_G = dseries([NaN; diff(log(dfs))] - pval('au_g_ib')/100, dbase.dates(1), 'AU_DF_G');
dbase = equation.evaluate(dbase, {'AU_IB_NM_TARGET'});
dbase.res_AU_IB_NM = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_IB_NM');
pac.initialize('pac_binv');
pac.update.expectation('pac_binv');
pac.estimate.nls('AU_BINV_PAC', eparams_b, dbase, rangePAC, 'annealing');

% ---- the NATIVE fit (comparator), then the PORT, then the RE-MINT (§1.-143(5)) ---------
nat_ec_b = pval('au_ecm_pac_binv'); nat_L1_b = pval('au_ib_nm_pac_L1'); nat_df_b = pval('au_binv_df');
global oo_; nat_T_b = oo_.pac.pac_binv.student; nat_N_b = oo_.pac.pac_binv.parnames;   % ROW DB2.2: the native fit's t (vs zero), for the anchor tests in the report
% ROW BV3: au_ecm_pac_binv at its form K value 0.08 (row BV3, programme OB)
set_param_value('au_ecm_pac_binv', 0.08);   % ⭐ ROW BV3 (programme OB, register 1.-1240): ESTIMATED -- the form K profile optimum on the adopted belief core (LR against zero 4.77, 95 % set 0.020..0.150); supersedes ROW SP.K6b's calibrated 0.07 (R250, §1.-864)
set_param_value('au_ib_nm_pac_L1', pprod('b1_ib'));
set_param_value('au_binv_df',      0.7762);   % ⭐ ROW SP.K4 (R244): CALIBRATED at the SP.K4 Tier 0 full-sample estimate (evidence/sp_k/sp_k4_t0b.txt)
% ⛔ R2's au_binv_ylev was set here 2026-08-31 and REVERTED by its pre-registered kill clause
% the same day (see the host equation's comment in business_inv.mod). Do not re-land without
% a ruling on the closure-speed-vs-certificate-band trade.
% (The λ ≈ ε_K·c ≈ 0.015/q ⇒ t½ ≈ 46 q sizing arithmetic behind the re-land is REFUTED by
% the R2B2 measurement — realized closure an order of magnitude slower; the slope and the
% kill are in PREREG_R2_DEMAND_CLOSURE.md's RESULTS-R2B2 block.)
% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the
% expectation re-mint below runs on the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('business_inv', {'au_ecm_pac_binv', nat_ec_b; 'au_ib_nm_pac_L1', nat_L1_b; 'au_binv_df', nat_df_b});
pac.update.expectation('pac_binv');
port_ok = abs(pval('au_ecm_pac_binv') - 0.08) < 1e-12 && abs(pval('au_ib_nm_pac_L1') - pprod('b1_ib')) < 1e-12 ...
       && abs(pval('au_binv_df') - 0.7762) < 1e-12 && abs(pval('au_ib_nm_pac_L2') - pprod('b2_ib')) < 1e-12 ...
       && pval('au_binv_kacc') == 0;   % ROW SP.K4

try
    pac.print('pac_binv', 'AU_BINV_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;   % expected on a composite target (print_expectations.m:442)
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('business_inv_block_report.txt', 'w');
fprintf(fid, 'AUSPAC non-mining business investment — COMPOSITE (Design II) target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'form: Design II BECAUSE production''s sigma_nm = 0.5366 is LIVE — the target\n');
fprintf(fid, 'carries real gap content, unlike mining (sigma_ibm = 0). §1.-72 per-block ruling.\n\n');
fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P62 under R3) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- b1_ib\n', 'au_ib_nm_pac_L1', pval('au_ib_nm_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- b2_ib on AU_DLN_IB1(-1) (declared lag state)\n', 'au_ib_nm_pac_L2', pval('au_ib_nm_pac_L2'));
fprintf(fid, '  %-24s = %+.10f   <- theta_kq (inside AU_Q_GAP)\n', 'au_theta_kq', pval('au_theta_kq'));
fprintf(fid, '  %-24s = %+.10f   <- uc_k_ss (au_pac.mod:1778); PORTED, the CES bridge divisor\n', 'au_uc_k_ss', pval('au_uc_k_ss'));
fprintf(fid, '  %-24s = %+.10f   <- rho_ib_aux (var_ib own lag; unit long-run weight asserted)\n', 'rho_ib_aux_w', pval('rho_ib_aux_w'));
fprintf(fid, 'derived (from a SATELLITE value and a ported steady state):\n');
fprintf(fid, '  %-24s = %+.10f   REVIEW ROW 2.2 (AUSPAC_RKBB = %s): CALIBRATED, the reduced form of the LIVE user-cost law unless ''ported''. Production''s value: a_rKB_i (%.4f, aux_business_inv_nm.mod:77 via psat) x uc_k_ss (%.6f) = %.6f.\n', 'au_rkb_i_belief', pval('au_rkb_i_belief'), rkbb_env, psat('aux_business_inv_nm.mod','a_rKB_i'), pprod('uc_k_ss'), psat('aux_business_inv_nm.mod','a_rKB_i') * pprod('uc_k_ss'));
fprintf(fid, '       ⛔ It is *uc_k_ss, NEVER *100 -- the P67C bridge in REVERSE. The /100 form would understate it\n');
fprintf(fid, '       by 100/uc_k_ss = %.1fx. Without this cross-link the companion is DIAGONAL and every added\n', 100/pprod('uc_k_ss'));
fprintf(fid, '       state mints EXACTLY ZERO (§1.-97, §1.-173(4)).\n');
fprintf(fid, '\nCALIBRATED (ROW SP.K4, R242-R244 -- FR-BDF 2026''s accelerator; the capital-gap pull off; disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (on dlog(C+I_H+G+I_G+X) - au_g_ib/100; the SP.K4 Tier 0 full-sample estimate, history trend 0.77 %%/q, t 2.20;\n', 'au_binv_df', pval('au_binv_df'));
fprintf(fid, '                              significant only with 2020-21 in; ex-2020/21 every form is insignificant)\n');
fprintf(fid, '  %-24s = %+.10f   (R242: the ported lambda_kacc 0.05 rejected, AU estimate -0.035 t -2.35 wrong-signed)\n', 'au_binv_kacc', pval('au_binv_kacc'));
fprintf(fid, '  %-24s = %+.10f   (ESTIMATED since ROW BV3, programme OB, register 1.-1240: the form K profile optimum on belief core set A, LR against zero 4.77, set 0.020..0.150; was ROW SP.K6b''s calibrated 0.07, R250)\n', 'au_ecm_pac_binv', pval('au_ecm_pac_binv'));
fprintf(fid, 'imposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   the ll component''s target weight, 1 BY CONSTRUCTION; a NAMED parameter so\n', 'au_binv_hat_w', pval('au_binv_hat_w'));
fprintf(fid, '       pilot_gate WALL 6 can read the channel (a literal 1 would make it invisible to that guard).\n');
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_ok));
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end
fprintf(fid, 'derived (the q-gap''s launch value — a re-centring CONSTANT, no economics; P57 class):\n');
fprintf(fid, '  %-24s = %+.10f   (AU_Q_GAP zero at launch; cold-init kick = lambda_kacc x 0)\n', 'au_q_gap_launch', pval('au_q_gap_launch'));
fprintf(fid, 'NATIVE FIT — comparator only, re-derived from data this cycle (no "="):\n');
fprintf(fid, '  au_ecm_pac_binv native %+.10f   calibrated %+.10f   ratio %.2fx\n', nat_ec_b, pval('au_ecm_pac_binv'), pval('au_ecm_pac_binv')/nat_ec_b);
fprintf(fid, '  au_ib_nm_pac_L1 native %+.10f   ported %+.10f\n', nat_L1_b, pval('au_ib_nm_pac_L1'));
fprintf(fid, '  au_binv_df      native %+.10f   calibrated %+.10f\n', nat_df_b, pval('au_binv_df'));
anchor_test(fid, 'au_ecm_pac_binv', nat_ec_b, nat_T_b(strcmp(nat_N_b, 'au_ecm_pac_binv')), pval('au_ecm_pac_binv'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_ib_nm_pac_L1', nat_L1_b, nat_T_b(strcmp(nat_N_b, 'au_ib_nm_pac_L1')), pval('au_ib_nm_pac_L1'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_binv_df', nat_df_b, nat_T_b(strcmp(nat_N_b, 'au_binv_df')), pval('au_binv_df'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
fprintf(fid, '⚠ DISCLOSED: AU_KB is TOTAL business capital (mining + non-mining); production''s ln_K_nm is\n');
fprintf(fid, '  non-mining. AU_RKB_GAP/uc_k_ss = %.6f stands for rKB_hat (the bridge, sigma_nm_w).\n', pval('au_uc_k_ss'));
fprintf(fid, '  ⭑ P67C: this bridge was /100 until 2026-08-25. [superseded] The CES elasticities\n');
fprintf(fid, '    sigma_nm and theta_kq are dimensionless, so they multiply a PROPORTIONAL user-cost\n');
fprintf(fid, '    gap d ln(uc_k) = uc_k_gap/uc_k_ss (a_rKB_uc''s 100 cancels the visible /100 at\n');
fprintf(fid, '    au_pac.mod:2153/:4004). The /100 form understated both loadings by %.2fx.\n', 100/pval('au_uc_k_ss'));
fprintf(fid, 'NOT PORTED, S-3: rho_ib_aux %+.4f (target AR; LR %.2fx impact); tau_CIT_gap (no CIT series).\n\n', pprod('rho_ib_aux'), 1/(1-pprod('rho_ib_aux')));
fprintf(fid, 'estimated:\n');
for nm = {'au_binv_tar_const','au_ib_nm_o_drift','au_ib_nm_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nperceived companion law (estimated here, NOT cherrypicked — the LIVE AU_RKB_GAP law\n');
fprintf(fid, 'is blocks/financial.mod''s realized one under the SAME parameter name; Check V found\n');
fprintf(fid, 'this line tagging 0.5073 as if live against financial''s 0.2498, §1.-102):\n');
fprintf(fid, '  %-24s = %+.10f   (perceived AR(1) of the user-cost gap, companion only)\n', ...
        'au_rkb_ar_L1', pval('au_rkb_ar_L1'));
fprintf(fid, '  au_rkb_ar_L1 is now %+.10f = %s (the value before the port was %+.10f, %.2fx; production''s rho_rKB_aux is %+.10f -- NOT an estimate: au_rkb_ar_L1 is not in the SUR list above; label RV1.7; programme CO row CO3, register 1.-1174).\n', ...
        pval('au_rkb_ar_L1'), birk_src, nat_rkb_ar, nat_rkb_ar/pval('au_rkb_ar_L1'), pprod('rho_rKB_aux'));
fprintf(fid, '  ⛔ a_rKB_CIT*tau_CIT_gap is a DATA: BLOCKER -- no corporate-income-tax gap series exists\n');
fprintf(fid, '     in AUSPAC dbase. Worth 0.49%% of this block''s |h|. NOT substituted; only a new series pays it.\n');
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (unit scale elasticity on AU_ELS_L)\n', 'au_binv_scale', pval('au_binv_scale'));
fprintf(fid, '\n§1.-77 — THE DEMAND ACCELERATOR MOVED FROM THE TARGET TO THE HOST, and that is\n');
fprintf(fid, 'where production has it. Until §1.-77 AUSPAC had NO output leg in this host and\n');
fprintf(fid, 'its accelerator was smuggled into the O-target as observed GDP; §1.-72 recorded\n');
fprintf(fid, 'that approvingly ("AUSPAC''s response DOES come through the ACCELERATOR").\n');
fprintf(fid, 'Moving the target driver to the trend REMOVED that channel and the monetary\n');
fprintf(fid, 'response collapsed -0.0176%% -> -0.0010%%. The repair is production''s own form:\n');
fprintf(fid, '  dln_ib = b0*(ib_hat(-1)-level(-1)) + b1*d(-1) + b2*d(-2) + pac\n');
fprintf(fid, '           + b3_ib*(yhat_nm_dem(-1) - yhat_nm_dem(-2))/w_qn_nm      au_pac.mod:2231\n');
fprintf(fid, 'with the OUTPUT GAP as a SHORT-RUN HOST leg and the target carrying only the trend\n');
fprintf(fid, 'and the user cost. Trend in the target, actual in the short-run leg — the §1.-76\n');
fprintf(fid, 'rule, now applied to a third block.\n');
fprintf(fid, '  ROW SP.K4 (R242-R244) REPLACED THIS LEG: FR-BDF 2026''s final-demand form, au_binv_df = %+.10f (CALIBRATED, above)\n', pval('au_binv_df'));
fprintf(fid, '\n⚠⚠⚠ §1.-78 CORRECTS §1.-77 ON THIS LEG''S FORM, AND THE CORRECTION IS LOAD-BEARING.\n');
fprintf(fid, '§1.-77 shipped the LEVEL of the output gap, au_binv_ygap*AU_Y_GAP(-1), and disclosed\n');
fprintf(fid, 'one deviation from production: the LAG. That was the wrong deviation to name.\n');
fprintf(fid, 'Production''s BUSINESS-INVESTMENT host reads the CHANGE in the gap, lagged\n');
fprintf(fid, '(au_pac.mod:2231); its DWELLING host reads a CHANGE contemporaneously (:2185).\n');
fprintf(fid, '§1.-77 took the timing from one host and the object from neither, and shipped a\n');
fprintf(fid, 'LEVEL IN A GROWTH EQUATION — the class production itself retired, in its own words\n');
fprintf(fid, 'at :2185: "in a growth equation a level gap implies a long-run level effect OUTSIDE\n');
fprintf(fid, 'the target". Here it closes a POSITIVE FEEDBACK LOOP through the demand identity.\n');
fprintf(fid, 'MEASURED on the shipped model by parameter override alone, before the change\n');
fprintf(fid, '(T_valid = tot_parking''s own definition — last quarter every demand share stays\n');
fprintf(fid, 'inside [0.5x, 2x] of its launch value):\n');
fprintf(fid, '     import elasticity    accelerator    T_valid\n');
fprintf(fid, '     1.6407  (free)       LEVEL           132\n');
fprintf(fid, '     1.0     (imposed)    LEVEL            34\n');
fprintf(fid, '     1.6407  (free)       OFF             162\n');
fprintf(fid, '     1.0     (imposed)    OFF             163\n');
fprintf(fid, 'Read the last two rows first: WITH THE LOOP CUT THE IMPORT ELASTICITY BARELY\n');
fprintf(fid, 'MATTERS (162 vs 163). The over-unit elasticity was DAMPING an instability this leg\n');
fprintf(fid, 'creates, not causing one — so §1.-77''s attribution of the degenerate baseline to\n');
fprintf(fid, '"the ESTIMATED import elasticity on absorption (1.73)" is REFUTED by measurement.\n');
fprintf(fid, 'The leg now carries (AU_Y_GAP(-1) - AU_Y_GAP(-2)): production''s object at\n');
fprintf(fid, 'production''s lag. A PORT, not a tuning.\n');
fprintf(fid, '  %-24s = %+.10f   (PORTED: = -sigma_nm/uc_k_ss, production sigma_nm = 0.5366,\n', ...
        'sigma_nm_w', pval('sigma_nm_w'));
fprintf(fid, '                              uc_k_ss = %.6f; the PROPORTIONAL user-cost bridge, in ONE\n', pval('au_uc_k_ss'));
fprintf(fid, '                              place. P67C: it was /100, understating this by 40.42x)\n');
fprintf(fid, '\nSUBSTITUTED, disclosed: observed GDP for production''s ln_QN_nm_cyc (de-drifted\n');
fprintf(fid, 'POTENTIAL non-market output) as the scale driver, and a real 10y gap for the real\n');
fprintf(fid, 'WACC. AUSPAC''s target therefore inherits demand cycles production''s does not.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_binv') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('business_inv','model','pac-expectations','pac_binv-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\n§1.-77 — THE SCALE DRIVER IS NOW POTENTIAL OUTPUT, NOT OBSERVED GDP. Production''s\n');
fprintf(fid, 'live target is ib_hat = rho*ib_hat(-1) + (1-rho)*(ln_QN_nm_cyc(-1) -\n');
fprintf(fid, 'sigma_nm*rKB_hat(-1)) (au_pac.mod:2147), and ln_QN_nm_cyc is DE-DRIFTED NON-MINING\n');
fprintf(fid, 'POTENTIAL OUTPUT. With observed GDP here AUSPAC had NO channel by which a\n');
fprintf(fid, 'supply-side shift could reach demand — which is exactly why its NAIRU-shock\n');
fprintf(fid, 'response was wrong-signed on all seven certified legs at §1.-76.\n');
fprintf(fid, '⚠⚠ THIS PORTS THE EQUATION, AND THE EQUATION AND ITS COMMENT DISAGREE IN\n');
fprintf(fid, 'PRODUCTION. au_pac.mod:2489 says ib_hat "keys off THIS (exogenous) instead of\n');
fprintf(fid, 'potential, so capital can''t chase its own output contribution -> the deepening\n');
fprintf(fid, 'loop is broken". The equation at :2147 keys off the CAPITAL-INCLUSIVE potential\n');
fprintf(fid, '(dln_y_star_nm carries alpha_nm*dln_k_nm, :2425) and the loop closes through\n');
fprintf(fid, 'dln_k_nm <- dln_k <- dln_ib. The compiled model is authoritative for model state\n');
fprintf(fid, 'and prose never is, so AUSPAC follows the equation. FLAGGED for the principal\n');
fprintf(fid, 'in register §1.-77 as a PRODUCTION READING; nothing in archive/ was touched.\n');
fprintf(fid, 'The consequence is arithmetic: long-run desired capital solves\n');
fprintf(fid, 'k = leff - sigma_nm*rKB/(1-alpha_nm), so the USER-COST elasticity is\n');
fprintf(fid, '0.5366/0.65 = 0.8255 rather than sigma_nm = 0.5366 — a 53.8%% amplification.\n');
fprintf(fid, 'The labour-supply elasticity is 1 either way, so the BGP is unaffected.\n');
fprintf(fid, '\nBUSINESS INV BLOCK: PORTED\n');
fclose(fid);

% AU_RKB_GAP is NOT cherrypicked here any more (§1.-74 Phase A): its REALIZED law now
% lives in blocks/financial.mod, tied to AUSPAC's term structure, which is what makes
% the investment rate channel live. What stays in this file is the agents' PERCEIVED
% AR(1) — the same belief/realized split the policy block makes for AU_I_GAP.
% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
% ⛔ AU_IB_NM_HAT MUST be cherrypicked: its companion law is its ONLY law, so without it
% aggregate() silently resolves it exogenous-from-dbase and the channel is DEAD while every
% wall stays green (the AU_YH_RATIO case). ⛔ NO SHARED-CORE STATE is cherrypicked -- each has
% a LIVE law in policy/supply/prices/financial/fiscal/mining and the joint model keeps those.
% AU_IB_NM_TARGET_LIVE carries the Zimic rename and is what the joint model actually runs.
fid_f = fopen('business_inv_block_report.txt', 'a');
fprintf(fid_f, '\n=== M6 STAGE 7 STEP F: dln_ib_1 and dln_ib_star_bar (PORTED, READ not typed) ===\n');
fprintf(fid_f, '  %-24s = %+.16g   <- production lambda_hyst (CLOSED = 0)\n', 'au_hyst_lam', pval('au_hyst_lam'));
fprintf(fid_f, '  %-24s = %+.16g   <- production kappa_ib_y\n', 'au_kappa_ib_y', pval('au_kappa_ib_y'));
fprintf(fid_f, '  ⛔ AU_DLN_IB_STAR_BAR is a STRUCTURAL ZERO (lambda_hyst = 0, CLOSED register item),\n');
fprintf(fid_f, '  written out rather than dropped and ASSERTED zero against the compiled model.\n');
fprintf(fid_f, '  ⛔⛔ AU_DLN_IB_AGG_L1 IS NOT AU_DLN_IB1. This block already carried\n');
fprintf(fid_f, '  AU_DLN_IB1 = diff(log(AU_IB_NM(-1))), the NON-MINING lag inside the PAC host;\n');
fprintf(fid_f, '  production dln_ib_1 lags the AGGREGATE. A name match would have substituted one\n');
fprintf(fid_f, '  for the other silently. CONTROL: std(AU_DLN_IB_AGG_L1) = %.6e > 0.\n', f_dlnib_std);
fprintf(fid_f, '\nBUSINESS INV BLOCK: PORTED\n');   % re-emitted last: run_step.sh reads `tail -1`
fclose(fid_f);

cherrypick('business_inv', fullfile('..', 'simulation', 'estimation', 'business_inv'), ...
    {'AU_BINV_PAC', 'AU_BINV_TARGET', 'AU_IB_NM_TARGET_LIVE', 'AU_DLN_IB1', 'AU_Q_GAP', ...
     'AU_IB_NM_HAT', ...
     'AU_DLN_IB_AGG_L1', 'AU_DLN_IB_STAR_BAR', ...   % M6 STAGE 7 STEP F
     'AU_IB_STAR_L', 'AU_DF_G'}, false);   % ROW SP.K4: the accelerator's identity                        % M6 STAGE 7 STEP L1

% ⭑ The laws must ARRIVE, not just be listed: a missing cherrypick "does not fail loudly"
% (§1.-99) and the mint reads PARAMETERS, so Check B would read GREEN over a dead channel.
cp_dir = fullfile('..', 'simulation', 'estimation', 'business_inv');
cp_txt = fileread(fullfile(cp_dir, 'model.inc'));
cp_end = fileread(fullfile(cp_dir, 'endogenous.inc'));
assert(contains(cp_txt, 'AU_IB_NM_HAT =') && contains(cp_end, 'AU_IB_NM_HAT'), ...
    'cherrypick: AU_IB_NM_HAT has no law in the aggregated block -- the channel would be DEAD.');
fprintf('cherrypick: AU_IB_NM_HAT arrived with its law\n');
assert(contains(cp_txt, 'AU_DF_G =') && contains(cp_end, 'AU_DF_G'), 'cherrypick: ROW SP.K4 AU_DF_G has no law in the aggregated block -- the accelerator would be DEAD.');

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('business_inv block: estimated, cherrypicked\n');
type('business_inv_block_report.txt');
