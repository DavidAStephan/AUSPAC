function [Phi_star, ZL_full_star] = boot_resample_var(Phi_hat, state_data, scheme, block_len)
%BOOT_RESAMPLE_VAR One bootstrap redraw of a first-stage block VAR(1).
%
% Audit C3 (2026-07-11): AUDIT_FINDINGS.md finding 3 -- "uncorrected
% generated-regressor bias in all headline t-stats" (PV terms from the
% first-stage block VAR treated as data by the second-stage PAC OLS). Used
% by report_bootstrap_ses.m together with pac_boot_iterate_consumption.m /
% pac_boot_iterate_employment.m to propagate FIRST-STAGE parameter
% uncertainty into the second-stage b0_c / b0_n standard errors.
%
% Given the ALREADY-FITTED VAR(1) Phi_hat (exactly build_block_var.m's
% output) and the RAW state_data it was estimated on, this performs ONE
% draw of a residual-based RECURSIVE bootstrap of the VAR (Freedman 1984
% fixed-design / "residual bootstrap"; the block variant follows Kunsch
% 1989):
%   1. Recompute the fitted VAR residuals e_t = z_t - Phi_hat*z_{t-1} on the
%      same "valid" (non-NaN) subsample build_block_var.m used -- NOTE:
%      build_block_var.m treats that subsample as though it were
%      time-contiguous even if the underlying NaN pattern has gaps (true in
%      this repo's blocks only at the sample edges, i.e. effectively
%      contiguous); this function inherits that existing simplification
%      unchanged rather than fixing it (out of scope for C3).
%   2. Resample the residuals -- IID with replacement, or a non-circular
%      Kunsch moving-block bootstrap of length block_len -- to get e*_t of
%      the same length.
%   3. Regenerate a bootstrap state path RECURSIVELY from the SAME observed
%      initial condition z*_1 = z_1 (only the innovations are redrawn, not
%      the starting point) using the FITTED Phi_hat: z*_t = Phi_hat*z*_{t-1}
%      + e*_t.
%   4. Re-estimate Phi* by OLS on the bootstrap path (z*_lag, z*_t) -- the
%      identical OLS formula build_block_var.m uses.
%   5. Rebuild ZL_full* with build_block_var.m's exact alignment (NaN
%      outside the valid run; z*_{t-1} at each valid row), so it drops
%      straight into compute_pv_term.m in place of the production ZL_full.
%
% This is the FIRST-STAGE-ONLY half of the C3 bootstrap: any object used
% elsewhere as an OBSERVED second-stage regressor is untouched here -- only
% the VAR-transition-matrix-generated PV objects are resampled.
%
% Inputs:
%   Phi_hat    - k x k fitted VAR(1) transition matrix (build_block_var.m output)
%   state_data - nObs x k RAW state matrix build_block_var.m fit Phi_hat on
%   scheme     - 'block' (default) or 'iid'
%   block_len  - moving-block length in quarters (default 8 = 2 years;
%                ignored for scheme='iid')
%
% Outputs:
%   Phi_star      - k x k bootstrap-redrawn VAR(1) transition matrix
%   ZL_full_star  - nObs x k bootstrap z*_{t-1}, aligned like ZL_full

if nargin < 3 || isempty(scheme), scheme = 'block'; end
if nargin < 4 || isempty(block_len), block_len = 8; end

valid = ~any(isnan(state_data), 2);
Z     = state_data(valid, :);
Z_lag = Z(1:end-1, :);
Z_t   = Z(2:end, :);
resid = Z_t - Z_lag * Phi_hat';         % (n_valid-1) x k fitted residuals
resid = resid - mean(resid, 1);         % re-center (standard residual-bootstrap practice;
                                         % Phi_hat has no intercept so mean(resid) needn't be
                                         % exactly 0 by construction)
[n_e, k] = size(resid);

switch scheme
    case 'iid'
        idx    = randi(n_e, n_e, 1);
        e_star = resid(idx, :);
    case 'block'
        assert(block_len <= n_e, 'boot_resample_var: block_len (%d) exceeds n_e (%d)', block_len, n_e);
        e_star = zeros(n_e, k);
        pos = 1;
        while pos <= n_e
            start_ix = randi(n_e - block_len + 1);
            take = min(block_len, n_e - pos + 1);
            e_star(pos:pos+take-1, :) = resid(start_ix:start_ix+take-1, :);
            pos = pos + take;
        end
    otherwise
        error('boot_resample_var: unknown scheme ''%s'' (use ''block'' or ''iid'')', scheme);
end

% Recursive regeneration from the SAME observed initial condition.
Z_star = zeros(size(Z));
Z_star(1, :) = Z(1, :);
for t = 2:size(Z, 1)
    Z_star(t, :) = (Phi_hat * Z_star(t-1, :)')' + e_star(t-1, :);
end

Z_lag_star = Z_star(1:end-1, :);
Z_t_star   = Z_star(2:end, :);
Phi_star = ((Z_lag_star' * Z_lag_star) \ (Z_lag_star' * Z_t_star))';

% Rebuild ZL_full_star with build_block_var.m's exact alignment.
nObs = size(state_data, 1);
ZL_full_star = nan(nObs, k);
v_idx = find(valid);
for ii = 2:length(v_idx)
    ZL_full_star(v_idx(ii), :) = Z_star(ii-1, :);
end
end
