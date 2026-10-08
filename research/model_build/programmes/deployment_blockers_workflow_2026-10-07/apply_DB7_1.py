#!/usr/bin/env python3
"""apply_DB7_1.py -- ROW DB7.1 (register §1.-747): purge every author-machine path literal from LIVE code under auspac/** and data/**
(.m, .sh, .py) in favour of the one config file (auspac/aux/auspac_env.sh) and its MATLAB twin (auspac/auspac_paths.m). Evidence files
(.txt, .done, .log, .md) are history and are NOT edited.
Forms handled (each counted; the totals are asserted against the survey of 2026-10-07 and zero literals may remain in live code):
  .m   addpath('<DYNARE>')                -> addpath(auspac_paths('dynare')), preceded ONCE per file by addpath(fullfile(<repo>, 'auspac'))
                                            where <repo> is fileparts(...) nested to the file's depth (self-locating; run() moves CWD)
       '<REPO>' as a whole string         -> auspac_paths('root')          '<REPO>/x/y' -> fullfile(auspac_paths('root'), 'x/y')
       in comments                        -> <repo>;  the MATLAB binary in usage comments -> $AUSPAC_MATLAB
  .sh  M=<MATLAB> / M=${X:-<MATLAB>}      -> $AUSPAC_MATLAB;   bare <MATLAB> -batch -> "$AUSPAC_MATLAB" -batch;   DYN=<DYNARE> -> $AUSPAC_DYNARE
       addpath('<DYNARE>') inside -batch  -> addpath('$AUSPAC_DYNARE');   comments <REPO> -> $AUSPAC_ROOT
       each file gains  source "$(cd "$(dirname "$0")" && pwd)/<rel>/aux/auspac_env.sh"  after its shebang (before any use)
       caffeinate -i -w $$ &  -> auspac_keepawake;   stat -f %m "<f>" -> auspac_mtime "<f>"   (the env file's portable helpers)
Usage: apply_DB7_1.py [--root <repo>] [--dry]"""
import os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..'))
if '--root' in sys.argv: ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
dry = '--dry' in sys.argv
DYN = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; REPO = '/Users/davidstephan/Documents/AUSPAC'; MAT = '/Applications/MATLAB_R2026a.app/bin/matlab'
KEEP = {'auspac/aux/auspac_env.sh', 'auspac/auspac_paths.m'}
files = []
for top in ('auspac', 'data'):
    for dp, dn, fn in os.walk(os.path.join(ROOT, top)):
        if '/+' in dp or '/.' in dp: continue
        for f in fn:
            if f.endswith(('.m', '.sh', '.py')):
                rel = os.path.relpath(os.path.join(dp, f), ROOT)
                if rel in KEEP: continue
                files.append(rel)
