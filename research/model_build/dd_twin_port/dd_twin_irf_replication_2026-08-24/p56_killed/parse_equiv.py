import re,sys
LEG=re.compile(r'^  ([a-z_]+)\s+([-+]\d+\.\d+)\s+(?:peak @Q\d+|Q200 level|@Q\d+)\s+([-+]\d+\.\d+|<NULL>)\s*(@Q\d+)?\s+(?:ok|MISS)?\s*(?:[-+]\d+|n/a)?\s*(?:[-+]\d+\.\d+|n/a)?\s*(.*)$')
def parse(p):
    out={}; sh=None
    for ln in open(p,errors='replace'):
        if ln.startswith('EPS_'): sh=ln.split()[0].lower()
        m=LEG.match(ln.rstrip('\n'))
        if m and sh:
            leg,cert,auspac,q,verd=m.groups(); out[(sh,leg)]=(verd.strip(),auspac,q)
    return out
A,B=parse(sys.argv[1]),parse(sys.argv[2])
print(len(A),len(B),'legs')
for k in B:
    a=A.get(k); b=B[k]
    if a is None: print('NEW',k,b); continue
    if a[0]!=b[0]: print(f"{k[0]}/{k[1]:28s} {a[0][:45]:45s} -> {b[0][:45]:45s}  auspac {a[1]}{a[2] or ''} -> {b[1]}{b[2] or ''}")
