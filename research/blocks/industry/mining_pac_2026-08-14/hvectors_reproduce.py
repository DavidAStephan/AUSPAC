import numpy as np

def a2alpha(a):
    m=len(a); al=np.zeros(m)
    al[m-1]=a[m-1]
    if m>2: al[1:m-1]=a[1:m-1]-a[2:m]
    al[0]=a[0]-a[1]-1
    return al

def buildG(params):
    m=len(params)-1
    alpha=np.flip(a2alpha(np.array(params[:m],float)))
    beta=params[-1]
    G=np.zeros((m,m))
    if m>1: G[0:m-1,1:m]=np.eye(m-1)
    G[m-1,:]=-alpha
    G[m-1,:]=G[m-1,:]*np.flip(np.cumprod(beta*np.ones(m)))
    return G,alpha,beta

def iota(n,idx):
    v=np.zeros(n); v[idx]=1.0; return v

def hVectors(params,H,kind,idx):
    G,alpha,beta=buildG(params)
    A=np.concatenate([alpha,[1.0]])          # polyval order: A[0]*x^m + ... + A[-1]
    A_1=np.polyval(A,1.0); A_b=np.polyval(A,beta)
    m=len(alpha); n=len(H)
    tmp=np.eye(n*m)-np.kron(G,H.T)
    rhs=np.kron(iota(m,m-1),iota(n,idx))
    x=np.linalg.solve(tmp,rhs)
    if kind=='ll':
        h=A_1*A_b*(np.kron(iota(m,m-1).reshape(-1,1),H).T@x)
    elif kind=='dl':
        h=A_1*A_b*(np.kron((iota(m,m-1)@np.linalg.inv(np.eye(m)-G)).reshape(1,-1),(H.T-np.eye(n)))@x)
    elif kind=='dd':
        h=A_1*A_b*(np.kron((iota(m,m-1)@np.linalg.inv(np.eye(m)-G)).reshape(1,-1),H.T)@x)
    d=A_1*A_b*(iota(m,m-1)@np.linalg.inv((np.eye(m)-G)@(np.eye(m)-G))@iota(m,m-1))
    lrcp=(1-np.sum(params[1:-1])-d)
    return np.ravel(h),lrcp,A_1,A_b,G

rho_pcom=0.3839; rho_gap=0.90; rho_a=0.694
A_t=1.9898*(1-0.50)/100.0
b0=0.1269; b1=0.0742; beta=0.98
# z=[dln_pcom, pcom_gap, ib_m_hat];  z_t = H z_{t-1}
H=np.array([[rho_pcom,0,0],[1.0,rho_gap,0],[0.0,(1-rho_a)*A_t,rho_a]])
dyn=np.array([0.0007680221483445,0.0006086664670615,0.0322672896007986])

for kind in ['ll','dl','dd']:
    h,lrcp,A_1,A_b,G=hVectors([b0,b1,beta],H,kind,2)
    print(f"{kind}: h={np.array2string(h,precision=13)}  lrcp={lrcp:.6f}  maxerr={np.max(np.abs(h-dyn)):.3e}")
print("\nDynare:", dyn)
h,lrcp,A_1,A_b,G=hVectors([b0,b1,beta],H,'ll',2)
print("A_1=%.10f  A_b=%.10f  A_1*A_b=%.12f"%(A_1,A_b,A_1*A_b))
print("G=",G)

print("\n"+"="*74)
print("F1 COMPANION (pcom_bar added, unit root) -- reproduce the failure")
print("="*74)
# z=[dln_pcom, pcom_gap, pcom_bar, ib_m_hat]
H2=np.array([[rho_pcom,0,0,0],
             [1.0,rho_gap,0,0],
             [0,0,1.0,0],
             [0,A_t,A_t,0]])
names=['dln_pcom','pcom_gap','pcom_bar','ib_m_hat']
for kind in ['ll','dl','dd']:
    h,lrcp,_,_,_=hVectors([b0,b1,beta],H2,kind,3)
    print(f"  {kind}: "+"  ".join(f"{n}={v:+.10f}" for n,v in zip(names,h))+f"   lrcp={lrcp:.6f}")
print(f"\n  b0*A = {b0*A_t:.13f}   <- register says Dynare minted exactly this for pcom_bar")

print("\n"+"="*74)
print("LONG RUN under a PERMANENT unit shock to pcom_bar (pcom_gap->0, level->1)")
print("="*74)
# steady state of companion after permanent shock: dln_pcom=0, pcom_gap=0, pcom_bar=1, target=A
z_lr=np.array([0.0,0.0,1.0,A_t])
for kind in ['ll','dl','dd']:
    h,_,_,_,_=hVectors([b0,b1,beta],H2,kind,3)
    pac_lr=h@z_lr
    target=A_t
    x_lr=target+pac_lr/b0          # solve b0*(target-x)+pac=0
    print(f"  {kind}: pac_exp_LR={pac_lr:+.10f}  target={target:.10f}  x_LR={x_lr:.10f}  RATIO x/target={x_lr/target:.4f}")
