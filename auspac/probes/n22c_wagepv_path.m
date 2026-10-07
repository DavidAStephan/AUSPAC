% n22c_wagepv_path -- ROW N2.2c: WHAT FORCES THE PARKED REAL WAGE, read ALONG THE PATH, and a NULL TEST
% on the one structural candidate N2.2b left standing (the REFERENCE re-specification).
%
% ⛔ MEASURES AND FIXES NOTHING. No .mod edit, no recompile, no parameter change. Section 2's reference
% perturbation is applied to a LOCAL COPY of the setup struct's a.uref and is never written anywhere.
%
% WHY. §1.-476 identified the chain rw* = -52.70*pv* with both coefficients LOCKED, and flagged as
% [unverified] the quantitative link from the anchor to the measured Q200 levels -- the LR report prints
% three points, not a path, and carries neither AU_PV_U nor AU_PV_ANCHOR_U. §1.-477 then measured a faster
% anchor ADVERSE, so the anchor's SPEED is not the carrier. The only structural candidate left in the wage
% block is re-specifying the REFERENCE X_AU_UREF. This probe reads the path and tests that candidate.
%
% ⭐ SECTION 2's PRE-REGISTERED PREDICTION, fixed before the run:
%   X_AU_UREF is a VAREXO that no arm shocks. pf_solve_auspac caches it on `a.uref` and feeds the SAME path to
%   the no-shock reference solve AND the shocked arm solve. Both equations that read it --
%       AU_PV_U        = (1-b)*(live*(AU_U_GAP - X_AU_UREF)/100 - AU_PV_ANCHOR_U) + b*AU_PV_U(+1)
%       AU_PV_ANCHOR_U = rho*AU_PV_ANCHOR_U(-1) + (1-rho)*live*(AU_U_GAP - X_AU_UREF)/100
%   -- are EXACTLY LINEAR in (AU_U_GAP - X_AU_UREF). So a change to the reference shifts the LEVEL of the
%   slack in BOTH runs identically and must CANCEL in the DEVIATION, which is what LR3 walls.
%   ⇒ PREDICT: perturbing a.uref by a constant leaves every deviation unchanged to solver tolerance.
%   ⇒ IF MET: the reference re-specification is a NULL for the LR3 real-wage rows and N2.2b's last
%     structural option is closed WITHOUT a build.
%   ⇒ IF NOT MET: the residual IS the non-linear channel, and its size is the most the reference could buy.
%   ⚠ The model is non-linear elsewhere (logs, CES), so exact cancellation is NOT guaranteed a priori --
%     that is precisely why this is measured and not asserted.
%
% CWD CONTRACT: CWD = auspac/model. ⚠ CALL BY NAME, never via run() (it cd's and trips the assert).

assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'n22c: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
rep = fullfile(root,'probes','n22c_wagepv_path_report.txt');
global M_ options_ oo_ %#ok<NUSED>
T = 200; H = T/2;
fid = fopen(rep,'w'); frep = @(varargin) fprintf(fid, varargin{:});
[~,sha] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
frep('ROW N2.2c -- THE WAGE-SLACK PV READ ALONG THE PATH + THE REFERENCE NULL TEST. MEASURES; FIXES NOTHING.\n');
frep('stamp %s | consumption_joint.mod %s | T=%d\n\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha(1:min(12,end))), T);

dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
CLS = shock_defs('class');
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));

V    = {'AU_PV_U','AU_PV_ANCHOR_U','AU_U_GAP','AU_RW_L','AU_W','AU_PQ_NM'};
ARMS = {'eps_c','eps_s','eps_pQ_nm'};     % eps_c FAILS worst, eps_s FAILS, eps_pQ_nm is the one MCE arm that PASSES
% ⚠ 2026-09-19 pass 2: pass 1 completed Section 1 for eps_c and eps_s and then died with a SEGMENTATION
% VIOLATION whose stack is pure pthread TEARDOWN (_pthread_tsd_cleanup / _pthread_exit / thread_start) --
% the §1.-66 teardown crash, NOT a numerical or memory failure; the two arms' numbers were flushed and are
% valid. Section 2 never ran. N22C_ARMS lets pass 2 re-run with the crashing control dropped so the NULL
% TEST -- the part that actually decides N2.2b's last option -- gets measured.
if ~isempty(getenv('N22C_ARMS')), ARMS = strsplit(getenv('N22C_ARMS'), ','); end
READS = [1 10 25 50 100 150 160 200];

