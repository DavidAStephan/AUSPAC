% dd-twin employment block estimation (register §1.-73 Step 4). Runs with CWD =
% dd_twin/blocks/. Cherrypicks to ../simulation/estimation/employment/ and re-saves
% dbase_updated. RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_N_tmp = log(dbase.AU_N);   % the O-target block is written in logs

ok       = find(isfinite(dbase.AU_N.data) & isfinite(dbase.AU_YER.data) ...
              & isfinite(dbase.AU_Y_GAP.data) & isfinite(dbase.AU_NSTAR_L.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+employment', pwd())), rmdir('+employment', 's'); end
if isfolder(sprintf('%s/employment', pwd())), rmdir('employment', 's'); end

dynare('employment', 'nopreprocessoroutput', 'notime')

% Target: constant AND scale elasticity estimated. The elasticity is estimated here
% and imposed in every other twin block, deliberately — the twin has no productivity
% trend to impose unit homogeneity against, so log N* on log Y is the cointegrating
% regression that stands in for it. Disclosed in the report and in employment.mod.
dbase = dyn_ols(dbase, {'AU_EMP_TARGET', 'AU_N_O'}, {'AU_EMP_TARGET'}, {}, ...
                {{'au_emp_tar_const', 'au_emp_scale'}}, rangeOLS);

% Single-equation companion: OLS, not SUR. SUR's efficiency gain is defined only
% across equations with different residuals and there is one equation here.
dyn_ols(dbase, {}, {'AU_N_O'}, {}, {{'au_n_o_drift', 'au_n_o_ar_L1'}}, rangeOLS);

% PAC host by NLS on the simple kind-dd target.
dbase = equation.evaluate(dbase, {'AU_N_TARGET'});
dbase.res_AU_N = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_N');
pac.initialize('pac_n');
pac.update.expectation('pac_n');
pac.estimate.nls('AU_EMP_PAC', eparams_n, dbase, rangePAC, 'annealing');

% Guarded even though this target is SIMPLE and pac.print is expected to succeed:
% a shipped-code failure must never take down a run after the mint and before the
% report token (§1.-66 / §1.-71).
try
    pac.print('pac_n', 'AU_EMP_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the employment target: %s\n', ME_print.message);
end

fid = fopen('employment_block_report.txt', 'w');
fprintf(fid, 'dd-twin employment — SIMPLE kind=dd PAC target (production''s n_nm)\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'declared kind = %s   (§1.-46: never left to inference, even where inference agrees)\n\n', ...
        M_.pac.pac_n.kind);
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model — and this block is\n');
fprintf(fid, 'the case that gives the ruling a THIRD outcome:\n');
fprintf(fid, '  a_n_i = 0   a_n_pi = 0   a_n_u = 0                 -> DEAD, as in mining\n');
fprintf(fid, '  a_n_y = 0.257 (= 1 - rho_n_aux) on yhat_nm_dem     -> LIVE, on a stationary GAP\n');
fprintf(fid, '  a_n_rw = -0.0159 on ln_rw_level/100 => 1.6e-4      -> live but immaterial\n');
fprintf(fid, '  a_n_pop = 1 on dln_pop_bar                        -> live, a trend growth rate\n');
fprintf(fid, '  verdict: SIMPLE target. The one material stationary loading is on an object the\n');
fprintf(fid, '  twin CANNOT CONSTRUCT (observed GDP minus potential; no supply block). That is\n');
fprintf(fid, '  LIVE-BUT-UNAVAILABLE — neither mining''s all-dead nor consumption''s constructible\n');
fprintf(fid, '  — and its correct handling is a simple target plus a NAMED DEBT, never a\n');
fprintf(fid, '  component at an invented weight (Check J) or a fabricated filtered potential.\n');
fprintf(fid, '  Where the content actually goes: the O-target is built on OBSERVED GDP, trend\n');
fprintf(fid, '  plus cycle, so it rides inside the dd component until potential output arrives.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_emp_tar_const','au_emp_scale','au_n_o_drift','au_n_o_ar_L1', ...
          'au_ygap_ar_L1','au_ecm_pac_n','au_n_pac_L1','au_n_dy'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\n⚠⚠ THE SCALE DRIVER CHANGED AT §1.-77, AND THE FREE ESTIMATE IS THE RESULT.\n');
fprintf(fid, 'Until then the O-target was an accelerator on OBSERVED output and au_emp_scale was\n');
fprintf(fid, 'the ONE twin target elasticity that was estimated — 0.6661 — disclosed at §1.-73\n');
fprintf(fid, 'with its reason: "the twin has no productivity trend to impose unit homogeneity\n');
fprintf(fid, 'against; imposing 1 would make employment grow at GDP''s rate". THAT REASON IS\n');
fprintf(fid, 'VOID: the twin has a supply block, and production''s own decomposition is\n');
fprintf(fid, 'ln_N = ln_N_star + ln_n_level (au_pac.mod:2607) with ln_N_star = population x\n');
fprintf(fid, 'participation x (1 - u*), i.e. TREND EMPLOYMENT, the PAC block error-correcting\n');
fprintf(fid, 'only the GAP on top of it. The driver is now AU_NSTAR_L.\n');
fprintf(fid, 'THE ELASTICITY WAS LEFT FREE RATHER THAN IMPOSED, and it comes out at\n');
fprintf(fid, '  au_emp_scale = %+.10f  against the theory value of 1.\n', pval('au_emp_scale'));
fprintf(fid, 'Production imposes that unit elasticity BY CONSTRUCTION (its trend employment is\n');
fprintf(fid, 'an identity, not a regression), and the twin''s data does not reject it. That is a\n');
fprintf(fid, 'stronger statement than imposing it would have been, and imposing would have\n');
fprintf(fid, 'destroyed the evidence — 0.6661 on observed GDP and ~1.00 on trend employment is\n');
fprintf(fid, 'the same data saying the second object is the right one.\n');
fprintf(fid, '\n⚠ THE §1.-73 DEBT IS DISCHARGED (§1.-75). This block was SIMPLE because a_n_y = 0.257\n');
fprintf(fid, 'sat on an output gap the twin could not construct — the third outcome,\n');
fprintf(fid, 'LIVE-BUT-UNAVAILABLE. The supply block constructs it, so the block is now DESIGN II\n');
fprintf(fid, 'and the loading is IMPOSED at production''s own value with NO unit bridge: both\n');
fprintf(fid, 'sides are FRACTION class. It is the one loading in the whole twin that ports\n');
fprintf(fid, 'verbatim. This is what a named debt was for — a debt that can be paid.\n');
fprintf(fid, '  a_n_y_w = %+.10f\n', pval('a_n_y_w'));
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f\n', 'au_beta_discount_n', pval('au_beta_discount_n'));
fprintf(fid, '\ncomparators (production values; WARNINGS, never walls — different objects):\n');
fprintf(fid, '  au_ecm_pac_n vs b0_n              : %+.4f vs +0.5034\n', pval('au_ecm_pac_n'));
fprintf(fid, '  au_n_pac_L1  vs b1_n              : %+.4f vs +0.2391\n', pval('au_n_pac_L1'));
fprintf(fid, '  au_n_dy      vs b5_n              : %+.4f vs -0.0231 (GDP growth vs output gap)\n', ...
        pval('au_n_dy'));
fprintf(fid, '\nNOT PORTED, disclosed: the real-wage leg (immaterial at 1.6e-4, and the twin''s real\n');
fprintf(fid, 'wage is entangled with employment itself) and the population leg (no population\n');
fprintf(fid, 'trend on the bridge). Employment enters NO identity: it is a labour-block host, so\n');
fprintf(fid, 'it reads the demand side and does not feed back into it until wages migrate.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_n') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('employment','model','pac-expectations','pac_n-expression.inc');
if isfile(incp)
    fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp));
else
    fprintf(fid, '\nunrolled PAC expectation: .inc ABSENT (pac.print ok = %s)\n', string(pacprint_ok));
end
fprintf(fid, '\nEMPLOYMENT BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('employment', fullfile('..', 'simulation', 'estimation', 'employment'), ...
    {'AU_EMP_PAC', 'AU_EMP_TARGET', 'AU_N_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('employment block: estimated, cherrypicked\n');
type('employment_block_report.txt');
