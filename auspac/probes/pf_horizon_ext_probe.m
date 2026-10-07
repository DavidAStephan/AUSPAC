% pf_horizon_ext_probe — PASS 9 (rule DECISION_RULE_P9.md, PRE-REGISTERED). IS THE TERMINAL WEDGE
% HORIZON-INVARIANT, OR DOES THE PERMANENT FORCING ACCUMULATE WITH T?
%
% ⚠ A SECOND SUCCESSOR. pf_fixedpoint_probe.m (PASSES 6+7) and pf_horizon_probe.m (PASS 8) are both
% left untouched, so their reports survive as the tracked record of their own passes.
%
% WHAT PASS 8 SETTLED. Every pre-registered prediction held, point predictions included: interior
% worst 2.976e-11 against a predicted 2.99e-11, fitted backward rate 0.9584 against 0.9587,
% crossovers Q148 / Q189 inside their bands. The profile shows ONE clean geometric mode from ~Q140
% to Q400 on a floor of 2-4e-16 — so the fixed point's relres is NOT a truncation statistic (the
% interior is not clean) and it is NOT global either (the field before Q140 is at the floor).
%
% WHAT IT COULD NOT SEE, AND WHY THIS PASS EXISTS. relres is a summary of ONE horizon. Whether a
% longer horizon helps turns on whether the wedge at the boundary is a FIXED BOUNDARY PROPERTY or
% ACCUMULATES with T, and those give opposite answers. pf_solve_auspac's own comment says a terminal
% wedge decays backward at (1-ec)*beta; the measured 0.9584 at beta = 0.98 implies ec = 0.0221, a
% wage-host error-correction speed, and that IS the block the wedge sits in. If that is the
% mechanism the wedge's SIZE at T is a per-period quantity (horizon-invariant) while its REACH is
% ~23.5 quarters per e-fold, and a longer horizon buys a cleaner report window at a known rate.
%
% ⚠ 2T = 520 AND NOT 600: 520 is the ruled coarse T_valid (§1.-94). A diagnostic that runs the
% projection past its own validated horizon measures something nobody has vouched for.
%
% ⚠⚠ AND IT ALSO ADJUDICATES PASS 8's OWN CLAUSE. PASS 8's recorded verdict is clause 4 (GLOBAL),
% fired because NOVER1 = 254 against RUN1 = 253 — ONE quarter, at CLEAN1 = the control's MAXIMUM,
% the tightest threshold that can be drawn. THE RULE IS NOT EDITED AND THE VERDICT IS NOT RESTATED
% (driver §6). P-U5 below tests the suspicion instead: list the strays and ask whether any exceeds
% CLEAN10, which a genuine second source would.
%
% DIAGNOSE ONLY. pf_resid_auspac untouched, no default flipped, no battery re-run, WALL T7 not
% re-scoped, nothing shipped. CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_horizon_ext_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_horizon_ext_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF HORIZON-EXTENSION PROBE (PASS 9; rule DECISION_RULE_P9.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

RELWALL = 1e-10; FP_TOL = 1e-4; FP_MAX = 40; BAND = 20; WFIX = 400;
REF400 = [6.621e-16, 6.945e-11];   % PASS 8's whole-field worst, for the reproduction clause

binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

HOSTS = struct('trend', true, 'res_carry','hosts', 'res_window',12);
% ⚠⚠ PINNED AT §1.-121. §1.-118 made res_carry='hosts' the auspac_baseline DEFAULT, so this
% control arm — whose whole purpose is to be the UN-CARRIED baseline — silently became a
% CARRIED one and duplicated the arm it exists to be compared against. THIRTEEN more went the
% same way in that one flip: the 8th instance of "PINNING IS NOT A ONE-TIME ACT" (§1.-107),
% and the largest. A convention a config NAMES, it must PIN. Check U section 4 enforces it.
NONE  = struct('res_carry','none', 'trend', true);
LEG = {'none  @400',   400, NONE; ...
       'hosts @400',   400, HOSTS; ...
       'none  @520',   520, NONE; ...
       'hosts @520',   520, HOSTS};
NL = size(LEG,1);

A = cell(NL,1);
for k = 1:NL
    Tn = LEG{k,2};
    [ik, ivk, exk, lk] = auspac_baseline(Tn, LEG{k,3});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(Tn, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    A{k} = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

R = repmat(struct('name','','Tn',0,'relres',NaN,'whole',NaN,'qT',NaN,'w400',NaN,'w100',NaN, ...
                  'int',NaN,'term',NaN,'q',[],'qeq',[],'eqname',{{}},'xc1',NaN,'nover1',0, ...
                  'run1',0,'xc10',NaN,'nover10',0,'run10',0,'r40',NaN,'stray',[],'err',''), NL, 1);
for k = 1:NL
    R(k).name = LEG{k,1}; Tn = LEG{k,2}; R(k).Tn = Tn;
    try
        a = pf_map_auspac(enames, xnames, A{k}.init, A{k}.last, A{k}.B, A{k}.X, A{k}.ishk, shock);
        [ooP, dP] = pf_solve_ramp(Tn, a, struct('tolmode','relative','auxinit',true));
        assert(dP.relres < RELWALL, 'seed solve missed the wall: %.3e', dP.relres);
        pstarOpt = struct('tolmode','relative','auxinit',true,'guess',ooP.endo_simul);
        [ooFP, d] = pf_solve_fp(Tn, a, pstarOpt, binfo, FP_TOL, FP_MAX);
        R(k).relres = d.relres;
        [Rf, Sf] = local_field(ooFP, Tn, a);
        RR = abs(Rf) ./ Sf;
        [qv, qi] = max(RR, [], 1);
        R(k).q = qv; R(k).qeq = qi; R(k).eqname = a.eqname;
        R(k).whole = max(qv); R(k).qT = qv(Tn);
        R(k).w400  = max(qv(1:min(WFIX,Tn)));
        R(k).w100  = max(qv(1:100));
        R(k).int   = max(qv(1:(Tn-BAND)));
        R(k).term  = max(qv((Tn-BAND+1):Tn));
        R(k).r40   = decay(qv, max(1,Tn-39):Tn);
    catch ME
        R(k).err = ME.message;
    end
end

% CLEAN is derived from the CONTROL AT THE SAME HORIZON, never borrowed across horizons.
CL = nan(NL,1);
for k = 1:NL, CL(k) = R(1 + 2*(LEG{k,2} ~= 400)).whole; end
for k = 1:NL
    if isempty(R(k).err)
        [R(k).xc1,  R(k).nover1,  R(k).run1]  = xover(R(k).q, CL(k));
        [R(k).xc10, R(k).nover10, R(k).run10] = xover(R(k).q, 10*CL(k));
        if ~isnan(R(k).xc1)
            R(k).stray = find(R(k).q(1:R(k).xc1-1) > CL(k));
        end
    end
end

frep('§1 THE TWO HORIZONS, SIDE BY SIDE (pf_solve_fp, termPE in the loop)\n\n');
frep('  %-11s %5s %12s %12s %12s %12s %12s %12s\n', 'leg','2T','fp relres','WHOLE','q(T) boundary', ...
     'FIXED Q1-400','Q1-100','fitted r');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-11s %5d %12.3e %12.3e %12.3e %12.3e %12.3e %12.4f\n', R(k).name, R(k).Tn, ...
             R(k).relres, R(k).whole, R(k).qT, R(k).w400, R(k).w100, R(k).r40);
    else
        frep('  %-11s %5d   ERRORED — %s\n', R(k).name, R(k).Tn, R(k).err);
    end
end
frep('\n  FIXED Q1-400 is the window that EXISTS AT BOTH HORIZONS. It is what makes the two runs a\n');
frep('  like-for-like comparison rather than two summaries of two different objects.\n');

frep('\n§2 THE CROSSOVER, each against ITS OWN horizon''s control\n');
frep('  %-11s %10s %8s %8s %8s %8s %8s %8s\n','leg','CLEAN1','XC1','RUN1','NOVER1','XC10','RUN10','NOVER10');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-11s %10.3e %8s %8d %8d %8s %8d %8d\n', R(k).name, CL(k), qstr(R(k).xc1), ...
             R(k).run1, R(k).nover1, qstr(R(k).xc10), R(k).run10, R(k).nover10);
    end
