% pf_convention_solve_probe — PASS 16's KILL, MEASURED. Which of pf_phase2_probe's FOUR
% full-configuration solves fails under res_carry='hosts'/12, by which named mode, and does
% §1.-112's TOL_REL re-pin INTERACT with the convention?
%
% ⚠ AN EIGHTH SUCCESSOR (rule DECISION_RULE_P16.md §4/§6). `pf_phase2_probe.m` and its report are
% UNTOUCHED — this probe writes its own report and moves no default. CWD = auspac/model/, BY NAME.
%
% WHAT THE KILL WAS. PASS 16 flipped `auspac_baseline`'s defaults to res_carry='hosts', res_window=12
% on the principal's DECISION_RULE_H.md clause-1 ruling, ran the battery in ladder order, and K5
% fired: `pf_phase2_probe` read FAIL with LEG C = NaN, and `rb3a_probe` lost its token with LEG C =
% NaN. LEG C is the SOLE wall (§1.-87). The flip was reverted bit-for-bit.
%
% ⚠⚠ WHY LEG C WAS NaN AND WHY NOTHING IN THE BATTERY SAYS WHICH SOLVE DIED. pf_phase2_probe.m:344
% builds FOUR ramped solves —
%     fdT0 = pf_solve_ramp(T,   a, fullb)          % T = 200, no shock
%     fdT1 = pf_solve_ramp(T,   a, fullb+shock)    % T = 200, shocked
%     fd20 = pf_solve_ramp(2*T, a, fullb)          % T = 400, no shock
%     fd21 = pf_solve_ramp(2*T, a, fullb+shock)    % T = 400, shocked
% — and sets `full.hz = NaN` unless ALL FOUR have `ok` true. Its LEG B block prints d.ok/iter/
% tolf/absres/relres for `fdT0` ONLY, so the post-flip report shows "LEG B ... converged = true,
% relres 4.417e-16 : true" beside "LEG C = NaN" and names neither culprit. That is the standing
% trap ("print d.ok/d.iter/d.tolf/d.absres/d.fp in EVERY PF diagnostic") applying to a leg the
% chain had never had to look at, because until now all four always converged.
%
% ⚠⚠⚠ THE HYPOTHESIS THIS PROBE EXISTS TO TEST, and it is NOT the one the chain expected.
% §1.-107 PASS 4 ran THIS EXACT FLIP at TOL_REL = 1e-12 and all four solves converged — LEG C read
% 7.539e-05, an IMPROVEMENT on the shipped 1.177e-04. §1.-112 then re-pinned TOL_REL 1e-12 -> 1e-13
% and measured that battery-clean UNDER res_carry='none'. Each change is separately survivable.
% So the question is whether they COMMUTE: is the kill a property of the convention, of the
% tolerance, or only of the PAIR? Legs A-D cross the two factors. ⚠ A 2x2 is the minimum design
% that can answer it; measuring only the failing cell would have re-run the kill and explained
% nothing.
%
% DIAGNOSE ONLY. No default moved (res_carry and tolrel are passed at their documented purposes),
% the 1e-10 wall untouched, no battery item re-run, nothing adopted.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_convention_solve_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_convention_solve_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF CONVENTION-SOLVE PROBE (PASS 16 kill; rule DECISION_RULE_P16.md)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10;
REF_LEGC_NONE = 1.177e-04;   % the shipped LEG C, reproduced by PASS 16's K0 control
REF_LEGC_107  = 7.539e-05;   % §1.-107's LEG C under hosts/12 at TOL_REL = 1e-12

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

