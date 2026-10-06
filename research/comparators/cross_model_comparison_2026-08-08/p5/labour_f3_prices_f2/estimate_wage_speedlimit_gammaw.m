%% estimate_wage_speedlimit_gammaw.m — P5 labour F3 + prices F2 (2026-08-09)
% READ-ONLY of the model; writes results ONLY into this p5 folder.
%
% (a) Labour F3: add a Delta-u SPEED-LIMIT regressor to the wage Phillips
%     estimation (PEER-B css_wnn(3)*d(rnu(-1)); PEER-A C7 asymmetric pos/neg
%     speed-limit) and report its significance alongside the PV-slack term.
% (b) Prices F2: gamma_w constrained NKWPC re-try — impose the FR-BDF
%     indexation structure (lambda_w + gamma_w + pibar weight = 1, i.e. the
%     pibar coefficient forced to 1-lambda_w-gamma_w and dln_prod to
%     1-lambda_w) and estimate gamma_w WITHIN it; plus the FR-BDF eq(49-52)
%     hybrid indexation x_{t-1} = c1*pi_c(-1) + c2*[pi_w(-1) - c1*pi_c(-2)]
%     by NLS, and a 2SLS variant treating contemporaneous pi_c as endogenous.
%     An honest disclosed zero is an acceptable outcome.
%
% ---------------------------------------------------------------------------
% TWO ESTIMATION BASES (the reason this script is not a one-liner)
% ---------------------------------------------------------------------------
% Reproducing the house pattern first turned up two data-consistency defects
% in the shared wage-block inputs. Both are DISCLOSED, both are verified
% below, and NEITHER is used to re-litigate a closed item:
%
%  D1. SLACK VINTAGE MISALIGNMENT. Every wage estimator in data/pac_blocks
%      takes its slack from l2_data_layer_v2.mat's u_hat (file dated Jul 10)
%      while taking dln_prod from supply_data.mat (rebuilt Jul 28). But
%      prepare_l2_data.m:201-203 *defines* u_hat as urate - hp_trend(urate)
%      from supply_data. Recomputing that from the CURRENT supply_data gives
%      a series that correlates with the stored u_hat at only 0.775 in levels
%      and 0.199 in FIRST DIFFERENCES, and the level correlation peaks at
%      0.944 when supply_data is shifted TWO QUARTERS. A speed-limit test is
%      a first-difference test, so on the legacy basis it is not identified:
%      corr(d u_gap, d urate) comes out 0.13 when the same-vintage value is
%      0.965.
%
%  D2. LHS/RHS MEAN MISMATCH. prepare_estimation_data.m:196 DEMEANS pi_w by
%      pi_w_mean = 0.9196 %/q. The house estimators re-level pi_au
%      (pi_c = E.pi_au + pibar) but never re-level pi_w, so the structural
%      no-intercept regression runs a deviation LHS against levelled pibar
%      and dln_prod: y = pi_w - pibar - dln_prod carries a mean of about
%      -0.96 %/q that the regression cannot fit. Re-levelling pi_w gives
%      mean(y) ~= -0.04, i.e. the model's own SS (au_pac.mod:3561 sets
%      dln_prod SS = 0 and :3581 sets pi_w = pi_ss_au), because AU wage
%      growth 0.92 ~= CPI trend 0.656 + productivity 0.30 over the sample.
%
% So every block is run on BOTH bases:
%    'legacy'     = the house inputs exactly as data/pac_blocks uses them
%                   (demeaned pi_w, l2_data_layer_v2 u_hat)
%    'consistent' = pi_w re-levelled by pi_w_mean, and the u-gap recomputed
%                   as urate - hp_filter(urate,1600) from the CURRENT
%                   supply_data, so slack, its first difference and dln_prod
%                   are all one vintage.
% Adoption calls in the report are made on the CONSISTENT basis.
%
% INFERENCE: classical and Newey-West(4) t-stats side by side (nw_se.m in
% this folder). Adoption judged on the HAC t-stat (register HAC convention).
%
% UNITS DISCLOSURE: the u-gap is the DATA-side gap in pp. Slack slopes are
% NOT on the model's companion-space pv_u_gap scale (kappa_w = 351.7 lives in
% that space and is CALIBRATED-DISCLOSED / CLOSED). Only SIGNS and T-STATS
% transfer. kappa_w, lambda_w and lambda_rw_lvl are NOT re-litigated: D2 is
% reported as an estimator-provenance note, not as a re-pin proposal.
%
% SAMPLE: capped at 2024Q4 by l2_data_layer_v2 and supply_data (the panel
% itself reaches 2026Q1). N = 126 full, 106 pre-COVID.

clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
outdir = fullfile(projectdir, 'research', 'comparators/cross_model_comparison_2026-08-08', ...
                  'p5', 'labour_f3_prices_f2');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(outdir);
beta_w = 0.98;
NWLAG  = 4;

E = load(fullfile(projectdir, 'dynare', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'dynare', 'estimation_meta.mat'));
S = load(fullfile(projectdir, 'dynare', 'supply_data.mat'));
L = load(fullfile(projectdir, 'data',   'l2_data_layer_v2.mat'));

T = numel(E.pi_w);
qkey = @(d) year(d)*10 + ceil(month(d)/3);
est_dates = M.meta.sample_start + calquarters(0:T-1);
ek = qkey(est_dates);   ek = ek(:);
lk = qkey(L.dates);
if isfield(S,'dates'), sk = qkey(S.dates);
else, sk = qkey(datetime(1990,1,1) + calquarters(0:numel(S.urate)-1)); end

map = @(src, srckey) arrayfun(@(k) localpick(src, srckey, k), ek);

pibar   = map(L.pi_au_trend, lk);
u_l2    = map(L.u_hat,       lk);
pi_c    = E.pi_au(:) + pibar;                       % re-levelled CPI (house)

prod_lvl     = S.q_total_lvl - S.n_total_lvl;       % LOG levels
dln_prod     = map([NaN; diff(prod_lvl)*100], sk);
urate        = map(S.urate(:), sk);
[u_tr, ~]    = hp_filter(S.urate(:), 1600);
u_cons       = map(S.urate(:) - u_tr, sk);          % same-vintage u-gap
d_urate      = map([NaN; diff(S.urate(:))], sk);    % Delta u RATE (current vintage)

pi_w_dm  = E.pi_w(:);                               % as stored (demeaned)
pi_w_lev = E.pi_w(:) + M.meta.demean_values.pi_w_mean;

lag1 = @(x) [NaN; x(1:end-1)];
covid_cut = (ek <= 20194);

fid = fopen(fullfile(outdir, 'results_wage_speedlimit_gammaw.txt'), 'w');
tee = @(varargin) tee_(fid, varargin{:});

tee('P5 labour F3 (Delta-u speed limit) + prices F2 (constrained gamma_w)\n');
tee('Generated %s\n', char(datetime('now')));
tee('Inputs: dynare/estimation_data.mat (AENA/employee pi_w), dynare/estimation_meta.mat,\n');
tee('        dynare/supply_data.mat, data/l2_data_layer_v2.mat\n');
tee('beta_w = 0.98 (au_pac.mod:1281). Inference: t_cl classical, t_NW Newey-West lag %d.\n\n', NWLAG);

%% =====================================================================
%% D. DATA-CONSISTENCY DISCLOSURES (run first; they set which basis is read)
%% =====================================================================
tee('======================= D. DATA-CONSISTENCY DISCLOSURES =======================\n');
tee('D1. Slack vintage: l2_data_layer_v2 u_hat vs urate-HP(1600) from CURRENT supply_data\n');
uu_all = S.urate(:) - u_tr; aa = L.u_hat(:);
nmin = min(numel(aa), numel(uu_all));
tee('    corr(levels)      = %.4f      corr(first differences) = %.4f\n', ...
    corr(aa(1:nmin), uu_all(1:nmin), 'rows','complete'), ...
    corr([NaN;diff(aa(1:nmin))], [NaN;diff(uu_all(1:nmin))], 'rows','complete'));
