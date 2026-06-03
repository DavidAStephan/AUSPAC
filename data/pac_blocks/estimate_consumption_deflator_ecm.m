%% estimate_consumption_deflator_ecm.m — P-A: AU two-step ECM speed b_ECM_pc for pi_c
%
% The consumption deflator pi_c error-corrects to p_C_star = (1-omega_pc)*pQ + omega_pc*p_M_ne
% (omega_pc=0.23 = FR-BDF Eq 79 import weight). P-A wired this ECM with b_ECM_pc=0.07 (wp1044).
% Here we pin b_ECM_pc on AU data via a two-step Engle-Granger:
%   Step 1: log p_C = c + a_vapq*log p_Q + a_m*log p_M + resid   (cointegration)
%   Step 2: Delta log p_C = b_ECM_pc*(p_C_star(-1) - log p_C(-1)) + AR + Delta p_C_star
% with p_C_star = (1-omega_pc)*log p_Q + omega_pc*log p_M (omega_pc=0.23, model-consistent).
%
% Data: ABS 5206 IPD (abs_5206_ipd.xlsx, Data1): col 7 = Households Final consumption deflator
% (LEVEL), col 39 = GDP deflator (VA price level), col 38 = Imports deflator level, col 1 = dates.
% Output: data/pac_blocks/results_consumption_deflator_ecm.txt

clc;
proj = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(proj,'data','pac_helpers'));
omega_pc = 0.23;

T = readtable(fullfile(proj,'data','abs_rba','abs_5206_ipd.xlsx'), ...
              'Sheet','Data1','VariableNamingRule','preserve');
to_num = @(K) cellfun(@(v) str2double(string(v)), num2cell(string(T{:,K})));
lpC = log(to_num(7));    % HFCE consumption deflator level
lpM = log(to_num(38));   % imports deflator level
lpQ = log(to_num(39));   % GDP/VA deflator level
d   = T{:,1};
if iscell(d), dd=NaT(numel(d),1); for i=1:numel(d), v=d{i}; if isdatetime(v),dd(i)=v; elseif ischar(v)||isstring(v), dd(i)=datetime(v); end; end; d=dd; end
ok = isfinite(lpC)&isfinite(lpM)&isfinite(lpQ)&~isnat(d);
% IPD levels carry pre-1980 rebasing jumps; restrict to the clean modern sample
ok = ok & (d >= datetime(1980,1,1));
d=d(ok); lpC=lpC(ok); lpM=lpM(ok); lpQ=lpQ(ok); Tn=numel(lpC);
fprintf('Consumption-deflator sample: %s .. %s (T=%d)\n', datestr(d(1)), datestr(d(end)), Tn);

%% Step 1: cointegrating regression (free weights, for diagnosis)
X1=[ones(Tn,1), lpQ, lpM]; b1=X1\lpC; resid=lpC-X1*b1;
L=floor(4*(Tn/100)^(2/9)); u=resid; XtX=X1'*X1; S=(X1.*u)'*(X1.*u);
for l=1:L, w=1-l/(L+1); G=(X1(1+l:end,:).*u(1+l:end))'*(X1(1:end-l,:).*u(1:end-l)); S=S+w*(G+G'); end
Vb=(XtX\S)/XtX; se1=sqrt(diag(Vb));
dres=diff(resid); rlag=resid(1:end-1); p=4; Z=rlag; for k=1:p, Z=[Z,[nan(k,1);dres(1:end-k)]]; end
yy=dres; g=all(isfinite([yy,Z]),2); ba=Z(g,:)\yy(g); ea=yy(g)-Z(g,:)*ba;
s2=(ea'*ea)/(sum(g)-size(Z,2)); Va=s2*inv(Z(g,:)'*Z(g,:)); t_eg=ba(1)/sqrt(Va(1,1));

%% Step 2: ECM toward the MODEL target p_C_star = (1-omega_pc)*pQ + omega_pc*pM
pCstar = (1-omega_pc)*lpQ + omega_pc*lpM;
ec = pCstar(1:end-1) - lpC(1:end-1);     % (target - level)
dlpC=diff(lpC); dpCstar=diff(pCstar);
X2=[ones(Tn-1,1), ec, [nan;dlpC(1:end-1)], dpCstar]; y2=dlpC;
g2=all(isfinite([y2,X2]),2); b2=X2(g2,:)\y2(g2); e2=y2(g2)-X2(g2,:)*b2;
s2b=(e2'*e2)/(sum(g2)-size(X2,2)); V2=s2b*inv(X2(g2,:)'*X2(g2,:)); se2=sqrt(diag(V2));
b_ECM_pc=b2(2); t_ecm=b_ECM_pc/se2(2); R2=1-var(e2)/var(y2(g2));

%% report
Lr={};
Lr{end+1}='============ Consumption-deflator two-step ECM (P-A, b_ECM_pc) ============';
Lr{end+1}=sprintf('Sample %s..%s  T=%d  HAC lag=%d  omega_pc=%.2f', datestr(d(1)), datestr(d(end)), Tn, L, omega_pc);
Lr{end+1}='--- Step 1: log p_C = c + a_vapq*log p_Q + a_m*log p_M (free, diagnostic) ---';
Lr{end+1}=sprintf('  a_vapq = %.4f (t=%.2f)   a_m = %.4f (t=%.2f)', b1(2), b1(2)/se1(2), b1(3), b1(3)/se1(3));
Lr{end+1}=sprintf('  Engle-Granger ADF t on resid(-1) = %.3f [cointegrated if < ~-3.4]', t_eg);
Lr{end+1}='--- Step 2: Dlog p_C = b_ECM_pc*(p_C_star(-1)-log p_C(-1)) + AR + Dp_C_star ---';
Lr{end+1}=sprintf('  b_ECM_pc = %.4f (t=%.2f)  [model ECM speed; +(target-level); wp1044 0.07]', b_ECM_pc, t_ecm);
Lr{end+1}=sprintf('  R^2(SR) = %.4f', R2);
Lr{end+1}='--------------------------------------------------------------------------';
if b_ECM_pc>0 && t_ecm>1.6
  Lr{end+1}=sprintf('VERDICT: AU-estimated b_ECM_pc=%.4f (sig, correct sign) -> write back.', b_ECM_pc);
else
  Lr{end+1}=sprintf('VERDICT: weak/insig -> retain wp1044 b_ECM_pc=0.07.');
end
txt=strjoin(Lr,'\n'); fprintf('\n%s\n',txt);
fid=fopen(fullfile(proj,'data','pac_blocks','results_consumption_deflator_ecm.txt'),'w');
fprintf(fid,'%s\n',txt); fclose(fid);
