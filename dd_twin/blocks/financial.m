% dd-twin financial / FX block estimation (register §1.-74 Phase A). Runs with
% CWD = dd_twin/blocks/, AFTER the policy block (it reads its estimates). Cherrypicks
% to ../simulation/estimation/financial/ and re-saves dbase_updated.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));

ok       = find(isfinite(dbase.AU_I10Y_GAP.data) & isfinite(dbase.AU_I_GAP.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_RKB_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+financial', pwd())), rmdir('+financial', 's'); end
if isfolder(sprintf('%s/financial', pwd())), rmdir('financial', 's'); end

dynare('financial', 'nopreprocessoroutput', 'notime')

% ---- THE EXPECTATIONS-HYPOTHESIS WEIGHTS, DERIVED not fitted.
% Under the policy block's AR(2) law the state is z_t = [i_gap_t, i_gap_{t-1}]' and
% E_t[i_{t+h}] = e1'*A^h*z_t. A 10-year rate is the average over H = 40 quarters, so
% the long-rate gap is a FIXED linear function of the two states. Read the rule from
% the policy block's own report (pval_block: cherrypick does not carry a block's
% estimates into another block's M_) and build the weights here.
Hq  = 40;                                   % 10 years of quarters
r1  = pval_block(fullfile('..'), 'policy_block_report.txt', 'au_i_gap_rule_L1');
r2  = pval_block(fullfile('..'), 'policy_block_report.txt', 'au_i_gap_rule_L2');
A   = [r1 r2; 1 0];
W   = zeros(2);
Ah  = eye(2);
for h = 0:(Hq-1)
    W  = W + Ah;
    Ah = Ah*A;
end
w   = (1/Hq)*W(1,:);                        % [weight on i_gap_t, weight on i_gap_{t-1}]

% The perceived rule must be STATIONARY or the average expected rate is meaningless.
assert(max(abs(eig(A))) < 1, ...
    'financial: the policy AR(2) is not stationary (max |eig| = %.4f) — the EH average does not exist', ...
    max(abs(eig(A))));

M_.params(strcmp(M_.param_names, 'au_i10y_i0')) = w(1);
M_.params(strcmp(M_.param_names, 'au_i10y_i1')) = w(2);

% A control that can FAIL (§1.-56). Two legs: the weights must have actually MOVED off
% their placeholders (otherwise a silent no-op would ship the .mod's dummy numbers),
% and the TRUNCATED 40-quarter sum they encode must match the ANALYTIC infinite sum of
% the expected path from a unit rate gap, e1'(I-A)^{-1}[1;0]. The truncation is what is
% being checked: at |eig| < 0.8 forty quarters is enough, and if the policy rule were
% ever re-estimated near a unit root this leg would fire.
sum_trunc = Hq*w(1);                            % sum of E[i_{t+h}], h = 0..39, from z = [1,0]'
sum_exact = [1 0]*((eye(2) - A)\[1; 0]);        % the same sum to infinity
ehw_ok = abs(w(1) - 0.10) > 1e-6 && abs(sum_trunc - sum_exact)/abs(sum_exact) < 0.01;

% ---- estimated: the FX and user-cost speeds (dyn_ols, equation by equation).
% Not SUR: the exchange rate and the user-cost gap share the long rate as a regressor
% but their residuals are different objects, and equation-by-equation OLS is
% consistent here — the same reasoning the price block records.
dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho', 'au_s_uip'}},       rangeOLS);
dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);

% Comparator only (a WARNING, never a wall): what the term structure would look like
% if it were FITTED rather than imposed. A large divergence is a statement about the
% term premium's correlation with the policy path, not a defect.
dbase_c = dbase;
ols_i10y = NaN(1,2);
try
    X = [dbase_c.AU_I_GAP(rangeOLS).data, dbase_c.AU_I_GAP(rangeOLS-1).data];
    Y = dbase_c.AU_I10Y_GAP(rangeOLS).data;
    g = isfinite(Y) & all(isfinite(X), 2);
    ols_i10y = (X(g,:)\Y(g))';
catch
end

fid = fopen('financial_block_report.txt', 'w');
fprintf(fid, 'dd-twin financial / FX — term structure (EH identity), exchange rate, user cost\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s (DERIVED)\n\n', char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'NO PAC TARGET HERE, and that is the faithful port: production''s long rate is the\n');
fprintf(fid, 'EH IDENTITY i_10y_eh = pv_i + tp + cp_gap (au_pac.mod:2834), not an error-correction\n');
fprintf(fid, 'block. The §1.-72/§1.-73 precondition does not apply — there is no target to read\n');
fprintf(fid, 'gap loadings off — and reaching for a composite target here would invent a block\n');
fprintf(fid, 'production does not have.\n\n');
fprintf(fid, 'IMPOSED, DERIVED from the policy block''s AR(2) (L1 %.6f, L2 %.6f), H = %d quarters:\n', ...
        r1, r2, Hq);
fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_t)\n',     'au_i10y_i0', pval('au_i10y_i0'));
fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_{t-1})\n', 'au_i10y_i1', pval('au_i10y_i1'));
fprintf(fid, '  derived-not-fitted control: weights moved off their placeholders AND the truncated\n');
fprintf(fid, '  40q path sum %.6f matches the analytic infinite sum %.6f : %s\n', ...
        sum_trunc, sum_exact, string(ehw_ok));
