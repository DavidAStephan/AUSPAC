% forecast_optcontrol.m -- AU-PAC OPTIMAL-CONTROL POLICY ANALYSIS  (forecast mode 3).
% =====================================================================================
% Companion to run_forecast.m (which does the UNCONDITIONAL baseline + a CONDITIONAL
% imposed-rate scenario). This driver computes the loss-MINIMISING cash-rate path -- the
% FRB/US / RBA "optimal control" projection -- from the current jump-off state, and the
% macro paths it implies, versus the estimated-rule baseline.
%
% EXPECTATIONS REGIME  (CFG.regime; replicates the FRB/US optimal-control convention)
% -------------------------------------------------------------------------------------
%   FRB/US, FR-BDF (wp736) and ECB-BASE are one model family: PAC dynamics with either
%   VAR-based (limited-information) OR model-consistent (rational) expectations, usable in
%   combination (the hybrid). The Fed's optimal-control exercise (FEDS Notes, 2014;
%   "Impulse-Based Computation of Policy Counterfactuals", FEDS 2021-042) runs under the
%   HYBRID scheme -- financial markets and price-setters forward, spending backward -- and
%   treats the announced funds-rate path as a credible COMMITMENT (agents' expectations are
%   consistent with it). AUSPAC's stock regimes map onto this directly:
%     CFG.regime = 0  VAR / backward         -- the operational forecast harness regime.
%                = 1  full MCE               -- all 5 PV objects forward (upper bracket).
%                = 2  HYBRID (financial fwd, real VAR) -- the FRB/US-faithful default.
%
% METHOD  (finite-horizon linear-quadratic optimal control)
% -------------------------------------------------------------------------------------
%   State/model  Jm1 y_{t-1} + J0 y_t + Jp1 y_{t+1} + Jexo u_t = 0   (au_pac Jacobian at SS).
%                REGIME=0 has Jp1=0 (backward) => y_t = T y_{t-1}+R u_t exactly. REGIME=1/2
%                have a small, localised lead block (financial/price PV recursions).
%   Control      e_h  = deviation of the policy shock eps_i from the estimated Taylor rule.
%                Choosing {e_h} spans ALL achievable cash-rate paths (route-2 of run_forecast:
%                any target rate is hit by solving eps_i), so optimising over {e_h} == optimising
%                over the instrument path. The estimated rule is the e=0 baseline.
%   Loss         L = sum_{h=1..Hopt} beta^{h-1} [ w_pi (pigap_h)^2 + w_y (actgap_h)^2
%                                                  + w_di (Delta i_h)^2 + w_i (igap_h)^2 ]
%                ALL terms ANNUALISED pp. The FRB/US baseline is w_pi=w_y=w_di=1 on the
%                inflation gap, the UNEMPLOYMENT gap, and the change in the funds rate.
%   Multipliers  Each target path is affine in e:  target_v = base_v + A_v e.
%                REGIME=0 (backward): A_v is a lower-triangular Toeplitz of the eps_i IRF
%                  m^v_ell = s_v' T^ell b  (a shock at k only moves targets at t>=k).
%                REGIME=1/2 (forward, COMMITMENT): A_v is DENSE -- an announced FUTURE cash
%                  change moves the economy TODAY through model-consistent expectations
%                  (forward guidance). Columns come from the exact stacked-time (Fair-Taylor /
%                  LBJ) solve of the model to a UNIT ANTICIPATED eps_i at each horizon -- the
%                  "impulse-based" counterfactual method, closed-form for a linear model.
%   Solve        L is convex quadratic in e  =>  interior optimum  e* = -Q\c.  ELB (if set)
%                via a bound-constrained QP (quadprog, active-set fallback). No forward solver
%                iteration, no fragile machinery.
%
% Under REGIME=0 (backward) agents do not pre-respond to the announced path, so the
% commitment-vs-discretion distinction collapses and the single path is well defined. Under
% REGIME=1/2 this is optimal policy under COMMITMENT (the FRB/US convention); a discretionary
% (time-consistent) variant would re-optimise each period -- noted as an extension.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "forecast_optcontrol"
% Out: archive/forecast_optcontrol.txt
% =====================================================================================

