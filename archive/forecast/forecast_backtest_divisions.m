% forecast_backtest_divisions.m -- Option 0a satellite value check (I-O linkages scoping 2026-07-23,
% research/blocks/industry/IO_LINKAGES_SCOPING_2026-07-23.md). ADDITIVE file: extends forecast_backtest_industry.m's
% (C6) residual-replay methodology to the three report-only market divisions the 0a satellite adds
% (construction / goods-ex-construction / market services). Same REGIME=0 production mode, same
% 10-observable shock-inversion set (varobs UNCHANGED), same RW/AR(1) benchmarks re-fit each origin,
% same add-factor decay. The division series are NOT in the shock-inversion map -- they are pure,
% un-fitted implications of the aggregate shocks routed through the satellite's fixed I-O division
% rows, i.e. a genuine test of whether the fixed-coefficient attribution earns its keep.
%
% DIVISION ACTUALS: data/division_gva_splits.csv (ABS 5206 Tab 6 SA CVM division GVA aggregated to
% the satellite partition by build_division_gva_splits.m; quarter-END date labels, +2-month shift vs
% the estimation grid -- same reconciliation as C6). Log-differenced to q/q growth, demeaned by its
% own full-sample mean over the estimation window (mirrors C6/forecast_backtest_mh convention).
%
% MODEL SERIES: dln of the satellite division levels ln_q_cst_rep / ln_q_gds_rep / ln_q_svc_rep
% ('diff' kind), alongside dln_qnm_mkt (d/dt ln_q_nm_real, the C6 aggregate-market row) for
% reference. Writes backtest_divisions_report.txt. backtest_industry_report.txt is NOT touched.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
ss_maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'divisions backtest', 'assert', false);

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2));

[T0,R0]=build_TR(M_,ss); B0=R0(oi,ci);

D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
ME=load('estimation_meta.mat'); d0=ME.meta.sample_start;
qidx=@(y,q) (y-year(d0))*4 + (q-quarter(d0)) + 1;
qlab=@(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));

% --- division actuals (quarter-END labels; +2-month shift, same as C6) ---
Gcsv = readtable(fullfile(HERE,'..','data','division_gva_splits.csv'), 'TextType','string');
gdates = datetime(Gcsv.date);
csvdate = @(t) d0 + calquarters(t-1) + calmonths(2);
divcols = {Gcsv.q_construction, Gcsv.q_goods, Gcsv.q_mktsvc, Gcsv.q_market_exag};
divlbl = {'construction','goods','mktsvc','market_exag'};
GD = nan(4, Tn);
for k=1:4
    for t=1:Tn
        l1 = divcols{k}(gdates==csvdate(t-1)); l0 = divcols{k}(gdates==csvdate(t));
        if numel(l1)~=1 || numel(l0)~=1, error('divisions: missing %s level t=%d (%s)', divlbl{k}, t, qlab(t)); end
        GD(k,t) = 100*(log(l0)-log(l1));
    end
    fprintf('%s VA growth: mean %.3f%%, std %.3f%% (q/q, %s-%s, pre-demean)\n', divlbl{k}, mean(GD(k,:)), std(GD(k,:)), qlab(1), qlab(Tn));
    GD(k,:) = (GD(k,:) - mean(GD(k,:)))/100;   % fraction, demeaned (C6 convention)
end

evnames={'yhat_au','dln_qnm_mkt','dln_q_cst','dln_q_gds','dln_q_svc'};
evkind ={'agg','diff','diff','diff','diff'};
evrow  =[row('yhat_au') row('ln_q_nm_real') row('ln_q_cst_rep') row('ln_q_gds_rep') row('ln_q_svc_rep')];
assert(all(~cellfun(@isempty,num2cell(evrow))), 'divisions: satellite vars missing from model');
evdsc  =[100 100 100 100 100];
evunit ={'pp','% q/q','% q/q','% q/q','% q/q'};
nv=numel(evnames);
ACT=zeros(nv,Tn); ACT(1,:)=D2(1,:); ACT(2,:)=GD(4,:); ACT(3,:)=GD(1,:); ACT(4,:)=GD(2,:); ACT(5,:)=GD(3,:);

CFGF=forecast_cfg(); rho_af=CFGF.rho_af; Hset=CFGF.Hset_oos;   % single-sourced (D fix)

[YP0,UV0]=replay(T0,R0,B0,oi,ci,D2,n,ne,Tn);
t0_2015 = qidx(2015,1):qidx(2023,4);
t0_2003 = qidx(2003,1):qidx(2012,4);
[RM_A,RR_A,RA_A,CNT_A]=score_window(T0,R0,YP0,UV0,ACT,evrow,evkind,t0_2015,Hset,rho_af);
[RM_B,RR_B,RA_B,CNT_B]=score_window(T0,R0,YP0,UV0,ACT,evrow,evkind,t0_2003,Hset,rho_af);

