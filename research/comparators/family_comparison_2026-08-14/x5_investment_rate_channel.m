% x5_investment_rate_channel.m -- why are BI and IH weak on the monetary shock?
% Flow-exact leg decomposition of ln_ih_level and ln_ib_level_nm on the 100bp eps_i IRF
% (REGIME=0), same method as the 1.-49 consumption decomposition. Evidence only.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
OUTD = '/Users/davidstephan/Documents/AUSPAC/research/comparators/family_comparison_2026-08-14';
dynare au_pac.mod -DREGIME=0 nograph noclearall;

T=160; dr=oo_.dr; iv=dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx=iv(ns+(1:(np+nb)));
en=cellstr(M_.endo_names); ix=@(v) find(strcmp(en,v),1);
prm=@(p) M_.params(strcmp(cellstr(M_.param_names),p));
j=find(strcmp(cellstr(M_.exo_names),'eps_i'));
Y=zeros(M_.endo_nbr,T); u=zeros(M_.exo_nbr,1); u(j)=1.0;
Y(iv,1)=dr.ghu*u; for t=2:T, Y(iv,t)=dr.ghx*Y(sidx,t-1); end
Y = Y * (0.25/Y(ix('i_au'),1));                       % 100bp annualised on impact
g=@(v) Y(ix(v),:); L1=@(x)[0 x(1:end-1)]; L2=@(x)[0 0 x(1:end-2)];

