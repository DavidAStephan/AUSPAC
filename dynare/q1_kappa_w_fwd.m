% q1_kappa_w_fwd.m -- SCRATCH / UNTRACKED (Stage-1 kappa_w quantifier, 2026-07-25).
% Forward-regime (REGIME=2 HYBRID, REGIME=1 full-MCE) counterfactual for a kappa_w repin.
% The analytic backward T-matrix used in q1_kappa_w_repin.m is REGIME=0-only; here the
% decision rule must be re-solved, so: compile once, override M_.params(kappa_w), call resol().
%
% Run:  DYN_FLAGS="-DREGIME=2" matlab -sd dynare -batch "q1_kappa_w_fwd"
%       DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "q1_kappa_w_fwd"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=2'; end
diary(['q1_kappa_w_fwd_log' regexprep(flags,'[^0-9]','') '.txt']); diary on;
clear oo_ M_ options_;
eval(['dynare au_pac.mod ' flags ' nograph nolog']);

n = M_.endo_nbr; ne = M_.exo_nbr;
ikw  = find(strcmp(M_.param_names,'kappa_w'),1);
KW0  = M_.params(ikw);
ys   = oo_.dr.ys;
xss  = oo_.exo_steady_state; xdss = oo_.exo_det_steady_state;
dr0  = oo_.dr;

S = M_.Sigma_e;
assert(norm(S-diag(diag(S)),'fro')==0,'Sigma_e not diagonal');
MATCH6 = {'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
en = M_.endo_names; if ~iscell(en), en = cellstr(en); end
exn= M_.exo_names;  if ~iscell(exn), exn= cellstr(exn); end
rowf=@(v) find(strcmp(en,v),1); colf=@(s) find(strcmp(exn,s),1);
ipv=rowf('pv_u_gap'); iu=rowf('u_gap');
HL = 800; HP = 200;

% candidate kappa_w values: baseline, REGIME=0 fixed-point repin, naive repin
KWS = [KW0, 315.771717, 321.899038];
TAG = {'BASELINE 351.7','REPIN(R0 fixed point) 315.771717','NAIVE 321.899038'};

fprintf('\n######## %s : endo=%d exo=%d nsfwrd=%d ########\n', flags, n, ne, M_.nsfwrd);

for k = 1:numel(KWS)
    M_.params(ikw) = KWS(k);
    res = max(abs(au_pac.static_resid(ys, zeros(ne,1), M_.params)));
    [dr, info] = resol(0, M_, options_, dr0, ys, xss, xdss);
    ev = dr.eigval; ev = ev(isfinite(ev));
    n_exp  = sum(abs(ev) > 1 + 1e-6);
    maxeig = max(abs(ev));
    fprintf('\n--- %s (kappa_w=%.6f) ---\n', TAG{k}, KWS(k));
    fprintf('  resol info(1)=%d | max|static resid|=%.3e | max|eig|=%.8f | n_explosive=%d | nsfwrd=%d\n', ...
            info(1), res, maxeig, n_exp, M_.nsfwrd);
    if info(1) ~= 0, fprintf('  *** RESOL FAILED -- skipping IRFs ***\n'); continue; end

    % lambda_model (MATCH6, exact MA covariance, H=HL)
    C=0; V=0;
    for m=1:numel(MATCH6)
        cj = colf(MATCH6{m}); sj = sqrt(S(cj,cj));
        e1 = zeros(ne,1); e1(cj) = sj;
        y  = irf(M_, options_, dr, e1, HL, 0, 1, 1);
        C = C + y(ipv,:)*y(iu,:)'; V = V + y(iu,:)*y(iu,:)';
    end
    lam = C/V;
    fprintf('  lambda_model(MATCH6,H=800)=%.6f  kappa_w*lambda=%.4f  (target 34.32)\n', lam, KWS(k)*lam);

    % 100bp eps_i pins
    ci = colf('eps_i'); sci = sqrt(S(ci,ci));
    e1 = zeros(ne,1); e1(ci) = sci;
    Y  = irf(M_, options_, dr, e1, HP, 0, 1, 1) * (0.25/sci);
    PV = {'ln_Q','yhat_au','u_gap','s_gap','pi_w','pi_au','u_meas_rep'};
    X1 = [1 1 1 1 0 0 0];
    for i=1:numel(PV)
        rv = rowf(PV{i}); if isempty(rv), continue; end
        v = Y(rv,:)'; if X1(i), v = 100*v; end
        [~,q] = max(abs(v));
        fprintf('   100bp eps_i: %-11s %+9.4f @Q%d\n', PV{i}, v(q), q);
    end
end

M_.params(ikw) = KW0;
fprintf('\n### DONE %s. kappa_w restored in-memory to %.6f. au_pac.mod NOT modified.\n', flags, M_.params(ikw));
diary off;
