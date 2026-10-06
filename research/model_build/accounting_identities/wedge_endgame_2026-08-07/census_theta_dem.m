% census_theta_dem.m -- TWO QUESTIONS, MEASURED (principal's, 2026-08-07 evening):
%  (A) is theta_dem still necessary now the demand->VA mapping is fixed?  Ray census
%      scaling BOTH reconciliation speeds (theta_dem, theta_dem_nmk) by {1, .5, .2, 0}:
%      spectrum (the §1.-4 object: complex roots near the unit circle), BK/determinacy,
%      wedge metrics, eps_i IRF shape, and a yhat_nm_dem drift detector.
%  (B) where does the eps_i (monetary) E-P transit ACTUALLY come from?  Exact leg
%      decomposition at 100bp using wedge_residual_legs.m's own transcription
%      (reconstruction asserted < 1e-10) -- the routed market/nmk content cancels
%      contemporaneously BY CONSTRUCTION, so the rows name the true sources.
% Run: matlab -sd dynare -batch "addpath('../research/model_build/accounting_identities/wedge_endgame_2026-08-07'); census_theta_dem"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);
assert(~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), 'no finite decision rule');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'census_theta_dem');
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end

th_m0 = P('theta_dem'); th_k0 = P('theta_dem_nmk');
outdir = fileparts(mfilename('fullpath'));
L = {};
L{end+1} = '========= CENSUS: theta_dem ray + the eps_i E-P transit decomposition =========';
L{end+1} = sprintf('live theta_dem=%.4g theta_dem_nmk=%.4g   dims %d/%d/%d', th_m0, th_k0, n, ne, M_.param_nbr);
L{end+1} = '';

% ================= PART B: eps_i leg decomposition at the LIVE parameters =================
dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
H = 202;
j = find(strcmp(M_.exo_names,'eps_i'),1);
Y = zeros(n,H); Y(:,2) = R(:,j)*0.25;           % 100bp
for t = 3:H, Y(:,t) = T*Y(:,t-1); end
gv = @(v) Y(row(v), :);

% parameters for the leg transcription (identical to wedge_residual_legs.m)
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
m_cnr=P('m_cnr'); n_cnr=P('n_cnr'); m_crent=P('m_crent'); n_crent=P('n_crent'); s_crent=P('s_crent');
m_ib=P('m_ib'); n_ib=P('n_ib'); phi_mcapex_dom=P('phi_mcapex_dom'); phi_mcapex_nmk=P('phi_mcapex_nmk'); w_ib_m=P('w_ib_m');
m_ih=P('m_ih'); n_ih=P('n_ih'); m_g=P('m_g'); w_nm_g=P('w_nm_g'); m_gi=P('m_gi'); n_gi=P('n_gi');
m_xoth=P('m_xoth'); n_xoth=P('n_xoth'); m_xres=P('m_xres'); n_xres=P('n_xres'); m_xag=P('m_xag'); n_xag=P('n_xag');
phi_msub=P('phi_msub'); w_m_ne=P('w_m_ne'); w_m_e=P('w_m_e'); beta_m_ne=P('beta_m_ne'); beta_m_e=P('beta_m_e');
kappa_mqc=P('kappa_mqc');
w_qn_m=P('w_qn_m'); w_qn_nm=P('w_qn_nm'); w_qn_nmk=P('w_qn_nmk'); w_qn_dw=P('w_qn_dw'); w_qn_ag=P('w_qn_ag');
w_x_res=P('w_x_res'); w_x_ag_val=P('w_x_ag_val');

D = gv('ln_Q_div') - gv('ln_Q');
dc=gv('dln_c'); dib=gv('dln_ib'); dih=gv('dln_ih'); dg=gv('dln_g'); dig=gv('dln_ig');
dx=gv('dln_x'); dm=gv('dln_m'); dkdw=gv('dln_k_dw_use');
dxres=gv('dln_x_res_use'); dxag=gv('dln_x_ag_use'); dibm=gv('dln_ib_m');
dmne=gv('dln_m_ne'); dme=gv('dln_m_e'); iad=gv('iad'); iade=gv('iad_e');

