#!/usr/bin/env python3
"""check_register_header.py -- CHECK RH (row RV0.5, 2026-10-27, register §1.-1049): THE REGISTER's CURRENT STATE BLOCK IS CURRENT.

WHY. On 2026-10-27 the register's "CURRENT STATE" block still named the 2026-10-12 record (8c272d6b012a, RIJL1) after the whole SP
programme -- 207 commits and nine landings later. It is the first thing a session reads ("Start here: the register"), so a stale header
sends every session to a model that no longer exists.

WHAT. The FIRST "CURRENT STATE" heading in `research/open project issues.md` must name either
  (a) the first 12 hex characters of the live joint blob (git hash-object auspac/model/consumption_joint.mod), or
  (b) the newest landing token in auspac/ledger (a `*L<n>.done`, by modification time) -- a provisionally landed row on the live tree
      changes the blob before its batch battery runs, and the header may name the record until that battery lands.
USAGE  python3 auspac/aux/check_register_header.py [--selftest]
"""
import glob, os, re, subprocess, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
REG = os.path.join(ROOT, 'research', 'open project issues.md')


def header(text):
    m = re.search(r'(?m)^> .*CURRENT STATE \(', text)
    if not m: return None
    end = text.find('\n\n', m.start()); end2 = text.find('[superseded', m.start())
    cand = [x for x in (end, end2) if x > 0]
    stop = min(cand) if cand else len(text)
    return text[m.start():stop]


def ok(h, sha12, token):
    return (sha12 and sha12 in h) or (token and re.search(r'\b%s\b' % re.escape(token), h) is not None)


def selftest():
    h = header("intro\n> ⭑ **CURRENT STATE (2026-10-27). record 1f2de8350493** (SPNKL1)\n> more\n> ⚪ [superseded] old\n")
    assert ok(h, '1f2de8350493', 'X') and ok(h, 'ffffffffffff', 'SPNKL1') and not ok(h, 'ffffffffffff', 'RV1L1')
    print('CHECK RH selftest: PASS (blob match, token match, stale header)')


def main():
    if '--selftest' in sys.argv: selftest(); return 0
    sha = subprocess.run(['git', 'hash-object', 'auspac/model/consumption_joint.mod'], capture_output=True, text=True, cwd=ROOT).stdout.strip()[:12]
    toks = sorted((f for f in glob.glob(os.path.join(ROOT, 'auspac/ledger/*.done')) if re.search(r'L\d+\.done$', f)), key=os.path.getmtime)
    token = os.path.basename(toks[-1])[:-5] if toks else None
    h = header(open(REG, encoding='utf-8').read())
    if h is None: print('CHECK RH: FAIL -- no CURRENT STATE block in the register'); return 1
    if not ok(h, sha, token):
        print(f'CHECK RH: FAIL -- the CURRENT STATE block names neither the live joint blob {sha} nor the newest landing token {token}; rewrite it'); return 1
    print(f'CHECK RH: PASS -- the CURRENT STATE block names {"the live blob " + sha if sha in h else "the newest landing token " + token}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
