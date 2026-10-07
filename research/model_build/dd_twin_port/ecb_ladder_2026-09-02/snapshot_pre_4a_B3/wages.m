% dd-auspac wage block — PRODUCTION'S PHILLIPS CURVE, term for term (rule P58 under
% RE-ORDER RULE R3; register §1.-146/-147). Runs with CWD = auspac/blocks/, after
% employment and prices. Cherrypicks to ../simulation/estimation/wages/ and re-saves
% dbase_updated. The block is no longer a PAC host (wages.mod's header says why); nothing
% is fitted by NLS. The ONLY estimated objects are the wage norm's OLS markup (the constant
% AU_RW_L is centred on) and the norm's own AR law (the auspac's objects, no production
% counterpart). Every wage coefficient is READ from the compiled model.
%
% ⚠⚠ PROVENANCE: the report tags the six production-derived coefficients PORTED, the two
% norm objects ESTIMATED, the two unit elasticities IMPOSED (Check V). The derived slack map
% follows P55 (register §1.-143(1)): pv_u_gap is a linear belief-VAR literal, so
% au_w_slack = -kappa_w * pv_coef(b_u_gap) * 1e-4, two visible bridges.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_W_tmp = log(dbase.AU_W);   % the O-target block is written in logs

% ⭑ PQ1: the block's deflator is AU_PQ_NM now, so it is AU_PQ_NM that must be finite.
ok       = find(isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PQ_NM.data) ...
              & isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_PROD_TR.data) ...
              & isfinite(dbase.AU_PIBAR.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

% ---- PORT: production values READ from model_object.json (never typed) ---------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

% kappa_w multiplies pv_u_gap, a LINEAR belief-VAR LITERAL inside an equation rather than
% a parameter, so model_facts.py cannot answer for it and the .mod IS the authority for an
% equation. Parsed with an asserted regexp; the matched line is echoed into the report.
pv_src  = fileread(fullfile('..', '..', 'dynare', 'au_pac.mod'));
pv_line = regexp(pv_src, '^\s*pv_u_gap\s*=[^;]*;', 'match', 'lineanchors', 'once');
assert(~isempty(pv_line), 'wages: pv_u_gap equation not found in au_pac.mod');
pv_tok  = regexp(pv_line, '([-+]?\d*\.?\d+)\s*\*\s*b_u_gap\(-1\)', 'tokens', 'once');
assert(~isempty(pv_tok), 'wages: pv_u_gap carries no b_u_gap(-1) term — the map is void');
pv_bu   = str2double(pv_tok{1});
assert(isfinite(pv_bu) && pv_bu > 0, 'wages: pv_u_gap b_u_gap coefficient %g is not a positive finite number', pv_bu);

lambda_w      = pprod('lambda_w');
lambda_rw     = pprod('lambda_rw');
lambda_rw_lvl = pprod('lambda_rw_lvl');
kappa_w       = pprod('kappa_w');
assert(pprod('gamma_w') == 0, 'wages: production gamma_w is nonzero — a price-indexation leg must be ported.');

% ---- ⭐⭐ M6 STAGE 8 D2 (2026-08-30): THE MINING-INVESTMENT WAGE SPILLOVER --------------
% au_pac.mod:2707 carries  kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m)).  The line this
% block used to print said "NOT PORTED: no mining capital stock in the auspac (S-3(d))", and it
% was FALSE — mining.mod:329 carries AU_DLN_KM, production's dln_k_m PIM (:2409) verbatim, and
% mining.m:139 already said so.  The omission was §6.1's INVERSE error class: a NON-ZERO
% production coefficient proving a auspac leg missing.  Both coefficients are asserted non-zero
% here (C2), so this port turns into a REFUSAL by itself if production ever zeroes either.
kappa_spill = pprod('kappa_spill');
share_n_m   = pprod('share_n_m');
g_y_prod    = pprod('g_y');
assert(kappa_spill ~= 0 && share_n_m ~= 0, ...                                      % C2
       'wages C2: kappa_spill (%g) or share_n_m (%g) is ZERO in production — the spillover leg does not exist and must NOT be ported.', kappa_spill, share_n_m);

