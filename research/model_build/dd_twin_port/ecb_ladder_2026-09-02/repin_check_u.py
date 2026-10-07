#!/usr/bin/env python3
"""repin_check_u.py -- re-pin the LIVE Check U section-1 claims (README / RDP S02 / S11) to the battery's live values after a landing.

Precedent: §1.-221 corrected live claims to the new vintage in the landing session; HISTORICAL/SUPERSEDED pins are for dated records
only and are NOT touched here. For each stale, un-retired registry claim: the registry regex is matched on check_auspac_irf's normalised
text, the last 80 characters of the match (ending at the quoted number) are turned into a whitespace-flexible regex, and that context
must occur EXACTLY ONCE in the raw file -- otherwise the claim is reported for a hand edit and nothing is written. The live value is
printed in the quoted string's own decimal places. Numbers come from check_auspac_irf's authority() (the battery's reports); none typed.
Usage: python3 repin_check_u.py [--apply]
"""
import os, re, sys
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(REPO, 'auspac', 'aux'))
import check_auspac_irf as U  # noqa: E402


def fmt(live, quoted):
    if '.' in quoted:
        return ('%.' + str(len(quoted.split('.')[1])) + 'f') % live
    return '%d' % round(live)


def main():
    apply = '--apply' in sys.argv
    A, miss = U.authority()
    assert not miss, miss
    pin = U.load_pin()
    edits, hand = {}, []
    for label, rel, pat, key in U.REGISTRY:
        path = os.path.join(REPO, rel)
        if not os.path.exists(path) or key not in A:
            continue
        raw = open(path).read()
        m = re.search(pat, U.norm(raw))
        if not m:
            continue
        qtxt = m.group(1)
        live = A[key][0]
        if U.close(float(qtxt), live):
            continue
        if pin.get('S1|%s|%s' % (label, qtxt)) in ('HISTORICAL', 'SUPERSEDED'):
            continue
        ctx = m.group(0)[:m.end(1) - m.start(0)][-80:]
        toks = ctx.split()
        rx = r'\s+'.join(re.escape(t) for t in toks)
        hits = list(re.finditer(rx, raw))
        new = fmt(live, qtxt)
        if len(hits) != 1:
            hand.append('%s [%s]: context found %d times -- HAND EDIT (quoted %s -> live %s)' % (label, rel, len(hits), qtxt, new))
            continue
        h = hits[0]
        assert raw[h.end() - len(qtxt):h.end()] == qtxt, label
        edits.setdefault(rel, []).append((h.end() - len(qtxt), h.end(), new, label, qtxt))
    for rel, es in edits.items():
        path = os.path.join(REPO, rel)
        raw = open(path).read()
        for a, b, new, label, qtxt in sorted(es, reverse=True):
            print('%-8s %-34s %s -> %s  [%s]' % ('APPLY' if apply else 'DRY', label, qtxt, new, rel))
            raw = raw[:a] + new + raw[b:]
        if apply:
            open(path, 'w').write(raw)
    for h in hand:
        print('HAND     ' + h)


if __name__ == '__main__':
    main()
