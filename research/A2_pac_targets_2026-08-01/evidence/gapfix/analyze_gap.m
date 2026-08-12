% analyze_gap.m -- proxy-vs-identity gap diagnostics along the 100bp eps_i path.
% Run with -sd <variant_dir> AFTER run_variant (reuses the saved build: au_pac_results.mat
% + the variant's own +au_pac package; no recompile). Writes gap_diag.txt / gap_diag.mat.
vdir = pwd;
fprintf('[analyze_gap] variant dir = %s\n', vdir);
S = load(fullfile(vdir,'au_pac','Output','au_pac_results.mat'),'M_','oo_');
M_ = S.M_; oo_ = S.oo_;
n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jp1 = g1(:,2*n+1:3*n); Jexo = g1(:,3*n+1:3*n+ne);
assert(max(abs(Jp1(:))) < 1e-10, 'analyze_gap: not purely backward');
T = -(J0\Jm1); R = -(J0\Jexo);
row = @(v) find(strcmp(M_.endo_names,v),1);
ip  = find(strcmp(M_.param_names,'w_qn_nm'),1);
w_qn_nm = M_.params(ip);
H = 200; ti = 0.25;
cs = find(strcmp(M_.exo_names,'eps_i'),1);
x = R(:,cs)*ti;
r_proxy = row('yhat_nm'); r_resid = row('yhat_nm_resid'); r_dem = row('ln_Q_nm_dem');
proxy = zeros(H,1); ident = zeros(H,1); dem = zeros(H,1);
proxy(1)=x(r_proxy); ident(1)=x(r_resid)/w_qn_nm; dem(1)=x(r_dem);
for h=2:H, x=T*x; proxy(h)=x(r_proxy); ident(h)=x(r_resid)/w_qn_nm; dem(h)=x(r_dem); end
proxy = 100*proxy; ident = 100*ident; dem = 100*dem;   % fraction -> %
c_full = corr(proxy, ident); c40 = corr(proxy(1:40), ident(1:40));
[~,qp]=max(abs(proxy)); [~,qi]=max(abs(ident));
d = ident - proxy; [~,qd]=max(abs(d));
fid = fopen(fullfile(vdir,'gap_diag.txt'),'w');
pr2 = @(fmt,varargin) fprintf(fid,[fmt '\n'],varargin{:});
pr2('gap_diag  |  %s  |  w_qn_nm=%.4f', vdir, w_qn_nm);
pr2('100bp eps_i (0.25), H=%d, units = %% own-base', H);
pr2('proxy  yhat_nm            : peak %+.4f%% @Q%d', proxy(qp), qp);
pr2('ident  yhat_nm_resid/w    : peak %+.4f%% @Q%d', ident(qi), qi);
pr2('corr(proxy,ident) Q1-40   : %+.4f   Q1-200: %+.4f', c40, c_full);
pr2('max |ident-proxy|         : %.4f%% @Q%d  (ident %+.4f, proxy %+.4f)', abs(d(qd)), qd, ident(qd), proxy(qd));
pr2('ratio |ident|/|proxy| at proxy-peak Q%d: %.2f', qp, abs(ident(qp))/max(abs(proxy(qp)),1e-12));
qs=[1 2 4 8 12 20 40 80 200];
pr2('%-6s %s','Q',sprintf('%8d ',qs));
pr2('%-6s %s','proxy',sprintf('%+8.4f ',proxy(qs)));
pr2('%-6s %s','ident',sprintf('%+8.4f ',ident(qs)));
pr2('%-6s %s','dem',  sprintf('%+8.4f ',dem(qs)));
fclose(fid);
type(fullfile(vdir,'gap_diag.txt'));
save(fullfile(vdir,'gap_diag.mat'),'proxy','ident','dem','w_qn_nm','c40','c_full');
fprintf('[analyze_gap] DONE\n');
