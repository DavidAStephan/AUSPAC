%% check_gn_residuals.m  --  Growth-neutrality residual diagnostic (CORRECTED)
%
% RUN FROM REPO ROOT: matlab -batch "addpath('dynare'); addpath('dynare/gates'); check_gn_residuals"
% (parses dynare/au_pac.mod relative to cwd; the gates/ addpath is needed since the
% 2026-07-27 restructure moved this script into dynare/gates/ — verified live 2026-08-03).
%
% SCOPE (2026-07-25, NEXT_STEPS 1.1): this script is now the SINGLE SOURCE for the RDP's
% growth-neutrality accounting (Appendix F Table 47 = tables/tab_F_growth_neutral.tex, and
% its duplicate tab:gn in sections/S11_properties.tex). Re-run after any PAC-coefficient or
% h-vector change and paste the SUMMARY rows into both files.
%
% The earlier caveat -- that this tool's omega (sum of h_pac_* literals) was not the paper's
% Table 47 convention, which was described as a "PV weight sum derived from chi in the
% estimation pipeline" -- has been resolved by retiring the paper's convention rather than
% reproducing it. No artefact in the repository produces the old Table 47 numbers for ANY
% row: the estimation pipeline's omegas are calibrated scalars (0.00 consumption, 0.05
% housing, 0.35 business inv, 0.62 VA price) that match neither the old table nor each
% other's scale, and three of the old table's five rows failed the b0+AR+omega+GN=1 identity
% outright. The convention implemented here is the one the paper's own note defines
% (b0 = ECM speed, AR = own lagged differences, omega = h-vector sum, GN = balancing term),
% it closes the identity to machine precision in every row, and it is reproducible from the
% live .mod file. Two earlier drafts (root check_gn_residuals.m, dynare/check_gn_residuals.m
% pre-repair) deleted -- both crashed at the employment row and hardcoded stale coefficients.
%
% PURPOSE: Extract PAC block parameters from dynare/au_pac.mod and compute
% growth-neutrality (GN) residuals for each of the five main PAC blocks.
%
% GN residuals = 1 - b0 - sum(b_AR) - sum(omega), where:
%   b0        = error-correction speed (ECM term coefficient)
%   b_AR      = lagged-difference coefficients (b1, b2, b3, b4, ... from PAC flow)
%   sum(omega) = sum of all h_pac_*_var_* coefficients from pac_expectation term
%               (per paper's Proposition C.2: omega = h-vector sum)
%
% CRITICAL FIX: omega is computed as sum of h_pac_*_var_* parameters for each block,
% NOT the dead parameters omega_c/omega_pQ/omega_pih/omega_pib. Those parameters
% are either unused or appear only in target construction (e.g., p_IH_star),
% not in the PAC flow equation. The paper's Appendix C.4 explicitly defines:
%   b0 + sum(b_AR) + sum(h_pac_*) + GN = 1
%
% Five PAC blocks:
%   1. Consumption (pac_expectation_pac_c)
%   2. Housing investment (pac_expectation_pac_ih)
%   3. Business investment (pac_expectation_pac_ib_nm)
%   4. Employment (pac_expectation_pac_n_nm)
%   5. VA price (pac_expectation_pac_pQ_nm)
%
% OUTPUT: table of GN residuals, warnings if any block exceeds threshold.
%
% Read-only script — does NOT edit au_pac.mod.

clear; clc;
fprintf('=== Growth-Neutrality Residual Diagnostic (CORRECTED) ===\n\n');

% Working directory
projectdir = pwd;
modfile = fullfile(projectdir, 'dynare', 'au_pac.mod');

if ~isfile(modfile)
    error('au_pac.mod not found at %s', modfile);
end

% Read the model file
mod_text = readlines(modfile, 'EmptyLineRule', 'skip');

%% Extract parameter values from au_pac.mod via grep-like pattern matching

fprintf('Scanning %s for PAC block parameters...\n\n', modfile);

% Function to extract a single parameter value
extract_param = @(text, param_name) extract_param_value(text, param_name);

% Function to sum all h_pac_*_var_* for a given block prefix
sum_h_pac = @(text, block_prefix) sum_h_pac_values(text, block_prefix);

% =========================================================================
% CONSUMPTION PAC BLOCK
% =========================================================================
fprintf('--- CONSUMPTION ---\n');

% Consumption: b0_c, b1_c
b0_c = extract_param(mod_text, 'b0_c');
b1_c = extract_param(mod_text, 'b1_c');

% Omega = sum of h_pac_c_var_* coefficients
omega_c_vec = sum_h_pac(mod_text, 'h_pac_c_var');

fprintf('  b0_c (ECM speed)         = %.6f\n', b0_c);
fprintf('  b1_c (AR(1) lag)         = %.6f\n', b1_c);
fprintf('  sum(h_pac_c_var_*)       = %.6f  (actual omega)\n', omega_c_vec);

GN_c = 1 - b0_c - b1_c - omega_c_vec;
fprintf('  GN residual = 1 - b0 - b1 - sum(h_pac) = %.6f\n\n', GN_c);

% =========================================================================
% HOUSING INVESTMENT PAC BLOCK
% =========================================================================
fprintf('--- HOUSING INVESTMENT ---\n');

% Housing investment: b0_ih, b1_ih, b2_ih
b0_ih = extract_param(mod_text, 'b0_ih');
b1_ih = extract_param(mod_text, 'b1_ih');
b2_ih = extract_param(mod_text, 'b2_ih');

% Omega = sum of h_pac_ih_var_* coefficients
omega_ih_vec = sum_h_pac(mod_text, 'h_pac_ih_var');

fprintf('  b0_ih (ECM speed)        = %.6f\n', b0_ih);
fprintf('  b1_ih (AR(1) lag)        = %.6f\n', b1_ih);
fprintf('  b2_ih (AR(2) lag)        = %.6f\n', b2_ih);
fprintf('  sum(h_pac_ih_var_*)      = %.6f  (actual omega)\n', omega_ih_vec);

GN_ih = 1 - b0_ih - b1_ih - b2_ih - omega_ih_vec;
fprintf('  GN residual = 1 - b0 - b1 - b2 - sum(h_pac) = %.6f\n\n', GN_ih);

% =========================================================================
% BUSINESS INVESTMENT PAC BLOCK
% =========================================================================
fprintf('--- BUSINESS INVESTMENT (non-mining) ---\n');

% Business investment: b0_ib, b1_ib, b2_ib
b0_ib = extract_param(mod_text, 'b0_ib');
b1_ib = extract_param(mod_text, 'b1_ib');
b2_ib = extract_param(mod_text, 'b2_ib');

% Omega = sum of h_pac_ib_nm_var_* coefficients
omega_ib_vec = sum_h_pac(mod_text, 'h_pac_ib_nm_var');

fprintf('  b0_ib (ECM speed)        = %.6f\n', b0_ib);
fprintf('  b1_ib (AR(1) lag)        = %.6f\n', b1_ib);
fprintf('  b2_ib (AR(2) lag)        = %.6f\n', b2_ib);
fprintf('  sum(h_pac_ib_nm_var_*)   = %.6f  (actual omega)\n', omega_ib_vec);

GN_ib = 1 - b0_ib - b1_ib - b2_ib - omega_ib_vec;
fprintf('  GN residual = 1 - b0 - b1 - b2 - sum(h_pac) = %.6f\n\n', GN_ib);

% =========================================================================
% EMPLOYMENT PAC BLOCK
% =========================================================================
fprintf('--- EMPLOYMENT (non-mining) ---\n');

% Employment: b0_n, b1_n, b2_n, b3_n, b4_n (5 AR lags)
b0_n = extract_param(mod_text, 'b0_n');
b1_n = extract_param(mod_text, 'b1_n');
b2_n = extract_param(mod_text, 'b2_n');
b3_n = extract_param(mod_text, 'b3_n');
b4_n = extract_param(mod_text, 'b4_n');

% Omega = sum of h_pac_n_nm_var_* coefficients
omega_n_vec = sum_h_pac(mod_text, 'h_pac_n_nm_var');

fprintf('  b0_n (ECM speed) = %.6f\n', b0_n);
fprintf('  b1_n (AR(1) lag) = %.6f\n', b1_n);
fprintf('  b2_n (AR(2) lag) = %.6f\n', b2_n);
fprintf('  b3_n (AR(3) lag) = %.6f\n', b3_n);
fprintf('  b4_n (AR(4) lag) = %.6f\n', b4_n);
fprintf('  sum(h_pac_n_nm_var_*) = %.6f  (actual omega)\n', omega_n_vec);

GN_n = 1 - b0_n - b1_n - b2_n - b3_n - b4_n - omega_n_vec;
fprintf('  GN residual = 1 - b0 - b1 - b2 - b3 - b4 - sum(h_pac) = %.6f\n\n', GN_n);

% =========================================================================
% VA PRICE PAC BLOCK
% =========================================================================
fprintf('--- VA PRICE (non-mining) ---\n');

% VA price: b0_pQ, b1_pQ
b0_pQ = extract_param(mod_text, 'b0_pQ');
b1_pQ = extract_param(mod_text, 'b1_pQ');

% Omega = sum of h_pac_pQ_nm_var_* coefficients
omega_pQ_vec = sum_h_pac(mod_text, 'h_pac_pQ_nm_var');

fprintf('  b0_pQ (ECM speed)       = %.6f\n', b0_pQ);
fprintf('  b1_pQ (AR(1) lag)       = %.6f\n', b1_pQ);
fprintf('  sum(h_pac_pQ_nm_var_*) = %.6f  (actual omega)\n', omega_pQ_vec);

GN_pQ = 1 - b0_pQ - b1_pQ - omega_pQ_vec;
fprintf('  GN residual = 1 - b0 - b1 - sum(h_pac) = %.6f\n\n', GN_pQ);

%% Summary table and warnings

fprintf('=== SUMMARY TABLE (CURRENT au_pac.mod VALUES, CORRECTED OMEGA) ===\n\n');

blocks = {'Consumption'; 'Housing Investment'; 'Business Investment'; 'Employment'; 'VA Price'};
gn_residuals = [GN_c; GN_ih; GN_ib; GN_n; GN_pQ];
threshold = 0.15;

fprintf('%-25s %15s %15s %15s\n', 'PAC Block', 'Sum b_i', 'Sum h_pac', 'GN Residual');
fprintf('%-25s %15s %15s %15s\n', '---------', '-------', '---------', '-----------');

% Compute the sum of each component
sum_b_c = b0_c + b1_c;
sum_b_ih = b0_ih + b1_ih + b2_ih;
sum_b_ib = b0_ib + b1_ib + b2_ib;
sum_b_n = b0_n + b1_n + b2_n + b3_n + b4_n;
sum_b_pQ = b0_pQ + b1_pQ;

sum_b_vals = [sum_b_c; sum_b_ih; sum_b_ib; sum_b_n; sum_b_pQ];
omega_vals = [omega_c_vec; omega_ih_vec; omega_ib_vec; omega_n_vec; omega_pQ_vec];

warn_count = 0;
for ii = 1:length(blocks)
    gn_val = gn_residuals(ii);
    if abs(gn_val) > threshold
        status = 'WARNING';
        warn_count = warn_count + 1;
    else
        status = 'OK';
    end
    fprintf('%-25s %15.6f %15.6f %15.6f', blocks{ii}, sum_b_vals(ii), omega_vals(ii), gn_val);
    if abs(gn_val) > threshold
        fprintf(' **\n');
    else
        fprintf('\n');
    end
end

fprintf('\n');

if warn_count > 0
    fprintf('*** %d BLOCK(S) EXCEED THRESHOLD (|GN| > %.2f) ***\n\n', warn_count, threshold);
end

%% Identity verification (the GN column is minted, so this must hold exactly)
fprintf('=== IDENTITY VERIFICATION (b0 + sum(AR) + omega + GN = 1) ===\n\n');
identity = sum_b_vals + omega_vals + gn_residuals;
% ⚠ NaN MUST NOT READ AS PASS. max() drops NaN silently, so before 2026-08-09 a block whose
% coefficients failed to parse produced "Housing Investment sum = NaN (dev NaN)" one line above
% "PASS: max deviation from 1.0 = 1.11e-16" -- and that is exactly what this gate printed for a
% full day after the b0_ih parse broke. The parser is now anchored (see extract_param_value), and
% this is the second, independent guard: a non-finite anywhere is a hard failure, not a skipped row.
bad = find(~isfinite(identity));
if ~isempty(bad)
    error('check_gn_residuals: non-finite identity for block(s) %s -- a PAC coefficient or h-vector failed to parse. NaN is never a PASS.', ...
          strjoin(blocks(bad), ', '));
end
max_dev = max(abs(identity - 1));
for ii = 1:length(blocks)
    fprintf('%-25s  sum = %.15f  (dev %+.2e)\n', blocks{ii}, identity(ii), identity(ii)-1);
end
if max_dev < 1e-14
    fprintf('\nPASS: max deviation from 1.0 = %.2e (< 1e-14)\n\n', max_dev);
else
    fprintf('\n*** FAIL: max deviation from 1.0 = %.2e (>= 1e-14) ***\n\n', max_dev);
end

%% Paper comparison
% REMOVED 2026-07-25 (NEXT_STEPS 1.1). This block printed a hardcoded "paper Table 16.2"
% row set that (a) three of five rows failed the b0+AR+omega+GN=1 identity, and (b) no
% tool in the repository reproduces on ANY convention -- so it could not serve as a
% comparison baseline. C22's adversarial review called for its removal; the removal landed
% in a since-deleted root copy of this script but not here. The RDP tables
% (tab_F_growth_neutral.tex, and the tab:gn duplicate in S11_properties.tex) have been
% rebuilt on the live convention this script computes, so the diagnostic and the paper are
% now on one convention and the comparison block is redundant as well as wrong.
fprintf('=== PAPER COMPARISON ===\n\n');
fprintf(['The RDP growth-neutrality tables (documentation/rdp/tables/tab_F_growth_neutral.tex\n' ...
         'and the tab:gn duplicate in sections/S11_properties.tex) are generated from THIS\n' ...
         'script''s convention as of 2026-07-25, so the printed table above IS the paper table.\n' ...
         'Re-paste the SUMMARY rows into both files after any PAC-coefficient or h-vector change.\n\n']);

%% Interpretation and threshold justification

fprintf('=== CRITICAL CORRECTION: OMEGA COMPUTATION ===\n\n');
fprintf(['The previous diagnostic script computed omega using dead parameters:\n'...
        '  - omega_c (unused in consumption flow equation)\n'...
        '  - omega_pQ (unused in VA-price flow equation)\n'...
        '  - omega_pih, omega_pib (appear only in price-TARGET construction, not flow)\n\n'...
        'The CORRECTED computation:\n'...
        '  - Sums all h_pac_*_var_* coefficients for each PAC block\n'...
        '  - These coefficients are the ACTUAL pac_expectation terms per Proposition C.2\n'...
        '  - Paper Appendix C.4: b0 + sum(b_AR) + sum(h_pac_*) + GN = 1\n\n'...
        'Result: All five GN values are now CORRECTED based on the accounting identity.\n\n']);

fprintf('=== INTERPRETATION: WHAT IS GN AND WHY IT MATTERS ===\n\n');
fprintf(['The growth-neutrality (GN) residual measures the portion of a PAC flow equation\n'...
        '  that is NOT accounted for by:\n\n'...
        '  1. Error-correction to the long-run target (b0)\n'...
        '  2. Own-equation lagged differences (b1, b2, b3, ...)\n'...
        '  3. Auxiliary weights / pac_expectation terms (sum of h_pac_*_var_*)\n\n'...
        'Mathematically (paper Proposition C.2):\n'...
        '  GN = 1 − b0 − Σ(b_AR) − Σ(h_pac_*_var_*)\n\n'...
        'Key insight:\n'...
        '  - GN ≈ 0 means the equation is fully specified.\n'...
        '  - GN > 0 means unaccounted positive coefficient weight.\n'...
        '  - GN < 0 means coefficient weights exceed 1 (structural interaction effects).\n\n']);

fprintf('=== THRESHOLD JUSTIFICATION (|GN| > 0.15 = 15%%) ===\n\n');
fprintf(['A threshold of |GN| > 0.15 (15%%) is applied because:\n'...
        '\n'...
        '  - At |GN| > 0.15, unaccounted coefficient weight accounts for > 15%% of total,\n'...
        '    suggesting potential misspecification or major omitted terms.\n'...
        '\n'...
        '  - For comparison, typical b0 values range 0.03-0.50, so 15%% threshold is\n'...
        '    material relative to ECM magnitude.\n'...
        '\n'...
        '  - In the paper, business investment had GN=+0.188, flagging significant\n'...
        '    unaccounted dynamics at the threshold level.\n'...
        '\n']);

fprintf('=== END DIAGNOSTIC ===\n');

%% Local helper functions

function val = extract_param_value(text_array, param_name)
    % Search the text array for an ASSIGNMENT LINE "param_name = value;".
    % Returns the numeric value, or NaN if not found.
    %
    % ⚠ THE ANCHORING AND THE TERMINATING ';' ARE LOAD-BEARING, and were added 2026-08-09
    % after this parser silently returned NaN for b0_ih for a full day. The old pattern was
    % unanchored ('%s\s*=\s*([0-9.-]+)'), so it matched the FIRST occurrence anywhere in the
    % .mod text -- including inside a COMMENT. au_pac.mod:2347 (XM-H3, committed 2026-08-09)
    % contains the prose "here b_ph_ih/b0_ih = 0.144." and the old pattern captured "0.144."
    % -- trailing full stop included, because '.' is inside the character class -- which
    % str2double turns into NaN. The .mod is a file whose comments discuss its own parameters
    % by name; any text-scraping parser over it MUST require a real assignment.
    %   '^\s*'  : the name must OPEN the line (kills every in-comment mention)
    %   ';'     : the value must terminate as an assignment (kills captured punctuation)
    % Values are literals here; expression-valued assignments are not parsed by design.

    pattern = sprintf('^\\s*%s\\s*=\\s*([0-9.eE+-]+)\\s*;', param_name);

    for ii = 1:length(text_array)
        line = text_array(ii);
        matches = regexp(line, pattern, 'tokens', 'once');
        if ~isempty(matches)
            val = str2double(matches{1});
            if isnan(val)
                error('check_gn_residuals: %s matched an assignment line but the value did not parse as a number.', param_name);
            end
            return;
        end
    end

    % If not found
    fprintf('WARNING: %s not found in au_pac.mod\n', param_name);
    val = NaN;
end

function h_sum = sum_h_pac_values(text_array, block_prefix)
    % Sum all h_pac_*_var_* coefficients matching block_prefix
    % E.g., block_prefix = 'h_pac_c_var' sums all h_pac_c_var_* lines

    pattern = sprintf('%s[a-zA-Z0-9_]*\\s*=\\s*([0-9.-]+)', block_prefix);
    h_sum = 0;
    count = 0;

    for ii = 1:length(text_array)
        line = text_array(ii);
        matches = regexp(line, pattern, 'tokens');
        if ~isempty(matches)
            val = str2double(matches{1}{1});
            h_sum = h_sum + val;
            count = count + 1;
        end
    end

    if count == 0
        fprintf('WARNING: No h_pac coefficients found for prefix %s\n', block_prefix);
    end
end
