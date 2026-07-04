% check_identities.m -- numerical verification of the AUSPAC GDP identities (2026-06-14 audit).
% GDP = sum of VAs = sum of expenditure (to some approximation). Production VAR (REGIME=0).
%  (1) ln_QN_recon == ln_QN          -- VA-weighted sector potential == aggregate potential (by construction)
%  (2) ln_Q == ln_QN + yhat_au       -- realised GDP decomposition
%  (3) yhat_au == w_qn_m*q_m_gap + yhat_nm_resid + yhat_nmk_resid + w_qn_dw*yhat_dw_gap + iv_gap + w_qn_ag*yhat_ag_gap
%  (4) weight closures: sum(w_qn)=1 ; C+I+G+X-M=1 ; sum(w_i*m_i)=w_qn_nm (market-VA content closure)
%  (5) sd_gap = yhat_E - yhat_au     -- the production(P)-vs-expenditure(E) wedge: quantify std + per-shock peaks
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
P = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);

% --- backward transition T,R ---
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
      M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));

fprintf('\n================= AUSPAC GDP-IDENTITY CHECK (REGIME=0) =================\n');

% --- (4) weight closures (static, from params) ---
wqn = [P('w_qn_m') P('w_qn_nm') P('w_qn_nmk') P('w_qn_dw') P('w_qn_ag')];   % 5-way (agriculture carved Phase 2 2026-06-15)
fprintf('(4) VA weights  w_qn = [%.4f %.4f %.4f %.4f %.4f]  sum = %.6f  (want 1)\n', wqn, sum(wqn));
exp_w = P('w_c')+P('w_ib')+P('w_ih')+P('w_g')+P('w_x')-P('w_m');
fprintf('    Expend C+Ib+Ih+G+X-M = %.4f+%.4f+%.4f+%.4f+%.4f-%.4f = %.6f  (want 1)\n', ...
        P('w_c'),P('w_ib'),P('w_ih'),P('w_g'),P('w_x'),P('w_m'), exp_w);
mclose = P('w_c')*P('m_c')+P('w_ib')*P('m_ib')+P('w_ih')*P('m_ih')+P('w_gc')*P('m_g')+P('w_gi')*P('m_ib')+P('w_x')*P('m_x');   % Stage 2: govt split = w_gc*m_g (consumption) + w_gi*m_ib (investment)
fprintf('    Market-VA closure sum(w_i*m_i) = %.6f   vs w_qn_nm = %.6f   (want close; Stage-2 govt-inv carve raises it ~+0.012 vs ag-carve -0.003 -- m_ib>m_g, immaterial via theta_dem)\n', mclose, P('w_qn_nm'));
nmkclose = P('w_c')*P('n_c')+P('w_ib')*P('n_ib')+P('w_ih')*P('n_ih')+P('w_gc')*P('w_nm_g')+P('w_gi')*P('n_ib')+P('w_x')*P('n_x');   % T1 (2026-07-04 industry-PAC audit): non-market demand closure, mirror of the market line
fprintf('    Non-mkt-VA closure sum(w_i*n_i) = %.6f   vs w_qn_nmk = %.6f   (want close; -0.0131 wedge documented, decays via theta_dem_nmk)\n', nmkclose, P('w_qn_nmk'));

% --- stochastic simulation (fixed seed) ---
rng(12345); H = 6000; burn = 1000;
Y = zeros(n,H); for t=2:H, Y(:,t) = T*Y(:,t-1) + R*(stdv.*randn(ne,1)); end
Y = Y(:,burn+1:end);
gv = @(v) Y(row(v),:);

% --- (1)(2)(3) by-construction identity residuals over the simulated path ---
id1 = gv('ln_QN_recon') - gv('ln_QN');
id2 = gv('ln_Q') - (gv('ln_QN') + gv('yhat_au'));
id3 = gv('yhat_au') - ( P('w_qn_m')*gv('q_m_gap') + gv('yhat_nm_resid') + gv('yhat_nmk_resid') ...
        + P('w_qn_dw')*gv('yhat_dw_gap') + gv('iv_gap') + P('w_qn_ag')*gv('yhat_ag_gap') );   % Phase 2: + agriculture weather gap. 2026-06-24: non-market now enters as the realized yhat_nmk_resid (demand-determined), not w_qn_nmk*yhat_nmk_gap (belief proxy) -- mirrors the yhat_nm_resid market term.
fprintf('\n(1) max|ln_QN_recon - ln_QN|                = %.3e   (VA-sum == potential)\n', max(abs(id1)));
fprintf('(2) max|ln_Q - (ln_QN + yhat_au)|          = %.3e   (GDP decomposition)\n', max(abs(id2)));
fprintf('(3) max|yhat_au - sum(sector gaps + iv)|   = %.3e   (production-gap aggregation)\n', max(abs(id3)));

% --- (5) production-vs-expenditure wedge sd_gap = yhat_E - yhat_au ---
sd = gv('sd_gap'); ya = gv('yhat_au'); yE = gv('yhat_E');
fprintf('\n(5) PRODUCTION(yhat_au) vs EXPENDITURE(yhat_E) wedge sd_gap = yhat_E - yhat_au:\n');
fprintf('    std(yhat_au)=%.4f  std(yhat_E)=%.4f  std(sd_gap)=%.4f  -> sd_gap/yhat_au std ratio = %.3f\n', ...
        std(ya)*100, std(yE)*100, std(sd)*100, std(sd)/std(ya));
fprintf('    corr(yhat_au,yhat_E) = %.4f   (1 = identical cycle)\n', corr(ya',yE'));
fprintf('    max|sd_gap| over sim = %.4f%% (x100)\n', max(abs(sd))*100);
chk = max(abs([id1 id2 id3]),[],'all') < 1e-8;
vs = 'FAIL'; if chk, vs = 'PASS'; end
fprintf('\nBY-CONSTRUCTION IDENTITIES (1)-(3): %s (all < 1e-8)\n', vs);
% yhat_E stationarity check (is the expenditure accumulator mean-reverting or I(1)?)
ev = abs(eig(T)); fprintf('   NB max|eig(T)|=%.6f ; #|eig|>0.999 (unit-root accumulators incl yhat_E) = %d\n', max(ev), sum(ev>0.999));

% --- per-shock IRF: yhat_au vs yhat_E vs sd_gap peaks (the E-vs-P wedge by shock) ---
shocks = {'eps_i','eps_pcom','eps_g','eps_q','eps_iv','eps_q_us','eps_wdr'};
fprintf('\nPer-shock IRF peaks (x100 %%, 1-std shock): the GDP-E vs GDP-P wedge by driver\n');
fprintf('  %-9s | %10s %10s %10s\n','shock','yhat_au','yhat_E','sd_gap');
for k=1:numel(shocks)
    j=find(strcmp(M_.exo_names,shocks{k}),1); if isempty(j), continue; end
    Yk=zeros(n,400); Yk(:,1)=R(:,j)*stdv(j); for t=2:400, Yk(:,t)=T*Yk(:,t-1); end
    pk=@(v) Yk(row(v), find(abs(Yk(row(v),:))==max(abs(Yk(row(v),:))),1))*100;
    fprintf('  %-9s | %+10.4f %+10.4f %+10.4f\n', shocks{k}, pk('yhat_au'), pk('yhat_E'), pk('sd_gap'));
end
fprintf('=======================================================================\n');