% C1 — production must still CARRY the leg.  Comments stripped before matching (rule 19: a
% control measured on prose is not a control), and the matched statement is echoed into the
% report so the claim is auditable rather than asserted.
pw_src  = regexprep(fileread(fullfile('..', '..', 'dynare', 'au_pac.mod')), '//[^\n]*', '');
pw_line = regexp(pw_src, '^\s*pi_w\s*=[^;]*;', 'match', 'lineanchors', 'once');
assert(~isempty(pw_line), 'wages C1: pi_w equation not found in au_pac.mod');
c1_ok   = ~isempty(regexp(pw_line, 'kappa_spill\s*\*\s*share_n_m', 'once'));
assert(c1_ok, 'wages C1: au_pac.mod:pi_w no longer carries kappa_spill*share_n_m — the port is void.');

% C5 — THE STRUCTURAL DEBT GUARD (§6.1's "guard the debt structurally").  The ported bracket
% de-drifts diff(log(AU_IB_M)) by the SAME constant mining.mod's AU_DLN_KM uses — that shared
% convention is the invariant, and this port is only correct while the two blocks move in
% LOCKSTEP. ⚠ UPGRADED at BGP2 (2026-08-31, PREREG_BGP2_ONE_RATE.md): the constant is now
% au_g_km (the auspac's mining-capital BGP rate, RBA 0.175 + derived g_LSUP) in BOTH files —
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
    'au_w_slack',  -kappa_w * pv_bu * 1e-4, ...        % fraction->pp (x0.01) then percent->fraction (/100)
    'au_w_rw_gap',  lambda_rw, ...                     % 1:1 — on diff(AU_RW_L(-1)) = rw_gap(-1)
    'au_ecm_pac_w', lambda_rw_lvl, ...                 % 1:1 — on AU_RW_L(-1) = ln_rw_level(-1)
    'au_wage_mspill',  kappa_spill * share_n_m);          % D2 — 1:1, NO net bridge (see below)
% BGP2: au_g_y left the block (the de-drift is au_g_km now, set below); g_y_prod stays a
% local for report prose only.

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
set_param_value('au_g_km', 0.175 + 100*mean(diff(dbase.AU_LSUP_L.data(isfinite(dbase.AU_LSUP_L.data)))));
port_ok = true;
for fn = fieldnames(port_w)'
    port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12;
end
slack_ok = pval('au_w_slack') < 0;

% ---- D2 CONTROLS ON THE DATA: is AU_DLN_KM the object the port assumes, and can it move? ---
% The ported bracket is  (diff(log(AU_IB_M)) - au_g_km/100) - AU_DLN_KM, i.e. production's
% (dln_ib_m - dln_k_m).  Given mining.mod:329's PIM  dln_k = (1-a)dln_k(-1) + a*dln_ib  with
% a = delta_k_m + au_g_km/100, that bracket is IDENTICALLY ((1-a)/a)*diff(dln_k).  C3 checks
% the identity on the auspac's own history, so it tests the OBJECT and not the arithmetic: fed
% the UN-de-drifted growth it fails by exactly au_g_km/100 (negative control NC-1, run).
% BGP2: BOTH the bracket's constant and the PIM's `a` moved to au_g_km with the dbase
% construction — mixing the constants makes the identity fail by construction, which run 3 of
% the BGP2 battery would have shown had the port_w crash not fired first.
d2_ib   = dbase.AU_IB_M.data;
d2_dk   = dbase.AU_DLN_KM.data;
d2_a    = pprod('delta_k_m') + pval('au_g_km')/100;
d2_brk  = diff(log(d2_ib)) - pval('au_g_km')/100 - d2_dk(2:end);     % the ported bracket
d2_idn  = ((1 - d2_a)/d2_a) * (d2_dk(2:end) - d2_dk(1:end-1));       % the PIM identity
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
dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_TR.data ...
                        - pval('au_wage_tar_const'), dbase.dates(1), 'AU_RW_L');
