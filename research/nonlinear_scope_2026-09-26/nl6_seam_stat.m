function [S, FC, M, d, E, info] = nl6_seam_stat(dlogYEN_pct, n_path)
% nl6_seam_stat -- SPEC_NL6-C.md Amendment 2 sec A2.1 (R111): the SINGLE SOURCE for the seam
% statistic Shat, its validity control FC, the momentum path M(t) and the cumulative excess
% E(t). Called by BOTH nl6_t0.m (Tier 0, pre-build) and nl6_c1c_controls.m (post-build), so the
% two can never silently diverge on the arithmetic (the same discipline as h_pac_*/pv_* single
% sources elsewhere in this repo). NO I/O -- pure function, no script-variable closures.
%
% dlogYEN_pct : a length-10 OR length-11 row/column vector, 100*Dlog(YEN) on the R0 no-shock (or
%               shocked) path, RAW (not yet minus the trend). If length 11, entry 1 is t=0 (the
%               launch/history growth quarter, REPORTED ONLY -- never used in Shat/FC/M/E, which
%               are forward-side-only by A2.1's own reason 1); entries 2..11 are t=1..10. If
%               length 10, all ten entries are t=1..10 and info.d0 is NaN (t=0 not supplied).
% n_path      : the matching trend rate(s) (g_y+pi_ss+PITAR_DEV), a scalar (broadcast) or a
%               vector the same length as dlogYEN_pct.
%
% d_t = dlogYEN_t - n_t, t = 1..10 (the forward side; t=0 if supplied is d(1) of the RAW input
%   but is NOT part of the d/E/M/S calc below -- it is returned only in info.d0).
% P(t) = a + b*t + c*t^2, OLS on t = 2..8 (d_2..d_8).
% M(t) = cumsum(P(1..t)), t = 1..10.
% E(t) = cumsum(d(1..t)), t = 1..10.
% Shat = E(8) - M(8), asserted == d(1) - P(1) to 1e-12 (OLS-with-intercept residuals over 2..8
%   sum to zero, so the two are algebraically identical -- an arithmetic self-check, not a
%   second measurement).
% FC(t0) at t0 = 2, 3: fit P on t0+1..t0+7 (excluding t0 itself), Shat(t0) = d(t0) - P_fit(t0).
%   VALID iff max(|FC(2)|, |FC(3)|) <= b/2 = 0.25.
% STOP iff |Shat| > b = 0.5 (SPEC_NL6-C.md:139/252, the spec's own pre-committed jump size).

info = struct();
dlogYEN_pct = dlogYEN_pct(:)';
n = numel(dlogYEN_pct);
assert(n == 10 || n == 11, 'nl6_seam_stat: dlogYEN_pct must have 10 (t=1..10) or 11 (t=0..10) entries, got %d', n);
if isscalar(n_path), n_path = repmat(n_path, 1, n); end
n_path = n_path(:)';
assert(numel(n_path) == n, 'nl6_seam_stat: n_path must be scalar or match dlogYEN_pct''s length (%d)', n);

dall = dlogYEN_pct - n_path;
if n == 11
    info.d0 = dall(1);
    d = dall(2:11);
else
    info.d0 = NaN;
    d = dall;
end
d = d(:)';   % d(1)..d(10), t=1..10

t_all = (1:10)';
E = cumsum(d(:));   % E(t), t=1..10

mask28 = (t_all >= 2) & (t_all <= 8);
X28 = [ones(sum(mask28), 1), t_all(mask28), t_all(mask28).^2];
coef = X28 \ d(mask28)';
a = coef(1); b1 = coef(2); c1 = coef(3);
Pfun = @(t) a + b1.*t + c1.*t.^2;

M = cumsum(Pfun(t_all));   % M(t), t=1..10
S = E(8) - M(8);

agree = abs(S - (d(1) - Pfun(1)));
assert(agree < 1e-12, ...
    'nl6_seam_stat: Shat (E(8)-M(8)) != d_1-P(1) to 1e-12 (arithmetic self-check failed, diff %.3e)', agree);
info.agree_diff = agree;
info.ols_coef = [a, b1, c1];

% ---- FC, the validity control: seam-free anchors t0 = 2, 3, fit on t0+1..t0+7, extrapolate to t0.
FC = nan(1, 2);   % FC(1) <-> t0=2, FC(2) <-> t0=3 (returned compactly; info.FC_t0 names the mapping)
t0list = [2 3];
for k = 1:2
    t0 = t0list(k);
    tt = (t0+1):(t0+7);
    tt = tt(tt >= 1 & tt <= 10);
    Xt0 = [ones(numel(tt), 1), tt(:), tt(:).^2];
    coef0 = Xt0 \ d(tt)';
    Pt0 = coef0(1) + coef0(2)*t0 + coef0(3)*t0^2;
    FC(k) = d(t0) - Pt0;
end
info.FC_t0 = t0list;
info.FC2 = FC(1);
info.FC3 = FC(2);

info.b = 0.5;                      % the bar, SPEC_NL6-C.md:139/252
info.stop = abs(S) > info.b;       % STOP iff |Shat| > b
info.valid = max(abs(FC)) <= info.b/2;   % VALID iff max|Shat(t0)| <= b/2
end
