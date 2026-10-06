% p1113_pq_prod -- ROW 11.13 extension: production's pQ_level_nm change legs on eps_i (au_pac.mod:2211), REGIME=0.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd('/Users/davidstephan/Documents/AUSPAC/dynare'); run('startup.m'); global M_ oo_ options_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fid = fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_pq_prod_report.txt','w'); rep = @(varargin) fprintf(fid, varargin{:});
n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys; pn = cellstr(M_.param_names); P = @(nm) M_.params(strcmp(pn,nm));
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
T_ = -(g1(:,n+1:2*n) \ g1(:,1:n)); R_ = -(g1(:,n+1:2*n) \ g1(:,3*n+1:3*n+ne));
H = 60; X = zeros(n,H); X(:,1) = R_(:, strcmp(M_.exo_names,'eps_i')); for h=2:H, X(:,h) = T_*X(:,h-1); end
iv = @(nm) find(strcmp(M_.endo_names,nm)); sc = 0.25 / X(iv('i_au'),1); X = sc*X; v = @(nm) X(iv(nm),:)';
lagd = @(x) [0; x(1:end-1)];
dq = v('pQ_level_nm') - lagd(v('pQ_level_nm'));
f.b0   = P('b0_pQ')*(lagd(v('piQ_hat')) - lagd(v('pQ_level_nm_cyc')));
f.b1   = P('b1_pQ')*(lagd(v('pQ_level_nm_cyc')) - lagd(lagd(v('pQ_level_nm_cyc'))));
f.ygap = P('b2_pQ')*v('yhat_nm_dem')/P('w_qn_nm');
f.ulc  = P('gamma_ulc_nm')*(v('dln_ulc') - v('pibar_au'));
f.uck  = P('gamma_uck_nm')*v('dln_uc_k');
f.rer  = P('theta_rer')*(lagd(v('pcm_aud_level')) - lagd(v('pQ_level_nm_cyc')));
fn = fieldnames(f); s = zeros(H,1); for k=1:numel(fn), s = s + f.(fn{k}); end
f.pac_expectation_REMAINDER = dq - s;                      % the h-vector PV term (no variable carries it by name)
fn = fieldnames(f);
rep('production dpQ_level_nm on eps_i (pac expectation = REMAINDER, labelled); b0 %.4f b1 %.4f b2 %.4f g_ulc %.4f g_uck %.4f theta_rer %.4f w_qn_nm %.4f\n', ...
    P('b0_pQ'), P('b1_pQ'), P('b2_pQ'), P('gamma_ulc_nm'), P('gamma_uck_nm'), P('theta_rer'), P('w_qn_nm'));
Q = [2 4 8 12 16]; rep('quarter          %s\n', mat2str(Q)); rep('dpQ_level_nm     %s\n', mat2str(dq(Q)',4));
for k=1:numel(fn), rep('  %-26s %s   sum Q1..12 %+.4f\n', fn{k}, mat2str(f.(fn{k})(Q)',4), sum(f.(fn{k})(1:12))); end
at = @(x,i) x(i);
rep('  pi_w     %s\n  dln_ulc  %s\n  yhat_nm_dem %s\n  piQ_hat  %s\n', mat2str(at(v('pi_w'),Q)',4), mat2str(at(v('dln_ulc'),Q)',4), mat2str(at(v('yhat_nm_dem'),Q)',4), mat2str(at(v('piQ_hat'),Q)',4));
fclose(fid); fprintf('done\n');