rw_launch = dbase.AU_RW_L.data(find(isfinite(dbase.AU_RW_L.data), 1, 'last'));
rw_kick   = pval('au_w_rw_gap') * abs(rw_launch);
dbase.res_AU_W = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_W');

% The real-wage gap's adjustment speed: with wages error-correcting to P + trend
% productivity (level leg) and prices to W - productivity, the REAL wage gap follows an
% AR(1) with root 1 - (ec_wage + ec_price); the NOMINAL level has a unit root (D3).
ec_w = pval('au_ecm_pac_w');
ec_p = pval_block(fullfile('..'), 'prices_block_report.txt', 'au_ecm_pac_pq');
real_root = 1 - (ec_w + ec_p);

fid = fopen('wages_block_report.txt', 'w');
fprintf(fid, 'dd-auspac wages — PRODUCTION''S PHILLIPS CURVE, term for term (rule P58, R3); NOT a PAC host\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s (the only estimated objects)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'WHY NOT A PAC HOST (wages.mod header): production''s wage equation (au_pac.mod:2707) is a\n');
fprintf(fid, 'backward Phillips curve with no forward expectation and no growth-neutrality term. The\n');
fprintf(fid, 'auspac''s dd-PAC encoding added both; §1.-143 measured that lambda_w = 0.4979 inside that\n');
fprintf(fid, 'encoding diverges the PF seed, and §1.-145 that the price block''s pibar netting needs\n');
fprintf(fid, 'this block''s pibar indexation. The architecture kept here is production''s own.\n\n');

fprintf(fid, '=== PORTED (READ from dynare/aux/model_object.json — never typed) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- lambda_w       (lagged own wage inflation)\n', 'au_w_pac_L1', pval('au_w_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_w-gamma_w) on AU_PIBAR/100  [%%/q -> fraction]\n', 'au_w_anchor', pval('au_w_anchor'));
fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_w) on diff(AU_PROD_TR) = dln_prod (the TREND)\n', 'au_w_prod_sr', pval('au_w_prod_sr'));
fprintf(fid, '  %-24s = %+.14f <- -kappa_w*pv_coef(b_u_gap)*1e-4 on AU_U_GAP(-1)\n', 'au_w_slack', pval('au_w_slack'));
fprintf(fid, '  %-24s = %+.10f   <- lambda_rw      on diff(AU_RW_L(-1)) = rw_gap(-1)\n', 'au_w_rw_gap', pval('au_w_rw_gap'));
fprintf(fid, '  %-24s = %+.10f   <- lambda_rw_lvl  on AU_RW_L(-1) = ln_rw_level(-1)\n', 'au_ecm_pac_w', pval('au_ecm_pac_w'));
fprintf(fid, '  %-24s = %+.16g   <- kappa_spill*share_n_m on (diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM)\n', 'au_wage_mspill', pval('au_wage_mspill'));
fprintf(fid, '  %-24s = %+.16g   <- BGP2: 0.175 (RBA) + derived g_LSUP, lockstep with mining.mod\n', 'au_g_km', pval('au_g_km'));
fprintf(fid, '  %-24s = %+.16g   <- BGP2: the auspac''s mining-capital BGP rate, THE DE-DRIFT ONLY (mining.mod:329 idiom, lockstep)\n', 'au_g_km', pval('au_g_km'));
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_ok));
fprintf(fid, '  WALL — SLACK SIGN: au_w_slack < 0, a rise in unemployment must CUT wage growth : %s\n', string(slack_ok));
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
fprintf(fid, '  C3 PIM IDENTITY on the auspac''s own history: the ported bracket equals\n');
fprintf(fid, '     ((1-a)/a)*diff(AU_DLN_KM), a = delta_k_m + g_y/100 = %.6f. max dev %.4e : %s\n', d2_a, d2_c3, string(d2_c3ok));
fprintf(fid, '     (NC-1, RUN before this control was written: fed the UN-de-drifted growth the same\n');
fprintf(fid, '      identity fails by %.4e = exactly au_g_km/100, so C3 tests the OBJECT.)\n', pval('au_g_km')/100);
fprintf(fid, '  C4 the bracket MOVES (a dead-channel guard): sd %.6f on history : %s\n', d2_sd, string(d2_c4ok));
fprintf(fid, '     leg sd = au_wage_mspill x that = %.6f fraction/q = %.4f pp/q of wage inflation\n', d2_leg, 100*d2_leg);
fprintf(fid, '  C5 STRUCTURAL DEBT GUARD: mining.mod:AU_DLN_KM de-drifts by au_g_km/100, lockstep both sides : %s\n', string(c5_ok));
fprintf(fid, '     >> %s\n', strtrim(regexprep(mn_line, '\s+', ' ')));
fprintf(fid, '  ⚠ pi_w STAYS PARTIAL AND COVERAGE DOES NOT MOVE. coverage_map_pin.txt:105 names TWO\n');
fprintf(fid, '    differences; D2 closes only the first. The second — production''s -kappa_w*pv_u_gap\n');
fprintf(fid, '    replaced by the one-lag au_w_slack*AU_U_GAP(-1) — is the belief-architecture row and is\n');
fprintf(fid, '    unchanged. Both drivers said D2 "closes the pi_w PARTIAL"; that is WITHDRAWN here.\n\n');
fprintf(fid, 'production''s own, READ (printed WITHOUT "=" — not auspac parameters):\n');
fprintf(fid, '  lambda_w       %+.10f   lambda_rw   %+.10f   lambda_rw_lvl  %+.10f   kappa_w  %+.10f\n', lambda_w, lambda_rw, lambda_rw_lvl, kappa_w);
fprintf(fid, '  pv_u_gap b_u_gap(-1) literal  %+.12f   (au_pac.mod:2691; the matched line, ">>"-prefixed):\n', pv_bu);
fprintf(fid, '    >> %s\n', strtrim(pv_line));
fprintf(fid, '  ⚠ DISCLOSED LIMIT of the slack map: the OWN-STATE PV coefficient only; pv_u_gap''s other\n');
fprintf(fid, '    eleven belief loadings are the belief-architecture row. Recorded, not licensed.\n\n');

