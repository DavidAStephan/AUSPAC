#!/usr/bin/env python3
"""oe3_pcdv_switch.py <joint .mod> -- TIER D patch, programme OB row OE3 (specs/OE3_SPEC.md sections 3c and 10; register 1.-1238).

One new switch in the slower commodity part's driver (consumption_joint.mod:2804 on the record b7e77fdc54fb):
    AU_PCDV_L = AU_PCDV_L(-1) + au_oe3_k*(AU_PCOM_BAR - AU_PCOM_BAR(-1)) + res_AU_PCDV_L
au_oe3_k = 1 is the record's law (the NULL patch, control C1); au_oe3_k = 0 makes a NEW change of the commodity trend reach only the immediate
part of AU_S_BAR (D-A, and IO with DEV_SET au_em_a=1.0). On the no-shock path the trend does not change after the launch, so the switch multiplies
zero there and the path is the record's for either value (C2 measures it, tools/oe3_spread_probe.m). No constant and no level moves.

The value comes from the environment, OE3_K (0 or 1; default 1), because run_dev.sh applies DEV_SET BEFORE DEV_PATCH (auspac/run_dev.sh:38-52),
so a DEV_SET cannot reach a parameter this patch declares.
Anchors, each asserted exactly once: (i) the AU_PCDV_L equation; (ii) '^parameters\\n' gains au_oe3_k; (iii) '^model;' is preceded by the assignment.
Refuses: a second application (au_oe3_k already in the file), a name clash with any declared name, a reader of AU_PCDV_L other than AU_PCIB_L's
equation and its own, and the LIVE joint (Tier D edits the workspace copy; a dry run may use a scratch copy).
Prints one line: 'PATCH oe3_pcdv_switch: 3 anchors, au_oe3_k = <k>'. Changes exactly three lines of the file (run_dev.sh's 'edited joint' count)."""
import os, re, sys

LIVE_JOINT = '/Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod'
NEW = 'au_oe3_k'


def declared(t, kw):
    """the names of the first '<kw>\\n ... ;' block (one name per line, as the generated joint writes them)"""
    m = re.search(r'(?m)^' + kw + r'\n(.*?)^;', t, re.S)
    assert m, f'oe3_pcdv_switch: no {kw} block'
    return [l.strip() for l in m.group(1).splitlines() if l.strip()]


def main():
    assert len(sys.argv) == 2, 'usage: oe3_pcdv_switch.py <joint .mod>'
    p = sys.argv[1]
    assert os.path.realpath(p) != os.path.realpath(LIVE_JOINT), 'oe3_pcdv_switch: refusing the LIVE joint (Tier D edits the workspace copy)'
    k = os.environ.get('OE3_K', '1').strip()
    assert k in ('0', '1'), f'oe3_pcdv_switch: OE3_K must be 0 or 1, got {k!r}'
    t = open(p).read()
    assert NEW not in t, f'oe3_pcdv_switch: {NEW} is already in {p} (applied twice?)'
    names = declared(t, 'var') + declared(t, 'varexo') + declared(t, 'parameters')
    clash = [n for n in names if NEW in n or n in NEW]
    assert not clash, f'oe3_pcdv_switch: {NEW} clashes with declared name(s) {clash}'
    # the readers of AU_PCDV_L inside the model block: only AU_PCIB_L's equation and AU_PCDV_L's own (tags and res_AU_PCDV_L are not reads)
    mb = re.search(r'(?m)^model;\n(.*?)^end;', t, re.S)
    assert mb, 'oe3_pcdv_switch: no model; ... end; block'
    rd = [l.strip() for l in mb.group(1).splitlines() if re.search(r'\bAU_PCDV_L\b', l) and not l.strip().startswith('[')]
    assert len(rd) == 2 and rd[0].startswith('AU_PCIB_L =') and rd[1].startswith('AU_PCDV_L ='), \
        f'oe3_pcdv_switch: AU_PCDV_L is read by {len(rd)} model line(s), expected AU_PCIB_L\'s and its own: {[x[:60] for x in rd]}'
    E = [('\tAU_PCDV_L =  AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L;\n',
          '\tAU_PCDV_L =  AU_PCDV_L(-1)+au_oe3_k*(AU_PCOM_BAR-AU_PCOM_BAR(-1))+res_AU_PCDV_L;\n'),
         ('\nparameters\n', '\nparameters\n\tau_oe3_k\n'),
         ('\nmodel;\n', f'\nau_oe3_k = {k};   // ROW OE3 (Tier D only): 1 = the record (a new commodity-trend change reaches the slower part), 0 = it does not\nmodel;\n')]
    for a, b in E:
        assert t.count(a) == 1, f'oe3_pcdv_switch: anchor found {t.count(a)} times (expected 1): {a.strip()[:70]}'
        t = t.replace(a, b)
    assert t.count(NEW) == 3, f'oe3_pcdv_switch: {NEW} occurs {t.count(NEW)} times after the edit (expected 3)'
    open(p, 'w').write(t)
    print(f'PATCH oe3_pcdv_switch: 3 anchors, {NEW} = {k}')


if __name__ == '__main__':
    main()
