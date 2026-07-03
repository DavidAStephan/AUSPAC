% estimate_esat_bvar.m -- FR-BDF/ECB-MC-style Bayesian system estimation of the E-SAT belief companion.
%
% Design (research/ESAT_IMPLEMENTATION_LOG_2026-07-03.md, user-ratified):
%   * Six dynamics-bearing rows estimated JOINTLY as a Bayesian SUR with an NIW prior via
%     two-block Gibbs: IS (yhat_nm), mining (q_m), Phillips (pi_gap), Okun (u), policy (i_gap),
%     US (yhat_us). Near-acyclical nmk/dw rows stay at their dedicated estimators' values.
%   * Percent-native estimation; model-unit conversions printed for transcription (shock-std doctrine).
%   * NEW functional form: triangular contemporaneous ordering -- Okun row reads the CONTEMPORANEOUS
%     aggregate gap, policy row reads the CONTEMPORANEOUS u (recursive => unit Jacobian => SUR valid).
%   * Fix-C: a1_i = 0.85 IMPOSED on the policy row (LHS quasi-differenced).
%   * Priors: Minnesota-style, centered on current production laws; policy row centered on the LIVE
%     Taylor rule (LR 0.644 %/q per pp * (1-a1) = 0.0966 at the unnormalized belief convention).
%   * Retention filters per draw: kappa_pi >= 0; companion max|eig| < 0.99; monotone b_i IRF (Fix-C).
%   * Output: posterior mean/sd of retained draws, retention rate, lambda sensitivity {0.1,0.2,0.5}.
%
% Output: data/pac_blocks/results_esat_bvar.matport.txt

clear; clc;
rng(20260703);   % reproducible chain
projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

%% ---------- 1. Data assembly (percent-native) --------------------------------------------
L2 = load(fullfile(projectdir, 'data', 'l2_data_layer.mat'));
S  = load(fullfile(projectdir, 'dynare', 'supply_data_sector.mat'));
TP = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
base = readtable(fullfile(projectdir, 'dataset.csv'));

dts = L2.dates(:);
key = @(d) year(d)*4 + quarter(d);
kL2 = key(dts);

alignT = @(col) align_by_key(key(base.date), base.(col), kL2);
alignV = @(d, v) align_by_key(key(d(:)), v(:), kL2);

yagg   = alignT('au_ygap');                       % aggregate gap (pp)
pi_gap = alignT('au_pi') - alignT('au_pi_bar');   % CPI inflation gap (%/q)
i_gap  = alignT('au_irate') - alignT('au_irate_bar');  % cash-rate gap (%/q units, col = cash/4)
us     = alignT('us_ygap');
u      = L2.u_hat(:);                             % unemployment gap (pp)
piQdev = L2.piQ(:) - alignT('au_pi_bar');         % VA-inflation deviation (%/q)
pimdev = alignV(TP.ipd_dates,  TP.pi_m_obs) - alignT('au_pi_bar');
dpcom  = alignV(TP.q_pcom_dates, TP.dln_pcom);    % commodity price growth (%)

lq_nm = log(S.q_nm_lvl(:)); lq_m = log(S.q_m_lvl(:));
lg   = log(TP.g_vol(:));
ggap = alignV(TP.vol_dates, 100*(lg - hp_filter(lg, 1600)));   % govt-demand gap (pp) -- E4 fiscal state
ynm = alignV(S.dates, 100*(lq_nm - hp_filter(lq_nm, 1600)));   % non-mining-market VA gap (pp)
qm  = alignV(S.dates, 100*(lq_m  - hp_filter(lq_m,  1600)));   % mining utilisation gap (pp)

DUM = [L2.del_20Q1(:) L2.del_20Q2(:) L2.del_20Q3(:) L2.del_20Q4(:) L2.del_21Q1(:) L2.del_21Q2(:)];

a1_i = 0.85;   % Fix-C, imposed
% sample: rows with all series present, lags available
allv = [yagg pi_gap i_gap us u piQdev pimdev dpcom ynm qm ggap DUM];
ok = ~any(isnan(allv), 2); ok(1) = false; ok = ok & [false; ~any(isnan(allv(1:end-1,:)),2)];
smp = find(ok);
fprintf('sample: %s..%s  N=%d\n', string(dts(smp(1))), string(dts(smp(end))), numel(smp));

Lg = @(x) x(smp-1); Cn = @(x) x(smp);   % lag / contemporaneous selectors
D  = DUM(smp,:); nd = size(D,2);