fid=fopen(fullfile(OUTD,'x5_investment_rate_channel.txt'),'w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('x5_investment_rate_channel -- 100bp eps_i (R0), flow-exact legs, cumulated pp at Q4/Q8/Q12/Q40');
p('generated %s', datestr(now));
qs=[4 8 12 40];
cum=@(x) cumsum(x)*100;
row=@(nm,x) p('  %-46s %8.3f %8.3f %8.3f %8.3f', nm, x(qs(1)), x(qs(2)), x(qs(3)), x(qs(4)));

% ---------------- channel states --------------------------------------------
p(''); p('=== RATE-CHANNEL STATES (levels, x100 = pp/%% ) ===');
p('  %-46s %8s %8s %8s %8s','state','Q4','Q8','Q12','Q40');
for v={'i_au','i_lh','i_10y','uc_h_gap','uc_k_gap','rKB_hat','ph_gap','hd_gap','ih_hat','ib_hat','ln_ih_level','ln_ib_level_nm'}
    s=g(v{1})*100;
    p('  %-46s %8.3f %8.3f %8.3f %8.3f', v{1}, s(4), s(8), s(12), s(40));
end

% ---------------- IH: short-run equation legs --------------------------------
p(''); p('=== DWELLING INVESTMENT dln_ih legs (cumulated pp) ===');
b0=prm('b0_ih'); b1=prm('b1_ih'); b2=prm('b2_ih'); b3=prm('b3_ih');
ceg=prm('c_eg'); bph=prm('b_ph_ih'); kpop=prm('kappa_ih_pop');
lih=g('ln_ih_level'); dih=[lih(1) diff(lih)];
legs = { 'EC b0_ih*(ih_hat-ln_ih)(-1)',      b0*(L1(g('ih_hat'))-L1(g('ln_ih_level')));
         'lags b1,b2',                        b1*L1(dih)+b2*L2(dih);
         'pac_expectation_pac_ih',            g('pac_expectation_pac_ih');
         'b3_ih D(yhat_au)',                  b3*(g('yhat_au')-L1(g('yhat_au')));
         'c_eg dln_ph(-1) (capital-gain mom)',ceg*L1(g('dln_ph'));
         'b_ph_ih rel-price (compiled 0)',    bph*(L1(g('ph_gap'))-(L1(g('p_IH_level'))-L1(g('p_C_level')))/100);
         'kappa_ih_pop dln_pop_bar',          kpop*g('dln_pop_bar') };
tot=zeros(1,T);
p('  %-46s %8s %8s %8s %8s','leg','Q4','Q8','Q12','Q40');
for i=1:size(legs,1), c=cum(legs{i,2}); row(legs{i,1},c); tot=tot+legs{i,2}; end
row('SUM of legs', cum(tot)); row('ln_ih_level (actual)', cum(dih));

% ---------------- IH: target legs (steady-state-weighted inflows) ------------
p(''); p('=== ih_hat TARGET leg inflows (cumulated through the rho_ih_aux AR, pp) ===');
rho=prm('rho_ih_aux');
tl = { 'a_ih_y ln_Leff_cyc(-1)',   prm('a_ih_y')*L1(g('ln_Leff_cyc'));
       'a_ih_i i_gap/100 (compiled 0)', prm('a_ih_i')*L1(g('i_gap'))/100;
       'a_ih_uc uc_h_gap(-1)  [THE rate channel]', prm('a_ih_uc')*L1(g('uc_h_gap'));
       'a_ih_hd hd_gap(-1)',      prm('a_ih_hd')*L1(g('hd_gap'));
       'a_ih_ph ph_gap(-1)',      prm('a_ih_ph')*L1(g('ph_gap'));
       'a_ih_pnew rel new-build price', -prm('a_ih_pnew')*(L1(g('p_IH_level'))-L1(g('p_C_level')))/100 };
for i=1:size(tl,1)
    x=tl{i,2}; acc=zeros(1,T); for t=2:T, acc(t)=rho*acc(t-1)+x(t); end
    p('  %-46s %8.3f %8.3f %8.3f %8.3f', tl{i,1}, 100*acc(4), 100*acc(8), 100*acc(12), 100*acc(40));
end
sh=100*g('ih_hat');
p('  %-46s %8.3f %8.3f %8.3f %8.3f','ih_hat (actual)', sh(4),sh(8),sh(12),sh(40));

% ---------------- IB: short-run equation legs --------------------------------
p(''); p('=== BUSINESS INVESTMENT dln_ib_nm legs (cumulated pp) ===');
b0=prm('b0_ib'); b1=prm('b1_ib'); b2=prm('b2_ib'); b3=prm('b3_ib');
lam=prm('lambda_kacc'); thq=prm('theta_kq'); wqn=prm('w_qn_nm');
lib=g('ln_ib_level_nm'); dib=[lib(1) diff(lib)];
legs = { 'EC b0_ib*(ib_hat-ln_ib)(-1)',  b0*(L1(g('ib_hat'))-L1(g('ln_ib_level_nm')));
         'lags b1,b2',                    b1*L1(dib)+b2*L2(dib);
         'pac_expectation_pac_ib_nm',     g('pac_expectation_pac_ib_nm');
         'b3_ib accelerator D(yhat_nm_dem)/w', b3*(L1(g('yhat_nm_dem'))-L2(g('yhat_nm_dem')))/wqn;
         'lambda_kacc Tobin-q (incl -theta_kq*rKB)', lam*((L1(g('ln_N_eff'))+L1(g('ln_lambdaN')))-thq*L1(g('rKB_hat'))-L1(g('ln_K_nm'))) };
tot=zeros(1,T);
p('  %-46s %8s %8s %8s %8s','leg','Q4','Q8','Q12','Q40');
for i=1:size(legs,1), c=cum(legs{i,2}); row(legs{i,1},c); tot=tot+legs{i,2}; end
row('SUM of legs', cum(tot)); row('ln_ib_level_nm (actual)', cum(dib));

% ---------------- IB: target ------------------------------------------------
p(''); p('=== ib_hat target: rho*lag + (1-rho)*(QN_nm_cyc - sigma_nm*rKB_hat) ===');
sg=prm('sigma_nm'); rho=prm('rho_ib_aux');
p('  sigma_nm=%.4f rho_ib_aux=%.3f b0_ib=%.3f  => LR pass of rKB_hat to target = -sigma_nm = %.3f', sg, rho, prm('b0_ib'), -sg);
p('  %-46s %8s %8s %8s %8s','path (x100)','Q4','Q8','Q12','Q40');
for v={'ln_QN_nm_cyc','rKB_hat','ib_hat'}
    s=g(v{1})*100; p('  %-46s %8.3f %8.3f %8.3f %8.3f', v{1}, s(4), s(8), s(12), s(40));
end
sr=100*g('rKB_hat');
p('  implied -sigma_nm*rKB_hat (pp): %8.3f %8.3f %8.3f %8.3f', -sg*sr(qs));
fclose(fid);
fprintf('WROTE %s\n', fullfile(OUTD,'x5_investment_rate_channel.txt'));