%% ---------------- CONFIG (edit per round) ----------------
CFG.regime    = 2;           % expectations: 0=VAR/backward, 1=full MCE, 2=HYBRID (FRB/US-faithful)
if exist('OC_REGIME','var') && ~isempty(OC_REGIME), CFG.regime=OC_REGIME; end  % sweep hook: `OC_REGIME=0; forecast_optcontrol`
CFG.H         = 12;          % reporting horizon (quarters)
CFG.Hopt      = 120;         % optimisation horizon (quarters) -- long, so end-of-horizon truncation
                             %   is negligible on the reported first 12 (eps_i IRF ~decayed by 120q).
CFG.beta      = 0.99;        % per-quarter discount factor in the loss (FRB/US uses 0.99)
CFG.rho_af    = forecast_cfg().rho_af;   % single-sourced (D fix; matches run_forecast.m)
CFG.activity  = 'u_gap';     % activity target in the loss: 'u_gap' (FRB/US) or 'yhat_au' (output gap)
CFG.pi_tar_ann= [];          % inflation target, ANN % ; [] => model steady 4*pi_ss_au (= 2.5, RBA midpoint)
% --- primary mandate (loss weights, annualised-pp units; FRB/US baseline = 1,1,1,0) ---
CFG.w_pi      = 1.0;         % weight on the inflation gap^2
CFG.w_y       = 1.0;         % weight on the activity gap^2  (unemployment gap by default)
CFG.w_di      = 1.0;         % weight on the quarter-on-quarter cash-rate CHANGE^2 (smoothing)
CFG.w_i       = 0.0;         % weight on the cash-rate LEVEL gap^2 (deviation from neutral); usually 0
CFG.elb_ann   = -Inf;        % effective lower bound on the cash rate (ANN %); -Inf = off. RBA COVID ~0.10.
CFG.elb_window= 24;          % quarters over which the ELB is enforced (near-term floor; keeps the QP
                             %   well-conditioned -- a 30-yr-out floor is neither binding nor meaningful).
% --- unemployment FLOOR (the buffer-stock Beveridge floor, brought into the policy QP as a 2nd
%     inequality alongside the ELB). The u path is affine in the policy path e, so u >= u_floor is a
%     linear constraint AU*e >= (u_floor-u_ss)-gU0 -- solved jointly with the ELB in one quadprog.
%     Binds in BOOMS (mirror of the ELB, which binds in busts): the optimal path is held so projected
%     unemployment does not fall below the frictional floor (excess demand would spill into vacancies).
CFG.u_floor   = -Inf;        % unemployment-rate floor (LEVEL %); -Inf = off. AU frictional min ~2.0.
CFG.u_floor_start  = 4;      % first horizon (q) the u-floor is enforced. UNLIKE the ELB (a bound on the
                             %   INSTRUMENT, always feasible), the u-floor bounds an OUTCOME policy moves
                             %   only with a lag, so the near-term (jump-off-determined) quarters are
                             %   excluded -- else the QP is infeasible (policy can't move u ~pp in 1q).
CFG.u_floor_window = 20;     % number of quarters (from u_floor_start) over which the u-floor is enforced.
if exist('OC_UFLOOR','var') && ~isempty(OC_UFLOOR), CFG.u_floor=OC_UFLOOR; end  % sweep hook: `OC_UFLOOR=2.0; forecast_optcontrol`

%% ---------------- SHARED PREAMBLE (mirrors run_forecast.m; regime-parametrised) ----------------
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall;', CFG.regime));
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('forecast_optcontrol(R%d)', CFG.regime));   % C5: fatal -- a policy tool off a broken SS is silent-breakage risk
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jp1=g1(:,2*n+1:3*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);                       % backward part (exact reduced form when Jp1=0)
fwd = (CFG.regime~=0) && (nnz(Jp1)>0);           % forward-looking engine required?
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); g_prod=prm('g_prod'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); u_ss=prm('u_star_ss');

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% --- historical residual replay -> jump-off state y0 + terminal add-factors uT ---
% (backward inversion; stable in every regime -- max|eig(T)|=1.0000, only trend unit roots.)
yp=zeros(n,1); uT=zeros(ne,1);
for t=1:Tn, u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; if t==Tn,uT=uv; end; end
y0=yp; rho=CFG.rho_af;

