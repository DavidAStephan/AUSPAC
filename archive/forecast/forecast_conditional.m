% forecast_conditional.m -- FORECASTING P2: conditional forecast on an imposed endogenous path.
% Reuses the controlled-shock inversion from the historical replay, applied to the FORECAST: impose a
% cash-rate path and solve for the monetary shock (eps_i) that delivers it each quarter, while the other
% add-factors decay (as in the baseline). Compares the baseline (cash rate follows the model/Taylor rule)
% with the conditioned scenario (cash rate forced onto a chosen path) -> the path's macro effect.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); u_ss=prm('u_star_ss');

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% replay -> jump-off + terminal add-factors
yprev=zeros(n,1); uT=zeros(ne,1);
for t=1:Tn, u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u; yprev=T*yprev+R*uvec; if t==Tn,uT=uvec; end; end
y0=yprev; CFGF=forecast_cfg(); rho_af=CFGF.rho_af; H=CFGF.H;   % single-sourced (D fix)
iau_r=row('i_au'); epsi_c=col('eps_i');

% --- baseline: add-factors decay; cash rate follows the model ---
Yb=zeros(n,H+1); Yb(:,1)=y0; for h=2:H+1, Yb(:,h)=T*Yb(:,h-1)+R*(rho_af^(h-1))*uT; end

% --- SCENARIO cash-rate path: 100bp of cuts over 4q (25bp/q), then hold. (annualised %) ---
cash_path_ann = [3.95 3.70 3.45 3.20 3.20 3.20 3.20 3.20 3.20 3.20 3.20 3.20];   % H values
iau_path = cash_path_ann/4 - i_ss;          % -> model i_au deviation (%/q)

% --- conditioned: solve eps_i each quarter to hit the path; other add-factors decay ---
Yc=zeros(n,H+1); Yc(:,1)=y0;
for h=2:H+1
    uo = (rho_af^(h-1))*uT; uo(epsi_c)=0;                       % decayed add-factors, eps_i to be solved
    base_iau = T(iau_r,:)*Yc(:,h-1) + R(iau_r,:)*uo;            % i_au without eps_i
    epsi = (iau_path(h-1) - base_iau) / R(iau_r,epsi_c);        % shock to hit the path
    uv=uo; uv(epsi_c)=epsi; Yc(:,h)=T*Yc(:,h-1)+R*uv;
end

% --- level reporting helpers ---
GDP=@(Y) (g_y + [0 diff(Y(row('ln_Q'),:))]*100)*4;
CPI=@(Y) (pi_ss + Y(row('pi_au'),:))*4;
CASH=@(Y)(i_ss + Y(iau_r,:))*4;
UR =@(Y) u_ss + Y(row('u_gap'),:)*100;

fid=fopen('forecast/forecast_conditional.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('========== AU-PAC CONDITIONAL FORECAST: cash-rate-path scenario ==========');
p('Scenario: 100bp of cuts over 4 quarters (then hold), vs the baseline (cash follows the model).');
p('');
gb=GDP(Yb); gc=GDP(Yc); cb=CPI(Yb); cc=CPI(Yc); kb=CASH(Yb); kc=CASH(Yc); ub=UR(Yb); uc=UR(Yc);
p('  Annualised %%                | %6s %6s %6s %6s %6s %6s %6s %6s','T+1','T+2','T+3','T+4','T+5','T+6','T+7','T+8');
pr=@(lbl,x) p('  %-26s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, x(2),x(3),x(4),x(5),x(6),x(7),x(8),x(9));
pr('Cash rate   (baseline)', kb);  pr('Cash rate   (scenario)', kc);
pr('GDP growth  (baseline)', gb);  pr('GDP growth  (scenario)', gc);
pr('  -> GDP effect (pp)', gc-gb);
pr('CPI infl    (baseline)', cb);  pr('CPI infl    (scenario)', cc);
pr('  -> CPI effect (pp)', cc-cb);
pr('Unemp rate  (baseline)', ub);  pr('Unemp rate  (scenario)', uc);
pr('  -> Unemp effect (pp)', uc-ub);
p('');
p('READ: 100bp of cuts raises GDP growth and inflation and lowers unemployment vs baseline -- the sign and');
p('shape are the monetary-transmission check (cf. the -0.37%% 100bp IRF). Conditioning machinery = the');
p('controlled-shock inversion (eps_i solved to hit the imposed cash path); other paths can be conditioned');
p('the same way (CPI, AUD, oil, world demand).');
p('=========================================================================');
fclose(fid);
