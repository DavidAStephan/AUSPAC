% forecast_baseline.m -- FORECASTING P1: usable unconditional baseline (historical replay + add-factor
% decay + level reporting). Builds on forecast_histreplay.m (removed in the 2026-07-27 cleanup;
% recover with `git checkout <pre-cleanup-rev> -- archive/forecast_histreplay.m` if needed):
%   1. replay history (drive the 10 observables to data via 10 controlling shocks) -> consistent jump-off
%      and the terminal add-factors u_T;
%   2. forecast with add-factors DECAYED (u_{T+h} = rho_af^h * u_T) instead of snapped to 0 -> smooth glide
%      from the data-tracked path to the model's unconditional path (the standard add-factor treatment);
%   3. level-report the headline series in ANNUALISED % (the way a forecaster reads them):
%      GDP growth, CPI inflation, cash rate, 10y yield, unemployment rate, wage growth.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'forecast_baseline');   % C5: fatal -- a forecast off a broken SS is silent-breakage risk
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
n2=n; Jm1=g1(:,1:n2); J0=g1(:,n2+1:2*n2); Jexo=g1(:,3*n2+1:3*n2+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); g_prod=prm('g_prod'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); u_ss=prm('u_star_ss');

% --- observed -> controlling-shock map (units: frac=/100 to model units) ---
map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% --- 1. replay history -> jump-off y0 + terminal add-factors uT ---
yprev=zeros(n,1); uT=zeros(ne,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec; if t==Tn, uT=uvec; end
end
y0=yprev;

% --- 2. forecast with add-factor decay ---
CFGF=forecast_cfg(); rho_af=CFGF.rho_af; H=CFGF.H;   % single-sourced (D fix)
Yf=zeros(n,H+1); Yf(:,1)=y0;
for h=2:H+1, Yf(:,h)=T*Yf(:,h-1) + R*(rho_af^(h-1))*uT; end
gp=@(v) Yf(row(v),:);

% --- 3. level reporting (annualised %) ---
gdp_g  = (g_y + [0 diff(gp('ln_Q'))]*100)*4;       % real GDP growth, q/q ann
cpi    = (pi_ss + gp('pi_au'))*4;                  % CPI inflation ann
wage   = (pi_ss + g_prod + gp('pi_w'))*4;          % wage growth ann (infl + productivity anchor)
cash   = (i_ss + gp('i_au'))*4;                    % cash rate ann
y10    = (i_ss + tp_ss + gp('i_10y'))*4;           % 10y yield ann
urate  = u_ss + gp('u_gap')*100;                   % unemployment rate (u* + gap, gap is fraction->pp)
if ~isempty(row('u_star_gap')), urate = urate + gp('u_star_gap')*100; end

fid=fopen('forecast/forecast_baseline.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('================= AU-PAC UNCONDITIONAL BASELINE FORECAST =================');
p('jump-off = latest common quarter (~2024Q4 after the dln_c/dln_ib re-point to measured ABS); REGIME=0 (VAR); add-factor decay rho=%.2f; H=%d q.', rho_af, H);
p('Anchors: trend GDP %.1f%%, CPI %.1f%%, neutral cash %.2f%%, 10y %.2f%%, NAIRU %.1f%% (all annualised).', ...
   g_y*4, pi_ss*4, i_ss*4, (i_ss+tp_ss)*4, u_ss);
p('');
p('  Annualised %%        | %6s %6s %6s %6s %6s %6s %6s %6s', 'T+1','T+2','T+3','T+4','T+5','T+6','T+7','T+8');
prnt=@(lbl,x) p('  %-18s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, x(2),x(3),x(4),x(5),x(6),x(7),x(8),x(9));
prnt('Real GDP growth', gdp_g);
prnt('CPI inflation', cpi);
prnt('Wage growth', wage);
prnt('Unemployment rate', urate);
prnt('Cash rate', cash);
prnt('10y yield', y10);
p('');
yga = gp('yhat_au')*100;
p('  Output gap (%%, level): jump %.2f -> T+4 %.2f -> T+8 %.2f  (closes to 0)', yga(1), yga(5), yga(9));
p('  Convergence check @T+8: GDP %.2f->%.1f, CPI %.2f->%.1f, cash %.2f->%.2f (-> anchors).', gdp_g(9),g_y*4, cpi(9),pi_ss*4, cash(9),i_ss*4);
p('=========================================================================');
fclose(fid);
