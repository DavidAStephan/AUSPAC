% diag_resonance.m — WHY does the monetary shock stay sane while demand/commodity blow up?
% Modal decomposition of the backward transition T = -J0\Jm1 (REGIME=0).
% IRF: yhat_au(t) = sum_m V(iy,m) * d(m)^(t-1) * (W(m,:)*R(:,j)*size_j),  W=inv(V).
% For each shock (at ECONOMIC normalisation) report the dominant modes and how much each shock
% projects onto the slow/resonant near-unit-root mode that drives the blow-up.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
yy0=repmat(ss,3,1); x0=zeros(1,ne);
g1=full(au_pac.dynamic_g1(yy0,x0,M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));
iy=find(strcmp(M_.endo_names,'yhat_au'),1); is=find(strcmp(M_.endo_names,'s_gap'),1);

[V,D]=eig(T); d=diag(D); W=V\eye(n);
% modal participation in yhat_au and s_gap
py=(V(iy,:).').*(W*ones(n,1))*0;  % placeholder

% shocks at economic normalisation: {name, size}
sh={'eps_i',0.25;'eps_g',1.0;'eps_pcom',10.0;'eps_q',1.0;'eps_q_us',1.0;'eps_wdr',1.0};

fprintf('\n===== TOP 12 |eigenvalues| of T (the slow modes) =====\n');
[~,ord]=sort(abs(d),'descend');
for k=1:12, m=ord(k); fprintf('  mode %3d: |eig|=%.6f  eig=%+.4f%+.4fi  |V_yhat_au|=%.4f  |V_s_gap|=%.4f\n', m, abs(d(m)), real(d(m)), imag(d(m)), abs(V(iy,m)), abs(V(is,m))); end

fprintf('\n===== per-shock: peak yhat_au & s_gap (economic) + DOMINANT mode driving yhat_au peak =====\n');
H=400;
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); sz=sh{s,2};
    if isempty(j), fprintf('  %-9s absent\n',sh{s,1}); continue; end
    y1=R(:,j)*sz;
    % modal coeffs for yhat_au: a_m = V(iy,m)*(W(m,:)*y1)
    proj=W*y1;                       % W(m,:)*y1
    aY = (V(iy,:).').*proj;          % per-mode complex contribution to yhat_au(t) at t: aY(m)*d(m)^(t-1)
    aS = (V(is,:).').*proj;
    % build IRFs from modal sum (sanity == T-propagation)
    tt=0:H-1; Dp=d(:).^tt;           % n x H
    yhat=real(sum(aY.*Dp,1))*100; sgap=real(sum(aS.*Dp,1))*100;
    [yp,yq]=max(abs(yhat)); [sp,sq]=max(abs(sgap));
    % rank modes by |contribution to the yhat_au PEAK|: |aY(m)*d(m)^(yq-1)|
    contribY=abs(aY.*(d(:).^(yq-1)));
    [~,om]=sort(contribY,'descend');
    fprintf('\n  %-9s(x%4.1f): yhat_au peak %+8.3f%%@Q%-3d ; s_gap peak %+8.3f%%@Q%-3d\n', sh{s,1}, sz, yhat(yq), yq, sgap(sq), sq);
    fprintf('     top yhat_au-peak modes: ');
    for kk=1:4, m=om(kk); fprintf('[|eig|=%.4f c=%+.2f%%] ', abs(d(m)), real(aY(m)*d(m)^(yq-1))*100); end
    fprintf('\n');
end

fprintf('\n===== KEY QUESTION: does each shock EXCITE the slowest real mode? (|proj onto top-3 slow modes|) =====\n');
slow=ord(1:6);
fprintf('  %-9s', 'shock'); for k=1:6, fprintf(' |eig=%.4f|', abs(d(slow(k)))); end; fprintf('\n');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    proj=W*(R(:,j)*sh{s,2});
    fprintf('  %-9s', sh{s,1});
    for k=1:6, m=slow(k); fprintf('  %8.4f', abs(V(iy,m)*proj(m))*100); end  % contribution to yhat_au via that mode (impact)
    fprintf('\n');
end
fprintf('\n(numbers = |V_yhat_au(mode) * (W(mode,:)*R*size)| *100 = that mode''s contribution to the yhat_au IRF, in %%)\n');
