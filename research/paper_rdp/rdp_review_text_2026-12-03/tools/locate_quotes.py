import re,json,glob,os,collections as C
R='/Users/davidstephan/Documents/AUSPAC'
fb=glob.glob(R+'/documentation/rdp/feedback-auspac-*.md')[0]
t=open(fb).read()
parts=re.split(r'\n### (\d+)\. ',t)
com={}
for i in range(1,len(parts),2):
    n=int(parts[i]); b=parts[i+1]
    title=b.split('\n')[0]
    g=lambda k: (re.search(r'\*\*'+k+r'\*\*: *(.*)',b) or [None,''])[1]
    q=re.search(r'\*\*Quote\*\*:\n(.*?)\n\*\*Feedback\*\*',b,re.S)
    quote=' '.join(l.lstrip('>').strip() for l in q.group(1).splitlines()) if q else ''
    fbk=re.search(r'\*\*Feedback\*\*:\n(.*?)(\n---|\Z)',b,re.S); c_fb=fbk.group(1).strip() if fbk else ''
    com[n]=dict(n=n,title=title,imp=g('Importance'),cat=g('Category'),eff=g('Fix effort'),quote=quote,feedback=c_fb)
def norm(s):
    s=re.sub(r'\$`([^`]*)`\$',r'\1',s); s=re.sub(r'\\[a-zA-Z]+\*?(\[[^\]]*\])?',' ',s); s=re.sub(r'[^a-z0-9]+',' ',s.lower()); return s.split()
files=sorted(glob.glob(R+'/documentation/rdp/sections/*.tex')+glob.glob(R+'/documentation/rdp/appendix/**/*.tex',recursive=True)+glob.glob(R+'/documentation/rdp/main*.tex'))
idx={}
for f in files:
    lines=open(f,errors='ignore').read().split('\n'); words=[];wl=[]
    for k,l in enumerate(lines):
        if l.lstrip().startswith('%'): continue
        w=norm(l); words+=w; wl+=[k+1]*len(w)
    idx[f]=(words,wl)
K=5
sh={}
for f,(w,wl) in idx.items():
    for i in range(len(w)-K+1): sh.setdefault(tuple(w[i:i+K]),[]).append((f,wl[i]))
for n,c in com.items():
    q=norm(c['quote']); hits=C.Counter()
    for i in range(len(q)-K+1):
        for f,l in sh.get(tuple(q[i:i+K]),[]): hits[(f,l//25)]+=1
    if hits:
        (f,b),h=hits.most_common(1)[0]; tot=max(1,len(q)-K+1)
        ln=[l for ff,l in sh.get(tuple(q[0:K]),[]) if ff==f] if len(q)>=K else []
        c['file']=os.path.relpath(f,R); c['match']=round(h/tot,2); c['line']=(ln[0] if ln else b*25)
    else: c['file']=None; c['match']=0
json.dump(com,open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'comments_located.json'),'w'),indent=0)
print(len(com), C.Counter(c['file'] for c in com.values()).most_common(40))
print('weak',sum(1 for c in com.values() if c['match']<0.5))
