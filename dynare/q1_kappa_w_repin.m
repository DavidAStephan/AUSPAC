% q1_kappa_w_repin.m -- SCRATCH / UNTRACKED (Stage-1 kappa_w quantifier, 2026-07-25).
% Reproduces the REGIME=0 realised effective wage-Phillips slope (kappa_w * lambda_model),
% then solves the FIXED POINT kw = 34.32 / lambda_model(kw) and reports IRF pin deltas.
%
% Method: REGIME=0 is purely backward, so the decision rule is the analytic Jacobian
% T = -(J0\Jm1), R = -(J0\Jexo) built off au_pac.dynamic_g1 at oo_.dr.ys -- the SAME
% construction repin_irf.m L44-48 uses for the production pins, and the "direct Jacobian
% T-matrix approach" of the d25_v3 pattern (D25 design 2.3). One compile, N parameter
% overrides, no re-solve needed and no rng anywhere.
%
% lambda_model estimator is byte-equivalent to dynare/aux/diag_pv_u_scale_regime.m:
% exact MA covariance over MATCH6 = {eps_q,eps_q_m,eps_q_dw,eps_q_us,eps_i,eps_pi}, H=800,
% at 1-sd shock scale.
%
% Run: matlab -sd dynare -batch "q1_kappa_w_repin"
% Writes dynare/q1_kappa_w_repin_log.txt (untracked, *.txt-ignored).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
diary('q1_kappa_w_repin_log.txt'); diary on;
clear oo_ M_ options_;
dynare au_pac.mod -DREGIME=0 nograph nolog

n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
ikw = find(strcmp(M_.param_names,'kappa_w'), 1);
assert(~isempty(ikw), 'kappa_w not in M_.params');
KW0 = M_.params(ikw);
fprintf('\n### compiled REGIME=0: endo=%d exo=%d  kappa_w(literal)=%.6f\n', n, ne, KW0);

