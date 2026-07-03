function report_precovid_robustness()
%REPORT_PRECOVID_ROBUSTNESS  Deep-review M7.4: pre-COVID robustness columns.
%
%   The trade and wage regressions run through 2020-21 with NO COVID treatment
%   (consumption/investment/employment carry explicit COVID dummies). This
%   report re-runs the three production estimators on a sample ending 2019Q4
%   via *_precovid.m variants that differ ONLY in the sample cut (+ output
%   file names), and tabulates full-sample vs pre-2020 headline coefficients:
%     - exports  (estimate_trade_exports / au_pac.mod b0_x, b1_x + gamma legs)
%     - imports  (estimate_trade_imports_dl — the PRODUCTION dl estimator the
%                 .mod cites for b0_m_ne/b1_m_ne; beta_m_ne=1 imposed)
%     - wage Phillips (estimate_wage_phillips_constrained: lambda_w, gamma_w,
%                 kappa_w slack slope)
%   Verdict rule per parameter: |Delta| / SE_full-sample. <1 stable, 1-2
%   marginal, >=2 unstable. Equation verdict = worst headline parameter.
%
%   Production scripts are NOT modified; the results files they overwrite
%   when re-run here are snapshotted and RESTORED (onCleanup-guarded), so
%   committed outputs stay bit-identical. Output:
%   data/pac_blocks/results_precovid_robustness.txt (+ the per-equation
%   results_*_precovid.{mat,txt} written by the variants).

here    = fileparts(mfilename('fullpath'));          % .../data/pac_blocks
datadir = fileparts(here);
addpath(fullfile(datadir, 'pac_helpers'));

% --- snapshot production results the full-sample re-runs will overwrite -------------------
protected = {'results_exports', 'results_wage_phillips_constrained'};
bakdir = fullfile(tempdir, ['auspac_precovid_bak_' char(datetime('now','Format','yyyyMMddHHmmss'))]);
mkdir(bakdir);
for p = 1:numel(protected)
    for ext = {'.txt', '.mat'}
        f = fullfile(here, [protected{p} ext{1}]);
        if exist(f, 'file'), copyfile(f, fullfile(bakdir, [protected{p} ext{1}])); end
    end
end
cleanup = onCleanup(@() local_restore(bakdir, here, protected)); %#ok<NASGU>

%% ============================== EXPORTS ==================================================
fprintf('=== exports: full sample ===\n');
run_capture(fullfile(here, 'estimate_trade_exports.m'));
XF = load(fullfile(here, 'results_exports.mat'));
fprintf('=== exports: pre-COVID ===\n');
run_capture(fullfile(here, 'estimate_trade_exports_precovid.m'));
XP = load(fullfile(here, 'results_exports_precovid.mat'));

% headline rows: {name, full, pre, se_full (NaN = ratio/no SE)}
% ECM-form SE mapping: b0_x = -a1 -> se(2); b1_x = a4 -> se(5); b2_x -> se(6);
% b3_x -> se(7); b4_x -> se(8). beta_x/gamma_x are ratios (no delta-method SE reported).
rows_x = { ...
  'b0_x (ECM speed)',        XF.b0_x,    XP.b0_x,    XF.se(2); ...
  'b1_x (dln_x lag)',        XF.b1_x,    XP.b1_x,    XF.se(5); ...
  'beta_x (LR yhat_us)',     XF.beta_x,  XP.beta_x,  NaN; ...
  'gamma_x (LR s_gap leg)',  XF.gamma_x, XP.gamma_x, NaN; ...
  'b2_x (yhat_us contemp)',  XF.b2_x,    XP.b2_x,    XF.se(6); ...
  'b3_x (s_gap contemp)',    XF.b3_x,    XP.b3_x,    XF.se(7); ...
  'b4_x (dln_pcom)',         XF.b4_x,    XP.b4_x,    XF.se(8)};
note_x = sprintf('full N=%d, pre-COVID N=%d; HP centering re-run on the cut sample', XF.N, XP.N);

%% ============================== IMPORTS (dl, production) =================================
fprintf('=== imports (dl): full sample ===\n');
txt_m = run_capture(fullfile(here, 'estimate_trade_imports_dl.m'));
% parse the ADOPTED trend-only spec (first of the two spec blocks)
tok = regexp(txt_m, 'STEP 2 \(ECM; N=(\d+), R\^2=([-\d.]+)\): z\(-1\) coef ([+-]\d+\.\d+) \(t=([+-]\d+\.\d+)\) ; dln_m\(-1\) ([+-]\d+\.\d+) \(t=([+-]\d+\.\d+)\)', 'tokens');
assert(numel(tok) >= 1, 'could not parse production imports_dl STEP 2 output');
v = cellfun(@str2double, tok{1});                    % [N2 R2 zcoef t_z b1 t_b1] (spec 1)
MF = struct('N', v(1), 'b0', -v(3), 't_b0', v(4), 'b1', v(5), 't_b1', v(6));
MF.se_b0 = abs(MF.b0 / MF.t_b0);  MF.se_b1 = abs(MF.b1 / MF.t_b1);

fprintf('=== imports (dl): pre-COVID ===\n');
run_capture(fullfile(here, 'estimate_trade_imports_dl_precovid.m'));
MPd = load(fullfile(here, 'results_imports_dl_precovid.mat'));
MP  = MPd.res(1);                                    % trend-only spec (adopted)

rows_m = { ...
  'b0_m_ne (EC speed)',  MF.b0, MP.b0_m_ne, MF.se_b0; ...
  'b1_m_ne (dln_m AR1)', MF.b1, MP.b1_m_ne, MF.se_b1};
