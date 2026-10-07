#!/usr/bin/env python3
"""U3 — THE KNIFE-EDGE AUDIT.

⭐ WHY. The T16 ladder stopped because a BINARY guard sat 0.28 % from its threshold, crossed it
on a 0.79 % move, and then printed a CAUSE — "the spiral healed silently" — that its own numbers
did not support. A verdict that flips on noise is bad; a verdict that flips on noise AND narrates
a mechanism is worse, because the narration is what a reader carries away.

⭐ THE QUESTION THIS ANSWERS. Which OTHER auspac guards are close enough to a threshold that the
next landing would flip them, and which of those would narrate a cause when they do?

METHOD. Parse each guard's OWN printed output — not the pins — so every margin is computed with
that guard's own semantics rather than a re-derivation of them. Guards whose verdict is a COUNT or
a SET (Z's defect list, T's adjudications, C's ratchets) expose no continuous margin and are
listed as such rather than silently omitted: ⛔ NO-MARGIN IS A FINDING, NOT A GAP.

margin % = (1 - current/threshold) * 100.  Small margin = close to firing.
"""
import re, subprocess, sys

WARN = 5.0     # flag anything inside this % of its threshold

def run(cmd):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True,
                          cwd='/Users/davidstephan/Documents/AUSPAC').stdout

rows, nomargin = [], []
def add(guard, item, cur, thr, kind, note=''):
    if thr in (0, None) or cur is None:
        return
    m = (1 - abs(cur)/abs(thr)) * 100
    rows.append(dict(guard=guard, item=item, cur=cur, thr=thr, margin=m, kind=kind, note=note))

# ---- CHECK H: identity histories. ZIMIC/CONVENTION ceilings ride a CEIL_SLACK = 2.0 multiplier.
h = run('python3 auspac/aux/check_identity_histories.py')
CEIL_SLACK = 2.0
for m in re.finditer(r'^\s+(\S+)\s+(ZIMIC|CONVENTION)\s+([\d.e+-]+) vs pinned ceiling ([\d.e+-]+)',
                     h, re.M):
    nm, verdict, cur, ceil = m.group(1), m.group(2), float(m.group(3)), float(m.group(4))
    add('H  identity-histories', f'{nm} ({verdict})', cur, ceil*CEIL_SLACK, 'continuous',
        f'pinned ceiling {ceil:.3e}, slack x{CEIL_SLACK:g}')
for m in re.finditer(r'^\s+(\S+)\s+HEAD\s+first obs \S+, tail ([\d.e+-]+) vs wall ([\d.e+-]+)', h, re.M):
    add('H  identity-histories', f'{m.group(1)} (HEAD tail)', float(m.group(2)),
        float(m.group(3)), 'continuous', 'tail vs absolute wall')

# ---- CHECK F: F2 inert share, ratchet monotone DOWNWARD (current must stay <= pinned).
f = run('python3 auspac/aux/check_frozen_states.py')
for m in re.finditer(r'^\s+(\w+)\s+([\d.]+)\s+([\d.]+)%\s+([\d.]+)%', f, re.M):
    add('F  frozen-states', f'{m.group(1)} INERT%', float(m.group(3)), float(m.group(4)),
        'continuous', 'monotone downward')

# ---- BGP coherence: the three walls, from the probe's own report.
b = open('/Users/davidstephan/Documents/AUSPAC/auspac/probes/bgp_coherence_probe_report.txt').read()
for m in re.finditer(r'=\s*([\d.]+)\s*%/q\s*\(WALLED,\s*([\d.]+)', b):
    add('BGP coherence', 'triple leg', float(m.group(1)), float(m.group(2)), 'continuous', 'wall')

# ---- pf_termpe: the 0.45 classification wall. The probe PRINTS its own normalised distance,
# where >= 1.000 refuses. This is the guard that stopped the ladder.
try:
    pf = open('/Users/davidstephan/Documents/AUSPAC/auspac/T16A_pf.log').read()
    seen = set()
    for m in re.finditer(r'pf_termpe: (\S+) \(\S+\) gObs (\S+) -> (\w+) \(distance ([\d.]+)', pf):
        key = (m.group(1), m.group(4))
        if key in seen: continue
        seen.add(key)
        add('pf_termpe (PF)', f'{m.group(1)} -> {m.group(3)}', float(m.group(4)), 1.0,
            'BINARY + NARRATES', f'gObs {m.group(2)}')
except FileNotFoundError:
    pass

# ---- guards with NO continuous margin, named rather than omitted
nomargin += [
 ('Z  equivalence',    'a COUNT of OPEN DEFECT rows (33) against a ratchet at ZERO — set-valued'),
 ('T  auspac-claims',    'a SET of unadjudicated claims — set-valued'),
 ('C  coverage',       'COVERAGE >= 26 and UNADJUDICATED <= 324 — ratchets with enormous headroom'),
 ('X  auspac-structure', 'a SET of OPEN zero-loaded parameters'),
 ('B  belief-fidelity','per-state ratio band (0.5, 2.0) with an H_FLOOR; margin is per-state and '
                       'is reported by the guard itself as `ok`/`scale`'),
 ('U/W',               'currently FAILING BY DESIGN pending the T16 ruling — a margin is meaningless'),
]

L = []
def say(s=''): L.append(s); print(s)
say('='*100)
say('U3 — KNIFE-EDGE AUDIT: which auspac guards sit close enough to a threshold to flip on noise?')
say('='*100)
say(f'flagging anything within {WARN:.0f} % of its threshold\n')
rows.sort(key=lambda r: r['margin'])
say(f'{"guard":24s} {"item":26s} {"current":>12s} {"threshold":>12s} {"margin":>9s}  kind')
say('-'*100)
for r in rows:
    flag = '  ⛔ KNIFE-EDGE' if r['margin'] < WARN else ''
    say(f"{r['guard']:24s} {r['item']:26s} {r['cur']:12.4e} {r['thr']:12.4e} "
        f"{r['margin']:8.2f}%  {r['kind']}{flag}")
say()
tight = [r for r in rows if r['margin'] < WARN]
say(f'⇒ {len(tight)} of {len(rows)} measurable margins are inside {WARN:.0f} %.')
for r in tight:
    say(f'   ⛔ {r["guard"]} / {r["item"]}: margin {r["margin"]:.2f} %  ({r["note"]})')
say()
say('GUARDS WITH NO CONTINUOUS MARGIN — listed, not omitted:')
for g, why in nomargin:
    say(f'   {g:20s} {why}')
open('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/u1_2026-09-01/U3_KNIFE_EDGE_AUDIT.txt','w'
     ).write('\n'.join(L)+'\n')
