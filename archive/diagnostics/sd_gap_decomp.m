% sd_gap_decomp.m -- W1 of research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC_v2.md: the sd_gap
% (production-vs-expenditure GDP discrepancy) decomposition diagnostic.
%
% sd_gap = yhat_E - yhat_au (au_pac.mod:3486) is identically ln_Q_E - ln_Q (F0: both gaps
% subtract the same ln_QN). This script (a) reproduces the E14-pinned std/corr/max numbers
% on a fresh simulation (M1), (b) proves the exact AR(1-theta_E) recursion linking sd_gap to
% the per-quarter growth wedge D=ln_Q_div-ln_Q and the inventories cancellation (M2), (c)
% decomposes ΔD into its 12 Level-A aggregator legs and filters each through the same
% AR(1-theta_E) recursion for an exact additive path decomposition of sd_gap (M3), (d)
% regroups those 12 legs into 7 economically-labelled Level-B groups G1/G2/G3a/G3b/G4/G5/G6
% (M4), including a dwellings demand-vs-shock sub-split, (e) an exact per-shock unconditional
% variance decomposition of sd_gap by row-vector propagation (M5), (f) separates the FREE
% wedge D from the theta_E filter and runs I(1) detectors on D (M6), and (g) states why a
% theta_E=0 stress arm is NOT separately run (M7 -- ln_Q_div already IS that arm).
%
% *** DIAGNOSTIC, NOT A GATE. *** M1-M4 carry hard asserts (a failure means the harness or
% vintage is wrong, per each assert's message -- never the E14 pins, which are not in
% question, see SPEC_v2 M1). M5-M7 are REPORT-ONLY: shares/ratios there may be negative or
% >1 for signed legs and are never asserted.
%
% CONCURRENCY WARNING: owns archive/au_pac/ and +au_pac/ (the shared Dynare build dir). NEVER
% run concurrently with any other gate/pin/diagnostic script -- concurrent runs silently
% produce bogus results (established project hazard).
%
% CWD: runs with CWD=archive/ (matlab -sd archive -batch "sd_gap_decomp"); archive/startup.m
% puts diagnostics/ on the path -- do NOT prefix the invocation with a subfolder. The report
% path below self-locates (fileparts(mfilename('fullpath'))) per CLAUDE.md.
%
% "A gate report is not proof it ran" (2026-07-27 lesson): the header stamps a timestamp,
% compiled dims, the mod sha1 (shasum -a 1 au_pac.mod), and the LIVE theta_E/theta_dem/
% theta_dem_nmk/beta_dw_c/rho_dw/psi_dw values read from M_.params at run time.
%
% EVIDENCE-PRESERVING ON FAILURE: the whole M1-M7 body runs inside a try/catch. On any
% assert failure the accumulated report lines (everything computed up to that point) are
% still written to disk before the error is rethrown -- a partial report on FAIL is more
% useful than none (check_nl.m's M5 "evidence-preserving FAIL" precedent).
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "sd_gap_decomp"
% Report: archive/diagnostics/sd_gap_decomp_report.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                  % never grade a stale workspace (check_bk.m precedent)
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

% --- (6): mod sha1, for the header stamp (F9: comment-only edits elsewhere don't move this) ---
[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN (shasum failed)'; end

% ============================================================================================
% M0 -- harness: solved-decision-rule construction copied from gates/check_identities.m
% (T,R scattered from oo_.dr.ghx/ghu via dr.order_var/klag -- NOT a hand-rolled backward
% solve; correct under all 11 always-on leads in every regime). assert_ss_resid is FATAL here
% (identities computed off a bad SS are meaningless -- same C5 discipline as check_identities.m).
% ============================================================================================
assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'sd_gap_decomp: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'sd_gap_decomp');
dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

% M5 orthogonality premise (IA-S11): the per-shock variance decomposition sums contributions
% independently across shocks, valid iff Sigma_e is diagonal (no corr statements in the .mod).
offdiag_Se = M_.Sigma_e - diag(diag(M_.Sigma_e));
sigma_e_diag_ok = max(abs(offdiag_Se(:))) < 1e-12;

% --- M0 stochastic path: rng(12345), H=6000, burn=1000, column-major E fill (IA-B2: matches
% check_identities.m's sequential in-loop randn(ne,1) draws, i.e. the IDENTICAL rng stream) ---
rng(12345); H = 6000; burn = 1000;
E = zeros(ne,H); E(:,2:H) = randn(ne,H-1);        % E(:,1)=0 exactly -- no shock drawn at t=1
Yf = zeros(n,H); for t=2:H, Yf(:,t) = T*Yf(:,t-1) + R*(stdv.*E(:,t)); end
ret = burn+1:H;                                    % retained window: ALL reported statistics/asserts
gv  = @(v) Yf(row(v), :);                          % FULL path (t=1:H), deviations from dr.ys
gvr = @(v) Yf(row(v), ret);                        % retained-window slice

L = {};   % accumulated report lines -- written to disk even on a mid-script assert failure
L{end+1} = '=========================== sd_gap_decomp (W1, REGIME=0) ===========================';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param', n, ne, np);
L{end+1} = sprintf('live params: theta_E=%.6g  theta_dem=%.6g  theta_dem_nmk=%.6g  beta_dw_c=%.6g  rho_dw=%.6g  psi_dw=%.6g', ...
                    P('theta_E'), P('theta_dem'), P('theta_dem_nmk'), P('beta_dw_c'), P('rho_dw'), P('psi_dw'));
L{end+1} = sprintf('M5 orthogonality premise (IA-S11): max|off-diag Sigma_e| = %.3e  [diag needed for independent per-shock variance summation]  ok=%d', ...
                    max(abs(offdiag_Se(:))), sigma_e_diag_ok);
L{end+1} = sprintf('rng(12345) H=%d burn=%d ret=[%d:%d]  (E(:,2:H)=randn(ne,H-1) after rng seed, nothing drawn before)', H, burn, ret(1), ret(end));
L{end+1} = '';

try

% ============================================================================================
% M1 -- control reproduction (ASSERT). Must reproduce the E14 pins on ret.
% ============================================================================================
ya = gvr('yhat_au'); yE = gvr('yhat_E'); sd = gvr('sd_gap');
std_ya = std(ya); std_yE = std(yE); std_sd = std(sd);
ratio_sd_ya = std_sd/std_ya;
corr_ya_yE = corr(ya', yE');
max_sd = max(abs(sd));

bs = numel(L)+1;
L{end+1} = '---- M1: control reproduction (E14 check) ----';
L{end+1} = sprintf('std(yhat_au)=%.4f  std(yhat_E)=%.4f  std(sd_gap)=%.4f  ratio=std(sd_gap)/std(yhat_au)=%.3f', ...
                    std_ya*100, std_yE*100, std_sd*100, ratio_sd_ya);
L{end+1} = sprintf('corr(yhat_au,yhat_E)=%.4f   max|sd_gap|=%.4f%%', corr_ya_yE, max_sd*100);
fprintf('%s\n', strjoin(L(bs:end),'\n'));

% CONTROL PIN -- RE-PINNED TWICE, both times because a landed change moved std(sd_gap) and nobody
% updated this assert. History (each value measured, not inferred):
%   2.0692  original E14 pin, pre-Tier-1a.
%   1.8641  measured at HEAD 5bee283d on 2026-08-04. Tier-1a (the IAD re-linearisation, commit
%           5bee283d, 2026-08-04) delivered exactly this -- it is the register's own §1.-3 figure --
%           but did NOT re-pin here, so THIS SCRIPT WAS ALREADY FAILING AT HEAD before Stage A
%           touched anything: it died at M1 and wrote only a partial report. Caught 2026-08-04.
%   1.3872  Stage A (cap_rec_E mirror ON), measured 2026-08-04.
%   1.2739  consumption rent/non-rent VA content split, measured 2026-08-04. NOTE this value was
%           never actually pinned here: the split was still uncommitted when the iad auspac landed on
%           top of it, so 1.3872 -> 1.2624 is a TWO-change move. Recorded so the arithmetic of the
%           next re-pin is auditable rather than a single unexplained jump.
%   1.2624  + the iad rent/non-rent IMPORT split (both twins), measured 2026-08-04.
%   1.2100  + Stage E (sup_rec_E, the eps_q/eps_nmk IS-residual expenditure counterpart),
%           measured 2026-08-04.
%   0.4549  + the EXPORT CONTENT SPLIT (m_xres/n_xres) and STAGE F IMPORT SUBSTITUTION
%           (phi_msub=1), both landed 2026-08-04 on the discharged §1.-4 adjudication.
%           CURRENT. ⚠ std(yhat_au) moved TOO, 2.4717 -> 3.5424 on this harness, and that is
%           NOT an accounting artefact -- it is the substitution channel doing its job. Measured
%           analytically (research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/yhat_volatility_probe.txt,
%           Lyapunov rather than this harness's single 12k draw, hence different levels):
%           std(yhat_au) 2.8169 -> 3.3847 (+20.2%), of which the export split is +11.1% and the
%           substitution channel +4.9%, and the movers are exactly eps_pcom / eps_m_ne / eps_s /
%           eps_cn -- the shocks that previously moved imports or exports with NO domestic-VA
%           counterpart. The shock stderrs were calibrated in a model where an import surge
%           displaced nothing, so their variance now lands in output; that is a re-estimation
%           question, not a defect in the identity closure. Recorded here so a later reader does
%           not read the rise as unexplained drift.
%   0.3869  + STAGE G, the supply-determined resource-export push (chi_xsup = 1), measured
%           2026-08-04. CURRENT. Surgical on the census: eps_q_m 117.6% -> 41.7% and eps_q_us
%           61.5% -> 22.4%, with EVERY other shock unmoved to 0.1pp. std(yhat_au) essentially
%           unchanged on this harness (3.5424 -> 3.5458), so unlike the previous re-pin this one
%           does not carry a volatility story with it.
%   0.3184  + the EXPORT IDENTITY CALIBRATION (eta_xm 1.0 -> 1.2235, chi_iad_x 1 -> 0.744662,
%           q_iad_xnr 1 -> 1.705474), measured 2026-08-04. CURRENT. Census mean 16.7 -> 12.5,
%           median 13.0 -> 5.2, shocks above 10%% 49 -> 20. Derivation and the measured effect on
%           every OTHER leg are at chi_iad_x in au_pac.mod.
%   0.2930  + STAGE H (rent consumption = dwellings VA, chi_csup = 1) and STAGE I (three-way
%           export content + the agriculture supply channel, chi_xag = 1), measured 2026-08-04.
%           CURRENT. Stage H closed eps_q_dw 109.3%% -> 5%%; Stage I took eps_ag 113.0%% -> 89.2%%,
%           which is the 23.8%% of the agriculture wedge that exports can carry -- the rest is a
%           missing DOMESTIC food-absorption channel, quantified at the chi_xag assignment.
% The pin is selected BY phi_cap_rec so both arms stay checkable: phi_cap_rec=0 must continue to
% reproduce the pre-Stage-A model bit-identically, and that is what the 1.8641 arm asserts.
% ⚠ STANDING HAZARD, WIDENED not fixed: the phi_cap_rec=0 arm's 1.8641 is pinned against a model
% that ALSO now carries the two consumption content splits, the export content split and the
% Stage F substitution channel -- NONE of which has a disable switch wired to phi_cap_rec. So that
% arm no longer reproduces "HEAD 5bee283d"; it reproduces "today's model with cap_rec_E off", and
% the gap has grown with every change since. It has not been re-measured because doing so needs a
% rebuild at phi_cap_rec=0. Treat a failure of the PHI0 arm as EXPECTED until it is re-measured,
% not as evidence of a defect. The honest fix is to select the pin on the whole switch vector
% rather than on phi_cap_rec alone; not done, and called out rather than quietly tolerated.
CONTROL_PIN_PHI0 = 1.8641;                      % measured 2026-08-04 at HEAD 5bee283d -- see the hazard note above
CONTROL_PIN_PHI1 = 0.3350;                      % re-pinned 2026-08-05: eta_xm reverted 1.2235 -> 1.0,
                                                % iv_ag netted against the farm-export door, Stage O iv_m
                                                % added. Moved only 0.3351 -> 0.3350 -- the three changes
                                                % are targeted at eps_q_m / eps_ag / eps_y_ag and barely
                                                % touch the unconditional variance, which is the expected
                                                % signature of a shock-specific fix rather than a
                                                % broad-brush one. (Was 0.3351, 2026-08-04 Stage M.)
                                                % 2026-08-04; was 0.2223 at Stages J+K alone).
                                                % Stage J (mining-capex routing) + Stage K (dwelling
                                                % investment's own I-O content), measured 2026-08-04.
                                                % Was 0.2930 at Stages H+I. BOOKKEEPING ONLY -- this pin
                                                % exists so the M1 control assert keeps working; it is
                                                % NOT a target and std(sd_gap) is not a success metric.
phi_cap_rec_ctl = 0; if any(strcmp(M_.param_names,'phi_cap_rec')), phi_cap_rec_ctl = P('phi_cap_rec'); end   % cap_rec_E DELETED 2026-08-08
if phi_cap_rec_ctl == 0, control_pin = CONTROL_PIN_PHI0; else, control_pin = CONTROL_PIN_PHI1; end
if isnan(control_pin)
    L{end+1} = sprintf(['*** CONTROL PIN PENDING for phi_cap_rec=%.6g: measured std(sd_gap)=%.4f. ' ...
        'Paste into CONTROL_PIN_PHI1 and re-run. M1 assert SKIPPED this run. ***'], phi_cap_rec_ctl, 100*std_sd);
    fprintf('%s\n', L{end});
else
    assert(abs(100*std_sd-control_pin) < 5e-3, sprintf(['sd_gap control does not reproduce its pin ' ...
        '(phi_cap_rec=%.6g, pin=%.4f, measured=%.4f). FIRST suspect: a landed model change moved it and ' ...
        'this pin was not updated (has happened twice -- see the pin history above); SECOND: rng stream ' ...
        'misalignment (E must be drawn as E(:,2:H)=randn(ne,H-1) AFTER rng(12345), nothing drawn before ' ...
        'it); THIRD: harness diff vs gates/check_identities.m.'], phi_cap_rec_ctl, control_pin, 100*std_sd));
end

% ============================================================================================
% M2 -- recursion + iv-cancellation (ASSERT). D = yhat_div - yhat_au = ln_Q_div - ln_Q (F0/F3).
% ============================================================================================
sd_full = gv('sd_gap');
D_full  = gv('yhat_div') - gv('yhat_au');
dD_full = diffz(D_full, H);                        % dD_full(t)=D(t)-D(t-1), t=2:H; dD_full(1)=0 (unused)

theta_E = P('theta_E');
% STAGE A (2026-08-04): ln_Q_E now also accumulates cap_rec_E, so the F3 recursion gains a term:
%   sd_gap = (1-theta_E)*sd_gap(-1) + dD + d(cap_rec_E)
% dD is still ln_Q_div - ln_Q (ln_Q_div was deliberately NOT given the mirror), so the F2
% leg-reconstruction below is unaffected -- only this recursion and M3's leg set change.
% At phi_cap_rec=0, d_cap is identically 0 and this reduces to the pre-Stage-A form exactly.
% STAGE E (2026-08-04): ln_Q_E also accumulates sup_rec_E, so the recursion gains a second term:
%   sd_gap = (1-theta_E)*sd_gap(-1) + dD + d(cap_rec_E) + d(sup_rec_E)
% Identically 0 at phi_sup_rec=0, so the pre-Stage-E form is reproduced exactly.
if any(strcmp(M_.endo_names,'cap_rec_E')), d_cap_full = diffz(gv('cap_rec_E'), H); else, d_cap_full = zeros(1,H); end   % cap_rec_E DELETED 2026-08-08
d_sup_full = diffz(gv('sup_rec_E'), H);
recon_sd = zeros(1,H);
recon_sd(2:H) = (1-theta_E)*sd_full(1:H-1) + dD_full(2:H) + d_cap_full(2:H) + d_sup_full(2:H);
m2_recursion_resid = max(abs(sd_full(ret) - recon_sd(ret)));

% --- Level-A leg reconstruction of dD (F2's iv-cancellation proof, transcribed verbatim
% from :2778 (ln_Q) and :3480 (ln_Q_div)) ---
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
w_qn_m=P('w_qn_m'); w_qn_nm=P('w_qn_nm'); w_qn_nmk=P('w_qn_nmk'); w_qn_dw=P('w_qn_dw'); w_qn_ag=P('w_qn_ag');

d_c=gv('dln_c'); d_ib=gv('dln_ib'); d_ih=gv('dln_ih'); d_g=gv('dln_g'); d_ig=gv('dln_ig'); d_x=gv('dln_x'); d_m=gv('dln_m');
L1 = w_c*d_c;  L2 = w_ib*d_ib;  L3 = w_ih*d_ih;  L4 = w_gc*d_g;  L5 = w_gi*d_ig;  L6 = w_x*d_x;  L7 = -w_m*d_m;
% STAGE M (2026-08-04): the farm inventory position enters the EXPENDITURE aggregates only, so
% unlike iv_gap it does NOT cancel out of dD -- it is an eighth Level-A leg, not a cancellation.
L8 = diffz(gv('iv_ag'), H);
% STAGE O (2026-08-05): the MINING inventory position, by the identical argument -- iv_m enters the
% expenditure aggregates only, so it is a NINTH Level-A leg. Identically 0 at chi_ivm=0.
L9 = diffz(gv('iv_m'), H);

lnQm=gv('ln_Q_m'); lnQNnm=gv('ln_QN_nm'); yhatnmdem=gv('yhat_nm_dem');
lnQnmk=gv('ln_Q_nmk'); lnQdw=gv('ln_Q_dw'); lnQag=gv('ln_Q_ag');
dlnQm=diffz(lnQm,H); dlnQNnm=diffz(lnQNnm,H); dyhatnmdem=diffz(yhatnmdem,H);
dlnQnmk=diffz(lnQnmk,H); dlnQdw=diffz(lnQdw,H); dlnQag=diffz(lnQag,H);

V1 = -w_qn_m*dlnQm;
V2 = -(w_qn_nm*dlnQNnm + dyhatnmdem);
V3 = -w_qn_nmk*dlnQnmk;
V4 = -w_qn_dw*dlnQdw;
V5 = -w_qn_ag*dlnQag;

dD_recon_A = L1+L2+L3+L4+L5+L6+L7+L8+L9 + V1+V2+V3+V4+V5;   % NO iv_gap term: F2's cancellation is
% analytic (iv_gap enters BOTH sides identically). iv_ag (L8) and iv_m (L9) do NOT cancel -- that is the point.
m2_f2_resid = max(abs(dD_recon_A(ret) - dD_full(ret)));

bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M2: recursion + iv-cancellation ----';
L{end+1} = sprintf('F3 recursion max_t|sd_gap - [(1-theta_E)*sd_gap(-1) + d(cap_rec_E) + d(sup_rec_E) + dD]| (ret) = %.3e  [< 1e-8]  (Stage A + Stage E terms; identically 0 at phi_cap_rec=phi_sup_rec=0)', m2_recursion_resid);
L{end+1} = sprintf('F2 leg-reconstruction (13 Level-A legs, no iv_gap term) max|dD_recon - dD| (ret) = %.3e  [< 1e-8]', m2_f2_resid);
fprintf('%s\n', strjoin(L(bs:end),'\n'));

assert(m2_recursion_resid < 1e-8, sprintf('M2 F3 recursion FAILED: max resid = %.3e (>= 1e-8)', m2_recursion_resid));
assert(m2_f2_resid < 1e-8, sprintf('M2 F2 leg-reconstruction FAILED: max resid = %.3e (>= 1e-8)', m2_f2_resid));

% ============================================================================================
% M3 -- Level-A leg decomposition (ASSERT reconstruction; REPORT shares + shut-offs).
% Filter each of the 14 legs through the SAME AR(1-theta_E) recursion that filters dD into
% sd_gap; the filtered legs sum EXACTLY to sd_gap's own path (linearity of the filter).
% ============================================================================================
% STAGE A (2026-08-04): a 13th leg. The 12 original legs sum to dD; the sd_gap FORCING is now
% dD + d(cap_rec_E), so the mirror needs its own Level-A row for this reconstruction to close.
% (Level-B/M4 needs no extra group -- there the mirror is absorbed into G4 as its (1-phi_cap_rec)
% scaling, since it cancels exactly the same two drains that define G4.) Identically 0 at
% phi_cap_rec=0, so the pre-Stage-A 12-leg attribution is reproduced exactly.
% STAGE E (2026-08-04): a 14th leg, by the identical argument -- the sd_gap forcing is now
% dD + d(cap_rec_E) + d(sup_rec_E), so sup_rec_E needs its own Level-A row for M3 to close.
% (Level-B/M4 again needs no extra group: sup_rec_E is absorbed into G5 as its (1-phi_sup_rec)
% scaling, since it cancels exactly the two IS residuals that define G5.) Identically 0 at
% phi_sup_rec=0.
C1 = d_cap_full;
E1 = d_sup_full;
% STAGE M (2026-08-04): a 15th leg. iv_ag enters ln_Q_div/ln_Q_E but NOT ln_Q, so unlike iv_gap
% it does not cancel out of dD and needs its own Level-A row for this reconstruction to close.
% (Level-B/M4 needs no extra group: it is absorbed into G3a, the farm VA row it answers.)
% Identically 0 at chi_ivag=0, so the pre-Stage-M 14-leg attribution is reproduced exactly.
% STAGE O (2026-08-05): a 16th leg, same argument as Stage M's 15th. iv_m enters ln_Q_div/ln_Q_E
% but NOT ln_Q, so it needs its own Level-A row for M3 to close. (Level-B/M4 needs no extra group:
% it is absorbed into G3a, the MINING VA row it answers.) Identically 0 at chi_ivm=0.
legnames_A = {'L1_c','L2_ib','L3_ih','L4_gc','L5_gi','L6_x','L7_m','L8_ivag','L9_ivm','V1_m','V2_nm','V3_nmk','V4_dw','V5_ag','C1_caprec','E1_suprec'};
legs_A = {L1,L2,L3,L4,L5,L6,L7,L8,L9,V1,V2,V3,V4,V5,C1,E1};
FA = cell(1,numel(legs_A));
for k = 1:numel(legs_A), FA{k} = ar1filter(theta_E, legs_A{k}, H); end
sumFA = zeros(1,H); for k=1:numel(FA), sumFA = sumFA + FA{k}; end
m3_recon_resid = max(abs(sumFA(ret) - sd_full(ret)));

var_sd = var(sd_full(ret));
beta_A = zeros(1,numel(legs_A)); std_FA = zeros(1,numel(legs_A)); shutoff_A = zeros(1,numel(legs_A));
for k = 1:numel(legs_A)
    c = cov(sd_full(ret)', FA{k}(ret)');
    beta_A(k) = c(1,2)/var_sd;
    std_FA(k) = std(FA{k}(ret));
    shutoff_A(k) = std(sd_full(ret) - FA{k}(ret));
end
sumbeta_A = sum(beta_A);

bs = numel(L)+1;
L{end+1} = '';
L{end+1} = sprintf('---- M3: Level-A (%d-leg) decomposition of the sd_gap PATH ----', numel(legs_A));   % count derived, not typed (was a hardcoded "12" that went stale four stages ago)
L{end+1} = sprintf('reconstruction max_t|sum_k F_k - sd_gap| (ret) = %.3e  [< 1e-8]', m3_recon_resid);
L{end+1} = sprintf('sum(beta_k) (ret) = %.8f  [want 1 within 1e-6]', sumbeta_A);
L{end+1} = sprintf('%-8s %10s %10s %12s', 'leg','beta_k','std(F_k)','shutoff=std(sd-F_k)');
for k = 1:numel(legs_A)
    L{end+1} = sprintf('%-8s %10.4f %10.4f %12.4f', legnames_A{k}, beta_A(k), std_FA(k)*100, shutoff_A(k)*100); %#ok<AGROW>
end
L{end+1} = '(NB: E-vs-VA net pairs are not well-defined at Level A -- see Level B (M4) for the structural regrouping.)';
fprintf('%s\n', strjoin(L(bs:end),'\n'));

assert(m3_recon_resid < 1e-8, sprintf('M3 reconstruction FAILED: max resid = %.3e (>= 1e-8)', m3_recon_resid));
assert(abs(sumbeta_A - 1) < 1e-6, sprintf('M3 sum(beta_k) FAILED: %.8f (want 1 within 1e-6)', sumbeta_A));

% ============================================================================================
% M4 -- Level-B structural regrouping (ASSERT reconstruction; REPORT shares + shut-offs).
% G1 (uncovered demand content, 6 components) / G2 (imports) / G3a (supply-driven VA,
% demand-blind) / G3b (dwellings VA, carries beta_dw_c demand feed) / G4 (reconciliation ECs)
% / G5 (sector shock wedges) / G6 (mining-capex netting). Algebra: SD_GAP_SPEC_v2.md M4.
% ============================================================================================
m_c=P('m_c'); m_ib=P('m_ib'); n_ib=P('n_ib'); m_ih=P('m_ih'); n_ih=P('n_ih');
% PHASE 1 (2026-08-04): the gi leg has its OWN content and no longer borrows m_ib/n_ib
% (m_ib is now BUSINESS GFCF, ex-residential ex-general-government). Must move in lockstep
% with sd_gap_irf_decomp.m -- the two are separately transcribed and have diverged before.
m_gi=P('m_gi'); n_gi=P('n_gi');
m_g=P('m_g'); w_nm_g=P('w_nm_g'); m_x=P('m_x'); n_x=P('n_x'); n_c=P('n_c');
w_ib_m=P('w_ib_m'); phi_mcapex_dom=P('phi_mcapex_dom'); phi_mcapex_nmk=P('phi_mcapex_nmk'); kappa_mqc=P('kappa_mqc');
theta_dem=P('theta_dem'); theta_dem_nmk=P('theta_dem_nmk');

% STAGE D-3 (2026-08-04): consumption routed at rent-vs-non-rent content, so the
    % uncovered part is total consumption demand minus what the split actually routes.
    % Collapses to w_c*(1-m_c-n_c)*d_c when m_cnr==m_c and n_cnr==n_c.
    % ⚠ READ THE ACCUMULATOR'S ACTUAL DRIVER, dln_k_dw_use -- not dln_k_dw (Stage H, 2026-08-04:
    % dln_k_dw_use = dln_k_dw + chi_csup*d(yhat_dw_gap), so the rent leg carries the dwellings
    % UTILISATION gap as well as the stock). Same class of defect as the dln_x_res_cap/dln_x_res
    % mismatch found earlier the same day, and caught the same way -- by (D) failing.
    d_k_dw = gv('dln_k_dw_use');
    G1c  = w_c *((1-m_cnr-n_cnr).*d_c - s_crent*((m_crent-m_cnr)+(n_crent-n_cnr)).*d_k_dw);
G1ib = w_ib*(1-m_ib-n_ib).* d_ib;
G1ih = w_ih*(1-m_ih-n_ih).* d_ih;
G1gc = w_gc*(1-m_g-w_nm_g).* d_g;
G1gi = w_gi*(1-m_gi-n_gi).* d_ig;   % PHASE 1: gi has its own content; was m_ib/n_ib
% STAGE D-1 (2026-08-04): export leg now valued at resource-vs-non-resource content -- the
% uncovered part is total export demand minus what the split routes to market+non-market.
% Collapses to w_x*(1-m_x-n_x)*d_x when m_xres==m_xnr and n_xres==n_xnr.
m_xres=P('m_xres'); m_xnr=P('m_xnr'); n_xres=P('n_xres'); n_xnr=P('n_xnr'); w_x_res=P('w_x_res');
m_xoth=P('m_xoth'); n_xoth=P('n_xoth'); m_xag=P('m_xag'); n_xag=P('n_xag'); w_x_ag_val=P('w_x_ag_val');
s_crent=P('s_crent'); m_cnr=P('m_cnr'); m_crent=P('m_crent'); n_cnr=P('n_cnr'); n_crent=P('n_crent');
% ⚠ READ THE ACCUMULATOR'S ACTUAL DRIVER, dln_x_res_use -- NOT dln_x_res, and no longer
% dln_x_res_cap either (Stage G, 2026-08-04: dln_x_res_use = cap + chi_xsup*eta_xm*d(q_m_gap)).
% Both accumulators in au_pac.mod read dln_x_res_cap. This row read dln_x_res until 2026-08-04
% and was WRONG the whole time -- invisible only because the split was disabled, so the
% coefficient (m_xres-m_xnr) was exactly 0 and the two drivers were multiplied by nothing.
% Caught in the shock-conditional auspac, where it surfaced as eps_q_m failing (D) at 9.8e-04.
d_x_res = gv('dln_x_res_use');
% STAGE I (2026-08-04): the export leg is now THREE-way (resource / agriculture / other), so
    % the uncovered content is total export demand minus what all three legs route. Collapses to
    % the two-way form at chi_xag=0, where m_xoth==m_xnr exactly and d_x_ag is identically 0.
d_x_ag = gv('dln_x_ag_use');
    G1x  = w_x *((1-m_xoth-n_xoth).*d_x - w_x_res*((m_xres-m_xoth)+(n_xres-n_xoth)).*d_x_res ...
                                       - w_x_ag_val*((m_xag-m_xoth)+(n_xag-n_xoth)).*d_x_ag);
G1 = G1c+G1ib+G1ih+G1gc+G1gi+G1x;
G2 = -w_m*d_m;                                     % identical series to L7
% STAGE F (2026-08-04): the import-SUBSTITUTION channel. dln_Q_nm_dem now subtracts
%   phi_msub*w_m*(w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e)),
% i.e. import penetration displaces domestic market VA one-for-one. sd_gap = E - P, so a term
% SUBTRACTED on the P side enters here with a PLUS sign: it is the absorber that answers G2, and
% it is exactly zero under a pure demand shock (imports then rise with iad, so the bracket
% vanishes). Identically 0 at phi_msub=0, so the pre-Stage-F attribution stays reproducible.
% Unlike G4/G5 this needs its OWN group rather than a scaling of an existing one -- what it
% mirrors is a production-side term, not an expenditure-side reconciliation line.
phi_msub=P('phi_msub'); w_m_ne=P('w_m_ne'); w_m_e=P('w_m_e'); beta_m_ne=P('beta_m_ne'); beta_m_e=P('beta_m_e');
G2b = phi_msub*w_m*( w_m_ne*(gv('dln_m_ne') - beta_m_ne*gv('iad')) ...
                   + w_m_e *(gv('dln_m_e')  - beta_m_e *gv('iad_e')) );
% STAGE M: L8 is the farm-inventory absorber and belongs with the farm VA row it answers. At
% chi_ivag = 1, iv_ag == w_qn_ag*yhat_ag_gap identically, so L8 cancels V5's gap part exactly and
% G3a collapses toward the mining row alone. chi_ivag = 0 zeroes L8 and restores the prior form.
% STAGE O: L9 is the MINING-inventory absorber and belongs in the same group, for the same reason
% -- it answers V1 exactly as L8 answers V5. chi_ivm = 0 zeroes L9 and restores the prior form.
G3a = V1 + V5 + L8 + L9;                            % -w_qn_m*dlnQm - w_qn_ag*dlnQag + d(iv_ag) + d(iv_m)
G3b = V4;                                            % -w_qn_dw*dlnQdw (carries beta_dw_c feed)

yhatnmdem_lag = zeros(1,H); yhatnmdem_lag(2:H) = yhatnmdem(1:H-1);
yhatnmkdem = gv('yhat_nmk_dem'); yhatnmkdem_lag = zeros(1,H); yhatnmkdem_lag(2:H) = yhatnmkdem(1:H-1);
qnmabs = gv('qn_m_abs'); dqnmabs = diffz(qnmabs,H);
% STAGE A (2026-08-04): ln_Q_E now carries cap_rec_E, the expenditure-side MIRROR of the same two
% theta_dem/theta_dem_nmk drains, so the surviving G4 contribution to sd_gap is scaled by
% (1-phi_cap_rec) -- at the shipped phi_cap_rec=1 the group cancels identically and this row is 0.
% Without this factor the M4 reconstruction assert below fails by exactly the mirrored amount.
% kappa_mqc's leg is NOT mirrored (cap_rec_E covers only the two demand-to-potential ECs).
phi_cap_rec = 0; if any(strcmp(M_.param_names,'phi_cap_rec')), phi_cap_rec = P('phi_cap_rec'); end   % cap_rec_E DELETED 2026-08-08
phi_sup_rec = P('phi_sup_rec');
G4 = (1-phi_cap_rec)*(theta_dem*yhatnmdem_lag + theta_dem_nmk*yhatnmkdem_lag) + kappa_mqc*dqnmabs;   % kappa_mqc=0 compiled -> 3rd term is exactly 0

idx_epsq = sidx('eps_q'); idx_epsnmk = sidx('eps_nmk');
eps_q_full   = stdv(idx_epsq)  * E(idx_epsq,  :);
eps_nmk_full = stdv(idx_epsnmk)* E(idx_epsnmk,:);
d_eps_q = diffz(eps_q_full,H); d_eps_nmk = diffz(eps_nmk_full,H);
% STAGE E (2026-08-04): scaled by (1-phi_sup_rec); ln_Q_E now carries sup_rec_E, the expenditure
% counterpart of these same two IS residuals, so at phi_sup_rec=1 the group cancels identically.
G5 = (1-phi_sup_rec)*(-w_qn_nm*d_eps_q - w_qn_nmk*d_eps_nmk);

dln_ib_m_full = gv('dln_ib_m');
% STAGE J (2026-08-04): the mining-capex row is now the SHORTFALL against BOTH accumulators --
% dln_Q_nmk_dem gained a phi_mcapex_nmk add-back, so the uncovered part is
% (m_ib+n_ib) - phi_mcapex_dom - phi_mcapex_nmk, not - phi_mcapex_dom alone. At chi_mcapex=1
% this is exactly 0 (mining capex is routed as an ordinary capital-goods dollar) and the row
% vanishes; at chi_mcapex=0 phi_mcapex_nmk is 0 and it collapses to the pre-J form.
g6_coef = w_ib*w_ib_m*(m_ib+n_ib-phi_mcapex_dom-phi_mcapex_nmk);
G6 = g6_coef * dln_ib_m_full;

legnames_B = {'G1','G2','G2b','G3a','G3b','G4','G5','G6'};
legs_B = {G1,G2,G2b,G3a,G3b,G4,G5,G6};
FB = cell(1,numel(legs_B));
for k = 1:numel(legs_B), FB{k} = ar1filter(theta_E, legs_B{k}, H); end
sumFB = zeros(1,H); for k=1:numel(FB), sumFB = sumFB + FB{k}; end
m4_recon_resid = max(abs(sumFB(ret) - sd_full(ret)));
[~, m4_argmax_i] = max(abs(sumFB(ret) - sd_full(ret)));
m4_argmax_t = ret(m4_argmax_i);

beta_B = zeros(1,numel(legs_B)); std_FB = zeros(1,numel(legs_B)); shutoff_B = zeros(1,numel(legs_B));
for k = 1:numel(legs_B)
    c = cov(sd_full(ret)', FB{k}(ret)');
    beta_B(k) = c(1,2)/var_sd; std_FB(k) = std(FB{k}(ret)); shutoff_B(k) = std(sd_full(ret) - FB{k}(ret));
end

% G1-internal component filtering (β + shutoff within G1)
g1names = {'G1c','G1ib','G1ih','G1gc','G1gi','G1x'};
g1comps = {G1c,G1ib,G1ih,G1gc,G1gi,G1x};
beta_g1c = zeros(1,6); std_g1c = zeros(1,6); shutoff_g1c = zeros(1,6);
for k = 1:6
    Fk = ar1filter(theta_E, g1comps{k}, H);
    c = cov(sd_full(ret)', Fk(ret)');
    beta_g1c(k) = c(1,2)/var_sd; std_g1c(k) = std(Fk(ret)); shutoff_g1c(k) = std(sd_full(ret) - Fk(ret));
end

% static coefficient identities (live, DE-M2). G2b does NOT enter them: under the uniform-impulse
% convention these identities are written for, imports rise exactly with iad, so import penetration
% and hence G2b are identically zero. The Stage F channel is by construction invisible to a pure
% demand impulse -- that is the property that lets it land without disturbing the closed shocks.
sumG1_static = w_c*(1-m_c-n_c) + w_ib*(1-m_ib-n_ib) + w_ih*(1-m_ih-n_ih) + w_gc*(1-m_g-w_nm_g) + w_gi*(1-m_gi-n_gi) + w_x*(1-m_x-n_x);
g1plusg2_static = sumG1_static - w_m;
impact_uncovered_static = w_qn_m + w_qn_dw + w_qn_ag;
gap_vs_g6 = impact_uncovered_static - g1plusg2_static;

bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M4: Level-B structural regrouping (G1..G6) ----';
L{end+1} = sprintf('reconstruction max_t|sum_G F_G - sd_gap| (ret) = %.3e  [< 1e-8]  (argmax t=%d if nonzero)', m4_recon_resid, m4_argmax_t);
L{end+1} = sprintf('%-6s %10s %10s %12s', 'group','beta','std(F)','shutoff');
for k = 1:numel(legs_B)
    L{end+1} = sprintf('%-6s %10.4f %10.4f %12.4f', legnames_B{k}, beta_B(k), std_FB(k)*100, shutoff_B(k)*100); %#ok<AGROW>
end
L{end+1} = '  -- G1 internal components --';
for k = 1:6
    L{end+1} = sprintf('  %-6s %10.4f %10.4f %12.4f', g1names{k}, beta_g1c(k), std_g1c(k)*100, shutoff_g1c(k)*100); %#ok<AGROW>
end
L{end+1} = sprintf('static: Sigma_G1 = %.10f   G1+G2 = %.10f   w_qn_m+w_qn_dw+w_qn_ag = %.6f', sumG1_static, g1plusg2_static, impact_uncovered_static);
L{end+1} = sprintf('static: (w_qn_m+w_qn_dw+w_qn_ag) - (G1+G2) = %.7f   vs G6 coefficient w_ib*w_ib_m*(m_ib+n_ib-phi_mcapex_dom) = %.7f  [should match -- uniform-impulse convention moves dln_ib_m, G1 holds it at zero; NOT a closure failure]', ...
                    gap_vs_g6, g6_coef);
L{end+1} = sprintf('G4 note: kappa_mqc = %.6g compiled (leg dead if 0, kept for completeness)', kappa_mqc);
fprintf('%s\n', strjoin(L(bs:end),'\n'));

assert(m4_recon_resid < 1e-8, sprintf('M4 Level-B reconstruction FAILED: max resid = %.3e at t=%d (>= 1e-8)', m4_recon_resid, m4_argmax_t));

% --- G3b sub-split: dwellings demand-vs-shock attribution (re-run :2408 twice from zero) ---
ph_gap_full = gv('ph_gap');
ph_gap_lag = zeros(1,H); ph_gap_lag(2:H) = ph_gap_full(1:H-1);
idx_epsqdw = sidx('eps_q_dw');
eps_q_dw_full = stdv(idx_epsqdw) * E(idx_epsqdw,:);
rho_dw = P('rho_dw'); psi_dw = P('psi_dw'); beta_dw_c = P('beta_dw_c');
dwD = zeros(1,H); dwE = zeros(1,H);
for t = 2:H
    dwD(t) = rho_dw*dwD(t-1) + psi_dw*ph_gap_lag(t) + beta_dw_c*yhatnmdem_lag(t);
    dwE(t) = rho_dw*dwE(t-1) + eps_q_dw_full(t);
end
yhatdwgap = gv('yhat_dw_gap');
dw_split_resid = max(abs((dwD(ret)+dwE(ret)) - yhatdwgap(ret)));

lnQNdw = gv('ln_QN_dw'); dlnQNdw = diffz(lnQNdw,H);
ddwD = diffz(dwD,H); ddwE = diffz(dwE,H);
V4pot = -w_qn_dw*dlnQNdw; V4dem = -w_qn_dw*ddwD; V4shk = -w_qn_dw*ddwE;
FV4pot = ar1filter(theta_E, V4pot, H); FV4dem = ar1filter(theta_E, V4dem, H); FV4shk = ar1filter(theta_E, V4shk, H);
v4names = {'V4_pot','V4_dem(dwD)','V4_shk(dwE)'};
FV4 = {FV4pot, FV4dem, FV4shk};
beta_v4 = zeros(1,3); std_v4 = zeros(1,3); shutoff_v4 = zeros(1,3);
for k=1:3
    c = cov(sd_full(ret)', FV4{k}(ret)');
    beta_v4(k)=c(1,2)/var_sd; std_v4(k)=std(FV4{k}(ret)); shutoff_v4(k)=std(sd_full(ret)-FV4{k}(ret));
end

bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M4 G3b sub-split: dwellings demand(dwD)-vs-shock(dwE) attribution ----';
L{end+1} = sprintf('dwD+dwE == yhat_dw_gap max resid (ret) = %.3e  [< 1e-8]', dw_split_resid);
L{end+1} = sprintf('%-14s %10s %10s %12s', 'V4 component','beta','std(F)','shutoff');
for k=1:3
    L{end+1} = sprintf('%-14s %10.4f %10.4f %12.4f', v4names{k}, beta_v4(k), std_v4(k)*100, shutoff_v4(k)*100); %#ok<AGROW>
end
fprintf('%s\n', strjoin(L(bs:end),'\n'));

assert(dw_split_resid < 1e-8, sprintf('M4 G3b dwellings sub-split FAILED: max resid = %.3e (>= 1e-8)', dw_split_resid));

% ============================================================================================
% M5 -- per-shock variance decomposition + peaks (REPORT-ONLY). Row-vector propagation
% (CC-C3): never form T^k -- v' <- v'*T each step, one pass over all shocks per k.
% ============================================================================================
K = 4096;
idx_sd = row('sd_gap'); e_row = zeros(1,n); e_row(idx_sd) = 1;
v = e_row; contrib = zeros(1,ne); last_term = zeros(1,ne);
for k = 0:K
    resp = v*R;                          % 1 x ne
    term = (resp .* stdv').^2;
    contrib = contrib + term;
    if k == K, last_term = term; end
    v = v*T;
end
totalVar = sum(contrib);
simVar = var(sd_full(ret));
ratioVar = totalVar/simVar;
nz = find(stdv > 0)';
tailratio = zeros(size(nz));
for kk = 1:numel(nz), j = nz(kk); if contrib(j) > 0, tailratio(kk) = last_term(j)/contrib(j); else, tailratio(kk) = 0; end, end
badtail = any(tailratio > 1e-12);
evT = abs(eig(T)); [evT_sorted, evT_ix] = sort(evT,'descend'); %#ok<ASGLU>
slow_modes = evT_sorted(evT_sorted > 0.999);

[~, ordnz] = sort(contrib(nz),'descend');
nz_sorted = nz(ordnz);
top15 = nz_sorted(1:min(15,numel(nz_sorted)));
top10 = nz_sorted(1:min(10,numel(nz_sorted)));

bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M5: per-shock unconditional variance decomposition of sd_gap (REPORT-ONLY) ----';
% ARG-COUNT FIX 2026-08-03 (main session): the format has FOUR slots but was passed THREE
% arguments, so every field printed one position left (K showed totalVar, "Sigma_j Var_j"
% showed simVar, "sim var" showed the RATIO, and "ratio" printed empty) — the line read as a
% 2000x reconciliation failure when the true ratio was 0.952, inside its own stated band.
% Units note: both variances are FRACTION-class (sd_gap/100), so 4.2815e-04 = (2.0692/100)^2.
L{end+1} = sprintf('K=%d truncation. Sigma_j Var_j = %.6e   sim var(sd_gap)(ret) = %.6e   ratio = %.4f  [expect 0.95-1.05, MC noise]', K, totalVar, simVar, ratioVar);
L{end+1} = sprintf('truncation tail: %d/%d nonzero-stderr shocks have last-term/Var_j > 1e-12 (badtail=%d).', sum(tailratio>1e-12), numel(nz), badtail);
if badtail
    L{end+1} = sprintf('  ** FAT TAIL -- evidence of SLOW STABLE MODES (NOT a unit root; sd_gap cannot inherit one, dD->0 => sd_gap->0 by F3). Slow |eig(T)|>0.999 modes: %s', mat2str(slow_modes',6));
else
    L{end+1} = '  tail negligible at K=4096 for all nonzero-stderr shocks.';
end
L{end+1} = sprintf('%-18s %14s %10s', 'shock (top15)','Var_j','share');
for kk = 1:numel(top15)
    j = top15(kk);
    L{end+1} = sprintf('%-18s %14.6e %10.4f', M_.exo_names{j}, contrib(j), contrib(j)/totalVar); %#ok<AGROW>
end
fprintf('%s\n', strjoin(L(bs:end),'\n'));

% --- per-shock IRF peak table: {E14's seven} U {top10 by variance share}, H=400 ---
E14_SHOCKS = {'eps_i','eps_pcom','eps_g','eps_q','eps_iv','eps_q_us','eps_wdr'};
e14idx = cellfun(@(s) sidx(s), E14_SHOCKS);
peakset = e14idx;
for kk = 1:numel(top10)
    if ~any(peakset == top10(kk)), peakset(end+1) = top10(kk); end %#ok<AGROW>
end

Hirf = 400;
idx_ya = row('yhat_au'); idx_yE = row('yhat_E'); idx_sdg = row('sd_gap');
idx_ydiv = row('yhat_div');
bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M5 per-shock IRF peaks (H=400, x100%, 1-std shock; built from T,R directly -- ln_Q_div/yhat_div are NOT in the stoch_simul list, DE-M6) ----';
L{end+1} = sprintf('%-12s %10s %10s %10s %14s', 'shock','yhat_au','yhat_E','sd_gap','yhat_div-yhat_au');
pk = @(z) z(find(abs(z)==max(abs(z)),1));
for kk = 1:numel(peakset)
    j = peakset(kk); if stdv(j) == 0, continue; end
    Yk = zeros(n,Hirf); Yk(:,1) = R(:,j)*stdv(j); for t=2:Hirf, Yk(:,t) = T*Yk(:,t-1); end
    pya = pk(Yk(idx_ya,:))*100; pyE = pk(Yk(idx_yE,:))*100; psd = pk(Yk(idx_sdg,:))*100;
    pDD = pk(Yk(idx_ydiv,:) - Yk(idx_ya,:))*100;
    L{end+1} = sprintf('%-12s %+10.4f %+10.4f %+10.4f %+14.4f', M_.exo_names{j}, pya, pyE, psd, pDD); %#ok<AGROW>
end
fprintf('%s\n', strjoin(L(bs:end),'\n'));

% ============================================================================================
% M6 -- theta_E separation: the FREE wedge D vs the filtered sd_gap (REPORT-ONLY).
% ============================================================================================
D_ret = D_full(ret); dD_ret = dD_full(ret);
std_D = std(D_ret); std_dD = std(dD_ret);
amp_measured = std_sd/std_dD;
rho_th = 1-theta_E;
gain_dc = 1/(1-rho_th);            % = 1/theta_E
gain_pi = 1/(1+rho_th);
gain_white = 1/sqrt(1-rho_th^2);
half_life = log(0.5)/log(rho_th);

acf_dD = acf_manual(dD_ret, 4);

ABS_COMPARATOR_1 = 0.5151;   % EXTERNAL DATA REFERENCE (NOT a model parameter): F6 comparator (1),
                              % 100*(SD(E)-SD(P))/GDP, ABS 5206, research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC_v2.md F6
                              % / sd_gap_data_benchmark.py. Printed for the like-for-like comparator (4) line.
excess_ratio = (std_dD*100)/ABS_COMPARATOR_1;
% HEURISTIC classification only (SD_GAP_SPEC_v2.md M6/DE-X5 gives the qualitative rule -- "std(dD)
% ~ 0.5-0.9 with low autocorrelation" -> persistence -- but no numeric boundary; the 0.3/0.7/1.3
% thresholds below are THIS SCRIPT's convenience labelling, not a spec-mandated cutoff or a model
% parameter. The raw numbers (excess_ratio, ACF(dD) lag-1) are printed either way so the user/main
% session can override this label -- "the numbers win" (spec Adjudication).
if abs(acf_dD(1)) < 0.3 && excess_ratio >= 0.7 && excess_ratio <= 1.3
    flip_verdict = 'theta_E-persistence (std(dD) is data-like; the DC-gain-10 filter explains most of the excess)';
elseif excess_ratio > 1.3
    flip_verdict = 'aggregation-wedge (std(dD) itself already exceeds the ABS comparator)';
else
    flip_verdict = 'mixed (neither condition cleanly met -- see printed numbers)';
end

% I(1) detectors on D (a-priori I(1), F12; these confirm/quantify, not discover)
nblk = 5; blocklen = floor(numel(D_ret)/nblk);
blockrms = zeros(1,nblk);
for b = 1:nblk
    idxb = (b-1)*blocklen+1 : b*blocklen;
    blockrms(b) = sqrt(mean(D_ret(idxb).^2));
end
VRk = [1 4 8 20]; VR = zeros(size(VRk));
for kk = 1:numel(VRk)
    VR(kk) = variance_ratio(D_ret, VRk(kk));
end

% F13 star-split (model-wide convention; measure only)
ln_C_star = gvr('ln_C_star'); ln_IB_star = gvr('ln_IB_star'); ln_IH_star = gvr('ln_IH_star');
star_combo = w_c*ln_C_star + w_ib*ln_IB_star + w_ih*ln_IH_star;
std_star = std(star_combo); corr_star_sd = corr(star_combo', sd');

% open-question-5: share_E_sum_nom vs sd_gap (LOW corr EXPECTED, IA-N9)
share_E_sum_nom_ret = gvr('share_E_sum_nom');
std_shareE = std(share_E_sum_nom_ret); corr_shareE_sd = corr(share_E_sum_nom_ret', sd');

bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M6: theta_E separation -- the FREE wedge D vs the filtered sd_gap (REPORT-ONLY) ----';
L{end+1} = sprintf('std(D)=%.4f  std(sd_gap)=%.4f  std(dD)=%.4f   [all x100, pp]', std_D*100, std_sd*100, std_dD*100);
L{end+1} = sprintf('measured amplification std(sd_gap)/std(dD) = %.3f   frequency band [%.3f, %.3f]  DC gain=%.3f  white-noise ref=%.3f', ...
                    amp_measured, gain_pi, gain_dc, gain_dc, gain_white);
L{end+1} = sprintf('half-life ln(0.5)/ln(1-theta_E) = %.2f q   (theta_E=%.4g)', half_life, theta_E);
L{end+1} = sprintf('ACF(dD), lags 1-4: %.4f  %.4f  %.4f  %.4f', acf_dD(1), acf_dD(2), acf_dD(3), acf_dD(4));
L{end+1} = sprintf('LIKE-FOR-LIKE (F6 comparator 4): std(dD)*100 = %.4f  vs ABS comparator(1) std = %.4f  ->  ratio = %.3f', ...
                    std_dD*100, ABS_COMPARATOR_1, excess_ratio);
L{end+1} = sprintf('DE-X5 flip-test verdict: %s', flip_verdict);
L{end+1} = sprintf('I(1) detector (a) un-demeaned per-block RMS of D, %d blocks: %s', nblk, mat2str(blockrms*100,6));
L{end+1} = sprintf('I(1) detector (b) variance ratios VR(k)=Var(D_t-D_t-k)/(k*Var(dD)), k in {1,4,8,20}: %s  [flat~1 => I(0)-like; growing toward 2-2*ACF => I(1)-like]', mat2str(VR,6));
L{end+1} = sprintf('F13 star-split (model-wide convention, measure only): std(w_c*ln_C_star+w_ib*ln_IB_star+w_ih*ln_IH_star) = %.4f  corr with sd_gap = %.4f', std_star*100, corr_star_sd);
L{end+1} = sprintf('open-q5 (:2817 share_E_sum_nom ~ sd_gap claim): std(share_E_sum_nom)=%.4f  corr(share_E_sum_nom,sd_gap)=%.4f  [LOW corr is the EXPECTED/predicted result per IA-N9, not noise]', std_shareE, corr_shareE_sd);
fprintf('%s\n', strjoin(L(bs:end),'\n'));

% ============================================================================================
% M7 -- theta_E=0 stress arm: RULED NOT RUN (decision, per SD_GAP_SPEC_v2.md M7).
% ============================================================================================
bs = numel(L)+1;
L{end+1} = '';
L{end+1} = '---- M7: theta_E=0 stress arm -- RULED NOT RUN ----';
L{end+1} = 'By F1 the GDP-E block {ln_Q_E, yhat_E, sd_gap, cap_rec_E, ln_Q_div, yhat_div} is report-only by';
L{end+1} = 'reference graph (it appears only in its own equations, its declarations, the LT_Y group, the';
L{end+1} = 'steady_state_model block, the stoch_simul list, and comments).';
L{end+1} = 'CLAIM CORRECTED 2026-08-04 (Stage A): this block previously argued "with theta_E=0, ln_Q_E becomes';
L{end+1} = 'character-identical to ln_Q_div, so ln_Q_div IS the theta_E=0 arm". That equivalence held only';
L{end+1} = 'BEFORE the cap_rec_E mirror -- ln_Q_E now also carries cap_rec_E, which ln_Q_div deliberately does';
L{end+1} = 'NOT (it is kept as the pure free expenditure Divisia). At phi_cap_rec=0 the old equivalence is';
L{end+1} = 'restored exactly; at phi_cap_rec=1, ln_Q_div is the "theta_E=0 AND mirror-off" arm, which is still';
L{end+1} = 'the right diagnostic baseline for the FREE wedge D but is no longer a pure theta_E counterfactual.';
L{end+1} = 'The conclusion is unchanged: a separate theta_E=0 re-solve would add a unit root to the spectrum';
L{end+1} = 'for no diagnostic gain (D is I(1), F12), and M6 (the D-vs-sd_gap separation) IS the stress arm.';
fprintf('%s\n', strjoin(L(bs:end),'\n'));

catch ME
    L{end+1} = '';
    L{end+1} = sprintf('*** sd_gap_decomp FAILED: %s ***', ME.message);
    L{end+1} = '(report above reflects everything computed before the failure -- evidence-preserving, check_nl.m precedent)';
    txt = strjoin(L,'\n');
    rpt = fullfile(fileparts(mfilename('fullpath')), 'sd_gap_decomp_report.txt');
    fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
    fprintf('\n%s\n', txt);
    rethrow(ME);
end

L{end+1} = '';
L{end+1} = 'sd_gap_decomp: ALL ASSERTS (M1-M4, incl. G3b sub-split) PASSED. M5-M7 are REPORT-ONLY (never asserted).';
L{end+1} = '=======================================================================================';
txt = strjoin(L,'\n');
rpt = fullfile(fileparts(mfilename('fullpath')), 'sd_gap_decomp_report.txt');
fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\nsd_gap_decomp PASSED. Report: %s\n', rpt);

% ===================== local functions =====================
function d = diffz(x, H)
% d(t) = x(t)-x(t-1) for t=2:H; d(1)=0 (unused -- filters below always start their own
% recursion at t=2 from a zero state, matching Yf(:,1)=0).
    d = zeros(size(x));
    d(2:H) = x(2:H) - x(1:H-1);
end

function F = ar1filter(theta, leg, H)
% F(t) = (1-theta)*F(t-1) + leg(t), F(1)=0, t=2:H -- run over the FULL pre-truncation path
% from a zero initial state so it matches Yf(:,1)=0 exactly (IA-B1/DE-B1/CC-R4).
    F = zeros(size(leg));
    for t = 2:H
        F(t) = (1-theta)*F(t-1) + leg(t);
    end
end

function r = acf_manual(x, maxlag)
% Sample autocorrelation, lags 1..maxlag (no Econometrics Toolbox dependency).
    x = x - mean(x); m = numel(x); c0 = sum(x.^2)/m;
    r = zeros(1,maxlag);
    for k = 1:maxlag
        r(k) = sum(x(1+k:m).*x(1:m-k))/m/c0;
    end
end

function vr = variance_ratio(D, k)
% VR(k) = Var(D_t - D_{t-k}) / (k*Var(dD)), evaluated entirely within the supplied (ret) window.
    dD1 = D(2:end) - D(1:end-1);
    varD1 = var(dD1);
    diffk = D(1+k:end) - D(1:end-k);
    vr = var(diffk) / (k*varD1);
end
