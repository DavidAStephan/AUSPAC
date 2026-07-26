% w1_kappa_sweep_fwd.m -- SCRATCH (W1 wage-anchor investigation, 2026-07-26).
% Forward-regime (HYBRID / full-MCE) counterfactual: re-solve the decision rule at each
% candidate kappa_w via resol(), report max|eig|, BK count, and the monetary pins.
% Run: DYN_FLAGS="-DREGIME=2" matlab -sd dynare -batch "w1_kappa_sweep_fwd"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
tok = regexp(flags,'REGIME=(\d+)','tokens','once'); regnum = str2double(tok{1});
regname='HYBRID'; if regnum==1, regname='full-MCE'; end
diary(sprintf('w1_kappa_sweep_fwd_R%d_log.txt',regnum)); diary on;
clear oo_ M_ options_;
eval(['dynare au_pac.mod ' flags ' nograph nolog']);

ikw=find(strcmp(M_.param_names,'kappa_w'),1); KW0=M_.params(ikw);
rowf=@(v) find(strcmp(M_.endo_names,v),1); colf=@(s) find(strcmp(M_.exo_names,s),1);
ne=M_.exo_nbr; HP=200; LAMC=0.09800361; ss=oo_.dr.ys;
% band replication (check_bk.m lines 88-101)
pn=M_.param_names; pv_=M_.params;
gp=@(s,d) local_getp(pn,pv_,s,d);
disc=[gp('beta_uip',0.92) gp('kappa_10',0.97) gp('beta_c',0.95) gp('beta_w',0.98)];
band=max(1./disc)*(1+1e-3);
if regnum==1
    b0s=[]; for j=1:numel(pn), if strncmp(pn{j},'b0_',3), b0s(end+1)=pv_(j); end, end %#ok<AGROW>
    b0s=b0s(b0s>0 & b0s<1);
    if ~isempty(b0s), band=max(1./(gp('beta_pac',0.98)*(1-b0s)))*(1+2e-3); else, band=2.06; end
end
fprintf('\n===== %s (REGIME=%d) : eig band <= %.6f =====\n', regname, regnum, band);

X   =[0.3432 0.2591 0.1472 0.0657];
KWs =[351.7  25.91/LAMC 14.72/LAMC 6.57/LAMC];
TAG ={'BASELINE 351.7','X=0.2591 -> 264.38','X=0.1472 -> 150.20','X=0.0657 -> 67.04'};
PINV={'yhat_au','ln_Q','s_gap','u_gap','pi_au','pi_w'}; PX=[1 1 1 1 0 0];

fprintf('%-22s %10s %6s %6s %8s', 'candidate','max|eig|','nexp','nfwd','eig_ok');
fprintf('%11s',PINV{:}); fprintf('%11s\n','CPI_ye_Q4');
for k=1:numel(KWs)
    M_.params(ikw)=KWs(k);
    try
        [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    catch ME
        fprintf('%-22s  RESOL THREW: %s\n', TAG{k}, ME.message); continue;
    end
    if info(1)~=0
        fprintf('%-22s  RESOL FAILED info=%d\n', TAG{k}, info(1)); continue;
    end
    ev=dr.eigval; ev=ev(isfinite(ev));
    me=max(abs(ev)); nexp=sum(abs(ev)>1+1e-6); nfwd=M_.nsfwrd;
    % IRF via simult_ : 100bp eps_i
    ex_=zeros(HP,ne); ex_(1,colf('eps_i'))=0.25;
    y=simult_(M_,options_,ss,dr,ex_,1);
    Y=y(:,2:end)-repmat(ss,1,HP);
    p=nan(1,numel(PINV));
    for i=1:numel(PINV)
        v=Y(rowf(PINV{i}),:)'; if PX(i), v=100*v; end
        [~,q]=max(abs(v)); p(i)=v(q);
    end
    ye=sum(Y(rowf('pi_au'),1:4));
    fprintf('%-22s %10.6f %6d %6d %8d', TAG{k}, me, nexp, nfwd, me<=band);
    fprintf('%11.4f',p); fprintf('%11.4f\n', ye);
end
M_.params(ikw)=KW0;
fprintf('\n### DONE. au_pac.mod NOT modified.\n'); diary off;

function v=local_getp(pn,pv_,s,d)
    i=find(strcmp(pn,s),1); if isempty(i), v=d; else, v=pv_(i); end
end
