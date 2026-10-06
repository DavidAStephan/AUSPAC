% tightening_backtest_2224.m -- register 1.-49 system-level cross-check:
% what consumption drag does the model impute to the 2022-24 tightening?
%
% Method (forecast_conditional.m machinery, REGIME=0 production):
%   1. Controlled-shock replay through 2022Q1 (the jump-off; the cash rate began
%      rising 2022Q2) -> state y0 and terminal add-factors uT.
%   2. Scenario A: impose the ACTUAL cash-rate path 2022Q2-2024Q4 (11q) via eps_i
%      inversion; other add-factors decay at rho_af (forecast_cfg).
%   3. Scenario B: identical except the cash rate is HELD at its 2022Q1 value.
%   4. Delta A-B isolates the model-imputed marginal effect of the ~+4.25pp
%      tightening on consumption (everything else identical by construction;
%      population is exogenous so the per-capita delta is the same number).
% Comparators: MARTIN ~-0.35%/100bp sustained => ~-1.5% for the episode;
% observed TOTAL per-capita consumption decline over the episode ~2-3%
% (which bounds any single channel's plausible contribution, since the real
% income squeeze was contractionary at the same time).
%
% Evidence only -- writes tightening_backtest_2224.txt next to this script.
% NOTE: recompiles REGIME=0 (the production regime -- no MCE-artifact hazard).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE = '/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
addpath(fullfile(HERE,'forecast'));   % forecast_cfg (startup.m only fires with -sd dynare)
OUT  = '/Users/davidstephan/Documents/AUSPAC/research/model_build/ll_production/shock_longrun_2026-08-14/tightening_backtest_2224.txt';
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); i_ss=prm('i_ss');

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% panel is 1993Q2..2026Q1 (132 obs). 2022Q1 = obs 116; 2022Q2..2024Q4 = 117..127.
assert(Tn==132, 'estimation panel length changed (%d) -- re-derive the 2022Q1 index', Tn);
t0 = 116; H = 11;

% replay through 2022Q1 only
yprev=zeros(n,1); uT=zeros(ne,1);
for t=1:t0
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec; if t==t0, uT=uvec; end
end
y0=yprev; CFGF=forecast_cfg(); rho_af=CFGF.rho_af;
iau_r=row('i_au'); epsi_c=col('eps_i');

% scenario paths for the model i_au state (%/q deviation, the data convention)
path_actual = D2(strcmp(map(:,1),'i_au'), t0+1:t0+H);    % the realized tightening
path_hold   = repmat(D2(strcmp(map(:,1),'i_au'), t0), 1, H);   % held at 2022Q1

runcond = @(pth) local_cond(T, R, y0, uT, rho_af, iau_r, epsi_c, pth, n, ne, H);
YA = runcond(path_actual);
YB = runcond(path_hold);

dlc_r = row('dln_c'); lnc_r = row('ln_c_level'); lnq_r = row('ln_Q'); u_r = row('u_gap');
cumC = @(Y) cumsum(Y(dlc_r,2:end))*100;          % cumulative consumption growth delta path, pp
dCA = cumC(YA); dCB = cumC(YB);
dC  = dCA - dCB;                                  % model-imputed effect of the tightening on C, pp
dQ  = (cumsum(YA(lnq_r,2:end)-YA(lnq_r,1:end-1)) - cumsum(YB(lnq_r,2:end)-YB(lnq_r,1:end-1)))*100;
dU  = (YA(u_r,2:end) - YB(u_r,2:end))*100;        % pp
cash_A = (i_ss + path_actual)*4; cash_B = (i_ss + path_hold)*4;

