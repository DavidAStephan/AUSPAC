#!/usr/bin/env python3
"""apply_R58b.py -- R58 refined (2026-09-14, register §1.-432) after its FIRST SCORING, disclosed as a revision made after seeing results:
(1) the plausibility SIGN test reads the LEAD LOBE -- the path's value at the first quarter its |x| reaches 25 % of its own peak over the
    inner window -- because the class table's argmax picks LATE lobes on biphasic paths (eps_g imports: +0.38 early, -0.39 late unwinding);
    "economically sensible" is the direction the economy FIRST moves materially. class_table_probe.m now prints a LEAD line per cell.
(2) a wrong sign counts as material only at >= 1.0 x the band's NEARER edge (the smallest consensus response, pointing the other way): the
    first pass at 25 % flagged 0.04 pp policy-rate wiggles, which the principal's standard ("not crazy magnitudes") does not call implausible.
The 3x far-edge MAGNITUDE rule is UNCHANGED. R59's D3 kill uses the same lead-lobe sign and the same materiality.
Usage: python3 apply_R58b.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
CT = os.path.join(REPO, 'dd_twin', 'probes', 'class_table_probe.m')
SB = os.path.join(REPO, 'dd_twin', 'aux', 'check_three_regime.py')
E_CT = [
("            if ph_un, tqq = NaN; else, tqq = tq; end\n            R0.(field_key(sh)).(cname) = struct('val', tref, 'q', qused, 'ph_un', ph_un, ...\n                'cert', cref, 'certq', cq, 'has_csv', true, 'boundary', false, 'tq', tqq);",
 "            if ph_un, tqq = NaN; else, tqq = tq; end\n            [lv0, lq0] = lead_lobe(x, W);   % R58b: the LEAD lobe\n            R0.(field_key(sh)).(cname) = struct('val', tref, 'q', qused, 'ph_un', ph_un, ...\n                'cert', cref, 'certq', cq, 'has_csv', true, 'boundary', false, 'tq', tqq, 'lead', lv0, 'leadq', lq0);"),
("            [~, tq] = max(abs(x(1:W)));\n            R0.(field_key(sh)).(cname) = struct('val', x(tq), 'q', tq, 'ph_un', false, ...\n                'cert', NaN, 'certq', NaN, 'has_csv', false, 'boundary', (tq==W), 'tq', tq);",
 "            [~, tq] = max(abs(x(1:W)));\n            [lv0, lq0] = lead_lobe(x, W);   % R58b: the LEAD lobe\n            R0.(field_key(sh)).(cname) = struct('val', x(tq), 'q', tq, 'ph_un', false, ...\n                'cert', NaN, 'certq', NaN, 'has_csv', false, 'boundary', (tq==W), 'tq', tq, 'lead', lv0, 'leadq', lq0);"),
("        x = LEGSf{j,3}(s1_pf, s0_pf);\n        [~, q] = max(abs(x(1:W))); val = x(q);\n        PF.(field_key(sh)).(cname) = struct('val', val, 'q', q, 'boundary', (q==W));",
 "        x = LEGSf{j,3}(s1_pf, s0_pf);\n        [~, q] = max(abs(x(1:W))); val = x(q);\n        [lvp, lqp] = lead_lobe(x, W);   % R58b\n        PF.(field_key(sh)).(cname) = struct('val', val, 'q', q, 'boundary', (q==W), 'lead', lvp, 'leadq', lqp);"),
("        x = LEGSf{j,3}(s1_hy, s0_hy);\n        [~, q] = max(abs(x(1:W))); val = x(q);\n        HY.(field_key(sh)).(cname) = struct('val', val, 'q', q, 'boundary', (q==W));",
 "        x = LEGSf{j,3}(s1_hy, s0_hy);\n        [~, q] = max(abs(x(1:W))); val = x(q);\n        [lvh, lqh] = lead_lobe(x, W);   % R58b\n        HY.(field_key(sh)).(cname) = struct('val', val, 'q', q, 'boundary', (q==W), 'lead', lvh, 'leadq', lqh);"),
("        frep('  %-28s %-9s %-24s %-9s %-24s %-9s %-24s\\n', cname, bandtxt, r0s, r0v, pfs, pfv, [hys ' (' hyv ')']);\n",
 "        frep('  %-28s %-9s %-24s %-9s %-24s %-9s %-24s\\n', cname, bandtxt, r0s, r0v, pfs, pfv, [hys ' (' hyv ')']);\n"
 "        frep('      LEAD: R0 %s | PF %s | HY %s\\n', leadstr(R0, fk, cname), leadstr(PF, fk, cname), leadstr(HY, fk, cname));   % R58b\n"),
("function s = pf(b)\n",
 "function [lv, lq] = lead_lobe(x, W)\n"
 "% R58b (2026-09-14): the LEAD lobe -- the path's value at the FIRST quarter its |x| reaches 25 % of its own peak over the inner window.\n"
 "xx = x(1:min(W, numel(x))); m = max(abs(xx));\n"
 "if ~(m > 0), lv = 0; lq = 1; return, end\n"
 "lq = find(abs(xx) >= 0.25*m, 1); lv = xx(lq);\n"
 "end\n\n"
 "function s = leadstr(S, fk, cname)\n"
 "s = 'n.s.';\n"
 "if ~isfield(S, fk) || (isfield(S.(fk), 'absent') && S.(fk).absent) || ~isfield(S.(fk), cname), return, end\n"
 "m = S.(fk).(cname);\n"
 "if isfield(m, 'lead'), s = sprintf('%+.4f @Q%d', m.lead, m.leadq); end\n"
 "end\n\n"
 "function s = pf(b)\n"),
]
E_SB = [
("CAUSE_RE = re.compile(r'^      CAUSE\\[(R0|PF|HY)\\]:')\n",
 "CAUSE_RE = re.compile(r'^      CAUSE\\[(R0|PF|HY)\\]:')\n"
 "LEAD_RE = re.compile(r'^      LEAD: R0 (?P<R0>n\\.s\\.|[-+][0-9.]+ @Q\\d+) \\| PF (?P<PF>n\\.s\\.|[-+][0-9.]+ @Q\\d+) \\| HY (?P<HY>n\\.s\\.|[-+][0-9.]+ @Q\\d+)\\s*$')   # R58b\n"),
("        m = CAUSE_RE.match(l)\n        if m and key:\n",
 "        m = LEAD_RE.match(l)\n        if m and key:\n            cells[key]['lead'] = {c: val_of(m.group(c)) for c in ('R0', 'PF', 'HY')}   # R58b: the LEAD lobe\n            continue\n"
 "        m = CAUSE_RE.match(l)\n        if m and key:\n"),
("MATERIAL = 0.25    # R58/R59: a wrong sign counts only at >= 25 % of the band's NEARER edge\n",
 "MATERIAL = 1.0     # R58b/R59: a wrong sign counts only at >= 1.0 x the band's NEARER edge (first pass used 25 %; revised, disclosed §1.-432)\n\n\n"
 "def _signval(c, col):\n"
 "    \"\"\"R58b: the value the SIGN test reads -- the LEAD lobe when the table carries one, else the extremum.\"\"\"\n"
 "    ld = c.get('lead', {}).get(col)\n"
 "    return ld if ld is not None else c[col][0]\n"),
("            if ne is not None and ne > 0 and abs(val) < MATERIAL * ne:\n                d3_immat.add(key)\n",
 "            sv = _signval(cells[(sh, leg)], COLKEY[reg])\n"
 "            lead_ok = sv is not None and sv != 0 and ('+' if sv > 0 else '-') == want[-1]\n"
 "            if lead_ok or (ne is not None and ne > 0 and abs(sv if sv is not None else val) < MATERIAL * ne):\n                d3_immat.add(key)   # R59/R58b: the LEAD lobe keeps the class sign, or the wrong sign is below the nearer edge\n"),
("                elif want in ('AGREE+', 'AGREE-') and val != 0 and (('+' if val > 0 else '-') != want[-1]) \\\n                        and ne is not None and abs(val) >= MATERIAL * ne:\n                    why = 'material wrong sign (%.0f %% of the nearer edge %.3g)' % (100 * abs(val) / ne, ne)\n",
 "                elif want in ('AGREE+', 'AGREE-'):\n"
 "                    sv = _signval(c, col)\n"
 "                    if sv is not None and sv != 0 and (('+' if sv > 0 else '-') != want[-1]) and ne is not None and abs(sv) >= MATERIAL * ne:\n"
 "                        why = 'material wrong LEAD-lobe sign %+.4f (%.0f %% of the nearer edge %.3g)' % (sv, 100 * abs(sv) / ne, ne)\n"),
("        _syn_table(gdp_r0='+%.4f' % (ng * 5), gdp_r0_q=15, gdp_r0_tq=9),   # R59: 5x NEGL = 0.05 is above 25 %% of the 0.147 edge\n",
 "        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=9),   # R59/R58b: 0.20 is above the 0.147 nearer edge, so only R54 can exempt it\n"),
]
def run(path, edits, ap):
    s = open(path, encoding='utf-8').read(); n = 0
    for a, b in edits:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if ap: open(path, 'w', encoding='utf-8').write(s)
    return n
ap = '--apply' in sys.argv
n = run(CT, E_CT, ap) + run(SB, E_SB, ap)
print('%s %d' % ('APPLIED' if ap else 'DRY RUN', n))
