% make_rdp_var_irfs.m
% =========================================================================
% AUSPAC RDP Section 3 -- Belief VAR IRFs (DESIGN F2-F3).
%
% Produces:
%   documentation/rdp/figures/var_irf_rate.pdf  (F2: 100bp policy-rate shock)
%   documentation/rdp/figures/var_irf_world.pdf (F3: 1pp US output-gap shock)
%
% =========================================================================
% ★★★ REWRITTEN 2026-08-12 -- THE COMPANION IS NOW READ FROM THE MODEL.
%
% WHAT WAS WRONG. This script used to REBUILD the belief companion by hand: it re-declared ~20
% belief parameters as literals and assembled its own A0/A1. That reconstruction was a 10-state
% SUBSET of the real 23-state esat_consumption companion, and it had drifted three separate ways:
%
%   (1) STALE PARAMETERS. lambda_pi_belief, rho_u_gap and rho_g_belief sat at their 2026-07-03
%       vintage while au_pac.mod had moved to 0.2578 / 0.8261 / 0.7399. Two PUBLISHED figures were
%       drawn from a companion that no longer existed. Check L now guards the general case, but
%       the real fix is to hold no copy at all -- which is this file.
%   (2) A DIFFERENT MATRIX. max|eig| of the reconstruction was 0.945; the real companion's is
%       0.9850, which is the number Section 3 quotes. Two objects were sharing the symbol Phi.
%   (3) SHOCK-SIZE MISMATCH. The IRFs were computed for a UNIT shock while the caption quotes a
%       100bp shock, and the caption's numbers were the unit-shock values times 0.25. The PLOTTED
%       figure was therefore 4x the magnitudes its own caption stated, and fraction-class gaps
%       were plotted raw under an axis labelled '%'.
%
% WHAT IT DOES NOW. Reads Phi = A0^{-1}A_1 straight from Dynare via get_companion_matrix, exactly
% as archive/aux/diag_esat_irf.m does, and selects the ten panel states BY NAME. There are no belief
% parameters left in this file, so there is nothing to go stale: the figures are a function of the
% compiled model. Shock sizes are set in CAPTION UNITS (100bp = 0.25 %/q; 1pp = 0.01 fraction) so
% the plotted figure IS the object the caption describes, and each panel is converted to its own
% display unit instead of being plotted raw.
%
% RECONCILIATION. max|eig(Phi)| below must equal diag_esat_irf.m's 0.9850 and the value quoted in
% S03_expectations.tex. It is ASSERTED, not merely printed.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('archive/paper'); make_rdp_var_irfs"
% =========================================================================

clear; clc;
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

%% ---- Paths -------------------------------------------------------------
% ⚠ FIXED 2026-08-12: this was TWO fileparts with the comment ".../AUSPAC", true only while the
% script lived in archive/. The 2026-07-27 restructure moved it to archive/paper/, so it resolved to
% AUSPAC/archive and the old mkdir SILENTLY created a phantom archive/documentation/rdp/figures/ and
% wrote there, reporting success -- the published figures sat at their 2026-07-19 vintage. Assert,
% never mkdir: a wrong output path here is silent and lands in the paper.
repo_root = fileparts(fileparts(fileparts(mfilename('fullpath'))));   % .../AUSPAC
fig_dir   = fullfile(repo_root, 'documentation', 'rdp', 'figures');
aux_dir   = fullfile(repo_root, 'archive', 'aux');
assert(isfolder(fig_dir), 'make_rdp_var_irfs: figures dir not found at %s', fig_dir);
assert(isfolder(aux_dir), 'make_rdp_var_irfs: archive/aux not found at %s', aux_dir);

%% ---- Read the REAL companion from the model ----------------------------
% Dynare needs the .mod in the working directory. Compiling aux_consumption.mod writes only into
% archive/aux/ and never touches archive/au_pac/, so the production build is not disturbed -- the
% same property diag_esat_irf.m relies on.
orig_dir = pwd;
cleanup  = onCleanup(@() cd(orig_dir));   %#ok<NASGU>
cd(aux_dir);
dynare aux_consumption.mod nograph nolog

% ⚠ STAY in aux_dir for this call. get_companion_matrix dispatches to the Dynare-generated PACKAGE
% aux_consumption.varmatrices, which lives in +aux_consumption/ inside the compile directory and is
% only resolvable from there (or via an explicit addpath). Returning to the repo root first fails
% with "Unrecognized function or variable 'aux_consumption.varmatrices'".
[A0, ~, AR, ~] = get_companion_matrix('esat_consumption', 'var');
names = M_.var.esat_consumption.list_of_variables_in_companion_var;
cd(orig_dir);
names = cellfun(@(x) strtrim(char(x)), names, 'UniformOutput', false);
k = numel(names);
if ndims(AR) == 3, AR1 = AR(:,:,1); else, AR1 = AR; end
if isempty(A0), A0 = eye(k); end
A0  = A0(1:k, 1:k);
Phi = A0 \ AR1(1:k, 1:k);

ev     = eig(Phi);
maxeig = max(abs(ev));
fprintf('\n=== E-SAT companion read from the model ===\n');
fprintf('  states k = %d   max|eig(Phi)| = %.4f\n', k, maxeig);
assert(maxeig < 1.0, 'Companion is NOT stable (max|eig| = %.6f >= 1).', maxeig);
assert(abs(maxeig - 0.9850) < 5e-4, ...
    ['max|eig(Phi)| = %.4f but archive/aux/diag_esat_irf.m and S03_expectations.tex both say ' ...
     '0.9850. Either the companion moved (update BOTH readers and the paper) or this script is ' ...
     'reading the wrong object.'], maxeig);

