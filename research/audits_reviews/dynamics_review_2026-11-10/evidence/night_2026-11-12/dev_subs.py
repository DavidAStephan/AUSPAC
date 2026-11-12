# dev_subs.py <joint> -- Tier D patch: exact-once string substitutions from env PATCH_SUBS ("old=>new;;old=>new").
import os, sys
p = sys.argv[1]; t = open(p).read()
for it in os.environ['PATCH_SUBS'].split(';;'):
    a, b = it.split('=>'); assert t.count(a) == 1, 'anchor count %d: %s' % (t.count(a), a); t = t.replace(a, b)
open(p, 'w').write(t); print('dev_subs: %d substitution(s)' % len(os.environ['PATCH_SUBS'].split(';;')))
