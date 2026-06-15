function ok = run_port_regression(names)
%RUN_PORT_REGRESSION  Diff harness for the Python->MATLAB estimation port (§5
%   of PORT_ESTIMATION_TO_MATLAB_PLAN.md). For each ported estimate_X.m:
%     1. run it -> results_X.matport.txt (sibling; never overwrites the
%        committed results_X.txt, which stays the golden regression target);
%     2. compare: byte-identical => PASS; otherwise a NUMERIC diff — extract
%        every numeric token from both files in order and compare elementwise
%        (|delta| <= 5e-5 on decimals; integer tokens, e.g. N, must match
%        exactly; token counts must match => identical static text).
%   ok = run_port_regression()        % all registered ports
%   ok = run_port_regression(names)   % cellstr subset, e.g. {'mining_supply'}
%
%   Run headless:
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch ...
%       "cd('data/pac_blocks/matlab_io'); run_port_regression"
here = fileparts(mfilename('fullpath'));
blocks = fileparts(here);
addpath(here);
addpath(fullfile(blocks, '..', 'pac_helpers'));
addpath(blocks);

if nargin < 1 || isempty(names)
    names = {
        'inventories_ecm'
        'mining_employment_accelerator'
        'mining_capital_elasticity'
        'mining_investment_ecm'
        'mining_supply'
        'mining_employment'
        'nmk_employment'
        'nmk_gap'
        'houseinv_deflator_ecm'
        'houseprice_ecm'
        'housing_investment_structural'
        'dwelling_supply'
        'dwelling_consumption'
        'housing_wealth_consumption'
        'coupling1_toti'
        'tot_fiscal_channels'
        'mining_structural_tests'
        'mortgage_anchor'
        'mining_wage'
        'mining_ttb'
        'dsr_endogenous'
        'rent_cpi'
        'housing_demand_pressure'
        'housing_tobinq'
        'housing_capgains'
        'nmk_trend'
        'public_capital'
        'public_wage'
        'pcom_world_demand'
        'pcomgap_persistence'
        'qm_world_demand'
        'mining_domestic_demand'
        'farm_gap'
        'govt_ec'
        'fin_wealth_consumption'
        'sovereign_premium'
        'mining_deflator_lags'
        'wage_spillover'
        'cpi_components'
        };
end
if ischar(names), names = {names}; end

TOL = 5e-5;
ok = true;
fprintf('\n=== estimation-port regression: %d estimator(s) ===\n', numel(names));
for i = 1:numel(names)
    name = names{i};
    golden = fullfile(blocks, ['results_' name '.txt']);
    ported = fullfile(blocks, ['results_' name '.matport.txt']);
    fprintf('\n--- %s ---\n', name);
    assert(exist(golden, 'file') == 2, 'missing golden file %s', golden);
    fn = str2func(['estimate_' name]);
    fn(ported);
    [pass, msg] = compare_results(golden, ported, TOL);
    if pass
        fprintf('>>> %-32s PASS  (%s)\n', name, msg);
    else
        fprintf(2, '>>> %-32s FAIL  %s\n', name, msg);
        ok = false;
    end
end
fprintf('\n=== %s ===\n', tern(ok, 'ALL PASS', 'FAILURES PRESENT'));
if ~ok && usejava('desktop') == false
    exit(1);   % headless -batch: nonzero exit on failure
end
end

function [pass, msg] = compare_results(golden, ported, tol)
g = fileread(golden);
p = fileread(ported);
if isequal(g, p)
    pass = true; msg = 'byte-identical'; return;
end
% numeric diff: every signed numeric token, in order
pat = '[-+]?\d+\.\d+|[-+]?\d+';
[gt, gs] = tokens(g, pat);
[pt, ps] = tokens(p, pat);
if ~isequal(gs, ps)
    pass = false;
    msg = sprintf('static text differs (run: diff %s %s)', golden, ported);
    return;
end
if numel(gt) ~= numel(pt)
    pass = false;
    msg = sprintf('numeric token count differs: golden %d vs port %d', numel(gt), numel(pt));
    return;
end
bad = {};
for j = 1:numel(gt)
    gv = str2double(gt{j}); pv = str2double(pt{j});
    isint = ~contains(gt{j}, '.');
    if isint
        if gv ~= pv, bad{end+1} = sprintf('int token %d: %s vs %s', j, gt{j}, pt{j}); end %#ok<AGROW>
    elseif abs(gv - pv) > tol
        bad{end+1} = sprintf('token %d: %s vs %s (|d|=%.2g)', j, gt{j}, pt{j}, abs(gv-pv)); %#ok<AGROW>
    end
end
pass = isempty(bad);
if pass
    msg = sprintf('numeric match within %.0e (%d tokens)', tol, numel(gt));
else
    msg = strjoin(bad, '; ');
end
end

function [toks, skel] = tokens(s, pat)
% numeric tokens + the residual "skeleton" text (must be identical across files)
toks = regexp(s, pat, 'match');
skel = regexprep(s, pat, '#');
end

function s = tern(c, a, b)
if c, s = a; else, s = b; end
end
