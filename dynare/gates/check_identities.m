% check_identities.m -- numerical verification of the AUSPAC GDP identities (2026-06-14 audit).
% GDP = sum of VAs = sum of expenditure (to some approximation). Production VAR (REGIME=0).
%  (1) ln_QN_recon == ln_QN          -- VA-weighted sector potential == aggregate potential (by construction)
%  (2) ln_Q == ln_QN + yhat_au       -- realised GDP decomposition
%  (3) yhat_au == w_qn_m*q_m_gap + yhat_nm_dem + yhat_nmk_dem + w_qn_dw*yhat_dw_gap + iv_gap + w_qn_ag*yhat_ag_gap
%  (4) weight closures: sum(w_qn)=1 ; C+I+G+X-M=1 ; sum(w_i*m_i)=w_qn_nm (market-VA content closure)
%  (5) sd_gap = yhat_E - yhat_au     -- the production(P)-vs-expenditure(E) wedge: quantify std + per-shock peaks
%
% REBUILT 2026-07-10 (review FIX 1): the original hand-rolled backward solve T=-(J0\Jm1) assumed REGIME=0 is
% purely backward, but au_pac.mod carries 11 always-on (+1) leads in EVERY regime (the m=1 MCE-PAC expectation
% recursions pac_expectation_pac_c/_ih/_pQ_nm/_ib_nm/_n_nm/_ib_m + the PV states pv_u_gap/pv_yh -- architectural,
% see project_native_pac_crash_stale). That made J0 singular / dropped the leads => identities (1)-(3) and the
% wedge (5) simulated all-NaN. Now T,R are built from the decision rule dynare ACTUALLY solves (oo_.dr.ghx/ghu
% via QZ), so the simulated law of motion is exact for the solved model.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

dynare au_pac.mod -DREGIME=0 nograph

% REPORT CAPTURE (added 2026-08-03, main session): this gate emitted its verdicts to the CONSOLE
% ONLY -- it wrote no artifact at all, so its evidence (now including identity (6) and the sd_gap
% control block that the sd_gap investigation relies on) survived only in a terminal scrollback.
% Every other battery member leaves a report. The gate uses ~19 direct fprintf calls rather than
% an L{} accumulator, so `diary` captures them verbatim with no restructuring and no behaviour
% change. Delete-first because diary APPENDS (a stale run must not accrete onto a fresh one).
% Started AFTER the dynare call on purpose: the preprocessor resets diary state (verified -- an
% earlier placement above the call captured one line then went silent), and this also keeps the
% compile chatter out of the artifact.
gates_dir = fileparts(mfilename('fullpath'));
repfile = fullfile(gates_dir, 'check_identities_report.txt');
if exist(repfile, 'file'), delete(repfile); end
diary(repfile); diary on;
cleanupDiary = onCleanup(@() diary('off'));   % survives an error() or assert() exit
fprintf('check_identities run %s   au_pac.mod compiled REGIME=0\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));

n = M_.endo_nbr; ne = M_.exo_nbr;
P = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);

% --- transition T,R from the solved decision rule (declaration order, deviations from dr.ys) ---
assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'check_identities: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_identities');   % C5: fatal -- identities computed off a bad SS are meaningless
dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));   % declaration-order indices of the state (lagged) variables
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;   % ghx/ghu rows are DR-ordered; scatter back to declaration order
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

fprintf('\n================= AUSPAC GDP-IDENTITY CHECK (REGIME=0) =================\n');

% --- (4) weight closures (static, from params) ---
wqn = [P('w_qn_m') P('w_qn_nm') P('w_qn_nmk') P('w_qn_dw') P('w_qn_ag')];   % 5-way (agriculture carved Phase 2 2026-06-15)
fprintf('(4) VA weights  w_qn = [%.4f %.4f %.4f %.4f %.4f]  sum = %.6f  (want 1)\n', wqn, sum(wqn));
exp_w = P('w_c')+P('w_ib')+P('w_ih')+P('w_g')+P('w_x')-P('w_m');
fprintf('    Expend C+Ib+Ih+G+X-M = %.4f+%.4f+%.4f+%.4f+%.4f-%.4f = %.6f  (want 1)\n', ...
        P('w_c'),P('w_ib'),P('w_ih'),P('w_g'),P('w_x'),P('w_m'), exp_w);