note_m = sprintf(['full N=%d, pre-COVID N=%d (trend-only spec, as adopted); beta_m_ne=1 IMPOSED both samples; ' ...
                  'gamma_m_ne stays calibrated (-0.40, s_gap leg wrong-signed in both samples)'], MF.N, MP.N2);

%% ============================== WAGE PHILLIPS (constrained) ==============================
fprintf('=== wage Phillips: full sample ===\n');
txt_w = run_capture(fullfile(here, 'estimate_wage_phillips_constrained.m'));
WF = load(fullfile(here, 'results_wage_phillips_constrained.mat'));
% unconstrained SEs are printed but not saved by the production script — parse them
se_w = NaN(3,1); pn = {'lambda_w', 'gamma_w', 'kappa_w'};
for k = 1:3
    t2 = regexp(txt_w, [pn{k} '\s*=\s*[+-]?\d+\.\d+\s*\(se\s*(\d+\.\d+),'], 'tokens', 'once');
    if ~isempty(t2), se_w(k) = str2double(t2{1}); end
end
assert(all(~isnan(se_w)), 'could not parse wage unconstrained SEs');

fprintf('=== wage Phillips: pre-COVID ===\n');
run_capture(fullfile(here, 'estimate_wage_phillips_constrained_precovid.m'));
WP = load(fullfile(here, 'results_wage_phillips_constrained_precovid.mat'));

rows_w = { ...
  'lambda_w (own lag)',        WF.lambda_w, WP.lambda_w, se_w(1); ...
  'gamma_w (CPI indexation)',  WF.gamma_w,  WP.gamma_w,  se_w(2); ...
  'kappa_w (slack slope)',     WF.kappa_w,  WP.kappa_w,  se_w(3)};
note_w = sprintf(['full N=%d, pre-COVID N=%d; CONSTRAINED QP values (production), Deltas scaled by the ' ...
                  'full-sample UNCONSTRAINED OLS SEs (classical SEs do not apply where constraints bind; ' ...
                  'gamma_w sits on its >=0 boundary in both samples)'], WF.N, WP.N);

%% ============================== REPORT ===================================================
L = {};
L{end+1} = 'PRE-COVID ROBUSTNESS COLUMNS (sample cut 2019Q4) — deep-review M7.4';
L{end+1} = sprintf('Generated %s by report_precovid_robustness.m', char(datetime('now')));
L{end+1} = 'Trade + wage regressions have no COVID dummies (unlike consumption/investment/employment);';
L{end+1} = 'these columns re-estimate them on data ending 2019Q4 via *_precovid.m variants that differ';
L{end+1} = 'ONLY in the sample cut. Verdict per parameter: |Delta|/SE(full): <1 STABLE, 1-2 MARGINAL, >=2 UNSTABLE.';
L{end+1} = '';
L = emit_block(L, 'EXPORTS  (estimate_trade_exports vs _precovid; au_pac.mod b0_x/b1_x)', rows_x, note_x);
L = emit_block(L, 'IMPORTS dl (estimate_trade_imports_dl vs _precovid; au_pac.mod b0_m_ne/b1_m_ne)', rows_m, note_m);
L = emit_block(L, 'WAGE PHILLIPS (estimate_wage_phillips_constrained vs _precovid; lambda_w/gamma_w/kappa_w)', rows_w, note_w);

txt = strjoin(L, newline);
fid = fopen(fullfile(here, 'results_precovid_robustness.txt'), 'w');
fprintf(fid, '%s\n', txt);
fclose(fid);
fprintf('\n%s\n\nWrote %s\n', txt, fullfile(here, 'results_precovid_robustness.txt'));
end

%% ------------------------------------------------------------------------------------------
function L = emit_block(L, title, rows, note)
L{end+1} = repmat('-', 1, 100);
L{end+1} = title;
L{end+1} = sprintf('%-26s %12s %12s %10s %10s %10s', 'param', 'full-sample', 'pre-2020', 'Delta', 'SE(full)', '|D|/SE');
worst = 0; worst_name = '';
for r = 1:size(rows,1)
    d = rows{r,3} - rows{r,2};
    if isnan(rows{r,4})
        ratio_s = 'n/a';
        se_s    = 'n/a';
    else
        ratio = abs(d) / rows{r,4};
        ratio_s = sprintf('%10.2f', ratio);
        se_s    = sprintf('%10.4f', rows{r,4});
        if ratio > worst, worst = ratio; worst_name = strtok(rows{r,1}); end
    end
    L{end+1} = sprintf('%-26s %12.4f %12.4f %10.4f %10s %10s', rows{r,1}, rows{r,2}, rows{r,3}, d, se_s, ratio_s); %#ok<AGROW>
end
if worst < 1
    verdict = sprintf('STABLE (max |Delta|/SE = %.2f, %s)', worst, worst_name);
elseif worst < 2
    verdict = sprintf('MARGINAL (max |Delta|/SE = %.2f on %s)', worst, worst_name);
else
    verdict = sprintf('UNSTABLE (max |Delta|/SE = %.2f on %s)', worst, worst_name);
end
L{end+1} = ['VERDICT: ' verdict];
L{end+1} = ['Note: ' note];
L{end+1} = '';
end

function txt = run_capture(script_path)
% Runs an estimator script in THIS function's workspace (isolating any
% clc/workspace effects from the caller) and captures its stdout.
txt = evalc('run(script_path)');
end

function local_restore(bakdir, here, protected)
for p = 1:numel(protected)
    for ext = {'.txt', '.mat'}
        b = fullfile(bakdir, [protected{p} ext{1}]);
        if exist(b, 'file'), copyfile(b, fullfile(here, [protected{p} ext{1}])); end
    end
end
fprintf('pre-run production results files RESTORED.\n');
end
