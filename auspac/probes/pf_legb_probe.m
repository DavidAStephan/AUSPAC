% pf_legb_probe — PASS 15 (rule DECISION_RULE_P15.md, PRE-REGISTERED). LEG B: THREE CANDIDATE
% MECHANISMS, SEPARATED IN ONE RUN.
%
% ⚠ A SEVENTH SUCCESSOR, AND DELIBERATELY NOT pf_legb_tol_probe.m — that is §1.-107 PASS 5's device,
% whose verdict was RECORDED AND NOT ACCEPTED because it omitted termPE = PESTAR from LEG B's real
% call and so never reproduced the failure. This probe makes the real call.
%
% WHAT LEG B IS. pf_phase2_probe's LEG B is pf_solve_ramp(T = 200, a, fullb) with
% fullb = struct('tolmode','relative','auxinit',true,'termPE',PESTAR), and PESTAR is derived ONCE
% from the 2T = 400 fixed point and HELD FIXED EVERYWHERE (pf_exhibit_setup). §1.-107 measured it at
% 5.153e-10 against the 1e-10 wall under res_carry='hosts' — THE ACTUAL KILL, while the no-shock
% fixed point read 6.945e-11 and PASSED.
%
% ⚠⚠ WHAT TODAY'S SHIPPED REPORT SAYS, AND IT IS WHY P-AA1 IS NOT A COIN-FLIP: under 'none' LEG B
% reads 4.381e-16 with absres 3.638e-12 against a wall of 2.597e-09 — THREE ORDERS INSIDE. The wall
% is NOT binding at T = 200, and §1.-111's stopping-rule mechanism required absres ~ tolf.
%
% THE THREE MECHANISMS AND THE LEGS THAT SEPARATE THEM:
%   (i)   THE STOPPING RULE (the §1.-111/-112 class) -> leg B, tolrel 1e-12 -> 1e-13.
%   (ii)  AN INHERITED PESTAR ERROR (§1.-110 attributed §1.-108's LEG C to the terminal condition's
%         VALUE) -> leg C, PESTAR from 2T = 520 instead of 400.
%   (iii) THE IMPOSITION ITSELF. pf_solve_fp's own header: the terminal condition "is PER RUN, NOT
%         PER MODEL... Imposing the no-shock baseline's PE* on the shocked run imposes the
%         truncation error rather than measuring it." Yet pf_exhibit_setup derives PESTAR ONCE at 2T
%         and holds it fixed. Under 'hosts' the carried residuals change each host's drift g, so the
%         PE* consistent with a carried path AT T = 200 need not be the one derived at 2T = 400.
%         -> leg D, LEG B against ITS OWN fixed point at T = 200.
%
% ⚠ Leg A needs an EXPLICIT tolrel = 1e-12 override: §1.-112 moved the default, so reproducing a
% §1.-107 record now requires pinning the option that has since changed — §1.-107's own lesson
% ("PINNING IS NOT A ONE-TIME ACT") applied to §1.-107 itself.
%
% DIAGNOSE ONLY. No default moved (res_carry and tolrel are used at their documented purposes), the
% 1e-10 wall untouched, no battery re-run, nothing adopted. CWD = auspac/model/, called BY NAME.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_legb_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_legb_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF LEG B PROBE (PASS 15; rule DECISION_RULE_P15.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10; FLOOR = 1e-14;
REF_A = 5.153e-10;      % §1.-107's measured LEG B under 'hosts' at TOL_REL = 1e-12
REF_E = 4.381e-16;      % today's shipped 'none' LEG B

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

% ---- build one `a` per (convention, horizon) needed -------------------------------------
NEED = {'hosts',HOSTS,400; 'hosts',HOSTS,520; 'hosts',HOSTS,200; 'none',NONE,400; 'none',NONE,200};
AM = containers.Map();
for q = 1:size(NEED,1)
    key = sprintf('%s@%d', NEED{q,1}, NEED{q,3}); Tn = NEED{q,3};
    [ik, ivk, exk, lk] = auspac_baseline(Tn, NEED{q,2});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(Tn, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    AM(key) = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

mkA = @(key) pf_map_auspac(enames, xnames, AM(key).init, AM(key).last, AM(key).B, AM(key).X, ...
                         AM(key).ishk, shock);

% ---- derive the PESTARs, each at its own horizon and convention -------------------------
PS = containers.Map(); PSinfo = containers.Map();
for spec = {{'hosts',400}, {'hosts',520}, {'none',400}}
    cv = spec{1}{1}; Tn = spec{1}{2}; key = sprintf('%s@%d', cv, Tn);
    try
        aa = mkA(key);
        [ooS, dS] = pf_solve_ramp(Tn, aa, struct('tolmode','relative','auxinit',true));
        o = struct('tolmode','relative','auxinit',true,'guess',ooS.endo_simul);
        [~, dF] = pf_solve_fp(Tn, aa, o, binfo, FP_TOL, FP_MAX);
        PS(key) = dF.termPE;
        PSinfo(key) = struct('seed',dS.relres,'fp',dF.relres,'ok',dF.ok,'err','');
    catch ME
        PSinfo(key) = struct('seed',NaN,'fp',NaN,'ok',false,'err',ME.message);
    end
end

frep('§1 THE TERMINAL CONDITIONS, each derived at its OWN horizon and convention\n');
frep('  %-12s %12s %12s %6s\n', 'PESTAR from','seed relres','fp relres','ok');
kk = PSinfo.keys;
for q = 1:numel(kk)
    v = PSinfo(kk{q});
    if isempty(v.err)
        frep('  %-12s %12.3e %12.3e %6s\n', kk{q}, v.seed, v.fp, string(v.ok));
    else
        frep('  %-12s   ERRORED — %s\n', kk{q}, v.err);
    end
end

% ---- the five LEG B legs ----------------------------------------------------------------
LEG = {'A hosts/1e-12', 'hosts@200', 1e-12, 'hosts@400'; ...
       'B hosts/1e-13', 'hosts@200', 1e-13, 'hosts@400'; ...
       'C hosts/520PE', 'hosts@200', 1e-13, 'hosts@520'; ...
       'D hosts/ownFP', 'hosts@200', 1e-13, 'OWN'; ...
       'E none  (ctrl)','none@200',  1e-13, 'none@400'};
NL = size(LEG,1);
R = repmat(struct('name','','ok',false,'iter',NaN,'tolf',NaN,'absres',NaN,'relres',NaN, ...
                  'releq','','relper',0,'src','','err',''), NL, 1);
for k = 1:NL
    R(k).name = LEG{k,1}; R(k).src = LEG{k,4};
    try
        aa = mkA(LEG{k,2});
        o = struct('tolmode','relative','auxinit',true,'tolrel',LEG{k,3});
        if strcmp(LEG{k,4}, 'OWN')
            [ooS, dS] = pf_solve_ramp(T, aa, o);
            assert(isfinite(dS.relres), 'the seed for the own-FP leg diverged');
            o2 = o; o2.guess = ooS.endo_simul;
            [~, d] = pf_solve_fp(T, aa, o2, binfo, FP_TOL, FP_MAX);
        else
            if ~PS.isKey(LEG{k,4}), error('PESTAR %s was not derived', LEG{k,4}); end
            o.termPE = PS(LEG{k,4});
            [~, d] = pf_solve_ramp(T, aa, o);
        end
        R(k).ok = d.ok; R(k).iter = d.iter; R(k).tolf = d.tolf;
        R(k).absres = d.absres; R(k).relres = d.relres;
        R(k).releq = d.releq; R(k).relper = d.relper;
    catch ME
        R(k).err = ME.message;
    end
end

frep('\n§2 LEG B AT T = %d — five legs, and the FIELDS NO PASS HAS EVER PRINTED FOR IT\n\n', T);
frep('  %-15s %-11s %6s %6s %12s %12s %12s %-18s %6s %8s\n', 'leg','termPE from','ok','iter', ...
     'dynatol.f','absres','relres','worst-rel equation','@Q','vs wall');
for k = 1:NL
    if isempty(R(k).err)
        frep('  %-15s %-11s %6s %6d %12.3e %12.3e %12.3e %-18s %6d %8s\n', R(k).name, R(k).src, ...
             string(R(k).ok), R(k).iter, R(k).tolf, R(k).absres, R(k).relres, R(k).releq, ...
             R(k).relper, ternary(R(k).ok && R(k).relres < RELWALL, 'PASS', 'fail'));
    else
        frep('  %-15s %-11s   ERRORED / MEASURED-NONSOLVE — %s\n', R(k).name, R(k).src, R(k).err);
    end
end
frep('\n  absres/dynatol.f — near 1 means the WALL bound the iteration (the §1.-111 stopping-rule\n');
frep('  class); far below 1 means Newton overshot it and landed at its own floor:\n');
for k = 1:NL
    if isempty(R(k).err)
        frep('    %-15s %.3e\n', R(k).name, R(k).absres / max(R(k).tolf, realmin));
    end
end

frep('\n§3 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P15.md, stated before this ran)\n');
A = R(1); B = R(2); C = R(3); D = R(4); E = R(5);
pA0 = isempty(A.err) && isfinite(A.relres) && abs(log10(max(A.relres,realmin)/REF_A)) < log10(2) ...
      && ~(A.ok && A.relres < RELWALL);
frep('  P-AA0 REPRODUCTION — leg A reads §1.-107''s 5.153e-10 within a factor of 2 AND fails the\n');
frep('        1e-10 wall (⚠ needs the EXPLICIT tolrel = 1e-12: §1.-112 moved the default, so\n');
frep('        reproducing a §1.-107 record means pinning the option that has since changed —\n');
frep('        §1.-107''s own lesson applied to itself): %.3e : %s\n', A.relres, string(pA0));
pA1 = isempty(B.err) && ~(B.ok && B.relres < RELWALL);
frep('  P-AA1 the TOLERANCE alone does NOT fix it — leg B stays >= 1e-10 (under ''none'' LEG B''s\n');
frep('        absres sits three orders inside its wall, so the wall is not binding at T = 200):\n');
frep('        %.3e : %s\n', B.relres, string(pA1));
pA2 = isempty(C.err) && ~(C.ok && C.relres < RELWALL);
frep('  P-AA2 a LONGER-HORIZON PESTAR does not fix it either — leg C stays >= 1e-10 (§1.-113\n');
frep('        measured the boundary wedge horizon-INVARIANT, so PE* at 400 and 520 differ\n');
frep('        negligibly): %.3e : %s\n', C.relres, string(pA2));
pA3 = isempty(D.err) && D.ok && D.relres < FLOOR;
frep('  P-AA3 ⭑ THE ONE PREDICTED TO CLEAR — leg D, LEG B against ITS OWN fixed point at T = 200,\n');
frep('        clears the wall AND sits at the floor (< 1e-14): %.3e : %s\n', D.relres, string(pA3));
pA4 = isempty(A.err) && isfinite(A.absres) && isfinite(A.tolf) && (A.absres / max(A.tolf,realmin)) < 0.1;
frep('  P-AA4 leg A''s absres is at least an ORDER INSIDE its wall — Newton was NOT at the wall,\n');
frep('        so this is not the §1.-111 stopping-rule class: %.3e vs %.3e (ratio %.3e) : %s\n', ...
     A.absres, A.tolf, A.absres/max(A.tolf,realmin), string(pA4));
pA5 = isempty(E.err) && E.ok && E.relres < FLOOR;
frep('  P-AA5 CONTROL — leg E (shipped ''none'') at the floor, cf. the shipped report''s %.3e:\n', REF_E);
frep('        %.3e : %s\n', E.relres, string(pA5));

frep('\n§4 THE PRE-REGISTERED RULE (DECISION_RULE_P15.md), applied\n');
errl = {};
for k = 1:NL, if ~isempty(R(k).err), errl{end+1} = R(k).name; end, end %#ok<SAGROW>
if ~isempty(errl)
    frep('  ⚠ clause 7 — ERRORED or MEASURED-NONSOLVE, never described as values: %s\n', strjoin(errl, ', '));
end
Bclears = isempty(B.err) && B.ok && B.relres < RELWALL;
Cclears = isempty(C.err) && C.ok && C.relres < RELWALL;
Dclears = isempty(D.err) && D.ok && D.relres < RELWALL;
if ~pA0
    verdict = 'VOID — leg A did not reproduce §1.-107''s LEG B under the old tolerance';
    frep('  clause 5. ⚠ And if leg A no longer reads 5.153e-10 under tolrel = 1e-12, the §1.-107\n');
    frep('  RECORD itself needs restating — that takes precedence over this pass''s question.\n');
elseif ~pA5
    verdict = 'INSTRUMENT NOT CLEAN — the shipped control is not at the floor';
    frep('  clause 6: leg E reads %.3e where the shipped report reads %.3e. No verdict on 1-4.\n', E.relres, REF_E);
elseif Bclears
    verdict = 'STOPPING RULE AFTER ALL — §1.-112''s re-pin already cleared LEG B';
    frep('  clause 2: leg B clears at %.3e. §1.-107''s kill is VOID ON THE CURRENT HARNESS, and the\n', B.relres);
    frep('  convention''s last PF objection would be gone. ⚠⚠ THAT IS A LARGE CLAIM AND THIS PASS\n');
    frep('  DOES NOT ESTABLISH IT: it needs the full convention battery, which is ADOPTION\n');
    frep('  territory and the ⛔ principal''s. P-AA1 is REFUTED and recorded as such.\n');
elseif Dclears && ~Bclears
    verdict = 'THE IMPOSED PESTAR IS THE COST — a harness design cost, not the convention''s';
    frep('  clause 1: leg D (own fixed point at T = 200) reads %.3e while leg B (imposed PESTAR\n', D.relres);
    frep('  from 2T = 400) reads %.3e. LEG B fails because pf_exhibit_setup holds ONE PESTAR fixed\n', B.relres);
    frep('  across horizons and conventions, against pf_solve_fp''s OWN documented per-run doctrine\n');
    frep('  ("PER RUN, NOT PER MODEL... imposing the no-shock baseline''s PE* imposes the truncation\n');
    frep('  error rather than measuring it"). Under ''none'' the mismatch costs nothing measurable;\n');
    frep('  under ''hosts'' the carried residuals move each host''s drift g and it becomes the residual.\n');
    frep('  ⚠ A FINDING AND A RECOMMENDATION, NOT A CHANGE: deriving PESTAR per run alters EVERY PF\n');
    frep('  exhibit in AUSPAC — a re-pinning pass with rule N''s kill clauses ⚠ RESTATED for its\n');
    frep('  kind, never imported (§1.-112).\n');
elseif Cclears && ~Bclears && ~Dclears
    verdict = 'THE HORIZON IS THE OBJECT FOR LEG B TOO — P-AA2 refuted';
    frep('  clause 3: leg C clears at %.3e on a PESTAR derived at 2T = 520 while legs B and D do\n', C.relres);
    frep('  not. P-AA2 is REFUTED and the terminal condition''s VALUE is the lever after all.\n');
else
    verdict = 'REAL CONDITIONING COST AT T = 200 — all three remedies refuted';
    frep('  clause 4: none of legs B, C, D clears (%.3e / %.3e / %.3e). The convention''s PF\n', ...
         B.relres, C.relres, D.relres);
    frep('  objection STANDS, now isolated to LEG B with all three candidate remedies refuted by\n');
    frep('  measurement rather than by argument.\n');
end

frep('\n§5 ⚠ WHAT THIS PASS DID NOT DO\n');
frep('  - No default moved: res_carry and TOL_REL are untouched, and the ''hosts'' / 1e-12 legs use\n');
frep('    opt.res_carry / opt.tolrel at their documented purposes.\n');
frep('  - The 1e-10 correctness wall is UNCHANGED and no clause widens it.\n');
frep('  - LEG B ONLY, at T = 200, no-shock. LEG C, the ladder and the shock exhibits are NOT re-run,\n');
frep('    so nothing here says what a remedy would do to the published IRFs.\n');
frep('  - Nothing here adopts a convention: the ⛔ DECISION_RULE_H.md clause 1 ruling stays with\n');
frep('    the principal.\n');

frep('\nPF LEG B PROBE (PASS 15): %s\n', verdict);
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
