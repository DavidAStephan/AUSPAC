function apply_live_n_target(modpath, root, legs)
% ⛔ [superseded 2026-09-23, ROW IG5: this header said 'NOT CALLED BY ANY BUILDER SINCE 2026-09-16' -- FALSE since ROW N1.12:
%   build_joint.m and build_joint_pf.m BOTH call it, with legs = AUSPAC_NLEG]. Row 12.7 was KILLED on L97B (register §1.-450).
% Kept because its two findings stand (the belief-VAR constraint; build_joint_pf's independent
% aggregate() call) and because any re-attempt must start from ONE shared implementation.
% apply_live_n_target -- ROW 12.7 (2026-09-16, register §1.-448): put production's LIVE
% EMPLOYMENT TARGET into an aggregated joint .mod, in place.
%
%   apply_live_n_target(modpath, root)
%
% THE OBJECT. Production's employment target (au_pac.mod:2199):
%     n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem/w_qn_nm)*a_n_y + (ln_rw_level/100)*a_n_rw
%           + a_n_pop*dln_pop_bar(-1)
% AUSPAC carried only a damped proxy of the second term -- `au_l_hat_y*AU_YHAT_NM(-1)`, the
% RAW non-mining gap rather than production's demand-determined one over the market share -- and
% NO real-wage leg at all. Row 10.2m put production's form into build_joint_mce.m, the MCE-ONLY
% generator, so at L96B the MCE column read the live target and R0 and HY read the proxy.
%
% MEASURED NEED (§1.-448, L96B class table):
%   eps_g/unemployment_gap_pp  band -0.44..-0.19   MCE -0.1123 RIGHT   R0 +0.1584  HY +0.1570 WRONG
%   eps_g/policy_rate_ann_pp   band +0.22..+0.28   MCE +0.0733 RIGHT   R0 -0.0651  HY -0.0632 WRONG
% A government spending increase RAISES unemployment and CUTS the policy rate in two of three
% regimes, and this equation is the only structural difference between the columns.
%
% ⛔⭐⭐⭐ WHY THIS IS A SHARED FUNCTION AND NOT INLINE CODE -- MEASURED, ON BATTERY L97A.
% The first build put the rewrite inline in build_joint.m only. `build_joint_pf.m` calls
% aggregate() INDEPENDENTLY -- it does NOT read consumption_joint.mod -- so the PF variant kept
% the proxy and never got the three parameters. The battery died at:
%     pf_phase0_probe: endogenous sets differ
% because `AU_RW_L(-1)` creates a lag AUXILIARY in one model and not the other. ⭑ TWO CALL SITES
% THAT MUST AGREE ARE A DRIFT HAZARD, so there is now ONE implementation and both call it. The
% generated text is identical by construction rather than by inspection.
%
% ⛔ IT CANNOT GO IN blocks/employment.mod. AU_N_HAT is a member of the BELIEF VAR `esat_n`
% there (employment.mod:179), and a VAR equation's RHS may read only that VAR's own members;
% AU_YHAT_NM_DEM and AU_RW_L are not members, so the preprocessor refuses the block:
%     'in Equation AU_N_HAT. A VAR model may not have lagged or leaded exogenous variables'
% That is correct behaviour. The belief VAR is the EXPECTATION COMPANION -- minted, frozen
% (h_pac_* literals, Check F, Tier-3 Leg A), deliberately simplified. Its job is to FORECAST
% this target, not to be it. aggregate() strips every var_model, which is why the live form is
% legal here and not there.
%
% ⚠ UNITS: AU_YHAT_NM_DEM and AU_RW_L are both LOG levels (fraction class), as is the target.
% Production's /100 bridges its PERCENT ln_rw_level, which AUSPAC does not carry -- so NO
% bridge belongs here, and adding one would be a 100x error (CLAUDE.md's two unit classes).

% ROW N1.12 (2026-09-21, register 1.-492): legs = 'demand' applies production's DEMAND leg ONLY; 'both' (the row 12.7 form) keeps the real-wage leg.
% WHY DEMAND-ONLY. Row 12.7 was KILLED on L97B by the D3 ratchet -- five lost class signs, four on eps_pQ_nm, ALL THROUGH AU_RW_L (register
% 1.-450): the demand leg met its eps_g promise exactly and was never the problem. MEASURED NEED, in the TRANSITION of a permanent productivity
% shock (lr_probe LR_DUMP): with the damped proxy, R0 and HY employment RISES +0.26 % at Q8 and unemployment FALLS -0.23 pp -- only the
% ESTIMATED NEGATIVE short-run leg (b5_n = -0.0231) operates, because production offsets it through THIS target -- and the policy rate is RAISED
% into a -0.67 % output gap. With the demand leg: unemployment +0.21 pp at Q4 (MCE's sign, and the textbook's), the policy rate CUT -0.10 pp,
% and the long run unchanged (GDP +0.980, capital +0.997, u-gap -0.002). It REQUIRES a baseline whose demand gap closes: on 'hosts', which
% parks that gap at -4.7 % for ever, it parks the u-gap at +2.16 pp -- which is why auspac_baseline's default moved to 'rebase' in the same row.
assert(nargin >= 2, 'apply_live_n_target: (modpath, root) both required');
if nargin < 3 || isempty(legs), legs = 'both'; end
% ROW N1.13 (register 1.-493): legs = 'ygap' is 'demand' with the LEVEL output gap AU_Y_GAP(-1) in place of the accumulator. MEASURED NEED (1.-492):
% AU_YHAT_NM_DEM is a fixed-weight growth integrator with no error correction (au_theta_dem = 0, RULED 1.-220). It sits at +0.41 % at Q200 on the
% no-shock path while AU_Y_GAP is ~0, and after a permanent productivity shock in HY it parks OPPOSITE-SIGNED to AU_Y_GAP (+0.0043 against
% -0.0121), so the target raises employment, the Taylor rule raises the rate into a negative output gap, and investment parks at 0.93.
% NO /au_w_qn_nm: AU_Y_GAP is the ECONOMY-WIDE gap (on impact -0.672 against the accumulator's -0.435/0.583 = -0.745), not the market share of it.
% ROW N1.14 (register 1.-500): 'ygap_rw' = 'ygap' plus the real-wage leg -- ECB-MC's n* = ... + y - w, with production's a_n_rw READ.
assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw', 'gapt', 'gapm'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'', ''gapt'', ''gapm'' or ''both''');
assert(isfile(modpath), 'apply_live_n_target: %s does not exist', modpath);

txt = fileread(modpath);

% ---- the two coefficients, READ from the compiled production model, never typed -------------
PJ    = jsondecode(fileread(fullfile(root, '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
a_n_rw  = pprod('a_n_rw');
n_mkt_w = 1;   % ROW IG5 (register 1.-553): the host IS market employment, so its target's live legs carry weight 1 (was production's market clone weight)
% Range-asserted, because a sign flip in a_n_rw would silently turn a real-wage RISE into an
% employment RISE and every wall in the battery would still pass.
assert(a_n_rw < 0, ['apply_live_n_target ROW 12.7: production a_n_rw is no longer negative ' ...
                    '-- re-derive the real-wage leg before porting it']);
assert(n_mkt_w > 0 && n_mkt_w <= 1, ...
       'apply_live_n_target ROW 12.7: the market employment share is not a share (%g)', n_mkt_w);

% ---- the equation ---------------------------------------------------------------------------
% ⚠ The anchor is the AGGREGATED spelling. aggregate() re-prints expressions: the block writes
% `au_l_hat_y*AU_YHAT_NM(-1)` and the joint model carries `AU_YHAT_NM(-1)*au_l_hat_y`.
anc  = 'AU_YHAT_NM(-1)*au_l_hat_y';   % ROW SP.C1: the hours host's hat
ancO = 'au_l_hat_y*au_l_hat_okun*AU_U_GAP(-1)/100';   % ROW SP.DY1a (R335, register §1.-1004): the companion's forcing since the estimated Okun map
if isempty(strfind(txt, anc)) && numel(strfind(txt, ancO)) == 1, anc = ancO; end   % exactly one of the two spellings; the nhit assert below still holds
if strcmp(legs, 'ygap_rw')
    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_l_hat_y+au_n_rw*AU_RW_L(-1))';   % ROW SP.C1 (R212): the HOURS target carries the FULL cyclical requirement (theta_h left with ROW DH3's heads target)   % ROW DH3 (R133: hours absorb theta_h of the gap leg)   % build_joint_mce.m recognises THIS EXACT STRING too
elseif strcmp(legs, 'gapt')
    % ⭐ R375 (register §1.-1070, the principal): the output gap in the CURRENT quarter, the real-wage leg with the record's partial adjustment --
    % AU_L_HAT - AU_Y_GAP = rho*(AU_L_HAT(-1) - AU_Y_GAP(-1)) + au_n_rw*AU_RW_L(-1); long run 1 and -au_ces_sigma as under ygap_rw.
    % ygap_rw put the hours target 4-6 quarters behind the output gap (§1.-1068); R374's immediate real-wage leg was killed at D3 (§1.-1069).
    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)+au_n_rw*AU_RW_L(-1))';
