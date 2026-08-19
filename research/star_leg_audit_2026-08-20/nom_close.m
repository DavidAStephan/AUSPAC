function nom_close()
% Does the phantom investment in ln_IB show up in the model's own nominal
% expenditure closure check, share_E_sum_nom?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base','dynare au_pac.mod -DREGIME=0 nograph noclearall');
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
T=400; dr=oo_.dr; iv=dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx=iv(ns+(1:(np+nb)));
endo=cellstr(M_.endo_names); exo=cellstr(M_.exo_names);
gi=@(n) find(strcmp(endo,n));
pn=cellstr(M_.param_names); gp=@(n) M_.params(strcmp(pn,n));

j=find(strcmp(exo,'eps_i'));
Y=zeros(M_.endo_nbr,T); u=zeros(M_.exo_nbr,1); u(j)=1;
Y(iv,1)=dr.ghu*u;
for t=2:T, Y(iv,t)=dr.ghx*Y(sidx,t-1); end
Y=Y*(0.25/Y(gi('i_au'),1));
g=@(n) Y(gi(n),:);

fp=fullfile(fileparts(mfilename('fullpath')),'nom_close.txt');
fid=fopen(fp,'w'); p=@(varargin) fprintf(fid,varargin{:});
Q=[1 2 4 6 8 10 12 16 20 30 40];
    function row(l,v)
        s=sprintf('%-34s',l); for q=Q, s=[s sprintf('%9.4f',v(q))]; end
        [~,i]=max(abs(v(1:120))); p('%s%9.4f%6d\n',s,v(i),i);
    end
h=sprintf('%-34s','series'); for q=Q, h=[h sprintf('%9s',sprintf('Q%d',q))]; end
p('100bp eps_i, REGIME=0.  share_*_nom are pp-of-GDP deviations.\n%s%9s%6s\n',h,'peak','@Q');

w_ib=gp('w_ib'); sig=gp('sigma_nm');
phantom = -100*w_ib*sig*g('rKB_hat');          % the share_ib_nom contribution of ln_IB_star

row('share_E_sum_nom (closure chk)', g('share_E_sum_nom'));
row('  share_ib_nom', g('share_ib_nom'));
row('  phantom inside share_ib_nom', phantom);
row('  closure NET of phantom', g('share_E_sum_nom') - phantom);
row('sd_gap (stat discrepancy)', g('sd_gap'));
p('\n');
row('share_c_nom', g('share_c_nom'));
row('share_ih_nom', g('share_ih_nom'));
row('share_x_nom', g('share_x_nom'));
row('share_m_nom', g('share_m_nom'));
row('share_g_nom', g('share_g_nom'));
row('share_ig_nom', g('share_ig_nom'));
p('\n');
row('share_VA_sum_nom (gated)', g('share_VA_sum_nom'));
p('\n');
row('ln_IBN (nominal BI, x100)', 100*g('ln_IBN'));
row('ln_YEN (nominal GDP, x100)', 100*g('ln_YEN'));

% mirror test: X(t)-X(t-1) vs the flow the model actually spends
p('\nMIRROR TEST   max |Delta X_t  -  flow_t| over Q2-Q200  (flow = the dln_* GDP reads)\n');
    function mir(lbl, lev, flo, drift)
        d = g(lev); d = d(2:200) - d(1:199);
        f = g(flo); f = f(2:200) - drift;
        p('  %-16s %.3e\n', lbl, max(abs(d-f)));
    end
mir('ln_G   / dln_g',    'ln_G','dln_g',   0);
mir('ln_IG  / dln_ig',   'ln_IG','dln_ig', 0);
mir('ln_x_level/dln_x',  'ln_x_level','dln_x', 0);
mir('ln_m_level/dln_m',  'ln_m_level','dln_m', 0);
mir('ln_IB  / dln_ib',   'ln_IB','dln_ib', 0);
mir('ln_IH  / dln_ih',   'ln_IH','dln_ih', 0);
mir('ln_C   / dln_c',    'ln_C','dln_c',   0);
p('  (g_* drifts are zero in deviation space, so a correct mirror gives ~1e-16)\n');
fclose(fid); disp(fileread(fp));
end
