% p1_longrate_decomp.m -- P1 of research/comparators/ecb_shock_comparison_2026-08-18: WHY does the
% REGIME=0 10y rise only +5.8bp (annualised, peak Q21) on a 100bp eps_i, against the AU
% event-study band of +20..40bp and ECB-BASE's backward +24.5bp hump @Q4?
%
% Decomposition (exact, identity-checked):
%   i_10y = pv_i + tp + cp_gap + eps_10y  -  chi_i10y_u*(100*u_gap(-1)) - chi_i10y_pv*(100*pv_u_gap)
% with chi_i10y_u = 0, chi_i10y_pv = 1.00 at this vintage.
%
% Counterfactual: the MODEL-CONSISTENT expectations-hypothesis console on the live rate path,
%   pv_eh(t) = (1-k10) * e_iau' * (I - k10*T)^(-1) * X(t)      (closed form; T stable, BK-pass)
% i.e. what the 10y EH leg would be if markets priced the actual backward-model cash path at
% the kappa_10 = 0.97 duration -- the ECB-BASE architecture, where VAR expectations for the
% long rate carry the estimated (high) persistence of the actual rule.
%
% Also: per-state contributions of the pv_i belief h-vector (coefficients restated from
% au_pac.mod:2738 and SELF-CHECKED against the compiled pv_i row -- residual printed, fatal
% if > 1e-8, so a stale restatement cannot report silently).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_alignment_2026-08-18';
fid = fopen(fullfile(outdir,'p1_longrate_decomp.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'p1_longrate_decomp');
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));

H=60; ti=0.25;                             % 100bp = 0.25 %/q
X=zeros(n,H); X(:,1)=R(:,col('eps_i'))*ti;
for t=2:H, X(:,t)=T*X(:,t-1); end
P=@(v) X(row(v),:)';                       % IRF path of endo v (deviation units)

k10 = prm('kappa_10'); chiu = prm('chi_i10y_u'); chipv = prm('chi_i10y_pv');
pp('P1 long-rate decomposition, REGIME=0, 100bp eps_i.  kappa_10=%.4f  chi_i10y_u=%.4f  chi_i10y_pv=%.4f', k10, chiu, chipv);
pp('All rates ANNUALISED pp (%%/q x4). Horizon %dq.', H);

i10   = P('i_10y'); ieh = P('i_10y_eh'); pvi = P('pv_i'); tpv = P('tp'); cpg = P('cp_gap');
ugap  = P('u_gap'); pvu = P('pv_u_gap'); iau = P('i_au');
ug_l  = [0; ugap(1:end-1)];                % u_gap(-1)
prem_u  = -chiu *100*ug_l;
prem_pv = -chipv*100*pvu;
recon = pvi + tpv + cpg + prem_u + prem_pv;
pp('identity residual max |i_10y - recon| = %.3e  (must be ~0)', max(abs(i10-recon)));

% model-consistent EH console on the live cash path (closed form)
eiau = zeros(1,n); eiau(row('i_au')) = 1;
w = eiau / (eye(n) - k10*T);               % row vector: e' (I-k10 T)^{-1}
pveh = (1-k10) * (w * X)';                 % EH PV of expected future i_au deviations

pp('');
pp('   Q    i_10y     pv_i    -prem_pv    tp     cp_gap  |  i_au    u_gap(pp)  pv_i_EH(cons)');
for q=[1 2 3 4 6 8 12 16 20 24 32 40]
    pp(' %3d  %+8.4f %+8.4f %+8.4f %+8.4f %+8.4f | %+7.4f  %+8.4f   %+8.4f', ...
       q, 4*i10(q), 4*pvi(q), 4*prem_pv(q), 4*tpv(q), 4*cpg(q), 4*iau(q), 100*ugap(q), 4*pveh(q));
end

