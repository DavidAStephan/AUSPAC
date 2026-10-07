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
% ⚠ The belief VAR is insulated (register §1.-671): under rulefix the belief companion still believes in the estimated rule, and the
%   R0 long rate (AU_PV_I, a belief-state sum) does not see a forced path except through the partnered residual. Disclosed.
%
% CWD CONTRACT: auspac/model. Judge by comparator_arms_report.txt.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'comparator_arms_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
outdir = fullfile(repo, 'research', 'comparators/comparator_overlays_2026-09-29');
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
NEERTOL = 1e-6; NEERMAX_R0 = 40; NEERMAX_F = 14; NEERSTEP = 1.0;   % pin tolerance on max|dE_L| over h <= HEXP; iteration caps; damping
SPIN = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')];          % the pin path goes into the live residual and its partner
if strcmp(getenv('COMPARM_NEER_NOPARTNER'), '1'), SPIN = {'res_AU_S_GAP'}; end   % control only (MW1.2 step 5: evidence/origin case C had no partner)
pinf = fullfile(outdir, 'neer_pins.mat');
VN = fieldnames(VARIANTS);

% ------------------------------------------------------------------ BACKWARD (R0)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0B = M_.params; enames = M_.endo_names; xnamesB = M_.exo_names;
[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(T);
sim0B = simul_backward_model(initB, T, innov0B);
rs0 = (lastB+1):(lastB+T);
L = lastB+1;
sh = struct();
sh.G = sim0B.AU_G(L).data / sim0B.AU_YER(L).data;
sh.C = sim0B.AU_HH_COR(L).data / sim0B.AU_YER(L).data;
sh.IBNM = sim0B.AU_IB_NM(L).data / sim0B.AU_YER(L).data;
sh.XNR = sim0B.AU_X_NR(L).data / sim0B.AU_YER(L).data;
frep('baseline res_carry %s; launch shares G %.4f C %.4f IB_NM %.4f X_NR %.4f\n', bdescB.res_carry, sh.G, sh.C, sh.IBNM, sh.XNR);
rho_s = pval('au_s_rho'); rho_tp = pval('au_rho_tp'); ecm_g = pval('au_ecm_pac_g'); L1_g = pval('au_g_pac_L1');
frep('params read: au_s_rho %.4f au_rho_tp %.4f au_ecm_pac_g %.4f au_g_pac_L1 %.4f\n\n', rho_s, rho_tp, ecm_g, L1_g);

ARMS = arm_table(T, sh, rho_s, rho_tp, ecm_g, L1_g);
onlyA = getenv('COMPARM_ONLY');        % optional: comma-separated arm ids to run alone (rows go to auspac_ddform_<suffix>.csv)
if ~isempty(onlyA)
    keep = ismember({ARMS.id}, strsplit(onlyA, ','));
    assert(any(keep), 'COMPARM_ONLY matched no arm'); ARMS = ARMS(keep);
end
nA = numel(ARMS);
regs = getenv('COMPARM_REGIMES'); if isempty(regs), regs = 'R0,MCE,HY'; end; REGS = strsplit(regs, ',');
frep('%d arms; regimes %s\n', nA, regs);

% normalised arms (cost-push): two-pass on R0 under the arm's own variant; IMP carried to PF/HY
for k = 1:nA, ARMS(k).scale = 1; end
ROWS = {};   % collected CSV rows (cell of strings) -- written at the end of each regime
% R0 loop, per variant
for iv = 1:numel(VN)
    v = VN{iv}; M_.params = P0B; setparams(VARIANTS.(v));
    sim0v = simul_backward_model(initB, T, innov0B);
    for k = 1:nA
        A = ARMS(k); if ~strcmp(A.variant, v) || ~any(strcmp(A.regimes, 'R0')), continue, end
        if ~any(strcmp(REGS, 'R0')) && isempty(A.norm) && ~A.neer, continue, end
        if ~isempty(A.norm)      % two-pass normalisation on the Q1 base
            scale = 1; b = NaN;
            for pass = 1:4
                s1 = run_r0(A, scale, innov0B, exonB, initB, T, lastB);
                b = base_of(A.norm, s1, sim0v, rs0);
                if abs(b - A.norm_target)/abs(A.norm_target) < 0.005, break, end
                scale = scale * A.norm_target / b;
            end
            ARMS(k).scale = scale;
            frep('  NORM %s: scale %.6g realised %.6g target %.4g\n', A.id, scale, b, A.norm_target);
        end
        if ~any(strcmp(REGS, 'R0')) && (~ARMS(k).neer || any(load_pin(pinf, A.id, T))), continue, end   % forward-only batch: reuse a saved R0 pin
        if ARMS(k).neer
            [s1, pin, nit, mdE] = run_r0_neer(ARMS(k), ARMS(k).scale, innov0B, exonB, initB, T, lastB, sim0v, rs0, SPIN, NEERTOL, NEERMAX_R0, NEERSTEP, HEXP, ARMS(k).neer_target);
            save_pin(pinf, A.id, pin);
            ntok = sprintf('NEER-PIN iters %d max|dE_L| %.2e', nit, mdE);
            if mdE > NEERTOL, frep('R0  %-32s %-14s NEER-PIN FAILED (%s)\n', A.id, v, ntok); continue, end
            if ~any(strcmp(REGS, 'R0')), frep('R0  %-32s %-14s pin saved for the forward regimes (%s)\n', A.id, v, ntok); continue, end
        else
            s1 = run_r0(ARMS(k), ARMS(k).scale, innov0B, exonB, initB, T, lastB); ntok = '';
        end
        chk = strtrim([realised(ARMS(k), s1, sim0v, rs0) ' ' ntok]);
        frep('R0  %-32s %-14s %s\n', A.id, v, chk);
        ROWS = [ROWS; rows_of(ARMS(k), 'R0', s1, sim0v, rs0, HEXP, chk)]; %#ok<AGROW>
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
    M_.params = P0M; setparams(VARIANTS.(v));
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
        a1 = S0.a; a1.ishk = find(ismember(S0.xnames, A.exo));
        assert(numel(a1.ishk) == numel(A.exo) && all(S0.a.x2p(a1.ishk) > 0), 'PF %s: exogenous not mapped', A.id);
        a1.shock = A.scale; a1.shape = A.path(:);
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        if A.neer
            [oo1, d1, ntok, okp] = pf_neer(@(aa, bb) pf_solve_auspac(T, aa, bb), a1, b1, S0.xnames, SPIN, load_pin(pinf, A.id, T), mk_ds, s0, rsF, T, NEERTOL, NEERMAX_F, NEERSTEP, HEXP, A.neer_target);
            if ~okp, frep('MCE %-32s %-14s NEER-PIN FAILED (%s)\n', A.id, v, ntok); continue, end
            route = ntok;
        else
        [oo1, d1] = pf_solve_auspac(T, a1, b1); route = '';
        end
        conv = d1.ok && isfinite(d1.relres) && d1.relres < 1e-10;
        if ~conv && ~A.neer && isfield(S0, 'oo2T0')
            b1r = S0.fullb; b1r.shock = true; b1r.guess = S0.oo2T0.endo_simul;
            [oo1r, d1r] = pf_solve_auspac(T, a1, b1r);
            if d1r.ok && isfinite(d1r.relres) && d1r.relres < 1e-10, oo1 = oo1r; d1 = d1r; conv = true; route = 'RETRY-2TSEED'; end
        end
        if ~conv && ~A.neer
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
    M_.params = P0H; setparams(VARIANTS.(v));
    [oo0, d0] = pf_solve_ramp(T, a0h, optH);
    ok0 = ~isfield(d0, 'rampfail') && fld(d0,'ok',0) && fld(d0,'relres',Inf) < 1e-10;
    frep('HY  no-shock [%s]: ok=%g relres %.3e : %s\n', v, fld(d0,'ok',NaN), fld(d0,'relres',NaN), string(ok0));
    if ~ok0, frep('  HY variant %s ABSENT (no-shock reference did not converge)\n', v); continue, end
    s0 = mk_dsH(oo0);
    for k = 1:nA
        A = ARMS(k); if ~strcmp(A.variant, v) || ~any(strcmp(A.regimes, 'HY')), continue, end
        a1 = a0h; a1.ishk = find(ismember(xnamesB, A.exo));
        assert(numel(a1.ishk) == numel(A.exo) && all(a0h.x2p(a1.ishk) > 0), 'HY %s: exogenous not mapped', A.id);
        a1.shock = A.scale; a1.shape = A.path(:);
        b1 = optH; b1.shock = true; b1.guess = oo0.endo_simul;
        if A.neer
            [oo1, d1, ntok, okp] = pf_neer(@(aa, bb) pf_solve_ramp(T, aa, bb), a1, b1, xnamesB, SPIN, load_pin(pinf, A.id, T), mk_dsH, s0, rsF, T, NEERTOL, NEERMAX_F, NEERSTEP, HEXP, A.neer_target);
            if ~okp, frep('HY  %-32s %-14s NEER-PIN FAILED (%s)\n', A.id, v, ntok); continue, end
            route = ntok;
        else
        [oo1, d1] = pf_solve_ramp(T, a1, b1); route = '';
        end
        conv = ~isfield(d1, 'rampfail') && fld(d1,'ok',0) && isfinite(fld(d1,'relres',Inf)) && fld(d1,'relres',Inf) < 1e-10;
        if ~conv && ~A.neer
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
s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
end

function b = base_of(kind, s1, s0, rs)
switch kind
  case 'q1_pq_nm_infl', b = 100*(log(s1.AU_PQ_NM(rs).data(1)) - log(s0.AU_PQ_NM(rs).data(1)));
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
  case 'g',     x = dl('AU_G');       txt = sprintf('G %% Q1 %+.3f Q8 %+.3f Q20 %+.3f Q40 %+.3f (target %+.3f at Q1)', x(1), x(8), x(20), x(40), 100*A.target_q1);
  case 'fx',    x = -(d('AU_S_GAP')+d('AU_S_BAR')); txt = sprintf('RER apprec %% Q1 %+.3f Q8 %+.3f Q9 %+.3f Q16 %+.3f', x(1), x(8), x(9), x(16));
  case 'tp',    x = 4*d('AU_I10Y_GAP'); txt = sprintf('10y pp_ann Q1 %+.3f Q4 %+.3f Q16 %+.3f', x(1), x(4), x(16));
  case 'fuel',  x = d('AU_P_FUEL_USD_L'); txt = sprintf('fuel USD lvl Q1 %+.2f Q8 %+.2f Q20 %+.2f', x(1), x(8), x(20));
  case 'wdr',   x = 100*d('AU_WDR_L'); xn = dl('AU_X_NR'); txt = sprintf('WDR %% Q1 %+.3f Q8 %+.3f Q20 %+.3f; X_NR %% Q1 %+.3f', x(1), x(8), x(20), xn(1));
  case 'eff',   x = 100*d('AU_EFF_L'); ys = 100*d('AU_YSTAR_L'); txt = sprintf('EFF %% Q1 %+.3f Q20 %+.3f Q40 %+.3f; YSTAR Q1 %+.3f', x(1), x(20), x(40), ys(1));
  case 'pq',    x = dl('AU_PQ_NM');   txt = sprintf('PQ_NM level %% Q1 %+.3f Q4 %+.3f', x(1), x(4));
  case 'c',     x = dl('AU_HH_COR');  txt = sprintf('C %% Q1 %+.3f (x share = %+.3f %% GDP)', x(1), x(1)*A.share);
  case 'ib',    x = dl('AU_IB_NM');   txt = sprintf('IB_NM %% Q1 %+.3f (x share = %+.3f %% GDP)', x(1), x(1)*A.share);
  otherwise,    txt = '';
end
end

function R = rows_of(A, regime, s1, s0, rs, H, note)
d  = @(v) s1{v}(rs).data - s0{v}(rs).data;
dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
yy4 = @(q) arrayfun(@(t) sum(q(max(1,t-3):t)), (1:numel(q))');
dpi  = diff([0; dl('AU_PQ')]);
dpgd = diff([0; dl('AU_PGDP')]);
dw   = diff([0; dl('AU_W')]);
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
 'real_wage',              '100*AU_RW_L',                                    'pct_dev_level', 100*d('AU_RW_L')
 'policy_rate',            '4*AU_I_GAP',                                     'pp_ann',        4*d('AU_I_GAP')
 'long_rate_10y',          '4*AU_I10Y_GAP',                                  'pp_ann',        4*d('AU_I10Y_GAP')
 'exchange_rate',          '-AU_E_L (nominal; + = appreciation)',            'pct_dev_level', -d('AU_E_L')
 'real_exchange_rate',     '-(AU_S_GAP+AU_S_BAR) (+ = appreciation)',        'pct_dev_level', -(d('AU_S_GAP')+d('AU_S_BAR'))
 'trade_balance',          '100*((X-M)/Y) change',                           'pp',            100*((X1-M1)./Y1 - (X0-M0)./Y0)
 'current_account',        '100*AU_NFA_GDP change (NFA ratio, pp of GDP)',   'pp',            100*d('AU_NFA_GDP')
};
R = cell(size(V,1)*H, 1); n = 0;
sd = A.definition; sd = strrep(sd, '"', '''');
for j = 1:size(V,1)
    x = V{j,4};
    for h = 1:H
        n = n + 1;
        R{n} = sprintf('AUSPAC-DD,auspac (this repository),"%s",%s,"%s",%s,%s,"%s",%s,%d,q,%d,%.6g,model,,"%s",%d', ...
            A.id, A.shock, sd, regime, V{j,1}, V{j,2}, V{j,3}, h, h, x(h), strrep(note, '"', ''''), h-1);
    end
end
end

function flush_rows(fc, ROWS)
for i = 1:numel(ROWS), fprintf(fc, '%s\n', ROWS{i}); end
end

function ARMS = arm_table(T, sh, rho_s, rho_tp, ecm_g, L1_g)
% every arm: id, shock (schema code), definition, variant, regimes, exo (cellstr), path (T-vector, in the exogenous's own units,
% multiplied by `scale`, 1 unless normalised), check, and the paper figures it matches (documented in twin_arm_map.csv)
t = (1:T)'; z = zeros(T,1);
imp = z; imp(1) = 1;
dated20 = z; dated20(20) = 1;
sust = ones(T,1); sust20 = [zeros(19,1); ones(T-19,1)];
q16 = [ones(16,1); zeros(T-16,1)]; q8then09 = [ones(8,1); 0.9.^((1:T-8)')];
ar09 = 0.9.^(t-1);
% open-loop residual paths for the auspac's own laws (feedback legs stay live unless the variant zeroes them):
olS  = @(p) p - rho_s*[0; p(1:end-1)];                   % AU_S_GAP = rho_s*S(-1) + ... + res
olTP = @(p) p - rho_tp*[0; p(1:end-1)];                  % AU_TP_GAP = rho_tp*TP(-1) + ... + res
olRW = @(p) p - [0; p(1:end-1)];                         % random-walk level: res = dp
olG  = @(p) ol_g(p, ecm_g, L1_g);                         % AU_G ECM: res = e + ecm*p(-1) - L1*e(-1), e = dp
bp = belief_partner('res_AU_I_GAP'); bs = belief_partner('res_AU_S_GAP');
dG = 0.01/sh.G; dC = 0.01/sh.C; dIB = 0.01/sh.IBNM; dW = 0.01/sh.XNR;
mk = @(id, shock, def, variant, regimes, exo, path, check) struct('id', id, 'shock', shock, 'definition', def, 'variant', variant, ...
      'regimes', {regimes}, 'exo', {exo}, 'path', path, 'check', check, 'norm', '', 'norm_target', NaN, 'target_q1', NaN, 'share', NaN, 'neer', false, 'neer_target', zeros(T,1));
R3 = {'R0','MCE','HY'};
ARMS = [
 mk('mon_100bp',            'monetary',       'policy rate +100bp (annualised) one quarter, the auspac''s own rule (rho 0.953) thereafter; belief partner fired; everything endogenous', 'endo', R3, [{'res_AU_I_GAP'}, bp], 0.25*imp, 'rate')
 mk('mon_100bp_fxfix',      'monetary',       'policy rate +100bp one quarter, rule on; REAL exchange-rate gap AU_S_GAP exogenised (held at baseline) [label corrected 2026-09-29, MW1.2: the code always held the real gap]', 'fxfix', R3, [{'res_AU_I_GAP'}, bp], 0.25*imp, 'rate')
 mk('mon_m100bp',           'monetary',       'policy rate -100bp (an EASING) one quarter, rule thereafter; everything endogenous', 'endo', R3, [{'res_AU_I_GAP'}, bp], -0.25*imp, 'rate')
 mk('mon_100bp_16q_ruleoff','monetary',       'policy rate +100bp held 16 quarters then back to baseline; rule OFF; exchange rate exogenised (ECB-MC BME partialisation)', 'rulefix_fxfix', R3, [{'res_AU_I_GAP'}, bp], 0.25*q16, 'rate')
 mk('mon_100bp_ant20',      'monetary',       'policy rate +100bp one quarter dated Q20, announced Q1 (perfect foresight in MCE/HY; R0 cannot anticipate); rule on; everything endogenous', 'endo', R3, [{'res_AU_I_GAP'}, bp], 0.25*dated20, 'rate')
 mk('fg_25bp_1q',           'other_forward_guidance', 'policy rate -25bp for 1 quarter then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(1,1); 0.92.^((1:T-1)')], 'rate')
 mk('fg_25bp_2q',           'other_forward_guidance', 'policy rate -25bp for 2 quarters then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(2,1); 0.92.^((1:T-2)')], 'rate')
 mk('fg_25bp_4q',           'other_forward_guidance', 'policy rate -25bp for 4 quarters then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(4,1); 0.92.^((1:T-4)')], 'rate')
 mk('fg_25bp_8q',           'other_forward_guidance', 'policy rate -25bp for 8 quarters then AR(0.92); rule OFF; exchange rate exogenised', 'rulefix_fxfix', {'MCE'}, [{'res_AU_I_GAP'}, bp], -0.0625*[ones(8,1); 0.92.^((1:T-8)')], 'rate')
 mk('fisc_1pct_sustained_fxfix',   'gov_spending', 'government consumption +1% of GDP sustained (open-loop residual path on the G ECM); rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_G'}, olG(dG*sust), 'g')
 mk('fisc_1pct_ant20_fxfix',       'gov_spending', 'government consumption +1% of GDP sustained from Q20, announced Q1; rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_G'}, olG(dG*sust20), 'g')
 mk('fisc_1pct_rho09_ruleoff',     'gov_spending', 'government consumption +1% of GDP on impact decaying at 0.9; policy rate and exchange rate held fixed (FR-BDF convention)', 'rulefix_fxfix', R3, {'res_AU_G'}, olG(dG*ar09), 'g')
 mk('fisc_1pct_16q_ruleoff',       'gov_spending', 'government consumption +1% of GDP held 16 quarters then back; rule OFF; exchange rate exogenised (ECB-MC BME)', 'rulefix_fxfix', R3, {'res_AU_G'}, olG(dG*q16), 'g')
 mk('wdr_1pct_permanent',          'foreign_demand', 'world demand +1% PERMANENT (AU_WDR_L level); rule on; everything endogenous', 'endo', R3, {'AU_WDR_L'}, 0.01*sust, 'wdr')
 mk('wdr_1pct_rho09_ruleoff',      'foreign_demand', 'world demand +1% on impact decaying at 0.9; policy rate and exchange rate held fixed (FR-BDF convention)', 'rulefix_fxfix', R3, {'AU_WDR_L'}, 0.01*ar09, 'wdr')
 mk('wdr_ar09_1pctgdp_fxfix',      'foreign_demand', 'world demand AR(0.9) scaled to +1% of GDP ex ante on non-resource exports (0.01/(X_NR/Y)); rule on; exchange rate exogenised', 'fxfix', R3, {'AU_WDR_L'}, dW*ar09, 'wdr')
 mk('wdr_1pct_16q_ruleoff',        'foreign_demand', 'world demand +1% held 16 quarters then back; rule OFF; exchange rate exogenised (ECB-MC BME)', 'rulefix_fxfix', R3, {'AU_WDR_L'}, 0.01*q16, 'wdr')
 mk('fx_10pct_8q_ruleoff',         'exchange_rate', '10% appreciation held 8 quarters then decaying at 0.9 (open-loop residual path on the exchange-rate equation, UIP/ToT/NFA legs live); policy rate held fixed', 'rulefix', R3, [{'res_AU_S_GAP'}, bs], olS(-10*q8then09), 'fx')
 mk('fx_10pct_16q_ruleoff_fxfix',  'exchange_rate', '10% appreciation held 16 quarters then back; rule OFF; exchange-rate equation exogenised (ECB-MC BME)', 'rulefix_fxfix', R3, [{'res_AU_S_GAP'}, bs], -10*q16, 'fx')   % fxfix zeroes au_s_rho, so the residual IS the path (no open-loop correction)
 mk('oil_10pct_8q_ruleoff',        'oil_price', 'imported fuel price (USD) +10% held 8 quarters then decaying at 0.9 (AU_P_FUEL_USD_L, the energy-import price; commodity export prices unchanged); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*q8then09), 'fuel')
 mk('oil_10pct_sustained_fxfix',   'oil_price', 'imported fuel price (USD) +10% sustained; rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*sust), 'fuel')
 mk('oil_10pct_ant20_fxfix',       'oil_price', 'imported fuel price (USD) +10% sustained from Q20, announced Q1; rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_P_FUEL_USD_L'}, olRW(10*sust20), 'fuel')
 mk('tp_100bp_rho091_ruleoff',     'term_premium', '10-year term premium +100bp (annualised) decaying at 0.91 (open-loop residual on AU_TP_GAP); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_TP'}, olTP(0.25*0.91.^(t-1)), 'tp')
 mk('tp_100bp_rho06',              'term_premium', '10-year term premium +100bp decaying at 0.6 (ECB-BASE''s drawn path: +0.98 q1, +0.21 q4); rule on; everything endogenous', 'endo', R3, {'res_AU_TP'}, olTP(0.25*0.6.^(t-1)), 'tp')
 mk('tp_100bp_16q_ruleoff',        'term_premium', '10-year term premium +100bp held 16 quarters then back; rule OFF; exchange rate exogenised (ECB-MC BME)', 'rulefix_fxfix', R3, {'res_AU_TP'}, olTP(0.25*q16), 'tp')
 mk('prod_1pct_sustained_fxfix',   'productivity', 'labour efficiency AU_EFF_L +1% PERMANENT (log level); rule on; exchange rate exogenised', 'fxfix', R3, {'AU_EFF_L'}, 0.01*sust, 'eff')
 mk('prod_1pct_ant20_fxfix',       'productivity', 'labour efficiency +1% permanent from Q20, announced Q1; rule on; exchange rate exogenised', 'fxfix', R3, {'AU_EFF_L'}, 0.01*sust20, 'eff')
 mk('prod_1pct_phased_ruleoff',    'productivity', 'labour efficiency +1% permanent phased in as 1-0.86^t (about 95% after 20 quarters, FR-BDF''s trend law); policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'AU_EFF_L'}, 0.01*(1-0.86.^t), 'eff')
 mk('costpush_1pct_ruleoff',       'price_markup', 'one-quarter residual on the non-mining VA price equation sized so the VA price level rises 1% at Q1; policy rate and exchange rate held fixed', 'rulefix_fxfix', R3, {'res_AU_PQ_NM'}, imp, 'pq')
 mk('costpush_025_endo',           'price_markup', 'one-quarter residual on the non-mining VA price equation sized to +0.25% at Q1 (= +1pp annualised inflation); rule on; everything endogenous', 'endo', R3, {'res_AU_PQ_NM'}, imp, 'pq')
 mk('cons_1pctgdp_fxfix',          'consumption', 'one-quarter residual on household consumption sized to +1% of GDP ex ante (0.01/(C/Y)); rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_HH_COR'}, dC*imp, 'c')
 mk('inv_1pctgdp_fxfix',           'investment', 'one-quarter residual on non-mining business investment sized to +1% of GDP ex ante (0.01/(IB_NM/Y)); rule on; exchange rate exogenised', 'fxfix', R3, {'res_AU_IB_NM'}, dIB*imp, 'ib')
];
for k = 1:numel(ARMS)
    switch ARMS(k).id
      case 'costpush_1pct_ruleoff', ARMS(k).norm = 'q1_pq_nm_infl'; ARMS(k).norm_target = 1.0;
      case 'costpush_025_endo',     ARMS(k).norm = 'q1_pq_nm_infl'; ARMS(k).norm_target = 0.25;
      case 'cons_1pctgdp_fxfix',    ARMS(k).share = sh.C;
      case 'inv_1pctgdp_fxfix',     ARMS(k).share = sh.IBNM;
    end
    if strcmp(ARMS(k).check, 'g'), ARMS(k).target_q1 = dG; end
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
        A.variant = 'rulefix_neerfix';
        switch A.id
          case 'fx_10pct_8q_ruleoff',        A.neer_target = -10*q8then09;
          case 'fx_10pct_16q_ruleoff_fxfix', A.neer_target = -10*q16;
          otherwise, continue
        end
    elseif any(strcmp(A.variant, {'fxfix', 'rulefix_fxfix'}))
        A.variant = strrep(A.variant, 'fxfix', 'neerfix');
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
end