tee('    shift scan corr(L.u_hat_t, gap_{t-k}) [k<0 => stored u_hat matches a LATER quarter of the current urate]:');
for k = -3:3
    if k >= 0, x = aa(1+k:nmin); yv = uu_all(1:nmin-k);
    else,      x = aa(1:nmin+k); yv = uu_all(1-k:nmin); end
    tee('  k=%+d %.3f', k, corr(x, yv, 'rows','complete'));
end
tee('\n    => best match at k = -2: stored u_hat_t = current gap_{t+2}, i.e. a TWO-QUARTER index shift\n');
tee('       (candidate cause [inferred]: the 2026-07-28 prepare_supply_data rebuild re-pointed urate from\n');
tee('        6202 col 66 to col 65 -- DATA_DICTIONARY.md:115 -- and the two columns start on different rows).\n');
tee('    corr(d u_gap, d urate): legacy basis %.4f   consistent basis %.4f  (same-vintage value should be ~0.96)\n', ...
    corr([NaN;diff(u_l2)], d_urate, 'rows','complete'), ...
    corr([NaN;diff(u_cons)], d_urate, 'rows','complete'));
tee('D2. LHS/RHS mean mismatch (prepare_estimation_data.m:196 demeans pi_w by %.4f):\n', ...
    M.meta.demean_values.pi_w_mean);
tee('    mean(pi_w - pibar - dln_prod): demeaned pi_w %+0.4f   re-levelled pi_w %+0.4f  (model SS = 0)\n', ...
    mean(pi_w_dm - pibar - dln_prod, 'omitnan'), mean(pi_w_lev - pibar - dln_prod, 'omitnan'));
tee('    mean(pibar) %.4f + mean(dln_prod) %.4f = %.4f  vs mean wage growth %.4f\n', ...
    mean(pibar,'omitnan'), mean(dln_prod,'omitnan'), ...
    mean(pibar,'omitnan')+mean(dln_prod,'omitnan'), M.meta.demean_values.pi_w_mean);
tee('D3. What D2 does to the own-lag coefficient (REPORTED, NOT PROPOSED -- lambda_w is CLOSED):\n');
d3 = struct('tag',{},'b',{},'t',{},'R2',{},'N',{});
d3rows = { ...
  'plain AR(1) of pi_w, with constant',        [ones(T,1) lag1(pi_w_lev)], pi_w_lev, 2; ...
  'wage gap, RE-LEVELLED pi_w, no const',      lag1(pi_w_lev)-pibar-dln_prod, pi_w_lev-pibar-dln_prod, 1; ...
  'wage gap, DEMEANED pi_w, no const (house)', lag1(pi_w_dm)-pibar-dln_prod,  pi_w_dm-pibar-dln_prod,  1};
for r = 1:size(d3rows,1)
    [bq,~,tq,R2q,Nq] = nw_se(d3rows{r,2}, d3rows{r,3}, NWLAG);
    j = d3rows{r,4};
    tee('    %-42s AR1 = %+0.4f (t_NW %5.2f)  R2 %+0.3f  N %d  mean(LHS) %+0.4f\n', ...
        d3rows{r,1}, bq(j), tq(j), R2q, Nq, mean(d3rows{r,3},'omitnan'));
    d3(end+1) = struct('tag',d3rows{r,1},'b',bq(j),'t',tq(j),'R2',R2q,'N',Nq); %#ok<AGROW>
end
tee('    => 0.57 appears ONLY where LHS and lag regressor share the -0.91 mean (R2 negative).\n\n');

%% ---- per-basis series ----
BASIS = {'legacy', pi_w_dm,  u_l2; ...
         'consistent', pi_w_lev, u_cons};
CSET  = {'no const', false; 'const', true};