end
frep('\n  STRAY quarters — those BELOW XC1 that still exceed CLEAN1. These are what broke PASS 8''s\n');
frep('  contiguity test, and whether they exceed CLEAN10 is the difference between floor noise and\n');
frep('  a second source:\n');
for k = 1:NL
    if isempty(R(k).err) && ~isempty(R(k).stray)
        frep('    %-11s %d stray:', R(k).name, numel(R(k).stray));
        for s = R(k).stray
            frep('  Q%d %.3e (%.2fx CLEAN1, %s CLEAN10) [%s]', s, R(k).q(s), R(k).q(s)/CL(k), ...
                 ternary(R(k).q(s) > 10*CL(k), 'OVER', 'under'), R(k).eqname{R(k).qeq(s)});
        end
        frep('\n');
    elseif isempty(R(k).err)
        frep('    %-11s none\n', R(k).name);
    end
end

frep('\n§3 THE PROFILE at each horizon — every 20 quarters\n');
for k = 1:NL
    if ~isempty(R(k).err), continue; end
    frep('\n§3.%d %s\n', k, R(k).name);
    for t = 20:20:R(k).Tn
        frep('    Q%-4d %10.3e  %s\n', t, R(k).q(t), R(k).eqname{R(k).qeq(t)});
    end
end

