% forecast_backtest_mh.m -- MULTI-HORIZON recursive pseudo-out-of-sample forecast evaluation.
% Extends forecast_backtest.m (same residual-replay machinery, one Dynare compile) to the paper's
% forecast-evaluation table: horizons h = 1,2,4,8; recursive (expanding-window) forecast origins
% 2015Q1..2023Q4; benchmarks = random walk and AR(1) RE-FIT AT EACH ORIGIN on data through the
% origin (unlike forecast_backtest.m's full-sample AR coefficient); results split FULL sample vs
% EX-COVID (jump-off quarters 2020Q1-2021Q4 excluded). Model forecast = production practice:
% REGIME=0 backward solution, residual-replay jump-off, add-factor decay rho_af=0.5 (run_forecast.m).
% Coefficients of the MODEL are fixed (no per-origin re-estimation), as in the paper; only the
% AR(1) benchmark is recursive. Output: results_forecast_eval_mh.txt.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% --- date axis from estimation_meta.mat (t=1 <-> sample_start quarter) ---
ME=load('estimation_meta.mat'); d0=ME.meta.sample_start;
qidx=@(y,q) (y-year(d0))*4 + (q-quarter(d0)) + 1;   % index of year-y quarter-q
qlab=@(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));
t0set = qidx(2015,1):qidx(2023,4);                  % forecast origins (jump-offs)
covid = qidx(2020,1):qidx(2021,4);                  % COVID jump-offs, excluded in the ex-COVID split
assert(t0set(end)+4<=Tn, 'sample too short for h=4 from the last origin');

% --- single full replay: state after each t and structural add-factor vector at each t ---
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
    yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end
rho_af=0.5; Hset=[1 2 4 8]; Hmax=max(Hset);

% --- evaluation loop ---
vars={'pi_au','yhat_au','i_au','dln_c'}; nv=numel(vars);
kv=cellfun(@(v)find(strcmp(map(:,1),v),1),vars);
dsc=[1 100 4 100];   % display units: pi_au %q/q; yhat_au pp (x100); i_au annualised pp (x4); dln_c %q/q (x100)
uns={'% q/q','pp','ann. pp','% q/q'};
SEm=zeros(nv,Hmax,2); SEr=zeros(nv,Hmax,2); SEa=zeros(nv,Hmax,2); CNT=zeros(nv,Hmax,2);
for o=t0set
    spl=[1, 2*(~ismember(o,covid))]; spl=spl(spl>0);    % 1=full, 2=ex-COVID
    % recursive AR(1) benchmark: re-fit on data 1..o (expanding window), intercept + slope
    aAR=zeros(nv,1); bAR=zeros(nv,1);
    for j=1:nv
        y=D2(kv(j),1:o).'; X=[ones(o-1,1) y(1:end-1)]; bb=X\y(2:end); aAR(j)=bb(1); bAR(j)=bb(2);
    end
    yf=YP(:,o); uvT=UV(:,o); far=D2(kv,o);
    for h=1:Hmax
        if o+h>Tn, break; end
        yf=T*yf + R*(rho_af^h)*uvT;                     % model: add-factor decay forecast
        far=aAR + bAR.*far;                              % AR(1): iterate the recursive fit
        for j=1:nv
            act=D2(kv(j),o+h); em=yf(oi(kv(j)))-act; er=D2(kv(j),o)-act; ea=far(j)-act;
            for s=spl
                SEm(j,h,s)=SEm(j,h,s)+em^2; SEr(j,h,s)=SEr(j,h,s)+er^2;
                SEa(j,h,s)=SEa(j,h,s)+ea^2; CNT(j,h,s)=CNT(j,h,s)+1;
            end
        end
    end
end
RM=sqrt(SEm./max(CNT,1)); RR=sqrt(SEr./max(CNT,1)); RA=sqrt(SEa./max(CNT,1));

% --- report ---
fid=fopen('results_forecast_eval_mh.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('====== AU-PAC MULTI-HORIZON PSEUDO-OUT-OF-SAMPLE FORECAST EVALUATION ======');
p('Recursive (expanding-window) forecasts; origins %s..%s (%d jump-offs); data %s..%s.', ...
  qlab(t0set(1)), qlab(t0set(end)), numel(t0set), qlab(1), qlab(Tn));
p('MODEL = production forecast mode: REGIME=0 backward solution, residual-replay jump-off,');
p('add-factor decay rho=%.2f, fixed coefficients. Benchmarks: random walk (RW) and AR(1) with', rho_af);
p('intercept RE-FIT at each origin on data through the origin. Ratio < 1 = model beats benchmark.');
p('Ex-COVID split drops jump-offs %s-%s (targets may still fall in COVID quarters).', qlab(covid(1)), qlab(covid(end)));
p('');
p('variable  | h | N  | RMSE model | m/RW  | m/AR1 | sample');
p('----------|---|----|------------|-------|-------|----------');
snm={'full','ex-COVID'};
for j=1:nv
    for h=Hset
        for s=1:2
            p('%-9s | %d | %2d | %7.4f    | %5.2f | %5.2f | %s', vars{j}, h, CNT(j,h,s), ...
              RM(j,h,s)*dsc(j), RM(j,h,s)/max(RR(j,h,s),1e-12), RM(j,h,s)/max(RA(j,h,s),1e-12), snm{s});
        end
    end
    p('----------|---|----|------------|-------|-------|----------');
end
p('');
p('RMSE units: pi_au %% q/q; yhat_au pp (x100); i_au annualised pp (x4); dln_c %% q/q (x100).');
nb=0; nt=0; nbA=0;
for j=1:nv, for h=Hset, nt=nt+1; nb=nb+(RM(j,h,1)<RR(j,h,1)); nbA=nbA+(RM(j,h,1)<RA(j,h,1)); end; end
p('SUMMARY (full sample): model beats RW in %d/%d cells, AR(1) in %d/%d cells.', nb, nt, nbA, nt);
p('GDP growth is not among the 10 observables (harness is gap/observable-space); dln_c (consumption');
p('growth) is the observable-space real-activity growth measure reported instead.');
p('===========================================================================');
fclose(fid);
