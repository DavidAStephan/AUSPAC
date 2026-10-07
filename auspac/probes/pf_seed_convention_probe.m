% pf_seed_convention_probe — PASS 3 (rule DECISION_RULE_L.md, PRE-REGISTERED). WHY DID THE §1.-106
% PF SOLVE DIVERGE — THE CONVENTION, OR A PINNED RECORD THAT NOBODY RE-PINNED?
%
% ⚠ THIS PROBE EXISTS TO CHALLENGE MY OWN WRITTEN ATTRIBUTION. FINDINGS_F said the §1.-106 kill
% showed "a PF seed needs a SOLVABLE trajectory, not a data-faithful one", and scoped PASS 3 as
% SPLITTING THE BASELINE. Reading the code says that is probably wrong:
%   - the abort was at pf_phase2_probe.m:271 on dPH. The asserts at :250 (dP, the LIVE trend-ON
%     seed) and :258 (dPS, the LIVE fixed point) execute FIRST and therefore PASSED — the live PF
%     seed took the carried residuals.
%   - what failed is aH, built at :128 from auspac_baseline(2*T, struct('trend', false)), whose own
%     comment reads: "kept SOLELY for the pinned staged attribution (§1.-88) ... THE §1.-87 DEFAULT
%     FLIP MUST NOT SILENTLY RE-BASELINE A PINNED RECORD." That leg was pinned against `trend`'s
%     default flip and was NOT re-pinned against `res_carry`'s.
% ⚠⚠ INFERENCE FROM EXECUTION ORDER IS NOT A MEASUREMENT, which is why this probe exists and why
% it designs nothing.
%
% THE COLD-SEED CONFOUND, AND THE PAIR THAT BREAKS IT. The live probe RAMPS (pf_solve_ramp — "a
% cold flat guess at T = 200 DIVERGES under trend-ON", §1.-88) while the historical leg uses a COLD
% pf_solve_auspac ("cold seed converges there; the historical behaviour IS the record", §1.-85). So
% M2/M3 are both run COLD: a cold M2 is a HARDER test than the live leg actually faces, and M3 is
% the control that tells a convention failure apart from "cold seeds do not like this model".
%
% NOT DONE HERE, AND NAMED SO IT IS NOT QUIETLY REACHED FOR LATER: ramping the historical leg. That
% leg's doctrine forbids redefining its modes ("re-defining their modes would silently re-baseline
% it"), so "ramp it until it converges" is not an available fix.
%
% Report-only. res_carry's default stays 'none'. CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_seed_convention_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_seed_convention_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF-SEED CONVENTION PROBE (§1.-107 PASS 3; rule DECISION_RULE_L.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; RELWALL = 1e-10;                       % pf_phase2_probe.m:82,84 — copied, not re-derived
binfo = build_joint_mce();                       %#ok<NASGU>  (regenerates the MCE variant)

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

CFG = { ...
  'M0', 'trend=false, res_carry=none  (the pinned leg TODAY — CONTROL)', struct('trend', false), ...
; 'M1', 'trend=false, res_carry=hosts/12 (the §1.-106 KILL)',            struct('trend', false, 'res_carry','hosts','res_window',12), ...
; 'M2', 'trend=true,  res_carry=hosts/12 (the LIVE baseline, COLD)',     struct('trend', true,  'res_carry','hosts','res_window',12), ...
; 'M3', 'trend=true,  res_carry=none      (live TODAY, COLD — CONTROL)', struct('trend', true) };

A = cell(size(CFG,1), 1);
for k = 1:size(CFG,1)
    [ik, ivk, exk, lk] = auspac_baseline(2*T, CFG{k,3});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(2*T, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    ishk = find(strcmp(exk, 'res_AU_I_GAP'));
    A{k} = struct('name', CFG{k,1}, 'lab', CFG{k,2}, ...
                  'init', ik, 'last', lk, 'B', Bk, 'X', Xk, 'ishk', ishk);
end

dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lag == mlB, 'pf_seed_convention_probe: maximum_lag moved between the two models');

R = repmat(struct('id','','lab','','ok',false,'relres',NaN,'absres',NaN,'iter',NaN,'err',''), size(CFG,1), 1);
for k = 1:numel(A)
    R(k).id = A{k}.name; R(k).lab = A{k}.lab;
    try
        a = pf_map_auspac(enames, xnames, A{k}.init, A{k}.last, A{k}.B, A{k}.X, A{k}.ishk, shock);
        % ⚠ EXACTLY the failing call: pf_solve_auspac (COLD, no ramp), tolmode relative, auxinit true.
        [~, d] = pf_solve_auspac(T, a, struct('tolmode','relative','auxinit',true));
        R(k).relres = d.relres; R(k).absres = d.absres; R(k).iter = d.iter;
        R(k).ok = isfinite(d.relres) && d.relres < RELWALL;
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE LEGS — pf_solve_auspac(T = %d, ., struct(''tolmode'',''relative'',''auxinit'',true)),\n', T);
frep('  the EXACT call that aborted at pf_phase2_probe.m:271. COLD in every leg (no ramp).\n\n');
frep('  %-4s %-52s %12s %12s %7s %8s\n', 'leg','baseline','relres','absres','iter','solves');
for k = 1:numel(R)
    if isempty(R(k).err)
        frep('  %-4s %-52s %12.3e %12.3e %7d %8s\n', R(k).id, R(k).lab, R(k).relres, R(k).absres, R(k).iter, string(R(k).ok));
    else
        frep('  %-4s %-52s   ERRORED — %s\n', R(k).id, R(k).lab, R(k).err);
    end
end
frep('\n  wall: relres < %.0e (RELWALL, pf_phase2_probe.m:84). A non-finite relres is the PF Newton\n', RELWALL);
frep('  running to maxit at err = NaN — the §1.-106 symptom.\n');

g = @(id) R(strcmp({R.id}, id));
M0 = g('M0'); M1 = g('M1'); M2 = g('M2'); M3 = g('M3');

frep('\n§2 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_L.md, stated before this ran)\n');
pM1 = M0.ok;
frep('  P-M1  M0 solves (relres < %.0e) — CONTROL, VOID otherwise : %s\n', RELWALL, string(pM1));
pM2 = ~M1.ok;
frep('  P-M2  M1 DIVERGES — the §1.-106 kill reproduces from a standalone call site : %s\n', string(pM2));
pM3 = M2.ok;
frep('  P-M3  M2 solves — the LIVE baseline takes the convention even COLD : %s\n', string(pM3));
pM4 = M3.ok;
frep('  P-M4  M3 solves — so M1 is not "cold seeds do not like this model" : %s\n', string(pM4));

frep('\n§3 THE PRE-REGISTERED RULE (DECISION_RULE_L.md), applied\n');
if ~pM1
    verdict = 'VOID — the M0 control did not solve';
    frep('  clause 4. Nothing is concluded.\n');
elseif pM2 && pM3 && pM4
    verdict = 'ATTRIBUTION CORRECTED — a PINNED RECORD was re-baselined, not a PF seed refusing the convention';
    frep('  clause 1: FINDINGS_F''s attribution is WRONG and is corrected. What the §1.-106 kill\n');
    frep('  caught is a PINNED RECORD leg silently re-baselined by a default flip — precisely what\n');
    frep('  §1.-88 wrote pf_phase2_probe.m:125-128''s comment to prevent, applied to `trend` and\n');
    frep('  never repeated for `res_carry`. THE SPLIT DESIGN IS DROPPED.\n');
    frep('  PASS 4: re-pin res_carry=''none'' at every pinned-record call site (as `trend` already\n');
    frep('  is), re-flip the default, re-run the FULL battery — rule K''s kill clauses carried over\n');
    frep('  UNCHANGED, plus a new one: THE PINNED ATTRIBUTION ROWS MUST COME OUT BIT-IDENTICAL to\n');
    frep('  the pre-flip record, because reproducing that record is the whole reason the leg exists.\n');
elseif ~pM3 && pM4
    verdict = 'FINDINGS_F STANDS — the LIVE PF seed genuinely cannot take the convention';
    frep('  clause 2: the split design is back on the table and goes to the principal as a ruling\n');
    frep('  rather than being built.\n');
elseif ~pM3 && ~pM4
    verdict = 'INCONCLUSIVE — the COLD SEED is the confound';
    frep('  clause 3: cold M2 and cold M3 both fail, so this probe cannot separate the hypotheses.\n');
    frep('  A ramped variant is needed before anything is designed.\n');
else
    verdict = 'UNFORESEEN — read the table; the outcome is not on rule L''s list';
    frep('  The outcome is not one rule L anticipated. Reported as unforeseen, NOT fitted to a clause.\n');
end

frep('\n§4 STATED LIMITS\n');
frep('  - This probe reads ONE solve per baseline. It does not run the fixed point, the staged\n');
frep('    attribution or LEG C; PASS 4''s full battery is what decides whether anything ships.\n');
frep('  - M2/M3 are COLD on purpose and are therefore HARDER than the live leg, which ramps. A cold\n');
frep('    failure at M2 would NOT by itself condemn the live leg — clause 2 is written to send that\n');
frep('    case to a ruling, not to a build.\n');
frep('  - Ramping the historical leg is NOT tested and is NOT available: that leg''s doctrine forbids\n');
frep('    redefining its modes, because doing so would silently re-baseline the record it exists to\n');
frep('    reproduce.\n');

frep('\n');
frep('PF SEED CONVENTION PROBE: %s\n', verdict);
fclose(fid); type(report);
