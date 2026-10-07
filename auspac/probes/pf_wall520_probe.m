% pf_wall520_probe — PASS 10 (rule DECISION_RULE_P10.md, PRE-REGISTERED). WHY DOES THE SHIPPED
% BASELINE'S PF FIXED POINT DIE IN ONE QUARTER AT 2T = 520?
%
% ⚠ A THIRD SUCCESSOR. pf_fixedpoint_probe.m (PASSES 6+7), pf_horizon_probe.m (PASS 8) and
% pf_horizon_ext_probe.m (PASS 9) are all left untouched, so their reports survive as the tracked
% record of their own passes.
%
% THE FAILURE, measured at PASS 9 UNDER THE SHIPPED CONVENTION (res_carry = 'none'): at 2T = 520 —
% the ruled coarse T_valid — the fixed point reads relres 8.622e-07 against the 1e-10 PF wall, NINE
% ORDERS worse than the same control at 2T = 400 (6.621e-16), with Q1..Q500 entirely at 2-4e-16 and
% ALL of it in ONE quarter, Q520, in PE_MCE_AU_W — the wage host's MCE present-value auxiliary.
%
% THE HYPOTHESIS IS NOT NEW. It is §1.-95 clause (6)'s OWN NAMED DEBT, unpaid since it was named:
% pf_solve_auspac's 'relative' mode sets dynatol.f = tolrel*max|endo|, a SINGLE INF-NORM SCALAR over
% the whole stacked system, while pf_resid_auspac measures correctness PER EQUATION. §1.-95 measured
% that ratio at ~87 at 2T = 400 and wrote "the principled answer is a PER-EQUATION stopping rule and
% options_.dynatol.f is a single inf-norm scalar that CANNOT EXPRESS ONE".
%
% ⚠⚠ THE ARITHMETIC THAT MAKES IT A PREDICTION RATHER THAN A STORY. A solve that stops AT its wall
% leaves, on equation e, a relative residual of tolrel*(max|endo|/S_e). The measured 8.622e-07 at
% tolrel = 1e-12 implies a ratio of 8.6e+05 — against §1.-95's ~87. A PV auxiliary is a naturally
% small object and the trend-ON path's max|endo| grows with the horizon, so a four-order blow-out
% between 400 and 520 is exactly what the debt predicts. P-V3 tests it with a band.
%
% ⚠⚠⚠ THE COMPETING READINGS ARE SEPARABLE, AND NOTHING IN THIS CHAIN HAS EVER REPORTED THE FIELDS
% THAT SEPARATE THEM: (a) NEWTON STALLED (the §1.-94 class — 1.41176e-09 bit-exactly for 198
% iterations) shows in d.ok / d.iter; (b) THE TERMINAL CONDITION'S FORM is wrong for a PV auxiliary
% at the truncation point, which would put absres ABOVE tolf; (c) THE FIXED-POINT ITERATION did not
% converge, which shows in d.fp(end). d.ok, d.iter, d.tolf, d.absres and d.fp are all FREE and none
% of PASSES 6-9 printed one of them. That is why three passes could not tell these apart.
%
% ⚠ NO CLAUSE IN THIS PASS WIDENS THE 1e-10 CORRECTNESS WALL. It is a gate wall, not a comparator.
% opt.tolrel moves the STOPPING rule only, at its documented purpose, and no default moves.
%
% DIAGNOSE ONLY, ON THE SHIPPED CONVENTION. CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_wall520_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_wall520_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF Q520 WALL PROBE (PASS 10; rule DECISION_RULE_P10.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10;
TOL_DEF = 1e-12;      % pf_solve_auspac's TOL_REL
TOL_TIGHT = 2.66e-13; % §1.-94's MEASURED reachable floor, quoted from the record — not chosen here

binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

% EVERY leg is res_carry = 'none' — THE SHIPPED CONVENTION. This failure is not the convention's.
% ⚠⚠ PINNED AT §1.-121. §1.-118 made res_carry='hosts' the auspac_baseline DEFAULT, so this
% control arm — whose whole purpose is to be the UN-CARRIED baseline — silently became a
% CARRIED one and duplicated the arm it exists to be compared against. THIRTEEN more went the
% same way in that one flip: the 8th instance of "PINNING IS NOT A ONE-TIME ACT" (§1.-107),
% and the largest. A convention a config NAMES, it must PIN. Check U section 4 enforces it.
NONE = struct('res_carry','none', 'trend', true);
LEG = {'400 default', 400, TOL_DEF;   '400 tight',  400, TOL_TIGHT; ...
       '520 default', 520, TOL_DEF;   '520 tight',  520, TOL_TIGHT};
NL = size(LEG,1);

TSET = unique([LEG{:,2}]);
BASE = containers.Map('KeyType','double','ValueType','any');
for Tn = TSET
    [ik, ivk, exk, lk] = auspac_baseline(Tn, NONE);
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(Tn, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    BASE(Tn) = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

R = repmat(struct('name','','Tn',0,'tolrel',NaN,'sok',false,'srelres',NaN,'ok',false,'iter',NaN, ...
                  'tolf',NaN,'absres',NaN,'relres',NaN,'releq','','relper',0,'Rw',NaN,'S',NaN, ...
                  'emax',NaN,'ratio',NaN,'permit',NaN,'fpend',NaN,'fpn',0,'fp',[],'err',''), NL, 1);
for k = 1:NL
    R(k).name = LEG{k,1}; Tn = LEG{k,2}; R(k).Tn = Tn; R(k).tolrel = LEG{k,3};
    try
        A = BASE(Tn);
        a = pf_map_auspac(enames, xnames, A.init, A.last, A.B, A.X, A.ishk, shock);
        % tolrel travels to the ramp AND the fixed point — it is ONE stopping rule.
        sopt = struct('tolmode','relative','auxinit',true,'tolrel',LEG{k,3});
        [ooP, dP] = pf_solve_ramp(Tn, a, sopt);
        R(k).sok = dP.ok; R(k).srelres = dP.relres;
        % ⚠ NO assert on the seed: PASS 9 lost a leg to one, and a seed that misses the wall is a
        % MEASUREMENT here, not a precondition. The fixed point is attempted regardless and the
        % seed's own numbers are reported beside it.
        fopt = sopt; fopt.guess = ooP.endo_simul;
        [ooFP, d, fp] = pf_solve_fp(Tn, a, fopt, binfo, FP_TOL, FP_MAX);
        R(k).ok = d.ok; R(k).iter = d.iter; R(k).tolf = d.tolf;
        R(k).absres = d.absres; R(k).relres = d.relres;
        R(k).releq = d.releq;   R(k).relper = d.relper;
        R(k).fp = fp; R(k).fpn = numel(fp);
        if ~isempty(fp), R(k).fpend = fp(end); end
        [Rf, Sf] = local_field(ooFP, Tn, a);
        ie = strcmp(a.eqname, d.releq);
        R(k).Rw = abs(Rf(ie, d.relper)); R(k).S = Sf(ie, d.relper);
        R(k).emax = max(abs(ooFP.endo_simul(isfinite(ooFP.endo_simul))), [], 'all');
        R(k).ratio  = R(k).emax / max(R(k).S, realmin);
        R(k).permit = R(k).tolf / max(R(k).S, realmin);
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE FIELDS NO PASS IN THIS CHAIN HAS EVER PRINTED (all res_carry = ''none'', SHIPPED)\n\n');
frep('  %-11s %9s %6s %6s %12s %12s %12s %-20s %6s\n', 'leg','tolrel','ok','iter', ...
     'dynatol.f','absres (inf)','relres','worst-rel equation','@Q');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-11s %9.2e %6s %6d %12.3e %12.3e %12.3e %-20s %6d\n', R(k).name, R(k).tolrel, ...
             string(R(k).ok), R(k).iter, R(k).tolf, R(k).absres, R(k).relres, R(k).releq, R(k).relper);
    else
        frep('  %-11s %9.2e   ERRORED — %s\n', R(k).name, R(k).tolrel, R(k).err);
    end
end
frep('\n  The SEED (pf_solve_ramp, no termPE) beside it — reported, never asserted on:\n');
for k = 1:NL
    if isempty(R(k).err)
        frep('    %-11s seed ok %-5s relres %.3e\n', R(k).name, string(R(k).sok), R(k).srelres);
    end
end

frep('\n§2 THE SCALE DISPARITY — §1.-95 clause (6)''s named debt, measured\n');
frep('  A solve that stops AT its wall leaves, on equation e, relres = tolrel * (max|endo| / S_e).\n');
frep('  §1.-95 measured that ratio at ~87 at 2T = 400 and did not fix it.\n\n');
frep('  %-11s %12s %12s %12s %12s %12s\n', 'leg','max|endo|','S(worst eq)','ratio','PERMITTED', 'ACHIEVED');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-11s %12.3e %12.3e %12.3e %12.3e %12.3e\n', R(k).name, R(k).emax, R(k).S, ...
             R(k).ratio, R(k).permit, R(k).relres);
    end
