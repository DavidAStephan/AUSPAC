% census_w1.m -- W1 (xoth-content displacement, chi_xddx) MEASURED against the tracked
% baseline; plus the W2 verdict inputs (eps_gprod permanent anatomy per arm).
% Protocol identical to census_xdd.m (the chi_xdd candidate census).
% Run: matlab -sd dynare -batch "addpath('../research/model_build/accounting_identities/wedge_endgame_2026-08-07'); census_w1"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);
assert(~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), 'no finite decision rule');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'census_w1');
assert(abs(P('chi_xddx')) < 1e-15, 'census_w1: chi_xddx must compile at 0');

rep = fileread('diagnostics/wedge_ec_attribution_report.txt');
tok = regexp(rep, 'SUMMED at the persistent peak:\s+p4\+\s+([\d.]+)\s+pp\s+EC-DRAIN\s+([\d.]+)\s+pp\s+RESIDUAL\s+([\d.]+)\s+pp', 'tokens', 'once');
assert(~isempty(tok), 'could not parse tracked report');
trk_p4 = str2double(tok{1}); trk_res = str2double(tok{3});

NAMED = {'eps_pcom','eps_s','eps_cn','eps_m_ne','eps_pQ_nm','eps_gprod','eps_c','eps_ib_nm', ...
         'eps_pib','eps_ib_m','eps_x','eps_wdr','eps_q_us','eps_ustp','eps_e_perm','eps_ag'};
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
thm = P('theta_dem'); thk = P('theta_dem_nmk');
arms = [0.0 0.5 1.0];

L = {};
L{end+1} = '========= CENSUS W1: xoth-content displacement (chi_xddx ray) + W2 verdict inputs =========';
L{end+1} = sprintf('dims %d/%d/%d  baseline falsifier p4+=%.4f res=%.4f', n, ne, M_.param_nbr, trk_p4, trk_res);
L{end+1} = 'W1 gate: bo=-0.0901 (t=-1.75) ~ ON the I-O bound -0.070. chi_xddx=1 = the I-O point.';
L{end+1} = '';
L{end+1} = sprintf('%-14s %10s %9s %11s %9s %11s %6s', 'arm','p4+ total','vs base','non-EC res','vs base','max|eig|','det');
L{end+1} = repmat('-',1,76);

base_p4 = NaN; base_res = NaN; named_base = containers.Map(); named_rows = {}; gprod_rows = {};

for a = 1:numel(arms)
    set_param_value('chi_xddx', arms(a));
    [dr2, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1) ~= 0
        L{end+1} = sprintf('chi_xddx=%-5.2f  ** UNSOLVED (info=%d) **', arms(a), info(1)); %#ok<AGROW>
        continue;
    end
    ev = dr2.eigval; ev = ev(isfinite(ev));
    mxeig = max(abs(ev)); det_ok = (sum(abs(ev) > 1 + 1e-6) == M_.nsfwrd);
    [p4tot, restot, shk] = wedge_metrics(dr2, M_, thm, thk);
    if a == 1
        base_p4 = p4tot; base_res = restot; named_base = shk;
        assert(abs(p4tot - trk_p4) < 5e-4 && abs(restot - trk_res) < 5e-4, ...
            'census_w1 OFF-IDENTITY FAILED: %.6f/%.6f vs %.4f/%.4f', p4tot, restot, trk_p4, trk_res);
    end
    L{end+1} = sprintf('chi_xddx=%-5.2f %10.4f %+8.1f%% %11.4f %+8.1f%% %11.6f %6s', ...
        arms(a), p4tot, 100*(p4tot-base_p4)/base_p4, restot, 100*(restot-base_res)/base_res, mxeig, tern(det_ok,'OK','**NO**')); %#ok<AGROW>

    det = sprintf('  -- chi_xddx=%.2f:', arms(a));
    for q = 1:numel(NAMED)
        nm = NAMED{q};
        if ~isKey(shk, nm), continue; end
        v = shk(nm); vb = named_base(nm);
        det = sprintf('%s\n     %-10s p4+ %7.4f (%+6.1f%%)  non-EC %7.4f', det, nm, v(1), ...
                      100*(v(1)-vb(1))/max(vb(1),eps), v(2));
    end
    named_rows{end+1} = det; %#ok<AGROW>

    % W2 verdict input: eps_gprod D at h=200 per arm (does W1 touch the permanent wedge?)
    klag = dr2.order_var(M_.nstatic + (1:M_.nspred));
    T = zeros(n,n);  T(dr2.order_var, klag) = dr2.ghx;
    R = zeros(n,ne); R(dr2.order_var, :)    = dr2.ghu;
    stdv = sqrt(diag(M_.Sigma_e));
    jg = find(strcmp(M_.exo_names,'eps_gprod'),1);
    Y = zeros(n,202); Y(:,2) = R(:,jg)*stdv(jg);
    for t=3:202, Y(:,t) = T*Y(:,t-1); end
    D = Y(row('ln_Q_div'),:) - Y(row('ln_Q'),:);
    gprod_rows{end+1} = sprintf('  chi_xddx=%.2f  eps_gprod: D@h=200 %+8.4f pp   D@h=40 %+8.4f pp', ...
        arms(a), 100*D(202), 100*D(42)); %#ok<AGROW>
end
set_param_value('chi_xddx', 0.0);

L{end+1} = '';
L{end+1} = '---- named-shock detail ----';
L = [L, named_rows];
L{end+1} = '';
L{end+1} = '---- W2 verdict inputs: eps_gprod permanent wedge per arm ----';
L = [L, gprod_rows];
outfile = fullfile(fileparts(mfilename('fullpath')), 'CENSUS_W1.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('census_w1: report written to %s\n', outfile);

function [p4tot, restot, shk] = wedge_metrics(dr, M_, thm, thk)
n = M_.endo_nbr; ne = M_.exo_nbr;
row  = @(v) find(strcmp(M_.endo_names,v),1);
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));
H = 202;
r_lnQ = row('ln_Q'); r_div = row('ln_Q_div');
r_g   = row('yhat_nm_dem'); r_k = row('yhat_nmk_dem');
p4tot = 0; restot = 0; shk = containers.Map();
for j = 1:ne
    if stdv(j) == 0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    D = Y(r_div,:) - Y(r_lnQ,:);
    absD = abs(D);
    if max(absD) < 1e-12, continue; end
    [Dpers, ip] = max(absD(6:end)); ip = ip + 5;
    g = Y(r_g,:); k = Y(r_k,:);
    cg = [0, cumsum(g(1:end-1))]; ck = [0, cumsum(k(1:end-1))];
    D_EC = thm*cg + thk*ck;
    resP = abs(D(ip) - D_EC(ip));
    p4tot  = p4tot  + 100*Dpers;
    restot = restot + 100*resP;
    shk(M_.exo_names{j}) = [100*Dpers, 100*resP];
end
end
function s = tern(c,a,b), if c, s = a; else, s = b; end, end
