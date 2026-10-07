% pf_hostsreal_window_probe — rule DECISION_RULE_P18.md, PRE-REGISTERED. Does res_carry='hosts_real'/12
% clear the STOPPING-RULE obstruction that killed `hosts` at §1.-115?
%
% ⚠ A TENTH SUCCESSOR. `pf_convention_window_probe.m`/`pf_convention_solve_probe.m` and their reports
% are UNTOUCHED. CWD = auspac/model/, called BY NAME. DIAGNOSE ONLY: no default moves, no battery
% item is re-run, the 1e-10 correctness wall is untouched, nothing is adopted.
%
% WHY THIS IS ONE PROBE AND NOT A RECOMMENDATION. §1.-109 measured `hosts_real` and named it a
% WORKAROUND FOR AN UNPAID DEBT (D3, the nominal-level unit root), NOT a payment of one, so nothing
% here proposes shipping it. What §1.-115 changed is the OBSTRUCTION: the blocker is no longer a
% correctness failure but a STOPPING-RULE NON-CONVERGENCE ON THE SHOCKED SOLVES, and `hosts_real`
% differs from `hosts` in exactly the place that matters — it DROPS `res_AU_W` and `res_AU_PQ`, and
% `hosts`'s stalling equation is `AU_PQ_O` @Q100.
%
% ⚠⚠ THE MECHANISM CUTS BOTH WAYS, STATED BEFORE THE RUN:
%   FOR     dropping the nominal pair removes the carried residuals feeding the block that stalls.
%   AGAINST §1.-109 measured `hosts_real`'s OWN PESTAR fixed point at 2.204e-10 — OUTSIDE the 1e-10
%           wall and WORSE than `hosts`'s 6.945e-11, worst on eq#113{AU_W} @Q399. If that survives,
%           `hosts_real` fails BEFORE the four solves are reached.
% ⚠ And §1.-109's 2.204e-10 was measured at TOL_REL = 1e-12 — the configuration §1.-112 replaced.
% Whether 1e-13 cures it is UNMEASURED, exactly as `hosts`'s LEG B was until §1.-114. It is carried
% here as a PRIOR, never as a threshold (the §1.-111 pattern, sixth guard against it).
%
% D-WINDOW / D-LADDER / D-LEGFAIL are rules P16-P17's, REFERRED TO and not restated.
% D-PESTAR (new, rule P18): a rung's PESTAR is USABLE iff d.ok AND its relres < 1e-10. A rung whose
% D-PESTAR fails is REPORTED AND EXCLUDED from D-WINDOW — the four solves downstream would consume a
% terminal condition that has not met the wall, which is a DIFFERENT claim from the convention
% failing the shocked-solve test.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_hostsreal_window_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_hostsreal_window_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF HOSTS_REAL WINDOW PROBE (rule DECISION_RULE_P18.md, PRE-REGISTERED)\n');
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

HOSTS = struct('trend', true, 'res_carry','hosts_real', 'res_window',12);   % rule P18's object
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
for spec = {{'hosts_real',HOSTS}, {'none',NONE}}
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

% ---- D-LADDER: six tolrel rungs, res_carry = 'hosts'/12 throughout (rule P17) -------------
LEG = {'W1 tolrel 1e-12  (§1.-107 anchor / control)', 'hosts_real', 1e-12; ...
       'W2 tolrel 5e-13  (interior)',                 'hosts_real', 5e-13; ...
       'W3 tolrel 3e-13  (interior)',                 'hosts_real', 3e-13; ...
       'W4 tolrel 2e-13  (interior)',                 'hosts_real', 2e-13; ...
       'W5 tolrel 1e-13  (the PASS 16 KILL / control)','hosts_real', 1e-13; ...
       'W6 tolrel 1e-14  (§1.-112 floor of the range)','hosts_real', 1e-14};
NL = size(LEG,1);
SOL = {'T=200 no shock','T=200 shocked','T=400 no shock','T=400 shocked'};

frep('§1 D-LADDER — six tolrel rungs at res_carry = ''hosts_real'', res_window = 12\n');
frep('  Each rung: the FOUR solves pf_phase2_probe needs, via pf_solve_ramp with\n');
frep('  fullb = tolmode ''relative'', auxinit, termPE = PESTAR, PESTAR derived ONCE at 2T = 400\n');
frep('  under ''hosts_real'' (pf_exhibit_setup''s doctrine), tolrel pinned per rung.\n');
frep('  ⚠ Outcome named by D-LEGFAIL (rule P16 §2), NEVER described as a value. LEG B is the\n');
frep('  T=200 no-shock solve; its CORRECTNESS test is d.relres < 1e-10, not d.ok.\n\n');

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

