% sd_gap_irf_decomp.m -- SHOCK-CONDITIONAL companion to diagnostics/sd_gap_decomp.m.
%
% sd_gap_decomp.m answers "what drives the GDP(E)-vs-GDP(P) discrepancy UNCONDITIONALLY"
% (stochastic simulation, variance shares). This script answers the question a policy
% audience actually asks: "for THIS shock, at THIS horizon, where does the demand impulse
% fail to show up in GVA?" -- i.e. the exact object behind a contributions chart that does
% not add up.
%
% For each requested shock it reports, on the 1-std IRF path:
%   (A) yhat_au / yhat_E / sd_gap trajectories at selected horizons + the peak;
%   (B) the GDP-E side decomposed into its seven expenditure contributions (cumulated legs,
%       in pp-of-GDP units) + the theta_E error-correction, summing to ln_Q_E;
%   (C) the GDP-P side decomposed into its six GVA contributions, summing to ln_Q;
%   (D) the sd_gap path decomposed ADDITIVELY into the same G1..G6 structural groups
%       sd_gap_decomp.m uses, via the identical AR(1-theta_E) leg filter.
% (B),(C),(D) each carry a hard reconstruction assert -- they are identities, not fits.
%
% WHY THE LEG ALGEBRA IS UNCHANGED: sd_gap = (1-theta_E)*sd_gap(-1) + dD is linear, so the
% same filtered-leg decomposition that is exact on a stochastic path is exact on an impulse
% path. Only the driving path differs. Group definitions are transcribed from
% sd_gap_decomp.m M4 (and thence SD_GAP_SPEC_v2.md M4) -- do NOT let the two drift apart.
%
% NOTE ON G5: for a shock other than eps_q/eps_nmk, G5 (sector shock wedges) is identically
% zero by construction -- there are no eps_q/eps_nmk innovations on the path. A zero G5 row
% is the expected result for eps_i, not a bug.
%
% *** DIAGNOSTIC, NOT A GATE. ***
%
% CONCURRENCY WARNING: owns dynare/au_pac/ and +au_pac/ (the shared Dynare build dir). NEVER
% run concurrently with any other gate/pin/diagnostic script -- concurrent runs silently
% produce bogus results (established project hazard).
%
% CWD: runs with CWD=dynare/ (matlab -sd dynare -batch "sd_gap_irf_decomp"); dynare/startup.m
% puts diagnostics/ on the path. The report path self-locates per CLAUDE.md.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "sd_gap_irf_decomp"
% Report: dynare/diagnostics/sd_gap_irf_decomp_report.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                  % never grade a stale workspace (check_bk.m precedent)
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
P    = @(nm) M_.params(strcmp(M_.param_names,nm));
row  = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN (shasum failed)'; end

assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'sd_gap_irf_decomp: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'sd_gap_irf_decomp');
dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

% ---- horizon convention -------------------------------------------------------------------
% Column 1 is the pre-shock zero state; column 2 is IMPACT (h=0). So horizon h sits in column
% h+2. This reproduces sd_gap_decomp.m's stochastic harness exactly (Yf(:,1)=0, the shock
% first enters at t=2), so diffz/lagz/ar1filter -- which all start their recursion at t=2 from
% a zero state -- apply unchanged.
Hirf  = 201;                     % columns => horizons 0..199
HSHOW = [0 1 2 4 8 12 20 40 80];
SHOCKS = {'eps_i','eps_c','eps_g'};

theta_E = P('theta_E');

% ---- parameters (names transcribed from sd_gap_decomp.m M2/M4) -----------------------------
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
w_qn_m=P('w_qn_m'); w_qn_nm=P('w_qn_nm'); w_qn_nmk=P('w_qn_nmk'); w_qn_dw=P('w_qn_dw'); w_qn_ag=P('w_qn_ag');
m_c=P('m_c'); m_ib=P('m_ib'); n_ib=P('n_ib'); m_ih=P('m_ih'); n_ih=P('n_ih');
m_g=P('m_g'); w_nm_g=P('w_nm_g'); m_x=P('m_x'); n_x=P('n_x'); n_c=P('n_c');
w_ib_m=P('w_ib_m'); phi_mcapex_dom=P('phi_mcapex_dom'); kappa_mqc=P('kappa_mqc');
theta_dem=P('theta_dem'); theta_dem_nmk=P('theta_dem_nmk'); phi_cap_rec=P('phi_cap_rec');
m_xres=P('m_xres'); m_xnr=P('m_xnr'); n_xres=P('n_xres'); n_xnr=P('n_xnr'); w_x_res=P('w_x_res');

