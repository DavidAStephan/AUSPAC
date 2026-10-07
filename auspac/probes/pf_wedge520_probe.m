% pf_wedge520_probe — PASS 14 (rule DECISION_RULE_P14.md, PRE-REGISTERED). DOES A LONGER HORIZON
% CURE THE CARRIED-RESIDUAL WEDGE?
%
% ⚠ A SIXTH SUCCESSOR. PASSES 6-13's probes and reports are all left untouched.
%
% THE QUESTION, AND WHY IT COULD NOT BE ASKED UNTIL NOW. §1.-110 located the convention's PF cost:
% ONE BOUNDARY WEDGE reaching ~250 quarters back, decaying at AUSPAC's own (1-ec)*beta = 0.9584,
% in the wage-price block. Whether a longer horizon fixes it turns on whether the wedge is a FIXED
% BOUNDARY PROPERTY (size set by a per-period inconsistency, so horizon-invariant) or ACCUMULATES
% with T. PASS 9 pre-registered that test and COULD NOT RUN IT: at 2T = 520 the 'hosts' seed missed
% the wall at 9.514e-10 and the SHIPPED control itself read 8.622e-07. §1.-112's TOL_REL re-pin
% (1e-12 -> 1e-13) removed both obstacles.
%
% ⭑ PASS 9's PREDICTIONS ARE RE-STATED VERBATIM WITH THEIR ORIGINAL BANDS. P-U1/2/3 were written
% BEFORE any 2T = 520 'hosts' data existed and were recorded UNMEASURED. They are scored here
% EXACTLY AS WRITTEN — not re-derived from anything learned since. That is the point of having
% pre-registered them.
%
% ⚠⚠ P-Z0(b) IS A REAL CONTROL, NOT A FORMALITY: if the 400 'hosts' wedge SHRINKS under the tighter
% stopping rule, §1.-110's wedge finding was itself partly a stopping-rule artefact and must be
% RESTATED — a bigger finding than this pass's own question, and rule clause 5 gives it precedence.
% It is predicted to hold because PASS 8's worst |R| there was 2.934e-10 against a wall of ~1.09e-06,
% FOUR ORDERS INSIDE, so the wall was not binding on that leg.
%
% RUN AT THE SHIPPED DEFAULTS — no per-leg tolrel override. The §1.-112 flip must be shown working
% IN SITU, not through an override. CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_wedge520_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_wedge520_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF WEDGE-AT-520 PROBE (PASS 14; rule DECISION_RULE_P14.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10; BAND = 20; WFIX = 400;
REF_H400 = 6.945e-11;    % §1.-110 PASS 8, hosts @400 whole-field worst
REF_SEED520 = 9.514e-10; % §1.-110 PASS 9, hosts @520 seed at TOL_REL = 1e-12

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
LEG = {'none  @400',  400, NONE; 'hosts @400',  400, HOSTS; ...
       'none  @520',  520, NONE; 'hosts @520',  520, HOSTS};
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

R = repmat(struct('name','','Tn',0,'sok',false,'srelres',NaN,'ok',false,'iter',NaN,'tolf',NaN, ...
                  'relres',NaN,'whole',NaN,'qT',NaN,'w400',NaN,'w100',NaN,'int',NaN,'term',NaN, ...
                  'releq','','relper',0,'q',[],'qeq',[],'eqname',{{}},'xc1',NaN,'nover1',0, ...
                  'run1',0,'r40',NaN,'diverged',false,'err',''), NL, 1);
for k = 1:NL
    R(k).name = LEG{k,1}; Tn = LEG{k,2}; R(k).Tn = Tn;
    try
        a = pf_map_auspac(enames, xnames, A{k}.init, A{k}.last, A{k}.B, A{k}.X, A{k}.ishk, shock);
        % SHIPPED DEFAULTS: tolmode 'relative' with NO tolrel override (§1.-112's TOL_REL = 1e-13)
        sopt = struct('tolmode','relative','auxinit',true);
        [ooP, dP] = pf_solve_ramp(Tn, a, sopt);
        R(k).sok = dP.ok; R(k).srelres = dP.relres;
        if ~isfinite(dP.relres), R(k).diverged = true; continue; end
        fopt = sopt; fopt.guess = ooP.endo_simul;
        [ooFP, d] = pf_solve_fp(Tn, a, fopt, binfo, FP_TOL, FP_MAX);
        R(k).ok = d.ok; R(k).iter = d.iter; R(k).tolf = d.tolf; R(k).relres = d.relres;
        R(k).releq = d.releq; R(k).relper = d.relper;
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

CL = nan(NL,1);
for k = 1:NL, CL(k) = R(1 + 2*(LEG{k,2} ~= 400)).whole; end
for k = 1:NL
    if isempty(R(k).err) && ~R(k).diverged
        [R(k).xc1, R(k).nover1, R(k).run1] = xover(R(k).q, CL(k));
    end
end

frep('§1 THE TWO HORIZONS AT THE SHIPPED DEFAULTS (TOL_REL = 1e-13, §1.-112; no per-leg override)\n\n');
frep('  %-11s %5s %6s %6s %12s %12s %12s %12s %12s\n', 'leg','2T','ok','iter','fp relres', ...
     'q(T) bdry','FIXED Q1-400','Q1-100','fitted r');
for k = 1:NL
    if isempty(R(k).err) && ~R(k).diverged
        frep('  %-11s %5d %6s %6d %12.3e %12.3e %12.3e %12.3e %12.4f\n', R(k).name, R(k).Tn, ...
             string(R(k).ok), R(k).iter, R(k).relres, R(k).qT, R(k).w400, R(k).w100, R(k).r40);
    elseif R(k).diverged
        frep('  %-11s %5d   RAMP DIVERGED (a MEASUREMENT, rule clause 7)\n', R(k).name, R(k).Tn);
    else
        frep('  %-11s %5d   ERRORED — %s\n', R(k).name, R(k).Tn, R(k).err);
    end
end
frep('\n  %-11s %-22s %6s %12s %12s %12s\n','leg','worst-rel equation','@Q','INT','TERM','seed relres');
for k = 1:NL
    if isempty(R(k).err) && ~R(k).diverged
        frep('  %-11s %-22s %6d %12.3e %12.3e %12.3e\n', R(k).name, R(k).releq, R(k).relper, ...
             R(k).int, R(k).term, R(k).srelres);
    end
end
frep('\n  FIXED Q1-400 is the window that EXISTS AT BOTH HORIZONS — the like-for-like comparison.\n');

frep('\n§2 THE CROSSOVER, each against ITS OWN horizon''s control\n');
frep('  %-11s %11s %8s %8s %8s %9s\n','leg','CLEAN1','XC1','RUN1','NOVER1','contig?');
for k = 1:NL
    if isempty(R(k).err) && ~R(k).diverged
        frep('  %-11s %11.3e %8s %8d %8d %9s\n', R(k).name, CL(k), qstr(R(k).xc1), R(k).run1, ...
             R(k).nover1, string(R(k).nover1 == R(k).run1));
    end
end

frep('\n§3 THE PROFILE at each horizon — every 20 quarters\n');
for k = 1:NL
    if ~isempty(R(k).err) || R(k).diverged, continue; end
    frep('\n§3.%d %s\n', k, R(k).name);
    for t = 20:20:R(k).Tn
        frep('    Q%-4d %10.3e  %s\n', t, R(k).q(t), R(k).eqname{R(k).qeq(t)});
    end
end

frep('\n§4 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P14.md, stated before this ran)\n');
C4 = R(1); H4 = R(2); C5 = R(3); H5 = R(4);
z0a = isempty(C5.err) && ~C5.diverged && C5.relres < RELWALL;
frep('  P-Z0a REPRODUCTION — ''none'' @520 now clears 1e-10 IN SITU under the flipped default\n');
frep('        (it read 8.622e-07 at TOL_REL = 1e-12): %.3e : %s\n', C5.relres, string(z0a));
z0b = isempty(H4.err) && ~H4.diverged && abs(log10(max(H4.whole,realmin)/REF_H400)) < log10(2);
frep('  P-Z0b ⚠ CONTROL — ''hosts'' @400 reproduces §1.-110''s wedge 6.945e-11 within a factor of 2.\n');
frep('        If it SHRINKS, the wedge was partly a stopping-rule artefact and §1.-110 must be\n');
frep('        RESTATED (rule clause 5 gives that precedence): %.3e : %s\n', H4.whole, string(z0b));
pZ1 = isempty(H5.err) && ~H5.diverged && H5.qT >= 3e-11 && H5.qT <= 1.2e-10;
frep('  P-Z1  [PASS 9 P-U1, VERBATIM] the wedge is HORIZON-INVARIANT — q(Q520) in [3e-11, 1.2e-10]:\n');
frep('        %.3e : %s\n', H5.qT, string(pZ1));
pZ2 = isempty(H5.err) && ~H5.diverged && H5.r40 >= 0.950 && H5.r40 <= 0.968;
frep('  P-Z2  [PASS 9 P-U2, VERBATIM] fitted backward rate at 2T = 520 in [0.950, 0.968]: %.4f : %s\n', ...
     H5.r40, string(pZ2));
pZ3 = isempty(H5.err) && ~H5.diverged && H5.w400 < 1e-11;
frep('  P-Z3  ⭑ [PASS 9 P-U3, VERBATIM — THE DECISIVE ONE] the FIXED Q1-400 window under ''hosts''\n');
frep('        @520 reads < 1e-11 (point prediction 6.945e-11 * 0.9584^120 = 4.2e-13), at least an\n');
frep('        order below the SAME window at 2T = 400 (%.3e): %.3e : %s\n', H4.w400, H5.w400, string(pZ3));
pZ4 = true;
for k = 1:NL, if isempty(R(k).err) && ~R(k).diverged, pZ4 = pZ4 && (R(k).w100 < 1e-14); end, end
frep('  P-Z4  [PASS 9 P-U4, VERBATIM] LEG C''s window Q1-100 < 1e-14 in every leg: %s\n', string(pZ4));
for k = 1:NL
    if isempty(R(k).err) && ~R(k).diverged, frep('        %-11s %.3e\n', R(k).name, R(k).w100); end
end
pZ5 = isempty(H5.err) && ~H5.diverged && isfinite(H5.srelres) && H5.srelres < RELWALL;
frep('  P-Z5  the ''hosts'' @520 SEED now clears 1e-10 (it read %.3e at TOL_REL = 1e-12 — this is\n', REF_SEED520);
frep('        what makes the leg runnable at all): %.3e : %s\n', H5.srelres, string(pZ5));

frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_P14.md), applied\n');
errl = {}; divl = {};
for k = 1:NL
    if ~isempty(R(k).err), errl{end+1} = R(k).name; elseif R(k).diverged, divl{end+1} = R(k).name; end %#ok<SAGROW>
end
if ~isempty(errl), frep('  ⚠ clause 7 — ERRORED, never described as values: %s\n', strjoin(errl, ', ')); end
if ~isempty(divl), frep('  ⚠ clause 7 — RAMP DIVERGED, a MEASUREMENT: %s\n', strjoin(divl, ', ')); end
if ~z0a
    verdict = 'VOID — the §1.-112 flip does not clear 1e-10 at 520 in situ';
    frep('  clause 5: the flip does not work at the shipped default and THAT is the finding.\n');
elseif ~z0b
    verdict = '⚠ §1.-110''s WEDGE FINDING MUST BE RESTATED — it was partly a stopping-rule artefact';
    frep('  clause 5, second limb: ''hosts'' @400 reads %.3e against §1.-110''s 6.945e-11. The wedge\n', H4.whole);
    frep('  moved with the STOPPING RULE, so it was not purely a property of the convention. That is\n');
    frep('  a BIGGER finding than this pass''s own question and it TAKES PRECEDENCE — no verdict on\n');
    frep('  clauses 1-4, and §1.-110''s localisation must be re-measured at the new default.\n');
elseif pZ1 && pZ3
    verdict = 'THE HORIZON IS THE OBJECT — the wedge is a fixed boundary property with finite reach';
    frep('  clause 1: the wedge at T is INVARIANT to the horizon (%.3e at 400, %.3e at 520) and its\n', H4.qT, H5.qT);
    frep('  backward reach is finite, so pushing the boundary out cleans the report window at a\n');
    frep('  MEASURED rate — the fixed Q1-400 window goes %.3e -> %.3e.\n', H4.w400, H5.w400);
    frep('  ⚠ A FINDING AND A RECOMMENDATION, NOT AN ADOPTION: a re-pinning pass with rule N''s kill\n');
    frep('  clauses, and it does NOT settle which convention ships (⛔ still the principal''s).\n');
elseif pZ1
    verdict = 'INVARIANT WEDGE, WINDOW DOES NOT CLEAN — the reach is longer than the rate predicts';
    frep('  clause 2: the wedge is invariant but the fixed window reads %.3e against a predicted\n', H5.w400);
    frep('  4.2e-13. The reach is longer than the measured rate predicts. No recommendation.\n');
elseif isempty(H5.err) && ~H5.diverged && H5.qT >= 3*H4.qT
    verdict = 'THE FORCING ACCUMULATES — the horizon remedy is DEAD for a measured reason';
    frep('  clause 3: the wedge GROWS with the horizon (%.3e -> %.3e, %.1fx). The permanent forcing\n', ...
         H4.qT, H5.qT, H5.qT/max(H4.qT,realmin));
    frep('  accumulates and no horizon is long enough. The object is the terminal condition''s FORM.\n');
    frep('  ⚠ §1.-110 recorded ONE [inferred] number pointing this way (the carry''s seed 1.268e-11\n');
    frep('  @400 -> 9.514e-10 @520 under the OLD tolerance); this pass settles it on the fixed point.\n');
elseif isempty(H5.err) && ~H5.diverged && H5.qT <= H4.qT/3
    verdict = 'THE WEDGE DILUTES with horizon';
    frep('  clause 4: the wedge SHRINKS with the horizon (%.3e -> %.3e).\n', H4.qT, H5.qT);
else
    verdict = 'OUT OF BAND — reported, NO verdict taken';
    frep('  clause 6: P-Z1 failed and neither the 3x growth nor the 3x dilution clause fires\n');
    frep('  (%.3e -> %.3e). Reported; NO verdict. ⚠ This clause exists because PASS 9''s list had no\n', H4.qT, H5.qT);
    frep('  such branch and its else described a leg that never solved as an out-of-band value.\n');
end

frep('\n§6 ⚠ WHAT THIS PASS DID NOT DO\n');
frep('  - It ran at the SHIPPED defaults and changed nothing: no default flipped, no wall widened,\n');
frep('    TOL_REL untouched by this pass, res_carry default still ''none''.\n');
frep('  - TWO horizons, not a sequence, and 520 is the ruled coarse T_valid — nothing here tests\n');
frep('    beyond it, and the projection''s DEMAND-SHARE validity there is a separate question from\n');
frep('    its PF solvability.\n');
frep('  - No shock; one baseline per leg; LEG B and LEG C are not re-run.\n');
frep('  - Nothing here bears on the ⛔ coupled convention / WALL-T7 ruling.\n');

frep('\nPF WEDGE-AT-520 PROBE (PASS 14): %s\n', verdict);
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