fid=fopen('forecast/backtest_divisions_report.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('========== AU-PAC DIVISION-SATELLITE PSEUDO-OUT-OF-SAMPLE BACKTEST (Option 0a) ==========');
p('I-O linkages scoping 2026-07-23: cst/gds/svc division growth (report-only satellite vars, pure');
p('model implications of the 10 aggregate shocks through fixed ABS 5209 division rows) scored vs');
p('ABS 5206 Tab 6 SA CVM division GVA (division_gva_splits.csv). Same replay design as C6.');
p('SS residual check: max|resid|=%.3e (tol 1e-6) -- %s.', ss_maxres, tern(ss_maxres<1e-6,'PASS','FAIL'));
p('');
report_block(fid, p, '(A) 2015Q1-2023Q4', evnames, evunit, evdsc, Hset, RM_A, RR_A, RA_A, CNT_A);
report_block(fid, p, '(B) 2003Q1-2012Q4 (mining boom + GFC)', evnames, evunit, evdsc, Hset, RM_B, RR_B, RA_B, CNT_B);
p('SUMMARY (5 vars, h=1,2,4,8):');
for lbl={'(A) 2015-2023',RM_A,RR_A,RA_A; '(B) 2003-2012',RM_B,RR_B,RA_B}'
    nm=lbl{1}; RMx=lbl{2}; RRx=lbl{3}; RAx=lbl{4};
    nb=0; nbA=0; nt=0;
    for j=1:nv, for h=Hset, nt=nt+1; nb=nb+(RMx(j,h)<RRx(j,h)); nbA=nbA+(RMx(j,h)<RAx(j,h)); end; end
    p('  %-16s model beats RW in %2d/%2d cells, AR(1) in %2d/%2d cells.', nm, nb, nt, nbA, nt);
end
p('==========================================================================================');
fclose(fid);

% ===================== local functions (verbatim C6) =====================
function [T,R]=build_TR(Mstruct,ss)
n=Mstruct.endo_nbr; ne=Mstruct.exo_nbr;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), Mstruct.params, ss, ...
        Mstruct.dynamic_g1_sparse_rowval, Mstruct.dynamic_g1_sparse_colval, Mstruct.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
end

function [YP,UV]=replay(T,R,B,oi,ci,D2,n,ne,Tn)
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
    yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end
end

function [RM,RR,RA,CNT]=score_window(T,R,YP,UV,ACT,evrow,evkind,t0set,Hset,rho_af)
nv=numel(evrow); Hmax=max(Hset);
SEm=zeros(nv,Hmax); SEr=zeros(nv,Hmax); SEa=zeros(nv,Hmax); CNT=zeros(nv,Hmax);
for o=t0set
    aAR=zeros(nv,1); bAR=zeros(nv,1);
    for j=1:nv
        y=ACT(j,1:o).'; X=[ones(o-1,1) y(1:end-1)]; bb=X\y(2:end); aAR(j)=bb(1); bAR(j)=bb(2);
    end
    yf=YP(:,o); uvT=UV(:,o); far=ACT(:,o);
    prevlevel=zeros(nv,1);
    for j=1:nv, if strcmp(evkind{j},'diff'), prevlevel(j)=yf(evrow(j)); end; end
    for h=1:Hmax
        if o+h>numel(ACT(1,:)), break; end
        yf=T*yf + R*(rho_af^h)*uvT;
        far=aAR + bAR.*far;
        for j=1:nv
            switch evkind{j}
                case 'diff'
                    fm=yf(evrow(j))-prevlevel(j); prevlevel(j)=yf(evrow(j));
                otherwise
                    fm=yf(evrow(j));
            end
            act=ACT(j,o+h); fr=ACT(j,o); fa=far(j);
            SEm(j,h)=SEm(j,h)+(fm-act)^2; SEr(j,h)=SEr(j,h)+(fr-act)^2; SEa(j,h)=SEa(j,h)+(fa-act)^2;
            CNT(j,h)=CNT(j,h)+1;
        end
    end
end
RM=sqrt(SEm./max(CNT,1)); RR=sqrt(SEr./max(CNT,1)); RA=sqrt(SEa./max(CNT,1));
end

function report_block(fid, p, title, evnames, evunit, evdsc, Hset, RM, RR, RA, CNT)
p('===== %s =====', title);
p('variable     | h | N  | RMSE model | m/RW  | m/AR1 | unit');
p('-------------|---|----|------------|-------|-------|----------');
for j=1:numel(evnames)
    for h=Hset
        p('%-12s | %d | %2d | %7.4f    | %5.2f | %5.2f | %s', evnames{j}, h, CNT(j,h), ...
          RM(j,h)*evdsc(j), RM(j,h)/max(RR(j,h),1e-12), RM(j,h)/max(RA(j,h),1e-12), evunit{j});
    end
    p('-------------|---|----|------------|-------|-------|----------');
end
p('');
end

function s=tern(c,a,b)
if c, s=a; else, s=b; end
end