end
frep('\n  PERMITTED = dynatol.f / S(worst eq) — the relative residual the STOPPING rule allows on\n');
frep('  that equation. ACHIEVED = what the solve actually left. ACHIEVED << PERMITTED means Newton\n');
frep('  overshot its wall (quadratic convergence); ACHIEVED ~ PERMITTED means the wall bound it.\n');

frep('\n§3 THE FIXED-POINT CONTRACTION — pf_solve_fp''s own sequence, never reported before\n');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-11s %d iterations, last %.3e (tol %.0e) : %s\n', R(k).name, R(k).fpn, ...
             R(k).fpend, FP_TOL, ternary(R(k).fpend < FP_TOL, 'CONVERGED', 'DID NOT CONVERGE'));
        frep('    ');
        for q = 1:min(numel(R(k).fp), 12), frep('%.3g  ', R(k).fp(q)); end
        if numel(R(k).fp) > 12, frep('... %.3g', R(k).fp(end)); end
        frep('\n');
    end
end

frep('\n§4 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P10.md, stated before this ran)\n');
D4 = R(1); T4 = R(2); D5 = R(3); T5 = R(4);
pV0 = isempty(D5.err) && D5.relres >= 4.3e-07 && D5.relres <= 1.7e-06 && ...
      strcmp(D5.releq,'PE_MCE_AU_W') && D5.relper == 520;