B = struct();
for bb = 1:2
    pw = BASIS{bb,2}; ug = BASIS{bb,3};
    % PV slack, beta_w = 0.98, exactly as estimate_wage_phillips_pv.m
    ul = lag1(ug); v = ~isnan(ug) & ~isnan(ul); rho1 = ul(v)\ug(v);
    pv1 = (1-beta_w)/(1-beta_w*rho1) * ug;
    X2 = [lag1(ug) lag1(lag1(ug))]; v2 = ~any(isnan([X2 ug]),2);
    a2 = X2(v2,:)\ug(v2); A = [a2(1) a2(2); 1 0];
    W2 = (1-beta_w) * ([1 0] / (eye(2) - beta_w*A));
    pv2 = NaN(T,1);
    for t = 2:T
        if ~isnan(ug(t)) && ~isnan(ug(t-1)), pv2(t) = W2*[ug(t); ug(t-1)]; end
    end
    B(bb).name = BASIS{bb,1};
    B(bb).pi_w = pw;   B(bb).ug = ug;   B(bb).rho1 = rho1;  B(bb).a2 = a2;
    B(bb).pv   = {'pv_ar1', pv1; 'pv_ar2', pv2};
    B(bb).du   = {'none', []; 'dUgap_t', [NaN;diff(ug)]; 'dUgap_t-1', lag1([NaN;diff(ug)]); ...
                  'dUrate_t', d_urate; 'dUrate_t-1', lag1(d_urate)};
    B(bb).y    = pw - pibar - dln_prod;
    B(bb).Lw   = lag1(pw) - pibar - dln_prod;
    tee('basis %-11s: u-gap sd %.3f pp, AR(1) rho %.3f, AR(2) a1 %.3f a2 %.3f, mean(y) %+0.4f\n', ...
        B(bb).name, std(ug,'omitnan'), rho1, a2(1), a2(2), mean(B(bb).y,'omitnan'));
end
tee('\n');

SAMP = {'full', true(T,1); 'pre-COVID', covid_cut};

%% =====================================================================
%% (a) LABOUR F3 — the speed limit
%% =====================================================================
tee('=========================== (a) LABOUR F3: SPEED LIMIT ===========================\n\n');

tee('A1. Free-form OLS (unrestricted, intercept): pi_w ~ 1, pi_w(-1), pi_c, pibar, SLACK, dln_prod (, DU)\n');
tee('%-12s %-10s %-12s %-22s %-28s %7s %5s\n', 'basis', 'sample', 'speed term', ...
    'slack (t_cl/t_NW)', 'speed-limit (t_cl/t_NW)', 'R2', 'N');
