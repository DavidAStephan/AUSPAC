% r0_supply_diag -- FAST R0 (backward) diagnostic for the two initial targets of the dd-form production push:
%   (1) the UNCONDITIONAL solve closes gaps (pure model: AUSPAC_RES_CARRY / AUSPAC_RES_DECAY pick the baseline);
%   (2) eps_eff_bar +1 % PERMANENT -> every volume +1 %, inflation at target, u = NAIRU.
% ⛔ MEASURES, FIXES NOTHING. One compile + two backward simulations: seconds, not a battery.
% ENV:  R0D_T      horizon (default 200; any other value is DIAGNOSIS, never scoreable)
%       R0D_SET    'name=value,name=value' post-compile M_.params overrides (channel switches)
%       R0D_ARM    eps_eff_bar (default) | eps_pop_bar_B | none (baseline only)
%       R0D_TAG    suffix for the report file
% CWD CONTRACT: auspac/model, CALLED BY NAME.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'r0_supply_diag: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('R0D_T')), T = str2double(getenv('R0D_T')); end
arm = getenv('R0D_ARM'); if isempty(arm), arm = 'eps_eff_bar'; end
tag = getenv('R0D_TAG'); if isempty(tag), tag = 'base'; end
rep = fullfile(root,'probes',['r0_supply_diag_' tag '.txt']);
fid = fopen(rep,'w'); c = onCleanup(@() fclose(fid));
modn = getenv('R0D_MOD'); if isempty(modn), modn = 'consumption_joint'; end   % R0D_MOD: a hand-edited COPY of the joint model (diagnosis only, never scoreable)
dynare(modn,'stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fprintf(fid,'r0_supply_diag | %s | T=%d | arm=%s | AUSPAC_RES_CARRY=[%s] AUSPAC_RES_DECAY=[%s]\n', ...
        char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, arm, getenv('AUSPAC_RES_CARRY'), getenv('AUSPAC_RES_DECAY'));
st = getenv('R0D_SET');
if ~isempty(st)
    kv = strsplit(st, ',');
    for i = 1:numel(kv)
        p = strsplit(kv{i}, '='); ip = find(strcmp(M_.param_names, strtrim(p{1})), 1);
        assert(~isempty(ip), 'r0_supply_diag: %s is not a compiled parameter', p{1});
        fprintf(fid,'  SET %s : %.8g -> %s\n', p{1}, M_.params(ip), p{2});
        M_.params(ip) = str2double(p{2});
    end
end
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
% R0D_XSUP=1 : CLEAN diagnostic of "non-resource exports scale with domestic effective labour". Raises au_x_qm_leff by
% (1-w_x_res)/w_x_res AND offsets au_exp_tar_const by the launch value of (AU_ELS_L - AU_QM_TREND), which is CONSTANT on the
% bgp baseline -- so the baseline export target is unchanged and there is NO launch jump (the §1.-453 INVALID-test trap).
if strcmp(getenv('R0D_XSUP'),'1')
    simA = simul_backward_model(initB, 4, innov0B);
    els = simA{'AU_ELS_L'}(lastB+1).data; qmt = innov0B{'AU_QM_TREND'}(lastB+1).data;
    iw = find(strcmp(M_.param_names,'au_w_x_res'),1); il = find(strcmp(M_.param_names,'au_x_qm_leff'),1); ic = find(strcmp(M_.param_names,'au_exp_tar_const'),1);
    wres = M_.params(iw); dl_ = (1-wres)/wres;
    M_.params(il) = M_.params(il) + dl_;
    M_.params(ic) = M_.params(ic) - wres*dl_*(els - qmt);
    fprintf(fid,'  R0D_XSUP: au_x_qm_leff += %.6f, au_exp_tar_const offset by %.6f (ELS-QMT at launch = %.6f)\n', dl_, -wres*dl_*(els-qmt), els-qmt);
