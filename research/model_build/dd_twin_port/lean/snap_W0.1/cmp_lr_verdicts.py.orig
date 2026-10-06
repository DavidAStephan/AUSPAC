import re,sys
def load(p):
    d={}
    for ln in open(p):
        if not ln.strip().startswith('LRROW'): continue
        f=[x.strip() for x in ln.strip().split('|')]
        # LRROW | wall | arm | regime | object | unit | required | tol | T/2 | T | verdict
        key=(f[1],f[2],f[3],f[4])
        d[key]=(f[5],f[6],f[7],f[8],f[9],f[10])
    return d
A=load(sys.argv[1]); B=load(sys.argv[2])
rows=[]
for k in sorted(set(A)|set(B)):
    a=A.get(k); b=B.get(k)
    va=a[5].split()[0] if a else 'ABSENT'
    vb=b[5].split()[0] if b else 'ABSENT'
    if va==vb: continue
    rows.append((k,a,b,va,vb))
print(f"{'wall':5} {'arm':14} {'reg':4} {'object':16} {'tol':>8} {'rec T':>11} {'N1.1 T':>11} {'margin%':>8}  verdict")
for k,a,b,va,vb in rows:
    if va=='PASS' and vb=='FAIL':
        tol=float(a[2]); rec=float(a[4]); new=float(b[4])
        print(f"{k[0]:5} {k[1]:14} {k[2]:4} {k[3]:16} {tol:8.4f} {rec:+11.6f} {new:+11.6f} {100*abs(rec)/tol:7.1f}%  {va}->{vb}  x{abs(new/rec) if rec else float('inf'):.2f}")
print()
for k,a,b,va,vb in rows:
    if not (va=='PASS' and vb=='FAIL'):
        print(f"{k[0]:5} {k[1]:14} {k[2]:4} {k[3]:16} {'':8} {a[4] if a else '-':>11} {b[4] if b else '-':>11} {'':8}  {va}->{vb}")
