% pf_tolsweep_probe — PASS 11 (rule DECISION_RULE_P11.md, PRE-REGISTERED). IS THE Q520 WALL PAYABLE
% BY THE STOPPING-RULE KNOB AFTER ALL?
%
% ⚠ A FOURTH SUCCESSOR. PASSES 6-10's probes and reports are all left untouched.
%
% WHY THIS EXISTS — PASS 10's CLAUSE FIRED ON A NUMBER QUOTED FROM THE WRONG CONFIGURATION. All
% seven of its predictions held and its verdict (THE PER-EQUATION STOPPING-RULE DEBT, NOW BINDING)
% STANDS AS RECORDED. But its own §2 table qualifies the interpretation:
%
%   leg           dynatol.f    achieved absres   achieved/wall   absres/max|endo|
%   400 default   1.090e-06         1.164e-10        1 / 9400           1.07e-16
%   520 default   1.018e-05         9.574e-06            0.94            9.4e-13
%
% At 400 Newton blows FOUR ORDERS PAST its wall and lands at 1.07e-16 of max|endo|. At 520 it stops
% AT the wall — 94% of budget, after TWO iterations. ⚠⚠ SO THE ACCURACY IS NOT UNATTAINABLE; THE
% ITERATION IS BEING STOPPED ONE STEP SHORT. And the value P-V4 tested, 2.66e-13, was quoted from
% §1.-94's FAILING RUNG as "the measured reachable floor" — six orders looser than what PASS 10's
% own 400 leg reaches, because the §1.-94 scale-hygiene pass is exactly what changed it. A 3.76x
% tighten was never going to force an extra Newton step, so P-V4 held for a reason that says
% nothing about whether the knob works.
%
% ⚠ ALREADY RULED OUT BY PASS 10 AND NOT RE-TESTED: Newton did not stall (ok true, iter 2); the
% inf-norm test WAS satisfied; the fixed point CONVERGED at both horizons; and it is all under the
% SHIPPED convention, so it is not res_carry's.
%
% BOTH HORIZONS, because pf_solve_auspac's own header states a tightened value must apply to EVERY
% leg, control and shipped alike. A value that fixes 520 and breaks 400 is NOT ADOPTABLE, and this
% pass must be able to return that.
%
% ⚠⚠ A LEG THAT FAILS TO CONVERGE AT A TIGHT tolrel IS A MEASUREMENT, NOT A FAILURE — it locates
% the floor and bounds the usable range. Conflating it with an ERRORED leg would throw away the most
% informative outcome (rule P11 clause 5).
%
% NO CLAUSE WIDENS THE 1e-10 CORRECTNESS WALL AND NO DEFAULT MOVES. CWD = auspac/model/, BY NAME.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_tolsweep_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_tolsweep_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF TOLREL SWEEP PROBE (PASS 11; rule DECISION_RULE_P11.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10;
REF = struct('r400', 6.621e-16, 'r520', 8.622e-07, 'abs400', 1.164e-10);

binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
% ⚠⚠ PINNED AT §1.-121. §1.-118 made res_carry='hosts' the auspac_baseline DEFAULT, so this
% control arm — whose whole purpose is to be the UN-CARRIED baseline — silently became a
% CARRIED one and duplicated the arm it exists to be compared against. THIRTEEN more went the
% same way in that one flip: the 8th instance of "PINNING IS NOT A ONE-TIME ACT" (§1.-107),
% and the largest. A convention a config NAMES, it must PIN. Check U section 4 enforces it.

NONE = struct('res_carry','none', 'trend', true);
TOLS = [1e-12, 1e-14, 1e-16];
HZ   = [400, 520];
LEG = cell(numel(HZ)*numel(TOLS), 3); n = 0;
for h = HZ
    for tl = TOLS
        n = n + 1; LEG(n,:) = {sprintf('%d @%.0e', h, tl), h, tl};
    end
end
NL = n;

BASE = containers.Map('KeyType','double','ValueType','any');
for Tn = HZ
    [ik, ivk, exk, lk] = auspac_baseline(Tn, NONE);
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(Tn, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    BASE(Tn) = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

R = repmat(struct('name','','Tn',0,'tolrel',NaN,'ok',false,'iter',NaN,'tolf',NaN,'absres',NaN, ...
                  'relres',NaN,'releq','','relper',0,'S',NaN,'emax',NaN,'fpend',NaN, ...
                  'sok',false,'srelres',NaN,'rampfail',NaN,'diverged',false,'err',''), NL, 1);
for k = 1:NL
    R(k).name = LEG{k,1}; Tn = LEG{k,2}; R(k).Tn = Tn; R(k).tolrel = LEG{k,3};
    try
        A = BASE(Tn);
        a = pf_map_auspac(enames, xnames, A.init, A.last, A.B, A.X, A.ishk, shock);
        sopt = struct('tolmode','relative','auxinit',true,'tolrel',LEG{k,3});
        [ooP, dP] = pf_solve_ramp(Tn, a, sopt);
        R(k).sok = dP.ok; R(k).srelres = dP.relres;
        if isfield(dP,'rampfail'), R(k).rampfail = dP.rampfail; end
        % ⚠⚠ A DIVERGED RAMP IS THE MEASUREMENT, AND THE FIXED POINT IS NOT ATTEMPTED ON IT.
        % Rule P11 clause 5: a leg that fails to CONVERGE at a tight tolrel locates the floor. Once
        % the ramp's residual is non-finite the path is NaN, every downstream Newton grinds to maxit
        % without recovering, and the resulting "fixed point" would be a garbage number reported
        % beside real ones. ⚠ This guard fires ONLY on non-finite — a ramp that merely misses the
        % 1e-10 wall still gets its fixed point, which is exactly what PASS 9 lost a leg by asserting on.
        if ~isfinite(dP.relres)
            R(k).diverged = true;
            continue
        end
        fopt = sopt; fopt.guess = ooP.endo_simul;
        [ooFP, d, fp] = pf_solve_fp(Tn, a, fopt, binfo, FP_TOL, FP_MAX);
        R(k).ok = d.ok; R(k).iter = d.iter; R(k).tolf = d.tolf;
        R(k).absres = d.absres; R(k).relres = d.relres;
        R(k).releq = d.releq; R(k).relper = d.relper;
        if ~isempty(fp), R(k).fpend = fp(end); end
        [Rf, Sf] = local_field(ooFP, Tn, a);
        ie = strcmp(a.eqname, d.releq);
        R(k).S = Sf(ie, d.relper);
        R(k).emax = max(abs(ooFP.endo_simul(isfinite(ooFP.endo_simul))), [], 'all');
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE SWEEP — all res_carry = ''none'' (SHIPPED). Wall on relres is 1e-10, UNCHANGED.\n\n');
frep('  %-12s %6s %6s %12s %12s %12s %-20s %6s %9s\n', 'leg','ok','iter','dynatol.f', ...
     'absres (inf)','relres','worst-rel equation','@Q','vs 1e-10');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-12s %6s %6d %12.3e %12.3e %12.3e %-20s %6d %9s\n', R(k).name, string(R(k).ok), ...
             R(k).iter, R(k).tolf, R(k).absres, R(k).relres, R(k).releq, R(k).relper, ...
             ternary(R(k).relres < RELWALL, 'PASS', 'fail'));
    elseif R(k).diverged
        frep('  %-12s   RAMP DIVERGED at rung T = %d (seed relres %s) — the fixed point is NOT\n', ...
             R(k).name, R(k).rampfail, string(R(k).srelres));
        frep('  %-12s   attempted on a NaN path. THIS IS THE MEASUREMENT: this tolrel is BELOW the\n', '');
        frep('  %-12s   harness''s reachable floor at this horizon.\n', '');
    else
        frep('  %-12s   ERRORED — %s\n', R(k).name, R(k).err);
    end
end
frep('\n  ⚠ A DIVERGED RAMP is a MEASUREMENT (it locates the floor), not a failure — rule P11\n');
frep('  clause 5. An ERRORED leg is neither, and is never described as a value.\n');
frep('\n  The SEED (pf_solve_ramp) in every leg:\n');
for k = 1:NL
    if isempty(R(k).err)
        frep('    %-12s seed ok %-5s relres %.3e%s\n', R(k).name, string(R(k).sok), R(k).srelres, ...
             ternary(R(k).diverged, sprintf('   DIVERGED at rung %d', R(k).rampfail), ''));
    end
end

frep('\n§2 IS THE ITERATION BEING STOPPED ONE STEP SHORT?\n');
frep('  %-12s %12s %12s %12s %12s\n','leg','absres','dynatol.f','absres/wall','absres/max|endo|');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-12s %12.3e %12.3e %12.3e %12.3e\n', R(k).name, R(k).absres, R(k).tolf, ...
             R(k).absres/max(R(k).tolf,realmin), R(k).absres/max(R(k).emax,realmin));
    end
