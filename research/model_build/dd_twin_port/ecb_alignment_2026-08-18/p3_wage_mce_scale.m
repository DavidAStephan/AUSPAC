% p3_wage_mce_scale.m -- P3 of research/comparators/ecb_shock_comparison_2026-08-18: the full-MCE wage
% response was 2.0x the VAR regime (pi_w trough -0.822 vs -0.404 ann) where ECB-(RE)BASE /
% FRB-US MCE deliver a LOWER nominal response than backward.
%
% Hypothesis (register 1.-48 measured its premium-leg auspac): kappa_w's calibration target is an
% EFFECTIVE contemporANEOUS slack slope of 34.32 (guarded invariant kappa_w * lambda = 34.32,
% Tier-3 Leg D) in BELIEF-object space -- but under REGIME=1 the wage curve reads pv_u_gap_mce,
% a larger object, so the effective slope runs at 34.32 * (lambda_mce / lambda_belief).
%
% This probe measures, under the CURRENT (post a1_i=0.93) REGIME=1 solution:
%   lambda_mce    = cov(pv_u_gap_mce, u_gap) / var(u_gap)   (theoretical, Lyapunov)
%   lambda_belief = cov(pv_u_gap,     u_gap) / var(u_gap)   (belief block compiled in R1 too)
% plus the eps_i IRF paths of both objects and pi_w, and prints the transport candidate
%   kappa_w_mce = 34.32 / lambda_mce.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_alignment_2026-08-18';
fid = fopen(fullfile(outdir,'p3_wage_mce_scale.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

dynare au_pac.mod -DREGIME=1 nograph nolog noclearall fast
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'p3_wage_mce(R1)');

% ---- theoretical second moments from the order-1 solution ----
dr = oo_.dr; n = M_.endo_nbr;
ns = M_.nspred;                        % predetermined states
A = dr.ghx(M_.nstatic+1:M_.nstatic+ns, :);   % state transition (DR-ordered state rows)
B = dr.ghu(M_.nstatic+1:M_.nstatic+ns, :);
Q = B * M_.Sigma_e * B';
Sx = zeros(ns); for it=1:5000, Sn = A*Sx*A' + Q; if max(abs(Sn(:)-Sx(:))) < 1e-14, Sx=Sn; break; end, Sx=Sn; end
covy = @(i_dr,j_dr) dr.ghx(i_dr,:)*Sx*dr.ghx(j_dr,:)' + dr.ghu(i_dr,:)*M_.Sigma_e*dr.ghu(j_dr,:)';
drrow = @(v) find(dr.order_var == find(strcmp(M_.endo_names, v),1), 1);

iu = drrow('u_gap'); im = drrow('pv_u_gap_mce'); ib = drrow('pv_u_gap');
vu = covy(iu,iu);
lam_mce = covy(im,iu)/vu; lam_bel = covy(ib,iu)/vu;
pp('P3 wage-object scale, REGIME=1, post a1_i=0.93 vintage.');
pp('lambda_mce    = slope(pv_u_gap_mce on u_gap) = %.8f', lam_mce);
pp('lambda_belief = slope(pv_u_gap     on u_gap) = %.8f   (companion cache 0.12246936)', lam_bel);
pp('ratio mce/belief = %.4f', lam_mce/lam_bel);
kw = M_.params(strcmp(M_.param_names,'kappa_w'));
pp('kappa_w = %.4f -> effective slope in R1 = kappa_w*lambda_mce = %.4f  (target 34.32)', kw, kw*lam_mce);
pp('transport candidate: kappa_w_mce = 34.32/lambda_mce = %.4f', 34.32/lam_mce);

% ---- eps_i IRF comparison ----
s = 0.25/sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
pth = @(v) s*oo_.irfs.([v '_eps_i'])(:);
have = @(v) isfield(oo_.irfs, [v '_eps_i']);
pp('');
pp('100bp eps_i (REGIME=1):');
if have('pv_u_gap_mce') && have('pv_u_gap')
    ym = pth('pv_u_gap_mce'); yb = pth('pv_u_gap');
    [pm,qm]=max(abs(ym)); [pb,qb]=max(abs(yb));
    pp('  pv_u_gap_mce peak %+.6e @Q%d ; belief pv_u_gap peak %+.6e @Q%d ; ratio %.3f', ym(qm),qm, yb(qb),qb, pm/pb);
end
if have('pi_w')
    yw = 4*pth('pi_w'); [pw,qw]=max(abs(yw));
    pp('  pi_w (ann) peak %+.4f @Q%d ; Q4 %+.4f ; Q8 %+.4f', yw(qw),qw, yw(4), yw(8));
end
if have('u_gap')
    yu = 100*pth('u_gap'); [pu,qu]=max(abs(yu));
    pp('  u_gap peak %+.4f pp @Q%d', yu(qu),qu);
end
fclose(fid);
fprintf('\nwrote p3_wage_mce_scale.txt\n');
