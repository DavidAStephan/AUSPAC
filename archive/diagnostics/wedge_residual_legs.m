% wedge_residual_legs.m -- WHAT IS THE NON-EC WEDGE MADE OF, LEG BY LEG?
%
% THE QUESTION (register 1.-15(C), the named next step): wedge_ec_attribution splits the
% demand-vs-GVA wedge D = ln_Q_div - ln_Q into EC-DRAIN + RESIDUAL, and found the RESIDUAL
% CONCENTRATED in a handful of nominal/investment shocks (eps_ib_nm, eps_pib, eps_pQ_nm,
% eps_w, eps_COE, eps_lev). But it prints only the total and the largest single term of the
% 6-way attribution. This script opens the RESIDUAL up: an EXACT leg-level decomposition of
% D, so that for each concentrated-residual shock we can read WHICH expenditure leg's
% gross-vs-content wedge carries it, how much the import/iad offset covers, and what is left.
%
% ⚠ STANDING WARNINGS, inherited and binding:
%   - EC% IS NOT A TRIAGE KEY (register 1.-14(A)). The EC drain is printed as one term of the
%     decomposition because the algebra needs it; its share diagnoses nothing.
%   - theta_dem = 0.05 is SETTLED (register 1.-4, spectrum-load-bearing). No parameter is
%     changed here, no counterfactual run. This is accounting on the live model's own IRFs.
%   - The eps_q/eps_nmk identity injections are DISCLOSED-OPEN by ruling (register 1.-13);
%     they appear as a term because the algebra needs them, not as a worklist item.
%
% THE DECOMPOSITION, exact and asserted. From the live equations:
%   ln_Q     = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk
%              + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag                      (:2413)
%   yhat_nm_dem  = ln_Q_nm_dem - w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs + w_qn_nm*eps_q
%   w_qn_nmk*ln_Q_nmk = ln_Q_nmk_dem + w_qn_nmk*eps_nmk        (via yhat_nmk_dem definition)
%   ln_Q_nm_dem / ln_Q_nmk_dem = cumulated content-weighted demand legs minus the EC drains
%                                                                       (:3001, :3034)
%   ln_Q_div = cumulated gross demand legs + iv_gap + iv_ag + iv_m
% so, cancelling iv_gap and cumulating leg by leg,
%
%   D = ln_Q_div - ln_Q
%     =   LEG_c + LEG_ib + LEG_ih + LEG_g + LEG_ig + LEG_x + LEG_m     per-leg gross-content wedges
%       + EC_DRAIN                                                     theta_dem/theta_dem_nmk cumsum
%       + KAPPA                                                        kappa_mqc*qn_m_abs (0 if retired)
%       - INJ_q - INJ_nmk                                              the identity injections
%       + (iv_m  - w_qn_m *ln_Q_m )                                    MINING net of Stage O/O-CAP
%       + (      - w_qn_dw*ln_Q_dw)                                    DWELLINGS
%       + (iv_ag - w_qn_ag*ln_Q_ag)                                    AGRIC net of Stage M
%
% where each LEG_k is the cumulated difference between the gross ln_Q_div leg and the SUM of
% the market and non-market content legs for that component, transcribed from :3001/:3034.
% The reconstruction |D - SUM| is asserted < 1e-10 at EVERY horizon for EVERY shock, so a
% transcription drift fails loudly instead of printing wrong attributions (house standard --
% same assert class as demand_va_wedge_table).
%
% The M leg is additionally split into its two economic halves:
%   M_actual = (phi_msub - 1) * w_m * dln_m          -> 0 exactly at phi_msub = 1: actual
%              import deviations CANCEL between the gross and content sides
%   M_iad    = -phi_msub*w_m*(w_m_ne*beta_m_ne*iad + w_m_e*beta_m_e*iad_e)
%              -> the content side nets PREDICTED imports (absorption-driven), so what the M
%              leg contributes to D is minus the iad-predicted import response
% A component leg's wedge is therefore "unrouted content x its own demand", and the iad term
% is the economy-wide import cover for all legs at once -- the split shows how much of each
% shock's leg wedge the import prediction offsets, and at what horizon.
%
% Read-only w.r.t. the model. Self-locating report. CONCURRENCY: owns archive/au_pac/ and
% +au_pac/ -- NEVER run concurrently with another gate/pin/diagnostic.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "wedge_residual_legs"
% Report: archive/diagnostics/wedge_residual_legs_report.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                   % never grade a stale workspace
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);

assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'wedge_residual_legs: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'wedge_residual_legs');

dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN (shasum failed)'; end