S0 = pf_exhibit_setup(T/2);
% ⚠⚠ FIX (pass 4). Passes 2 and 3 BOTH died here on `S0.a.uref`: pf_exhibit_setup does NOT set that field --
% pf_solve_auspac computes it LAZILY into its OWN local copy (pf_solve_auspac.m:106). The reference path must be
% computed explicitly. ⚠ And MATLAB -batch then crashed INSIDE mnPrintErrorMessage while printing the error,
% so the crash dump's stack read as a pthread teardown fault and I misread it as machine pressure TWICE.
% ⭐ THE LESSON, AND IT IS THIS PROJECT'S OWN: READ WHAT THE RUN PRINTED, NOT WHAT THE CRASH DUMP SUGGESTS --
% the MATLAB error sat 8 lines above the stack trace the whole time.
UREF0 = pf_uref_auspac(S0.a);
assert(~isempty(UREF0) && size(UREF0,1) >= T, 'n22c: pf_uref_auspac returned %d rows, need >= %d', size(UREF0,1), T);
kap = M_.params(strcmp(M_.param_names,'au_w_kappa'));
ecm = M_.params(strcmp(M_.param_names,'au_ecm_pac_w'));
frep('au_w_kappa = %.6g | au_ecm_pac_w = %.6g | fixed-point gearing rw* = -%.4f * pv*\n\n', kap, ecm, kap/ecm/100);

frep('================ SECTION 1 -- the path, per arm (deviation = arm minus its no-shock reference)\n');
frep('⚠ AU_RW_L / AU_PV_U / AU_PV_ANCHOR_U / AU_U_GAP are reported in MODEL units (no x100), because the\n');
frep('  fixed-point identity below is a MODEL-unit identity. lr_probe prints AU_RW_L x100 -- do not compare\n');
frep('  these numbers to the report''s without the bridge. That mismatch is the 100x seam.\n\n');
BASE = struct();
% ⚠ pass 3: N22C_SEC1=0 skips Section 1's extra arms. Section 1 is ALREADY MEASURED and archived
% (ROW_N2_2b/n22c_section1_report.txt, ratios 0.9928 / 0.9991); re-running it only spends solves on a
% machine that has now crashed TWICE in _pthread_tsd_cleanup, each time EARLIER (4 solves, then 2).
% eps_c's BASE pair is still needed as Section 2's comparison, so it is always solved.
for k = 1:numel(ARMS)
    [P0,P1,ok] = solve_pair(S0.a, ARMS{k}, S0, CLS, ctab, V, T, fid);
    if ~ok, continue, end
    BASE.(ARMS{k}) = struct('P0',P0,'P1',P1);
    frep('--- ARM %s (MCE) ---\n', ARMS{k});
    frep('  %5s %14s %16s %14s %14s %14s\n','q','d AU_PV_U','d ANCHOR_U','d slack=dU/100','d AU_RW_L','anchor-slack');
    for q = READS
        dpv = P1.AU_PV_U(q)-P0.AU_PV_U(q);
        dan = P1.AU_PV_ANCHOR_U(q)-P0.AU_PV_ANCHOR_U(q);
        dsl = (P1.AU_U_GAP(q)-P0.AU_U_GAP(q))/100;
        drw = P1.AU_RW_L(q)-P0.AU_RW_L(q);
        frep('  %5d %14.3e %16.3e %14.3e %14.3e %14.3e\n', q, dpv, dan, dsl, drw, dan-dsl);
    end
    dpvT = P1.AU_PV_U(T)-P0.AU_PV_U(T); drwT = P1.AU_RW_L(T)-P0.AU_RW_L(T);
    lhs = drwT*ecm; rhs = -kap*dpvT/100;
    frep('  ⭐ FIXED-POINT IDENTITY at Q%d:  rw*ecm = %.4e   vs  -kappa*pv/100 = %.4e   ratio %.4f\n', ...
         T, lhs, rhs, ternary(abs(rhs)>1e-300, lhs/rhs, NaN));
    frep('     (identity holds only where every diff() deviation has died; a ratio far from 1 means the\n');
    frep('      wage equation is still being driven by its OTHER terms at Q%d, not by the PV alone)\n\n', T);