% row indices + level-reporting closures (annualised %), identical convention to run_forecast.m
rQ=row('ln_Q'); rP=row('pi_au'); rI=row('i_au'); rU=row('u_gap'); rW=row('pi_w'); r10=row('i_10y');
rY=row('yhat_au'); rAct=row(CFG.activity);
GDPg =@(Y)(g_y+[0 diff(Y(rQ,:))]*100)*4; CPI=@(Y)(pi_ss+Y(rP,:))*4; WAGE=@(Y)(pi_ss+g_prod+Y(rW,:))*4;
CASH =@(Y)(i_ss+Y(rI,:))*4; Y10=@(Y)(i_ss+tp_ss+Y(r10,:))*4; URATE=@(Y)u_ss+Y(rU,:)*100; YGAP=@(Y)Y(rY,:)*100;

%% ---------------- OPTIMAL-CONTROL BUILD ----------------
Hopt=CFG.Hopt; Hrep=CFG.H; epsi=col('eps_i'); b=R(:,epsi);
pitar_ann = CFG.pi_tar_ann; if isempty(pitar_ann), pitar_ann=4*pi_ss; end
actmul = 100;                                    % in-model activity gap is fraction; *100 -> pp
Dop=eye(Hopt)-diag(ones(Hopt-1,1),-1);           % first-difference operator (dev at h=0 is 0)

% backward projection (always) -- used directly for REGIME=0, and as the trend-anchored
% terminal condition for the forward stacked solve (exogenous trends are regime-invariant).
Yb_bwd=zeros(n,Hopt+1); Yb_bwd(:,1)=y0; for h=2:Hopt+1, Yb_bwd(:,h)=T*Yb_bwd(:,h-1)+R*(rho^(h-1))*uT; end

if ~fwd
    % ---- backward (VAR) engine: causal Toeplitz multipliers ----
    mP=zeros(Hopt,1); mA=zeros(Hopt,1); mI=zeros(Hopt,1); mU=zeros(Hopt,1); Tl=eye(n);
    for l=1:Hopt, v=Tl*b; mP(l)=4*v(rP); mA(l)=actmul*v(rAct); mI(l)=4*v(rI); mU(l)=100*v(rU); Tl=T*Tl; end
    AP=tril(toeplitz(mP)); AA=tril(toeplitz(mA)); AI=tril(toeplitz(mI)); AU=tril(toeplitz(mU));
    Yb=Yb_bwd;
    recon=@(e) bwd_recon(T,R,uT,rho,epsi,y0,n,Hopt,e);
else
    % ---- forward (MCE / hybrid) engine: dense anticipated-shock (commitment) multipliers ----
    Ubase = uT .* (rho.^(0:Hopt-1));             % ne x Hopt : decayed add-factor forcing
    yTa   = Yb_bwd(:,Hopt+1);                     % trend-anchored terminal (regime-invariant at 30y)
    E = fwd_engine(Jm1,J0,Jp1,Jexo,y0,Ubase,yTa,epsi,[rP rAct rI rU],Hopt);
    AP=4*E.M{1}; AA=actmul*E.M{2}; AI=4*E.M{3}; AU=100*E.M{4};   % dense H x H (upper tri = forward guidance)
    Yb=[y0, E.Yb_fwd];
    recon=E.recon;
end
ADi=Dop*AI;

% baseline target vectors over forecast steps h=1..Hopt (Yb columns 2..Hopt+1), ANN pp
gP0 =(4*Yb(rP,2:Hopt+1)   + 4*pi_ss - pitar_ann).';    % inflation gap vs target
gA0 =(actmul*Yb(rAct,2:Hopt+1)).';                     % activity gap
gU0 =(100*Yb(rU,2:Hopt+1)).';                          % baseline unemployment gap (pp), for the u-floor
iL0 =(4*Yb(rI,2:Hopt+1)).';                            % cash-rate level gap (dev from neutral)
i0jump=4*Yb(rI,1);                                     % jump-off rate (dev), for the h=1 change
gDi0=[iL0(1)-i0jump; diff(iL0)];                       % baseline quarter-on-quarter rate change
wvec=(CFG.beta.^(0:Hopt-1)).';                         % discount weights

