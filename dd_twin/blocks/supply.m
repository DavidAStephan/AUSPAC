% dd-twin supply/slack block estimation (register §1.-75). CWD = dd_twin/blocks/.
% Estimates the Okun relation that turns the twin's output gap into an unemployment
% gap — the state four blocks have been carrying as a NAMED DEBT.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));

ok       = find(isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_Y_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+supply', pwd())), rmdir('+supply', 's'); end
if isfolder(sprintf('%s/supply', pwd())), rmdir('supply', 's'); end

dynare('supply', 'nopreprocessoroutput', 'notime')

dyn_ols(dbase, {}, {'AU_U_GAP'}, {}, {{'au_u_rho', 'au_okun'}}, rangeOLS);

okun = pval('au_okun');

fid = fopen('supply_block_report.txt', 'w');
fprintf(fid, 'dd-twin supply / slack — the Okun relation, and the state four blocks were owed\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s (DERIVED)\n\n', char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, '⚠⚠ THIS IS NOT A STRUCTURAL SUPPLY BLOCK AND MUST NOT BE READ AS ONE. Production\n');
fprintf(fid, 'has a production function, a capital stock, a NAIRU with hysteresis and a\n');
fprintf(fid, 'participation block. The twin has an OKUN RELATION over two PILOT-ONLY FILTERS\n');
fprintf(fid, '(build_dbase.m): AU_UBAR is a trailing 40q mean of the unemployment rate, and\n');
fprintf(fid, 'AU_YSTAR_L is potential employment x cumulated trailing-mean productivity growth,\n');
fprintf(fid, 're-centred so the gap is mean-zero. They are exactly the kind of fabricated object\n');
fprintf(fid, '§1.-73 refused to invent inside a target — the difference is that they are declared\n');
fprintf(fid, 'as filters, in ONE place, with the re-centring visible, instead of being smuggled in\n');
fprintf(fid, 'as a weight. A real supply block replaces these two series and nothing else.\n\n');
fprintf(fid, 'estimated (dyn_ols):\n');
fprintf(fid, '  %-24s = %+.10f   (unemployment-gap persistence)\n', 'au_u_rho', pval('au_u_rho'));
fprintf(fid, '  %-24s = %+.10f   (Okun: pp of unemployment per unit of log output gap)\n', ...
        'au_okun', okun);
fprintf(fid, '  sign check — a POSITIVE output gap must LOWER unemployment, i.e. au_okun > 0 : %s\n', ...
        string(okun > 0));
fprintf(fid, '\ncomparator (WARNING, never a wall): production has no single Okun coefficient to\n');
fprintf(fid, 'borrow — its unemployment comes out of a labour-supply block — and §1.-61 measured\n');
fprintf(fid, 'the model''s IMPLIED Okun ratio at 0.66 against a conventional 0.5.\n');
fprintf(fid, '\nUNITS, and they matter more here than anywhere else in the twin:\n');
fprintf(fid, '  AU_Y_GAP is FRACTION class (0.01 = 1pp), matching production''s yhat_nm_dem\n');
fprintf(fid, '  EXACTLY, so loadings on it port with NO bridge.\n');
fprintf(fid, '  AU_U_GAP is PERCENT class (pp), like every other twin gap, while production''s\n');
fprintf(fid, '  u_gap is FRACTION class — so every consumer of it carries its own visible /100.\n');
fprintf(fid, '\nWHAT THIS UNLOCKS (the four debts that close on this state):\n');
fprintf(fid, '  employment  a_n_y     = 0.257 on the output gap\n');
fprintf(fid, '  imports     chi_m_cyc = 0.500 on the output gap\n');
fprintf(fid, '  wages       kappa_w   (unemployment; production loads a PV of it, the twin the\n');
fprintf(fid, '                         gap itself — a DIFFERENT object, so the twin ESTIMATES it)\n');
fprintf(fid, '  prices      a_pQ_u, a_pQ_y\n');
fprintf(fid, '\nSUPPLY BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ...
    {'AU_U_GAP', 'AU_U'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('supply block: estimated, cherrypicked\n');
type('supply_block_report.txt');