end

frep('================ SECTION 2 -- THE REFERENCE NULL TEST (the pre-registered prediction above)\n');
DELTAS = [0.10 -0.25];
if ~isempty(getenv('N22C_DELTAS')), DELTAS = str2double(strsplit(getenv('N22C_DELTAS'), ',')); end
for dcase = 1:numel(DELTAS)
    dl = DELTAS(dcase);
    frep('--- a.uref perturbed by a CONSTANT %+.3f pp (same path in BOTH solves of the pair) ---\n', dl);
    a2 = S0.a; a2.uref = UREF0 + dl;
    [Q0,Q1,ok] = solve_pair(a2, 'eps_c', S0, CLS, ctab, V, T, fid);
    if ~ok, frep('  ⛔ REFUSED -- this offset is not measurable; reported, not inferred.\n\n'); continue, end
    B = BASE.eps_c;
    frep('  %5s %18s %18s %14s\n','q','d AU_RW_L (base)','d AU_RW_L (pert)','|difference|');
    mx = 0;
    for q = READS
        d1 = B.P1.AU_RW_L(q)-B.P0.AU_RW_L(q);
        d2 = Q1.AU_RW_L(q)-Q0.AU_RW_L(q);
        mx = max(mx, abs(d1-d2));
        frep('  %5d %18.6e %18.6e %14.3e\n', q, d1, d2, abs(d1-d2));
    end
    dpv1 = B.P1.AU_PV_U(T)-B.P0.AU_PV_U(T); dpv2 = Q1.AU_PV_U(T)-Q0.AU_PV_U(T);
    frep('  d AU_PV_U  @Q%d : base %.6e  pert %.6e  |diff| %.3e\n', T, dpv1, dpv2, abs(dpv1-dpv2));
    frep('  ⭐ MAX |difference| in d AU_RW_L over the sampled path = %.3e\n', mx);
    frep('     VERDICT: %s\n\n', ternary(mx < 1e-9, ...
        'CANCELS -- the reference is a NULL for LR3 deviations', ...
        'DOES NOT CANCEL -- the residual is the non-linear channel; its size bounds what a reference fix could buy'));
end
frep('END n22c\n');
fclose(fid);
disp('n22c done');

function [P0,P1,ok] = solve_pair(aIn, armName, S0, CLS, ctab, V, T, fid)
P0 = []; P1 = []; ok = false;
b0 = S0.fullb; b0.guess = S0.oo2T0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, aIn, b0);
if ~(d0.ok && d0.relres < 1e-10)
    fprintf(fid, '  no-shock reference REFUSED (ok %d relres %.2e)\n', d0.ok, d0.relres); return
end
ix = find(strcmp({CLS.cert},armName) & strcmp({CLS.arm},''),1);
if isempty(ix)
    fprintf(fid, '  ⛔ arm %s: no shock_defs entry -- SKIPPED, not inferred\n', armName); return
end
sh = CLS(ix);
t = regexp(ctab, ['^ARM ' armName '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'],'tokens','once','lineanchors');
if isempty(t)
    % ⚠ pass 1 died exactly here on eps_pQ_nm: an empty regexp indexed as t{1}. An arm the class table does
    % not carry is REPORTED AND SKIPPED -- never guessed, and never allowed to take the run down with it.
    fprintf(fid, '  ⛔ arm %s: no ARM line in class_table_report.txt -- SKIPPED, not inferred\n', armName); return
end
a = aIn; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = str2double(t{1}); a.shape = [1; zeros(T-1,1)];
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
[oo1, d1] = pf_solve_auspac(T, a, b1);
if ~(d1.ok && d1.relres < 1e-10)
    fprintf(fid, '  arm %s REFUSED (ok %d relres %.2e)\n', armName, d1.ok, d1.relres); return
end
P0 = paths_of(oo0, V, S0.a.mlP, T); P1 = paths_of(oo1, V, S0.a.mlP, T); ok = true;
end

function out = ternary(c,a,b), if c, out = a; else, out = b; end, end
function P = paths_of(oo, V, mlP, T)
global M_
P = struct();
for i = 1:numel(V)
    ix = find(strcmp(M_.endo_names, V{i}), 1);
    if ~isempty(ix), P.(V{i}) = oo.endo_simul(ix, mlP+(1:T)).'; end
end
end