frep('\n§4 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P9.md, stated before this ran)\n');
C4 = R(1); H4 = R(2); C5 = R(3); H5 = R(4);
u0a = isempty(C4.err) && abs(log10(C4.whole/REF400(1))) < log10(2);
u0b = isempty(H4.err) && abs(log10(H4.whole/REF400(2))) < log10(2);
pU0 = u0a && u0b;
frep('  P-U0  REPRODUCTION of PASS 8 at 2T = 400, within a factor of 2:\n');
frep('        none  %12.3e vs %12.3e : %s\n', C4.whole, REF400(1), string(u0a));
frep('        hosts %12.3e vs %12.3e : %s\n', H4.whole, REF400(2), string(u0b));
pU1 = isempty(H5.err) && H5.qT >= 3e-11 && H5.qT <= 1.2e-10;
frep('  P-U1  the boundary wedge is HORIZON-INVARIANT — q(Q520) in [3e-11, 1.2e-10], the same\n');
frep('        order as 2T = 400''s 6.945e-11: %.3e : %s\n', H5.qT, string(pU1));
pU2 = isempty(H5.err) && H5.r40 >= 0.950 && H5.r40 <= 0.968;
frep('  P-U2  the rate is HORIZON-INVARIANT — fitted r at 2T = 520 in [0.950, 0.968]: %.4f : %s\n', ...
     H5.r40, string(pU2));
pU3 = isempty(H5.err) && H5.w400 < 1e-11;
frep('  P-U3  ⭑ THE DECISIVE ONE — the FIXED Q1-400 window cleans up. At r = 0.9584 a 120-quarter\n');
frep('        extension attenuates by 0.9584^120 = 6.0e-3, so 6.945e-11 -> 4.2e-13. Predicted\n');
frep('        < 1e-11, i.e. at least an order below the SAME window at 2T = 400 (%.3e):\n', H4.w400);
frep('        %.3e : %s\n', H5.w400, string(pU3));
pU4 = true;
for k = 1:NL, if isempty(R(k).err), pU4 = pU4 && (R(k).w100 < 1e-14); end, end
frep('  P-U4  LEG C''s window stays at the FLOOR at both horizons — max q over Q1-100 < 1e-14 in\n');
frep('        every leg: %s\n', string(pU4));
for k = 1:NL
    if isempty(R(k).err), frep('        %-11s %.3e\n', R(k).name, R(k).w100); end
