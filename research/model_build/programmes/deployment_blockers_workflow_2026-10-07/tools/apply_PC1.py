#!/usr/bin/env python3
"""apply_PC1.py -- ROW PC1 (register §1.-783): PARTIAL CREDIBILITY for forward-regime conditioned paths, in the scenario tool only (no
model change). A spec may set `credibility` to a number c strictly between 0 and 1: each quarter's leg value is delivered (driven to the
announced level, as in the surprise sequence), and agents expect c x the ANNOUNCED run's instrument path for the window quarters still to
come (certainty-equivalent; the remainder at no-shock otherwise). c = 1 is the announced run and c = 0 the surprise sequence, both exactly:
the probe walls both identities (C-CRED1, C-CRED0). Anchors asserted once each. Usage: python3 apply_PC1.py [--root <repo>]"""
import sys, pathlib, json
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else pathlib.Path(__file__).resolve().parents[5]
def rep(rel, old, new):
    p = root / rel; s = p.read_text(encoding='utf-8'); assert s.count(old) == 1, (rel, old[:90]); p.write_text(s.replace(old, new), encoding='utf-8'); print('edited', rel)

# ---- 1. the sequencer
rep('auspac/scenario/condition_path_surprise.m',
    "% INPUTS  F as condition_path_fwd (T, a, mlP, enames, xnames, solve, oo0); legs with mode 'delta' and window [1 K] (every leg the same\n%         window; one or more legs); opts.beliefs REQUIRED ('partnered'|'naive'), opts.tol (1e-10).",
    "% ROW PC1 (register §1.-783): PARTIAL CREDIBILITY. opts.credibility = c in [0, 1] (default 0) with opts.Uann, the ANNOUNCED run's\n"
    "% instrument path (its a1.Xall minus F.a.Xall, rows = quarters): in problem k agents expect c x Uann for quarters k+1..K (certainty-\n"
    "% equivalent expectation of an announcement believed with weight c), while quarter k is still driven to the announced level. c = 0 is\n"
    "% the surprise sequence (the code path is unchanged) and c = 1 reproduces the announced run (the announced path solves every problem\n"
    "% along it); probes/surprise_probe.m walls both (C-CRED0, C-CRED1).\n"
    "% INPUTS  F as condition_path_fwd (T, a, mlP, enames, xnames, solve, oo0); legs with mode 'delta' and window [1 K] (every leg the same\n%         window; one or more legs); opts.beliefs REQUIRED ('partnered'|'naive'), opts.tol (1e-10); opts.credibility, opts.Uann (PC1).")
rep('auspac/scenario/condition_path_surprise.m',
    "K = w2(1); mlP = F.mlP;\n",
    "K = w2(1); mlP = F.mlP;\n"
    "cred = 0; if isfield(opts, 'credibility') && ~isempty(opts.credibility), cred = opts.credibility; end   % ROW PC1\n"
    "assert(isscalar(cred) && cred >= 0 && cred <= 1, 'condition_path_surprise: credibility must lie in [0, 1]');\n"
    "if cred > 0, assert(isfield(opts, 'Uann') && size(opts.Uann, 1) >= K && size(opts.Uann, 2) == size(F.a.Xall, 2), ...\n"
    "                    'condition_path_surprise: credibility > 0 needs opts.Uann, the announced run''s instrument path (rows >= K)'); end\n")
rep('auspac/scenario/condition_path_surprise.m',
    "    ak.Xbase = ak.Xall;\n",
    "    ak.Xbase = ak.Xall;\n"
    "    if cred > 0 && k < K                                   % ROW PC1: the window quarters still to come, expected at c x the announced instruments\n"
    "        ak.Xall(2:(K - k + 1), :) = ak.Xall(2:(K - k + 1), :) + cred*opts.Uann((k + 1):K, :);\n"
    "    end\n")
rep('auspac/scenario/condition_path_surprise.m',
    "info = struct('K', K, 'beliefs', opts.beliefs, 'solves', nsolves,",
    "info = struct('K', K, 'credibility', cred, 'beliefs', opts.beliefs, 'solves', nsolves,")