% ---- §2 D-WINDOW: does ANY rung satisfy all three requirements? -------------------------
frep('§2 D-WINDOW — all four CONVERGED **and** LEG B relres < 1e-10 **and** LEG C < 1e-3\n');
frep('  %-10s %-16s %-14s %-14s %-8s %s\n', 'tolrel', '4 solves', 'LEG B relres', 'LEG C', 'in?', 'first failing solve');
inwin = false(NL,1);
for k = 1:NL
    if isempty(RES{k})
        frep('  %-10.0e %-16s %-14s %-14s %-8s %s\n', LEG{k,3}, 'PESTAR ERRORED', '-', '-', 'no', '-');
        continue
    end
    m  = [RES{k}.out.mode];
    b  = find(m ~= "CONVERGED", 1);
    lb = RES{k}.out(1).relres;
    hz = RES{k}.hz;
    allc = isempty(b);
    dpest = RES{k}.ps.fpok && isfinite(RES{k}.ps.fp) && RES{k}.ps.fp < RELWALL;   % D-PESTAR
    inwin(k) = dpest && allc && isfinite(lb) && lb < RELWALL && isfinite(hz) && hz < 1e-3;
    if ~dpest, fsx = sprintf('D-PESTAR FAILS (%.3e)', RES{k}.ps.fp); else, fsx = ''; end
    if isempty(b), fs = '-'; else, fs = sprintf('%s (%s)', SOL{b}, char(m(b))); end
    if ~isempty(fsx), fs = [fsx '; ' fs]; end
    if isfinite(hz), hzs = sprintf('%.3e', hz); else, hzs = 'NaN'; end
    frep('  %-10.0e %-16s %-14.3e %-14s %-8s %s\n', LEG{k,3}, ...
         sprintf('%d of 4 CONVERGED', sum(m == "CONVERGED")), lb, hzs, string(inwin(k)), fs);
end
frep('\n  D-WINDOW over D-LADDER: %s\n', ...
     string(sum(inwin)) + " of " + string(NL) + " rungs");
if any(inwin)
    frep('  ⇒ RULE CLAUSE 1: a shippable configuration EXISTS, at tolrel =');
    for k = find(inwin)', frep(' %.0e', LEG{k,3}); end
    frep('\n    ⛔ It is a TOL_REL re-pin PLUS a convention flip — TWO defaults — so it goes back to\n');
    frep('    the principal with this ladder, and is NOT adopted here.\n');
else
    frep('  ⇒ RULE CLAUSE 2: D-WINDOW is EMPTY. `hosts` is NOT SHIPPABLE under the current\n');
    frep('    infinity-norm stopping rule, and the blocker is §1.-95''s NAMED per-equation\n');
    frep('    stopping-rule debt — promoted from "named, not fixed" to the object standing\n');
    frep('    between AUSPAC and a level exhibit that is not a projection artefact.\n');
end
frep('\n  Reference values, each cited to where it was measured:\n');
frep('    shipped LEG C (none, 1e-13)          %.3e  [PASS 16 K0 reproduction control]\n', REF_LEGC_NONE);
frep('    §1.-107 LEG C (hosts/12, 1e-12)      %.3e  [register §1.-107, PASS 4]\n', REF_LEGC_107);
frep('    §1.-109 hosts_real PESTAR fp @1e-12  %.3e  [register §1.-109; a PRIOR, not a threshold]\n', 2.204e-10);
frep('    §1.-109 hosts_real WALL T7 level     %+.5f  [context; a backward statistic, not measured here]\n', -0.00611);
frep('    §1.-107 LEG B kill (hosts/12, 1e-12) %.3e  [register §1.-107; wall 1e-10]\n', 5.153e-10);
frep('    §1.-114 LEG B cure (hosts/12, 1e-13) %.3e  [register §1.-114; wall 1e-10]\n', 4.417e-16);

frep('\n§3 STATED LIMITS\n');
frep('  - SIX rungs. D-WINDOW is empty OVER D-LADDER, which is not the same as empty over the\n');
frep('    continuum; a rung between two tested ones is untested and is not claimed either way.\n');
frep('  - res_window is 12 throughout. window 1 is a DIFFERENT configuration (rule P16 §0.3).\n');
frep('  - This locates a window or its absence. It does NOT pay §1.-95''s debt, and a\n');
frep('    per-equation stopping rule is not prototyped here.\n');
frep('  - maxit is pf_solve_auspac''s default (201) on every rung; a NON-CONVERGED verdict is\n');
frep('    relative to that budget and not a statement that no Newton could get there.\n');

if any(inwin)
    frep('\nPF HOSTS_REAL WINDOW PROBE: MEASURED — D-WINDOW NON-EMPTY (%d of %d rungs) — clause 1\n', sum(inwin), NL);
else
    frep('\nPF HOSTS_REAL WINDOW PROBE: MEASURED — D-WINDOW EMPTY over %d rungs — clause 2, course (b) closes on the SAME obstruction\n', NL);
end
fclose(fid);
fprintf('pf_hostsreal_window_probe: report written to %s\n', report);

function s = ternstr(RES, k)
if isempty(RES{k}), s = 'PESTAR ERRORED'; return; end
if isfinite(RES{k}.hz), s = sprintf('LEGC %.3e', RES{k}.hz); return; end
m = [RES{k}.out.mode];
b = find(m ~= "CONVERGED", 1);
s = sprintf('%s(%d)', char(m(b)), b);
end
