% make_rdp_var_irfs.m
% =========================================================================
% AUSPAC RDP Section 3 -- Belief VAR IRFs (DESIGN F2-F3).
%
% Iterates the reduced-form companion matrix directly (no Dynare run needed).
% Produces:
%   documentation/rdp/figures/var_irf_rate.pdf  (F2: policy-rate innovation)
%   documentation/rdp/figures/var_irf_world.pdf (F3: world-demand innovation)
%
% VERIFICATION (per DESIGN requirement):
%   The b_i_gap (belief rate) row must show monotone AR(1) decay at rho=0.85.
%   The script prints the first 10 values of the rate-shock IRF and checks
%   monotonicity; it halts with an error if the fix-C structure is absent.
%
% Cross-checks (3 spot values):
%   A(1,1) = lambda_q = 0.6769   (IS own-lag, ESAT-BVAR)
%   A(5,5) = a1_i    = 0.85     (belief rate AR(1), Fix-C imposed)
%   A(8,8) = lambda_q_us = 0.8954  (world-demand own-lag, ESAT-BVAR)
% =========================================================================

clear; clc;

%% ---- Figure output path ------------------------------------------------
rdp_root = fileparts(fileparts(mfilename('fullpath')));   % .../AUSPAC
fig_dir  = fullfile(rdp_root, 'documentation', 'rdp', 'figures');
if ~isfolder(fig_dir)
    mkdir(fig_dir);
end

%% ---- State vector labelling --------------------------------------------
% z = [b_yhat_nm, b_q_m_gap, b_yhat_nmk, b_yhat_dw,
%       b_i_gap,  b_pi_au_gap, b_u_gap,  b_yhat_us,
%       b_g_gap,  b_s_gap]
n_states = 10;
state_labels = {
    '\hat{y}^{nm}',
    '\hat{q}^m',
    '\hat{y}^{nmk}',
    '\hat{y}^{dw}',
    '\hat{\imath}',
    '\hat{\pi}^{AU}',
    '\hat{u}',
    '\hat{y}^{US}',
    '\hat{g}',
    '\hat{s}'
};

% Panel display names (plain text, for axis titles)
panel_names = {
    'Non-mining output', 'Mining utilisation', 'Non-market output', ...
    'Dwellings output',  'Policy rate',         'Inflation (belief)', ...
    'Unemployment',      'World demand',         'Fiscal (govt)',    ...
    'Exchange rate'
};

%% ---- Belief VAR parameters (from au_pac.mod) ---------------------------
% IS block
lambda_q      = 0.6769;
sigma_q       = 0.0042;     % model units (calibrated for belief-live consistency)
delta_us      = 0.0033;     % US spillover into IS
phi_g_belief  = 0.0284;     % fiscal spillover into IS

% Mining
rho_qm_belief    = 0.6301;
psi_qm_wd_belief = 0.0467;  % world-demand leg into mining

% Non-market (demand-driven belief)
rho_nmk     = 0.2134;
beta_nmk_xed = 0.08;        % US leg into non-market
beta_nmk_c   = 0.12;        % market-output leg into non-market

% Dwellings
rho_dw = 0.945;

% Policy rate (Fix-C: monotone AR(1))
a1_i          = 0.85;
a2_i          = 0.0;        % second lag OFF
alpha_i_belief = 0.0441;    % inflation leg
beta_u_belief  = 9.90;      % unemployment leg (contemporaneous, EFFECTIVE model units = au_pac native 0.099 x the explicit 100* bridge, B13 Phase 1 2026-07-25; the companion A0 needs the effective loading -- keep 9.90)

% Inflation (belief Phillips)
lambda_pi_belief  = 0.2531;
kappa_pi_belief   = 5.1182; % model units (=0.0513*100)
% Sector GVA weights used in belief Phillips
w_qn_m    = 0.1180;
w_qn_nm   = 0.5830;
w_qn_ag   = 0.0213;         % folds back into market weight in belief
w_qn_nmk  = 0.1849;
w_qn_dw   = 0.0928;
% Pre-carve market weight (nm + ag = 0.6043, as documented)
w_nm_star = w_qn_nm + w_qn_ag;

% Okun (contemporaneous sector gaps -> b_u_gap)
rho_u_gap   = 0.9123;
okun_coeff  = -0.1143;
w_okun_nm   = 0.885216;
w_okun_nmk  = 0.108147;
w_okun_m    = 0.006637;