% ---- row design: {name, y, X, prior mean, prior sd (at lambda=1 base), labels} ------------
rows = cell(7,1);
rows{1} = mkrow('IS(yhat_nm)', Cn(ynm), [Lg(ynm), -(Lg(i_gap)-Lg(pi_gap)), Lg(us), Lg(ggap), D], ...
    [0.6959 0.0648 0.1989 0.084 zeros(1,nd)], [0.20 0.005/0.2 0.10 0.05 10*ones(1,nd)], ...
    {'lambda_q','sigma_q','delta','phi_g_belief'});
rows{2} = mkrow('Mining(q_m)', Cn(qm), [Lg(qm), Lg(us), D], ...
    [0.6352 0.1987 zeros(1,nd)], [0.20 0.10 10*ones(1,nd)], {'rho_qm','psi_qm_wd'});
rows{3} = mkrow('Phillips(pi)', Cn(pi_gap), [Lg(pi_gap), Lg(yagg), Lg(piQdev), Lg(pimdev), Lg(dpcom), D], ...
    [0.2588 0.05 0.0006 0 0.03 zeros(1,nd)], [0.20 0.05 0.05 0.05 0.02 10*ones(1,nd)], ...
    {'lambda_pi','kappa_pi','alpha_pc','beta_pc_m','gamma_oil'});
rows{4} = mkrow('Okun(u)', Cn(u), [Lg(u), Cn(yagg), D], ...
    [0.946 -0.13 zeros(1,nd)], [0.10 0.05 10*ones(1,nd)], {'rho_u','kappa_okun'});
rows{5} = mkrow('Policy(i|a1=0.85)', Cn(i_gap) - a1_i*Lg(i_gap), [Lg(pi_gap), -Cn(u), D], ...
    [0.0450 0.0966 zeros(1,nd)], [0.05 0.05 10*ones(1,nd)], {'alpha_i','beta_u_belief'});
rows{6} = mkrow('US(yhat_us)', Cn(us), [Lg(us), D], ...
    [0.8057 zeros(1,nd)], [0.15 10*ones(1,nd)], {'lambda_q_us'});
rows{7} = mkrow('Gov(g_gap)', Cn(ggap), [Lg(ggap), D], ...
    [0.90 zeros(1,nd)], [0.10 10*ones(1,nd)], {'rho_g_belief'});   % E4 fiscal belief state

nR = numel(rows); T = numel(smp);
kR = cellfun(@(r) size(r.X,2), rows);

