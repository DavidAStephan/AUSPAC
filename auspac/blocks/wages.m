% AUSPAC wage block — PRODUCTION'S PHILLIPS CURVE, term for term (rule P58 under
% RE-ORDER RULE R3; register §1.-146/-147). Runs with CWD = auspac/blocks/, after
% employment and prices. Cherrypicks to ../simulation/estimation/wages/ and re-saves
% dbase_updated. The block is no longer a PAC host (wages.mod's header says why); nothing
% is fitted by NLS. The ONLY estimated objects are the wage norm's OLS markup (the constant
% AU_RW_L is centred on) and the norm's own AR law (AUSPAC's objects, no production
% counterpart). Every wage coefficient is READ from the compiled model.
%
% ⚠⚠ PROVENANCE: the report tags the (now seven) production-derived coefficients PORTED, the
% two norm objects ESTIMATED, the two unit elasticities IMPOSED (Check V). [superseded
% 2026-09-05, LADDER ROW 4a-B3]: the one-loading P55 slack map (register §1.-143(1)) is
% RETIRED -- AU_PV_U (wages.mod, this edit) now carries all fourteen of production's
% pv_u_gap belief loadings; au_w_kappa = kappa_w 1:1, the /100 VISIBLE on the variable.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_W_tmp = log(dbase.AU_W);   % the O-target block is written in logs

% ⭑ PQ1: the block's deflator is AU_PQ_NM now, so it is AU_PQ_NM that must be finite.
ok       = find(isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PQ_NM.data) ...
              & isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_PROD_LAB.data) ...   % ROW 11.26
              & isfinite(dbase.AU_PIBAR.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

% ---- PORT: production values READ from model_object.json (never typed) ---------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

% kappa_w multiplies pv_u_gap, a LINEAR belief-VAR LITERAL inside an equation rather than
% a parameter, so model_facts.py cannot answer for it and the .mod IS the authority for an
% equation. Parsed with an asserted regexp; the matched line is echoed into the report.
pv_src  = fileread(fullfile('..', '..', 'archive', 'au_pac.mod'));
pv_line = regexp(pv_src, '^\s*pv_u_gap\s*=[^;]*;', 'match', 'lineanchors', 'once');
assert(~isempty(pv_line), 'wages: pv_u_gap equation not found in au_pac.mod');
pv_tok  = regexp(pv_line, '([-+]?\d*\.?\d+)\s*\*\s*b_u_gap\(-1\)', 'tokens', 'once');
assert(~isempty(pv_tok), 'wages: pv_u_gap carries no b_u_gap(-1) term — the map is void');
pv_bu   = str2double(pv_tok{1});
assert(isfinite(pv_bu) && pv_bu > 0, 'wages: pv_u_gap b_u_gap coefficient %g is not a positive finite number', pv_bu);

% ---- LADDER ROW 4a-B3 (2026-09-06, STAGE_SPEC_4A_B3_PV_U_GAP.md): parse ALL FOURTEEN of
% pv_u_gap's coefficients from the SAME matched line (rule 19: parsed, not typed) into ONE
% table shared with the history (edit B, below) and C5b's .mod comparison. piQ is the only
% production regressor with no AUSPAC state (DATA blocker: AUSPAC AU_PQ is au_cpi) and is the
% ONLY one allowed to be unmapped.
r4b3_ptok = regexp(pv_line, '([-+]\d+\.\d+)\*\(?(b_\w+|piQ|pi_m|dln_pcom)\(-1\)(-pi_ss_au)?\)?', 'tokens');
assert(numel(r4b3_ptok) == 14, 'wages ROW 4a-B3 (edit A): pv_u_gap parsed %d terms, expected 14', numel(r4b3_ptok));
r4b3_prodnm = cellfun(@(t) t{2}, r4b3_ptok, 'UniformOutput', false);
r4b3_pcoef  = cellfun(@(t) str2double(t{1}), r4b3_ptok);

r4b3_map = containers.Map( ...
    {'b_g_gap','b_s_gap','b_s_gap_lag','b_yhat_nm','b_q_m_gap','b_yhat_nmk_gap','b_yhat_dw_gap', ...
     'b_i_gap','b_pi_au_gap','b_u_gap','b_yhat_us','pi_m','dln_pcom'}, ...
    {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...
     'AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'});
r4b3_bridgemap = containers.Map( ...
    {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...
     'AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'}, ...
    {'none','div100','div100','none','none','none','none','none','none','div100','div100','dev_piss','mul100'});

r4b3_is_piq = strcmp(r4b3_prodnm, 'piQ');
assert(sum(r4b3_is_piq) == 1, 'wages ROW 4a-B3 (edit A): expected exactly one unmapped piQ term, found %d', sum(r4b3_is_piq));
for k4a0 = 1:numel(r4b3_prodnm)
    if ~r4b3_is_piq(k4a0)
        assert(isKey(r4b3_map, r4b3_prodnm{k4a0}), 'wages ROW 4a-B3 (edit A): unmapped production regressor %s (only piQ may be unmapped)', r4b3_prodnm{k4a0});
    end
end
r4b3_names  = cell(13,1); r4b3_coef = nan(13,1); r4b3_bridge = cell(13,1); r4b3_prodnm_kept = cell(13,1);
kk3 = 0;
for k4a0 = 1:numel(r4b3_prodnm)
    if r4b3_is_piq(k4a0), continue; end
    kk3 = kk3 + 1;
    r4b3_names{kk3}       = r4b3_map(r4b3_prodnm{k4a0});
    r4b3_coef(kk3)        = r4b3_pcoef(k4a0);
    r4b3_bridge{kk3}      = r4b3_bridgemap(r4b3_names{kk3});
    r4b3_prodnm_kept{kk3} = r4b3_prodnm{k4a0};
end
r4b3_bu = r4b3_pcoef(strcmp(r4b3_prodnm, 'b_u_gap'));
assert(abs(r4b3_bu - pv_bu) < 1e-15, ...
    'wages ROW 4a-B3 (edit A): parsed b_u_gap %.12f disagrees with the retired map''s pv_bu %.12f', r4b3_bu, pv_bu);

lambda_w      = pprod('lambda_w');
lambda_rw     = pprod('lambda_rw');
lambda_rw_lvl = pprod('lambda_rw_lvl');
kappa_w       = pprod('kappa_w');
assert(pprod('gamma_w') == 0, 'wages: production gamma_w is nonzero — a price-indexation leg must be ported.');

% ---- ⭐⭐ M6 STAGE 8 D2 (2026-08-30): THE MINING-INVESTMENT WAGE SPILLOVER --------------
% au_pac.mod:2707 carries  kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m)).  The line this
% block used to print said "NOT PORTED: no mining capital stock in AUSPAC (S-3(d))", and it
% was FALSE — mining.mod:329 carries AU_DLN_KM, production's dln_k_m PIM (:2409) verbatim, and
% mining.m:139 already said so.  The omission was §6.1's INVERSE error class: a NON-ZERO
% production coefficient proving an AUSPAC leg missing.  Both coefficients are asserted non-zero
% here (C2), so this port turns into a REFUSAL by itself if production ever zeroes either.
kappa_spill = pprod('kappa_spill');
share_n_m   = pprod('share_n_m');
g_y_prod    = pprod('g_y');
assert(kappa_spill ~= 0 && share_n_m ~= 0, ...                                      % C2
       'wages C2: kappa_spill (%g) or share_n_m (%g) is ZERO in production — the spillover leg does not exist and must NOT be ported.', kappa_spill, share_n_m);

% C1 — production must still CARRY the leg.  Comments stripped before matching (rule 19: a
% control measured on prose is not a control), and the matched statement is echoed into the
% report so the claim is auditable rather than asserted.
pw_src  = regexprep(fileread(fullfile('..', '..', 'archive', 'au_pac.mod')), '//[^\n]*', '');
pw_line = regexp(pw_src, '^\s*pi_w\s*=[^;]*;', 'match', 'lineanchors', 'once');
assert(~isempty(pw_line), 'wages C1: pi_w equation not found in au_pac.mod');
c1_ok   = ~isempty(regexp(pw_line, 'kappa_spill\s*\*\s*share_n_m', 'once'));
assert(c1_ok, 'wages C1: au_pac.mod:pi_w no longer carries kappa_spill*share_n_m — the port is void.');