elseif strcmp(legs, 'gapm')
    % ⭐ REVIEW ROW 3.1 (R434 delegation, register §1.-1169; first review L2, second review N3): 'gapt' with the MARKET sector's own output gap,
    % AU_YHAT_NM_DEM/au_w_qn_nm = log AU_Q_NM - its potential (a LEVEL-defined gap since the rebase, type longrun; N1.13's objection was to the
    % accumulator it then was), in place of the economy-wide AU_Y_GAP: market hours are the labour input of market output, and the aggregate gap
    % carries mining, farm and non-market output whose heads are set by their own laws. build_joint_mce.m recognises THIS EXACT STRING (ancGM) and
    % marks the reference object with au_l_ref_m = 1 for pf_uref_auspac / pf_solve_auspac / condition_path_surprise.
    live = 'au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm+au_n_rw*AU_RW_L(-1))';
elseif strcmp(legs, 'ygap')
    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';   % ROW DH3 (R133)   % build_joint_mce.m recognises THIS EXACT STRING too
elseif strcmp(legs, 'demand')
    live = 'au_nlive*au_n_mkt_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_l_hat_y';   % build_joint_mce.m recognises THIS EXACT STRING as the base's anchor
else
live = ['au_nlive*au_n_mkt_w*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_l_hat_y' ...
        '+au_n_rw*AU_RW_L(-1))'];
