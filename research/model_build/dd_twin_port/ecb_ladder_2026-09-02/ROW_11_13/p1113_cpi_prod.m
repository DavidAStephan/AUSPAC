% p1113_cpi_prod -- ROW 11.13 extension: production's pi_c flow decomposition on eps_i (REGIME=0 state-space,
% the p1113_prod.m idiom), cumulated through rho_pc, with the b_ECM_pc level leg the auspac lacks. MEASUREMENT ONLY.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare'); run('startup.m'); global M_ oo_ options_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
fid = fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_cpi_prod_report.txt','w'); rep = @(varargin) fprintf(fid, varargin{:});
n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys; pn = cellstr(M_.param_names); P = @(nm) M_.params(strcmp(pn,nm));
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
T_ = -(g1(:,n+1:2*n) \ g1(:,1:n)); R_ = -(g1(:,n+1:2*n) \ g1(:,3*n+1:3*n+ne));
H = 200; X = zeros(n,H); X(:,1) = R_(:, strcmp(M_.exo_names,'eps_i')); for h=2:H, X(:,h) = T_*X(:,h-1); end
at = @(x,i) x(i); v = @(nm) X(strcmp(M_.endo_names,nm),:)'; sc = 0.25 / at(v('i_au'),1); X = sc*X; v = @(nm) X(strcmp(M_.endo_names,nm),:)';
rho = P('rho_pc'); om = P('omega_pc'); wnm = P('w_c_nm_core'); wnk = P('w_c_nmk_core'); b = P('b_ECM_pc'); ag = P('alpha_GST');
lagd = @(x) [0; x(1:end-1)]; pic = v('pi_c');
f.pq  = (1-rho)*(1-om)*wnm*(v('pQ_level_nm') - lagd(v('pQ_level_nm')));
f.pig = (1-rho)*(1-om)*wnk*v('pi_g');
f.pim = (1-rho)*om*v('pi_m_ne');
f.ecm = b*(lagd(v('p_C_star_level')) - lagd(v('p_C_level')));
f.gst = ag*v('tau_GST_gap');
fn = fieldnames(f); fl = zeros(H,1); for k=1:numel(fn), fl = fl + f.(fn{k}); end
rep('production pi_c law: rho %.4f omega %.4f w_nm %.4f w_nmk %.4f b_ECM_pc %.4f alpha_GST %.4f ; identity resid max %.2e\n', rho, om, wnm, wnk, b, ag, max(abs(pic - rho*lagd(pic) - fl)));
Q = [1 2 4 8 12 16 20];
rep('pi_c path Q1/2/4/8/12/16/20 = %s\n', mat2str(pic(Q)',4));
dq = v('pQ_level_nm') - lagd(v('pQ_level_nm')); rep('dpQ_level_nm path           = %s\n', mat2str(dq(Q)',4));
rep('pi_g path                   = %s\npi_m_ne path                = %s\n', mat2str(at(v('pi_g'),Q)',4), mat2str(at(v('pi_m_ne'),Q)',4));
g = lagd(v('p_C_star_level')) - lagd(v('p_C_level')); rep('ECM gap (star - level)(-1)  = %s\n', mat2str(g(Q)',4));
for k=1:numel(fn), c = zeros(H,1); x = f.(fn{k}); c(1)=x(1); for q=2:H, c(q)=rho*c(q-1)+x(q); end
  rep('  cumulated %-4s Q4/Q8/Q12/Q16 = %+.5f %+.5f %+.5f %+.5f\n', fn{k}, c([4 8 12 16])); end
fclose(fid); fprintf('done\n');
