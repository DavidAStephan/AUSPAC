import re, math, csv, sys
rows=[]
# ---- shock battery (6 shocks + null port)
txt=open('auspac/parity/shock_battery_report.txt').read()
shock=None; arm=''; primary=True
for line in txt.splitlines():
    m=re.match(r'^(EPS_\w+) — (.*)',line)
    if m:
        shock=m.group(1).lower(); hdr=m.group(2)
        am=re.search(r'ARM (\w)',hdr); arm=am.group(1) if am else ''
        primary = ('PRIMARY' in hdr) or (am is None)
        if 'SENSITIVITY' in hdr or 'NOT THE PRIMARY' in hdr: primary=False
        continue
    m=re.match(r'^  (\w+)\s+([+-]?\d+\.\d+) (peak @Q(\d+)|Q(\d+) level)\s+([+-]?\d+\.\d+) @Q(\d+)\s+(.*)$',line)
    if m:
        leg=m.group(1); cert=float(m.group(2)); cq=int(m.group(4) or m.group(5)); tw=float(m.group(6)); tq=int(m.group(7)); v=m.group(8)
        rows.append(dict(shock=shock,arm=arm,primary=primary,leg=leg,cert=cert,cq=cq,auspac=tw,tq=tq,verdict=v,
                         ph_un='PHASE UNAVAILABLE' in v, negl='NEGLIGIBLE' in v, objm='OBJECT-MISMATCH' in v, attr=''))
        continue
    m=re.match(r'^  (\w+)\s+([+-]?\d+\.\d+) (?:peak )?@Q(\d+)\s+<NULL',line)
    if m:
        rows.append(dict(shock=shock,arm=arm,primary=primary,leg=m.group(1),cert=float(m.group(2)),cq=int(m.group(3)),auspac=None,tq=None,verdict='NULL',ph_un=False,negl=False,objm=False,attr='NULL LEG'))
        continue
    m=re.match(r'^\s+(ATTRIBUTED:|⛔ UNATTRIBUTED)(.*)',line)
    if m and rows and not rows[-1]['attr']:
        rows[-1]['attr']=('ATTR' if 'ATTRIBUTED:' in m.group(1) else 'UNATTR')+' '+m.group(2).strip()[:90]
# ---- monetary (parity 1): certified from report lines, auspac from WALL lines
mt=open('auspac/parity/monetary_irf_report.txt').read()
def g(p): 
    m=re.search(p,mt); return m
legs=[('consumption_pct',r'ln_C peak\s+= ([+-]?[\d.]+) % @Q(\d+)', r'AU_HH_COR peak\s+= ([+-]?[\d.]+) % @Q(\d+)'),
      ('business_investment_pct',r'ln_IB peak\s+= ([+-]?[\d.]+) % @Q(\d+)', r'peak ([+-]?[\d.]+) % @Q(\d+) against a certified ln_IB'),
      ('dwelling_investment_pct',r'ln_IH peak\s+= ([+-]?[\d.]+) % @Q(\d+)', r'peak ([+-]?[\d.]+) % @Q(\d+) against a certified ln_IH'),
      ('cpi_inflation_qtr_pp',r'pi_au peak\s+= ([+-]?[\d.]+) %/q @Q(\d+)', r'inflation peak ([+-]?[\d.]+) %/q @Q(\d+) against a certified pi_au'),
      ('unemployment_gap_pp',r'u_gap peak\s+= ([+-]?[\d.]+) pp @Q(\d+)', r'peak ([+-]?[\d.]+) pp @Q(\d+) against a certified \+0.3334'),
      ('real_exchange_rate_pct',None, r'peak ([+-]?[\d.]+) % @Q(\d+) against a certified ([+-]?[\d.]+) % @Q(\d+)'),
      ('long_rate_10y_qtr_pp',None, r'peak ([+-]?[\d.]+) %/q @Q(\d+) = [+-]?[\d.]+ pp annualised, against a certified ([+-]?[\d.]+) %/q @Q(\d+)')]
for leg,cp,tp in legs:
    mm=re.search(tp,mt)
    if leg in ('real_exchange_rate_pct','long_rate_10y_qtr_pp'):
        tw,tq,cert,cq=float(mm.group(1)),int(mm.group(2)),float(mm.group(3)),int(mm.group(4))
    else:
        mc=re.search(cp,mt); cert,cq=float(mc.group(1)),int(mc.group(2)); tw,tq=float(mm.group(1)),int(mm.group(2))
    rows.append(dict(shock='eps_i',arm='',primary=True,leg=leg,cert=cert,cq=cq,auspac=tw,tq=tq,verdict='parity1',ph_un=False,negl=False,objm=False,attr='parity-1 report attribution'))
# ---- govt (parity 3)
gt=open('auspac/parity/govt_shock_report.txt').read()
for leg,name in [('gdp_pct','yhat_au'),('consumption_pct','ln_C'),('business_investment_pct','ln_IB'),('employment_pct','ln_N'),('cpi_inflation_qtr_pp','pi_au')]:
    mm=re.search(r'^  %s\s+([+-]?[\d.]+) @Q(\d+)\s+([+-]?[\d.]+) @Q(\d+)'%name,gt,re.M)
    rows.append(dict(shock='eps_g',arm='',primary=True,leg=leg,cert=float(mm.group(3)),cq=int(mm.group(4)),auspac=float(mm.group(1)),tq=int(mm.group(2)),verdict='parity3',ph_un=False,negl=False,objm=False,attr='parity-3 report attribution'))
# ---- metrics
for r in rows:
    if r['auspac'] is None or r['negl'] or r['objm']: r.update(sign=None,dq=None,rel=None,lr=None); continue
    r['sign']= (r['auspac']!=0) and (math.copysign(1,r['auspac'])==math.copysign(1,r['cert']))
    r['dq']= None if r['ph_un'] else r['tq']-r['cq']
    r['rel']=abs(r['auspac']-r['cert'])/abs(r['cert'])
    r['lr']= math.log(abs(r['auspac'])/abs(r['cert'])) if r['sign'] else None
with open(sys.argv[1],'w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
dec=[r for r in rows if r['primary'] and r['rel'] is not None]
print('rows',len(rows),'primary decidable',len(dec))
print('sign PASS',sum(1 for r in dec if r['sign']),'of',len(dec))
ph=[r for r in dec if r['sign'] and r['dq'] is not None]
for X in (0.07,0.20,0.37,0.50,1.0):
  for DQ in (0,2,4):
    n=sum(1 for r in ph if abs(r['dq'])<=DQ and r['rel']<=X)
    nl=sum(1 for r in ph if abs(r['dq'])<=DQ and abs(r['lr'])<=math.log(1+X))
    print(f'band X={X:<5} |dq|<={DQ}: INSIDE rel {n:3d} / logratio {nl:3d}  of {len(ph)}')
print('--- full-fidelity block (consumption) legs, primary arms:')
for r in dec:
    if r['leg']=='consumption_pct': print(f"  {r['shock']:<13}{r['arm']:<2} cert {r['cert']:+.4f}@Q{r['cq']:<4} auspac {r['auspac']:+.4f}@Q{r['tq']:<4} rel {r['rel']:.3f} lr {r['lr'] if r['lr'] is None else round(r['lr'],3)} dq {r['dq']}")
