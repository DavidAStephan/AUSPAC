#!/usr/bin/env python3
"""make_comment_packets.py -- build per-name context packets for comment authoring.

Usage:  python3 archive/aux/make_comment_packets.py NAME [NAME ...]
        python3 archive/aux/make_comment_packets.py --backlog-reachable [--kind KIND] [--limit N]

Emits markdown to stdout: for each name, its declaration line, the equations it
appears in (verbatim), the comments adjacent to those equations, and any hits in
research/*.md. Read-only.
"""
import argparse
import json
import os
import re
import subprocess

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rp = lambda *a: os.path.join(REPO, *a)
MOD = rp('archive', 'au_pac.mod')
INV = rp('archive', 'aux', 'comment_inventory.json')

LINES = open(MOD).read().splitlines()


def ctx(lineno, before=2, after=0):
    lo, hi = max(1, lineno - before), min(len(LINES), lineno + after)
    return [(i, LINES[i - 1].rstrip()) for i in range(lo, hi + 1)]


def research_hits(name, limit=4):
    """Word-boundary hits in research/*.md -- prior documented reasoning."""
    try:
        out = subprocess.run(
            ['grep', '-rn', '--include=*.md', '-w', name, rp('research')],
            capture_output=True, text=True, timeout=40).stdout
    except Exception:
        return []
    hits = []
    for line in out.splitlines()[:400]:
        try:
            path, ln, text = line.split(':', 2)
        except ValueError:
            continue
        text = text.strip()
        if len(text) < 25:
            continue
        hits.append(f"{os.path.relpath(path, REPO)}:{ln}: {text[:230]}")
        if len(hits) >= limit:
            break
    return hits


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('names', nargs='*')
    ap.add_argument('--backlog-reachable', action='store_true')
    ap.add_argument('--kind')
    ap.add_argument('--limit', type=int)
    a = ap.parse_args()

    recs = {r['name']: r for r in json.load(open(INV))['records']}

    if a.backlog_reachable:
        sel = [r for r in recs.values() if r['in_backlog'] and r['opportunity']]
        if a.kind:
            sel = [r for r in sel if r['kind'] == a.kind]
        sel.sort(key=lambda r: r['name'])
        if a.limit:
            sel = sel[:a.limit]
        names = [r['name'] for r in sel]
    else:
        names = a.names

    for n in names:
        r = recs.get(n)
        if not r:
            print(f"## {n}\n\nNOT FOUND in model_object.json\n")
            continue
        print(f"## {n}")
        print(f"- kind: **{r['kind']}**"
              + (f" | calibrated value: `{r['value']}`" if r['value'] is not None else ""))
        print(f"- declared at au_pac.mod:{r['decl_line']} -> `{r['decl_text']}`")
        print(f"- appears in {r['n_equations']} equation line(s)")
        print(f"- harvest rule: {r['harvest_rule']} (comment must go on the declaration line itself)")
        print()
        print("### declaration in context")
        print("```")
        for i, t in ctx(r['decl_line'], before=3, after=1):
            print(f"{i:5d}| {t[:150]}")
        print("```")
        if r['equation_lines']:
            print("### equations that use it (verbatim, with the 2 lines above each)")
            print("```")
            for ln in r['equation_lines'][:6]:
                for i, t in ctx(ln, before=2, after=0):
                    print(f"{i:5d}| {t[:150]}")
                print("      ---")
            print("```")
        hits = research_hits(n)
        if hits:
            print("### prior reasoning already written down in research/")
            for h in hits:
                print(f"- {h}")
        print()


if __name__ == '__main__':
    main()
