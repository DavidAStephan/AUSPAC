function ib_decomp()
% Decompose the 100bp business-investment response in REGIME=0 (production).
% ln_IB = ln_IB_star + ln_ib_level ; ln_IB_star's deviation should telescope to
% -sigma_nm*rKB_hat because dln_ib_star_bar = -sigma_nm*(rKB_hat - rKB_hat(-1))
% with lambda_hyst = 0.  Also test whether the GDP expenditure identity uses
% ln_ib_level (via dln_ib) rather than ln_IB.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base','dynare au_pac.mod -DREGIME=0 nograph noclearall');
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

T = 400;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
gi = @(n) find(strcmp(endo,n));
pn  = cellstr(M_.param_names);
gp  = @(n) M_.params(strcmp(pn,n));

j = find(strcmp(exo,'eps_i'));
Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
Y(iv,1) = dr.ghu*u;
for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
scale = 0.25 / Y(gi('i_au'),1);      % 100bp annualised = 0.25 %/q on impact
Y = Y*scale;

g = @(n) Y(gi(n),:);

sigma_nm = gp('sigma_nm'); theta_kq = gp('theta_kq');
w_ib_nm  = gp('w_ib_nm');  w_ib_m   = gp('w_ib_m');
w_ib     = gp('w_ib');     w_c = gp('w_c'); w_ih = gp('w_ih');
uc_k_ss  = gp('uc_k_ss');

fid = fopen(fullfile(fileparts(mfilename('fullpath')),'ib_decomp.txt'),'w');
p = @(varargin) fprintf(fid, varargin{:});

p('AUSPAC business-investment decomposition, 100bp eps_i, REGIME=0 (production)\n');
p('endo=%d param=%d  scale=%.6g\n', M_.endo_nbr, M_.param_nbr, scale);
p('sigma_nm=%.4f  theta_kq=%.4f  w_ib_nm=%.2f  w_ib_m=%.2f  w_ib=%.4f  uc_k_ss=%.4f\n\n', ...
   sigma_nm, theta_kq, w_ib_nm, w_ib_m, w_ib, uc_k_ss);

Q = [1 2 4 6 8 10 12 16 20 30 40];
hdr = sprintf('%-26s', 'series (x100 unless noted)');
for q=Q, hdr = [hdr sprintf('%9s', sprintf('Q%d',q))]; end
p('%s%9s%7s\n', hdr, 'peak', '@Q');

    function row(lbl, v)
        s = sprintf('%-26s', lbl);
        for q=Q, s=[s sprintf('%9.4f', v(q))]; end
        [~,iq] = max(abs(v(1:120)));
        p('%s%9.4f%7d\n', s, v(iq), iq);
    end

row('ln_IB   (total, rep-only)', 100*g('ln_IB'));
row('  ln_IB_star', 100*g('ln_IB_star'));
row('  ln_ib_level (in GDP)', 100*g('ln_ib_level'));
row('    ln_ib_level_nm', 100*g('ln_ib_level_nm'));
row('    ln_ib_m_cyc', 100*g('ln_ib_m_cyc'));
p('\n');
row('rKB_hat (frac, propl uc)', 100*g('rKB_hat'));
row('uc_k_gap (%/q, as is)', g('uc_k_gap'));
row('ib_hat (PAC target)', 100*g('ib_hat'));
row('ln_QN_nm_cyc', 100*g('ln_QN_nm_cyc'));
row('ln_K_nm', 100*g('ln_K_nm'));
p('\n');
row('ln_Q (GDP)', 100*g('ln_Q'));
row('ln_C', 100*g('ln_C'));
row('ln_c_level', 100*g('ln_c_level'));
row('ln_IH', 100*g('ln_IH'));
row('ln_ih_level', 100*g('ln_ih_level'));

% --- identity test: does ln_IB_star deviation equal -sigma_nm*rKB_hat? ---
resid = g('ln_IB_star') + sigma_nm*g('rKB_hat');
p('\nIDENTITY  ln_IB_star == -sigma_nm*rKB_hat :  max|resid| over Q1-Q200 = %.3e\n', max(abs(resid(1:200))));

% --- implied user-cost elasticities (ratio at each horizon) ---
p('\nIMPLIED USER-COST LOADING  d ln X / d rKB_hat  (structural CES stock elasticity = -sigma_nm/(1-alpha_nm) = -%.4f)\n', theta_kq);
r = g('rKB_hat');
lbl = {'ln_IB','ln_IB_star','ln_ib_level','ln_ib_level_nm'};
for k=1:numel(lbl)
    v = g(lbl{k}); s = sprintf('%-26s', lbl{k});
    for q=Q
        if abs(r(q))>1e-10, s=[s sprintf('%9.4f', v(q)/r(q))]; else s=[s sprintf('%9s','-')]; end
    end
    p('%s\n', s);
end

% --- GDP arithmetic check: which BI object closes the expenditure sum? ---
p('\nGDP EXPENDITURE ARITHMETIC (pp of GDP contribution at each horizon)\n');
p('  w_c=%.4f w_ib=%.4f w_ih=%.4f\n', w_c, w_ib, w_ih);
row('  w_ib*ln_ib_level (used)', 100*w_ib*g('ln_ib_level'));
row('  w_ib*ln_IB   (reported)', 100*w_ib*g('ln_IB'));
row('  w_c*ln_C', 100*w_c*g('ln_C'));
row('  ln_Q for reference', 100*g('ln_Q'));

% --- ratio to GDP peak ---
vQ = g('ln_Q'); vIB = g('ln_IB'); vib = g('ln_ib_level');
[~,qq] = max(abs(vQ(1:120)));
p('\nGDP peak at Q%d = %.4f%%\n', qq, 100*vQ(qq));
[~,q1]=max(abs(vIB(1:120))); p('  ln_IB       peak %.4f @Q%d  -> BI/GDP (peak/peak) = %.3f\n', 100*vIB(q1), q1, vIB(q1)/vQ(qq));
[~,q2]=max(abs(vib(1:120))); p('  ln_ib_level peak %.4f @Q%d  -> BI/GDP (peak/peak) = %.3f\n', 100*vib(q2), q2, vib(q2)/vQ(qq));

fclose(fid);
disp(fileread(fullfile(fileparts(mfilename('fullpath')),'ib_decomp.txt')));
end
