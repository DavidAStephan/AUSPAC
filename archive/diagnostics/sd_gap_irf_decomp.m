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
% CONCURRENCY WARNING: owns archive/au_pac/ and +au_pac/ (the shared Dynare build dir). NEVER
% run concurrently with any other gate/pin/diagnostic script -- concurrent runs silently
% produce bogus results (established project hazard).
%
% CWD: runs with CWD=archive/ (matlab -sd archive -batch "sd_gap_irf_decomp"); archive/startup.m
% puts diagnostics/ on the path. The report path self-locates per CLAUDE.md.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "sd_gap_irf_decomp"
% Report: archive/diagnostics/sd_gap_irf_decomp_report.txt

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
% ---- SHOCK COVERAGE (rewritten 2026-08-04, after a prioritisation correction) ----
% The requirement is an IDENTITY IN SIMULATION: dGDP-E == dGDP-P, SHOCK BY SHOCK, HORIZON BY
% HORIZON. This script previously reported three shocks (eps_i/eps_c/eps_g), and an earlier pass
% extended that to ten chosen by their share of unconditional sd_gap VARIANCE. Both were the wrong
% frame. Variance share is a function of the calibrated stderr; it says how much a shock moves the
% unconditional wedge, NOT whether the accounting closes for it. A shock with a tiny stderr and a
% -118% E/P ratio is a first-order accounting failure that a variance ranking hides. Every metric
% below is SCALE-FREE (a ratio of two IRF responses), so stderr drops out entirely.
%
% So: the CENSUS runs over EVERY shock with a nonzero stderr and ranks by the size of the
% accounting error. DETAIL_SHOCKS get the full (A)-(D) tables. The (B)/(C)/(D) reconstruction
% asserts fire for EVERY shock in the census, not only the detailed ones -- so the identity
% algebra is verified across the whole shock space, which it never was before.
DETAIL_SHOCKS = {'eps_i','eps_c','eps_g','eps_q','eps_q_m','eps_ag','eps_pcom','eps_m_ne','eps_s','eps_cn', ...
                 'eps_ib_m','eps_ig','eps_ih','eps_pih','eps_pdw', ...
                 'eps_wnmk','eps_pg','eps_w','eps_pQ_nm'};   % 2026-08-04: the open worklist
SHOCKS = M_.exo_names(:)';   % census = ALL shocks; stderr==0 ones are skipped in-loop

theta_E = P('theta_E');

% ---- parameters (names transcribed from sd_gap_decomp.m M2/M4) -----------------------------
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
w_qn_m=P('w_qn_m'); w_qn_nm=P('w_qn_nm'); w_qn_nmk=P('w_qn_nmk'); w_qn_dw=P('w_qn_dw'); w_qn_ag=P('w_qn_ag');
m_c=P('m_c'); m_ib=P('m_ib'); n_ib=P('n_ib'); m_ih=P('m_ih'); n_ih=P('n_ih');
% PHASE 1 (2026-08-04): the gi leg has its OWN content and no longer borrows m_ib/n_ib.
% m_ib is now BUSINESS GFCF (ex-residential ex-general-government). Reading m_ib here would
% reproduce exactly the double-count the .mod change removed -- and the (D) reconstruction
% assert catches it, which is how this was found.
m_gi=P('m_gi'); n_gi=P('n_gi');
m_g=P('m_g'); w_nm_g=P('w_nm_g'); m_x=P('m_x'); n_x=P('n_x'); n_c=P('n_c');
w_ib_m=P('w_ib_m'); phi_mcapex_dom=P('phi_mcapex_dom'); phi_mcapex_nmk=P('phi_mcapex_nmk'); kappa_mqc=P('kappa_mqc');
theta_dem=P('theta_dem'); theta_dem_nmk=P('theta_dem_nmk'); phi_sup_rec=P('phi_sup_rec');
phi_cap_rec=0; if any(strcmp(M_.param_names,'phi_cap_rec')), phi_cap_rec=P('phi_cap_rec'); end   % cap_rec_E DELETED 2026-08-08 (theta-zero closure: the mirror had frozen at 0)
m_xres=P('m_xres'); m_xnr=P('m_xnr'); n_xres=P('n_xres'); n_xnr=P('n_xnr'); w_x_res=P('w_x_res');
m_xoth=P('m_xoth'); n_xoth=P('n_xoth'); m_xag=P('m_xag'); n_xag=P('n_xag'); w_x_ag_val=P('w_x_ag_val');
s_crent=P('s_crent'); m_cnr=P('m_cnr'); m_crent=P('m_crent'); n_cnr=P('n_cnr'); n_crent=P('n_crent');
phi_msub=P('phi_msub'); w_m_ne=P('w_m_ne'); w_m_e=P('w_m_e'); beta_m_ne=P('beta_m_ne'); beta_m_e=P('beta_m_e');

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
                    m_c+n_c, m_ib+n_ib, m_ih+n_ih, m_g+w_nm_g, m_gi+n_gi, m_x+n_x);
L{end+1} = '';

% census accumulators
CEN = struct('name',{},'ratio_pk',{},'over_pk',{},'worst_rel',{},'worst_h',{},'domg',{},'domshare',{},'noeffect',{},'netpk',{},'g1pk',{},'g2pk',{},'free_rel',{},'free_degen',{});