frep('  P-V0  REPRODUCTION — 520/default relres in [4.3e-07, 1.7e-06] with worst PE_MCE_AU_W @Q520:\n');
frep('        %.3e, %s @Q%d : %s\n', D5.relres, D5.releq, D5.relper, string(pV0));
pV1 = isempty(D5.err) && D5.ok && D5.iter < 50;
frep('  P-V1  Newton CONVERGED by its own rule at 520 — ok true and iter < 50 (maxit 200):\n');
frep('        ok %s, iter %d : %s   [rules out reading (a), a stall]\n', string(D5.ok), D5.iter, string(pV1));
pV2 = isempty(D5.err) && D5.absres <= D5.tolf;
frep('  P-V2  the INF-NORM test was SATISFIED — absres <= dynatol.f at 520: %.3e <= %.3e : %s\n', ...
     D5.absres, D5.tolf, string(pV2));
frep('        [rules out reading (b), the residual exceeding what the stopping rule permits]\n');
pV3a = isempty(D5.err) && D5.ratio >= 3e5 && D5.ratio <= 3e6;
pV3b = isempty(D5.err) && D5.permit > 0 && abs(log10(D5.permit / max(D5.relres,realmin))) < 1;
pV3 = pV3a && pV3b;
frep('  P-V3  ⭑ THE MECHANISM IS THE SCALE DISPARITY:\n');
frep('        max|endo| / S(worst) at 520 in [3e5, 3e6] (point implication 8.6e5, vs §1.-95''s ~87\n');
frep('        at 2T = 400): %.3e : %s\n', D5.ratio, string(pV3a));
frep('        and PERMITTED within a factor of 10 of ACHIEVED: %.3e vs %.3e : %s\n', ...
     D5.permit, D5.relres, string(pV3b));