function [s1, pin, it, mdE] = run_r0_neer(A, scale, innov0, exon, init, T, last, s0, rs, SPIN, tol, maxit, step, H, tgt)
% the R0 nominal pin: iterate a res_AU_S_GAP (+ partner) path until AU_E_L equals the no-shock path over h <= H
iS = cellfun(@(n) find(strcmp(exon, n), 1), SPIN);
pin = zeros(T, 1); E0 = s0.AU_E_L(rs).data + tgt(:); mdE = Inf;   % tgt: an imposed NOMINAL path (FX arms), else zeros
for it = 1:maxit
    X1 = innov0.data;
    for a = 1:numel(A.exo)
        ii = find(strcmp(exon, A.exo{a}), 1); X1(1:T, ii) = X1(1:T, ii) + scale * A.path(:);
    end
    X1(1:T, iS) = X1(1:T, iS) + pin;
    s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
    dE = s1.AU_E_L(rs).data - E0; mdE = max(abs(dE(1:H)));
    if mdE < tol, return, end
    pin = pin + neer_update(s1, s0, rs, tgt, step);
end
end

function [oo1, d1, tok, ok] = pf_neer(solve, a1, b1, xnames, SPIN, pin, mk, s0, rs, T, tol, maxit, step, H, tgt)
% the forward nominal pin: the pin path enters the shocked run's a.Xall (the no-shock reference is untouched); each iterate warm-starts
% from the last. pin starts from the R0 pin (neer_pins.mat) when one exists.
jS = cellfun(@(n) find(strcmp(xnames, n), 1), SPIN);
X0 = a1.Xall; E0 = s0.AU_E_L(rs).data + tgt(:); ok = false; mdE = Inf; oo1 = []; d1 = struct('ok', 0, 'relres', Inf);
for it = 1:maxit
    a1.Xall = X0; a1.Xall(1:T, jS) = a1.Xall(1:T, jS) + pin;
    [oo1, d1] = solve(a1, b1);
    good = isfield(d1, 'ok') && d1.ok && isfield(d1, 'relres') && isfinite(d1.relres) && d1.relres < 1e-10 && ~isfield(d1, 'rampfail');
    if ~good, tok = sprintf('solve failed at pin iteration %d', it); return, end
    s1 = mk(oo1); dE = s1.AU_E_L(rs).data - E0; mdE = max(abs(dE(1:H)));
    if mdE < tol, ok = true; break, end
    pin = pin + neer_update(s1, s0, rs, tgt, step); b1.guess = oo1.endo_simul;
