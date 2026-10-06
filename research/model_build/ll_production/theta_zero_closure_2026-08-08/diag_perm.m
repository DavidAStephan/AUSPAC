% diag_perm.m -- theta=0 closure investigation, MEASUREMENT PASS 1 (2026-08-08).
% QUESTION: with theta_dem = theta_dem_nmk = 0, (1) which shocks leave a PERMANENT
% yhat_au displacement and is it truly permanent (h=1000 vs h=400 tail ratio)?
% (2) leg-by-leg, WHERE does the permanent residue in yhat_nm_dem / yhat_nmk_dem live
% (exact transcription of au_pac.mod:3096/:3129, reconstruction asserted < 1e-9)?
% (3) can the model's OWN closure dials -- kappa_xq (capacity reads world demand,
% :2430) and theta_rer_com (equilibrium RER reads permanent commodity prices, :2325)
% -- zero the LR displacement for eps_wdr / eps_tot_perm respectively? Grid probe.
% MEASUREMENT ONLY. Nothing adopted. Run:
%   matlab -sd dynare -batch "addpath('../research/model_build/ll_production/theta_zero_closure_2026-08-08'); diag_perm"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'diag_perm');
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
outdir = fileparts(mfilename('fullpath'));
L = {};
L{end+1} = '===== THETA=0 CLOSURE DIAG PASS 1: permanent displacement census + dial probes =====';