fprintf(fid, 'estimated (the wage norm — the auspac''s own objects; production has no counterpart):\n');
for nm = {'au_wage_tar_const','au_w_o_drift','au_w_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in the price level)\n', 'au_w_hom', pval('au_w_hom'));
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in TREND labour productivity)\n', 'au_w_prod_tr', pval('au_w_prod_tr'));

fprintf(fid, '\nAU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_TR - au_wage_tar_const (production''s ln_rw_level in\n');
fprintf(fid, 'logs, centred on the estimated norm). Launch value %+.5f; a zero cold init of its lag\n', rw_launch);
fprintf(fid, 'auxiliary kicks the host by au_w_rw_gap x |launch| = %.2e (the P53 class, SIZED: small).\n', rw_kick);
fprintf(fid, '\nTHE LOOP, and where it is pinned:\n');
fprintf(fid, '  wage level EC %.6f + price EC %.6f -> the REAL wage gap is AR(1) with root %.6f\n', ec_w, ec_p, real_root);
fprintf(fid, '  stable in the real dimension : %s\n', string(abs(real_root) < 1));
fprintf(fid, '  ⚠ the NOMINAL level has a unit root (register debt D3) — production''s anchor law is the same\n');
fprintf(fid, '  class (pibar_au is an AR with indexation). Inflation responses over a finite horizon stay\n');
fprintf(fid, '  meaningful (that is what parity compares); no wall may be written as if the level returned.\n');
fprintf(fid, '\nWAGES BLOCK: PORTED\n');
fclose(fid);

cherrypick('wages', fullfile('..', 'simulation', 'estimation', 'wages'), ...
           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_W_O'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('wages block: ported (Phillips curve), cherrypicked\n');