% bundle the shared pieces for the reusable solver
P=struct('AP',AP,'AA',AA,'ADi',ADi,'AI',AI,'AU',AU,'wvec',wvec,'gP0',gP0,'gA0',gA0,'gDi0',gDi0,'iL0',iL0,'gU0',gU0, ...
         'Hopt',Hopt,'elb_window',min(Hopt,CFG.elb_window), ...
         'uf_start',min(Hopt,CFG.u_floor_start),'uf_window',CFG.u_floor_window, ...
         'i_ss',i_ss,'u_ss',u_ss,'recon',{{recon}});

%% ---------------- PRIMARY SOLVE ----------------
[eStar,Yo,LD,con_status,feasB]=solve_oc(P,CFG.w_pi,CFG.w_y,CFG.w_di,CFG.w_i,CFG.elb_ann,CFG.u_floor);

%% ---------------- AUDIT / SELF-VERIFICATION ----------------
eigT=max(abs(eig(T)));                                  % spectral radius of the backward transition
decayP=abs(AP(end,1)); decayA=abs(AA(end,1));           % policy IRF should have died by Hopt
fg = max(max(abs(triu(AA,1))));                         % forward-guidance channel (0 under backward)
% loss at baseline (e=0) vs optimum
Lbase = CFG.w_pi*sum(wvec.*gP0.^2)+CFG.w_y*sum(wvec.*gA0.^2)+CFG.w_di*sum(wvec.*gDi0.^2)+CFG.w_i*sum(wvec.*iL0.^2);
Lopt  = LD.total;
% multiplier algebra vs state-space recursion: reconstruct the realised cash path two ways
cash_ss = CASH(Yo); cash_ss=cash_ss(2:Hopt+1).';        % via the regime state-space recon
cash_mm = (i_ss*4) + iL0 + AI*eStar;                    % via the linear multipliers
mm_err=max(abs(cash_ss-cash_mm));

%% ---------------- MANDATE-SENSITIVITY MINI-PANEL ----------------
MAND={'FRB/US eq-wt (w_y=1.0,w_di=1.0)',1.0,1.0,1.0; ...
      'Balanced-approach (w_y=3.0)',    1.0,3.0,1.0; ...
      'Inflation-focused (w_y=0.3)',    1.0,0.3,1.0; ...
      'Inertial   (w_di=3.0)',          1.0,1.0,3.0};
Sens=cell(size(MAND,1),1);
for m=1:size(MAND,1)
    [~,Ym,LDm,~]=solve_oc(P,MAND{m,2},MAND{m,3},MAND{m,4},CFG.w_i,CFG.elb_ann,CFG.u_floor);
    cs=CASH(Ym);
    Sens{m}=struct('name',MAND{m,1},'impact',cs(2),'cash4',cs(5),'cash8',cs(9), ...
                   'peakcash',max(cs(2:Hrep+1)),'loss',LDm.total);
end

