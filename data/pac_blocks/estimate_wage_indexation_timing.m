%% estimate_wage_indexation_timing.m — XM-W: does the AU wage equation index to consumer
%% prices, and at WHAT TIMING? Re-tested on the REPAIRED data layer.
%
% WHY THIS EXISTS. The wage-block family re-read (register §1.-31) found AUSPAC to be the ONLY
% model of the four with NO consumer-price indexation in wages, and the only one that placed the
% term at CONTEMPORANEOUS timing. Every reference lags it and every reference's loading is large:
%   FR-BDF wp736 eq.52   beta_1 = 0.24 (s.e. 0.1, significant) on the LAGGED CPI GAP
%                        (pi_C,t-1 - pibar_t-1), inside a Gali hybrid-indexation structure
%   ECB-MC wp3119 eq.47  the dependent variable IS (pi^w + pi^C); consumer prices are not a
%                        regressor to be included or dropped, they are structurally embedded
%   PEER-B 6.employblock.prg:839   coefficient ONE on dlog(pcpitx(-1)), lagged trimmed-mean CPI
%   PEER-A C7 (RWT)       THREE lags of consumer price inflation with the residual weight on the
%                        trend, i.e. the loadings SUM TO ONE by construction
%   AUSPAC               gamma_w = 0, at contemporaneous timing
%
% WHY IT IS BEING RE-TESTED RATHER THAN RE-ARGUED. gamma_w = 0 is a ruling (P5, cross-model pass
% 2026-08-08), and rulings are not re-litigated on taste. It is re-tested because its EVIDENCE
% BASE has been invalidated twice over since:
%   (i)  ⚠⚠ the estimate behind it was computed on `data/l2_data_layer.mat` BEFORE the repair of
%        2026-08-09/10 (register §1.-30), which found piQ TIME-SCRAMBLED (corr 0.0203 with the ABS
%        GDP IPD, 1.0000 after regeneration) and piW damaged (corr 0.4464). Every wage estimator
%        reads that layer. The P5 finding "at FR-BDF's pi_c(-1) timing it is a near-miss (+0.263,
%        t = 1.90)" is a number from the defective vintage.
%   (ii) P5's SECOND stated reason -- that adopting it "would spend MCE nominal headroom that is
%        already exhausted" -- was falsified by register §1.-29, which took full-MCE headroom
%        against the 0.15 wall from 9.3% to 28.1%.
% The PRIMARY bar was and remains statistical significance. This script re-measures it honestly.
%
% SPECIFICATIONS TESTED, all in AUSPAC's own homogeneity-imposed form
%     pi_w = lambda_w*pi_w(-1) + [CPI leg] + (1-lambda_w-sum(CPI))*pibar + (1-lambda_w)*dln_prod
%            - kappa_w*u_hat
% differing ONLY in the CPI leg's timing:
%     A  contemporaneous pi_c                     (AUSPAC as shipped)
%     B  pi_c(-1)                                 (FR-BDF eq.52 timing)
%     C  pi_c(-1) + pi_c(-2) + pi_c(-3)           (PEER-A C7 timing; report the SUM)
%     D  pi_c(-1), coefficient CONSTRAINED to 1   (PEER-B restriction; report the fit cost)
% Reported for the full sample and pre-COVID, because P5's own negative verdicts turned on COVID.
%
% Output: data/pac_blocks/results_wage_indexation_timing.txt  (TRACKED provenance artefact)

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

E = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'archive', 'estimation_meta.mat'));
S = load(fullfile(projectdir, 'archive', 'supply_data.mat'));
L = load(fullfile(projectdir, 'data', 'l2_data_layer_v2.mat'));
l2_time_integrity(L);   % refuse a scrambled/displaced L2 vintage (data/pac_helpers/l2_time_integrity.m; 2026-08-11)

T = numel(E.pi_w);
qkey = @(d) year(d)*10 + ceil(month(d)/3);
est_dates = M.meta.sample_start + calquarters(0:T-1);
ek = reshape(qkey(est_dates), [], 1);
lk = qkey(L.dates);
pick = @(src, keys) reshape(arrayfun(@(k) localpick(src, keys, k), ek), [], 1);

pi_w  = E.pi_w(:);
pibar = pick(L.pi_au_trend, lk);
pi_c  = E.pi_au(:) + pibar;            % CPI inflation, levelled
u_hat = pick(L.u_hat, lk);

prod_lvl = S.q_total_lvl - S.n_total_lvl;
sk = qkey(S.dates);
dln_prod = pick([NaN; diff(prod_lvl)*100], sk);