% ---- ONE `a` PER CONVENTION, BUILT AT 2T AND USED AT BOTH HORIZONS. ⚠ This is not a
%      convenience: pf_phase2_probe.m:107 calls auspac_baseline(2*T) ONCE, builds `a` at :155, and
%      passes that SAME `a` to all four solves — pf_solve_auspac.m:127 slices `a.Xall(1:Tn,:)`.
%      Building a separate T=200 baseline would be a DIFFERENT object from the one that failed.
AM = containers.Map();
for spec = {{'hosts',HOSTS}, {'none',NONE}}
    cv = spec{1}{1}; op = spec{1}{2};
    [ik, ivk, exk, lk] = auspac_baseline(2*T, op);
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(2*T, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    AM(cv) = struct('init',ik,'last',lk,'B',Bk,'X',Xk, ...
                    'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
mkA = @(cv) pf_map_auspac(enames, xnames, AM(cv).init, AM(cv).last, AM(cv).B, AM(cv).X, ...
                        AM(cv).ishk, shock);

% ---- the outcome taxonomy, named ONCE (rule P16 §2, D-LEGFAIL) --------------------------
%   ERRORED       MATLAB threw; no d struct
%   DIVERGED      d.relres non-finite
%   NON-CONVERGED d.ok false at maxit, d.relres finite
%   CONVERGED     d.ok true — only then is d.relres compared to the wall
classify = @(err, ok, rr) (~isempty(err)) * 1 + (isempty(err) && ~isfinite(rr)) * 2 + ...
    (isempty(err) &&  isfinite(rr) && ~ok) * 3 + (isempty(err) && isfinite(rr) && ok) * 4;
NAMES = ["ERRORED","DIVERGED","NON-CONVERGED","CONVERGED"];

% ---- the 2x2: convention x stopping rule -------------------------------------------------
LEG = {'A hosts/1e-13 (the KILL)', 'hosts', 1e-13; ...
       'B hosts/1e-12 (the §1.-107 configuration)', 'hosts', 1e-12; ...
       'C none /1e-13 (SHIPPED control)', 'none',  1e-13; ...
       'D none /1e-12 (pre-§1.-112 control)', 'none',  1e-12};
NL = size(LEG,1);
SOL = {'T=200 no shock','T=200 shocked','T=400 no shock','T=400 shocked'};

frep('§1 THE 2x2 — CONVENTION x STOPPING RULE, and the FOUR solves LEG C needs\n');
frep('  Each cell: pf_solve_ramp with fullb = tolmode ''relative'', auxinit, termPE = PESTAR,\n');
frep('  PESTAR derived ONCE at 2T = 400 under that leg''s OWN convention (pf_exhibit_setup''s\n');
frep('  doctrine), tolrel pinned per leg. Outcome named by the taxonomy, NEVER by a value.\n\n');

RES = cell(NL,1);
for k = 1:NL
    cv = LEG{k,2}; tr = LEG{k,3};
    frep('--- LEG %s\n', LEG{k,1});
    ps = struct('termPE',[],'seed',NaN,'fp',NaN,'fpok',false,'err','');
    try
        a2 = mkA(cv);
        o0 = struct('tolmode','relative','auxinit',true,'tolrel',tr);
        [ooS, dS] = pf_solve_ramp(2*T, a2, o0);
        ps.seed = dS.relres;
        o1 = o0; o1.guess = ooS.endo_simul;
        [~, dF] = pf_solve_fp(2*T, a2, o1, binfo, FP_TOL, FP_MAX);
        ps.termPE = dF.termPE; ps.fp = dF.relres; ps.fpok = dF.ok;
    catch ME
        ps.err = ME.message;
    end
    if isempty(ps.err)
        frep('  PESTAR@2T=400: seed relres %.3e | fixed-point relres %.3e (ok %s, wall %.0e) : %s\n', ...
             ps.seed, ps.fp, string(ps.fpok), RELWALL, string(ps.fp < RELWALL));
    else
        frep('  PESTAR@2T=400: ERRORED — %s\n', ps.err);
        RES{k} = []; frep('\n'); continue
    end

    aCV   = mkA(cv);   % the ONE map, as pf_phase2_probe does
    fullb = struct('tolmode','relative','auxinit',true,'termPE',ps.termPE,'tolrel',tr);
    cfg = {T, false; T, true; 2*T, false; 2*T, true};
    out = repmat(struct('name','','mode','','ok',false,'iter',NaN,'tolf',NaN,'absres',NaN, ...
                        'relres',NaN,'releq','','relper',0,'rung',NaN,'err',''), 4, 1);
    OO = cell(4,1);
    frep('  %-14s %-14s %6s %5s %11s %11s %11s  %s\n', ...
         'solve','outcome','ok','iter','tolf','absres','relres','worst (rel)');
    for s = 1:4
        out(s).name = SOL{s};
        o = fullb; if cfg{s,2}, o.shock = true; end
        try
            aK = aCV;
            [ooK, d] = pf_solve_ramp(cfg{s,1}, aK, o);
            out(s).ok = d.ok; out(s).iter = d.iter; out(s).tolf = d.tolf;
            out(s).absres = d.absres; out(s).relres = d.relres;
            out(s).releq = d.releq; out(s).relper = d.relper;
            if isfield(d,'rampfail'), out(s).rung = d.rampfail; end
            OO{s} = ooK;
        catch ME
            out(s).err = ME.message;
        end
        out(s).mode = NAMES(classify(out(s).err, out(s).ok, out(s).relres));
        if isempty(out(s).err)
            frep('  %-14s %-14s %6s %5g %11.3e %11.3e %11.3e  %s @Q%d', ...
                 out(s).name, out(s).mode, string(out(s).ok), out(s).iter, out(s).tolf, ...
                 out(s).absres, out(s).relres, out(s).releq, out(s).relper);
            if ~isnan(out(s).rung), frep('   RAMP DIED AT RUNG T = %g', out(s).rung); end
            frep('\n');
        else
            frep('  %-14s %-14s  %s\n', out(s).name, out(s).mode, out(s).err);
        end
    end

    % ---- LEG C exactly as pf_phase2_probe computes it (:352-357), reproduced not re-invented
    hz = NaN; qmx = 0;
    if all([out.ok]) && all(cellfun(@(x) ~isempty(x), OO))
        iC  = find(strcmp(M_.endo_names, 'AU_HH_COR'));   % pf_phase2_probe.m:188
        mlP = aCV.mlP;
        irfM  = 100*(log(OO{2}.endo_simul(iC, mlP+1:mlP+T)) - log(OO{1}.endo_simul(iC, mlP+1:mlP+T)))';
        irf2v = 100*(log(OO{4}.endo_simul(iC, mlP+1:mlP+T)) - log(OO{3}.endo_simul(iC, mlP+1:mlP+T)))';
        w = 1:round(T/2);
        [mx, qmx] = max(abs(irf2v(w) - irfM(w)));
        hz = mx / max(abs(irfM(w)));
    end
    if isfinite(hz)
        frep('  => LEG C (T=200 vs 400 over Q1-100) = %.3e (wall 1e-3) : %s, worst at Q%d\n', ...
             hz, string(hz < 1e-3), qmx);
    else
        frep('  => LEG C = NaN — NOT a value; at least one of the four is not CONVERGED (above)\n');
    end
    RES{k} = struct('out',out,'hz',hz,'ps',ps);
    frep('\n');
end

% ---- §2 the adjudication -----------------------------------------------------------------
frep('§2 DOES THE CONVENTION FLIP COMMUTE WITH §1.-112''s TOL_REL RE-PIN?\n');
frep('  %-10s %-14s %-14s\n', '', 'tolrel 1e-13', 'tolrel 1e-12');
fmt = @(k) ternstr(RES, k);
frep('  %-10s %-14s %-14s\n', 'hosts/12', fmt(1), fmt(2));
frep('  %-10s %-14s %-14s\n', 'none', fmt(3), fmt(4));
frep('\n  Reference values, each cited to where it was measured:\n');
frep('    shipped LEG C (none, 1e-13)          %.3e  [PASS 16 K0 reproduction control]\n', REF_LEGC_NONE);
frep('    §1.-107 LEG C (hosts/12, 1e-12)      %.3e  [register §1.-107, PASS 4]\n', REF_LEGC_107);

frep('\n§3 STATED LIMITS\n');
frep('  - FOUR solves and one derived PESTAR per cell. This locates the failing solve and the\n');
frep('    interaction; it does not explain the MECHANISM, which is a successor''s question.\n');
frep('  - res_window is 12 throughout the hosts legs. window 1 is a DIFFERENT configuration\n');
frep('    (rule P16 §0.3) and is not measured here.\n');
frep('  - PESTAR is derived per leg at 2T = 400 under that leg''s own convention, which is what\n');
frep('    pf_phase2_probe does. A PESTAR held across conventions is not this probe''s object.\n');

nk = 0;
for k = 1:NL, if ~isempty(RES{k}) && isfinite(RES{k}.hz), nk = nk + 1; end, end
if ~isempty(RES{1}) && isfinite(RES{1}.hz)
    frep('\nPF CONVENTION-SOLVE PROBE: MEASURED — the hosts/1e-13 cell SOLVES (kill not reproduced)\n');
else
    frep('\nPF CONVENTION-SOLVE PROBE: MEASURED — the hosts/1e-13 cell does NOT deliver LEG C; %d of 4 cells do\n', nk);
end
fclose(fid);
fprintf('pf_convention_solve_probe: report written to %s\n', report);

function s = ternstr(RES, k)
if isempty(RES{k}), s = 'PESTAR ERRORED'; return; end
if isfinite(RES{k}.hz), s = sprintf('LEGC %.3e', RES{k}.hz); return; end
m = [RES{k}.out.mode];
b = find(m ~= "CONVERGED", 1);
s = sprintf('%s(%d)', char(m(b)), b);
end