L = {};
L{end+1} = '===================== sd_gap_irf_decomp (shock-conditional, REGIME=0) =====================';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param', n, ne, np);
L{end+1} = sprintf('live params: theta_E=%.6g  theta_dem=%.6g  theta_dem_nmk=%.6g  beta_dw_c=%.6g  rho_dw=%.6g  psi_qm=%.6g  psi_qm_wd=%.6g  rho_ag=%.6g', ...
                    theta_E, theta_dem, theta_dem_nmk, P('beta_dw_c'), P('rho_dw'), P('psi_qm'), P('psi_qm_wd'), P('rho_ag'));
L{end+1} = sprintf('IRF: 1-std shock, horizons 0..%d, column t <-> horizon t-1 (col 1 = pre-shock zero state).', Hirf-2);
L{end+1} = 'All contribution rows are x100 => pp of GDP (a GVA/demand weight times a log-deviation).';
L{end+1} = '';
L{end+1} = 'STATIC CONTENT COVERAGE (parameters, no simulation):';
L{end+1} = sprintf('  demand-routed GVA weight  w_qn_nm + w_qn_nmk               = %.6f', w_qn_nm + w_qn_nmk);
L{end+1} = sprintf('  UNROUTED  GVA weight      w_qn_m + w_qn_dw + w_qn_ag       = %.6f   (mining %.4f / dwellings %.4f / ag %.4f)', ...
                    w_qn_m+w_qn_dw+w_qn_ag, w_qn_m, w_qn_dw, w_qn_ag);
L{end+1} = sprintf('  per-component (m_k+n_k):  c=%.4f  ib=%.4f  ih=%.4f  gc=%.4f  gi=%.4f  x=%.4f', ...
                    m_c+n_c, m_ib+n_ib, m_ih+n_ih, m_g+w_nm_g, m_ib+n_ib, m_x+n_x);
L{end+1} = '';

try