H = 202;                                        % h = 0 .. 200 sits in columns 2 .. 202

% ---- parameters, all read from the compiled model (never typed) ----
th_m = P('theta_dem');  th_k = P('theta_dem_nmk');
w_c  = P('w_c');  w_ib = P('w_ib'); w_ih = P('w_ih'); w_gc = P('w_gc');
w_gi = P('w_gi'); w_x  = P('w_x');  w_m  = P('w_m');
m_cnr = P('m_cnr'); m_crent = P('m_crent'); s_crent = P('s_crent');
m_ib  = P('m_ib');  m_ih = P('m_ih'); m_g = P('m_g'); m_gi = P('m_gi');
m_xoth = P('m_xoth'); m_xres = P('m_xres'); m_xag = P('m_xag');
n_cnr = P('n_cnr'); n_crent = P('n_crent');
n_ib  = P('n_ib');  n_ih = P('n_ih'); n_gi = P('n_gi'); w_nm_g = P('w_nm_g');
n_xoth = P('n_xoth'); n_xres = P('n_xres'); n_xag = P('n_xag');
w_ib_m = P('w_ib_m');
phi_mcapex_dom = P('phi_mcapex_dom'); phi_mcapex_nmk = P('phi_mcapex_nmk');
phi_msub = P('phi_msub'); w_m_ne = P('w_m_ne'); w_m_e = P('w_m_e');
beta_m_ne = P('beta_m_ne'); beta_m_e = P('beta_m_e');
kappa_mqc = P('kappa_mqc');
w_qn_m = P('w_qn_m'); w_qn_nm = P('w_qn_nm'); w_qn_nmk = P('w_qn_nmk');
w_qn_dw = P('w_qn_dw'); w_qn_ag = P('w_qn_ag');
w_x_res = P('w_x_res'); w_x_ag_val = P('w_x_ag_val');

LEGNAMES = {'C leg','IB leg','IH leg','G leg','IG leg','X leg','M leg (iad)','M leg (actual)', ...
            'EC-DRAIN','inj eps_q','inj eps_nmk','kappa_mqc', ...
            'MINING net','DWELLINGS','AGRIC net'};
NL = numel(LEGNAMES);

S_ = struct('name',{},'Dpers',{},'hP',{},'resP',{},'ecShare',{},'terms',{},'paths',{},'D',{});

HGRID = [0 2 4 8 12 20 40 200];                 % horizons for the path print

