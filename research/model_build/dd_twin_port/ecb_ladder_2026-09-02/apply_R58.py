#!/usr/bin/env python3
"""apply_R58.py -- RULINGS R58/R59 (2026-09-14, register §1.-432), taken by the agent ON THE PRINCIPAL's EXPLICIT INSTRUCTION of 2026-09-14:
"i dont necessarily need IRFs to match other models or production, as long as they are economically sensible and not crazy magnitudes".

R58 -- the exit test becomes ECONOMIC PLAUSIBILITY (D2'). A banded (shock, leg) cell is IMPLAUSIBLE in a regime if
  (a) |x| > 3 x the band's FAR edge  (outside anything the comparator class publishes by a factor that is not model variety), or
  (b) its sign is opposite to an AGREE class consensus AND |x| >= 25 % of the band's NEARER edge (a material wrong sign).
  The programme exit = D1, D2', D3, D4 (anticipation), D5 all PASS; the 80 % class-count and the HY bracket keep printing as DISCLOSURES and no
  longer block. Thresholds set on economics before scoring: the one cell they fail today (eps_i consumption, 4.86x) is disclosed, not passed.
R59 -- clause 3' materiality: a NEWLY lost class sign is scored IMMATERIAL (pinned OPEN, disclosed, NOT a kill) when |x| < 25 % of the band's nearer
  edge; sign-only rows (no edge) keep the kill. R54 (negligibility) and R50 (lobe) are unchanged and checked first.
Selftest: C13 (3x magnitude => D2' NOT MET), C14 (small new wrong sign => IMMATERIAL, no kill), C15 (material new wrong sign => kill);
C11e's after-value moved above the materiality floor so it still isolates R54's clause. Usage: python3 apply_R58.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
P = os.path.join(REPO, 'dd_twin', 'aux', 'check_three_regime.py')
E = [
# ---- R59: materiality in the D3 kill
("        d3_new = sorted(d3_now - pin['D3_OPEN'] - d3_lobe - d3_negl)\n",
 """        # ⚖ R59 (2026-09-14): a NEW sign loss below 25 % of the band's NEARER edge is IMMATERIAL -- pinned OPEN, disclosed, not a kill.
        # Sign-only rows carry no edge and keep the kill. Checked AFTER R54/R50, on whatever those left.
        d3_immat = set()
        for reg, sh, leg, want, val, src in d3_viol:
            key = (reg, sh, leg)
            if key in pin['D3_OPEN'] or key in d3_lobe or key in d3_negl or (sh, leg) not in bands:
                continue
            ne = _edges(bands[(sh, leg)])[0]
            if ne is not None and ne > 0 and abs(val) < MATERIAL * ne:
                d3_immat.add(key)
        d3_new = sorted(d3_now - pin['D3_OPEN'] - d3_lobe - d3_negl - d3_immat)
"""),
("            elif key in d3_negl:\n",
 """            elif key in d3_immat:
                mark = '~'
                note = ('  ⚖ R59 IMMATERIAL, NOT A KILL: |%.4f| < %.0f %% of the nearer band edge' % (val, 100 * MATERIAL))
            elif key in d3_negl:
"""),
# ---- R58: the plausibility section, printed right after D2's (now disclosure) exit line
("        if not allmeet:\n            discl.append('D2 exit criterion not yet met')\n    p('')\n",
 """        if not allmeet:
            discl.append('D2 80 % class count not met (disclosure only since R58)')
    p('')

    # =============================================== D2' ECONOMIC PLAUSIBILITY (R58, the EXIT test)
    p('-' * 94)
    p("D2' ECONOMIC PLAUSIBILITY (R58, 2026-09-14; the principal: 'economically sensible and not crazy magnitudes')")
    p('   IMPLAUSIBLE = |x| > %.0fx the band\\'s FAR edge, or a wrong sign vs an AGREE consensus with |x| >= %.0f %% of the NEARER edge.'
      % (IMPLAUS_X, 100 * MATERIAL))
    p('-' * 94)
    implaus = []
    d2p_ok = None
    if stale:
        p('  NOT MEASURED (see FRESHNESS above).')
    else:
        for (sh, leg), b in sorted(bands.items()):
            c = cells.get((sh, leg))
            if c is None:
                continue
            ne, fe = _edges(b)
            want = b[2]
            for reg in REGIMES:
                col = COLKEY[reg]
                val, _ = c[col]
                if c['absent'][col] or val is None or fe is None:
                    continue
                why = ''
                if abs(val) > IMPLAUS_X * fe:
                    why = 'magnitude %.2fx the far edge %.3g' % (abs(val) / fe, fe)
                elif want in ('AGREE+', 'AGREE-') and val != 0 and (('+' if val > 0 else '-') != want[-1]) \\
                        and ne is not None and abs(val) >= MATERIAL * ne:
                    why = 'material wrong sign (%.0f %% of the nearer edge %.3g)' % (100 * abs(val) / ne, ne)
                if why:
                    implaus.append((reg, sh, leg, val, why))
        for reg, sh, leg, val, why in implaus:
            p('     ⛔ %-4s %s/%s = %+.4f : %s' % (reg, sh, leg, val, why))
        d2p_ok = not implaus
        p("  D2': %s -- %d implausible (cell, regime) instance(s)" % ('PASS' if d2p_ok else 'NOT MET', len(implaus)))
    p('')