end
frep('\n  absres/wall near 1 = the wall BOUND the iteration. Far below 1 = Newton overshot it and\n');
frep('  landed at its own floor, so the wall is not binding at all.\n');

frep('\n§3 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P11.md, stated before this ran)\n');
g = @(h,t) find(cellfun(@(x) x==h, LEG(:,2)) & cellfun(@(x) x==t, LEG(:,3)), 1);
A12 = R(g(400,1e-12)); A14 = R(g(400,1e-14)); A16 = R(g(400,1e-16));
B12 = R(g(520,1e-12)); B14 = R(g(520,1e-14)); B16 = R(g(520,1e-16));
w0a = isempty(A12.err) && abs(log10(A12.relres/REF.r400)) < log10(2);
w0b = isempty(B12.err) && abs(log10(B12.relres/REF.r520)) < log10(2) && ...
      strcmp(B12.releq,'PE_MCE_AU_W') && B12.relper == 520;
pW0 = w0a && w0b;
frep('  P-W0  REPRODUCTION of PASS 10 at tolrel = 1e-12, within a factor of 2:\n');
frep('        400 %12.3e vs %12.3e : %s\n', A12.relres, REF.r400, string(w0a));
frep('        520 %12.3e vs %12.3e (%s @Q%d) : %s\n', B12.relres, REF.r520, B12.releq, B12.relper, string(w0b));
pW1 = isempty(B14.err) && B14.iter >= 3 && B14.relres < RELWALL;
frep('  P-W1  ⭑ THE KNOB DOES PAY IT — at 520, tolrel = 1e-14 forces iter >= 3 (against 2 at\n');
frep('        default) and brings relres BELOW the 1e-10 wall (point prediction <= 1e-11):\n');
frep('        iter %d, relres %.3e : %s\n', B14.iter, B14.relres, string(pW1));
pW2 = isempty(B16.err) && B16.ok && B16.iter < 50;
frep('  P-W2  1e-16 still CONVERGES at 520 (PASS 10''s 400 leg reaches 1.07e-16 of max|endo|, so\n');
frep('        1e-16 sits AT the demonstrated floor): ok %s, iter %d : %s\n', string(B16.ok), B16.iter, string(pW2));
pW3 = true;
for k = [g(400,1e-12) g(400,1e-14) g(400,1e-16)]
    pW3 = pW3 && isempty(R(k).err) && R(k).ok && abs(log10(max(R(k).relres,realmin)/REF.r400)) < 1;
