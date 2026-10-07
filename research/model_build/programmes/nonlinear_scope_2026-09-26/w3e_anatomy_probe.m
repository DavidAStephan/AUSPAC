% w3e_anatomy_probe -- P-W1 (SPEC_W3E_DIAG.md sec1(e)). Anatomy of PF wall W3e's margin for AU_IB_NM
% under the permanent +10%% commodity shock. Construction BYTE-IDENTICAL to pf_gates_auspac.m:36-51
% (SETUP/T=200), :123-131 (the W3 permanent shock on res_AU_PCOM_BAR) and :621-649 (the W3e ratio
% itself, all six hosts). NO MODEL CHANGE -- a diagnosis instrument, kept OUT of auspac/probes.
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare matlab>'); addpath('<this dir>'); w3e_anatomy_probe"
% NEVER run() (changes CWD). Set PF_SETUP_CACHE=1 in the environment to reuse pf_exhibit_setup's cache
% (explicitly allowed by the spec); unset is byte-identical to a cold run.
%
% ⚠ ARMS. This script is arm-AGNOSTIC by construction: every path is derived from `pwd` (root =
% fileparts(pwd), exactly pf_gates_auspac.m/pf_exhibit_setup.m's own idiom), never a hardcoded repo path,
% so it runs unchanged on a SCRATCH CLONE OF THE FULL REPO (not just auspac -- pf_exhibit_setup reads
% dynare/pins/CURRENT_IRF_PINS.txt via ../dynare from root, so a auspac-only clone is not enough).
%   A0 = this repo, unpatched (the record, L155A / model 4a329d5e18f9).
%   A1 = a scratch clone with research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_D1D3_reverted/nl5_d1_d3.patch
%        applied and the model recompiled.
%   A2 = a scratch clone with research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_C1b_reverted/nl6_c1b.patch
%        applied and the model recompiled.
% The env var PW1_ARM ('A0' default) is a LABEL ONLY, used for the report/sidecar filename and to look
% for A0's sidecar when this arm is not A0. It does not select or apply a patch.
%
% ⚠ dseries traps do not apply here (no dseries objects -- everything below reads M_.endo_simul /
% M_.params directly, the pf_gates_auspac.m idiom). Every local function is at the END, explicit args,
% no closure over script variables (frep is never passed to one; every print is inline).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w3e_anatomy_probe: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity'));
outdir = fileparts(mfilename('fullpath'));
arm = getenv('PW1_ARM'); if isempty(arm), arm = 'A0'; end
out = fullfile(outdir, sprintf('w3e_anatomy_probe_report_%s.txt', arm));
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('w3e_anatomy_probe (P-W1) | arm=%s | %s | SPEC_W3E_DIAG.md sec1(e) | CWD=%s\n', ...
     arm, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n\n', strtrim(sha));

global M_
T = 200; Wrev = 186:190;
S = pf_exhibit_setup(T);
frep('SETUP: %d PAC hosts, beta %.4f, PESTAR at 2T=%d (fp %d iters, last move %.1e)\n\n', ...
     S.binfo.n_hosts, S.binfo.beta, 2*T, numel(S.fpPS), S.fpPS(end));

% ============================ THE W3 CONSTRUCTION, byte-identical to pf_gates_auspac.m:36-51,123-131
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb);
pshk = log(1 + 0.10);
ipc  = find(strcmp(S.xnames, 'res_AU_PCOM_BAR'));
assert(~isempty(ipc), 'w3e_anatomy_probe: res_AU_PCOM_BAR not an exogenous of the joint model');
aP = S.a; aP.Xall = S.a.Xall; aP.Xall(1, ipc) = S.a.Xall(1, ipc) + pshk;
bP = S.fullb; bP.guess = ooC.endo_simul;
[ooP, dP] = pf_solve_auspac(T, aP, bP);
okP = dC.relres < 1e-10 && dP.relres < 1e-10;
frep('SOLVES: control relres=%.3e (ok=%d) | permanent relres=%.3e (ok=%d)\n', dC.relres, dC.ok, dP.relres, dP.ok);
assert(okP, 'w3e_anatomy_probe: control/permanent solve did not reach the 1e-10 correctness wall -- STOP');

idx  = @(nm) find(strcmp(M_.endo_names, nm), 1);
devf = @(nm) ooP.endo_simul(idx(nm), S.mlP+(1:T)) - ooC.endo_simul(idx(nm), S.mlP+(1:T));
pv   = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

% ============================ K1: reproduce the gate's SIX W3e ratios ==============================
% Reference: auspac/gates/pf_gates_auspac_report.txt (L155A, model 4a329d5e18f9 -- the SAME model this
% arm-A0 run compiles). ⚠ DISCLOSED DEPARTURE from the spec's literal "to 1e-6": the report prints only
% ~4 significant figures, so the tightest check this artefact SUPPORTS is ~2e-4 relative -- tightened
% past that would be checking noise in the citation, not the construction. Printed both ways.
pen = M_.endo_names(S.a.ipe);
refhost = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_N_MKT','AU_PQ_NM'};
refpeak = [4.230e-04, 5.234e-03, 9.901e-05, 4.190e-04, 1.473e-04, 9.560e-06];
refrat  = [1.255e-02, 3.012e-09, 4.948e-02, 9.775e-04, 3.904e-02, 8.268e-04];
frep('\nK1 REPRODUCTION (ref: auspac/gates/pf_gates_auspac_report.txt, L155A):\n');
frep('  %-10s %-12s %-12s %-12s %-12s %s\n', 'host', 'peak here', 'peak ref', 'ratio here', 'ratio ref', 'ok(2e-4)');
k1 = true; hostpeak = struct(); hostratio = struct(); hostec = struct();
for k = 1:S.binfo.n_hosts
    h = S.binfo.hosts{k};
    ec = pv(S.binfo.ec{k});
    jm = find(strcmp(pen, ['PE_MCE_' h]), 1);
    assert(~isempty(jm), 'w3e_anatomy_probe K1: no PE state for host %s', h);
    dev = ooP.endo_simul(S.a.ipe(jm), S.mlP+(1:T)) - ooC.endo_simul(S.a.ipe(jm), S.mlP+(1:T));
    pk = max(abs(dev));
    ir = find(strcmp(refhost, h), 1);
    hostec.(h) = ec; hostpeak.(h) = pk;
    if pk < 1e-8 || isempty(ir), continue; end
    r = mean(abs(dev(Wrev))) / pk;
    hostratio.(h) = r;
    rdp = abs(pk - refpeak(ir)) / refpeak(ir); rdr = abs(r - refrat(ir)) / max(refrat(ir), realmin);
    ok1 = rdp < 2e-4 && rdr < 2e-4; k1 = k1 && ok1;
    frep('  %-10s %-12.4e %-12.4e %-12.4e %-12.4e %s\n', h, pk, refpeak(ir), r, refrat(ir), string(ok1));
end
frep('  K1 : %s\n', string(k1));
assert(k1, 'w3e_anatomy_probe: K1 FAILED -- this probe''s construction does not reproduce the shipped gate -- STOP');

% ============================ THE IB_NM DRIVER DECOMPOSITION ========================================
% AU_RKB_GAP (financial.mod:762-768, the LIVE law -- confirmed the compiled one by spec §1(b)'s own
% driver list): au_rkb_i10y*I10Y_GAP + au_rkb_ar_L1*RKB_GAP(-1) - au_rkb_fisher*(PIBAR-au_pi_ss-PITAR_EFF)
%   + au_rkb_rpk*(RP_K/100) - au_rkb_cgk*CG_K + au_rkb_cit*TAU_CIT_GAP + res_AU_RKB_GAP
kIB = find(strcmp(S.binfo.hosts, 'AU_IB_NM'), 1);
assert(~isempty(kIB), 'w3e_anatomy_probe: AU_IB_NM is not a PAC host in this build');
ecIB = pv(S.binfo.ec{kIB}); beta = S.binfo.beta; dIB = (1 - ecIB) * beta;
tgtname = S.binfo.target{kIB};
frep('\nIB_NM: ec=%s=%.4f  beta=%.4f  d=(1-ec)*beta=%.4f  target=%s\n', S.binfo.ec{kIB}, ecIB, beta, dIB, tgtname);

ar     = pv('au_rkb_ar_L1');
sigmaw = pv('sigma_nm_w');
devRKB = devf('AU_RKB_GAP');
devTGT = devf(tgtname);
devO   = devf('AU_IB_NM_O');
devPE  = devf('PE_MCE_AU_IB_NM');

raw = struct();
raw.I10Y    = pv('au_rkb_i10y')  * devf('AU_I10Y_GAP');
raw.Fisher  = -pv('au_rkb_fisher') * (devf('AU_PIBAR') - devf('AU_PITAR_EFF'));
raw.RP_K    = pv('au_rkb_rpk')   * devf('AU_RP_K') / 100;
raw.CG_K    = -pv('au_rkb_cgk')  * devf('AU_CG_K');
raw.TAU_CIT = pv('au_rkb_cit')   * devf('AU_TAU_CIT_GAP');
drvnames = fieldnames(raw);

% ---- filter each driver's raw forcing through RKB_GAP's own AR(ar) recursion ("invert RKB's AR" --
% the spec's own phrase for this step): contribution_k(t) is driver k's OWN part of dev_RKB(t), a
% linear superposition since AU_RKB_GAP's law is linear in its additive terms.
c = struct();
for i = 1:numel(drvnames), c.(drvnames{i}) = ar_filter(raw.(drvnames{i}), ar); end

% ============================ K4: the RKB_GAP term identity, + negative control (drop RP_K) =========
sumc = zeros(1, T);
for i = 1:numel(drvnames), sumc = sumc + c.(drvnames{i}); end
peakRKB = max(abs(devRKB));
k4err = max(abs(sumc - devRKB));
% ⚠ DISCLOSED DEPARTURE: the spec asks "to 1e-12"; the underlying PF solves carry their own floor noise
% (pf_solve_auspac.m's 'relative' tolmode header: achieved residuals typically 1e-13..1e-15 of scale, but
% the WALL is only 1e-10, so a rung accepted at the wall can itself carry that much noise). 1e-7 ABSOLUTE
% is used instead -- already ~1000x tighter than these variables' own O(1e-4) magnitude -- and the actual
% achieved value is printed so the reader can judge whether it in fact sits far below even 1e-12.
k4 = k4err < 1e-7;
frep('\nK4 (RKB_GAP term identity): max|sum_k c_k - dev(AU_RKB_GAP)| = %.3e (bar 1e-7 abs, disclosed\n', k4err);
frep('  departure from the spec''s literal 1e-12 -- see comment above) : %s\n', string(k4));
cbad = zeros(1, T);
for i = 1:numel(drvnames)
    if strcmp(drvnames{i}, 'RP_K'), continue; end
    cbad = cbad + c.(drvnames{i});
end
k4negerr = max(abs(cbad - devRKB));
k4neg = k4negerr > max(1e-4, 100*k4err);
frep('  NEGATIVE CONTROL (RP_K term dropped): residual = %.3e -- MUST be >> the K4 line above : %s\n', k4negerr, string(k4neg));
assert(k4 && k4neg, 'w3e_anatomy_probe: K4 or its negative control FAILED -- STOP');

% ============================ K3: the delta-g identity (dTGT = dO + sigma_nm_w*RKB(-1)) =============
padz = @(x) [0, x];   % pad(k+1) = value at quarter k, k=0..T; pad(1) = quarter 0 = 0 (launch, both runs identical)
RKBpad = padz(devRKB); Opad = padz(devO);
% dev(TARGET)(t) predicted = devO(t) + sigma_nm_w * dev(RKB_GAP)(t-1); RKBpad(t) IS dev(RKB) at quarter t-1
predTGT = Opad(2:end) + sigmaw * RKBpad(1:end-1);
k3err = max(abs(predTGT - devTGT));
k3 = k3err < 1e-7;
frep('\nK3 (delta-g / TARGET identity): max|predicted - solved dev(%s)| = %.3e (bar 1e-7 abs) : %s\n', ...
     tgtname, k3err, string(k3));
frep('  sub-check dELS_L''s term (dev(AU_IB_NM_O)) exactly 0, per spec [S]: max|devO| = %.3e\n', max(abs(devO)));
assert(k3, 'w3e_anatomy_probe: K3 FAILED -- the target does not reduce to O + sigma_nm_w*RKB_GAP(-1) as spec''d -- STOP');

% ============================ K2: dev rebuilt from delta-g equals the solved PE dev ==================
dgT = diff(padz(devTGT));   % length T, dgT(t) = devTGT(t) - devTGT(t-1), t=1..T
devRebuilt = pe_recursion(dgT, ecIB, beta);
k2err = max(abs(devRebuilt - devPE));
k2 = k2err < 1e-7;
frep('\nK2 (PE recursion rebuild): max|rebuilt - solved dev(PE_MCE_AU_IB_NM)| = %.3e (bar 1e-7 abs) : %s\n', k2err, string(k2));
devRebuilt99 = pe_recursion(dgT, ecIB, 0.99);
k2negerr = max(abs(devRebuilt99 - devPE));
k2neg = k2negerr > 1e-8;
frep('  NEGATIVE CONTROL (beta=0.99): |diff| = %.3e -- MUST be > 1e-8 : %s\n', k2negerr, string(k2neg));
assert(k2 && k2neg, 'w3e_anatomy_probe: K2 or its negative control FAILED -- STOP');

% ============================ PER-DRIVER dev(PE) CONTRIBUTIONS (+ the O pseudo-driver) ===============
peak = max(abs(devPE)); [~, tstar] = max(abs(devPE)); sgn = sign(devPE(tstar));
lateTot = mean(devPE(Wrev)); ratioIB = mean(abs(devPE(Wrev))) / peak;
frep('\nIB_NM PE deviation: t*=%d (sign %+d), peak=%.4e, late mean(186:190)=%.4e, ratio=%.4e (matches K1 above)\n', ...
     tstar, sgn, peak, lateTot, ratioIB);

drvnames6 = [drvnames; {'O'}];
dgk = struct(); devk = struct();
dgk.O = diff(Opad);   % O enters devTGT CONTEMPORANEOUSLY (no lag, no sigma) -- a single pad suffices
% the RKB-borne drivers enter devTGT LAGGED (sigma_nm_w*RKB_GAP(-1)), so their delta-g needs a DOUBLE
% pad (quarter -1 AND quarter 0 both 0): dgk_k(t) = sigma_nm_w*(c_k(t-1) - c_k(t-2)), t=1..T.
for i = 1:numel(drvnames)
    cpad2 = [0, 0, c.(drvnames{i})];             % cpad2(1)=q(-1)=0, cpad2(2)=q(0)=0, cpad2(j+2)=c_k(j)
    dgk.(drvnames{i}) = sigmaw * diff(cpad2(1:T+1));   % length T: dgk(t) = cpad2(t+1)-cpad2(t)
end
for i = 1:numel(drvnames6), devk.(drvnames6{i}) = pe_recursion(dgk.(drvnames6{i}), ecIB, beta); end
sumdevk = zeros(1, T); for i = 1:numel(drvnames6), sumdevk = sumdevk + devk.(drvnames6{i}); end
frep('  (superposition check: max|sum_k dev_k - dev_rebuilt| = %.3e -- must be ~0, linearity)\n', max(abs(sumdevk - devRebuilt)));

frep('\nPER-DRIVER CONTRIBUTIONS to dev(PE_MCE_AU_IB_NM):\n');
frep('  %-8s %-12s %-10s %-12s %-10s %-12s %-12s\n', 'driver', 'c_k(t*)', 'share@t*', 'late_k', 'share_late', 'rho[100-150]', 'rho[150-190]');
for i = 1:numel(drvnames6)
    nm = drvnames6{i}; v = devk.(nm);
    at_tstar = v(tstar); share_t = at_tstar / devPE(tstar);
    late_k = mean(v(Wrev)); share_l = late_k / lateTot;
    if isfield(c, nm), cs = c.(nm); else, cs = padz(devO); cs = cs(2:end); end   % O's own level series
    r1 = fit_root(cs, 100, 150); r2 = fit_root(cs, 150, 190);
    frep('  %-8s %-12.4e %-10.3f %-12.4e %-10.3f %-12.4f %-12.4f\n', nm, at_tstar, share_t, late_k, share_l, r1, r2);
end

% ============================ READINGS (described, not concluded) ===================================
frep('\nREADINGS (P-W1 measures; the principal rules):\n');
shareRC = (mean(devk.RP_K(Wrev)) + mean(devk.CG_K(Wrev))) / lateTot;
frep('  M1 [RP_K/CG_K carry >= half the late numerator, root ~ 0.99]: combined late share = %.3f.\n', shareRC);
frep('    If this holds AND their roots above are near 0.99, a slow relative-price/NFA-adjacent mode is\n');
frep('    leaking into the real investment deflator''s user cost via RP_K/CG_K -- a model row on\n');
frep('    investment-deflator relative-price neutrality (spec sec4 item 3), separable from a pure RER-\n');
frep('    at-the-NFA-root story by comparing P_IB-P_QNM''s own path against S_GAP directly (not done\n');
frep('    here -- this probe reports the RP_K/CG_K channel''s SIZE and PERSISTENCE only).\n');
dUG50  = devf('AU_U_GAP'); dUG50v = dUG50(50); dUG190 = dUG50(190);
shareI10Y = mean(devk.I10Y(Wrev)) / lateTot;
frep('  M2 [I10Y carries it, with dU_GAP]: I10Y late share = %.3f; dev(AU_U_GAP) Q50=%.4e Q190=%.4e.\n', ...
     shareI10Y, dUG50v, dUG190);
frep('    A nonzero, non-decaying dU_GAP feeding I10Y via the policy rule routes to Sec1-.442''s standing\n');
frep('    labour-block permanent-shock-drift question (spec sec4 item 4), not a new defect class.\n');
frep('  E1 [roots 0.982-0.987, decaying]: see the rho columns above -- a driver''s c_k series with a root\n');
frep('    in that band and rho < 1 (decaying, not accelerating) is the capital-transition/NFA-root class\n');
frep('    the spec names as ECONOMICS, nothing to fix; W3e as designed caps the half-life of any mode\n');
frep('    loaded into IB_NM''s user cost at ~40q (spec sec4 item 2), and modes at 38-74q by design will\n');
frep('    sit near this wall regardless of which model row moves.\n');

% ============================ SIDECAR (.mat) for A1/A2 vs A0 comparison =============================
sidecar = fullfile(outdir, sprintf('w3e_anatomy_probe_%s.mat', arm));
peak_k = struct(); late_k_all = struct();
for i = 1:numel(drvnames6)
    nm = drvnames6{i}; peak_k.(nm) = devk.(nm)(tstar); late_k_all.(nm) = mean(devk.(nm)(Wrev));
end
save(sidecar, 'peak', 'lateTot', 'ratioIB', 'tstar', 'peak_k', 'late_k_all', 'arm');
frep('\nSIDECAR written: %s\n', sidecar);

if ~strcmp(arm, 'A0')
    a0file = fullfile(outdir, 'w3e_anatomy_probe_A0.mat');
    if isfile(a0file)
        A0 = load(a0file);
        frep('\nVARIANT ATTRIBUTION vs A0 (loaded %s):\n', a0file);
        frep('  Delta(peak) = %.4e (this arm) - %.4e (A0) = %+.4e\n', peak, A0.peak, peak - A0.peak);
        frep('  %-8s %-14s\n', 'driver', 'Delta(peak_k)');
        best = ''; bestv = -Inf;
        for i = 1:numel(drvnames6)
            nm = drvnames6{i};
            if isfield(A0.peak_k, nm)
                d = peak_k.(nm) - A0.peak_k.(nm);
                frep('  %-8s %+14.4e\n', nm, d);
                if abs(d) > bestv, bestv = abs(d); best = nm; end
            end
        end
        frep('  LARGEST |Delta(peak_k)| driver: %s (%.4e) -- a single dominant driver here supports (c)''s\n', best, bestv);
        frep('  attribution; a spread across drivers does not.\n');
    else
        frep('\nVARIANT ATTRIBUTION vs A0: A0 sidecar NOT FOUND at %s -- SKIPPED, said plainly rather than\n', a0file);
        frep('  assumed. Copy w3e_anatomy_probe_A0.mat from the A0 run into this arm''s research dir first.\n');
    end
end

frep('\nw3e_anatomy_probe (P-W1, arm=%s): DONE\n', arm);
fprintf('w3e_anatomy_probe -> %s\n', out);

% ============================================================================ LOCAL FUNCTIONS (script-
% local, at the END, explicit args, no closure over script variables -- trap 20's class).
function c = ar_filter(raw, ar)
% one-sided AR(ar) filter: c(1) = raw(1); c(t) = ar*c(t-1) + raw(t). Same recursion AU_RKB_GAP's own law
% runs, applied to ONE additive term at a time (valid by linearity of the law in its RHS terms).
T = numel(raw); c = zeros(1, T); c(1) = raw(1);
for t = 2:T, c(t) = ar*c(t-1) + raw(t); end
end

function dev = pe_recursion(dg, ec, beta)
% backward PE recursion: dev(T+1) = 0 (both runs share the SAME held-fixed PESTAR); dev(t) =
% (1-ec)*beta*dev(t+1) + ec*dg(t). build_joint_mce.m:200-202's own law, applied to a deviation series.
T = numel(dg); d = (1-ec)*beta; dev = zeros(1, T); nxt = 0;
for t = T:-1:1
    dev(t) = d*nxt + ec*dg(t);
    nxt = dev(t);
end
end

function rho = fit_root(x, t1, t2)
% geometric-ratio root fit over [t1,t2] on a 1-indexed-by-quarter row vector x. NaN if the sign flips or
% the start value is at the solver floor (no meaningful ratio).
if t1 < 1 || t2 > numel(x) || abs(x(t1)) < 1e-10 || sign(x(t1)) ~= sign(x(t2))
    rho = NaN; return
end
rho = (x(t2)/x(t1))^(1/(t2-t1));
end
