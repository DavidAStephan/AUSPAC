#!/usr/bin/env python3
"""apply_DB8.py -- ROW DB8.1-8.3 (register §1.-766): wire the SEQUENCE-OF-SURPRISES conditioning (auspac/scenario/condition_path_surprise.m,
walled by probes/surprise_probe.m: C-EQ-S exact) into the scenario tool. Every anchor is asserted ONCE; a second run fails on the first
anchor (idempotence is refusal). --root <repo> applies to a clone. Edits:
  scenario_run.m          optional spec field `credibility` (announced | surprise), refused for R0
  scenario_run_fwd.m      the surprise route, the announced twin beside it (deviations_announced.csv), walls C-EQ-S and C-SEQ, the report text
  condition_path_surprise.m   per-leg info in condition_path_fwd's shape (hit, S2, S3, partner), passes and cond(J)
  check_scenario_tool.py  S5's caller list (the sequencer and the probe), the new S9
  specs/EXAMPLE_policy_rate_MCE_surprise.json   the landing-set example (K = 4)
  README.md, OPERATOR_GUIDE.md, BATTERY_TIERS.md, DISCLOSURES.txt line 9, KNOWN_LIMITATIONS_body.md
"""
import sys, os, json
root = sys.argv[sys.argv.index('--root') + 1] if '--root' in sys.argv else os.getcwd()
A = os.path.join(root, 'auspac'); DB = os.path.join(root, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07')
def edit(path, pairs):
    s = open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, f'{path}: anchor not unique/present: {old[:80]!r}'
        s = s.replace(old, new)
    open(path, 'w', encoding='utf-8').write(s); print('edited', os.path.relpath(path, root))

# ---- condition_path_surprise.m: per-leg info in condition_path_fwd's shape
edit(os.path.join(A, 'scenario', 'condition_path_surprise.m'), [
("""Fk = F; nsolves = 0;
for k = 1:K""",
"""Fk = F; nsolves = 0; legi = cell(K, 1); passes = zeros(K, 1); condJ = zeros(K, 1);
for k = 1:K"""),
("""    steps(end+1) = struct('k', k, 'solves', infok.solves + 1, 'passes', infok.passes, 'worst_relres', max(infok.worst_relres, d0k.relres), ...
                          'hit', max([infok.leg.hit]), 'target', tgt); %#ok<AGROW>
end
oos = struct('endo_simul', real);
info = struct('K', K, 'beliefs', opts.beliefs, 'solves', nsolves, 'steps', steps, 'worst_relres', max([steps.worst_relres]), 'worst_hit', max([steps.hit]));""",
"""    steps(end+1) = struct('k', k, 'solves', infok.solves + 1, 'passes', infok.passes, 'worst_relres', max(infok.worst_relres, d0k.relres), ...
                          'hit', max([infok.leg.hit]), 'target', tgt); %#ok<AGROW>
    legi{k} = infok.leg; passes(k) = infok.passes; condJ(k) = infok.condJ;
end
oos = struct('endo_simul', real);
info = struct('K', K, 'beliefs', opts.beliefs, 'solves', nsolves, 'steps', steps, 'worst_relres', max([steps.worst_relres]), 'worst_hit', max([steps.hit]), ...
              'passes', max(passes), 'condJ', max(condJ));
for j = 1:numel(legs)                                        % per-leg report in condition_path_fwd's shape: the worst step's hit, every step's S3
    h = max(arrayfun(@(k) legi{k}(j).hit, 1:K));
    info.leg(j) = struct('hit', h, 'S2', h < 1e-9, 'S3', all(arrayfun(@(k) legi{k}(j).S3, 1:K)), 'partner', legi{1}(j).partner);
end"""),
])

# ---- scenario_run.m: the optional credibility field
edit(os.path.join(A, 'scenario', 'scenario_run.m'), [
("""L = S.legs; if ~isstruct(L), L = [L{:}]; end""",
"""% ROW DB8.1 (register §1.-766): `credibility` is OPTIONAL -- 'announced' (the default: the whole path known and believed at launch) or
% 'surprise' (a sequence of one-quarter surprises, condition_path_surprise.m); a forward-regime field, refused for R0, which has no
% announcement to make (every R0 path is realised quarter by quarter with the belief partner as its only expectation channel).
cred_ = 'announced'; if isfield(S, 'credibility'), cred_ = S.credibility; end
assert(any(strcmp(cred_, {'announced', 'surprise'})), 'scenario_run C-SPEC: credibility must be ''announced'' or ''surprise'' (got ''%s'')', cred_);
assert(~(strcmp(S.regime, 'R0') && strcmp(cred_, 'surprise')), 'scenario_run C-SPEC: credibility ''surprise'' is a forward-regime field (MCE / HY); R0 has no announcement to make');
S.credibility = cred_;
L = S.legs; if ~isstruct(L), L = [L{:}]; end"""),
])

# ---- scenario_run_fwd.m: the surprise route
edit(os.path.join(A, 'scenario', 'scenario_run_fwd.m'), [
("""% of the same name is deleted. The paths are ANNOUNCED AT THE LAUNCH QUARTER AND FULLY CREDIBLE (condition_path_fwd.m's header).""",
"""% of the same name is deleted. The paths are ANNOUNCED AT THE LAUNCH QUARTER AND FULLY CREDIBLE (condition_path_fwd.m's header) unless the
% spec says `credibility: surprise` (ROW DB8.1, register §1.-766): then the path is imposed as a SEQUENCE OF ONE-QUARTER SURPRISES
% (condition_path_surprise.m: K perfect-foresight problems, each launched from the realised state with only that quarter's leg value
% known), the ANNOUNCED twin is solved on the same baseline and published beside it as deviations_announced.csv, and two more walls apply:
% C-EQ-S (a one-quarter surprise equals the announced one-quarter path to 1e-9 -- the same problem by construction, the control) and
% C-SEQ (printed, no bar: the announced-minus-surprise difference on GDP, the u-gap and the rate, the forward-guidance effect)."""),
("""for f = {'baseline.csv', 'scenario.csv', 'bands.csv'}, if isfile(fullfile(odir, f{1})), delete(fullfile(odir, f{1})); end, end""",
"""for f = {'baseline.csv', 'scenario.csv', 'bands.csv'}, if isfile(fullfile(odir, f{1})), delete(fullfile(odir, f{1})); end, end
surp = isfield(S, 'credibility') && strcmp(S.credibility, 'surprise');   % ROW DB8.1
if ~surp && isfile(fullfile(odir, 'deviations_announced.csv')), delete(fullfile(odir, 'deviations_announced.csv')); end"""),
("""[oo1, ~, info] = condition_path_fwd(F, L, struct('beliefs', S.beliefs));
% ---- C-EQ""",
"""[oo1, ~, info] = condition_path_fwd(F, L, struct('beliefs', S.beliefs));
Ksurp = 0; ceqs = NaN;
if surp                                                   % ROW DB8.1: the announced solve above becomes the TWIN; the surprise sequence is published
    ooAnn = oo1;
    Ksurp = L(1).window(2); assert(Ksurp <= 16, 'scenario_run C-SPEC: a surprise sequence runs at most 16 quarters (K = %d; register §1.-766)', Ksurp);
    [oo1, info] = condition_path_surprise(F, L, struct('beliefs', S.beliefs));
end
% ---- C-EQ"""),
("""ooc = condition_path_fwd(F, leg1, struct('beliefs', 'partnered'));
aa = F.a;""",
"""ooc = condition_path_fwd(F, leg1, struct('beliefs', 'partnered'));
if surp                                                   % C-EQ-S: the one-quarter surprise IS the one-quarter announced path (the identity control)
    oos1 = condition_path_surprise(F, leg1, struct('beliefs', 'partnered'));
    Ws = F.mlP + (1:160); iYs = find(strcmp(F.enames, 'AU_YER')); iUs = find(strcmp(F.enames, 'AU_U_GAP'));
    ceqs = max(abs(oos1.endo_simul(iYs, Ws) - ooc.endo_simul(iYs, Ws)) ./ ooc.endo_simul(iYs, Ws)) + max(abs(oos1.endo_simul(iUs, Ws) - ooc.endo_simul(iUs, Ws)));
end
aa = F.a;"""),
("""D = D(1:H, :);
qlab = strings((last+1):(last+H)); qlab = qlab(:);
writetable(array2table(D, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations.csv'), 'WriteRowNames', true);""",
"""D = D(1:H, :);
qlab = strings((last+1):(last+H)); qlab = qlab(:);
writetable(array2table(D, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations.csv'), 'WriteRowNames', true);
if surp                                                   % the ANNOUNCED twin, same baseline, same columns (C-SEQ reads the difference)
    sA = mk(ooAnn); DA = zeros(T, 0);
    for k = 1:size(LEGS, 1), if ~isempty(LEGS{k, 3}), DA(:, end+1) = LEGS{k, 3}(sA, s0); end, end %#ok<AGROW>
    for k = 1:size(ex, 1), DA(:, end+1) = ex{k, 2}(sA, s0); end %#ok<AGROW>
    DA = DA(1:H, :);
    writetable(array2table(DA, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations_announced.csv'), 'WriteRowNames', true);
end"""),
("""S2 = all([info.leg.S2]); S3 = info.leg(1).S3; S4 = all(isfinite(D(:))); CEQ = ceq < 1e-9; ok = S2 && S3 && S4 && CEQ && cct;""",
"""S2 = all([info.leg.S2]); S3 = info.leg(1).S3; S4 = all(isfinite(D(:))); CEQ = ceq < 1e-9; ok = S2 && S3 && S4 && CEQ && cct;
CEQS = ~surp || ceqs < 1e-9; ok = ok && CEQS;"""),
("""rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
     'no-shock solve; no level is published. The path is ANNOUNCED AT %s AND FULLY CREDIBLE (perfect foresight).\\n'], S.regime, char(strings(last+1)));""",
"""if surp
    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
         'no-shock solve; no level is published. The path is a SEQUENCE OF UNANNOUNCED SURPRISES from %s (K = %d one-quarter perfect-foresight ' ...
         'problems, each launched from the realised state of the last with only that quarter''s value known; register §1.-766); the ANNOUNCED ' ...
         'twin on the same baseline is deviations_announced.csv and the C-SEQ block below is their difference, the forward-guidance effect.\\n'], ...
        S.regime, char(strings(last+1)), Ksurp);
else
    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
         'no-shock solve; no level is published. The path is ANNOUNCED AT %s AND FULLY CREDIBLE (perfect foresight).\\n'], S.regime, char(strings(last+1)));
end"""),
("""rep('WALLS: S2 %d | S3 %d | S4 %d | RELRES max %.2e (wall 1e-10) | C-EQ %d (%.2e) | C-CT %d (GDP peak %+.4f @Q%d vs class table %+.4f) | solves %d | Newton passes %d | cond(J) %.3g\\n', ...
    S2, S3, S4, max(info.worst_relres, da.relres), CEQ, ceq, cct, gpk, qg, ctv, info.solves, info.passes, info.condJ);""",
"""rep('WALLS: S2 %d | S3 %d | S4 %d | RELRES max %.2e (wall 1e-10) | C-EQ %d (%.2e) | C-CT %d (GDP peak %+.4f @Q%d vs class table %+.4f) | solves %d | Newton passes %d | cond(J) %.3g%s\\n', ...
    S2, S3, S4, max(info.worst_relres, da.relres), CEQ, ceq, cct, gpk, qg, ctv, info.solves, info.passes, info.condJ, ...
    ifelse_(surp, sprintf(' | C-EQ-S %d (%.2e) | K %d', CEQS, ceqs, Ksurp), ''));
if surp                                                   % C-SEQ (printed, no bar): announced minus surprise, the forward-guidance effect
    Qs = [1 4 8 12]; Qs = Qs(Qs <= H);
    rep('C-SEQ (no bar): ANNOUNCED minus SURPRISE, same conditioned levels, different expectations   %s   | max |diff| (@Q)\\n', sprintf('%9s', strcat('Q', string(Qs))));
    for k = 1:numel(names)
        dd = DA(:, k) - D(:, k); [~, im] = max(abs(dd)); rep('  %-32s%s   | %+9.4f @Q%d\\n', names{k}, sprintf('%+9.4f', dd(Qs)), dd(im), im);
    end
end"""),
])

# ---- Check SCN: S5's caller list, S9
edit(os.path.join(A, 'aux', 'check_scenario_tool.py'), [
("""  S8  DISCLOSURE COUNT (row DB6.7): every example and optimal-control report carries exactly as many numbered disclosure lines as
      DISCLOSURES.txt has; a report written before the list changed is stale and must be re-run.
Prints one CHECK line; exit 1 on any finding. MATLAB-free.\"\"\"""",
"""  S8  DISCLOSURE COUNT (row DB6.7): every example and optimal-control report carries exactly as many numbered disclosure lines as
      DISCLOSURES.txt has; a report written before the list changed is stale and must be re-run.
  S9  SURPRISE SEQUENCE (row DB8, register §1.-766, 2026-10-09). condition_path_surprise is defined only in
      auspac/scenario/condition_path_surprise.m and called only by scenario_run_fwd.m and the probe that walls it (probes/surprise_probe.m,
      the K = 1 identity control); it wraps condition_path_fwd, so S5's caller list names it and the probe. Every spec with
      `credibility: surprise` is a forward spec whose report carries the token `SEQUENCE OF UNANNOUNCED SURPRISES`, the wall `C-EQ-S 1`
      and a `C-SEQ` block, and whose out/ folder holds deviations_announced.csv (the announced twin) and no level file; at least one
      landing-set example (EXAMPLE_*.json) is a surprise spec, so the identity wall is run on the live model at every landing.
Prints one CHECK line; exit 1 on any finding. MATLAB-free.\"\"\""""),
("""if callers != ['auspac/scenario/optcontrol_run.m', 'auspac/scenario/scenario_run_fwd.m']:
    f.append(f'S5 condition_path_fwd is called from {callers} (expected scenario_run_fwd.m and optcontrol_run.m)')""",
"""if callers != ['auspac/probes/surprise_probe.m', 'auspac/scenario/condition_path_surprise.m', 'auspac/scenario/optcontrol_run.m', 'auspac/scenario/scenario_run_fwd.m']:
    f.append(f'S5 condition_path_fwd is called from {callers} (expected scenario_run_fwd.m, optcontrol_run.m, the surprise sequencer and its probe; S9)')"""),
("""if f:
    for x in f: print('  ' + x)
    print(f'CHECK SCN (scenario tool): FAIL ({len(f)} finding(s))'); sys.exit(1)""",
"""# S9 (row DB8, register §1.-766): the surprise sequencer is one file with two callers; every surprise spec is walled and carries its twin.
if definers('condition_path_surprise') != ['auspac/scenario/condition_path_surprise.m']:
    f.append(f"S9 condition_path_surprise is defined in {definers('condition_path_surprise')} (expected exactly auspac/scenario/condition_path_surprise.m)")
scallers = sorted(str(p.relative_to(R)) for p in T.rglob('*.m') if '/+' not in str(p) and p.name != 'condition_path_surprise.m'
                  and re.search(r'(?m)^[^%\\n]*\\bcondition_path_surprise\\(', p.read_text(errors='replace')))
if scallers != ['auspac/probes/surprise_probe.m', 'auspac/scenario/scenario_run_fwd.m']:
    f.append(f'S9 condition_path_surprise is called from {scallers} (expected scenario_run_fwd.m and probes/surprise_probe.m)')
nsurp = 0
for sp in sorted((SC/'specs').glob('*.json')):
    s = json.loads(sp.read_text())
    if s.get('credibility', 'announced') != 'surprise': continue
    if s.get('regime') not in ('MCE', 'HY'): f.append(f"S9 {sp.name}: credibility surprise on regime {s.get('regime')} (forward regimes only)"); continue
    if sp.name.startswith('EXAMPLE_'): nsurp += 1
    rp = SC/'out'/s['name']/'report.txt'
    if not rp.exists(): continue                      # S3 already reports a missing landing-set report
    rt = rp.read_text(errors='replace')
    if 'SEQUENCE OF UNANNOUNCED SURPRISES' not in rt: f.append(f"S9 {s['name']}: report lacks the surprise token")
    if 'C-EQ-S 1 (' not in rt: f.append(f"S9 {s['name']}: report lacks the passing identity wall C-EQ-S 1")
    if 'C-SEQ (no bar)' not in rt: f.append(f"S9 {s['name']}: report lacks the C-SEQ block")
    if not (SC/'out'/s['name']/'deviations_announced.csv').exists(): f.append(f"S9 {s['name']}: no deviations_announced.csv (the announced twin)")
if nsurp == 0: f.append('S9 no landing-set example carries credibility surprise (the identity wall is not run at a landing)')
if f:
    for x in f: print('  ' + x)
    print(f'CHECK SCN (scenario tool): FAIL ({len(f)} finding(s))'); sys.exit(1)"""),
("""f'({globals().get("nfwd", 0)} forward, deviations only); {len(ocspecs)} optimal-control report(s) on the record model, one forward setup')""",
"""f'({globals().get("nfwd", 0)} forward, deviations only, {nsurp} surprise sequence(s) walled by the K = 1 identity); {len(ocspecs)} optimal-control report(s) on the record model, one forward setup')"""),
])

# ---- the landing-set example
spec = {"name": "EXAMPLE_policy_rate_MCE_surprise", "regime": "MCE", "credibility": "surprise",
        "description": "+100 bp annualised held for four quarters as a SEQUENCE OF UNANNOUNCED SURPRISES (full MCE; row DB8, register §1.-766): four one-quarter perfect-foresight problems, each launched from the realised state; the announced twin (EXAMPLE_policy_rate_MCE) is published beside it as deviations_announced.csv; deviations only (R9-P)",
        "H": 40, "res_carry": "rebase", "trend": True, "beliefs": "partnered",
        "legs": [{"var": "AU_I_GAP", "instrument": "res_AU_I_GAP", "mode": "delta", "path": [0.25, 0.25, 0.25, 0.25], "window": [1, 4]}],
        "bands": "none", "draws": 0, "seed": 20260929}
sp = os.path.join(A, 'scenario', 'specs', 'EXAMPLE_policy_rate_MCE_surprise.json'); assert not os.path.exists(sp)
json.dump(spec, open(sp, 'w'), indent=2, ensure_ascii=False); open(sp, 'a').write('\n'); print('wrote', os.path.relpath(sp, root))

# ---- docs
edit(os.path.join(A, 'scenario', 'README.md'), [
("""- **What a path means.** Agents see the whole conditioned path at the launch quarter and believe it: an announced, fully credible path
  (perfect foresight), the forward-guidance reading. A sequence of unannounced surprises is a different experiment and is not built.""",
"""- **What a path means.** By default (`"credibility": "announced"`, or the field absent) agents see the whole conditioned path at the
  launch quarter and believe it: an announced, fully credible path (perfect foresight), the forward-guidance reading. With
  `"credibility": "surprise"` (row DB8, register §1.-766) the same path is imposed as a **sequence of unannounced surprises**: for a
  window of K quarters, K perfect-foresight problems, the k-th launched at quarter k from the realised state of the (k−1)-th with only
  quarter k's value known and the rest of the path at its no-shock value (`condition_path_surprise.m`); the conditioned LEVELS are the
  same in both conventions, only what agents knew when differs, and the announced twin is published beside the surprise path as
  `deviations_announced.csv` with their difference (the forward-guidance effect) printed in the report's C-SEQ block. These are the two
  conventions the class papers draw side by side. K ≤ 16; the field is refused for R0, which has no announcement to make."""),
("""- **Walls.** S2 (hit < 1e-9), S3, S4, every solve inside the 1e-10 correctness wall, **C-EQ** (a conditioned one-quarter +100 bp path
  equals the directly fired eps_i arm to 1e-9) and **C-CT** (that arm's GDP peak equals the published class table's cell for the
  regime, to its printed precision).
- **Cost.** One forward solve per conditioned (leg, quarter), plus the base, the Newton passes and the two tie-backs; see the example
  reports for the measured solve counts.""",
"""- **Walls.** S2 (hit < 1e-9), S3, S4, every solve inside the 1e-10 correctness wall, **C-EQ** (a conditioned one-quarter +100 bp path
  equals the directly fired eps_i arm to 1e-9) and **C-CT** (that arm's GDP peak equals the published class table's cell for the
  regime, to its printed precision). A surprise run adds **C-EQ-S** (a one-quarter surprise equals the announced one-quarter path to
  1e-9: the same problem by construction, so a miss is a construction error in the state hand-over) and prints **C-SEQ** (no bar).
- **Cost.** One forward solve per conditioned (leg, quarter), plus the base, the Newton passes and the two tie-backs; see the example
  reports for the measured solve counts. A surprise sequence costs about K times an announced run of one quarter (per quarter: one
  no-shock-from-state solve, one Jacobian column per leg and the Newton passes) plus the announced twin and the C-EQ-S control; the
  MCE example (K = 4) runs in about 5 minutes against 3 for its announced twin."""),
("""- No sequence of unannounced surprises in the forward regimes, no forward-regime levels, no forward-regime bands.""",
"""- No forward-regime levels, no forward-regime bands, and no PARTIAL credibility: a path is either announced and fully believed or a
  sequence of surprises each fully believed when it arrives (`credibility`); a weight between the two is not built."""),
])
edit(os.path.join(A, 'OPERATOR_GUIDE.md'), [
("""- `regime`: `R0` for a what-if deviation around the forecast of record (levels, deviations and optional bands are written); `MCE` or
  `HY` for an announced, fully credible path under forward expectations (deviations only).""",
"""- `regime`: `R0` for a what-if deviation around the forecast of record (levels, deviations and optional bands are written); `MCE` or
  `HY` for a path under forward expectations (deviations only).
- `credibility` (forward regimes only, optional): `announced` (the default: the whole path is known and believed at launch) or
  `surprise` (the path arrives one quarter at a time, each quarter a surprise; the announced twin is written beside it as
  `deviations_announced.csv` and the report's C-SEQ block prints the difference). Use `surprise` for a rate path the market does not
  yet know; the two together bracket the forward-guidance effect."""),
("""| 6 | Re-run the six landing example scenarios so the scenario tool's freshness check passes on the new model | `for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s; done` | ~15 min |""",
"""| 6 | Re-run the seven landing example scenarios so the scenario tool's freshness check passes on the new model | `for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s; done` | ~20 min |"""),
("""**A scenario** is a JSON spec in `auspac/scenario/specs/`. Copy one of the six `EXAMPLE_*.json` files, change the name and the legs, and run:""",
"""**A scenario** is a JSON spec in `auspac/scenario/specs/`. Copy one of the seven `EXAMPLE_*.json` files, change the name and the legs, and run:"""),
])
edit(os.path.join(A, 'BATTERY_TIERS.md'), [
("""  row DB0.5, register §1.-737): the six `EXAMPLE_*` specs run with `bands: none` as the **landing set**
  (≈ 15 min: R0 22 s each, MCE/HY 3 min each) and S3 requires them on the live model;""",
"""  row DB0.5, register §1.-737): the `EXAMPLE_*` specs run with `bands: none` as the **landing set**
  (six until row DB8, seven since 2026-10-09 with `EXAMPLE_policy_rate_MCE_surprise`, register §1.-766; ≈ 20 min: R0 22 s each, MCE/HY 3 min
  each, the surprise sequence about 5) and S3 requires them on the live model;"""),
])
edit(os.path.join(A, 'scenario', 'DISCLOSURES.txt'), [
("""9. Forward-regime scenarios (regime MCE or HY) are paths ANNOUNCED AT LAUNCH AND FULLY CREDIBLE (perfect foresight), reported only as deviations from that regime's own no-shock path, never as levels and without bands (R9-P, §1.-314); the MCE and HY no-shock paths use different baseline calibration pairs (ref and default), and a sequence of unannounced surprises is not available (§1.-697).""",
"""9. Forward-regime scenarios (regime MCE or HY) are reported only as deviations from that regime's own no-shock path, never as levels and without bands (R9-P, §1.-314); the MCE and HY no-shock paths use different baseline calibration pairs (ref and default) (§1.-697). A path is either ANNOUNCED AT LAUNCH AND FULLY CREDIBLE (perfect foresight, the default) or a SEQUENCE OF UNANNOUNCED SURPRISES (`credibility: surprise`, each quarter's value a surprise believed fully when it arrives, the announced twin published beside it; on +100 bp held four quarters in MCE the two GDP paths differ by at most 0.03 pp); PARTIAL credibility, a weight between the two, is not built (§1.-766)."""),
])
edit(os.path.join(DB, 'KNOWN_LIMITATIONS_body.md'), [
("""MCE for announced, fully credible paths under model-consistent expectati""",
"""MCE for announced, fully credible paths or sequences of unannounced surprises (`credibility`, §1.-766) under model-consistent expectati"""),
])
print('apply_DB8: done')
