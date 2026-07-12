% repin_irf.m -- regenerate the IRF numbers the paper flagged [GT?] (2026-07-09).
% Matches the check_bk_var convention: monetary eps_i scaled to 0.25 (100bp annualised = 25bp/q);
% non-monetary at policy size (eps_pcom=10% commodity, eps_q_us=1pp foreign demand) via target/sigma.
% REGIME=0 (production VAR) is exact from the backward state-space (T,R); HYBRID/MCE ln_Q troughs use
% stoch_simul oo_.irfs (proper forward solution).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
fid=fopen('CURRENT_IRF_PINS.txt','w');
pp=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
pp('CURRENT IRF PINS (2026-07-09) -- regenerated for the paper [GT?] re-pin');
pp('convention: 100bp eps_i = 0.25/sigma ; eps_pcom=10%% ; eps_q_us=1pp (=0.01) ; horizons in quarters.');

% ---- REGIME=0 production VAR: exact backward state-space ----
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'repin_irf(R0)');   % C5: fatal -- don't re-pin the paper's [GT?] numbers off a broken SS
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
sig=@(s) sqrt(M_.Sigma_e(col(s),col(s)));
H=200;
% unit-shock IRF path (shock size 1.0 at t=1), any var v to shock s
function y=irfpath(T,R,rv,cs,H)
    y=zeros(H,1); x=R(:,cs); y(1)=x(rv);
    for h=2:H, x=T*x; y(h)=x(rv); end
end
path=@(v,s,tgt) tgt*irfpath(T,R,row(v),col(s),H);   % scaled to target shock size
pk =@(y) deal(y(find(abs(y)==max(abs(y)),1)), find(abs(y)==max(abs(y)),1));   % peak(abs), quarter
% window trough (signed extreme) over q in [a,b]
wtr=@(y,a,b) deal(min(y(a:b)), a-1+find(y(a:b)==min(y(a:b)),1));

pp('\n== REGIME=0 (production VAR) ==');
% -- 100bp monetary eps_i --
ti=0.25;
[yv,yq]=pk(path('yhat_au','eps_i',ti));   pp('100bp eps_i: yhat_au peak %+.3f%% @Q%d', 100*yv, yq);
[lv,lq]=pk(path('ln_Q','eps_i',ti));       pp('100bp eps_i: ln_Q  peak %+.3f%% @Q%d', 100*lv, lq);
i10=path('i_10y','eps_i',ti);              [i10p,i10pq]=pk(i10);
pp('100bp eps_i: i_10y peak %+.3f @Q%d ; i_10y @Q15 %+.3f ; @Q40 %+.3f', i10p, i10pq, i10(15), i10(40));
if ~isempty(row('d2y_gap')), d=path('d2y_gap','eps_i',ti); [dp,dq]=pk(d); pp('100bp eps_i: d2y_gap peak %+.3f%% @Q%d', 100*dp, dq); end
% -- 10%% commodity eps_pcom --
tc=10.0;
yc=path('yhat_au','eps_pcom',tc); [ycpk,ycpq]=pk(yc); [ycdip,ycdq]=wtr(yc,2,20);
pp('10%% eps_pcom: yhat_au peak %+.3f%% @Q%d ; EARLY dip %+.3f%% @Q%d', 100*ycpk,ycpq, 100*ycdip,ycdq);
[qcv,qcq]=pk(path('ln_Q','eps_pcom',tc)); pp('10%% eps_pcom: ln_Q peak %+.3f%% @Q%d', 100*qcv,qcq);
for v={'prop_H_real_gap','ph_gap','wealth_gap','s_gap'}   % fraction-class: x100 -> %
    if ~isempty(row(v{1})), [vv,vq]=pk(path(v{1},'eps_pcom',tc)); pp('10%% eps_pcom: %-16s peak %+.3f%% @Q%d', v{1}, 100*vv, vq); end
end
% pi_au is PERCENT-class (%/quarter) -- shock-scale only, NO x100 (two-class units doctrine;
% the pre-2026-07-12 pin printed +11.163% here, a x100 display bug -- true value ~+0.112 %/q).
if ~isempty(row('pi_au')), [vv,vq]=pk(path('pi_au','eps_pcom',tc)); pp('10%% eps_pcom: %-16s peak %+.3f %%/q @Q%d', 'pi_au', vv, vq); end
% -- 1pp foreign demand eps_q_us --
tf=0.01;
[fv,fq]=pk(path('ln_Q','eps_q_us',tf)); pp('1pp eps_q_us: ln_Q peak %+.3f%% @Q%d', 100*fv, fq);
[fyv,fyq]=pk(path('yhat_au','eps_q_us',tf)); pp('1pp eps_q_us: yhat_au peak %+.3f%% @Q%d', 100*fyv, fyq);

% ---- HYBRID / full-MCE monetary ln_Q trough (forward solution via oo_.irfs) ----
for reg=[2 1]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', reg));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('repin_irf(R%d)', reg));   % C5: fatal
    s=0.25/sqrt(M_.Sigma_e(find(strcmp(M_.exo_names,'eps_i')),find(strcmp(M_.exo_names,'eps_i'))));
    lq=s*oo_.irfs.ln_Q_eps_i(:); yh=s*oo_.irfs.yhat_au_eps_i(:);
    [lqm,lqi]=min(lq); [yhm,yhi]=min(yh);
    % nm{reg+1}: index 2 = REGIME=1, index 3 = REGIME=2. The pre-2026-07-12 cell had the two
    % labels SWAPPED (HYBRID numbers printed under the full-MCE header and vice versa) -- caught
    % by cross-checking against the eigenvalue-signed check_bk_report_regime{1,2}.txt (n_exp=11
    % is unambiguously full-MCE). True ordering: HYBRID deeper/slower (ln_Q -0.451 @Q18) than
    % full-MCE (-0.433 @Q8) -- forward-looking real side sees through the temporary shock,
    % matching FR-BDF wp736 Fig 6.2.2's regime ordering.
    nm={'','full-MCE (REGIME=1)','HYBRID (REGIME=2)'};
    pp('\n== %s monetary ==', nm{reg+1});
    pp('100bp eps_i: ln_Q deep trough %+.4f%% @Q%d ; yhat_au trough %+.4f%% @Q%d', 100*lqm,lqi, 100*yhm,yhi);
end
fclose(fid);
fprintf('\nwrote CURRENT_IRF_PINS.txt\n');