end
nhit = numel(strfind(txt, anc));
assert(nhit == 1, ['apply_live_n_target ROW 12.7: expected exactly ONE proxy term in %s, ' ...
                   'found %d. Zero means the target is already live (this ran twice, or the ' ...
                   'block changed); more than one means the anchor is no longer unique.'], ...
       modpath, nhit);
txt = strrep(txt, anc, live);
if strcmp(anc, ancO)   % ROW SP.DY1a: the Okun map is the BELIEF companion's forcing only (it reaches the joint model through the minted h_pac_l_component2_*
    % literals); the live law replaces it here, so its parameter would be declared and read by nothing. Remove both lines; assert nothing reads it.
    nd = numel(regexp(txt, '^\tau_l_hat_okun\n', 'lineanchors')); na = numel(regexp(txt, '^au_l_hat_okun = [^\n]*\n', 'lineanchors'));
    assert(nd == 1 && na == 1, 'apply_live_n_target ROW SP.DY1a: au_l_hat_okun declared %d / assigned %d times (expected 1 / 1)', nd, na);
    txt = regexprep(txt, '^\tau_l_hat_okun\n', '', 'once', 'lineanchors'); txt = regexprep(txt, '^au_l_hat_okun = [^\n]*\n', '', 'once', 'lineanchors');
    assert(isempty(regexp(txt, '(?<![A-Za-z0-9_])au_l_hat_okun(?![A-Za-z0-9_])', 'once')), 'apply_live_n_target ROW SP.DY1a: au_l_hat_okun still referenced');
end

% ---- the three parameters, declared and assigned ---------------------------------------------
% au_w_qn_nm is NOT declared here: the supply block already supplies it to every joint model,
% and re-declaring it would shadow that value (Check D).
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_w_qn_nm\s*=', 'once')), ...
       'apply_live_n_target ROW 12.7: au_w_qn_nm is not assigned by the aggregated model');