% actual data over the same window, for context
act_dlnc = D.dln_c(t0+1:t0+H); act_cum = cumsum(act_dlnc(:)');

fid=fopen(OUT,'w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('tightening_backtest_2224 -- model-imputed consumption effect of the 2022-24 tightening');
p('generated %s   REGIME=0, replay jump-off 2022Q1, H=11 (2022Q2-2024Q4), rho_af=%.2f', datestr(now), rho_af);
p('Scenario A: eps_i inversion onto the ACTUAL cash path; B: cash held at 2022Q1; delta = A-B.');
p('');
p('  quarter        | cash_A(ann) cash_B(ann) | dC cum(pp)  dGDP cum(pp)  dU(pp)');
qlbl = {'2022Q2','2022Q3','2022Q4','2023Q1','2023Q2','2023Q3','2023Q4','2024Q1','2024Q2','2024Q3','2024Q4'};
for h=1:H
    p('  %-14s | %11.2f %11.2f | %9.2f %12.2f %7.2f', qlbl{h}, cash_A(h), cash_B(h), dC(h), dQ(h), dU(h));
end
p('');
p('  Model-imputed consumption effect of the tightening @2024Q4: %.2f pp', dC(end));
p('  Peak effect: %.2f pp;  per-100bp (peak cash gap %.2f pp ann): %.2f pp/100bp', ...
    min(dC), max(cash_A-cash_B), min(dC)/max(cash_A-cash_B)*100/100*1); %#ok<*NOPTS>
p('  MARTIN comparator: ~-0.35pp per 100bp sustained => ~%.1f pp for this episode', -0.35*max(cash_A-cash_B));
p('  Actual TOTAL consumption growth (data, cum from 2022Q1): %.2f pp @2024Q4', act_cum(end));
p('  (per-capita observed decline over the episode ~2-3 pp; population is exogenous in the model,');
p('   so dC above IS the per-capita delta.)');
p('');
% ---- leg decomposition of the delta (same idea as FINDINGS flow-exact table) ----
% dln_c legs evaluated on both scenario paths; delta = A-B, cumulated, pp.
b2c=prm('b2_c'); b0c=prm('b0_c'); aDSR=prm('alpha_DSR');
pe_r=row('pac_expectation_pac_c'); ig_r=row('i_gap'); ch_r=row('c_hat'); dsr_r=row('DSR_gap');
leg_dir = @(Y) b2c*Y(ig_r,1:end-1)/100;                       % b2_c*i_gap(-1)/100
leg_exp = @(Y) Y(pe_r,2:end);                                 % pac_expectation_pac_c(t)
leg_ec  = @(Y) b0c*(Y(ch_r,1:end-1)-Y(lnc_r,1:end-1));        % b0_c*(c_hat(-1)-ln_c(-1))
leg_dsr = @(Y) aDSR*(Y(dsr_r,2:end)-Y(dsr_r,1:end-1))/100;
cumd = @(f) cumsum(f(YA)-f(YB))*100;
cd_dir=cumd(leg_dir); cd_exp=cumd(leg_exp); cd_ec=cumd(leg_ec); cd_dsr=cumd(leg_dsr);
cd_rest = dC - (cd_dir+cd_exp+cd_ec+cd_dsr);
p('  LEG DECOMPOSITION of the delta (cum pp): direct b2_c | expectation | EC pull | DSR | rest | TOTAL');
for h=[4 8 11]
    p('    %-8s %8.2f %12.2f %9.2f %6.2f %6.2f %8.2f', qlbl{h}, cd_dir(h), cd_exp(h), cd_ec(h), cd_dsr(h), cd_rest(h), dC(h));
end
fclose(fid);
fprintf('\nWROTE %s\n', OUT);

function Y = local_cond(T, R, y0, uT, rho_af, iau_r, epsi_c, pth, n, ne, H)
Y=zeros(n,H+1); Y(:,1)=y0;
for h=2:H+1
    uo=(rho_af^(h-1))*uT; uo(epsi_c)=0;
    base=T(iau_r,:)*Y(:,h-1)+R(iau_r,:)*uo;
    epsi=(pth(h-1)-base)/R(iau_r,epsi_c);
    uv=uo; uv(epsi_c)=epsi; Y(:,h)=T*Y(:,h-1)+R*uv;
end
end