resA = struct('basis',{},'sample',{},'du',{},'b_sl',{},'t_sl',{},'tnw_sl',{}, ...
              'b_du',{},'t_du',{},'tnw_du',{},'R2',{},'N',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        for d = 1:size(B(bb).du,1)
            X = [ones(T,1) lag1(B(bb).pi_w) pi_c pibar pv2 dln_prod];
            if ~isempty(B(bb).du{d,2}), X = [X B(bb).du{d,2}]; end %#ok<AGROW>
            X(~SAMP{sc,2},:) = NaN;
            [b,~,tnw,R2,N,secl] = nw_se(X, B(bb).pi_w, NWLAG); tcl = b./secl;
            if isempty(B(bb).du{d,2}), bdu=NaN; tdu=NaN; tndu=NaN;
            else, bdu=b(7); tdu=tcl(7); tndu=tnw(7); end
            tee('%-12s %-10s %-12s %10.4f (%5.2f/%5.2f) %14.4f (%5.2f/%5.2f) %7.3f %5d\n', ...
                B(bb).name, SAMP{sc,1}, B(bb).du{d,1}, -b(5), -tcl(5), -tnw(5), bdu, tdu, tndu, R2, N);
            resA(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'du',B(bb).du{d,1}, ...
                'b_sl',-b(5),'t_sl',-tcl(5),'tnw_sl',-tnw(5),'b_du',bdu,'t_du',tdu, ...
                'tnw_du',tndu,'R2',R2,'N',N); %#ok<AGROW>
        end
    end
end
tee('(slack in POSITIVE-Phillips convention = coef on -slack: >0 means more slack damps wages.\n');
tee(' A speed limit must be NEGATIVE: RISING unemployment damps wage growth.)\n\n');

tee('A2. Structural form, unit-sum imposed, gamma_w = 0 as compiled:\n');
tee('    y = pi_w - pibar - dln_prod ~ [pi_w(-1) - pibar - dln_prod], -SLACK (, DU)\n');
tee('%-12s %-10s %-9s %-12s %-18s %-22s %-28s %7s %5s\n', 'basis','sample','form','speed term', ...
    'lambda_w (t_NW)','slack (t_cl/t_NW)','speed-limit (t_cl/t_NW)','R2','N');
resA2 = struct('basis',{},'sample',{},'form',{},'du',{},'lam',{},'t_lam',{}, ...
               'b_sl',{},'t_sl',{},'tnw_sl',{},'b_du',{},'t_du',{},'tnw_du',{},'R2',{},'N',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        for cc = 1:2
            o = double(CSET{cc,2});
            for d = 1:size(B(bb).du,1)
                X = [B(bb).Lw, -pv2];
                if ~isempty(B(bb).du{d,2}), X = [X B(bb).du{d,2}]; end %#ok<AGROW>
                if CSET{cc,2}, X = [ones(T,1) X]; end %#ok<AGROW>
                X(~SAMP{sc,2},:) = NaN;
                [b,~,tnw,R2,N,secl] = nw_se(X, B(bb).y, NWLAG); tcl = b./secl;
                if isempty(B(bb).du{d,2}), bdu=NaN; tdu=NaN; tndu=NaN;
                else, bdu=b(3+o); tdu=tcl(3+o); tndu=tnw(3+o); end
                tee('%-12s %-10s %-9s %-12s %10.4f (%5.2f) %10.4f (%5.2f/%5.2f) %14.4f (%5.2f/%5.2f) %7.3f %5d\n', ...
                    B(bb).name, SAMP{sc,1}, CSET{cc,1}, B(bb).du{d,1}, b(1+o), tnw(1+o), ...
                    b(2+o), tcl(2+o), tnw(2+o), bdu, tdu, tndu, R2, N);
                resA2(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'form',CSET{cc,1}, ...
                    'du',B(bb).du{d,1},'lam',b(1+o),'t_lam',tnw(1+o),'b_sl',b(2+o),'t_sl',tcl(2+o), ...
                    'tnw_sl',tnw(2+o),'b_du',bdu,'t_du',tdu,'tnw_du',tndu,'R2',R2,'N',N); %#ok<AGROW>
            end
        end
    end
end

tee('\nA3. PEER-A asymmetry probe (structural + intercept, pv_ar2): DU+ = max(dU,0), DU- = min(dU,0)\n');
asym = struct('basis',{},'sample',{},'du',{},'b',{},'tcl',{},'tnw',{},'R2',{},'N',{},'wald',{},'pval',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        for dd = 2:2:4                     % dUgap_t (row 2), dUrate_t (row 4)
            dv = B(bb).du{dd,2}; dn = B(bb).du{dd,1};
            X = [ones(T,1), B(bb).Lw, -pv2, max(dv,0), min(dv,0)];
            X(~SAMP{sc,2},:) = NaN;
            [b,~,tnw,R2,N,secl] = nw_se(X, B(bb).y, NWLAG); tcl = b./secl;
            vld = ~any(isnan([X B(bb).y]),2); Xv = X(vld,:); yv = B(bb).y(vld);
            bbv = Xv\yv; ee = yv - Xv*bbv; sc2 = Xv.*ee; Sm = sc2'*sc2;
            for j = 1:NWLAG
                w = 1 - j/(NWLAG+1); G = sc2(j+1:end,:)'*sc2(1:end-j,:); Sm = Sm + w*(G+G');
            end
            Sm = Sm*N/(N-size(Xv,2)); Vh = (Xv'*Xv)\Sm/(Xv'*Xv);
            Rw = [0 0 0 1 -1];
            wald = (Rw*bbv)^2/(Rw*Vh*Rw'); pval = 1-chi2cdf(wald,1);
            tee('  %-12s %-10s %-10s DU+=%+7.4f (%5.2f/%5.2f)  DU-=%+7.4f (%5.2f/%5.2f)  slack=%+8.4f (%5.2f)  Wald(sym)=%5.2f p=%.3f  N=%d\n', ...
                B(bb).name, SAMP{sc,1}, dn, b(4), tcl(4), tnw(4), b(5), tcl(5), tnw(5), ...
                b(3), tnw(3), wald, pval, N);
            asym(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'du',dn,'b',b, ...
                'tcl',tcl,'tnw',tnw,'R2',R2,'N',N,'wald',wald,'pval',pval); %#ok<AGROW>
        end
    end
end

%% =====================================================================
%% (b) PRICES F2 — gamma_w inside the imposed unit-sum indexation structure
%% =====================================================================
tee('\n====================== (b) PRICES F2: gamma_w CONSTRAINED NKWPC ======================\n\n');
tee('B1. Unit-sum imposed: pibar coef = 1-lambda-gamma, dln_prod coef = 1-lambda.\n');
tee('    y = lambda*(pi_w(-1)-pibar-dln_prod) + gamma*(pi_c(.)-pibar) - kappa*slack\n');
tee('%-12s %-10s %-9s %-24s %-18s %-22s %-20s %7s %5s\n', 'basis','sample','form','CPI timing', ...
    'lambda_w (t_NW)','gamma_w (t_cl/t_NW)','slack (t_cl/t_NW)','R2','N');
cgap_now = pi_c - pibar;
cgap_lag = lag1(pi_c) - pibar;
timset = {'pi_c   (model timing)', cgap_now; 'pi_c(-1) (FR-BDF/ECB)', cgap_lag};
resB = struct('basis',{},'sample',{},'form',{},'timing',{},'lam',{},'t_lam',{}, ...
              'gam',{},'t_gam',{},'tnw_gam',{},'kap',{},'t_kap',{},'tnw_kap',{},'R2',{},'N',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        for cc = 1:2
            o = double(CSET{cc,2});
            for m = 1:2
                X = [B(bb).Lw, timset{m,2}, -pv2];
                if CSET{cc,2}, X = [ones(T,1) X]; end %#ok<AGROW>
                X(~SAMP{sc,2},:) = NaN;
                [b,~,tnw,R2,N,secl] = nw_se(X, B(bb).y, NWLAG); tcl = b./secl;
                tee('%-12s %-10s %-9s %-24s %10.4f (%5.2f) %10.4f (%5.2f/%5.2f) %10.4f (%5.2f/%5.2f) %7.3f %5d\n', ...
                    B(bb).name, SAMP{sc,1}, CSET{cc,1}, timset{m,1}, b(1+o), tnw(1+o), ...
                    b(2+o), tcl(2+o), tnw(2+o), b(3+o), tcl(3+o), tnw(3+o), R2, N);
                resB(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'form',CSET{cc,1}, ...
                    'timing',timset{m,1},'lam',b(1+o),'t_lam',tnw(1+o),'gam',b(2+o), ...
                    't_gam',tcl(2+o),'tnw_gam',tnw(2+o),'kap',b(3+o),'t_kap',tcl(3+o), ...
                    'tnw_kap',tnw(3+o),'R2',R2,'N',N); %#ok<AGROW>
            end
        end
    end
end

tee('\nB2. 2SLS on CONTEMPORANEOUS pi_c (endogenous via the ULC channel), instruments pi_c(-1..-3):\n');
Zinst = [lag1(pi_c)-pibar, lag1(lag1(pi_c))-pibar, lag1(lag1(lag1(pi_c)))-pibar];
iv = struct('basis',{},'sample',{},'gam',{},'t_gam',{},'lam',{},'kap',{},'F1',{},'N',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        Xex = [ones(T,1), B(bb).Lw, -pv2];
        allm = [B(bb).y, cgap_now, Xex, Zinst];
        vld = ~any(isnan(allm),2) & SAMP{sc,2};
        yv = B(bb).y(vld); xe = cgap_now(vld); xx = Xex(vld,:); zz = Zinst(vld,:); Nv = sum(vld);
        Z1 = [xx zz]; bfs = Z1\xe; efs = xe - Z1*bfs; xehat = Z1*bfs;
        b0 = xx\xe; e0 = xe - xx*b0;
        F1 = ((e0'*e0 - efs'*efs)/3) / (efs'*efs/(Nv - size(Z1,2)));
        Xh = [xx(:,1) xx(:,2) xehat xx(:,3)];
        Xa = [xx(:,1) xx(:,2) xe    xx(:,3)];
        b2 = Xh\yv; e2 = yv - Xa*b2;
        se2 = sqrt(diag(((e2'*e2)/(Nv-4)) * inv(Xh'*Xh))); %#ok<MINV>
        tee('  %-12s %-10s gamma_w = %+8.4f (t %5.2f)   lambda %.4f   slack %+9.4f   1st-stage F = %.1f   N = %d%s\n', ...
            B(bb).name, SAMP{sc,1}, b2(3), b2(3)/se2(3), b2(2), b2(4), F1, Nv, ...
            char(string(repmat("   [WEAK INSTRUMENTS: F<10 -> UNINFORMATIVE]",1,F1<10))));
        iv(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'gam',b2(3), ...
            't_gam',b2(3)/se2(3),'lam',b2(2),'kap',b2(4),'F1',F1,'N',Nv); %#ok<AGROW>
    end
end

tee('\nB3. FR-BDF eq(49-52) hybrid indexation, NLS (profile over c1, Jacobian SEs):\n');
tee('    x_{t-1} = c1*pi_c(-1) + c2*[pi_w(-1) - c1*pi_c(-2)];  pibar weight (1-c1)(1-c2), dln_prod weight 1-c2\n');
tee('    FR-BDF: c1 = beta1 = 0.24 (wp736) / 0.25 (update);  c2 = beta2 = 0.32 / 0.17\n');
Lc1 = lag1(pi_c) - pibar;  Lc2 = lag1(lag1(pi_c)) - pibar;
hyb = struct('basis',{},'sample',{},'c1',{},'t_c1',{},'c2',{},'t_c2',{},'kap',{},'t_kap',{},'R2',{},'N',{},'corner',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        vv = ~any(isnan([B(bb).y B(bb).Lw Lc1 Lc2 pv2]),2) & SAMP{sc,2};
        yv = B(bb).y(vv); Lwv = B(bb).Lw(vv); L1v = Lc1(vv); L2v = Lc2(vv); slv = pv2(vv);
        Nv = sum(vv); gr = -0.5:0.005:1; best = struct('ssr',Inf);
        for c1 = gr
            Xg = [Lwv - c1*L2v, -slv]; bg = Xg\(yv - c1*L1v);
            eg = yv - c1*L1v - Xg*bg; ssr = eg'*eg;
            if ssr < best.ssr, best = struct('ssr',ssr,'c1',c1,'c2',bg(1),'kap',bg(2)); end
        end
        c1 = best.c1; c2 = best.c2; kap = best.kap;
        ev = yv - c2*(Lwv - c1*L2v) - c1*L1v + kap*slv;
        J  = [c2*L2v - L1v, -(Lwv - c1*L2v), slv];
        seh = sqrt(diag(((ev'*ev)/(Nv-3)) * inv(J'*J))); %#ok<MINV>
        R2h = 1 - best.ssr/sum((yv-mean(yv)).^2);
        corner = (abs(c1-gr(1))<1e-9) || (abs(c1-gr(end))<1e-9);
        tee('  %-12s %-10s c1 = %+7.4f (t %5.2f)   c2 = %.4f (t %5.2f)   slack = %+9.4f (t %5.2f)   R2 %.3f  N %d%s\n', ...
            B(bb).name, SAMP{sc,1}, c1, c1/seh(1), c2, c2/seh(2), kap, kap/seh(3), R2h, Nv, ...
            char(string(repmat("  [GRID CORNER]",1,corner))));
        hyb(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'c1',c1,'t_c1',c1/seh(1), ...
            'c2',c2,'t_c2',c2/seh(2),'kap',kap,'t_kap',kap/seh(3),'R2',R2h,'N',Nv,'corner',corner); %#ok<AGROW>
    end
end

tee('\nB4. JOINT: gamma_w on pi_c(-1) together with each speed-limit timing (structural + intercept, pv_ar2)\n');
jnt = struct('basis',{},'sample',{},'du',{},'gam',{},'tnw_gam',{},'b_du',{},'tnw_du',{}, ...
             'kap',{},'tnw_kap',{},'lam',{},'R2',{},'N',{});
for bb = 1:2
    pv2 = B(bb).pv{2,2};
    for sc = 1:2
        for d = 2:size(B(bb).du,1)
            X = [ones(T,1), B(bb).Lw, cgap_lag, -pv2, B(bb).du{d,2}];
            X(~SAMP{sc,2},:) = NaN;
            [b,~,tnw,R2,N,secl] = nw_se(X, B(bb).y, NWLAG); tcl = b./secl;
            tee('  %-12s %-10s %-12s gamma_w=%+7.4f (%5.2f/%5.2f)  DU=%+7.4f (%5.2f/%5.2f)  slack=%+9.4f (%5.2f)  R2 %.3f N %d\n', ...
                B(bb).name, SAMP{sc,1}, B(bb).du{d,1}, b(3), tcl(3), tnw(3), b(5), tcl(5), tnw(5), ...
                b(4), tnw(4), R2, N);
            jnt(end+1) = struct('basis',B(bb).name,'sample',SAMP{sc,1},'du',B(bb).du{d,1}, ...
                'gam',b(3),'tnw_gam',tnw(3),'b_du',b(5),'tnw_du',tnw(5),'kap',b(4), ...
                'tnw_kap',tnw(4),'lam',b(2),'R2',R2,'N',N); %#ok<AGROW>
        end
    end
end

%% =====================================================================
%% HEADLINE — consistent basis, structural + intercept, pv_ar2
%% =====================================================================
tee('\n============ HEADLINE: CONSISTENT basis, structural form + intercept, pv_ar2 ============\n');
sel = @(arr) arr(arrayfun(@(z) strcmp(z.basis,'consistent') && strcmp(z.form,'const'), arr));
hA = sel(resA2);
for k = 1:numel(hA)
    tee('  F3 %-10s %-12s slack %+9.4f (NW %5.2f)   speed-limit %+8.4f (NW %5.2f)\n', ...
        hA(k).sample, hA(k).du, hA(k).b_sl, hA(k).tnw_sl, hA(k).b_du, hA(k).tnw_du);
end
hB = sel(resB);
for k = 1:numel(hB)
    tee('  F2 %-10s %-24s gamma_w %+7.4f (NW %5.2f)   lambda %.4f   slack %+9.4f\n', ...
        hB(k).sample, hB(k).timing, hB(k).gam, hB(k).tnw_gam, hB(k).lam, hB(k).kap);
end

tee('\nDone.\n');
fclose(fid);
save(fullfile(outdir, 'results_wage_speedlimit_gammaw.mat'), ...
     'resA','resA2','asym','resB','iv','hyb','jnt','d3','B','beta_w','NWLAG');
fprintf('Wrote results_wage_speedlimit_gammaw.{txt,mat} to %s\n', outdir);

%% ---------------------------------------------------------------------
function v = localpick(src, srckey, k)
ix = find(srckey == k, 1);
if isempty(ix), v = NaN; else, v = src(ix); end
end

function tee_(fid, varargin)
fprintf(1, varargin{:});
fprintf(fid, varargin{:});
end