for j = 1:ne
    if stdv(j) == 0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    gv = @(v) Y(row(v), :);

    lnQ    = gv('ln_Q');
    lnQdiv = gv('ln_Q_div');
    D      = lnQdiv - lnQ;

    absD  = abs(D);
    peakD = max(absD);
    if peakD < 1e-12, continue; end

    % ---- flows (all IRF deviations; BGP drift constants are zero in deviation space) ----
    dc  = gv('dln_c');   dib = gv('dln_ib');  dih = gv('dln_ih');
    dg  = gv('dln_g');   dig = gv('dln_ig');  dx  = gv('dln_x');   dm = gv('dln_m');
    dkdw = gv('dln_k_dw_use');
    dxres = gv('dln_x_res_use');  dxag = gv('dln_x_ag_use');
    dibm  = gv('dln_ib_m');
    dmne  = gv('dln_m_ne');  dme = gv('dln_m_e');
    iad   = gv('iad');       iade = gv('iad_e');

    % ---- per-leg gross-minus-content flow wedges (transcribed from :3001/:3034 vs ln_Q_div) ----
    f = zeros(NL, H);
    % C: gross w_c*dc ; content (m_cnr+n_cnr)*w_c*dc + w_c*s_crent*((m_crent-m_cnr)+(n_crent-n_cnr))*dkdw
    f(1,:) = w_c*(1 - m_cnr - n_cnr)*dc ...
             - w_c*s_crent*((m_crent - m_cnr) + (n_crent - n_cnr))*dkdw;
    % IB: gross w_ib*dib ; content (m_ib+n_ib)*w_ib*(dib - w_ib_m*dibm)
    %                              + w_ib*(phi_mcapex_dom+phi_mcapex_nmk)*w_ib_m*dibm
    f(2,:) = w_ib*(1 - m_ib - n_ib)*dib ...
             + w_ib*((m_ib + n_ib) - (phi_mcapex_dom + phi_mcapex_nmk))*w_ib_m*dibm;
    % IH
    f(3,:) = w_ih*(1 - m_ih - n_ih)*dih;
    % G: content m_g (market) + w_nm_g (non-market)
    f(4,:) = w_gc*(1 - m_g - w_nm_g)*dg;
    % IG
    f(5,:) = w_gi*(1 - m_gi - n_gi)*dig;
    % X: generic leg + the resources and farm re-based legs
    f(6,:) = w_x*(1 - m_xoth - n_xoth)*dx ...
             - w_x*w_x_res   *((m_xres - m_xoth) + (n_xres - n_xoth))*dxres ...
             - w_x*w_x_ag_val*((m_xag  - m_xoth) + (n_xag  - n_xoth))*dxag;
    % M, split: content nets phi_msub*w_m*(w_m_ne*(dmne - beta_m_ne*iad) + w_m_e*(dme - beta_m_e*iade));
    % gross nets w_m*dm. iad half vs actual-imports half printed separately.
    f(7,:) = -phi_msub*w_m*(w_m_ne*beta_m_ne*iad + w_m_e*beta_m_e*iade);
    f(8,:) = -w_m*dm + phi_msub*w_m*(w_m_ne*dmne + w_m_e*dme);

    % ---- cumulate the flow legs into level contributions to D ----
    Lc = cumsum(f(1:8,:), 2);

    % ---- non-leg terms (levels already) ----
    g  = gv('yhat_nm_dem');  k = gv('yhat_nmk_dem');
    cg = [0, cumsum(g(1:end-1))];  ck = [0, cumsum(k(1:end-1))];
    EC = th_m*cg + th_k*ck;                     % EC contribution to D (same construction as
                                                % wedge_ec_attribution, same impact falsifier)
    assert(abs(EC(2)) < 1e-14, sprintf(['wedge_residual_legs: EC contribution nonzero at ' ...
        'impact for %s (%.3e) -- the cumulative sum is mis-lagged.'], M_.exo_names{j}, EC(2)));

    KAP  = kappa_mqc*gv('qn_m_abs');
    % identity injections: eps_q enters yhat_nm_dem as +w_qn_nm*eps_q (impact column only)
    inj_q   = zeros(1,H);  inj_k = zeros(1,H);
    iq = find(strcmp(M_.exo_names,'eps_q'),1);  ik = find(strcmp(M_.exo_names,'eps_nmk'),1);
    if j == iq, inj_q(2) = w_qn_nm *stdv(j); end
    if j == ik, inj_k(2) = w_qn_nmk*stdv(j); end

    MIN_ = gv('iv_m')  - w_qn_m *gv('ln_Q_m');
    DWL_ =             - w_qn_dw*gv('ln_Q_dw');
    AGR_ = gv('iv_ag') - w_qn_ag*gv('ln_Q_ag');

    TERMS = [Lc; EC; -inj_q; -inj_k; KAP; MIN_; DWL_; AGR_];

    % ---- THE assert: exact reconstruction at every horizon ----
    resid = max(abs(D - sum(TERMS,1)));
    assert(resid < 1e-10, sprintf(['wedge_residual_legs: leg attribution does not reconstruct ' ...
        'for %s (resid %.3e >= 1e-10). A leg of ln_Q_div / dln_Q_nm_dem / dln_Q_nmk_dem changed ' ...
        'and this transcription was not updated -- that is exactly what this assert is for.'], ...
        M_.exo_names{j}, resid));

    % persistent peak, same convention as the ranked table (h>=4 maximum)
    [Dpers, ip] = max(absD(6:end)); ip = ip + 5;

    q = numel(S_)+1;
    S_(q).name    = M_.exo_names{j};
    S_(q).Dpers   = 100*Dpers;
    S_(q).hP      = ip - 2;
    S_(q).resP    = 100*abs(D(ip) - EC(ip));
    S_(q).ecShare = 100*EC(ip)/D(ip);
    S_(q).terms   = 100*TERMS(:,ip);            % every term at @h, pp of GDP
    S_(q).paths   = 100*[TERMS(:, HGRID+2); D(HGRID+2)];
    S_(q).D       = 100*D(ip);
end

% ---- detail set: top shocks by NON-EC residual, computed at run time (no hardcoded list;
%      hardcoded baselines have decoupled from this model three times -- CLAUDE.md) ----
NDETAIL = 12;
[~, orr] = sort([S_.resP], 'descend');
det = orr(1:min(NDETAIL,numel(orr)));

% ================================== REPORT ==================================
L = {};
L{end+1} = '========== THE NON-EC WEDGE, LEG BY LEG (the register 1.-15(C) next step) ==========';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param   REGIME=0   theta_dem=%.4f  theta_dem_nmk=%.4f', ...
                   n, ne, np, th_m, th_k);
