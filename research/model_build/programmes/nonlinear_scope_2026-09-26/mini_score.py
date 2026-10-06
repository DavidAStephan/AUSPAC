# score a DIAGNOSTIC (mini) lr report with check_lr_neutrality.evaluate's own rules (R75/R96/R99), by giving a temp copy the
# completion token. The subset's ROW SET SHRANK line is expected for a mini and ignored; everything else is the checker's verdict.
import sys, os, re, tempfile
sys.path.insert(0, 'aux')   # run from dd_twin/: python3 ../research/model_build/programmes/nonlinear_scope_2026-09-26/mini_score.py [report]
import check_lr_neutrality as c
src = sys.argv[1] if len(sys.argv) > 1 else c.REPORT
t = open(src, encoding='utf-8', errors='replace').read()
t = t.replace(c.DIAG_TOKEN, 'X-DIAG') + '\n' + c.TOKEN + ' (mini_score: token added to a diagnostic copy)\n'
fd, tmp = tempfile.mkstemp(suffix='.txt'); os.write(fd, t.encode()); os.close(fd)
st, L, kill, fails, walls = c.evaluate(tmp, c.PIN)
nsolv = [a for a, s in c.parse_report(t)['arms'].items() if s != 'SOLVED']
for ln in L:
    if 'ROW SET SHRANK' in ln or 'OPEN-KNOWN' in ln: continue
    print(ln)
newk = [ln for ln in L if 'NEW FAILURE' in ln]; fam = [ln for ln in L if 'R96 FAMILY' in ln]
print(f'MINI SCORE: {len(newk)} new kill-class row(s), {len(fam)} R96/R99 family disclosure(s), arms not SOLVED: {nsolv}')
os.unlink(tmp)