% counterfactual 10y paths
cf1 = pvi  + tpv + cpg + prem_pv;   % actual (= i_10y)
cf2 = pveh + tpv + cpg + prem_pv;   % EH console swap, premium kept
cf3 = pvi  + tpv + cpg;             % premium off
cf4 = pveh + tpv + cpg;             % EH console + premium off
pp('');
pp('counterfactual i_10y (annualised pp): peak(|.|) and quarters 1/4/8/20');
lab={'actual (belief pv_i + premium)','EH-console pv_i + premium','belief pv_i, premium OFF','EH-console pv_i, premium OFF'};
cfs={cf1,cf2,cf3,cf4};
for k=1:4
    y=4*cfs{k}; [~,q]=max(abs(y));
    pp('  %-34s peak %+8.4f @Q%-3d  Q1 %+8.4f  Q4 %+8.4f  Q8 %+8.4f  Q20 %+8.4f', lab{k}, y(q), q, y(1), y(4), y(8), y(20));
end
pp('  AU event-study band: +0.20..+0.40 annualised. ECB-BASE backward: +0.245 hump @Q4.');

% ---- pv_i per-state contributions (h-vector restated from au_pac.mod:2738; self-checked) ----
% 2026-08-18 SECOND RUN: coefficients updated to the post-a1_i=0.93 regen literal
% (au_pac.mod pv_i VAR branch; self-check below still fatal on any restatement drift).
HV = { ...
 'b_g_gap',        +0.177891859335; ...
 'b_s_gap',        +0.002505702687; ...
 'b_s_gap_lag',    -0.020734689733; ...
 'b_yhat_nm',      +1.258153797893; ...
 'b_q_m_gap',      +0.031215651051; ...
 'b_yhat_nmk_gap', +0.036878883423; ...
 'b_yhat_dw_gap',  +0.090094874169; ...
 'b_i_gap',        +0.209125069954; ...
 'b_pi_au_gap',    +0.016299291403; ...
 'b_u_gap',        -4.472935019122; ...
 'b_yhat_us',      +0.119101239541; ...
 'ibar',           +1.000000000000 };
extra = { 'piQ', -0.000018017450; 'pi_m', +0.000389361909; 'dln_pcom', +0.000120916898 };
pp('');
pp('pv_i per-state contributions (annualised pp; coeff x state(-1)); states with |peak contrib| > 0.001:');
tot = zeros(H,1);
pp('   %-16s %10s | contribution @Q4 @Q8 @Q20 (peak @Q)','state','coeff');
for k=1:size(HV,1)
    r = row(HV{k,1}); if isempty(r), pp('   %-16s MISSING', HV{k,1}); continue; end
    sp = [0; X(r,1:end-1)'];                 % state(-1) path
    c  = HV{k,2}*sp; tot = tot + c;
    y  = 4*c; [pkv,pkq]=max(abs(y));
    if pkv > 0.001
        pp('   %-16s %+10.4f |  %+8.4f %+8.4f %+8.4f   (%+8.4f @Q%d)', HV{k,1}, HV{k,2}, y(4), y(8), y(20), y(pkq), pkq);
    end
end
for k=1:size(extra,1)
    r=row(extra{k,1}); if isempty(r), continue; end
    sp=[0; X(r,1:end-1)']; c=extra{k,2}*sp; tot=tot+c;
end
pp('h-vector reconstruction residual max |pv_i - sum| = %.3e  (fatal if > 1e-8)', max(abs(pvi-tot)));
assert(max(abs(pvi-tot)) < 1e-8, 'pv_i h-vector restatement is STALE vs the compiled row');

% belief vs live rate persistence, directly
big = P('b_i_gap'); igp = P('i_gap');
pp('');
pp('belief vs live cash-rate path (annualised pp): a1_i=%.4f vs lambda_i=%.4f', prm('a1_i'), prm('lambda_i'));
pp('   Q    i_gap(live)  b_i_gap(belief)');
for q=[1 2 4 8 12 20]
    pp(' %3d   %+9.4f    %+9.4f', q, 4*igp(q), 4*big(q));
end

% what pure-AR consoles would load on the cash rate
pp('');
pp('console loading (1-k10)/(1-k10*rho): rho=a1_i(0.85) -> %.4f ; rho=lambda_i(0.9576) -> %.4f', ...
   (1-k10)/(1-k10*prm('a1_i')), (1-k10)/(1-k10*prm('lambda_i')));

fclose(fid);
fprintf('\nwrote p1_longrate_decomp.txt\n');
