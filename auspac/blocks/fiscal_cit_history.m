% fiscal_cit_history — LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): the fiscal block's
% AU_TAU_CIT_GAP HISTORY (production's tau_CIT_gap, au_pac.mod:3371; fiscal.m STEP E recursion), HOISTED
% to PILOT step 7c-i so the financial block (7c-ii) can estimate AU_RKB_GAP CONDITIONAL on production's
% alpha_CIT*tau_CIT_gap leg (dyn_ols parses the .mod, so the regressor must be on the dbase; trap 17).
% The EQUATION stays in fiscal.mod; fiscal.m (7g) rebuilds the series inside its STEP E loop and
% ASSERTS identity to 1e-12 with agreeing NaN patterns (control 2.4b-C2c), then overwrites it identically.
% ⛔ THE WINDOW RULE IS fiscal.m's e7ok VERBATIM (ten inputs finite, and t-1 too), because the SEED DATE
% fixes every later value: a window built from AU_Y_GAP alone would seed a quarter earlier and the two
% series would disagree everywhere. One of the ten (AU_TAU_GST_GAP) is prices' product, which is why this
% hoist sits AFTER prices and not beside financial_anchors.m at 4b. STEP E's window is 1993Q3..2026Q1
% (fiscal_block_report), before the 1995Q1 OLS start, so the financial OLS sample is unchanged (asserted there).
% Inputs: the ten e7in series (step-1 data + AU_Y_GAP from supply, AU_TAU_PAYG_GAP from consumption,
% AU_TAU_GST_GAP from prices) and two PORTED constants (rho_tau_CIT, alpha_tau) from model_object.json.
% No compiled model; prefixed names. Runs with CWD = auspac/blocks/.
c24b_db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
c24b_PJ = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
c24b_pp = @(nm) c24b_PJ.param(find(strcmp({c24b_PJ.param.name}, nm), 1)).value;
c24b_in = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L', ...
           'AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};            % fiscal.m e7in, verbatim
for c24b_k = 1:numel(c24b_in)
    assert(any(strcmp(c24b_db.name, c24b_in{c24b_k})), ...
        'fiscal_cit_history: %s is not on the dbase at PILOT 7c-i -- the window rule cannot be fiscal.m''s', c24b_in{c24b_k});
end
c24b_nT = c24b_db.nobs;
c24b_ok = true(c24b_nT, 1);
for c24b_k = 1:numel(c24b_in), c24b_ok = c24b_ok & isfinite(c24b_db.(c24b_in{c24b_k}).data); end
c24b_ok(2:end) = c24b_ok(2:end) & c24b_ok(1:end-1);  c24b_ok(1) = false;   % growth terms need t-1 (fiscal.m:90)
c24b_t0 = find(c24b_ok, 1, 'first'); c24b_t1 = find(c24b_ok, 1, 'last');
assert(~isempty(c24b_t0) && c24b_t1 > c24b_t0 + 8, 'fiscal_cit_history: no usable window');
c24b_rho = c24b_pp('rho_tau_CIT');   c24b_a = c24b_pp('alpha_tau');      % au_pac.mod:4081 / :1233
c24b_yg  = c24b_db.AU_Y_GAP.data;
c24b_t   = nan(c24b_nT, 1);  c24b_t(c24b_t0 - 1) = 0;                    % SS deviation 0 at the seed (fiscal.m p0)
for c24b_q = c24b_t0:c24b_t1
    c24b_t(c24b_q) = c24b_rho * c24b_t(c24b_q - 1) + c24b_a * c24b_yg(c24b_q - 1);
end
assert(std(c24b_t(isfinite(c24b_t))) > 1e-10, 'fiscal_cit_history: AU_TAU_CIT_GAP has no variation -- the stabiliser leg is dead');
% ⭐ ROW SP.M2 (register §1.-952/-953, R305): the company-tax gap is DATA on the window -- company tax / total corporations' GOS less its mean
% (data/tax_rates_q.csv); fiscal.m STEP E reads it and sets res_fisc_taucit. [superseded 2026-10-22, row SP.M2] the law's history (c24b_t above).
c24b_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');
c24b_kk = str2double(extractBefore(c24b_T.date, 'Q'))*4 + str2double(extractAfter(c24b_T.date, 'Q')) - 1;
c24b_q1 = sscanf(char(c24b_db.dates(1)), '%dQ%d'); c24b_kr = c24b_q1(1)*4 + c24b_q1(2) - 1 + (0:c24b_nT-1)';
c24b_cd = arrayfun(@(k) h2a_pick(c24b_T.cit_gap, c24b_kk, k), c24b_kr);
assert(all(isfinite(c24b_cd(c24b_t0-1:c24b_t1))), 'fiscal_cit_history ROW SP.M2: the company-tax data do not cover the window');
c24b_t(c24b_t0-1:c24b_t1) = c24b_cd(c24b_t0-1:c24b_t1);
c24b_db.AU_TAU_CIT_GAP = dseries(c24b_t, c24b_db.dates(1), 'AU_TAU_CIT_GAP');
c24b_db.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('fiscal_cit_history (row 2.4b): AU_TAU_CIT_GAP built ahead of financial (rho_tau_CIT %.6f, alpha_tau %.6f, window %s..%s, sd %.5f)\n', ...
        c24b_rho, c24b_a, char(c24b_db.dates(c24b_t0 - 1)), char(c24b_db.dates(c24b_t1)), std(c24b_t(isfinite(c24b_t))));
clear c24b_db c24b_PJ c24b_pp c24b_in c24b_k c24b_nT c24b_ok c24b_t0 c24b_t1 c24b_rho c24b_a c24b_yg c24b_t c24b_q c24b_T c24b_kk c24b_q1 c24b_kr c24b_cd
