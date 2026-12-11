% AUSPAC price block — the HOST FIDELITY-PORTED (register §1.-73 built it; rule P55
% wrote the port and was killed on the WAGE side (§1.-143); rule P56 LANDS the price host
% ALONE, driver NEXT_SESSION_dd_twin_PQ_FIRST.md §1 row 1 under RE-ORDER RULE R2).
% Runs with CWD = auspac/blocks/. Cherrypicks to ../simulation/estimation/prices/ and
% re-saves dbase_updated. RNG seeded: pac.estimate.nls 'annealing' is stochastic.
%
% WHAT P55 CHANGED, and what it did NOT. The COMPANION half of the port order's row 1 was
% already paid: every one of production's live piQ_hat loadings is a declared Design II
% component with a weight DERIVED from model_object.json (§1.-97/-98). P55 ports the HOST
% — production's b0_pQ / b1_pQ / b2_pQ speeds and its gamma_ulc_nm / gamma_uck_nm cost
% legs, which had never been ported. theta_rer, rho_pQ_aux and a_pQ_GST are S-3 items,
% sized and recorded in research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_P55.md
% §4; the derivation of every ported leg is in prices.mod's header.
%
% ⚠⚠⚠ THE NATIVE FIT IS KEPT AND RE-RUN EVERY CYCLE, and that is deliberate (rule P55 §5
% F-2, P54's finding). The P48 "ARCHIVED NATIVE" template reads the superseded value out
% of aux/auspac_model_object.json — which the seal cycle RE-EXPORTS at the end of every
% cycle, so by the next run the "archive" IS the ported value. check_provenance.py
% (Check V) compares EVERY tagged value line against the live value, so a classified
% archive line carrying a superseded number is a hard FAIL. An estimate RE-DERIVED FROM
% DATA cannot go stale, so pac.estimate.nls runs first and the port overwrites it before
% cherrypick; the natives are printed under a header containing the word "comparator",
% which Check V's HEADER_RULES classifies to nothing.
%
% ⚠⚠ blocks/wages.m READS au_ecm_pac_pq OUT OF THIS BLOCK'S REPORT (pval_block, the first
% `name = [-+]number` match) — the financial.m:41 trap, second instance. The PORTED value
% must stay the FIRST `=`-form occurrence in prices_block_report.txt; the native
% comparator is printed WITHOUT an `=`. Check pval_block callers before re-laying out
% this report.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
% ⭑⭑⭑ PQ1 -- THE REGRESSAND IS AU_PQ_NM, NOT AU_PQ, AND THIS ONE LINE IS WHY THE ECM IS
% LEVEL-CONSISTENT. au_price_tar_const is estimated as the mean of (regressand - unit labour
% cost); the host error-corrects on AU_PQ_TARGET(-1) - log(AU_PQ_NM(-1)). Leaving this on the CPI
% while the host moved to the VA deflator would centre the markup on one series and correct the
% other -- a level offset of log(CPI/dfd), which drifts +0.0834 %/q across the sample (PREREG M1).
dbase.AU_PQ_tmp = log(dbase.AU_PQ_NM);   % the O-target block is written in logs

% §1.-97 STATE PORT: the inflation-gap weight is READ from the compiled production model
% and never typed (consumption.m:21's convention — the §1.-90 lesson is that a typed
% companion-space number is how the wrong object gets loaded). The /100 is the PERCENT ->
% LOG-LEVEL bridge, carried here and in the .mod's placeholder comment and nowhere else.
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(strcmp({PJ.param.name}, nm)).value;
pprod = auspac_fuel_lookup(pprod);   % ROW FW (register §1.-1117): w_m_e, w_m_ne read the ABS fuel share
% ⚠ HISTORICAL NOTE, kept because it is the reason the derive-never-type convention exists here:
% four target weights used to be TYPED decimal literals in prices.mod and a_pQ_y_w had drifted by
% 5.9e-04 relative before §1.-97 made them derived. [superseded] Those five loose weights are now
% RETIRED entirely -- M2 replaces the loose decomposition with production's own var_piQ_hat.


% ---- P55: THE HOST PORT. Production's compiled speeds and cost legs, READ (never typed).
% Unit reasoning in prices.mod's header; every bridge is visible here and nowhere else.
port_host = struct( ...
    'au_ecm_pac_pq', 0.05, ...                                        % ROW WP3 (rulings R423/R424, register §1.-1153/-1154): CALIBRATED at FR-BDF's 2026 update Table 3.3.3 beta0 (R425; AGAINST the native 0.0216, t 2.2: disclosed) [superseded: pprod('b0_pQ') 0.2577]
    'au_pq_pac_L1',  pprod('b1_pQ'), ...                              % 1:1, lagged own inflation
    'au_pq_ulc_sr',  0);                                              % ROW WP3 (rulings R423/R424, register §1.-1153/-1154): 0, FR-BDF has no short-run ULC leg (native insignificant) [superseded: pprod('gamma_ulc_nm')]
% the two NEW host legs, set BEFORE nls so it holds them fixed at the ported value
port_new = struct( ...
    'au_pq_ygap_sr', 0.09, ...     % ROW RV1 (RDP review 2026-12-02, comments 26/14, D1; register 1.-1236): FR-BDF wp736 Table 4.4.3 beta2 = 0.09 on the WHOLE-ECONOMY gap, CALIBRATED (production's b2_pQ is wrong-signed and insignificant), loaded on AU_YHAT_NM_DEM, the market gap's CONTRIBUTION, which moves 0.85-0.94 x AU_Y_GAP on every demand shock in R0 and MCE (0.64-0.69 on eps_g) while the unweighted market gap runs 1.5-1.6 x it (research/model_build/programmes/rdp_review_rows_2026-12-02/evidence/D1_gap_read.txt), so 0.09 undivided is the like-for-like loading. [superseded: 0.09 / pprod('w_qn_nm') = 0.1544, row DH4.3, register 1.-673: 0.09 on the unweighted market gap]. NO /100 (log-fraction on both sides)
    'au_pq_uck_sr',  pprod('gamma_uck_nm') / 100, ...                 % percent/q -> fraction
    'au_pq_rer',     pprod('theta_rer')*port_host.au_ecm_pac_pq/pprod('b0_pQ'));   % ROW AU2.B1 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): the reference's LONG-RUN loading theta_rer kept at the imposed speed, x (imposed speed au_ecm_pac_pq / the reference speed b0_pQ), the rule of row CO4 = 0.0013; the /100 is INSIDE the fold AU_RER_PQ_GAP. [superseded 2026-11-15, row AU2.B1] pprod('theta_rer'), 1:1 = 0.0067, which with the speed at 0.05 (row WP3) was 5.3 times the reference's long-run effect

% ---- PQ1: production's pi_c law (au_pac.mod:3063), READ and never typed. All five are 1:1 --
% every term of that equation is PERCENT in production and every term of AUSPAC's AU_CPI is
% PERCENT too, so NO bridge belongs here; the two *100 AUSPAC needs are in the .mod, on the
% log-difference terms, and visible there.
port_pc = struct( ...
    'au_pc_rho',       pprod('rho_pc'), ...
    'au_pc_omega',     pprod('omega_pc'), ...
    'au_pc_w_nm',  pprod('w_c_nm_core'), ...
    'au_pc_w_nmk', pprod('w_c_nmk_core'), ...
    'au_pc_gst',    pprod('alpha_GST'), ...
    'au_b_ecm_pc',  pprod('b_ECM_pc'));   % ROW N3.3: the CPI-level EC speed, READ

% ⭑⭑⭑ CONTROL PQ1-D — THE WEIGHTS SUM TO ONE. This is the property that gives the CPI a steady
% state equal to every other deflator's, and it is asserted rather than trusted because without
% it the model has NO BGP and every wall the battery reports would be measuring a drifting
% object. It is production's own arithmetic (0.8484 + 0.1516 = 1.0000 exactly), so a failure here
% means production moved and this port must be re-derived, not patched.
pc_sum = (1 - port_pc.au_pc_omega)*(port_pc.au_pc_w_nm + port_pc.au_pc_w_nmk) ...
         + port_pc.au_pc_omega;
assert(abs(pc_sum - 1) < 1e-12, ['prices PQ1-D FIRED: the CPI law''s weight nests sum to ' ...
    '%.16g, not 1. (1-omega_pc)*(w_c_nm_core + w_c_nmk_core) + omega_pc must be exactly 1 or ' ...
    'the CPI has no steady state. Re-derive the port against the compiled production model.'], pc_sum);

% ⚠ CONTROL PQ1-E IS **NOT** HERE, AND THE REASON IS A TRAP THIS FILE ALREADY ENCODES.
% pval() and set_param_value() read the COMPILED M_, which does not exist yet at this point in
% the script — this section only DERIVES the port from model_object.json. port_new above is
% structured the same way for the same reason: its struct is built here and its
% assert-then-apply loop runs ~600 lines below, after the block has compiled. PQ1-E follows
% port_new exactly. (First pass put the loop here and the pilot ABORTED with
% "pval: no compiled parameter named au_pc_rho" — kept in the record rather than quietly fixed.)

ok       = find(isfinite(dbase.AU_PQ.data) & isfinite(dbase.AU_PQ_NM.data) ...   % PQ1: the new host
              & isfinite(dbase.AU_COE.data) ...
              & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_PIW_GAP.data) ...
              & isfinite(dbase.AU_I_GAP.data) & isfinite(dbase.AU_Y_GAP.data) ...
              & isfinite(dbase.AU_YHAT_NM.data) ...
              & isfinite(dbase.AU_YHAT_NM_DEM.data) ...   % M6 S1
              & isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PROD_LAB.data) ...   % ROW 11.26
              & isfinite(dbase.AU_PI_GAP.data) & isfinite(dbase.AU_U_GAP.data) ...
              & isfinite(dbase.AU_RKB_GAP.data) & isfinite(dbase.AU_PIBAR.data));
% K6 (rule P55 §3): the new host regressor's mean-zero claim is ASSERTED, not assumed —
% P53's kill was a level auxiliary at -5.7 whose cold init kicked its host. AU_RKB_GAP is
% demeaned in build_dbase.m:145; diff() of a mean-zero state cannot carry that kick.
rkb_mean = mean(dbase.AU_RKB_GAP.data(isfinite(dbase.AU_RKB_GAP.data)));
assert(abs(rkb_mean) < 1e-3, ['prices: AU_RKB_GAP mean %.3e exceeds the 1e-3 K6 wall — ' ...
       'the diff() host leg would carry a cold-init kick (the §1.-88 / P53 class)'], rkb_mean);
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+prices', pwd())), rmdir('+prices', 's'); end
if isfolder(sprintf('%s/prices', pwd())), rmdir('prices', 's'); end

dynare('prices', 'nopreprocessoroutput', 'notime')

% ⚠ EVERYTHING BELOW RUNS AFTER dynare(): set_param_value writes to the LIVE M_, which does
% not exist until the preprocessor has run. Placing it above the compile call fails with a
% bare "Dot indexing is not supported for variables of type double" pointing at
% set_param_value's own line, not at the caller's -- measured 2026-08-26.
% ---- M2: production's var_piQ_hat (aux_pQ_nm.mod:211-212), PORTED leg by leg. This REPLACES the
% five loose target weights (a_pQ_*_w) with production's own PARTIAL-ADJUSTMENT law.
set_param_value('au_pq_hat_rho', pprod('rho_pQ_aux'));
set_param_value('au_pq_hat_y',   pprod('a_pQ_y'));      % RAW: the belief form has no /w_qn_nm
set_param_value('au_pq_hat_i',   pprod('a_pQ_i'));
set_param_value('au_pq_hat_pi',  pprod('a_pQ_pi'));
set_param_value('au_pq_hat_u',   pprod('a_pQ_u'));      % the /100 is VISIBLE in the .mod equation
set_param_value('au_pq_hat_w',   pprod('a_pQ_w'));
% ⭑⭑⭑ M6 STAGE 7 STEP D: production's LAST pQ_nm belief loading, and tau_GST_gap's own two
% coefficients. All three READ from the compiled model -- never typed.
% ⛔ NO BRIDGE on any of them, and each ground is stated:
%   au_pq_hat_gst  a_pQ_GST on a state built in production's own units (below) -- as a_pQ_w.
%   au_tau_gst_rho rho_tau_GST, a pure persistence, unit-free.
%   au_tau_gst_y   alpha_tau on AU_Y_GAP. Production's yhat_au is FRACTION (au_pac.mod:3345)
%                  and AU_Y_GAP is FRACTION (build_dbase.m:663) -- the SAME call
%                  consumption.m:198 makes for the sibling tau_PAYG_gap.
% ⭐ ROW AU2.F6 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): au_pq_hat_gst, the belief companion's loading of the market price's target on the GST gap, is IMPOSED 0. A value-added price at BASIC prices carries no GST, and the ported
% a_pQ_GST = 0.05 [superseded 2026-11-15, row AU2.F6] read a FRACTION-class gap (AU_TAU_GST_GAP, row FC3) in a PERCENT-class law (AU_PQ_HAT is percent, no x100 bridge). Set HERE, before the history of AU_PQ_HAT
% below (agst_pqh) is built, so the history is the law the joint carries. The gap itself, its persistence au_tau_gst_rho and the consumer-price leg au_pc_gst*100*AU_TAU_GST_GAP (row FC3) are not touched.
set_param_value('au_pq_hat_gst',  0);
set_param_value('au_tau_gst_rho', pprod('rho_tau_GST'));
% ⭐ ROW FC2 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/evidence/fc_t0.txt): au_tau_gst_y, the GST gap's cyclical loading on AU_Y_GAP, is IMPOSED 0. It was the income-tax law's alpha_tau (0.05),
% never estimated for this gap: on the GST gap's own data (data/tax_rates_q.csv) the estimate is -0.016 (t -1.2) and the ported 0.05 is rejected (t -4.9), so the budget booked cyclical GST revenue no private
% account paid. [superseded 2026-11-14, row FC2] set_param_value('au_tau_gst_y', pprod('alpha_tau')). The history recursion below (ay_gst) and its residual res_pq_taugst read the model value, so law = history.
% The belief-companion loading au_pq_hat_gst, the persistence au_tau_gst_rho and alpha_tau itself (the income-tax gap) are unchanged.
set_param_value('au_tau_gst_y',   0);
assert(pval('au_pq_hat_gst') == 0 ...   % ROW AU2.F6: imposed 0; [superseded 2026-11-15] abs(pval('au_pq_hat_gst') - pprod('a_pQ_GST')) < 1e-15
    && abs(pval('au_tau_gst_rho') - pprod('rho_tau_GST')) < 1e-15 ...
    && pval('au_tau_gst_y') == 0, ...
    'M6 S7D / ROW FC2 / ROW AU2.F6: the tau_GST port did not take (au_tau_gst_y and au_pq_hat_gst must be the imposed 0)');
% ⚠ THE /w_qn_nm IS DELIBERATELY GONE from au_pq_hat_y and its absence is the port. Production's
% COMPANION writes a_pQ_y*yhat_nm RAW (aux_pQ_nm.mod:212); the /w_qn_nm belongs to the LIVE form's
% yhat_nm_dem, which is ALREADY share-scaled (au_pac.mod:3156), so dividing UN-scales it rather
% than converting an aggregate to a non-mining gap. It over-weighted this leg by 1/0.583 = 1.715x.
assert(abs(pval('au_pq_hat_y') - pprod('a_pQ_y')) < 1e-15, 'M2/pQ: au_pq_hat_y must be a_pQ_y RAW');
assert(abs(pval('au_pq_hat_rho') + 0 - pprod('rho_pQ_aux')) < 1e-15, 'M2/pQ: rho did not take');

% ---- M2: production's var_pi_w_gap (aux_pQ_nm.mod:203-204).
% ⛔⛔ THESE THREE ARE COMPANION-ONLY: model_facts.py answers "not a parameter" for all of them,
% so they CANNOT be read from model_object.json and must be TYPED with a file:line citation --
% the one case AUSPAC's "never type a ported number" rule cannot cover. It is made
% SELF-ASSERTING instead: the guard below re-reads the companion file and fails if the literal
% here ever stops matching it, which is the same protection pprod() gives everywhere else.
piw_port = struct('rho', 0.21, 'pi', 0.35, 'u', -0.05);   % aux_pQ_nm.mod:96 (READ-ONLY)
aux_txt  = fileread(fullfile('..', '..', 'archive', 'aux', 'aux_pQ_nm.mod'));
rd = @(nm) str2double(regexp(aux_txt, ['(?<=\<' nm '\s{0,40}=\s{0,40})[-+]?[\d.]+'], 'match', 'once'));
assert(abs(rd('rho_pi_w_gap') - piw_port.rho) < 1e-12 && abs(rd('a_w_pi') - piw_port.pi) < 1e-12 ...
    && abs(rd('a_w_u') - piw_port.u) < 1e-12, ...
    'M2/pQ: a typed var_pi_w_gap coefficient no longer matches archive/aux/aux_pQ_nm.mod — re-read it');
set_param_value('au_piw_rho', piw_port.rho);
set_param_value('au_piw_pi',  piw_port.pi);
set_param_value('au_piw_u',   piw_port.u);

% ---- M2: AU_PQ_HAT is a CONSTRUCTED companion state, so PAC's NLS needs a history. Run
% production's own var_piQ_hat on AUSPAC's observed forcing. PERCENT class, SS = 0.
% ⭑⭑⭑ M6 STAGE 7 STEP D. THE a_pQ_GST LEG IS NOW IN BOTH -- and the sentence that stood here,
% "⚠ The a_pQ_GST leg is absent from the CONSTRUCTION as well as from the equation", is
% DISCHARGED rather than deleted: it named the exact obligation this step pays, which is that
% the history must be generated by the law the model carries or the mint fits an h to a series
% the model cannot reproduce (§6 trap 2; it broke WALL 1 at two earlier steps).
%
% tau_GST_gap's history: unobserved directly, built recursively from production's LIVE law
% (au_pac.mod:3345, rho_tau_GST + alpha_tau*yhat_au(-1)) on AUSPAC's Y-gap data with ZERO
% innovations -- the SAME construction consumption.m:196-200 uses for the sibling tau_PAYG_gap
% (au_pac.mod:3348), which is adjudicated PORT. res_pq_taugst = 0 then fits the live law
% EXACTLY by construction, and the state gets an honest, non-degenerate history rather than
% sitting in Check J's "state never moves" blind spot.
% ⭑⭑⭑ WHY THIS NEEDS NO UNIT DECISION. The recursion is production's own law driven by
% AU_Y_GAP, which is FRACTION (build_dbase.m:663) exactly as production's yhat_au is. So the
% emitted series is in production's units for tau_GST_gap WHATEVER THOSE UNITS ARE -- the
% construction is unit-class COVARIANT. That matters because production's own class is
% internally inconsistent (five readers say FRACTION, pi_c's alpha_GST and eps_tau_GST's
% stderr 0.10 say PERCENT); see PREREG_M6_S7D_TAU_GST.md §1.2/§5. The one PERCENT-flavoured
% input, eps_tau_GST, is structurally EXCLUDED here because innovations are zero.
% ⛔ TRAP 17: this block sits ABOVE the AU_PQ_HAT loop that reads it, and above every dyn_ols
% call (trap 11). A construction placed below its reader is not a construction.
rho_gst = pprod('rho_tau_GST'); ay_gst = pval('au_tau_gst_y');   % ROW FC2: the model value (imposed 0), so the law the residual below is taken against is the law the joint carries. [superseded 2026-11-14, row FC2] pprod('alpha_tau')
Gy = dbase.AU_Y_GAP.data; fing = isfinite(Gy);
tg = nan(size(Gy)); i0g = find(fing, 1); tg(1:i0g) = 0;   % tau_GST_gap's SS is 0
for t = i0g+1:numel(Gy)
    if fing(t-1), tg(t) = rho_gst*tg(t-1) + ay_gst*Gy(t-1);
    else,         tg(t) = rho_gst*tg(t-1);
    end
end
% ⭐ ROW SP.M2 (register §1.-952/-953, R304): DATA OVERLAY -- the GST gap is the indirect-tax rate (GST + sales taxes)/nominal consumption less its
% own mean in each tax regime (step at 2000Q3), data/tax_rates_q.csv; res_pq_taugst = data minus the law on data lags. [superseded 2026-10-22, row
% SP.M2] the law's history (tg above, ~0 throughout).
m2_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');
m2_k = str2double(extractBefore(m2_T.date, 'Q'))*4 + str2double(extractAfter(m2_T.date, 'Q')) - 1;
m2_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m2_kr = m2_q1(1)*4 + m2_q1(2) - 1 + (0:dbase.nobs-1)';
m2_c = @(col) arrayfun(@(k) h2a_pick(m2_T.(col), m2_k, k), m2_kr);
m2_g = m2_c('gst_gap'); m2_g(~isfinite(Gy)) = NaN; m2_rg = zeros(size(tg));
assert(all(isfinite(m2_g(i0g:end))), 'prices ROW SP.M2: the GST data do not cover the window');
tg(i0g:end) = m2_g(i0g:end);
for t = i0g+1:numel(Gy), if fing(t-1), m2_rg(t) = tg(t) - (rho_gst*tg(t-1) + ay_gst*Gy(t-1)); else, m2_rg(t) = tg(t) - rho_gst*tg(t-1); end, end
fprintf('prices ROW SP.M2: the GST gap on DATA (within-regime) -- sd %.5f, residual mean %+.5f sd %.5f\n', std(tg(i0g:end)), mean(m2_rg(i0g+1:end)), std(m2_rg(i0g+1:end)));
dbase.AU_TAU_GST_GAP = dseries(tg, dbase.dates(1), 'AU_TAU_GST_GAP');
dbase.res_pq_taugst  = dseries(m2_rg, dbase.dates(1), 'res_pq_taugst');   % ROW SP.M2
% C2, the pre-registered control: a zero series would mint a loading of EXACTLY zero -- Check J's
% wired-and-weightless class, and WALL 6's whole reason for existing.
assert(std(dbase.AU_TAU_GST_GAP.data(isfinite(dbase.AU_TAU_GST_GAP.data))) > 0, ...
    'M6 S7D: AU_TAU_GST_GAP has no variation -- it would mint a loading of exactly zero');
% P3's disclosure number, printed into the report below rather than asserted: the state's own
% scale, which is what makes production's unit tension VISIBLE (PREREG §3 P3).
gst_std = std(dbase.AU_TAU_GST_GAP.data(isfinite(dbase.AU_TAU_GST_GAP.data)));

rho_pqh = pprod('rho_pQ_aux'); ay_pqh = pprod('a_pQ_y');  ai_pqh = pprod('a_pQ_i');
api_pqh = pprod('a_pQ_pi');    au_pqh = pprod('a_pQ_u')/100; aw_pqh = pprod('a_pQ_w');
agst_pqh = pval('au_pq_hat_gst');   % ROW AU2.F6: the model value (imposed 0), so the companion history is the law the joint carries. [superseded 2026-11-15, row AU2.F6] pprod('a_pQ_GST') = 0.05
% ⭑⭑⭑ M5 STEP E: THE FORCING IS AU_YHAT_NM, matching the equation, which now reads
% production's own yhat_nm. ⛔ §6 trap 2 -- the equation and the history must agree, and it
% broke WALL 1 at both of the last two steps. A history left on AU_Y_GAP would be a series
% the equation cannot generate.
Yp = dbase.AU_YHAT_NM.data; Ip = dbase.AU_I_GAP.data; Pp = dbase.AU_PI_GAP.data;
Up = dbase.AU_U_GAP.data; Wp = dbase.AU_PIW_GAP.data;
% ⭐ CONTROL SP.DN4-C1 (R349, register §1.-1038): AU_PIW_GAP's history IS the joint law (prices.mod AU_PIW_LIVE) evaluated on dbase.AU_W, dbase.AU_PROD_LAB (supply, 4c) and AU_PIBAR, to 1e-12 over
% the WHOLE series (same finite set), and res_AU_PIW_GAP is absent or zero. It fails on the demeaned history (AUSPAC_DN4_PIW_GAP=0 skips it). B1: 1995Q1+ mean +0.0104, sd 1.0884, launch +0.5444.
if ~strcmp(getenv('AUSPAC_DN4_PIW_GAP'), '0')
    dn4_law = [NaN; 100*(diff(log(dbase.AU_W.data)) - diff(dbase.AU_PROD_LAB.data))] - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data; dn4_law(~isfinite(dbase.AU_PIBAR.data)) = NaN;   % ROW WT
    assert(isequal(isfinite(dn4_law), isfinite(Wp)), 'prices ROW SP.DN4 (C1): AU_PIW_GAP and its law are finite on different quarters');
    dn4_d = max(abs(Wp(isfinite(Wp)) - dn4_law(isfinite(Wp))));
    assert(dn4_d < 1e-12, 'prices ROW SP.DN4 (C1): AU_PIW_GAP is not 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR (max |diff| %.3e) -- the history is not the live law', dn4_d);
    if any(strcmp(dbase.name, 'res_AU_PIW_GAP')), assert(max(abs(dbase.res_AU_PIW_GAP.data(isfinite(dbase.res_AU_PIW_GAP.data)))) < 1e-12, 'prices ROW SP.DN4 (C1): res_AU_PIW_GAP is on the dbase and not zero'); end
    dn4_i95 = find(dbase.dates == dates('1995Q1'), 1); dn4_w = Wp(dn4_i95:end); dn4_w = dn4_w(isfinite(dn4_w));
    fprintf('prices ROW SP.DN4 (C1): AU_PIW_GAP == the law to %.1e over %d quarters; 1995Q1+ mean %+.4f sd %.4f, launch %+.4f %%/q\n', dn4_d, nnz(isfinite(Wp)), mean(dn4_w), std(dn4_w), Wp(find(isfinite(Wp), 1, 'last')));
end
Tp = dbase.AU_TAU_GST_GAP.data;   % M6 S7D -- built immediately above
finp = isfinite(Yp) & isfinite(Ip) & isfinite(Pp) & isfinite(Up) & isfinite(Wp) & isfinite(Tp);
xp = nan(size(Yp)); i0p = find(finp, 1); xp(1:i0p) = 0;   % piQ_hat's SS is 0
for t = i0p+1:numel(Yp)
    if finp(t-1)
        xp(t) = rho_pqh*xp(t-1) + ay_pqh*Yp(t-1) + ai_pqh*Ip(t-1) + api_pqh*Pp(t-1) ...
              + au_pqh*Up(t-1) + aw_pqh*Wp(t-1) + agst_pqh*Tp(t-1);
    else
        xp(t) = rho_pqh*xp(t-1);
    end
end
dbase.AU_PQ_HAT = dseries(xp, dbase.dates(1), 'AU_PQ_HAT');
assert(std(dbase.AU_PQ_HAT.data(isfinite(dbase.AU_PQ_HAT.data))) > 0, ...
    'AU_PQ_HAT has no variation -- it would mint a loading of exactly zero');

% ======================================================================
% ⭑ M6 STAGE 4 — production's report-only deflator Phillips (au_pac.mod:3454), the ONLY
% row of that stage whose inputs AUSPAC has AND whose production reader closure is empty.
% Pre-registered in DECISION_RULE_M6S4.md; the blocker map for the other 33 is in its §1.
% Every constant READ from the compiled model, asserted to 1e-12, never typed.
port_yed = struct('au_lambda_yed', pprod('lambda_yed'), ...
                  'au_theta_yed',  pprod('theta_yed'), ...
                  'au_gamma_yed_w', pprod('gamma_yed_w'));
fn_yed = fieldnames(port_yed);
for k = 1:numel(fn_yed), set_param_value(fn_yed{k}, port_yed.(fn_yed{k})); end
yedworst = 0; yedname = '';
for k = 1:numel(fn_yed)
    d = abs(pval(fn_yed{k}) - port_yed.(fn_yed{k}));
    if d > yedworst, yedworst = d; yedname = fn_yed{k}; end
end
assert(yedworst < 1e-12, 'prices: M6 STAGE 4 port failed, worst |diff| %.3e on %s', yedworst, yedname);

% ⛔ THE EQUATION CARRIES NO RESIDUAL, BECAUSE PRODUCTION'S CARRIES NO SHOCK. So the history
% must be generated by the law EXACTLY (§6 trap 2 -- the equation and the history must agree,
% which broke WALL 1 twice), not proxied. SS is pibar_au's own level, so the burn-in seeds at
% the first finite anchor rather than at zero: seeding a percent-class object at 0 would
% inject a spurious -0.6 %/q initial condition and the AR(0.5) would carry it for a decade.
Bp = dbase.AU_PIBAR.data; Gp = dbase.AU_Y_GAP.data; Wq = dbase.AU_PIW_GAP.data;
finy = isfinite(Bp) & isfinite(Gp) & isfinite(Wq);
yq = nan(size(Bp)); i0y = find(finy, 1); yq(1:i0y) = Bp(i0y);
for t = i0y+1:numel(Bp)
    if finy(t-1)
        yq(t) = port_yed.au_lambda_yed*yq(t-1) + (1 - port_yed.au_lambda_yed)*Bp(t) ...
              + port_yed.au_theta_yed*Gp(t-1) + port_yed.au_gamma_yed_w*Wq(t-1);
    else
        yq(t) = yq(t-1);
    end
end
dbase.AU_PIQ_PHIL_REP = dseries(yq, dbase.dates(1), 'AU_PIQ_PHIL_REP');
% The equation is residual-free, so the series MUST satisfy it to machine precision or
% calibrateresiduals has nothing to absorb the difference. Asserted here, on data, before the
% model runs -- the supply.m control-C1 idiom.
chk = nan(size(yq));
for t = i0y+1:numel(Bp)
    if finy(t-1) && finy(t)
        chk(t) = yq(t) - (port_yed.au_lambda_yed*yq(t-1) + (1 - port_yed.au_lambda_yed)*Bp(t) ...
               + port_yed.au_theta_yed*Gp(t-1) + port_yed.au_gamma_yed_w*Wq(t-1));
    end
end
assert(max(abs(chk(isfinite(chk)))) < 1e-12, ...
    'prices: AU_PIQ_PHIL_REP history does not satisfy its own residual-free law (max %.3e)', ...
    max(abs(chk(isfinite(chk)))));
% ======================================================================

% ======================================================================
% ⭑⭑ M6 STAGE 8 ITEM C — THE BUSINESS-INVESTMENT DEFLATOR PAIR (au_pac.mod:3067, :2310).
% ⛔ TRAP 17 / rule 13: this block sits ABOVE every dyn_ols call in this file, because
% dyn_ols PARSES the .mod and AU_PI_IB / AU_P_IB_L / res_AU_PI_IB must exist in dbase first.
% ⛔⛔ CONTROL C-C2 — BOTH DIRECTIONS OF §6.1, AND IT RUNS BEFORE ANYTHING IS BUILT.
% The omitted leg must be a TRUE ZERO and the dropped leg must be a TRUE DEBT. If alpha_pib
% ever leaves zero the omission becomes a silent understatement; if b_ECM_pib ever reaches
% zero then the row is not PARTIAL at all and should be re-pinned PORT. Either way the
% adjudication in prices.mod's [C] header stops being true, and this is what says so.
assert(pprod('alpha_pib') == 0, ...
    ['prices ITEM C (C-C2): alpha_pib is NO LONGER ZERO (%.12g). The alpha_pib*piQ leg is ' ...
     'OMITTED from AU_PI_IB on the ground that it is identically zero, so the equation now ' ...
     'UNDERSTATES production. Write the leg (AUSPAC''s only piQ is the AU_PI_GAP + AU_PIBAR ' ...
     'CPI-for-VA substitution, so it lands SUBST) or re-adjudicate the row.'], pprod('alpha_pib'));
assert(pprod('b_ECM_pib') ~= 0, ...
    ['prices ITEM C (C-C2): b_ECM_pib is now ZERO. The dropped ECM leg was the ONLY reason ' ...
     'AU_PI_IB is PARTIAL and the only reason AU_P_IB_L has no reader. [superseded] NL7-F2 2026-09-27: AU_P_IB_L now has readers (AU_IBN_L, AU_RP_K, AU_EN_IB, AU_PI_IB) via the ECM leg. Re-pin pi_ib PORT.']);
% ⭐ CONTROL A-C5 (STAGE A, the INVERSE class extended rather than replaced). The ECM leg
% below is written ONLY because both of its constants are live in production. If either ever
% goes to zero the leg becomes a structural zero that should be written OUT (trap 11), and
% this is what says so before anything is built.
assert(pprod('omega_pib') ~= 0 && pprod('omega_pib') ~= 1, ...
    ['prices STAGE A (A-C5): omega_pib = %.12g is degenerate. The p_IB star level is a ' ...
     'BLEND of the VA deflator and the import price; at 0 or 1 it is one of them and ' ...
     'AU_P_IB_STAR_L should be re-written, not re-weighted.'], pprod('omega_pib'));
port_pib = struct('au_rho_pib',    pprod('rho_pib'), ...
                  'au_alpha_pib',  pprod('alpha_pib'), ...
                  'au_beta_pib_m', pprod('beta_pib_m'), ...
                  'au_pib_wq',     pprod('omega_pib'), ...
                  'au_b_ecm_pib',  pprod('b_ECM_pib'), ...
                  'au_piss_au',   pprod('pi_ss_au'));
fn_pib = fieldnames(port_pib);
for k = 1:numel(fn_pib), set_param_value(fn_pib{k}, port_pib.(fn_pib{k})); end
pibworst = 0; pibname = '';
for k = 1:numel(fn_pib)
    d = abs(pval(fn_pib{k}) - port_pib.(fn_pib{k}));
    if d > pibworst, pibworst = d; pibname = fn_pib{k}; end
end
assert(pibworst < 1e-12, 'prices ITEM C: port failed, worst |diff| %.3e on %s', pibworst, pibname);

% ⚠ NO DATA. AUSPAC's panel carries no business-investment deflator, so the history is
% GENERATED BY THE PORTED LAW with res_AU_PI_IB identically zero -- the res_pq_taugst /
% AU_PIQ_PHIL_REP idiom above. Seeded at AU_PIBAR's own first finite level, NOT at 0: pi_ib
% is PERCENT-class with SS = pibar_au (its four weights sum to 1), and seeding a percent
% object at zero would inject a spurious -0.6 %/q initial condition that the AR(0.47) would
% carry for years. Exactly the reason AU_PIQ_PHIL_REP seeds the same way.
% ⭑⭑⭑ LADDER ROW 2.1 / PHASE C STEP 2 (2026-09-03) -- THE §1.-266(11) REORDER, RE-APPLIED.
% Prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_1_PI_M_THETA_RER_JOINT.md.
% [superseded] this line read `Mp = dbase.AU_PI_M.data; ... finc = isfinite(Mp) & isfinite(Bq)`,
% capturing the belief core's AR STAND-IN (belief_core_dbase.m:125) ONCE, and every object below
% (AU_P_M_L, AU_PI_IB, the AU_PI_C history, the res_AU_PQ_C fit) consumed THAT series. Battery C2A
% put the composite in imports.m (PILOT 7e) and broke WALL 1 at 2.941e-01 (§1.-265(4)); C2B built
% the history HERE, upstream of every consumer, and WALL 1 went to 6.708e-09 (§1.-266(1)).
% ⛔ TWO FORCED CONSEQUENCES (ADDENDUM_PHASE_C2_REORDERING.md §A3): (1) STAGE A's launch mask can
% no longer read AU_PI_M, which is now a DOWNSTREAM object of this block -- `finc` is isfinite(Bq)
% alone, and CONTROL C2-C8 asserts the index is UNCHANGED so STAGE A's histories are bit-identical;
% (2) the pml / pibstar / pib / pibl recursion MOVES BELOW the composite and seeds at the
% composite's first finite quarter with AU_P_IB_L on the ECM-ZERO-AT-LAUNCH base (§8.3).
Mp_ret = dbase.AU_PI_M.data;      % the RETIRED stand-in, kept ONLY for controls C2-C4 / C2-C8
Bq = dbase.AU_PIBAR.data;
% ⭐ ROW SP.H2a (R280, register §1.-917, audit H2): the EXPENDITURE-DEFLATOR DATA the price laws stand for -- ABS 5206 T5 implicit price deflators
% (SA) and the 6457 SITC-3 fuel import price index, data/abs_expenditure_deflators_q.csv (data/build_expenditure_deflators_q.py). h2a_pi(col) is
% 100*dlog of a column on the dbase's quarters (NaN where the data is missing). Each family below overlays its law history with these.
h2a_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string'), ...
                   'abs_expenditure_deflators_q.csv');
h2a_k = str2double(extractBefore(h2a_T.date, 'Q'))*4 + str2double(extractAfter(h2a_T.date, 'Q')) - 1;
h2a_d1 = sscanf(char(dbase.dates(1)), '%dQ%d'); h2a_kr = h2a_d1(1)*4 + h2a_d1(2) - 1 + (0:dbase.nobs-1)';
h2a_lv = @(col) arrayfun(@(k) h2a_pick(h2a_T.(col), h2a_k, k), h2a_kr);
h2a_pi = @(col) [NaN; 100*diff(log(h2a_lv(col)))];
% ⭐ ROW SP.H2b (register §1.-926, audit H2): the SECTOR VA deflators the sector price laws stand for -- the SP.P1d build (5204 FY current-price
% benchmarks on 5206 T6 SA volumes, Denton within the year; 2025Q3..2026Q2 extrapolated with the benchmark ratio held), data/au_industry_deflators_q.csv.
h2b_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), ...
                   'au_industry_deflators_q.csv');
h2b_k = str2double(extractBefore(h2b_T.date, 'Q'))*4 + str2double(extractAfter(h2b_T.date, 'Q')) - 1;
h2b_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2b_T.(col), h2b_k, k), h2a_kr)))];
% ⭐ ROW SP.H2c (register §1.-928, audit H2): the CPI COMPONENTS the food and energy laws stand for -- ABS 6401, eight capitals, original; the quarterly
% dataflow ends 2025Q3 and ABS:CPI(2.0.0)'s quarterly growth is spliced on (data/build_cpi_components_q.py -> data/abs_cpi_components_q.csv).
h2c_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'abs_cpi_components_q.csv'), 'TextType', 'string'), ...
                   'abs_cpi_components_q.csv');
h2c_k = str2double(extractBefore(h2c_T.date, 'Q'))*4 + str2double(extractAfter(h2c_T.date, 'Q')) - 1;
h2c_pi = @(col) [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(h2c_T.(col), h2c_k, k), h2a_kr)))];
% ⭐ ROW SP.H5F-b (register §1.-931): the nominal TWI for AU_E_L's history (data/foreign_prices_q.csv, data/build_foreign_prices_q.py).
h5f_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'foreign_prices_q.csv'), 'TextType', 'string'), ...
                   'foreign_prices_q.csv');
h5f_k = str2double(extractBefore(h5f_T.date, 'Q'))*4 + str2double(extractAfter(h5f_T.date, 'Q')) - 1;
finc = isfinite(Bq);
i0c = find(finc, 1);
% ⭐ CONTROL C2-C8 -- the launch index under the new mask EQUALS the index the retired mask gave.
% Two independently computed indices; if they differ, STAGE A's base has moved and P9 is false.
i0c_ret = find(isfinite(Mp_ret) & isfinite(Bq), 1);
assert(i0c == i0c_ret, ...
    ['prices ROW 2.1 (C2-C8): STAGE A''s launch index moved (%d under isfinite(Bq) vs %d under the ' ...
     'retired mask). The VA-deflator histories would re-base; STOP.'], i0c, i0c_ret);
w_bar = 1 - port_pib.au_rho_pib - port_pib.au_alpha_pib - port_pib.au_beta_pib_m;

% ======================================================================
% ⭑⭑⭑ STAGE A (2026-09-01) — THE VA-DEFLATOR OBJECTS, BUILT BEFORE THE pi_ib RECURSION.
% ⛔⛔ THE ORDERING IS FORCED AND IT IS TRAP 7.7's CLASS. Adding the ECM leg makes AU_PI_IB and
% AU_P_IB_L MUTUALLY RECURSIVE -- pib(t) now reads the gap at t-1, and pibl(t) reads pib(t) --
% so the two loops that used to run in sequence MUST merge into one. And the gap needs
% AU_P_M_L, which ITEM E built BELOW this point, so [E1]'s loop moves UP to here. ITEM E keeps
% its dseries assignment and its controls; only the arithmetic's POSITION changed, and it is
% byte-for-byte the same arithmetic (CONTROL A-1 predicts AU_P_M_L's history is UNCHANGED).
% Both are normalised to 0 at the launch date -- the AU_P_QDW_LEVEL / AU_PCM_F_L convention.
% ⭑ ROW 2.1: [E1] pml MOVED AGAIN, this time DOWN, below the composite it now reads (see the
% ROW 2.1 block after PHASE C STEP 1). Only [E2] psl stays here: it reads AU_PIBAR alone.
psl  = nan(size(Bq)); psl(i0c)  = 0;
for t = i0c+1:numel(Bq)
    if finc(t)
        psl(t) = psl(t-1) + (Bq(t) - port_pib.au_piss_au);            % [E2] ln_P_star
    else
        psl(t) = psl(t-1);
    end
end

% [A1]/[A2a] the two VA-deflator levels. ⛔ THE 100* IS THE PERCENT BRIDGE AND IT IS THE ONE
% REAL RISK HERE (trap 40): AU_PQ_NM is an INDEX, au_piss_au is %/q. dpq IS production's
% (pQ_level_nm - pQ_level_nm(-1)), because AUSPAC hosts the same PAC equation in diff(log)
% form. ⚠ AU_PQ_NM's LAST quarter is NaN by construction (source ends 2025Q4, panel reaches
% 2026Q1), so the carry-forward guard is the AU_DLN_KM / AU_QNM_CYC idiom, not defensiveness.
pqnm = dbase.AU_PQ_NM.data;
dpq  = [NaN; 100*diff(log(pqnm))];
pqnml = nan(size(Bq)); pqnml(i0c) = 0;      % pQ_level_nm  on the family's launch base
pqcyc = nan(size(Bq)); pqcyc(i0c) = 0;      % pQ_level_nm_cyc, de-drifted, SS = 0
for t = i0c+1:numel(Bq)
    if isfinite(dpq(t))
        pqnml(t) = pqnml(t-1) + dpq(t);
        pqcyc(t) = pqcyc(t-1) + dpq(t) - port_pib.au_piss_au;
    else
        pqnml(t) = pqnml(t-1); pqcyc(t) = pqcyc(t-1);
    end
end
pqnml(~isfinite(pqnm)) = NaN; pqcyc(~isfinite(pqnm)) = NaN;
% ⭑ ROW 2.1: [A2b] pibstar and the pib / pibl recursion (ITEM C) with controls A-C2 / A-C3 MOVED
% BELOW the composite they read -- see the ROW 2.1 block after PHASE C STEP 1.

% ======================================================================
% ⭑⭑⭑ PHASE B (2026-09-01) — THE NOMINAL FX LEVEL AND THE COMMODITY PRICE IN AUD.
% au_pac.mod:2622-2627 and :2648. Prereg research/model_build/dd_twin_port/e_level_2026-09-01/PREREG_PHASE_B_E_LEVEL.md.
%
% ⛔⛔ THE RUN ORDER IS WHY THIS IS HERE AND NOT IN financial.m. AU_E_L needs AU_S_GAP/AU_S_BAR
% (financial, PILOT step 4b), AU_PCM_F_L (mining, step 5) and AU_PQ_NM_CYC (built above, step 7c).
% financial.m is the natural home and CANNOT WORK -- at step 4b the last two are not in dbase, and
% dyn_ols PARSES the .mod (trap 17 / run-rule 13). prices is the FIRST block where all four exist.
% [superseded 2026-09-03, ladder row 2.4b] the financial block now runs at PILOT 7c-ii, AFTER this one, and
% AU_S_BAR reaches this block from the 4b hoist financial_anchors.m; the ordering ground above is therefore
% historical -- the pair STAYS here as the record of where it was built and measured (PHASE B, §1.-262), not
% because financial.m could not now host it.
%
% ⛔ A JOINT RECURSION, the pib/pibl precedent above: AU_E_L(t) needs AU_PCM_AUD_L(t-1) and
% AU_PCM_AUD_L(t) needs AU_E_L(t), so ONE loop in time order.
% ⚠ NO DATA: the history is GENERATED BY THE PORTED LAW with res_AU_E_L identically zero (the
% AU_PI_IB / res_pq_taugst idiom). AUSPAC HAS a TWI series, but production's e_level is a
% MODEL-DETERMINED object and substituting data for it would be a different, undisclosed port.
sgp  = dbase.AU_S_GAP.data; sbr = dbase.AU_S_BAR.data; pcmf = dbase.AU_PCM_F_L.data;
% ⭐⭐⭐ THE INITIAL CONDITION IS THE WHOLE FIX, AND IT IS A FREE NORMALISATION USED ON PURPOSE.
% e_level's base is genuinely free: AUSPAC has no e_level data, and the only reader of AU_E_L
% is AU_PCM_AUD_L (this pair's own identity), which nothing outside the pair reads either.
% ⚠ THAT PRECISION IS CHECK T's DOING -- the first draft said "NOTHING else reads AU_E_L",
% which is FALSE, and the guard refused to let it stand.
% Setting it so the PPP disequilibrium is EXACTLY ZERO at launch is what reproduces production's
% steady state, where e_level, pcm_aud_level, pQ_level_nm_cyc AND s_bar are ALL zero (au_pac.mod
% :3820/:3824/:3566) and the anchor term is therefore 0. ⛔ The first attempt (battery PHB1) seeded
% eL at 0 instead and ABORTED with a 72.686 pp launch residual. Seeding at 0 is the convention for
% the price-LEVEL accumulators (AU_P_M_L, AU_P_QNM_L); it is the WRONG convention for an object
% whose equation contains an ERROR-CORRECTION TERM, because there the base sets the target.
eL   = nan(size(Bq));
pcmA = nan(size(Bq));
eL(1:i0c)   = pqcyc(i0c) + sbr(i0c) - pcmf(i0c);
pcmA(i0c)   = pcmf(i0c) + eL(i0c);
nppp = 0;
% ROW RX1 (R409, §1.-1131): the nominal law is the real-rate identity in differences -- the relative-price change d(pqcyc) - d(pcmf), 0 where undefined.
rx1_dp = [0; diff(pqcyc(:))] - [0; diff(pcmf(:))]; rx1_dp(~isfinite(rx1_dp)) = 0;
for t = i0c+1:numel(Bq)
    d_sg = sgp(t) - sgp(t-1);   if ~isfinite(d_sg), d_sg = 0; nppp = nppp + 1; end
    d_sb = sbr(t) - sbr(t-1);   if ~isfinite(d_sb), d_sb = 0; end
    ppp  = pcmA(t-1) - pqcyc(t-1) - sbr(t-1);
    if ~isfinite(ppp), ppp = 0; end
    eL(t)   = eL(t-1) + d_sg + d_sb + rx1_dp(t);   % ROW RX1 [superseded] - port_pib.au_lambda_ppp*ppp
    pcmA(t) = pcmf(t) + eL(t);
end
% ⭐ ROW SP.H5F-b (PREREG_SP_H5F Addendum C): DATA OVERLAY -- AU_E_L = -100*log nominal TWI (A$ per foreign currency) NET of the steady-state inflation
% differential (pi_ss_au - pi_ss_us per quarter; the law has no drift and the PPP leg's domestic price is net of the target), at the law's own seed at i0c
% (B-C2 holds); AU_PCM_AUD_L recomputed; res_AU_E_L = data minus the law on data lags. [superseded 2026-10-21, row SP.H5F-b] res_AU_E_L identically zero.
h5f_tw = -arrayfun(@(k) h2a_pick(h5f_T.twi_nom, h5f_k, k), h2a_kr) - (pprod('pi_ss_au') - pprod('pi_ss_us'))*((1:numel(Bq))' - i0c); h5f_res_e = zeros(size(eL));
assert(isfinite(h5f_tw(i0c)), 'prices ROW SP.H5F-b: the nominal TWI is missing at the PPP seed quarter');
eL(i0c:end) = h5f_tw(i0c:end) - h5f_tw(i0c) + eL(i0c); pcmA(i0c:end) = pcmf(i0c:end) + eL(i0c:end);
for t = i0c+1:numel(Bq)
    if isfinite(eL(t)) && isfinite(eL(t-1))
        d_sg = sgp(t) - sgp(t-1);   if ~isfinite(d_sg), d_sg = 0; end
        d_sb = sbr(t) - sbr(t-1);   if ~isfinite(d_sb), d_sb = 0; end
        ppp  = pcmA(t-1) - pqcyc(t-1) - sbr(t-1); if ~isfinite(ppp), ppp = 0; end
        h5f_res_e(t) = eL(t) - (eL(t-1) + d_sg + d_sb + rx1_dp(t));   % ROW RX1 [superseded] - port_pib.au_lambda_ppp*ppp
    end
end
fprintf('prices ROW SP.H5F-b: AU_E_L on DATA (nominal TWI net of the steady-state inflation differential) -- residual mean %+.3f sd %.3f; PPP gap at launch %+.3f\n', ...
        mean(h5f_res_e(i0c+1:end), 'omitnan'), std(h5f_res_e(i0c+1:end), 'omitnan'), pcmA(find(isfinite(pcmA) & isfinite(pqcyc), 1, 'last')) - pqcyc(find(isfinite(pcmA) & isfinite(pqcyc), 1, 'last')) - sbr(find(isfinite(pcmA) & isfinite(pqcyc), 1, 'last')));
eL(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN;
pcmA(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN;
dbase.AU_E_L       = dseries(eL,   dbase.dates(1), 'AU_E_L');
dbase.AU_PCM_AUD_L = dseries(pcmA, dbase.dates(1), 'AU_PCM_AUD_L');
dbase.res_AU_E_L   = dseries(h5f_res_e, dbase.dates(1), 'res_AU_E_L');   % ROW SP.H5F-b: data minus the law

% ⭐ CONTROL B-C1 — AU_PCM_AUD_L is RESIDUAL-FREE, so its history must satisfy its own written
% law to machine precision (the C-C1 / E-C6 / A-C6 idiom).
chk_b1 = pcmA - (pcmf + eL);
assert(max(abs(chk_b1(isfinite(chk_b1)))) < 1e-12, ...
    'prices PHASE B (B-C1): AU_PCM_AUD_L does not satisfy pcm_f_level + e_level (max %.3e)', ...
    max(abs(chk_b1(isfinite(chk_b1)))));
% ⭐⭐ CONTROL B-C2 — the PPP disequilibrium is EXACTLY ZERO at the launch date. THIS IS THE
% CONTROL THAT KILLED THE FIRST ATTEMPT, kept verbatim in its intent: if a raw index log level
% leaks in anywhere -- as AU_S_BAR's un-normalised base did -- this is O(10-100), not O(0).
ppp0 = pcmA(i0c) - pqcyc(i0c) - sbr(i0c);
assert(abs(ppp0) < 1e-12, ...
    ['prices PHASE B (B-C2): the launch-date PPP residual is %.6e, not 0. The anchor injects a ' ...
     'constant into a steady state that must be zero.'], ppp0);
% ⭐⭐ CONTROL B-C3 — THE ANCHOR MUST ACTUALLY MOVE (prereg kill clause R5). A PPP term that is
% constant is Check J's wired-and-weightless class wearing a name.
pppser = pcmA - pqcyc - sbr;
pppfin = pppser(isfinite(pppser));
ppp_rng = max(pppfin) - min(pppfin);
assert(ppp_rng > 1e-8, ...
    ['prices PHASE B (B-C3): the PPP disequilibrium does not move (range %.3e). The anchor is ' ...
     'inert and the port buys nothing -- REVERT rather than ship it.'], ppp_rng);
assert(nppp == 0, ...
    ['prices PHASE B (B-C3): AU_S_GAP was non-finite in %d quarter(s) after launch and its ' ...
     'difference was substituted with 0, so the history does NOT satisfy the written law.'], nppp);
% [superseded 2026-11-05, ROW RX1 (R409, §1.-1131)] CONTROL B-C4 (lambda_ppp is LIVE): RETIRED with the PPP leg -- the nominal law is the real-rate identity.
% ⭐ CONTROL B-C5 — AU_S_BAR must be ON THE NORMALISED BASE. This port is only correct because
% financial.m now applies au_pcom_norm; if that is ever reverted, the anchor silently targets a
% level ~85 pp away from production's and B-C2 alone would still pass (eL absorbs it at launch).
sbr_fin = sbr(isfinite(sbr));
assert(abs(mean(sbr_fin)) < 1e-8, ...
    ['prices PHASE B (B-C5): AU_S_BAR has mean %.4f, not 0 -- it is NOT on the au_pcom_norm ' ...
     'base and the PPP anchor targets the wrong level.'], mean(sbr_fin));
% ⚠ REPORTED, NOT ASSERTED: the anchor's SAMPLE MEAN. Launch-zero is the convention chosen; a
% mean-zero base is the alternative and this number is what would decide between them.
ppp_mean = mean(pppfin);
% ======================================================================
dbase.AU_PQ_NM_CYC   = dseries(pqcyc,   dbase.dates(1), 'AU_PQ_NM_CYC');
dbase.AU_P_QNM_L     = dseries(pqnml,   dbase.dates(1), 'AU_P_QNM_L');
% ⭑ ROW 2.1: AU_PI_IB / AU_P_IB_L / res_AU_PI_IB / AU_P_IB_STAR_L are written in the ROW 2.1
% block below, after the composite they read exists.

% ======================================================================
% ⭑⭑⭑ LADDER ROW 2.1 [RER] -- THE theta_rer FOLD's HISTORY (PREREG_PHASE_C0_THETA_RER.md §1,
% lifted verbatim; built and reverted ALONE at C0A, §1.-263, lands here WITH the composite).
% Both inputs PERCENT, the host is FRACTION: the /100 is the one visible bridge and it is INSIDE
% the fold, so au_pq_rer carries theta_rer's long-run loading with no further bridge: ROW AU2.B1 (2026-11-15) scales it by the imposed speed over the reference speed, au_pq_rer = theta_rer x au_ecm_pac_pq / b0_pQ [superseded 2026-11-15, row AU2.B1: au_pq_rer = theta_rer 1:1 = 0.0067]. ⛔ TRAP 17: above every dyn_ols / NLS call.
rerg = (pcmA - pqcyc)/100;
dbase.AU_RER_PQ_GAP = dseries(rerg, dbase.dates(1), 'AU_RER_PQ_GAP');
% ⭐ ROW RE (R433, register §1.-1165): the price law reads AU_RER_PQ_EQ = AU_RER_PQ_GAP - (AU_S_BAR - AU_S_BAR_REF)/100. The reference equals
% AU_S_BAR on history (build_dbase.m) -- ASSERTED, so the fold's history IS AU_RER_PQ_GAP's and nothing estimated moves (where either is
% missing the fold carries AU_RER_PQ_GAP, so no estimation sample shrinks).
re_sb = dbase.AU_S_BAR.data; re_ref = dbase.AU_S_BAR_REF.data; re_ok = isfinite(re_sb) & isfinite(re_ref);
assert(any(re_ok) && max(abs(re_sb(re_ok) - re_ref(re_ok))) < 1e-10, ...
    'prices ROW RE: AU_S_BAR_REF is not AU_S_BAR on history (max %.3e) -- the RER fold would move there', max(abs(re_sb(re_ok) - re_ref(re_ok))));
rereq = rerg; rereq(re_ok) = rerg(re_ok) - (re_sb(re_ok) - re_ref(re_ok))/100;
assert(max(abs(rereq(isfinite(rereq)) - rerg(isfinite(rereq)))) < 1e-12, 'prices ROW RE: the RER fold''s history differs from AU_RER_PQ_GAP''s');
dbase.AU_RER_PQ_EQ = dseries(rereq, dbase.dates(1), 'AU_RER_PQ_EQ');
% ⭐ CONTROL CR-1 -- residual-free, so the history satisfies its own law to machine precision.
chk_r1 = rerg - (pcmA - pqcyc)/100;
assert(max(abs(chk_r1(isfinite(chk_r1)))) < 1e-12, 'prices ROW 2.1 (CR-1): AU_RER_PQ_GAP law breach %.3e', ...
    max(abs(chk_r1(isfinite(chk_r1)))));
% ⭐ CONTROL CR-2 -- the gap MOVES and its contribution is reported in the host's own units.
rerg_fin = rerg(isfinite(rerg));
rer_rng  = max(rerg_fin) - min(rerg_fin);
rer_contrib = port_new.au_pq_rer*rer_rng;   % ROW AU2.B1: the leg's loading is the scaled one (port_new; the .mod placeholder is only set to it at the apply loop below)
assert(rer_rng > 1e-8, 'prices ROW 2.1 (CR-2): AU_RER_PQ_GAP does not move (range %.3e) -- the leg is inert', rer_rng);
% ⭐ CONTROL CR-3 (inverse class, trap 11) -- theta_rer is NON-ZERO in production.
assert(pprod('theta_rer') ~= 0, ...
    'prices ROW 2.1 (CR-3): production''s theta_rer is ZERO -- the leg is a structural zero and should be written OUT');
% ⭐ CONTROL AU2.B1-C1 (ROW AU2.B1, 2026-11-15) -- the loading is the reference's long-run loading at the imposed speed, theta_rer x au_ecm_pac_pq / b0_pQ = 0.0067*0.05/0.2577 = 0.0013, and it is not zero.
assert(port_new.au_pq_rer ~= 0 && abs(port_new.au_pq_rer - pprod('theta_rer')*port_host.au_ecm_pac_pq/pprod('b0_pQ')) < 1e-15 && abs(port_new.au_pq_rer - 0.0013) < 1e-6, ...
    'prices ROW AU2.B1: au_pq_rer = %.10f, want theta_rer x au_ecm_pac_pq / b0_pQ = 0.0013 (0.0067 x 0.05 / 0.2577)', port_new.au_pq_rer);
% ⭐ CONTROL CR-4 -- the Check D hazard, tested in THIS block's live list: au_pq_rer is in a
% SUBSTRING relation with NO compiled parameter (both directions), and production's theta_rer
% and theta_rer_com are DISTINCT values (so the two AUSPAC names must map to two objects).
% ⚠ BATTERY L21A ABORTED HERE on the first pass: the control read pval('au_theta_rer_com'),
% a FINANCIAL-block parameter that this block's M_ does not compile -- a control that reaches
% outside its own block's model object cannot run. Kept as a block-local test instead.
all_pn_r = pnames();
for j = 1:numel(all_pn_r)
    if strcmp(all_pn_r{j}, 'au_pq_rer'), continue; end
    assert(isempty(strfind(all_pn_r{j}, 'au_pq_rer')) && isempty(strfind('au_pq_rer', all_pn_r{j})), ...
        'prices ROW 2.1 (CR-4): au_pq_rer and %s are in a SUBSTRING relation (Check D). Rename one.', all_pn_r{j});
end
assert(abs(pprod('theta_rer_com') - pprod('theta_rer')) > 1e-6, ...
    'prices ROW 2.1 (CR-4): production''s theta_rer and theta_rer_com coincide -- the two auspac names would be one object');
% ======================================================================

% ======================================================================
% ⭑⭑⭑ PHASE C STEP 1 (2026-09-02) — PRODUCTION'S IMPORT-PRICE BLOCK, SEVEN EQUATIONS.
% au_pac.mod :2660, :3039, :3042, :3046, :3049, :3052, :3060.
% Prereg research/model_build/dd_twin_port/phase_c_2026-09-02/PREREG_PHASE_C1_IMPORT_PRICE_BLOCK.md.
%
% ⭐⭐⭐ NO DATA IS TOUCHED, AND THE DRIVER SAID OTHERWISE. next_session_2sept.md §3.1 measured
% correctly that AUSPAC carries NO import-price data, then inferred that PHASE C must start
% with a build_dbase.m change. It does not: pi_m_ne and pi_m_e are FULLY MODEL-DETERMINED
% endogenous equations, so their histories are GENERATED BY THE PORTED LAWS with residuals
% identically zero -- the res_AU_PI_IB / res_AU_E_L / res_pq_taugst idiom, stated at :322 of
% this file for exactly this case. The ABS 6457 files stay unused and stay valid; they matter
% only to a stage that ESTIMATES these coefficients rather than PORTING them.
%
% ⛔ RUN ORDER: this needs AU_P_FUEL_USD_L (mining, PILOT step 5), AU_E_L / AU_PCM_AUD_L
% (PHASE B, above) and AU_P_QNM_L / AU_PQ_NM_CYC (STAGE A, above). prices at step 7c is the
% first block where all of them exist -- the same reason PHASE B lives here and not in
% financial.m.
port_pmx = struct('au_pmne_rho',   pprod('rho_pm_ne'),   'au_pmne_alpha', pprod('alpha_pm_ne'), ...
                  'au_pmne_sr',    pprod('b_sr_pm'),     'au_pmne_ecm',   pprod('b_ECM_pm_ne'), ...
                  'au_pmne_w',     pprod('beta0_pm'), ...
                  'au_pme_rho',    pprod('rho_pm_e'),    'au_pme_alpha',  pprod('alpha_pm_e'), ...
                  'au_pme_sr',     pprod('b_sr_pm_e'),   'au_pme_ecm',    pprod('b_ECM_pm_e'), ...
                  'au_pme_w',      pprod('beta0_pm_e'));
fn_pmx = fieldnames(port_pmx);
for k = 1:numel(fn_pmx), set_param_value(fn_pmx{k}, port_pmx.(fn_pmx{k})); end
pmxworst = 0; pmxname = '';
for k = 1:numel(fn_pmx)
    d = abs(pval(fn_pmx{k}) - port_pmx.(fn_pmx{k}));
    if d > pmxworst, pmxworst = d; pmxname = fn_pmx{k}; end
end
assert(pmxworst < 1e-12, 'prices PHASE C: port failed, worst |diff| %.3e on %s', pmxworst, pmxname);

% ⭐ CONTROL C1-C8 (inverse class, §6.1) — every ported coefficient is NON-ZERO in production.
% A leg carried against a zero coefficient is a structural zero that should be written OUT
% (trap 11), not shipped wearing a live leg's name. ⛔ alpha_pm_ne and alpha_pm_e matter most:
% they are why the alpha_pib = 0 "omit the piQ leg" precedent DOES NOT transfer to this block.
for c8 = {'alpha_pm_ne','alpha_pm_e','b_ECM_pm_ne','b_ECM_pm_e','b_sr_pm','b_sr_pm_e','rho_pm_ne','rho_pm_e'}
    assert(pprod(c8{1}) ~= 0, ...
        ['prices PHASE C (C1-C8): production''s %s is now ZERO. The corresponding leg is a ' ...
         'structural zero and should be written OUT of AUSPAC, not carried. If it is ' ...
         'alpha_pm_ne or alpha_pm_e, the piQ SUBSTITUTION this block takes is no longer ' ...
         'needed and the row''s adjudication changes.'], c8{1});
end
% ⭐ CONTROL C1-C9 (the A-C5 pattern) — both star-level blend weights are interior. At 0 or 1
% the target IS one of its two components and the equation should be rewritten, not reweighted.
for c9 = {'beta0_pm','beta0_pm_e'}
    assert(pprod(c9{1}) > 0 && pprod(c9{1}) < 1, ...
        ['prices PHASE C (C1-C9): %s = %.12g is degenerate. The import-price star level is a ' ...
         'BLEND of the VA deflator and a commodity/fuel price; at a bound it is one of them.'], ...
        c9{1}, pprod(c9{1}));
end
% ⭐⭐ CONTROL C1-C6 — CHECK D / §7.8, MECHANISED. Production's own names COLLIDE: b_sr_pm is a
% substring of b_sr_pm_e and beta0_pm of beta0_pm_e, so a verbatim port would leave the energy
% leg's constants unreachable behind the non-energy leg's under dyn_ols substring resolution.
% ⚠ THE INSTRUCTION IS TO TEST NEW NAMES AGAINST EACH OTHER TOO, not only against what exists,
% so this sweeps the LIVE parameter list in BOTH directions rather than checking pairs by eye.
all_pnames = pnames();   % the pval.m sibling -- reads the LIVE global M_
for k = 1:numel(fn_pmx)
    for j = 1:numel(all_pnames)
        if strcmp(all_pnames{j}, fn_pmx{k}), continue; end
        assert(isempty(strfind(all_pnames{j}, fn_pmx{k})) && isempty(strfind(fn_pmx{k}, all_pnames{j})), ...
            ['prices PHASE C (C1-C6): parameter name collision -- %s and %s are in a SUBSTRING ' ...
             'relation and dyn_ols resolves by substring (Check D). Rename one.'], ...
            fn_pmx{k}, all_pnames{j});
    end
end

% ---- the histories. ⛔ NO DATA: generated by the ported laws, residuals identically zero.
fuelusd = dbase.AU_P_FUEL_USD_L.data;
% [C1] au_pac.mod:2660  p_fuel_aud_level = p_fuel_usd_level + e_level. Pure identity.
% ⭐ ROW M9b (ruling R418, register §1.-1146; review M9): the REAL A$ rate, nominalised by domestic cyclical inflation (M9(a)'s m9_ra; financial.m's R368 identity makes it
% AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC on history), and the launch constant that keeps the oil and fuel A$ LEVELS unchanged at launch.
% [superseded 2026-11-07, ROW M9b] fuelaud = fuelusd + eL (the REAL US$ price at the NOMINAL TWI).
m9b_ra = 100*(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data) + pqcyc;
m9b_iL = find(isfinite(m9b_ra) & isfinite(eL), 1, 'last'); m9b_lvl = eL(m9b_iL) - m9b_ra(m9b_iL);
set_param_value('au_m9b_lvl', m9b_lvl);
fprintf('prices ROW M9b: au_m9b_lvl = %+.4f (eL - the real A$ rate at %s); the rate is finite from index %d, eL from %d\n', m9b_lvl, char(dbase.dates(m9b_iL)), find(isfinite(m9b_ra), 1), find(isfinite(eL), 1));
fuelaud = fuelusd + m9b_ra + m9b_lvl;
% [C2]/[C5] the two star LEVELS. ⛔ NOTE THE ASYMMETRIC WEIGHT: production writes (1-beta0_pm)
% for the non-energy leg and beta0_pm_e for the energy one (:3039 vs :3046). Reproduced, not tidied.
starne = pqnml + (1 - port_pmx.au_pmne_w)*(pcmA - pqcyc);
stare  = pqnml + port_pmx.au_pme_w      *(fuelaud - pqcyc);
starne_g = starne - psl; stare_g = stare - psl;   % ROW PC0-prime (register 1.-564): the EC gap in ACTUAL levels (target minus its S weight, the level net); the stored star is unchanged

% ⛔⛔ THE SEED IS THE §7.5 DECISION AND IT IS NOT THE FAMILY'S DEFAULT. Production's SS sets
% p_M_ne_star_level = p_M_ne_level = 0 (:3670-3671), so ITS ECM disequilibrium is zero at
% steady state. AUSPAC's would NOT be at a launch-zero seed, because PHASE B's anchor
% error-corrects (AU_PCM_AUD_L - AU_PQ_NM_CYC) to AU_S_BAR rather than to zero -- so a
% launch-zero AU_P_M_NE_L starts this ECM at (1-au_pmne_w)*AU_S_BAR, a CONSTANT injected into
% an error-correction term. That is battery PHB1's abort verbatim.
% ⇒ SEEDED SO EACH ECM DISEQUILIBRIUM IS EXACTLY ZERO AT LAUNCH -- the AU_E_L cure, reused.
% Both bases are free here: no data, and no consumer until STEP 2 flips AU_PI_M.
% ⚠ The INFLATION rates seed at AU_PIBAR's own first finite level, NOT at 0: each is
% PERCENT-class with SS = pibar_au (its weights sum to 1 once the ECM and pass-through terms
% are at rest), and seeding a percent object at zero would inject a spurious -0.6 %/q initial
% condition that the AR would carry for years. The AU_PI_IB / AU_PIQ_PHIL_REP reason, verbatim.
% ⭐ ROW DF (ruling R427, register §1.-1158): AU_PTREND_L is a FOREIGN READ of the export target (prices.mod), so this block's model carries its lag and pac.estimate's
% auxiliary-series step (below) needs it in dbase: built HERE exactly as data/build_sector_layer.m builds it (that script runs later and rewrites it
% with the same values; the DF section asserts the match).
df_ptr = nan(dbase.nobs, 1); df_ptr(1) = 0; df_tdev0 = dbase.AU_PITAR_DEV.data;
for t = 2:dbase.nobs, df_ptr(t) = df_ptr(t-1) + pprod('pi_ss_au') + df_tdev0(t); end
dbase.AU_PTREND_L = dseries(df_ptr, dbase.dates(1), 'AU_PTREND_L');
Tq = port_pib.au_piss_au*ones(size(Bq));   % ROW PT1 (R398, §1.-1105): the target path on history (AU_PITAR_DEV is zero there), read by the six deflator laws' legs
finpm = isfinite(pcmA) & isfinite(pqcyc) & isfinite(pqnml) & isfinite(Bq) & isfinite(fuelaud) & isfinite(dpq);
i0m   = find(finpm, 1);
assert(~isempty(i0m), 'prices PHASE C: no quarter has all import-price inputs finite');
pmne  = nan(size(Bq)); pmnel = nan(size(Bq));
pme   = nan(size(Bq)); pmel  = nan(size(Bq));
pmne(1:i0m)  = Bq(i0m);   pmnel(1:i0m) = starne_g(i0m);   % ECM gap == 0 at launch, by construction
pme(1:i0m)   = Bq(i0m);   pmel(1:i0m)  = stare_g(i0m);
npmx = 0;
for t = i0m+1:numel(Bq)
    if finpm(t)
        d_pcm = pcmA(t) - pcmA(t-1);
        d_fue = fuelaud(t) - fuelaud(t-1);
        pmne(t) = port_pmx.au_pmne_rho*pmne(t-1) ...
                + port_pmx.au_pmne_alpha*dpq(t) ...
                + (1 - port_pmx.au_pmne_rho - port_pmx.au_pmne_alpha)*Tq(t) ...
                + port_pmx.au_pmne_sr*d_pcm ...
                + port_pmx.au_pmne_ecm*(starne_g(t-1) - pmnel(t-1));
        pmnel(t) = pmnel(t-1) + (pmne(t) - Bq(t)) + port_pib.au_piss_au;
        pme(t)  = port_pmx.au_pme_rho*pme(t-1) ...
                + port_pmx.au_pme_alpha*dpq(t) ...
                + (1 - port_pmx.au_pme_rho - port_pmx.au_pme_alpha)*Tq(t) ...
                + port_pmx.au_pme_sr*d_fue ...
                + port_pmx.au_pme_ecm*(stare_g(t-1) - pmel(t-1));
        pmel(t) = pmel(t-1) + (pme(t) - Bq(t)) + port_pib.au_piss_au;
    else
        pmne(t) = pmne(t-1); pmnel(t) = pmnel(t-1);
        pme(t)  = pme(t-1);  pmel(t)  = pmel(t-1);
        npmx = npmx + 1;
    end
end
% ⛔⛔ CHECK H CAUGHT A REAL DEFECT IN THIS BLOCK'S FIRST PASS (battery C1A), AND THE FIX IS
% HERE RATHER THAN IN A PIN. The first version left the PRE-LAUNCH quarters flat-filled at the
% seed and CARRIED THE LAST VALUE FORWARD wherever an input was non-finite. Both fabricate an
% observation that the equation does not support, and Check H compares the history to the JOINT
% MODEL's equation, so it saw them: AU_P_M_NE_L max 6.561e-01 and AU_P_M_E_L max 5.304e+00,
% at EXACTLY TWO indices each -- 1 (the seed step) and 132 (AU_PQ_NM's terminal NaN, which
% :355 above already documents). ⭐ AU_P_M_L and AU_P_IB_L are clean at ~1e-15 for a reason
% that is NOT a difference of convention: their driver AU_PI_M is generated and finite in every
% quarter, so their own carry-forward branch never executes.
% ⇒ A RESIDUAL-FREE IDENTITY HAS NOTHING TO ABSORB A FABRICATED QUARTER. Where the law cannot
% be evaluated the history is NaN, which is the PHASE B convention two blocks up
% (eL(~isfinite(pcmf) | ~isfinite(pqcyc)) = NaN) and the honest representation.
% ⚠ NOT PINNED AS A TOLERATED DEVIATION: the guard was right and the construction was wrong.
pmne(~finpm)  = NaN;   pmnel(~finpm) = NaN;
pme(~finpm)   = NaN;   pmel(~finpm)  = NaN;
% ⭐ ROW SP.H2a: DATA OVERLAY -- fuel = the 6457 SITC-3 import price index, non-fuel = the 5206 imports IPD net of fuel at the model's weights
% (the composite identity AU_PI_M = w_m_ne*AU_PI_M_NE + w_m_e*AU_PI_M_E then holds on the data); levels re-accumulated from the same seeds; the
% laws' residuals on history are data minus the law on data lags. [superseded 2026-10-19, row SP.H2a] the ported laws with zero residuals.
h2a_m = h2a_pi('ipd_m'); h2a_e = h2a_pi('mpi_fuel');
h2a_ne = (h2a_m - pprod('w_m_e')*h2a_e)/pprod('w_m_ne');
assert(all(isfinite(h2a_ne(finpm))) && all(isfinite(h2a_e(finpm))), 'prices ROW SP.H2a: import-price data missing inside the evaluable range');
pmne(finpm) = h2a_ne(finpm); pme(finpm) = h2a_e(finpm);
h2a_res_ne = zeros(size(pmne)); h2a_res_e = zeros(size(pme));
for t = i0m+1:numel(Bq)
    if finpm(t)
        pmnel(t) = pmnel(t-1) + (pmne(t) - Bq(t)) + port_pib.au_piss_au;
        pmel(t)  = pmel(t-1)  + (pme(t)  - Bq(t)) + port_pib.au_piss_au;
        h2a_res_ne(t) = pmne(t) - (port_pmx.au_pmne_rho*pmne(t-1) + port_pmx.au_pmne_alpha*dpq(t) ...
            + (1 - port_pmx.au_pmne_rho - port_pmx.au_pmne_alpha)*Tq(t) + port_pmx.au_pmne_sr*(pcmA(t) - pcmA(t-1)) ...
            + port_pmx.au_pmne_ecm*(starne_g(t-1) - pmnel(t-1)));
        h2a_res_e(t) = pme(t) - (port_pmx.au_pme_rho*pme(t-1) + port_pmx.au_pme_alpha*dpq(t) ...
            + (1 - port_pmx.au_pme_rho - port_pmx.au_pme_alpha)*Tq(t) + port_pmx.au_pme_sr*(fuelaud(t) - fuelaud(t-1)) ...
            + port_pmx.au_pme_ecm*(stare_g(t-1) - pmel(t-1)));
    end
end
fprintf('prices ROW SP.H2a: imports on DATA -- residual sd non-fuel %.3f, fuel %.3f %%/q (law history replaced)\n', std(h2a_res_ne(finpm)), std(h2a_res_e(finpm)));

dbase.AU_P_FUEL_AUD_L  = dseries(fuelaud, dbase.dates(1), 'AU_P_FUEL_AUD_L');
dbase.AU_P_M_NE_STAR_L = dseries(starne,  dbase.dates(1), 'AU_P_M_NE_STAR_L');
dbase.AU_PI_M_NE       = dseries(pmne,    dbase.dates(1), 'AU_PI_M_NE');
dbase.AU_P_M_NE_L      = dseries(pmnel,   dbase.dates(1), 'AU_P_M_NE_L');
dbase.AU_P_M_E_STAR_L  = dseries(stare,   dbase.dates(1), 'AU_P_M_E_STAR_L');
dbase.AU_PI_M_E        = dseries(pme,     dbase.dates(1), 'AU_PI_M_E');
dbase.AU_P_M_E_L       = dseries(pmel,    dbase.dates(1), 'AU_P_M_E_L');
dbase.res_AU_PI_M_NE   = dseries(h2a_res_ne, dbase.dates(1), 'res_AU_PI_M_NE');   % ROW SP.H2a: data minus the law
dbase.res_AU_PI_M_E    = dseries(h2a_res_e,  dbase.dates(1), 'res_AU_PI_M_E');    % ROW SP.H2a

% ⭐ CONTROL C1-C1 — AU_P_FUEL_AUD_L is RESIDUAL-FREE, so its history must satisfy its own
% written law to machine precision. ⚠ This is the control that would fire if AU_P_FUEL_USD_L
% and AU_E_L were on incommensurable bases -- the §7.5 class, tested rather than assumed.
chk_c1 = fuelaud - (fuelusd + m9b_ra + m9b_lvl);   % ROW M9b (ruling R418, register §1.-1146; review M9) [superseded] (fuelusd + eL)
assert(max(abs(chk_c1(isfinite(chk_c1)))) < 1e-12, ...
    'prices PHASE C (C1-C1): AU_P_FUEL_AUD_L does not satisfy p_fuel_usd_level + e_level (max %.3e)', ...
    max(abs(chk_c1(isfinite(chk_c1)))));
% ⭐ CONTROL C1-C2 — both LEVEL accumulators satisfy their own residual-free laws.
% ⛔⛔ SWEPT OVER THE WHOLE SERIES, NOT OVER THE LOOP'S OWN RANGE, AND THAT DISTINCTION IS THE
% WHOLE POINT. The first version of this control evaluated the law only where the loop had
% just computed it, so it was VACUOUS at exactly the two indices that were wrong -- it PASSED
% while Check H FAILED on the same two objects. A control that can only see the region it
% wrote is not a control. This now asks Check H's question IN THE BLOCK, before a battery.
for c2 = {{pmnel, pmne, 'AU_P_M_NE_L'}, {pmel, pme, 'AU_P_M_E_L'}}
    L = c2{1}{1}; R = c2{1}{2};
    d2 = L(2:end) - L(1:end-1) - (R(2:end) - Bq(2:end)) - port_pib.au_piss_au;
    d2 = d2(isfinite(d2));
    assert(isempty(d2) || max(abs(d2)) < 1e-10, ...
        ['prices PHASE C (C1-C2): %s does not satisfy its own accumulator law on the FULL ' ...
         'history (max %.3e). A residual-free identity has nothing to absorb a fabricated ' ...
         'quarter -- NaN the non-evaluable region rather than carrying a value forward.'], ...
        c2{1}{3}, max(abs(d2)));
end
% ⭐⭐ CONTROL C1-C3 — THE BASE CONTROL. Each ECM disequilibrium is EXACTLY ZERO at the launch
% date. THIS IS THE CONTROL THAT ABORTED PHASE B's FIRST ATTEMPT, written to fire the same way:
% if a level on the wrong base leaks in, this is O(10-100), not O(0).
ecm0_ne = starne_g(i0m) - pmnel(i0m);
ecm0_e  = stare_g(i0m)  - pmel(i0m);
assert(abs(ecm0_ne) < 1e-10 && abs(ecm0_e) < 1e-10, ...
    ['prices PHASE C (C1-C3): a launch-date ECM disequilibrium is not 0 (ne %.6e, e %.6e). ' ...
     'The import-price level is on a different base from its target and the leg injects a ' ...
     'constant into an error-correction term.'], ecm0_ne, ecm0_e);
% ⭐ CONTROL C1-C4 — all seven series MOVE. "Inert in the model" (the stage's own prediction)
% is a DIFFERENT claim from "flat", and conflating them is how a dead channel passes for a
% deliberate one (Check J's class).
for c4 = {{fuelaud,'AU_P_FUEL_AUD_L'}, {starne,'AU_P_M_NE_STAR_L'}, {pmne,'AU_PI_M_NE'}, ...
          {pmnel,'AU_P_M_NE_L'},       {stare,'AU_P_M_E_STAR_L'},   {pme,'AU_PI_M_E'}, ...
          {pmel,'AU_P_M_E_L'}}
    v = c4{1}{1}; v = v(isfinite(v));
    assert(~isempty(v) && (max(v) - min(v)) > 1e-8, ...
        'prices PHASE C (C1-C4): %s does not move (range %.3e) -- the port is inert, not merely unread', ...
        c4{1}{2}, max(v) - min(v));
end
% ⭐⭐ CONTROL C1-C5 — THE UNIT CLASS OF THE piQ SUBSTITUTE, which is the one term that could
% hide a 100x rescale (trap 40). dpq is 100*diff(log(AU_PQ_NM)) and must be PERCENT/q. A
% FRACTION would land near 0.006 and this fires.
dpq_fin = dpq(isfinite(dpq));
dpq_mean = mean(dpq_fin);
assert(dpq_mean > 0.1 && dpq_mean < 3.0, ...
    ['prices PHASE C (C1-C5): the piQ substitute averages %.6f %%/q, outside [0.1, 3.0]. It is ' ...
     'not PERCENT-class and the block''s "no bridge anywhere" claim is false.'], dpq_mean);
% ⚠ npmx (quarters carried forward on a non-finite input) is REPORTED in the report block
% below, NOT asserted: unlike PHASE B's B-C3 case these laws are seeded from a joint finiteness
% mask, so a carry-forward is a disclosed gap in the panel rather than a broken law.
% ======================================================================

% ======================================================================
% ⭑⭑⭑ LADDER ROW 2.1 / PHASE C STEP 2 (2026-09-03) -- THE COMPOSITE AU_PI_M, COMPOSED HERE.
% au_pac.mod:3056  pi_m = w_m_ne*pi_m_ne + w_m_e*pi_m_e. The EQUATION lives in imports.mod (the
% belief_core_eqns.inc collision, §1.-265(2b)); the HISTORY is built HERE because this file
% consumes it at three sites below (AU_P_M_L / AU_PI_IB, AU_PI_C, res_AU_PQ_C) and imports.m runs
% at PILOT 7e, after all of them (§1.-265(4)). PERCENT throughout, no bridge. RESIDUAL-FREE.
% ⚠ The weights are READ from production here AND set as imports' own parameters there;
% imports.m's C2-C1 asserts this series satisfies its live equation, which is the cross-block seam.
Mp = pprod('w_m_ne')*pmne + pprod('w_m_e')*pme;         % NaN exactly where STEP 1's laws are
dbase.AU_PI_M = dseries(Mp, dbase.dates(1), 'AU_PI_M');
finm = isfinite(Mp) & isfinite(Bq);
i0n  = find(finm, 1);
assert(~isempty(i0n) && i0n > i0c, ...
    'prices ROW 2.1: the composite''s first finite quarter (%d) is not after STAGE A''s launch (%d)', i0n, i0c);
% ⭐ CONTROL C2-C2 -- the weights SUM TO ONE on production's values (the SS argument's whole content).
assert(abs(pprod('w_m_ne') + pprod('w_m_e') - 1) < 1e-12, ...
    'prices ROW 2.1 (C2-C2): production''s w_m_ne + w_m_e = %.15g, not 1', pprod('w_m_ne') + pprod('w_m_e'));
% ⭐ CONTROL C2-C1 -- the identity holds over the WHOLE series (not the region a loop wrote).
c21 = Mp - (pprod('w_m_ne')*pmne + pprod('w_m_e')*pme); c21 = c21(isfinite(c21));
assert(~isempty(c21) && max(abs(c21)) < 1e-12, 'prices ROW 2.1 (C2-C1): composite identity breach %.3e', max(abs(c21)));
% ⭐ CONTROL C2-C3' -- STRUCTURAL rest point (ADDENDUM §A4; C2-C3's sample-window form was WITHDRAWN
% as a cherry-picked window): each STEP 1 leg puts (1 - rho - alpha) on pibar_au, so its rest point
% IS pi_ss_au identically, and the composite's is (w_m_ne + w_m_e)*pi_ss_au = pi_ss_au by C2-C2.
for c3 = {{'rho_pm_ne','alpha_pm_ne'}, {'rho_pm_e','alpha_pm_e'}}
    w3 = pprod(c3{1}{1}) + pprod(c3{1}{2}) + (1 - pprod(c3{1}{1}) - pprod(c3{1}{2}));
    assert(abs(w3 - 1) < 1e-12, 'prices ROW 2.1 (C2-C3''): a STEP 1 leg''s weights do not sum to 1 (%.15g)', w3);
end
% ⭐ CONTROL C2-C9 -- NaN in EXACTLY the quarters AU_PI_M_NE is (§8.4).
assert(isequal(isfinite(Mp), isfinite(pmne)), 'prices ROW 2.1 (C2-C9): the composite''s NaN pattern differs from AU_PI_M_NE''s');
% ⭐ CONTROL C2-C4 -- BEFORE/AFTER on the belief input, REPORTED not asserted: what "many legs
% moved" is attributable to. And the tail-mean WINDOW TABLE, reported so nobody re-quotes one window.
c24_ok = isfinite(Mp) & isfinite(Mp_ret);
c24_corr = corr(Mp(c24_ok), Mp_ret(c24_ok));
c24_mad  = mean(abs(Mp(c24_ok) - Mp_ret(c24_ok)));
c24_max  = max(abs(Mp(c24_ok) - Mp_ret(c24_ok)));
c24_w    = [8 20 40];
c24_tail = arrayfun(@(w) mean(Mp(find(isfinite(Mp), w, 'last'))), c24_w);
c24_tret = arrayfun(@(w) mean(Mp_ret(find(isfinite(Mp_ret), w, 'last'))), c24_w);

% ---- [E1] p_M_level (au_pac.mod:2302), on the composite. Launch-zero at i0n; NaN where the
% composite is (§8.4). ITEM E below keeps its dseries assignment and its E-C6 control.
pml = nan(size(Bq)); pml(i0n) = 0;
for t = i0n+1:numel(Bq)
    if finm(t)
        pml(t) = pml(t-1) + (Mp(t) - Bq(t)) + port_pib.au_piss_au;    % [E1] p_M_level
    else
        pml(t) = NaN;
    end
end
pml(~finm) = NaN;
% [A2b] the star level. 0 at the launch date BY CONSTRUCTION, because all three of pqnml, pml
% and pibl are -- which is exactly why no normalising constant is calibrated (CONTROL A-C2).
pibstar = port_pib.au_pib_wq*pqnml + (1 - port_pib.au_pib_wq)*pml;
pibstar_g = pibstar - port_pib.au_pib_wq*psl;   % ROW PC0-prime (register 1.-564): the EC gap in ACTUAL levels (target minus its S weight, the level net); the stored star is unchanged

% the pi_ib law and its LEVEL accumulator (au_pac.mod:3067, :2310), now ONE recursion.
pib  = nan(size(Bq)); pib(1:i0n)  = Bq(i0n);
pibl = nan(size(Bq)); pibl(1:i0n) = pibstar_g(i0n);   % ECM-ZERO-AT-LAUNCH (§8.3, §A3(2)), NOT launch-zero
necm = 0;                                    % quarters where the gap was not yet finite
for t = i0n+1:numel(Bq)
    if finm(t)
        gap = pibstar_g(t-1) - pibl(t-1);
        if ~isfinite(gap), gap = 0; necm = necm + 1; end
        pib(t)  = port_pib.au_rho_pib*pib(t-1) + port_pib.au_beta_pib_m*Mp(t) + w_bar*Tq(t) ...
                  + port_pib.au_b_ecm_pib*gap;
        pibl(t) = pibl(t-1) + (pib(t) - Bq(t)) + port_pib.au_piss_au;
    else
        pib(t) = pib(t-1); pibl(t) = pibl(t-1);
    end
end
% ⭐ ROW 2.1 / §8.4: where the composite is not evaluable (its seed step and AU_PQ_NM's terminal
% quarter) the recursion has nothing to stand on -- NaN, never a carried value (Check H's class).
pib(~finm) = NaN; pibl(~finm) = NaN;
% ⭐ ROW SP.H2a: DATA OVERLAY -- the 5206 total private business investment IPD (A2303710J); level re-accumulated from the same seed; residual = data
% minus the law on data lags (the import composite Mp is already the data). [superseded 2026-10-19, row SP.H2a] the law with a zero residual.
h2a_ib = h2a_pi('ipd_ib');
assert(all(isfinite(h2a_ib(finm))), 'prices ROW SP.H2a: business-investment IPD missing inside the evaluable range');
pib(finm) = h2a_ib(finm); h2a_res_ib = zeros(size(pib));
for t = i0n+1:numel(Bq)
    if finm(t)
        pibl(t) = pibl(t-1) + (pib(t) - Bq(t)) + port_pib.au_piss_au;
        h2a_res_ib(t) = pib(t) - (port_pib.au_rho_pib*pib(t-1) + port_pib.au_beta_pib_m*Mp(t) + w_bar*Tq(t) ...
            + port_pib.au_b_ecm_pib*(pibstar_g(t-1) - pibl(t-1)));
    end
end
fprintf('prices ROW SP.H2a: business investment on DATA -- residual mean %+.3f sd %.3f %%/q\n', mean(h2a_res_ib(finm)), std(h2a_res_ib(finm)));
% ⭐ CONTROL A-C2 — the ECM gap is EXACTLY ZERO at the launch date. This is the test that the
% launch-base normalisation argument in prices.mod [A2a] is right; if a raw index log level
% had leaked in anywhere this is ~460, not ~0.
assert(abs(pibstar_g(i0n) - pibl(i0n)) < 1e-12, ...
    ['prices STAGE A (A-C2): the ECM gap is %.6e at the launch date, not 0. The star level ' ...
     'and AU_P_IB_L are on DIFFERENT bases, so the leg injects a constant into an ECM whose ' ...
     'steady state must be zero.'], abs(pibstar_g(i0n) - pibl(i0n)));
assert(necm == 0, ...
    ['prices STAGE A (A-C2): the ECM gap was non-finite in %d quarter(s) after launch and was ' ...
     'substituted with 0. The history then does NOT satisfy the written law there.'], necm);
% ⭐ CONTROL A-C3 — the gap must MOVE. A leg multiplied by a constant is Check J's
% wired-and-weightless class wearing a name (the 8b2-C5 idiom).
ecm_rng = max(pibstar_g(isfinite(pibstar)) - pibl(isfinite(pibstar))) ...
        - min(pibstar_g(isfinite(pibstar)) - pibl(isfinite(pibstar)));
assert(ecm_rng > 1e-8, ...
    'prices STAGE A (A-C3): the ECM gap does not move (range %.3e) -- the leg is inert', ecm_rng);

dbase.AU_PI_IB       = dseries(pib,     dbase.dates(1), 'AU_PI_IB');
dbase.AU_P_IB_L      = dseries(pibl,    dbase.dates(1), 'AU_P_IB_L');
dbase.res_AU_PI_IB   = dseries(h2a_res_ib, dbase.dates(1), 'res_AU_PI_IB');   % ROW SP.H2a: data minus the law
dbase.AU_P_IB_STAR_L = dseries(pibstar, dbase.dates(1), 'AU_P_IB_STAR_L');
% ======================================================================
% ⭑⭑⭑ LADDER ROW 2.3a (2026-09-03) -- PRODUCTION'S HOUSING-INVESTMENT DEFLATOR FAMILY [IH].
% Prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_3A_PI_IH_FAMILY.md. Built HERE, after the composite
% and AU_P_M_L it reads, above every dyn_ols/NLS call (trap 17). The pib recursion above is the
% template, term for term, with production's pi_ih coefficients READ via pprod.
port_pih = struct('au_rho_pih',    pprod('rho_pih'), ...
                  'au_alpha_pih',  pprod('alpha_pih'), ...
                  'au_beta_pih_m', pprod('beta_pih_m'), ...
                  'au_pih_wq',     pprod('omega_pih'), ...
                  'au_b_ecm_pih',  pprod('b_ECM_pih'));
fn_pih = fieldnames(port_pih);
for k = 1:numel(fn_pih), set_param_value(fn_pih{k}, port_pih.(fn_pih{k})); end
% ⭐ CONTROL 2.3a-C1 -- every coefficient equals production's to 1e-12, AND the import leg is NEGATIVE.
for k = 1:numel(fn_pih)
    assert(abs(pval(fn_pih{k}) - port_pih.(fn_pih{k})) < 1e-12, 'prices ROW 2.3a (C1): %s did not take', fn_pih{k});
end
assert(port_pih.au_beta_pih_m < 0, ...
    'prices ROW 2.3a (C1): production''s beta_pih_m is %+.6f, not NEGATIVE -- the sign this port asserts', port_pih.au_beta_pih_m);
assert(port_pih.au_pih_wq > 0 && port_pih.au_pih_wq < 1, 'prices ROW 2.3a (C1): omega_pih = %.6f is not interior', port_pih.au_pih_wq);
% ⭐ CONTROL 2.3a-C5 -- Check D / §8.8, both directions, over the LIVE parameter list.
all_pn_h = pnames();
for k = 1:numel(fn_pih)
    for j = 1:numel(all_pn_h)
        if strcmp(all_pn_h{j}, fn_pih{k}), continue; end
        assert(isempty(strfind(all_pn_h{j}, fn_pih{k})) && isempty(strfind(fn_pih{k}, all_pn_h{j})), ...
            'prices ROW 2.3a (C5): %s and %s are in a SUBSTRING relation (Check D). Rename one.', fn_pih{k}, all_pn_h{j});
    end
end
% [IH-star] au_pac.mod:2320 on two EXISTING launch-based levels; NaN where either is (§8.4).
pihstar = port_pih.au_pih_wq*pqnml + (1 - port_pih.au_pih_wq)*pml;
pihstar_g = pihstar - port_pih.au_pih_wq*psl;   % ROW PC0-prime (register 1.-564): the EC gap in ACTUAL levels (target minus its S weight, the level net); the stored star is unchanged
% the pi_ih law and its LEVEL accumulator (au_pac.mod:3069, :2317), ONE recursion; the mask is the
% set of quarters where EVERY input is evaluable (the composite, AU_PIBAR, non-mining VA inflation,
% the star level) -- the whole series, not the region a loop wrote (§6).
finh = isfinite(Mp) & isfinite(Bq) & isfinite(dpq) & isfinite(pihstar);
i0h  = find(finh, 1);
assert(~isempty(i0h) && i0h >= i0n, 'prices ROW 2.3a: the pi_ih launch (%d) precedes the composite''s (%d)', i0h, i0n);
wbar_h = 1 - port_pih.au_rho_pih - port_pih.au_alpha_pih - port_pih.au_beta_pih_m;
pih  = nan(size(Bq)); pih(1:i0h)  = Bq(i0h);          % a PERCENT rate with SS = pibar: seeds at AU_PIBAR
pihl = nan(size(Bq)); pihl(1:i0h) = pihstar_g(i0h);     % ECM-ZERO-AT-LAUNCH (§8.3), NOT launch-zero
pih0 = pih;                                            % the no-ECM auspac, for 2.3a-C4
necm_h = 0;
for t = i0h+1:numel(Bq)
    if finh(t)
        gap = pihstar_g(t-1) - pihl(t-1);
        if ~isfinite(gap), gap = 0; necm_h = necm_h + 1; end
        pih(t)  = port_pih.au_rho_pih*pih(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) ...
                  + wbar_h*Tq(t) + port_pih.au_b_ecm_pih*gap;
        pihl(t) = pihl(t-1) + (pih(t) - Bq(t)) + port_pib.au_piss_au;
        pih0(t) = port_pih.au_rho_pih*pih0(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) + wbar_h*Tq(t);
    else
        pih(t) = pih(t-1); pihl(t) = pihl(t-1); pih0(t) = pih0(t-1);
    end
end
pih(~finh) = NaN; pihl(~finh) = NaN; pih0(~finh) = NaN; pihstar(~isfinite(pihstar)) = NaN;   % §8.4: never a carried value
% ⭐ ROW SP.H2a: DATA OVERLAY -- the 5206 private dwellings IPD (A2303713R); level re-accumulated; residual = data minus the law on data lags.
h2a_ih = h2a_pi('ipd_ih');
assert(all(isfinite(h2a_ih(finh))), 'prices ROW SP.H2a: dwellings IPD missing inside the evaluable range');
pih(finh) = h2a_ih(finh); h2a_res_ih = zeros(size(pih));
for t = i0h+1:numel(Bq)
    if finh(t)
        pihl(t) = pihl(t-1) + (pih(t) - Bq(t)) + port_pib.au_piss_au;
        h2a_res_ih(t) = pih(t) - (port_pih.au_rho_pih*pih(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) ...
            + wbar_h*Tq(t) + port_pih.au_b_ecm_pih*(pihstar_g(t-1) - pihl(t-1)));
    end
end
fprintf('prices ROW SP.H2a: dwellings on DATA -- residual mean %+.3f sd %.3f %%/q\n', mean(h2a_res_ih(finh)), std(h2a_res_ih(finh)));
% ⭐ CONTROL 2.3a-C3 -- the ECM gap is EXACTLY 0 at launch and MOVES afterwards (A-C2/A-C3 pair).
assert(abs(pihstar_g(i0h) - pihl(i0h)) < 1e-12 && necm_h == 0, ...
    'prices ROW 2.3a (C3): the IH ECM gap is %.3e at launch (non-finite in %d quarters)', abs(pihstar_g(i0h) - pihl(i0h)), necm_h);
gap_h = pihstar_g(finh) - pihl(finh);
assert(max(gap_h) - min(gap_h) > 1e-8, 'prices ROW 2.3a (C3): the IH ECM gap does not move (range %.3e)', max(gap_h) - min(gap_h));
% ⭐ CONTROL 2.3a-C4 -- the ECM leg BITES: with it and without it differ.
ecm_bite_h = max(abs(pih(finh) - pih0(finh)));
assert(ecm_bite_h > 1e-10, 'prices ROW 2.3a (C4): AU_PI_IH is unchanged by its ECM leg (max |diff| %.3e)', ecm_bite_h);
% ⭐ CONTROL 2.3a-C2 -- each history satisfies its own written law over the WHOLE evaluable range.
chk_h1 = nan(size(Bq)); chk_h2 = nan(size(Bq)); chk_h3 = nan(size(Bq));
for t = i0h+1:numel(Bq)
    if finh(t) && finh(t-1)
        chk_h1(t) = pih(t) - (port_pih.au_rho_pih*pih(t-1) + port_pih.au_alpha_pih*dpq(t) + port_pih.au_beta_pih_m*Mp(t) ...
                    + wbar_h*Tq(t) + port_pih.au_b_ecm_pih*(pihstar_g(t-1) - pihl(t-1))) - h2a_res_ih(t);   % ROW SP.H2a
        chk_h2(t) = pihl(t) - (pihl(t-1) + (pih(t) - Bq(t)) + port_pib.au_piss_au);
    end
    if isfinite(pihstar(t))
        chk_h3(t) = pihstar(t) - (port_pih.au_pih_wq*pqnml(t) + (1 - port_pih.au_pih_wq)*pml(t));
    end
end
assert(max(abs([chk_h1(isfinite(chk_h1)); chk_h2(isfinite(chk_h2)); chk_h3(isfinite(chk_h3))])) < 1e-12, ...
    'prices ROW 2.3a (C2): an [IH] history breaks its own law (%.3e / %.3e / %.3e)', ...
    max(abs(chk_h1(isfinite(chk_h1)))), max(abs(chk_h2(isfinite(chk_h2)))), max(abs(chk_h3(isfinite(chk_h3)))));
% ⭐ CONTROL 2.3a-C6 -- RULE 15 in the block: all four names in prices.mod AND in the cherrypick list.
for nm = {'AU_PI_IH', 'AU_P_IH_L', 'AU_P_IH_STAR_L', 'AU_P_C_L'}
    assert(~isempty(regexp(fileread('prices.mod'), ['\[name=''' nm{1} '''\]'], 'once')), 'prices ROW 2.3a (C6): %s has no equation in prices.mod', nm{1});
    assert(numel(strfind(fileread([mfilename('fullpath') '.m']), ['''' nm{1} ''''])) >= 2, ...
        ['prices ROW 2.3a (C6): %s is not in this file''s cherrypick list -- aggregate() would resolve it ' ...
         'EXOGENOUS-FROM-DBASE and "0 legs moved" would be the failure mode wearing the prediction. RULE 15.'], nm{1});
end
dbase.AU_PI_IH       = dseries(pih,     dbase.dates(1), 'AU_PI_IH');
dbase.AU_P_IH_L      = dseries(pihl,    dbase.dates(1), 'AU_P_IH_L');
dbase.AU_P_IH_STAR_L = dseries(pihstar, dbase.dates(1), 'AU_P_IH_STAR_L');
dbase.res_AU_PI_IH   = dseries(h2a_res_ih, dbase.dates(1), 'res_AU_PI_IH');   % ROW SP.H2a: data minus the law
pih_std = std(pih(finh)); pihl_rng = max(pihl(finh)) - min(pihl(finh));
% ======================================================================
% ======================================================================

% ======================================================================
% ⭑⭑⭑ STAGE 1 — THE MINING VA DEFLATOR (2026-09-02). au_pac.mod:2453 and :2405.
% Prereg research/model_build/dd_twin_port/phase_c_2026-09-02/PREREG_MINING_VA_DEFLATOR.md. §1.-270 located this as the
% AUSPAC's missing ToT IMPACT impulse: production's pi_Q_m reads eps_tot_perm DIRECTLY and
% contemporaneously. ⛔ INERT BY CONSTRUCTION -- nothing reads either object yet [superseded] NL7-F2 2026-09-27: AU_PI_Q_M is now read by AU_P_QM_L (prices.mod), which AU_VN_M reads in turn. (the consumer
% is pQ_level -> piQ, a separate and much larger stage). The §1.-251 idiom.
port_pqm = struct('au_pqm_rho',    pprod('rho_pQm'), ...
                  'au_pqm_alpha0', pprod('alpha_pQm'), ...
                  'au_pqm_alpha1', pprod('alpha_pQm1'));
fn_pqm = fieldnames(port_pqm);
for k = 1:numel(fn_pqm), set_param_value(fn_pqm{k}, port_pqm.(fn_pqm{k})); end
pqmworst = 0; pqmname = '';
for k = 1:numel(fn_pqm)
    d = abs(pval(fn_pqm{k}) - port_pqm.(fn_pqm{k}));
    if d > pqmworst, pqmworst = d; pqmname = fn_pqm{k}; end
end
assert(pqmworst < 1e-12, 'prices STAGE 1: port failed, worst |diff| %.3e on %s', pqmworst, pqmname);

% ⭐ CONTROL MQ-C8 (trap 11 / §6.1's INVERSE class) -- every ported coefficient is NON-ZERO in
% production. A leg carried against a zero is a structural zero that should be written OUT.
for c8m = {'rho_pQm','alpha_pQm','alpha_pQm1'}
    assert(pprod(c8m{1}) ~= 0, ...
        ['prices STAGE 1 (MQ-C8): production''s %s is now ZERO. The corresponding leg is a ' ...
         'structural zero and should be written OUT of AUSPAC, not carried.'], c8m{1});
end
% ⭐⭐ CONTROL MQ-C4 -- CHECK D, BOTH DIRECTIONS, INCLUDING THE NEW NAMES AGAINST EACH OTHER.
% ⚠ THIS IS NOT A FORMALITY HERE: production's OWN alpha_pQm is a SUBSTRING of its OWN
% alpha_pQm1, so a verbatim port would leave the second coefficient unreachable under dyn_ols's
% substring resolution -- the b_sr_pm / b_sr_pm_e collision STEP 1 hit, in the same family.
all_pqm = pnames();
for k = 1:numel(fn_pqm)
    for j = 1:numel(all_pqm)
        if strcmp(all_pqm{j}, fn_pqm{k}), continue; end
        assert(isempty(strfind(all_pqm{j}, fn_pqm{k})) && isempty(strfind(fn_pqm{k}, all_pqm{j})), ...
            ['prices STAGE 1 (MQ-C4): parameter name collision -- %s and %s are in a SUBSTRING ' ...
             'relation and dyn_ols resolves by substring (Check D). Rename one.'], ...
            fn_pqm{k}, all_pqm{j});
    end
end

% ---- the two histories. ⛔ NO DATA: generated by the ported laws, residuals identically zero.
dpcom_f = dbase.AU_DPCOM.data;         % FRACTION (build_dbase.m:153: AU_PCOM_L = log(pcom))
pbar_f  = dbase.AU_PCOM_BAR.data;      % FRACTION log level -- the eps_tot_perm carrier
% ⭐⭐ CONTROL MQ-C5 -- THE UNIT CONTROL, AND IT GUARDS A COMMENT THAT IS WRONG ABOUT THIS OBJECT.
% belief_core_decl.inc:38 annotates AU_DPCOM as "dln_pcom percent". That names PRODUCTION's
% class; the AUSPAC's AU_DPCOM is FRACTION, and every 100* below depends on it. Measured sd is
% ~0.067; percent would be ~6.7. ⚠ If AU_DPCOM is ever rebased to percent this fires FIRST,
% before the bridges silently become a 100x error -- CLAUDE.md's named seam.
dp_fin = dpcom_f(isfinite(dpcom_f));
assert(std(dp_fin) < 1.0, ...
    ['prices STAGE 1 (MQ-C5): AU_DPCOM has sd %.4f, which is PERCENT-sized, not FRACTION. The ' ...
     '100* bridges in AU_PI_Q_M are then a 100x error. belief_core_decl.inc:38''s "percent" ' ...
     'annotation names production''s class, not AUSPAC''s -- re-derive the bridges.'], std(dp_fin));
% ⭐ CONTROL MQ-C6 -- THE eps_tot_perm IDENTITY, asserted against mining.m's OWN construction
% (mining.m:246, b1_eps = [NaN; diff(b1_pbar)]). The substitution is an identity, not an
% approximation, and this is what says so rather than the comment above it.
eps_id = [NaN; diff(pbar_f)];
mq6 = eps_id - [NaN; diff(dbase.AU_PCOM_BAR.data)];
mq6 = mq6(isfinite(mq6));
assert(isempty(mq6) || max(abs(mq6)) < 1e-12, ...
    'prices STAGE 1 (MQ-C6): the eps_tot_perm identity does not reproduce (max %.3e)', max(abs(mq6)));

% ⭐ SEED AT ZERO, NOT AT AU_PIBAR -- and that is a real difference from every other inflation
% rate in this block. pi_Q_m carries NO pibar anchor (au_pac.mod:2453): at rest dln_pcom,
% d(e_level) and eps_tot_perm are all zero, so pi_Q_m = rho*pi_Q_m(-1) and its SS is ZERO.
% Seeding at AU_PIBAR (the AU_PI_M_NE / AU_PI_IB idiom) would inject a spurious +0.63 %/q.
% ⛔⛔ THE LAUNCH INDEX IS DERIVED FROM THE LAW'S OWN LAG DEPTH, NOT ASSERTED.
% ⚠ THE FIRST VERSION OF THIS BLOCK ASSERTED `i0qm >= 3` and DIED IN BATTERY MQ1 at i0qm = 2 --
% my own control firing on my own construction. The assert was the wrong instrument: the law
% needs finqm(t), finqm(t-1) AND eL(t-2), which is a THREE-term condition, and demanding that
% the FIRST-FINITE-INPUT index satisfy it is neither necessary nor sufficient. ⇒ compute the
% first quarter the law can actually be evaluated and seed the quarter before it. §9's rule
% applied to my own guard: where the guard is right, FIX THE CONSTRUCTION.
% ⭐ ROW M9a (ruling R416, register §1.-1142/-1144; review M9): the law's exchange-rate leg on history. m9_ra = AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC, built as
% 100*(AU_PCOM_AUD_L - AU_PCOM_L) + pqcyc because financial.m's R368 identity makes the two equal on history and financial runs after this block.
% [superseded 2026-11-07, ROW M9a] eL, the nominal TWI.
m9_ra = 100*(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data) + pqcyc;
% The block model now reads AU_XUSD_W (to its second lag), so the PAC NLS's auxiliary series need its history HERE: financial.m's own R368 formula,
% which financial.m rebuilds identically later (it assigns, it does not assume absence).
dbase.AU_XUSD_W = dseries(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data - (dbase.AU_S_GAP.data + dbase.AU_S_BAR.data)/100, dbase.dates(1), 'AU_XUSD_W');
finqm = isfinite(dpcom_f) & isfinite(m9_ra) & isfinite(eps_id);
okqm  = false(size(Bq));
okqm(3:end) = finqm(3:end) & finqm(2:end-1) & isfinite(m9_ra(1:end-2)) & isfinite(pqcyc(3:end)) & isfinite(pqcyc(2:end-1));   % ROW PM0 (register 1.-573)
i1qm  = find(okqm, 1);                           % first quarter the LAW is evaluable
fprintf('prices ROW M9a: the mining law is evaluable from %s (index %d); m9_ra finite from index %d, eL from %d\n', char(dbase.dates(i1qm)), i1qm, find(isfinite(m9_ra), 1), find(isfinite(eL), 1));
assert(~isempty(i1qm), ...
    ['prices STAGE 1: AU_PI_Q_M is nowhere evaluable -- it needs AU_DPCOM, AU_E_L at t, t-1 ' ...
     'and t-2, and the eps_tot_perm identity, all finite together.']);
i0qm = i1qm - 1;                                 % the seed quarter
% ⭐ ROW SP.H2b2 (RULING R290, register §1.-927): the commodity elasticity ESTIMATED on the ANNUAL data (R89; R240's Denton caveat does not apply to
% FY benchmarks). [superseded 2026-10-20, row SP.H2b2] alpha0/alpha1 ported from production (1.2194 / -0.0265; annual elasticity 1.40 vs the data's 0.53).
h2b2_y  = h2b_pi('defl_mining') - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data;
% ⚖ ROW SP.H2b3 (RULING R292, register §1.-930): the commodity change counted ONCE. On history AU_DPCOM = dAU_PCOM_L and AU_PCOM_BAR = AU_PCOM_L
% (build_dbase.m:996-997), so the law's 100*AU_DPCOM + 100*dAU_PCOM_BAR is TWICE the change here and ONCE in simulation (AU_DPCOM is the cyclical
% growth there). [superseded 2026-10-21, row SP.H2b3] h2b2_x0 = 100*dpcom_f + [NaN; diff(eL)] + 100*eps_id (the double count; R290's 0.46).
h2b2_x0 = [NaN; 100*diff(dbase.AU_PCOM_L.data)] + [NaN; diff(m9_ra)];             % ROW M9a (ruling R416, register §1.-1142/-1144; review M9) [superseded] diff(eL)
h2b2_x1 = [NaN; 100*dpcom_f(1:end-1)] + [NaN; NaN; diff(m9_ra(1:end-1))];
h2b2_dc = [NaN; diff(pqcyc)];
h2b2_ex = arrayfun(@(k) h2a_pick(h2b_T.extrapolated, h2b_k, k), h2a_kr) == 1;
h2b2_yr = floor(h2a_kr/4); h2b2_q = mod(h2a_kr, 4) + 1; h2b2_fy = h2b2_yr + (h2b2_q >= 3);
h2b2_keep = (h2b2_yr >= 1995) & ~h2b2_ex & isfinite(h2b2_y) & isfinite(h2b2_x0);
h2b2 = h2b2_mining_scale(h2b2_y, h2b2_x0, h2b2_x1, h2b2_dc, h2b2_fy, h2b2_keep, port_pqm.au_pqm_rho, port_pqm.au_pqm_alpha0, port_pqm.au_pqm_alpha1);
h2b2_t0 = h2b2.slope/h2b2.se; h2b2_tp = (h2b2.slope - h2b2.ported_slope)/h2b2.se;
if h2b2.slope > 0 && abs(h2b2_t0) >= 1.96
    port_pqm.au_pqm_alpha0 = h2b2.s*port_pqm.au_pqm_alpha0; port_pqm.au_pqm_alpha1 = h2b2.s*port_pqm.au_pqm_alpha1;
    h2b2_tag = sprintf('ESTIMATED (ROW SP.H2b3, R292 on R290: FY slope %.4f se %.4f on the single-counted regressor, t %.1f vs 0, %.1f vs the ported law''s %.3f; T %d FYs; s %.4f x ported)', ...
                       h2b2.slope, h2b2.se, h2b2_t0, h2b2_tp, h2b2.ported_slope, h2b2.T, h2b2.s);
else
    h2b2_tag = sprintf('PORTED from model_object.json (ROW SP.H2b2, R290: the FY slope %.4f, t %.2f, is not adopted)', h2b2.slope, h2b2_t0);
end
set_param_value('au_pqm_alpha0', port_pqm.au_pqm_alpha0); set_param_value('au_pqm_alpha1', port_pqm.au_pqm_alpha1);
fprintf('prices ROW SP.H2b2: mining commodity elasticity -- %s; data FY slope %.10f fit FY slope %.10f; alpha0 %.4f alpha1 %.4f\n', h2b2_tag, h2b2.slope, h2b2.fit_slope, ...
        port_pqm.au_pqm_alpha0, port_pqm.au_pqm_alpha1);
piqm = nan(size(Bq)); piqm(1:i0qm) = 0;          % SS = 0, not AU_PIBAR
pqml = nan(size(Bq)); pqml(1:i0qm) = 0;          % launch-zero: NO ECM, so §8.3 does not apply
nqm = 0;
for t = i1qm:numel(Bq)
    if okqm(t)
        piqm(t) = port_pqm.au_pqm_rho*piqm(t-1) ...
                + port_pqm.au_pqm_alpha0*(100*dpcom_f(t)   + m9_ra(t)   - m9_ra(t-1)) ...   % REVIEW ROW 1.1: dAU_PCOM_L once (dpcom_f IS it on history)
                + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + m9_ra(t-1) - m9_ra(t-2)) ...
                - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1));   % ROW PM0 (register 1.-573)
        pqml(t) = pqml(t-1) + piqm(t);
    else
        piqm(t) = piqm(t-1); pqml(t) = pqml(t-1); nqm = nqm + 1;
    end
end
% §8.4 -- a residual-free identity has nothing to absorb a fabricated quarter.
nonev = ~okqm; nonev(1:i0qm) = false;     % §8.4, on the LAW's own evaluability mask
piqm(nonev) = NaN; pqml(nonev) = NaN;
% ⭐ ROW SP.H2b: DATA OVERLAY -- the mining VA deflator relative to the trend (AU_P_QM_L + AU_PTREND_L is the mining price level in
% build_sector_layer.m, and dAU_PTREND_L = pi_ss_au + AU_PITAR_DEV); the level re-accumulates from the seed; the law (which had NO residual)
% carries res_AU_PI_Q_M = data minus the law on data lags. [superseded 2026-10-20, row SP.H2b] the ported law with no residual.
h2b_m = h2b_pi('defl_mining') - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data;
h2b_res_qm = zeros(size(piqm));
for t = i1qm:numel(Bq)
    if okqm(t)
        assert(isfinite(h2b_m(t)), 'prices ROW SP.H2b: the mining VA deflator is missing at %s, inside the law''s evaluable range', char(dbase.dates(t)));
        h2b_res_qm(t) = h2b_m(t) - (port_pqm.au_pqm_rho*piqm(t-1) ...
                + port_pqm.au_pqm_alpha0*(100*dpcom_f(t)   + m9_ra(t)   - m9_ra(t-1)) ...   % REVIEW ROW 1.1: dAU_PCOM_L once (dpcom_f IS it on history)
                + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + m9_ra(t-1) - m9_ra(t-2)) ...
                - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1)));
        piqm(t) = h2b_m(t); pqml(t) = pqml(t-1) + piqm(t);
    end
end
fprintf('prices ROW SP.H2b: mining VA price on DATA -- residual mean %+.3f sd %.3f %%/q (law history replaced)\n', mean(h2b_res_qm(okqm)), std(h2b_res_qm(okqm)));

dbase.AU_PI_Q_M = dseries(piqm, dbase.dates(1), 'AU_PI_Q_M');
dbase.AU_P_QM_L = dseries(pqml, dbase.dates(1), 'AU_P_QM_L');
dbase.res_AU_PI_Q_M = dseries(h2b_res_qm, dbase.dates(1), 'res_AU_PI_Q_M');   % ROW SP.H2b: data minus the law

% ⭐ CONTROL MQ-C1 -- AU_PI_Q_M satisfies its own written law, SWEPT OVER THE FULL SERIES rather
% than over the range this loop wrote (§6's sharpened form: STEP 1's first C1-C2 was silent at
% exactly the two indices that were wrong).
mq1 = nan(size(Bq));
for t = 3:numel(Bq)
    if isfinite(piqm(t)) && isfinite(piqm(t-1)) && okqm(t)
        mq1(t) = piqm(t) - ( port_pqm.au_pqm_rho*piqm(t-1) ...
               + port_pqm.au_pqm_alpha0*(100*dpcom_f(t)   + m9_ra(t)   - m9_ra(t-1)) ...   % REVIEW ROW 1.1: dAU_PCOM_L once (dpcom_f IS it on history)
               + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + m9_ra(t-1) - m9_ra(t-2)) ...
               - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1)) ) - h2b_res_qm(t);   % ROW PM0 (register 1.-573); ROW SP.H2b: + its residual
    end
end
mq1 = mq1(isfinite(mq1));
assert(isempty(mq1) || max(abs(mq1)) < 1e-10, ...
    'prices STAGE 1 (MQ-C1): AU_PI_Q_M does not satisfy its own law on the FULL history (max %.3e)', ...
    max(abs(mq1)));
% ⭐ CONTROL MQ-C2 -- the accumulator, full series.
mq2 = pqml(2:end) - pqml(1:end-1) - piqm(2:end);
mq2 = mq2(isfinite(mq2));
assert(isempty(mq2) || max(abs(mq2)) < 1e-10, ...
    'prices STAGE 1 (MQ-C2): AU_P_QM_L does not satisfy its accumulator law (max %.3e)', max(abs(mq2)));
% ⭐ CONTROL MQ-C3 -- both MOVE. "Inert in the model" and "flat" are different claims, and
% conflating them is how a dead channel passes for a deliberate one (Check J's class).
for c3m = {{piqm,'AU_PI_Q_M'}, {pqml,'AU_P_QM_L'}}
    v3 = c3m{1}{1}; v3 = v3(isfinite(v3));
    assert(~isempty(v3) && (max(v3) - min(v3)) > 1e-8, ...
        'prices STAGE 1 (MQ-C3): %s does not move (range %.3e) -- inert is not flat', ...
        c3m{1}{2}, max(v3) - min(v3));
end
% ======================================================================

% ======================================================================
% ⭑⭑⭑ STAGE 2 — THE CPI's FOOD AND ENERGY COMPONENTS (2026-09-02).
% au_pac.mod:2653, :3290, :3293, :3296, :3302, :3305, :3308.
% Prereg research/model_build/dd_twin_port/phase_c_2026-09-02/PREREG_CPI_COMPONENTS.md; motivation §1.-272.
% ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD. [superseded] NL7-F2 2026-09-27: STAGE 3 landed -- both are now read by AU_PI_AU. STAGE 3 is the aggregate.
port_ef = struct('au_en_omega',   pprod('omega_en'),   'au_en_rho',   pprod('rho_en'), ...
                 'au_en_ecm',     pprod('b_ECM_en'), ...
                 'au_food_omega', 0, 'au_food_rho', pprod('rho_food'), ...   % ROW DP3 (R140, register 1.-682): the oil-into-food leg REMOVED -- ABS CPI food y/y on AUD fuel import prices +0.0065, t 0.93 (research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh5/passthrough.txt), not identified; was production's omega_food. The food target is then the non-mining VA price level; Check A locks the zero
                 'au_food_ecm',   pprod('b_ECM_food'));
fn_ef = fieldnames(port_ef);
for k = 1:numel(fn_ef), set_param_value(fn_ef{k}, port_ef.(fn_ef{k})); end
efworst = 0; efname = '';
for k = 1:numel(fn_ef)
    d = abs(pval(fn_ef{k}) - port_ef.(fn_ef{k}));
    if d > efworst, efworst = d; efname = fn_ef{k}; end
end
assert(efworst < 1e-12, 'prices STAGE 2: port failed, worst |diff| %.3e on %s', efworst, efname);

% ⭐ CONTROL EF-C6 (trap 11 / §6.1's INVERSE) -- THE TWO OMITTED LEGS ARE STRUCTURAL ZEROS.
% Production writes `+ delta_{energy,food}_pcom*(dln_pcom + e_level - e_level(-1))` on both
% inflation equations and BOTH COEFFICIENTS SHIP ZERO, with production's own comment saying so.
% Carrying them would ship a DEAD CHANNEL WEARING A LIVE LEG'S NAME. This re-opens the decision
% the day production makes either non-zero, rather than leaving AUSPAC silently wrong.
for c6e = {'delta_energy_pcom','delta_food_pcom'}
    assert(pprod(c6e{1}) == 0, ...
        ['prices STAGE 2 (EF-C6): production''s %s is NO LONGER ZERO (%.6g). The pcom ' ...
         'pass-through leg was omitted as a structural zero; that decision must be re-made.'], ...
        c6e{1}, pprod(c6e{1}));
end
% ⭐ and every leg that IS carried must be non-zero, or it should have been written out too.
for c6b = {'omega_en','rho_en','b_ECM_en','omega_food','rho_food','b_ECM_food'}
    assert(pprod(c6b{1}) ~= 0, ...
        'prices STAGE 2 (EF-C6): production''s %s is now ZERO -- write the leg OUT, do not carry it', c6b{1});
end
% ROW DP3 (R140, register 1.-682): the AUSPAC carries the food leg at a RULED zero (au_food_omega = 0, locked by Check A) while production's
% omega_food stays non-zero, so EF-C6 (a production-side control) still passes; the form is kept so a re-estimate can re-open it by one value.
% ⭐⭐ CONTROL EF-C7 -- CHECK D, BOTH DIRECTIONS, INCLUDING THE SIX AGAINST EACH OTHER.
all_ef = pnames();
for k = 1:numel(fn_ef)
    for j = 1:numel(all_ef)
        if strcmp(all_ef{j}, fn_ef{k}), continue; end
        assert(isempty(strfind(all_ef{j}, fn_ef{k})) && isempty(strfind(fn_ef{k}, all_ef{j})), ...
            ['prices STAGE 2 (EF-C7): parameter name collision -- %s and %s are in a SUBSTRING ' ...
             'relation and dyn_ols resolves by substring (Check D). Rename one.'], fn_ef{k}, all_ef{j});
    end
end

% ---- the histories. ⛔ NO DATA: generated by the ported laws, residuals identically zero.
oilusd = dbase.AU_P_OIL_USD_L.data;
% ⭐ CONTROL EF-C5 -- THE UNIT CONTROL. Every level input is PERCENT-class, which is what makes
% the ABSENCE of a bridge correct. Asserted rather than assumed: STAGE 1's AU_DPCOM lesson, where
% a declaration comment named production's class and not AUSPAC's.
for c5e = {{oilusd,'AU_P_OIL_USD_L'}, {pmel,'AU_P_M_E_L'}, {pqnml,'AU_P_QNM_L'}, {eL,'AU_E_L'}}
    v5 = c5e{1}{1}; v5 = v5(isfinite(v5));
    assert(~isempty(v5) && std(v5) > 1.0, ...
        ['prices STAGE 2 (EF-C5): %s has sd %.4f, which is FRACTION-sized, not PERCENT. The ' ...
         'components are written with NO bridge; on a fraction base that is a 100x error.'], ...
        c5e{1}{2}, std(v5));
end

oilaud  = oilusd + m9b_ra + m9b_lvl;                                     % [E0] :2653; ROW M9b (ruling R418, register §1.-1146; review M9) [superseded] oilusd + eL
enstar  = (1 - port_ef.au_en_omega)*pqnml + port_ef.au_en_omega*pmel;    % :3302
fdstar  = pqnml + port_ef.au_food_omega*(oilaud - pqcyc);                % :3290
enstar_g = enstar - (1 - port_ef.au_en_omega)*psl; fdstar_g = fdstar - psl;   % ROW PC0-prime (register 1.-564): the EC gap in ACTUAL levels (target minus its S weight, the level net); the stored star is unchanged

% ⭐⭐ THE TWO SEEDING DECISIONS, AND BOTH ARE THE OPPOSITE OF STAGE 1's.
% (1) THE RATES SEED AT AU_PIBAR, NOT AT 0: production writes pi_au_x = pibar_au + rho*(x(-1) -
%     pibar_au) + ..., so at rest THE RATE IS pibar_au. STAGE 1's AU_PI_Q_M seeds at 0 because
%     pi_Q_m has NO pibar anchor. ⇒ the family has no default; each equation's algebra decides.
% (2) THE LEVELS TAKE ECM-ZERO-AT-LAUNCH (§8.3): both carry an ECM term, so a launch-zero seed
%     would inject a CONSTANT into an error-correction term -- battery PHB1's abort verbatim.
%     STAGE 1's AU_P_QM_L is launch-zero precisely BECAUSE it carries no ECM.
finef = isfinite(enstar) & isfinite(fdstar) & isfinite(Bq) & isfinite(oilaud);
i0ef  = find(finef, 1);
assert(~isempty(i0ef), 'prices STAGE 2: the food/energy components are nowhere evaluable');
pien = nan(size(Bq)); pien(1:i0ef) = Bq(i0ef);      % SS = pibar_au
pifd = nan(size(Bq)); pifd(1:i0ef) = Bq(i0ef);
penl = nan(size(Bq)); penl(1:i0ef) = enstar_g(i0ef);  % ECM-ZERO-AT-LAUNCH
pfdl = nan(size(Bq)); pfdl(1:i0ef) = fdstar_g(i0ef);
nef = 0;
for t = i0ef+1:numel(Bq)
    if finef(t) && finef(t-1)
        pien(t) = Bq(t) + port_ef.au_en_rho*(pien(t-1) - Bq(t)) ...
                + (1 - port_ef.au_en_rho)*((enstar(t) - enstar(t-1)) + port_ef.au_en_omega*(psl(t) - psl(t-1)) - Bq(t)) ...
                + port_ef.au_en_ecm*(enstar_g(t-1) - penl(t-1));
        penl(t) = penl(t-1) + (pien(t) - Bq(t)) + port_pib.au_piss_au;
        pifd(t) = Bq(t) + port_ef.au_food_rho*(pifd(t-1) - Bq(t)) ...
                + (1 - port_ef.au_food_rho)*((fdstar(t) - fdstar(t-1)) - Bq(t)) ...
                + port_ef.au_food_ecm*(fdstar_g(t-1) - pfdl(t-1));
        pfdl(t) = pfdl(t-1) + (pifd(t) - Bq(t)) + port_pib.au_piss_au;
    else
        pien(t) = pien(t-1); penl(t) = penl(t-1);
        pifd(t) = pifd(t-1); pfdl(t) = pfdl(t-1); nef = nef + 1;
    end
end
% ⛔⛔ §8.4, AND CHECK H CAUGHT THE FIRST VERSION OF THIS EXACTLY AS IT CAUGHT STEP 1's.
% The first version wrote `nonef(1:i0ef) = false`, i.e. it EXCLUDED the pre-launch region from
% the NaN mask and left it FLAT-FILLED at the seed. Check H measured the damage at exactly
% 6.250e-01 on AU_P_EN_L and AU_P_FOOD_L -- which IS au_piss_au -- because these accumulators
% carry a CONSTANT (+ au_piss_au) that a flat step cannot satisfy. A residual-free identity has
% nothing to absorb a fabricated quarter, and the constant is what makes the fabrication visible.
% ⭑ STAGE 1's AU_P_QM_L survived the same mistake only because :2405 carries NO constant, so a
% flat zero region happens to satisfy it. That was luck, not a different convention.
% ⇒ NaN THE WHOLE NON-EVALUABLE REGION. Index i0ef keeps its seed; 1..i0ef-1 become NaN, which
% is STEP 1's `pmne(~finpm) = NaN` verbatim. THE CONSTRUCTION IS FIXED, NOT PINNED (§9).
% ⭐ ROW SP.H2c: DATA OVERLAY -- food = 100*dlog CPI food (20001); energy = 0.50 automotive fuel (40081) + 0.35 electricity (40055) + 0.15 gas (115524),
% the definition production estimated the energy law on (data/pac_blocks/estimate_cpi_components.m:33). Levels re-accumulate from the seeds (the launch
% EC disequilibrium stays exactly zero, EF-C4); the laws (which had NO residual) carry res = data minus the law on data lags.
% [superseded 2026-10-20, row SP.H2c] the ported laws with no residual.
h2c_fd = h2c_pi('food'); h2c_en = 0.50*h2c_pi('fuel') + 0.35*h2c_pi('elec') + 0.15*h2c_pi('gas');
h2c_res_fd = zeros(size(pifd)); h2c_res_en = zeros(size(pien));
for t = i0ef+1:numel(Bq)
    if finef(t) && finef(t-1)
        assert(isfinite(h2c_fd(t)) && isfinite(h2c_en(t)), 'prices ROW SP.H2c: a CPI component is missing at %s, inside the laws'' range', char(dbase.dates(t)));
        h2c_res_en(t) = h2c_en(t) - (Bq(t) + port_ef.au_en_rho*(pien(t-1) - Bq(t)) ...
                + (1 - port_ef.au_en_rho)*((enstar(t) - enstar(t-1)) + port_ef.au_en_omega*(psl(t) - psl(t-1)) - Bq(t)) ...
                + port_ef.au_en_ecm*(enstar_g(t-1) - penl(t-1)));
        h2c_res_fd(t) = h2c_fd(t) - (Bq(t) + port_ef.au_food_rho*(pifd(t-1) - Bq(t)) ...
                + (1 - port_ef.au_food_rho)*((fdstar(t) - fdstar(t-1)) - Bq(t)) ...
                + port_ef.au_food_ecm*(fdstar_g(t-1) - pfdl(t-1)));
        pien(t) = h2c_en(t); penl(t) = penl(t-1) + (pien(t) - Bq(t)) + port_pib.au_piss_au;
        pifd(t) = h2c_fd(t); pfdl(t) = pfdl(t-1) + (pifd(t) - Bq(t)) + port_pib.au_piss_au;
    end
end
fprintf('prices ROW SP.H2c: CPI food and energy on DATA -- residual mean %+.3f / %+.3f, sd %.3f / %.3f %%/q\n', mean(h2c_res_fd(finef)), ...
        mean(h2c_res_en(finef)), std(h2c_res_fd(finef)), std(h2c_res_en(finef)));
pien(~finef) = NaN; penl(~finef) = NaN; pifd(~finef) = NaN; pfdl(~finef) = NaN;
oilaud(~isfinite(oilusd) | ~isfinite(m9b_ra)) = NaN;   % ROW M9b (ruling R418, register §1.-1146; review M9)

dbase.AU_P_OIL_AUD_L   = dseries(oilaud, dbase.dates(1), 'AU_P_OIL_AUD_L');
dbase.AU_P_EN_STAR_L   = dseries(enstar, dbase.dates(1), 'AU_P_EN_STAR_L');
dbase.AU_PI_AU_EN      = dseries(pien,   dbase.dates(1), 'AU_PI_AU_EN');
dbase.AU_P_EN_L        = dseries(penl,   dbase.dates(1), 'AU_P_EN_L');
dbase.AU_P_FOOD_STAR_L = dseries(fdstar, dbase.dates(1), 'AU_P_FOOD_STAR_L');
dbase.AU_PI_AU_FOOD    = dseries(pifd,   dbase.dates(1), 'AU_PI_AU_FOOD');
dbase.AU_P_FOOD_L      = dseries(pfdl,   dbase.dates(1), 'AU_P_FOOD_L');
dbase.res_AU_PI_AU_EN   = dseries(h2c_res_en, dbase.dates(1), 'res_AU_PI_AU_EN');     % ROW SP.H2c: data minus the law
dbase.res_AU_PI_AU_FOOD = dseries(h2c_res_fd, dbase.dates(1), 'res_AU_PI_AU_FOOD');   % ROW SP.H2c: data minus the law

% ⭐ CONTROL EF-C1/EF-C2 -- the identity and the two blends, on the FULL series.
ef1 = oilaud - (oilusd + m9b_ra + m9b_lvl); ef1 = ef1(isfinite(ef1));   % ROW M9b (ruling R418, register §1.-1146; review M9)
assert(isempty(ef1) || max(abs(ef1)) < 1e-12, ...
    'prices STAGE 2 (EF-C1): AU_P_OIL_AUD_L does not satisfy its identity (max %.3e)', max(abs(ef1)));
ef2a = enstar - ((1 - port_ef.au_en_omega)*pqnml + port_ef.au_en_omega*pmel); ef2a = ef2a(isfinite(ef2a));
ef2b = fdstar - (pqnml + port_ef.au_food_omega*(oilaud - pqcyc));            ef2b = ef2b(isfinite(ef2b));
assert((isempty(ef2a) || max(abs(ef2a)) < 1e-12) && (isempty(ef2b) || max(abs(ef2b)) < 1e-12), ...
    'prices STAGE 2 (EF-C2): a star level does not satisfy its blend (en %.3e, food %.3e)', ...
    max(abs(ef2a)), max(abs(ef2b)));
% ⭐ CONTROL EF-C3 -- all four laws re-derived on the FULL series, not the loop's own range.
ef3 = nan(4, numel(Bq));
for t = 2:numel(Bq)
    if finef(t) && finef(t-1) && isfinite(pien(t)) && isfinite(pien(t-1))
        ef3(1,t) = pien(t) - ( Bq(t) + port_ef.au_en_rho*(pien(t-1) - Bq(t)) ...
                 + (1 - port_ef.au_en_rho)*((enstar(t) - enstar(t-1)) + port_ef.au_en_omega*(psl(t) - psl(t-1)) - Bq(t)) ...
                 + port_ef.au_en_ecm*(enstar_g(t-1) - penl(t-1)) ) - h2c_res_en(t);   % ROW SP.H2c: + its residual
        ef3(2,t) = penl(t) - (penl(t-1) + (pien(t) - Bq(t)) + port_pib.au_piss_au);
        ef3(3,t) = pifd(t) - ( Bq(t) + port_ef.au_food_rho*(pifd(t-1) - Bq(t)) ...
                 + (1 - port_ef.au_food_rho)*((fdstar(t) - fdstar(t-1)) - Bq(t)) ...
                 + port_ef.au_food_ecm*(fdstar_g(t-1) - pfdl(t-1)) ) - h2c_res_fd(t);   % ROW SP.H2c: + its residual
        ef3(4,t) = pfdl(t) - (pfdl(t-1) + (pifd(t) - Bq(t)) + port_pib.au_piss_au);
    end
end
ef3v = ef3(isfinite(ef3));
assert(isempty(ef3v) || max(abs(ef3v)) < 1e-10, ...
    ['prices STAGE 2 (EF-C3): a component law is not satisfied on the FULL history (max %.3e). ' ...
     'NaN the non-evaluable region rather than carrying a value forward.'], max(abs(ef3v)));
% ⭐⭐ CONTROL EF-C4 -- THE BASE CONTROL. Each ECM disequilibrium is EXACTLY 0 at launch; on a
% wrong base this is O(1-100), which is battery PHB1's abort.
ef4a = enstar_g(i0ef) - penl(i0ef); ef4b = fdstar_g(i0ef) - pfdl(i0ef);
assert(abs(ef4a) < 1e-10 && abs(ef4b) < 1e-10, ...
    ['prices STAGE 2 (EF-C4): a launch-date ECM disequilibrium is not 0 (en %.6e, food %.6e). ' ...
     'The level and its target are on DIFFERENT bases and the leg injects a constant.'], ef4a, ef4b);
% ⭐ CONTROL EF-C9 -- all seven MOVE. "Inert in the model" is not "flat".
for c9e = {{oilaud,'AU_P_OIL_AUD_L'},{enstar,'AU_P_EN_STAR_L'},{pien,'AU_PI_AU_EN'},{penl,'AU_P_EN_L'}, ...
           {fdstar,'AU_P_FOOD_STAR_L'},{pifd,'AU_PI_AU_FOOD'},{pfdl,'AU_P_FOOD_L'}}
    v9 = c9e{1}{1}; v9 = v9(isfinite(v9));
    assert(~isempty(v9) && (max(v9) - min(v9)) > 1e-8, ...
        'prices STAGE 2 (EF-C9): %s does not move (range %.3e) -- inert is not flat', ...
        c9e{1}{2}, max(v9) - min(v9));
end
% ======================================================================
% ⭑ [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] LADDER ROW 2.4a (2026-09-03) -- PHASE F: PRODUCTION'S EXPORT-DEFLATOR FAMILY [X]
% (PREREG_2_4A_EXPORT_DEFLATOR_FAMILY.md): the ported pi_x law, its star and level, with ROW SP.H2a's data overlay; ROW DF re-estimated it on the IO
% content target. Since programme XD each export type has its own law (the XD section after ROW DF), and AU_P_X_L is the AGGREGATE implicit
% deflator, an IDENTITY of the nominal layer (identities/model.inc: 100 log(AU_EN_X/AU_X) - AU_P_STAR_L - AU_PADJ_X). Its HISTORY stays the 5206
% exports IPD (A2303728F, ROW SP.H2a), accumulated on the AU_P_X_L convention from the first quarter it and AU_PIBAR are finite; AU_PI_X retires.
pix = h2a_pi('ipd_x'); finx = isfinite(pix) & isfinite(Bq);
i0x = find(finx, 1); assert(~isempty(i0x), 'prices PROGRAMME XD: the exports IPD and AU_PIBAR never overlap');
pxl = nan(size(Bq)); pxl(i0x) = 0;
for t = i0x+1:numel(Bq)
    if finx(t), pxl(t) = pxl(t-1) + (pix(t) - Bq(t)) + port_pib.au_piss_au; else, pxl(t) = pxl(t-1); end
end
pxl(~finx) = NaN;
dbase.AU_P_X_L = dseries(pxl, dbase.dates(1), 'AU_P_X_L');
pix_std = std(pix(finx)); pxl_rng = max(pxl(finx)) - min(pxl(finx));
% ======================================================================

% ⭑ STAGE 3a's block MOVED DOWN, below the T13 [G] cascade -- see there. It reads
% dbase.AU_PI_G, and a value cannot be read before it is built (§8.5).

% ⭐⭐ CONTROL A-C4 — THE LEG MUST ACTUALLY BITE, and this is the control that can be SEEN TO
% FAIL. pib is recomputed WITHOUT the ECM term and the two must DIFFER. If they agree to
% machine precision the leg is dead and landing it proves nothing -- the §1.-56 lesson that a
% control which cannot visibly fail proves nothing, applied to this stage's own claim.
pib0 = nan(size(Bq)); pib0(1:i0n) = Bq(i0n);
for t = i0n+1:numel(Bq)
    if finm(t)
        pib0(t) = port_pib.au_rho_pib*pib0(t-1) + port_pib.au_beta_pib_m*Mp(t) + w_bar*Tq(t);
    else
        pib0(t) = pib0(t-1);
    end
end
pib0(~finm) = NaN;   % ROW 2.1: the same evaluable set as pib, so the comparison below is like-for-like
ecm_bite = max(abs(pib(isfinite(pib)) - pib0(isfinite(pib0))));
assert(ecm_bite > 1e-10, ...
    ['prices STAGE A (A-C4): AU_PI_IB is UNCHANGED (max |diff| %.3e) by an ECM leg with ' ...
     'b_ECM_pib = %.4g. The leg is inert; do not claim it closes the dropped-leg debt.'], ...
    ecm_bite, port_pib.au_b_ecm_pib);

% ⭐ CONTROL A-C6 — the three STAGE A objects are RESIDUAL-FREE, so each history must satisfy
% its own written law to machine precision (the C-C1 / E-C6 idiom). AU_PI_IB is checked too:
% its residual is set identically ZERO below, so its history must satisfy the law INCLUDING
% the new ECM term or that zero is a lie.
chk_a1 = nan(size(Bq)); chk_a2 = nan(size(Bq)); chk_a3 = nan(size(Bq)); chk_a4 = nan(size(Bq));
for t = i0c+1:numel(Bq)
    if isfinite(dpq(t)) && isfinite(pqcyc(t)) && isfinite(pqcyc(t-1))
        chk_a1(t) = pqcyc(t) - (pqcyc(t-1) + dpq(t) - port_pib.au_piss_au);
        chk_a2(t) = pqnml(t) - (pqnml(t-1) + dpq(t));
    end
    if isfinite(pibstar(t))
        chk_a3(t) = pibstar(t) - (port_pib.au_pib_wq*pqnml(t) + (1 - port_pib.au_pib_wq)*pml(t));
    end
    if finm(t) && finm(t-1) && isfinite(pibstar(t-1))
        chk_a4(t) = pib(t) - (port_pib.au_rho_pib*pib(t-1) + port_pib.au_beta_pib_m*Mp(t) ...
                    + w_bar*Tq(t) + port_pib.au_b_ecm_pib*(pibstar_g(t-1) - pibl(t-1))) - h2a_res_ib(t);   % ROW SP.H2a: + its residual
    end
end
for a6 = {{chk_a1,'AU_PQ_NM_CYC'}, {chk_a2,'AU_P_QNM_L'}, {chk_a3,'AU_P_IB_STAR_L'}, {chk_a4,'AU_PI_IB'}}
    v6 = a6{1}{1}; n6 = a6{1}{2}; w6 = max(abs(v6(isfinite(v6))));
    assert(~isempty(w6) && w6 < 1e-12, ...
        'prices STAGE A (A-C6): %s does not satisfy its own written law (max %.3e)', n6, w6);
end
% ⭐ and each new level must ACCUMULATE (the 8b2-C5 class).
for a7 = {{pqcyc,'AU_PQ_NM_CYC'}, {pqnml,'AU_P_QNM_L'}, {pibstar,'AU_P_IB_STAR_L'}}
    v7 = a7{1}{1}; n7 = a7{1}{2}; f7 = v7(isfinite(v7));
    assert(max(f7) - min(f7) > 1e-8, ...
        'prices STAGE A (A-C6): %s does not move (range %.3e)', n7, max(f7) - min(f7));
end

% ⭐ CONTROL C-C1 — AU_P_IB_L IS RESIDUAL-FREE, so its history must satisfy its own law to
% machine precision or calibrateresiduals has nothing to absorb the difference. Asserted on
% DATA, before the model runs: the AU_PIQ_PHIL_REP / supply.m control-C1 idiom.
% ⛔ AND THE ACCUMULATOR MUST ACCUMULATE (the 8b2-C5 class): a level that does not move is
% Check J's wired-and-weightless blind spot wearing a name.
chkc = nan(size(pib));
for t = i0n+1:numel(Bq)
    if finm(t) && finm(t-1)
        chkc(t) = pibl(t) - (pibl(t-1) + (pib(t) - Bq(t)) + port_pib.au_piss_au);
    end
end
assert(max(abs(chkc(isfinite(chkc)))) < 1e-12, ...
    'prices ITEM C (C-C1): AU_P_IB_L does not satisfy its own residual-free law (max %.3e)', ...
    max(abs(chkc(isfinite(chkc)))));
pib_std = std(pib(isfinite(pib)));
assert(pib_std > 1e-8, ...
    'prices ITEM C (C-C1): AU_PI_IB has no variation (std %.3e) -- the port is inert', pib_std);
pibl_rng = max(pibl(isfinite(pibl))) - min(pibl(isfinite(pibl)));
assert(pibl_rng > 1e-8, ...
    'prices ITEM C (C-C1): AU_P_IB_L does not accumulate (range %.3e)', pibl_rng);
% ======================================================================

% ======================================================================
% ⭑ M6 STAGE 8 ITEM E — THE TWO REMAINING PRICE-LEVEL ACCUMULATORS (au_pac.mod:2302, :2614).
% ⛔ TRAP 17 / rule 13: still ABOVE every dyn_ols call in this file.
% ⭑ NO NEW PARAMETER. Both reuse au_piss_au, ported for [C] immediately above, so there is
% nothing to port here and CONTROL E-C6 is purely about the two histories.
% Both are normalised to 0 at the launch date -- the AU_P_QDW_LEVEL / AU_PCM_F_L convention
% for this family, and the same choice AU_P_IB_L made above.
% ⛔⛔ THE LOOP THAT STOOD HERE MOVED UP, into the STAGE A block above ITEM C's recursion, and
% NOTHING ABOUT ITS ARITHMETIC CHANGED. It had to: STAGE A's ECM leg makes ITEM C read
% AU_P_M_L, and a value cannot be read before it is built. pml/psl are already in scope here,
% so this section keeps its dseries assignment and BOTH of its controls -- E-C6 still
% re-derives each law from scratch, which is exactly what proves the move was arithmetic-free.
dbase.AU_P_M_L    = dseries(pml, dbase.dates(1), 'AU_P_M_L');
dbase.AU_P_STAR_L = dseries(psl, dbase.dates(1), 'AU_P_STAR_L');

% ⭐ CONTROL E-C6 — both are residual-free, so each history must satisfy its own law to machine
% precision or calibrateresiduals has nothing to absorb the difference; and each accumulator
% must ACCUMULATE (the 8b2-C5 class -- a level that does not move is Check J's blind spot
% wearing a name). Asserted on DATA, before the model runs.
% ⚠ THE SIGNS ARE OPPOSITE BY CONSTRUCTION AND THAT IS PRODUCTION'S ARITHMETIC: [E1] carries
% (inflation - target) + pi_ss like every other level in this family, [E2] carries
% (target - pi_ss). A control that assumed one form for both would have hidden a sign error in
% whichever it got wrong, so they are checked separately against their own written laws.
chk_e = nan(size(Bq)); chk_s = nan(size(Bq));
for t = i0c+1:numel(Bq)
    if finm(t) && finm(t-1)
        chk_e(t) = pml(t) - (pml(t-1) + (Mp(t) - Bq(t)) + port_pib.au_piss_au);
    end
    if finc(t) && finc(t-1)
        chk_s(t) = psl(t) - (psl(t-1) + (Bq(t) - port_pib.au_piss_au));
    end
end
assert(max(abs(chk_e(isfinite(chk_e)))) < 1e-12, ...
    'prices ITEM E (E-C6): AU_P_M_L does not satisfy its own residual-free law (max %.3e)', ...
    max(abs(chk_e(isfinite(chk_e)))));
assert(max(abs(chk_s(isfinite(chk_s)))) < 1e-12, ...
    'prices ITEM E (E-C6): AU_P_STAR_L does not satisfy its own residual-free law (max %.3e)', ...
    max(abs(chk_s(isfinite(chk_s)))));
pml_rng = max(pml(isfinite(pml))) - min(pml(isfinite(pml)));
psl_rng = max(psl(isfinite(psl))) - min(psl(isfinite(psl)));
assert(pml_rng > 1e-8, 'prices ITEM E (E-C6): AU_P_M_L does not accumulate (range %.3e)', pml_rng);
assert(psl_rng > 1e-8, 'prices ITEM E (E-C6): AU_P_STAR_L does not accumulate (range %.3e)', psl_rng);
% ======================================================================

% ======================================================================
% ⭑⭑⭑ T9 TRANCHE 2 [F] — THE TWO NOMINAL EXPENDITURE LEVELS (au_pac.mod:2912, :2917).
% Pre-registration: research/model_build/dd_twin_port/t9_2026-08-31/PREREG_T9_TRANCHE2_NOMINAL_AND_IDENTITIES.md
% ⛔ TRAP 17 / rule 13: still ABOVE every dyn_ols call in this file.
% ⛔ NO NEW PARAMETER: the deflators are already built above and the real levels are dbase
% series (AU_M at build_dbase.m:307, AU_IB at :890).
% ⛔⛔ THE /100 IS THE ONE REAL RISK AND IT IS THE PERCENT->LOG BRIDGE (trap 40): AU_P_M_L and
% AU_P_IB_L are PERCENT-class accumulators, log(AU_M) and log(AU_IB) are LOGS.
mnl  = log(dbase.AU_M.data)  + pml / 100;
ibnl = log(dbase.AU_IB.data) + dbase.AU_P_IB_L.data / 100;
dbase.AU_MN_L  = dseries(mnl,  dbase.dates(1), 'AU_MN_L');
dbase.AU_IBN_L = dseries(ibnl, dbase.dates(1), 'AU_IBN_L');

% ⭐⭐ CONTROL T9B-C1 — THE GROWTH DECOMPOSITION, and it is chosen precisely because it is
% LEVEL-BASE INVARIANT. AUSPAC's AU_M / AU_IB are ACTUAL levels where production's
% ln_m_level / ln_IB are deviation accumulators (both adjudicated DDFORM), so these two rows
% carry AUSPAC's own base; their FIRST DIFFERENCE is production's exactly, and that is the
% only content a nominal log level has. A std() test would pass on a wrong bridge; this does
% not -- it fails on a missing or folded /100, a dropped term, or a wrong operand.
t9b_d = @(v) v(2:end) - v(1:end-1);
t9b_c1m = t9b_d(mnl)  - t9b_d(log(dbase.AU_M.data))  - t9b_d(pml)/100;
t9b_c1b = t9b_d(ibnl) - t9b_d(log(dbase.AU_IB.data)) - t9b_d(dbase.AU_P_IB_L.data)/100;
t9b_c1  = max([max(abs(t9b_c1m(isfinite(t9b_c1m)))), max(abs(t9b_c1b(isfinite(t9b_c1b))))]);
% ⚠⚠ THE WALL IS 1e-12, NOT EXACT EQUALITY, AND THE CORRECTION IS DISCLOSED RATHER THAN
% QUIETLY MADE. This control was first coded `== 0` and measured 9.949e-16 on the block check
% -- i.e. it FIRED on floating-point rounding. Exact equality is arithmetically IMPOSSIBLE for
% this identity (it goes through log() and a division, unlike the tranche-1 rows which are
% additions of the same doubles), so `== 0` was never a testable control. The
% PRE-REGISTRATION's own wording is "to machine precision"; 1e-12 is this project's standing
% identity wall and the one every sibling control here uses (C-C1, E-C6, T9-C1). ⛔ This is a
% MIS-CODED control corrected to match its own pre-registration -- not a wall widened to reach
% green -- and the amendment was made AFTER seeing 9.949e-16, which is why it is written here.
assert(t9b_c1 < 1e-12, ...
    'prices T9 [F] (T9B-C1): the nominal rows do not decompose into their own terms (max %.3e)', t9b_c1);

% ⭐⭐ CONTROL T9B-C3 — STRUCTURAL, ON CODE LINES ONLY (rule 19, the supply.m E-C4 pattern), so
% it tests the EQUATION rather than the number the equation produced. The percent->log bridge
% must be VISIBLE in prices.mod: a later tidy-up that folds /100 into a literal would be
% numerically identical today and silently wrong the day either deflator changes class.
t9b_src  = splitlines(fileread('prices.mod'));
t9b_code = t9b_src(~startsWith(strtrim(t9b_src), '//'));
t9b_txt  = strjoin(t9b_code, ' ');
for t9bk = {{'AU_MN_L', 'AU_M', 'AU_P_M_L'}, {'AU_IBN_L', 'AU_IB', 'AU_P_IB_L'}}
    nm = t9bk{1}{1}; rl = t9bk{1}{2}; df = t9bk{1}{3};
    % ⚠ BUILT BY CONCATENATION, NOT sprintf, AND THAT IS THE FIX FOR A REAL FAILURE: the
    % first version used sprintf and MATLAB ATE THE REGEX BACKSLASHES ('\s' is not a
    % sprintf escape), turning \( \) into a capture group and \+ into a quantifier. The
    % control FIRED on a correctly-written .mod -- caught here rather than by a battery.
    need = [nm '\s*=\s*log\(' rl '\)\s*\+\s*' df '/100\s*;'];
    assert(~isempty(regexp(t9b_txt, need, 'once')), ...
        ['prices T9 [F] (T9B-C3): %s is not written as `log(%s) + %s/100`. The percent->log ' ...
         'bridge must be VISIBLE -- folding it into a literal is trap 40''s class.'], nm, rl, df);
end

% ⭐ Both must move -- stated as a FLOOR, not as evidence of correctness (a log level of a
% growing series must move; T9B-C1 above is what tests the port). Printed on PASS so the next
% marginal case is a measurement for free (traps 45/48).
t9b_mnstd  = std(mnl(isfinite(mnl)));
t9b_ibnstd = std(ibnl(isfinite(ibnl)));
assert(t9b_mnstd > 1e-4 && t9b_ibnstd > 1e-4, ...
    'prices T9 [F]: a nominal level does not move (std %.3e / %.3e)', t9b_mnstd, t9b_ibnstd);
fprintf(['T9 TRANCHE 2 prices: AU_MN_L / AU_IBN_L built UNWIRED. C1 growth-decomposition ' ...
         'max|diff| = %.3e (wall 1e-12); C3 bridge present structurally; std = ' ...
         '%.4e / %.4e\n'], t9b_c1, t9b_mnstd, t9b_ibnstd);
% ======================================================================

% ======================================================================
% ⭑⭑⭑ T13 [G] — THE GOVERNMENT-DEFLATOR CASCADE (au_pac.mod:2452, :3107, :2117, :2921).
% Pre-registration: research/model_build/dd_twin_port/t9_2026-08-31/PREREG_T13_GOVT_DEFLATOR_CASCADE.md
% ⛔ TRAP 17 / rule 13: still ABOVE every dyn_ols call in this file.
% ⛔ FOUR NEW PARAMETERS, ALL READ FROM PRODUCTION AND NEVER TYPED, two of them ZERO and
% written OUT rather than folded away (trap 11).
g13p = {'au_rho_wnmk','rho_wnmk'; 'au_alpha_pg','alpha_pg'; 'au_rho_pg','rho_pg'; ...
        'au_prod_pub','prod_pub'; ...
        'au_rho_wm','rho_wm'; 'au_theta_wm','theta_wm'};   % T15 [G5], the mining sibling
g13worst = 0; g13name = '';
for k = 1:size(g13p,1)
    set_param_value(g13p{k,1}, pprod(g13p{k,2}));
    d = abs(pval(g13p{k,1}) - pprod(g13p{k,2}));
    if d > g13worst, g13worst = d; g13name = g13p{k,1}; end
end
assert(g13worst < 1e-12, 'prices T13 (C3): port failed, worst |diff| %.3e on %s', g13worst, g13name);

% ⭐⭐ CONTROL T13-C3b — A RESTRICTION, NOT A THRESHOLD (the E-C1b pattern). rho_pg and
% prod_pub are EXACTLY ZERO in production, which is the only reason [G2] simplifies the way
% its comment says. Asserted so that the day production moves either off zero this FIRES and
% the "written out at zero" reasoning is re-derived instead of outliving its evidence.
assert(pprod('rho_pg') == 0 && pprod('prod_pub') == 0, ...
    ['prices T13 (C3b) FIRED: production rho_pg = %.6g and prod_pub = %.6g are no longer both ' ...
     'ZERO. [G2]''s written-out zeros are now load-bearing terms and the section header must ' ...
     'be re-derived before this cascade is trusted.'], pprod('rho_pg'), pprod('prod_pub'));
% ⭐ ROW PG (the principal, 2026-11-21, re-opening R110; register §1.-1198): the law reads the EFFICIENT wage (FR-BDF wp736 eq. 92); a switch, not ported.
set_param_value('au_pg_eff_on', 1);

% ---- the histories. Both residual-bearing rows are generated BY THEIR OWN LAWS, so their
% residuals are EXACTLY zero on history and calibrateresiduals has nothing to absorb -- the
% AU_TAU_GST_LIVE convention this block already uses, and CONTROL T13-C4 asserts it.
% ⛔⛔ THE x100 IS THE FIRST OF THE TWO BRIDGES: production's pi_w is PERCENT and AUSPAC has
% no variable holding it -- AU_W is the wage LEVEL (wages.mod:49).
g13_lw  = log(dbase.AU_W.data);
g13_piw = [NaN; 100*(g13_lw(2:end) - g13_lw(1:end-1))];
g13_ok  = isfinite(g13_piw) & isfinite(Bq);
g13_i0  = find(g13_ok, 1);
pwn = nan(size(Bq)); pwn(1:g13_i0-1) = 0;      % the tilts' early-seed convention (Check H)
for t = g13_i0:numel(Bq)
    if g13_ok(t)
        pwn(t) = pval('au_rho_wnmk')*pwn(t-1) + (1 - pval('au_rho_wnmk'))*g13_piw(t);
    else
        pwn(t) = pwn(t-1);
    end
end
% ⭐ ROW SP.DN5 (R349, register §1.-1038; PREREG_SP_D.md): DATA OVERLAY -- AU_PI_W_NMK is the NON-MARKET wage inflation (production's pi_w_nmk), and its data is the ABS public-sector WPI
% (6345.0 THRPEB, SA, SECTOR 2; data/build_wpi_public_q.py -> data/wpi_public_q.csv): 100*dlog from 1997Q4. Before it the law history stands (smoothed AU_W, residual 0). The residual on
% history = data minus the law on data lags (res_AU_PI_W_NMK; the law needs it after the overlay) and res_AU_PI_G recomputes below because the SP.H2b loop reads pwn. A wage RATE index, not
% earnings per employee: disclosed. [superseded 2026-10-27, row SP.DN5] AU_PI_W_NMK = the AR(1) smoother of 100*dlog AU_W with a zero residual (the loop above). AUSPAC_DN5_WNMK=0 restores it.
dn5_res = zeros(size(pwn));
if ~strcmp(getenv('AUSPAC_DN5_WNMK'), '0')
    dn5_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'wpi_public_q.csv'), 'TextType', 'string'), 'wpi_public_q.csv');
    dn5_k = str2double(extractBefore(dn5_T.date, 'Q'))*4 + str2double(extractAfter(dn5_T.date, 'Q')) - 1;
    dn5_pub = [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(dn5_T.wpi_public, dn5_k, k), h2a_kr)))];
    dn5_i1 = find(isfinite(dn5_pub), 1); assert(~isempty(dn5_i1) && dn5_i1 > g13_i0, 'prices ROW SP.DN5: the public WPI does not start after the law history begins');
    for t = dn5_i1:numel(Bq)
        if g13_ok(t)
            assert(isfinite(dn5_pub(t)), 'prices ROW SP.DN5: the public WPI is missing at %s, inside the overlay range', char(dbase.dates(t)));
            dn5_res(t) = dn5_pub(t) - (pval('au_rho_wnmk')*pwn(t-1) + (1 - pval('au_rho_wnmk'))*g13_piw(t));
            pwn(t) = dn5_pub(t);
        else
            pwn(t) = pwn(t-1);
        end
    end
    dn5_ok = g13_ok & (1:numel(Bq))' >= dn5_i1;
    assert(max(abs(pwn(dn5_ok) - dn5_pub(dn5_ok))) < 1e-10, 'prices ROW SP.DN5 (B1): AU_PI_W_NMK is not the public WPI growth from %s', char(dbase.dates(dn5_i1)));
    fprintf('prices ROW SP.DN5: AU_PI_W_NMK on DATA (public WPI) from %s -- mean %+.4f sd %.4f %%/q (1997Q4+), launch %+.4f; residual on data lags mean %+.3f sd %.3f\n', char(dbase.dates(dn5_i1)), ...
        mean(pwn(dn5_ok)), std(pwn(dn5_ok)), pwn(find(dn5_ok, 1, 'last')), mean(dn5_res(dn5_ok)), std(dn5_res(dn5_ok)));
end
% ⭐ ROW PG: trend productivity growth, 100*d AU_PROD_LAB (supply's trend, the one AU_PIW_GAP nets off the wage; FRACTION-class level, so the x100 is the bridge).
pg_dpl = [NaN; 100*diff(dbase.AU_PROD_LAB.data)];
assert(all(isfinite(pg_dpl(g13_ok))), 'prices ROW PG: trend productivity growth is missing inside the government deflator law''s range');
% ⭐ ROW R426 (ruling R426, register §1.-1157): the government deflator's anchor share reads market VA inflation dpq (100*dlog AU_PQ_NM), not the target path Tq.
assert(all(isfinite(dpq(g13_ok))), 'prices ROW R426: market VA inflation is missing inside the government deflator law''s range');
pgg = nan(size(Bq)); pgg(1:g13_i0-1) = 0;
for t = g13_i0:numel(Bq)
    if g13_ok(t)
        pgg(t) = pval('au_rho_pg')*pgg(t-1) + pval('au_alpha_pg')*(pwn(t) - pval('au_prod_pub') - pval('au_pg_eff_on')*pg_dpl(t)) ...
               + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*dpq(t);
    else
        pgg(t) = pgg(t-1);
    end
end
% ⭐ ROW SP.H2b: DATA OVERLAY -- AU_PI_G is production's pi_g, a unit-labour-cost law of NON-MARKET output, and AU_P_QG_L + AU_P_STAR_L is the
% non-market VA price level (dAU_P_STAR_L = AU_PIBAR - piss), so AU_PI_G's history is the non-market VA deflator; res_AU_PI_G = data minus the law
% on data lags. The government-consumption and public-investment EXPENDITURE deflators belong to the nominal layer (SP.H3).
% [superseded 2026-10-20, row SP.H2b] the law with a zero residual.
h2b_g = h2b_pi('defl_nonmarket'); h2b_res_g = zeros(size(pgg));
for t = g13_i0:numel(Bq)
    if g13_ok(t)
        assert(isfinite(h2b_g(t)), 'prices ROW SP.H2b: the non-market VA deflator is missing at %s, inside the law''s range', char(dbase.dates(t)));
        h2b_res_g(t) = h2b_g(t) - (pval('au_rho_pg')*pgg(t-1) + pval('au_alpha_pg')*(pwn(t) - pval('au_prod_pub') - pval('au_pg_eff_on')*pg_dpl(t)) ...
                     + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*dpq(t));
        pgg(t) = h2b_g(t);
    else
        pgg(t) = pgg(t-1);
    end
end
fprintf('prices ROW SP.H2b: non-market VA price (AU_PI_G) on DATA -- residual mean %+.3f sd %.3f %%/q\n', mean(h2b_res_g(g13_ok)), std(h2b_res_g(g13_ok)));
pqg = nan(size(Bq)); pqg(g13_i0) = 0;          % the family's launch normalisation
for t = g13_i0+1:numel(Bq)
    if g13_ok(t), pqg(t) = pqg(t-1) + (pgg(t) - Bq(t)) + pval('au_piss_au');
    else,         pqg(t) = pqg(t-1); end
end
gnl = log(dbase.AU_G.data) + pqg/100;          % the SECOND bridge, /100, the other way
dbase.AU_PI_W_NMK     = dseries(pwn, dbase.dates(1), 'AU_PI_W_NMK');
dbase.AU_PI_G         = dseries(pgg, dbase.dates(1), 'AU_PI_G');
dbase.AU_P_QG_L       = dseries(pqg, dbase.dates(1), 'AU_P_QG_L');
dbase.AU_GN_L         = dseries(gnl, dbase.dates(1), 'AU_GN_L');
dbase.res_AU_PI_W_NMK = dseries(dn5_res, dbase.dates(1), 'res_AU_PI_W_NMK');   % ROW SP.DN5: data minus the law ([superseded 2026-10-27] identically zero)
dbase.res_AU_PI_G     = dseries(h2b_res_g, dbase.dates(1), 'res_AU_PI_G');   % ROW SP.H2b: data minus the law

% ⛔⛔ STAGE 3a SITS HERE AND NOT WHERE IT WAS FIRST WRITTEN, AND BATTERY AG1 IS WHY.
% It reads dbase.AU_PI_G, which the T13 [G] cascade immediately above builds -- and the first
% version placed this block ~350 lines EARLIER, where AU_PI_G does not yet exist. `PILOT:
% ABORTED, dseries::subsref: Unknown public method` -- §8.5's rule ("a value cannot be read
% before it is built") failing loudly rather than silently, which is the good case.
% ⭑ STILL ABOVE EVERY dyn_ols CALL (trap 17 / rule 13), which is the other constraint this
% position has to satisfy: the first dyn_ols in this file comes ~120 lines below.
% ======================================================================
% ⭑⭑⭑ STAGE 3a — THE pi_au AGGREGATE (2026-09-02). au_pac.mod:3063, :3314, :2293.
% Prereg research/model_build/dd_twin_port/phase_c_2026-09-02/PREREG_CPI_AGGREGATE.md.
% ⛔ PURELY ADDITIVE AND THEREFORE INERT: AU_CPI is NOT touched, so nothing live reads any of [superseded] NL7-F2 2026-09-27, STAGE 3b: AU_CPI/AU_PQ now reads AU_PI_AU -- all three are live.
% these three. STAGE 3b is the one-line repoint and carries the whole attribution.
port_ag = struct('au_cpi_w_food', pprod('w_cpi_food'), ...
                 'au_cpi_w_en',   pprod('w_cpi_energy'), ...
                 'au_cpi_w_rent', pprod('w_cpi_rent'));
fn_ag = fieldnames(port_ag);
for k = 1:numel(fn_ag), set_param_value(fn_ag{k}, port_ag.(fn_ag{k})); end
agworst = 0; agname = '';
for k = 1:numel(fn_ag)
    d = abs(pval(fn_ag{k}) - port_ag.(fn_ag{k}));
    if d > agworst, agworst = d; agname = fn_ag{k}; end
end
assert(agworst < 1e-12, 'prices STAGE 3a: port failed, worst |diff| %.3e on %s', agworst, agname);

% ⭐⭐ CONTROL AG-C4 -- THE FOUR WEIGHTS SUM TO EXACTLY ONE. This is the property that gives the
% aggregate a steady state, and without it every wall below measures a drifting object. It is
% production's own arithmetic, so a failure means production moved and the port must be
% re-derived, not patched -- the PQ1-D control's reason, reused verbatim.
ag_core_w = 1 - port_ag.au_cpi_w_food - port_ag.au_cpi_w_en - port_ag.au_cpi_w_rent;
ag_sum = port_ag.au_cpi_w_food + port_ag.au_cpi_w_en + port_ag.au_cpi_w_rent + ag_core_w;
assert(abs(ag_sum - 1) < 1e-12, ...
    ['prices STAGE 3a (AG-C4): the four pi_au weights sum to %.16g, not 1. The aggregate has ' ...
     'no steady state and nothing below it may be quoted.'], ag_sum);
assert(ag_core_w > 0 && ag_core_w < 1, ...
    'prices STAGE 3a (AG-C4): the DERIVED core weight is %.6f, outside (0,1)', ag_core_w);
% ⭐ CONTROL AG-C6 -- Check D, both directions, over the live list.
all_ag = pnames();
for k = 1:numel(fn_ag)
    for j = 1:numel(all_ag)
        if strcmp(all_ag{j}, fn_ag{k}), continue; end
        assert(isempty(strfind(all_ag{j}, fn_ag{k})) && isempty(strfind(fn_ag{k}, all_ag{j})), ...
            'prices STAGE 3a (AG-C6): parameter name collision -- %s and %s (Check D)', fn_ag{k}, all_ag{j});
    end
end
% ⭐⭐ CONTROL AG-C9 -- THE INERTNESS CLAIM, ASSERTED RATHER THAN STATED. AU_CPI's equation text
% must still read diff(log(AU_PQ(-1))) and must NOT read AU_PI_AU. THIS is what makes AG-P3
% ("0 legs move") a prediction rather than a hope -- and on an inert stage that prediction is
% byte-identical to what a dropped cherrypick produces (§8.1).
ag_src = fileread('prices.mod');
ag_cpi = regexp(ag_src, '\[name=''AU_CPI''\].*?;', 'match', 'once');
assert(~isempty(ag_cpi), 'prices STAGE 3a (AG-C9): could not locate the AU_CPI equation');
% ⭑ LADDER ROW 2.2 / STAGE 3b (2026-09-03): AG-C9 INVERTS. From STAGE 3a to row 2.1 it asserted AU_CPI
% does NOT read AU_PI_AU (the inertness claim); from STAGE 3b it asserts AU_CPI DOES, and no longer reads
% the lagged HEADLINE. Either direction can be seen to fail (CONTROL 3b-C1).
assert(~isempty(strfind(ag_cpi, 'AU_PI_AU')) && isempty(strfind(ag_cpi, 'diff(log(AU_PQ(-1)))')), ...
    ['prices STAGE 3b (3b-C1 / AG-C9''): AU_CPI does not read AU_PI_AU, or still reads the lagged headline ' ...
     'diff(log(AU_PQ(-1))). The repoint did not take in prices.mod.']);

% ---- the histories. ⛔ residuals DECLARED but identically ZERO (the res_AU_PI_IB idiom).
dpqnm_pct = [NaN; 100*diff(log(dbase.AU_PQ_NM.data))];      % PERCENT, production's class
% ⭐ R381 (register §1.-1079): the HFCE deflator's energy and food legs, quasi-differenced at au_pc_rho (the .mod's AU_PI_C), zero where the CPI
% component is not on data; every copy of the law below adds pcleg(t), and the CPI core subtracts it.
pcen = pien - Bq; pcfd = pifd - Bq; pcen(~isfinite(pcen)) = 0; pcfd(~isfinite(pcfd)) = 0; pcleg = zeros(size(Bq));
for t = 2:numel(Bq), pcleg(t) = pval('au_pc_en')*(pcen(t) - pval('au_pc_rho')*pcen(t-1)) + pval('au_pc_food')*(pcfd(t) - pval('au_pc_rho')*pcfd(t-1)); end
fprintf('prices R381: HFCE deflator legs au_pc_en %.4f, au_pc_food %.4f; leg sd %.4f %%/q\n', pval('au_pc_en'), pval('au_pc_food'), std(pcleg));
pic = nan(size(Bq));
finag = isfinite(dpqnm_pct) & isfinite(dbase.AU_PI_G.data) & isfinite(dbase.AU_PI_M.data) ...
      & isfinite(dbase.AU_TAU_GST_GAP.data);
i0ag = find(finag, 1);
assert(~isempty(i0ag), 'prices STAGE 3a: AU_PI_C is nowhere evaluable');
pic(1:i0ag) = Bq(i0ag);                 % a PERCENT rate with SS = pibar_au; seeding at 0 would
                                        % inject a spurious -0.63 %/q the AR would carry for years
pig = dbase.AU_PI_G.data; pim = dbase.AU_PI_M.data; gst = dbase.AU_TAU_GST_GAP.data;   % ROW FC3: gst is a FRACTION; every copy of AU_PI_C's law below reads au_pc_gst*100*gst, the .mod's visible bridge
nag = 0;
for t = i0ag+1:numel(Bq)
    if finag(t)
        pic(t) = pval('au_pc_rho')*pic(t-1) ...
               + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*dpqnm_pct(t) ...
                                           + pval('au_pc_w_nmk')*pig(t) ) ...
                                           + pval('au_pc_omega')*pim(t) ) ...
               + pval('au_pc_gst')*100*gst(t) + pcleg(t);   % ROW FC3: the *100 bridge
    else
        pic(t) = pic(t-1); nag = nag + 1;
    end
end
% ⛔ §8.4, AND STAGE 2's LESSON APPLIED FORWARD: NaN the whole non-evaluable region. AU_PI_C's
% law carries NO constant, so a flat region would satisfy it and Check H would stay silent --
% which is exactly why STAGE 1's AU_P_QM_L got away with the same mistake (§1.-273(4)). The mask
% is written correctly here BECAUSE that was luck, not a convention.
pic(~finag) = NaN;
% ⭐ ROW SP.H2c: DATA OVERLAY -- AU_PI_C = 100*dlog of the 5206 HFCE IPD (A2303940R); the residual on history = data minus the law on data lags, and
% res_AU_PI_C (below) adds it to the ROW N3.3 level-EC term. AU_P_C_L then accumulates the data. [superseded 2026-10-20, row SP.H2c] the law history.
if isempty(which('get_series')), addpath(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data')); end   % as build_dbase.m:240
[h2c_hd, h2c_hv] = get_series('A2303940R'); h2c_hk = year(h2c_hd)*4 + quarter(h2c_hd) - 1;
h2c_ipd = nan(size(Bq)); [h2c_tf, h2c_lo] = ismember(h2a_kr, h2c_hk); h2c_ipd(h2c_tf) = h2c_hv(h2c_lo(h2c_tf));
h2c_c = [NaN; 100*diff(log(h2c_ipd))]; h2c_res_c = zeros(size(pic));
for t = i0ag+1:numel(Bq)
    if finag(t)
        assert(isfinite(h2c_c(t)), 'prices ROW SP.H2c: the HFCE IPD is missing at %s, inside AU_PI_C''s range', char(dbase.dates(t)));
        h2c_res_c(t) = h2c_c(t) - (pval('au_pc_rho')*pic(t-1) ...
               + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*dpqnm_pct(t) + pval('au_pc_w_nmk')*pig(t) ) ...
                                           + pval('au_pc_omega')*pim(t) ) + pval('au_pc_gst')*100*gst(t) + pcleg(t));   % ROW FC3: the *100 bridge
        pic(t) = h2c_c(t);
    end
end
fprintf('prices ROW SP.H2c: consumption deflator on DATA -- residual (data part) mean %+.3f sd %.3f %%/q\n', mean(h2c_res_c(finag)), std(h2c_res_c(finag)));
picore = pic - pcleg;                                % R381: core = the deflator less its energy/food legs; :3314, pi_c + eps_pi with eps_pi = 0
piau   = port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...
       + port_ag.au_cpi_w_rent*(Tq + dbase.AU_PITAR_DEV.data + dbase.AU_PI_Q_DW.data) + ag_core_w*picore;   % ROW AU2.B4: the rent leg adds the target path (Tq = au_piss_au, AU_PITAR_DEV zero on history), as prices.mod's AU_PI_AU_RENT; [superseded 2026-11-15] Bq + AU_PI_Q_DW

dbase.AU_PI_C           = dseries(pic,    dbase.dates(1), 'AU_PI_C');
dbase.AU_PI_AU_CORE     = dseries(picore, dbase.dates(1), 'AU_PI_AU_CORE');
dbase.AU_PI_AU          = dseries(piau,   dbase.dates(1), 'AU_PI_AU');
dbase.res_AU_PI_C       = dseries(zeros(size(pic)), dbase.dates(1), 'res_AU_PI_C');
% ⭐ ROW SP.DN6 (R349, register §1.-1038; PREREG_SP_D.md): THE CORE AND RENT LEGS OF THE CPI AGGREGATE ON CPI COMPONENT DATA (AUSPAC_DN6_CPI=0 restores the record, control C0).
%   rent = 100*dlog ABS CPI Rents (30014; data/build_cpi_rents_q.py), core = CORE_IMPL = (100*dlog AU_PQ - w_food*FOOD - w_en*EN - w_rent*RENTS)/w_core -- the CPI excluding the model's three legs
%   at the model's weights, so the aggregation identity holds on data (res_AU_PQ_C == 0). res_AU_PI_AU_CORE = CORE_IMPL - AU_PI_C; res_AU_PI_AU_RENT = rents - (au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW) (ROW AU2.B4, 2026-11-15; [superseded] rents - (AU_PIBAR + AU_PI_Q_DW)).
%   [superseded 2026-10-27, row SP.DN6] core = AU_PI_C with res_AU_PI_AU_CORE == 0 and the rent leg = the dwellings VA deflator (above). CORE_IMPL is original (not SA) and fixed-weight; disclosed.
dn6_res_core = zeros(size(pic)); dn6_res_rent = zeros(size(pic)); dn6_m = false(size(pic));
dn6_tar = Tq + dbase.AU_PITAR_DEV.data;   % ROW AU2.B4 (2026-11-15): the target path on history (the rent equation's own anchor, au_piss_au + AU_PITAR_DEV; zero deviation on history), defined OUTSIDE the AUSPAC_DN6_CPI switch because the record path below reads it too
if ~strcmp(getenv('AUSPAC_DN6_CPI'), '0')
    dn6_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'abs_cpi_rents_q.csv'), 'TextType', 'string'), 'abs_cpi_rents_q.csv');
    dn6_k = str2double(extractBefore(dn6_T.date, 'Q'))*4 + str2double(extractAfter(dn6_T.date, 'Q')) - 1;
    dn6_r   = [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(dn6_T.rents, dn6_k, k), h2a_kr)))];
    dn6_cpi = [NaN; 100*diff(log(dbase.AU_PQ.data))];
    dn6_core = (dn6_cpi - port_ag.au_cpi_w_food*pifd - port_ag.au_cpi_w_en*pien - port_ag.au_cpi_w_rent*dn6_r)/ag_core_w;
    dn6_m = isfinite(dn6_core) & isfinite(dn6_r) & isfinite(pic) & isfinite(Bq) & isfinite(dbase.AU_PI_Q_DW.data);
    assert(nnz(dn6_m) > auspac_min_obs(100), 'prices ROW SP.DN6: the CPI core/rent overlay covers only %d quarters', nnz(dn6_m));
    dn6_res_core(dn6_m) = dn6_core(dn6_m) - (pic(dn6_m) - pcleg(dn6_m));   % R381: the core identity is AU_PI_C - legs + res
    dn6_res_rent(dn6_m) = dn6_r(dn6_m) - (dn6_tar(dn6_m) + dbase.AU_PI_Q_DW.data(dn6_m));   % ROW AU2.B4: the mask keeps isfinite(Bq), so no estimation or launch sample moves; [superseded 2026-11-15] Bq(dn6_m) + AU_PI_Q_DW
    picore = pic - pcleg + dn6_res_core;
    piau   = port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...
           + port_ag.au_cpi_w_rent*(dn6_tar + dbase.AU_PI_Q_DW.data + dn6_res_rent) + ag_core_w*picore;   % ROW AU2.B4: the target path; with the residual on, this is the rents data wherever dn6_m holds
    dbase.AU_PI_AU_CORE = dseries(picore, dbase.dates(1), 'AU_PI_AU_CORE'); dbase.AU_PI_AU = dseries(piau, dbase.dates(1), 'AU_PI_AU');
    dn6_i95 = find(dbase.dates == dates('1995Q1'), 1); dn6_s = dn6_res_core(dn6_i95:end); dn6_s = dn6_s(dn6_m(dn6_i95:end));
    fprintf('prices ROW SP.DN6: CPI core/rent legs on DATA over %d quarters -- res_AU_PI_AU_CORE 1995Q1+ mean %+.4f sd %.4f (B1: sd 0.441 +/- 0.01); res_AU_PI_AU_RENT mean %+.4f sd %.4f; rents launch %+.3f, core launch %+.3f %%/q\n', ...
        nnz(dn6_m), mean(dn6_s), std(dn6_s), mean(dn6_res_rent(dn6_m)), std(dn6_res_rent(dn6_m)), dn6_r(find(dn6_m, 1, 'last')), picore(find(dn6_m, 1, 'last')));
end
dbase.res_AU_PI_AU_CORE = dseries(dn6_res_core, dbase.dates(1), 'res_AU_PI_AU_CORE');   % ROW SP.DN6: the data gap ([superseded 2026-10-27] zeros)
dbase.AU_PI_AU_RENT     = dseries(dn6_tar + dbase.AU_PI_Q_DW.data + dn6_res_rent, dbase.dates(1), 'AU_PI_AU_RENT');   % ROW AU2.B4: the target path, as prices.mod's AU_PI_AU_RENT
dbase.res_AU_PI_AU_RENT = dseries(dn6_res_rent, dbase.dates(1), 'res_AU_PI_AU_RENT');
% ⭑⭑⭑ LADDER ROW 2.3a -- production's p_C_level (au_pac.mod:2297) on STAGE 3a's AU_PI_C, built HERE
% because pic exists only from this point. LAUNCH-ZERO at AU_PI_C's first finite quarter (no ECM
% reader in AUSPAC; its future reader is the difference AU_P_IH_L - AU_P_C_L). NaN where the law
% is not evaluable (§8.4). Residual-free; Check H reads it against the joint equation.
i0pc = find(isfinite(pic) & isfinite(Bq), 1);
pcl  = nan(size(Bq)); pcl(i0pc) = 0;
for t = i0pc+1:numel(Bq)
    if isfinite(pic(t)) && isfinite(Bq(t)) && isfinite(pcl(t-1))
        pcl(t) = pcl(t-1) + (pic(t) - Bq(t)) + port_pib.au_piss_au;
    else
        pcl(t) = NaN;
    end
end
chk_pc = nan(size(Bq));
for t = i0pc+1:numel(Bq)
    if isfinite(pcl(t)) && isfinite(pcl(t-1)), chk_pc(t) = pcl(t) - (pcl(t-1) + (pic(t) - Bq(t)) + port_pib.au_piss_au); end
end
assert(max(abs(chk_pc(isfinite(chk_pc)))) < 1e-12, 'prices ROW 2.3a (C2): AU_P_C_L breaks its own law (%.3e)', max(abs(chk_pc(isfinite(chk_pc)))));
assert(max(pcl(isfinite(pcl))) - min(pcl(isfinite(pcl))) > 1e-8, 'prices ROW 2.3a (C2): AU_P_C_L does not accumulate');
dbase.AU_P_C_L = dseries(pcl, dbase.dates(1), 'AU_P_C_L');
% ⭐ ROW N3.3 (register §1.-494): the CPI-LEVEL EC leg is in the MODEL but the AU_PI_C HISTORY above is AUSPAC's law WITHOUT it (so every
% series and every estimate downstream is byte-identical). History therefore carries the leg in res_AU_PI_C, exactly:
% res(t) = -au_b_ecm_pc*(gap(t-1) - lvl0). WITHOUT THIS the pilot gate's WALL 1 (replication) fails at 8.9e-02 -- measured on the first build.
pcgap_n33 = (1 - port_pc.au_pc_omega)*pqnml + port_pc.au_pc_omega*pml - pcl - (1 - port_pc.au_pc_omega)*psl;   % ROW PC0-prime (register 1.-564): the EC gap in ACTUAL levels (target minus its S weight, the level net); the stored star is unchanged
k_n33 = find(isfinite(pcgap_n33), 1, 'last');
assert(~isempty(k_n33), 'prices ROW N3.3: the CPI level gap is nowhere finite');
pclvl0_n33 = pcgap_n33(k_n33);
respc_n33 = zeros(size(pic));
for t = 2:numel(pic)
    if isfinite(pcgap_n33(t-1)), respc_n33(t) = -port_pc.au_b_ecm_pc*(pcgap_n33(t-1) - pclvl0_n33); end
end
dbase.res_AU_PI_C = dseries(respc_n33 + h2c_res_c, dbase.dates(1), 'res_AU_PI_C');   % ROW SP.H2c: the data gap + the N3.3 level-EC term
pcl_rng = max(pcl(isfinite(pcl))) - min(pcl(isfinite(pcl)));

% ======================================================================
% ⭐ LADDER ROW 2.6 (2026-09-03, §1.-300) -- FIVE REPORTING-ONLY EQUATIONS, PORTED UNWIRED.
% Prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_6_UNADJUDICATED_ADJUDICATION.md §3-§6.
% ⛔ STILL ABOVE EVERY dyn_ols CALL (trap 17 / rule 13). Placed HERE because pcl (AU_P_C_L) exists
% only from this point; pxl (AU_P_X_L), pihl (AU_P_IH_L), AU_E_L, AU_PI_M's composite history and
% AU_PI_AU are all built ABOVE. Every other input is a build_dbase series (cold-safe).
% [F3]-[F5]: NO NEW PARAMETER. [T]: four constants READ via pprod (R26-C7).
r26_fin = @(v) v(isfinite(v));
r26_d   = @(v) v(2:end) - v(1:end-1);
r26_x  = dbase.AU_X.data;  r26_c = dbase.AU_HH_COR.data;  r26_ih = dbase.AU_IH.data;
xnl  = log(r26_x)  + pxl  / 100;          % [F3] the percent->log /100 bridge, VISIBLE (trap 40)
cnl  = log(r26_c)  + pcl  / 100;          % [F4]
ihnl = log(r26_ih) + pihl / 100;          % [F5]
% ⭐ CONTROL R26-C1 -- the GROWTH decomposition, LEVEL-BASE INVARIANT (the T9B-C1 idiom, wall 1e-12):
% fails on a missing or folded /100, a dropped term or a wrong operand; a std() test would not.
r26_c1 = max([ max(abs(r26_fin(r26_d(xnl)  - r26_d(log(r26_x))  - r26_d(pxl)/100))), ...
               max(abs(r26_fin(r26_d(cnl)  - r26_d(log(r26_c))  - r26_d(pcl)/100))), ...
               max(abs(r26_fin(r26_d(ihnl) - r26_d(log(r26_ih)) - r26_d(pihl)/100))) ]);
assert(numel(r26_fin(xnl)) > 8 && numel(r26_fin(cnl)) > 8 && numel(r26_fin(ihnl)) > 8, ...
    'prices ROW 2.6 (R26-C1): a nominal row is nowhere evaluable');
assert(r26_c1 < 1e-12, ...
    'prices ROW 2.6 (R26-C1): a nominal row does not decompose into its own terms (max %.3e)', r26_c1);
% ⭐ CONTROL R26-C3 -- the /100 bridge VISIBLE in prices.mod, asserted STRUCTURALLY on code lines
% (the T9B-C3 idiom; regex built by concatenation, never sprintf -- rule 56).
r26_src  = splitlines(fileread('prices.mod'));
r26_code = r26_src(~startsWith(strtrim(r26_src), '//'));
r26_txt  = strjoin(r26_code, ' ');
for r26k = {{'AU_XN_L', 'AU_X', 'AU_P_X_L'}, {'AU_CN_L', 'AU_HH_COR', 'AU_P_C_L'}, {'AU_IHN_L', 'AU_IH', 'AU_P_IH_L'}}
    nm = r26k{1}{1}; rl = r26k{1}{2}; df = r26k{1}{3};
    need = [nm '\s*=\s*log\(' rl '\)\s*\+\s*' df '/100\s*;'];
    assert(~isempty(regexp(r26_txt, need, 'once')), ...
        ['prices ROW 2.6 (R26-C3): %s is not written as `log(%s) + %s/100`. The percent->log ' ...
         'bridge must be VISIBLE -- folding it into a literal is trap 40''s class.'], nm, rl, df);
end
% ---- [T] the tradables pair. The four constants, READ and asserted (R26-C7).
port_r26 = struct('au_delta_trad_pm',   pprod('delta_trad_pm'), ...
                  'au_delta_trad_pcom', pprod('delta_trad_pcom'), ...
                  'au_delta_trad_s',    pprod('delta_trad_s'), ...
                  'au_cpi_trad_w',      pprod('w_cpi_trad'));
fn_r26 = fieldnames(port_r26);
for k = 1:numel(fn_r26), set_param_value(fn_r26{k}, port_r26.(fn_r26{k})); end
r26worst = 0; r26name = '';
for k = 1:numel(fn_r26)
    d = abs(pval(fn_r26{k}) - port_r26.(fn_r26{k}));
    if d > r26worst, r26worst = d; r26name = fn_r26{k}; end
end
assert(r26worst < 1e-12, 'prices ROW 2.6 (R26-C7): port failed, worst |diff| %.3e on %s', r26worst, r26name);
assert(pval('au_delta_trad_s') ~= 0 && pval('au_delta_trad_pcom') ~= 0, ...
    'prices ROW 2.6 (R26-C7): a tradables leg is ZERO in production -- write it OUT, do not carry it (trap 11)');
assert(pval('au_cpi_trad_w') > 0 && pval('au_cpi_trad_w') < 1, 'prices ROW 2.6 (R26-C7): w_cpi_trad outside (0,1)');
% ⭐ CONTROL R26-C5 -- Check D, both directions, over the live list.
all_r26 = pnames();
for k = 1:numel(fn_r26)
    for j = 1:numel(all_r26)
        if strcmp(all_r26{j}, fn_r26{k}), continue; end
        assert(isempty(strfind(all_r26{j}, fn_r26{k})) && isempty(strfind(fn_r26{k}, all_r26{j})), ...
            'prices ROW 2.6 (R26-C5): parameter name collision -- %s and %s (Check D)', fn_r26{k}, all_r26{j});
    end
end
% ---- the histories, generated BY THE LAW on prices-built and dbase inputs; NaN wherever any input
% is NaN (§8.4: never a carried or flat-filled value). Residual-free; Check H reads both against the
% joint equations.
r26_pim = dbase.AU_PI_M.data;   r26_eL = dbase.AU_E_L.data;   r26_dpc = dbase.AU_DPCOM.data;
r26_sg  = dbase.AU_S_GAP.data;  r26_piau = dbase.AU_PI_AU.data;
r26_eLlag = [NaN; r26_eL(1:end-1)];
% ⛔ 100*AU_DPCOM: AUSPAC's AU_DPCOM is FRACTION, production's dln_pcom PERCENT (the AU_PI_Q_M idiom).
% ⛔ NO multiplier on AU_S_GAP: it is ALREADY PERCENT, so production's x100 on its FRACTION s_gap vanishes.
pitrad = port_r26.au_delta_trad_pm*r26_pim + (1 - port_r26.au_delta_trad_pm)*Bq ...
       + port_r26.au_delta_trad_pcom*(100*r26_dpc + r26_eL - r26_eLlag) ...
       + port_r26.au_delta_trad_s*r26_sg;
pinon  = (r26_piau - port_r26.au_cpi_trad_w*pitrad)/(1 - port_r26.au_cpi_trad_w);
% ⭐ CONTROL R26-C2 -- an IDENTITY the pair must satisfy, not the law re-evaluated by the loop that
% wrote it (§6: a control that can only see the region it wrote is not a control): the weighted sum
% of the two proxies must return the headline EXACTLY, on every evaluable date.
r26_c2 = port_r26.au_cpi_trad_w*pitrad + (1 - port_r26.au_cpi_trad_w)*pinon - r26_piau;
assert(numel(r26_fin(r26_c2)) > 8, 'prices ROW 2.6 (R26-C2): the tradables pair is nowhere evaluable');
r26_c2 = max(abs(r26_fin(r26_c2)));
assert(r26_c2 < 1e-12, 'prices ROW 2.6 (R26-C2): w*trad + (1-w)*nontrad != AU_PI_AU (max %.3e)', r26_c2);
r26_tradstd = std(r26_fin(pitrad)); r26_nontradstd = std(r26_fin(pinon));
assert(r26_tradstd > 1e-4 && r26_nontradstd > 1e-4, ...
    'prices ROW 2.6 (R26-C2): a tradables proxy does not move (std %.3e / %.3e)', r26_tradstd, r26_nontradstd);
% ⭐ CONTROL R26-C4 -- the two bridges asserted STRUCTURALLY in prices.mod: 100*AU_DPCOM PRESENT in [T1],
% and NO multiplier or divisor on AU_S_GAP anywhere in the [T1] equation text (the vanishing bridge
% asserted as an ABSENCE, so that a later `100*AU_S_GAP` copied from production fires here).
r26_t1 = regexp(r26_txt, '\[name=''AU_PI_AU_TRAD''\].*?;', 'match', 'once');
assert(~isempty(r26_t1), 'prices ROW 2.6 (R26-C4): could not locate the AU_PI_AU_TRAD equation');
assert(~isempty(regexp(r26_t1, 'au_delta_trad_pcom\*\(100\*AU_DPCOM', 'once')), ...
    'prices ROW 2.6 (R26-C4): the 100*AU_DPCOM bridge is not VISIBLE in [T1] (trap 40)');
assert(isempty(regexp(r26_t1, '100\s*\*\s*AU_S_GAP|AU_S_GAP\s*\*\s*100|AU_S_GAP\s*/\s*100', 'once')), ...
    'prices ROW 2.6 (R26-C4): AU_S_GAP carries a multiplier in [T1] -- it is ALREADY PERCENT; production''s x100 must vanish here');
dbase.AU_XN_L          = dseries(xnl,    dbase.dates(1), 'AU_XN_L');
dbase.AU_CN_L          = dseries(cnl,    dbase.dates(1), 'AU_CN_L');
dbase.AU_IHN_L         = dseries(ihnl,   dbase.dates(1), 'AU_IHN_L');
dbase.AU_PI_AU_TRAD    = dseries(pitrad, dbase.dates(1), 'AU_PI_AU_TRAD');
dbase.AU_PI_AU_NONTRAD = dseries(pinon,  dbase.dates(1), 'AU_PI_AU_NONTRAD');
r26_nnan = sum(~isfinite(pitrad));
fprintf(['ROW 2.6 prices: AU_XN_L / AU_CN_L / AU_IHN_L + AU_PI_AU_TRAD / AU_PI_AU_NONTRAD built UNWIRED. ' ...
         'R26-C1 %.3e, R26-C2 %.3e (walls 1e-12); C3/C4 bridges present structurally; %d NaN quarter(s) on the pair\n'], ...
        r26_c1, r26_c2, r26_nnan);
% ======================================================================

% ⭐ CONTROL AG-C1 -- AU_PI_C satisfies its own law on the FULL series.
ag1 = nan(size(Bq));
for t = 2:numel(Bq)
    if finag(t) && isfinite(pic(t)) && isfinite(pic(t-1))
        ag1(t) = pic(t) - ( pval('au_pc_rho')*pic(t-1) ...
               + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*dpqnm_pct(t) ...
                                           + pval('au_pc_w_nmk')*pig(t) ) ...
                                           + pval('au_pc_omega')*pim(t) ) ...
               + pval('au_pc_gst')*100*gst(t) + pcleg(t) ) - h2c_res_c(t);   % ROW SP.H2c: + its residual (data part)
    end
end
ag1 = ag1(isfinite(ag1));
assert(isempty(ag1) || max(abs(ag1)) < 1e-10, ...
    'prices STAGE 3a (AG-C1): AU_PI_C does not satisfy its own law (max %.3e)', max(abs(ag1)));
% ⭐ CONTROL AG-C2/AG-C3 -- the identity and the weighted sum, FULL series.
ag2 = picore - (pic - pcleg) - dn6_res_core; ag2 = ag2(isfinite(ag2));   % R381: AU_PI_AU_CORE = AU_PI_C - legs + res   % ROW SP.DN6: AU_PI_AU_CORE = AU_PI_C + res_AU_PI_AU_CORE ([superseded 2026-10-27] picore - pic)
assert(isempty(ag2) || max(abs(ag2)) < 1e-12, 'prices STAGE 3a (AG-C2): AU_PI_AU_CORE ~= AU_PI_C');
ag3 = piau - (port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...
      + port_ag.au_cpi_w_rent*dbase.AU_PI_AU_RENT.data + ag_core_w*picore);   % ROW SP.DN6: the rent term is AU_PI_AU_RENT = au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW + res_AU_PI_AU_RENT (ROW AU2.B4; [superseded 2026-11-15] AU_PIBAR + AU_PI_Q_DW)
ag3r = dbase.AU_PI_AU_RENT.data - (Tq + dbase.AU_PITAR_DEV.data + dbase.AU_PI_Q_DW.data + dbase.res_AU_PI_AU_RENT.data); ag3r = ag3r(isfinite(ag3r));   % ROW AU2.B4: the equation's own right-hand side; [superseded 2026-11-15] Bq + AU_PI_Q_DW + res
assert(isempty(ag3r) || max(abs(ag3r)) < 1e-12, 'prices ROW SP.DN6 (AG-C3b): AU_PI_AU_RENT does not satisfy its own identity (max %.3e)', max(abs(ag3r)));
ag3 = ag3(isfinite(ag3));
assert(isempty(ag3) || max(abs(ag3)) < 1e-12, ...
    'prices STAGE 3a (AG-C3): AU_PI_AU does not equal its own weighted sum (max %.3e)', max(abs(ag3)));
% ⭐ CONTROL AG-C5 -- the residuals are identically ZERO, so "generated by the law" is asserted.
assert(max(abs(dbase.res_AU_PI_C.data - (respc_n33 + h2c_res_c))) == 0 && isequal(dbase.res_AU_PI_AU_CORE.data, dn6_res_core) && isequal(dbase.res_AU_PI_AU_RENT.data, dn6_res_rent) && (max(abs(dn6_res_core(~dn6_m))) == 0), ...   % ROW SP.DN6: [superseded 2026-10-27] res_AU_PI_AU_CORE identically zero; now exactly the data gap   % ROW SP.H2c: + the data gap   % ROW N3.3: res_AU_PI_C is EXACTLY minus the level-EC leg, nothing else
    'prices STAGE 3a (AG-C5): a declared residual is not what the law implies on history');
% ⭐ CONTROL AG-C8 -- all three MOVE.
for c8a = {{pic,'AU_PI_C'},{picore,'AU_PI_AU_CORE'},{piau,'AU_PI_AU'}}
    v8 = c8a{1}{1}; v8 = v8(isfinite(v8));
    assert(~isempty(v8) && (max(v8) - min(v8)) > 1e-8, ...
        'prices STAGE 3a (AG-C8): %s does not move (range %.3e)', c8a{1}{2}, max(v8) - min(v8));
end
% ======================================================================

% ⭐⭐ CONTROL T13-C1 — every row satisfies its OWN WRITTEN LAW on history. Rows 1-3 by direct
% re-evaluation of the recursion; row 4 by the GROWTH DECOMPOSITION, which is level-base
% invariant (AU_G is an actual level where production's ln_G is a deviation accumulator) and
% is NOT asserted == 0 because it runs through log() and a divide -- trap 57, pre-registered
% here rather than discovered on the block check as it was in tranche 2.
g13c1 = 0;
for t = g13_i0:numel(Bq)
    if g13_ok(t)
        g13c1 = max(g13c1, abs(pwn(t) - (pval('au_rho_wnmk')*pwn(t-1) + (1-pval('au_rho_wnmk'))*g13_piw(t)) - dn5_res(t)));   % ROW SP.DN5: + its residual (the law on data lags)
        g13c1 = max(g13c1, abs(pgg(t) - (pval('au_rho_pg')*pgg(t-1) ...
                 + pval('au_alpha_pg')*(pwn(t) - pval('au_prod_pub') - pval('au_pg_eff_on')*pg_dpl(t)) ...
                 + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*dpq(t)) - h2b_res_g(t)));   % ROW SP.H2b: + its residual
    end
    if t > g13_i0 && g13_ok(t)
        g13c1 = max(g13c1, abs(pqg(t) - (pqg(t-1) + (pgg(t) - Bq(t)) + pval('au_piss_au'))));
    end
end
g13dl = @(v) v(2:end) - v(1:end-1);
g13c1g = g13dl(gnl) - g13dl(log(dbase.AU_G.data)) - g13dl(pqg)/100;
g13c1  = max(g13c1, max(abs(g13c1g(isfinite(g13c1g)))));
assert(g13c1 < 1e-12, 'prices T13 (C1): a cascade row does not satisfy its own law (max %.3e)', g13c1);

% ⭐⭐ CONTROL T13-C2 — BOTH BRIDGES, STRUCTURALLY, on CODE LINES ONLY (rule 19). Built by
% CONCATENATION and never sprintf: trap 56 -- MATLAB eats regex backslashes in a format string
% and the control then fires on correct code, which is exactly what happened in tranche 2.
g13src  = splitlines(fileread('prices.mod'));
g13code = g13src(~startsWith(strtrim(g13src), '//'));
g13txt  = strjoin(g13code, ' ');
assert(~isempty(regexp(g13txt, '\(1 - au_rho_wnmk\)\*100\*diff\(log\(AU_W\)\)', 'once')), ...
    ['prices T13 (C2a): [G1] does not carry a VISIBLE x100 on diff(log(AU_W)). production''s ' ...
     'pi_w is PERCENT and AU_W is the wage LEVEL -- the bridge is mandatory (trap 40).']);
assert(~isempty(regexp(g13txt, 'AU_GN_L\s*=\s*log\(AU_G\)\s*\+\s*AU_P_QG_L/100\s*;', 'once')), ...
    ['prices T13 (C2b): [G4] is not written as `log(AU_G) + AU_P_QG_L/100`. The percent->log ' ...
     'bridge must be VISIBLE.']);

% ⭐ CONTROL T13-C4 — both residuals are EXACTLY zero on history, by construction.
% ROW SP.H2b: res_AU_PI_G now carries the data overlay (asserted to be exactly it); res_AU_PI_W_NMK stays identically zero.
% ROW SP.DN5 (R349): [superseded 2026-10-27] res_AU_PI_W_NMK identically zero -- it is now EXACTLY the data overlay residual (zero before the public WPI starts, and all zero with AUSPAC_DN5_WNMK=0).
assert(isequal(dbase.res_AU_PI_W_NMK.data, dn5_res) && isequal(dbase.res_AU_PI_G.data, h2b_res_g) && (max(abs(dn5_res(1:g13_i0))) == 0), ...
    'prices T13 (C4): res_AU_PI_W_NMK is not the SP.DN5 data overlay residual, or res_AU_PI_G is not the SP.H2b data overlay');

% ⭐ and the chain must move end to end -- a FLOOR, not evidence (T13-C1 is the correctness test)
g13std = [std(pwn(isfinite(pwn))), std(pgg(isfinite(pgg))), std(pqg(isfinite(pqg))), std(gnl(isfinite(gnl)))];
g13rng = max(pqg(isfinite(pqg))) - min(pqg(isfinite(pqg)));
assert(all(g13std > 1e-6) && g13rng > 1e-4, ...
    'prices T13: the cascade does not move end to end (std %s, range %.3e)', mat2str(g13std,4), g13rng);
fprintf(['T13 prices: the government-deflator cascade built UNWIRED. [superseded] NL7-F2 2026-09-27: 3 of 4 now read (AU_GN_L alone unread). C1 law %.3e (wall 1e-12); ' ...
         'C2 both bridges present structurally; C3 port %.1e; C4 residuals exactly 0; ' ...
         'std = %.4e %.4e %.4e %.4e, range(P_QG_L) %.4e\n'], ...
        g13c1, g13worst, g13std(1), g13std(2), g13std(3), g13std(4), g13rng);

% ---- ⭑ T15 [G5]: AU_PI_W_M, the MINING sibling of [G1]. Same AR(1)-toward-pi_w form, the same
% x100 wage bridge, plus production's OWN x100 on the capex spillover (fraction -> percent).
g15_ibm = log(dbase.AU_IB_M.data);
g15_cap = [NaN; 100*((g15_ibm(2:end) - g15_ibm(1:end-1)) - dbase.AU_DLN_KM.data(2:end))];
g15_ok  = isfinite(g13_piw) & isfinite(g15_cap);
g15_i0  = find(g15_ok, 1);
pwm = nan(size(Bq)); pwm(1:g15_i0-1) = 0;      % the early-seed convention (Check H's head class)
for t = g15_i0:numel(Bq)
    if g15_ok(t)
        pwm(t) = pval('au_rho_wm')*pwm(t-1) + (1 - pval('au_rho_wm'))*g13_piw(t) ...
               + pval('au_theta_wm')*g15_cap(t);
    else
        pwm(t) = pwm(t-1);
    end
end
dbase.AU_PI_W_M     = dseries(pwm, dbase.dates(1), 'AU_PI_W_M');
dbase.res_AU_PI_W_M = dseries(zeros(size(Bq)), dbase.dates(1), 'res_AU_PI_W_M');

% ⭐ CONTROL T15-C1 — the history satisfies its own written law at EVERY evaluable date.
g15c1 = 0;
for t = g15_i0:numel(Bq)
    if g15_ok(t)
        g15c1 = max(g15c1, abs(pwm(t) - (pval('au_rho_wm')*pwm(t-1) ...
                 + (1 - pval('au_rho_wm'))*g13_piw(t) + pval('au_theta_wm')*g15_cap(t))));
    end
end
assert(g15c1 < 1e-12, 'prices T15 (C1): AU_PI_W_M does not satisfy its own law (max %.3e)', g15c1);

% ⭐⭐ CONTROL T15-C2 — BOTH x100 bridges visible, structurally, on code lines. Concatenation,
% never sprintf (trap 56).
assert(~isempty(regexp(g13txt, '\(1 - au_rho_wm\)\*100\*diff\(log\(AU_W\)\)', 'once')), ...
    'prices T15 (C2a): [G5] does not carry a VISIBLE x100 on diff(log(AU_W)).');
assert(~isempty(regexp(g13txt, 'au_theta_wm\*\(100\*\(diff\(log\(AU_IB_M\)\) - AU_DLN_KM\)\)', 'once')), ...
    ['prices T15 (C2b): [G5]''s capex leg does not carry production''s OWN x100 on ' ...
     '(diff(log(AU_IB_M)) - AU_DLN_KM). Both are FRACTION log differences and pi_w_m is PERCENT.']);

% ⭐ CONTROL T15-C4 — the residual is exactly zero on history by construction.
assert(max(abs(dbase.res_AU_PI_W_M.data)) == 0, 'prices T15 (C4): res_AU_PI_W_M is not identically zero');

% ⭐⭐ CONTROL T15-C5 — theta_wm = 0.0013 is SMALL, and a leg too small to see is Check J's
% class wearing a coefficient. This MEASURES the capex leg's share of the row's own variation
% instead of assuming it is visible. ⚠ Run-rule 20: the ratio is printed before the threshold is
% trusted, and if it came back under the floor the FINDING would be that production's own
% mining-capex wage spillover is numerically inert -- worth more than the row (prereg K3).
g15_legstd = std(pval('au_theta_wm')*g15_cap(isfinite(g15_cap)));
g15_std    = std(pwm(isfinite(pwm)));
g15_share  = g15_legstd / g15_std;
assert(g15_std > 1e-6, 'prices T15: AU_PI_W_M does not move (std %.3e)', g15_std);
assert(g15_share > 1e-3, ['prices T15 (C5) FIRED: the mining-capex leg contributes %.3e of ' ...
    'AU_PI_W_M''s variation -- production''s own spillover is numerically INERT. Record the ' ...
    'measurement, keep the leg (it is production''s shape), adjudicate the row EXPECTED-inert.'], g15_share);
fprintf(['T15 prices: AU_PI_W_M built UNWIRED (production reads it nowhere either). C1 law ' ...
         '%.3e; C2 both x100 bridges present; C4 residual exactly 0; std %.4e, capex-leg ' ...
         'share of variation %.4e (floor 1e-3)\n'], g15c1, g15_std, g15_share);
% ======================================================================

% ---- the SHARED BELIEF CORE: assert a sample of its generated coefficients against the compiled
% production model, because a generated file that stops being regenerated is exactly the staleness
% hazard AUSPAC's guards exist for.
bcsrc = belief_core_source(pprod);   % ROW BV2 (programme OB, register 1.-1238): the value make_belief_core.py EMITTED (belief_core_est.json's estimate where adopted, else the reference's)
bc_ok = abs(pval('bc_a1_i') - bcsrc('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - bcsrc('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - bcsrc('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - bcsrc('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - bcsrc('okun_coeff')*(bcsrc('w_okun_m')+bcsrc('w_okun_nm')+bcsrc('w_okun_nmk'))*100) < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model');
dbase = belief_core_dbase(dbase, pprod);

% ⭐⭐⭐ LEDGER ROW 11.14 (2026-09-13): the target's trend half is production's de-drifted price path,
% AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 (prices.mod AU_PRICE_TARGET). NO parameter remains to estimate,
% so dyn_ols is not called: the history IS the identity, residual-free. [superseded] the markup regression
% dyn_ols(dbase, {'AU_PRICE_TARGET','AU_PQ_O'}, {'AU_PRICE_TARGET'}, {}, {{'au_price_tar_const'}}, rangeOLS).
% ⭐ ROW WP3 (rulings R423/R424, register §1.-1153/-1154): the target is the PURE MARKUP OVER TREND ULC (prices.mod AU_PRICE_TARGET), built by the same law; c0 = the mean of
% log P - (log W(-1) - prod(-1)) over rangeOLS. [superseded 2026-11-07, ROW WP3] r1114_o = log(AU_PQ_NM) - AU_PQ_NM_CYC/100.
wp3_z  = log(dbase.AU_W.data) - dbase.AU_PROD_LAB.data;
wp3_zl = wp3_z;   % the CURRENT wage and trend productivity (the timing fix; the name kept for the lines below)
r1114_lp  = log(dbase.AU_PQ_NM.data);
wp3_mk = dseries(r1114_lp - wp3_zl, dbase.dates(1), 'WP3_MK'); wp3_mkr = wp3_mk(rangeOLS).data; wp3_c0 = mean(wp3_mkr, 'omitnan');
assert(all(isfinite(wp3_mkr)), 'prices ROW WP3: the markup is not finite over rangeOLS (%d NaN)', sum(~isfinite(wp3_mkr)));
set_param_value('au_pq_c0', wp3_c0);
r1114_o   = wp3_c0 + wp3_zl;
fprintf('prices ROW WP3: AU_PQ_O = the pure markup over trend ULC: c0 %+.6f, the markup gap sd %.4f over rangeOLS, launch %+.4f\n', wp3_c0, std(wp3_mkr - wp3_c0), r1114_o(find(isfinite(r1114_o), 1, 'last')) - r1114_lp(find(isfinite(r1114_o), 1, 'last')));
dbase.AU_PQ_O = dseries(r1114_o, dbase.dates(1), 'AU_PQ_O');
r1114_res = NaN(size(r1114_o)); r1114_res(isfinite(r1114_o)) = 0;
dbase.res_AU_PQ_O = dseries(r1114_res, dbase.dates(1), 'res_AU_PQ_O');
% C-1114a (a control that CAN fail): the history is finite over the OLS range the block uses.
r1114_rng = dbase.AU_PQ_O(rangeOLS).data;
assert(all(isfinite(r1114_rng)), 'prices ROW 11.14 (C-1114a): AU_PQ_O is not finite over rangeOLS (%d NaN)', sum(~isfinite(r1114_rng)));
% C-1114b: THE PREMISE THAT LICENSES IMPOSING THE PERCEIVED LAW -- diff(AU_PQ_O) == au_piss_au/100 on the whole
% finite history, to rounding. If AU_PQ_NM_CYC's history were not built by its own law this fails loudly.
% ROW WP3 (rulings R423/R424, register §1.-1153/-1154): C-1114b retired with the identity it asserted. The law's own control: the history equals c0 + the lagged trend ULC to rounding.
wp3_chk = r1114_o - (wp3_c0 + wp3_zl); assert(max(abs(wp3_chk(isfinite(wp3_chk)))) < 1e-12, 'prices ROW WP3: AU_PQ_O history breaks its own law');

% Companion by dyn_ols EQUATION BY EQUATION rather than SUR, and the reason is
% structural rather than a tooling workaround. The O-target's growth is unit labour
% cost growth = dlog(COE) - dlog(Y); the wage gap is dlog(COE/N) demeaned. Both are
% driven by the SAME nominal compensation series, so the cross-equation residual
% covariance is near-singular by construction — the mining block's exact-collinearity
% failure (sur.m:161) in its near form. Equation-by-equation OLS stays consistent and
% SUR's efficiency gain is defined only when the residuals genuinely differ.
% ⭐ LEDGER ROW 11.14: the perceived law is IMPOSED, not fitted -- C-1114b above proves diff(AU_PQ_O) is the
% constant au_piss_au/100, so an AR(1) regression of a constant on a constant is singular, and the law's true
% coefficients are drift = au_piss_au/100, AR = 0, exactly. [superseded]
% dyn_ols(dbase, {}, {'AU_PQ_O'}, {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);
% ROW WP3 (rulings R423/R424, register §1.-1153/-1154): the perceived law ESTIMATED again (the pre-11.14 call); the target's own residual history (zero) is restored after it,
% because dyn_ols writes the perceived law's residual under the same name. [superseded] drift = au_piss_au/100, AR = 0, IMPOSED.
wp3_res0 = dbase.res_AU_PQ_O;
dbase = dyn_ols(dbase, {}, {'AU_PQ_O'}, {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);
dbase.res_AU_PQ_O = wp3_res0;
fprintf('prices ROW WP3: the target-growth perceived law ESTIMATED: drift %+.6f, AR %+.4f\n', pval('au_pq_o_drift'), pval('au_pq_o_ar_L1'));
% ⛔ THE FIVE DIAGONAL AR(1) OLS CALLS ARE GONE WITH THE LAWS THEY FITTED. AU_I_GAP, AU_Y_GAP,
% AU_PI_GAP and AU_U_GAP now carry production's OWN belief laws from the shared core, and
% AU_PIW_GAP carries production's var_pi_w_gap. Estimating a ported law would be the §1.-136
% violation this programme exists to avoid.

% The ported target weights, set on the LIVE M_ before the mint. Each overwrites the .mod's
% placeholder, and each placeholder is ASSERTED against at 1e-3 RELATIVE first — a typo guard,
% deliberately not an equality test (an equality test would re-freeze exactly the 5.9e-04 drift
% this change exists to remove). The before/after delta is reported per weight.
% ⛔ THE port_w PLACEHOLDER-ASSERT LOOP IS GONE WITH THE FIVE LOOSE TARGET WEIGHTS. Its job --
% catching a typed .mod literal drifting from the compiled model -- is now done per-parameter by
% the set_param_value + assert pairs above, and for the three COMPANION-ONLY var_pi_w_gap
% coefficients by the aux-file re-read guard, which is the stronger form because it is the only
% one of these numbers that must be typed at all.
% The two NEW host legs, same placeholder-assert-then-apply convention. They are NOT in
% pac_params, so nls holds them fixed here while it fits the three native comparators.
% ⭑ CONTROL PQ1-E — the five pi_c coefficients are READ, not typed. Same placeholder-assert-then-
% apply convention as port_new immediately below, and run in the same place for the same reason:
% the compiled M_ exists only from here. They are NOT in pac_params, so nls holds them fixed.
for fn = fieldnames(port_pc)'
    rel_pc = abs(pval(fn{1}) - port_pc.(fn{1})) / max(abs(port_pc.(fn{1})), eps);
    assert(rel_pc < 1e-3, ['prices PQ1-E FIRED: the .mod placeholder %s = %.12g is %.3e ' ...
        'relative from the compiled production value (%.12g) — that is a typo, not rounding'], ...
        fn{1}, pval(fn{1}), rel_pc, port_pc.(fn{1}));
    set_param_value(fn{1}, port_pc.(fn{1}));
end
% ⭐ ROW N3.3 (register §1.-494): au_pc_lvl0 -- the LAUNCH value of the CPI level gap, from THIS block's own series (pqnml, pml, pcl are all
% built above). The accumulators are zero at their FIRST finite quarter and the history carries no level EC, so the gap has drifted; the leg
% must be zero AT LAUNCH (the 'rebase' doctrine: a level normalisation is taken at launch, never at the start of the sample).
set_param_value('au_pc_lvl0', pclvl0_n33);   % computed where pcl is built, above
fprintf('prices ROW N3.3: au_pc_lvl0 = %+.10f (the CPI level gap at its last finite quarter, index %d of %d)\n', pcgap_n33(k_n33), k_n33, numel(pcgap_n33));

port_new_typed = struct();
for fn = fieldnames(port_new)'
    port_new_typed.(fn{1}) = pval(fn{1});
    rel = abs(port_new_typed.(fn{1}) - port_new.(fn{1})) / max(abs(port_new.(fn{1})), eps);
    assert(rel < 1e-3, ['prices: the .mod placeholder %s = %.12g is %.3e relative from the ' ...
           'value derived from model_object.json (%.12g) — that is a typo, not rounding'], ...
           fn{1}, port_new_typed.(fn{1}), rel, port_new.(fn{1}));
    set_param_value(fn{1}, port_new.(fn{1}));
end

% ⭐ PROGRAMME XD (row XD1, register §1.-1166), pilot fix 1: the XD HISTORIES go on dbase BEFORE any pac.estimate -- the joint block's
% dynamic_set_auxiliary_series reads the (-2) lags of the A$ drivers (XDL1 aborted here). The four A$ drivers (prices.mod's identities, the same
% series as the XD section), each type's inflation and level from data/export_prices_by_type_q.csv, and its target on the .mod PLACEHOLDER weights;
% the XD section after ROW DF re-derives every one with the estimated weights and writes the residuals.
xe_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
xe_k = str2double(extractBefore(xe_T.date, 'Q'))*4 + str2double(extractAfter(xe_T.date, 'Q')) - 1;
xe_lv = @(col) arrayfun(@(k) h2a_pick(xe_T.(col), xe_k, k), h2a_kr);
xe_g = @(nm) dbase.(nm).data;
xe_q = xe_g('AU_P_QNM_L');
% ⭐ ROW XP (register §1.-1169; reviews A8 / N1): the conversion price is the market VA price level plus the launch constant au_xd_lvl (the M9b idiom),
% not the CPI level, whose permanent shift against the VA price after an anchor shock (cpi_rel_va, §1.-558) these drivers made a real export-price gain.
xp_w = 100*log(xe_g('AU_PQ')) - xe_q; xp_iL = find(isfinite(xp_w), 1, 'last'); xp_lvl = xp_w(xp_iL);
set_param_value('au_xd_lvl', xp_lvl);
fprintf('prices ROW XP: au_xd_lvl = %+.4f (100 log CPI - AU_P_QNM_L at %s); the wedge 40 / 80 quarters earlier %+.4f / %+.4f\n', xp_lvl, char(dbase.dates(xp_iL)), xp_w(xp_iL-40), xp_w(xp_iL-80));
xe_rw = xe_q + xp_lvl + xe_g('AU_S_GAP') + xe_g('AU_S_BAR') + 100*xe_g('AU_XUSD_W');   % [superseded, ROW XP] 100*log(AU_PQ) + ...
xe_drv = struct('BULK', 100*(xe_g('AU_PCOM_L') + xe_g('AU_PBULK_W')) + xe_rw, 'COM', 100*xe_g('AU_PCOM_L') + xe_rw, ...
                'FARM', xe_g('AU_P_FARM_USD_L') + xe_rw, 'PCM', xe_q + xe_g('AU_PCM_AUD_L') - xe_g('AU_PQ_NM_CYC'));
for xe_c = fieldnames(xe_drv)', dbase.(['AU_P_' xe_c{1} '_XD_L']) = dseries(xe_drv.(xe_c{1}), dbase.dates(1), ['AU_P_' xe_c{1} '_XD_L']); end
xe_spec = {'XRES', 'p_xres', {'BULK'}, {'au_pxr_wb'}; 'XAG', 'p_xag', {'FARM', 'PCM'}, {'au_pxa_wf', 'au_pxa_wc'}; ...
           'XNR', 'p_xnr', {'PCM', 'COM', 'FARM'}, {'au_pxn_wc', 'au_pxn_wm', 'au_pxn_wf'}};
for xe_s = 1:size(xe_spec, 1)
    xe_a = 100*log(xe_lv(xe_spec{xe_s, 2})); xe_nm = xe_spec{xe_s, 1};
    xe_star = xe_q; for j = 1:numel(xe_spec{xe_s, 3}), xe_star = xe_star + pval(xe_spec{xe_s, 4}{j})*(xe_drv.(xe_spec{xe_s, 3}{j}) - xe_q); end
    dbase.(['AU_PI_' xe_nm]) = dseries([NaN; diff(xe_a)], dbase.dates(1), ['AU_PI_' xe_nm]);
    dbase.(['AU_P_' xe_nm '_L']) = dseries(xe_a - dbase.AU_P_STAR_L.data, dbase.dates(1), ['AU_P_' xe_nm '_L']);
    dbase.(['AU_P_' xe_nm '_STAR_L']) = dseries(xe_star, dbase.dates(1), ['AU_P_' xe_nm '_STAR_L']);
    dbase.(['res_AU_PI_' xe_nm]) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), ['res_AU_PI_' xe_nm]);
end

% PAC host by NLS on the composite target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
dbase = equation.evaluate(dbase, {'AU_PQ_TARGET'});
dbase = equation.evaluate(dbase, {'AU_PQ_MGN_M', 'AU_PQ_MGN_C'});   % ROW MB (register §1.-1249): the margin legs' regressors, built from data before the NLS
dbase.res_AU_PQ_NM = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_PQ_NM');
pac.initialize('pac_pq');
pac.update.expectation('pac_pq');
pac.estimate.nls('AU_PRICE_PAC', eparams_p, dbase, rangePAC, 'annealing');

% ---- the NATIVE fit, captured BEFORE the port overwrites it --------------------------
% Re-derived from data every cycle, never remembered (rule P55 §5 F-2). ⚠ It is now
% conditional on the two new ported host legs and on the DEMEANED ULC regressor, which is
% the right conditioning for a comparator and is stated so it is not read as the §1.-73
% number.
nat_ec_pq  = pval('au_ecm_pac_pq');
nat_L1_pq  = pval('au_pq_pac_L1');
nat_ulc_sr = pval('au_pq_ulc_sr');
global oo_; nat_T_p = oo_.pac.pac_pq.student; nat_N_p = oo_.pac.pac_pq.parnames;   % ROW DB2.2: the native fit's t (vs zero), for the anchor tests in the report

% ---- ROW E1-pq (register 1.-600): R89. EC speed and ULC leg unidentified -> production's; the lag re-estimated CONDITIONAL on them.
global oo_
set_param_value('au_ecm_pac_pq', port_host.au_ecm_pac_pq); set_param_value('au_pq_ulc_sr', port_host.au_pq_ulc_sr);
eparams_pc = rmfield(eparams_p, {'au_ecm_pac_pq', 'au_pq_ulc_sr'});
pac.update.expectation('pac_pq');
pac.estimate.nls('AU_PRICE_PAC', eparams_pc, dbase, rangePAC, 'annealing');
cL1p = oo_.pac.pac_pq.estimator(strcmp(oo_.pac.pac_pq.parnames, 'au_pq_pac_L1')); tL1p = oo_.pac.pac_pq.student(strcmp(oo_.pac.pac_pq.parnames, 'au_pq_pac_L1'));
assert(isscalar(cL1p) && isfinite(tL1p), 'prices ROW E1-pq: the conditional NLS did not return the lag');
% ⭐ ROW RI.G (register §1.-796, PREREG_RI_G.md): the lag is decided on the ex-2020Q1-2021Q4 sample (row LB1's device: one free dummy per
% quarter, prices_xcovid_nls.m); the full-sample conditional NLS above is the printed comparator. On the cut sample to 2022Q2 the
% full-sample fit gave 2.23 (t 81.7), an explosive lag that made the pilot gate's WALL 3 counterfactual fail (G1).
xp = prices_xcovid_nls(dbase, rangePAC, eparams_pc);
L1p_tag = sprintf('b1_pQ, ported (ROW E1-pq/RI.G: ex-2020Q1-2021Q4 conditional NLS %+.4f, t %.2f < 1.96; full-sample fit %+.4f, t %.2f)', xp.cL1, xp.tL1, cL1p, tL1p);
% ⭐ ROW MB (register §1.-1249; option B of the reduced-EMMA scope §1.-1248): the two short-run margin legs, ESTIMATED on the same
% ex-2020Q1-2021Q4 conditional NLS as the lag. Each is kept at its estimate if |t| >= 1.96 and set to 0 otherwise (the lag's rule).
mb_b = struct(); mb_t = struct(); mb_tag = struct();
for mb_n = {'au_pq_mgn_m', 'au_pq_mgn_c'}
    k = strcmp(xp.names, mb_n{1}); assert(nnz(k) == 1, 'prices ROW MB: %s not in the ex-covid NLS', mb_n{1});
    mb_b.(mb_n{1}) = xp.b(k); mb_t.(mb_n{1}) = xp.t(k);
    if abs(xp.t(k)) >= 1.96, port_host.(mb_n{1}) = xp.b(k); mb_tag.(mb_n{1}) = sprintf('ESTIMATED (ROW MB: ex-2020Q1-2021Q4 conditional NLS, t %.2f)', xp.t(k));
    else, port_host.(mb_n{1}) = 0; mb_tag.(mb_n{1}) = sprintf('ZERO (ROW MB: ex-covid estimate %+.5f, t %.2f < 1.96)', xp.b(k), xp.t(k)); end
    fprintf('prices ROW MB: %s = %+.6f  %s\n', mb_n{1}, port_host.(mb_n{1}), mb_tag.(mb_n{1}));
end
if abs(xp.tL1) >= 1.96, port_host.au_pq_pac_L1 = xp.cL1; L1p_tag = sprintf('ESTIMATED (ROW E1-pq/RI.G, R89: NLS conditional on the fixed EC and ULC legs, ex-2020Q1-2021Q4, t %.2f; full-sample fit %+.4f, t %.2f)', xp.tL1, cL1p, tL1p); end

% ---- then the PORT overwrites, before cherrypick and before wages.m reads the report --
for fn = fieldnames(port_host)', set_param_value(fn{1}, port_host.(fn{1})); end

% ⚠⚠⚠ AND THE EXPECTATION IS RE-MINTED AT THE PORTED SPEEDS. This is NOT optional and it
% is not cosmetic. In Dynare's PAC the h-vector and the growth-neutrality correction are
% functions of the HOST's own error-correction and lag coefficients (that is precisely why
% the host is fitted by NLS and not by OLS): pac.estimate.nls re-mints h at every parameter
% draw, so the h's left on disk after it belong to the NATIVE fit. Overwriting the speeds
% without re-minting would ship an expectation term derived from coefficients the equation
% no longer has — an internally inconsistent block that every wall would pass, because
% nothing downstream re-derives h. MEASURED on the first P55 pass: the native re-fit alone
% moved the six h's and the GN correction by about +21 %, which is the size of the error
% this call removes. blocks/consumption.m has always done it in this order (port, then
% mint) — it simply never had an NLS stage to make the ordering visible.
pac.update.expectation('pac_pq');

% ⭐ ROW WP3 (rulings R423/R424, register §1.-1153/-1154): the FR-BDF inflation-anchor coefficient, DERIVED on the minted expectation so the host is exactly homogeneous in a
% permanent inflation-target change d: in the new steady state the target grows d faster, AU_PIBAR (live) sits 100*d higher, every gap is
% zero, so the target gap stays zero iff c = 1 - L1 - GN - (h1 + tw*h2)[target growth] - 100*(h1 + tw*h2)[AU_PIBAR]. The h names carry a
% block-specific AUX_DIFF number, so they are found by pattern. PITAR_DEV is identically zero on history: the term moves no estimate.
wp3_pn = cellstr(M_.param_names); wp3_h = @(rx) pval(wp3_pn{~cellfun(@isempty, regexp(wp3_pn, rx, 'once'))});
assert(nnz(~cellfun(@isempty, regexp(wp3_pn, '^h_pac_pq_component1_var_AUX_DIFF_\d+_lag_1$', 'once'))) == 1, 'prices ROW WP3: not exactly one component-1 target-growth h');
wp3_tw = pval('au_pq_hat_tw');
wp3_hg = wp3_h('^h_pac_pq_component1_var_AUX_DIFF_\d+_lag_1$') + wp3_tw*wp3_h('^h_pac_pq_component2_var_AUX_DIFF_\d+_lag_1$');
wp3_hp = wp3_h('^h_pac_pq_component1_var_AU_PIBAR_lag_1$') + wp3_tw*wp3_h('^h_pac_pq_component2_var_AU_PIBAR_lag_1$');
wp3_gn = pval('pac_pq_component1_pac_growth_neutrality_correction');
wp3_cpi = 1 - pval('au_pq_pac_L1') - wp3_gn - wp3_hg - 100*wp3_hp;
set_param_value('au_pq_pitar', wp3_cpi);
fprintf('prices ROW WP3: the FR-BDF anchor coefficient au_pq_pitar = %+.6f = 1 - L1 %.4f - GN %.6f - h(growth) %.6f - 100*h(PIBAR) %.6f\n', wp3_cpi, pval('au_pq_pac_L1'), wp3_gn, wp3_hg, 100*wp3_hp);

port_ok = abs(pval('au_ecm_pac_pq') - port_host.au_ecm_pac_pq) < 1e-12 ...   % ROW WP3 (rulings R423/R424, register §1.-1153/-1154)
       && abs(pval('au_pq_pac_L1')  - port_host.au_pq_pac_L1) < 1e-12 ...   % ROW E1-pq (register 1.-600)
       && abs(pval('au_pq_ulc_sr')  - port_host.au_pq_ulc_sr) < 1e-12 ...
       && abs(pval('au_pq_ygap_sr') - port_new.au_pq_ygap_sr) < 1e-15 ...
       && abs(pval('au_pq_uck_sr')  - port_new.au_pq_uck_sr)  < 1e-15 ...
       && abs(pval('au_pq_rer')     - port_new.au_pq_rer)       < 1e-15 ...
       && abs(pval('au_pq_mgn_m')   - port_host.au_pq_mgn_m)    < 1e-15 ...   % ROW MB (register §1.-1249)
       && abs(pval('au_pq_mgn_c')   - port_host.au_pq_mgn_c)    < 1e-15;   % ROW AU2.B1: the scaled loading; [superseded 2026-11-15] pprod('theta_rer')

try
    pac.print('pac_pq', 'AU_PRICE_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;   % expected on a composite target (print_expectations.m:442)
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

% ======================================================================
% ⭑⭑⭑ PROGRAMME DF (ruling R427, register §1.-1158; research/model_build/prices/deflators_frbdf_2026-11-08/): THE DEMAND AND VA DEFLATORS IN FR-BDF
% FORM (wp736 §4.7; the 2026 update §3.6). Every law above was built on the archived reference's PORTED coefficients and its history then overlaid
% with data; here each law is ESTIMATED on that data history (df_ols: OLS with a constant that stays OUT of the law, the pdw_ols convention; NW(4) t),
% the changed targets take the IO bridge's content weights (FR-BDF's IAD principle), and each residual is re-derived as data minus the law on data
% lags, so the joint's laws hold on history (Check H). It runs HERE, after every port loop and placeholder assert above (PQ1-E, g13p, N3.3), and
% before the report, which prints what it sets. (1a) non-energy imports: short run re-estimated on the ported target. (1b) energy imports: an
% IDENTITY on the A$ fuel price. (2) au_alpha_pg = the non-market VA wage share (ABS 5204). (3a) consumption: FR-BDF form, EC on the IO sector-content
% target. (3b) business investment: the IO target and the VA leg. (3c) dwelling investment: short run re-estimated, the EC CALIBRATED (unidentified),
% imports IMPOSED 0. (4) exports: EC on the IO content target, short run on mining VA and import inflation. (5) farm: not built (no driver).
df_g = @(n) dbase.(n).data;
df_io = @(nm) str2double(regexp(fileread(fullfile('..', '..', 'data', 'io_bridge_coefficients.csv')), ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
df_L = @(x) [NaN; x(1:end-1)];
df_z = @(x) fillmissing(x, 'constant', 0);   % a residual is zero where the law is not evaluable (the overlays' rule)
df_piss = pval('au_piss_au'); df_tdev = df_g('AU_PITAR_DEV'); df_T = df_piss + df_tdev;   % the target path (PITAR_DEV is zero on history)
df_dq = [NaN; 100*diff(log(df_g('AU_PQ_NM')))]; df_psl = df_g('AU_P_STAR_L'); df_qnm = df_g('AU_P_QNM_L');
df_pml = df_g('AU_P_M_L'); df_pim = df_g('AU_PI_M'); df_bq = df_g('AU_PIBAR'); df_one = ones(size(df_T));
df_ptr2 = nan(size(df_T)); df_ptr2(1) = 0;
for t = 2:numel(df_ptr2), df_ptr2(t) = df_ptr2(t-1) + df_piss + df_tdev(t); end
assert(max(abs(df_ptr2 - df_ptr)) < 1e-12, 'prices ROW DF: AU_PTREND_L written early does not match its construction');   % build_sector_layer.m:69's
df_i94 = find(dbase.dates == dates('1994Q1'), 1); assert(~isempty(df_i94), 'prices ROW DF: 1994Q1 is not in dbase');
df_t = (max(df_i94, 3):numel(df_T))';
df_rep = {sprintf('=== %s: the deflator laws re-estimated on the dd history (df_ols, NW(4) t; constants out of the laws) ===', 'ROW DF (ruling R427, register §1.-1158)')};
df_est = @(nm, st, j, how) sprintf('  %-24s = %+.16g   <- ESTIMATED (ROW DF, R427: %s; NW t %.2f; n %d, %s..%s)', nm, st.b(j), how, st.t(j), st.n, char(dbase.dates(st.first)), char(dbase.dates(st.last)));
df_set = @(nm, v) set_param_value(nm, v);
% ---- (1a) non-energy imports, on the ported target (no weight cointegrates, Tier 0; FR-BDF's pass-through 0.21 is not the Australian number)
df_y = df_g('AU_PI_M_NE'); df_pcm = df_g('AU_PCM_AUD_L'); df_gap = df_L(df_g('AU_P_M_NE_STAR_L') - df_psl - df_g('AU_P_M_NE_L'));
% ⭐ ROW PMT (BATCH TR2, ruling R466, register §1.-1202; ROW IBD's form): the FIT carries two deterministic trends in the target, a linear trend and a
% trend that stops at 2011Q3 (FIXED where ROW IBD's kink is, the exchange rate's peak: non-energy import prices fell 2.6 % a year against the target
% until then and have kept pace since). The speed is 0.12 to 0.18 for any kink from 2010 to 2017 and 0.16 with the kinked trend alone
% (close_out_2026-11-13/evidence/a3/tr2/tr_ols_t0.txt). Like the constant the trends stay OUT of the law: the projection holds the target's level
% where the launch leaves it (auspac_baseline ROW SP.LD2a). AUSPAC_PMT=notrend restores the fit before the row; its EC is kept in the report (pmt_st0).
pmt_st0 = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, [NaN; diff(df_pcm)], df_gap, df_one], {'rho', 'alpha', 'sr', 'ecm', 'const'}, df_t);
if strcmp(getenv('AUSPAC_PMT'), 'notrend')
    st = pmt_st0; pmt_how = 'EC on the ported target (AUSPAC_PMT=notrend: the fit before ROW PMT, no target trend)';
    pmt_line = sprintf('    (1a) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q', st.b(5), st.t(5), st.sd);
else
    pmt_tr = (1:numel(df_T))'; pmt_kq = find(dbase.dates == dates('2011Q3'), 1); assert(~isempty(pmt_kq), 'prices ROW PMT: 2011Q3 is not in dbase');
    st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, [NaN; diff(df_pcm)], df_gap, df_L(pmt_tr), df_L(min(pmt_tr, pmt_kq)), df_one], ...
                {'rho', 'alpha', 'sr', 'ecm', 'trend', 'kink', 'const'}, df_t);
    pmt_how = 'EC on the ported target with a linear and a kinked target trend in the fit (ROW PMT, R466)';
    pmt_line = sprintf(['    (1a) ROW PMT: out of the law -- constant %+.4f (t %.2f), linear trend %+.5f (t %.2f), trend to 2011Q3 %+.5f (t %.2f): the target moves %+.2f %% a year ' ...
        'before 2011Q3 and %+.2f after; residual sd %.3f %%/q; the fit with no trend: EC %+.4f (t %.2f), sd %.3f'], st.b(7), st.t(7), st.b(5), st.t(5), st.b(6), st.t(6), ...
        4*(st.b(5) + st.b(6))/st.b(4), 4*st.b(5)/st.b(4), st.sd, pmt_st0.b(4), pmt_st0.t(4), pmt_st0.sd);
end
assert(st.b(4) > 0, 'prices ROW DF (1a): the non-energy import EC is wrong-signed (%+.4f)', st.b(4));
assert(st.b(4) < 0.5, 'prices ROW PMT: the non-energy import EC %.4f is implausibly fast', st.b(4));
df_set('au_pmne_rho', st.b(1)); df_set('au_pmne_alpha', st.b(2)); df_set('au_pmne_sr', st.b(3)); df_set('au_pmne_ecm', st.b(4));
df_fit = pval('au_pmne_rho')*df_L(df_y) + pval('au_pmne_alpha')*df_dq + (1 - pval('au_pmne_rho') - pval('au_pmne_alpha'))*df_T + pval('au_pmne_sr')*[NaN; diff(df_pcm)] + pval('au_pmne_ecm')*df_gap;
dbase.res_AU_PI_M_NE = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_M_NE');
df_rep = [df_rep, {df_est('au_pmne_rho', st, 1, 'non-energy imports, own lag'), df_est('au_pmne_alpha', st, 2, 'market VA inflation'), ...
    df_est('au_pmne_sr', st, 3, 'the A$ foreign price change'), df_est('au_pmne_ecm', st, 4, pmt_how), ...
    pmt_line}];
% ---- (1b) energy imports: the identity on the A$ fuel price
df_y = df_g('AU_PI_M_E'); df_fuel = df_g('AU_P_FUEL_AUD_L');
st = df_ols(df_y - df_T, [[NaN; diff(df_fuel)], df_one], {'slope', 'const'}, df_t);
dbase.res_AU_PI_M_E = dseries(df_z(df_y - ([NaN; diff(df_fuel)] + df_T)), dbase.dates(1), 'res_AU_PI_M_E');
df_rep = [df_rep, {sprintf('    (1b) AU_PI_M_E = the A$ fuel price change + the target path, an IDENTITY: on history the slope is %.4f (t %.1f), residual sd %.3f %%/q', st.b(1), st.t(1), st.sd)}];
% ---- (2) the non-market VA deflator's wage elasticity = the non-market VA wage share (ABS 5204, O+P+Q, COE / current-price GVA)
df_ws = readtable(fullfile('..', '..', 'data', 'au_nonmarket_wage_share_fy.csv'));
df_wsk = df_ws.fy >= 1994 & df_ws.fy <= str2double(extractBefore(char(dbase.dates(end)), 'Q'));
assert(nnz(df_wsk) >= auspac_min_obs(100)/4, 'prices ROW DF (2): only %d financial years of the non-market wage share', nnz(df_wsk));
df_set('au_alpha_pg', mean(df_ws.share(df_wsk)));
df_y = df_g('AU_PI_G'); df_pwn = df_g('AU_PI_W_NMK');
pg_dl = [NaN; 100*diff(df_g('AU_PROD_LAB'))];   % ROW PG: trend productivity growth, percent a quarter
df_fit = pval('au_rho_pg')*df_L(df_y) + pval('au_alpha_pg')*(df_pwn - pval('au_prod_pub') - pval('au_pg_eff_on')*pg_dl) + (1 - pval('au_rho_pg') - pval('au_alpha_pg'))*df_dq;
pg_r1 = df_y(df_t) - df_fit(df_t); pg_r0 = pg_r1 - pval('au_alpha_pg')*pval('au_pg_eff_on')*pg_dl(df_t); pg_k = isfinite(pg_r1) & isfinite(pg_r0);
pg_ts = @(x) mean(x)/(std(x)/sqrt(numel(x)));   % a naive t of the mean (no serial-correlation correction)
dbase.res_AU_PI_G = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_G');
df_rep = [df_rep, {sprintf('  %-24s = %+.16g   <- CALIBRATED (ROW DF, R427: the non-market VA wage share, ABS 5204 O+P+Q, mean FY%d..FY%d, sd %.4f; FR-BDF''s 0.54 is France''s share of government SPENDING)', ...
    'au_alpha_pg', pval('au_alpha_pg'), min(df_ws.fy(df_wsk)), max(df_ws.fy(df_wsk)), std(df_ws.share(df_wsk)))}];
df_rep = [df_rep, {sprintf(['    (2) ROW PG (the principal, 2026-11-21, re-opening R110): the law reads the EFFICIENT wage (au_pg_eff_on %g; FR-BDF wp736 eq. 92), IMPOSED so that the non-market price grows with the others. ' ...
    'On history (%d quarters) the residual mean is %+.3f %%/q (naive t %.2f); with no productivity offset %+.3f (t %.2f); trend productivity growth %+.3f %%/q: the data carry a drift the law does not project, DISCLOSED'], ...
    pval('au_pg_eff_on'), nnz(pg_k), mean(pg_r1(pg_k)), pg_ts(pg_r1(pg_k)), mean(pg_r0(pg_k)), pg_ts(pg_r0(pg_k)), mean(pg_dl(df_t(pg_k))))}];
% ---- ⭐ ROW AMR (the AUS-M remainder, register §1.-1246; research/model_build/programmes/ausm_ideas_2026-12-01/row_amr/): AUS-M maps every primary input's
% content into the demand deflators through the Leontief bridge; ROW DF did so but folded MINING content (consumption, business and dwelling investment) and
% NON-MARKET content (the two investment targets) into the market weight. Each enters here as its RELATIVE price against the market VA price, so carving a
% weight w out of the market weight is exactly w*(P_j - P_QNM): mining at P_QM + PTREND (AU_VN_M's convention), non-market at P_QG + P_STAR (AU_VN_NMK's).
% The constants au_rp_qm0 / au_rp_qg0 are the relative prices in the FIRST history quarter of the investment families (i0n), so each leg is ZERO there
% and the families' launch-base controls (A-C2, 2.3a-C3, financial.m ROW 2.4b) hold unchanged; the baseline re-bases each law's gap at the forecast launch
% (auspac_baseline ROW SP.LD3a; the consumption law by au_pc_lvl0), so the constants do not reach the projection. NOT here: the investment IMPORT weights
% (au_pib_wq is the ported 0.678 financial.m reads; au_pih_wq 0.9626 vs the bridge's 0.806) and farm content (no farm VA price law). Tier D (2026-12-10,
% DEV_AMR_NULL/CONS/FULL): the null control moved 0 of 403 cells. AUSPAC_AMR=0 keeps every weight at zero (the pre-row targets).
amr_on = ~strcmp(getenv('AUSPAC_AMR'), '0');
amr_w = {'au_pc_wmn', 'mn_c'; 'au_pib_wmn', 'mn_ibx'; 'au_pib_wnk', 'n_ibx'; 'au_pih_wmn', 'mn_ih_io'; 'au_pih_wnk', 'n_ih_io'};
for k = 1:size(amr_w, 1)
    amr_v = df_io(amr_w{k, 2});
    assert(isfinite(amr_v) && amr_v > 0 && amr_v < 0.1, 'prices ROW AMR: IO bridge %s = %g is not a small positive content share', amr_w{k, 2}, amr_v);
    df_set(amr_w{k, 1}, amr_on*amr_v);
end
amr_qm = df_g('AU_P_QM_L');   % kept for CONTROL AMR-C3 below ROW CO5, which rebuilds the mining history
amr_rq = amr_qm + df_ptr - df_qnm; amr_rg = df_g('AU_P_QG_L') + df_psl - df_qnm;
amr_ib0 = df_g('AU_P_IB_STAR_L'); amr_ih0 = df_g('AU_P_IH_STAR_L');
amr_i0 = find(isfinite(amr_ib0), 1);
assert(~isempty(amr_i0) && amr_i0 == find(isfinite(amr_ih0), 1), 'prices ROW AMR: the business- and dwelling-investment targets start in different quarters');
assert(isfinite(amr_rq(amr_i0)) && isfinite(amr_rg(amr_i0)), 'prices ROW AMR: a relative price is not finite in the first history quarter %s', char(dbase.dates(amr_i0)));
df_set('au_rp_qm0', amr_rq(amr_i0)); df_set('au_rp_qg0', amr_rg(amr_i0));
amr_lq = amr_rq - pval('au_rp_qm0'); amr_lg = amr_rg - pval('au_rp_qg0');
% CONTROL AMR-C1: both legs are evaluable wherever either investment target is (no target loses a quarter)
assert(all(isfinite(amr_lq(isfinite(amr_ib0) | isfinite(amr_ih0)))) && all(isfinite(amr_lg(isfinite(amr_ib0) | isfinite(amr_ih0)))), ...
    'prices ROW AMR (C1): a relative-price leg is missing inside the investment targets'' history');
amr_ib = amr_ib0 + pval('au_pib_wmn')*amr_lq + pval('au_pib_wnk')*amr_lg;
amr_ih = amr_ih0 + pval('au_pih_wmn')*amr_lq + pval('au_pih_wnk')*amr_lg;
% CONTROL AMR-C2: the targets are unchanged in their first quarter (the launch-base controls hold) and each history satisfies the written identity
assert(abs(amr_ib(amr_i0) - amr_ib0(amr_i0)) < 1e-12 && abs(amr_ih(amr_i0) - amr_ih0(amr_i0)) < 1e-12, 'prices ROW AMR (C2): a target moved in its first quarter');
amr_c2 = [amr_ib - (pval('au_pib_wq')*df_qnm + (1 - pval('au_pib_wq'))*df_pml + pval('au_pib_wmn')*(amr_qm + df_ptr - df_qnm - pval('au_rp_qm0')) ...
                    + pval('au_pib_wnk')*(df_g('AU_P_QG_L') + df_psl - df_qnm - pval('au_rp_qg0'))); ...
          amr_ih - (pval('au_pih_wq')*df_qnm + (1 - pval('au_pih_wq'))*df_pml + pval('au_pih_wmn')*(amr_qm + df_ptr - df_qnm - pval('au_rp_qm0')) ...
                    + pval('au_pih_wnk')*(df_g('AU_P_QG_L') + df_psl - df_qnm - pval('au_rp_qg0')))];
assert(max(abs(amr_c2(isfinite(amr_c2)))) < 1e-9, 'prices ROW AMR (C2): a rebuilt investment target breaks its identity (%.3e)', max(abs(amr_c2(isfinite(amr_c2)))));
dbase.AU_P_IB_STAR_L = dseries(amr_ib, dbase.dates(1), 'AU_P_IB_STAR_L');
dbase.AU_P_IH_STAR_L = dseries(amr_ih, dbase.dates(1), 'AU_P_IH_STAR_L');
% ⚠ df_g (defined above) is an ANONYMOUS FUNCTION: it captured dbase when it was created, so it would still return the OLD targets here.
% AMRL1's pilot (2026-12-10) estimated (3b)/(3c) and built res_AU_PI_IB/IH on the old targets that way, and WALL 1 failed (2.9e-3). Rebind it.
df_g = @(n) dbase.(n).data;
assert(isequaln(df_g('AU_P_IB_STAR_L'), amr_ib) && isequaln(df_g('AU_P_IH_STAR_L'), amr_ih), 'prices ROW AMR (C2b): df_g does not return the rebuilt targets');
amr_k =isfinite(amr_lq) & isfinite(amr_lg); amr_tag = ''; if ~amr_on, amr_tag = ' OFF (AUSPAC_AMR=0)'; end
df_rep = [df_rep, cellfun(@(r) sprintf('  %-24s = %+.16g   <- DERIVED (ROW AMR: IO bridge %s)', r{1}, pval(r{1}), r{2}), num2cell(amr_w, 2)', 'UniformOutput', false), ...
    {sprintf('  %-24s = %+.16g   <- NORMALISATION (ROW AMR: the mining relative price in %s, the investment families'' first quarter)', 'au_rp_qm0', pval('au_rp_qm0'), char(dbase.dates(amr_i0))), ...
     sprintf('  %-24s = %+.16g   <- NORMALISATION (ROW AMR: the non-market relative price in %s)', 'au_rp_qg0', pval('au_rp_qg0'), char(dbase.dates(amr_i0))), ...
     sprintf(['    ROW AMR%s: the legs on history -- mining relative price %+.2f..%+.2f (launch %+.2f), non-market %+.2f..%+.2f (launch %+.2f) log points from the first quarter; ' ...
              'the targets move by at most %.3f (business) and %.3f (dwellings) log points'], amr_tag, min(amr_lq(amr_k)), max(amr_lq(amr_k)), ...
              amr_lq(find(amr_k, 1, 'last')), min(amr_lg(amr_k)), max(amr_lg(amr_k)), amr_lg(find(amr_k, 1, 'last')), ...
              max(abs(amr_ib(amr_k) - amr_ib0(amr_k))), max(abs(amr_ih(amr_k) - amr_ih0(amr_k))))}];
% ---- (3a) consumption: FR-BDF form, EC on the IO sector-content target
df_set('au_pc_wn', df_io('n_c')); df_set('au_pc_wdw', df_io('dw_c')); df_set('au_pc_wl', df_io('leak_c'));
df_wq = 1 - pval('au_pc_wn') - pval('au_pc_wdw') - pval('au_pc_wl');
df_cg0 = df_wq*df_qnm + pval('au_pc_wn')*(df_g('AU_P_QG_L') + df_psl) + pval('au_pc_wdw')*(df_g('AU_P_QDW_LEVEL') + df_ptr) ...
       + pval('au_pc_wl')*(df_pml + df_psl) - df_g('AU_P_C_L') - df_psl ...
       + pval('au_pc_wmn')*amr_lq;   % ROW AMR: the mining content (its constant cancels in au_pc_lvl0)
df_kc = find(isfinite(df_cg0), 1, 'last'); df_set('au_pc_lvl0', df_cg0(df_kc));   % ROW N3.3's doctrine: the gap is zero at launch
df_gap = df_L(df_cg0 - pval('au_pc_lvl0'));
df_en = df_g('AU_PI_AU_EN') - df_bq; df_fd = df_g('AU_PI_AU_FOOD') - df_bq; df_gst = df_g('AU_TAU_GST_GAP');   % ROW FC3: a FRACTION; the law reads au_pc_gst*100*df_gst, and so does the imposed offset below and the fitted value
df_y = df_g('AU_PI_C');
% ⭐ ROW GST (programme A3, audit 3 finding 12): the tax gap is in the LEVEL the error correction closes on at the long-run pass-through
% au_gstpt_lr (IMPOSED 1) and its CHANGE enters at the impact pass-through au_gstpt_sr, quasi-differenced on the law's own lag. The impact is
% estimated on the RAW rate (gst_rate carries the 2000Q3 step; the within-regime gap the model reads cannot identify it), form C of
% tools/a3/pr_gst_t0.m; the own lag in its quasi-difference is this regression's, so the two are solved together (a fixed point in one number).
% [superseded 2026-11-17, row GST] the gap's LEVEL at the ported au_pc_gst as an offset.
gs_G = 100*df_gst; gs_dG = [NaN; diff(gs_G)]; gs_lr = 1; df_set('au_gstpt_lr', gs_lr);   % 100*: the gap is a FRACTION, the law percent
gs_R = 100*m2_c('gst_rate'); gs_dR = [NaN; diff(gs_R)]; gs_sr = 0; gs_nm = {'rho', 'alpha', 'sm', 'en', 'food', 'ecm', 'const'};
for gs_it = 1:50
    st = df_ols(df_y - df_T - gs_sr*gs_dG, [df_L(df_y) - df_T - gs_sr*df_L(gs_dG), df_dq - df_T, df_pim - df_T, df_en, df_fd, df_gap + gs_lr*df_L(gs_G), df_one], gs_nm, df_t);
    gs_c = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_en, df_fd, df_gap, df_L(gs_R), gs_dR - st.b(1)*df_L(gs_dR), df_one], ...
        {'rho', 'alpha', 'sm', 'en', 'food', 'ecm', 'level', 'impact', 'const'}, df_t);
    if gs_c.t(8) >= 1.96, gs_new = gs_c.b(8); else, gs_new = gs_lr; end   % the rule: estimated if significant, else the identity
    if abs(gs_new - gs_sr) < 1e-12, break; end
    gs_sr = gs_new;
end
assert(gs_it < 50, 'prices ROW GST: the impact pass-through did not settle');
assert(gs_sr > 0 && gs_sr <= 1.5, 'prices ROW GST: the impact pass-through %+.4f is outside (0, 1.5]', gs_sr);
df_set('au_gstpt_sr', gs_sr);
fprintf('prices ROW GST: impact pass-through %.4f (raw-rate form: %.4f, NW t %.2f; level %.5f over ecm %.4f = long run %.3f, imposed %.0f) in %d passes\n', ...
    gs_sr, gs_c.b(8), gs_c.t(8), gs_c.b(7), gs_c.b(6), gs_c.b(7)/gs_c.b(6), gs_lr, gs_it);
assert(st.b(6) > 0, 'prices ROW DF (3a): the consumption EC is wrong-signed (%+.4f)', st.b(6));
df_set('au_pc_rho', st.b(1)); df_set('au_pc_alpha', st.b(2)); df_set('au_pc_sm', st.b(3)); df_set('au_pc_en', st.b(4)); df_set('au_pc_food', st.b(5)); df_set('au_b_ecm_pc', st.b(6));
df_legs = pval('au_pc_en')*df_en + pval('au_pc_food')*df_fd;
df_fit = pval('au_pc_rho')*df_L(df_y) + pval('au_pc_alpha')*df_dq + pval('au_pc_sm')*df_pim + (1 - pval('au_pc_rho') - pval('au_pc_alpha') - pval('au_pc_sm'))*df_T ...
       + pval('au_gstpt_sr')*(gs_dG - pval('au_pc_rho')*df_L(gs_dG)) + pval('au_b_ecm_pc')*(df_gap + pval('au_gstpt_lr')*df_L(gs_G)) + df_legs;   % ROW GST
dbase.res_AU_PI_C = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_C');
dbase.res_AU_PI_AU_CORE = dseries(df_z(df_g('AU_PI_AU_CORE') - (df_y - df_legs)), dbase.dates(1), 'res_AU_PI_AU_CORE');   % the core identity, legs no longer quasi-differenced
if gs_c.t(8) >= 1.96, gs_tag = sprintf('ESTIMATED (ROW GST, programme A3: on the raw GST rate with the 2000Q3 step, NW t %.2f; n %d)', gs_c.t(8), gs_c.n);
else, gs_tag = sprintf('CALIBRATED (ROW GST: the raw-rate estimate %+.3f is not significant, NW t %.2f; the identity, = the long run)', gs_c.b(8), gs_c.t(8)); end
df_rep = [df_rep, {sprintf('  %-24s = %+.16g   <- %s', 'au_gstpt_sr', pval('au_gstpt_sr'), gs_tag), ...
    sprintf('  %-24s = %+.16g   <- IMPOSED (ROW GST: the budget books the whole gap on nominal consumption; raw-rate point %.3f)', 'au_gstpt_lr', pval('au_gstpt_lr'), gs_c.b(7)/gs_c.b(6))}];
df_rep = [df_rep, {df_est('au_pc_rho', st, 1, 'consumption deflator, own lag'), df_est('au_pc_alpha', st, 2, 'market VA inflation'), df_est('au_pc_sm', st, 3, 'import inflation'), ...
    df_est('au_pc_en', st, 4, 'CPI energy leg'), df_est('au_pc_food', st, 5, 'CPI food leg'), df_est('au_b_ecm_pc', st, 6, 'EC on the IO sector-content target'), ...
    sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge n_c)', 'au_pc_wn', pval('au_pc_wn')), sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge dw_c)', 'au_pc_wdw', pval('au_pc_wdw')), ...
    sprintf('  %-24s = %+.16g   <- DERIVED (ROW DF: IO bridge leak_c)', 'au_pc_wl', pval('au_pc_wl')), ...
    sprintf('    (3a) constant %+.4f (t %.2f), out of the law; residual sd %.3f %%/q; au_pc_lvl0 %+.6f (the new target''s launch gap)', st.b(7), st.t(7), st.sd, pval('au_pc_lvl0'))}];
% ---- (3b) business investment: the IO target, the VA leg
% the target weight stays the PORTED 0.678 (the IO bridge's 1 - leak_ib is 0.705): financial.m's user-cost block reads the ported omega_pib for its
% ECM-zero-at-launch offset (ROW 2.4b), so a re-weight would re-base that block too (DFL3 aborted there); Tier 0's EC was the same under both weights.
df_gap = df_L(df_g('AU_P_IB_STAR_L') - pval('au_pib_wq')*df_psl - df_g('AU_P_IB_L')); df_y = df_g('AU_PI_IB');
% ⭐ ROW IBD (ruling R465, register §1.-1202; FR-BDF 2026 update eq. 55, ECB-MC DE_BU_OITD): the FIT carries the target's two deterministic trends, a
% linear trend and a trend that stops at 2011Q3 (FIXED: the kink that fits best on a half-yearly grid 2000 to 2019, the terms-of-trade peak; the speed is
% 0.09 to 0.19 for any kink between 2007 and 2015, close_out_2026-11-13/evidence/a3/pg/defl_ib_tier0b.txt). Like the constant they stay OUT of the law:
% the projection holds the target's level where the launch leaves it (auspac_baseline ROW SP.LD3a), so no price drifts (ruling R461).
% AUSPAC_PIB=notrend restores the fit before the row. [superseded 2026-11-21, ROW IBD] the fit with no trend: its EC is kept in the report (ibd_st0).
ibd_st0 = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'beta_m', 'ecm', 'const'}, df_t);
if strcmp(getenv('AUSPAC_PIB'), 'notrend')
    st = ibd_st0; ibd_how = 'EC on the ported target (AUSPAC_PIB=notrend: the fit before ROW IBD, no target trend)';
    ibd_line = sprintf('    (3b) constant %+.4f (t %.2f), out of the law (the relative-price drift); residual sd %.3f %%/q', st.b(5), st.t(5), st.sd);
else
    ibd_tr = (1:numel(df_T))'; ibd_kq = find(dbase.dates == dates('2011Q3'), 1); assert(~isempty(ibd_kq), 'prices ROW IBD: 2011Q3 is not in dbase');
    st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_L(ibd_tr), df_L(min(ibd_tr, ibd_kq)), df_one], ...
                {'rho', 'alpha', 'beta_m', 'ecm', 'trend', 'kink', 'const'}, df_t);
    ibd_how = 'EC on the ported target with FR-BDF''s two target trends in the fit (ROW IBD, R465)';
    ibd_line = sprintf(['    (3b) ROW IBD: out of the law -- constant %+.4f (t %.2f), linear trend %+.5f (t %.2f), trend to 2011Q3 %+.5f (t %.2f): the target moves %+.2f %% a year ' ...
        'before 2011Q3 and %+.2f after; residual sd %.3f %%/q; the fit with no trend: EC %+.4f (t %.2f), sd %.3f'], st.b(7), st.t(7), st.b(5), st.t(5), st.b(6), st.t(6), ...
        4*(st.b(5) + st.b(6))/st.b(4), 4*st.b(5)/st.b(4), st.sd, ibd_st0.b(4), ibd_st0.t(4), ibd_st0.sd);
end
assert(st.b(4) > 0, 'prices ROW DF (3b): the business-investment EC is wrong-signed (%+.4f)', st.b(4));
assert(st.b(4) < 0.5, 'prices ROW IBD: the business-investment EC %.4f is implausibly fast', st.b(4));
df_set('au_rho_pib', st.b(1)); df_set('au_alpha_pib', st.b(2)); df_set('au_beta_pib_m', st.b(3)); df_set('au_b_ecm_pib', st.b(4));
df_fit = pval('au_rho_pib')*df_L(df_y) + pval('au_alpha_pib')*df_dq + pval('au_beta_pib_m')*df_pim ...
       + (1 - pval('au_rho_pib') - pval('au_alpha_pib') - pval('au_beta_pib_m'))*df_T + pval('au_b_ecm_pib')*df_gap;
dbase.res_AU_PI_IB = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_IB');
df_rep = [df_rep, {df_est('au_rho_pib', st, 1, 'business investment deflator, own lag'), df_est('au_alpha_pib', st, 2, 'market VA inflation'), ...
    df_est('au_beta_pib_m', st, 3, 'import inflation'), df_est('au_b_ecm_pib', st, 4, ibd_how), ...
    sprintf('    (3b) au_pib_wq stays the PORTED %.4f (the IO bridge gives %.4f; financial.m ROW 2.4b reads the ported weight)', pval('au_pib_wq'), 1 - df_io('leak_ib')), ...
    ibd_line}];
% ---- (3c) dwelling investment: the EC CALIBRATED (unidentified on the history: Tier 0 +0.003, t 0.55), imports IMPOSED 0
df_gap = df_L(df_g('AU_P_IH_STAR_L') - pval('au_pih_wq')*df_psl - df_g('AU_P_IH_L')); df_y = df_g('AU_PI_IH');
stu = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_pim - df_T, df_gap, df_one], {'rho', 'alpha', 'beta_m', 'ecm', 'const'}, df_t);
st = df_ols(df_y - df_T, [df_L(df_y) - df_T, df_dq - df_T, df_gap, df_one], {'rho', 'alpha', 'ecm_free', 'const'}, df_t);   % the EC FREE here: imposing the calibrated 0.07 on a trending gap loads the trend onto rho and alpha (DFL2: their sum 1.31)
df_set('au_rho_pih', st.b(1)); df_set('au_alpha_pih', st.b(2)); df_set('au_beta_pih_m', 0);
df_fit = pval('au_rho_pih')*df_L(df_y) + pval('au_alpha_pih')*df_dq + (1 - pval('au_rho_pih') - pval('au_alpha_pih'))*df_T + pval('au_b_ecm_pih')*df_gap;
dbase.res_AU_PI_IH = dseries(df_z(df_y - df_fit), dbase.dates(1), 'res_AU_PI_IH');
df_rep = [df_rep, {df_est('au_rho_pih', st, 1, 'dwelling investment deflator, own lag; imports 0, the EC free in the fit'), df_est('au_alpha_pih', st, 2, 'market VA inflation; imports 0, the EC free in the fit'), ...
    sprintf('  %-24s = %+.16g   <- IMPOSED (ROW DF: the unrestricted estimate %+.4f, t %.2f, is wrong-signed and insignificant)', 'au_beta_pih_m', 0, stu.b(3), stu.t(3)), ...
    sprintf('  %-24s = %+.16g   <- CALIBRATED (ROW DF: unidentified on the history, the unrestricted EC %+.4f, t %.2f; FR-BDF 2019 0.09)', 'au_b_ecm_pih', pval('au_b_ecm_pih'), stu.b(4), stu.t(4))}];
% ---- (4) exports: [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] ONE deflator, an EC on the IO content of a dollar of TOTAL exports (au_px_wqm
% mining VA, au_px_wm imports + taxes), the short run on mining VA and import inflation. Each export type now has its own law: the XD section below.
% ======================================================================
% ⭑⭑⭑ PROGRAMME XD (row XD1, register §1.-1166; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md): THE EXPORT DEFLATORS BY TYPE, matching
% the volume split -- resource (BOP 1400+1450+1500), farm (the R412 bundle), non-resource (the rest). Each TARGET is the market VA price plus weighted
% A$ driver levels RELATIVE to it, homogeneous by construction, the weights by DOLS (xd_dols, +-2, NW(4)) on these histories; each LAW is the DF form
% (own lag, the drivers' changes, the target path, an EC), estimated by df_ols; the constant (and the resource law's 2009Q2 dummy: the annual iron-ore
% and coal benchmark contracts re-priced in April 2009) estimated and kept OUT of the law. The bars are DESIGN.md §3's, each an assert below.
xd_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
xd_k = str2double(extractBefore(xd_T.date, 'Q'))*4 + str2double(extractAfter(xd_T.date, 'Q')) - 1;
xd_lv = @(col) arrayfun(@(k) h2a_pick(xd_T.(col), xd_k, k), h2a_kr);
% the A$ drivers, ABSOLUTE 100 log levels (prices.mod's four identities, the same series): 100 log CPI + the REAL A$ price (the model's SP.H5/R368
% conversion; on history exactly 100 log of the nominal A$ price), and the competitor price as the market VA price plus PCM relative to it
xd_rw = df_qnm + xp_lvl + df_g('AU_S_GAP') + df_g('AU_S_BAR') + 100*df_g('AU_XUSD_W');   % ROW XP (register §1.-1169): the VA price level + au_xd_lvl; [superseded] 100*log(df_g('AU_PQ')) + ...   % PERCENT + 100 x FRACTION, the bridges visible
xd_drv = struct('BULK', 100*(df_g('AU_PCOM_L') + df_g('AU_PBULK_W')) + xd_rw, ...
                'COM',  100*df_g('AU_PCOM_L') + xd_rw, ...
                'FARM', df_g('AU_P_FARM_USD_L') + xd_rw, ...
                'PCM',  df_qnm + df_g('AU_PCM_AUD_L') - df_g('AU_PQ_NM_CYC'));
% CONTROL XD-C0: the A$ all-items commodity driver IS 100 log of the A$ index on history (AU_PCOM_AUD_L's identity, SP.H5/R368), to 1e-9
xd_c0 = xd_drv.COM - 100*df_g('AU_PCOM_AUD_L') - df_qnm - xp_lvl; xd_c0 = xd_c0(isfinite(xd_c0));   % ROW XP: the REAL A$ index plus the conversion price; [superseded] ... + log(df_g('AU_PQ'))
assert(~isempty(xd_c0) && max(abs(xd_c0)) < 1e-9, 'prices PROGRAMME XD (XD-C0): the A$ commodity driver is not the A$ index on history (max %.3e)', max(abs(xd_c0)));
for xd_c = fieldnames(xd_drv)'
    dbase.(['AU_P_' xd_c{1} '_XD_L']) = dseries(xd_drv.(xd_c{1}), dbase.dates(1), ['AU_P_' xd_c{1} '_XD_L']);
end
xd_i93 = find(dbase.dates == dates('1993Q1'), 1); xd_i23 = find(dbase.dates == dates('2023Q4'), 1); xd_i09 = find(dbase.dates == dates('2009Q2'), 1);
assert(~isempty(xd_i93) && ~isempty(xd_i23) && ~isempty(xd_i09), 'prices PROGRAMME XD: 1993Q1 / 2023Q4 / 2009Q2 is not in dbase');
xd_n = numel(df_T); xd_dd = @(x) [NaN; diff(x)];
xd_est = @(nm, st, j, how) sprintf('  %-24s = %+.16g   <- ESTIMATED (PROGRAMME XD: %s; NW t %.2f; n %d, %s..%s)', nm, st.b(j), how, st.t(j), st.n, char(dbase.dates(st.first)), char(dbase.dates(st.last)));
% name, data column, long-run drivers, short-run legs {driver, lag}, long-run and short-run sample ends (NR to 2023Q4: the 2024-26 gold surge is
% composition a fixed-weight target cannot carry, DESIGN.md §1), the dummy quarter, the weight / leg / rho / EC parameter names, the EC t >= 2 bar
xd_spec = { ...
  'XRES', 'p_xres', {'BULK'},               {{'BULK', 0}, {'BULK', 1}},              xd_n,   xd_n,   xd_i09, {'au_pxr_wb'},                           {'au_pxr_b0', 'au_pxr_b1'},              'au_pxr_rho', 'au_pxr_ecm', true; ...
  'XAG',  'p_xag',  {'FARM', 'PCM'},        {{'FARM', 0}, {'PCM', 0}, {'PCM', 1}},  xd_n,   xd_n,   [],     {'au_pxa_wf', 'au_pxa_wc'},              {'au_pxa_f0', 'au_pxa_c0', 'au_pxa_c1'}, 'au_pxa_rho', 'au_pxa_ecm', true; ...
  'XNR',  'p_xnr',  {'PCM', 'COM', 'FARM'}, {{'PCM', 0}, {'COM', 0}, {'FARM', 0}},  xd_i23, xd_i23, [],     {'au_pxn_wc', 'au_pxn_wm', 'au_pxn_wf'}, {'au_pxn_c0', 'au_pxn_m0', 'au_pxn_f0'}, 'au_pxn_rho', 'au_pxn_ecm', false};
xd_rep = {sprintf('=== PROGRAMME XD (register §1.-1166): the export deflators BY TYPE (DOLS long run +-2, NW(4); df_ols short run; constants and dummies out of the laws) ===')};
for xd_s = 1:size(xd_spec, 1)
    [xd_nm, xd_col, xd_lr, xd_sr, xd_lre, xd_sre, xd_dq, xd_wn, xd_gn, xd_rn, xd_en, xd_bar] = xd_spec{xd_s, :};
    xd_a = 100*log(xd_lv(xd_col));                   % the export price, ABSOLUTE 100 log (the builder's index)
    xd_pi = [NaN; diff(xd_a)]; xd_pl = xd_a - df_psl;  % AU_PI_X<i> (%/q) and AU_P_X<i>_L on the AU_P_X_L convention (the level net of the star)
    % (1) the long run: (price - P_QNM) on (driver_j - P_QNM), DOLS from 1993Q1
    xd_X = cell2mat(cellfun(@(j) xd_drv.(j) - df_qnm, xd_lr, 'UniformOutput', false));
    xd_l = xd_dols(xd_a - df_qnm, xd_X, xd_lr, (xd_i93:xd_lre)', 2);
    xd_w = xd_l.b;
    assert(all(xd_w >= 0) && sum(xd_w) <= 1, 'prices PROGRAMME XD (%s): a long-run weight is outside [0, 1] or they sum above 1: %s', xd_nm, mat2str(xd_w', 4));
    for j = 1:numel(xd_wn), df_set(xd_wn{j}, xd_w(j)); end
    xd_star = df_qnm + xd_X*xd_w;                    % the target, ABSOLUTE; no constant (df_ols's constant carries it, SP.LD3a the launch gap)
    xd_gap = df_L(xd_star - df_psl - xd_pl);
    % (2) the short run
    xd_R = df_L(xd_pi) - df_T; xd_legs = zeros(xd_n, numel(xd_sr));
    for j = 1:numel(xd_sr)
        xd_legs(:, j) = xd_dd(xd_drv.(xd_sr{j}{1})); if xd_sr{j}{2} == 1, xd_legs(:, j) = df_L(xd_legs(:, j)); end
        xd_R = [xd_R, xd_legs(:, j) - df_T]; %#ok<AGROW>
    end
    xd_R = [xd_R, xd_gap]; xd_nmr = [{'rho'}, xd_gn, {'ecm'}];
    if ~isempty(xd_dq), xd_R = [xd_R, double((1:xd_n)' == xd_dq)]; xd_nmr = [xd_nmr, {'dummy'}]; end
    xd_R = [xd_R, ones(xd_n, 1)]; xd_nmr = [xd_nmr, {'const'}];
    st = df_ols(xd_pi - df_T, xd_R, xd_nmr, (df_i94:xd_sre)');
    xd_ke = numel(xd_gn) + 2;                        % the EC's column
    assert(st.b(xd_ke) > 0, 'prices PROGRAMME XD (%s): the EC is wrong-signed (%+.4f, t %.2f)', xd_nm, st.b(xd_ke), st.t(xd_ke));
    if xd_bar, assert(st.t(xd_ke) >= 2, 'prices PROGRAMME XD (%s): the EC t %.2f < 2, the pre-registered bar', xd_nm, st.t(xd_ke)); end
    df_set(xd_rn, st.b(1)); for j = 1:numel(xd_gn), df_set(xd_gn{j}, st.b(1 + j)); end; df_set(xd_en, st.b(xd_ke));
    xd_aw = 1 - st.b(1) - sum(st.b(2:1+numel(xd_gn)));
    assert(xd_aw > -0.05 && xd_aw < 1, 'prices PROGRAMME XD (%s): the anchor share %.4f is outside (-0.05, 1)', xd_nm, xd_aw);
    xd_fit = st.b(1)*df_L(xd_pi) + xd_legs*st.b(2:1+numel(xd_gn)) + xd_aw*df_T + st.b(xd_ke)*xd_gap;
    xd_res = df_z(xd_pi - xd_fit);                   % data minus the law: carries the constant and the dummy (out of the law)
    % CONTROL XD-C1: the level accumulator of prices.mod holds on history (AU_P_STAR_L's own law gives the star's change)
    xd_c1 = xd_pl - (df_L(xd_pl) + (xd_pi - df_bq) + df_piss + df_tdev); xd_c1 = max(abs(xd_c1(isfinite(xd_c1))));
    assert(xd_c1 < 1e-9, 'prices PROGRAMME XD (XD-C1, %s): the level does not accumulate its inflation (max %.3e)', xd_nm, xd_c1);
    dbase.(['AU_PI_' xd_nm]) = dseries(xd_pi, dbase.dates(1), ['AU_PI_' xd_nm]);
    dbase.(['AU_P_' xd_nm '_L']) = dseries(xd_pl, dbase.dates(1), ['AU_P_' xd_nm '_L']);
    dbase.(['AU_P_' xd_nm '_STAR_L']) = dseries(xd_star, dbase.dates(1), ['AU_P_' xd_nm '_STAR_L']);
    dbase.(['res_AU_PI_' xd_nm]) = dseries(xd_res, dbase.dates(1), ['res_AU_PI_' xd_nm]);
    xd_rep = [xd_rep, {sprintf('  [%s] long run (DOLS %s..%s, n %d): %s; market VA %.4f; EG ADF on the residual %.2f (lag %d; MacKinnon 5 %%: -3.34 one driver, -3.74 two, -4.10 three); sd %.4f', ...
        xd_nm, char(dbase.dates(xd_l.first)), char(dbase.dates(xd_l.last)), xd_l.n, strjoin(arrayfun(@(j) sprintf('%s %.4f (t %.1f)', xd_lr{j}, xd_w(j), xd_l.t(j)), 1:numel(xd_w), 'UniformOutput', false), ', '), ...
        1 - sum(xd_w), xd_l.adf, xd_l.adf_lag, xd_l.sd)}]; %#ok<AGROW>
    for j = 1:numel(xd_wn), xd_rep = [xd_rep, {sprintf('  %-24s = %+.16g   <- ESTIMATED (PROGRAMME XD: DOLS long-run weight on the A$ %s price; NW t %.2f; n %d)', xd_wn{j}, xd_w(j), xd_lr{j}, xd_l.t(j), xd_l.n)}]; end %#ok<AGROW>
    xd_rep = [xd_rep, {xd_est(xd_rn, st, 1, sprintf('export deflator %s, own lag', xd_nm))}]; %#ok<AGROW>
    for j = 1:numel(xd_gn), xd_rep = [xd_rep, {xd_est(xd_gn{j}, st, 1 + j, sprintf('the change in the A$ %s price%s', xd_sr{j}{1}, repmat(', lagged', 1, xd_sr{j}{2})))}]; end %#ok<AGROW>
    xd_rep = [xd_rep, {xd_est(xd_en, st, xd_ke, sprintf('EC on the %s target%s', xd_nm, repmat(' (no t >= 2 bar: weakly identified, DISCLOSED)', 1, ~xd_bar)))}]; %#ok<AGROW>
    if ~isempty(xd_dq), xd_rep = [xd_rep, {sprintf('    (%s) dummy %s %+.4f (t %.2f), out of the law', xd_nm, char(dbase.dates(xd_dq)), st.b(end-1), st.t(end-1))}]; end %#ok<AGROW>
    xd_rep = [xd_rep, {sprintf('    (%s) constant %+.4f (t %.2f), out of the law; anchor share %.4f; residual sd %.3f %%/q', xd_nm, st.b(end), st.t(end), xd_aw, st.sd)}]; %#ok<AGROW>
end
% CONTROL XD-C2 -- RULE 15: every typed name has an equation in prices.mod AND is in this file's cherrypick list.
for xd_c = {'AU_PI_XRES', 'AU_P_XRES_L', 'AU_P_XRES_STAR_L', 'AU_PI_XAG', 'AU_P_XAG_L', 'AU_P_XAG_STAR_L', 'AU_PI_XNR', 'AU_P_XNR_L', 'AU_P_XNR_STAR_L', ...
            'AU_P_BULK_XD_L', 'AU_P_COM_XD_L', 'AU_P_FARM_XD_L', 'AU_P_PCM_XD_L'}
    assert(~isempty(regexp(fileread('prices.mod'), ['\[name=''' xd_c{1} '''\]'], 'once')), 'prices PROGRAMME XD (XD-C2): %s has no equation in prices.mod', xd_c{1});
    assert(numel(strfind(fileread([mfilename('fullpath') '.m']), ['''' xd_c{1} ''''])) >= 2, 'prices PROGRAMME XD (XD-C2): %s is not in the cherrypick list (RULE 15)', xd_c{1});
end
fprintf('%s\n', xd_rep{:});
% ⭐ ROW CO5 (programme CO, 2026-11-13, register §1.-1174; spec CO4_CO5_CO6_SPEC.md CO5): THE MINING VA PRICE's LONG-RUN ELASTICITY TO THE A$ COMMODITY PRICE IS IMPOSED AT THE
% ACCOUNTING VALUE. The unrestricted FY estimate above (ROW SP.H2b2) puts it at (alpha0 + alpha1)/(1 - rho) = 1.37, which looked like an accounting error against the
% receipts' share of mining value added; it is not: in the ABS 5209 2021-22 input-output table the commodity-priced mining output SOLD OUTSIDE the mining division (exports and
% domestic sales at export parity) is S_IO times division value added, and each unit of it moves at the model's own resource export price elasticity (au_pxr_wb, estimated by
% programme XD just above). The accounting elasticity is eps* = au_pxr_wb * S_IO. It is TESTED inside the shipped estimator, not assumed: the restricted pair is
% (alpha0, alpha1) = s* x the ported pair with s* = eps*(1 - rho)/(alpha0p + alpha1p), rho kept, and t = (FY slope of the data - FY slope of the restricted law)/se of the data slope
% (h2b2_mining_scale itself, one restriction). IMPOSED when the data do not reject it (|t| < 1.96) and do not reject S_IO alone (kill clause K3: opposite verdicts adopt nothing),
% else the unrestricted estimate stays. THE ORDER: au_pxr_wb is estimated far below the mining law, so the pair is set here and the law's history is rebuilt (the same two passes
% as ROW SP.H2b, replayed with the restricted pair); nothing between the first build and here reads the mining history or the pair. AUSPAC_PQM=estimated keeps the unrestricted
% estimate. S_IO is READ from data/io_division_rows.csv (row s_io_mining, written by data/build_io_division_rows.m from the ABS workbook), never typed.
co5_rep = {};
if ~strcmp(getenv('AUSPAC_PQM'), 'estimated')
    co5_wb = pval('au_pxr_wb'); assert(isfinite(co5_wb) && co5_wb > 0, 'prices ROW CO5: au_pxr_wb %g is not estimated yet (the XD section must run first)', co5_wb);
    co5_io = readtable(fullfile('..', '..', 'data', 'io_division_rows.csv'), 'TextType', 'string');   % written by data/build_io_division_rows.m from the workbook (builders read raw files, estimators do not)
    co5_get = @(nm) co5_io.value(strcmp(co5_io.coefficient, nm));
    assert(numel(co5_get('s_io_mining')) == 1 && numel(co5_get('s_x_mining')) == 1, 'prices ROW CO5: data/io_division_rows.csv lacks s_io_mining / s_x_mining -- run  matlab -batch "cd data; build_io_division_rows"  (programme CO row CO5)');
    co5_SIO = co5_get('s_io_mining'); co5_SX = co5_get('s_x_mining');
    assert(isfinite(co5_SIO) && isfinite(co5_SX) && co5_SIO > co5_SX && co5_SX > 0, 'prices ROW CO5: the IO shares are not sensible (S_X %g, S_IO %g)', co5_SX, co5_SIO);
    co5_rho = pprod('rho_pQm'); co5_a0p = pprod('alpha_pQm'); co5_a1p = pprod('alpha_pQm1');
    co5_un0 = port_pqm.au_pqm_alpha0; co5_un1 = port_pqm.au_pqm_alpha1;        % the unrestricted ESTIMATE set by ROW SP.H2b2 above (or the ported pair if that was not adopted)
    co5_eps = [co5_wb*co5_SIO, co5_SIO]; co5_s = co5_eps*(1 - co5_rho)/(co5_a0p + co5_a1p); co5_t = zeros(1, 2); co5_sl = zeros(1, 2);
    for co5_j = 1:2
        co5_E = h2b2_mining_scale(h2b2_y, h2b2_x0, h2b2_x1, h2b2_dc, h2b2_fy, h2b2_keep, co5_rho, co5_s(co5_j)*co5_a0p, co5_s(co5_j)*co5_a1p);
        assert(abs(co5_E.slope - h2b2.slope) < 1e-12, 'prices ROW CO5: the data slope moved between calls');
        co5_sl(co5_j) = co5_E.ported_slope; co5_t(co5_j) = (h2b2.slope - co5_E.ported_slope)/h2b2.se;
    end
    co5_ok = all(abs(co5_t) < 1.96);
    co5_rep = {sprintf('  ROW CO5 (programme CO, register 1.-1174): IO shares READ from data/io_division_rows.csv (ABS 5209 2021-22 Table 5, built by build_io_division_rows.m): commodity-priced mining sales outside the division over division VA, exports alone S_X %.6f, all sales S_IO %.6f', co5_SX, co5_SIO), ...
               sprintf('  ROW CO5: accounting elasticity eps* = au_pxr_wb %.6f x S_IO %.4f = %.4f; s* %.4f; restricted alpha0 %.6f alpha1 %.6f; unrestricted estimate alpha0 %.6f alpha1 %.6f (elasticity %.4f)', co5_wb, co5_SIO, co5_eps(1), co5_s(1), co5_s(1)*co5_a0p, co5_s(1)*co5_a1p, co5_un0, co5_un1, (co5_un0 + co5_un1)/(1 - co5_rho)), ...
               sprintf('  ROW CO5: the restriction in the FY estimator -- data FY slope %.4f (se %.4f), restricted law slope %.4f, t of eps* %+.2f (df %d); S_IO alone (eps %.4f): slope %.4f, t %+.2f', h2b2.slope, h2b2.se, co5_sl(1), co5_t(1), h2b2.T - 2, co5_eps(2), co5_sl(2), co5_t(2))};
    if co5_ok
        port_pqm.au_pqm_alpha0 = co5_s(1)*co5_a0p; port_pqm.au_pqm_alpha1 = co5_s(1)*co5_a1p;
        set_param_value('au_pqm_alpha0', port_pqm.au_pqm_alpha0); set_param_value('au_pqm_alpha1', port_pqm.au_pqm_alpha1);
        h2b2_tag = sprintf('IMPOSED (ROW CO5, programme CO: eps* = au_pxr_wb x S_IO = %.4f x the ported pair scaled by s* %.4f; the FY data do not reject it, t %+.2f; unrestricted estimate %.6f / %.6f)', co5_eps(1), co5_s(1), co5_t(1), co5_un0, co5_un1);
        co5_pi = nan(size(Bq)); co5_pi(1:i0qm) = 0; co5_pl = nan(size(Bq)); co5_pl(1:i0qm) = 0; co5_res = zeros(size(Bq));
        co5_law = @(t, pm1) port_pqm.au_pqm_rho*pm1 + port_pqm.au_pqm_alpha0*(100*dpcom_f(t) + m9_ra(t) - m9_ra(t-1)) + port_pqm.au_pqm_alpha1*(100*dpcom_f(t-1) + m9_ra(t-1) - m9_ra(t-2)) ...
                          - (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1 - 1 + port_pqm.au_pqm_rho)*(pqcyc(t) - pqcyc(t-1));   % ROW SP.H2b2's law, the restricted pair
        for t = i1qm:numel(Bq)                                                 % pass 1: the law on its own lags (ROW SP.H2b2's loop)
            if okqm(t), co5_pi(t) = co5_law(t, co5_pi(t-1)); co5_pl(t) = co5_pl(t-1) + co5_pi(t); else, co5_pi(t) = co5_pi(t-1); co5_pl(t) = co5_pl(t-1); end
        end
        co5_pi(nonev) = NaN; co5_pl(nonev) = NaN;
        for t = i1qm:numel(Bq)                                                 % pass 2: the data overlay and its residual (ROW SP.H2b's loop)
            if okqm(t)
                assert(isfinite(h2b_m(t)), 'prices ROW CO5: the mining VA deflator is missing at %s, inside the law''s evaluable range', char(dbase.dates(t)));
                co5_res(t) = h2b_m(t) - co5_law(t, co5_pi(t-1)); co5_pi(t) = h2b_m(t); co5_pl(t) = co5_pl(t-1) + co5_pi(t);
            end
        end
        co5_c1 = nan(size(Bq)); for t = 3:numel(Bq), if okqm(t) && isfinite(co5_pi(t)) && isfinite(co5_pi(t-1)), co5_c1(t) = co5_pi(t) - co5_law(t, co5_pi(t-1)) - co5_res(t); end, end
        co5_c2 = co5_pl(2:end) - co5_pl(1:end-1) - co5_pi(2:end);
        assert(all(abs(co5_c1(isfinite(co5_c1))) < 1e-9) && all(abs(co5_c2(isfinite(co5_c2))) < 1e-9), 'prices ROW CO5: the rebuilt mining history does not satisfy its law / accumulator');
        dbase.AU_PI_Q_M = dseries(co5_pi, dbase.dates(1), 'AU_PI_Q_M'); dbase.AU_P_QM_L = dseries(co5_pl, dbase.dates(1), 'AU_P_QM_L'); dbase.res_AU_PI_Q_M = dseries(co5_res, dbase.dates(1), 'res_AU_PI_Q_M');
        co5_rep{end+1} = sprintf('  ROW CO5: IMPOSED -- alpha0 %.6f alpha1 %.6f (long-run elasticity %.4f) replace the unrestricted estimate; the mining history rebuilt (residual mean %+.3f sd %.3f %%/q); AUSPAC_PQM=estimated restores %.6f / %.6f', ...
                                  port_pqm.au_pqm_alpha0, port_pqm.au_pqm_alpha1, (port_pqm.au_pqm_alpha0 + port_pqm.au_pqm_alpha1)/(1 - co5_rho), mean(co5_res(okqm)), std(co5_res(okqm)), co5_un0, co5_un1); %#ok<AGROW>
    else
        co5_rep{end+1} = sprintf('  ROW CO5: NOT imposed -- |t| of eps* %.2f / of S_IO %.2f is not below 1.96 for both (kill clause K3 / rejection): the unrestricted estimate stays (alpha0 %.6f alpha1 %.6f)', abs(co5_t(1)), abs(co5_t(2)), co5_un0, co5_un1); %#ok<AGROW>
    end
else
    co5_rep = {'  ROW CO5: AUSPAC_PQM=estimated -- the unrestricted FY estimate of the mining VA price pair stays'};
end
fprintf('%s\n', co5_rep{:});
% ⭐ CONTROL AMR-C3 (ROW AMR, register §1.-1246): ROW CO5 rebuilt the mining history AFTER the AMR legs read it; the rebuild overlays the same data, so the level
% must be unchanged, or the investment and consumption targets above were built on a stale mining price.
amr_c3 = dbase.AU_P_QM_L.data - amr_qm; amr_c3 = amr_c3(isfinite(amr_c3) | isfinite(amr_qm));
assert(all(isfinite(amr_c3)) && max(abs(amr_c3)) < 1e-9, 'prices ROW AMR (C3): ROW CO5 moved the mining price level the AMR legs read (max %.3e)', max(abs(amr_c3)));
% ⭐ CONTROL DF-C1 -- every re-specified law's anchor share is a weight in [0, 1): the laws stay homogeneous with a positive anchor.
df_aw = [1 - pval('au_pmne_rho') - pval('au_pmne_alpha'), 1 - pval('au_pc_rho') - pval('au_pc_alpha') - pval('au_pc_sm'), ...
         1 - pval('au_rho_pib') - pval('au_alpha_pib') - pval('au_beta_pib_m'), 1 - pval('au_rho_pih') - pval('au_alpha_pih')];   % PROGRAMME XD: (4) retired; the typed laws' anchor shares are asserted in the XD section
fprintf('prices ROW DF: anchor shares (1a, 3a, 3b, 3c) %s\n', mat2str(df_aw, 4));
assert(all(df_aw > -0.05 & df_aw < 1), 'prices ROW DF (C1): an anchor share is outside [0, 1): %s', mat2str(df_aw, 4));
df_rep = [df_rep, {sprintf('    anchor shares (1a, 3a, 3b, 3c): %s', mat2str(df_aw, 4))}, xd_rep];   % PROGRAMME XD's lines follow ROW DF's in the report
fprintf('%s\n', df_rep{:});

fid = fopen('prices_block_report.txt', 'w');
fprintf(fid, 'AUSPAC prices — COMPOSITE (Design II) target, THREE components\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, '%s\n', df_rep{:});   % ROW DF (ruling R427, register §1.-1158)
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model:\n');
fprintf(fid, '  a_pQ_w = 0.4367 (DOMINANT)  a_pQ_i = -0.021  a_pQ_u = -0.021\n');
fprintf(fid, '  a_pQ_pi = 0.007   a_pQ_y = 0.043   a_pQ_GST = 0.05   -> EVERY loading LIVE\n');
fprintf(fid, '  WHERE EACH LOADING ENDED UP (read the table for what is LEFT OVER, not only for\n');
fprintf(fid, '  what is wired — the §1.-97 lesson):\n');
fprintf(fid, '    a_pQ_w  -> AU_PIW_GAP (§1.-73)   a_pQ_i  -> AU_I_GAP  (§1.-73)\n');
fprintf(fid, '    a_pQ_y  -> AU_Y_GAP   (§1.-75)   a_pQ_pi -> AU_PI_GAP (§1.-97, THIS PORT)\n');
fprintf(fid, '    a_pQ_u  -> AU_U_GAP  (§1.-97 follow-up — DECLARED; WALL 6 decides, see below)\n');
fprintf(fid, '    a_pQ_GST-> NOT CONSTRUCTIBLE (no GST/tax series in data/ — disclosed absence)\n');
fprintf(fid, '  ⚠ a_pQ_pi was in NEITHER list until §1.-97: an undeclared, undisclosed omission,\n');
fprintf(fid, '  which is the failure mode this table exists to make impossible.\n');
fprintf(fid, '  verdict: DESIGN II, and the strongest reading of the four Step-4 blocks. Unlike\n');
fprintf(fid, '  consumption it is dominated by a COST leg, so the wage-inflation gap is declared\n');
fprintf(fid, '  first and the rate gap second — the order of economic weight.\n');
fprintf(fid, '  FOUR kind-ll components (TWO when the block was written at §1.-73, three at\n');
fprintf(fid, '  §1.-75, four at §1.-97). Nothing in the API restricts the count, and a multi-gap\n');
fprintf(fid, '  composite had never been minted in this repo before this block — so the Design II\n');
fprintf(fid, '  scaling answer is now measured across four, not asserted for two.\n\n');
fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED (R425: CALIBRATED at FR-BDF 2026 beta0 0.05, against the native 0.0216 t 2.2; the ported b0_pQ 0.2577 superseded)\n', ...
        'au_ecm_pac_pq', pval('au_ecm_pac_pq'));
fprintf(fid, '  %-24s = %+.10f   <- %s\n', ...   % ROW E1-pq (register 1.-600)
        'au_pq_pac_L1', pval('au_pq_pac_L1'), L1p_tag);
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423: FR-BDF has no short-run ULC leg; the native is insignificant; gamma_ulc_nm superseded)\n', ...
        'au_pq_ulc_sr', pval('au_pq_ulc_sr'));
fprintf(fid, '  %-24s = %+.10f   <- DERIVED (R424: the FR-BDF inflation-anchor term, 1 - L1 - GN - h(growth) - 100*h(PIBAR), exact homogeneity in the target)\n', ...
        'au_pq_pitar', pval('au_pq_pitar'));
fprintf(fid, '  %-24s = %+.12f <- 0.09/w_qn_nm (ROW DH4.3: FR-BDF beta2, CALIBRATED; was b2_pQ/w_qn_nm/100)\n', ...
        'au_pq_ygap_sr', pval('au_pq_ygap_sr'));
fprintf(fid, '  %-24s = %+.12f <- gamma_uck_nm/100    (NEW leg)\n', ...
        'au_pq_uck_sr', pval('au_pq_uck_sr'));
for mb_n = {'au_pq_mgn_m', 'au_pq_mgn_c'}   % ROW MB (register §1.-1249)
    fprintf(fid, '  %-24s = %+.12f <- %s\n', mb_n{1}, pval(mb_n{1}), mb_tag.(mb_n{1}));
end
fprintf(fid, '  %-24s = %+.12f <- theta_rer x (imposed speed 0.05 / the reference speed b0_pQ): the reference''s long-run loading kept (ROW AU2.B1, the rule of row CO4)\n', ...
        'au_pq_rer', pval('au_pq_rer'));
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the lag per ROW E1-pq) : %s\n', string(port_ok));
fprintf(fid, 'THE LIVE HOST. Rule P55 ports production''s speeds and cost legs under the\n');
fprintf(fid, '§1.-136 FULL FIDELITY FIRST ruling; the native fit further down is a comparator.\n');
fprintf(fid, '⚠ THE COMPANION HALF OF THE PORT ORDER''S ROW 1 WAS ALREADY PAID at §1.-97/-98 —\n');
fprintf(fid, 'every live piQ_hat loading is a declared Design II component with a weight read\n');
fprintf(fid, 'off the compiled model (the imposed block below). What had NEVER been ported\n');
fprintf(fid, 'until now is the HOST: production''s speeds and its two cost legs.\n');
fprintf(fid, 'production''s own five, READ (printed WITHOUT "=" — they are not auspac\n');
fprintf(fid, 'parameters and must not be read as a provenance claim about one):\n');
fprintf(fid, '  b0_pQ        (au_pac.mod:3918)   %+.10f\n', pprod('b0_pQ'));
fprintf(fid, '  b1_pQ        (au_pac.mod:3919)   %+.10f\n', pprod('b1_pQ'));
fprintf(fid, '  b2_pQ        (au_pac.mod:3920)   %+.10f   ⚠ wrong-signed and insignificant in\n', pprod('b2_pQ'));
fprintf(fid, '                                                production''s own comment; FULL FIDELITY\n');
fprintf(fid, '                                                FIRST ports the live value, and the\n');
fprintf(fid, '                                                re-fit is the later phase\n');
fprintf(fid, '  gamma_ulc_nm (au_pac.mod:1113)   %+.10f\n', pprod('gamma_ulc_nm'));
fprintf(fid, '  gamma_uck_nm (au_pac.mod:1114)   %+.10f\n', pprod('gamma_uck_nm'));
fprintf(fid, '  w_qn_nm                          %+.10f\n', pprod('w_qn_nm'));
fprintf(fid, '\n⚠⚠ THE gamma_ulc_nm LEG IS A REGRESSOR CORRECTION, NOT ONLY A COEFFICIENT.\n');
fprintf(fid, 'The native leg was au_pq_ulc_sr*diff(log(AU_COE/AU_YER)) — actual nominal ULC\n');
fprintf(fid, 'growth, NOT demeaned. Production''s is gamma_ulc_nm*(dln_ulc - pibar_au), and\n');
fprintf(fid, 'dln_ulc = pi_w - dln_prod (au_pac.mod:2679) IS nominal ULC growth. Setting the\n');
fprintf(fid, 'coefficient to %.4f WITHOUT the demeaning would inject about %.4f x E[dln_ulc]\n', ...
        pprod('gamma_ulc_nm'), pprod('gamma_ulc_nm'));
fprintf(fid, '~ +0.2 %%/q of permanent extra inflation — a growth-neutrality BREAK, not a port.\n');
fprintf(fid, '⭐ LADDER ROW 1.6 / T6 (2026-09-03): the host now reads au_pq_ulc_sr*AU_PIW_GAP/100 --\n');
fprintf(fid, 'production''s object, 100*(dln_ulc - pibar_au) with TREND productivity -- in ONE term.\n');
fprintf(fid, '[superseded] "the host now carries - au_pq_ulc_sr*AU_PIBAR/100 as a SECOND additive\n');
fprintf(fid, 'regressor sharing the same parameter" (the realised-productivity form, B §A.1.1); the\n');
fprintf(fid, 'bracketed two-unary-op regressor remains the preprocessor HARD ABORT (§1.-73).\n');
fprintf(fid, '\n⚠ THE USER-COST LEG''S CARRIER IS PARTIAL, AND THE DISCLOSURE IS INHERITED, not\n');
fprintf(fid, 'new. AU_RKB_GAP is the real 10y rate, %%/q, demeaned (build_dbase.m:145) and is\n');
fprintf(fid, 'already production''s rKB_hat analogue (business_inv.mod:136). Production''s uc_k\n');
fprintf(fid, '(au_pac.mod:2774) is the same unit class but also carries corporate spreads,\n');
fprintf(fid, 'depreciation, capital gains and CIT — none of which is in AUSPAC''s bridge.\n');
fprintf(fid, 'That is build_dbase.m:33-35''s own standing disclosure. Mean of the series over\n');
fprintf(fid, 'the panel: %+.3e (K6 wall 1e-3, asserted before the run — a level regressor with\n', rkb_mean);
fprintf(fid, 'a zero cold init is what killed P53, and diff() of a mean-zero state cannot).\n');
fprintf(fid, '\n⛔ NOT PORTED — S-3 items, SIZED AND RECORDED (DECISION_RULE_P55.md §4), never\n');
fprintf(fid, 'silently dropped:\n');
fprintf(fid, '  rho_pQ_aux  %+.4f  production''s target is an AR(1) in its gap composite;\n', pprod('rho_pQ_aux'));
fprintf(fid, '              Design II''s composite is CONTEMPORANEOUS, so AUSPAC''s LONG-RUN\n');
fprintf(fid, '              target gap response is 1/(1-rho) = %.4fx TOO SMALL. Porting it\n', 1/(1-pprod('rho_pQ_aux')));
fprintf(fid, '              collapses six components to two and re-opens §1.-98''s WALL 6\n');
fprintf(fid, '              adjudication of a_pQ_u. The block''s largest remaining unported item.\n');
fprintf(fid, '  theta_rer   %+.4f  production loads (pcm_aud_level(-1) - pQ_level_nm_cyc(-1)),\n', pprod('theta_rer'));
fprintf(fid, '              both DE-DRIFTED percent levels. AUSPAC''s AU_PCOM_L is a driftless\n');
fprintf(fid, '              RW and log(AU_PQ) TRENDS at pi_ss_au, so AUSPAC analogue is I(1)\n');
fprintf(fid, '              WITH DRIFT — wiring it routes a trending object into a gap, the\n');
fprintf(fid, '              §1.-63 / commodity-trend class this repo has ruled it never does.\n');
fprintf(fid, '  (a_pQ_GST IS NOW PORTED — M6 STAGE 7 STEP D, 2026-08-29. The row that stood\n');
fprintf(fid, '   here, "no GST or tax-rate series exists in the panel (unchanged)", is\n');
fprintf(fid, '   WITHDRAWN: the state needs no series. See the PORTED block below.)\n');
fprintf(fid, '  theta_cost  %+.4f  CLOSED (register §5) — nothing to port.\n', pprod('theta_cost'));
fprintf(fid, '\nestimated -- ROW WP3 (rulings R423/R424, register §1.-1153/-1154): the perceived law of the price target''s growth (dyn_ols, AR(1) with drift);\n');
fprintf(fid, 'the target is the pure markup over trend ULC. [superseded, row 11.14] the de-drifted path, drift au_piss_au/100 imposed:\n');
for nm = {'au_pq_o_drift','au_pq_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '  ROW WP3 (rulings R423/R424, register §1.-1153/-1154): AU_PQ_O = c0 + log AU_W - AU_PROD_LAB, the pure markup over trend ULC; c0 %+.6f (the mean markup over rangeOLS);\n', wp3_c0);   % [superseded] the C-1114b line
fprintf(fid, '  the perceived law of its growth ESTIMATED: drift %+.6f, AR %+.4f\n', pval('au_pq_o_drift'), pval('au_pq_o_ar_L1'));
fprintf(fid, '  [superseded] au_price_tar_const (ULC markup, estimated) and au_pq_ulc (ULC elasticity, imposed 1)\n');
fprintf(fid, '  are RETIRED with the ULC-level target (§1.-73/-75 -> row 11.14).\n');
fprintf(fid, '\nM2 BELIEF-LAYER PORT (PORT_SPEC_pQ_nm.md) -- PORTED, read from the compiled\n');
fprintf(fid, 'production model except where noted:\n');
for nm = {'au_pq_hat_rho','au_pq_hat_y','au_pq_hat_i','au_pq_hat_pi','au_pq_hat_u','au_pq_hat_w'}
    fprintf(fid, '  %-24s = %+.10f   PORTED from aux_pQ_nm.mod:212 via model_object.json\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (ROW AU2.F6: a value-added price at basic prices carries no GST; the ported 0.05 read a fraction-class gap in a percent-class law)\n', ...
        'au_pq_hat_gst', pval('au_pq_hat_gst'));
fprintf(fid, '  %-24s = %+.10f   PORTED rho_tau_GST (aux_pQ_nm.mod:208 = au_pac.mod:3345)\n', ...
        'au_tau_gst_rho', pval('au_tau_gst_rho'));
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (ROW FC2): the estimate on the GST gap''s data is -0.016 (t -1.2); the ported alpha_tau 0.05 is rejected (t -4.9)\n', ...
        'au_tau_gst_y', pval('au_tau_gst_y'));
fprintf(fid, '\nPORTED, but TYPED from the READ-ONLY companion because production never compiled\n');
fprintf(fid, 'them (model_facts.py: "not a parameter"); guarded by an aux-file re-read:\n');
for nm = {'au_piw_rho','au_piw_pi','au_piw_u'}
    fprintf(fid, '  %-24s = %+.10f   PORTED from aux_pQ_nm.mod:96\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   IMPOSED host-unit bridge: production piQ_hat is PERCENT\n', 'au_pq_hat_tw', pval('au_pq_hat_tw'));
fprintf(fid, '                              (pQ_level_nm, au_pac.mod:2211) and AUSPAC target is a\n');
fprintf(fid, '                              LOG LEVEL. 1/100 exactly; the only block of six needing one.\n');
fprintf(fid, '\nM2 BELIEF-LAYER PORT, narrative:\n');
fprintf(fid, '  var_piQ_hat PORTED as an EQUATION (aux_pQ_nm.mod:211-212), replacing FIVE loose\n');
fprintf(fid, '    ll components with production own partial adjustment at rho_pQ_aux = %+.4f:\n', pval('au_pq_hat_rho'));
fprintf(fid, '    a_pQ_y %+.4f (RAW - the /w_qn_nm the loose form carried is RETIRED, 1.715x),\n', pval('au_pq_hat_y'));
fprintf(fid, '    a_pQ_i %+.4f, a_pQ_pi %+.4f, a_pQ_u %+.4f (/100 visible), a_pQ_w %+.4f\n', ...
        pval('au_pq_hat_i'), pval('au_pq_hat_pi'), pval('au_pq_hat_u'), pval('au_pq_hat_w'));
fprintf(fid, '    host-unit bridge au_pq_hat_tw = %+.4f (production piQ_hat PERCENT vs auspac\n', pval('au_pq_hat_tw'));
fprintf(fid, '    target LOG-LEVEL) - the only block of the six that needs one.\n');
fprintf(fid, '  var_pi_w_gap PORTED (aux_pQ_nm.mod:203-204), 17.8%% of the vector - MORE than\n');
fprintf(fid, '    piQ_hat 11.1%%: rho %+.4f, a_w_pi %+.4f, a_w_u %+.4f. COMPANION-ONLY values,\n', ...
        pval('au_piw_rho'), pval('au_piw_pi'), pval('au_piw_u'));
fprintf(fid, '    TYPED from the read-only aux file behind a self-asserting re-read guard.\n');
fprintf(fid, '  SHARED BELIEF CORE included: four diagonal AR(1) companion laws REPLACED by\n');
fprintf(fid, '    production own b_* laws. FOUR core states deliberately OMITTED as members\n');
fprintf(fid, '    (AU_QM_GAP M3; AU_S_GAP/AU_S_GAP_LAG M4; AU_PIBAR M4+DATA) - no route to this\n');
fprintf(fid, '    target, so including them would mint a column of EXACT ZEROS.\n');
fprintf(fid, '  ⭐⭐⭐ M6 STAGE 7 STEP D — a_pQ_GST*tau_GST_gap IS PORTED. This block''s belief\n');
fprintf(fid, '    vector now carries EVERY production state. The line that stood here read\n');
fprintf(fid, '    "BLOCKER, DATA: a_pQ_GST*tau_GST_gap NOT ported (no GST series), 4.84%% of\n');
fprintf(fid, '    |h|." — WITHDRAWN. Its ground was wrong, and no new data closed it: the\n');
fprintf(fid, '    history is generated by production''s OWN live law (au_pac.mod:3345) on\n');
fprintf(fid, '    AU_Y_GAP with zero innovations, the construction the SIBLING tau_PAYG_gap\n');
fprintf(fid, '    has used since M3 (consumption.m:196-200) and which is adjudicated PORT.\n');
fprintf(fid, '    ZIMIC SPLIT: belief AR(1) (mint) + live alpha_tau leg (joint), each to its\n');
fprintf(fid, '    own home, exactly as production''s own comment at :3345 prescribes.\n');
fprintf(fid, '    ⛔ UNITS — the construction needs NO class decision and that is DERIVED, not\n');
fprintf(fid, '    hoped: it is production''s own recursion driven by AU_Y_GAP, FRACTION on both\n');
fprintf(fid, '    sides, so it emits production''s units whatever they are. ⚠ PRODUCTION''S OWN\n');
fprintf(fid, '    CLASS IS INTERNALLY INCONSISTENT (five readers FRACTION vs pi_c/eps_tau_GST\n');
fprintf(fid, '    PERCENT) — a candidate 100x INSIDE PRODUCTION, recorded for the principal in\n');
fprintf(fid, '    PREREG_M6_S7D_TAU_GST.md §5 and NOT acted on (production is READ-ONLY).\n');
fprintf(fid, '    ⭐ P3 DISCLOSURE, the state''s own scale: std(AU_TAU_GST_GAP) = %.6e over the\n', gst_std);
fprintf(fid, '    panel, against production''s eps_tau_GST stderr 0.10. That ratio is what makes\n');
fprintf(fid, '    the tension above VISIBLE; it is reported, not acted on.\n');

% ⚠ APPLIED at the §1.-97 follow-up: all four weights are now DERIVED, not typed. The
% before/after is printed per weight so the change is visible as a change, not absorbed.

% ⚠⚠⚠ a_pQ_u IS NOW DECLARED, AND WALL 6 DECIDES — the §1.-97 follow-up. The §1.-75
% exclusion argued RAW COEFFICIENTS ("-2.1e-6 against a_pQ_w's 4.367e-3, about 1:2000");
% WALL 6 is a CONTRIBUTION test, |w*h| x std(state), and redone in its own units the upper
% bound came out 1.998e-03, ABOVE the 1e-3 wall. The question could not be settled without
% declaring the component, because the bound was loose exactly where nothing was estimated:
% in a block-diagonal companion h is a function of the state's OWN perceived persistence,
% and AU_U_GAP had no perceived law in this block. So it has one now, and the decision is
% made by the wall on a rule pre-registered before the run
% (research/model_build/dd_twin_port/dd_twin_pQnm_port_2026-08-22/DECISION_RULE_apQu.md).
fprintf(fid, '\n⚠⚠⚠ a_pQ_u = %+.4f — DECLARED at the §1.-97 follow-up, and WALL 6 DECIDES.\n', pprod('a_pQ_u'));
fprintf(fid, 'From §1.-75 to §1.-97 it was excluded on "about 1:2000, immaterial" — a RAW-COEFFICIENT\n');
fprintf(fid, 'argument, where WALL 6 (AUSPAC''s Check J) is a CONTRIBUTION test |w*h| x std(state).\n');
fprintf(fid, 'Redone in the wall''s own units the UPPER BOUND was 1.998e-03, ABOVE the 1e-3 wall, so\n');
fprintf(fid, 'the exclusion was neither confirmed nor refuted. It could not be settled without\n');
fprintf(fid, 'declaring the component: the bound was loose exactly where this block estimated\n');
fprintf(fid, 'nothing — in a BLOCK-DIAGONAL companion h is a function of the state''s OWN perceived\n');
fprintf(fid, 'persistence, and AU_U_GAP had no perceived law here. It has one now:\n');
fprintf(fid, '  [superseded] au_pq_ugap_ar_L1 / au_pq_pigap_ar_L1 / au_i_gap_ar_L1 were the three\n');
fprintf(fid, '  ESTIMATED diagonal AR speeds this argument rested on. M2 RETIRED ALL THREE: the\n');
fprintf(fid, '  shared belief core gives AU_U_GAP, AU_PI_GAP and AU_I_GAP production own b_* laws\n');
fprintf(fid, '  (au_pac.mod:2106/2103/2097), so h is NO LONGER a function of a state own estimated\n');
fprintf(fid, '  persistence -- which is precisely the premise the paragraph above turned on.\n');
fprintf(fid, '  ⭑ THE QUESTION IS THEREFORE RE-OPENED ON BETTER TERMS, not answered: a_pQ_u now\n');
fprintf(fid, '  enters through production own var_piQ_hat (au_pq_hat_u = %+.6f, with the /100\n', pval('au_pq_hat_u'));
fprintf(fid, '  bridge VISIBLE in the equation) rather than as a loose ll component, so WALL 6 is\n');
fprintf(fid, '  measuring a different channel than the one it was asked to decide. Read the new\n');
fprintf(fid, '  WALL 6 row as a fresh measurement, NOT as the verdict on the old rule.\n');
% ⛔ THE `component6` READ IS GONE AND CANNOT BE SALVAGED BY RENUMBERING. This block had SIX
% pac_target_info components (AU_PQ_O + five loose ll legs) and now has TWO (AU_PQ_O + AU_PQ_HAT),
% so `h_pac_pq_component6_var_AU_U_GAP_lag_1` does not exist -- and `component2`'s loading on
% AU_U_GAP is NOT the same object: it is the h of production's whole var_piQ_hat law, not of a
% standalone slack leg. Reporting it under the old label would be a false claim in a tracked
% artefact. The u-channel's h is printed defensively, by NAME, only if the mint produced one.
u_h_name = 'h_pac_pq_component2_var_AU_U_GAP_lag_1';
if any(strcmp(u_h_name, M_.param_names))
    fprintf(fid, '  h minted on AU_U_GAP inside the PORTED var_piQ_hat component: %.4e\n', ...
            abs(pval(u_h_name)));
else
    fprintf(fid, '  (no AU_U_GAP loading minted for the ported component -- see WALL 6.)\n');
end
fprintf(fid, '⚠ THE VERDICT IS THE GATE''S, NOT THIS REPORT''S: read WALL 6''s prices rows in\n');
fprintf(fid, 'gates/pilot_gate_report.txt. ⛔ BUT THE PRE-REGISTERED a_pQ_u RULE NO LONGER BINDS AS\n');
fprintf(fid, 'WRITTEN: it commits both ways on the h of a STANDALONE ll component on AU_U_GAP, and\n');
fprintf(fid, 'that component no longer exists. Reverting "the component" would now mean reverting\n');
fprintf(fid, 'production''s entire var_piQ_hat, which is not what the rule bought. It needs\n');
fprintf(fid, 're-registering against the ported structure before WALL 6 can decide anything here.\n');
fprintf(fid, '⚠ What survives from §1.-75 either way is the ECONOMICS, unchanged: production''s\n');
fprintf(fid, 'price TARGET responds to slack an order of magnitude less than to wage inflation, and\n');
fprintf(fid, 'its demand response runs through WAGES. Only the quantitative immateriality claim was\n');
fprintf(fid, 'withdrawn, and only because it was measured on the wrong test.\n');
fprintf(fid, '\nNATIVE FIT — comparator only, RE-DERIVED FROM DATA THIS CYCLE, never archived\n');
fprintf(fid, '(rule P55 §5 F-2: an archive read back out of auspac_model_object.json self-erases,\n');
fprintf(fid, 'because the seal cycle re-exports that file at the end of every cycle. An estimate\n');
fprintf(fid, 're-derived from data cannot go stale. Printed WITHOUT "=" so Check V reads no\n');
fprintf(fid, 'provenance claim from a superseded number, and so pval_block''s first-match rule\n');
fprintf(fid, 'in blocks/wages.m keeps finding the PORTED au_ecm_pac_pq above):\n');
fprintf(fid, '  au_ecm_pac_pq  native %+.10f   ported %+.10f   ratio %.3fx\n', ...
        nat_ec_pq, pval('au_ecm_pac_pq'), pval('au_ecm_pac_pq')/nat_ec_pq);
fprintf(fid, '  au_pq_pac_L1   native %+.10f   live %+.10f\n', nat_L1_pq, pval('au_pq_pac_L1'));
fprintf(fid, 'CONDITIONAL NLS (ROW E1-pq) -- EC %.4f and ULC %.4f held: au_pq_pac_L1 %+.6f (t %.2f)\n', port_host.au_ecm_pac_pq, port_host.au_pq_ulc_sr, cL1p, tL1p);
fprintf(fid, '  au_pq_ulc_sr   native %+.10f   ported %+.10f\n', nat_ulc_sr, pval('au_pq_ulc_sr'));
anchor_test(fid, 'au_ecm_pac_pq', nat_ec_pq, nat_T_p(strcmp(nat_N_p, 'au_ecm_pac_pq')), pval('au_ecm_pac_pq'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_pq_pac_L1', nat_L1_pq, nat_T_p(strcmp(nat_N_p, 'au_pq_pac_L1')), pval('au_pq_pac_L1'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_pq_ulc_sr', nat_ulc_sr, nat_T_p(strcmp(nat_N_p, 'au_pq_ulc_sr')), pval('au_pq_ulc_sr'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
fprintf(fid, '  ⚠ the native au_pq_ulc_sr is conditional on the DEMEANED regressor and on the\n');
fprintf(fid, '    two new ported host legs, so it is NOT the §1.-73 number and is not comparable\n');
fprintf(fid, '    with it. Stated rather than left to be discovered.\n');
fprintf(fid, '  ⚠ COMPARATORS, never walls (ruled 2026-08-18). A number outside these obliges\n');
fprintf(fid, '    re-verification and disclosure, not tuning.\n');
fprintf(fid, '\n⚠⚠ THE TARGET USES *TREND* UNIT LABOUR COST (§1.-75), and this is the first thing in\n');
fprintf(fid, 'the migration attributable to the dd FORM rather than to a missing block. Production''s\n');
fprintf(fid, 'piQ_hat carries NO trend — actual ULC reaches it only as a SHORT-RUN host leg. The dd\n');
fprintf(fid, 'form REQUIRES a trend in the target and ULC is the only one available, so AUSPAC was\n');
fprintf(fid, 'forced to put in the target an object production keeps out of it. With ACTUAL ULC there\n');
fprintf(fid, 'a downturn raised desired prices PERSISTENTLY (employment falls less than output at the\n');
fprintf(fid, 'AUSPAC''s own 0.67 elasticity, so measured productivity falls and W - prod rises). §1.-73\n');
fprintf(fid, 'blamed wages, §1.-74 blamed slack; §1.-75 built BOTH and the response barely moved,\n');
fprintf(fid, 'which is what localised the cause HERE. Trend productivity fixes it inside the family\n');
fprintf(fid, 'form: firms price off NORMAL unit labour cost and the cyclical part still reaches\n');
fprintf(fid, 'prices through the short-run leg — exactly where production puts it.\n');
fprintf(fid, '\nOBJECT MISMATCH, disclosed and material: production''s pQ_nm is the NON-MINING\n');
fprintf(fid, 'MARKET VA DEFLATOR; the manual panel carries no VA deflator, so this block''s host\n');
fprintf(fid, 'is the CPI. The parity leg therefore compares against production''s CONSUMER price\n');
fprintf(fid, 'line pi_au and prints piQ beside it as a comparator only. A data gap, not a design\n');
fprintf(fid, 'choice. NOT PORTED, and the list is now COMPLETE against the precondition table:\n');
fprintf(fid, 'a_pQ_GST alone (no constructible series). Every other loading in the precondition\n');
fprintf(fid, 'table is now a declared component — a_pQ_u was the last, at the §1.-97 follow-up.\n');
fprintf(fid, '⚠ The output-gap debt CLOSED at §1.-75 and the INFLATION-GAP debt at §1.-97 — the\n');
fprintf(fid, 'latter had never been written down as a debt at all, which is why it survived.\n');
fprintf(fid, '\n⚠⚠⚠ CORRECTED AT §1.-97 — THE REAL-INCOME CHANNEL IS WIRED AND THIS PARAGRAPH SAID\n');
fprintf(fid, 'THE OPPOSITE FOR SIX SESSIONS. It read "DELIBERATELY NOT WIRED [inferred]: AU_HH_DIR\n');
fprintf(fid, 'could become the identity AU_COE/AU_PQ ... AUSPAC has no wage block, so nominal COE\n');
fprintf(fid, 'would stay fixed while prices moved" [superseded] — correct at §1.-73, false from\n');
fprintf(fid, '§1.-74, which built the wage block AND made AU_HH_DIR that very identity\n');
fprintf(fid, '(simulation/identities/model.inc:14). The condition it set for closing — "this closes\n');
fprintf(fid, 'when wages migrate" — was MET and the sentence was never revisited. Nominal COE is\n');
fprintf(fid, 'not fixed (AU_COE = AU_W*AU_N with AU_W an estimated host), so the sign concern is\n');
fprintf(fid, 'answered by the wage block rather than by leaving the channel out. Found by Check T.\n');
% ⭑ M6 STAGE 4 — TAGGED, because Check V caught this as a SILENT PORT on the first run and
% that is precisely what it exists for (§1.-176's own lesson, repeated). The header word
% "PORTED" is what Check V's HEADER_RULES classifies on; a value printed without one is an
% untagged live parameter no matter how faithful the port behind it.
fprintf(fid, '\nM6 STAGE 4 — production''s report-only deflator Phillips, PORTED (au_pac.mod:3454).\n');
fprintf(fid, 'READ from auspac/ported/model_object.json, asserted to 1e-12, never typed:\n');
for nm = fn_yed'
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '  worst |auspac - production| over the three = %.3e\n', yedworst);
fprintf(fid, '  ⛔ NO BRIDGE ANYWHERE IN THIS EQUATION: piQ_phil_rep, pibar_au and pi_w_gap are\n');
fprintf(fid, '  all PERCENT and so are AU_PIBAR and AU_PIW_GAP; theta_yed is production''s own\n');
fprintf(fid, '  percent-per-FRACTION coefficient on yhat_au and AU_Y_GAP is that same fraction\n');
fprintf(fid, '  class, so it carries 1:1 and a /100 on that leg would be an error.\n');
fprintf(fid, '  ⭑ The equation is RESIDUAL-FREE because production''s carries no shock, so the\n');
fprintf(fid, '  history is generated by the law and asserted to satisfy it to machine precision\n');
fprintf(fid, '  before the model runs -- there is nothing for calibrateresiduals to absorb.\n');
fprintf(fid, '  ⚠ It is a LEAF, in production (reader closure empty) and therefore in AUSPAC.\n');
fprintf(fid, '  That inertness is REPRODUCED, not manufactured -- the AU_H_GAP adjudication.\n');

fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_pq') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('prices','model','pac-expectations','pac_pq-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\n=== LADDER ROW 2.3a (2026-09-03): THE HOUSING-INVESTMENT DEFLATOR FAMILY + p_C_level [IH] ===\n');
fprintf(fid, '  au_pac.mod:3069 pi_ih               -> AU_PI_IH        (PARTIAL: piQ -> 100*dlog(AU_PQ_NM), the STEP 1 ruling)\n');
fprintf(fid, '  au_pac.mod:2317 def_p_IH_level      -> AU_P_IH_L       (PORT, ECM-zero-at-launch base)\n');
fprintf(fid, '  au_pac.mod:2320 def_p_IH_star_level -> AU_P_IH_STAR_L  (SUBST: 96.26 %% of it is the ruled DFD-IPD substitute)\n');
fprintf(fid, '  au_pac.mod:2297 def_p_C_level       -> AU_P_C_L        (PORT, launch-zero, on STAGE 3a''s AU_PI_C)\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17), every one PORTED via pprod (READ from model_object.json, never typed):\n');
fprintf(fid, '  %-20s = %+.16g   <- production rho_pih     (PORTED)\n',    'au_rho_pih',    pval('au_rho_pih'));
fprintf(fid, '  %-20s = %+.16g   <- production alpha_pih   (PORTED; LIVE and material, PHASE E''s open decision settled by the piQ ruling)\n', 'au_alpha_pih', pval('au_alpha_pih'));
fprintf(fid, '  %-20s = %+.16g   <- production beta_pih_m  (PORTED; NEGATIVE, asserted -- a sign no magnitude gate catches)\n', 'au_beta_pih_m', pval('au_beta_pih_m'));
fprintf(fid, '  %-20s = %+.16g   <- production omega_pih   (PORTED)\n', 'au_pih_wq',    pval('au_pih_wq'));
fprintf(fid, '  %-20s = %+.16g   <- production b_ECM_pih   (PORTED)\n', 'au_b_ecm_pih', pval('au_b_ecm_pih'));
fprintf(fid, '  %-20s = %+.16g   <- production b_ECM_pc   (PORTED, ROW N3.3)\n', 'au_b_ecm_pc', pval('au_b_ecm_pc'));
fprintf(fid, '  %-20s = %+.16g   <- the CPI level gap at launch, from this block''s own series   (DERIVED, ROW N3.3)\n', 'au_pc_lvl0', pval('au_pc_lvl0'));
fprintf(fid, '  UNITS: PERCENT throughout, NO bridge -- the [C]/[E] family convention.\n');
fprintf(fid, '  CONTROLS: C1 five coefficients to 1e-12 + beta_pih_m < 0 PASS; C2 four laws to 1e-12 PASS; C3 IH ECM gap 0 at launch, range %.4e PASS;\n', max(gap_h) - min(gap_h));
fprintf(fid, '            C4 ECM bites (max |with - without| %.4e) PASS; C5 Check D sweep PASS; C6 RULE 15 PASS.\n', ecm_bite_h);
fprintf(fid, '    std(AU_PI_IH) = %.6e   range(AU_P_IH_L) = %.6e   range(AU_P_C_L) = %.6e\n', pih_std, pihl_rng, pcl_rng);
fprintf(fid, '  ⛔ INERT BY DESIGN: nothing outside [IH] reads any of the four. The reader is row 2.3b''s a_ih_pnew leg on the\n');
fprintf(fid, '     dwelling target, and dwelling.m runs at PILOT 7a, BEFORE this block builds these histories (the §8.5 class):\n');
fprintf(fid, '     2.3b owns that ordering decision. 0 of 145 legs moving is this stage''s PREDICTION, evidence only once the\n');
fprintf(fid, '     dimension triple and Check S say the four equations are IN the joint model (§8.9).\n');
fprintf(fid, '\n=== [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] LADDER ROW 2.4a: THE EXPORT-DEFLATOR FAMILY [X] -- the typed laws are in the PROGRAMME XD lines above ===\n');
fprintf(fid, '  AU_P_X_L is the aggregate implicit export deflator (identities/model.inc); its history is the 5206 exports IPD: std(100 dlog) %.6e, range(AU_P_X_L) %.6e\n', pix_std, pxl_rng);
fprintf(fid, '\n=== M6 STAGE 8 ITEM C: THE BUSINESS-INVESTMENT DEFLATOR PAIR ===\n');
fprintf(fid, '  au_pac.mod:3067 pi_ib          -> AU_PI_IB   (the ECM leg is WRITTEN, STAGE A 2026-09-01)\n');
fprintf(fid, '  au_pac.mod:2310 def_p_IB_level -> AU_P_IB_L  (PORT)\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17), every one PORTED via pprod:\n');
fprintf(fid, '  %-20s = %+.16g   <- production rho_pib\n',    'au_rho_pib',    pval('au_rho_pib'));
fprintf(fid, '  %-20s = %+.16g   <- production alpha_pib\n',  'au_alpha_pib',  pval('au_alpha_pib'));
fprintf(fid, '  %-20s = %+.16g   <- production beta_pib_m\n', 'au_beta_pib_m', pval('au_beta_pib_m'));
fprintf(fid, '  %-20s = %+.16g   <- production pi_ss_au\n',   'au_piss_au',   pval('au_piss_au'));
fprintf(fid, '  %-20s = %+.16g   <- production omega_pib\n', 'au_pib_wq',    pval('au_pib_wq'));
fprintf(fid, '  %-20s = %+.16g   <- production b_ECM_pib\n', 'au_b_ecm_pib', pval('au_b_ecm_pib'));
fprintf(fid, '  UNITS: PERCENT throughout, NO bridge -- the AU_P_QDW_LEVEL family convention.\n');
fprintf(fid, '  CONTROL C-C1 (AU_P_IB_L satisfies its residual-free law; both series MOVE): PASS\n');
fprintf(fid, '    std(AU_PI_IB) = %.6e   range(AU_P_IB_L) = %.6e\n', pib_std, pibl_rng);
fprintf(fid, '  CONTROL C-C2 (alpha_pib == 0 AND b_ECM_pib ~= 0, BOTH directions of 6.1): PASS\n');
fprintf(fid, '    alpha_pib = %+.16g (the OMITTED leg is a true zero)\n', pprod('alpha_pib'));
fprintf(fid, '    b_ECM_pib = %+.16g (LIVE -- and now WRITTEN, not dropped)\n', pprod('b_ECM_pib'));
fprintf(fid, '\n  ⭐⭐⭐ STAGE A (2026-09-01): THE DROPPED ECM LEG IS PAID.\n');
fprintf(fid, '  b_ECM_pib*(p_IB_star_level(-1) - p_IB_level(-1)) is now IN the equation. Its target\n');
fprintf(fid, '  (au_pac.mod:2313) is omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level, and BOTH halves\n');
fprintf(fid, '  now exist: AU_P_M_L paid the import half at STAGE 8 ITEM E, and AU_P_QNM_L (STAGE A)\n');
fprintf(fid, '  pays the VA half off AU_PQ_NM, which PQ1 made endogenous.\n');
fprintf(fid, '  ⛔ THE ROW IS NOT CLEAN AND THIS IS THE HONEST STATEMENT OF IT: AU_P_IB_STAR_L is\n');
fprintf(fid, '  67.8%% the SUBSTITUTED VA deflator (DFD-IPD for a value-added price, ruled PERMANENT\n');
fprintf(fid, '  at §1.-245(7)), so the LEG is production''s but ONE OF ITS INPUTS IS NOT production''s\n');
fprintf(fid, '  OBJECT. Adjudicated in coverage_map_pin.txt, not decided here.\n');
fprintf(fid, '  ⚠ AND THE LEG CHANGES NO IRF TODAY: AU_PI_IB -> AU_P_IB_L -> AU_IBN_L is a\n');
fprintf(fid, '  REPORTING-ONLY chain, so 0 of 136 parity legs move. CONTROL A-C4 asserts the leg\n');
fprintf(fid, '  bites on the HISTORY (the equation changed); the legs say nothing downstream reads\n');
fprintf(fid, '  it. Those are DIFFERENT claims and conflating them is how a dead channel reads as a\n');
fprintf(fid, '  confirmed one -- the AU_TAU_GST_LIVE lesson, which this stage then paid AGAIN.\n');
fprintf(fid, '  CONTROL A-C2 (ECM gap EXACTLY 0 at the launch date; no invented constant): PASS\n');
fprintf(fid, '  CONTROL A-C3 (the ECM gap MOVES -- not Check J''s weightless class): range %.6e\n', ecm_rng);
fprintf(fid, '  CONTROL A-C4 (AU_PI_IB history CHANGES vs the no-ECM recomputation): max|d| %.6e\n', ecm_bite);
fprintf(fid, '  CONTROL A-C6 (all four written laws hold on history to 1e-12): PASS\n');
fprintf(fid, '  CONTROL A-C7 (all five STAGE A/PHASE B names are in the cherrypick list): PASS\n');
fprintf(fid, '\n  ⭐⭐⭐ PHASE B: THE FX LEVEL AND THE COMMODITY PRICE IN AUD (au_pac.mod:2622, :2648).\n');
fprintf(fid, '  au_pac.mod:2622 e_level       -> AU_E_L        (the PPP anchor is PORTED, not dropped)\n');
fprintf(fid, '  au_pac.mod:2648 pcm_aud_level -> AU_PCM_AUD_L  (residual-free identity)\n');
fprintf(fid, '  ROW RX1 (R409): au_lambda_ppp RETIRED -- AU_E_L moves with d(AU_S_GAP + AU_S_BAR) + d(AU_PQ_NM_CYC) - d(AU_PCM_F_L)\n');
fprintf(fid, '  CONTROL B-C1 (AU_PCM_AUD_L satisfies pcm_f_level + e_level to 1e-12): PASS\n');
fprintf(fid, '  CONTROL B-C2 (launch-date PPP disequilibrium EXACTLY 0): PASS  [%.3e]\n', ppp0);

% ---- PHASE C STEP 1: the import-price block. The PORTED tags below are what Check V reads;
% an untagged live parameter is a SILENT PORT by that guard's own definition.
fprintf(fid, '\n  ⭐⭐⭐ PHASE C STEP 1: PRODUCTION''S IMPORT-PRICE BLOCK (au_pac.mod:2660, :3039,\n');
fprintf(fid, '  :3042, :3046, :3049, :3052, :3060). SEVEN equations, and NO DATA IS TOUCHED --\n');
fprintf(fid, '  pi_m_ne and pi_m_e are fully MODEL-DETERMINED, so their histories are generated\n');
fprintf(fid, '  by the ported laws with res_AU_PI_M_NE / res_AU_PI_M_E identically zero (the\n');
fprintf(fid, '  res_AU_PI_IB idiom, this file''s own rule for exactly this case).\n');
fprintf(fid, '  ⚠ THE ROWS ARE SUBST/PARTIAL, NOT PORT, and the reason is production''s piQ:\n');
fprintf(fid, '  alpha_pm_ne = %.4f and alpha_pm_e = %.4f are BOTH NON-ZERO, so the leg cannot be\n', ...
        port_pmx.au_pmne_alpha, port_pmx.au_pme_alpha);
fprintf(fid, '  omitted on the alpha_pib = 0 precedent. It is written against the NARROWER of the\n');
fprintf(fid, '  AUSPAC''s two substitutes -- 100*diff(log(AU_PQ_NM)), non-mining VA inflation --\n');
fprintf(fid, '  rather than the standing CPI-for-VA one. Adjudicated in coverage_map_pin.txt.\n');
fprintf(fid, '  ⛔ THE LEVEL BASE IS NOT THE FAMILY DEFAULT: AU_P_M_NE_L / AU_P_M_E_L are seeded so\n');
fprintf(fid, '  each ECM disequilibrium is EXACTLY 0 at launch (ne %.3e, e %.3e), NOT at level 0.\n', ecm0_ne, ecm0_e);
fprintf(fid, '  PHASE B''s anchor error-corrects (AU_PCM_AUD_L - AU_PQ_NM_CYC) to AU_S_BAR rather\n');
fprintf(fid, '  than to zero, so a launch-zero seed would inject a CONSTANT into an ECM -- battery\n');
fprintf(fid, '  PHB1''s abort verbatim. CONTROL C1-C3 asserts it.\n');
for nm = {'au_pmne_rho','au_pmne_alpha','au_pmne_sr','au_pmne_ecm','au_pmne_w', ...
          'au_pme_rho','au_pme_alpha','au_pme_sr','au_pme_ecm','au_pme_w'}
    fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\n', ...
            nm{1}, pval(nm{1}));
end
fprintf(fid, '  CONTROL C1-C1 (AU_P_FUEL_AUD_L satisfies p_fuel_usd_level + e_level to 1e-12): PASS\n');
fprintf(fid, '  CONTROL C1-C2 (both level accumulators satisfy their own law on the FULL history): PASS\n');
fprintf(fid, '  CONTROL C1-C3 (launch-date ECM disequilibria EXACTLY 0): PASS  [ne %.3e, e %.3e]\n', ecm0_ne, ecm0_e);
fprintf(fid, '  CONTROL C1-C4 (all seven series MOVE -- inert-in-model is not flat): PASS\n');
fprintf(fid, '  CONTROL C1-C5 (the piQ substitute is PERCENT-class): PASS  [mean %.4f %%/q]\n', dpq_mean);
fprintf(fid, '  CONTROL C1-C6 (no new parameter name is a substring of any other): PASS\n');
fprintf(fid, '  CONTROL C1-C7 (all seven names are in the cherrypick list): PASS\n');
fprintf(fid, '  CONTROL C1-C8/C9 (every ported coefficient non-zero; both blend weights interior): PASS\n');
fprintf(fid, '  ⚠ %d quarter(s) are NON-EVALUABLE and are held NaN, not carried forward: AU_PQ_NM''s\n', npmx);
fprintf(fid, '  terminal quarter is NaN by construction. Check H compares history to the JOINT\n');
fprintf(fid, '  equation and a fabricated quarter has nothing to absorb it -- it caught exactly\n');
fprintf(fid, '  that on battery C1A''s first pass (indices 1 and 132), and the fix is in the\n');
fprintf(fid, '  construction, not in a pin.\n');
fprintf(fid, '  [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS STILL A FROZEN VAREXO. This family is\n');
fprintf(fid, '  INERT BY DESIGN so that STEP 2''s flip carries an exact attribution." The flip has LANDED:\n');
fprintf(fid, '  AU_PI_M = %.4f*AU_PI_M_NE + %.4f*AU_PI_M_E is LIVE (imports.mod, au_pac.mod:3056), composed here\n', pprod('w_m_ne'), pprod('w_m_e'));
fprintf(fid, '  upstream of its consumers; this family now drives the CPI, AU_P_M_L and AU_PI_IB.\n');

fprintf(fid, '\n=== STAGE 1: THE MINING VA DEFLATOR (au_pac.mod:2453, :2405) ===\n');
% ⚠ ONE TAGGED LINE PER NAME, AT 10 DECIMALS. Check V requires the provenance tag to be
% attached to the LIVE VALUE, and it reads pval() not the port struct -- a tag on a stale value
% is a stale claim, not a tag. ⛔ The first version of this block printed all three on ONE line
% at 4 decimals and Check V FAILED on two of them as "a SILENT PORT until tagged". The guard
% was right; this is STEP 1's own idiom, reused verbatim.
fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\n', 'au_pqm_rho', pval('au_pqm_rho'));
for nmq = {'au_pqm_alpha0', 'au_pqm_alpha1'}   % ROW SP.H2b2 (R290): the live value and its tag
    fprintf(fid, '  %-24s = %+.10f   %s\n', nmq{1}, pval(nmq{1}), h2b2_tag);
end
fprintf(fid, '%s\n', co5_rep{:});   % ROW CO5 (programme CO): the accounting restriction, beside the unrestricted estimate
fprintf(fid, '  ⭐⭐⭐ WHY: §1.-270 measured that AUSPAC''s MISSING ToT IMPACT IMPULSE is exactly\n');
fprintf(fid, '  this object. Production''s pi_Q_m reads eps_tot_perm DIRECTLY and contemporaneously\n');
fprintf(fid, '  ("a permanent ToT shift durably lifts the mining VA deflator", its own comment), and\n');
fprintf(fid, '  AUSPAC had NO mining VA deflator at all -- so a commodity boom reached its price\n');
fprintf(fid, '  system only through the exchange rate. Certified piQ spikes +1.1888 %%/q @Q1 against\n');
fprintf(fid, '  AUSPAC''s non-mining substitute at -0.0223.\n');
fprintf(fid, '  ⛔ INERT BY CONSTRUCTION: nothing reads either object. The consumer is pQ_level ->\n');
fprintf(fid, '  piQ, which needs four ENDOGENOUS VA-share equations and collides with the standing\n');
fprintf(fid, '  pQ_level -> AU_PQ SUBST ruling. §1.-251''s idiom, as PHASE C STEP 1 used it.\n');
fprintf(fid, '  ⛔ AND IT IS JUSTIFIED ON FIDELITY, NOT ON FIXING THE CPI LEG: §1.-270(6) states\n');
fprintf(fid, '  that production''s CPI Q1 spike is NOT traced to this chain. Do not claim it.\n');
fprintf(fid, '  TWO BRIDGES, both this repo''s own existing idiom:\n');
fprintf(fid, '    [1] eps_tot_perm == AU_PCOM_BAR - AU_PCOM_BAR(-1), an IDENTITY (mining.m:241-245),\n');
fprintf(fid, '        forced by the container forbidding one residual in two equations.\n');
fprintf(fid, '    [2] 100* on the commodity terms: AU_DPCOM/AU_PCOM_BAR are FRACTION, production''s\n');
fprintf(fid, '        dln_pcom/pcom_bar are PERCENT (mining.m:248-250). AU_E_L takes NO bridge.\n');
fprintf(fid, '  ⚠⚠ belief_core_decl.inc:38 annotates AU_DPCOM as "percent" -- that names PRODUCTION''s\n');
fprintf(fid, '  class, NOT AUSPAC''s. Measured sd = %.4f (percent would be ~100x that). Building\n', std(dp_fin));
fprintf(fid, '  from that annotation without the 100* bridge is a 100x error; MQ-C5 guards it.\n');
fprintf(fid, '  ⭐ SEEDED AT ZERO, not at AU_PIBAR: pi_Q_m carries NO pibar anchor, so its steady\n');
fprintf(fid, '  state is 0. And AU_P_QM_L carries NO (-AU_PIBAR + au_piss_au) offset, because\n');
fprintf(fid, '  au_pac.mod:2405 does not -- adding the family''s usual one would inject a drift.\n');
fprintf(fid, '  CONTROL MQ-C1 (AU_PI_Q_M satisfies its own law, FULL series): PASS\n');
fprintf(fid, '  CONTROL MQ-C2 (AU_P_QM_L satisfies its accumulator law, FULL series): PASS\n');
fprintf(fid, '  CONTROL MQ-C3 (both series MOVE -- inert is not flat): PASS\n');
fprintf(fid, '  CONTROL MQ-C4 (Check D, both ways, incl. the new names against EACH OTHER): PASS\n');
fprintf(fid, '    ⚠ production''s OWN alpha_pQm is a SUBSTRING of alpha_pQm1 -- renamed, not pinned.\n');
fprintf(fid, '  CONTROL MQ-C5 (AU_DPCOM is FRACTION): PASS  [sd %.4f]\n', std(dp_fin));
fprintf(fid, '  CONTROL MQ-C6 (the eps_tot_perm identity reproduces): PASS\n');
fprintf(fid, '  CONTROL MQ-C8 (all three ported coefficients NON-ZERO in production): PASS\n');
fprintf(fid, '  ⚠ %d quarter(s) non-evaluable and held NaN, not carried forward (§8.4).\n', nqm);

fprintf(fid, '\n=== STAGE 2: THE CPI''s FOOD AND ENERGY COMPONENTS (au_pac.mod:2653/:3290-:3312) ===\n');
for nmef = {'au_en_omega','au_en_rho','au_en_ecm','au_food_omega','au_food_rho','au_food_ecm'}
    eftag = 'PORTED from model_object.json via pprod (asserted 1e-12)';
    if strcmp(nmef{1}, 'au_food_omega'), eftag = 'IMPOSED 0 -- RULED by the principal (ROW DP3, R140, register 1.-682; production omega_food kept; Check A lock)'; end
    fprintf(fid, '  %-24s = %+.10f   %s\n', nmef{1}, pval(nmef{1}), eftag);
end
fprintf(fid, '  ⭐⭐⭐ WHY: §1.-272 decomposed the certified cpi_inflation_qtr_pp leg on a PRODUCTION\n');
fprintf(fid, '  run (residual ~1e-17). That leg is pi_au, a FOUR-COMPONENT aggregate, and its ENTIRE\n');
fprintf(fid, '  +0.1965 Q1 spike is FOOD (+0.1055) and ENERGY (+0.1335) against CORE at -0.0424.\n');
fprintf(fid, '  ⭐ AND pi_au_core IS pi_c -- the equation THIS BLOCK''s AU_CPI already models, both\n');
fprintf(fid, '  -0.0610 at Q1. ⇒ THE AUSPAC IS NOT WRONG-SIGNED ON THE OBJECT IT MODELS; it had no\n');
fprintf(fid, '  food or energy component at all, and the parity leg has been comparing a CORE-shaped\n');
fprintf(fid, '  CPI against production''s HEADLINE. That is what these seven equations start to fix.\n');
fprintf(fid, '  ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD. [superseded] NL7-F2 2026-09-27: both now read by AU_PI_AU. The aggregate\n');
fprintf(fid, '  pi_au and the AU_PQ repoint are STAGE 3. §1.-251''s idiom.\n');
fprintf(fid, '  ⛔ AND IT DOES NOT PROMISE THE MAGNITUDE: even STAGE 3 only makes the OBJECTS MATCH.\n');
fprintf(fid, '  The components carry their own coefficients and AU_P_QNM_L stays a ruled SUBST.\n');
fprintf(fid, '  ⛔⛔ TWO LEGS DELIBERATELY OMITTED, BOTH STRUCTURAL ZEROS: production''s\n');
fprintf(fid, '  delta_energy_pcom and delta_food_pcom BOTH SHIP 0 (its own comment says so), so the\n');
fprintf(fid, '  pcom pass-through leg is written OUT rather than carried as a dead channel wearing a\n');
fprintf(fid, '  live leg''s name (trap 11, the alpha_pib = 0 precedent). EF-C6 asserts both.\n');
fprintf(fid, '  ⭐⭐ TWO SEEDING DECISIONS, BOTH THE OPPOSITE OF STAGE 1''s, AND BOTH CHECKED:\n');
fprintf(fid, '    the RATES seed at AU_PIBAR (production writes pibar + rho*(x(-1)-pibar), so the\n');
fprintf(fid, '    rest point IS pibar) where AU_PI_Q_M seeds at 0 (no pibar anchor); and the LEVELS\n');
fprintf(fid, '    take ECM-ZERO-AT-LAUNCH where AU_P_QM_L is launch-zero (it carries no ECM).\n');
fprintf(fid, '    ⇒ THE FAMILY HAS NO DEFAULT; each equation''s own algebra decides.\n');
fprintf(fid, '  CONTROL EF-C1 (AU_P_OIL_AUD_L satisfies its identity, FULL series): PASS\n');
fprintf(fid, '  CONTROL EF-C2 (both star levels satisfy their blends): PASS\n');
fprintf(fid, '  CONTROL EF-C3 (all four laws re-derived on the FULL history): PASS\n');
fprintf(fid, '  CONTROL EF-C4 (launch-date ECM disequilibria EXACTLY 0): PASS  [en %.3e, food %.3e]\n', ef4a, ef4b);
fprintf(fid, '  CONTROL EF-C5 (every level input is PERCENT-class, so NO bridge is correct): PASS\n');
fprintf(fid, '  CONTROL EF-C6 (delta_*_pcom still 0; every carried leg non-zero): PASS\n');
fprintf(fid, '  CONTROL EF-C7 (Check D, both ways, incl. the six against each other): PASS\n');
fprintf(fid, '  CONTROL EF-C9 (all seven series MOVE -- inert is not flat): PASS\n');
fprintf(fid, '  ⚠ %d quarter(s) non-evaluable and held NaN, not carried forward (§8.4).\n', nef);

fprintf(fid, '\n=== STAGE 3a: THE pi_au AGGREGATE (au_pac.mod:3063, :3314, :2293) ===\n');
for nmag = {'au_cpi_w_food','au_cpi_w_en','au_cpi_w_rent'}
    fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\n', ...
            nmag{1}, pval(nmag{1}));
end
fprintf(fid, '  %-24s = %+.10f   DERIVED as (1 - the three), production''s own form\n', ...
        'core weight', ag_core_w);
fprintf(fid, '  ⛔ PURELY ADDITIVE AND THEREFORE INERT: AU_CPI is NOT touched, so nothing live [superseded] NL7-F2 2026-09-27, STAGE 3b: AU_CPI/AU_PQ now reads AU_PI_AU.\n');
fprintf(fid, '  reads AU_PI_C, AU_PI_AU_CORE or AU_PI_AU. STAGE 3b is the ONE-LINE repoint that\n');
fprintf(fid, '  makes AU_PQ read AU_PI_AU, and it carries the entire attribution.\n');
fprintf(fid, '  ⛔⛔ AU_PI_C IS NOT A PURE RENAME OF AU_CPI''s RHS, AND THE DIFFERENCE IS A SECOND\n');
fprintf(fid, '  OBJECT MISMATCH: AU_CPI writes its AR term as au_pc_rho*diff(log(AU_PQ(-1))) --\n');
fprintf(fid, '  LAGGED HEADLINE -- where production''s pi_c writes rho_pc*pi_c(-1), LAGGED CORE.\n');
fprintf(fid, '  AU_PI_C uses AU_PI_C(-1). The repair changes NO leg here because AU_PI_C is inert;\n');
fprintf(fid, '  it lands with 3b, whose attribution therefore names BOTH repairs, not one.\n');
fprintf(fid, '  [superseded 2026-09-21, ROW N3.3 §1.-494: the leg is now PRESENT, launch-normalised] THE b_ECM_pc CPI-LEVEL LEG IS DELIBERATELY ABSENT: §1.-268 built it, measured it\n');
fprintf(fid, '  and REVERTED on kill clause 3. AU_PI_C reproduces THE AUSPAC''S EXISTING LAW, so this\n');
fprintf(fid, '  is a restructure and not a re-litigation. The pi_c row stays PARTIAL, leg named.\n');
fprintf(fid, '  CONTROL AG-C1 (AU_PI_C satisfies its own law, FULL series): PASS\n');
fprintf(fid, '  CONTROL AG-C2 (AU_PI_AU_CORE == AU_PI_C + res_AU_PI_AU_CORE to 1e-12; ROW SP.DN6, [superseded 2026-10-27] AU_PI_AU_CORE == AU_PI_C): PASS\n');
fprintf(fid, '  CONTROL AG-C3 (AU_PI_AU equals its own weighted sum): PASS\n');
fprintf(fid, '  CONTROL AG-C4 (the FOUR weights sum to EXACTLY 1): PASS  [%.16g]\n', ag_sum);
fprintf(fid, '  CONTROL AG-C5 (both declared residuals identically ZERO on history): PASS\n');
fprintf(fid, '  CONTROL AG-C6 (Check D, both directions): PASS\n');
fprintf(fid, '  CONTROL AG-C8 (all three series MOVE): PASS\n');
fprintf(fid, '  ⭐⭐ CONTROL AG-C9 (AU_CPI is STILL unrepointed -- the INERTNESS claim, ASSERTED):\n');
fprintf(fid, '  PASS. This is what makes "0 legs moved" a PREDICTION rather than a hope, and on an\n');
fprintf(fid, '  inert stage that result is byte-identical to a dropped cherrypick (§8.1).\n');
fprintf(fid, '  ⚠ %d quarter(s) non-evaluable and held NaN, not carried forward (§8.4).\n', nag);
fprintf(fid, '  CONTROL B-C3 (the PPP anchor MOVES): range %.6e\n', ppp_rng);
fprintf(fid, '  CONTROL B-C4: RETIRED (ROW RX1)\n');
fprintf(fid, '  CONTROL B-C5 (AU_S_BAR is on the au_pcom_norm base): PASS\n');
fprintf(fid, '    ⚠ REPORTED not asserted -- the anchor''s SAMPLE MEAN: %+.6f\n', ppp_mean);
fprintf(fid, '    Launch-zero is the base chosen; a mean-zero base is the alternative and this\n');
fprintf(fid, '    number is what would decide between them.\n');
fprintf(fid, '  ⛔ NOTHING LIVE READS EITHER OBJECT YET -- production''s readers (pQ_level_nm''s\n');
fprintf(fid, '  theta_rer leg, ln_x_eq, the trade-price family) are unported. Expect 0 of 136\n');
fprintf(fid, '  legs to move; that is a claim about READERS, and it is only meaningful because\n');
fprintf(fid, '  the dimension triple and Check S say the equations ARE in the joint model.\n');
fprintf(fid, '  ⛔ THE OMITTED LEG IS A DIFFERENT THING: alpha_pib*piQ at alpha_pib = 0. AUSPAC\n');
fprintf(fid, '  has no piQ NAME (AU_PI_GAP + AU_PIBAR is a CPI-for-VA SUBSTITUTION), so writing it\n');
fprintf(fid, '  would import a SUBST for zero numerical content -- the AU_YHAT_DW_GAP/psi_dw\n');
fprintf(fid, '  precedent. au_alpha_pib is still READ, in the intercept weight.\n');
fprintf(fid, '  [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS FROZEN (varexo in the joint model), so\n');
fprintf(fid, '  AU_PI_IB moves only on its own residual." AU_PI_M is now the live composite; AU_PI_IB moves\n');
fprintf(fid, '  on it through au_beta_pib_m as production''s pi_ib (:3067) does.\n');
fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads either object -- AU_P_IB_L''s only production [superseded] NL7-F2 2026-09-27: AU_P_IB_L now has readers (AU_IBN_L, AU_RP_K, AU_EN_IB, AU_PI_IB) -- the ECM leg is written, not dropped.\n');
fprintf(fid, '  reader IS the dropped ECM leg -- so this pair shares item D''s prediction that 0 of\n');
fprintf(fid, '  136 parity legs move.\n');

fprintf(fid, '\n=== M6 STAGE 8 ITEM E: THE TWO REMAINING PRICE-LEVEL ACCUMULATORS ===\n');
fprintf(fid, '  au_pac.mod:2302 def_p_M_level -> AU_P_M_L     (PORT)\n');
fprintf(fid, '  au_pac.mod:2614 ln_P_star     -> AU_P_STAR_L  (PORT)\n');
fprintf(fid, '  NO NEW PARAMETER: both reuse au_piss_au, ported for ITEM C above.\n');
fprintf(fid, '  CONTROL E-C6 (both satisfy their residual-free laws; both ACCUMULATE): PASS\n');
fprintf(fid, '    range(AU_P_M_L) = %.6e   range(AU_P_STAR_L) = %.6e\n', pml_rng, psl_rng);
fprintf(fid, '  ⚠ THE TWO SIGNS ARE OPPOSITE AND IT IS PRODUCTION''S ARITHMETIC: E1 carries\n');
fprintf(fid, '  (inflation - target) + pi_ss like every other level in this family, E2 carries\n');
fprintf(fid, '  (target - pi_ss). Checked separately against their own written laws, because one\n');
fprintf(fid, '  control assuming a shared form would hide a sign error in whichever it got wrong.\n');
fprintf(fid, '  ⭐ AU_P_M_L PAID HALF OF ITEM C''s ECM DEBT; STAGE A (2026-09-01) PAID THE REST.\n');
fprintf(fid, '  p_IB_star_level (au_pac.mod:2313) is omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level.\n');
fprintf(fid, '  This item built the import half; AU_P_QNM_L built the VA half off AU_PQ_NM, and\n');
fprintf(fid, '  AU_P_IB_STAR_L composes them. ⛔ [The sentence that stood here -- "writing the rest\n');
fprintf(fid, '  would substitute AU_PQ (a CPI) at omega_pib = 0.678, which is a modelling decision\n');
fprintf(fid, '  and not a port" -- was RIGHT when written and is now MOOT ON ITS OWN TERMS: the\n');
fprintf(fid, '  substitute is NOT a CPI, it is AU_PQ_NM, ruled for this purpose at §1.-245(7).]\n');
fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads either. [superseded] NL7-F2 2026-09-27: AU_P_STAR_L now has 21 cross-block readers. AU_P_STAR_L will stay that way --\n');
fprintf(fid, '  its only production reader ln_P (:2616) needs pQ_level, which is SUBST.\n');

fprintf(fid, '\n=== T9 TRANCHE 2 [F]: THE TWO NOMINAL EXPENDITURE LEVELS ===\n');
fprintf(fid, '  au_pac.mod:2912 ln_MN  -> AU_MN_L   (PORT)\n');
fprintf(fid, '  au_pac.mod:2917 ln_IBN -> AU_IBN_L  (PORT)\n');
fprintf(fid, '  NO NEW PARAMETER. The deflators are built above; the real levels are dbase series\n');
fprintf(fid, '  (AU_M build_dbase.m:307, AU_IB :890), so both are cold-safe here.\n');
fprintf(fid, '  CONTROL T9B-C1 (the GROWTH decomposition, LEVEL-BASE INVARIANT: max|diff| = %.3e,\n', t9b_c1);
fprintf(fid, '                  wall 1e-12 -- see prices.m for why it is not EXACT 0)   : PASS\n');
fprintf(fid, '  CONTROL T9B-C3 (the percent->log /100 bridge is VISIBLE in prices.mod, asserted\n');
fprintf(fid, '                  STRUCTURALLY by regexp over code lines, not by its number) : PASS\n');
fprintf(fid, '  std(AU_MN_L) = %.6e   std(AU_IBN_L) = %.6e   (floor 1e-4)\n', t9b_mnstd, t9b_ibnstd);
fprintf(fid, '  ⚠ THE LEVEL BASE IS THE AUSPAC''S, NOT PRODUCTION''S, AND NO CONSTANT IS INVENTED.\n');
fprintf(fid, '  AU_M / AU_IB are ACTUAL levels in $bn where production''s ln_m_level / ln_IB are\n');
fprintf(fid, '  deviation accumulators (both adjudicated DDFORM), so these rows carry AUSPAC''s\n');
fprintf(fid, '  base and their FIRST DIFFERENCE is production''s exactly -- which is why C1 tests\n');
fprintf(fid, '  the growth and std() is only a floor.\n');
fprintf(fid, '  [superseded 2026-09-03, ladder row 2.6: the next three lines were TRUE when written and are\n');
fprintf(fid, '  FALSE since rows 2.3a/2.4a (AU_P_C_L, AU_P_IH_L, AU_P_X_L) and T13 (AU_P_QG_L / AU_GN_L);\n');
fprintf(fid, '  ln_XN / ln_CN / ln_IHN LAND in the ROW 2.6 section below. Only ln_YEN cannot follow.]\n');
fprintf(fid, '  ⛔ PORTED UNWIRED. Their five overlay siblings (ln_YEN/XN/CN/IHN/GN) CANNOT follow:\n');
fprintf(fid, '  p_C_level / p_X_level / p_IH_level / p_Qg_level have no auspac counterpart, because\n');
fprintf(fid, '  AUSPAC carries no pi_c / pi_x / pi_ih / pi_g.\n');

fprintf(fid, '\n=== LADDER ROW 2.6 (§1.-300): THREE NOMINAL LEVELS [F3]-[F5] + THE TRADABLES PAIR [T] -- PORTED, READ from model_object.json ===\n');
fprintf(fid, '  au_pac.mod:2910 ln_XN         -> AU_XN_L           (PORT)\n');
fprintf(fid, '  au_pac.mod:2915 ln_CN         -> AU_CN_L           (PORT)\n');
fprintf(fid, '  au_pac.mod:2919 ln_IHN        -> AU_IHN_L          (PORT)\n');
fprintf(fid, '  au_pac.mod:3319 pi_au_trad    -> AU_PI_AU_TRAD     (PORT)\n');
fprintf(fid, '  au_pac.mod:3322 pi_au_nontrad -> AU_PI_AU_NONTRAD  (PORT)\n');
for nmr = {'au_delta_trad_pm','au_delta_trad_pcom','au_delta_trad_s','au_cpi_trad_w'}
    fprintf(fid, '  %-24s = %+.10f   PORTED from model_object.json via pprod (asserted 1e-12)\n', ...
            nmr{1}, pval(nmr{1}));
end
fprintf(fid, '  [F3]-[F5]: NO NEW PARAMETER; the ln_MN/ln_IBN/ln_GN idiom on deflators rows 2.3a/2.4a built.\n');
fprintf(fid, '  CONTROL R26-C1 (GROWTH decomposition, LEVEL-BASE INVARIANT, all three: max %.3e, wall 1e-12) : PASS\n', r26_c1);
fprintf(fid, '  CONTROL R26-C3 (the percent->log /100 bridge VISIBLE in prices.mod, structurally, x3)   : PASS\n');
fprintf(fid, '  CONTROL R26-C2 (w*trad + (1-w)*nontrad == AU_PI_AU on every evaluable date: max %.3e)  : PASS\n', r26_c2);
fprintf(fid, '  CONTROL R26-C4 (100*AU_DPCOM PRESENT in [T1]; NO multiplier on AU_S_GAP -- production''s\n');
fprintf(fid, '                  x100 on a FRACTION s_gap VANISHES on AUSPAC''s PERCENT AU_S_GAP)         : PASS\n');
fprintf(fid, '  CONTROL R26-C5 (Check D both directions over the live list, four names)              : PASS\n');
fprintf(fid, '  CONTROL R26-C7 (four constants READ, asserted 1e-12; delta_trad_s and _pcom NON-ZERO)   : PASS\n');
fprintf(fid, '  std(AU_PI_AU_TRAD) = %.6e   std(AU_PI_AU_NONTRAD) = %.6e   (floor 1e-4); %d NaN quarter(s), held NaN (§8.4)\n', r26_tradstd, r26_nontradstd, r26_nnan);
fprintf(fid, '  ⛔ ALL FIVE PORTED UNWIRED: nothing in AUSPAC reads any of them, and all five are\n');
fprintf(fid, '  REPORTING-ONLY in production too. The prediction they share is 0 of 145 legs (trap 25).\n');
fprintf(fid, '  ⚠ AU_CN_L (nominal consumption) sits one suffix from AU_CN_GAP (the CHINA IP gap): trap 42.\n');

fprintf(fid, '\n=== T13 [G]: THE GOVERNMENT-DEFLATOR CASCADE ===\n');
fprintf(fid, '  au_pac.mod:2452 pi_w_nmk   -> AU_PI_W_NMK  (PORT)\n');
fprintf(fid, '  au_pac.mod:2449 pi_w_m     -> AU_PI_W_M    (PORT, T15 -- the MINING sibling)\n');
fprintf(fid, '  au_pac.mod:3107 pi_g       -> AU_PI_G      (PORT)\n');
fprintf(fid, '  au_pac.mod:2117 p_Qg_level -> AU_P_QG_L    (PORT)\n');
fprintf(fid, '  au_pac.mod:2921 ln_GN      -> AU_GN_L      (PORT)\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17), every one READ from production via pprod:\n');
for g13k = 1:size(g13p,1)
    fprintf(fid, '  %-16s = %+.16g   <- production %s\n', g13p{g13k,1}, pval(g13p{g13k,1}), g13p{g13k,2});
end
fprintf(fid, '  CONTROL T13-C1 (every row satisfies its OWN written law: max %.3e, wall 1e-12;\n', g13c1);
fprintf(fid, '                  row 4 by the level-base-invariant GROWTH decomposition, and NOT\n');
fprintf(fid, '                  asserted == 0 because it runs through log() and a divide)  : PASS\n');
fprintf(fid, '  CONTROL T13-C2 (BOTH bridges present STRUCTURALLY, by regexp over code lines:\n');
fprintf(fid, '                  the x100 on diff(log(AU_W)) in [G1], the /100 in [G4])      : PASS\n');
fprintf(fid, '  CONTROL T13-C3 (the four constants equal production to 1e-12: worst %.1e)   : PASS\n', g13worst);
fprintf(fid, '  CONTROL T13-C3b (production rho_pg and prod_pub are EXACTLY zero -- a RESTRICTION,\n');
fprintf(fid, '                   not a threshold, so it FIRES the day either moves)         : PASS\n');
fprintf(fid, '  CONTROL T13-C4 (res_AU_PI_W_NMK = the SP.DN5 public-WPI overlay residual; res_AU_PI_G = the SP.H2b overlay): PASS   [superseded 2026-10-27] res_AU_PI_W_NMK EXACTLY zero\n');
fprintf(fid, '  CONTROL T15-C1 (AU_PI_W_M satisfies its own law: %.1e)                      : PASS\n', g15c1);
fprintf(fid, '  CONTROL T15-C2 (BOTH x100 bridges in [G5] present structurally -- the wage one\n');
fprintf(fid, '                  and PRODUCTION''S OWN on the capex leg)                      : PASS\n');
fprintf(fid, '  CONTROL T15-C5 (the capex leg is NOT too small to see: it carries %.4e of\n', g15_share);
fprintf(fid, '                  AU_PI_W_M''s variation, floor 1e-3 -- MEASURED, not assumed) : PASS\n');
fprintf(fid, '  ⚠ pi_w_m IS READ BY NOTHING IN PRODUCTION (au_pac.mod:2450, "additive; aggregate\n');
fprintf(fid, '  pi_w never recomposed"), so it is PORTED UNWIRED here BECAUSE IT IS UNWIRED THERE.\n');
fprintf(fid, '  std = %.4e %.4e %.4e %.4e ; range(AU_P_QG_L) = %.4e\n', ...
        g13std(1), g13std(2), g13std(3), g13std(4), g13rng);
fprintf(fid, '  ⛔⛔ TWO UNIT BRIDGES IN OPPOSITE DIRECTIONS IN ONE CHAIN. production''s pi_w /\n');
fprintf(fid, '  pi_w_nmk / pi_g / pibar_au / pi_ss_au / p_Qg_level are ALL PERCENT, so [G2] and\n');
fprintf(fid, '  [G3] carry no bridge at all -- but AUSPAC has NO VARIABLE HOLDING pi_w (AU_W is\n');
fprintf(fid, '  the wage LEVEL, wages.mod:49), so [G1] needs a visible x100 and [G4] the usual\n');
fprintf(fid, '  /100. The x100 is not a new pattern here: AU_PIW_LIVE already writes one.\n');
fprintf(fid, '  ⚠⚠ DISCLOSED: pi_w_nmk and pi_g are LIVE in production and this chain sits on a\n');
fprintf(fid, '  wage host the coverage pin adjudicates PARTIAL. In the AUSPAC it is PORTED UNWIRED [superseded] NL7-F2 2026-09-27: 3 of 4 now read, AU_GN_L alone unread.\n');
fprintf(fid, '  -- nothing reads any of the four -- [superseded] NL7-F2 2026-09-27: AU_PI_W_NMK/AU_PI_G/AU_P_QG_L now read; only AU_GN_L unread -- which is the tranche''s own prediction, not a\n');
fprintf(fid, '  claim that the partiality does not matter.\n');
fprintf(fid, '  ⛔ au_rho_pg and au_prod_pub are ZERO and are WRITTEN OUT, not folded away\n');
fprintf(fid, '  (trap 11), so the equations keep production''s shape and T13-C3b can fire.\n');

fprintf(fid, '\nPRICES BLOCK: PORTED\n');
% ⭑⭑⭑ PQ1 — THE PROVENANCE BLOCK FOR THE CPI LAW. Check V FAILED on the first pass with all
% five of these listed as SILENT PORTS ("LIVE parameter with NO provenance tag in any block
% report"), which is §1.-176's lesson and this block's own recorded history — the AU_TAU_GST
% constants were caught the same way. A parameter that reaches the joint model without a tagged
% provenance line is indistinguishable from one somebody typed.
fprintf(fid, '\n=== STAGE PQ1: production''s pi_c law (au_pac.mod:3063) — PORTED, READ not typed ===\n');
fprintf(fid, '  %-24s = %+.10f   <- production rho_pc\n',       'au_pc_rho',   pval('au_pc_rho'));
fprintf(fid, '  %-24s = %+.10f   <- production omega_pc\n',     'au_pc_omega', pval('au_pc_omega'));
fprintf(fid, '  %-24s = %+.10f   <- production w_c_nm_core\n',  'au_pc_w_nm',  pval('au_pc_w_nm'));
fprintf(fid, '  %-24s = %+.10f   <- production w_c_nmk_core\n', 'au_pc_w_nmk', pval('au_pc_w_nmk'));
fprintf(fid, '  %-24s = %+.10f   <- production alpha_GST (history copies of the superseded law only since ROW GST: the joint law reads au_gstpt_sr and au_gstpt_lr)\n',    'au_pc_gst',   pval('au_pc_gst'));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (R381, register 1.-1079: the HFCE IPD history ex-2020-21, t 6.36; pc_hfce_tier0.m)\n', 'au_pc_en', pval('au_pc_en'));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (R381, register 1.-1079: the HFCE IPD history ex-2020-21, t 3.27; pc_hfce_tier0.m)\n', 'au_pc_food', pval('au_pc_food'));
fprintf(fid, '  worst |auspac - production| = %.3e  (CONTROL PQ1-E, threshold 1e-3 relative)\n', ...
        max([abs(pval('au_pc_rho')-pprod('rho_pc')), abs(pval('au_pc_omega')-pprod('omega_pc')), ...
             abs(pval('au_pc_w_nm')-pprod('w_c_nm_core')), abs(pval('au_pc_w_nmk')-pprod('w_c_nmk_core')), ...
             abs(pval('au_pc_gst')-pprod('alpha_GST'))]));
fprintf(fid, '  ⛔ THE AUSPAC-SIDE SPELLING IS au_pc_* AND NOT production''s, because CHECK D FAILED:\n');
fprintf(fid, '  au_rho_pc sits inside the existing au_rho_pcom, and au_w_c_nm_core/au_w_c_nmk_core\n');
fprintf(fid, '  contain the existing au_w_c. Renamed rather than pinned — the pin is for collisions\n');
fprintf(fid, '  that CANNOT be avoided, and these can.\n');
fprintf(fid, '  [superseded 2026-09-21, ROW N3.3 §1.-494: the leg is now PRESENT, on the composite AU_P_M_L this equation''s own rate law reads] THE DROPPED LEG: b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)). p_C_star_level\n');
fprintf(fid, '  (au_pac.mod:2306) is (1-omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level, and AUSPAC''s\n');
fprintf(fid, '  AU_P_M_L is production''s p_M_level (:2302, the COMPOSITE pi_m), a DIFFERENT object\n');
fprintf(fid, '  from p_M_ne_level (:3059, the NON-ENERGY rate). Substituting a composite into a LEVEL\n');
fprintf(fid, '  ANCHOR is the mining-pcom_gap class, so the leg is DROPPED and pi_c lands PARTIAL.\n');
fprintf(fid, '  b_ECM_pc = %+.4f is NOT zero, so this is a real debt (§6.1''s INVERSE error class).\n', pprod('b_ECM_pc'));
fprintf(fid, '  [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS A FROZEN VAREXO, so au_pc_omega = %.4f —\n', pval('au_pc_omega'));
fprintf(fid, '  %.2f %%%% of the CPI''s core weight — CANNOT MOVE ON ANY SHOCK ... PRE-REGISTERED as P3''s\n', 100*pval('au_pc_omega'));
fprintf(fid, '  mechanism." That cost is CLOSED: the composite is live and the import leg moves.\n');
fprintf(fid, '\n=== LADDER ROW 2.1: THE COMPOSITE AU_PI_M + THE theta_rer FOLD (2026-09-03) ===\n');
fprintf(fid, '  prereg research/ecb_ladder_2026-09-02/PREREG_2_1_PI_M_THETA_RER_JOINT.md\n');
fprintf(fid, '  C2-C8 STAGE A launch index unchanged: %d == %d : PASS\n', i0c, i0c_ret);
fprintf(fid, '  composite first finite quarter i0n = %d (1-based); pib/pibl/pml seeded there, AU_P_IB_L ECM-zero-at-launch\n', i0n);
fprintf(fid, '  C2-C1 identity max |diff| %.3e over %d quarters; C2-C2 w_m_ne + w_m_e = %.15g; C2-C3'' PASS; C2-C9 PASS\n', ...
        max(abs(c21)), numel(c21), pprod('w_m_ne') + pprod('w_m_e'));
fprintf(fid, '  C2-C4 BEFORE (retired belief-law AU_PI_M) vs AFTER (composite): corr %+.4f, mean|diff| %.4f %%%%/q, max|diff| %.4f %%%%/q\n', ...
        c24_corr, c24_mad, c24_max);
fprintf(fid, '  C2-C4 tail means, REPORTED NOT ASSERTED (§A4 -- the +0.6456 was a w=20 window):\n');
for k24 = 1:numel(c24_w)
    fprintf(fid, '        last %2d q : composite %+.4f   retired %+.4f   (pi_ss_au %.4f)\n', c24_w(k24), c24_tail(k24), c24_tret(k24), port_pib.au_piss_au);
end
fprintf(fid, '  CR-1 fold residual-free PASS; CR-2 AU_RER_PQ_GAP range %.4f, contribution au_pq_rer*range = %.4e /q (NOT inert)\n', rer_rng, rer_contrib);
fprintf(fid, '  CR-3 theta_rer = %.4f nonzero PASS; CR-4 au_pq_rer substring-free in this block, theta_rer_com = %.4f distinct PASS\n', pprod('theta_rer'), pprod('theta_rer_com'));
fprintf(fid, '  ROW AU2.B1 (2026-11-15): au_pq_rer = theta_rer %.4f x au_ecm_pac_pq %.4f / b0_pQ %.4f = %.10f; its long-run effect au_pq_rer/au_ecm_pac_pq = %.4f equals the reference''s theta_rer/b0_pQ = %.4f. NOT estimated here: no regression in this block reads AU_RER_PQ_EQ or AU_RER_PQ_GAP, and the conditional NLS holds the loading fixed.\n', ...
        pprod('theta_rer'), port_host.au_ecm_pac_pq, pprod('b0_pQ'), port_new.au_pq_rer, port_new.au_pq_rer/port_host.au_ecm_pac_pq, pprod('theta_rer')/pprod('b0_pQ'));
fprintf(fid, '  ⛔ NOT IN SCOPE, DISCLOSED: AU_PI_C / AU_CPI still read the COMPOSITE where production''s pi_c reads pi_m_ne\n');
fprintf(fid, '  (driver §3.5; §1.-268 measured it must not land alone). AU_CPI still reads diff(log(AU_PQ(-1))), not AU_PI_AU (row 2.2).\n');

fclose(fid);

% ======================================================================
% ======================================================================
% ⭑⭑⭑ PQ1 — THE CPI LAW'S RESIDUAL HISTORY, BUILT FROM THE LAW ITSELF.
% Built here rather than left to calibrateresiduals so that (a) the block's dbase carries the
% name, (b) the residual is REPRODUCIBLE from the written equation rather than from a solver, and
% (c) its MEAN is reportable — that mean is PREREG prediction P4 and it is the number that decides
% whether res_AU_PQ_C must be carried in projection at all.
% ⚠ FRACTION THROUGHOUT, matching the .mod exactly: the two log-difference legs are fraction
% already and the three PERCENT inputs each carry their own visible /100. If this construction and
% the equation ever disagree on a bridge, CONTROL PQ1-F below is what says so.
pcq   = [NaN; diff(log(dbase.AU_PQ.data))];       % CPI inflation, FRACTION per quarter
% ⭑⭑⭑ LADDER ROW 2.2 / STAGE 3b (2026-09-03): the law is diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C,
% so the residual is the CPI's log difference minus production's HEADLINE aggregate (PERCENT -> /100).
% [superseded] rhs_c was the pi_c-shaped RHS (au_pc_rho on the lagged headline, the VA/govt/import
% legs and the GST leg, each /100); that law lives on as AU_PI_C, built above, whose residual is zero
% on history by construction -- so res_AU_PQ_C now carries ONLY the wedge between the data CPI and
% the ported aggregate (food, energy, rent components included).
rhs_c = dbase.AU_PI_AU.data/100;
resc  = pcq - rhs_c;
dbase.res_AU_PQ_C = dseries(resc, dbase.dates(1), 'res_AU_PQ_C');

% ⭑ CONTROL PQ1-F — the constructed history SATISFIES the written law to machine precision. This
% is the E-C6 / T13-C1 idiom: a residual that does not reconstruct its own equation means the .mod
% and this script have drifted apart, which is the one failure a solver would silently absorb.
fin_c = isfinite(resc);
chk_c = max(abs(pcq(fin_c) - (rhs_c(fin_c) + resc(fin_c))));
assert(chk_c < 1e-12, ['prices PQ1-F FIRED: the constructed res_AU_PQ_C does not reconstruct ' ...
    'AU_CPI (max |resid| = %.3e). The .mod equation and this construction have diverged.'], chk_c);

% ⭑ CONTROL PQ1-G — the residual is NOT weightless and NOT a constant. A zero-mean result would
% say the deflator wedge does not exist, which the data denies (PREREG M1: +0.0834 %/q); a
% zero-VARIANCE result would say the CPI law fits history exactly, which would mean it had been
% written as an identity by mistake.
mean_c = mean(resc(fin_c));  std_c = std(resc(fin_c));
% ROW SP.DN6 (R349): with the core leg on CPI data the aggregation identity HOLDS on history by construction, so a zero-variance res_AU_PQ_C is now the design (control SP.DN6-C1 below asserts it is <= 1e-12).
assert(std_c > 0 || ~strcmp(getenv('AUSPAC_DN6_CPI'), '0'), 'prices PQ1-G FIRED: res_AU_PQ_C has zero variance — AU_CPI is an identity');
% ⭐ CONTROL SP.DN6-C1 (R349, register §1.-1038): res_AU_PQ_C on history is 0 to 1e-12 on every quarter the CPI core/rent overlay covers, and the bridge is not an artefact of the finite mask.
if ~strcmp(getenv('AUSPAC_DN6_CPI'), '0')
    dn6_c1 = max(abs(resc(dn6_m & fin_c)));
    assert(nnz(dn6_m & fin_c) == nnz(dn6_m) && dn6_c1 < 1e-12, 'prices ROW SP.DN6 (C1): res_AU_PQ_C is not zero on history (max %.3e over %d of %d overlay quarters)', dn6_c1, nnz(dn6_m & fin_c), nnz(dn6_m));
    fprintf('prices ROW SP.DN6 (C1): res_AU_PQ_C == 0 on history, max |.| %.2e over %d quarters\n', dn6_c1, nnz(dn6_m));
end
fprintf(['PQ1 prices: res_AU_PQ_C built from the law (FRACTION units). mean %+.8f = %+.6f %%/q ' ...
         '(STAGE 3b: the wedge data-CPI minus AU_PI_AU/100; [superseded] PREREG P4''s +0.0232 +/- 0.010 %%/q ' ...
         'was the pi_c-shaped law''s residual), sd %+.6f %%/q; reconstruction %.3e\n'], mean_c, 100*mean_c, ...
         100*std_c, chk_c);
% ======================================================================

% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
% P50: the REALIZED wage-inflation-gap law ships to the joint (AU_PIW_LIVE, renamed);
% the perceived AR stays companion-only. The Check X S1/S3 debt is paid here.
cherrypick('prices', fullfile('..', 'simulation', 'estimation', 'prices'), ...
    {'AU_PRICE_PAC', 'AU_PRICE_TARGET', 'AU_PQ_TARGET', 'AU_PIW_LIVE', 'AU_PQ_HAT', ...
     'AU_PIQ_PHIL_REP', ...   % M6 STAGE 4
     'AU_TAU_GST_LIVE', ...   % M6 STAGE 7 STEP D -- the LIVE form, as AU_PIW_LIVE
     ... % ---- M6 STAGE 8 ITEM C: the BI-deflator pair. RULE 15 -- the names go in THIS list
     ... % in the SAME EDIT as the equations, which is the lesson the block below records twice.
     'AU_PI_IB', 'AU_P_IB_L', ...
     ... % ---- LADDER ROW 2.3a: the housing-investment deflator family + p_C_level. RULE 15 -- the four
     ... % names go in THIS list in the SAME EDIT as the equations (CONTROL 2.3a-C6 asserts it).
     'AU_PI_IH', 'AU_P_IH_L', 'AU_P_IH_STAR_L', 'AU_P_C_L', ...
     ... % ---- [superseded 2026-11-10, PROGRAMME XD] LADDER ROW 2.4a's 'AU_PI_X', 'AU_P_X_L', 'AU_P_X_STAR_L' (AU_P_X_L is the nominal layer's now).
     ... % ---- PROGRAMME XD (row XD1, register §1.-1166): the typed export deflators, their targets and A$ drivers. RULE 15 (CONTROL XD-C2 asserts it).
     'AU_PI_XRES', 'AU_P_XRES_L', 'AU_P_XRES_STAR_L', 'AU_PI_XAG', 'AU_P_XAG_L', 'AU_P_XAG_STAR_L', 'AU_PI_XNR', 'AU_P_XNR_L', 'AU_P_XNR_STAR_L', ...
     'AU_P_BULK_XD_L', 'AU_P_COM_XD_L', 'AU_P_FARM_XD_L', 'AU_P_PCM_XD_L', ...
     ... % ---- M6 STAGE 8 ITEM E: the two remaining price-level accumulators. RULE 15 again.
     'AU_P_M_L', 'AU_P_STAR_L', ...
     ... % ---- T9 TRANCHE 2 [F]: the two nominal expenditure levels. RULE 15 a third time.
     'AU_MN_L', 'AU_IBN_L', ...
     ... % ---- LADDER ROW 2.6: three nominal levels + the tradables pair. RULE 15 (R26-C6 asserts it two-way).
     'AU_XN_L', 'AU_CN_L', 'AU_IHN_L', 'AU_PI_AU_TRAD', 'AU_PI_AU_NONTRAD', ...
     ... % ---- T13 [G]: the government-deflator cascade. RULE 15 a fourth time.
     'AU_PI_W_NMK', 'AU_PI_G', 'AU_P_QG_L', 'AU_GN_L', ...
     ... % ---- T15 [G5]: the mining wage satellite. RULE 15 a fifth time.
     'AU_PI_W_M', ...
     ... % ---- PQ1: the CPI's own law. RULE 15 a sixth time -- and it is the sharpest instance
     ... % yet, because AU_PQ is a KEYSTONE. Omitted, aggregate() would resolve AU_PQ
     ... % exogenous-from-dbase and AU_PIBAR, AU_PI_GAP and AU_HH_DIR would all read a frozen CPI
     ... % while every stability and identity test passed trivially -- the AU_TAU_GST_LIVE defect
     ... % below, on a variable the policy rule reads. CONTROL PQ1-C checks it from the compiled
     ... % joint model rather than trusting this line.
     'AU_CPI', ...
     ... % ---- STAGE A (2026-09-01): the three VA-deflator objects. RULE 15 a SEVENTH time, and
     ... % ⛔⛔ IT WAS PAID AGAIN ON THIS STAGE'S FIRST PASS. The equations were written into
     ... % prices.mod and these three names were NOT added here, so the joint model came back
     ... % `endo 334 | exo 117` with AU_P_IB_STAR_L a VAREXO and AU_PQ_NM_CYC / AU_P_QNM_L absent
     ... % ENTIRELY. Every wall passed: PILOT GATE ALL PASS, all three BGP walls, both PF walls,
     ... % and `diff_legs` reported 136 legs IDENTICAL. ⚠⚠ AND THE IDENTICAL-LEGS RESULT ALMOST
     ... % READ AS CONFIRMATION -- the AU_PI_IB chain IS a reporting-only sink, so "0 legs moved"
     ... % had a ready and WRONG explanation sitting beside the true one. Checks S and F named it
     ... % from two sides (S: "EXOGENOUS in consumption_joint.mod"; F3: "LEAKED -- written by
     ... % prices:AU_P_IB_STAR_L, but VAREXO in the joint"). CONTROL A-C7 below now asserts it
     ... % before a battery is ever spent.
     'AU_PQ_NM_CYC', 'AU_P_QNM_L', 'AU_P_IB_STAR_L', ...
     ... % ---- PHASE B (2026-09-01): the FX level and the commodity price in AUD. RULE 15 an
     ... % EIGHTH time. Omitted, AU_E_L resolves EXOGENOUS-FROM-DBASE, the PPP anchor anchors
     ... % NOTHING, every wall passes, and `0 of 136 legs moved` -- the EXPECTED result -- reads
     ... % as confirmation. CONTROL A-C7 covers these two as well.
     'AU_E_L', 'AU_PCM_AUD_L', ...
     ... % ---- PHASE C STEP 1 (2026-09-02): the IMPORT-PRICE BLOCK, seven equations. RULE 15 a
     ... % NINTH time, and this stage is the one most exposed to it: the family is INERT BY
     ... % DESIGN (AU_PI_M stays frozen), so its predicted result IS `0 of 136 legs moved` --
     ... % byte-identical to what a dropped cherrypick produces. The prediction is therefore
     ... % NOT evidence until the dimension triple and Check S have spoken. CONTROL C1-C7 below.
     'AU_P_FUEL_AUD_L', 'AU_P_M_NE_STAR_L', 'AU_PI_M_NE', 'AU_P_M_NE_L', ...
     'AU_P_M_E_STAR_L', 'AU_PI_M_E', 'AU_P_M_E_L', ...
     ... % ---- STAGE 1, the MINING VA DEFLATOR. RULE 15 an EIGHTH time, and it matters MOST
     ... % here: this stage is INERT BY DESIGN, so its predicted result (0 legs moved) is
     ... % BYTE-IDENTICAL to what a dropped cherrypick produces. Read the dimension triple and
     ... % Check S BEFORE the legs (§8.1); CONTROL A-C7 asserts both halves in the block.
     'AU_PI_Q_M', 'AU_P_QM_L', ...
     ... % ---- STAGE 2, the CPI's FOOD and ENERGY components. RULE 15 a NINTH time, and it
     ... % matters MOST here for the same reason it did on STAGE 1: this stage is INERT BY
     ... % DESIGN, so its predicted result (0 legs moved) is BYTE-IDENTICAL to what a dropped
     ... % cherrypick produces. Read the dimension triple and Check S BEFORE the legs (§8.1).
     'AU_P_OIL_AUD_L', 'AU_P_EN_STAR_L', 'AU_PI_AU_EN', 'AU_P_EN_L', ...
     'AU_P_FOOD_STAR_L', 'AU_PI_AU_FOOD', 'AU_P_FOOD_L', ...
     ... % ---- STAGE 3a, the pi_au AGGREGATE. RULE 15 a TENTH time, and the reason is the same
     ... % one for the third stage running: this stage is INERT, so its predicted `0 legs moved`
     ... % is BYTE-IDENTICAL to a dropped cherrypick. Triple and Check S BEFORE the legs (§8.1).
     'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...
     ... % ---- ROW SP.DN6 (R349): the CPI rent leg. RULE 15 -- the name goes in THIS list in the SAME EDIT as the equation (A-C7 two-way guard below).
     'AU_PI_AU_RENT', ...
     ... % ---- LADDER ROW 2.1, the theta_rer FOLD. RULE 15 an ELEVENTH time. Omitted, the host's
     ... % new term reads AU_RER_PQ_GAP EXOGENOUS-FROM-DBASE (a frozen history), the leg is dead
     ... % in every IRF and every wall passes. (AU_PI_M itself is cherrypicked by imports.m.)
     'AU_RER_PQ_GAP', ...
     ... % ---- ROW RE (R433): the price law's fold. RULE 15 -- the name goes in THIS list in the SAME EDIT as the equation.
     'AU_RER_PQ_EQ', ...
     ... % ---- ROW MB (§1.-1249): the short-run margin legs' regressors. RULE 15 -- omitted on MBL2, they resolved
     ... % EXOGENOUS in the joint (varexo) and the legs were dead in every IRF while every wall passed.
     'AU_PQ_MGN_M', 'AU_PQ_MGN_C'}, false);
% ⭐⭐ CONTROL A-C7 (STAGE A) — THE CHERRYPICK-LIST REGRESSION GUARD, AND IT CLOSES A GAP CHECK S
% STRUCTURALLY CANNOT SEE. check_cherrypick.py:103 tests `v in joint_exo and v not in joint_endo`,
% so it catches a dropped equation ONLY when something still READS the name. An equation dropped
% together with ALL of its readers -- exactly AU_PQ_NM_CYC and AU_P_QNM_L on this stage's first
% pass -- leaves NO trace in the joint model and is INVISIBLE to it. This assert runs in the block,
% before the joint model exists, and needs no joint model to be right.
stageA_names = {'AU_PQ_NM_CYC', 'AU_P_QNM_L', 'AU_P_IB_STAR_L', ...
                'AU_E_L', 'AU_PCM_AUD_L', ...            % PHASE B joins the same guard
                ... % ⭐ PHASE C STEP 1 joins it too, and needs it MOST: an inert-by-design
                ... % family has NO reader outside itself, which is the precise condition under
                ... % which check_cherrypick.py:103 goes blind and aggregate() drops the
                ... % equations without trace. This assert does not need a joint model.
                'AU_P_FUEL_AUD_L', 'AU_P_M_NE_STAR_L', 'AU_PI_M_NE', 'AU_P_M_NE_L', ...
                'AU_P_M_E_STAR_L', 'AU_PI_M_E', 'AU_P_M_E_L', ...
                ... % ⭐ STAGE 1 joins the same two-way guard (CONTROL MQ-C7).
                'AU_PI_Q_M', 'AU_P_QM_L', ...
                ... % ⭐ STAGE 2's seven names join the same two-way guard (CONTROL EF-C8).
                'AU_P_OIL_AUD_L', 'AU_P_EN_STAR_L', 'AU_PI_AU_EN', 'AU_P_EN_L', ...
                'AU_P_FOOD_STAR_L', 'AU_PI_AU_FOOD', 'AU_P_FOOD_L', ...
                ... % ⭐ STAGE 3a's three join the same two-way guard (CONTROL AG-C7).
                'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...
                ... % ⭐ ROW SP.DN6 (R349): AU_PI_AU_RENT joins the same two-way guard (CONTROL A-C7).
                'AU_PI_AU_RENT', ...
                ... % ⭐ ROW 2.1's fold joins it (CONTROL C2-C6, prices half).
                'AU_RER_PQ_GAP', ...
                ... % ⭐ ROW RE (R433): the price law's fold joins the same two-way guard.
                'AU_RER_PQ_EQ', ...
                ... % ⭐ ROW MB (§1.-1249): the margin legs' regressors join the same two-way guard.
                'AU_PQ_MGN_M', 'AU_PQ_MGN_C', ...
                ... % ⭐ ROW 2.6's five join the same two-way guard (CONTROL R26-C6).
                'AU_XN_L', 'AU_CN_L', 'AU_IHN_L', 'AU_PI_AU_TRAD', 'AU_PI_AU_NONTRAD'};
cp_src = fileread('prices.mod');
for a7n = stageA_names
    assert(~isempty(regexp(cp_src, ['\[name=''' a7n{1} '''\]'], 'once')), ...
        'prices STAGE A (A-C7): %s is in the cherrypick list but has NO equation in prices.mod', a7n{1});
end
cp_self = fileread([mfilename('fullpath') '.m']);
for a7n = stageA_names
    assert(numel(strfind(cp_self, ['''' a7n{1} ''''])) >= 2, ...
        ['prices STAGE A (A-C7): %s has an equation in prices.mod but does NOT appear in the ' ...
         'cherrypick list. aggregate() will resolve it EXOGENOUS-FROM-DBASE (or drop it entirely ' ...
         'if nothing reads it) and every wall will pass on a dead channel. RULE 15.'], a7n{1});
end
% ⛔⛔⛔ AU_TAU_GST_LIVE WAS OMITTED ON THIS PORT'S FIRST PASS AND CHECK S CAUGHT IT -- the SECOND
% time this exact block has paid for this exact class (see AU_PQ_HAT's note below, which records
% the first). The joint model resolved AU_TAU_GST_GAP EXOGENOUS-FROM-DBASE, so production's
% automatic-stabiliser leg alpha_tau*yhat_au(-1) was NOT RUNNING, and every wall passed anyway:
% PILOT GATE ALL PASS, WALL 1 replication 0.000e+00, TOTALGAP unmoved. ⚠⚠⚠ AND THE IRF RESULT
% READ AS A FINDING RATHER THAN AS NOTHING: max|delta| across 136 legs was 3.995e-06, which was
% recorded in draft as "the live channel is real but nearly inert". IT WAS NOT INERT, IT WAS
% ABSENT -- Check F's class (a varexo state cannot move) reached by a DIFFERENT route, and a
% dead channel is exactly what makes a magnitude look reassuring. ⭑ Check C found the SAME defect
% independently from the other side (coverage_map_pin -> "AUSPAC equation does not exist"), which is
% the guard fleet working: two instruments, one defect, neither trusting the other.
%   ⭑ WHY THE *LIVE* ONE AND NOT AU_TAU_GST_GAP: the belief AR(1) must stay companion-only so the
% mint keeps seeing production's belief form -- that is the Zimic split. Cherrypicking the belief
% law would ship the WRONG form and silently un-do the split (AU_PIW_LIVE is the precedent).
% ⭑ AU_PQ_HAT IS CHERRYPICKED because its COMPANION LAW IS ITS ONLY LAW -- nothing else in the
% AUSPAC defines it. Omitted, aggregate() resolves it exogenous-from-dbase and the channel is
% DEAD while every stability, reversion and identity test passes trivially. Check S caught
% exactly that on the first pass of this port. ⛔ It reaches the joint model by CHERRYPICK,
% not by a Zimic rename: production's belief and live piQ_hat are identical in AUSPAC's
% namespace (they differ only in an activity object AUSPAC has one of), so there is no
% second form to rename. Those are different mechanisms and this block needs the first.
% ⚠ NONE of the shared core's equations is cherrypicked -- the joint model keeps its LIVE laws.

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('prices block: estimated, cherrypicked\n');
type('prices_block_report.txt');