# ---- 2. spec validation
rep('auspac/scenario/scenario_run.m',
    "assert(any(strcmp(cred_, {'announced', 'surprise'})), 'scenario_run C-SPEC: credibility must be ''announced'' or ''surprise'' (got ''%s'')', cred_);\n"
    "assert(~(strcmp(S.regime, 'R0') && strcmp(cred_, 'surprise')), 'scenario_run C-SPEC: credibility ''surprise'' is a forward-regime field (MCE / HY); R0 has no announcement to make');",
    "% ROW PC1 (register §1.-783): or a NUMBER c strictly between 0 and 1 -- partial credibility (0 = surprise, 1 = announced; the two\n"
    "% words are the endpoints, so a number at either end is refused as ambiguous).\n"
    "if isnumeric(cred_)\n"
    "    assert(isscalar(cred_) && cred_ > 0 && cred_ < 1, 'scenario_run C-SPEC: a numeric credibility must lie strictly between 0 and 1 (use ''surprise'' or ''announced'' for the endpoints)');\n"
    "else\n"
    "    assert(any(strcmp(cred_, {'announced', 'surprise'})), 'scenario_run C-SPEC: credibility must be ''announced'', ''surprise'' or a number in (0, 1) (got ''%s'')', cred_);\n"
    "end\n"
    "assert(~(strcmp(S.regime, 'R0') && ~(ischar(cred_) && strcmp(cred_, 'announced'))), 'scenario_run C-SPEC: credibility other than ''announced'' is a forward-regime field (MCE / HY); R0 has no announcement to make');")

# ---- 3. the forward route
F_ = 'auspac/scenario/scenario_run_fwd.m'
rep(F_, "surp = isfield(S, 'credibility') && strcmp(S.credibility, 'surprise');   % ROW DB8.1\n",
        "credv = 1;                                                % ROW DB8.1 / PC1: 1 announced, 0 surprise, (0,1) partial credibility\n"
        "if isfield(S, 'credibility'), if isnumeric(S.credibility), credv = S.credibility; elseif strcmp(S.credibility, 'surprise'), credv = 0; end, end\n"
        "surp = credv < 1; partial = surp && credv > 0;\n")
rep(F_, "[oo1, ~, info] = condition_path_fwd(F, L, struct('beliefs', S.beliefs));\n",
        "[oo1, aAnn, info] = condition_path_fwd(F, L, struct('beliefs', S.beliefs));\n")
rep(F_, "    [oo1, info] = condition_path_surprise(F, L, struct('beliefs', S.beliefs));\n",
        "    [oo1, info] = condition_path_surprise(F, L, struct('beliefs', S.beliefs, 'credibility', credv, 'Uann', aAnn.Xall - F.a.Xall));\n")
rep(F_, "if surp\n    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...\n"
        "         'no-shock solve; no level is published. The path is a SEQUENCE OF UNANNOUNCED SURPRISES",
        "if partial\n    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...\n"
        "         'no-shock solve; no level is published. The path is a PARTIALLY CREDIBLE ANNOUNCEMENT, credibility %.3g, from %s (K = %d ' ...\n"
        "         'one-quarter perfect-foresight problems: each quarter''s value is delivered, and agents expect %.3g x the announced instrument path for the ' ...\n"
        "         'quarters still to come; 0 = a sequence of surprises, 1 = announced; register §1.-783); the ANNOUNCED twin on the same baseline is ' ...\n"
        "         'deviations_announced.csv and the C-SEQ block below is their difference.\\n'], S.regime, credv, char(strings(last+1)), Ksurp, credv);\n"
        "elseif surp\n    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...\n"
        "         'no-shock solve; no level is published. The path is a SEQUENCE OF UNANNOUNCED SURPRISES")
rep(F_, "    rep('C-SEQ (no bar): ANNOUNCED minus SURPRISE, same conditioned levels, different expectations   %s   | max |diff| (@Q)\\n', sprintf('%9s', strcat('Q', string(Qs))));",
        "    rep('C-SEQ (no bar): ANNOUNCED minus %s, same conditioned levels, different expectations   %s   | max |diff| (@Q)\\n', ifelse_(partial, sprintf('PARTIAL (c = %.3g)', credv), 'SURPRISE'), sprintf('%9s', strcat('Q', string(Qs))));")

