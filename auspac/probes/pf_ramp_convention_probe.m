% pf_ramp_convention_probe — PASS 3, second pass (rule DECISION_RULE_M.md, PRE-REGISTERED).
% DOES THE **LIVE** PF PATH TAKE THE CARRIED-RESIDUAL CONVENTION?
%
% Rule L returned INCONCLUSIVE by its own clause 3. Cold pf_solve_auspac: M0 (trend-OFF, none) solves
% at 5.6e-16 in 8 iterations; M1 (trend-OFF, hosts/12) DIVERGES; but M2 (trend-ON, hosts/12) and
% ⚠ M3 (trend-ON, none — TODAY'S SHIPPED LIVE BASELINE) BOTH diverge cold. M3's failure is not news:
% it is §1.-88's measured fact that a cold flat guess at T = 200 puts the stacked Newton outside its
% basin under trend-ON, and it is exactly why the live probe RAMPS. So the cold pair could not tell
% "the convention breaks the seed" from "cold trend-ON breaks the seed".
%
% ⚠ M0 vs M1 IS clean and IS a real result, and it stands whatever this probe finds: UNDER TREND-OFF,
% WHERE THE COLD SEED DOES CONVERGE, THE CARRIED RESIDUALS COST IT THAT CONVERGENCE. Any future work
% needing a cold trend-OFF PF solve must pin res_carry='none' explicitly.
%
% This probe runs the LIVE probe's own call — pf_solve_ramp at 2T = 400 — so the question is asked
% on the machinery that actually ships.
%
% ⚠ N2 IS INFORMATIVE AND IS NOT A PROPOSED FIX. Even if ramping rescues the trend-OFF carried case,
% the pinned historical leg may NOT be ramped: its doctrine forbids redefining its modes, because
% doing so would silently re-baseline the record it exists to reproduce.
%
% Report-only. res_carry's default stays 'none'. CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_ramp_convention_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_ramp_convention_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF-RAMP CONVENTION PROBE (§1.-107 PASS 3, 2nd pass; rule DECISION_RULE_M.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; RELWALL = 1e-10;
binfo = build_joint_mce(); %#ok<NASGU>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

CFG = { ...
  'N0', 'trend=true,  res_carry=none      (TODAY''S LIVE SEED — CONTROL)', struct('trend', true), 2*T ; ...
  'N1', 'trend=true,  res_carry=hosts/12  (the LIVE question)',            struct('trend', true,  'res_carry','hosts','res_window',12), 2*T ; ...
  'N2', 'trend=false, res_carry=hosts/12  (informative; NOT a fix)',       struct('trend', false, 'res_carry','hosts','res_window',12), T };

A = cell(size(CFG,1), 1);
for k = 1:size(CFG,1)
    [ik, ivk, exk, lk] = auspac_baseline(2*T, CFG{k,3});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(2*T, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    A{k} = struct('init', ik, 'last', lk, 'B', Bk, 'X', Xk, 'ishk', find(strcmp(exk,'res_AU_I_GAP')));
end

dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lag == mlB, 'pf_ramp_convention_probe: maximum_lag moved between the two models');

R = repmat(struct('id','','lab','','ok',false,'relres',NaN,'absres',NaN,'iter',NaN,'Tn',0,'err',''), size(CFG,1), 1);
for k = 1:size(CFG,1)
    R(k).id = CFG{k,1}; R(k).lab = CFG{k,2}; R(k).Tn = CFG{k,4};
    try
        a = pf_map_auspac(enames, xnames, A{k}.init, A{k}.last, A{k}.B, A{k}.X, A{k}.ishk, shock);
        [~, d] = pf_solve_ramp(CFG{k,4}, a, struct('tolmode','relative','auxinit',true));
        R(k).relres = d.relres; R(k).absres = d.absres;
        if isfield(d,'iter'), R(k).iter = d.iter; end
        R(k).ok = isfinite(d.relres) && d.relres < RELWALL;
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE LEGS — pf_solve_ramp(Tn, ., struct(''tolmode'',''relative'',''auxinit'',true)),\n');
frep('  the LIVE probe''s own call (pf_phase2_probe.m:243).\n\n');
frep('  %-4s %-56s %5s %12s %12s %8s\n', 'leg','baseline','Tn','relres','absres','solves');
for k = 1:numel(R)
    if isempty(R(k).err)
        frep('  %-4s %-56s %5d %12.3e %12.3e %8s\n', R(k).id, R(k).lab, R(k).Tn, R(k).relres, R(k).absres, string(R(k).ok));
    else
        frep('  %-4s %-56s %5d   ERRORED — %s\n', R(k).id, R(k).lab, R(k).Tn, R(k).err);
    end
end
frep('\n  wall: relres < %.0e (RELWALL). Carried in from rule L (COLD pf_solve_auspac, T = 200):\n', RELWALL);
frep('  M0 trend-OFF/none 5.646e-16 SOLVES | M1 trend-OFF/hosts Inf | M2 trend-ON/hosts Inf |\n');
frep('  M3 trend-ON/none Inf — ⚠ M3 is TODAY''S SHIPPED BASELINE and it diverges COLD, which is\n');
frep('  §1.-88''s measured fact and the whole reason the live leg ramps.\n');

g = @(id) R(strcmp({R.id}, id));
N0 = g('N0'); N1 = g('N1'); N2 = g('N2');
frep('\n§2 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_M.md, stated before this ran)\n');
pN1 = N0.ok;
frep('  P-N1  N0 solves — CONTROL, VOID otherwise : %s\n', string(pN1));
pN2 = N1.ok;
frep('  P-N2  N1 solves — the LIVE PF path TAKES the convention : %s\n', string(pN2));
pN3 = N2.ok;
frep('  P-N3  N2 solves — M1''s divergence is a SEED-BASIN problem, not a model one : %s\n', string(pN3));

frep('\n§3 THE PRE-REGISTERED RULE (DECISION_RULE_M.md), applied\n');
if ~pN1
    verdict = 'VOID — the N0 control did not solve';
    frep('  clause 3. Nothing is concluded.\n');
elseif pN2
    verdict = 'ATTRIBUTION CORRECTED — the LIVE PF path takes the convention; §1.-106 killed a PINNED RECORD';
    frep('  clause 1: the live PF path takes the convention on the machinery that ships, confirming\n');
    frep('  what the §1.-106 abort''s POSITION already implied (:250 and :258 passed before :271 failed).\n');
    frep('  FINDINGS_F''s attribution — "a PF seed needs a solvable trajectory" — is CORRECTED: what the\n');
    frep('  kill caught was the PINNED HISTORICAL leg, whose COLD-seed convergence the convention costs,\n');
    frep('  left unpinned against a default flip ITS OWN COMMENT WARNED ABOUT (§1.-88).\n');
    frep('  THE SPLIT DESIGN IS DROPPED. PASS 4: pin res_carry=''none'' at the pinned-record call site,\n');
    frep('  re-flip the default, re-run the FULL battery — rule K''s kill clauses UNCHANGED, plus:\n');
    frep('  THE PINNED ATTRIBUTION ROWS MUST COME OUT BIT-IDENTICAL to the pre-flip record.\n');
else
    verdict = 'FINDINGS_F STANDS — the LIVE PF path cannot take the convention even RAMPED';
    frep('  clause 2: the split design is back on the table and goes to the principal as a RULING,\n');
    frep('  not a build.\n');
end

frep('\n§4 WHAT STANDS REGARDLESS (rule L''s clean pair)\n');
frep('  UNDER TREND-OFF, WHERE THE COLD SEED DOES CONVERGE (M0, 5.646e-16 in 8 iterations), THE\n');
frep('  CARRIED RESIDUALS COST IT THAT CONVERGENCE (M1, Inf). Any future work needing a cold\n');
frep('  trend-OFF PF solve must pin res_carry = ''none'' explicitly. Not contingent on this pass.\n');

frep('\n§5 STATED LIMITS\n');
frep('  - ONE solve per baseline; the fixed point, the staged attribution and LEG C are not run.\n');
frep('    PASS 4''s full battery is what decides whether anything ships.\n');
frep('  - N2 is INFORMATIVE, NOT A FIX: the pinned historical leg may not be ramped, because that\n');
frep('    would silently re-baseline the record it exists to reproduce.\n');

frep('\n');
frep('PF RAMP CONVENTION PROBE: %s\n', verdict);
fclose(fid); type(report);