if isempty(D4.err), frep('        (2T = 400''s own ratio, for the comparison: %.3e)\n', D4.ratio); end
pV4 = isempty(T5.err) && isempty(D5.err) && (D5.relres/max(T5.relres,realmin)) < 10 && T5.relres > 1e-10;
frep('  P-V4  THE KNOB CANNOT PAY IT — tightening tolrel to §1.-94''s measured floor 2.66e-13 (a\n');
frep('        3.76x tighten) improves relres by < 10x AND leaves it above the 1e-10 wall:\n');
if isempty(T5.err)
    frep('        %.3e -> %.3e (%.2fx), still above 1e-10 = %s : %s\n', D5.relres, T5.relres, ...
         D5.relres/max(T5.relres,realmin), string(T5.relres > 1e-10), string(pV4));
else
    frep('        UNMEASURED — the 520/tight leg ERRORED (rule clause 8, recorded UNMEASURED not false)\n');
end
pV5 = isempty(T4.err) && isempty(D4.err) && abs(log10(max(T4.relres,realmin)/max(D4.relres,realmin))) < 1;
frep('  P-V5  NEGATIVE CONTROL — at 2T = 400 the same tightening leaves relres within 10x of\n');
if isempty(T4.err)
    frep('        6.621e-16 (Newton overshoots its wall there by ~7 orders): %.3e -> %.3e : %s\n', ...
         D4.relres, T4.relres, string(pV5));
else
    frep('        UNMEASURED — the 400/tight leg ERRORED (rule clause 8)\n');
end
pV6 = true;
for k = 1:NL, if isempty(R(k).err), pV6 = pV6 && isfinite(R(k).fpend) && R(k).fpend < FP_TOL; end, end
frep('  P-V6  the FIXED POINT is not the cause — d.fp(end) < %.0e in every leg that solved: %s\n', FP_TOL, string(pV6));
frep('        [rules out reading (c)]\n');

frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_P10.md), applied\n');
errlegs = {}; for k = 1:NL, if ~isempty(R(k).err), errlegs{end+1} = R(k).name; end, end %#ok<SAGROW>
if ~isempty(errlegs)
    frep('  ⚠ clause 8, LEG FAILURE — these legs ERRORED and are NOT described as values: %s.\n', strjoin(errlegs, ', '));
    frep('    (This list has a leg-failure clause because PASS 9''s did not — §1.-110.)\n');
end
if ~pV0
    verdict = 'VOID — 520/default did not reproduce PASS 9';
    frep('  clause 7. Nothing is concluded, and the discrepancy with PASS 9 is itself the finding.\n');
elseif ~pV1
    verdict = 'NEWTON DID NOT CONVERGE AT 520 — a stall, not a stopping-rule artefact';
    frep('  clause 1: ok %s, iter %d. The object is why Newton stalls at 520; everything else void.\n', ...
         string(D5.ok), D5.iter);
elseif ~pV2
    verdict = 'STATUS AND ARITHMETIC DISAGREE — no verdict; the object is the harness';
    frep('  clause 4: Newton reports converged, yet absres %.3e EXCEEDS its own wall %.3e. Report\n', D5.absres, D5.tolf);
    frep('  both; NO verdict taken; the object is the harness, not the model.\n');
elseif ~pV5 && isempty(T4.err)
    verdict = 'INSTRUMENT NOT CLEAN — the knob moved the 2T = 400 control';
    frep('  clause 6: the tolrel knob moved the control (%.3e -> %.3e), so it is measuring itself.\n', D4.relres, T4.relres);
    frep('  NO verdict on clauses 2, 3 or 5.\n');
