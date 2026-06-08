% audit_norm.m -- audit the non-monetary shock normalizations in check_bk_var.m's NONMON gate.
% For each shock at its gate target, report the DRIVER variable's response (what economic event the
% target actually is), the cumulative LEVEL change for growth shocks, yhat_au/s_gap, and a crude
% multiplier. Mirrors the eps_q finding (a log-unit gap shock whose target=1.0 was a 100% shock).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
yy0=repmat(ss,3,1);
g1=full(au_pac.dynamic_g1(yy0,zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));
gi=@(v) find(strcmp(M_.endo_names,v),1);
H=400;
irf=@(j,sz) localprop(T,R,n,j,sz,H);

% {shock, gate target, driver var, is-growth-shock (cumulate to a level), label}
S = { 'eps_i',0.25,'i_au',0,'100bp monetary';
      'eps_g',1.0,'dln_g',1,'1pp govt spending growth';
      'eps_pcom',10.0,'dln_pcom',1,'10% commodity price';
      'eps_q',0.01,'yhat_nm',0,'1% output (IS) gap';
      'eps_q_us',0.01,'yhat_us',0,'1% foreign output gap';   % synced to gate (was stale 1.0=100x; eps_q/eps_q_us are log-unit gap shocks)
      'eps_wdr',1.0,'dln_wdr',1,'1pp world demand growth'; };

fprintf('\n================= SHOCK NORMALIZATION AUDIT =================\n');
fprintf('%-9s %6s %5s %5s | %-9s %9s %9s | %8s %8s | %8s\n','shock','target','std','t/std','driver','drv impact','drv level','yhat_au','s_gap','mult');
for s=1:size(S,1)
    sh=S{s,1}; tgt=S{s,2}; dv=S{s,3}; isg=S{s,4};
    j=find(strcmp(M_.exo_names,sh),1); if isempty(j), continue; end
    Y=irf(j,tgt);
    yhat=Y(gi('yhat_au'),:)*100; sg=Y(gi('s_gap'),:)*100;
    [~,yq]=max(abs(yhat)); [~,sq]=max(abs(sg));
    drow=gi(dv); d=Y(drow,:);
    dimp=d(1)*100;                          % driver impact (period 1), in %
    if isg, dlev=cumsum(d)*100; dlev=dlev(end); else, [~,dq]=max(abs(d)); dlev=d(dq)*100; end
    % crude multiplier: yhat_au peak / (driver permanent level change for growth; or driver peak)
    mult = NaN; if abs(dlev)>1e-9, mult=yhat(yq)/dlev; end
    fprintf('%-9s %6.2f %5.2f %5.1f | %-9s %+9.3f %+9.3f | %+8.3f %+8.3f | %+8.2f\n', ...
        sh, tgt, stdv(j), tgt/stdv(j), dv, dimp, dlev, yhat(yq), sg(sq), mult);
end
fprintf('\nNotes: drv impact = driver var period-1 response (%%). drv level = for GROWTH shocks the\n');
fprintf('cumulative (permanent) LEVEL change (%%); for level shocks the driver peak (%%). mult =\n');
fprintf('yhat_au peak / drv level = crude implied multiplier (sane fiscal ~0.5-1.5; >>10 => mis-sized).\n');

function Y=localprop(T,R,n,j,sz,H)
    Y=zeros(n,H); Y(:,1)=R(:,j)*sz; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
