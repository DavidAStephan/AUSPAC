% test_yhat_E.m -- could AU-PAC run the ECB-MC gap design (gap = cumulative-demand -
% potential, NO rho_ynm damping)? Two tests:
%   (A) at the live rho_ynm=0.30: extract the DAMPED production gap yhat_au, the PURE
%       expenditure accumulator yhat_E (= the ECB-MC-style gap, au_pac.mod:3010), and the
%       wedge sd_gap. Does yhat_E revert (stationary) or drift? How big is the wedge?
%   (B) at rho_ynm=1.0 (the ECB-MC pure-accumulator design): re-solve and run the gate
%       (max|eig|, IRF magnitude bands, reversion) for the monetary + non-monetary shocks.
%       Does the un-damped gap stay bounded post-cure, or does the blow-up return?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ys=oo_.dr.ys;
pidx=find(strcmp(M_.param_names,'rho_ynm'),1);
vi=@(v) find(strcmp(M_.endo_names,v),1);
stdv=sqrt(diag(M_.Sigma_e)); ji=find(strcmp(M_.exo_names,'eps_i'),1); scM=0.25/stdv(ji);
% shock, label, impulse-target (monetary uses 100bp; non-monetary economic scale)
SH={'eps_i','100bp monetary',NaN; 'eps_g','1pp govt',0.01; 'eps_pcom','10% commodity',10; ...
    'eps_q','1pp AU demand',0.01; 'eps_q_us','1pp foreign',0.01; 'eps_wdr','1pp world',0.01};
H=400; frev=0.10;

solveTR=@(rho) localTR(rho,M_,ys,n,ne,pidx);

fid=fopen('test_yhat_E_report.txt','w'); P=@(varargin) fprintf(fid,varargin{:});

% ---------- (A) the wedge + yhat_E stationarity at rho_ynm=0.30 ----------
[T,R]=solveTR(0.30);
P('================ (A) yhat_au (damped gap) vs yhat_E (pure ECB-MC accumulator), rho_ynm=0.30 ================\n');
P('  yhat_E = cumulative demand (the ECB-MC-style gap); sd_gap = yhat_E - yhat_au (the wedge).\n');
P('  %-16s %12s %12s %12s %14s\n','shock','yhat_au pk','yhat_E pk','yhat_E@Q400','yhat_E revert?');
for k=1:size(SH,1)
  jk=find(strcmp(M_.exo_names,SH{k,1}),1);
  if strcmp(SH{k,1},'eps_i'), x0=R(:,jk)*stdv(jk)*scM; else, x0=R(:,jk)*SH{k,3}; end
  Y=zeros(n,H); Y(:,1)=x0; for t=2:H, Y(:,t)=T*Y(:,t-1); end
  yau=Y(vi('yhat_au'),:)*100; yE=Y(vi('yhat_E'),:)*100;
  [~,qa]=max(abs(yau)); [~,qe]=max(abs(yE));
  rev = abs(yE(end)) < frev*max(abs(yE));
  P('  %-16s %+11.4f %+11.4f %+11.4f %12s   (sd_gap@pk %+.4f)\n', SH{k,2}, yau(qa), yE(qe), yE(end), ...
     tern(rev,'YES','NO-DRIFT'), yE(qa)-yau(qa));
end

% ---------- (B) the ECB-MC design: rho_ynm=1.0 (pure accumulator) ----------
P('\n================ (B) ECB-MC pure-accumulator design: rho_ynm=1.0 vs 0.30 ================\n');
for rho=[0.30 0.95 1.00]
  [T,R]=solveTR(rho); me=max(abs(eig(T)));
  P('\n  --- rho_ynm = %.2f   (max|eig(T)| = %.6f, bounded<=1: %d) ---\n', rho, me, me<=1+1e-6);
  P('  %-16s %12s %12s %10s %8s\n','shock','yhat_au pk','yhat_au@Q400','revert?','in-band?');
  allok=true;
  for k=1:size(SH,1)
    jk=find(strcmp(M_.exo_names,SH{k,1}),1);
    if strcmp(SH{k,1},'eps_i'), x0=R(:,jk)*stdv(jk)*scM; band=2.0; else, x0=R(:,jk)*SH{k,3}; band=2.0; end
    Y=zeros(n,H); Y(:,1)=x0; for t=2:H, Y(:,t)=T*Y(:,t-1); end
    s=Y(vi('yhat_au'),:)*100; [pk,pq]=max(abs(s));
    rev = abs(s(end))<frev*pk; inb = pk<band; allok=allok&&rev&&inb;
    P('  %-16s %+11.4f @Q%-3d %+10.4f %10s %8s\n', SH{k,2}, s(pq), pq, s(end), tern(rev,'YES','DRIFT'), tern(inb,'yes','OUT'));
  end
  P('  >>> rho_ynm=%.2f  bounded&revert&in-band for all shocks: %s\n', rho, tern(allok && me<=1+1e-6,'PASS','FAIL'));
end
fclose(fid); type('test_yhat_E_report.txt');

function [T,R]=localTR(rho,M_,ys,n,ne,pidx)
  pp=M_.params; pp(pidx)=rho;
  g1=full(au_pac.dynamic_g1(repmat(ys,3,1),zeros(1,ne),pp,ys,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1); R=-(J0\Jexo);
end
function o=tern(c,a,b), if c,o=a; else,o=b; end, end