mclose = P('w_c')*P('m_c') + P('w_ib')*P('m_ib')*(1-P('w_ib_m')) + P('w_ib')*P('phi_mcapex_dom')*P('w_ib_m') + P('w_ih')*P('m_ih') + P('w_gc')*P('m_g') + P('w_gi')*P('m_ib') + P('w_x')*P('m_x');   % FULL-S convention (closure rescale 2026-08-02): ib leg net of the mining strip + C4 domestic-content add-back -- the dln_Q_nm_dem coefficient sum, same formula as dynare/aux/check_weight_closure.py check (a)
mres = abs(mclose - P('w_qn_nm'))/P('w_qn_nm');
fprintf('    Market-VA closure S (full: strip + C4 add-back) = %.12f  vs w_qn_nm = %.6f  rel resid = %.2e  (BY CONSTRUCTION since 2026-08-02; tol 1e-9)\n', mclose, P('w_qn_nm'), mres);
nmkclose = P('w_c')*P('n_c')+P('w_ib')*P('n_ib')*(1-P('w_ib_m'))+P('w_ib')*P('phi_mcapex_nmk')*P('w_ib_m')+P('w_ih')*P('n_ih')+P('w_gc')*P('w_nm_g')+P('w_gi')*P('n_ib')+P('w_x')*P('n_x');   % FULL-S_nmk: mining strip on the ib leg PLUS the Stage J non-market add-back -- same formula as check (b). Before Stage J (2026-08-04) there was NO add-back here, because dln_Q_nmk_dem had none: a mining-capex dollar generated exactly zero non-market VA. phi_mcapex_nmk is 0 at chi_mcapex=0, so this term is inert on the pre-J model.
nres = abs(nmkclose - P('w_qn_nmk'))/P('w_qn_nmk');
fprintf('    Non-mkt-VA closure S_nmk (full)                 = %.12f  vs w_qn_nmk = %.6f  rel resid = %.2e  (BY CONSTRUCTION since 2026-08-02; tol 1e-9)\n', nmkclose, P('w_qn_nmk'), nres);
assert(mres <= 1e-9 && nres <= 1e-9, 'WEIGHT CLOSURE violated (S or S_nmk off target). Diagnose: python3 dynare/aux/check_weight_closure.py --explain; doctrine: research/weight_closure_2026-08-02/SPEC_A_closure.md');

% --- stochastic simulation (fixed seed) ---
rng(12345); H = 6000; burn = 1000;
Y = zeros(n,H); for t=2:H, Y(:,t) = T*Y(:,t-1) + R*(stdv.*randn(ne,1)); end
Y = Y(:,burn+1:end);
gv = @(v) Y(row(v),:);

% --- (1)(2)(3) by-construction identity residuals over the simulated path ---
id1 = gv('ln_QN_recon') - gv('ln_QN');
id2 = gv('ln_Q') - (gv('ln_QN') + gv('yhat_au'));
id3 = gv('yhat_au') - ( P('w_qn_m')*gv('q_m_gap') + gv('yhat_nm_dem') + gv('yhat_nmk_dem') ...
        + P('w_qn_dw')*gv('yhat_dw_gap') + gv('iv_gap') + P('w_qn_ag')*gv('yhat_ag_gap') );   % Phase 2: + agriculture weather gap. 2026-06-24: non-market now enters as the realized yhat_nmk_dem (demand-determined), not w_qn_nmk*yhat_nmk_gap (belief proxy) -- mirrors the yhat_nm_dem market term.
fprintf('\n(1) max|ln_QN_recon - ln_QN|                = %.3e   (VA-sum == potential)\n', max(abs(id1)));
fprintf('(2) max|ln_Q - (ln_QN + yhat_au)|          = %.3e   (GDP decomposition)\n', max(abs(id2)));
fprintf('(3) max|yhat_au - sum(sector gaps + iv)|   = %.3e   (production-gap aggregation)\n', max(abs(id3)));

% (6) import-deflator composite identity (register close 2026-08-03, research/sd_gap_2026-08-03 W2):
%     p_M_level == w_m_ne*p_M_ne_level + w_m_e*p_M_e_level identically. Marginal guard value is the
%     recursion FORM premises (single unconditional assignment each; same LT_P group; zero SS) -- the
%     weight-sum premise is already Check H (i).4. Drift-row style: zero in exact arithmetic; the
%     residual is a STATIC function of the state (QZ row-error), it does NOT accumulate over H.
id6 = gv('p_M_level') - (P('w_m_ne')*gv('p_M_ne_level') + P('w_m_e')*gv('p_M_e_level'));
fprintf('(6) max|p_M_level - (w_ne*p_M_ne + w_e*p_M_e)| = %.3e   (import-deflator composite identity)\n', max(abs(id6)));

% --- (5) production-vs-expenditure wedge sd_gap = yhat_E - yhat_au ---
sd = gv('sd_gap'); ya = gv('yhat_au'); yE = gv('yhat_E');
fprintf('\n(5) PRODUCTION(yhat_au) vs EXPENDITURE(yhat_E) wedge sd_gap = yhat_E - yhat_au:\n');
fprintf('    std(yhat_au)=%.4f  std(yhat_E)=%.4f  std(sd_gap)=%.4f  -> sd_gap/yhat_au std ratio = %.3f\n', ...
        std(ya)*100, std(yE)*100, std(sd)*100, std(sd)/std(ya));
fprintf('    corr(yhat_au,yhat_E) = %.4f   (1 = identical cycle)\n', corr(ya',yE'));
fprintf('    max|sd_gap| over sim = %.4f%% (x100)\n', max(abs(sd))*100);
chk = max(abs([id1 id2 id3 id6]),[],'all') < 1e-8;
vs = 'FAIL'; if chk, vs = 'PASS'; end
fprintf('\nBY-CONSTRUCTION IDENTITIES (1)-(3),(6): %s (all < 1e-8)\n', vs);
% yhat_E stationarity check (is the expenditure accumulator mean-reverting or I(1)?)
% NB eig(T) = the state-transition eigenvalues padded with zeros for the non-state variables.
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