counts = dict(m_dyn=0, m_repo=0, sh_mat=0, sh_dyn=0, sh_repo=0, sh_source=0, sh_caff=0, sh_stat=0, py=0, files=0)
remaining = []
for rel in sorted(files):
    p = os.path.join(ROOT, rel); s = open(p, errors='surrogateescape').read(); o = s
    depth = rel.count('/') + 1
    if rel.endswith('.m'):
        repo_expr = 'fileparts(' * depth + "mfilename('fullpath')" + ')' * depth
        pre = f"addpath(fullfile({repo_expr}, 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)\n"
        n = s.count(f"addpath('{DYN}')"); counts['m_dyn'] += n
        if n:
            i = s.find(f"addpath('{DYN}')"); ls = s.rfind('\n', 0, i) + 1
            s = s[:ls] + pre + s[ls:]; s = s.replace(f"addpath('{DYN}')", "addpath(auspac_paths('dynare'))")
        m_quoted = re.findall(r"'" + re.escape(REPO) + r"(/[^']*)?'", s)
        if m_quoted:
            counts['m_repo'] += len(m_quoted)
            if 'ROW DB7.1' not in s:
                m = re.search(r"'" + re.escape(REPO) + r"(/[^']*)?'", s); ls = s.rfind('\n', 0, m.start()) + 1
                s = s[:ls] + pre + s[ls:]
            s = re.sub(r"'" + re.escape(REPO) + r"/([^']*)'", lambda mm: f"fullfile(auspac_paths('root'), '{mm.group(1)}')", s)
            s = s.replace(f"'{REPO}'", "auspac_paths('root')")
        c = s.count(REPO); counts['m_repo'] += c; s = s.replace(REPO, '<repo>')   # comment mentions
        c = s.count(DYN); counts['m_dyn'] += c; s = s.replace(DYN, '<dynare>')
        c = s.count(MAT); counts['m_mat'] = counts.get('m_mat', 0) + c; s = s.replace(MAT, '$AUSPAC_MATLAB')   # usage comments
    elif rel.endswith('.sh'):
        d = os.path.dirname(rel); up = os.path.relpath(os.path.join(ROOT, 'auspac'), os.path.join(ROOT, d))
        src = f'source "$(cd "$(dirname "$0")" && pwd)/{up}/aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)\n'
        c = len(re.findall(r'^M=' + re.escape(MAT) + r'\s*$', s, re.M)); counts['sh_mat'] += c; s = re.sub(r'^M=' + re.escape(MAT) + r'\s*$', 'M=$AUSPAC_MATLAB', s, flags=re.M)
        c = len(re.findall(r'\$\{(\w+):-' + re.escape(MAT) + r'\}', s)); counts['sh_mat'] += c; s = re.sub(r'\$\{(\w+):-' + re.escape(MAT) + r'\}', r'${\1:-$AUSPAC_MATLAB}', s)
        c = s.count(MAT); counts['sh_mat'] += c; s = s.replace(MAT, '"$AUSPAC_MATLAB"')
        c = s.count(f"DYN={DYN}"); counts['sh_dyn'] += c; s = s.replace(f"DYN={DYN}", 'DYN=$AUSPAC_DYNARE')
        c = s.count(DYN); counts['sh_dyn'] += c; s = s.replace(DYN, '$AUSPAC_DYNARE')
        c = s.count(REPO); counts['sh_repo'] += c; s = s.replace(REPO, '$AUSPAC_ROOT')
        c = s.count('caffeinate -i -w $$ &'); counts['sh_caff'] += c; s = s.replace('caffeinate -i -w $$ &', 'auspac_keepawake')
        c = len(re.findall(r'stat -f %m ', s)); counts['sh_stat'] += c; s = s.replace('stat -f %m ', 'auspac_mtime ')
        if s != o and 'auspac_env.sh' not in s:
            lines = s.split('\n'); k = 1 if lines and lines[0].startswith('#!') else 0
            lines.insert(k, src.rstrip('\n')); s = '\n'.join(lines); counts['sh_source'] += 1
    else:
        c = s.count(REPO) + s.count(DYN) + s.count(MAT); counts['py'] += c
        s = s.replace(REPO, "os.environ.get('AUSPAC_ROOT', '<repo>')").replace(DYN, "os.environ.get('AUSPAC_DYNARE', '<dynare>')").replace(MAT, "os.environ.get('AUSPAC_MATLAB', '<matlab>')")
    if s != o:
        counts['files'] += 1
        if not dry: open(p, 'w', errors='surrogateescape').write(s)
    for lit in (REPO, DYN, MAT):
        if lit in s: remaining.append(f'{rel}: {lit}')
print('apply_DB7_1:', 'DRY RUN --' if dry else 'APPLIED --', counts)
print('remaining literals in live code:', len(remaining)); [print('   ', r) for r in remaining[:20]]
assert counts['files'] in range(160, 200), f"file count {counts['files']} outside the survey's 172 +/- (anchor assert)"
assert not remaining, 'literals remain -- extend the forms'
