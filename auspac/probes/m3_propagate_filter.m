function y = m3_propagate_filter(f, b0, b1, denom)
% m3_propagate_filter -- ONE exogenous SOURCE forcing f fed ALONE through the equation's own
% closed-loop filter, zero initial conditions (M3 FIX 1, V2 STOP): this is the ONLY way VIEW
% (B) is built in m3_exports_decomp_probe.m (production) and m3_exports_decomp_probe_b.m
% (AUSPAC). d_t = (-b0*y_{t-1} + b1*d_{t-1} + f_t)/denom, y_t = y_{t-1} + d_t. The own-dln_x
% loading (k_own) is NOT a column -- it is folded into `denom` (=1-k_own) and applies to every
% source alike, exactly as the b0 pull-back and b1 momentum are homogeneous, not sources.
% Summing this function's output over every source in the model's own equation reproduces the
% actual level path EXACTLY (linear superposition of a linear/differenced-linear recursion) --
% C1/C4 assert that sum against the real level.
%
% A FUNCTION FILE, not a local function: PART (a) (production) and PART (b) (AUSPAC) now run in
% TWO SEPARATE MATLAB SESSIONS (m3_exports_decomp_probe.m's own header explains why), so a
% local function defined at the end of one script is not visible to the other -- this file is
% the single shared copy, on the path via each runner's addpath(fullfile(root,'probes')).
H = numel(f);
d = zeros(H, 1); y = zeros(H, 1);
for t = 1:H
    ylag = 0; if t > 1, ylag = y(t-1); end
    dlag = 0; if t > 1, dlag = d(t-1); end
    d(t) = (-b0*ylag + b1*dlag + f(t)) / denom;
    y(t) = ylag + d(t);
end
end