L{end+1} = '';
L{end+1} = 'D = ln_Q_div - ln_Q decomposed EXACTLY (asserted < 1e-10 at every horizon) into:';
L{end+1} = '  per-leg gross-vs-content wedges (C/IB/IH/G/IG/X), the import leg split into its';
L{end+1} = '  iad-predicted half and its actual-imports half, the theta_dem/theta_dem_nmk EC drain,';
L{end+1} = '  the eps_q/eps_nmk identity injections, kappa_mqc, and the three supply-sector nets';
L{end+1} = '  (MINING net of iv_m, DWELLINGS, AGRIC net of iv_ag).';
L{end+1} = '';
L{end+1} = 'HOW TO READ A LEG ROW: "C leg" = w_c*(1-m_cnr-n_cnr)*cum(dln_c) etc -- the part of that';
L{end+1} = 'component''s demand that is NOT routed to market or non-market VA content, cumulated.';
L{end+1} = 'The routed destinations are imports (covered by the M(iad) row when the prediction';
L{end+1} = 'responds), net product taxes (NO door exists), and supply-sector content (dwellings';
L{end+1} = 'rent, mining, farm -- their VA rows move only if the sector actually responds).';
L{end+1} = 'At phi_msub = 1 the M(actual) row is 0 by construction: actual import deviations';
L{end+1} = 'cancel between the two aggregates, and only the iad PREDICTION nets the leg wedges.';
L{end+1} = '';
L{end+1} = '⚠ EC-DRAIN is printed because the algebra needs it. It is NOT a triage key (1.-14(A)),';
L{end+1} = 'and theta_dem is settled (1.-4). The worklist object is everything EXCEPT that row.';
L{end+1} = '';
L{end+1} = sprintf('Detail set: top %d shocks by non-EC residual at the persistent peak (computed', numel(det));
L{end+1} = 'this run, not hardcoded).';

for q = det
    a = S_(q);
    L{end+1} = '';
    L{end+1} = repmat('=',1,100); %#ok<AGROW>
    L{end+1} = sprintf('%s   p4+ D = %+8.4f pp @h=%d   non-EC residual = %7.4f pp   (EC%% %.1f -- not a key)', ...
                       a.name, a.D, a.hP, a.resP, a.ecShare); %#ok<AGROW>
    L{end+1} = repmat('-',1,100); %#ok<AGROW>
    hdr = sprintf('%-15s %+10s |', 'term', sprintf('@h=%d',a.hP));
    for hh = HGRID, hdr = [hdr sprintf(' %8s', sprintf('h=%d',hh))]; end %#ok<AGROW>
    L{end+1} = hdr; %#ok<AGROW>
    [~, oT] = sort(abs(a.terms), 'descend');
    for t = oT'
        if max(abs(a.paths(t,:))) < 5e-5 && abs(a.terms(t)) < 5e-5, continue; end
        ln_ = sprintf('%-15s %+10.4f |', LEGNAMES{t}, a.terms(t));
        for hi = 1:numel(HGRID), ln_ = [ln_ sprintf(' %+8.4f', a.paths(t,hi))]; end %#ok<AGROW>
        L{end+1} = ln_; %#ok<AGROW>
    end
    ln_ = sprintf('%-15s %+10.4f |', 'D (total)', a.D);
    for hi = 1:numel(HGRID), ln_ = [ln_ sprintf(' %+8.4f', a.paths(end,hi))]; end
    L{end+1} = ln_; %#ok<AGROW>
end

L{end+1} = '';
L{end+1} = repmat('=',1,100);
L{end+1} = 'ALL-SHOCK LEG TOTALS at each shock''s own persistent peak (columns = decomposition terms,';
L{end+1} = 'summed |value| across all non-inert shocks) -- where the aggregate non-EC wedge lives:';
tot = zeros(NL,1);
for q = 1:numel(S_), tot = tot + abs(S_(q).terms); end
[~, oT] = sort(tot, 'descend');
for t = oT'
    L{end+1} = sprintf('   %-16s %10.4f pp', LEGNAMES{t}, tot(t)); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = sprintf('%d shocks attributed (inert skipped). Reconstruction asserted < 1e-10 for all, all h.', numel(S_));

outfile = fullfile(fileparts(mfilename('fullpath')), 'wedge_residual_legs_report.txt');
fid = fopen(outfile,'w');
for i = 1:numel(L), fprintf(fid, '%s\n', L{i}); end
fclose(fid);
for i = 1:numel(L), fprintf('%s\n', L{i}); end
fprintf('\nwedge_residual_legs PASSED. Report: %s\n', outfile);