if ~ehw_ok
    fprintf(fid, '  FINANCIAL BLOCK: EH WEIGHT CHECK FAILED\n');
    fclose(fid); error('financial: EH weight control failed — see the report');
end
fprintf(fid, '\nestimated (dyn_ols):\n');
for nm = {'au_s_rho','au_s_uip','au_rkb_i10y','au_rkb_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ncomparators (WARNINGS, never walls — no gate flag is computed from these):\n');
fprintf(fid, '  the same term structure FITTED rather than imposed: %+.6f on i_gap_t, %+.6f on\n', ...
        ols_i10y(1), ols_i10y(2));
fprintf(fid, '  i_gap_{t-1}, against the imposed %+.6f / %+.6f. Divergence here is a statement\n', ...
        pval('au_i10y_i0'), pval('au_i10y_i1'));
fprintf(fid, '  about the term premium''s correlation with the policy path, not a defect.\n');
fprintf(fid, '  production alpha_s_uip = 0.0185 (on pv_i_uip, a DIFFERENT object — production''s\n');
fprintf(fid, '  UIP leg reads a PV of expected short rates, not a 10y gap; not comparable term\n');
fprintf(fid, '  by term, printed so the order of magnitude is visible)\n');
fprintf(fid, '  production rho_s = 0.775 vs the twin''s au_s_rho above (same object class)\n');
fprintf(fid, '\n⚠ THE COMPARISON THIS SETS UP, stated before it was run: production''s pv_i is the PV\n');
fprintf(fid, 'of the BELIEF VAR''s expected short rate at a1_i = 0.93, far more persistent than the\n');
fprintf(fid, 'twin''s realized AR(2) (L1+L2 = %.4f). The EH mapping is IDENTICAL in both; the\n', r1+r2);
fprintf(fid, 'perceived persistence is not. So the twin''s long rate should move roughly a third of\n');
fprintf(fid, 'production''s on the same shock, and that gap is attributable to the belief/realized\n');
fprintf(fid, 'wedge alone. Measured in parity/monetary_irf_report.txt.\n');
fprintf(fid, '\nTHE TERM PREMIUM IS THE RESIDUAL, deliberately: res_AU_I10Y inverts on history to the\n');
fprintf(fid, 'EH residual, so the parity exercise (all residuals zero) gives the PURE expectations\n');
fprintf(fid, 'response, and the same residual is the term-premium shock an eps_tp leg will need.\n');
fprintf(fid, '\nOBJECT MISMATCH, disclosed: AU_S_GAP is the NOMINAL trade-weighted index (spliced\n');
fprintf(fid, 'FXRTWI_full, 225 obs); production''s s_gap is a REAL exchange rate gap. A real TWI\n');
fprintf(fid, 'needs a foreign price LEVEL the bridge does not carry. ⚠ The Step-4 prompt named\n');
fprintf(fid, 'FXRTWI with "318 obs" — that is the FILE''s row count; the SERIES has 14 observations\n');
fprintf(fid, '(2023Q1-2026Q2) and is unusable. Verified, not assumed.\n');
fprintf(fid, '\nWIRING CHANGE: AU_RKB_GAP''s realized law moves here from blocks/business_inv.mod,\n');
fprintf(fid, 'which keeps its PERCEIVED AR(1) uncherrypicked — the same belief/realized split the\n');
fprintf(fid, 'policy block makes for AU_I_GAP. This is what makes the investment rate channel live.\n');
fprintf(fid, '\nFINANCIAL BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('financial', fullfile('..', 'simulation', 'estimation', 'financial'), ...
    {'AU_I10Y_GAP', 'AU_S_GAP', 'AU_RKB_GAP'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('financial block: estimated, cherrypicked\n');
type('financial_block_report.txt');