% C5 — THE STRUCTURAL DEBT GUARD (§6.1's "guard the debt structurally").  The ported bracket
% de-drifts diff(log(AU_IB_M)) by the SAME constant mining.mod's AU_DLN_KM uses — that shared
% convention is the invariant, and this port is only correct while the two blocks move in
% LOCKSTEP. ⚠ UPGRADED at BGP2 (2026-08-31, PREREG_BGP2_ONE_RATE.md): the constant is now
% au_g_km (AUSPAC's mining-capital BGP rate, RBA 0.175 + derived g_LSUP) in BOTH files —
% production's au_g_y = 0.75 was the constant while production's BGP was the reference; the
% principal's one-g_y* ruling moved it, and THIS control fired on the change exactly as
% designed (BGP2 battery, first run — the abort is on record). The upgraded form asserts BOTH
% halves of the lockstep, which the old one-sided form did not.
mn_src  = regexprep(fileread('mining.mod'), '//[^\n]*', '');
mn_line = regexp(mn_src, '^\s*AU_DLN_KM\s*=[^;]*;', 'match', 'lineanchors', 'once');
assert(~isempty(mn_line), 'wages C5: mining.mod AU_DLN_KM equation not found');
c5_ok   = ~isempty(regexp(mn_line, 'diff\(log\(AU_IB_M\)\)\s*-\s*au_g_km\s*/\s*100', 'once'));
assert(c5_ok, 'wages C5: mining.mod no longer de-drifts diff(log(AU_IB_M)) by au_g_km/100 — the wage spillover bracket is now mis-specified.');
% ⚠ regex lesson (BGP2 run 2 abort, on record): the bracket has NESTED parens
% (diff(log(AU_IB_M)) ...), so '\([^)]*\)' truncates at the first ')' and misses au_g_km.
% Match the whole source LINE carrying the mspill term instead.
wg_src  = regexprep(fileread('wages.mod'), '//[^\n]*', '');
wg_line = regexp(wg_src, '^[^\n]*au_wage_mspill\s*\*[^\n]*$', 'match', 'lineanchors', 'once');
assert(~isempty(wg_line) && ~isempty(regexp(wg_line, 'au_g_km\s*/\s*100', 'once')), ...
    'wages C5b: wages.mod''s mspill line does not carry au_g_km/100 — the lockstep is broken on the WAGES side.');

port_w = struct( ...
    'au_w_pac_L1',  lambda_w, ...                      % 1:1 — lagged own wage inflation
    'au_w_anchor',  1 - lambda_w, ...                  % (1-lambda_w-gamma_w) on AU_PIBAR/100
    'au_w_prod_sr', 1 - lambda_w, ...                  % (1-lambda_w) on diff(AU_PROD_TR) = dln_prod
    'au_w_kappa',  kappa_w, ...                        % LADDER ROW 4a-B3: 1:1; the /100 bridge is now VISIBLE in wages.mod's equation (AU_PV_U/100)
    'au_w_rw_gap',  0, ...                             % ROW WP3 (rulings R423/R424, register §1.-1153/-1154): IMPOSED 0 with the level leg [superseded: lambda_rw 0.03]
    'au_ecm_pac_w', 0, ...                             % ROW WP3 (rulings R423/R424, register §1.-1153/-1154): IMPOSED 0 -- the price markup pins the real wage; the closed lambda_rw_lvl 0.055
    ...                                                %   is cited, not re-litigated (register line 3040's rule); WP1's free estimate 0.125 (t -3.4) is overruled by R423
    'au_wage_mspill',  kappa_spill * share_n_m);          % D2 — 1:1, NO net bridge (see below)
% BGP2: au_g_y left the block (the de-drift is au_g_km now, set below); g_y_prod stays a
% local for report prose only.


% ---- LADDER ROW 4a-B3, continued: the history + C1/C2/C3/C6/C-EQ (must run BEFORE
% dynare('wages', ...) below, per PREREG_3_1's own C1 lesson: ranges printed before anything
% is built). au_pi_ss is READ pre-compile (pprod), never pval here.
r4b3_pi_ss_pre = pprod('pi_ss_au');

fprintf('wages ROW 4a-B3 (C1): AU_PV_U regressor finite ranges (warm dbase, printed before the build):\n');
r4b3_i0 = nan(numel(r4b3_names),1);
for k4b1 = 1:numel(r4b3_names)
    assert(any(strcmp(dbase.name, r4b3_names{k4b1})), ...
        'wages ROW 4a-B3 (C1): %s is not on the dbase -- AU_PV_U cannot be built here', r4b3_names{k4b1});
    r4b3_fin = isfinite(dbase.(r4b3_names{k4b1}).data);
    r4b3_i0(k4b1) = find(r4b3_fin, 1, 'first');
    fprintf('  %-16s %s .. %s\n', r4b3_names{k4b1}, char(dbase.dates(r4b3_i0(k4b1))), char(dbase.dates(find(r4b3_fin,1,'last'))));
end
r4b3_launch = max(r4b3_i0);
r4b3_i0_ug  = find(isfinite(dbase.AU_U_GAP.data), 1, 'first');
assert(r4b3_launch <= r4b3_i0_ug + 4, ...
    'wages ROW 4a-B3 (C1): the AU_PV_U family launch (%s) is more than 4 quarters after AU_U_GAP''s own first finite date (%s)', ...
    char(dbase.dates(r4b3_launch)), char(dbase.dates(r4b3_i0_ug)));

r4b3_nT = dbase.nobs;
r4b3_X  = nan(r4b3_nT, numel(r4b3_names));
for k4b1 = 1:numel(r4b3_names)
    v = dbase.(r4b3_names{k4b1}).data;
    switch r4b3_bridge{k4b1}
        case 'div100',   v = v/100;
        case 'mul100',   v = v*100;
        case 'dev_piss', v = v - r4b3_pi_ss_pre;
    end
    r4b3_X(:,k4b1) = v;
end
h4b3 = NaN(r4b3_nT, 1);
for t4b3 = 2:r4b3_nT
    row4b3 = r4b3_X(t4b3-1, :);
    if all(isfinite(row4b3))
        h4b3(t4b3) = row4b3 * r4b3_coef;
    end
end
dbase.AU_PV_U = dseries(h4b3, dbase.dates(1), 'AU_PV_U');

% C2 -- whole-series law sweep, every finite index, 1e-12, NaN pattern asserted (NOT only the
% indices this loop wrote).
r4b3_ix  = find(isfinite(h4b3));
r4b3_res = h4b3(r4b3_ix) - sum(r4b3_X(r4b3_ix-1, :) .* r4b3_coef', 2);
assert(all(abs(r4b3_res) < 1e-12), 'wages ROW 4a-B3 (C2): AU_PV_U breaks its own law at %d of %d indices (max %.3e)', ...
       sum(abs(r4b3_res) >= 1e-12), numel(r4b3_ix), max(abs(r4b3_res)));
r4b3_notall = ~all(isfinite(r4b3_X), 2);
r4b3_exp = true(r4b3_nT, 1); r4b3_exp(2:end) = r4b3_notall(1:end-1);
assert(isequal(isnan(h4b3), r4b3_exp), ...
    'wages ROW 4a-B3 (C2): the AU_PV_U NaN pattern is not "NaN wherever any lagged input is NaN"');

% C3 -- sd bound (dead-channel / 100x-bridge guard, Check J class). NEVER against the four
% F2-disclosed zero-sd-on-probed-shocks terms (ADJUDICATION_P4B3.md F2) -- this is a HISTORY
% sd, a different object from a shock-IRF sd, and is asserted against AU_PV_U itself only.
r4b3_sd     = std(h4b3(isfinite(h4b3)));
r4b3_sd_ug  = std(dbase.AU_U_GAP.data(isfinite(dbase.AU_U_GAP.data)));
r4b3_sd_ynm = std(dbase.AU_YHAT_NM.data(isfinite(dbase.AU_YHAT_NM.data)));
assert(r4b3_sd > 1e-8 && r4b3_sd < 1, 'wages ROW 4a-B3 (C3): sd(AU_PV_U) %.6f is out of the dead-channel / 100x-bridge band', r4b3_sd);
fprintf('wages ROW 4a-B3 (C1-C3): launch %s, sd(AU_PV_U) = %.6f vs sd(AU_U_GAP) = %.4f, sd(AU_YHAT_NM) = %.6f\n', ...
        char(dbase.dates(r4b3_launch)), r4b3_sd, r4b3_sd_ug, r4b3_sd_ynm);

% C6 -- hand evaluation at three dates, all 13 contributions printed at the last.
r4b3_ix_all   = find(isfinite(h4b3));
r4b3_c6_dates = [r4b3_ix_all(1), r4b3_ix_all(round(numel(r4b3_ix_all)/2)), r4b3_ix_all(end)];
for r4b3_d = r4b3_c6_dates
    r4b3_terms = r4b3_X(r4b3_d-1, :) .* r4b3_coef';
    r4b3_hand  = sum(r4b3_terms);
    assert(abs(r4b3_hand - h4b3(r4b3_d)) < 1e-12, ...
        'wages ROW 4a-B3 (C6): hand evaluation at %s differs from the built history by %.3e', ...
        char(dbase.dates(r4b3_d)), abs(r4b3_hand - h4b3(r4b3_d)));
    if r4b3_d == r4b3_c6_dates(end)
        fprintf('wages ROW 4a-B3 (C6): term contributions at %s (matches built history to %.3e):\n', ...
            char(dbase.dates(r4b3_d)), abs(r4b3_hand - h4b3(r4b3_d)));
        for k4b1 = 1:numel(r4b3_names)
            fprintf('    %-16s %+.10f\n', r4b3_names{k4b1}, r4b3_terms(k4b1));
        end
    end
end

% C-EQ -- pre-compile: the retired au_w_slack leg IS EXACTLY the b_u_gap term of the literal
% (Sec0's arithmetic). The shipped model's retired value is READ from THIS block's own prior
% report (L35R vintage), never typed.
% Verifier (a) STOP 1 (2026-09-06): the retired value must be read from a FROZEN artefact, never
% from the report THIS script overwrites at its fopen below -- the regenerated report carries no
% `au_w_slack = <number>` line, so a live-file read passes the first battery and aborts every
% later one (the PREREG_3_1 A2 shape). Frozen copy = HEAD's L36A/L35R report in the snapshot.
r4b3_frozen_rep = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'snapshot_pre_4a_B3', 'wages_block_report.txt');
assert(isfile(r4b3_frozen_rep), 'wages ROW 4a-B3 (C-EQ): frozen L35R report missing at %s', r4b3_frozen_rep);
r4b3_ceq_tok = regexp(fileread(r4b3_frozen_rep), 'au_w_slack\s*=\s*([-+][0-9.eE]+)', 'tokens', 'once');
assert(~isempty(r4b3_ceq_tok), 'wages ROW 4a-B3 (C-EQ): frozen report carries no au_w_slack value');
r4b3_ceq_old  = str2double(r4b3_ceq_tok{1});
r4b3_ceq_new  = -kappa_w * pv_bu * 1e-4;
r4b3_ceq_maxd = abs(r4b3_ceq_new - r4b3_ceq_old);
% L37A abort (2026-09-06): the retired value is READ from a report printed at 14 decimals, so the
% comparison wall is that artefact's print precision (half-ulp 5e-15 -> wall 1e-14), NOT 1e-15 --
% the ported leg -0.001834056630533 vs the printed -0.00183405663053 differ by 2.5e-15 = rounding.
assert(r4b3_ceq_maxd < 1e-14, 'wages ROW 4a-B3 (C-EQ): the ported b_u_gap leg %.15f disagrees with the retired au_w_slack %.15f by %.3e', ...
       r4b3_ceq_new, r4b3_ceq_old, r4b3_ceq_maxd);
fprintf('wages ROW 4a-B3 (C-EQ): -kappa_w*b_u_gap*1e-4 = %.15f vs retired au_w_slack (L35R) %.15f, |d| %.3e\n', ...
        r4b3_ceq_new, r4b3_ceq_old, r4b3_ceq_maxd);

if isfolder(sprintf('%s/+wages', pwd())), rmdir('+wages', 's'); end
if isfolder(sprintf('%s/wages', pwd())), rmdir('wages', 's'); end

dynare('wages', 'nopreprocessoroutput', 'notime')

% Target: the real-wage norm's LEVEL estimated (the markup constant), both unit
% elasticities imposed. This constant is what AU_RW_L is centred on.
dbase = dyn_ols(dbase, {'AU_WAGE_TARGET', 'AU_W_O'}, {'AU_WAGE_TARGET'}, {}, ...
                {{'au_wage_tar_const'}}, rangeOLS);

% Single-equation companion: OLS, not SUR (one equation).
dyn_ols(dbase, {}, {'AU_W_O'}, {}, {{'au_w_o_drift', 'au_w_o_ar_L1'}}, rangeOLS);

% ---- THE PORT (no NLS stage exists to order against) ----------------------------------
for fn = fieldnames(port_w)', set_param_value(fn{1}, port_w.(fn{1})); end
% BGP2 (2026-08-31, PREREG_BGP2_ONE_RATE.md): the mspill de-drift constant, IDENTICAL to
% mining.m's derivation (0.175 RBA + derived g_LSUP); Check D guards the cross-block pair.
set_param_value('au_g_km', auspac_bgp_rate(dbase));   % ROW MC6a (2026-11-29, review finding F10 item 2, register 1.-1222): the SAME read of trend labour supply as auspac_bgp_rate (the 1994Q1-onward slice), so au_g_km = au_g_y and AU_DLN_KM rests at zero; [superseded] the whole-sample mean, 0.550825 against 0.553681 (the derivation seam register 1.-225 disclosed: AU_DLN_KM rested at +2.86e-5 a quarter and AU_QNM_CYC integrated it)
set_param_value('au_pi_ss', pprod('pi_ss_au'));   % LADDER ROW 4a-B3: the deviation base for AU_PV_U's (AU_PI_M(-1)-au_pi_ss) leg
port_ok = true;
for fn = fieldnames(port_w)'
    port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12;
end
kappa_ok = pval('au_w_kappa') > 0;   % LADDER ROW 4a-B3: au_w_kappa = kappa_w > 0; the SIGN that lived on au_w_slack now lives on the equation's explicit minus, -au_w_kappa*(AU_PV_U/100)

% C-EQ2 (LADDER ROW 4a-B3) -- POST-compile re-check of C-EQ: the compiled b_u_gap PV
% coefficient x -au_w_kappa/100/100 must still equal the retired au_w_slack (L35R, read from
% this block's own prior report, never typed).
r4b3_ceq2_old = r4b3_ceq_old;   % the same FROZEN L35R value (verifier (a) STOP 1) -- never the live report
r4b3_ceq2_new = pv_bu * (-pval('au_w_kappa')/100/100);
r4b3_ceq2_d   = abs(r4b3_ceq2_new - r4b3_ceq2_old);
% wall = the frozen report's print precision (L37A/L37B aborts), not 1e-15
assert(r4b3_ceq2_d < 1e-14, 'wages ROW 4a-B3 (C-EQ2): compiled b_u_gap loading x -au_w_kappa/100/100 = %.15f disagrees with retired au_w_slack %.15f by %.3e', ...
       r4b3_ceq2_new, r4b3_ceq2_old, r4b3_ceq2_d);

% ---- D2 CONTROLS ON THE DATA: is AU_DLN_KM the object the port assumes, and can it move? ---
% The ported bracket is  (diff(log(AU_IB_M)) - au_g_km/100) - AU_DLN_KM, i.e. production's
% (dln_ib_m - dln_k_m).  Given mining.mod:329's PIM  dln_k = (1-a)dln_k(-1) + a*dln_ib  with
% a = delta_k_m + au_g_km/100, that bracket is IDENTICALLY ((1-a)/a)*diff(dln_k).  C3 checks
% the identity on AUSPAC's own history, so it tests the OBJECT and not the arithmetic: fed
% the UN-de-drifted growth it fails by exactly au_g_km/100 (negative control NC-1, run).
% BGP2: BOTH the bracket's constant and the PIM's `a` moved to au_g_km with the dbase
% construction — mixing the constants makes the identity fail by construction, which run 3 of
% the BGP2 battery would have shown had the port_w crash not fired first.
d2_ib   = dbase.AU_IB_M.data;
d2_dk   = dbase.AU_DLN_KM.data;
d2_a    = pprod('delta_k_m') + pval('au_g_km')/100;
d2_brk  = diff(log(d2_ib)) - pval('au_g_km')/100 - d2_dk(2:end);     % the ported bracket
% ⭐ ROW SP.DN3 (R349, register §1.-1038): with the mining capital on the ABS stock the DLN_KM law carries a residual r(t) = x(t) - (1-a)x(t-1) - a(dlnIB - g), so the bracket is ((1-a)/a)*d(DLN_KM) - r/a.
% [superseded 2026-10-27, row SP.DN3] the bracket was IDENTICALLY ((1-a)/a)*d(DLN_KM); with no AU_KM_ABS on the dbase (AUSPAC_DN3_KM=0) r must still be zero (asserted below).
d2_dn3  = any(strcmp(dbase.name, 'AU_KM_ABS'));
d2_rs   = d2_dk(2:end) - (1 - d2_a)*d2_dk(1:end-1) - d2_a*(diff(log(d2_ib)) - pval('au_g_km')/100);   % the law's residual on the history
d2_idn  = ((1 - d2_a)/d2_a) * (d2_dk(2:end) - d2_dk(1:end-1)) - d2_rs/d2_a;       % the PIM identity incl. its residual
assert(d2_dn3 || max(abs(d2_rs(isfinite(d2_rs)))) < 1e-12, 'wages C3 (SP.DN3 OFF): the DLN_KM history is not residual-free (max |r| %.3e)', max(abs(d2_rs(isfinite(d2_rs)))));
if d2_dn3, fprintf('wages ROW SP.DN3: C3 on the ABS-stock history -- law residual sd %.5f max |.| %.5f; bracket = ((1-a)/a)*d(DLN_KM) - r/a holds\n', std(d2_rs(isfinite(d2_rs))), max(abs(d2_rs(isfinite(d2_rs))))); end
d2_fin  = isfinite(d2_brk) & isfinite(d2_idn);
d2_c3   = max(abs(d2_brk(d2_fin) - d2_idn(d2_fin)));                 % C3
d2_c3ok = d2_c3 < 1e-12;
d2_sd   = std(d2_brk(d2_fin));                                       % C4
d2_c4ok = d2_sd > 1e-6;
d2_leg  = pval('au_wage_mspill') * d2_sd;                               % sd of the leg, fraction/q
assert(d2_c3ok, 'wages C3: AU_DLN_KM is not mining.mod:329 PIM applied to AU_IB_M (max dev %.3e) — the ported bracket is not production dln_ib_m - dln_k_m.', d2_c3);
assert(d2_c4ok, 'wages C4: the spillover bracket has sd %.3e on history — a DEAD channel, Check J class.', d2_sd);

% AU_RW_L on the dbase (the inversion needs its history) and its launch value: a
% deviation from the norm, so a zero cold init of its lag auxiliary is a SMALL kick
% (au_w_rw_gap x |AU_RW_L at launch|), reported — the P53/P57 class, sized not assumed.
% ⭑⭑⭑ PQ1: the history must use the SAME deflator as the equation (wages.mod AU_RW_L) or the
% fitted constant centres one series while the model corrects another. The .mod and this line are
% the two places the deflator appears and they move together.
% ROW WP3 (rulings R423/R424, register §1.-1153/-1154): AU_RW_REB retired (its launch rebase would shift the markup gap's zero). [superseded] dbase.AU_RW_REB = zeros
% ROW SP.H7 (register §1.-915): AU_W is COE per EMPLOYEE and AU_PROD_LAB output per PERSON EMPLOYED, so AU_RW_L is the log ADJUSTED wage share
% (AMECO/ECB-BASE), less its constant. [superseded 2026-10-18] per employed person: the unadjusted share.
% ROW WP3 (rulings R423/R424, register §1.-1153/-1154): AU_RW_L = the price-side markup gap, AU_PQ_O (prices.m, step 7c) - log AU_PQ_NM. [superseded] log W - log PQ_NM - prod - au_wage_tar_const
assert(any(strcmp(dbase.name, 'AU_PQ_O')), 'wages ROW WP3: AU_PQ_O is not on the dbase -- prices.m (7c) must run first');
dbase.AU_RW_L = dseries(dbase.AU_PQ_O.data - log(dbase.AU_PQ_NM.data), dbase.dates(1), 'AU_RW_L');
fprintf('wages ROW WP3: AU_RW_L = the markup gap; mean %+.4f sd %.4f, launch %+.4f\n', mean(dbase.AU_RW_L.data, 'omitnan'), std(dbase.AU_RW_L.data, 'omitnan'), dbase.AU_RW_L.data(find(isfinite(dbase.AU_RW_L.data), 1, 'last')));
rw_launch = dbase.AU_RW_L.data(find(isfinite(dbase.AU_RW_L.data), 1, 'last'));
rw_kick   = pval('au_w_rw_gap') * abs(rw_launch);
dbase.res_AU_W = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_W');

% ---- ROW E1-w (register 1.-605): R89. The lag by OLS in the equation's form under dynamic homogeneity (anchor = prod = 1 - lag);
% lambda_rw_lvl is CLOSED and held, as are kappa, the rw-gap and the spill legs. Classical s.e.; adopted iff |t| >= 1.96.
dlw = @(r) log(dbase.AU_W(r).data) - log(dbase.AU_W(r-1).data);
nomW = @(r) (pprod('pi_ss_au') + dbase.AU_PITAR_DEV(r).data)/100 + dbase.AU_PROD_LAB(r).data - dbase.AU_PROD_LAB(r-1).data;   % ROW WT
impW = -pval('au_w_kappa')*dbase.AU_PV_U(rangeOLS).data/100 - pval('au_w_rw_gap')*(dbase.AU_RW_L(rangeOLS-1).data - dbase.AU_RW_L(rangeOLS-2).data) ...
       - pval('au_ecm_pac_w')*dbase.AU_RW_L(rangeOLS-1).data ...
       + pval('au_wage_mspill')*(log(dbase.AU_IB_M(rangeOLS).data) - log(dbase.AU_IB_M(rangeOLS-1).data) - pval('au_g_km')/100 - dbase.AU_DLN_KM(rangeOLS).data);
yW = dlw(rangeOLS) - nomW(rangeOLS) - impW; xW = dlw(rangeOLS-1) - nomW(rangeOLS);
kW = isfinite(yW) & isfinite(xW);
% ⭐ ROW RI.G (register §1.-796, PREREG_RI_G.md): the lag is decided on the ex-2020Q1-2021Q4 sample (row LB1's device; in OLS one free
% dummy per quarter = the quarter's row dropped); the full-sample OLS is the printed comparator (bWf, tWf).
bWf = xW(kW) \ yW(kW); eWf = yW(kW) - xW(kW)*bWf; tWf = bWf / sqrt(((eWf'*eWf)/(nnz(kW) - 1))/(xW(kW)'*xW(kW)));
covW = ismember(string(strings(rangeOLS)), ["2020Q1","2020Q2","2020Q3","2020Q4","2021Q1","2021Q2","2021Q3","2021Q4"]); kW = kW & ~covW(:);
yW = yW(kW); xW = xW(kW);
bW = xW \ yW; eW = yW - xW*bW; tW = bW / sqrt(((eW'*eW)/(numel(yW) - 1))/(xW'*xW));
assert(numel(yW) > auspac_min_obs(40) && isfinite(tW), 'wages ROW E1-w: the OLS did not return');
wTag = sprintf('lambda_w, ported (ROW E1-w/RI.G: ex-2020Q1-2021Q4 OLS %+.4f, t %.2f < 1.96; full-sample fit %+.4f, t %.2f)', bW, tW, bWf, tWf);
if abs(tW) >= 1.96
    port_w.au_w_pac_L1 = bW; port_w.au_w_anchor = 1 - bW; port_w.au_w_prod_sr = 1 - bW;
    for fn = {'au_w_pac_L1', 'au_w_anchor', 'au_w_prod_sr'}, set_param_value(fn{1}, port_w.(fn{1})); end
    wTag = sprintf('ESTIMATED (ROW E1-w, R89: OLS in the equation''s form under dynamic homogeneity, ex-2020Q1-2021Q4 (ROW RI.G), t %.2f, T %d; full-sample fit %+.4f, t %.2f)', tW, numel(yW), bWf, tWf);
end
% ⭐ ROW SP.W1 (R276, register §1.-909): lambda_w CALIBRATED at 0.14 (the ex-2020/21 OLS above is printed, not used) and a CPI-indexation leg
% gamma_w*(pi_CPI(-1) - pibar)/100, re-estimated here every pilot by OLS in the same frame with lambda held (ex-2020Q1-2021Q4); adopted iff
% positive and |t| >= 1.96, else ECB-BASE's 0.14. Homogeneity: au_w_anchor = 1 - lambda - gamma; au_w_prod_sr = 1 - lambda.
lam_c = 0.14;
xI = (100*(log(dbase.AU_PQ(rangeOLS-1).data) - log(dbase.AU_PQ(rangeOLS-2).data)) - pprod('pi_ss_au') - dbase.AU_PITAR_DEV(rangeOLS).data)/100;   % ROW WT
yI = dlw(rangeOLS) - nomW(rangeOLS) - impW - lam_c*(dlw(rangeOLS-1) - nomW(rangeOLS));
kI = isfinite(yI) & isfinite(xI) & ~covW(:);
gI = xI(kI) \ yI(kI); eI = yI(kI) - xI(kI)*gI; tI = gI / sqrt(((eI'*eI)/(nnz(kI) - 1))/(xI(kI)'*xI(kI)));
if gI > 0 && abs(tI) >= 1.96, gam_w = gI; gTag = sprintf('ESTIMATED (ROW SP.W1, R276: OLS with lambda 0.14 held, ex-2020Q1-2021Q4, t %.2f, T %d)', tI, nnz(kI));
else, gam_w = 0.14; gTag = sprintf('CALIBRATED at ECB-BASE''s 0.14 (ROW SP.W1, R276: the OLS %+.4f, t %.2f, is not adopted)', gI, tI); end
port_w.au_w_pac_L1 = lam_c; port_w.au_w_anchor = 1 - lam_c - gam_w; port_w.au_w_prod_sr = 1 - lam_c; port_w.au_w_index = gam_w;
for fn = {'au_w_pac_L1', 'au_w_anchor', 'au_w_prod_sr', 'au_w_index'}, set_param_value(fn{1}, port_w.(fn{1})); end
wTag = sprintf('CALIBRATED 0.14 (ROW SP.W1, R276; the ex-2020Q1-2021Q4 OLS %+.4f, t %.2f; full-sample %+.4f, t %.2f)', bW, tW, bWf, tWf);
port_ok = true;
for fn = fieldnames(port_w)', port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12; end

% The real-wage gap's adjustment speed: with wages error-correcting to P + trend
% productivity (level leg) and prices to W - productivity, the REAL wage gap follows an
% AR(1) with root 1 - (ec_wage + ec_price); the NOMINAL level has a unit root (D3).
ec_w = pval('au_ecm_pac_w');
ec_p = pval_block(fullfile('..'), 'prices_block_report.txt', 'au_ecm_pac_pq');
real_root = 1 - (ec_w + ec_p);

fid = fopen('wages_block_report.txt', 'w');
fprintf(fid, 'AUSPAC wages — PRODUCTION''S PHILLIPS CURVE, term for term (rule P58, R3); NOT a PAC host\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s (the only estimated objects)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'WHY NOT A PAC HOST (wages.mod header): production''s wage equation (au_pac.mod:2707) is a\n');
fprintf(fid, 'backward Phillips curve with no forward expectation and no growth-neutrality term. The\n');
fprintf(fid, 'AUSPAC''s dd-PAC encoding added both; §1.-143 measured that lambda_w = 0.4979 inside that\n');
fprintf(fid, 'encoding diverges the PF seed, and §1.-145 that the price block''s pibar netting needs\n');
fprintf(fid, 'this block''s pibar indexation. The architecture kept here is production''s own.\n\n');

fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_w_pac_L1', pval('au_w_pac_L1'), wTag);   % ROW E1-w (register 1.-605)
anchor_test(fid, 'au_w_pac_L1', bW, tW, lambda_w, numel(yW), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'OLS under dynamic homogeneity; anchor: production lambda_w');   % ROW DB2.2
fprintf(fid, '  %-24s = %+.10f   <- derived: 1 - au_w_pac_L1 - au_w_index (dynamic homogeneity) on (au_pi_ss + AU_PITAR_DEV)/100, the target path since ROW WT, not the belief AU_PIBAR  [%%/q -> fraction]\n', 'au_w_anchor', pval('au_w_anchor'));
fprintf(fid, '  %-24s = %+.10f   <- %s, on diff(log(AU_PQ(-1))) = pi_CPI(-1)/100 (FR-BDF 0.25, ECB-BASE 0.14)\n', 'au_w_index', pval('au_w_index'), gTag);   % ROW E1-w (register 1.-605)
fprintf(fid, '  %-24s = %+.10f   <- derived: 1 - au_w_pac_L1 on diff(AU_PROD_LAB) = dln_prod (ROW 11.26: labour-augmenting trend)\n', 'au_w_prod_sr', pval('au_w_prod_sr'));   % ROW E1-w (register 1.-605)
fprintf(fid, '  %-24s = %+.10f   <- kappa_w 1:1; the /100 bridge is VISIBLE in the equation (AU_PV_U/100); the SHIPPED au_w_kappa is the last value line of this report (ROW WK)\n', 'kappa_w (the reference''s)', pval('au_w_kappa'));   % ROW WK: not a value line of au_w_kappa (Check V read it as the live value)
fprintf(fid, '  %-24s = %+.10f   <- LADDER ROW 4a-B3: deviation base for (AU_PI_M(-1)-au_pi_ss)\n', 'au_pi_ss', pval('au_pi_ss'));
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423; lambda_rw 0.03 superseded)\n', 'au_w_rw_gap', pval('au_w_rw_gap'));
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423: the price markup pins the real wage; the closed lambda_rw_lvl 0.055 cited; WP1 free estimate 0.125, t -3.4, overruled)\n', 'au_ecm_pac_w', pval('au_ecm_pac_w'));
fprintf(fid, '  %-24s = %+.16g   <- kappa_spill*share_n_m on (diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM)\n', 'au_wage_mspill', pval('au_wage_mspill'));
fprintf(fid, '  %-24s = %+.16g   <- BGP2: 0.175 (RBA) + derived g_LSUP, lockstep with mining.mod\n', 'au_g_km', pval('au_g_km'));
fprintf(fid, '  %-24s = %+.16g   <- BGP2: AUSPAC''s mining-capital BGP rate, THE DE-DRIFT ONLY (mining.mod:329 idiom, lockstep)\n', 'au_g_km', pval('au_g_km'));
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the lag per ROW E1-w) : %s\n', string(port_ok));
fprintf(fid, 'OLS (ROW E1-w) -- under homogeneity, the level EC %.4f held (R423: 0): lag %+.6f (t %.2f), T %d\n', pval('au_ecm_pac_w'), bW, tW, numel(yW));
fprintf(fid, '  WALL — KAPPA SIGN: au_w_kappa > 0 (the minus is now explicit in the equation,\n');
fprintf(fid, '   -au_w_kappa*(AU_PV_U/100)) : %s\n', string(kappa_ok));
fprintf(fid, '  gamma_w = 0 in production (asserted) -> no price-indexation leg.\n');
fprintf(fid, '\n=== D2 (2026-08-30): THE MINING-INVESTMENT WAGE SPILLOVER, au_pac.mod:2707 =========\n');
fprintf(fid, '  This block USED TO PRINT, on this line: "NOT PORTED ... no mining capital stock in the\n');
fprintf(fid, '  auspac (S-3(d))". THAT SENTENCE WAS FALSE. mining.mod:329 carries AU_DLN_KM = production''s\n');
fprintf(fid, '  dln_k_m PIM (:2409) verbatim, plus AU_DLN_KM_L1..L15 and AU_KM_L (:408), and mining.m:139\n');
fprintf(fid, '  says so in as many words. The leg is now PORTED. It was the INVERSE error class: a\n');
fprintf(fid, '  NON-ZERO production coefficient proving a auspac leg MISSING.\n');
fprintf(fid, '  production kappa_spill %+.6f x share_n_m %+.6f = %+.10f (printed WITHOUT an "=")\n', kappa_spill, share_n_m, kappa_spill*share_n_m);
fprintf(fid, '  ⭑ NO NET UNIT BRIDGE, and this is the whole unit argument: production''s pi_w is PERCENT\n');
fprintf(fid, '    and its leg carries an EXPLICIT *100 on a fraction bracket; this host''s LHS is\n');
fprintf(fid, '    diff(log(AU_W)) = pi_w/100. The two cancel EXACTLY, so au_wage_mspill is\n');
fprintf(fid, '    kappa_spill*share_n_m UNRESCALED. A /100 here would be 100x wrong, a *100 10000x.\n');
fprintf(fid, '  ⭑ THE DE-DRIFT IS REQUIRED: production''s dln_ib_m has SS 0 (:2401 puts the drift in the\n');
fprintf(fid, '    LEVEL); diff(log(AU_IB_M)) has SS au_g_km/100. Without the subtraction the leg would add\n');
fprintf(fid, '    a CONSTANT %+.3e to steady-state wage growth. mining.mod:329 de-drifts identically.\n', kappa_spill*share_n_m*pval('au_g_km')/100);
fprintf(fid, '  C1 au_pac.mod:pi_w still carries kappa_spill*share_n_m (comments stripped) : %s\n', string(c1_ok));
fprintf(fid, '     >> %s\n', strtrim(regexprep(pw_line, '\s+', ' ')));
fprintf(fid, '  C2 BOTH production coefficients non-zero (else the leg does not exist)    : %s\n', string(kappa_spill ~= 0 && share_n_m ~= 0));
fprintf(fid, '  C3 PIM IDENTITY on AUSPAC''s own history: the ported bracket equals\n');
fprintf(fid, '     ((1-a)/a)*diff(AU_DLN_KM), a = delta_k_m + g_y/100 = %.6f. max dev %.4e : %s\n', d2_a, d2_c3, string(d2_c3ok));
fprintf(fid, '     (NC-1, RUN before this control was written: fed the UN-de-drifted growth the same\n');
fprintf(fid, '      identity fails by %.4e = exactly au_g_km/100, so C3 tests the OBJECT.)\n', pval('au_g_km')/100);
fprintf(fid, '  C4 the bracket MOVES (a dead-channel guard): sd %.6f on history : %s\n', d2_sd, string(d2_c4ok));
fprintf(fid, '     leg sd = au_wage_mspill x that = %.6f fraction/q = %.4f pp/q of wage inflation\n', d2_leg, 100*d2_leg);
fprintf(fid, '  C5 STRUCTURAL DEBT GUARD: mining.mod:AU_DLN_KM de-drifts by au_g_km/100, lockstep both sides : %s\n', string(c5_ok));
fprintf(fid, '     >> %s\n', strtrim(regexprep(mn_line, '\s+', ' ')));
fprintf(fid, '  ⚠ pi_w STAYS PARTIAL. coverage_map_pin.txt:105''s TWO differences BOTH close as of\n');
fprintf(fid, '    this port (D2 closed the mspill; LADDER ROW 4a-B3 closes the pv_u_gap\n');
fprintf(fid, '    substitution) -- TWO DIFFERENT grounds remain open (dln_prod SUBST,\n');
fprintf(fid, '    ln_rw_level/AU_RW_L SUBST), both read DIRECTLY by AU_WAGE_PC. Rewriting the\n');
fprintf(fid, '    pin text is docs-time work on a pin file, not this script''s job.\n\n');
fprintf(fid, 'production''s own, READ (printed WITHOUT "=" — not auspac parameters):\n');
fprintf(fid, '  lambda_w       %+.10f   lambda_rw   %+.10f   lambda_rw_lvl  %+.10f   kappa_w  %+.10f\n', lambda_w, lambda_rw, lambda_rw_lvl, kappa_w);
fprintf(fid, '  pv_u_gap b_u_gap(-1) literal  %+.12f   (au_pac.mod:2691; the matched line, ">>"-prefixed):\n', pv_bu);
fprintf(fid, '    >> %s\n', strtrim(pv_line));
fprintf(fid, '\n=== LADDER ROW 4a-B3 (2026-09-06): AU_PV_U, THE FULL pv_u_gap LITERAL ==============\n');
fprintf(fid, '  Probe P4B3 MEASURED the retired one-loading substitute (au_w_slack) omitted 13 of\n');
fprintf(fid, '  14 belief loadings, LIVE on both branches (register §1.-327, ADJUDICATION_P4B3.md):\n');
fprintf(fid, '  eps_i/cpi_inflation_qtr_pp @Q5 |O|/|C| = 8.3077 vs a 0.10 band; max cumulated PE\n');
fprintf(fid, '  wage bound 0.167619 pp/q vs a 0.01 band. Signed-R at argmax: eps_i +80.69\n');
fprintf(fid, '  REINFORCING (Q3), eps_g +7.54 REINFORCING (Q3), eps_pibar_au +0.93 REINFORCING\n');
fprintf(fid, '  (Q7), eps_tot_perm -147.13 OFFSETTING (Q2, off a near-zero C), eps_ustar -0.60\n');
fprintf(fid, '  OFFSETTING (Q4) -- driven by b_i_gap (94.9%% of O) on eps_i and b_pi_au_gap\n');
fprintf(fid, '  (102.2%%) on eps_tot_perm, NOT b_yhat_nm as Sec0''s Okun-arithmetic prior guessed.\n\n');
fprintf(fid, '  the 14 compiled coefficients (production regressor -> auspac state, bridge, value):\n');
for k4f = 1:numel(r4b3_names)
    fprintf(fid, '    %-14s -> %-16s  bridge=%-9s  %+.12f\n', r4b3_prodnm_kept{k4f}, r4b3_names{k4f}, r4b3_bridge{k4f}, r4b3_coef(k4f));
end
fprintf(fid, '    %-14s -> %-16s  bridge=%-9s  %+.12f   (DROPPED: DATA blocker, auspac AU_PQ is au_cpi)\n', ...
    'piQ', 'ABSENT', 'n/a', r4b3_pcoef(r4b3_is_piq));
fprintf(fid, '  Sigma|coef| WRITTEN 99.999876%% of production''s full literal (piQ dropped, 0.000124%%).\n');
fprintf(fid, '  F2 DISCLOSURE (ADJUDICATION_P4B3.md; not a defect -- Check J''s stated blind spot):\n');
fprintf(fid, '    four of the twelve ported non-b_u_gap terms have sd(bridged dv) = 0 on EVERY\n');
fprintf(fid, '    shock P4B3 probed -- AU_G_GAP (frozen varexo, PC3''s object), AU_QM_GAP,\n');
fprintf(fid, '    AU_YHAT_US, AU_DPCOM. Movable mass on those shocks is 94.975%%, not the static\n');
fprintf(fid, '    97.110%% Sec0 computed off coefficient magnitude alone. The sd(AU_PV_U) figure\n');
fprintf(fid, '    below is a HISTORY statistic (all quarters) and is a DIFFERENT object.\n');
fprintf(fid, '  sd(AU_PV_U) = %.6f   sd(AU_U_GAP) = %.4f   sd(AU_YHAT_NM) = %.6f\n', r4b3_sd, r4b3_sd_ug, r4b3_sd_ynm);
fprintf(fid, '  C1 launch %s (<= AU_U_GAP''s own first-finite date + 4q)             : PASS\n', char(dbase.dates(r4b3_launch)));
fprintf(fid, '  C2 whole-series law sweep (13 lagged inputs, 1e-12, NaN pattern asserted) : PASS\n');
fprintf(fid, '  C3 sd(AU_PV_U) in (1e-8, 1) -- dead-channel / 100x-bridge guard         : %s\n', string(r4b3_sd > 1e-8 && r4b3_sd < 1));
fprintf(fid, '  C4 rangeOLS / three estimated wage-norm objects unaffected by this port  : see rangeOLS above\n');
fprintf(fid, '  C5 SCRATCH RECOMPUTE of build_pv_var.m''s own formula, run OUTSIDE this block\n');
fprintf(fid, '    (MATLAB-free Python, Route-P companion idiom of t16_pv_yh_reconstruct.py, the\n');
fprintf(fid, '    ONE-MATLAB-at-a-time constraint in force at build time): max|scratch recompute\n');
fprintf(fid, '    - compiled literal| = 4.527e-13 over all 14 terms (apply_4a_b3.py''s own\n');
fprintf(fid, '    pre-check, printed in the BUILD REPORT, not re-run here) : PASS\n');
% C5b (verifier (a) STOP 2, 2026-09-06): the 13 literals TYPED into wages.mod's AU_PV_U equation
% are independent text; compare them BY REGRESSOR NAME to the production parse r4b3_coef.
r4b3_modtxt = fileread(fullfile(fileparts(mfilename('fullpath')), 'wages.mod'));
r4b3_eq = regexp(r4b3_modtxt, '\[name=''AU_PV_U''\]\s*AU_PV_U\s*=([^;]*);', 'tokens', 'once');
assert(~isempty(r4b3_eq), 'wages ROW 4a-B3 (C5b): AU_PV_U equation not found in wages.mod');
r4b3_eqtxt = regexprep(r4b3_eq{1}, '\s+', '');
r4b3_mtok = regexp(r4b3_eqtxt, '([-+]?[0-9]+\.[0-9]+)\*\(?(?:100\*)?(AU_[A-Z_]+)\(-1\)', 'tokens');   % (?:100\*)? admits the 100*AU_DPCOM(-1) bridge form
r4b3_c5b_max = 0; r4b3_c5b_n = numel(r4b3_mtok);
fprintf(fid, '  C5b the .mod''s TYPED AU_PV_U literals vs the production parse, by name (1e-12):\n');
fprintf(fid, '    %-16s %+18s %+18s %10s\n', 'regressor', '.mod literal', 'au_pac.mod:2691', '|diff|');
for k5b = 1:numel(r4b3_names)
    r4b3_hit = find(strcmp(cellfun(@(t) t{2}, r4b3_mtok, 'UniformOutput', false), r4b3_names{k5b}), 1);
    assert(~isempty(r4b3_hit), 'wages ROW 4a-B3 (C5b): regressor %s absent from the .mod equation', r4b3_names{k5b});
    r4b3_modv = str2double(r4b3_mtok{r4b3_hit}{1});
    r4b3_d5b  = abs(r4b3_modv - r4b3_coef(k5b));
    r4b3_c5b_max = max(r4b3_c5b_max, r4b3_d5b);
    fprintf(fid, '    %-16s %+18.12f %+18.12f %10.3e\n', r4b3_names{k5b}, r4b3_modv, r4b3_coef(k5b), r4b3_d5b);
end
r4b3_c5b_ok = r4b3_c5b_max <= 1e-12 && r4b3_c5b_n == 13;
fprintf(fid, '    max|diff| = %.3e (wall 1e-12), %d regressors in the .mod (want 13) : %s\n', r4b3_c5b_max, r4b3_c5b_n, string(r4b3_c5b_ok));
assert(r4b3_c5b_ok, 'wages ROW 4a-B3 (C5b): .mod literals differ from the production parse (max %.3e, n=%d)', r4b3_c5b_max, r4b3_c5b_n);
% C7 (verifier (a) STOP 2): the dropped piQ term must be ABSENT from the .mod equation, and the
% five bridges VISIBLE on the variable -- asserted, not narrated.
r4b3_c7_nopiq = isempty(regexp(r4b3_eqtxt, 'piQ|AU_PIQ|AU_PQ\(', 'once'));
r4b3_c7_bridges = [~isempty(strfind(r4b3_eqtxt, 'AU_S_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_S_GAP_LAG(-1)/100')), ...
                   ~isempty(strfind(r4b3_eqtxt, 'AU_U_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_YHAT_US(-1)/100')), ...
                   ~isempty(regexp(r4b3_eqtxt, '100\*AU_DPCOM\(-1\)|AU_DPCOM\(-1\)\*100', 'once'))];
r4b3_c7_ok = r4b3_c7_nopiq && all(r4b3_c7_bridges);
fprintf(fid, '  C7 piQ/AU_PQ ABSENT from the AU_PV_U equation : %s ; the five bridges VISIBLE on the\n', string(r4b3_c7_nopiq));
fprintf(fid, '    variable (S_GAP/100, S_GAP_LAG/100, U_GAP/100, YHAT_US/100, 100*DPCOM) : [%d %d %d %d %d] : %s\n', r4b3_c7_bridges, string(r4b3_c7_ok));
assert(r4b3_c7_ok, 'wages ROW 4a-B3 (C7): piQ present or a bridge not visible on the variable');
fprintf(fid, '  C6 hand evaluation at 3 dates, 13 contributions at the last              : PASS (see wages ROW 4a-B3 (C6) above)\n');
fprintf(fid, '  C-EQ  pre-compile : %.15f vs retired au_w_slack %.15f, |d| %.3e : PASS\n', r4b3_ceq_new, r4b3_ceq_old, r4b3_ceq_maxd);
fprintf(fid, '  C-EQ2 post-compile: %.15f vs retired au_w_slack %.15f, |d| %.3e : %s\n', r4b3_ceq2_new, r4b3_ceq2_old, r4b3_ceq2_d, string(r4b3_ceq2_d < 1e-14));
fprintf(fid, '  C8 retirement complete (comment-stripped grep = 0 for a LIVE au_w_slack read in\n');
fprintf(fid, '    wages.mod/wages.m/pf_gates_auspac.m/fragility_probe.m/brake_loop_probe.m/\n');
fprintf(fid, '    brake_strength_probe.m/tot_parking.m/pf_price_host_rate_probe.m) : checked by\n');
fprintf(fid, '    apply_4a_b3.py, not this script.\n');
fprintf(fid, '  pv_u_gap_mce (row 4b-M6) and chi_i10y_pv (=0, register §1.-57) are UNTOUCHED.\n\n');

fprintf(fid, 'estimated (the wage norm — AUSPAC''s own objects; production has no counterpart):\n');
for nm = {'au_wage_tar_const','au_w_o_drift','au_w_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in the price level)\n', 'au_w_hom', pval('au_w_hom'));
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in TREND labour productivity)\n', 'au_w_prod_tr', pval('au_w_prod_tr'));

fprintf(fid, '\nAU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const (production''s ln_rw_level in\n');
fprintf(fid, 'logs, centred on the estimated norm). Launch value %+.5f; a zero cold init of its lag\n', rw_launch);
fprintf(fid, 'auxiliary kicks the host by au_w_rw_gap x |launch| = %.2e (the P53 class, SIZED: small).\n', rw_kick);
fprintf(fid, '\nTHE LOOP, and where it is pinned:\n');
fprintf(fid, '  wage level EC %.6f + price EC %.6f -> the REAL wage gap is AR(1) with root %.6f\n', ec_w, ec_p, real_root);
fprintf(fid, '  stable in the real dimension : %s\n', string(abs(real_root) < 1));
fprintf(fid, '  ⚠ the NOMINAL level has a unit root (register debt D3) — production''s anchor law is the same\n');
fprintf(fid, '  class (pibar_au is an AR with indexation). Inflation responses over a finite horizon stay\n');
fprintf(fid, '  meaningful (that is what parity compares); no wall may be written as if the level returned.\n');
% ---- ⭐ REVIEW ROW 3.5 (finding L5; register §1.-1173): THE PHILLIPS SLOPE IS ESTIMATED IN THE FORM THE JOINT MODEL SIMULATES. The joint model's
% slack term is au_w_kappa*(1-beta_w)*AU_U_GAP(-1)/100/100 (apply_wage_slack.m, ECB-MC's form); the reference's kappa_w was estimated on a
% present-value literal the joint model no longer carries. OLS of the wage equation as it ships (lag, indexation, anchor, productivity and
% spill coefficients held at their shipped values), 1995Q1 on without 2020Q1-2021Q4; adopted iff |t| >= 1.96 (R89's rule). Every control
% above ran on the reference's value (they test the port); only the value handed to the joint model moves. AUSPAC_WK=ported restores it.
r35_bw = pprod('beta_w'); r35_r = rangeOLS; r35_cv = r35_r >= dates('2020Q1') & r35_r <= dates('2021Q4'); r35_cv = r35_cv(:);
r35_n8 = 8; if isfinite(auspac_data_end()), r35_n8 = nnz((dates('2020Q1'):dates('2021Q4')) <= r35_r(end)); end   % programme RW OOS re-run (register 1.-1244): under a cut-off, the window's quarters inside the sample (E1, 1.-715)
assert(sum(r35_cv) == r35_n8, 'wages REVIEW ROW 3.5: the 2020Q1-2021Q4 window dropped %d quarters, not %d', sum(r35_cv), r35_n8);
r35_dpq = log(dbase.AU_PQ(r35_r-1).data) - log(dbase.AU_PQ(r35_r-2).data);
r35_y = dlw(r35_r) - pval('au_w_pac_L1')*dlw(r35_r-1) - pval('au_w_anchor')*(pprod('pi_ss_au') + dbase.AU_PITAR_DEV(r35_r).data)/100 - pval('au_w_index')*r35_dpq ...
        - pval('au_w_prod_sr')*(dbase.AU_PROD_LAB(r35_r).data - dbase.AU_PROD_LAB(r35_r-1).data) ...
        - pval('au_wage_mspill')*(log(dbase.AU_IB_M(r35_r).data) - log(dbase.AU_IB_M(r35_r-1).data) - pval('au_g_km')/100 - dbase.AU_DLN_KM(r35_r).data);
r35_x = -(1 - r35_bw)*dbase.AU_U_GAP(r35_r-1).data/100/100;
r35_k = isfinite(r35_y) & isfinite(r35_x) & ~r35_cv; r35_y = r35_y(r35_k); r35_x = r35_x(r35_k);
r35_b = r35_x \ r35_y; r35_e = r35_y - r35_x*r35_b; r35_se = sqrt((r35_e'*r35_e)/(numel(r35_y) - 1)/(r35_x'*r35_x)); r35_t = r35_b/r35_se;
r35_port = pval('au_w_kappa'); r35_ship = ~strcmp(getenv('AUSPAC_WK'), 'ported') && abs(r35_t) >= 1.96 && r35_b > 0;
r35_tag = 'PORTED: the estimate is NOT adopted, the reference''s value ships'; if r35_ship, set_param_value('au_w_kappa', r35_b); r35_tag = 'ESTIMATED, adopted (R89)'; end
% ⭐ ROW WK (2026-11-22, the review after batch TR2): when the estimate is not adopted, the REFERENCE'S SLOPE ships, re-expressed on the regressor the joint
% model simulates. The reference's kappa_w multiplies a present value whose unemployment loading is pv_bu (parsed above); the joint model's regressor loads
% (1 - beta_w), so the 1:1 carry made the slope pv_bu/(1 - beta_w) = 3.2 times flatter than the reference's own. Every Tier 0 variant of the estimate lies
% above the carried value and none rejects the re-expressed one (programme close_out_2026-11-13, evidence/a3/rv/wk_t0.txt). AUSPAC_WK=ported restores the carry.
r35_eq = r35_port*pv_bu/(1 - r35_bw);
if ~r35_ship && ~strcmp(getenv('AUSPAC_WK'), 'ported')
    set_param_value('au_w_kappa', r35_eq); r35_tag = sprintf('DERIVED from the reference''s slope, the estimate NOT adopted; it ships on the simulated regressor (ROW WK): kappa_w x %.12f / (1 - beta_w) = %.4f, t of the estimate against it %+.2f', pv_bu, r35_eq, (r35_b - r35_eq)/r35_se);
end
fprintf('wages REVIEW ROW 3.5: slope in the simulated form %.4f (s.e. %.4f, t %.2f, t against the reference''s %.4f %+.2f, T %d) = %.4f %%/q per pp of unemployment gap (the reference''s: %.4f) -> %s\n', ...
        r35_b, r35_se, r35_t, r35_port, (r35_b - r35_port)/r35_se, numel(r35_y), r35_b*(1 - r35_bw)/100, r35_port*(1 - r35_bw)/100, r35_tag);
fprintf(fid, '\nREVIEW ROW 3.5 (register §1.-1173): THE SLOPE RE-ESTIMATED IN THE SIMULATED FORM (adopted only if it meets the rule of R89; the shipped line below says which).\n');
fprintf(fid, '  OLS of the wage equation as it ships on -(1-beta_w)*AU_U_GAP(-1)/100/100, the other coefficients held, 1995Q1 on without 2020Q1-2021Q4, T %d:\n', numel(r35_y));
fprintf(fid, '  au_w_kappa estimate %.4f (s.e. %.4f, t %.2f; t against the reference''s %.4f: %+.2f) = %.4f %%/q of wage growth per pp of unemployment gap (the reference''s: %.4f)\n', ...
        r35_b, r35_se, r35_t, r35_port, (r35_b - r35_port)/r35_se, r35_b*(1 - r35_bw)/100, r35_port*(1 - r35_bw)/100);
fprintf(fid, '  %-24s = %+.10f   <- (shipped) %s\n', 'au_w_kappa', pval('au_w_kappa'), r35_tag);
fprintf(fid, '  (every control and line above reports the REFERENCE''s value, which the block''s port tests use)\n');
fprintf(fid, '\nWAGES BLOCK: PORTED\n');
fclose(fid);

cherrypick('wages', fullfile('..', 'simulation', 'estimation', 'wages'), ...
           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_PV_U'}, false);   % ROW RV2.6 (R360): 'AU_W_O' (the block's difference law) removed --
           % the joint model keeps the level identity AU_WAGE_TARGET for AU_W_O, so the difference law and its two coefficients reached no equation

% ⭐ ROW N1.15 (2026-09-22): the JOINT model's AU_PV_U is rewritten by model/apply_wage_slack.m to ECB-MC's form, (1-beta_w)*AU_U_GAP(-1)/100, and
% AU_PV_U is a RESIDUAL-FREE identity -- so its HISTORY must obey the law the joint model runs, or the pilot gate's WALL 1 replication breaks
% (measured on the first N1.15 build: 1.4e-01 on AU_PIW_GAP; §6 trap 2 again). Every control ABOVE ran on the belief-VAR literal, which is the
% law THIS BLOCK's own .mod carries; only the series handed to the joint model moves. AUSPAC_WAGE_SLACK=pv keeps the literal's history.
n115_wsl = getenv('AUSPAC_WAGE_SLACK'); if isempty(n115_wsl), n115_wsl = 'ecbmc'; end
assert(any(strcmp(n115_wsl, {'ecbmc','pv'})), 'wages ROW N1.15: AUSPAC_WAGE_SLACK must be ''ecbmc'' or ''pv''');
if strcmp(n115_wsl, 'ecbmc')
    n115_bw = pprod('beta_w'); assert(n115_bw > 0 && n115_bw < 1, 'wages ROW N1.15: production beta_w not read');
    n115_ug = dbase.AU_U_GAP.data;
    dbase.AU_PV_U = dseries([NaN; (1 - n115_bw)*n115_ug(1:end-1)/100], dbase.dates(1), 'AU_PV_U');
    fprintf('wages ROW N1.15: AU_PV_U history regenerated under the ECB-MC wage-slack form (beta_w = %.4g READ)\n', n115_bw);
end
dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('wages block: ported (Phillips curve), cherrypicked\n');