%% ---------------- REPORT ----------------
REGNAME={'0  VAR / backward (adaptive)','1  full MCE (rational)','2  HYBRID (financial fwd, real VAR)'};
regtxt=REGNAME{CFG.regime+1}; engine=ternary(fwd,'stacked anticipated-shock (COMMITMENT)','causal Toeplitz (backward)');
fid=fopen('forecast/forecast_optcontrol.txt','w');
p =@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
hd=@() p('  %-28s | %6s %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8','T+12');
rr=@(lbl,x) p('  %-28s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, x(2),x(3),x(5),x(7),x(9),x(13));
p('################## AU-PAC OPTIMAL-CONTROL POLICY ANALYSIS ##################');
p('jump-off = latest common quarter (T=%d obs); add-factor decay=%.2f.', Tn, rho);
p('expectations REGIME=%s ; policy engine: %s.', regtxt, engine);
p('loss = sum beta^t [ w_pi*pigap^2 + w_y*actgap^2 + w_di*dCash^2 + w_i*igap^2 ]  (annualised pp).');
p('mandate: w_pi=%.2f  w_y=%.2f (%s)  w_di=%.2f  w_i=%.2f ; beta=%.3f ; target=%.2f%% ; Hopt=%dq.', ...
   CFG.w_pi,CFG.w_y,CFG.activity,CFG.w_di,CFG.w_i,CFG.beta,pitar_ann,Hopt);
p('constraints: ELB=%s ; u-floor=%s (both enforced jointly in the policy QP).', ...
   ternary(isfinite(CFG.elb_ann),sprintf('%.2f%% over %dq',CFG.elb_ann,CFG.elb_window),'off'), ...
   ternary(isfinite(CFG.u_floor),sprintf('%.2f%% over %dq',CFG.u_floor,CFG.u_floor_window),'off'));
p('anchors (ann): GDP %.1f%%, inflation target %.2f%%, neutral cash %.2f%%, NAIRU %.1f%%.', g_y*4,pitar_ann,i_ss*4,u_ss);

p(''); p('===== (1) OPTIMAL CASH-RATE PATH vs ESTIMATED-RULE BASELINE (annualised %%) =====');
hd();
rr('Cash rate  (optimal)',      CASH(Yo));
rr('Cash rate  (est. rule)',    CASH(Yb));
rr('  -> policy gap (pp)',       CASH(Yo)-CASH(Yb));
p('  %s','----');
rr('GDP growth (optimal)',       GDPg(Yo)); rr('   -> vs baseline (pp)', GDPg(Yo)-GDPg(Yb));
rr('CPI infl.  (optimal)',       CPI(Yo));  rr('   -> vs baseline (pp)', CPI(Yo)-CPI(Yb));
rr('Output gap (optimal)',       YGAP(Yo)); rr('   -> vs baseline (pp)', YGAP(Yo)-YGAP(Yb));
rr('Unemployment (optimal)',     URATE(Yo));rr('   -> vs baseline (pp)', URATE(Yo)-URATE(Yb));
rr('Wage growth (optimal)',      WAGE(Yo));
rr('10y yield  (optimal)',       Y10(Yo));

p(''); p('===== (2) LOSS DECOMPOSITION (discounted, over %dq) =====', Hopt);
p('  %-28s | %10s %10s','component','est. rule','optimal');
p('  %-28s | %10.3f %10.3f','inflation-gap  (w_pi term)', CFG.w_pi*sum(wvec.*gP0.^2), LD.pi);
p('  %-28s | %10.3f %10.3f','activity-gap   (w_y  term)', CFG.w_y *sum(wvec.*gA0.^2), LD.y);
p('  %-28s | %10.3f %10.3f','rate-change    (w_di term)', CFG.w_di*sum(wvec.*gDi0.^2),LD.di);
if CFG.w_i>0, p('  %-28s | %10.3f %10.3f','rate-level     (w_i  term)', CFG.w_i*sum(wvec.*iL0.^2), LD.i); end
p('  %-28s | %10.3f %10.3f','TOTAL LOSS', Lbase, Lopt);
p('  loss reduction from optimal control: %.1f%% (%.3f -> %.3f).', 100*(Lbase-Lopt)/max(Lbase,eps), Lbase, Lopt);

p(''); p('===== (3) MANDATE SENSITIVITY (annualised %% cash, own-loss minimiser) =====');
p('  %-30s | %8s %8s %8s %8s %9s','mandate','cash T+1','cash T+4','cash T+8','peak','own loss');
for m=1:numel(Sens), Sm=Sens{m};
    p('  %-30s | %8.2f %8.2f %8.2f %8.2f %9.1f', Sm.name, Sm.impact, Sm.cash4, Sm.cash8, Sm.peakcash, Sm.loss); end
p('  (IMPACT cash T+1 is the clean monotonic read: less activity weight w_y => harder impact hike.');
p('   Each row minimises its OWN loss, so the loss column is not comparable across rows.)');

p(''); p('===== (4) AUDIT / VERIFICATION =====');
p('  backward transition spectral radius max|eig(T)| = %.4f (%s).', eigT, ternary(eigT<1+1e-6,'stable / trend unit roots','WARNING: explosive'));
p('  policy IRF decayed by Hopt: |AP(end,1)|=%.2e |AA(end,1)|=%.2e (~0 => truncation negligible).', decayP, decayA);
if fwd
p('  forward-guidance channel active: max|upper-tri(A_act)| = %.4f (>0 => a FUTURE cash change moves activity today; nnz(Jp1)=%d leads).', fg, nnz(Jp1));
else
p('  no anticipation (backward regime): max|upper-tri(A_act)| = %.2e (=0 => causal only).', fg);
end
p('  multiplier algebra vs state-space cash path: max|diff| = %.2e (~0 => linear pipeline exact).', mm_err);
if feasB.active && ~feasB.base_feasible
    % baseline (e=0) is OUTSIDE the feasible set of the constrained QP -- "loss(optimal) <=
    % loss(baseline)" is not a valid correctness check in this case (see solve_oc). Report the
    % infeasibility explicitly and check against a genuine feasible reference instead.
    p('  baseline (e=0) feasibility vs active constraint(s): INFEASIBLE -- %d/%d enforced quarters violate the floor/ELB (worst %.2fpp violation).', ...
       feasB.nviol, feasB.ntotal, feasB.maxviol);
    p('  loss(optimal) <= loss(baseline) [raw]: N/A -- baseline is infeasible under these constraints, not a valid comparator.');
    p('  loss(optimal) <= loss(%s): %s (%.4f <= %.4f).', feasB.ref_label, ternary(Lopt<=feasB.ref_loss+1e-6,'YES','NO -- BUG'), Lopt, feasB.ref_loss);
else
    p('  loss(optimal) <= loss(baseline): %s (%.4f <= %.4f).', ternary(Lopt<=Lbase+1e-6,'YES','NO -- BUG'), Lopt, Lbase);
end
cashB=CASH(Yb); wageB=WAGE(Yb);
extreme = max(cashB(2:Hrep+1))>2*i_ss*4 || max(abs(wageB(2:Hrep+1)))>10;
p('  jump-off sanity: baseline peak cash=%.1f%%, peak wage=%.1f%% -> %s.', max(cashB(2:Hrep+1)), max(wageB(2:Hrep+1)), ...
   ternary(extreme,'EXTREME baseline: refresh the data vintage (build_dataset/refresh_vintage or build_from_manual) before trusting LEVELS; the OPTIMAL-vs-BASELINE deltas + loss ranking remain valid','plausible'));
p('  constraints (joint QP): %s.', con_status);
p('###########################################################################');
fclose(fid);

%% ================= reusable optimal-control solver =================
function [e,Yo,LD,status,feas]=solve_oc(P,wp,wy,wd,wi,elb_ann,u_floor)
% closed-form (unconstrained) LQ optimal control; ELB and/or u-floor via bound-constrained QP.
% BOTH occasionally-binding constraints are LINEAR in the policy path e and are stacked into ONE QP:
%   ELB:      cash level 4*i_ss + iL0 + AI*e  >= elb_ann   <=>  AI*e >= (elb_ann-4*i_ss) - iL0
%   u-floor:  u level    u_ss   + gU0 + AU*e  >= u_floor   <=>  AU*e >= (u_floor-u_ss)  - gU0
Q = wp*(P.AP.'*diag(P.wvec)*P.AP) + wy*(P.AA.'*diag(P.wvec)*P.AA) ...
  + wd*(P.ADi.'*diag(P.wvec)*P.ADi) + wi*(P.AI.'*diag(P.wvec)*P.AI);
c = wp*(P.AP.'*(P.wvec.*P.gP0)) + wy*(P.AA.'*(P.wvec.*P.gA0)) ...
  + wd*(P.ADi.'*(P.wvec.*P.gDi0)) + wi*(P.AI.'*(P.wvec.*P.iL0));
Q = (Q+Q.')/2 + 1e-8*eye(P.Hopt);                      % symmetrise + tiny ridge -> guaranteed PD
e = -Q\c;                                              % unconstrained optimum
% ---- stack the occasionally-binding inequalities  G e >= d ----
G=zeros(0,P.Hopt); d=zeros(0,1); tags={}; rng=zeros(0,2); lvl={};
if isfinite(elb_ann)
    nw=P.elb_window; G=[G; P.AI(1:nw,:)]; d=[d; (elb_ann-4*P.i_ss)-P.iL0(1:nw)];
    tags{end+1}='ELB'; lvl{end+1}=elb_ann; rng(end+1,:)=[size(G,1)-nw+1, size(G,1)];
end
if isfinite(u_floor)
    ix=P.uf_start:min(P.Hopt,P.uf_start+P.uf_window-1);      % medium-term window (near-term u is predetermined)
    G=[G; P.AU(ix,:)]; d=[d; (u_floor-P.u_ss)-P.gU0(ix)];
    tags{end+1}='u-floor'; lvl{end+1}=u_floor; rng(end+1,:)=[size(G,1)-numel(ix)+1, size(G,1)];
end
% ---- baseline (e=0) feasibility w.r.t. the ACTIVE constraint set, BEFORE solving ----
% (audit fix, Finding 2 / C2: "loss(optimal) <= loss(baseline)" is only a valid correctness
%  check if e=0 is itself inside the feasible set {e : G e >= d}. A correctly-posed convex QP
%  cannot lose to a FEASIBLE competitor, but it can legitimately have higher loss than an
%  INFEASIBLE one -- that is not a bug in the QP, it is an invalid comparison. Detect it here
%  so the caller can report against a genuine feasible reference instead.)
feas.active = ~isempty(G);
feas.base_feasible = true; feas.nviol = 0; feas.ntotal = size(G,1); feas.maxviol = 0;
feas.ref_e = zeros(P.Hopt,1); feas.ref_label = 'baseline (e=0)';
if feas.active
    viol0 = max(0, d);                                 % G*0 - d = -d ; violated rows have d>0
    feas.nviol = sum(viol0>1e-4); feas.maxviol = max(viol0); feas.base_feasible = (feas.nviol==0);
    if ~feas.base_feasible
        % nearest feasible point to the baseline (min-norm projection onto {G e >= d}) --
        % a genuine, non-trivial feasible reference distinct from the loss-optimum itself.
        if exist('quadprog','file')
            optP=optimoptions('quadprog','Display','off');
            [eP,~,flagP]=quadprog(2*eye(P.Hopt),zeros(P.Hopt,1),-G,-d,[],[],[],[],e,optP);
            okP=(flagP==1)&&~isempty(eP);
        else
            [eP,okP,~]=qp_activeset(2*eye(P.Hopt),zeros(P.Hopt,1),G,d);
        end
        if okP, feas.ref_e=eP; feas.ref_label='nearest-feasible point to baseline (min-norm projection onto the active constraint set)';
        else,   feas.ref_e=e;  feas.ref_label='constrained optimum (no feasible baseline projection found)'; end
    end
end
status='off (unconstrained)';
if ~isempty(G)
    if exist('quadprog','file')                              % robust primary (Optimization Toolbox)
        opt=optimoptions('quadprog','Display','off');
        [eC,~,flag]=quadprog(2*Q,2*c,-G,-d,[],[],[],[],e,opt);  % min e'Qe+2c'e  s.t.  G e >= d
        ok=(flag==1)&&~isempty(eC); solver='quadprog';
    else                                                     % no-toolbox fallback: hand-rolled active set
        [eC,ok,~]=qp_activeset(2*Q,2*c,G,d); solver='active-set';
    end
    if ok
        e=eC; slack=G*e-d; parts=cell(1,numel(tags));
        for k=1:numel(tags), ix=rng(k,1):rng(k,2); nb=sum(slack(ix)<1e-4);
            parts{k}=sprintf('%s@%.2f%%: %d/%d q binding',tags{k},lvl{k},nb,numel(ix)); end
        status=sprintf('ON (%s) -- %s',solver,strjoin(parts,' ; '));
    else, e=-Q\c; status=sprintf('%s did NOT converge -> unconstrained reported',solver); end
end
% reconstruct the realised endo path under the optimal shocks (regime-appropriate recon closure)
Yo=P.recon{1}(e);
% loss decomposition at the optimum
zP=P.gP0+P.AP*e; zA=P.gA0+P.AA*e; zD=P.gDi0+P.ADi*e; zI=P.iL0+P.AI*e;
LD.pi=wp*sum(P.wvec.*zP.^2); LD.y=wy*sum(P.wvec.*zA.^2); LD.di=wd*sum(P.wvec.*zD.^2); LD.i=wi*sum(P.wvec.*zI.^2);
LD.total=LD.pi+LD.y+LD.di+LD.i;
% loss at the (feasible) reference point -- same formula, only meaningful if feas.active
zPr=P.gP0+P.AP*feas.ref_e; zAr=P.gA0+P.AA*feas.ref_e; zDr=P.gDi0+P.ADi*feas.ref_e; zIr=P.iL0+P.AI*feas.ref_e;
feas.ref_loss = wp*sum(P.wvec.*zPr.^2)+wy*sum(P.wvec.*zAr.^2)+wd*sum(P.wvec.*zDr.^2)+wi*sum(P.wvec.*zIr.^2);
end

%% ================= forward (MCE/hybrid) stacked-time engine =================
function E=fwd_engine(Jm1,J0,Jp1,Jexo,y0,Ubase,yT,epsi,rows,H)
% Exact linear-RE stacked-time (Fair-Taylor / LBJ) engine, factorised ONCE and reused.
% Model per period t=1..H:  Jm1 y_{t-1} + J0 y_t + Jp1 y_{t+1} + Jexo u_t = 0.
% Returns: E.Yb_fwd (n x H baseline for Ubase, terminal yT), E.M{r} (H x H anticipated-shock
% multiplier of endo rows(r) to a UNIT eps_i at each horizon k, y0=0,yT=0), and a recon closure.
n=size(J0,1);
A = kron(speye(H),sparse(J0)) + kron(spdiags(ones(H,1),-1,H,H),sparse(Jm1)) ...
                              + kron(spdiags(ones(H,1),+1,H,H),sparse(Jp1));
dA = decomposition(A);                                  % one sparse factorisation
solveU = @(U,yterm) reshape(dA \ locrhs(Jexo,Jm1,Jp1,U,y0,yterm,n,H), n, H);
E.Yb_fwd = solveU(Ubase, yT);
Bimp=zeros(n*H,H); for k=1:H, Bimp((k-1)*n+(1:n),k)=-Jexo(:,epsi); end   % unit eps_i at each k
Ysol = dA \ sparse(Bimp);                               % (nH x H): col k = response to eps_i@k (yT=0)
E.M=cell(numel(rows),1); for r=1:numel(rows), E.M{r}=full(Ysol(rows(r):n:end, :)); end  % densify small H x H blocks
E.recon = @(e) [y0, solveU(addeps(Ubase,epsi,e), yT)];  % baseline + impulse*e (linearity-consistent)
end

function b=locrhs(Jexo,Jm1,Jp1,U,y0,yT,n,H)
B=-Jexo*U; B(:,1)=B(:,1)-Jm1*y0; B(:,H)=B(:,H)-Jp1*yT; b=B(:);
end

function U=addeps(Ubase,epsi,e)
U=Ubase; U(epsi,:)=U(epsi,:)+e(:).';
end

function Yo=bwd_recon(T,R,uT,rho,epsi,y0,n,Hopt,e)
Yo=zeros(n,Hopt+1); Yo(:,1)=y0;
for h=2:Hopt+1, uv=(rho^(h-1))*uT; uv(epsi)=uv(epsi)+e(h-1); Yo(:,h)=T*Yo(:,h-1)+R*uv; end
end

function [x,ok,nbind]=qp_activeset(H,f,G,d)
% min 0.5 x'H x + f' x  s.t.  G x >= d   (primal active-set; H SPD, few constraints bind)
m=size(G,1); W=false(m,1); x=-H\f; ok=false; nbind=0;
for it=1:400
    if any(W)
        GA=G(W,:); nA=sum(W);
        K=[H, GA.'; GA, zeros(nA)]; sol=K\[-f; d(W)];
        x=sol(1:end-nA); lam=sol(end-nA+1:end);
    else, x=-H\f; lam=[]; end
    viol=d-G*x; viol(W)=-Inf; [mx,ix]=max(viol);       % worst inactive violation
    if mx>1e-9, W(ix)=true; continue; end               % add it
    if any(W)                                           % feasible: drop any lam<0
        [mn,jx]=min(lam);
        if mn<-1e-9, idx=find(W); W(idx(jx))=false; continue; end
    end
    ok=true; nbind=sum(W); return;                      % KKT satisfied
end
end

function s=ternary(cond,a,b), if cond, s=a; else, s=b; end, end