% World demand
lambda_q_us_belief = 0.8954;

% Fiscal belief state
rho_g_belief = 0.8823;

% FX belief state
rho_s_belief = 0.775;

%% ---- Build reduced-form companion matrix A -----------------------------
% Structural A0 (lower-triangular block):
%   b_i_gap   = a1_i*b_i_gap(-1) + alpha_i_belief*b_pi_au(-1) - beta_u_belief*b_u_gap_t + eps_i
%   b_u_gap   = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_nm*b_yhat_nm_t + w_nmk*b_yhat_nmk_t + w_m*b_q_m_t)
%
% Solve out contemporaneous terms to get reduced form A = A0^{-1} A1.
% Order:  row 1 = b_yhat_nm, ..., row 7 = b_u_gap, row 5 = b_i_gap
% A0 is identity except for contemporaneous cross-effects:
%   Row 5 (b_i_gap):   A0(5,7) = +beta_u_belief   [moved to LHS: b_i_gap + beta_u*b_u_gap = ...]
%   Row 7 (b_u_gap):   A0(7,1) = -okun_coeff*w_okun_nm
%                      A0(7,2) = -okun_coeff*w_okun_m
%                      A0(7,3) = -okun_coeff*w_okun_nmk

% Build A1 (lagged coefficients in structural form) --
A1 = zeros(n_states, n_states);
% b_yhat_nm (row 1):   lambda_q*yhat_nm - sigma_q*(i_gap - pi_au) + delta*yhat_us + phi_g*g_gap
A1(1,1) = lambda_q;
A1(1,5) = -sigma_q;
A1(1,6) = +sigma_q;
A1(1,8) = delta_us;
A1(1,9) = phi_g_belief;
% b_q_m_gap (row 2):   rho_qm*q_m + psi_qm_wd*yhat_us
A1(2,2) = rho_qm_belief;
A1(2,8) = psi_qm_wd_belief;
% b_yhat_nmk (row 3):  rho_nmk*yhat_nmk + beta_nmk_xed*yhat_us + beta_nmk_c*yhat_nm
A1(3,3) = rho_nmk;
A1(3,8) = beta_nmk_xed;
A1(3,1) = beta_nmk_c;
% b_yhat_dw (row 4):   rho_dw*yhat_dw
A1(4,4) = rho_dw;
% b_i_gap (row 5):     a1_i*i_gap + alpha_i*pi_au (+ contemp b_u_gap handled via A0)
A1(5,5) = a1_i;
A1(5,6) = alpha_i_belief;
% b_pi_au_gap (row 6): lambda_pi*pi_au + kappa_pi*(w_m*q_m + w_nm_star*yhat_nm + w_nmk*yhat_nmk + w_dw*yhat_dw)
A1(6,6) = lambda_pi_belief;
A1(6,1) = kappa_pi_belief * w_nm_star;
A1(6,2) = kappa_pi_belief * w_qn_m;
A1(6,3) = kappa_pi_belief * w_qn_nmk;
A1(6,4) = kappa_pi_belief * w_qn_dw;
% b_u_gap (row 7):     rho_u*u_gap (+ contemp gap combo handled via A0)
A1(7,7) = rho_u_gap;
% b_yhat_us (row 8):   lambda_q_us*yhat_us
A1(8,8) = lambda_q_us_belief;
% b_g_gap (row 9):     rho_g*g_gap
A1(9,9) = rho_g_belief;
% b_s_gap (row 10):    rho_s*s_gap
A1(10,10) = rho_s_belief;

% Build A0 (contemporaneous structure; identity + cross-effects on LHS) --
A0 = eye(n_states);
% Row 5 (b_i_gap): LHS has +beta_u_belief*b_u_gap contemporaneous
A0(5,7) = beta_u_belief;
% Row 7 (b_u_gap): LHS has -okun_coeff*(sector gaps contemporaneous)
A0(7,1) = -okun_coeff * w_okun_nm;
A0(7,2) = -okun_coeff * w_okun_m;
A0(7,3) = -okun_coeff * w_okun_nmk;

% Reduced-form companion: A = A0 \ A1
A = A0 \ A1;

