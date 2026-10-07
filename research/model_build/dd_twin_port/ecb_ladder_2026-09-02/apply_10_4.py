#!/usr/bin/env python3
"""apply_10_4.py -- ROW 10.4: FIN inside the MCE-of-record (driver §3/§8(4): production REGIME=1 runs pv_i forward; the auspac's FIN = Form-A 10y).
build_joint_mce.m FIN_DEFAULT false -> true. The instruments that hard-coded the fin-OFF form as "the record" now restore/expect the DECLARED form:
  hyb_monetary_irf.m   C-H8(iii) reads the expected FORM from FIN_DEFAULT by regex (Check MF's method), E2.9 restores with a no-arg build
  hybrid_exhibit_probe.m  both restores -> no-arg build (txtRef is the on-disk entry copy of the record)
  rb3a_probe.m         B7 restore -> no-arg build, asserted against the ON or OFF K-build matching the declared form
rb3a's standing "KILL at K0" reads a 2026-08-22 before/ archive (endo 373 vs 388 today): a stale-vintage comparison, not a FIN measurement; the
FIN measurement is this row's battery. Usage: python3 apply_10_4.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
J = lambda *p: os.path.join(REPO, 'auspac', *p)
EDITS = {
 J('model', 'build_joint_mce.m'): [
  ("FIN_DEFAULT = false;  % OFF until rb3a_probe PASSES (DECISION_RULE §3 K-ladder); flipped only on a recorded PASS",
   "FIN_DEFAULT = true;   % ⭐ ROW 10.4 (2026-09-14): FIN inside the MCE-of-record -- production REGIME=1 runs pv_i forward; driver §8(4) leaves it to 10.4's\n"
   "                      % MEASUREMENT (battery L86A). [superseded] 'OFF until rb3a_probe PASSES': rb3a's standing K0 KILL compares a 2026-08-22 before/\n"
   "                      % archive (endo 373) against today's model (388) -- a stale vintage, not a finding about FIN; its K1-K5 FIN legs measured FEASIBLE (§1.-101)."),
 ],
 J('parity', 'hyb_monetary_irf.m'): [
  ("    ch8c = contains(sidecarTxt, 'FORM fin-OFF');",
   "    % ROW 10.4: the expected FORM is the DECLARED form of record, READ from build_joint_mce.m's FIN_DEFAULT (Check MF's method), never typed.\n"
   "    fdtok = regexp(fileread(which('build_joint_mce')), 'FIN_DEFAULT\\s*=\\s*(true|false)\\s*;', 'tokens', 'once');\n"
   "    declForm = 'fin-OFF'; if ~isempty(fdtok) && strcmp(fdtok{1}, 'true'), declForm = 'Form-A'; end\n"
   "    ch8c = ~isempty(fdtok) && contains(sidecarTxt, ['FORM ' declForm]);"),
  ("frep('   (iii) sidecar reads FORM fin-OFF : %s\\n', string(ch8c));",
   "frep('   (iii) sidecar reads the DECLARED form of record (FIN_DEFAULT) : %s\\n', string(ch8c));"),
  ("bRestore = build_joint_mce(struct('fin', false));\nch9_restore",
   "bRestore = build_joint_mce();   % ROW 10.4: restore the DECLARED form of record, not a typed fin-OFF\nch9_restore"),
 ],
 J('probes', 'hybrid_exhibit_probe.m'): [
  ("bRestore1 = build_joint_mce(struct('fin', false));        % restore fin-OFF immediately",
   "bRestore1 = build_joint_mce();        % ROW 10.4: restore the DECLARED form of record immediately"),
  ("bRestoreFinal = build_joint_mce(struct('fin', false));",
   "bRestoreFinal = build_joint_mce();   % ROW 10.4: the declared form of record"),
 ],
 J('probes', 'rb3a_probe.m'): [
  ("bOff2 = build_joint_mce(struct('fin', false));           % B7: one producer on disk\n"
   "assert(strcmp(fileread(bOff2.file), txtOff), 'rb3a_probe: the restored OFF build is not K0''s OFF build');\n"
   "frep('B7 RESTORE: consumption_joint_mce.mod left in the PF-of-record fin-OFF form (row 4a-B7)\\n\\n');",
   "bOff2 = build_joint_mce();           % B7: one producer on disk -- ROW 10.4: the DECLARED form of record (FIN_DEFAULT)\n"
   "if bOff2.fin.on, txtRec = txtOn; recLabel = 'Form-A'; else, txtRec = txtOff; recLabel = 'fin-OFF'; end\n"
   "assert(strcmp(fileread(bOff2.file), txtRec), 'rb3a_probe: the restored record build is not the matching K-build');\n"
   "frep('B7 RESTORE: consumption_joint_mce.mod left in the PF-of-record %s form (row 4a-B7; form READ from FIN_DEFAULT at row 10.4)\\n\\n', recLabel);"),
 ],
}
ap = '--apply' in sys.argv; n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s: anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if ap: open(path, 'w', encoding='utf-8').write(s)
print('%s %d' % ('APPLIED' if ap else 'DRY RUN', n))