end
frep('  P-W3  ADOPTION CONTROL — at 2T = 400 EVERY tested tolrel keeps ok true and relres within\n');
frep('        10x of 6.621e-16 (a tightened rule that breaks the shipped horizon is not adoptable):\n');
for k = [g(400,1e-12) g(400,1e-14) g(400,1e-16)]
    if isempty(R(k).err)
        frep('        %-12s ok %-5s relres %.3e\n', R(k).name, string(R(k).ok), R(k).relres);
    end
end
frep('        : %s\n', string(pW3));
pW4 = true;
for k = [g(400,1e-12) g(400,1e-14) g(400,1e-16)]
    if isempty(R(k).err) && R(k).ok, pW4 = pW4 && abs(R(k).absres - REF.abs400)/REF.abs400 < 0.01; end
end
frep('  P-W4  the 400 achieved absres is INVARIANT to tolrel (PASS 10 read 1.164e-10 at BOTH\n');
frep('        1e-12 and 2.66e-13) — Newton lands at its own floor there: %s\n', string(pW4));

frep('\n§4 THE PRE-REGISTERED RULE (DECISION_RULE_P11.md), applied\n');
errlegs = {};
for k = 1:NL, if ~isempty(R(k).err), errlegs{end+1} = R(k).name; end, end %#ok<SAGROW>
if ~isempty(errlegs)
    frep('  ⚠ clause 5, LEG FAILURE — ERRORED and NOT described as values: %s\n', strjoin(errlegs, ', '));
