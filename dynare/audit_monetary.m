% audit_monetary.m -- WHY is the 100bp monetary -> real-GDP response muted?
% Compiles au_pac.mod once (REGIME=0 production VAR), then (a) decomposes the
% monetary IRF of ln_Q into expenditure-component contributions + prints the
% transmission channel variables, and (b) sweeps the prime-suspect parameters by
% re-solving at modified params (no recompile) to quantify each one's leverage on
% the output response. Backward solution: T=-J0\Jm1, R=-J0\Jexo, propagate.
% Run: matlab -sd dynare -batch "audit_monetary"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
eval('dynare au_pac.mod -DREGIME=0 nograph');

n = M_.endo_nbr; ne = M_.exo_nbr; H = 80;
pidx = @(p) find(strcmp(M_.param_names, p), 1);
vidx = @(v) find(strcmp(M_.endo_names, v), 1);
j = find(strcmp(M_.exo_names, 'eps_i'), 1);
stdv = sqrt(diag(M_.Sigma_e));
sc = 0.25 / stdv(j);                         % 1-std eps_i -> 100bp tightening (~2.262)
ss = zeros(n,1);

irf = @(params) propagate(params, M_, ss, n, ne, j, stdv(j), H);

% ---- baseline ----
Y = irf(M_.params);
row = @(v) Y(vidx(v), :) * sc;               % model-unit IRF, scaled to 100bp
pk  = @(s) deal_peak(s);

w = struct('c',M_.params(pidx('w_c')), 'ib',M_.params(pidx('w_ib')), ...
           'ih',M_.params(pidx('w_ih')), 'g',M_.params(pidx('w_g')), ...
           'x',M_.params(pidx('w_x')), 'm',M_.params(pidx('w_m')));

lnQ  = row('ln_Q')*100;  yh = row('yhat_au')*100;
lnC  = row('ln_C')*100;  lnIB = row('ln_IB')*100; lnIH = row('ln_IH')*100; lnG = row('ln_G')*100;
lnX  = cumsum(row('dln_x'))*100;  lnM = cumsum(row('dln_m'))*100;   % flow-gap -> level dev
i_au = row('i_au');  i10 = row('i_10y');  sgap = row('s_gap')*100;  piau = row('pi_au');
uck  = row('uc_k');

[qT, tQ] = min(lnQ);                          % GDP trough
fid = fopen('audit_monetary_report.txt','w');
P = @(varargin) fprintf(fid, varargin{:});
P('================ MONETARY-TRANSMISSION AUDIT (100bp eps_i, REGIME=0) ================\n');
P('weights: C=%.2f IB=%.2f IH=%.2f G=%.2f X=%.2f M=%.2f\n', w.c,w.ib,w.ih,w.g,w.x,w.m);
P('\n--- headline ---\n');
P('ln_Q   trough %+.4f%% @Q%d   (Q1 impact %+.4f, Q40 %+.4f)\n', qT, tQ, lnQ(1), lnQ(40));
[yT,yq]=min(yh); P('yhat_au trough %+.4f%% @Q%d\n', yT, yq);

P('\n--- transmission CHANNEL variables (at the gap trough Q%d and GDP trough Q%d) ---\n', yq, tQ);
chans = {'i_au',i_au; 'i_10y',i10; 'uc_k(cost of capital)',uck; 's_gap',sgap; 'pi_au',piau};
for k=1:size(chans,1)
  s=chans{k,2}; P('  %-22s  Q1 %+.4f   peak %+.4f @Q%d\n', chans{k,1}, s(1), peakval(s), peakq(s));
end

P('\n--- EXPENDITURE-COMPONENT response (level dev, %%) and CONTRIBUTION to ln_Q ---\n');
comps = {'C(consumption)',lnC,w.c; 'IB(business inv)',lnIB,w.ib; 'IH(housing inv)',lnIH,w.ih; ...
         'G(government)',lnG,w.g; 'X(exports)',lnX,w.x; 'M(imports,subtract)',lnM,-w.m};
contribSum = zeros(1,H);
P('  %-20s %12s %12s %14s\n','component','own @Qtrough','weight','contrib @Qtrough');
for k=1:size(comps,1)
  s=comps{k,2}; wk=comps{k,3}; contribSum = contribSum + wk*s;
  P('  %-20s %+11.3f%% %12.2f %+13.4f\n', comps{k,1}, s(tQ), wk, wk*s(tQ));
end
P('  %-20s %12s %12s %+13.4f   (vs ln_Q %+.4f; resid %+.4f)\n','SUM of contribs','','',contribSum(tQ),lnQ(tQ),lnQ(tQ)-contribSum(tQ));

% ---- sensitivity sweeps (re-solve at modified params) ----
P('\n================ SENSITIVITY: what un-mutes the output response? ================\n');
P('(each row = ln_Q trough / yhat_au trough at the modified parameter; baseline first)\n');
sweep = { ...
  'rho_ynm (gap persistence)',  'rho_ynm',   [0.30 0.50 0.70 0.85 0.95]; ...
  'alpha_c_r (restore Euler)',  'alpha_c_r', [0 -0.30 -0.60 -0.95]; ...
  'b3_c (cons<-output gap)',    'b3_c',      NaN; ...   % filled below: baseline x {1,2,3}
  'b2_c (cons<-rate gap)',      'b2_c',      NaN; ...
  'alpha_s_uip (FX strength)',  'alpha_s_uip',[0.15 0.30 0.60 1.00]; ...
  'sigma_ibm (mining<-rate)',   'sigma_ibm', [0 0.05 0.10]; ...
  'kappa_inc (perm-income wt)', 'kappa_inc', [0.05 0.25 0.50] };
for s=1:size(sweep,1)
  nm=sweep{s,1}; pr=sweep{s,2}; vals=sweep{s,3};
  ip=pidx(pr);
  if isempty(ip), P('\n[%s] -- param %s not found, skip\n', nm, pr); continue; end
  if any(isnan(vals)), base=M_.params(ip); vals=base*[1 2 3]; end
  P('\n[%s = %s]\n', nm, pr);
  for v=vals
    pp=M_.params; pp(ip)=v;
    Yv = propagate(pp, M_, ss, n, ne, j, stdv(j), H);
    q = min(Yv(vidx('ln_Q'),:))*sc*100; g = min(Yv(vidx('yhat_au'),:))*sc*100;
    tag=''; if abs(v-M_.params(ip))<1e-12, tag=' <- baseline'; end
    P('   %-10s = %+8.4f  ->  ln_Q trough %+.4f%%   yhat trough %+.4f%%%s\n', pr, v, q, g, tag);
  end
end
fclose(fid);
type('audit_monetary_report.txt');

% ---------- local functions ----------
function Y = propagate(params, M_, ss, n, ne, j, stdj, H)
  g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
  T=-(J0\Jm1); R=-(J0\Jexo);
  Y=zeros(n,H); Y(:,1)=R(:,j)*stdj; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
function v=peakval(s), [~,i]=max(abs(s)); v=s(i); end
function q=peakq(s),   [~,q]=max(abs(s)); end
function [v,q]=deal_peak(s), [~,q]=max(abs(s)); v=s(q); end