lag = @(x,k) [nan(k,1); x(1:end-k)];
preCovid = reshape(est_dates < datetime(2020,1,1), [], 1);

fid = fopen(fullfile(projectdir,'data','pac_blocks','results_wage_indexation_timing.txt'),'w');
pr = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pr('===== XM-W: consumer-price indexation in the AU wage equation, by TIMING =====');
pr('Re-tested on the REPAIRED l2 data layer (register §1.-30). Sample %s .. %s, T=%d.', ...
   datestr(est_dates(1)), datestr(est_dates(end)), T);
pr('Family comparators: FR-BDF eq.52 beta_1=0.24 (t=2.4) lagged GAP ; PEER-B 1.0 on pcpitx(-1) ;');
pr('PEER-A C7 three lags summing to 1 ; ECB-MC eq.47 structurally embedded ; AUSPAC 0.');
pr('%s', repmat('=',1,88));

specs = { 'A contemporaneous  (AUSPAC as shipped)', {pi_c}; ...
          'B pi_c(-1)         (FR-BDF eq.52)',      {lag(pi_c,1)}; ...
          'C pi_c(-1..-3)     (PEER-A C7)',          {lag(pi_c,1), lag(pi_c,2), lag(pi_c,3)} };

for s = 1:size(specs,1)
    cpi = specs{s,2};
    for w = {{'full', true(T,1)}, {'preCOVID', preCovid}}
        tag = w{1}{1}; msk = w{1}{2};
        X = [ones(T,1), lag(pi_w,1), cpi{:}, pibar, u_hat, dln_prod];
        ok = msk & ~any(isnan([X pi_w]),2);
        [b,se,t,R2,~,N] = ols_with_se(X(ok,:), pi_w(ok));
        ncpi = numel(cpi);
        g = sum(b(3:2+ncpi));
        % s.e. of the SUM, from the joint covariance
        Xo = X(ok,:); u = pi_w(ok) - Xo*b;
        XtX = Xo'*Xo; Lg = floor(4*(N/100)^(2/9));
        Sw = (Xo.*u)'*(Xo.*u);
        for l = 1:Lg
            ww = 1 - l/(Lg+1);
            G = (Xo(1+l:end,:).*u(1+l:end))'*(Xo(1:end-l,:).*u(1:end-l));
            Sw = Sw + ww*(G+G');
        end
        V = (XtX\Sw)/XtX;
        r = zeros(size(b)); r(3:2+ncpi) = 1;
        se_g = sqrt(r'*V*r);
        pr('%-40s %-9s N=%3d R2=%.3f  lambda_w=%+.4f  SUM(CPI)=%+.4f (t=%+.2f)  kappa_w=%+.4f (t=%+.2f)', ...
            specs{s,1}, tag, N, R2, b(2), g, g/se_g, -b(3+ncpi+1), -t(3+ncpi+1));
    end
end

% D: PEER-B restriction -- impose unit loading on pi_c(-1), report the fit cost vs spec B
pr('%s', repmat('-',1,88));
X0 = [ones(T,1), lag(pi_w,1), lag(pi_c,1), pibar, u_hat, dln_prod];
ok = ~any(isnan([X0 pi_w]),2);
[bB,~,~,R2B,~,NB] = ols_with_se(X0(ok,:), pi_w(ok));
pcl = lag(pi_c,1); yR = pi_w(ok) - pcl(ok);   % impose coefficient 1
XR = X0(ok,:); XR(:,3) = [];
bR = XR\yR; eR = yR - XR*bR; eB = pi_w(ok) - X0(ok,:)*bB;
pr('D PEER-B restriction: impose CPI(-1) coefficient = 1');
pr('   free  (spec B) SSR=%.3f  R2=%.3f  N=%d', sum(eB.^2), R2B, NB);
pr('   imposed at 1.0 SSR=%.3f   -> SSR ratio %.2fx. PEER-B IMPOSES this; it is not an estimate there.', ...
   sum(eR.^2), sum(eR.^2)/sum(eB.^2));
pr('%s', repmat('=',1,88));
pr('NO AUTOMATIC PROMOTION (Hard Rule 3). Human adjudication required; gamma_w = 0 is a RULING.');
fclose(fid);
fprintf('\nWrote results_wage_indexation_timing.txt\n');

function v = localpick(src, keys, k)
    ix = find(keys == k, 1);
    if isempty(ix), v = NaN; else, v = src(ix); end
end