%% ---- The ten panel states, selected BY NAME ----------------------------
% Order and display names unchanged from the published figures.
panel_vars = {'yhat_nm','q_m_gap','yhat_nmk_gap','yhat_dw_gap','i_gap', ...
              'pi_au_gap','u_gap','yhat_us','g_gap','s_gap'};
panel_names = {
    'Non-mining output', 'Mining utilisation', 'Non-market output', ...
    'Dwellings output',  'Policy rate',        'Inflation (belief)', ...
    'Unemployment',      'World demand',       'Fiscal (govt)',    ...
    'Exchange rate'
};
% Two-unit-class doctrine: i_gap and pi_au_gap are PERCENT class (%/q) and are shown as-is; every
% other panel is a fraction-class gap (0.01 = 1pp) and is shown as per cent (x100). Plotting
% fractions raw under a '%' axis label was one of the defects fixed here.
panel_mult = [100 100 100 100 1 1 100 100 100 100];
panel_unit = {'%','%','%','%','%/q','%/q','pp','%','%','%'};

pidx = zeros(1, numel(panel_vars));
for j = 1:numel(panel_vars)
    h = find(strcmp(names, panel_vars{j}), 1);
    assert(~isempty(h), 'panel state %s not found in the companion', panel_vars{j});
    pidx(j) = h;
end

%% ---- IRFs, in CAPTION UNITS -------------------------------------------
% A structural shock e to one equation gives impact state x = A0\e (the contemporaneous block is
% inverted exactly as in the reduced form Phi = A0\A1). Shock sizes are the caption's:
%   100bp policy shock = 0.25 %/q on i_gap ; 1pp US output gap = 0.01 (fraction) on yhat_us.
H = 40;
shocks = struct( ...
    'var',  {'i_gap', 'yhat_us'}, ...
    'size', {0.25, 0.01}, ...
    'desc', {'100bp policy-rate shock', '1pp US output-gap shock'}, ...
    'file', {'var_irf_rate.pdf', 'var_irf_world.pdf'});

irfs = cell(1, numel(shocks));
for s = 1:numel(shocks)
    j = find(strcmp(names, shocks(s).var), 1);
    assert(~isempty(j), 'shock variable %s not in companion', shocks(s).var);
    e = zeros(k, 1); e(j) = shocks(s).size;
    x = A0 \ e;
    P = zeros(k, H); P(:,1) = x;
    for t = 2:H, P(:,t) = Phi * P(:,t-1); end
    irfs{s} = (P(pidx, :)') .* panel_mult;     % H x 10, display units
end

%% ---- CAPTION STATISTICS ------------------------------------------------
% The RDP captions quote specific troughs/peaks off these figures and nothing reported them, so
% they could not be checked when the companion moved. Printed in the caption's own units so
% S03_expectations.tex is verifiable against a run rather than against memory.
fprintf('\n=== CAPTION STATISTICS (quote these in S03_expectations.tex) ===\n');
fprintf('max|eig(Phi)| = %.4f  (real esat_consumption companion, k = %d)\n', maxeig, k);
for s = 1:numel(shocks)
    fprintf('-- %s --\n', shocks(s).desc);
    for j = 1:numel(panel_vars)
        v = irfs{s}(:, j);
        [tv, tq] = min(v); [pv, pq] = max(v);
        fprintf('  %-14s trough %+9.4f @q%-3d peak %+9.4f @q%-3d [%s]\n', ...
            panel_vars{j}, tv, tq, pv, pq, panel_unit{j});
    end
end
fprintf('\n');

%% ---- Plotting utility --------------------------------------------------
% RBA RDP style: clean line plots, unit label top-left, Quarters x-label,
% direct panel title top-left, no legend boxes, vector PDF.
quarters = (1:H)';

function fig_var_irfs(quarters, irf, panel_names, panel_unit, fig_path, H)
    n_states = numel(panel_names);
    nrows = 2; ncols = 5;
    fig = figure('Visible', 'off', 'Units', 'centimeters', 'Position', [0 0 24 10]);
    for k = 1:n_states
        ax = subplot(nrows, ncols, k);
        plot(quarters, irf(:,k), 'k-', 'LineWidth', 1.0);
        hold on; yline(0, 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); hold off;
        xlim([1 H]); xticks([1 10 20 30 40]); box off;
        ax.TickLength = [0.015 0.015];
        ax.FontSize = 6.5; ax.XColor = [0 0 0]; ax.YColor = [0 0 0]; ax.GridAlpha = 0;
        title(panel_names{k}, 'FontSize', 7, 'FontWeight', 'normal', ...
              'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0 1.04 0]);
        if k > ncols, xlabel('Quarters', 'FontSize', 6.5); else, set(ax, 'XTickLabel', {}); end
        % per-panel unit label. The old figure hard-coded '%' on the left column only, which was
        % wrong for the two percent-class rate/inflation panels and for the pp unemployment panel.
        ylabel(panel_unit{k}, 'FontSize', 6, 'Rotation', 0, ...
               'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
    end
    set(fig, 'PaperPositionMode', 'auto');
    exportgraphics(fig, fig_path, 'ContentType', 'vector');
    close(fig);
    fprintf('Saved: %s\n', fig_path);
end

%% ---- Generate figures --------------------------------------------------
for s = 1:numel(shocks)
    fig_var_irfs(quarters, irfs{s}, panel_names, panel_unit, ...
                 fullfile(fig_dir, shocks(s).file), H);
end

fprintf('\n=== make_rdp_var_irfs.m complete ===\n');
fprintf('Companion: esat_consumption, %d states, max|eig| = %.4f\n', k, maxeig);
fprintf('Horizon: %d quarters. No belief parameters are hardcoded in this file.\n', H);