"""),
# ---- the token: D2' is the exit line; disclosures no longer block the exit
("        ('D2 class conformance', 'NOT MEASURED' if stale else\n         ('PASS' if not discl or all(not d.startswith('D2') for d in discl) else 'DISCLOSED')),\n",
 "        ('D2\\' plausibility',    'NOT MEASURED' if stale else ('PASS' if d2p_ok else 'NOT MET')),   # R58: the exit test\n"),
("    tok_all = all(v == 'PASS' for n, v in lines[:5])\n    p('')\n    p('THREE-REGIME SCOREBOARD: %s' % (\n        'ALL SIX D-LINES PASS -- THE PROGRAMME\\'S EXIT CONDITION IS MET' if tok_all and\n        not discl else\n",
 "    tok_all = all(v == 'PASS' for n, v in lines[:5])\n    p('')\n    p('THREE-REGIME SCOREBOARD: %s' % (\n        ('EXIT CONDITION MET (R58) -- D1-D5 PASS; DISCLOSED: %s' % ('; '.join(discl) if discl else 'nothing')) if tok_all and\n        not kills else\n"),
# ---- helpers
("def _negl():\n",
 """IMPLAUS_X = 3.0    # R58: |x| beyond 3x the band's FAR edge is implausible
MATERIAL = 0.25    # R58/R59: a wrong sign counts only at >= 25 % of the band's NEARER edge


def _edges(b):
    \"\"\"(nearer, far) absolute band edges; one-sided bands use the finite edge for both. None if no finite edge.\"\"\"
    vs = [abs(float(x)) for x in (b[0], b[1]) if x is not None and float(x) == float(x)]
    if not vs:
        return None, None
    return min(vs), max(vs)


def _negl():
"""),
# ---- selftest: C11e above the materiality floor; C13-C15
("        _syn_table(gdp_r0='+%.4f' % (ng * 3), gdp_r0_q=15, gdp_r0_tq=9),\n",
 "        _syn_table(gdp_r0='+%.4f' % (ng * 5), gdp_r0_q=15, gdp_r0_tq=9),   # R59: 5x NEGL = 0.05 is above 25 %% of the 0.147 edge\n"),
("    # C11b/C11c -- ROW 11.16's FAIL-CLOSED legs.",
 """    # C13-C15 -- R58/R59 (2026-09-14). The synthetic eps_i/gdp_pct band is -0.68..-0.147: nearer 0.147, far 0.68.
    run("C13 a magnitude beyond 3x the far edge makes D2' NOT MET (R58)", _SYN_BANDS,
        _syn_table(gdp_r0='-2.5000'), pin_txt=pinbase, expect_kill=False,
        expect_in=["D2': NOT MET", 'magnitude'])
    run('C14 a NEW small wrong sign (< 25 % of the nearer edge) is IMMATERIAL, not a kill (R59)', _SYN_BANDS,
        _syn_table(gdp_r0='+0.0200', gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.500000 | 9\\n', expect_kill=False,
        expect_in=['R59 IMMATERIAL, NOT A KILL'])
    run('C15 a NEW material wrong sign IS still a kill (R59)', _SYN_BANDS,
        _syn_table(gdp_r0='+0.2000', gdp_r0_q=15, gdp_r0_tq=9),
        pin_txt=pinbase + tw + 'D3_VAL | R0 | eps_i | gdp_pct | -0.500000 | 9\\n', expect_kill=True,
        expect_in=['THE STAGE LOST THIS SIGN'])
    # C11b/C11c -- ROW 11.16's FAIL-CLOSED legs."""),
]
s = open(P, encoding='utf-8').read(); n = 0
for a, b in E:
    if s.count(b) == 1: print('NOOP'); continue
    assert s.count(a) == 1, 'anchor count %d: %r' % (s.count(a), a[:70])
    s = s.replace(a, b); n += 1; print('OK')
if '--apply' in sys.argv: open(P, 'w', encoding='utf-8').write(s); print('APPLIED %d' % n)
else: print('DRY RUN %d' % n)