end
ns = numel(H4.stray); anyover = ~isempty(H4.stray) && any(H4.q(H4.stray) > 10*CL(2));
pU5 = isempty(H4.err) && ns <= 3 && ~anyover;
frep('  P-U5  PASS 8''s contiguity miss is a FLOOR ARTEFACT — at 2T = 400 under ''hosts'' at most 3\n');
frep('        strays below XC1 and NONE above CLEAN10: %d stray, any over CLEAN10 = %s : %s\n', ...
     ns, string(anyover), string(pU5));

frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_P9.md), applied\n');
if ~pU0
    verdict = 'VOID — 2T = 400 did not reproduce PASS 8';
    frep('  clause 5. Nothing is concluded, and the discrepancy with PASS 8 is itself the finding.\n');
elseif pU1 && pU3
    verdict = 'THE HORIZON IS THE OBJECT — the wedge is a fixed boundary property with finite reach';
    frep('  clause 1: the wedge at T is INVARIANT to the horizon (%.3e at 400, %.3e at 520) and its\n', H4.qT, H5.qT);
    frep('  backward reach is finite, so pushing the boundary out cleans the report window at a\n');
    frep('  MEASURED rate — the fixed Q1-400 window goes %.3e -> %.3e.\n', H4.w400, H5.w400);
    frep('  ⚠ A FINDING AND A RECOMMENDATION, NOT AN ADOPTION. It is a re-pinning pass with rule N''s\n');
    frep('  kill clauses, and any report window beyond ~Q270 needs T_valid raised past 520 — a\n');
    frep('  separate, NAMED debt. It does NOT settle which convention ships (driver §3).\n');
elseif pU1
    verdict = 'INVARIANT WEDGE, WINDOW DOES NOT CLEAN — the reach is longer than the rate predicts';
    frep('  clause 2: the wedge is invariant but the fixed window did not clean up (%.3e vs a\n', H5.w400);
    frep('  predicted 4.2e-13). The reach is longer than the measured rate predicts. No recommendation.\n');
elseif isempty(H5.err) && isempty(H4.err) && H5.qT >= 3*H4.qT
    verdict = 'THE FORCING ACCUMULATES — the horizon remedy is DEAD for a measured reason';
    frep('  clause 3: the wedge GROWS with the horizon (%.3e -> %.3e, %.1fx). The permanent forcing\n', ...
         H4.qT, H5.qT, H5.qT/H4.qT);
    frep('  accumulates and no horizon is long enough. The object is the terminal condition''s FORM,\n');
    frep('  not its distance.\n');
elseif isempty(H5.err) && isempty(H4.err) && H5.qT <= H4.qT/3
    verdict = 'THE WEDGE DILUTES — relres is partly a normalisation of a growing scale';
    frep('  clause 4: the wedge SHRINKS with the horizon (%.3e -> %.3e). ⚠ PASS 6''s refutation of\n', H4.qT, H5.qT);
    frep('  the artefact hypothesis was measured WITHIN one horizon and is NOT contradicted by this.\n');
    frep('  Report; no recommendation.\n');
else
    verdict = 'OUT OF BAND — the wedge moved, but by less than the clause list resolves';
    frep('  P-U1 failed and neither the 3x growth nor the 3x dilution clause fires (%.3e -> %.3e).\n', H4.qT, H5.qT);
    frep('  Reported; NO verdict taken. A band that excludes the measured value and clauses that do\n');
    frep('  not cover it is a defect in THIS rule, and it is recorded in the successor.\n');
end

