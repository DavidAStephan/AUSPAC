function test_phase0()
%TEST_PHASE0  Validation harness for the Phase-0 MATLAB estimation infrastructure.
%   Runs from anywhere; adds the helper paths itself. Three groups:
%     (A) END-TO-END: the inventories template reproduces results_inventories_ecm.txt
%         (validates load_abs_csv_col + hp_filter + ols_full + resid_sd + write_results).
%     (B) NUMERICS sanity: resid_sd / ar_accum / hp_filter / eg_adf against hand checks.
%     (C) LOADER smoke: each load_* reads a real data source and returns a non-empty,
%         sensible series.
%   Prints a PASS/FAIL line per check and a summary; errors are caught and reported.
here = fileparts(mfilename('fullpath'));            % .../data/pac_blocks/matlab_io
addpath(here);
addpath(fullfile(here, '..'));                      % data/pac_blocks (the template)
addpath(fullfile(here, '..', '..', 'pac_helpers')); % data/pac_helpers
root = auspac_root();

np = 0; nf = 0;
    function chk(name, cond, detail)
        if nargin < 3, detail = ''; end
        if cond, np = np + 1; fprintf('  PASS  %-46s %s\n', name, detail);
        else,    nf = nf + 1; fprintf('  FAIL  %-46s %s\n', name, detail); end
    end

fprintf('\n==================== Phase-0 validation ====================\n');

%% (A) END-TO-END template
fprintf('\n[A] End-to-end template (inventories ECM):\n');
try
    r = estimate_inventories_ecm(fullfile(here, '..', 'results_inventories_ecm.matport.txt'));
    chk('sample n == 206',           r.nobs == 206,                          sprintf('n=%d', r.nobs));
    chk('N == 205',                  r.N == 205,                             sprintf('N=%d', r.N));
    chk('rho_iv ~= +0.3278',         abs(r.rho_iv - 0.3278) < 5e-4,          sprintf('rho_iv=%+.4f', r.rho_iv));
    chk('psi_iv ~= +0.0228',         abs(r.psi_iv - 0.0228) < 5e-4,          sprintf('psi_iv=%+.4f', r.psi_iv));
    chk('std(eps_iv) ~= 0.4830',     abs(r.eps_iv - 0.4830) < 5e-4,          sprintf('eps_iv=%.4f', r.eps_iv));
    chk('AR(1) rho ~= +0.3498',      abs(r.ar1_rho - 0.3498) < 5e-4,         sprintf('ar1=%+.4f', r.ar1_rho));
    chk('R2 ~= 0.130',               abs(r.R2 - 0.130) < 5e-3,               sprintf('R2=%.3f', r.R2));
catch e
    chk('template runs', false, e.message);
end

%% (B) NUMERICS sanity
fprintf('\n[B] Numerics helpers:\n');
% resid_sd vs numpy np.std(e, ddof=k): e=[1 -1 2 -2], mean 0, k=1 -> sqrt(10/3)
e = [1; -1; 2; -2];
chk('resid_sd ddof=k matches formula', abs(resid_sd(e,1) - sqrt(sum((e-mean(e)).^2)/3)) < 1e-12);
chk('resid_sd ddof=0 == std(.,1)',     abs(resid_sd(e,0) - std(e,1)) < 1e-12);
% ar_accum: a(t)=rho a(t-1)+x(t)
x = [1;0;0;0]; rho = 0.5; a = ar_accum(x, rho);
chk('ar_accum geometric decay',  max(abs(a(:) - [1;0.5;0.25;0.125])) < 1e-12);
% hp_filter: a straight line has ~zero gap
yl = (1:50)';
[~, gp] = hp_filter(yl, 1600);
chk('hp_filter gap of a line ~ 0', max(abs(gp)) < 1e-6, sprintf('max|gap|=%.2e', max(abs(gp))));
% eg_adf: a mean-zero stationary AR(0.5) series should give a finite, negative t
u  = sin((1:200)'*0.7) + 0.6*sin((1:200)'*1.9) + 0.4*cos((1:200)'*2.7);
r1 = filter(1, [1 -0.5], u);
t1 = eg_adf(r1, 4);
chk('eg_adf finite & negative on AR(0.5)', isfinite(t1) && t1 < 0, sprintf('t_eg=%.3f', t1));

%% (C) LOADER smoke tests (report-only failures don't crash the suite)
fprintf('\n[C] Loader smoke tests:\n');
try
    [yq, v] = load_macro_csv(fullfile(root,'dataset.csv'), 'au_irate');
    chk('load_macro_csv(dataset.csv, au_irate)', ~isempty(v) && all(isfinite(v)), sprintf('n=%d range[%.2f,%.2f]', numel(v), min(v), max(v)));
catch e, chk('load_macro_csv', false, e.message); end
try
    [yq, v] = load_commodity_quarterly(fullfile(root,'data','abs_rba','rba_i02_commodity.xlsx'));
    chk('load_commodity_quarterly (A$ col 2)', ~isempty(v) && all(v>0), sprintf('n=%d range[%.1f,%.1f]', numel(v), min(v), max(v)));
catch e, chk('load_commodity_quarterly', false, e.message); end
try
    S = load_supply_sector();
    chk('load_supply_sector (.mat)', isstruct(S) && isfield(S,'yq'), sprintf('%d fields', numel(fieldnames(S))));
catch e, chk('load_supply_sector', false, e.message); end
try
    [yq, v] = load_abs_series(fullfile(root,'data','abs_rba','abs_5206_industry_gva.xlsx'), 'Data1', ...
                              {'Public administration and safety','Seasonally Adjusted'});
    chk('load_abs_series (header-text matcher)', ~isempty(v) && all(v>0), sprintf('n=%d latest=%.0f', numel(v), v(end)));
catch e, chk('load_abs_series', false, e.message); end
try
    yq2 = (1990*4+1):(1990*4+10); va=(1:10)'; yqb=(1990*4+3):(1990*4+12); vb=(1:10)'+100;
    [yc, a, b] = align_quarters(yq2(:), va, yqb(:), vb);
    chk('align_quarters intersection', numel(yc)==8 && a(1)==3 && b(1)==101, sprintf('n=%d', numel(yc)));
catch e, chk('align_quarters', false, e.message); end

fprintf('\n==================== %d passed, %d failed ====================\n\n', np, nf);
if nf > 0, error('test_phase0: %d checks failed', nf); end
end