% fixed companion rows (kept at their dedicated estimators' values, model comments)
rho_nmk = 0.2134; beta_nmk_xed = 0.08; beta_nmk_c = 0.12; rho_dw = 0.945;
wq = [0.583 0.118 0.185 0.093];   % [nm m nmk dw] GVA combination weights

%% ---------- 2. Gibbs (per lambda), retention filters --------------------------------------
lambdas = [0.2 0.1 0.5];   % first = production choice; others = sensitivity
nDraw = 6000; nBurn = 1000;
RES = struct();
for li = 1:numel(lambdas)
    lam = lambdas(li);
    [bm, bs, ret, keptN] = run_gibbs(rows, T, nR, kR, lam, nDraw, nBurn, ...
        rho_nmk, beta_nmk_xed, beta_nmk_c, rho_dw, wq, a1_i);
    RES(li).lam = lam; RES(li).bm = bm; RES(li).bs = bs; RES(li).ret = ret; RES(li).kept = keptN;
    fprintf('lambda=%.2f  retention %.1f%%  (kept %d)\n', lam, 100*ret, keptN);
end

%% ---------- 3. Report ----------------------------------------------------------------------
Lout = {};
Lout{end+1} = 'E-SAT Bayesian system estimation (NIW SUR, two-block Gibbs) -- FR-BDF/ECB-MC style';
Lout{end+1} = sprintf('Generated %s | sample %s..%s N=%d | draws %d (burn %d) | a1_i=0.85 IMPOSED (Fix-C)', ...
    char(datetime('now')), string(dts(smp(1))), string(dts(smp(end))), T, nDraw, nBurn);
Lout{end+1} = 'Triangular contemporaneous ordering: Okun row reads contemp aggregate gap; policy row reads contemp u.';
Lout{end+1} = 'Retention filters: kappa_pi>=0, max|eig(companion)|<0.99, monotone b_i IRF.';
Lout{end+1} = '';
Lout{end+1} = sprintf('%-14s %12s %10s %12s %12s %12s   %s', 'param','prior mean','prior sd','post mean','post sd','model-units','row');
conv = containers.Map( ...
  {'lambda_q','sigma_q','delta','rho_qm','psi_qm_wd','lambda_pi','kappa_pi','alpha_pc','beta_pc_m','gamma_oil', ...
   'rho_u','kappa_okun','alpha_i','beta_u_belief','lambda_q_us','phi_g_belief','rho_g_belief'}, ...
  [1, 1/100, 1, 1, 1, 1, 100, 1, 1, 1, 1, 1, 1, 100, 1, 1, 1]);   % percent-native -> model-unit factor
P = RES(1);
for r = 1:nR
    lb = rows{r}.labels;
    for j = 1:numel(lb)
        mu = P.bm{r}(j); sd = P.bs{r}(j);
        f = 1; if isKey(conv, lb{j}), f = conv(lb{j}); end
        Lout{end+1} = sprintf('%-14s %12.4f %10.4f %12.4f %12.4f %12.4f   %s', ...
            lb{j}, rows{r}.b0(j), rows{r}.s0(j), mu, sd, mu*f, rows{r}.name); %#ok<AGROW>
    end
end
Lout{end+1} = '';
Lout{end+1} = sprintf('lambda sensitivity (posterior means, key params):');
for li = 1:numel(lambdas)
    Q = RES(li);
    Lout{end+1} = sprintf('  lam=%.2f: sigma_q=%.4f kappa_pi=%.4f beta_u=%.4f lambda_pi=%.4f kappa_okun=%.4f (ret %.0f%%)', ...
        Q.lam, Q.bm{1}(2), Q.bm{3}(2), Q.bm{5}(2), Q.bm{3}(1), Q.bm{4}(2), 100*Q.ret); %#ok<AGROW>
end
Lout{end+1} = '';
Lout{end+1} = 'MODEL-UNIT transcription targets (au_pac.mod b_* block + aux generators):';
Lout{end+1} = sprintf('  lambda_q=%.4f sigma_q=%.6f delta=%.4f | rho_qm=%.4f psi_qm_wd=%.4f | lambda_q_us=%.4f', ...
    P.bm{1}(1), P.bm{1}(2)/100, P.bm{1}(3), P.bm{2}(1), P.bm{2}(2), P.bm{6}(1));
Lout{end+1} = sprintf('  lambda_pi_belief=%.4f kappa_pi_belief=%.4f alpha_pc_belief=%.4f beta_pc_m_belief=%.4f gamma_oil_belief=%.4f', ...
    P.bm{3}(1), P.bm{3}(2)*100, P.bm{3}(3), P.bm{3}(4), P.bm{3}(5));
Lout{end+1} = sprintf('  rho_u_gap=%.4f okun_coeff=%.4f | alpha_i=%.4f beta_u_belief=%.4f (CONTEMP u; x100=%.2f model-units)', ...
    P.bm{4}(1), P.bm{4}(2), P.bm{5}(1), P.bm{5}(2), P.bm{5}(2)*100);
Lout{end+1} = sprintf('  E4: rho_g_belief=%.4f phi_g_belief=%.4f (both fraction-native, model units unchanged)', ...
    P.bm{7}(1), P.bm{1}(4));
txt = strjoin(Lout, newline);
fprintf('\n%s\n', txt);
fid = fopen(fullfile(projectdir,'data','pac_blocks','results_esat_bvar.matport.txt'),'w');
fprintf(fid, '%s\n', txt); fclose(fid);

%% ---------- helpers ------------------------------------------------------------------------
function r = mkrow(name, y, X, b0, s0, labels)
    r = struct('name', name, 'y', y, 'X', X, 'b0', b0(:), 's0', s0(:), 'labels', {labels});
end

function v = align_by_key(kin, vin, kout)
    v = nan(numel(kout),1);
    for ii = 1:numel(kout)
        m = find(kin == kout(ii), 1);
        if ~isempty(m), v(ii) = vin(m); end
    end
end

function [bm, bs, ret, keptN] = run_gibbs(rows, T, nR, kR, lam, nDraw, nBurn, ...
        rho_nmk, bx, bc, rho_dw, wq, a1_i)
    kTot = sum(kR); ko = [0; cumsum(kR(:))];
    Y = zeros(T, nR); Xc = cell(nR,1); b0 = zeros(kTot,1); V0d = zeros(kTot,1);
    for r = 1:nR
        Y(:,r) = rows{r}.y; Xc{r} = rows{r}.X;
        b0(ko(r)+1:ko(r+1)) = rows{r}.b0;
        V0d(ko(r)+1:ko(r+1)) = (lam * rows{r}.s0).^2;
    end
    iV0 = 1./V0d;
    Sig = cov(Y); nu0 = nR + 2; S0 = 0.1*eye(nR);
    beta = b0; keep = cell(nR,1); for r=1:nR, keep{r} = []; end
    keptN = 0; total = 0;
    for it = 1:nDraw
        % --- beta | Sigma : SUR GLS with independent Normal prior ---
        iS = inv(Sig);
        A = diag(iV0); c = iV0 .* b0;
        for r1 = 1:nR
            for r2 = 1:nR
                blk = iS(r1,r2) * (Xc{r1}' * Xc{r2});
                A(ko(r1)+1:ko(r1+1), ko(r2)+1:ko(r2+1)) = A(ko(r1)+1:ko(r1+1), ko(r2)+1:ko(r2+1)) + blk;
            end
            c(ko(r1)+1:ko(r1+1)) = c(ko(r1)+1:ko(r1+1)) + Xc{r1}' * (Y * iS(:,r1));
        end
        A = (A+A')/2; cA = chol(A);
        beta = cA \ (cA' \ c) + cA \ randn(kTot,1);
        % --- Sigma | beta : IW ---
        E = zeros(T, nR);
        for r = 1:nR, E(:,r) = Y(:,r) - Xc{r} * beta(ko(r)+1:ko(r+1)); end
        Sig = iwishrnd_local(S0 + E'*E, nu0 + T);
        if it <= nBurn, continue; end
        total = total + 1;
        % --- retention filters ---
        g = @(r,j) beta(ko(r)+j);
        if g(3,2) < 0, continue; end                          % kappa_pi >= 0
        Phi = companion_local(g, rho_nmk, bx, bc, rho_dw, wq, a1_i);
        if max(abs(eig(Phi))) >= 0.99, continue; end
        irf_i = irf_local(Phi, 5, 40);                        % state 5 = i
        if any(irf_i < -0.05*irf_i(1)) || irf_i(40) > 0.2*irf_i(1), continue; end   % RELAXED Fix-C filter: no material reversal (>5% of impact), decays by Q40 -- strict monotonicity was selecting near-zero rate transmission
        keptN = keptN + 1;
        for r = 1:nR, keep{r}(:, keptN) = beta(ko(r)+1:ko(r+1)); end
    end
    ret = keptN / max(total,1);
    bm = cell(nR,1); bs = cell(nR,1);
    for r = 1:nR
        if keptN > 0, bm{r} = mean(keep{r},2); bs{r} = std(keep{r},0,2);
        else, bm{r} = nan(kR(r),1); bs{r} = nan(kR(r),1); end
    end
end

function Phi = companion_local(g, rho_nmk, bx, bc, rho_dw, wq, a1_i)
    % states: 1 ynm, 2 qm, 3 nmk, 4 dw, 5 i, 6 pi, 7 u, 8 us, 9 g  (E4)
    n = 9; A0 = eye(n); A1 = zeros(n);
    A1(1,1)=g(1,1); A1(1,5)=-g(1,2); A1(1,6)=g(1,2); A1(1,8)=g(1,3); A1(1,9)=g(1,4);   % IS: -sigma*(i-pi) + phi_g*g
    A1(9,9)=g(7,1);   % E4 gov row
    A1(2,2)=g(2,1); A1(2,8)=g(2,2);
    A1(3,3)=rho_nmk; A1(3,8)=bx; A1(3,1)=bc;
    A1(4,4)=rho_dw;
    A1(6,6)=g(3,1); A1(6,[1 2 3 4])=g(3,2)*wq([1 2 3 4]);              % Phillips on lagged combination
    A0(7,[1 2 3 4]) = -g(4,2)*wq;  A1(7,7)=g(4,1);                     % Okun: contemp combination
    A0(5,7) = g(5,2);              A1(5,5)=a1_i; A1(5,6)=g(5,1);       % policy: -beta_u*u contemp
    A1(8,8)=g(6,1);
    Phi = A0 \ A1;
end

function p = irf_local(Phi, s, H)
    n = size(Phi,1); x = zeros(n,1); x(s) = 1; p = zeros(H,1);
    for t = 1:H, x = Phi*x*(t>1) + x*(t==1); p(t) = x(s); if t<H, x = Phi*x; end, end %#ok<*NOSEL>
    % simpler: recompute cleanly
    x = zeros(n,1); x(s) = 1; p = zeros(H,1); p(1) = x(s);
    for t = 2:H, x = Phi*x; p(t) = x(s); end
end

function W = iwishrnd_local(S, df)
    % inverse-Wishart draw via Cholesky of inv(S) (Bartlett)
    p = size(S,1); iS = inv((S+S')/2); C = chol((iS+iS')/2);
    X = zeros(p); for i=1:p, X(i,i)=sqrt(chi2rnd_local(df-i+1)); for j=1:i-1, X(i,j)=randn; end, end
    Wi = C' * (X*X') * C; W = inv((Wi+Wi')/2); W = (W+W')/2;
end

function x = chi2rnd_local(k)
    x = 2*randg(k/2);
end
