% forecast_histreplay.m -- FORECASTING P1: historical-database residual-replay jump-off (MARTIN/FR-BDF way).
% A jump-off must be a MODEL-CONSISTENT (on-manifold) state, else projection explodes (forecast_jumpoff_test.txt).
% A state REACHED by running the recursion forward from SS=0 is on-manifold by construction. So:
%   - replay history: at each t, choose 10 controlling shocks so the 10 observed vars hit their data,
%     stepping y_t = T*y_{t-1} + R(:,ctrl)*u_t  (the per-equation add-factors = the controlled shocks);
%   - the terminal state y_T is a consistent jump-off;
%   - forecast: continue with u=0 (add-factors held at 0) -> should be STABLE (gaps revert, levels drift @trend).
% Reports the replay fit, the jump-off unobserved-state magnitudes (now bounded?), and the projection.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

% --- observed var -> controlling shock map (+ units class: frac=/100 to model units, pct=x1) ---
map = {'yhat_au','eps_q',1; 'pi_au','eps_pi',0; 'i_au','eps_i',0; 'yhat_us','eps_q_us',1; ...
       'pi_us','eps_pi_us',0; 'pi_w','eps_w',0; 'dln_c','eps_c',1; 'dln_ib','eps_ib_nm',1; ...
       'i_10y','eps_10y',0; 'dy_bar_gap','eps_dy_bar',1};
no = size(map,1);
oi = cellfun(@(v) row(v), map(:,1));        % observed rows
ci = cellfun(@(s) col(s), map(:,2));        % controlling shock cols

% --- data targets in MODEL units (frac /100) ---
D = load('estimation_data.mat'); Tn = numel(D.yhat_au);
D2 = zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% --- controllability: R(obs,ctrl) must be invertible (each shock moves its target contemporaneously) ---
B = R(oi,ci); cnd = cond(B);

fid=fopen('forecast_histreplay.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('============ HISTORICAL RESIDUAL-REPLAY JUMP-OFF (P1) ============');
p('controllability: cond(R(obs,ctrl)) = %.3e  [invertible iff finite/not-huge].', cnd);

% --- replay: forward recursion from SS=0, solving controlled shocks to hit data each step ---
Y=zeros(n,Tn); yprev=zeros(n,1); U=zeros(no,Tn);
for t=1:Tn
    rhs = D2(:,t) - T(oi,:)*yprev;          % target minus the no-shock contemporaneous forecast
    u = B \ rhs;                            % 10 controlled shocks
    uvec = zeros(ne,1); uvec(ci)=u;
    yt = T*yprev + R*uvec;
    Y(:,t)=yt; U(:,t)=u; yprev=yt;
end
% replay fit (should be ~0 by construction)
fit = zeros(no,1); for k=1:no, fit(k)=max(abs(Y(oi(k),:)-D2(k,:))); end
p('replay fit: max|model-data| over the 10 observables = %.2e  [~0 by construction].', max(fit));

% --- jump-off + magnitudes of the previously-inflating UNOBSERVED states (now bounded?) ---
y0 = Y(:,end);
p('');
p('JUMP-OFF unobserved-state magnitudes (were O(1e2-1e5) under the smoother):');
for v={'s_gap','u_gap','pcom_gap','ph_gap','wealth_gap','nfa_gdp','prop_H_real_gap'}
    r=row(v{1}); sc=1+99*~(startsWith(v{1},'pi')||startsWith(v{1},'i_'));
    p('   %-16s jump@T=%10.4f   (replay std=%9.4f)', v{1}, y0(r)*sc, std(Y(r,:))*sc);
end

% --- forecast: project from the consistent jump-off, add-factors held at 0 ---
g_y=M_.params(strcmp(M_.param_names,'g_y')); H=16;
Yf=zeros(n,H+1); Yf(:,1)=y0; for h=2:H+1, Yf(:,h)=T*Yf(:,h-1); end
dsc=@(v) Yf(row(v),:)*(1+99*~(startsWith(v,'pi')||startsWith(v,'i_')));
p('');
p('UNCONDITIONAL FORECAST from the consistent jump-off (H=%d):',H);
p('   %-10s %9s | %8s %8s %8s %8s %8s revert?','var','jump@T','T+1','T+2','T+4','T+8','T+16');
hv={'yhat_au','pi_au','i_au','pi_w','dln_c','dln_ib','s_gap','u_gap'};
for k=1:numel(hv)
    x=dsc(hv{k}); mx=max(abs(x)); rv=abs(x(end))<0.5*mx+1e-9; rc='N'; if rv,rc='Y'; end
    p('   %-10s %9.4f | %8.4f %8.4f %8.4f %8.4f %8.4f %s', hv{k}, x(1),x(2),x(3),x(5),x(9),x(17), rc);
end
lq=Yf(row('ln_Q'),:); gq=(g_y+[0 diff(lq)]*100)*4;
p('   real-GDP growth ann: T+1 %.2f  T+4 %.2f  T+8 %.2f  T+16 %.2f   [trend %.2f]', gq(2),gq(5),gq(9),gq(17), g_y*4);
mxy=max(abs(dsc('yhat_au')));
vd='FAIL-EXPLODE'; if mxy<5, vd='STABLE'; end
p('');
p('VERDICT: replay fit ~0 = %d ; jump-off bounded = %d ; forecast %s (max|yhat|=%.2f)', max(fit)<1e-6, all(abs(y0)<50), vd, mxy);
p('=================================================================');
fclose(fid);