end
rs = (lastB+1):(lastB+T);
sim0 = simul_backward_model(initB, T, innov0B);
en = M_.endo_names; en = en(ismember(en, sim0.name)); H = round(T/2);   % aux endogenous are not in the simulated dseries
% ---- (1) the no-shock path: every GAP-like object, value at Q1, Q20, T/2, T ---------------------------------
fprintf(fid,'\n=== (1) NO-SHOCK PATH: objects whose name ends _GAP (own units) ===\n%-28s %12s %12s %12s %12s\n','object','Q1','Q20','Q'+string(H),'Q'+string(T));
for i = 1:numel(en)
    if ~isempty(regexp(en{i}, '_GAP$|^AU_YHAT|^AU_PI_AU$|^AU_I_AU$|^AU_U$|^AU_RP_K$|^AU_CG_K$|^AU_PIBAR$|^AU_IB_NM|^AU_KB_NM$|^AU_ELS_L$|^AU_QN_NM_L$|^AU_YSTAR_L$', 'once'))
        x = sim0{en{i}}(rs).data;
        fprintf(fid,'%-28s %+12.6f %+12.6f %+12.6f %+12.6f\n', en{i}, x(1), x(min(20,T)), x(H), x(T));
    end
end
% ---- (1c) LEVEL RATIOS to potential on the no-shock path: 100*[log(X) - AU_YSTAR_L] change since Q1 (which component outruns potential?)
fprintf(fid,'\n=== (1c) NO-SHOCK PATH: 100*(log(X)-AU_YSTAR_L), CHANGE since Q1, at Q20 / T/2 / T; and GDP-share-weighted contribution at T ===\n');
C1 = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_IB_M','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_IV_L','AU_REST_DEM'}; ys = sim0{'AU_YSTAR_L'}(rs).data; yer = sim0{'AU_YER'}(rs).data;
for i = 1:numel(C1)
    if ~ismember(C1{i}, sim0.name), continue, end
    x = sim0{C1{i}}(rs).data;
    if all(x > 0), r = 100*(log(x) - ys); sh = x(T)/yer(T); sg = 1; if strcmp(C1{i},'AU_M'), sg = -1; end
        fprintf(fid,'%-14s %+9.3f %+9.3f %+9.3f   share %5.3f  contrib %+7.3f\n', C1{i}, r(min(20,T))-r(1), r(H)-r(1), r(T)-r(1), sh, sg*sh*(r(T)-r(1)));
    else, fprintf(fid,'%-14s (not strictly positive) share@Q1 %+.4f share@T %+.4f\n', C1{i}, x(1)/yer(1), x(T)/yer(T)); end
end
% ---- (1b) BGP check on the no-shock path: late-sample growth (%/q, mean over the last 40 q) of every level that should share one rate ----
fprintf(fid,'\n=== (1b) NO-SHOCK PATH: mean growth %%/q over the last 40 quarters (a BGP needs ONE rate) ===\n');
G1 = {'AU_YER','AU_HH_COR','AU_IB','AU_IB_NM','AU_IB_M','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_K','AU_KB_NM','AU_N','AU_HH_YPOT','AU_W','AU_PQ','AU_PQ_NM'};
for i = 1:numel(G1)
    if ismember(G1{i}, sim0.name), x = sim0{G1{i}}(rs).data; fprintf(fid,'%-16s %+10.5f\n', G1{i}, 100*(log(x(T))-log(x(T-40)))/40); end
end
G2 = {'AU_YSTAR_L','AU_ELS_L','AU_QN_NM_L','AU_Q_NM_DEM_L','AU_X_O','AU_HH_OCOR_L','AU_N_O','AU_NSTAR_L','AU_QNM_CYC'};
for i = 1:numel(G2)
    if ismember(G2{i}, sim0.name), x = sim0{G2{i}}(rs).data; fprintf(fid,'%-16s %+10.5f   (log level)\n', G2{i}, 100*(x(T)-x(T-40))/40); end
