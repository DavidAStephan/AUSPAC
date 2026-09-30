% forecast_backtest.m -- FORECASTING P4: recursive pseudo-real-time backtest.
% At each historical origin t0, replay history through t0 -> jump-off, forecast 1..H q ahead (add-factor
% decay), and score vs the realised data. Compares the residual-replay MODEL forecast to two naive
% benchmarks (random walk; fixed-coef AR(1)) by horizon, and reports the realised forecast-error std
% (the empirical fan-chart calibration target). Fixed coefficients (model + AR), as in the paper.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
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
rho_af=forecast_cfg().rho_af; H=8;   % single-sourced (D fix)

% fixed-coef AR(1) per observable (demeaned -> a~=0): b_k from full sample
bAR=zeros(no,1); for k=1:no, y=D2(k,:).'; bAR(k)=y(1:end-1)\y(2:end); end

% recursive backtest over the last NW origins
NW=32; t0set = (Tn-NW):(Tn-1);
SEm=zeros(no,H); SEr=zeros(no,H); SEa=zeros(no,H); cnt=zeros(no,H);
Em=cell(no,H);   % collect model errors for empirical std
for o=1:numel(t0set)
    t0=t0set(o);
    % replay through t0 -> jump-off
    yp=zeros(n,1);
    for t=1:t0, u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; uvT=uv; yp=T*yp+R*uv; end
    % forecast H q with add-factor decay
    yf=yp; for h=1:H
        if t0+h>Tn, break; end
        yf=T*yf + R*(rho_af^h)*uvT;
        for k=1:no
            fm=yf(oi(k)); fr=D2(k,t0); fa=bAR(k)^h*D2(k,t0); act=D2(k,t0+h);
            SEm(k,h)=SEm(k,h)+(fm-act)^2; SEr(k,h)=SEr(k,h)+(fr-act)^2; SEa(k,h)=SEa(k,h)+(fa-act)^2;
            cnt(k,h)=cnt(k,h)+1; Em{k,h}(end+1)=fm-act;
        end
    end
end
RM=sqrt(SEm./max(cnt,1)); RR=sqrt(SEr./max(cnt,1)); RA=sqrt(SEa./max(cnt,1));

fid=fopen('forecast/forecast_backtest.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('========== AU-PAC RECURSIVE PSEUDO-REAL-TIME BACKTEST (P4) ==========');
p('%d origins (last ~%d y), H=%d; fixed coeffs; RMSE in model units (frac x1). Ratio<1 = MODEL beats benchmark.', NW, round(NW/4), H);
sc=@(k) 1+99*map{k,3};   % display scale: fraction-class x100, percent-class x1 (ratios are unit-free)
disp_k = {'yhat_au','pi_au','i_au','pi_w','dln_c','dln_ib'};
for kk=1:numel(disp_k)
    k=find(strcmp(map(:,1),disp_k{kk}),1);
    p('');
    p('  %-10s  RMSE & skill (model/RW, model/AR) by horizon:', disp_k{kk});
    p('    %-6s | %8s %8s %8s | %8s %8s', 'h','MODEL','RW','AR(1)','m/RW','m/AR');
    for h=[1 2 4 8]
        p('    %-6d | %8.4f %8.4f %8.4f | %8.2f %8.2f', h, RM(k,h)*sc(k), RR(k,h)*sc(k), RA(k,h)*sc(k), RM(k,h)/max(RR(k,h),1e-12), RM(k,h)/max(RA(k,h),1e-12));
    end
end
% empirical forecast-error std (fan calibration target) for the headline real/price vars
p('');
p('  EMPIRICAL forecast-error std by horizon (fan-chart calibration target, model units x100):');
p('    %-10s | %8s %8s %8s %8s', 'var','h=1','h=2','h=4','h=8');
for nm={'yhat_au','pi_au','dln_c','i_au'}
    k=find(strcmp(map(:,1),nm{1}),1);
    s=@(h) std(Em{k,h})*sc(k);
    p('    %-10s | %8.4f %8.4f %8.4f %8.4f', nm{1}, s(1),s(2),s(4),s(8));
end
% headline skill summary
nbeat=0; ntot=0;
for kk=1:numel(disp_k), k=find(strcmp(map(:,1),disp_k{kk}),1); for h=[1 2 4 8], ntot=ntot+1; nbeat=nbeat+(RM(k,h)<RR(k,h)); end; end
p('');
p('SUMMARY: MODEL beats random-walk in %d of %d (variable x horizon) cells. The empirical error std above is', nbeat, ntot);
p('the honest fan-chart width; compare to the Gaussian-Sigma_e density (forecast_density.txt) to calibrate.');
p('====================================================================');
fclose(fid);
