% comparator_arms_probe -- PROBE-ONLY (printed + CSV, no pin, no wall, no ratchet, no .mod edit).
% Re-creates, in the dd-form auspac, the shock experiments published as IRF figures by ECB-BASE (WP2315), ECB-(RE)BASE (WP2965),
% ECB-MC (WP3119), FR-BDF 2019 (wp736) and FR-BDF 2026 (WP1044), at each paper's OWN shock size and shape, and with the policy rule
% and/or the exchange rate held fixed where the paper holds them fixed. Writes every path (100 quarters, three regimes) to
% research/comparators/comparator_overlays_2026-09-29/auspac_ddform.csv in the schema of research/comparators/comparator_irfs_2026-09-26/README.md, so the
% auspac stacks against the digitised paper lines. The arm -> figure map is twin_arm_map.csv beside it.
%
% IDIOM: class_table_probe.m's (ROW 9) -- one backward compile + auspac_baseline for R0; pf_exhibit_setup / pf_solve_auspac for MCE;
% build_joint_mce('hybrid') + pf_map_auspac / pf_solve_ramp for HY; every forward number a DIFFERENCE from a no-shock path solved
% under the SAME conditioning variant (R9-P). Shapes go through the harness's own a.shape mechanism (pf_solve_auspac.m:157-162) and,
% for R0, the innovation matrix directly (shock_run_arm.m's construction generalised to a T-vector path).
%
% CONDITIONING VARIANTS (post-compile M_.params overrides, reset before every variant; the SAME override on the no-shock reference):
%   endo          nothing held fixed (the auspac's own standard)
%   rulefix       policy rule off: au_taylor_rho = au_taylor_pi_r = au_taylor_u_r = 0, so AU_I_GAP = res_AU_I_GAP exactly
%   fxfix         exchange rate exogenised: au_s_rho = au_s_uip = au_s_tot = au_s_pi = au_s_nfa = 0, so AU_S_GAP = res_AU_S_GAP
%   rulefix_fxfix both
%   neerfix / rulefix_neerfix  (ROW MW1.2, R149, register §1.-701) the fxfix overrides PLUS the NOMINAL rate held: fxfix holds
%                 the REAL gap AU_S_GAP (the nominal AU_E_L then moves through its PPP correction); these variants add a
%                 res_AU_S_GAP path, found by damped fixed-point iteration (pin <- pin - 0.8*dE_L), so that AU_E_L equals its
%                 same-variant no-shock path. The path is mirrored 1:1 into its belief partner (R132's partnered convention).
%                 Token per arm: NEER-PIN iters/max|dE_L| over the exported window; a pin that does not reach NEERTOL prints
%                 NEER-PIN FAILED and the arm writes NO rows. Arms '<id>_neer' are clones of every fxfix/rulefix_fxfix arm
%                 that does not itself shock the exchange rate; forward regimes warm-start from the R0 pin (neer_pins.mat).
% ⭐ IR1 (2026-10-05, research/model_build/programmes/irf_issues_workflow_2026-10-01, R160/R161; the L169A outputs are archived in asis_L169A/):
%   '_neerw' clones (IR1.1, C1, R161 option (a)): the NOMINAL rate pinned over the paper's display/hold window W only (ECB-MC 16 q,
%                 ECB-BASE 20, ECB-REBASE and FR-BDF 2019 40, FR-BDF 2026 41; read per arm from twin_arm_map.csv), RELEASED afterwards:
%                 the variant keeps the exchange-rate law LIVE (au_s_* not zeroed), the pin residual is zero after W, so the gap follows
%                 its own estimated law from the state it reached. Inside W the R0 path equals the '_neer' arm's (the E_L law alone fixes
%                 the required gap); the '_neer' arms (R161 option (b), the full-horizon pin) stay and are drawn beside.
%   fiscfix (IR1.2, C2): the tax and transfer stabilisers' feedback coefficients zeroed (FISC below) where the paper holds its fiscal
%                 rule: ECB-MC's basic elasticities (p.28 "partialization") and ECB-BASE ("exogenous fiscal and external blocks", §4.2).
%   sizing (IR1.3, C3): ECB-BASE D.9 normalised on the stated "+1pp on annual GDP-deflator inflation"; ECB-(RE)BASE Figs 8-9 on
%                 "potential GDP +1% on impact"; FR-BDF 2019's term premium at its own long-rate decay 0.80/q (tp_100bp_rho080_ruleoff).
%   G pin (IR1.5): every government-spending arm holds log G at its stated path exactly (res_AU_G iterated), so "sustained" G no
%                 longer drifts by regime. Tokens: NEER-PIN / G-PIN iters and max errors; W printed for window pins.
% ⚠ The belief VAR is insulated (register §1.-671): under rulefix the belief companion still believes in the estimated rule, and the
%   R0 long rate (AU_PV_I, a belief-state sum) does not see a forced path except through the partnered residual. Disclosed.
%
% CWD CONTRACT: auspac/model. Judge by comparator_arms_report.txt.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'comparator_arms_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
outdir = fullfile(repo, 'research', 'comparators/comparator_overlays_2026-09-29');
% ⭐ IR0.3 HOOKS (2026-10-05, research/model_build/programmes/irf_issues_workflow_2026-10-01, R160). All three are INERT when unset, so the record run is unchanged.
%   COMPARM_OUTDIR  write the CSV, the report AND neer_pins.mat to this directory instead (a switched model must never overwrite the
%                   record's pins);
%   COMPARM_SET     'name=value,...' post-compile M_.params overrides applied AFTER the arm's variant, to the no-shock reference AND
%                   the shocked run alike (the R0D_SET idiom of r0_supply_diag.m), in every regime;
%   COMPARM_DUMP    a directory: every arm x regime also writes <id>_<REG>_s1.csv / _s0.csv, the LEVELS of every endogenous and
%                   exogenous series on the shocked and the no-shock path, rows h = -maxlag..T-1 (ir_terms.py's input).
odir = getenv('COMPARM_OUTDIR'); if ~isempty(odir), outdir = odir; if ~isfolder(outdir), mkdir(outdir); end, end
XSET = {}; xs = getenv('COMPARM_SET');
if ~isempty(xs), for kv = strsplit(xs, ','), pq = strsplit(kv{1}, '='); XSET = [XSET, {strtrim(pq{1}), str2double(pq{2})}]; end, end %#ok<AGROW>
DUMP = getenv('COMPARM_DUMP'); if ~isempty(DUMP) && ~isfolder(DUMP), mkdir(DUMP); end
sfx = getenv('COMPARM_SUFFIX'); if ~isempty(sfx), sfx = ['_' sfx]; end
csvf = fullfile(outdir, ['auspac_ddform' sfx '.csv']); repf = fullfile(outdir, ['comparator_arms_report' sfx '.txt']);
global M_ options_
T = 200; HEXP = 100;                       % solved horizon (class table's); exported horizon (inner window, < 160)
fid = fopen(repf, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
[~, sha1raw] = system(sprintf('cd "%s" && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
frep('comparator_arms_probe | %s | model sha1 %s | T=%d exported %d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha1raw), T, HEXP);
fc = fopen(csvf, 'w');
fprintf(fc, 'model,paper,source_ref,shock,shock_definition,variant,variable,variable_definition,unit,horizon,horizon_unit,horizon_q,value,method,precision,notes,h\n');

VARIANTS = struct('endo', {{}}, ...
    'rulefix', {{'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0}}, ...
    'fxfix', {{'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0}}, ...
    'rulefix_fxfix', {{'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0}}, ...
    'neerfix', {{'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0}}, ...
    'rulefix_neerfix', {{'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0}});
% IR1.2 (C2): the fiscal stabilisers' FEEDBACK coefficients (consumption_joint.mod: AU_TAU_G_GAP :2852 au_tauG_ygap / au_rho_stab_2 /
% au_kappa_wG_stab; AU_TAU_GST_GAP :2579 au_tau_gst_y; AU_TAU_CIT_GAP :2900 au_cit_ygap; AU_TAU_PAYG_GAP :2198 alpha_tau;
% AU_TR_H_FISC :2888 and AU_TR_H_REAL_GAP :2945 au_alpha_tr_tauG / au_alpha_tr_u / au_alpha_tr_payg). Persistences are left alone: with
% every driver zero the gaps stay at their no-shock paths. Control: max|d| of each instrument over h <= 40 printed per fiscfix arm.
FISC = {'au_tauG_ygap',0,'au_rho_stab_2',0,'au_kappa_wG_stab',0,'au_tau_gst_y',0,'au_cit_ygap',0,'alpha_tau',0,'au_alpha_tr_u',0,'au_alpha_tr_tauG',0,'au_alpha_tr_payg',0};
TAYL = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0}; SFIX = {'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
VARIANTS.neerwin = {}; VARIANTS.rulefix_neerwin = TAYL;                                    % IR1.1: the exchange-rate law LIVE
VARIANTS.fiscfix = FISC; VARIANTS.fiscfix_neerfix = [SFIX, FISC]; VARIANTS.fiscfix_neerwin = FISC;
VARIANTS.rulefix_fiscfix_fxfix = [TAYL, SFIX, FISC]; VARIANTS.rulefix_fiscfix_neerfix = [TAYL, SFIX, FISC]; VARIANTS.rulefix_fiscfix_neerwin = [TAYL, FISC];
NEERTOL = 1e-6; NEERMAX_R0 = 40; NEERMAX_F = 14; NEERSTEP = 1.0;
if ~isempty(getenv('COMPARM_NEERMAX_F')), NEERMAX_F = str2double(getenv('COMPARM_NEERMAX_F')); end   % IR1.7 repair: joint E+G pins converge slower in MCE/HY   % pin tolerance on max|dE_L| over h <= HEXP; iteration caps; damping
SPIN = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')];          % the pin path goes into the live residual and its partner
if strcmp(getenv('COMPARM_NEER_NOPARTNER'), '1'), SPIN = {'res_AU_S_GAP'}; end   % control only (MW1.2 step 5: evidence/origin case C had no partner)
pinf = fullfile(outdir, 'neer_pins.mat');
VN = fieldnames(VARIANTS);

% ------------------------------------------------------------------ BACKWARD (R0)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0B = M_.params; enames = M_.endo_names; xnamesB = M_.exo_names;
% ROW RX1 (R409, register §1.-1131): a model whose gap law carries the momentum leg exogenises it with the rest of the law (every variant that
% zeroes au_s_rho also zeroes au_s_mom); a model without it is untouched. The MCE and HY joints are generated from this one and share its names.
if any(strcmp(M_.param_names, 'au_s_mom'))
    for fv = VN'
        kv = VARIANTS.(fv{1}); if any(strcmp(kv(1:2:end), 'au_s_rho')), VARIANTS.(fv{1}) = [kv, {'au_s_mom', 0}]; end
    end
    SFIX = [SFIX, {'au_s_mom', 0}];
end
% ROW UF (register §1.-1210): the exogenising variants zeroed only row EU's law, which is the (1-au_frb_on) branch of AU_S_GAP since row UF
% (au_frb_on 1), so the FR-BDF branch (au_fr_rho*S(-1), the discounted sum AU_PV_FRB) and the AR(1) premium stayed LIVE in every fxfix arm and
% the '_neer' pins diverged (glance R0, 2026-11-27: period 134). They are zeroed with the rest, so AU_S_GAP = AU_S_PREM = res_AU_S_GAP again.
% Row EU's real-rate increment au_ru_on*(AU_RUX-X_AU_RUREF) was missed the same way (EUL1's fxfix arms carried it); it is zeroed too.
% A model without these names is untouched.
ufx = {};
if any(strcmp(M_.param_names, 'au_ru_on')), ufx = [ufx, {'au_ru_on', 0}]; end
if any(strcmp(M_.param_names, 'au_frb_on')), ufx = [ufx, {'au_fr_rho', 0, 'au_frs_on', 0, 'au_sp_rho', 0}]; end
if any(strcmp(M_.param_names, 'au_stc_on')), ufx = [ufx, {'au_stc_on', 0}]; end   % ROW ST (register 1.-1229): the commodity-cycle leg sits in the FR-BDF branch
if ~isempty(ufx)
    for fv = VN'
        kv = VARIANTS.(fv{1}); if any(strcmp(kv(1:2:end), 'au_s_rho')), VARIANTS.(fv{1}) = [kv, ufx]; end
    end
    SFIX = [SFIX, ufx];
end
[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(T);
sim0B = auspac_simul_bw(initB, T, innov0B, [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper, block-recursive fallback first
rs0 = (lastB+1):(lastB+T);
L = lastB+1;
sh = struct();
sh.G = sim0B.AU_G(L).data / sim0B.AU_YER(L).data;
sh.C = sim0B.AU_HH_COR(L).data / sim0B.AU_YER(L).data;
sh.IBNM = sim0B.AU_IB_NM(L).data / sim0B.AU_YER(L).data;
sh.XNR = sim0B.AU_X_NR(L).data / sim0B.AU_YER(L).data;
sh.IH = sim0B.AU_IH(L).data / sim0B.AU_YER(L).data;   % Programme BC (BC0.3, §1.-1087): the dwelling arm's first-pass size
frep('baseline res_carry %s; launch shares G %.4f C %.4f IB_NM %.4f X_NR %.4f\n', bdescB.res_carry, sh.G, sh.C, sh.IBNM, sh.XNR);
rho_s = [pval('au_s_rho'), 0];   % ROW UF (register §1.-1210): the live law's two AR roots; under row UF the law's partial adjustment and the premium's
if any(strcmp(M_.param_names, 'au_frb_on')) && pval('au_frb_on') == 1, rho_s = [pval('au_fr_rho'), pval('au_sp_rho')]; end
rho_tp = pval('au_rho_tp'); ecm_g = pval('au_ecm_pac_g'); L1_g = pval('au_g_pac_L1');
frep('params read: exchange-rate roots %.4f %.4f au_rho_tp %.4f au_ecm_pac_g %.4f au_g_pac_L1 %.4f\n\n', rho_s(1), rho_s(2), rho_tp, ecm_g, L1_g);

% IR5.1 (C8, R169): the belief rate's own AR coefficient, read from the joint model's text (self-asserting, never typed here)
tok = regexp(fileread('consumption_joint.mod'), 'AU_BS_I_GAP\s*=\s*AU_BS_I_GAP\(-1\)\*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tok), 'comparator_arms_probe: the AU_BS_I_GAP law was not found in consumption_joint.mod (C8 open-loop partner)');
rhoB = str2double(tok{1}); frep('belief rate AR coefficient (C8): %.4f\n', rhoB);
ARMS = arm_table(T, sh, rho_s, rho_tp, ecm_g, L1_g, neer_windows(fullfile(repo, 'research', 'comparators/comparator_overlays_2026-09-29', 'twin_arm_map.csv')), rhoB);
onlyA = getenv('COMPARM_ONLY');        % optional: comma-separated arm ids to run alone (rows go to auspac_ddform_<suffix>.csv)
if ~isempty(onlyA)
    keep = ismember({ARMS.id}, strsplit(onlyA, ','));
    assert(any(keep), 'COMPARM_ONLY matched no arm'); ARMS = ARMS(keep);
end
nA = numel(ARMS);
regs = getenv('COMPARM_REGIMES'); if isempty(regs), regs = 'R0,MCE,HY'; end; REGS = strsplit(regs, ',');
frep('%d arms; regimes %s\n', nA, regs);
if ~isempty(XSET), frep('COMPARM_SET (after each variant): %s\n', xs); end
if ~isempty(DUMP), frep('COMPARM_DUMP: %s\n', DUMP); end

% normalised arms (cost-push): two-pass on R0 under the arm's own variant; IMP carried to PF/HY
for k = 1:nA, ARMS(k).scale = 1; end
ROWS = {};   % collected CSV rows (cell of strings) -- written at the end of each regime
% R0 loop, per variant
for iv = 1:numel(VN)
    v = VN{iv}; M_.params = P0B; setparams(VARIANTS.(v)); setparams(XSET);
    sim0v = auspac_simul_bw(initB, T, innov0B, [2 9 0]);
    for k = 1:nA
        A = ARMS(k); if ~strcmp(A.variant, v) || ~any(strcmp(A.regimes, 'R0')), continue, end
        if ~any(strcmp(REGS, 'R0')) && isempty(A.norm) && ~A.neer && ~A.gpin, continue, end
        if ~isempty(A.norm)      % two-pass normalisation on the Q1 base
            scale = 1; b = NaN;
            for pass = 1:4
                s1 = run_r0(A, scale, innov0B, exonB, initB, T, lastB);
                b = base_of(A.norm, s1, sim0v, rs0, A.norm_h);
                if abs(b - A.norm_target)/abs(A.norm_target) < 0.005, break, end
                scale = scale * A.norm_target / b;
            end
            ARMS(k).scale = scale;
            frep('  NORM %s: scale %.6g realised %.6g target %.4g\n', A.id, scale, b, A.norm_target);
        end
        if ~any(strcmp(REGS, 'R0')) && (~(ARMS(k).neer || ARMS(k).gpin) || any(any(load_pin(pinf, A.id, T)))), continue, end   % forward-only batch: reuse a saved R0 pin
        if ARMS(k).neer || ARMS(k).gpin
            [s1, pin, nit, mdE, mdG] = run_r0_pinned(ARMS(k), ARMS(k).scale, innov0B, exonB, initB, T, lastB, sim0v, rs0, SPIN, NEERTOL, NEERMAX_R0, NEERSTEP, HEXP);
            save_pin(pinf, A.id, pin);
            ntok = pin_token(ARMS(k), nit, mdE, mdG);
            if mdE > NEERTOL || mdG > NEERTOL, frep('R0  %-32s %-14s PIN FAILED (%s)\n', A.id, v, ntok); continue, end
            if ~any(strcmp(REGS, 'R0')), frep('R0  %-32s %-14s pin saved for the forward regimes (%s)\n', A.id, v, ntok); continue, end
        else
            s1 = run_r0(ARMS(k), ARMS(k).scale, innov0B, exonB, initB, T, lastB); ntok = '';
        end
        chk = strtrim([realised(ARMS(k), s1, sim0v, rs0) ' ' ntok]);
        frep('R0  %-32s %-14s %s\n', A.id, v, chk);
        ROWS = [ROWS; rows_of(ARMS(k), 'R0', s1, sim0v, rs0, HEXP, chk)]; %#ok<AGROW>
        if ~isempty(DUMP), dump_r0(DUMP, A.id, s1, sim0v, lastB, T); end
    end
end
M_.params = P0B;
flush_rows(fc, ROWS); ROWS = {};

DATE0 = dates('1900Q1'); rsF = DATE0:(DATE0+(T-1));   % the forward solvers' dseries date base (shared by MCE and HY)
% ------------------------------------------------------------------ MCE (PF)
if any(strcmp(REGS, 'MCE'))
S0 = pf_exhibit_setup(T);                 % compiles the MCE variant; M_ is now the MCE model
P0M = M_.params; mlP = S0.mlP;
mk_ds = @(oo) dseries(oo.endo_simul(:, mlP+(1:T))', DATE0, M_.endo_names);
frep('\nPF SETUP: %d hosts, beta %.4f\n', S0.binfo.n_hosts, S0.binfo.beta);
for iv = 1:numel(VN)
    v = VN{iv};
    if ~any(strcmp({ARMS.variant}, v)), continue, end
    M_.params = P0M; setparams(VARIANTS.(v)); setparams(XSET);
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
    [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
    ok0 = d0.ok && d0.relres < 1e-10;
    if ~ok0 && isfield(S0, 'oo2T0')
        bA = S0.fullb; bA.guess = S0.oo2T0.endo_simul; [oo0b, d0b] = pf_solve_auspac(T, S0.a, bA);
        if d0b.ok && d0b.relres < 1e-10, oo0 = oo0b; d0 = d0b; ok0 = true; end
    end
    frep('PF  no-shock [%s]: ok=%g relres %.3e : %s\n', v, d0.ok, d0.relres, string(ok0));
    if ~ok0, frep('  PF variant %s ABSENT (no-shock reference did not converge)\n', v); continue, end
    s0 = mk_ds(oo0);
    for k = 1:nA
        A = ARMS(k); if ~strcmp(A.variant, v) || ~any(strcmp(A.regimes, 'MCE')), continue, end
        a1 = S0.a; a1.ishk = find(ismember(S0.xnames, A.exo)); a1.Xall = add_extra(A, A.scale, a1.Xall, S0.xnames, T);
        assert(numel(a1.ishk) == numel(A.exo) && all(S0.a.x2p(a1.ishk) > 0), 'PF %s: exogenous not mapped', A.id);
        a1.shock = A.scale; a1.shape = A.path(:);
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        if A.neer || A.gpin
            [oo1, d1, ntok, okp] = pf_pinned(@(aa, bb) pf_solve_auspac(T, aa, bb), A, a1, b1, S0.xnames, SPIN, load_pin(pinf, A.id, T), mk_ds, s0, rsF, T, NEERTOL, NEERMAX_F, NEERSTEP, HEXP);
            if ~okp, frep('MCE %-32s %-14s PIN FAILED (%s)\n', A.id, v, ntok); continue, end
            route = ntok;
        else
        [oo1, d1] = pf_solve_auspac(T, a1, b1); route = '';
        end
        conv = d1.ok && isfinite(d1.relres) && d1.relres < 1e-10;
        if ~conv && ~A.neer && ~A.gpin && isfield(S0, 'oo2T0')
            b1r = S0.fullb; b1r.shock = true; b1r.guess = S0.oo2T0.endo_simul;
            [oo1r, d1r] = pf_solve_auspac(T, a1, b1r);
            if d1r.ok && isfinite(d1r.relres) && d1r.relres < 1e-10, oo1 = oo1r; d1 = d1r; conv = true; route = 'RETRY-2TSEED'; end
        end
        if ~conv && ~A.neer && ~A.gpin
            b2 = S0.fullb; b2.shock = true; b2.guess = oo0.endo_simul; b2.pereq = 0;
            [oo1b, d1b] = pf_solve_pereq(T, a1, b2);
            if any(strcmp(d1b.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1b.relres) && d1b.relres < 1e-10
                oo1 = oo1b; d1 = d1b; conv = true; route = 'FALLBACK-PEREQ';
            end
        end
        if ~conv, frep('MCE %-32s %-14s REFUSED ok=%g relres %.3e\n', A.id, v, d1.ok, d1.relres); continue, end
        s1 = mk_ds(oo1); chk = realised(A, s1, s0, rsF);
        frep('MCE %-32s %-14s relres %.2e %s %s\n', A.id, v, d1.relres, route, chk);
        flush_rows(fc, rows_of(A, 'MCE', s1, s0, rsF, HEXP, [chk ' ' route]));
        if ~isempty(DUMP), dump_pf(DUMP, A.id, 'MCE', oo1, oo0, mlP, T); end
    end
end
M_.params = P0M;
flush_rows(fc, ROWS); ROWS = {};
end

% ------------------------------------------------------------------ HYBRID (HY)
if any(strcmp(REGS, 'HY'))
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH, ~] = auspac_baseline(2*T);
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(2*T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
bHyb = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0H = M_.params;
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
mlH = a0h.mlP; mk_dsH = @(oo) dseries(oo.endo_simul(:, mlH+(1:T))', DATE0, M_.endo_names);
optH = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);
frep('\nHY MODEL BUILT: mode=%s fin.on=%d\n', bHyb.mode, bHyb.fin.on);
for iv = 1:numel(VN)
    v = VN{iv};
    if ~any(strcmp({ARMS.variant}, v)), continue, end
    M_.params = P0H; setparams(VARIANTS.(v)); setparams(XSET);
    [oo0, d0] = pf_solve_ramp(T, a0h, optH);
    ok0 = ~isfield(d0, 'rampfail') && fld(d0,'ok',0) && fld(d0,'relres',Inf) < 1e-10;
    frep('HY  no-shock [%s]: ok=%g relres %.3e : %s\n', v, fld(d0,'ok',NaN), fld(d0,'relres',NaN), string(ok0));
    if ~ok0, frep('  HY variant %s ABSENT (no-shock reference did not converge)\n', v); continue, end
    s0 = mk_dsH(oo0);
    for k = 1:nA
        A = ARMS(k); if ~strcmp(A.variant, v) || ~any(strcmp(A.regimes, 'HY')), continue, end
        a1 = a0h; a1.ishk = find(ismember(xnamesB, A.exo)); a1.Xall = add_extra(A, A.scale, a1.Xall, xnamesB, T);
        assert(numel(a1.ishk) == numel(A.exo) && all(a0h.x2p(a1.ishk) > 0), 'HY %s: exogenous not mapped', A.id);
        a1.shock = A.scale; a1.shape = A.path(:);
        b1 = optH; b1.shock = true; b1.guess = oo0.endo_simul;
        if A.neer || A.gpin
            [oo1, d1, ntok, okp] = pf_pinned(@(aa, bb) pf_solve_ramp(T, aa, bb), A, a1, b1, xnamesB, SPIN, load_pin(pinf, A.id, T), mk_dsH, s0, rsF, T, NEERTOL, NEERMAX_F, NEERSTEP, HEXP);
            if ~okp, frep('HY  %-32s %-14s PIN FAILED (%s)\n', A.id, v, ntok); continue, end
            route = ntok;
        else
        [oo1, d1] = pf_solve_ramp(T, a1, b1); route = '';
        end
        conv = ~isfield(d1, 'rampfail') && fld(d1,'ok',0) && isfinite(fld(d1,'relres',Inf)) && fld(d1,'relres',Inf) < 1e-10;
        if ~conv && ~A.neer && ~A.gpin
            b2 = optH; b2.shock = true; b2.guess = oo0.endo_simul; b2.pereq = 0;
            [oo1b, d1b] = pf_solve_pereq(T, a1, b2);
            if any(strcmp(d1b.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1b.relres) && d1b.relres < 1e-10
                oo1 = oo1b; d1 = d1b; conv = true; route = 'FALLBACK-PEREQ';
            end
        end
        if ~conv, frep('HY  %-32s %-14s REFUSED\n', A.id, v); continue, end
        s1 = mk_dsH(oo1); chk = realised(A, s1, s0, rsF);
        frep('HY  %-32s %-14s relres %.2e %s %s\n', A.id, v, d1.relres, route, chk);
        flush_rows(fc, rows_of(A, 'HY', s1, s0, rsF, HEXP, [chk ' ' route]));
        if ~isempty(DUMP), dump_pf(DUMP, A.id, 'HY', oo1, oo0, mlH, T); end
    end
end
M_.params = P0H;
flush_rows(fc, ROWS);
end
fclose(fc);
frep('\nCOMPARATOR ARMS PROBE: DONE\n'); fclose(fid);

% ======================================================================= local functions
function r = ol_g(p, ecm_g, L1_g)
e = p - [0; p(1:end-1)];
r = e + ecm_g*[0; p(1:end-1)] - L1_g*[0; e(1:end-1)];
end

function x = ternary_vec(cond, f, n)
if cond, x = f(); else, x = nan(n, 1); end
end

function v = fld(d, name, default)
if isstruct(d) && isfield(d, name), v = d.(name); else, v = default; end
end

function dump_r0(dir, id, s1, s0, last, T)
% IR0.3: levels of every series simul_backward_model returns (endogenous and exogenous), rows h = -maxlag..T-1
global M_
L = max(M_.maximum_lag, 4); rr = (last+1-L):(last+T); h = (-L:T-1)';   % 4 history rows: diff(X(-1)) needs X(-2) at h = 0
for w = {{'s1', s1}, {'s0', s0}}
    ds = w{1}{2}; nm = ds.name(:)'; X = ds(rr).data;
    write_dump(fullfile(dir, sprintf('%s_R0_%s.csv', id, w{1}{1})), h, nm, X);
end
write_params(fullfile(dir, sprintf('%s_R0_params.csv', id)));
end

function dump_pf(dir, id, reg, oo1, oo0, ml, T)
% IR0.3: the forward solvers' endo_simul and exo_simul, rows h = -ml..T-1 (terminal columns dropped)
global M_
h = (-ml:T-1)'; nm = [M_.endo_names(:)', M_.exo_names(:)'];
for w = {{'s1', oo1}, {'s0', oo0}}
    oo = w{1}{2};
    X = [oo.endo_simul(:, 1:ml+T)', oo.exo_simul(1:ml+T, :)];
    write_dump(fullfile(dir, sprintf('%s_%s_%s.csv', id, reg, w{1}{1})), h, nm, X);
end
write_params(fullfile(dir, sprintf('%s_%s_params.csv', id, reg)));
end

function write_params(f)
% IR0.3: M_.params exactly as the arm was solved (variant + COMPARM_SET applied), and the model name the dump belongs to
global M_
fd = fopen(f, 'w'); fprintf(fd, 'name,value\n__model__,%s\n', M_.fname);
for i = 1:numel(M_.param_names), fprintf(fd, '%s,%.17g\n', M_.param_names{i}, M_.params(i)); end
fclose(fd);
end

function write_dump(f, h, nm, X)
fd = fopen(f, 'w'); fprintf(fd, 'h'); fprintf(fd, ',%s', nm{:}); fprintf(fd, '\n');
fmt = ['%d', repmat(',%.17g', 1, size(X, 2)), '\n'];
fprintf(fd, fmt, [h, X]'); fclose(fd);
end

function setparams(kv)
global M_
for i = 1:2:numel(kv)
    ip = find(strcmp(M_.param_names, kv{i}), 1); assert(~isempty(ip), 'setparams: %s not a parameter', kv{i});
    M_.params(ip) = kv{i+1};
end
end

function s1 = run_r0(A, scale, innov0, exon, init, T, last)
X1 = innov0.data;
for a = 1:numel(A.exo)
    ii = find(strcmp(exon, A.exo{a}), 1); assert(~isempty(ii), 'run_r0: %s not exogenous', A.exo{a});
    X1(1:T, ii) = X1(1:T, ii) + scale * A.path(:);
end
X1 = add_extra(A, scale, X1, exon, T);
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
end

function b = base_of(kind, s1, s0, rs, h)
% h: the 1-based quarter the base is read at (1 = impact); IR1.3 adds the GDP-deflator and potential-output bases
if nargin < 5 || isempty(h), h = 1; end
switch kind
  case 'q1_pq_nm_infl', b = 100*(log(s1.AU_PQ_NM(rs).data(1)) - log(s0.AU_PQ_NM(rs).data(1)));
  case 'pgdp_infl_ann'                     % ECB-BASE D.9: annualised GDP-deflator inflation (q/q x 4), pp, at quarter h
      d = 100*(log(s1.AU_PGDP(rs).data) - log(s0.AU_PGDP(rs).data)); d = diff([0; d]); b = 4*d(h);
  case 'gdp_q1'                            % Programme BC (BC0.3): Prima Chart 1 sizes each demand shock so GDP rises +1% at quarter h, EX POST
      b = 100*(log(s1.AU_YER(rs).data(h)) - log(s0.AU_YER(rs).data(h)));
  case 'potential'                         % ECB-(RE)BASE Figs 8-9: potential GDP, % deviation, at quarter h
      b = 100*(s1.AU_YSTAR_L(rs).data(h) - s0.AU_YSTAR_L(rs).data(h));
  otherwise, error('base_of: %s', kind);
end
end

function txt = realised(A, s1, s0, rs)
% exogenous drivers (AU_WDR_L, AU_EFF_L) are not in the forward solvers' endo_simul dseries: read NaN there, never error
has = @(v) ismember(v, s1.name);
nq = numel(s1.AU_YER(rs).data);          % rs is a dates range (numel 1), so the length is read off a series
d = @(v) ternary_vec(has(v), @() s1{v}(rs).data - s0{v}(rs).data, nq);
dl = @(v) ternary_vec(has(v), @() 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data)), nq);
switch A.check
  case 'rate',  x = 4*d('AU_I_GAP');  txt = sprintf('policy pp_ann Q1 %+.3f Q4 %+.3f Q16 %+.3f Q17 %+.3f Q20 %+.3f', x(1), x(4), x(16), x(17), x(20));
                if ~isempty(A.extra_exo) && has('AU_BS_I_GAP')   % IR5.1 control: the belief rate must track the imposed rate
                    bt = max(abs(d('AU_BS_I_GAP') - d('AU_I_GAP'))); txt = sprintf('%s; BELIEF-TRACK max|dBS_I - dI| %.3f %%/q', txt, bt);
                end
  case 'g',     x = dl('AU_G'); e = max(abs(x(1:min(100,nq)) - 100*A.scale*A.g_target(1:min(100,nq))));
                txt = sprintf('G %% Q1 %+.3f Q8 %+.3f Q20 %+.3f Q40 %+.3f (target %+.3f at Q1; max|G - target| %.1e %%)', x(1), x(8), x(20), x(40), 100*A.target_q1, e);
  case 'fx',    x = -(d('AU_S_GAP')+d('AU_S_BAR')); txt = sprintf('RER apprec %% Q1 %+.3f Q8 %+.3f Q9 %+.3f Q16 %+.3f', x(1), x(8), x(9), x(16));
  case 'tp',    x = 4*d('AU_I10Y_GAP'); txt = sprintf('10y pp_ann Q1 %+.3f Q4 %+.3f Q16 %+.3f', x(1), x(4), x(16));
  case 'fuel',  x = d('AU_P_FUEL_USD_L'); txt = sprintf('fuel USD lvl Q1 %+.2f Q8 %+.2f Q20 %+.2f', x(1), x(8), x(20));
  case 'wdr',   x = 100*d('AU_WDR_L'); xn = dl('AU_X_NR'); txt = sprintf('WDR %% Q1 %+.3f Q8 %+.3f Q20 %+.3f; X_NR %% Q1 %+.3f', x(1), x(8), x(20), xn(1));
  case 'eff',   x = 100*d('AU_EFF_L'); ys = 100*d('AU_YSTAR_L'); txt = sprintf('EFF %% Q1 %+.3f Q20 %+.3f Q40 %+.3f; YSTAR Q1 %+.3f Q20 %+.3f', x(1), x(20), x(40), ys(1), ys(20));
  case 'pq',    x = dl('AU_PQ_NM'); pg = 4*diff([0; dl('AU_PGDP')]); txt = sprintf('PQ_NM level %% Q1 %+.3f Q4 %+.3f; GDP-deflator pp_ann Q1 %+.3f', x(1), x(4), pg(1));
  case 'c',     x = dl('AU_HH_COR');  txt = sprintf('C %% Q1 %+.3f (x share = %+.3f %% GDP)', x(1), x(1)*A.share);
  case 'ib',    x = dl('AU_IB_NM');   txt = sprintf('IB_NM %% Q1 %+.3f (x share = %+.3f %% GDP)', x(1), x(1)*A.share);
  otherwise,    txt = '';
end
if contains(A.variant, 'fiscfix')        % IR1.2 control: the held instruments must not move (h <= 40)
    fv = {'AU_TAU_G_GAP','AU_TAU_GST_GAP','AU_TAU_CIT_GAP','AU_TAU_PAYG_GAP','AU_TR_H_REAL_GAP','AU_TR_H_FISC'}; fm = 0;
    for i = 1:numel(fv), if has(fv{i}), z = d(fv{i}); fm = max(fm, max(abs(z(1:min(41,nq))))); end, end
    txt = sprintf('%s; FISC-HOLD max|d instr| %.1e', txt, fm);
end
end

function R = rows_of(A, regime, s1, s0, rs, H, note)
d  = @(v) s1{v}(rs).data - s0{v}(rs).data;
dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
yy4 = @(q) arrayfun(@(t) sum(q(max(1,t-3):t)), (1:numel(q))');
dpi  = diff([0; dl('AU_PQ')]);
dpgd = diff([0; dl('AU_PGDP')]);
dw   = diff([0; dl('AU_W')]);
dva  = diff([0; dl('AU_PQ_NM')]);
X1 = s1.AU_X(rs).data; M1 = s1.AU_M(rs).data; Y1 = s1.AU_YER(rs).data;
X0 = s0.AU_X(rs).data; M0 = s0.AU_M(rs).data; Y0 = s0.AU_YER(rs).data;
V = {
 'gdp',                    'AU_YER (real GDP(E))',                          'pct_dev_level', dl('AU_YER')
 'consumption',            'AU_HH_COR (household consumption)',             'pct_dev_level', dl('AU_HH_COR')
 'business_investment',    'AU_IB_M + AU_IB_NM',                            'pct_dev_level', 100*(log(s1.AU_IB_M(rs).data+s1.AU_IB_NM(rs).data)-log(s0.AU_IB_M(rs).data+s0.AU_IB_NM(rs).data))
 'dwelling_investment',    'AU_IH',                                          'pct_dev_level', dl('AU_IH')
 'total_investment',       'AU_IB_M + AU_IB_NM + AU_IH + AU_IG',             'pct_dev_level', 100*(log(s1.AU_IB_M(rs).data+s1.AU_IB_NM(rs).data+s1.AU_IH(rs).data+s1.AU_IG(rs).data)-log(s0.AU_IB_M(rs).data+s0.AU_IB_NM(rs).data+s0.AU_IH(rs).data+s0.AU_IG(rs).data))
 'gov_consumption',        'AU_G',                                           'pct_dev_level', dl('AU_G')
 'exports',                'AU_X',                                           'pct_dev_level', dl('AU_X')
 'imports',                'AU_M',                                           'pct_dev_level', dl('AU_M')
 'employment',             'AU_N',                                           'pct_dev_level', dl('AU_N')
 'unemployment_rate',      'AU_U',                                           'pp',            d('AU_U')
 'output_gap',             '100*AU_Y_GAP',                                   'pp',            100*d('AU_Y_GAP')
 'potential_output',       '100*AU_YSTAR_L',                                 'pct_dev_level', 100*d('AU_YSTAR_L')
 'price_level',            'AU_PQ (consumer price level)',                   'pct_dev_level', dl('AU_PQ')
 'inflation_cpi',          '4*dlog(AU_PQ), annualised q/q',                  'pp_ann',        4*dpi
 'inflation_cpi',          'yy4(dlog AU_PQ), year-ended',                    'pct_yoy_pp',    yy4(dpi)
 'inflation_gdp_deflator', '4*dlog(AU_PGDP)',                                'pp_ann',        4*dpgd
 'inflation_gdp_deflator', 'yy4(dlog AU_PGDP)',                              'pct_yoy_pp',    yy4(dpgd)
 'nominal_wage',           'AU_W',                                           'pct_dev_level', dl('AU_W')
 'other_wage_inflation',   '4*dlog(AU_W)',                                   'pp_ann',        4*dw
 'other_wage_inflation',   'yy4(dlog AU_W)',                                 'pct_yoy_pp',    yy4(dw)
 'wage_to_productivity',   '100*AU_RW_L (wage relative to productivity; was "real_wage" before IR1.4)', 'pct_dev_level', 100*d('AU_RW_L')
 'real_wage',              'AU_W / AU_PQ (consumer real wage, IR1.4)',       'pct_dev_level', dl('AU_W') - dl('AU_PQ')
 'inflation_va',           '4*dlog(AU_PQ_NM), non-mining VA price (IR1.4)',  'pp_ann',        4*dva
 'inflation_va',           'yy4(dlog AU_PQ_NM), year-ended (IR1.4)',         'pct_yoy_pp',    yy4(dva)
 'policy_rate',            '4*AU_I_GAP',                                     'pp_ann',        4*d('AU_I_GAP')
 'long_rate_10y',          '4*AU_I10Y_GAP',                                  'pp_ann',        4*d('AU_I10Y_GAP')
 'exchange_rate',          '-AU_E_L (nominal; + = appreciation)',            'pct_dev_level', -d('AU_E_L')
 'rer_gap_plus_bar',       '-(AU_S_GAP+AU_S_BAR) (+ = appreciation; was "real_exchange_rate" before IR1.4)', 'pct_dev_level', -(d('AU_S_GAP')+d('AU_S_BAR'))
 'real_exchange_rate',     '-(AU_PCM_AUD_L - AU_PQ_NM_CYC): VA-price-deflated, the PPP object of AU_E_L (+ = appreciation, IR1.4)', 'pct_dev_level', -(d('AU_PCM_AUD_L') - d('AU_PQ_NM_CYC'))
 'trade_balance',          'AU_TBN_GDP change: NOMINAL (X-M)/GDP, pp (IR1.4)', 'pp',           d('AU_TBN_GDP')
 'trade_balance_volume',   '100*((X-M)/Y) change in VOLUMES (was "trade_balance" before IR1.4)', 'pp', 100*((X1-M1)./Y1 - (X0-M0)./Y0)
 'nfa_ratio_change',       'AU_NFA_GDP change, pp of QUARTERLY GDP (a stock; IR1.4: was "current_account" = 100*dAU_NFA_GDP, 100x too large -- AU_NFA_GDP is already in percent)', 'pp', d('AU_NFA_GDP')
};
R = cell(size(V,1)*H, 1); n = 0;
sd = A.definition; sd = strrep(sd, '"', '''');
for j = 1:size(V,1)
    x = V{j,4};
    for h = 1:H
        n = n + 1;
        R{n} = sprintf('AUSPAC-DD,auspac (this repository),"%s",%s,"%s",%s,%s,"%s",%s,%d,q,%d,%.6g,model,,"%s",%d', ...
            A.id, A.shock, sd, regime, V{j,1}, strrep(V{j,2}, '"', ''''), V{j,3}, h, h, x(h), strrep(note, '"', ''''), h-1);   % IR1.4: definitions may quote names
    end
end
end

function flush_rows(fc, ROWS)
for i = 1:numel(ROWS), fprintf(fc, '%s\n', ROWS{i}); end
end

function ARMS = arm_table(T, sh, rho_s, rho_tp, ecm_g, L1_g, WIN, rhoB)
global M_   % ROW RV0.2: read au_taylor_rho for the mon_100bp label
% every arm: id, shock (schema code), definition, variant, regimes, exo (cellstr), path (T-vector, in the exogenous's own units,
% multiplied by `scale`, 1 unless normalised), check, and the paper figures it matches (documented in twin_arm_map.csv)
t = (1:T)'; z = zeros(T,1);
imp = z; imp(1) = 1;
dated20 = z; dated20(20) = 1;
sust = ones(T,1); sust20 = [zeros(19,1); ones(T-19,1)];
q16 = [ones(16,1); zeros(T-16,1)]; q8then09 = [ones(8,1); 0.9.^((1:T-8)')];
ar09 = 0.9.^(t-1);
% open-loop residual paths for the auspac's own laws (feedback legs stay live unless the variant zeroes them):
olS  = @(p) p - sum(rho_s)*[0; p(1:end-1)] + prod(rho_s)*[0; 0; p(1:end-2)];   % AU_S_GAP's two roots (ROW UF: law and premium; row EU: au_s_rho, 0)
olTP = @(p) p - rho_tp*[0; p(1:end-1)];                  % AU_TP_GAP = rho_tp*TP(-1) + ... + res
olRW = @(p) p - [0; p(1:end-1)];                         % random-walk level: res = dp
olG  = @(p) ol_g(p, ecm_g, L1_g);                         % AU_G ECM: res = e + ecm*p(-1) - L1*e(-1), e = dp
bp = belief_partner('res_AU_I_GAP'); bs = belief_partner('res_AU_S_GAP');
dG = 0.01/sh.G; dC = 0.01/sh.C; dIB = 0.01/sh.IBNM; dW = 0.01/sh.XNR; dIH = 0.01/sh.IH;
q2 = [ones(2,1); zeros(T-2,1)]; q8 = [ones(8,1); zeros(T-8,1)];   % Programme BC: Prima Chart 2's energy durations
mk = @(id, shock, def, variant, regimes, exo, path, check) struct('id', id, 'shock', shock, 'definition', def, 'variant', variant, ...
      'regimes', {regimes}, 'exo', {exo}, 'path', path, 'check', check, 'norm', '', 'norm_target', NaN, 'norm_h', 1, 'target_q1', NaN, 'share', NaN, 'neer', false, 'neer_target', zeros(T,1), ...
      'neer_win', Inf, 'gpin', false, 'g_target', zeros(T,1), 'extra_exo', {{}}, 'extra_path', zeros(T,1));
FIS = ' Fiscal rule held: the tax and transfer stabilisers'' feedback zeroed (IR1.2).';
R3 = {'R0','MCE','HY'};
% ROW RV0.2 (2026-10-27, register §1.-1049): the rule's smoothing is READ from the compiled model, never typed (a literal 0.953 had
% survived SP.M9's re-estimate to 0.9615 in every sentinel CSV's shock_definition).
rho_lbl_ = 'the compiled au_taylor_rho'; ir_ = find(strcmp(M_.param_names, 'au_taylor_rho'), 1);
if ~isempty(ir_), rho_lbl_ = sprintf('rho %.4f', M_.params(ir_)); end
ARMS = [
 mk('mon_100bp',            'monetary',       ['policy rate +100bp (annualised) one quarter, the auspac''s own rule (' rho_lbl_ ') thereafter; belief partner fired; everything endogenous'], 'endo', R3, [{'res_AU_I_GAP'}, bp], 0.25*imp, 'rate')
 mk('mon_100bp_fxfix',      'monetary',       'policy rate +100bp one quarter, rule on; REAL exchange-rate gap AU_S_GAP exogenised (held at baseline) [label corrected 2026-09-29, MW1.2: the code always held the real gap]', 'fxfix', R3, [{'res_AU_I_GAP'}, bp], 0.25*imp, 'rate')
 mk('mon_m100bp',           'monetary',       'policy rate -100bp (an EASING) one quarter, rule thereafter; everything endogenous', 'endo', R3, [{'res_AU_I_GAP'}, bp], -0.25*imp, 'rate')
 mk('mon_100bp_fiscfix',    'monetary',       ['policy rate +100bp one quarter, the auspac''s own rule thereafter; ECB-BASE convention (exogenous fiscal block, PDF p.47-50).' FIS], 'fiscfix', {'R0'}, [{'res_AU_I_GAP'}, bp], 0.25*imp, 'rate')
 mk('mon_100bp_16q_ruleoff','monetary',       ['policy rate +100bp held 16 quarters then back to baseline; rule OFF; exchange rate exogenised (ECB-MC BME partialisation).' FIS], 'rulefix_fiscfix_fxfix', R3, [{'res_AU_I_GAP'}, bp], 0.25*q16, 'rate')
 mk('mon_100bp_ant20',      'monetary',       'policy rate +100bp one quarter dated Q20, announced Q1 (perfect foresight in MCE/HY; R0 cannot anticipate); rule on; everything endogenous', 'endo', R3, [{'res_AU_I_GAP'}, bp], 0.25*dated20, 'rate')
 mk('fg_25bp_1q',           'other_forward_guidance', 'policy rate -25bp for 1 quarter then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(1,1); 0.92.^((1:T-1)')], 'rate')
 mk('fg_25bp_2q',           'other_forward_guidance', 'policy rate -25bp for 2 quarters then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(2,1); 0.92.^((1:T-2)')], 'rate')
 mk('fg_25bp_4q',           'other_forward_guidance', 'policy rate -25bp for 4 quarters then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(4,1); 0.92.^((1:T-4)')], 'rate')
 mk('fg_25bp_8q',           'other_forward_guidance', 'policy rate -25bp for 8 quarters then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(8,1); 0.92.^((1:T-8)')], 'rate')
 mk('fisc_1pct_sustained_fxfix',   'gov_spending', 'government consumption +1% of GDP sustained (open-loop residual path on the G ECM); rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_G'}, olG(dG*sust), 'g')
 mk('fisc_1pct_ant20_fxfix',       'gov_spending', 'government consumption +1% of GDP sustained from Q20, announced Q1; rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_G'}, olG(dG*sust20), 'g')
 mk('fisc_1pct_rho09_ruleoff',     'gov_spending', 'government consumption +1% of GDP on impact decaying at 0.9; policy rate and exchange rate held fixed (FR-BDF convention)', 'rulefix_fxfix', R3, {'res_AU_G'}, olG(dG*ar09), 'g')
 mk('fisc_1pct_16q_ruleoff',       'gov_spending', ['government consumption +1% of GDP held 16 quarters then back; rule OFF; exchange rate exogenised (ECB-MC BME).' FIS], 'rulefix_fiscfix_fxfix', R3, {'res_AU_G'}, olG(dG*q16), 'g')
 mk('wdr_1pct_permanent',          'foreign_demand', ['world demand +1% PERMANENT (AU_WDR_L level); rule on; exchange rate endogenous; ECB-BASE convention (exogenous fiscal block).' FIS], 'fiscfix', R3, {'AU_WDR_L'}, 0.01*sust, 'wdr')
 mk('wdr_1pct_rho09_ruleoff',      'foreign_demand', 'world demand +1% on impact decaying at 0.9; policy rate and exchange rate held fixed (FR-BDF convention)', 'rulefix_fxfix', R3, {'AU_WDR_L'}, 0.01*ar09, 'wdr')
 mk('wdr_ar09_1pctgdp_fxfix',      'foreign_demand', 'world demand AR(0.9) scaled to +1% of GDP ex ante on non-resource exports (0.01/(X_NR/Y)); rule on; exchange rate exogenised', 'fxfix', R3, {'AU_WDR_L'}, dW*ar09, 'wdr')
 mk('wdr_1pct_16q_ruleoff',        'foreign_demand', ['world demand +1% held 16 quarters then back; rule OFF; exchange rate exogenised (ECB-MC BME).' FIS], 'rulefix_fiscfix_fxfix', R3, {'AU_WDR_L'}, 0.01*q16, 'wdr')
 mk('fx_10pct_8q_ruleoff',         'exchange_rate', '10% appreciation held 8 quarters then decaying at 0.9 (open-loop residual path on the exchange-rate equation, UIP/ToT/NFA legs live); policy rate held fixed', 'rulefix', R3, [{'res_AU_S_GAP'}, bs], olS(-10*q8then09), 'fx')
 mk('fx_10pct_16q_ruleoff_fxfix',  'exchange_rate', ['10% appreciation held 16 quarters then back; rule OFF; exchange-rate equation exogenised (ECB-MC BME).' FIS], 'rulefix_fiscfix_fxfix', R3, [{'res_AU_S_GAP'}, bs], -10*q16, 'fx')   % fxfix zeroes au_s_rho, so the residual IS the path (no open-loop correction)
 mk('oil_10pct_8q_ruleoff',        'oil_price', 'imported fuel price (USD) +10% held 8 quarters then decaying at 0.9 (AU_P_FUEL_USD_L, the energy-import price; commodity export prices unchanged); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*q8then09), 'fuel')
 mk('oil_10pct_sustained_fxfix',   'oil_price', 'imported fuel price (USD) +10% sustained; rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*sust), 'fuel')
 mk('oil_10pct_ant20_fxfix',       'oil_price', 'imported fuel price (USD) +10% sustained from Q20, announced Q1; rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*sust20), 'fuel')
 mk('tp_100bp_rho091_ruleoff',     'term_premium', '10-year term premium +100bp (annualised) decaying at 0.91 (open-loop residual on AU_TP_GAP); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_TP'}, olTP(0.25*0.91.^(t-1)), 'tp')
 mk('tp_100bp_rho080_ruleoff',     'term_premium', '10-year term premium +100bp (annualised) decaying at 0.80, FR-BDF 2019''s own long-rate decay (5.2.2: 0.999 h0 -> 0.330 h5; IR1.3); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_TP'}, olTP(0.25*0.80.^(t-1)), 'tp')
 mk('tp_100bp_rho06',              'term_premium', ['10-year term premium +100bp decaying at 0.6 (ECB-BASE''s drawn path: +0.98 q1, +0.21 q4); rule on; exchange rate endogenous; ECB-BASE convention (exogenous fiscal block).' FIS], 'fiscfix', R3, {'res_AU_TP'}, olTP(0.25*0.6.^(t-1)), 'tp')
 mk('tp_100bp_16q_ruleoff',        'term_premium', ['10-year term premium +100bp held 16 quarters then back; rule OFF; exchange rate exogenised (ECB-MC BME).' FIS], 'rulefix_fiscfix_fxfix', R3, {'res_AU_TP'}, olTP(0.25*q16), 'tp')
 mk('prod_1pct_sustained_fxfix',   'productivity', 'labour efficiency AU_EFF_L PERMANENT, sized so POTENTIAL GDP rises 1% on impact (ECB-(RE)BASE p.40; IR1.3; was +1% AU_EFF_L before); rule on; exchange rate exogenised', 'fxfix', R3, {'AU_EFF_L'}, 0.01*sust, 'eff')
 mk('prod_1pct_ant20_fxfix',       'productivity', 'labour efficiency permanent from Q20, announced Q1, sized so POTENTIAL GDP rises 1% at Q20 (ECB-(RE)BASE p.41; IR1.3); rule on; exchange rate exogenised', 'fxfix', R3, {'AU_EFF_L'}, 0.01*sust20, 'eff')
 mk('prod_1pct_phased_ruleoff',    'productivity', 'labour efficiency +1% permanent phased in as 1-0.86^t (about 95% after 20 quarters, FR-BDF''s trend law); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'AU_EFF_L'}, 0.01*(1-0.86.^t), 'eff')
 mk('costpush_1pct_ruleoff',       'price_markup', 'one-quarter residual on the non-mining VA price equation sized so the VA price level rises 1% at Q1; policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_PQ_NM'}, imp, 'pq')
 mk('costpush_gdpd1pp_fiscfix',    'price_markup', ['one-quarter residual on the non-mining VA price equation sized so annualised GDP-DEFLATOR inflation is +1pp at Q1, ECB-BASE D.9''s stated "+1pp on annual GDP-deflator inflation" (IR1.3; replaces costpush_025_endo, which sized the VA price +0.25%); rule on; exchange rate endogenous.' FIS], 'fiscfix', R3, {'res_AU_PQ_NM'}, imp, 'pq')
 mk('cons_1pctgdp_fxfix',          'consumption', 'one-quarter residual on household consumption sized to +1% of GDP ex ante (0.01/(C/Y)); rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_HH_COR'}, dC*imp, 'c')
 mk('inv_1pctgdp_fxfix',           'investment', 'one-quarter residual on non-mining business investment sized to +1% of GDP ex ante (0.01/(IB_NM/Y)); rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_IB_NM'}, dIB*imp, 'ib')
 % ---- Programme BC (BC0.3, register §1.-1087): the Bank of Canada's Prima overview (SAP 2026-47) exhibits; lines in comparator_irfs_2026-09-26/boc_prima.csv. Everything endogenous (Prima holds nothing fixed).
 mk('prima_dem_cons_1gdp',  'consumption', 'Prima Chart 1: one-quarter residual on household consumption sized so GDP rises +1% at Q1 (ex post, normalised); everything endogenous', 'endo', R3, {'res_AU_HH_COR'}, dC*imp, 'c')
 mk('prima_dem_hous_1gdp',  'other_housing_demand', 'Prima Chart 1: one-quarter residual on dwelling investment sized so GDP rises +1% at Q1 (ex post, normalised); everything endogenous', 'endo', R3, {'res_AU_IH'}, dIH*imp, '')
 mk('prima_dem_exp_1gdp',   'foreign_demand', 'Prima Chart 1: one-quarter residual on non-resource exports sized so GDP rises +1% at Q1 (ex post, normalised); everything endogenous', 'endo', R3, {'res_AU_X_NR'}, dW*imp, '')
 mk('prima_en_2q',          'oil_price', 'Prima Chart 2: imported fuel price (USD) +10% for 2 quarters then back to baseline (the duration is known in MCE/HY, a surprise sequence in R0); everything endogenous', 'endo', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*q2), 'fuel')
 mk('prima_en_8q',          'oil_price', 'Prima Chart 2: imported fuel price (USD) +10% for 8 quarters then back to baseline (the duration is known in MCE/HY, a surprise sequence in R0); everything endogenous', 'endo', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*q8), 'fuel')
 mk('prima_pop_1pct',       'other_population', 'Prima Chart 7: population +1% PERMANENT with its labour supply (the class table''s eps_pop_barB: AU_POP_L + AU_NSUP_L + AU_LSUP_L); everything endogenous', 'endo', R3, {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 0.01*sust, '')
];
for k = 1:numel(ARMS)
    switch ARMS(k).id
      case 'costpush_1pct_ruleoff', ARMS(k).norm = 'q1_pq_nm_infl'; ARMS(k).norm_target = 1.0;
      case 'costpush_gdpd1pp_fiscfix', ARMS(k).norm = 'pgdp_infl_ann'; ARMS(k).norm_target = 1.0;
      case 'prod_1pct_sustained_fxfix', ARMS(k).norm = 'potential'; ARMS(k).norm_target = 1.0; ARMS(k).norm_h = 1;
      case 'prod_1pct_ant20_fxfix',     ARMS(k).norm = 'potential'; ARMS(k).norm_target = 1.0; ARMS(k).norm_h = 20;
      case 'cons_1pctgdp_fxfix',    ARMS(k).share = sh.C;
      case 'inv_1pctgdp_fxfix',     ARMS(k).share = sh.IBNM;
      case {'prima_dem_cons_1gdp','prima_dem_hous_1gdp','prima_dem_exp_1gdp'}, ARMS(k).norm = 'gdp_q1'; ARMS(k).norm_target = 1.0; ARMS(k).norm_h = 1;   % Programme BC
    end
    if strcmp(ARMS(k).check, 'g'), ARMS(k).target_q1 = dG; end
end
% IR5.1 (C8, R169, register §1.-720): on a RULE-OFF rate hold the live rate equals its residual, so mirroring that residual 1:1 into the
% AR(rhoB) belief partner made the R0 belief rate accumulate to 8.6x the held rate (evidence/ir2/A5). The partner now receives the
% OPEN-LOOP path through its own law, so the belief rate tracks the imposed path (control: BELIEF-TRACK in the report).
for k = 1:numel(ARMS)
    if strcmp(ARMS(k).id, 'mon_100bp_16q_ruleoff') || startsWith(ARMS(k).id, 'fg_')
        p = ARMS(k).path(:);
        ARMS(k).exo = {'res_AU_I_GAP'}; ARMS(k).extra_exo = {bp}; ARMS(k).extra_path = p - rhoB*[0; p(1:end-1)];
        ARMS(k).definition = [ARMS(k).definition '; belief partner fed the open-loop path through its own AR law (IR5.1, R169)'];
    end
end
% IR1.5: every government-spending arm pins log G to its stated path (the open-loop residual alone drifted by regime)
GT = struct('fisc_1pct_sustained_fxfix', dG*sust, 'fisc_1pct_ant20_fxfix', dG*sust20, 'fisc_1pct_rho09_ruleoff', dG*ar09, 'fisc_1pct_16q_ruleoff', dG*q16);
for k = 1:numel(ARMS)
    if isfield(GT, ARMS(k).id), ARMS(k).gpin = true; ARMS(k).g_target = GT.(ARMS(k).id); end
end
% ROW MW1.2 (R149): a '_neer' clone of every real-held arm that does not itself shock the exchange rate (FX arms shock the gap they
% would pin) and is not a forward-guidance arm (FR-BDF 6.3.1 draws only the rate path). The clone holds the NOMINAL rate.
C = ARMS([]);
for k = 1:numel(ARMS)
    A = ARMS(k);
    isfx = any(strcmp(A.exo, 'res_AU_S_GAP'));
    if startsWith(A.id, 'fg_'), continue, end
    if strcmp(A.id, 'mon_100bp_ant20')                     % ECB-(RE)BASE Fig 5 holds the NOMINAL rate (p19, p37); the rule stays on
        A.variant = 'neerfix';
    elseif isfx                                             % the papers' FX shocks are NOMINAL paths (FR-BDF 2026 p100-101; ECB-MC p32)
        if contains(A.variant, 'fiscfix'), A.variant = 'rulefix_fiscfix_neerfix'; else, A.variant = 'rulefix_neerfix'; end
        switch A.id
          case 'fx_10pct_8q_ruleoff',        A.neer_target = -10*q8then09;
          case 'fx_10pct_16q_ruleoff_fxfix', A.neer_target = -10*q16;
          otherwise, continue
        end
    elseif any(strcmp(A.variant, {'fxfix', 'rulefix_fxfix', 'rulefix_fiscfix_fxfix'}))
        A.variant = strrep(A.variant, 'fxfix', 'neerfix');
    elseif strcmp(A.id, 'wdr_1pct_permanent')               % IR1.5 (C5): ECB-BASE D.8 states exogenous external blocks and draws a flat NEER
        A.variant = 'fiscfix_neerfix';
    else
        continue
    end
    A.id = [A.id '_neer']; A.neer = true;
    if isfx
        A.definition = [strtok(A.definition, ';') ' of the NOMINAL rate AU_E_L, imposed by an iterated AU_S_GAP residual path; rule off; belief partner fired (R149)'];
    else
        A.definition = [A.definition '; NOMINAL exchange rate AU_E_L held at its no-shock path by an iterated AU_S_GAP residual path, belief partner fired (R149)'];
    end
    C(end+1) = A; %#ok<AGROW>
end
ARMS = [ARMS; C(:)];
% IR1.1 (C1, R161 option (a)): a '_neerw' clone of every '_neer' arm -- the same nominal pin over the paper's window W only, the
% exchange-rate law LIVE, the pin released after W. W from twin_arm_map.csv (neer_windows); an arm the map does not window keeps Inf.
Cw = ARMS([]);
for k = 1:numel(ARMS)
    A = ARMS(k); if ~A.neer, continue, end
    base = regexprep(A.id, '_neer$', '');
    if ~isKey(WIN, base), continue, end
    A.id = [base '_neerw']; A.variant = strrep(A.variant, 'neerfix', 'neerwin'); A.neer_win = WIN(base);
    A.definition = sprintf('%s; IR1.1 WINDOW PIN: nominal rate held over the paper''s window W = %d q only, then RELEASED (exchange-rate law live, pin zero after W)', A.definition, A.neer_win);
    Cw(end+1) = A; %#ok<AGROW>
end
ARMS = [ARMS; Cw(:)];
end

function WIN = neer_windows(mapf)
% IR1.1: the window W per arm = the largest display/hold window among the paper figures the arm is drawn against (twin_arm_map.csv):
% ECB-MC 16 (BME partialisation over a 4-year sustained sequence, p.28; display h 0..15), ECB-BASE 20 (display 0..19), ECB-REBASE 40
% (0..39), FR-BDF 2019 40 (0..39), FR-BDF 2026 41 (0..40). Counts read off research/comparators/comparator_irfs_2026-09-26/all_models.csv.
WM = containers.Map({'ECB-MC', 'ECB-BASE', 'ECB-REBASE', 'FR-BDF-2019', 'FR-BDF-2026'}, {16, 20, 40, 40, 41});
M = readtable(mapf, 'TextType', 'string', 'Delimiter', ',');
WIN = containers.Map('KeyType', 'char', 'ValueType', 'double');
for i = 1:height(M)
    a = char(M.arm_id(i)); mdl = char(M.model(i));
    if ~isKey(WM, mdl), continue, end
    if isKey(WIN, a), WIN(a) = max(WIN(a), WM(mdl)); else, WIN(a) = WM(mdl); end
end
end

function [s1, pin, it, mdE, mdG] = run_r0_pinned(A, scale, innov0, exon, init, T, last, s0, rs, SPIN, tol, maxit, step, H)
% R0 pins (IR1.1/IR1.5 generalisation of MW1.2's run_r0_neer): column 1 = the NOMINAL exchange-rate pin (res_AU_S_GAP + partner; over
% h <= min(H, A.neer_win) only), column 2 = the G pin (res_AU_G, log G on its stated path over h <= H). Iterated jointly.
iS = cellfun(@(n) find(strcmp(exon, n), 1), SPIN); iG = find(strcmp(exon, 'res_AU_G'), 1);
pin = zeros(T, 2); E0 = s0.AU_E_L(rs).data + A.neer_target(:); mdE = 0; mdG = 0;
for it = 1:maxit
    X1 = innov0.data;
    for a = 1:numel(A.exo)
        ii = find(strcmp(exon, A.exo{a}), 1); X1(1:T, ii) = X1(1:T, ii) + scale * A.path(:);
    end
    X1 = add_extra(A, scale, X1, exon, T);
    if A.neer, X1(1:T, iS) = X1(1:T, iS) + pin(:, 1); end
    if A.gpin, X1(1:T, iG) = X1(1:T, iG) + pin(:, 2); end
    s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
    [mdE, mdG, u] = pin_step(A, s1, s0, rs, E0, H, scale, step);
    if mdE < tol && mdG < tol, return, end
    pin = pin + u;
end
end

function [oo1, d1, tok, ok] = pf_pinned(solve, A, a1, b1, xnames, SPIN, pin, mk, s0, rs, T, tol, maxit, step, H)
% the forward pins: added to the shocked run's a.Xall (the no-shock reference is untouched); each iterate warm-starts from the last;
% the pins start from the R0 pins (neer_pins.mat) when they exist.
jS = cellfun(@(n) find(strcmp(xnames, n), 1), SPIN); jG = find(strcmp(xnames, 'res_AU_G'), 1);
X0 = a1.Xall; E0 = s0.AU_E_L(rs).data + A.neer_target(:); ok = false; mdE = Inf; mdG = Inf; oo1 = []; d1 = struct('ok', 0, 'relres', Inf);
for it = 1:maxit
    a1.Xall = X0;
    if A.neer, a1.Xall(1:T, jS) = a1.Xall(1:T, jS) + pin(:, 1); end
    if A.gpin, a1.Xall(1:T, jG) = a1.Xall(1:T, jG) + pin(:, 2); end
    [oo1, d1] = solve(a1, b1);
    good = isfield(d1, 'ok') && d1.ok && isfield(d1, 'relres') && isfinite(d1.relres) && d1.relres < 1e-10 && ~isfield(d1, 'rampfail');
    if ~good, tok = sprintf('solve failed at pin iteration %d', it); return, end
    s1 = mk(oo1);
    [mdE, mdG, u] = pin_step(A, s1, s0, rs, E0, H, a1.shock, step);
    if mdE < tol && mdG < tol, ok = true; break, end
    pin = pin + u; b1.guess = oo1.endo_simul;
end
tok = pin_token(A, it, mdE, mdG);
end

function X = add_extra(A, scale, X, names, T)
% IR5.1: extra exogenous paths with their OWN shape (the C8 open-loop belief partner), same scale as the arm
for a = 1:numel(A.extra_exo)
    ii = find(strcmp(names, A.extra_exo{a}), 1); assert(~isempty(ii), 'add_extra: %s not exogenous', A.extra_exo{a});
    X(1:T, ii) = X(1:T, ii) + scale * A.extra_path(:);
end
end

function [mdE, mdG, u] = pin_step(A, s1, s0, rs, E0, H, scale, step)
global M_
n = numel(s1.AU_E_L(rs).data); u = zeros(n, 2); mdE = 0; mdG = 0;
if A.neer
    W = min(H, A.neer_win);
    dE = s1.AU_E_L(rs).data - E0; mdE = max(abs(dE(1:W)));
    u(:, 1) = neer_update(s1, s0, rs, A.neer_target, step);
    % IR1.1: under a LIVE gap law (the '_neerw' variants) a residual change carries into later quarters at au_s_rho, so the update is
    % passed through the law's inverse AR filter (the open-loop transform olS); without it the update overshoots and diverges (NaN in
    % the 2026-10-05 smoke run). Under every exogenised variant au_s_rho = 0 and the filter is the identity (L169A unchanged).
    rho = M_.params(strcmp(M_.param_names, 'au_s_rho')); if isempty(rho), rho = 0; end
    mom = M_.params(strcmp(M_.param_names, 'au_s_mom')); if isempty(mom), mom = 0; end   % ROW RX1: the gap law's momentum leg (AR(2) in the gap)
    u(:, 1) = u(:, 1) - (rho + mom) * [0; u(1:end-1, 1)] + mom * [0; 0; u(1:end-2, 1)];
    % ROW UF (register §1.-1210): with au_frb_on 1 the residual reaches the gap through the premium's AR(1) and the law's partial adjustment, so
    % the filter is (1-au_fr_rho*L)(1-au_sp_rho*L) instead (identity under the exogenising variants, which zero both); row EU's is untouched.
    frb = M_.params(strcmp(M_.param_names, 'au_frb_on'));
    if ~isempty(frb) && frb == 1
        u(:, 1) = neer_update(s1, s0, rs, A.neer_target, step);
        r1 = M_.params(strcmp(M_.param_names, 'au_fr_rho')); r2 = M_.params(strcmp(M_.param_names, 'au_sp_rho'));
        u(:, 1) = u(:, 1) - (r1 + r2) * [0; u(1:end-1, 1)] + r1*r2 * [0; 0; u(1:end-2, 1)];
    end
    if isfinite(A.neer_win), u(A.neer_win+1:end, 1) = 0; end   % IR1.1: no pin after the window; the '_neer' arms (Inf) update all T as at L169A
end
if A.gpin
    eG = scale*A.g_target(1:n) - (log(s1.AU_G(rs).data) - log(s0.AU_G(rs).data)); mdG = max(abs(eG(1:H)));
    u(:, 2) = step * (eG - [0; eG(1:end-1)]); % res_AU_G enters diff(log G): a level error e_t is removed by e_t - e_{t-1}
end
end

function tok = pin_token(A, it, mdE, mdG)
tok = '';
if A.neer, tok = sprintf('NEER-PIN iters %d max|dE_L| %.2e', it, mdE); if isfinite(A.neer_win), tok = sprintf('%s over W=%d (released after)', tok, A.neer_win); end, end
if A.gpin, tok = strtrim(sprintf('%s G-PIN iters %d max|dlogG| %.2e', tok, it, mdG)); end
end

function u = neer_update(s1, s0, rs, tgt, step)
% The pin update, from AU_E_L's own law (identical in the base, MCE and HY joints):
%   E_L = E_L(-1) + res_E_L + dS_GAP + dS_BAR - lam*(PCM_AUD(-1) - PQ_NM_CYC(-1) - S_BAR(-1)),  PCM_AUD = E_L + PCM_F.
% With the gap law exogenised, dE_L = tgt for all t requires, in deviations from the no-shock path,
%   dS_t = dS_{t-1} + (tgt_t - tgt_{t-1}) - (dSB_t - dSB_{t-1}) + lam*(tgt_{t-1} + dPCMF_{t-1} - dPQC_{t-1} - dSB_{t-1}).
% The required dS is read off the latest iterate's prices; the update moves the pin by step*(required - current), step = NEERSTEP
% (the map is a contraction: prices answer the gap path through lam = au_lambda_ppp ~ 0.09 and lagged legs).
% [first version, superseded 2026-09-29 before any row was written: pin <- pin - 0.8*dE_L, which crept in MCE (8.6e-04 after 14).]
global M_
d = @(v) s1{v}(rs).data - s0{v}(rs).data;
dS = d('AU_S_GAP'); dSB = d('AU_S_BAR'); dPQC = d('AU_PQ_NM_CYC'); dPCMF = d('AU_PCM_AUD_L') - d('AU_E_L');
tg = tgt(:); n = numel(dS); req = zeros(n, 1); lag = @(x) [0; x(1:end-1)];
jlam = strcmp(M_.param_names, 'au_lambda_ppp');
if any(jlam)   % the PPP-leg law (every model before row RX1)
    lam = M_.params(jlam);
    inc = (tg - lag(tg)) - (dSB - lag(dSB)) + lam * (lag(tg) + lag(dPCMF) - lag(dPQC) - lag(dSB));
    req(1) = inc(1); for t = 2:n, req(t) = req(t-1) + inc(t); end
else           % ROW RX1 (R409, register §1.-1131): E_L moves with d(S_GAP + S_BAR) + d(PQ_NM_CYC) - d(PCM_F_L), so in deviations dE_L = tgt needs
    req = tg - dSB - dPQC + dPCMF;   % dS = tgt - dSB - dPQC + dPCMF, read off the latest iterate's prices (no PPP leg, no cumulation)
end
u = step * (req - dS);
end

function save_pin(f, id, pin)
P = struct(); if isfile(f), P = load(f); end
P.(matlab.lang.makeValidName(id)) = pin; save(f, '-struct', 'P');
end

function pin = load_pin(f, id, T)
% T x 2 (column 1 the nominal-rate pin, column 2 the G pin); an L169A file carries T x 1 nominal pins
pin = zeros(T, 2); if ~isfile(f), return, end
P = load(f); n = matlab.lang.makeValidName(id);
if isfield(P, n), q = P.(n); pin(:, 1:size(q, 2)) = q; end
end
