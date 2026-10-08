%% estimate_comfx_decay_test.m -- COMFX Phase-A DECAY TEST (register 4.3, K5 re-adjudication), 2026-07-26
%
% WHY THIS EXISTS. estimate_comfx_news.m (committed 1207ab2, reproduces bit-identically at this
% vintage) ran the C1 spec's local projection and fired K5 ("implied rho_rp_com > 0.85 -> ABANDON")
% off a curve fitted to the LP point estimates. The 2026-07-26 final verifier showed the implied rho
% is a MONOTONE FUNCTION OF THE FITTING WINDOW (0.625/0.565/0.545/0.605/0.770/0.860 for
% h<=2/3/4/6/8/12) and therefore that K5 as computed is not a test of anything: the measured profile
% collapses to ~0 by h=2-4 and then RE-RISES at h=6-9, which a single AR(1) cannot represent and
% misreads as persistence. Register 4.3: "Do not re-adjudicate without re-running Phase A under a
% decay test that separates the impact window from the medium-horizon response." That is this file.
%
% WHY A FINITE DISTRIBUTED LAG AND NOT MORE LOCAL PROJECTIONS. A curve fitted to LP point estimates
% cannot be TESTED, because horizon-h LP regressions overlap: 13 separate regressions do not deliver
% the joint covariance of (b_0..b_12), and without it there is no statistic -- only an eyeball. The FDL
%     y_t = a + sum_{j=0..J} beta_j x_{t-j} + e_t
% is ONE regression, so a single HAC sandwich delivers the full (J+1)x(J+1) joint covariance V_beta of
% the whole profile, and every hypothesis about the SHAPE of the profile becomes a testable nonlinear
% restriction on beta. Standard minimum-distance / minimum-chi-square:
%     J(theta) = min_theta (bhat - f(theta))' V_beta^{-1} (bhat - f(theta))  ~  chi2(J+1 - dim theta)
% Nested shape hypotheses are compared by J-differences, distributed chi2(#restrictions).
%
% WHY SPEC D IS PRIMARY. The wedge's own algebra (au_pac.mod:3070) is
%     rp_com_t = rho_rp_com*rp_com(-1) + beta_s_news*(dln_pcom_t/100)
% i.e. the wedge is a geometric filter OF dln_pcom ITSELF, not of a surprise; its net contribution to
% s_gap_t is exactly -rp_com_t (quasi-differenced, see the .mod comment). So the model implies
%     d s_gap_t / d dln_pcom_{t-j}  =  -beta_s_news * rho_rp_com^j        EXACTLY, no convolution.
% Regressing the RER gap on dln_pcom LAGS (spec D) therefore identifies (beta_s_news, rho_rp_com)
% directly, with beta_j = A*rho^j as the LITERAL functional form of the null. The C1 LP instead used
% the SURPRISE u_t, whose response profile is the convolution of the wedge's rho with the DRIVER's own
% persistence rho_pcom -- so "b_h = A*rho^h" was never the right null for the LP profile. Spec S below
% re-runs on the surprise and additionally fits the CORRECT convolved null, as a cross-check.
%
% SPECIFICATIONS
%   D  : s_proxy_t     = a + sum_j beta_j  dln_pcom_{t-j}    PRIMARY (maps 1:1 to the wedge algebra)
%   S  : s_proxy_t     = a + sum_j gamma_j u_{t-j}           surprise cross-check (near-orthogonal X)
%   DT : 100*dln_twi_t = a + sum_j delta_j dln_pcom_{t-j}    FILTER-FREE; profile = cumsum(delta)
%   LP : the committed local projection, refitted here ONLY to reproduce the verifier's
%        window-dependence table on identical inputs (continuity check, not a test).
%
% TESTS
%   TEST A  H0: beta_j = A*rho^j for all j=0..12 (single AR(1) spans the whole profile). J ~ chi2(11).
%   TEST B  the impact window j=0..4 alone: rho_impact with an MD standard error. J ~ chi2(3).
%   TEST C  H0: the AR(1) root of the impact block (j<=4) EQUALS that of the medium block (j>=5).
%           LR = J(restricted) - J(unrestricted) ~ chi2(1). This is the register's demanded test.
%   TEST D  H0: C = 0 in beta_j = A*rho^j + C*1{6<=j<=9} (no separate medium-horizon component).
%           LR = J(M1) - J(M3) ~ chi2(1). Clean single restriction, no boundary/unidentified nuisance.
%   M4      two free geometrics -- informational only (C=0 nests M1 on a boundary with rho_2
%           unidentified under the null, so its J-difference is NOT chi2; reported, not tested).
%
% All in APPRECIATION-POSITIVE convention (s_proxy up = AUD appreciates), pp per pp. CURRENT_IRF_PINS
% quotes MODEL sign (s_gap<0 = appreciation): negate to compare.
%
% Sub-samples: full / 1993Q2+ (inflation-targeting, decisive per the theta_cost precedent) / ex-COVID.
% Inference: HAC Newey-West Bartlett; L reported at 4, 8, 16 (primary L=8 for the FDL, which is a
% single non-overlapping regression; the LP leg keeps the C1-mandated L=h+4).
%
% Data: identical sourcing to estimate_comfx_news.m / estimate_rer_commodity.m, plus a doctrine
% cross-check of the raw F11 splice against get_series('FXRTWI_full').
%
% Run: $AUSPAC_MATLAB -batch \
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
%        "run(fullfile(auspac_paths('root'), 'data/pac_blocks/estimate_comfx_decay_test.m'))"

projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
absdir = fullfile(projectdir, 'data', 'abs_rba');
addpath(fullfile(projectdir, 'data'));

MODEL_Q1 = 0.0188;    % REGIME=0 base impact elasticity, apprec-positive (CURRENT_IRF_PINS -0.018837)
GE_GAIN  = 1.1035;    % measured within-period GE loop gain (C1 S4.2)
J        = 12;        % max lag / max horizon
Lprim    = 8;         % primary HAC bandwidth for the FDL legs
CV1      = 3.841;

outp = fullfile(projectdir,'data','pac_blocks','results_comfx_decay_test.txt');
fid = fopen(outp,'w');
pr(fid,'estimate_comfx_decay_test.m -- COMFX Phase-A DECAY TEST (register 4.3 / K5), run %s\n', datestr(now,31));
pr(fid,'convention: APPRECIATION-POSITIVE, pp per pp. CURRENT_IRF_PINS quotes the opposite sign.\n\n');

%% ================= data =================
[gdU, gvU] = get_series('GRCPAIUSD'); okU = ~isnan(gvU);
qdc = datetime(year(gdU(okU)), (quarter(gdU(okU))-1)*3+1, 1);
qpc = gvU(okU);

Ta = readtable(fullfile(absdir,'rba_f11_pre2009.xls'),'Sheet','Data','VariableNamingRule','preserve');
Tb = readtable(fullfile(absdir,'rba_f11_exchange.xls'),'Sheet','Data','VariableNamingRule','preserve');
[da, ta_] = coerce([Ta{:,1}], Ta{:,15});
[db, tb_] = coerce([Tb{:,1}], Tb{:,3});
dt = [da; db]; tw = [ta_; tb_];
[dt, ix] = sort(dt); tw = tw(ix);
[qdt, qtw] = qavg(dt, tw);

ka = year(qdc)*4 + quarter(qdc);
kb = year(qdt)*4 + quarter(qdt);
[~, ia, ib] = intersect(ka, kb);
lnpcom = log(qpc(ia)); lntwi = log(qtw(ib));
qkey = ka(ia);
qdate = datetime(floor((qkey-1)/4), mod(qkey-1,4)*3+1, 1);
n = numel(qkey);
pr(fid,'aligned sample n=%d (%dQ%d .. %dQ%d)\n', n, floor(qkey(1)/4), mod(qkey(1)-1,4)+1, ...
    floor(qkey(end)/4), mod(qkey(end)-1,4)+1);

% DOCTRINE CHECK: the consolidated model data carries FXRTWI / FXRTWI_full. Cross-check the raw-xls
% splice (inherited from estimate_rer_commodity.m) against get_series so the raw read is not a
% silent data fork -- the repo doctrine is BUILDERS read raw, ESTIMATORS read get_series.
try
    [fd_, fv_] = get_series('FXRTWI_full'); okf = ~isnan(fv_);
    kf = year(fd_(okf))*4 + quarter(fd_(okf)); vf = fv_(okf);
    [~, i1, i2] = intersect(qkey, kf);
    rr = corr(log(qtw(ib(i1))), log(vf(i2)));
    ddm = max(abs(100*(log(qtw(ib(i1))) - log(vf(i2)))));
    pr(fid,'DOCTRINE CHECK vs get_series(FXRTWI_full): n_overlap=%d corr(ln)=%.6f max|100*ln diff|=%.4f pp\n', ...
        numel(i1), rr, ddm);
catch ME
    pr(fid,'DOCTRINE CHECK vs get_series(FXRTWI_full): FAILED (%s)\n', ME.message);
end

dln_pcom = 100 * [NaN; diff(lnpcom)];
dln_twi  = 100 * [NaN; diff(lntwi)];
s_proxy  = (lntwi - hp_trend(lntwi)) * 100;

v1 = ~isnan(dln_pcom(2:end)) & ~isnan(dln_pcom(1:end-1));
y1 = dln_pcom([false; v1]); X1 = [ones(sum(v1),1), dln_pcom([v1;false])];
[b1,t1,r21,~] = ols(y1, X1);
rho_hat = b1(2);
pr(fid,'AR(1) of dln_pcom: rho_hat=%+.4f (t=%+.2f) R2=%.3f N=%d ; model rho_pcom=0.3839\n', rho_hat, t1(2), r21, sum(v1));
u = dln_pcom - rho_hat*[NaN; dln_pcom(1:end-1)];
vu = ~isnan(u(2:end)) & ~isnan(u(1:end-1));
[bu,tu,~,~] = ols(u([false;vu]), [ones(sum(vu),1), u([vu;false])]);
pr(fid,'AR(1) of the surprise u: rho=%+.4f (t=%+.2f) N=%d  [near-zero => spec S regressors ~orthogonal]\n\n', bu(2), tu(2), sum(vu));

SUBS = struct('name', {'full','1993Q2+','ex-COVID'}, 'mask', ...
    {true(n,1), qdate >= datetime(1993,4,1), ~(qdate >= datetime(2020,1,1) & qdate <= datetime(2020,10,1))});

jj = (0:J)';
grid1 = 0:0.002:0.990;
gc    = 0:0.01:0.99;

SPECS = struct( ...
    'name',  {'D  s_proxy on dln_pcom lags [PRIMARY]', 'S  s_proxy on surprise u lags', 'DT dln_twi on dln_pcom lags, cumulated [FILTER-FREE]'}, ...
    'ykind', {'s','s','d'}, 'xkind', {'p','u','p'});

SUMR = {};

for sp = 1:numel(SPECS)
    switch SPECS(sp).ykind
        case 's', yv = s_proxy;  ylab = 's_proxy = 100*(ln TWI - HP1600 trend), pp';
        case 'd', yv = dln_twi;  ylab = '100*dln_twi (pp/q) -> profile CUMULATED to a level response';
    end
    switch SPECS(sp).xkind
        case 'p', xv = dln_pcom; xlab = 'dln_pcom (pp/q)';
        case 'u', xv = u;        xlab = 'surprise u (pp/q)';
    end
    pr(fid,'\n\n################ SPEC %s ################\n', SPECS(sp).name);
    pr(fid,'y = %s\nx = %s ; lags j=0..%d ; HAC-NW Bartlett\n', ylab, xlab, J);

    for si = 1:numel(SUBS)
        pr(fid,'\n---------------- sub-sample: %s ----------------\n', SUBS(si).name);
        for L = [4 Lprim 16]
            [bh, Vb, Nh, dwv, r2v] = fdl(yv, xv, SUBS(si).mask, J, L);
            if strcmp(SPECS(sp).ykind,'d')
                C = tril(ones(J+1)); bh = C*bh; Vb = C*Vb*C';
            end
            ev = eig((Vb+Vb')/2);
            pr(fid,'\n  [L=%d] N=%d  R2=%.3f  DW=%.3f  cond(V_beta)=%.3e  min eig=%.3e\n', ...
                L, Nh, r2v, dwv, cond(Vb), min(ev));
            se = sqrt(diag(Vb));
            pr(fid,'  %3s %10s %10s %8s\n','j','beta_j','HAC_se','HAC_t');
            for j = 0:J
                pr(fid,'  %3d %+10.4f %10.4f %+8.2f\n', j, bh(j+1), se(j+1), bh(j+1)/se(j+1));
            end
            if min(ev) <= 0
                pr(fid,'  !! V_beta not positive definite at this L -- MD tests skipped (profile only)\n');
                continue;
            end
            Vi_all = inv(Vb);

            % ---- TEST A: single geometric over the WHOLE profile (K5's null, correctly specified) ----
            [J1, r1, A1, seA1, seR1] = fit_geom(bh, Vb, 1:(J+1), grid1);
            df1 = (J+1) - 2;
            pr(fid,'\n  M1  SINGLE AR(1) over j=0..%d : A=%+.4f (se %.4f)  rho=%.4f (se %.4f)\n', J, A1, seA1, r1, seR1);
            pr(fid,'      TEST A  H0: beta_j = A*rho^j for ALL j=0..%d\n', J);
            pr(fid,'              J = %.3f ~ chi2(%d)  crit(5%%) = %.3f  ->  %s\n', J1, df1, chi2crit(df1), ...
                tern(J1 > chi2crit(df1), 'REJECT single AR(1)', 'do not reject'));

            % ---- TEST B: impact window / medium window separately ----
            [J1b, r1b, A1b, seA1b, seR1b] = fit_geom(bh, Vb, 1:5, grid1);
            [J1c, r1c, A1c, ~,     seR1c] = fit_geom(bh, Vb, 6:(J+1), grid1);
            pr(fid,'  M1b IMPACT window j=0..4  : A=%+.4f (se %.4f) rho=%.4f (se %.4f) J=%.3f ~ chi2(3) crit %.3f -> %s\n', ...
                A1b, seA1b, r1b, seR1b, J1b, chi2crit(3), tern(J1b>chi2crit(3),'REJECT','do not reject'));
            pr(fid,'  M1c MEDIUM window j=5..%d : A=%+.4f            rho=%.4f (se %.4f) J=%.3f ~ chi2(6) crit %.3f -> %s\n', ...
                J, A1c, r1c, seR1c, J1c, chi2crit(6), tern(J1c>chi2crit(6),'REJECT','do not reject'));

            % ---- TEST C: window equality (segmented, unrestricted vs common root) ----
            m1 = double(jj<=4); m2 = double(jj>=5);
            Jb = inf; rb = [NaN NaN]; cb = [NaN NaN];
            for g1 = gc
                c1 = (g1.^jj).*m1;
                for g2 = gc
                    [Js, cc] = mdfit(bh, Vi_all, [c1, (g2.^max(jj-5,0)).*m2]);
                    if Js < Jb, Jb = Js; rb = [g1 g2]; cb = cc; end
                end
            end
            Jbr = inf; rbr = NaN; cbr = [NaN NaN];
            for g1 = gc
                [Js, cc] = mdfit(bh, Vi_all, [(g1.^jj).*m1, (g1.^max(jj-5,0)).*m2]);
                if Js < Jbr, Jbr = Js; rbr = g1; cbr = cc; end
            end
            LRc = Jbr - Jb;
            pr(fid,'\n  M2  SEGMENTED unrestricted: rho_impact=%.3f (A1=%+.4f) rho_medium=%.3f (A2=%+.4f) J=%.3f ~ chi2(9) crit %.3f\n', ...
                rb(1), cb(1), rb(2), cb(2), Jb, chi2crit(9));
            pr(fid,'  M2r SEGMENTED restricted rho_impact=rho_medium=%.3f (A1=%+.4f A2=%+.4f) J=%.3f ~ chi2(10) crit %.3f\n', ...
                rbr, cbr(1), cbr(2), Jbr, chi2crit(10));
            pr(fid,'      TEST C  H0: ONE AR(1) root spans BOTH windows.\n');
            pr(fid,'              LR = J(M2r)-J(M2) = %.3f ~ chi2(1) crit %.3f -> %s\n', LRc, CV1, ...
                tern(LRc>CV1,'REJECT -- one AR(1) cannot span both windows','do not reject'));

            % ---- TEST D: two-component (AR(1) + medium-horizon block) ----
            mb = double(jj>=6 & jj<=9);
            J3 = inf; r3 = NaN; c3 = [NaN NaN];
            for g1 = grid1
                [Js, cc] = mdfit(bh, Vi_all, [g1.^jj, mb]);
                if Js < J3, J3 = Js; r3 = g1; c3 = cc; end
            end
            LRd = J1 - J3;
            pr(fid,'\n  M3  AR(1) + medium block 1{6<=j<=9}: rho=%.4f A=%+.4f C=%+.4f J=%.3f ~ chi2(10) crit %.3f\n', ...
                r3, c3(1), c3(2), J3, chi2crit(10));
            pr(fid,'      TEST D  H0: C = 0 (the profile is a SINGLE AR(1)).\n');
            pr(fid,'              LR = J(M1)-J(M3) = %.3f ~ chi2(1) crit %.3f -> %s\n', LRd, CV1, ...
                tern(LRd>CV1,'REJECT -- a separate medium-horizon component is present','do not reject'));

            % ---- M4: two free geometrics (informational only) ----
            J4 = inf; r4 = [NaN NaN]; c4 = [NaN NaN];
            for g1 = gc
                for g2 = gc
                    if g2 <= g1, continue; end
                    [Js, cc] = mdfit(bh, Vi_all, [g1.^jj, g2.^jj]);
                    if Js < J4, J4 = Js; r4 = [g1 g2]; c4 = cc; end
                end
            end
            pr(fid,'  M4  TWO free geometrics: rho_fast=%.3f (A=%+.4f) rho_slow=%.3f (C=%+.4f) J=%.3f ~ chi2(9) crit %.3f [INFORMATIONAL: boundary nesting]\n', ...
                r4(1), c4(1), r4(2), c4(2), J4, chi2crit(9));

            % ---- window-dependence of the implied rho, on THIS profile ----
            pr(fid,'\n  window-dependence of the single-AR(1) implied rho on this profile:\n     ');
            for hmax = [2 3 4 6 8 12]
                [~, rw] = fit_geom(bh, Vb, 1:(hmax+1), grid1);
                pr(fid,' h<=%d: %.3f ', hmax, rw);
            end
            pr(fid,'\n');

            if L == Lprim
                SUMR{end+1,1} = SPECS(sp).name; SUMR{end,2} = SUBS(si).name; %#ok<SAGROW>
                SUMR{end,3}=bh(1); SUMR{end,4}=se(1); SUMR{end,5}=r1; SUMR{end,6}=seR1;
                SUMR{end,7}=J1; SUMR{end,8}=df1; SUMR{end,9}=r1b; SUMR{end,10}=seR1b;
                SUMR{end,11}=LRc; SUMR{end,12}=LRd; SUMR{end,13}=Nh;
                SUMR{end,14}=rb(1); SUMR{end,15}=rb(2); SUMR{end,16}=J1b;
            end
        end
    end
end

%% ================= convolved null on spec S =================
pr(fid,'\n\n################ CONVOLVED NULL (spec S: the CORRECT null for a SURPRISE profile) ################\n');
pr(fid,'A unit surprise makes the DRIVER follow rho_d^k, so the wedge''s response to a surprise is the\n');
pr(fid,'convolution f_j = A*(rho^(j+1) - rho_d^(j+1))/(rho - rho_d) [-> A*(j+1)*rho^j at rho=rho_d],\n');
pr(fid,'NOT A*rho^j. rho_d = rho_hat = %.4f held FIXED. K5 was computed against the WRONG null for its\n', rho_hat);
pr(fid,'own regressor: part of the "persistence" it measured is the driver''s, not the wedge''s.\n');
for si = 1:numel(SUBS)
    [bh, Vb, Nh, ~, ~] = fdl(s_proxy, u, SUBS(si).mask, J, Lprim);
    ev = eig((Vb+Vb')/2); if min(ev)<=0, pr(fid,'  %-9s V not PD, skipped\n', SUBS(si).name); continue; end
    Vi = inv(Vb);
    Jc = inf; rc = NaN; Ac = NaN;
    for g = grid1
        if abs(g-rho_hat) < 1e-9, R = (jj+1).*g.^jj; else, R = (g.^(jj+1) - rho_hat.^(jj+1))/(g-rho_hat); end
        [Js, cc] = mdfit(bh, Vi, R);
        if Js < Jc, Jc = Js; rc = g; Ac = cc; end
    end
    pr(fid,'  %-9s N=%d : rho_rp_com(convolved) = %.4f , A = %+.4f , J = %.3f ~ chi2(11) crit %.3f -> %s\n', ...
        SUBS(si).name, Nh, rc, Ac, Jc, chi2crit(11), tern(Jc>chi2crit(11),'REJECT','do not reject'));
end

%% ================= LP continuity leg =================
pr(fid,'\n\n################ LP CONTINUITY LEG (reproduce the verifier window table) ################\n');
pr(fid,'LP exactly as committed (surprise u, 2 own lags + s_proxy(-1) control, HAC L=h+4), then the\n');
pr(fid,'diagonal inverse-variance geometric fit b_h = b0*rho^h -- the EXACT method behind the K5\n');
pr(fid,'number and behind the verifier''s window table.\n');
blp = nan(J+1,1); slp = nan(J+1,1);
for h = 0:J
    tset = (3:(n-h))';
    keep = false(size(tset));
    for q=1:numel(tset)
        t=tset(q);
        keep(q) = ~isnan(u(t))&&~isnan(u(t-1))&&~isnan(u(t-2))&&~isnan(s_proxy(t-1))&&~isnan(s_proxy(t+h));
    end
    tt = tset(keep); Nh=numel(tt);
    Y = s_proxy(tt+h); X = [ones(Nh,1), u(tt), u(tt-1), u(tt-2), s_proxy(tt-1)];
    bb = (X'*X)\(X'*Y); ee = Y - X*bb; Vh = nw_hac(X, ee, h+4);
    blp(h+1)=bb(2); slp(h+1)=sqrt(Vh(2,2));
end
pr(fid,'  LP profile (full sample): ');
for h=0:J, pr(fid,'%+.4f ', blp(h+1)); end
pr(fid,'\n  implied rho by window (diag weights): ');
for hmax=[2 3 4 6 8 12]
    idx=1:(hmax+1); w=1./slp(idx).^2; k=(0:hmax)';
    Jb2=inf; rb2=NaN;
    for g=grid1
        rp=g.^k; a=sum(w.*blp(idx).*rp)/sum(w.*rp.^2); s2=sum(w.*(blp(idx)-a*rp).^2);
        if s2<Jb2, Jb2=s2; rb2=g; end
    end
    pr(fid,'h<=%d: %.3f  ', hmax, rb2);
end
pr(fid,'\n  [verifier reported 0.625/0.565/0.545/0.605/0.770/0.860 -- compare]\n');

%% ================= headline summary =================
pr(fid,'\n\n################ HEADLINE SUMMARY (L=%d) ################\n', Lprim);
pr(fid,'%-52s %-9s %5s %8s %8s %8s %8s %10s %8s %8s %8s %8s\n', ...
    'spec','subsample','N','beta_0','se','rho_all','se','J_A(df11)','rho_j<=4','se','LR_C','LR_D');
for i = 1:size(SUMR,1)
    pr(fid,'%-52s %-9s %5d %+8.4f %8.4f %8.4f %8.4f %10.2f %8.4f %8.4f %8.2f %8.2f\n', ...
        SUMR{i,1}, SUMR{i,2}, SUMR{i,13}, SUMR{i,3}, SUMR{i,4}, SUMR{i,5}, SUMR{i,6}, ...
        SUMR{i,7}, SUMR{i,9}, SUMR{i,10}, SUMR{i,11}, SUMR{i,12});
end
pr(fid,'\nchi2 5%% criticals: chi2(1)=3.841 chi2(3)=7.815 chi2(6)=12.592 chi2(9)=16.919 chi2(10)=18.307 chi2(11)=19.675\n');

pr(fid,'\nIMPLIED COMFX CALIBRATION (spec D, 1993Q2+ decisive window, L=%d):\n', Lprim);
kd = find(strcmp(SUMR(:,1), SPECS(1).name) & strcmp(SUMR(:,2), '1993Q2+'));
if ~isempty(kd)
    b0 = SUMR{kd,3}; sb0 = SUMR{kd,4};
    bn = (b0 - MODEL_Q1)/GE_GAIN; sbn = sb0/GE_GAIN;
    pr(fid,'  beta_0 (total impact elasticity, apprec-positive) = %+.4f (HAC se %.4f, t=%+.2f)\n', b0, sb0, b0/sb0);
    pr(fid,'  model base (COMFX=0, REGIME=0)                    = %+.4f\n', MODEL_Q1);
    pr(fid,'  beta_s_news = (beta_0 - %.4f)/%.4f            = %+.4f (se %.4f)\n', MODEL_Q1, GE_GAIN, bn, sbn);
    pr(fid,'  rho_rp_com  = impact-window root j<=4             = %.4f (se %.4f)\n', SUMR{kd,9}, SUMR{kd,10});
    pr(fid,'  [committed activation values: beta_s_news=0.0395, rho_rp_com=0.35]\n');
    pr(fid,'  [C1 RF-target-based residual: (0.0624-0.0188)/1.1035 = 0.0395]\n');
end
fclose(fid);
fprintf('\nwrote %s\n', outp);

%% ================= helpers =================
function pr(fid, fmt, varargin)
    fprintf(fmt, varargin{:});
    fprintf(fid, fmt, varargin{:});
end
function [bh, Vb, Nh, dwv, r2v] = fdl(y, x, mask, J, L)
    n = numel(y);
    tset = ((J+1):n)';
    tset = tset(mask(tset));
    keep = false(size(tset));
    for q = 1:numel(tset)
        t = tset(q);
        keep(q) = ~isnan(y(t)) && all(~isnan(x(t-(0:J))));
    end
    tt = tset(keep); Nh = numel(tt);
    Y = y(tt);
    X = ones(Nh, J+2);
    for j = 0:J, X(:, j+2) = x(tt-j); end
    b = (X'*X)\(X'*Y); e = Y - X*b;
    r2v = 1 - (e'*e)/sum((Y-mean(Y)).^2);
    dwv = sum(diff(e).^2)/(e'*e);
    V = nw_hac(X, e, L);
    bh = b(2:end);
    Vb = V(2:end, 2:end);
end
function [Jstat, c, fit] = mdfit(bhat, Vi, R)
    c = (R'*Vi*R)\(R'*Vi*bhat);
    fit = R*c; r = bhat - fit; Jstat = r'*Vi*r;
end
function [Jbest, rbest, Abest, seA, seR] = fit_geom(bhat, Vb, idx, grid)
    b = bhat(idx); Vi = inv(Vb(idx,idx));
    k = (0:numel(idx)-1)';
    Jbest = inf; rbest = NaN; Abest = NaN;
    for g = 1:numel(grid)
        [Js, c] = mdfit(b, Vi, grid(g).^k);
        if Js < Jbest, Jbest = Js; rbest = grid(g); Abest = c; end
    end
    dr = rbest.^k;
    dg = Abest*k.*(rbest.^max(k-1,0)); dg(k==0) = 0;
    G = [dr, dg];
    Vth = inv(G'*Vi*G);
    seA = sqrt(Vth(1,1)); seR = sqrt(Vth(2,2));
end
function c = chi2crit(df)
    v = [3.841 5.991 7.815 9.488 11.070 12.592 14.067 15.507 16.919 18.307 19.675 21.026 22.362];
    if df>=1 && df<=numel(v), c = v(df); else, c = NaN; end
end
function [d, v] = coerce(draw, vraw)
    n = numel(draw); d = NaT(n,1); v = nan(n,1);
    for i=1:n
        x = draw(i); if iscell(x), x=x{1}; end
        if isdatetime(x), d(i)=x;
        elseif isnumeric(x) && ~isnan(x), d(i)=datetime(x,'ConvertFrom','excel');
        elseif ischar(x)||isstring(x)
            dd=datetime(x,'InputFormat','dd-MMM-yyyy'); if isnat(dd), dd=datetime(x,'InputFormat','MMM-yyyy'); end
            if isnat(dd), try dd=datetime(x); catch, end; end
            d(i)=dd;
        end
        y = vraw(i); if iscell(y), y=y{1}; end
        if isnumeric(y), v(i)=y; elseif ischar(y)||isstring(y), v(i)=str2double(y); end
    end
    m=~isnat(d)&~isnan(v); d=d(m); v=v(m);
end
function [qd, qv] = qavg(d, v)
    k = year(d)*4 + quarter(d);
    [uq,~,g] = unique(k);
    qv = accumarray(g, v, [], @mean);
    yy = floor((uq-1)/4); qq = mod(uq-1,4)+1;
    qd = datetime(yy, (qq-1)*3+1, 1);
end
function tr = hp_trend(y, lam)
    if nargin<2, lam=1600; end
    y=y(:); nn=numel(y); I=speye(nn); e=ones(nn,1);
    D=spdiags([e -2*e e],0:2,nn-2,nn);
    tr = (I + lam*(D'*D)) \ y;
end
function [b,t,r2,dw] = ols(y,X)
    b=(X'*X)\(X'*y); e=y-X*b; nn=numel(y); k=size(X,2);
    s2=(e'*e)/(nn-k); se=sqrt(diag(s2*inv(X'*X))); t=b./se;
    r2=1-(e'*e)/sum((y-mean(y)).^2); dw=sum(diff(e).^2)/(e'*e);
end
function V = nw_hac(X, e, L)
    nn = size(X,1); k = size(X,2);
    XtXinv = inv(X'*X);
    S = zeros(k,k);
    for lag = 0:L
        w = 1 - lag/(L+1);
        Gt = zeros(k,k);
        for t = (lag+1):nn
            Gt = Gt + (X(t,:)'*e(t)) * (e(t-lag)*X(t-lag,:));
        end
        if lag==0, S = S + Gt; else, S = S + w*(Gt + Gt'); end
    end
    V = XtXinv * S * XtXinv;
end
function s = tern(cond, a, b)
    if cond, s = a; else, s = b; end
end
