#!/usr/bin/env python3
"""apply_R462.py -- RULING R462 (the principal, 2026-11-21, on wall W3e's new host AU_IB_NM at rho2 0.99594 against the bar 0.99288 after row PG:
"is 0.9959 very different in any important way from 0.99288? they look almost identical" and then "1. keep and make the wall more of a warning
than a fail").

The W3E-R host test scored a host FAIL when the slower of its two decay rates was over R109's bar (0.99288, a 97-quarter half-life). The bar
separates fast from slow DECAY; the wall exists to catch a permanent change in a target's growth, which reads 1.000 (the gate's own control NC-R,
a real permanent commodity-trend growth change, must read >= 0.999). Since R462:
    max(rho1, rho2) <= 0.99288            PASS   (as before)
    0.99288 < max(rho1, rho2) < 0.999     WARN   printed, disclosed, does NOT fail the wall (R109's bar is now a warning)
    max(rho1, rho2) >= 0.999 (or NaN)     FAIL   fails the wall (NC-R's own threshold: the signature of a permanent growth change)
The controls, the witness and the planted wedges are unchanged; NC4 (arithmetic sanity) still counts hosts over R109's bar.
  auspac/gates/pf_gates_auspac.m   the threshold W3R_FAIL, the three-way verdict, a WARN summary line
  auspac/aux/screen_w3e_read.py    the host line may read WARN; WARN hosts are printed with the record's rate; a NEW FAILING host still stops;
                                   the self-test's two stale cases re-pointed (they edited text the report no longer prints) and one case added
Run once; it stops if an anchor is missing or the ruling is already applied."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from a3_gap_row import root_arg

root = root_arg('apply_R462.py')
f1 = os.path.join(root, 'auspac', 'gates', 'pf_gates_auspac.m'); t1 = open(f1, encoding='utf-8').read()
f2 = os.path.join(root, 'auspac', 'aux', 'screen_w3e_read.py'); t2 = open(f2, encoding='utf-8').read()
if 'W3R_FAIL' in t1 or 'WARN' in t2: sys.exit('REFUSED: R462 is already applied')

def sub(t, old, new, what, n=1):
    assert t.count(old) == n, 'R462 %s: anchor occurs %d times (expected %d): %s' % (what, t.count(old), n, old[:90])
    return t.replace(old, new)

# ---------------------------------------------------------------- the gate
a = "W3R_RHO = 0.99288;"
i = t1.index(a); j = t1.index('\n', i); assert t1.count(a) == 1
t1 = t1[:j + 1] + ("W3R_FAIL = 0.999;                                 % ⚖ R462 (the principal, 2026-11-21; register §1.-1198): a host over R109's bar and under this reads WARN (slow decay,\n"
                   "                                                  % disclosed) and does not fail the wall; at or over it FAIL. It is NC-R's own threshold: what a permanent growth change reads.\n") + t1[j + 1:]
t1 = sub(t1, "frep('  W3E-R T* %d, witness %d; PASS iff max(rho1,rho2) <= %.5f (half-life %.0f q; ruling R109)\\n', W3R_T, W3R_TW, W3R_RHO, log(0.5)/log(W3R_RHO));\n",
         "frep('  W3E-R T* %d, witness %d; PASS iff max(rho1,rho2) <= %.5f (half-life %.0f q; ruling R109); over it and under %.3f WARN, which does not fail the wall; FAIL at or over %.3f (ruling R462)\\n', ...\n"
         "     W3R_T, W3R_TW, W3R_RHO, log(0.5)/log(W3R_RHO), W3R_FAIL, W3R_FAIL);\n", 'header')
t1 = sub(t1, "w3e = w3ok; w3inv = 0; w3invok = true;", "w3e = w3ok; w3inv = 0; w3invok = true; w3warn = {};", 'initialisation')
t1 = sub(t1, "        w3ok1 = max(w3rho(1,w3k,:)) <= W3R_RHO; w3e = w3e && w3ok1; w3v = char(string(w3ok1));\n"
             "        w3v = strrep(strrep(w3v, 'true', 'PASS'), 'false', 'FAIL');\n",
         "        % ⚖ R462: three-way. [superseded 2026-11-21, R462] w3ok1 = max(rho) <= W3R_RHO, PASS or FAIL: every host over R109's bar failed the wall.\n"
         "        w3mx = max(w3rho(1,w3k,:)); w3ok1 = w3mx < W3R_FAIL; w3e = w3e && w3ok1;   % a NaN rate is not < the threshold: FAIL\n"
         "        if w3mx <= W3R_RHO, w3v = 'PASS'; elseif w3ok1, w3v = 'WARN'; w3warn{end+1} = sprintf('%s %.5f', w3h{w3k}, w3mx); else, w3v = 'FAIL'; end\n", 'verdict')
t1 = sub(t1, "w3bar = min(1e-2, max(w3pc, w3pcf) / 2);\n",
         "frep('  W3E-R WARN (R462: over R109''s bar %.5f and under %.3f -- decaying, with a half-life over %.0f quarters; DISCLOSED, does not fail the wall): %d host(s) %s\\n', ...\n"
         "     W3R_RHO, W3R_FAIL, log(0.5)/log(W3R_RHO), numel(w3warn), strjoin(w3warn, ', '));\n"
         "w3bar = min(1e-2, max(w3pc, w3pcf) / 2);\n", 'WARN line')

# ---------------------------------------------------------------- the screen's reader
t2 = sub(t2, "  (3) every host scored FAIL also FAILS in the record's report (a NEW failing host stops);\n",
         "  (3) every host scored FAIL also FAILS in the record's report (a NEW failing host stops). Since ruling R462 (register §1.-1198) a host over R109's\n"
         "      bar and under 0.999 is scored WARN by the gate: it is printed with the record's rate and does not stop;\n", 'docstring')
t2 = sub(t2, r"rho2\s+([0-9.]+).*\s(PASS|FAIL)\s*$', re.M)", r"rho2\s+([0-9.]+).*\s(PASS|FAIL|WARN)\s*$', re.M)", 'host pattern')
t2 = sub(t2, "def hosts(t):\n    return {m.group(1): (float(m.group(2)), m.group(4)) for m in HOST.finditer(t)}\n",
         "def hosts(t):\n    return {m.group(1): (float(m.group(2)), m.group(4)) for m in HOST.finditer(t)}\n\n\n"
         "def warns(scr, rec):\n"
         "    \"\"\"R462: the hosts the gate scores WARN, with the slower rate here and on the record.\"\"\"\n"
         "    mx = lambda t: {m.group(1): max(float(m.group(2)), float(m.group(3))) for m in HOST.finditer(t)}\n"
         "    hs, a, b = hosts(scr), mx(scr), mx(rec)\n"
         "    w = ['%s %.5f (record %s)' % (h, a[h], '%.5f' % b[h] if h in b else 'absent') for h in sorted(hs) if hs[h][1] == 'WARN']\n"
         "    return ' | WARN (R462, over the bar %.5f, does not stop): %s' % (BAR, '; '.join(w)) if w else ''\n", 'warns()')
t2 = sub(t2, "        return 'PASS', 'ALL WALLS PASS'\n", "        return 'PASS', 'ALL WALLS PASS' + warns(scr, rec)\n", 'PASS path')
t2 = sub(t2, "    return 'OPEN-KNOWN', 'the record\\'s own miss (ratcheted, as D5 reads it): ' + trend\n",
         "    return 'OPEN-KNOWN', 'the record\\'s own miss (ratcheted, as D5 reads it): ' + trend + warns(scr, rec)\n", 'OPEN-KNOWN path')
# the self-test: two cases edited text the report no longer prints (the consumption host no longer fails; the planted-wedge line's wording moved)
t2 = sub(t2, "    rec_pass = re.sub(r'(AU_HH_COR\\s+ec.*)FAIL', r'\\1PASS', t)\n",
         "    fh = sorted(h for h, (r, v) in hosts(t).items() if v == 'FAIL'); assert fh, 'selftest needs a report with a failing host'\n"
         "    rec_pass = re.sub(r'(%s\\s+ec.*)FAIL' % fh[0], r'\\1PASS', t); assert rec_pass != t\n", 'selftest host')
t2 = sub(t2, "    case('NEG a planted wedge DOES NOT FIRE', t.replace('(the wall bar, R371/R407): FIRES', '(the wall bar, R371/R407): DOES NOT FIRE'), t, pin, 'STOP')\n",
         "    nf = re.sub(r'(W3E-R WITNESS-NEG .*): FIRES', r'\\1: DOES NOT FIRE', t); assert nf != t\n"
         "    case('NEG a planted wedge DOES NOT FIRE', nf, t, pin, 'STOP')\n"
         "    ph = sorted(h for h, (r, v) in hosts(t).items() if v == 'PASS'); assert ph, 'selftest needs a report with a passing host'\n"
         "    wn = re.sub(r'(%s\\s+ec.*)PASS' % ph[0], r'\\1WARN', t); assert wn != t\n"
         "    case('R462 a host WARN here, PASS on the record: not a stop', wn, t, pin, 'OPEN-KNOWN')\n", 'selftest cases')

open(f1, 'w', encoding='utf-8').write(t1); open(f2, 'w', encoding='utf-8').write(t2)
print('R462 applied to %s: pf_gates_auspac.m (W3R_FAIL, three-way verdict, WARN line), screen_w3e_read.py (WARN read, self-test)' % root)
