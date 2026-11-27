import re,sys
E='research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence/'
def load(p):
    d={}
    for l in open(p):
        if not l.strip().startswith('LRROW'): continue
        f=[x.strip() for x in l.split('|')]
        d[(f[1],f[2],f[3],f[4])]=(f[8],f[9],f[10],f[11])
    return d
new=[]
for l in open('auspac/ledger/UFF1.done'):
    m=re.search(r'NEW FAILURE (LR\d)/(\S+?)/(R0|MCE|HY)/(\S+?):',l)
    if m: new.append(m.groups())
uff=load(E+'UFF1_lr_report.txt'); rec=load(E+'UFF1_record_lr_neutrality_report.txt')
r0={k:load(E+k+'_lr_R0_report.txt') for k in ['EUL1','UFL1']}
q4={k:load(E+k+'_q400_R0_report.txt') for k in ['EUL1','UFL1']}
print(f"{'row':42s} {'UFF1 T-40':>9s} {'UFF1 T':>9s} | {'HHF2 T':>9s} | {'EUL1 T':>9s} {'UFL1 T':>9s} | {'EUL1 Q400':>9s} {'UFL1 Q400':>9s}")
for k in new:
    g=lambda d:(d.get(k) or ('','','',''))
    print(f"{'/'.join(k):42s} {g(uff)[1]:>9s} {g(uff)[2]:>9s} | {g(rec)[2]:>9s} | {g(r0['EUL1'])[2]:>9s} {g(r0['UFL1'])[2]:>9s} | {g(q4['EUL1'])[2]:>9s} {g(q4['UFL1'])[2]:>9s}")