% -------- solve at theta = 0 --------
set_param_value('theta_dem', 0); set_param_value('theta_dem_nmk', 0);
[dr0, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
assert(info(1)==0, 'theta=0 resol failed info=%d', info(1));

H = 1002;
mkTR = @(dr) deal_TR(dr, M_, n, ne);
[T0, R0] = mkTR(dr0);
stdv = sqrt(diag(M_.Sigma_e));

SH = {'eps_i','eps_wdr','eps_tot_perm','eps_pcom','eps_gprod','eps_s'};
HG = [5 13 41 101 201 401 1001];   % Q4 Q12 Q40 Q100 Q200 Q400 Q1000
L{end+1} = '';
L{end+1} = '---- PART 1: yhat_au path at theta=0 (100*value; shock = 1 s.d., eps_i = 100bp) ----';
L{end+1} = sprintf('%-13s %8s %8s %8s %8s %8s %8s %8s   %s','shock','Q4','Q12','Q40','Q100','Q200','Q400','Q1000','|Q1000/Q400| (1=permanent)');
YS = struct();
for k = 1:numel(SH)
    j = find(strcmp(M_.exo_names,SH{k}),1);
    assert(~isempty(j), 'no shock %s', SH{k});
    sc = stdv(j); if strcmp(SH{k},'eps_i'), sc = 0.25; end
    if sc == 0, sc = 0.01; end
    Y = zeros(n,H); Y(:,2) = R0(:,j)*sc;
    for t = 3:H, Y(:,t) = T0*Y(:,t-1); end
    YS.(SH{k}) = Y;
    ya = 100*Y(row('yhat_au'),:);
    tr = abs(ya(1001))/max(abs(ya(401)),1e-12);
    L{end+1} = sprintf('%-13s %+8.4f %+8.4f %+8.4f %+8.4f %+8.4f %+8.4f %+8.4f   %6.3f', ...
        SH{k}, ya(HG(1)), ya(HG(2)), ya(HG(3)), ya(HG(4)), ya(HG(5)), ya(HG(6)), ya(HG(7)), tr); %#ok<AGROW>
end

% -------- PART 2: leg decomposition of the two gate-failing shocks at h=1000 --------
% market accumulator (au_pac.mod:3096/:3102) and nmk accumulator (:3129/:3135)
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
m_cnr=P('m_cnr'); m_crent=P('m_crent'); s_crent=P('s_crent');
m_ib=P('m_ib'); w_ib_m=P('w_ib_m'); phi_mcapex_dom=P('phi_mcapex_dom'); phi_mcapex_nmk=P('phi_mcapex_nmk');
m_ih=P('m_ih'); m_g=P('m_g'); m_gi=P('m_gi');
m_xoth=P('m_xoth'); m_xres=P('m_xres'); m_xag=P('m_xag');
n_cnr=P('n_cnr'); n_crent=P('n_crent'); n_ib=P('n_ib'); n_ih=P('n_ih'); w_nm_g=P('w_nm_g'); n_gi=P('n_gi');
n_xoth=P('n_xoth'); n_xres=P('n_xres'); n_xag=P('n_xag');
phi_msub=P('phi_msub'); w_m_ne=P('w_m_ne'); w_m_e=P('w_m_e'); beta_m_ne=P('beta_m_ne'); beta_m_e=P('beta_m_e');
kappa_mqc=P('kappa_mqc'); w_qn_nm=P('w_qn_nm'); w_qn_nmk=P('w_qn_nmk');
w_x_res=P('w_x_res'); w_x_ag_val=P('w_x_ag_val');

for k = 2:3   % eps_wdr, eps_tot_perm
    nm = SH{k}; Y = YS.(nm);
    gv = @(v) Y(row(v),:);
    dc=gv('dln_c'); dib=gv('dln_ib'); dih=gv('dln_ih'); dg=gv('dln_g'); dig=gv('dln_ig');
    dx=gv('dln_x'); dkdw=gv('dln_k_dw_use'); dxres=gv('dln_x_res_use'); dxag=gv('dln_x_ag_use');
    dibm=gv('dln_ib_m'); dmne=gv('dln_m_ne'); dme=gv('dln_m_e'); iad=gv('iad'); iade=gv('iad_e');
    f = zeros(9,H);
    f(1,:) = w_c*(m_cnr*dc + s_crent*(m_crent-m_cnr)*dkdw);
    f(2,:) = w_ib*m_ib*(dib - w_ib_m*dibm);
    f(3,:) = w_ib*phi_mcapex_dom*w_ib_m*dibm;
    f(4,:) = w_ih*m_ih*dih;
    f(5,:) = w_gc*m_g*dg;
    f(6,:) = w_gi*m_gi*dig;
    f(7,:) = w_x*(m_xoth*dx + w_x_res*(m_xres-m_xoth)*dxres + w_x_ag_val*(m_xag-m_xoth)*dxag);
    f(8,:) = -phi_msub*w_m*(w_m_ne*(dmne - beta_m_ne*iad) + w_m_e*(dme - beta_m_e*iade));
    f(9,:) = 0;   % theta drain = 0
    C = cumsum(f,2);
    POT = -w_qn_nm*gv('ln_QN_nm') - kappa_mqc*gv('qn_m_abs');
    rec = sum(C,1) + POT;
    tgt = gv('yhat_nm_dem');
    err = max(abs(rec - tgt));
    NAMES = {'C content','IB content','IB_m capex dom','IH content','G content','IG content','X content','M prediction (-)','theta drain (=0)'};
    L{end+1} = '';
    L{end+1} = sprintf('---- PART 2: %s -- yhat_nm_dem @ h=1000 = %+.4f (100*), reconstruction err %.1e ----', nm, 100*tgt(1001), err);
    if err > 1e-9, L{end+1} = '  *** RECONSTRUCTION FAILED -- rows below are approximate ***'; end
    for r = 1:9
        L{end+1} = sprintf('  %-18s %+9.4f   (Q40 %+8.4f  Q200 %+8.4f)', NAMES{r}, 100*C(r,1001), 100*C(r,41), 100*C(r,201)); %#ok<AGROW>
    end
    L{end+1} = sprintf('  %-18s %+9.4f   (potential absorption, -w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs)', 'POTENTIAL (-)', 100*POT(1001));
    % nmk accumulator
    g = zeros(8,H);
    g(1,:) = w_c*(n_cnr*dc + s_crent*(n_crent-n_cnr)*dkdw);
    g(2,:) = w_ib*n_ib*(dib - w_ib_m*dibm);
    g(3,:) = w_ib*phi_mcapex_nmk*w_ib_m*dibm;
    g(4,:) = w_ih*n_ih*dih;
    g(5,:) = w_gc*w_nm_g*dg;
    g(6,:) = w_gi*n_gi*dig;
    g(7,:) = w_x*(n_xoth*dx + w_x_res*(n_xres-n_xoth)*dxres + w_x_ag_val*(n_xag-n_xoth)*dxag);
    g(8,:) = 0;
    Ck = cumsum(g,2);
    POTk = -w_qn_nmk*gv('ln_QN_nmk');
    reck = sum(Ck,1) + POTk;
    tgtk = gv('yhat_nmk_dem');
    errk = max(abs(reck - tgtk));
    L{end+1} = sprintf('  yhat_nmk_dem @ h=1000 = %+.4f (recon err %.1e): C %+.4f IB %+.4f IBm %+.4f IH %+.4f G %+.4f IG %+.4f X %+.4f POT %+.4f', ...
        100*tgtk(1001), errk, 100*Ck(1,1001), 100*Ck(2,1001), 100*Ck(3,1001), 100*Ck(4,1001), 100*Ck(5,1001), 100*Ck(6,1001), 100*Ck(7,1001), 100*POTk(1001));
    % context rows
    ug=gv('u_gap'); pa=gv('pi_au'); sg=gv('s_gap'); sb=gv('s_bar'); ivs=gv('iv_stock');
    L{end+1} = sprintf('  context @h=1000 (100*): u_gap %+.4f pi_au %+.4f s_gap %+.4f s_bar(native pct) %+.4f iv_stock %+.4f', ...
        100*ug(1001), 100*pa(1001), 100*sg(1001), sb(1001), 100*ivs(1001));
end

% -------- PART 3: dial probes --------
L{end+1} = '';
L{end+1} = '---- PART 3a: kappa_xq grid (theta=0) -> LR yhat_au under eps_wdr (100*, h=1000; live kappa_xq=0.1125) ----';
kg = [0 0.05 0.1125 0.2 0.3 0.45];
jw = find(strcmp(M_.exo_names,'eps_wdr'),1);
for a = 1:numel(kg)
    set_param_value('kappa_xq', kg(a));
    [dr2, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1)~=0, L{end+1} = sprintf('  kappa_xq=%.4f  UNSOLVED info=%d', kg(a), info(1)); continue; end
    [T2,R2] = deal_TR(dr2, M_, n, ne);
    Y = zeros(n,H); Y(:,2) = R2(:,jw)*max(stdv(jw),0.01);
    for t = 3:H, Y(:,t) = T2*Y(:,t-1); end
    ya = 100*Y(row('yhat_au'),:);
    [pk,ipk] = max(abs(ya(1:41)));
    L{end+1} = sprintf('  kappa_xq=%.4f  yhat_au: peak %+8.4f @Q%-3d  Q400 %+8.4f  Q1000 %+8.4f  end/peak %6.3f', ...
        kg(a), sign(ya(ipk))*pk, ipk-2, ya(401), ya(1001), abs(ya(401))/max(pk,1e-12)); %#ok<AGROW>
end
set_param_value('kappa_xq', P('kappa_xq')*0 + 0.1125);

L{end+1} = '';
L{end+1} = '---- PART 3b: theta_rer_com grid (theta=0) -> LR yhat_au under eps_tot_perm (live=0.107) ----';
tg = [0 0.0535 0.107 0.16 0.214 0.321 0.428];
jt = find(strcmp(M_.exo_names,'eps_tot_perm'),1);
for a = 1:numel(tg)
    set_param_value('theta_rer_com', tg(a));
    [dr2, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1)~=0, L{end+1} = sprintf('  theta_rer_com=%.4f  UNSOLVED info=%d', tg(a), info(1)); continue; end
    [T2,R2] = deal_TR(dr2, M_, n, ne);
    Y = zeros(n,H); Y(:,2) = R2(:,jt)*max(stdv(jt),0.01);
    for t = 3:H, Y(:,t) = T2*Y(:,t-1); end
    ya = 100*Y(row('yhat_au'),:);
    [pk,ipk] = max(abs(ya(1:41)));
    L{end+1} = sprintf('  theta_rer_com=%.4f  yhat_au: peak %+8.4f @Q%-3d  Q400 %+8.4f  Q1000 %+8.4f  end/peak %6.3f', ...
        tg(a), sign(ya(ipk))*pk, ipk-2, ya(401), ya(1001), abs(ya(401))/max(pk,1e-12)); %#ok<AGROW>
end
set_param_value('theta_rer_com', 0.107);

L{end+1} = '';
L{end+1} = 'MEASUREMENT ONLY -- theta_dem/theta_dem_nmk remain 0.05 in the committed model; nothing adopted.';
outfile = fullfile(outdir,'DIAG_PERM.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('diag_perm: report written to %s\n', outfile);

function [T,R] = deal_TR(dr, M_, n, ne)
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
end