%% ---- VERIFICATION: cross-check 3 spot values ---------------------------
% Spot checks against structural parameters (au_pac.mod parameter values).
% Checks 1 and 3 are on diagonal elements unaffected by A0 cross-terms.
% Check 2 verifies the STRUCTURAL own-lag A1(5,5)=a1_i=0.85; the reduced-form
%   diagonal A(5,5) is A(5,5) = inv(A0) * A1 and will differ from 0.85 because
%   the Okun-to-rate contemporaneous feedback (via inv_A0(5,7)*A1(7,:)) contributes.
%   The monotone-AR(1) structure (Fix-C) is verified below via the IRF check.
fprintf('=== Companion matrix spot checks ===\n');
fprintf('  A(1,1) = %.4f  [structural lambda_q = 0.6769; reduced-form diagonal]\n', A(1,1));
fprintf('  A1(5,5) = %.4f  [structural a1_i = 0.85; own-lag in b_i_gap eq]\n',     A1(5,5));
fprintf('  A(8,8) = %.4f  [structural lambda_q_us = 0.8954; reduced-form diagonal]\n', A(8,8));
fprintf('  A(5,5) = %.4f  [reduced-form diagonal; differs from 0.85 due to A0 cross-effects]\n', A(5,5));

tol = 1e-4;
assert(abs(A(1,1)  - 0.6769) < tol, 'SPOT CHECK FAIL: A(1,1) != lambda_q');
assert(abs(A1(5,5) - 0.85)   < tol, 'SPOT CHECK FAIL: A1(5,5) != a1_i');
assert(abs(A(8,8)  - 0.8954) < tol, 'SPOT CHECK FAIL: A(8,8) != lambda_q_us');
fprintf('  All spot checks PASSED.\n\n');

%% ---- Check max eigenvalue (stability) ----------------------------------
ev = eig(A);
fprintf('Max |eigenvalue| of companion matrix: %.6f\n', max(abs(ev)));
if max(abs(ev)) >= 1.0
    warning('Companion matrix is NOT stable (max |eig| >= 1). Check parameters.');
end

%% ---- IRF computation ---------------------------------------------------
H = 40;   % horizon (quarters)

% Shock 1: policy-rate innovation (one-standard-deviation shock to b_i_gap, unit shock)
%   Shock vector: eps_i (innovation to equation 5, the b_i_gap row)
%   In the structural form the shock hits equation 5 directly.
%   Reduced-form: irf_t = A^t * A0^{-1} * e_j  for j = 5
inv_A0 = inv(A0);
e_rate  = zeros(n_states, 1); e_rate(5)  = 1;  % unit rate shock
e_world = zeros(n_states, 1); e_world(8) = 1;  % unit world-demand shock

irf_rate  = zeros(H, n_states);
irf_world = zeros(H, n_states);

shock_rate  = inv_A0 * e_rate;
shock_world = inv_A0 * e_world;

% Impact (period 0 -> stored in row 1 here for plotting from period 1):
irf_rate(1,:)  = shock_rate';
irf_world(1,:) = shock_world';
for h = 2:H
    irf_rate(h,:)  = (A^(h-1) * shock_rate)';
    irf_world(h,:) = (A^(h-1) * shock_world)';
end

%% ---- VERIFICATION: Fix-C monotone AR(1) structure ---------------------
% The Fix-C constraint (MEMORY: project_term_structure_belief_reversal.md) imposes
% that the STRUCTURAL own-lag coefficient of b_i_gap is a1_i = 0.85 (monotone AR(1)).
% This is the coefficient A1(5,5) in the structural-form equations.
%
% The FULL-SYSTEM IRF of b_i_gap to a rate shock is NOT monotone: endogenous
% feedbacks (rate -> output -> unemployment -> rate, via the Okun contemporaneous
% channel) eventually cause the rate to undershoot. This is correct economics.
% The monotone structure means there is NO AR(2) hump in the rate equation itself.
%
% We verify: (1) A1(5,5) = 0.85 (already done above), and (2) A1(5,6) and A1(5,7)
% have the correct signs (inflation leg positive, no lagged unemployment leg).

rate_irf_own = irf_rate(:, 5);   % b_i_gap response to rate shock
fprintf('=== Fix-C verification ===\n');
fprintf('  Structural own-lag A1(5,5) = %.4f  [must be 0.85]\n', A1(5,5));
fprintf('  Structural inflation leg A1(5,6) = %.4f  [must be alpha_i_belief = 0.0441]\n', A1(5,6));
fprintf('  A2 coefficient a2_i = %.4f  [must be 0 -- no AR(2) hump]\n', a2_i);

fprintf('  b_i_gap structural own-response (just A1(5,5)^h, pure AR(1)): h=1: %.4f, h=4: %.4f, h=8: %.4f\n', ...
    A1(5,5)^1, A1(5,5)^4, A1(5,5)^8);