f = zeros(8,H);
f(1,:) = w_c*(1 - m_cnr - n_cnr)*dc - w_c*s_crent*((m_crent-m_cnr)+(n_crent-n_cnr))*dkdw;
f(2,:) = w_ib*(1 - m_ib - n_ib)*dib + w_ib*((m_ib+n_ib)-(phi_mcapex_dom+phi_mcapex_nmk))*w_ib_m*dibm;
f(3,:) = w_ih*(1 - m_ih - n_ih)*dih;
f(4,:) = w_gc*(1 - m_g - w_nm_g)*dg;
f(5,:) = w_gi*(1 - m_gi - n_gi)*dig;
f(6,:) = w_x*(1 - m_xoth - n_xoth)*dx ...
       - w_x*w_x_res   *((m_xres-m_xoth)+(n_xres-n_xoth))*dxres ...
       - w_x*w_x_ag_val*((m_xag -m_xoth)+(n_xag -n_xoth))*dxag;
f(7,:) = -phi_msub*w_m*(w_m_ne*beta_m_ne*iad + w_m_e*beta_m_e*iade);
f(8,:) = -w_m*dm + phi_msub*w_m*(w_m_ne*dmne + w_m_e*dme);
Lc = cumsum(f,2);
g_ = gv('yhat_nm_dem'); k_ = gv('yhat_nmk_dem');
cg=[0,cumsum(g_(1:end-1))]; ck=[0,cumsum(k_(1:end-1))];
EC = th_m0*cg + th_k0*ck;
KAP = kappa_mqc*gv('qn_m_abs');
MIN_ = gv('iv_m') - w_qn_m*gv('ln_Q_m');
DWL_ = -w_qn_dw*gv('ln_Q_dw');
AGR_ = gv('iv_ag') - w_qn_ag*gv('ln_Q_ag');
TERMS = [Lc; EC; KAP; MIN_; DWL_; AGR_];
NAMES = {'C leg (unrouted)','IB leg (unrouted)','IH leg (unrouted)','G leg (unrouted)', ...
         'IG leg (unrouted)','X leg (unrouted)','M (iad prediction)','M (actual net)', ...
         'EC-DRAIN','kappa_mqc','MINING net','DWELLINGS','AGRIC net'};
resid = max(abs(D - sum(TERMS,1)));
assert(resid < 1e-10, 'eps_i leg attribution does not reconstruct (%.2e)', resid);

[~,ip] = max(abs(D));
HGRID = [1 3 5 9 13 21 41 201];   % = Q0 Q2 Q4 Q8 Q12 Q20 Q40 Q200
L{end+1} = '================ PART B: eps_i @100bp -- where the E-P transit comes from ================';
L{end+1} = 'The routed market/nmk content cancels CONTEMPORANEOUSLY by construction (the leg rows are';
L{end+1} = 'w_k*(1-m_k-n_k)*flow). Everything below is what does NOT cancel. Reconstruction assert PASS.';
L{end+1} = sprintf('D peak %+.4f pp @Q%d.  Rows: 100*value; columns Q0 Q2 Q4 Q8 Q12 Q20 Q40 Q200 | @peak', 100*D(ip), ip-2);
L{end+1} = '';
[~,ord] = sort(abs(TERMS(:,ip)),'descend');
for r = ord'
    L{end+1} = sprintf('%-20s %+8.4f | %s', NAMES{r}, 100*TERMS(r,ip), ...
        strjoin(arrayfun(@(h) sprintf('%+7.4f',100*TERMS(r,h)), HGRID, 'UniformOutput', false), ' ')); %#ok<AGROW>
end
L{end+1} = sprintf('%-20s %+8.4f | %s', 'D (total)', 100*D(ip), ...
    strjoin(arrayfun(@(h) sprintf('%+7.4f',100*D(h)), HGRID, 'UniformOutput', false), ' '));
L{end+1} = '';