end
ig = find(strcmp(exonB,'AU_G_QNM'),1); if ~isempty(ig), fprintf(fid,'%-16s %+10.5f   (the de-drift rate, varexo)\n','AU_G_QNM', innov0B.data(end,ig)); end
if strcmp(arm,'none'), fprintf(fid,'\nR0 SUPPLY DIAG: DONE\n'); fprintf('r0_supply_diag -> %s\n', rep); return, end
switch arm
  case 'eps_eff_bar',   exo = {'AU_EFF_L'};
  case 'eps_pop_bar_B', exo = {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'};
  case 'eps_pitar', exo = {};   % DIAGNOSTIC (ROW N3.1 design test): a PERMANENT +1 pp target change = the steady-state inflation PARAMETERS +0.25 in the SHOCKED run only
  case 'eps_pitar_x', exo = {'AU_PITAR_DEV'};   % ROW N3.1: a PERMANENT +1 pp (annual) change in the EXOGENOUS inflation target
  case 'eps_pibar_perm', exo = {'res_AU_PIBAR'};   % LR4: a PERMANENT +1 pp (annual) inflation-target change, lr_probe.m's own arm
  case {'temp','perm'}, exo = {};   % R0D_IMPULSE='exo_name:size[,exo_name:size]' -- a ONE-QUARTER impulse at Q1 on any exogenous (the temporary-shock arms)
  otherwise, error('r0_supply_diag: unknown arm %s', arm);
end
X1 = innov0B.data; shk = 0.01;
if any(strcmp(arm, {'temp','perm'}))   % 'perm' = the SAME parse, applied to EVERY quarter (a permanent level shift on any exogenous: eps_wdr, row C2)
    tk = regexp(strsplit(getenv('R0D_IMPULSE'), ','), '^\s*(\w+)\s*:\s*([-+0-9.eE]+)\s*$', 'tokens', 'once');
    assert(~isempty(tk) && all(~cellfun(@isempty, tk)), 'r0_supply_diag: arm temp needs R0D_IMPULSE=''name:size[,name:size]''');
    for q = 1:numel(tk)
        ii = find(strcmp(exonB, tk{q}{1}), 1); assert(~isempty(ii), '%s not exogenous', tk{q}{1});
        if strcmp(arm, 'perm'), X1(:,ii) = X1(:,ii) + str2double(tk{q}{2}); else, X1(1,ii) = X1(1,ii) + str2double(tk{q}{2}); end
        fprintf(fid,'  IMPULSE at Q1: %s %+g\n', tk{q}{1}, str2double(tk{q}{2}));
    end
end
if strcmp(arm, 'eps_pitar_x'), shk = 0.25; end
if strcmp(arm, 'eps_pibar_perm')   % lr_probe.m:150 -- size (1-lambda)*(1-omega)*0.25 held for ever delivers +0.25 %/q = +1 pp annual
    lam = M_.params(strcmp(M_.param_names,'au_lambda_pibar')); omg = M_.params(strcmp(M_.param_names,'au_omega_pibar'));
    shk = (1-lam)*(1-omg)*0.25;
end
for e = 1:numel(exo)
    ii = find(strcmp(exonB, exo{e}), 1); assert(~isempty(ii), '%s not exogenous', exo{e});
    X1(:,ii) = X1(:,ii) + shk;
end
Pkeep = M_.params;
if strcmp(arm, 'eps_pitar')
    for pn = {'au_pi_ss','au_piss_au'}, ip = find(strcmp(M_.param_names, pn{1}),1); M_.params(ip) = M_.params(ip) + 0.25; end
end
sim1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
M_.params = Pkeep;
% ---- (2) the arm: EVERY endogenous, deviation at T/2 and T. dlog*100 for strictly-positive non-gap levels ------
fprintf(fid,'\n=== (2) ARM %s: deviation from the no-shock path, ALL endogenous, sorted by |dev@T| ===\n', arm);
fprintf(fid,'kind: dl = 100*dlog (%%), d100 = 100*diff (log-level/fraction objects), d = raw diff\n');
R = cell(numel(en),5);
for i = 1:numel(en)
    a = sim1{en{i}}(rs).data; b = sim0{en{i}}(rs).data;
    if all(a > 0) && all(b > 0) && isempty(regexp(en{i}, '_GAP$|_L$|^pe_|_RATIO$|^AU_PI|^AU_I_|_O$|_HAT$|_TARGET$', 'once'))
        d = 100*(log(a) - log(b)); kd = 'dl';
    elseif ~isempty(regexp(en{i}, '_L$|_O$|_TARGET$|_HAT$', 'once'))
        d = 100*(a - b); kd = 'd100';
    else
        d = a - b; kd = 'd';
    end
    R(i,:) = {en{i}, kd, d(H), d(T), d(T) - d(max(1,T-40))};
end
[~, ord] = sort(abs(cell2mat(R(:,4))), 'descend'); R = R(ord,:);
fprintf(fid,'%-30s %-5s %12s %12s %12s\n','object','kind','dev@T/2','dev@T','d(last40)');
for i = 1:size(R,1)
    if abs(R{i,4}) < 1e-7 && abs(R{i,3}) < 1e-7, continue, end
    fprintf(fid,'%-30s %-5s %+12.6f %+12.6f %+12.6f\n', R{i,:});
end
% ---- (3) THE TRANSITION of the headline objects, lr_probe's own units ------------------------------------------------------------
DQ = [1 2 4 8 12 20 40 60 100 200]; gq = getenv('R0D_GRID'); if ~isempty(gq), DQ = str2num(gq); end, DQ = DQ(DQ <= T);   %#ok<ST2NM> R0D_GRID='1 2 3 ...' : a custom transition grid (row N1.16: a biphasic path peaks BETWEEN the default grid points)
fprintf(fid,'\n=== (3) ARM %s: TRANSITION (%% for levels, pp for gaps, pp_ann for rates) ===\n%-16s', arm, 'object'); for dq = DQ, fprintf(fid,' %8s', sprintf('Q%d',dq)); end, fprintf(fid,'\n');
gl = @(v) 100*(log(sim1{v}(rs).data) - log(sim0{v}(rs).data)); gd = @(v,k) k*(sim1{v}(rs).data - sim0{v}(rs).data);
TR = {'AU_YER',gl('AU_YER'); 'AU_YSTAR_L',gd('AU_YSTAR_L',100); 'AU_Y_GAP',gd('AU_Y_GAP',100); 'AU_N',gl('AU_N'); 'AU_U_GAP',gd('AU_U_GAP',1); ...
      'AU_H_GAP',gd('AU_H_GAP',100); 'AU_HH_COR',gl('AU_HH_COR'); 'AU_IB',gl('AU_IB'); 'AU_KB_NM',gl('AU_KB_NM'); 'AU_X',gl('AU_X'); 'AU_M',gl('AU_M'); ...
      'AU_PI_AU(ann)',gd('AU_PI_AU',4); 'AU_I_AU(ann)',gd('AU_I_AU',4); 'AU_RW_L',gd('AU_RW_L',100); 'AU_YHAT_NM_DEM',gd('AU_YHAT_NM_DEM',100)};
% R0D_EXTRA='NAME,NAME,...' : extra objects on the transition grid, RAW difference (shocked - no-shock), no unit conversion.
xe = getenv('R0D_EXTRA'); if ~isempty(xe), for nm = strsplit(xe, ','), TR(end+1,:) = {[strtrim(nm{1}) '(raw)'], gd(strtrim(nm{1}),1)}; end, end %#ok<AGROW>
for i = 1:size(TR,1), x = TR{i,2}; fprintf(fid,'%-16s', TR{i,1}); fprintf(fid,' %+8.4f', x(DQ)); fprintf(fid,'\n'); end
fprintf(fid,'\nR0 SUPPLY DIAG: DONE\n'); fprintf('r0_supply_diag -> %s\n', rep);