end
best = '';
for k = [g(400,1e-14) g(400,1e-16)]
    tl = R(k).tolrel; kb = g(520, tl);
    if isempty(R(k).err) && isempty(R(kb).err) && R(k).ok && R(kb).ok && ...
       R(k).relres < RELWALL && R(kb).relres < RELWALL && isempty(best)
        best = sprintf('%.0e', tl);
    end
end
if ~pW0
    verdict = 'VOID — tolrel = 1e-12 did not reproduce PASS 10';
    frep('  clause 4. Nothing is concluded; the discrepancy with PASS 10 is itself the finding.\n');
elseif pW1 && pW3
    verdict = sprintf('PAYABLE BY THE KNOB — smallest tested tolrel working at BOTH horizons: %s', ternary(isempty(best),'none found',best));
    frep('  clause 1: the Q520 wall IS met by a tightened stopping rule that also holds at 400.\n');
    frep('  PASS 10''s clause 2 is QUALIFIED — it fired on a tightening value (2.66e-13) quoted from\n');
    frep('  §1.-94''s failing rung, which the scale-hygiene pass superseded, NOT on a property of the\n');
    frep('  harness. ⚠ A FINDING, NOT AN ADOPTION: changing TOL_REL moves the stopping rule of EVERY\n');
    frep('  PF solve in AUSPAC — a re-pinning pass with rule N''s kill clauses, its own\n');
    frep('  pre-registration and the shipped numbers re-published. NOT DONE HERE.\n');
elseif ~pW1
    verdict = 'PASS 10''s CLAUSE 2 STANDS UNQUALIFIED — a per-equation stopping rule is the answer';
    frep('  clause 2: tightening does NOT reach the wall at 520 (1e-14 gives relres %.3e, iter %d).\n', B14.relres, B14.iter);
    frep('  The accuracy is not available through a single inf-norm scalar, and §1.-95''s\n');
    frep('  PER-EQUATION stopping rule is the answer it said it was.\n');
else
    verdict = 'NOT ADOPTABLE — the knob fixes 520 and breaks 400';
    frep('  clause 3: the tightened rule meets the wall at 520 and does NOT hold at 400. One scalar\n');
    frep('  cannot serve two horizons — the per-equation debt wearing different clothes. Both sides\n');
    frep('  reported; no recommendation.\n');
end

frep('\n§5 ⚠ WHAT THIS PASS DID NOT DO\n');
frep('  - It did NOT widen the 1e-10 correctness wall and it did NOT change TOL_REL''s default.\n');
frep('  - It establishes only WHETHER a value exists and WHICH. Adopting one is a separate,\n');
frep('    pre-registered re-pinning pass across every leg, control and shipped alike.\n');
frep('  - SHIPPED convention throughout, so nothing here bears on the ⛔ convention/WALL-T7 ruling.\n');
frep('  - Two horizons and three tolrel values. A value that works at 400 and 520 is not a value\n');
frep('    demonstrated to work everywhere — every leg of the battery would have to be re-run.\n');
frep('  - No shock; LEG B and LEG C are not re-run.\n');

frep('\nPF TOLREL SWEEP PROBE (PASS 11): %s\n', verdict);
fclose(fid); type(report);

% ------------------------------------------------------------------------------------------
function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

function [Rf, Sf] = local_field(oo, Tn, a)
global M_ options_
ny = M_.endo_nbr;
y0 = oo.endo_simul(:, a.mlP);
if M_.maximum_lead > 0, yT = oo.endo_simul(:, a.mlP+Tn+1); else, yT = NaN(ny,1); end
yy = oo.endo_simul(:, a.mlP+(1:Tn));
res = perfect_foresight_problem(yy(:), y0, yT, oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
Rf = reshape(res, ny, Tn); Rf(~isfinite(Rf)) = Inf;
Sf = ones(ny, Tn); Y = abs(oo.endo_simul);
for ee = 1:ny
    vs = a.eqvars{ee};
    if isempty(vs), continue; end
    m = max(Y(vs, :), [], 1);
    Sf(ee, :) = max([m(1:end-2); m(2:end-1); m(3:end)], [], 1);
end
Sf(Sf == 0 | ~isfinite(Sf)) = 1;
end