elseif ~pV3
    verdict = 'NOT THE SCALE DISPARITY — the object is the terminal condition''s FORM';
    frep('  clause 5: the residual is larger than the stopping rule explains (ratio %.3e, permitted\n', D5.ratio);
    frep('  %.3e vs achieved %.3e). The object is the terminal condition''s FORM for a PV auxiliary\n', D5.permit, D5.relres);
    frep('  at the truncation point — reading (b) after all.\n');
elseif isempty(T5.err) && ~pV4
    verdict = 'PAYABLE BY THE KNOB — tightening the stopping rule reaches the wall at 520';
    frep('  clause 3: tightening tolrel to 2.66e-13 takes relres %.3e -> %.3e. ⚠ A FINDING, NOT A\n', D5.relres, T5.relres);
    frep('  LICENCE: pf_solve_auspac''s own header states a tightened value must apply to EVERY leg,\n');
    frep('  control and shipped alike — a stopping rule tightened for one configuration is exactly\n');
    frep('  the tuning opt.tolrel exists to avoid. Its own re-pinning pass, not this one.\n');
elseif isempty(T5.err)
    verdict = 'THE PER-EQUATION STOPPING-RULE DEBT (§1.-95), NOW BINDING';
    frep('  clause 2: Newton converged (iter %d) inside its own inf-norm wall (%.3e <= %.3e), and the\n', ...
         D5.iter, D5.absres, D5.tolf);
    frep('  relative residual it leaves is what a SINGLE INF-NORM SCALAR permits on an equation whose\n');
    frep('  scale is %.3e against a path max of %.3e — a ratio of %.3e, against §1.-95''s ~87 at\n', D5.S, D5.emax, D5.ratio);
    frep('  2T = 400. Tightening to the measured floor buys %.2fx and leaves %.3e, still above 1e-10.\n', ...
         D5.relres/max(T5.relres,realmin), T5.relres);
    frep('  ⇒ THE Q520 WALL FAILURE IS A HARNESS DEBT, NOT A TERMINAL-CONDITION FORM PROBLEM AND NOT\n');
    frep('  THE RESIDUAL CONVENTION. §1.-95''s "the principled answer is a PER-EQUATION stopping rule\n');
    frep('  and options_.dynatol.f cannot express one" is CONFIRMED and now BINDING.\n');
    frep('  ⚠ NAMED, NOT FIXED HERE: a per-equation stopping rule replaces the convergence test of\n');
    frep('  EVERY PF solve in AUSPAC. That is a WALL CHANGE — it needs its own pre-registration, a\n');
    frep('  visibly-failing negative control, application to every leg, and the shipped numbers\n');
    frep('  re-published. Nothing here proposes a form for one.\n');
else
    verdict = 'INCOMPLETE — the 520/tight leg ERRORED, so clauses 2 and 3 cannot be separated';
    frep('  clause 8 with clause 2/3 unseparated: P-V0/1/2/3 hold, so the mechanism is the scale\n');
    frep('  disparity, but whether the knob pays it is UNMEASURED. No verdict between 2 and 3.\n');
end

frep('\n§6 ⚠ WHAT THIS PASS DID NOT DO\n');
frep('  - It did NOT widen the 1e-10 correctness wall. That is a gate wall, not a comparator, and a\n');
frep('    pass that ends by loosening the number it failed is the move the hard rules forbid.\n');
frep('  - It did NOT move any default. opt.tolrel was used at its documented purpose in two legs\n');
frep('    and TOL_REL is untouched.\n');
frep('  - It ran the SHIPPED convention throughout (res_carry = ''none''), so nothing here bears on\n');
frep('    the ⛔ coupled convention/WALL-T7 ruling reserved for the principal.\n');
frep('  - ONE baseline per horizon, no shock. LEG B and LEG C are not re-run.\n');
frep('  - 2T = 520 is the ruled coarse T_valid. Nothing here tests beyond it, and the demand-share\n');
frep('    validity of the projection there is a SEPARATE question from its PF solvability.\n');

frep('\nPF Q520 WALL PROBE (PASS 10): %s\n', verdict);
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