try

for si = 1:numel(SHOCKS)
    sname = SHOCKS{si};
    j = sidx(sname);
    assert(~isempty(j), sprintf('shock %s not found in M_.exo_names', sname));
    if stdv(j) == 0
        continue   % stderr==0: no IRF, nothing to test
    end

    LD = {};                      % detail lines for this shock; appended to L only if detailed
    Y = zeros(n,Hirf);
    Y(:,2) = R(:,j)*stdv(j);
    for t = 3:Hirf, Y(:,t) = T*Y(:,t-1); end
    gv = @(v) Y(row(v), :);

    % -------- (A) headline trajectories --------
    ya = gv('yhat_au'); yE = gv('yhat_E'); sd = gv('sd_gap');
    [~, ipk] = max(abs(sd)); hpk = ipk - 2;              % horizon h sits in column h+2
    [~, ipk_ya] = max(abs(ya)); hpk_ya = ipk_ya - 2;

    % ---- CENSUS METRICS (scale-free; stderr cancels in every ratio) ----
    % over_pk   : E over-response at the shock's own peak output effect -- the headline number.
    % worst_rel : max_h |sd_gap(h)| / max_h |yhat_au(h)|. This is the "horizon by horizon" test --
    %             the WORST accounting error anywhere on the path, normalised by the shock's own
    %             output effect so it is comparable across shocks. A peak-only metric can read
    %             clean while the identity fails badly at some other horizon.
    denom_ya    = max(abs(ya));
    [wr, iwr]   = max(abs(sd));
    % ---- PHASE 4 (2026-08-04): a theta_E-INVARIANT companion metric ----
    % ⚠ WHY THIS EXISTS. WORST% above is partly a function of theta_E, the speed at which ln_Q_E
    % error-corrects TOWARD ln_Q. Raising theta_E shrinks sd_gap by fiat without closing any
    % accounting -- theta_E=0.30 was measured at census mean 7.88 against the live 10.34, the best
    % of anything tried, and it is MEANINGLESS. In the limit theta_E -> 1 drives WORST% to zero on
    % a model whose accounting is unchanged. A metric that can be improved by turning a damping
    % knob cannot be the programme's target, so it needs a companion that cannot.
    %
    % D = ln_Q_div - ln_Q is the FREE per-period accounting wedge: the raw discrepancy between the
    % expenditure aggregate and the production aggregate, BEFORE the theta_E filter. No theta_E
    % appears in either term. sd_gap is D put through an AR(1-theta_E) recursion (sd_gap_decomp M2
    % proves the link exactly), so D is what the accounting actually gets wrong and sd_gap is D
    % after damping.
    %
    % The DENOMINATOR is changed too, and for a second, independent reason. max|yhat_au| is
    % degenerate on cancellation shocks -- eps_wnmk's individual expenditure legs are ~7x its net
    % output effect (w_ib*ln_ib -0.0102 pp against a peak yhat_au of -0.0014 pp), so a wedge that
    % is small relative to the gross movement reads as enormous relative to the net one. Both
    % numbers are true and they answer different questions: FREE% asks "what fraction of the
    % expenditure movement is unaccounted for", WORST% asks "how wrong is the output gap".
    % Report both; neither supersedes the other.
    D_free      = gv('ln_Q_div') - gv('ln_Q');
    denom_gross = max(abs(gv('ln_Q_div')));
    % A shock with NO output effect at all (yhat_au identically 0) makes every ratio 0/0. Nine
    % shocks are in this class -- they are measurement/rule/prudential residuals that never reach
    % ln_Q. They are TRIVIALLY closed (sd_gap is 0 too), not NaN, and must not be read as failures.
    NOEFFECT = (denom_ya < 1e-12);
    if NOEFFECT
        over_pk_v = 0; ratio_pk_v = 1; worst_rel_v = 0;
    else
        over_pk_v   = 100*(yE(ipk_ya)/ya(ipk_ya) - 1);
        ratio_pk_v  = yE(ipk_ya)/ya(ipk_ya);
        worst_rel_v = 100*wr/denom_ya;
    end
    % FREE%: theta_E-invariant, gross-normalised. Guarded separately from NOEFFECT -- a shock can
    % move expenditure legs that cancel in ln_Q_div (denom_gross ~ 0) while still moving output,
    % and vice versa, so the two metrics do not share a degeneracy.
    % ⚠ WHAT FREE% ACTUALLY EXPOSES -- measured, after a first explanation was refuted.
    % The initial guess was that FREE% would degenerate on pure-potential shocks via a
    % near-zero ln_Q_div. A <5%% guard was added to flag that and it FIRED ON NOTHING, so the
    % guess was wrong. probe_free_metric.m then measured the peaks directly (x100, pp of GDP):
    %
    %   shock      yhat_au    ln_Q   ln_Q_div   D=div-Q   sd_gap   WORST%%   FREE%%
    %   eps_nmk     0.1311  0.1311     0.0231    0.1542   0.0018     1.4    668.9
    %   eps_q       0.2687  0.2687     0.0982    0.3160   0.0047     1.8    321.7
    %   eps_nt      0.0773  0.3067     0.1359    0.1738   0.0014     1.9    127.9
    %
    % ln_Q_div is NOT small -- it is 5.7x smaller than ln_Q, which is the point. Production
    % moves and expenditure does not follow: a first-order accounting failure. And sd_gap is
    % nonetheless 1.4%% of yhat_au, so WORST%% reports eps_nmk as very nearly CLOSED.
    %
    % The absorber is not theta_E alone. sd_gap responds to the GROWTH wedge dD, so a wedge
    % that opens once and then persists as a LEVEL contributes nothing ongoing; and Stage A's
    % cap_rec_E adds a production-side mirror directly into ln_Q_E, so ln_Q_E can track ln_Q
    % without the expenditure legs ever accounting for the movement. Both are legitimate and
    % adjudicated, and both mean the headline metric UNDER-REPORTS the raw discrepancy on
    % supply-side shocks -- by a factor of ~480 for eps_nmk.
    %
    % So FREE%% is not a cleaner WORST%%. It answers a different question, and on this shock
    % class it is the one that matters: WORST%% asks whether the OUTPUT GAP is right, FREE%%
    % asks whether the EXPENDITURE ACCOUNT actually did the work. Report both, always.
    if denom_gross < 1e-12
        free_rel_v = 0; free_degen = true;
    else
        free_rel_v = 100*max(abs(D_free))/denom_gross;
        free_degen = false;   % the <5% guard fired on nothing; see the note above
    end

    LD{end+1} = ''; %#ok<AGROW>
    LD{end+1} = sprintf('================================ %s (1 sd) ================================', sname); %#ok<AGROW>
    LD{end+1} = ''; %#ok<AGROW>
    LD{end+1} = '---- (A) headline gaps (x100 = pp) ----'; %#ok<AGROW>
    LD{end+1} = hdr('series', HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('yhat_au', ya, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('yhat_E',  yE, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('sd_gap',  sd, HSHOW); %#ok<AGROW>
    LD{end+1} = sprintf('peak |sd_gap| = %+.4f at h=%d  (yhat_au there %+.4f, yhat_E there %+.4f => E/P ratio %.3f)', ...
                        sd(ipk)*100, hpk, ya(ipk)*100, yE(ipk)*100, yE(ipk)/ya(ipk)); %#ok<AGROW>
    LD{end+1} = sprintf('peak |yhat_au| = %+.4f at h=%d ; yhat_E there = %+.4f => E over-response %+.1f%%', ...
                        ya(ipk_ya)*100, hpk_ya, yE(ipk_ya)*100, 100*(yE(ipk_ya)/ya(ipk_ya)-1)); %#ok<AGROW>

    % -------- (B) GDP-E side: cumulated expenditure legs --------
    d_c=gv('dln_c'); d_ib=gv('dln_ib'); d_ih=gv('dln_ih'); d_g=gv('dln_g'); d_ig=gv('dln_ig');
    d_x=gv('dln_x'); d_m=gv('dln_m');
    Ec  = cumsum(w_c *d_c);  Eib = cumsum(w_ib*d_ib); Eih = cumsum(w_ih*d_ih);
    Egc = cumsum(w_gc*d_g);  Egi = cumsum(w_gi*d_ig); Ex  = cumsum(w_x *d_x);
    Em  = cumsum(-w_m*d_m);
    ivg = gv('iv_gap');
    ivag = gv('iv_ag');   % STAGE M: farm inventory, EXPENDITURE SIDE ONLY (absent from ln_Q)
    ivm  = gv('iv_m');    % STAGE O: mining inventory, EXPENDITURE SIDE ONLY (absent from ln_Q)
    lnQE  = gv('ln_Q_E'); lnQdiv = gv('ln_Q_div'); lnQ = gv('ln_Q'); lnQN = gv('ln_QN');
    Esum_free = Ec+Eib+Eih+Egc+Egi+Ex+Em+ivg+ivag+ivm;      % == ln_Q_div (F2: iv enters as a level)
    if any(strcmp(M_.endo_names,'cap_rec_E')), caprec = gv('cap_rec_E'); else, caprec = zeros(size(gv('ln_Q'))); end   % STAGE A line; cap_rec_E DELETED 2026-08-08 (was identically 0 at theta=0)
    suprec    = gv('sup_rec_E');                            % STAGE E: the IS-residual counterpart.
    % ⚠ 2026-08-05: sup_rec_E was previously folded silently into the 'theta_E EC' row, which
    % mislabelled Stage E's contribution as error correction under eps_q / eps_nmk -- the two shocks
    % it exists for. It now gets its own row and the EC row nets it out.
    ECterm    = lnQE - Esum_free - caprec - suprec;          % cumulated -theta_E*(ln_Q_E(-1)-ln_Q(-1))
    residB    = max(abs(Esum_free - lnQdiv));

    LD{end+1} = ''; %#ok<AGROW>
    LD{end+1} = '---- (B) GDP-E contributions (cumulated expenditure legs, pp of GDP) ----'; %#ok<AGROW>
    LD{end+1} = hdr('contribution', HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('w_c *ln_c',   Ec,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('w_ib*ln_ib',  Eib, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('w_ih*ln_ih',  Eih, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('w_gc*ln_g',   Egc, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('w_gi*ln_ig',  Egi, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('w_x *ln_x',   Ex,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('-w_m*ln_m',   Em,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('iv_gap',      ivg, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('iv_ag (StgM)', ivag, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('iv_m  (StgO)', ivm,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('= ln_Q_div',  Esum_free, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('cap_rec_E',   caprec, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('sup_rec_E',   suprec, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('theta_E EC',  ECterm, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('= ln_Q_E',    lnQE, HSHOW); %#ok<AGROW>
    LD{end+1} = sprintf('(B) reconstruction max|sum legs - ln_Q_div| = %.3e  [< 1e-8]', residB); %#ok<AGROW>
    assert(residB < 1e-8, sprintf('[%s] (B) GDP-E reconstruction FAILED: %.3e', sname, residB));

    % -------- (C) GDP-P side: GVA contributions --------
    Pm   = w_qn_m   * gv('ln_Q_m');
    Pnm  = w_qn_nm  * gv('ln_QN_nm') + gv('yhat_nm_dem');    % market = potential + demand gap (:2897)
    Pnmk = w_qn_nmk * gv('ln_Q_nmk');
    Pdw  = w_qn_dw  * gv('ln_Q_dw');
    Pag  = w_qn_ag  * gv('ln_Q_ag');
    Psum = Pm + Pnm + Pnmk + Pdw + Pag + ivg;
    residC = max(abs(Psum - lnQ));

    LD{end+1} = ''; %#ok<AGROW>
    LD{end+1} = '---- (C) GDP-P contributions (GVA, pp of GDP) ----'; %#ok<AGROW>
    LD{end+1} = hdr('contribution', HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('mining',      Pm,   HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('market nm',   Pnm,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('non-market',  Pnmk, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('dwellings',   Pdw,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('agriculture', Pag,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('iv_gap',      ivg,  HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('= ln_Q',      Psum, HSHOW); %#ok<AGROW>
    LD{end+1} = rowline('ln_QN (pot)', lnQN, HSHOW); %#ok<AGROW>
    LD{end+1} = sprintf('(C) reconstruction max|sum GVA - ln_Q| = %.3e  [< 1e-8]', residC); %#ok<AGROW>
    assert(residC < 1e-8, sprintf('[%s] (C) GDP-P reconstruction FAILED: %.3e', sname, residC));

    % -------- (D) sd_gap additive decomposition into G1..G6 --------
    % Group definitions transcribed verbatim from sd_gap_decomp.m M4.
    % STAGE D-3 (2026-08-04): consumption routed at rent-vs-non-rent content, so the
    % uncovered part is total consumption demand minus what the split actually routes.
    % Collapses to w_c*(1-m_c-n_c)*d_c when m_cnr==m_c and n_cnr==n_c.
    % ⚠ READ THE ACCUMULATOR'S ACTUAL DRIVER, dln_k_dw_use -- not dln_k_dw (Stage H, 2026-08-04:
    % dln_k_dw_use = dln_k_dw + chi_csup*d(yhat_dw_gap), so the rent leg carries the dwellings
    % UTILISATION gap as well as the stock). Same class of defect as the dln_x_res_cap/dln_x_res
    % mismatch found earlier the same day, and caught the same way -- by (D) failing.
    d_k_dw = gv('dln_k_dw_use');
    G1c  = w_c *((1-m_cnr-n_cnr).*d_c - s_crent*((m_crent-m_cnr)+(n_crent-n_cnr)).*d_k_dw);
    G1ib = w_ib*(1-m_ib-n_ib) .* d_ib;
    G1ih = w_ih*(1-m_ih-n_ih) .* d_ih;
    G1gc = w_gc*(1-m_g-w_nm_g).* d_g;
    G1gi = w_gi*(1-m_gi-n_gi) .* d_ig;
    % STAGE D-1 (2026-08-04): the export leg is now valued at resource-vs-non-resource content,
    % so the UNCOVERED export content is total export demand minus what the split actually routes
    % to market+non-market. Collapses to w_x*(1-m_x-n_x)*d_x when m_xres==m_xnr and n_xres==n_xnr.
    % ⚠ READ THE ACCUMULATOR'S ACTUAL DRIVER, dln_x_res_use -- NOT dln_x_res, and no longer
% dln_x_res_cap either (Stage G, 2026-08-04: dln_x_res_use = cap + chi_xsup*eta_xm*d(q_m_gap)).
    % Both accumulators in au_pac.mod read dln_x_res_cap. This row read dln_x_res until 2026-08-04
    % and was WRONG the whole time -- invisible only because the split was disabled, so the
    % coefficient (m_xres-m_xnr) was exactly 0 and the two drivers were multiplied by nothing. It
    % surfaced the moment the split landed, as [eps_q_m] (D) failing at 9.8e-04: the two drivers
    % differ by exactly eta_xm*d(q_m_gap), which is the one thing an eps_q_m shock moves.
    d_x_res = gv('dln_x_res_use');
    % STAGE I (2026-08-04): the export leg is now THREE-way (resource / agriculture / other), so
    % the uncovered content is total export demand minus what all three legs route. Collapses to
    % the two-way form at chi_xag=0, where m_xoth==m_xnr exactly and d_x_ag is identically 0.
    d_x_ag = gv('dln_x_ag_use');
    G1x  = w_x *((1-m_xoth-n_xoth).*d_x - w_x_res*((m_xres-m_xoth)+(n_xres-n_xoth)).*d_x_res ...
                                       - w_x_ag_val*((m_xag-m_xoth)+(n_xag-n_xoth)).*d_x_ag);
    G1 = G1c+G1ib+G1ih+G1gc+G1gi+G1x;
    G2 = -w_m*d_m;
    % STAGE F (2026-08-04): the import-SUBSTITUTION channel. dln_Q_nm_dem now subtracts
    %   phi_msub*w_m*(w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e)),
    % i.e. import penetration displaces domestic market VA one-for-one. sd_gap = E - P, so a
    % term SUBTRACTED on the P side enters the decomposition with a PLUS sign here -- it is the
    % absorber that answers G2, and it is exactly zero under a pure demand shock (imports then
    % rise with iad, so the bracket vanishes). phi_msub=0 zeroes the row, so the pre-Stage-F
    % attribution is still reproducible from the disable switch. Without this leg the (D)
    % reconstruction fails at 1.4e-05 -- measured, which is how the ripple was caught.
    G2b = phi_msub*w_m*( w_m_ne*(gv('dln_m_ne') - beta_m_ne*gv('iad')) ...
                       + w_m_e *(gv('dln_m_e')  - beta_m_e *gv('iad_e')) );

    dlnQm  = diffz(gv('ln_Q_m'),  Hirf);
    dlnQag = diffz(gv('ln_Q_ag'), Hirf);
    dlnQdw = diffz(gv('ln_Q_dw'), Hirf);
    % STAGE M (2026-08-04): iv_ag is the farm-inventory absorber. sd_gap = E - P and iv_ag sits on
    % the E side only, so it enters with a PLUS -- it is the term that answers -w_qn_ag*dlnQag.
    % At chi_ivag = 1, iv_ag == w_qn_ag*yhat_ag_gap identically, so the two cancel exactly and G3a
    % collapses to the mining row alone. chi_ivag = 0 zeroes d_ivag and restores the prior form.
    % STAGE O (2026-08-05): d_ivm is the MINING-inventory absorber, answering -w_qn_m*dlnQm exactly
    % as d_ivag answers the agriculture row. chi_ivm = 0 zeroes it and restores the prior form.
    d_ivag = diffz(gv('iv_ag'), Hirf);
    d_ivm  = diffz(gv('iv_m'),  Hirf);
    G3a = -w_qn_m*dlnQm - w_qn_ag*dlnQag + d_ivag + d_ivm;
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
    % STAGE E (2026-08-04): scaled by (1-phi_sup_rec) -- ln_Q_E now carries sup_rec_E, the
    % expenditure counterpart of these same two IS residuals, so at phi_sup_rec=1 the group
    % cancels identically. Kept as a live row (not deleted) so phi_sup_rec=0 still reproduces
    % the pre-Stage-E attribution. Same treatment as G4 under phi_cap_rec above.
    G5 = (1-phi_sup_rec)*(-w_qn_nm*diffz(eps_q_full,Hirf) - w_qn_nmk*diffz(eps_nmk_full,Hirf));

    % STAGE J (2026-08-04): the mining-capex row is now the SHORTFALL against BOTH accumulators --
    % dln_Q_nmk_dem gained a phi_mcapex_nmk add-back, so the uncovered part is
    % (m_ib+n_ib) - phi_mcapex_dom - phi_mcapex_nmk, not - phi_mcapex_dom alone. At chi_mcapex=1
    % this is exactly 0 (mining capex is routed as an ordinary capital-goods dollar) and the row
    % vanishes; at chi_mcapex=0 phi_mcapex_nmk is 0 and it collapses to the pre-J form.
    g6_coef = w_ib*w_ib_m*(m_ib+n_ib-phi_mcapex_dom-phi_mcapex_nmk);
    G6 = g6_coef * gv('dln_ib_m');

    gnames = {'G1 uncovered content','G2 imports','G2b import subst.','G3a mining+ag VA','G3b dwellings VA', ...
              'G4 reconcil. ECs','G5 sector shocks','G6 mining-capex'};
    glegs  = {G1,G2,G2b,G3a,G3b,G4,G5,G6};
    FG = cell(1,numel(glegs));
    sumFG = zeros(1,Hirf);
    for k = 1:numel(glegs)
        FG{k} = ar1filter(theta_E, glegs{k}, Hirf);
        sumFG = sumFG + FG{k};
    end
    residD = max(abs(sumFG - sd));

    LD{end+1} = ''; %#ok<AGROW>
    LD{end+1} = '---- (D) sd_gap decomposed additively into G1..G6 (pp of GDP; rows sum to sd_gap) ----'; %#ok<AGROW>
    LD{end+1} = hdr('group', HSHOW); %#ok<AGROW>
    for k = 1:numel(glegs)
        LD{end+1} = rowline(gnames{k}, FG{k}, HSHOW); %#ok<AGROW>
    end
    LD{end+1} = rowline('= sd_gap', sumFG, HSHOW); %#ok<AGROW>
    LD{end+1} = sprintf('(D) reconstruction max|sum G - sd_gap| = %.3e  [< 1e-8]', residD); %#ok<AGROW>
    assert(residD < 1e-8, sprintf('[%s] (D) sd_gap group reconstruction FAILED: %.3e', sname, residD));

    % ---- NET GROUPING for the census (2026-08-04 correction) ----
    % Ranking by the largest GROSS row is misleading: G1 (uncovered demand content) is the biggest
    % row almost everywhere BY CONSTRUCTION -- (1-m_k-n_k) is 0.12-0.63 per component -- and G2
    % (imports) offsets most of it, because the import content is PART of what G1 leaves uncovered.
    % At the eps_i peak, G1=-0.0731 and G2=+0.0568 net to -0.0163. So "G1 dominant" says only that
    % G1 is large, not that content coverage is the error.
    % The identity requirement is  G1 + G2 + G3a + G3b + G4 + G5 + G6 = 0, i.e. the uncovered
    % content G1 must be ABSORBED by imports + mining/ag VA + dwellings VA (+ a net-product-tax row
    % the model does not have). So the informative question per shock is WHICH ABSORBER FAILS:
    %   NET1 = G1+G2  : content-vs-import balance -- does the behavioural import response match the
    %                   import content buried in (1-m_k-n_k)?
    %   NET2 = G3a    : mining + agriculture VA, unrouted
    %   NET3 = G3b    : dwellings VA, unrouted
    %   NET4 = G4+G5+G6 : the reconciliation/sector-shock/mining-capex rows (0 by design post-A/E)
    % STAGE F: the import bucket is now G2 + G2b (behavioural imports NET OF the substitution
    % they displace), so NET1 stays "content-vs-import balance" with the absorber included.
    NETNAMES = {'content-vs-import G1+G2','G3a mining+ag VA','G3b dwellings VA','G4+G5+G6 recon'};
    NETLEGS  = {FG{1}+FG{2}+FG{3}, FG{4}, FG{5}, FG{6}+FG{7}+FG{8}};
    gval = zeros(1,numel(NETLEGS));
    for k = 1:numel(NETLEGS), gval(k) = NETLEGS{k}(iwr); end
    [~, kdom] = max(abs(gval));
    % each net mechanism's own peak, as % of the shock's own output effect -- the size of the
    % mechanism for THIS shock, independent of where sd_gap happens to peak
    netpk = zeros(1,numel(NETLEGS));
    for k = 1:numel(NETLEGS)
        if NOEFFECT, netpk(k) = 0; else, netpk(k) = 100*max(abs(NETLEGS{k}))/denom_ya; end
    end
    % The content-vs-import bucket still mixes TWO root causes and must be split to be actionable:
    %   G1-LED : demand moves and its uncovered content is not routed to any sector. Dominated by
    %            EXPORTS -- uncovered content per export dollar is 0.625, worst of any component.
    %            (eps_s: G1=+0.2311 vs G2=-0.0909 at h=2 -- an export surge, barely offset.)
    %   G2-LED : imports move with NO demand change and NO domestic-VA counterpart, i.e. missing
    %            import substitution. (eps_m_ne at h=0: G2=-0.2185, G1=0.0000, every demand
    %            component 0.0000, iv_gap 0.0000, yhat_au -0.0000 -- imports rose, nobody bought
    %            them, nothing was displaced.)
    % G2 is reported NET OF the Stage F substitution absorber: with phi_msub live, an autonomous
    % import rise is answered by a domestic-VA fall, so the quantity that decides "is the import
    % side the failure" is FG{2}+FG{3}, not FG{2} alone. At phi_msub=0 this reduces to the old row.
    if NOEFFECT
        g1pk = 0; g2pk = 0;
    else
        g1pk = 100*max(abs(FG{1}))/denom_ya;
        g2pk = 100*max(abs(FG{2}+FG{3}))/denom_ya;
    end
    CEN(end+1) = struct('name', sname, 'ratio_pk', ratio_pk_v, 'over_pk', over_pk_v, ...
                        'worst_rel', worst_rel_v, 'worst_h', iwr-2, ...
                        'domg', NETNAMES{kdom}, 'domshare', 100*gval(kdom)/sd(iwr), ...
                        'noeffect', NOEFFECT, 'netpk', netpk, 'g1pk', g1pk, 'g2pk', g2pk, ...
                        'free_rel', free_rel_v, 'free_degen', free_degen); %#ok<AGROW>
    if any(strcmp(sname, DETAIL_SHOCKS)), L = [L, LD]; end %#ok<AGROW>

    % share of sd_gap at its own peak horizon (exact -- the rows are additive)
    LD{end+1} = sprintf('shares at the peak-|sd_gap| horizon h=%d (sd_gap = %+.4f pp):', hpk, sd(ipk)*100); %#ok<AGROW>
    for k = 1:numel(glegs)
        LD{end+1} = sprintf('   %-22s %+8.4f pp   %+7.1f%% of sd_gap', gnames{k}, FG{k}(ipk)*100, 100*FG{k}(ipk)/sd(ipk)); %#ok<AGROW>
    end
    % each group's own peak contribution, wherever it falls
    LD{end+1} = 'each group''s own peak contribution (value, horizon):'; %#ok<AGROW>
    for k = 1:numel(glegs)
        [~, ik] = max(abs(FG{k}));
        LD{end+1} = sprintf('   %-22s %+8.4f pp  at h=%d', gnames{k}, FG{k}(ik)*100, ik-2); %#ok<AGROW>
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

% ============================ IDENTITY CENSUS (all shocks) ============================
% Ranked by the WORST accounting error anywhere on the path, not by variance share. This is the
% operative table: the requirement is dGDP-E == dGDP-P shock by shock, horizon by horizon, so a
% shock is either closed or it is not, independently of how large its calibrated stderr is.
CENSUS = {};
CENSUS{end+1} = '';
CENSUS{end+1} = '========================= IDENTITY CENSUS: ALL SHOCKS =========================';
CENSUS{end+1} = '⚠ RANKED BY FREE%, NOT WORST% -- RULED 2026-08-06, not inherited. Register 1.-7 flagged';
CENSUS{end+1} = '  that the switch had been made in code (2026-08-05) without being decided, and that a';
CENSUS{end+1} = '  sort key which nobody chose is the kind of thing that quietly becomes doctrine. It is';
CENSUS{end+1} = '  now chosen, on the same ground the demand_va_wedge_table SPIKE ruling was taken: a';
CENSUS{end+1} = '  DEFECT metric must not be improvable by turning a damping knob. WORST% is a function';
CENSUS{end+1} = '  of theta_E:';
CENSUS{end+1} = '  it measures sd_gap, which is the theta_E-FILTERED wedge, and Stage A''s cap_rec_E';
CENSUS{end+1} = '  additionally mirrors production straight into ln_Q_E. So the headline metric can be';
CENSUS{end+1} = '  driven toward zero by a damping knob and by a reconciliation line rather than by the';
CENSUS{end+1} = '  accounting actually closing. Phase 4 measured that: at the live theta_E = 0.1 it under-';
CENSUS{end+1} = '  reports eps_nmk''s raw wedge ~86x and calls the shock 1.4% closed. FREE% has no theta_E';
CENSUS{end+1} = '  in either term and is the honest headline; WORST% is kept as the output-gap diagnostic.';
CENSUS{end+1} = 'ALL metrics are SCALE-FREE (ratios of two IRF responses), so the calibrated stderr';
CENSUS{end+1} = 'cancels and plays no part in the rank.';
CENSUS{end+1} = '  E/P @pk    : yhat_E / yhat_au at the shock''s own peak |yhat_au|  (1.000 = closed)';
CENSUS{end+1} = '  over @pk   : the same as a percentage over-response';
CENSUS{end+1} = '  WORST      : max_h |sd_gap(h)| / max_h |yhat_au(h)|, in % -- the horizon-by-horizon test';
CENSUS{end+1} = '  dominant  : the largest NET mechanism at that worst horizon (see the net-grouping note';
CENSUS{end+1} = '               in the code: G1 alone is the biggest GROSS row almost everywhere by';
CENSUS{end+1} = '               construction, and G2 offsets most of it, so gross ranking misleads).';
CENSUS{end+1} = '  FREE       : max_h |ln_Q_div - ln_Q| / max_h |ln_Q_div| -- the THETA_E-INVARIANT';
CENSUS{end+1} = '               companion. D = ln_Q_div - ln_Q is the RAW accounting wedge before the';
CENSUS{end+1} = '               theta_E filter, so no damping knob can move it; and normalising by the';
CENSUS{end+1} = '               GROSS expenditure movement removes WORST%''s degenerate denominator on';
CENSUS{end+1} = '               cancellation shocks. WORST% asks how wrong the OUTPUT GAP is; FREE% asks';
CENSUS{end+1} = '               what fraction of the EXPENDITURE MOVEMENT is unaccounted for. Both true.';
CENSUS{end+1} = '               ⚠ A LARGE FREE%% WITH A SMALL WORST%% IS THE INTERESTING CASE, not a';
CENSUS{end+1} = '               metric artefact: eps_nmk reads WORST 1.4%% / FREE 669%% because ln_Q moves';
CENSUS{end+1} = '               0.1311 while ln_Q_div moves 0.0231 -- production moves, expenditure does not';
CENSUS{end+1} = '               follow -- and sd_gap stays small because it responds to the GROWTH wedge and';
CENSUS{end+1} = '               because Stage A cap_rec_E mirrors production into ln_Q_E directly. Measured in';
CENSUS{end+1} = '               research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/free_metric_probe.txt.';
CENSUS{end+1} = '  G2net%     : the import row NET of the Stage F substitution absorber (G2 + G2b).';
CENSUS{end+1} = '  Recon%     : the G4+G5+G6 bucket (reconciliation ECs + sector shocks + mining capex).';
CENSUS{end+1} = '               COMPUTED SINCE THE CENSUS EXISTED BUT NEVER PRINTED -- which is how';
CENSUS{end+1} = '               eps_ib_m''s mining-capex row, 45% of its impact wedge, stayed invisible';
CENSUS{end+1} = '               for three sessions. Printed from 2026-08-04.';
CENSUS{end+1} = '  MAg, Dw    : each net mechanism''s OWN peak, as % of the shock''s peak |yhat_au| --';
CENSUS{end+1} = '               the size of that mechanism for this shock, wherever on the path it falls.';
CENSUS{end+1} = sprintf('%d shocks with nonzero stderr, of %d declared.', numel(CEN), ne);
CENSUS{end+1} = '';
CENSUS{end+1} = sprintf('%-16s %9s %9s %8s %5s  %-25s %7s %7s %7s %7s %7s', ...
    'shock','over @pk','FREE%','WORST%','@h','dominant mechanism','G1%','G2net%','MAg%','Dw%','Recon%');
CENSUS{end+1} = repmat('-',1,122);
[~, ordc] = sort([CEN.free_rel], 'descend');
for k = ordc
    if CEN(k).noeffect
        CENSUS{end+1} = sprintf('%-16s %9s %8.1f%% %7.1f%% %5s  %s', CEN(k).name, '-', ...
            CEN(k).free_rel, CEN(k).worst_rel, '-', 'no output effect (trivially closed)'); %#ok<AGROW>
    else
        dlab = CEN(k).domg;
        if strncmp(dlab,'content',7)
            if CEN(k).g1pk >= CEN(k).g2pk, dlab = 'content G1-LED (exports)'; else, dlab = 'imports G2-LED (no subst)'; end
        end
        fstr = sprintf('%8.1f%%', CEN(k).free_rel);
        if CEN(k).free_degen, fstr = sprintf('%8.0f*', CEN(k).free_rel); end
        CENSUS{end+1} = sprintf('%-16s %8.1f%% %s %7.1f%% %5d  %-25s %6.1f%% %6.1f%% %6.1f%% %6.1f%% %6.1f%%', ...
            CEN(k).name, CEN(k).over_pk, fstr, CEN(k).worst_rel, CEN(k).worst_h, ...
            dlab, CEN(k).g1pk, CEN(k).g2pk, CEN(k).netpk(2), CEN(k).netpk(3), CEN(k).netpk(4)); %#ok<AGROW>
    end
end
CENSUS{end+1} = '';
nreal    = sum(~[CEN.noeffect]);
real_i   = find(~[CEN.noeffect]);
wr = [CEN(real_i).worst_rel];  fr = [CEN(real_i).free_rel];
CENSUS{end+1} = 'CLOSED (< 1% of the relevant denominator), reported on BOTH metrics because they';
CENSUS{end+1} = 'disagree by design and quoting only the flattering one is how the metric misled before:';
CENSUS{end+1} = sprintf('   on FREE%%  : %d of %d shocks that actually move output', sum(fr < 1), nreal);
CENSUS{end+1} = sprintf('   on WORST%% : %d of %d   (a further %d have no output effect at all).', ...
                        sum(wr < 1), nreal, sum([CEN.noeffect]));
CENSUS{end+1} = sprintf('   AGGREGATE  FREE%%  mean %.2f  median %.2f  | >50%%: %d  >100%%: %d', ...
                        mean(fr), median(fr), sum(fr>50), sum(fr>100));
CENSUS{end+1} = sprintf('   AGGREGATE  WORST%% mean %.2f  median %.2f  | >50%%: %d  >100%%: %d', ...
                        mean(wr), median(wr), sum(wr>50), sum(wr>100));
% group the open ones by dominant G so the worklist is by MECHANISM, not by shock
CENSUS{end+1} = '';
CENSUS{end+1} = 'OPEN shocks grouped by dominant mechanism, FREE%-ranked (this is the worklist):';
lab = cell(1,numel(CEN));
for k = 1:numel(CEN)
    lab{k} = CEN(k).domg;
    if strncmp(lab{k},'content',7)
        if CEN(k).g1pk >= CEN(k).g2pk, lab{k} = 'content G1-LED (exports)'; else, lab{k} = 'imports G2-LED (no subst)'; end
    end
end
ug = unique(lab);
for gi = 1:numel(ug)
    sel = find(strcmp(lab, ug{gi}) & [CEN.free_rel] >= 1 & ~[CEN.noeffect]);
    if isempty(sel), continue; end
    [~, o2] = sort([CEN(sel).free_rel], 'descend'); sel = sel(o2);   % FREE%-ranked (2026-08-05)
    nm = strjoin(arrayfun(@(q) sprintf('%s(%.0f%%)', CEN(q).name, CEN(q).free_rel), sel, 'uni', 0), ' ');
    CENSUS{end+1} = sprintf('   %-26s %2d shock(s): %s', ug{gi}, numel(sel), nm); %#ok<AGROW>
end
CENSUS{end+1} = '===============================================================================';
L = [CENSUS, L];

L{end+1} = '';
L{end+1} = 'sd_gap_irf_decomp: ALL RECONSTRUCTION ASSERTS (B),(C),(D) PASSED for EVERY shock in the census.';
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