frep('\n§6 PASS 8''s CLAUSE 4, ADJUDICATED SEPARATELY — its verdict is NOT restated\n');
frep('  PASS 8 recorded clause 4, GLOBAL, on NOVER1 254 vs RUN1 253. That verdict STANDS AS\n');
frep('  RECORDED — the rule is not edited and the report is not rewritten (driver §6).\n');
if isempty(H4.err)
    frep('  What the evidence it was reading actually contains: %d stray quarter(s) below XC1, %s\n', ...
         ns, ternary(anyover, 'AT LEAST ONE ABOVE CLEAN10', 'NONE above CLEAN10'));
    frep('  — and the same contiguity test one order up is %s (RUN10 %d, NOVER10 %d).\n', ...
         ternary(H4.run10 == H4.nover10, 'EXACTLY contiguous', 'NOT contiguous'), H4.run10, H4.nover10);
    if pU5
        frep('  ⇒ P-U5 HOLDS: the miss is floor noise at the tightest threshold that can be drawn\n');
        frep('    (CLEAN1 is the control''s MAXIMUM). Clause 4''s substantive claim — "the ramp is not\n');
        frep('    the whole field, the object is not the terminal condition, the horizon remedy is\n');
        frep('    DEAD" — is NOT SUPPORTED by that evidence, and clause 3 (BACKWARD PROPAGATION FROM\n');
        frep('    THE BOUNDARY) is what the field says. ⚠ THE DEFECT IS IN THE CONTIGUITY TEST''S\n');
        frep('    THRESHOLD, not in the measurement: a test drawn at the control''s maximum cannot\n');
        frep('    distinguish one floor-level quarter from a second source.\n');
    else
        frep('  ⇒ P-U5 FAILS: the strays are NOT floor noise, so clause 4 fired on real evidence and\n');
        frep('    PASS 8''s GLOBAL verdict is corroborated rather than corrected.\n');
    end
end

frep('\n§7 STATED LIMITS\n');
frep('  - TWO horizons, not a sequence. A rate confirmed at 400 and 520 is not a rate confirmed\n');
frep('    everywhere, and 520 is the ruled T_valid so nothing here can go further without paying\n');
frep('    that debt first.\n');
frep('  - The wedge is read at the fixed point of the NO-SHOCK baseline. LEG B and LEG C are\n');
frep('    downstream and are NOT re-run: this pass does not re-measure either.\n');
frep('  - A cleaner report window is not a cleaner ANSWER. R6 stands — a PF path certifies\n');
frep('    EXISTENCE only.\n');
frep('  - Nothing here ships a convention, flips a default, or re-scopes WALL T7.\n');

frep('\n§8 CROSS-CHECK — the re-derived field against pf_solve_fp''s own correctness test\n');
for k = 1:NL
    if isempty(R(k).err)
        rd = abs(R(k).whole - R(k).relres) / max(R(k).relres, realmin);
        frep('  %-11s WHOLE %.6e vs relres %.6e, rel diff %.2e : %s\n', R(k).name, R(k).whole, ...
             R(k).relres, rd, string(rd < 1e-9));
    end
end

frep('\nPF HORIZON-EXTENSION PROBE (PASS 9): %s\n', verdict);
fclose(fid); type(report);

% ------------------------------------------------------------------------------------------
function [xc, nover, runlen] = xover(q, clean)
Tn = numel(q);
over = q > clean;
nover = sum(over);
if ~over(Tn), xc = NaN; runlen = 0; return; end
t = Tn;
while t > 1 && over(t-1), t = t - 1; end
xc = t; runlen = Tn - t + 1;
end

function r = decay(q, win)
v = q(win); v = max(v, realmin);
if numel(win) < 2 || any(~isfinite(log(v))), r = NaN; return; end
p = polyfit(win(:), log(v(:)), 1);
r = exp(-p(1));
end

function s = qstr(x)
if isnan(x), s = 'undef'; else, s = sprintf('Q%d', x); end
end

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
