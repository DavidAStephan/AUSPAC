% diag_nonmon_regime.m -- non-monetary-shock robustness for a regime (peak yhat_au & s_gap).
% Confirms a forward regime (HYBRID) does not blow up for commodity/demand/fiscal/foreign shocks.
% Run: DYN_FLAGS=-DREGIME=N /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch diag_nonmon_regime
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=0'; end
eval(['dynare au_pac.mod ' flags ' nograph nolog']);
n=M_.endo_nbr; ne=M_.exo_nbr; H=120;
use_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));
ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
% economic shock sizes (check_bk_var convention)
shocks={'eps_pcom',10.0,'commodity 10%'; 'eps_q',0.01,'domestic demand 1pp'; ...
        'eps_g',0.01,'govt 1pp'; 'eps_q_us',0.01,'foreign demand 1pp'; 'eps_wdr',0.01,'world demand 1pp'};
fprintf('\n===== NON-MONETARY robustness flags=%s use_irfs=%d =====\n', flags, use_irfs);
fprintf('%-10s %-22s %12s %12s\n','shock','desc','yhat_au peak%','s_gap peak%');
for k=1:size(shocks,1)
    sh=shocks{k,1}; tgt=shocks{k,2}; j=find(strcmp(M_.exo_names,sh),1);
    if isempty(j), fprintf('%-10s (absent)\n',sh); continue; end
    if use_irfs
        gy=[sh '']; % use oo_.irfs scaled to economic target / 1-std
        stdv=sqrt(M_.Sigma_e(j,j)); scl=tgt/stdv;
        fy=['yhat_au_' sh]; fs=['s_gap_' sh];
        yv = isfield(oo_.irfs,fy)*0;
        if isfield(oo_.irfs,fy), yv=oo_.irfs.(fy)(:).'*scl*100; else yv=zeros(1,H); end
        if isfield(oo_.irfs,fs), sv=oo_.irfs.(fs)(:).'*scl*100; else sv=zeros(1,H); end
    else
        Y=zeros(n,H); Y(:,1)=R(:,j)*tgt; for t=2:H, Y(:,t)=T*Y(:,t-1); end
        yv=Y(find(strcmp(M_.endo_names,'yhat_au'),1),:)*100;
        sv=Y(find(strcmp(M_.endo_names,'s_gap'),1),:)*100;
    end
    [~,yq]=max(abs(yv)); [~,sq]=max(abs(sv));
    flag=''; if abs(yv(yq))>2.5 || abs(sv(sq))>6, flag=' <-- BLOW-UP'; end
    fprintf('%-10s %-22s %12.3f %12.3f%s\n', sh, shocks{k,3}, yv(yq), sv(sq), flag);
end