S = M_.Sigma_e;
assert(norm(S - diag(diag(S)),'fro') == 0, 'Sigma_e not diagonal');
MATCH6 = {'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
HL   = 800;   % lambda horizon
HP   = 200;   % pin horizon (repin_irf convention)
TGT  = 34.32;

rowf = @(v) find(strcmp(M_.endo_names,v),1);
colf = @(s) find(strcmp(M_.exo_names,s),1);
ipv = rowf('pv_u_gap'); iu = rowf('u_gap');
assert(~isempty(ipv) && ~isempty(iu));

PINVARS = {'yhat_au','ln_Q','s_gap','pi_au','pi_w','u_gap','piQ','pi_c','i_10y','d2y_gap','u_meas_rep'};
PINX100 = [1 1 1 0 0 1 0 0 0 1 0];   % 1 = fraction class -> x100

% ---------- baseline ----------
[b.lam, b.T, b.R, b.maxeig, b.res, b.pins, b.q] = kw_eval(M_, ss, n, ne, ikw, KW0, ...
    S, MATCH6, HL, HP, ipv, iu, rowf, colf, PINVARS, PINX100);
fprintf('\n===== BASELINE kappa_w = %.6f =====\n', KW0);
fprintf('max|static resid @ ys| = %.3e\n', b.res);
fprintf('max|eig(T)|            = %.8f\n', b.maxeig);
fprintf('lambda_model (MATCH6, H=800) = %.6f\n', b.lam);
fprintf('kappa_w*lambda_model         = %.4f   (target %.2f, ratio %.4f)\n', KW0*b.lam, TGT, KW0*b.lam/TGT);
print_pins('BASELINE', PINVARS, b.pins, b.q);

% ---------- naive repin ----------
kw_naive = KW0 * TGT / (KW0*b.lam);
fprintf('\nNAIVE repin (lambda held fixed): kappa_w = %.6f * %.2f / %.4f = %.4f\n', ...
        KW0, TGT, KW0*b.lam, kw_naive);

% ---------- fixed point kw = TGT / lambda_model(kw) ----------
fprintf('\n===== FIXED-POINT ITERATION  kw <- 34.32 / lambda_model(kw) =====\n');
kw = KW0; hist = [];
for it = 1:12
    [lam_it, ~, ~, me_it] = kw_eval(M_, ss, n, ne, ikw, kw, ...
        S, MATCH6, HL, HP, ipv, iu, rowf, colf, PINVARS, PINX100);
    kw_next = TGT / lam_it;
    fprintf('  it %2d: kw=%12.6f  lambda=%.8f  kw*lambda=%9.4f  maxeig=%.8f  -> kw_next=%12.6f\n', ...
            it, kw, lam_it, kw*lam_it, me_it, kw_next);
    hist(end+1,:) = [kw lam_it kw*lam_it kw_next]; %#ok<SAGROW>
    if abs(kw_next - kw) < 1e-8*max(1,abs(kw)), kw = kw_next; break; end
    kw = kw_next;
end
KW_STAR = kw;
fprintf('FIXED POINT kappa_w* = %.6f\n', KW_STAR);

[r.lam, r.T, r.R, r.maxeig, r.res, r.pins, r.q] = kw_eval(M_, ss, n, ne, ikw, KW_STAR, ...
    S, MATCH6, HL, HP, ipv, iu, rowf, colf, PINVARS, PINX100);
fprintf('\n===== REPIN kappa_w* = %.6f =====\n', KW_STAR);
fprintf('max|static resid @ ys| = %.3e   (baseline %.3e)\n', r.res, b.res);
fprintf('max|eig(T)|            = %.8f  (baseline %.8f)\n', r.maxeig, b.maxeig);
fprintf('lambda_model           = %.6f  (baseline %.6f)\n', r.lam, b.lam);
fprintf('kappa_w*lambda_model   = %.6f  (target %.2f)\n', KW_STAR*r.lam, TGT);
print_pins('REPIN', PINVARS, r.pins, r.q);

fprintf('\n===== PIN DELTAS (repin - baseline) =====\n');
for i = 1:numel(PINVARS)
    fprintf('  %-12s  base %+9.4f @Q%-3d   repin %+9.4f @Q%-3d   delta %+8.4f  (%+7.2f%%)\n', ...
        PINVARS{i}, b.pins(i), b.q(i), r.pins(i), r.q(i), r.pins(i)-b.pins(i), ...
        100*(r.pins(i)-b.pins(i))/abs(b.pins(i)));
end

% ---------- local sensitivity: pin elasticity wrt kappa_w (for banding) ----------
fprintf('\n===== SENSITIVITY SWEEP (pins vs kappa_w) =====\n');
sweep = [KW0*0.85 KW0*0.90 KW_STAR KW0 KW0*1.05];
fprintf('%-12s', 'kappa_w'); fprintf('%12s', PINVARS{:}); fprintf('%14s%14s\n','lambda','kw*lambda');
for kws = sweep
    [ls, ~, ~, ~, ~, ps] = kw_eval(M_, ss, n, ne, ikw, kws, ...
        S, MATCH6, HL, HP, ipv, iu, rowf, colf, PINVARS, PINX100);
    fprintf('%-12.4f', kws); fprintf('%12.4f', ps); fprintf('%14.6f%14.4f\n', ls, kws*ls);
end

M_.params(ikw) = KW0;   % restore in-memory (file never touched)
fprintf('\n### DONE. kappa_w restored in-memory to %.6f. au_pac.mod NOT modified.\n', M_.params(ikw));
diary off;

% ================= local functions =================
function [lam, T, R, maxeig, res, pins, qpk] = kw_eval(M_, ss, n, ne, ikw, kw, ...
        S, MATCH6, HL, HP, ipv, iu, rowf, colf, PINVARS, PINX100)
    M_.params(ikw) = kw;
    res = max(abs(au_pac.static_resid(ss, zeros(ne,1), M_.params)));
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
              M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
    maxeig = max(abs(eig(T)));

    % --- lambda_model: exact MA covariance, MATCH6, 1-sd shocks, H=HL ---
    C = 0; V = 0;
    for m = 1:numel(MATCH6)
        cj = colf(MATCH6{m});
        sj = sqrt(S(cj,cj));
        x = R(:,cj)*sj; pu = zeros(HL,1); uu = zeros(HL,1);
        pu(1) = x(ipv); uu(1) = x(iu);
        for h = 2:HL, x = T*x; pu(h) = x(ipv); uu(h) = x(iu); end
        C = C + pu'*uu; V = V + uu'*uu;
    end
    lam = C/V;

    % --- pins: 100bp eps_i (scale 0.25 on a unit shock), H=HP ---
    ci = colf('eps_i');
    pins = nan(1,numel(PINVARS)); qpk = nan(1,numel(PINVARS));
    Y = zeros(n,HP); x = R(:,ci)*0.25; Y(:,1) = x;
    for h = 2:HP, x = T*x; Y(:,h) = x; end
    for i = 1:numel(PINVARS)
        rv = rowf(PINVARS{i});
        if isempty(rv), continue; end
        v = Y(rv,:)'; if PINX100(i), v = 100*v; end
        [~,q] = max(abs(v)); pins(i) = v(q); qpk(i) = q;
    end
end

function print_pins(tag, PINVARS, pins, qpk)
    fprintf('-- %s 100bp eps_i pins (H=200) --\n', tag);
    for i = 1:numel(PINVARS)
        fprintf('   %-12s %+9.4f @Q%d\n', PINVARS{i}, pins(i), qpk(i));
    end
end
