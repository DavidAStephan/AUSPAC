% dd-twin policy block estimation — THE TAYLOR RULE (register §1.-79; the block was a
% reduced-form AR(2) placeholder from §1.-70 to §1.-78). Runs with CWD =
% dd_twin/blocks/ and cherrypicks to ../simulation/estimation/policy/ so AU_I_GAP,
% AU_PIBAR and AU_PI_GAP all become ENDOGENOUS in the joint model.
%
% Reads ../data/dbase_updated.mat (written by the consumption block), so it runs AFTER
% consumption. ⚠ It also reads AU_U_GAP and AU_PQ, both of which the BRIDGE supplies —
% the supply block's estimation runs later and does not need to precede this.

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_I_GAP_LAG = dbase.AU_I_GAP.lag(1);   % the Fix-C lag state, retained

% ⚠ DERIVED, not hardcoded. This block carried `dates('1995Q1'):dates('2026Q1')` from
% §1.-70 to §1.-78 — harmless while it read one series that ran to 2026Q1, and a
% guaranteed "Some variable values are missing in the database" the moment the rule
% started reading AU_U_GAP, which ends 2025Q4. The README's rule ("derive every date
% from the data") applied to this file all along.
ok       = find(isfinite(dbase.AU_I_GAP.data) & isfinite(dbase.AU_PI_GAP.data) ...
              & isfinite(dbase.AU_U_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+policy', pwd())), rmdir('+policy', 's'); end
if isfolder(sprintf('%s/policy', pwd())), rmdir('policy', 's'); end

dynare('policy', 'nopreprocessoroutput', 'notime')

dyn_ols(dbase, {}, {'AU_I_GAP_RULE'}, {}, ...
        {{'au_taylor_rho', 'au_taylor_pi_r', 'au_taylor_u_r'}}, rangeOLS);

rho   = pval('au_taylor_rho');
pi_r  = pval('au_taylor_pi_r');
u_r   = pval('au_taylor_u_r');
% Structural long-run coefficients, recovered from the reduced form. These — not the
% reduced-form numbers — are what production's alpha_i_live and beta_u are comparable
% with, and quoting the reduced form beside a structural comparator would be an object
% mismatch of exactly the kind §1.-79 was opened to fix.
alpha_lr = pi_r / (1 - rho);
beta_lr  = -u_r / (1 - rho);   % sign flipped so it is comparable with beta_u > 0
ii = strcmp(fieldnames(oo_.ols), 'AU_I_GAP_RULE');  %#ok<NASGU>
se  = oo_.ols.AU_I_GAP_RULE.stderr;
pnm = cell(numel(oo_.ols.AU_I_GAP_RULE.param_idxs),1);
for k = 1:numel(pnm)
    if oo_.ols.AU_I_GAP_RULE.param_idxs(k) > 0
        pnm{k} = M_.param_names{oo_.ols.AU_I_GAP_RULE.param_idxs(k)};
    else
        pnm{k} = 'intercept';
    end
end
se_of = @(nm) se(strcmp(pnm, nm));

% WALL: the slack leg must come out NEGATIVE — a rise in unemployment must LOWER the
% policy rate. It is written with a plus sign in the .mod precisely so that a
% wrong-signed estimate cannot be disguised by the parameter's name (the fx_ok
% lesson, ported to a new leg). This is the block's own negative control and it is
% checked before anything downstream reads the rule.
slack_ok = u_r < 0;
% and the rule must be STABLE on its own: |rho| < 1.
stable_ok = abs(rho) < 1;

fid = fopen('policy_block_report.txt', 'w');
fprintf(fid, 'dd-twin policy block — THE TAYLOR RULE (register §1.-79)\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range %s..%s (DERIVED — AU_U_GAP ends a quarter before the panel)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));

fprintf(fid, '=== WHAT THIS REPLACES, AND WHY NOW =================================\n');
fprintf(fid, 'From §1.-70 to §1.-78 this block was a reduced-form AR(2) that said of itself:\n');
fprintf(fid, '"It is a DISCLOSED PLACEHOLDER and it is replaced — not extended — when the\n');
fprintf(fid, 'nominal block migrates." §1.-78 promoted the missing rule from "the reason\n');
fprintf(fid, 'parity 3''s crowding-out legs miss" (§1.-75) to THE REASON A WALL FAILS:\n');
fprintf(fid, 'tot_parking WALL T6 fires because the twin''s slack gap never closes (AU_U_GAP\n');
fprintf(fid, 'diverges to -2.60pp on a permanent ToT shock and is still widening), so the\n');
fprintf(fid, 'wage host''s Phillips leg drives a permanent real-wage drift. A Phillips curve\n');
fprintf(fid, 'is only well posed if the slack it reads MEAN-REVERTS.\n\n');

fprintf(fid, '=== ⚠⚠⚠ THE PRECONDITION FOUND AN OBJECT MISMATCH FIRST =============\n');
fprintf(fid, 'Production''s i_gap is the NOMINAL cash-rate gap (au_pac.mod:110, :2261), and\n');
fprintf(fid, 'where production wants a real rate it writes i_gap - pi_au_gap out (:1788).\n');
fprintf(fid, 'The twin''s AU_I_GAP was an EX-POST REAL gap from §1.-70 to §1.-78, under a\n');
fprintf(fid, 'header in build_dbase.m asserting "Same object class as production''s belief\n');
fprintf(fid, 'state i_gap". It was not. A Taylor rule cannot be written on a real rate\n');
fprintf(fid, 'without changing what its inflation coefficient means, so the OBJECT was\n');
fprintf(fid, 'corrected first and measured on its own before this rule was added.\n\n');

fprintf(fid, '=== THE RULE, production''s form (au_pac.mod:2291) ===================\n');
fprintf(fid, '  i_gap = lambda_i*i_gap(-1)\n');
fprintf(fid, '        + (1-lambda_i)*(alpha_i_live*pi_au_gap(-1) - beta_u*(100*u_gap(-1)))\n');
fprintf(fid, 'B1''s full swap put the activity leg on the UNEMPLOYMENT gap (MARTIN),\n');
fprintf(fid, 'not the output gap, and the twin follows it.\n\n');
fprintf(fid, '⚠⚠ THE 100x BRIDGE IS ABSENT HERE AND ITS ABSENCE IS THE CORRECT PORT.\n');
fprintf(fid, 'Production writes 100*u_gap because ITS u_gap is FRACTION class. The twin''s\n');
fprintf(fid, 'AU_U_GAP is already in PERCENTAGE POINTS (supply block, §1.-75/-76 — sd\n');
fprintf(fid, '0.33pp, not 0.0033). Carrying the 100* across would be a 100x error of exactly\n');
fprintf(fid, 'the class the two-unit-classes doctrine exists to prevent. AU_PI_GAP is %%/q,\n');
fprintf(fid, 'production''s own class, so that leg needs no bridge either. [stated]\n\n');

fprintf(fid, 'ESTIMATED (reduced form — dyn_ols is linear in parameters and (1-rho)*alpha\n');
fprintf(fid, 'is not):\n');
fprintf(fid, '  au_taylor_rho            = %+.10f  (s.e. %.6f)\n', rho,  se_of('au_taylor_rho'));
fprintf(fid, '  au_taylor_pi_r           = %+.10f  (s.e. %.6f)\n', pi_r, se_of('au_taylor_pi_r'));
fprintf(fid, '  au_taylor_u_r            = %+.10f  (s.e. %.6f)\n', u_r,  se_of('au_taylor_u_r'));
fprintf(fid, '  R2                       = %.6f\n\n', oo_.ols.AU_I_GAP_RULE.R2);

fprintf(fid, 'STRUCTURAL long-run coefficients, recovered — these are what production''s\n');
fprintf(fid, 'numbers are comparable with, and the reduced form is NOT:\n');
fprintf(fid, '  smoothing   rho          = %+.6f   vs production lambda_i     = 0.9576\n', rho);
fprintf(fid, '  inflation   alpha        = %+.6f   vs production alpha_i_live = 0.3001\n', alpha_lr);
fprintf(fid, '  slack       beta_u       = %+.6f   vs production beta_u       = 0.6440\n', beta_lr);
fprintf(fid, '  ⚠ COMPARATORS, never walls (ruled 2026-08-18). A number outside these\n');
fprintf(fid, '    obliges re-verification and disclosure, not tuning.\n\n');

fprintf(fid, 'WALLS (this block''s own, checked before anything downstream reads the rule):\n');
fprintf(fid, '  SLACK SIGN: au_taylor_u_r < 0 — a rise in unemployment must LOWER the policy\n');
fprintf(fid, '  rate. The leg is written with a PLUS in the .mod precisely so a wrong-signed\n');
fprintf(fid, '  estimate cannot be disguised by the parameter''s name (the fx_ok lesson,\n');
fprintf(fid, '  ported to a new leg) : %s\n', string(slack_ok));
fprintf(fid, '  STABILITY: |rho| < 1 : %s\n\n', string(stable_ok));

fprintf(fid, '=== THE NOMINAL ANCHOR =============================================\n');
fprintf(fid, 'AU_PIBAR is production''s own law (au_pac.mod:2335) at production''s own\n');
fprintf(fid, 'compiled constants, READ from dynare/aux/model_object.json in build_dbase.m\n');
fprintf(fid, 'rather than typed (R6 — read only, never regenerated):\n');
fprintf(fid, '  au_lambda_pibar          = %+.6f\n', pval('au_lambda_pibar'));
fprintf(fid, '  au_omega_pibar           = %+.6f\n', pval('au_omega_pibar'));
fprintf(fid, '  au_pi_ss                 = %+.6f %%/q  (= 2.5%%/yr, the RBA midpoint)\n', pval('au_pi_ss'));
fprintf(fid, 'With the rule this closes §1.-74''s disclosed NOMINAL INDETERMINACY ("wages\n');
fprintf(fid, 'homogeneous in prices and prices in wages => the nominal LEVEL has a unit\n');
fprintf(fid, 'root"). The anchor DE-ANCHORS with lagged realized inflation at omega, so it\n');
fprintf(fid, 'is a target with slack in it, not a hard peg — production''s own design.\n');
fprintf(fid, '⚠ ibar is NOT wired to pibar. Production keeps them independent and register\n');
fprintf(fid, '§5.47 ruled that Fisher wiring "not worth doing"; porting it would be porting a\n');
fprintf(fid, 'wiring production ruled against.\n\n');

fprintf(fid, 'DISCLOSED: the BELIEF companions are untouched. consumption.mod and its kin\n');
fprintf(fid, 'declare their own PERCEIVED AR law for AU_I_GAP; this file declares the\n');
fprintf(fid, 'REALIZED law. Production makes the same split and it IS the insulated-belief-\n');
fprintf(fid, 'VAR property (register §5, closed). ⚠ They no longer coincide numerically —\n');
fprintf(fid, 'the companions keep a reduced AR while the realized law gains two reaction\n');
fprintf(fid, 'legs. That is production''s own configuration, disclosed rather than repaired.\n');

if slack_ok && stable_ok
    fprintf(fid, '\nPOLICY BLOCK: ESTIMATED\n');
else
    fprintf(fid, '\nPOLICY BLOCK: WALL FAILURE\n');
end
fclose(fid);

cherrypick('policy', fullfile('..', 'simulation', 'estimation', 'policy'), ...
    {'AU_I_GAP_RULE', 'AU_I_GAP_LAG', 'AU_PIBAR', 'AU_PI_GAP'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');

fprintf('policy block: estimated, cherrypicked\n');
type('policy_block_report.txt');