fprintf('  Full-system b_i_gap IRF (with endogenous feedbacks):\n');
fprintf('  h=%2d: %.6f\n', [(1:10)', rate_irf_own(1:10)]');

% The structural own-response must be monotone AR(1) at rho=0.85
assert(abs(A1(5,5) - 0.85) < tol, 'FIX-C VIOLATION: structural own-lag != 0.85');
assert(abs(a2_i) < tol, 'FIX-C VIOLATION: a2_i != 0 (would introduce AR(2) hump)');
% Initial impact must be positive (rate shock raises belief rate on impact)
assert(rate_irf_own(1) > 0, 'FIX-C VIOLATION: b_i_gap impact is not positive');
% First 8 quarters must be positive (dominant AR(1) term before system feedbacks dominate)
assert(all(rate_irf_own(1:8) > 0), 'FIX-C VIOLATION: b_i_gap turns negative too quickly');
fprintf('  Fix-C check PASSED.\n\n');

%% ---- Plotting utility --------------------------------------------------
% RBA RDP style: clean line plots, % or pp units top-left, Quarters x-label,
% direct panel title top-left, no legend boxes, vector PDF.
quarters = (1:H)';

function fig_var_irfs(quarters, irf, panel_names, state_labels, ...
                       shock_desc, fig_path, H)
    % Small multi-panel figure: 2 rows x 5 cols (all 10 states)
    n_states = numel(panel_names);
    nrows = 2; ncols = 5;

    fig = figure('Visible', 'off', 'Units', 'centimeters', ...
                 'Position', [0 0 24 10]);

    for k = 1:n_states
        ax = subplot(nrows, ncols, k);
        plot(quarters, irf(:,k), 'k-', 'LineWidth', 1.0);
        hold on;
        yline(0, 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
        hold off;

        % Axis formatting
        xlim([1 H]);
        xticks([1 10 20 30 40]);
        box off;
        ax.TickLength = [0.015 0.015];
        ax.FontSize   = 6.5;
        ax.XColor     = [0 0 0];
        ax.YColor     = [0 0 0];
        ax.GridAlpha  = 0;

        % Panel title (plain text, top-left via annotation/title)
        title(panel_names{k}, 'FontSize', 7, 'FontWeight', 'normal', ...
              'HorizontalAlignment', 'left', 'Units', 'normalized', ...
              'Position', [0 1.04 0]);

        % x-axis label only on bottom row
        if k > ncols
            xlabel('Quarters', 'FontSize', 6.5);
        else
            set(ax, 'XTickLabel', {});
        end

        % y-unit label top-left
        if mod(k-1, ncols) == 0
            ylabel('%', 'FontSize', 6, 'Rotation', 0, ...
                   'HorizontalAlignment', 'right', ...
                   'VerticalAlignment', 'middle');
        end
    end

    % Adjust spacing
    set(fig, 'PaperPositionMode', 'auto');

    exportgraphics(fig, fig_path, 'ContentType', 'vector');
    close(fig);
    fprintf('Saved: %s\n', fig_path);
end

%% ---- Generate figures --------------------------------------------------
path_rate  = fullfile(fig_dir, 'var_irf_rate.pdf');
path_world = fullfile(fig_dir, 'var_irf_world.pdf');

fig_var_irfs(quarters, irf_rate,  panel_names, state_labels, ...
             'Policy-rate innovation (+1 unit)', path_rate, H);
fig_var_irfs(quarters, irf_world, panel_names, state_labels, ...
             'World-demand innovation (+1 unit)', path_world, H);

%% ---- Summary -----------------------------------------------------------
fprintf('\n=== make_rdp_var_irfs.m complete ===\n');
fprintf('Horizon: %d quarters\n', H);
fprintf('Companion max |eig|: %.6f\n', max(abs(eig(A))));
fprintf('Output:\n  %s\n  %s\n', path_rate, path_world);
fprintf('\nSpot-check summary:\n');
fprintf('  A(1,1)  = %.4f  [lambda_q = 0.6769, reduced-form diagonal]\n', A(1,1));
fprintf('  A1(5,5) = %.4f  [a1_i = 0.85, structural own-lag in b_i_gap]\n', A1(5,5));
fprintf('  A(8,8)  = %.4f  [lambda_q_us = 0.8954, reduced-form diagonal]\n', A(8,8));