n0  = numel(txt);
if any(strcmp(legs, {'demand','ygap'})), pdecl = sprintf('\tau_nlive\n\tau_n_mkt_w\n'); else, pdecl = sprintf('\tau_nlive\n\tau_n_mkt_w\n\tau_n_rw\n'); end
txt = regexprep(txt, '^parameters\n', ['parameters' newline pdecl], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_live_n_target ROW 12.7: the parameters were not declared');
asg = sprintf(['au_nlive = 1;   // ROW 12.7: 1 = production''s live employment target; ' ...
               '0 recovers the retired damped proxy\n' ...
               'au_n_mkt_w = %.16g;   // the MARKET weight on the live employment target (1 under the default ygap_rw form; ' ...
               'share_n_nm - share_n_nmk - share_n_ag under the retired demand form)\n' ...
               'au_n_rw = %.16g;   // the real-wage loading (production a_n_rw, READ; under ygap_rw the CES-derived value, set below)\n'], n_mkt_w, a_n_rw);
if any(strcmp(legs, {'ygap_rw', 'gapt', 'gapm'}))   % ROW 3.1: gapm too   % R375: gapt carries the same derived real-wage loading   % ROW N1.14b: the real-wage coefficient is the model's OWN CES elasticity, as a parameter EXPRESSION (DERIVED, never typed)
    assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_ces_sigma\s*=', 'once')) && ~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_l_hat_rho\s*=', 'once')), ...
           'apply_live_n_target ROW N1.14b: au_ces_sigma / au_l_hat_rho are not assigned by the aggregated model');
    asg = sprintf(['au_nlive = 1;   // ROW N1.12: 1 = the live legs of the employment target; 0 switches them off\n' ...
                   'au_n_mkt_w = %.16g;   // ROW IG5: IMPOSED 1 -- the host IS market employment (production''s clone weight share_n_nm - share_n_nmk - share_n_ag retired)\n' ...
                   'au_n_rw = 0;   // REVIEW ROW 3.2a (R434, register §1.-1168): the real-wage leg OFF. Since ROW WP3 AU_RW_L is minus the MARKUP gap, so the leg hired into a cost push; a relative-factor-price leg is the open design. [superseded] -au_ces_sigma*(1-au_l_hat_rho) (ROW N1.14b)\n'], n_mkt_w);
end
if any(strcmp(legs, {'demand','ygap'}))
    asg = sprintf(['au_nlive = 1;   // ROW N1.12: 1 = production''s DEMAND leg in the employment target; 0 switches it off\n' ...
                   'au_n_mkt_w = %.16g;   // ROW IG5: IMPOSED 1 -- the host IS market employment (production''s clone weight share_n_nm - share_n_nmk - share_n_ag retired)\n'], n_mkt_w);
end
if any(strcmp(legs, {'ygap'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it (ROW SP.C1: ygap_rw no longer does)
    txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_theta_h\n')], 'once', 'lineanchors');
    asg = [asg sprintf('au_theta_h = 0.3230;   // ROW DP1 (R138, register 1.-680): the HOURS share of the cyclical labour requirement; desired heads load (1 - theta_h) on the output gap (ROW DH3). ESTIMATED: S3 = the dynamic hours-per-worker-gap regression excluding 2020Q1-2021Q4 (the JobKeeper hours collapse), long-run 0.3230, s.e. 0.1578, t 2.05, N 123 (research/dd_form_deployment_hardening_2026-09-28/evidence/dh3/theta_h_fit.txt); S3 made the deciding specification by the principal (R138); was the FR-BDF-derived 0.0909 (R133)\n')];
end
n0  = numel(txt);
txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_live_n_target ROW 12.7: the parameters were not assigned');

fid = fopen(modpath, 'w');
assert(fid > 0, 'apply_live_n_target: cannot write %s', modpath);
fwrite(fid, txt);
fclose(fid);

[~, nm, ext] = fileparts(modpath);
fprintf('apply_live_n_target ROW 12.7: live employment target applied to %s%s (au_n_mkt_w %.6g, au_n_rw %.6g)\n', ...
        nm, ext, n_mkt_w, a_n_rw);
end
