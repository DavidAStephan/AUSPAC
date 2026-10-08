% run_trend_entry_probe — resolves scoping-doc §5 open issue (iii): HOW does the
% I(1) target trend enter a var_model composite-target companion?
%
% Three candidate idioms, all with the same host, target and gap component; only
% the trend block differs:
%   A  differenced state   diff(c_star) = rho*diff(c_star(-1)) + eps   (target_info_probe.mod,
%                          and the shape blocks/consumption_design2.mod adopts)
%   B  cointegrated pair   {c_star, c_bel} with the EC law              (trend_entry_coint.mod)
%   C  level random walk   c_star = c_star(-1) + eps                    (trend_entry_level.mod)
%
% Each is judged on compile -> pac.initialize -> mint, and on whether the dd
% component's h vector is nonzero (i.e. whether the trend carries forward content
% in the expectation at all) with a finite growth-neutrality correction.
% Judge by trend_entry_probe_report.txt's final token, never the exit code.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_trend_entry_probe.m')"

addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(mfilename('fullpath'));
addpath(fileparts(root));                 % pval.m — the live-M_ parameter reader
cd(root);

report = fullfile(root, 'trend_entry_probe_report.txt');
fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC trend-entry probe — how the I(1) target trend enters a var_model composite companion\n');
frep('scoping doc research/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md §5 open issue (iii)\n\n');

cases = { ...
    'target_info_probe', 'A  differenced state, kind dd   diff(c_star) = rho*diff(c_star(-1)) + eps'; ...
    'trend_entry_coint',  'B  cointegrated pair,  kind dd   {c_star, c_bel} EC law (the aux_consumption_dd idiom)'; ...
    'trend_entry_level',  'C  level random walk,  kind dd   c_star = c_star(-1) + eps  (WRONG CELL of the FRB/US table)'; ...
    'trend_entry_dl',     'D  level random walk,  kind dl   c_star = c_star(-1) + eps  (the taxonomy-consistent pairing)'};

ok = false(size(cases,1),1);
for k = 1:size(cases,1)
    nm = cases{k,1};
    frep('=== %s ===\n', cases{k,2});
    try
        if isfolder(fullfile(root, ['+' nm])), rmdir(['+' nm], 's'); end
        if isfolder(fullfile(root, nm)),       rmdir(nm, 's');       end
        clearvars -global M_ oo_ options_
        dynare(nm, 'nopreprocessoroutput', 'notime');
        frep('  compile     : PASS (%d endo, %d companion members)\n', ...
             M_.endo_nbr, numel(M_.var.esat_probe.eqn));
        pac.initialize('pac_probe');
        frep('  initialize  : PASS\n');
        pac.update.expectation('pac_probe');
        frep('  mint        : PASS\n');
        h1 = M_.param_names(startsWith(M_.param_names, 'h_pac_probe_component1_'));
        h2 = M_.param_names(startsWith(M_.param_names, 'h_pac_probe_component2_'));
        v1 = cellfun(@pval, h1); v2 = cellfun(@pval, h2);
        gn = pval('pac_probe_component1_pac_growth_neutrality_correction');
        frep('  dd component: %d h-params, max|h| = %.6e, nonzero entries:\n', numel(h1), max(abs(v1)));
        for i = 1:numel(h1)
            if abs(v1(i)) > 0, frep('      %-52s = %+.16f\n', h1{i}, v1(i)); end
        end
        frep('  ll component: %d h-params, max|h| = %.6e\n', numel(h2), max(abs(v2)));
        frep('  growth-neutrality correction (dd)                 = %+.16f (finite: %s)\n', gn, string(isfinite(gn)));
        ok(k) = isfinite(gn) && all(isfinite(v1)) && all(isfinite(v2));
        frep('  VERDICT     : %s\n\n', string(ok(k)));
    catch ME
        frep('  FAILED at this stage: %s\n', ME.message);
        frep('  identifier  : %s\n', ME.identifier);
        frep('  VERDICT     : false (minimal repro = auspac/probes/%s.mod)\n\n', nm);
    end
end

frep('summary: %d of %d idioms mint successfully\n', sum(ok), numel(ok));
frep('\n');
if any(ok)
    frep('TREND ENTRY PROBE: COMPLETE\n');
else
    frep('TREND ENTRY PROBE: NO WORKING IDIOM\n');
end
fclose(fid);
fprintf('trend-entry probe: report written to %s\n', report);
type(report);