end
tok = sprintf('NEER-PIN iters %d max|dE_L| %.2e', it, mdE);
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
lam = M_.params(strcmp(M_.param_names, 'au_lambda_ppp'));
d = @(v) s1{v}(rs).data - s0{v}(rs).data;
dS = d('AU_S_GAP'); dSB = d('AU_S_BAR'); dPQC = d('AU_PQ_NM_CYC'); dPCMF = d('AU_PCM_AUD_L') - d('AU_E_L');
tg = tgt(:); n = numel(dS); req = zeros(n, 1); lag = @(x) [0; x(1:end-1)];
inc = (tg - lag(tg)) - (dSB - lag(dSB)) + lam * (lag(tg) + lag(dPCMF) - lag(dPQC) - lag(dSB));
req(1) = inc(1); for t = 2:n, req(t) = req(t-1) + inc(t); end
u = step * (req - dS);
end

function save_pin(f, id, pin)
P = struct(); if isfile(f), P = load(f); end
P.(matlab.lang.makeValidName(id)) = pin; save(f, '-struct', 'P');
end

function pin = load_pin(f, id, T)
pin = zeros(T, 1); if ~isfile(f), return, end
P = load(f); n = matlab.lang.makeValidName(id); if isfield(P, n), pin = P.(n); end
end
