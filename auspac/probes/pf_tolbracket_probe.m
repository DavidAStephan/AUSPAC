% pf_tolbracket_probe — PASS 12 (rule DECISION_RULE_P12.md, PRE-REGISTERED). BRACKET THE STOPPING
% RULE, AND PICK THE VALUE BY A RULE FIXED BEFORE THE RUN.
%
% ⚠ A FIFTH SUCCESSOR. PASSES 6-11's probes and reports are all left untouched.
%
% WHY A BRACKET. PASS 11 measured tolrel = 1e-14 CLEARING the 1e-10 wall at BOTH horizons (400:
% 4.926e-16; 520: 6.612e-16) and 1e-16 DIVERGING at both. Two values are not a bracket: 1e-13 and
% 1e-15 are untested, and the adoption question is not "does a value exist" but HOW MUCH MARGIN the
% adopted value has from the divergence boundary — the battery has legs this pass does not run, at
% other horizons and other scales, each with its own reachable floor.
%
% ⭑ THE SELECTION RULE IS FIXED BEFORE THE RUN (§1.-106: pick the parameter by a rule fixed BEFORE
% the run). t_div = the LARGEST tested tolrel that DIVERGES at either horizon. A value CLEARS iff
% ok is true AND relres < 1e-10 at BOTH 2T = 400 and 2T = 520. Then:
%
%     ADOPT THE LOOSEST TESTED VALUE THAT CLEARS, PROVIDED IT SITS AT LEAST TWO ORDERS ABOVE t_div.
%     IF NO CLEARING VALUE HAS TWO ORDERS OF MARGIN, ADOPT NOTHING.
%
% LOOSEST-not-tightest because dynatol.f is a STOPPING rule and correctness is d.relres against the
% unchanged 1e-10 wall: once correctness is met everywhere, a LOOSER stopping rule is strictly safer
% — further from the non-convergence boundary on the legs this pass does not run. TWO orders because
% one order is the resolution of the sweep itself, and a margin equal to the measurement grid is not
% a margin; it is a stated safety factor in the sense TOL_ULP and TOL_REL are.
%
% ⚠⚠ SELECTION IS NOT ADOPTION. Nothing is flipped here. TOL_REL is untouched; PASS 13 must flip it,
% run the battery and diff-read under rule P12's RESTATED kill clauses — restated because rule N's
% clause 6 (pinned staged-attribution rows bit-identical) CANNOT import to a tolerance change: those
% rows are DEFINED by the tolerance mode, so the pin is EXPECTED to move and clause 6 would auto-kill
% any change to it. That would be the §1.-111 error (a predicate carried in from another
% configuration) for the fourth time.
%
% ⚠ A DIVERGED RAMP IS A MEASUREMENT — it sets t_div and is the whole point of the pass. An ERRORED
% leg is neither, and is never described as a value. CWD = auspac/model/, called BY NAME.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_tolbracket_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_tolbracket_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF TOLREL BRACKET PROBE (PASS 12; rule DECISION_RULE_P12.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10; MARGIN = 100;   % two orders, stated above
REPRO_520_14 = 6.612e-16;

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
LEG = {'400 @1e-13', 400, 1e-13; '520 @1e-13', 520, 1e-13; ...
       '400 @1e-15', 400, 1e-15; '520 @1e-15', 520, 1e-15; ...
       '520 @1e-14', 520, 1e-14};                       % the reproduction leg
NL = size(LEG,1);

BASE = containers.Map('KeyType','double','ValueType','any');
for Tn = [400 520]
    [ik, ivk, exk, lk] = auspac_baseline(Tn, NONE);
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(Tn, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    BASE(Tn) = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

R = repmat(struct('name','','Tn',0,'tolrel',NaN,'ok',false,'iter',NaN,'tolf',NaN,'absres',NaN, ...
                  'relres',NaN,'releq','','relper',0,'srelres',NaN,'rampfail',NaN, ...
                  'diverged',false,'err',''), NL, 1);
for k = 1:NL
    R(k).name = LEG{k,1}; Tn = LEG{k,2}; R(k).Tn = Tn; R(k).tolrel = LEG{k,3};
    try
        A = BASE(Tn);
        a = pf_map_auspac(enames, xnames, A.init, A.last, A.B, A.X, A.ishk, shock);
        sopt = struct('tolmode','relative','auxinit',true,'tolrel',LEG{k,3});
        [ooP, dP] = pf_solve_ramp(Tn, a, sopt);
        R(k).srelres = dP.relres;
        if isfield(dP,'rampfail'), R(k).rampfail = dP.rampfail; end
        if ~isfinite(dP.relres)          % §1.-111: a diverged ramp is the measurement
            R(k).diverged = true; continue
        end
        fopt = sopt; fopt.guess = ooP.endo_simul;
        [ooFP, d] = pf_solve_fp(Tn, a, fopt, binfo, FP_TOL, FP_MAX);
        R(k).ok = d.ok; R(k).iter = d.iter; R(k).tolf = d.tolf;
        R(k).absres = d.absres; R(k).relres = d.relres;
        R(k).releq = d.releq; R(k).relper = d.relper;
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE BRACKET — new legs (shipped res_carry = ''none''). Wall on relres is 1e-10, UNCHANGED.\n\n');
frep('  %-12s %6s %6s %12s %12s %12s %-20s %6s %8s\n', 'leg','ok','iter','dynatol.f', ...
     'absres','relres','worst-rel equation','@Q','vs wall');
for k = 1:NL
    if isempty(R(k).err) && ~R(k).diverged
        frep('  %-12s %6s %6d %12.3e %12.3e %12.3e %-20s %6d %8s\n', R(k).name, string(R(k).ok), ...
             R(k).iter, R(k).tolf, R(k).absres, R(k).relres, R(k).releq, R(k).relper, ...
             ternary(R(k).ok && R(k).relres < RELWALL, 'PASS', 'fail'));
    elseif R(k).diverged
        frep('  %-12s   RAMP DIVERGED at rung T = %d — a MEASUREMENT (it sets t_div), not a failure\n', ...
             R(k).name, R(k).rampfail);
    else
        frep('  %-12s   ERRORED — %s\n', R(k).name, R(k).err);
    end
end

frep('\n§2 THE FULL LADDER — PASS 11''s values carried in as LITERALS, this pass''s measured\n');
frep('  tolrel     2T=400                 2T=520                 source\n');
frep('  1e-12      6.621e-16 PASS         8.622e-07 fail         PASS 11 (literal)\n');
LAD = [1e-13 1e-14 1e-15];
for tl = LAD
    i4 = find([R.Tn]==400 & [R.tolrel]==tl, 1); i5 = find([R.Tn]==520 & [R.tolrel]==tl, 1);
    frep('  %-10.0e %-22s %-22s %s\n', tl, legstr(R, i4, RELWALL, '4.926e-16 PASS  (P11 lit.)'), ...
         legstr(R, i5, RELWALL, ''), ternary(tl==1e-14, 'PASS 11 / repro here', 'PASS 12'));
end
frep('  1e-16      diverges               diverges               PASS 11 (literal)\n');

% ---- the selection rule, applied exactly as written --------------------------------------
CAND = [1e-13 1e-14 1e-15];
clears = false(size(CAND)); divg = false(size(CAND));
for q = 1:numel(CAND)
    tl = CAND(q);
    if tl == 1e-14
        i5 = find([R.Tn]==520 & [R.tolrel]==tl, 1);
        c4 = true;                                   % PASS 11 literal: 400 @1e-14 = 4.926e-16 PASS
        c5 = isempty(R(i5).err) && ~R(i5).diverged && R(i5).ok && R(i5).relres < RELWALL;
        d4 = false; d5 = R(i5).diverged;
    else
        i4 = find([R.Tn]==400 & [R.tolrel]==tl, 1); i5 = find([R.Tn]==520 & [R.tolrel]==tl, 1);
        c4 = isempty(R(i4).err) && ~R(i4).diverged && R(i4).ok && R(i4).relres < RELWALL;
        c5 = isempty(R(i5).err) && ~R(i5).diverged && R(i5).ok && R(i5).relres < RELWALL;
        d4 = R(i4).diverged; d5 = R(i5).diverged;
    end
    clears(q) = c4 && c5; divg(q) = d4 || d5;
end
t_div = 1e-16;                                        % PASS 11 literal, both horizons
if any(divg), t_div = max([t_div, CAND(divg)]); end
sel = NaN;
for q = 1:numel(CAND)                                 % CAND is ascending-tight, so scan loosest first
    tl = CAND(q);
    if clears(q) && (tl / t_div) >= MARGIN, sel = tl; break; end
end

frep('\n§3 ⭑ THE SELECTION RULE, APPLIED (fixed before the run; DECISION_RULE_P12.md)\n');
frep('  "Adopt the LOOSEST tested value that CLEARS, provided it sits at least TWO ORDERS above\n');
frep('   t_div. If no clearing value has two orders of margin, ADOPT NOTHING."\n\n');
frep('  t_div (largest tested tolrel that DIVERGES at either horizon) = %.0e\n', t_div);
frep('  %-10s %8s %8s %12s %10s\n', 'tolrel','clears?','diverges?','margin/t_div','>= 100?');
for q = 1:numel(CAND)
    frep('  %-10.0e %8s %8s %12.3g %10s\n', CAND(q), string(clears(q)), string(divg(q)), ...
         CAND(q)/t_div, string((CAND(q)/t_div) >= MARGIN));
end
if isfinite(sel)
    frep('\n  ⇒ SELECTED: tolrel = %.0e (loosest clearing value with >= 2 orders of margin).\n', sel);
else
    frep('\n  ⇒ NOTHING SELECTED — no clearing value has two orders of margin.\n');
end

frep('\n§4 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P12.md, stated before this ran)\n');
i5_14 = find([R.Tn]==520 & [R.tolrel]==1e-14, 1);
pX0 = isempty(R(i5_14).err) && ~R(i5_14).diverged && R(i5_14).ok && ...
      abs(log10(R(i5_14).relres/REPRO_520_14)) < log10(2);
frep('  P-X0  REPRODUCTION — 520 @1e-14 returns relres %.3e vs PASS 11''s %.3e (factor 2): %s\n', ...
     R(i5_14).relres, REPRO_520_14, string(pX0));
q13 = find(CAND==1e-13,1); pX1 = clears(q13);
i5_13 = find([R.Tn]==520 & [R.tolrel]==1e-13, 1);
frep('  P-X1  1e-13 CLEARS at both horizons (the 520 failure at 1e-12 sat at 94%% of its wall, so\n');
frep('        one order of tightening should force the next Newton step): %s\n', string(pX1));
if isempty(R(i5_13).err) && ~R(i5_13).diverged
    frep('        520 @1e-13: iter %d, relres %.3e\n', R(i5_13).iter, R(i5_13).relres);
end
q15 = find(CAND==1e-15,1); pX2 = clears(q15);
frep('  P-X2  1e-15 CLEARS at both horizons (PASS 11''s 400 leg reaches 1.07e-16 of max|endo|,\n');
frep('        so 1e-15 is an order above the demonstrated floor): %s\n', string(pX2));
pX3 = isfinite(sel) && sel == 1e-13;
frep('  P-X3  the SELECTED value is 1e-13 (loosest clearing, margin 1e3): %s : %s\n', ...
     ternary(isfinite(sel), sprintf('%.0e', sel), 'none'), string(pX3));

frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_P12.md), applied\n');
errlegs = {};
for k = 1:NL, if ~isempty(R(k).err), errlegs{end+1} = R(k).name; end, end %#ok<SAGROW>
if ~isempty(errlegs)
    frep('  ⚠ clause 4, LEG FAILURE — ERRORED and NOT described as values: %s\n', strjoin(errlegs, ', '));
end
if ~pX0
    verdict = 'VOID — the harness no longer reproduces PASS 11''s 520 @1e-14';
    frep('  clause 3. The bracket cannot be measured against a record that no longer holds.\n');
elseif isfinite(sel)
    verdict = sprintf('SELECTED tolrel = %.0e — margin %.0fx above t_div = %.0e', sel, sel/t_div, t_div);
    frep('  clause 1: a value is selected. ⚠⚠ SELECTION IS NOT ADOPTION — nothing is flipped here.\n');
    frep('  PASS 13 must flip TOL_REL to %.0e, run the battery and DIFF-READ against the shipped\n', sel);
    frep('  record under rule P12''s RESTATED kill clauses (N''s 1,2,3,4,5,7 unchanged; N''s 6\n');
    frep('  restated as PF phase-2 LEG C within 5%% of pre-flip, because the staged-attribution rows\n');
    frep('  are DEFINED by the tolerance mode and would auto-kill; plus new clause 8, the shipped\n');
    frep('  exhibits'' economics inside pf_monetary_irf''s 1e-2 relative walls).\n');
else
    verdict = 'ADOPT NOTHING — the usable window is narrower than the stated safety factor';
    frep('  clause 2: no clearing value sits two orders above t_div = %.0e. The window is narrower\n', t_div);
    frep('  than the safety factor requires, and §1.-95''s PER-EQUATION stopping rule is the answer\n');
    frep('  after all — for a MEASURED reason rather than an architectural preference.\n');
end

frep('\n§6 ⚠ WHAT THIS PASS DID NOT DO\n');
frep('  - It did NOT change TOL_REL, flip any default, widen the 1e-10 wall, or re-run the battery.\n');
frep('  - CLEAR ranges over the TWO HORIZONS TESTED, not over the battery. A value that clears here\n');
frep('    is a CANDIDATE, and the battery is what decides it (rule P12 clause 1).\n');
frep('  - No shock; one no-shock baseline per horizon; LEG B and LEG C are not re-run.\n');
frep('  - SHIPPED convention throughout, so nothing here bears on the ⛔ convention/WALL-T7 ruling.\n');

frep('\nPF TOLREL BRACKET PROBE (PASS 12): %s\n', verdict);
fclose(fid); type(report);

% ------------------------------------------------------------------------------------------
function s = legstr(R, i, wall, lit)
if isempty(i), s = lit; return; end
if ~isempty(R(i).err), s = 'ERRORED';
elseif R(i).diverged,  s = 'diverges';
else, s = sprintf('%.3e %s', R(i).relres, tern(R(i).ok && R(i).relres < wall, 'PASS', 'fail'));
end
end

function s = tern(c, a, b)
if c, s = a; else, s = b; end
end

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