for si = 1:numel(SHOCKS)
    sname = SHOCKS{si};
    j = sidx(sname);
    assert(~isempty(j), sprintf('shock %s not found in M_.exo_names', sname));
    if stdv(j) == 0
        L{end+1} = sprintf('=== %s SKIPPED (stderr = 0) ===', sname); %#ok<AGROW>
        continue
    end

    Y = zeros(n,Hirf);
    Y(:,2) = R(:,j)*stdv(j);
    for t = 3:Hirf, Y(:,t) = T*Y(:,t-1); end
    gv = @(v) Y(row(v), :);

    % -------- (A) headline trajectories --------
    ya = gv('yhat_au'); yE = gv('yhat_E'); sd = gv('sd_gap');
    [~, ipk] = max(abs(sd)); hpk = ipk - 2;              % horizon h sits in column h+2
    [~, ipk_ya] = max(abs(ya)); hpk_ya = ipk_ya - 2;

    L{end+1} = ''; %#ok<AGROW>
    L{end+1} = sprintf('================================ %s (1 sd) ================================', sname); %#ok<AGROW>
    L{end+1} = ''; %#ok<AGROW>
    L{end+1} = '---- (A) headline gaps (x100 = pp) ----'; %#ok<AGROW>
    L{end+1} = hdr('series', HSHOW); %#ok<AGROW>
    L{end+1} = rowline('yhat_au', ya, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('yhat_E',  yE, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('sd_gap',  sd, HSHOW); %#ok<AGROW>
    L{end+1} = sprintf('peak |sd_gap| = %+.4f at h=%d  (yhat_au there %+.4f, yhat_E there %+.4f => E/P ratio %.3f)', ...
                        sd(ipk)*100, hpk, ya(ipk)*100, yE(ipk)*100, yE(ipk)/ya(ipk)); %#ok<AGROW>
    L{end+1} = sprintf('peak |yhat_au| = %+.4f at h=%d ; yhat_E there = %+.4f => E over-response %+.1f%%', ...
                        ya(ipk_ya)*100, hpk_ya, yE(ipk_ya)*100, 100*(yE(ipk_ya)/ya(ipk_ya)-1)); %#ok<AGROW>

    % -------- (B) GDP-E side: cumulated expenditure legs --------
    d_c=gv('dln_c'); d_ib=gv('dln_ib'); d_ih=gv('dln_ih'); d_g=gv('dln_g'); d_ig=gv('dln_ig');
    d_x=gv('dln_x'); d_m=gv('dln_m');
    Ec  = cumsum(w_c *d_c);  Eib = cumsum(w_ib*d_ib); Eih = cumsum(w_ih*d_ih);
    Egc = cumsum(w_gc*d_g);  Egi = cumsum(w_gi*d_ig); Ex  = cumsum(w_x *d_x);
    Em  = cumsum(-w_m*d_m);
    ivg = gv('iv_gap');
    lnQE  = gv('ln_Q_E'); lnQdiv = gv('ln_Q_div'); lnQ = gv('ln_Q'); lnQN = gv('ln_QN');
    Esum_free = Ec+Eib+Eih+Egc+Egi+Ex+Em+ivg;              % == ln_Q_div (F2: iv enters as a level)
    caprec    = gv('cap_rec_E');                            % STAGE A: the named reconciliation line
    ECterm    = lnQE - Esum_free - caprec;                  % cumulated -theta_E*(ln_Q_E(-1)-ln_Q(-1))
    residB    = max(abs(Esum_free - lnQdiv));

    L{end+1} = ''; %#ok<AGROW>
    L{end+1} = '---- (B) GDP-E contributions (cumulated expenditure legs, pp of GDP) ----'; %#ok<AGROW>
    L{end+1} = hdr('contribution', HSHOW); %#ok<AGROW>
    L{end+1} = rowline('w_c *ln_c',   Ec,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('w_ib*ln_ib',  Eib, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('w_ih*ln_ih',  Eih, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('w_gc*ln_g',   Egc, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('w_gi*ln_ig',  Egi, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('w_x *ln_x',   Ex,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('-w_m*ln_m',   Em,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('iv_gap',      ivg, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('= ln_Q_div',  Esum_free, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('cap_rec_E',   caprec, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('theta_E EC',  ECterm, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('= ln_Q_E',    lnQE, HSHOW); %#ok<AGROW>
    L{end+1} = sprintf('(B) reconstruction max|sum legs - ln_Q_div| = %.3e  [< 1e-8]', residB); %#ok<AGROW>
    assert(residB < 1e-8, sprintf('(B) GDP-E reconstruction FAILED: %.3e', residB));

    % -------- (C) GDP-P side: GVA contributions --------
    Pm   = w_qn_m   * gv('ln_Q_m');
    Pnm  = w_qn_nm  * gv('ln_QN_nm') + gv('yhat_nm_dem');    % market = potential + demand gap (:2897)
    Pnmk = w_qn_nmk * gv('ln_Q_nmk');
    Pdw  = w_qn_dw  * gv('ln_Q_dw');
    Pag  = w_qn_ag  * gv('ln_Q_ag');
    Psum = Pm + Pnm + Pnmk + Pdw + Pag + ivg;
    residC = max(abs(Psum - lnQ));

    L{end+1} = ''; %#ok<AGROW>
    L{end+1} = '---- (C) GDP-P contributions (GVA, pp of GDP) ----'; %#ok<AGROW>
    L{end+1} = hdr('contribution', HSHOW); %#ok<AGROW>
    L{end+1} = rowline('mining',      Pm,   HSHOW); %#ok<AGROW>
    L{end+1} = rowline('market nm',   Pnm,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('non-market',  Pnmk, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('dwellings',   Pdw,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('agriculture', Pag,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('iv_gap',      ivg,  HSHOW); %#ok<AGROW>
    L{end+1} = rowline('= ln_Q',      Psum, HSHOW); %#ok<AGROW>
    L{end+1} = rowline('ln_QN (pot)', lnQN, HSHOW); %#ok<AGROW>
    L{end+1} = sprintf('(C) reconstruction max|sum GVA - ln_Q| = %.3e  [< 1e-8]', residC); %#ok<AGROW>
    assert(residC < 1e-8, sprintf('(C) GDP-P reconstruction FAILED: %.3e', residC));

    % -------- (D) sd_gap additive decomposition into G1..G6 --------
    % Group definitions transcribed verbatim from sd_gap_decomp.m M4.
    G1c  = w_c *(1-m_c-n_c)   .* d_c;
    G1ib = w_ib*(1-m_ib-n_ib) .* d_ib;
    G1ih = w_ih*(1-m_ih-n_ih) .* d_ih;
    G1gc = w_gc*(1-m_g-w_nm_g).* d_g;
    G1gi = w_gi*(1-m_ib-n_ib) .* d_ig;
    % STAGE D-1 (2026-08-04): the export leg is now valued at resource-vs-non-resource content,
    % so the UNCOVERED export content is total export demand minus what the split actually routes
    % to market+non-market. Collapses to w_x*(1-m_x-n_x)*d_x when m_xres==m_xnr and n_xres==n_xnr.
    d_x_res = gv('dln_x_res');
    G1x  = w_x *((1-m_xnr-n_xnr).*d_x - w_x_res*((m_xres-m_xnr)+(n_xres-n_xnr)).*d_x_res);
    G1 = G1c+G1ib+G1ih+G1gc+G1gi+G1x;
    G2 = -w_m*d_m;

    dlnQm  = diffz(gv('ln_Q_m'),  Hirf);
    dlnQag = diffz(gv('ln_Q_ag'), Hirf);
    dlnQdw = diffz(gv('ln_Q_dw'), Hirf);
    G3a = -w_qn_m*dlnQm - w_qn_ag*dlnQag;
    G3b = -w_qn_dw*dlnQdw;

    yhatnmdem = gv('yhat_nm_dem');   ynmd_lag  = lagz(yhatnmdem, Hirf);
    yhatnmkdem= gv('yhat_nmk_dem');  ynmkd_lag = lagz(yhatnmkdem, Hirf);
    dqnmabs   = diffz(gv('qn_m_abs'), Hirf);
    % STAGE A (2026-08-04): scaled by (1-phi_cap_rec) -- ln_Q_E now carries cap_rec_E, the
    % expenditure-side mirror of these same two drains, so at phi_cap_rec=1 the group cancels
    % identically. Kept as a live row (not deleted) so phi_cap_rec=0 still reproduces the
    % pre-Stage-A attribution. kappa_mqc's leg is not mirrored.
    G4 = (1-phi_cap_rec)*(theta_dem*ynmd_lag + theta_dem_nmk*ynmkd_lag) + kappa_mqc*dqnmabs;

    % eps_q / eps_nmk innovation paths: an IRF of shock j carries an innovation ONLY in
    % column 2 and only for j itself, so these are zero unless sname is eps_q / eps_nmk.
    eps_q_full   = zeros(1,Hirf); eps_nmk_full = zeros(1,Hirf);
    if strcmp(sname,'eps_q'),   eps_q_full(2)   = stdv(j); end
    if strcmp(sname,'eps_nmk'), eps_nmk_full(2) = stdv(j); end
    G5 = -w_qn_nm*diffz(eps_q_full,Hirf) - w_qn_nmk*diffz(eps_nmk_full,Hirf);

    g6_coef = w_ib*w_ib_m*(m_ib+n_ib-phi_mcapex_dom);
    G6 = g6_coef * gv('dln_ib_m');

    gnames = {'G1 uncovered content','G2 imports','G3a mining+ag VA','G3b dwellings VA', ...
              'G4 reconcil. ECs','G5 sector shocks','G6 mining-capex'};
    glegs  = {G1,G2,G3a,G3b,G4,G5,G6};
    FG = cell(1,numel(glegs));
    sumFG = zeros(1,Hirf);
    for k = 1:numel(glegs)
        FG{k} = ar1filter(theta_E, glegs{k}, Hirf);
        sumFG = sumFG + FG{k};
    end
    residD = max(abs(sumFG - sd));

    L{end+1} = ''; %#ok<AGROW>
    L{end+1} = '---- (D) sd_gap decomposed additively into G1..G6 (pp of GDP; rows sum to sd_gap) ----'; %#ok<AGROW>
    L{end+1} = hdr('group', HSHOW); %#ok<AGROW>
    for k = 1:numel(glegs)
        L{end+1} = rowline(gnames{k}, FG{k}, HSHOW); %#ok<AGROW>
    end
    L{end+1} = rowline('= sd_gap', sumFG, HSHOW); %#ok<AGROW>
    L{end+1} = sprintf('(D) reconstruction max|sum G - sd_gap| = %.3e  [< 1e-8]', residD); %#ok<AGROW>
    assert(residD < 1e-8, sprintf('(D) sd_gap group reconstruction FAILED: %.3e', residD));

    % share of sd_gap at its own peak horizon (exact -- the rows are additive)
    L{end+1} = sprintf('shares at the peak-|sd_gap| horizon h=%d (sd_gap = %+.4f pp):', hpk, sd(ipk)*100); %#ok<AGROW>
    for k = 1:numel(glegs)
        L{end+1} = sprintf('   %-22s %+8.4f pp   %+7.1f%% of sd_gap', gnames{k}, FG{k}(ipk)*100, 100*FG{k}(ipk)/sd(ipk)); %#ok<AGROW>
    end
    % each group's own peak contribution, wherever it falls
    L{end+1} = 'each group''s own peak contribution (value, horizon):'; %#ok<AGROW>
    for k = 1:numel(glegs)
        [~, ik] = max(abs(FG{k}));
        L{end+1} = sprintf('   %-22s %+8.4f pp  at h=%d', gnames{k}, FG{k}(ik)*100, ik-2); %#ok<AGROW>
    end
end

catch ME
    L{end+1} = '';
    L{end+1} = sprintf('*** sd_gap_irf_decomp FAILED: %s ***', ME.message);
    L{end+1} = '(report above reflects everything computed before the failure -- evidence-preserving)';
    txt = strjoin(L,'\n');
    rpt = fullfile(fileparts(mfilename('fullpath')), 'sd_gap_irf_decomp_report.txt');
    fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
    fprintf('\n%s\n', txt);
    rethrow(ME);
end

L{end+1} = '';
L{end+1} = 'sd_gap_irf_decomp: ALL RECONSTRUCTION ASSERTS (B),(C),(D) PASSED for every shock above.';
L{end+1} = '==========================================================================================';
txt = strjoin(L,'\n');
rpt = fullfile(fileparts(mfilename('fullpath')), 'sd_gap_irf_decomp_report.txt');
fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\n%s\n', txt);
fprintf('\nsd_gap_irf_decomp PASSED. Report: %s\n', rpt);

% ===================== local functions =====================
function s = hdr(label, HSHOW)
    s = sprintf('%-22s', label);
    for k = 1:numel(HSHOW), s = [s sprintf('%9s', sprintf('h=%d',HSHOW(k)))]; end %#ok<AGROW>
end

function s = rowline(label, x, HSHOW)
% horizon h sits in column h+2 (column 1 = pre-shock zero state, column 2 = impact h=0)
    s = sprintf('%-22s', label);
    for k = 1:numel(HSHOW), s = [s sprintf('%9.4f', x(HSHOW(k)+2)*100)]; end %#ok<AGROW>
end

function d = diffz(x, H)
% d(t) = x(t)-x(t-1) for t=2:H; d(1)=0. Matches sd_gap_decomp.m exactly.
    d = zeros(size(x));
    d(2:H) = x(2:H) - x(1:H-1);
end

function y = lagz(x, H)
% y(t) = x(t-1), y(1)=0.
    y = zeros(size(x));
    y(2:H) = x(1:H-1);
end

function F = ar1filter(theta, leg, H)
% F(t) = (1-theta)*F(t-1) + leg(t), F(1)=0, t=2:H. Matches sd_gap_decomp.m exactly.
    F = zeros(size(leg));
    for t = 2:H
        F(t) = (1-theta)*F(t-1) + leg(t);
    end
end
