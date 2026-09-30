% repin_supp.m -- supplementary ground-truth re-pin (2026-06-28 paper rewrite).
% Captures the HOUSING/WEALTH/LEVERAGE/TURNOVER/STAMP-DUTY + permanent-ToT block that the
% standard generators (regen_all_artifacts / probe_*) do NOT cover, because some of the newest
% variables (d2y_gap leverage, to_gap turnover, tau_stamp_gap) are not in the stoch_simul irf
% var-list. Uses the check_bk_var.m manual backward T/R (REGIME=0 production) so ANY endogenous
% variable can be extracted by name regardless of the irf list.
%
% Run: matlab -batch "cd('.../dynare'); repin_supp"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'repin_supp', 'assert', false);   % C5: shared helper (non-fatal; this is an informational re-pin dump, not a gate)
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
T = -(J0\Jm1); R = -(J0\Jexo); stdv = sqrt(diag(M_.Sigma_e));
H = 400;
row = @(v) find(strcmp(M_.endo_names,v),1);
jx  = @(s) find(strcmp(M_.exo_names,s),1);
isPercent = @(v) startsWith(v,'pi') || startsWith(v,'i_') || startsWith(v,'uc');
dispscl   = @(v) 100 - 99*isPercent(v);

% --- report variable set (housing/wealth/leverage/turnover/sector + headline) ---
vars = {'ln_Q','yhat_au','ph_gap','dln_ph','wealth_gap','d2y_gap','to_gap','tau_stamp_gap', ...
        'prop_H_real_gap','fwstock_gap','wt_H_real_gap','tr_H_real_gap','DSR_gap', ...
        'dln_c','ln_C','dln_ih','ln_IH','dln_ib','uc_k','pi_au','pi_c','s_gap','nfa_gdp', ...
        'yhat_nm','q_m_gap','yhat_nmk_gap','yhat_ag_gap','u_gap','pcom_gap'};

% --- shocks: {name, scale-target ('std' = raw 1 s.d.), label, permanent?} ---
shk = { 'eps_i',     0.25,  '100bp monetary',          0; ...
        'eps_ph',    'std', 'house-price (1 s.d.)',    0; ...
        'eps_fw',    'std', 'financial-wealth (1 s.d.)',0; ...
        'eps_stamp', 0.01,  '1pp stamp-duty',          0; ...
        'eps_to',    'std', 'turnover (1 s.d.)',       0; ...
        'eps_d2y',   'std', 'leverage (1 s.d.)',       0; ...
        'eps_tot_perm','std','permanent ToT (1 s.d.)', 1; ...
        'eps_pcom',  10.0,  '10pct commodity',         0 };

fid = fopen('pins/repin_supp_report.txt','w');
prn = @(varargin) fprintf(fid,varargin{:}) + fprintf(varargin{:});
prn('===== SUPPLEMENTARY RE-PIN (REGIME=0 production backward T/R) =====\n');
prn('dims: endo=%d exo=%d params=%d | max|eig(T)|=%.6f | max|static resid|=%.2e\n', ...
    n, ne, M_.param_nbr, max(abs(eig(T))), max(abs(au_pac.static_resid(ss,zeros(ne,1),M_.params))));
prn('peak = max|.| over Q1-40 ; quantities/gaps x100 (%%), pi_*/i_*/uc x1 (%%/q)\n\n');

for s = 1:size(shk,1)
    sh = shk{s,1}; tg = shk{s,2}; lbl = shk{s,3}; perm = shk{s,4};
    j = jx(sh);
    if isempty(j), prn('--- %-22s [SHOCK ABSENT] ---\n\n', lbl); continue; end
    if ischar(tg), sc = 1.0; sztxt = sprintf('1 s.d.=%.4g', stdv(j)); else, sc = tg/stdv(j); sztxt = sprintf('target=%.4g', tg); end
    Y = zeros(n,H); Y(:,1) = R(:,j)*stdv(j)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
    prn('--- %-22s (%s%s) ---\n', lbl, sh, [' ' sztxt]);
    prn('  %-16s %12s %10s %12s %12s\n','var','peak','@Q','Q40','Q200');
    for k = 1:numel(vars)
        ri = row(vars{k}); if isempty(ri), continue; end
        x = Y(ri,:)*dispscl(vars{k});
        w = x(1:min(40,H)); [~,qi]=max(abs(w)); pk=w(qi);
        prn('  %-16s %12.5f %10d %12.5f %12.5f\n', vars{k}, pk, qi, x(min(40,H)), x(min(200,H)));
    end
    if perm  % normalise permanent-ToT pass-through by the permanent commodity-level move
        pl = row('pcm_aud_level'); if isempty(pl), pl=row('pcom_gap'); end
        if ~isempty(pl)
            drv = Y(pl,H);
            prn('  [permanent] normaliser %s(Q200)=%.5f ; real-neutrality ln_Q(Q200)=%.5f yhat_au(Q200)=%.5f\n', ...
                M_.endo_names{pl}, drv, Y(row('ln_Q'),H), Y(row('yhat_au'),H));
        end
    end
    prn('\n');
end
prn('==================================================================\n');
fclose(fid);
fprintf('Wrote repin_supp_report.txt\n');
type repin_supp_report.txt