% ================= PART A: the theta_dem ray =================
L{end+1} = '================ PART A: theta_dem ray (both speeds scaled jointly) ================';
L{end+1} = 'spectrum cols: nCplx>.9 = complex-modulus>0.9 pair count (the §1.-4 all-real-spectrum object';
L{end+1} = 'counts OSCILLATORY near-unit roots); drift = max|yhat_nm_dem| over 200q under eps_i @100bp';
L{end+1} = sprintf('%-12s %9s %6s %9s %10s %10s %11s %10s %9s', ...
    'scale','max|eig|','det','nCplx>.9','p4+ tot','non-EC','yhat trough','max|D|','drift');
L{end+1} = repmat('-',1,96);

scales = [1.0 0.5 0.2 0.0];
for a = 1:numel(scales)
    set_param_value('theta_dem',     th_m0*scales(a));
    set_param_value('theta_dem_nmk', th_k0*scales(a));
    [dr2, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1) ~= 0
        L{end+1} = sprintf('x%-11.2f  ** UNSOLVED (resol info=%d) **', scales(a), info(1)); %#ok<AGROW>
        continue;
    end
    ev = dr2.eigval; ev = ev(isfinite(ev));
    mxeig = max(abs(ev)); det_ok = (sum(abs(ev) > 1+1e-6) == M_.nsfwrd);
    ncplx = sum(abs(imag(ev))>1e-8 & abs(ev)>0.9)/2;
    T2 = zeros(n,n); R2 = zeros(n,ne);
    kl2 = dr2.order_var(M_.nstatic + (1:M_.nspred));
    T2(dr2.order_var, kl2) = dr2.ghx; R2(dr2.order_var, :) = dr2.ghu;
    Y2 = zeros(n,H); Y2(:,2) = R2(:,j)*0.25;
    for t = 3:H, Y2(:,t) = T2*Y2(:,t-1); end
    ya = 100*Y2(row('yhat_au'),:); D2 = 100*(Y2(row('ln_Q_div'),:) - Y2(row('ln_Q'),:));
    drift = 100*max(abs(Y2(row('yhat_nm_dem'),:)));
    [p4tot, restot] = wedge_totals(dr2, M_, th_m0*scales(a), th_k0*scales(a));
    L{end+1} = sprintf('x%-11.2f %9.6f %6s %9.1f %10.4f %10.4f %+10.4f%% %10.4f %9.4f', ...
        scales(a), mxeig, tern(det_ok,'OK','**NO**'), ncplx, p4tot, restot, min(ya), max(abs(D2)), drift); %#ok<AGROW>
end
set_param_value('theta_dem', th_m0); set_param_value('theta_dem_nmk', th_k0);

L{end+1} = '';
L{end+1} = 'MEASUREMENT ONLY -- nothing adopted; theta_dem stays a settled ruling (§1.-4) unless re-ruled.';
outfile = fullfile(outdir,'CENSUS_THETA_DEM.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('census_theta_dem: report written to %s\n', outfile);

function [p4tot, restot] = wedge_totals(dr, M_, thm, thk)
n = M_.endo_nbr; ne = M_.exo_nbr;
row  = @(v) find(strcmp(M_.endo_names,v),1);
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e)); H = 202;
r_lnQ = row('ln_Q'); r_div = row('ln_Q_div');
r_g = row('yhat_nm_dem'); r_k = row('yhat_nmk_dem');
p4tot = 0; restot = 0;
for j = 1:ne
    if stdv(j) == 0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    D = Y(r_div,:) - Y(r_lnQ,:);
    if max(abs(D)) < 1e-12, continue; end
    [Dp, ip] = max(abs(D(6:end))); ip = ip + 5;
    g = Y(r_g,:); k = Y(r_k,:);
    cg=[0,cumsum(g(1:end-1))]; ck=[0,cumsum(k(1:end-1))];
    DEC = thm*cg + thk*ck;
    p4tot = p4tot + 100*Dp;
    restot = restot + 100*abs(D(ip)-DEC(ip));
end
end
function s = tern(c,a,b), if c, s = a; else, s = b; end, end
