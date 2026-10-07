function [pic_j, pcl_j] = m5_two_state_pc_filter(f, gsrc, rho, bECM)
% m5_two_state_pc_filter -- ONE exogenous SOURCE forcing (f, gsrc) fed ALONE through the CPI
% block's own two-state closed-loop operator, zero initial conditions -- the two-state
% generalisation of m3_propagate_filter.m's single-state trick (STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md
% Sec1 PART (a), VIEW B): "the two-state operator (pi_c, p_C_level) with
% pi_c = rho_pc*pi_c(-1) - b_ECM_pc*p_C_level(-1) + f, p_C_level = p_C_level(-1) + pi_c - pibar_au".
%
%   pic_j(t) = rho*pic_j(t-1) - bECM*pcl_j(t-1) + f(t)
%   pcl_j(t) = pcl_j(t-1) + pic_j(t) + gsrc(t)
%
% f carries every source that enters pi_c's own forcing (VA, pi_g, pi_m_ne, GST, the
% b_ECM_pc*p_C_star_level(-1) piece of the ECM, eps_pc); gsrc carries the ONE source
% (-pibar_au) that enters ONLY the p_C_level state equation and never pi_c's forcing directly.
% Every other source's gsrc is the zero vector. Because the two-equation system is LINEAR and
% time-invariant, summing this function's pic_j output over every source in the model's own
% pi_c/p_C_level pair reproduces the actual (pi_c, p_C_level) deviation paths EXACTLY --
% C-M3/superposition asserts that sum against the real path, to the derived floor.
%
% Used by m5_prod_cpi_perm_probe.m (PART a, production's own pi_c/p_C_level, always active
% since b_ECM_pc = 0.03 is never zero in production) and by m5_auspac_cpi_perm_probe.m ARM CF1
% ONLY (the ARM CF1 leg is au_pc_ecm = pprod('b_ECM_pc'); ARMs S/L carry no CPI-level ECM, so
% their LEVEL 1 uses m3_propagate_filter's plain single-state form, per the spec's own T-table).
%
% SELF-TEST (embedded, run once by each caller at startup): with bECM = 0, this collapses to
% pic_j(t) = rho*pic_j(t-1) + f(t), i.e. m3_propagate_filter(f, 1-rho, 0, 1)'s own algebra
% (y_t = rho*y_{t-1} + f_t) -- see m5_two_state_pc_filter_selftest.m.

H = numel(f);
if nargin < 2 || isempty(gsrc), gsrc = zeros(H, 1); end
pic_j = zeros(H, 1); pcl_j = zeros(H, 1);
for t = 1:H
    piclag = 0; pcllag = 0;
    if t > 1, piclag = pic_j(t-1); pcllag = pcl_j(t-1); end
    pic_j(t) = rho*piclag - bECM*pcllag + f(t);
    pcl_j(t) = pcllag + pic_j(t) + gsrc(t);
end
end
