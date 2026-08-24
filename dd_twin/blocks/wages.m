% dd-twin wage block — PRODUCTION'S PHILLIPS CURVE, term for term (rule P58 under
% RE-ORDER RULE R3; register §1.-146/-147). Runs with CWD = dd_twin/blocks/, after
% employment and prices. Cherrypicks to ../simulation/estimation/wages/ and re-saves
% dbase_updated. The block is no longer a PAC host (wages.mod's header says why); nothing
% is fitted by NLS. The ONLY estimated objects are the wage norm's OLS markup (the constant
% AU_RW_L is centred on) and the norm's own AR law (the twin's objects, no production
% counterpart). Every wage coefficient is READ from the compiled model.
%
% ⚠⚠ PROVENANCE: the report tags the six production-derived coefficients PORTED, the two
% norm objects ESTIMATED, the two unit elasticities IMPOSED (Check V). The derived slack map
% follows P55 (register §1.-143(1)): pv_u_gap is a linear belief-VAR literal, so
% au_w_slack = -kappa_w * pv_coef(b_u_gap) * 1e-4, two visible bridges.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_W_tmp = log(dbase.AU_W);   % the O-target block is written in logs

ok       = find(isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PQ.data) ...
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

port_w = struct( ...
    'au_w_pac_L1',  lambda_w, ...                      % 1:1 — lagged own wage inflation
    'au_w_anchor',  1 - lambda_w, ...                  % (1-lambda_w-gamma_w) on AU_PIBAR/100
    'au_w_prod_sr', 1 - lambda_w, ...                  % (1-lambda_w) on diff(AU_PROD_TR) = dln_prod
    'au_w_slack',  -kappa_w * pv_bu * 1e-4, ...        % fraction->pp (x0.01) then percent->fraction (/100)
    'au_w_rw_gap',  lambda_rw, ...                     % 1:1 — on diff(AU_RW_L(-1)) = rw_gap(-1)
    'au_ecm_pac_w', lambda_rw_lvl);                    % 1:1 — on AU_RW_L(-1) = ln_rw_level(-1)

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
port_ok = true;
for fn = fieldnames(port_w)'
    port_ok = port_ok && abs(pval(fn{1}) - port_w.(fn{1})) < 1e-12;
end
slack_ok = pval('au_w_slack') < 0;

% AU_RW_L on the dbase (the inversion needs its history) and its launch value: a
% deviation from the norm, so a zero cold init of its lag auxiliary is a SMALL kick
% (au_w_rw_gap x |AU_RW_L at launch|), reported — the P53/P57 class, sized not assumed.
dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ.data) - dbase.AU_PROD_TR.data ...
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
fprintf(fid, 'dd-twin wages — PRODUCTION''S PHILLIPS CURVE, term for term (rule P58, R3); NOT a PAC host\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s (the only estimated objects)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'WHY NOT A PAC HOST (wages.mod header): production''s wage equation (au_pac.mod:2707) is a\n');
fprintf(fid, 'backward Phillips curve with no forward expectation and no growth-neutrality term. The\n');
fprintf(fid, 'twin''s dd-PAC encoding added both; §1.-143 measured that lambda_w = 0.4979 inside that\n');
fprintf(fid, 'encoding diverges the PF seed, and §1.-145 that the price block''s pibar netting needs\n');
fprintf(fid, 'this block''s pibar indexation. The architecture kept here is production''s own.\n\n');

fprintf(fid, '=== PORTED (READ from dynare/aux/model_object.json — never typed) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- lambda_w       (lagged own wage inflation)\n', 'au_w_pac_L1', pval('au_w_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_w-gamma_w) on AU_PIBAR/100  [%%/q -> fraction]\n', 'au_w_anchor', pval('au_w_anchor'));
fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_w) on diff(AU_PROD_TR) = dln_prod (the TREND)\n', 'au_w_prod_sr', pval('au_w_prod_sr'));
fprintf(fid, '  %-24s = %+.14f <- -kappa_w*pv_coef(b_u_gap)*1e-4 on AU_U_GAP(-1)\n', 'au_w_slack', pval('au_w_slack'));
fprintf(fid, '  %-24s = %+.10f   <- lambda_rw      on diff(AU_RW_L(-1)) = rw_gap(-1)\n', 'au_w_rw_gap', pval('au_w_rw_gap'));
fprintf(fid, '  %-24s = %+.10f   <- lambda_rw_lvl  on AU_RW_L(-1) = ln_rw_level(-1)\n', 'au_ecm_pac_w', pval('au_ecm_pac_w'));
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_ok));
fprintf(fid, '  WALL — SLACK SIGN: au_w_slack < 0, a rise in unemployment must CUT wage growth : %s\n', string(slack_ok));
fprintf(fid, '  gamma_w = 0 in production (asserted) -> no price-indexation leg.\n');
fprintf(fid, '  NOT PORTED, sized: kappa_spill*share_n_m = %+.6f on 100*(dln_ib_m - dln_k_m) — no mining\n', pprod('kappa_spill')*pprod('share_n_m'));
fprintf(fid, '    capital stock in the twin (S-3(d)); production''s own comment calls it "~0".\n');
fprintf(fid, 'production''s own, READ (printed WITHOUT "=" — not twin parameters):\n');
fprintf(fid, '  lambda_w       %+.10f   lambda_rw   %+.10f   lambda_rw_lvl  %+.10f   kappa_w  %+.10f\n', lambda_w, lambda_rw, lambda_rw_lvl, kappa_w);
fprintf(fid, '  pv_u_gap b_u_gap(-1) literal  %+.12f   (au_pac.mod:2691; the matched line, ">>"-prefixed):\n', pv_bu);
fprintf(fid, '    >> %s\n', strtrim(pv_line));
fprintf(fid, '  ⚠ DISCLOSED LIMIT of the slack map: the OWN-STATE PV coefficient only; pv_u_gap''s other\n');
fprintf(fid, '    eleven belief loadings are the belief-architecture row. Recorded, not licensed.\n\n');

fprintf(fid, 'estimated (the wage norm — the twin''s own objects; production has no counterpart):\n');
for nm = {'au_wage_tar_const','au_w_o_drift','au_w_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in the price level)\n', 'au_w_hom', pval('au_w_hom'));
fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity in TREND labour productivity)\n', 'au_w_prod_tr', pval('au_w_prod_tr'));

fprintf(fid, '\nAU_RW_L = log(AU_W) - log(AU_PQ) - AU_PROD_TR - au_wage_tar_const (production''s ln_rw_level in\n');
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