# ---- 4. the probe: C-CRED1 and C-CRED0 identities, c = 0.5 printed
rep('auspac/probes/surprise_probe.m',
    "rep('\\nSURPRISE PROBE: %s\\n', ternary_(ok, 'PASS', 'FAIL'));",
    "% ---- ROW PC1 (register §1.-783): partial credibility. C-CRED1: c = 1 reproduces the announced K = 4 run; C-CRED0: c = 0 given explicitly\n"
    "% (with Uann) reproduces the surprise sequence -- both walls 1e-8 (relative GDP, absolute u-gap) over 160 quarters; c = 0.5 printed.\n"
    "[~, aA4] = condition_path_fwd(F, leg4, struct('beliefs', 'partnered')); U4 = aA4.Xall - F.a.Xall;\n"
    "[ooC1, infC1] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 1, 'Uann', U4));\n"
    "[ooC0, infC0] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 0, 'Uann', U4));\n"
    "[ooCh, infCh] = condition_path_surprise(F, leg4, struct('beliefs', 'partnered', 'credibility', 0.5, 'Uann', U4));\n"
    "e1 = max(abs(ooC1.endo_simul(iY, Wc) - ooA4.endo_simul(iY, Wc)) ./ ooA4.endo_simul(iY, Wc)) + max(abs(ooC1.endo_simul(iU, Wc) - ooA4.endo_simul(iU, Wc)));\n"
    "e0 = max(abs(ooC0.endo_simul(iY, Wc) - ooS4.endo_simul(iY, Wc)) ./ ooS4.endo_simul(iY, Wc)) + max(abs(ooC0.endo_simul(iU, Wc) - ooS4.endo_simul(iU, Wc)));\n"
    "ccred = e1 <= 1e-8 && e0 <= 1e-8 && max([infC1.worst_relres, infC0.worst_relres, infCh.worst_relres]) < 1e-10; ok = ok && ccred;\n"
    "gH = gdev(ooCh); fr = (gA - gH) ./ (gA - gS); fr(abs(gA - gS) < 1e-6) = NaN;\n"
    "rep('C-CRED (K = 4, row PC1): c = 1 vs announced %.2e, c = 0 vs surprise %.2e (wall 1e-8 each) : %s | c = 0.5 GDP %% dev Q1/4/8/12 %s; share of the forward-guidance effect removed (announced->c) median %.2f over the quarters where it exceeds 1e-6\\n', ...\n"
    "    e1, e0, string(ccred), mat2str(gH(q), 4), median(fr, 'omitnan'));\n"
    "rep('\\nSURPRISE PROBE: %s\\n', ternary_(ok, 'PASS', 'FAIL'));")

# ---- 5. Check SCN S9: numeric credibility = a forward spec with the partial token, C-EQ-S 1, C-SEQ and the twin
rep('auspac/aux/check_scenario_tool.py',
    "    if s.get('credibility', 'announced') != 'surprise': continue\n",
    "    cr = s.get('credibility', 'announced')\n"
    "    if isinstance(cr, (int, float)) and not isinstance(cr, bool):   # ROW PC1 (register §1.-783): partial credibility\n"
    "        if not (0 < cr < 1): f.append(f\"S9 {sp.name}: numeric credibility {cr} outside (0, 1)\"); continue\n"
    "        if s.get('regime') not in ('MCE', 'HY'): f.append(f\"S9 {sp.name}: partial credibility on regime {s.get('regime')}\"); continue\n"
    "        rp = SC/'out'/s['name']/'report.txt'\n"
    "        if rp.exists():\n"
    "            rt = rp.read_text(errors='replace')\n"
    "            for tok, why in (('PARTIALLY CREDIBLE ANNOUNCEMENT', 'the partial token'), ('C-EQ-S 1 (', 'the passing identity wall C-EQ-S 1'), ('C-SEQ (no bar)', 'the C-SEQ block')):\n"
    "                if tok not in rt: f.append(f\"S9 {s['name']}: report lacks {why}\")\n"
    "            if not (SC/'out'/s['name']/'deviations_announced.csv').exists(): f.append(f\"S9 {s['name']}: no deviations_announced.csv\")\n"
    "        continue\n"
    "    if cr != 'surprise': continue\n")

# ---- 6. the example spec (landing set): the surprise example's spec with credibility 0.5
sp = root / 'auspac/scenario/specs/EXAMPLE_policy_rate_MCE_surprise.json'
s = json.loads(sp.read_text())
s['name'] = 'EXAMPLE_policy_rate_MCE_partial'; s['credibility'] = 0.5
if 'description' in s: s['description'] = 'The surprise example\'s path (+100 bp held four quarters, MCE) announced with credibility 0.5 (row PC1, register §1.-783).'
(root / 'auspac/scenario/specs/EXAMPLE_policy_rate_MCE_partial.json').write_text(json.dumps(s, indent=2) + '\n')
print('wrote specs/EXAMPLE_policy_rate_MCE_partial.json')
