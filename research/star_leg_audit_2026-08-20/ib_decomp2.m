function ib_decomp2()
% (1) Exact expenditure reconciliation of the GDP trough, ln_IB vs ln_ib_level.
% (2) The eps_tp (100bp term premium) case, to test register A3's "-4.1% LR,
%     dynamics overshoot to -5.31" attribution against the star/PAC split.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base','dynare au_pac.mod -DREGIME=0 nograph noclearall');
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
T = 400; dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
gi = @(n) find(strcmp(endo,n));
pn = cellstr(M_.param_names); gp = @(n) M_.params(strcmp(pn,n));

fp = fullfile(fileparts(mfilename('fullpath')),'ib_decomp2.txt');
fid = fopen(fp,'w'); p = @(varargin) fprintf(fid, varargin{:});

W = struct('w_c',gp('w_c'),'w_ib',gp('w_ib'),'w_ih',gp('w_ih'),'w_gc',gp('w_gc'), ...
           'w_gi',gp('w_gi'),'w_x',gp('w_x'),'w_m',gp('w_m'));
p('weights: w_c=%.4f w_ib=%.4f w_ih=%.4f w_gc=%.4f w_gi=%.4f w_x=%.4f w_m=%.4f  sum=%.4f\n\n', ...
  W.w_c,W.w_ib,W.w_ih,W.w_gc,W.w_gi,W.w_x,W.w_m, W.w_c+W.w_ib+W.w_ih+W.w_gc+W.w_gi+W.w_x-W.w_m);

for sh = {'eps_i','eps_tp'}
  nm = sh{1}; j = find(strcmp(exo,nm));
  Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
  Y(iv,1) = dr.ghu*u;
  for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
  if strcmp(nm,'eps_i'), sc = 0.25/Y(gi('i_au'),1); lbl='100bp cash rate (eps_i)';
  else,                  sc = 0.25/Y(gi('tp'),1);   lbl='100bp term premium (eps_tp)'; end
  Y = Y*sc; g = @(n) 100*Y(gi(n),:);

  vQ = g('ln_Q'); [~,qq] = max(abs(vQ(1:120)));
  p('=== %s ===  GDP trough %.4f%% @Q%d\n', lbl, vQ(qq), qq);

  con = [W.w_c*g('ln_C'); W.w_ib*g('ln_ib_level'); W.w_ib*g('ln_IB'); W.w_ih*g('ln_ih_level'); ...
         W.w_gc*g('ln_G'); W.w_gi*g('ln_IG'); W.w_x*g('ln_x_level'); -W.w_m*g('ln_m_level')];
  nmz = {'w_c*ln_C','w_ib*ln_ib_level  [in GDP]','w_ib*ln_IB       [reported]', ...
         'w_ih*ln_ih_level','w_gc*ln_G','w_gi*ln_IG','w_x*ln_x_level','-w_m*ln_m_level'};
  p('  contributions at the GDP trough (Q%d), pp:\n', qq);
  for k=1:numel(nmz), p('    %-30s %8.4f   (%5.1f%% of trough)\n', nmz{k}, con(k,qq), 100*con(k,qq)/vQ(qq)); end
  sumA = con(1,qq)+con(2,qq)+con(4,qq)+con(5,qq)+con(6,qq)+con(7,qq)+con(8,qq);
  sumB = con(1,qq)+con(3,qq)+con(4,qq)+con(5,qq)+con(6,qq)+con(7,qq)+con(8,qq);
  p('    %-30s %8.4f   (%5.1f%% of trough)   <- uses ln_ib_level\n','SUM A (ex inventories)',sumA,100*sumA/vQ(qq));
  p('    %-30s %8.4f   (%5.1f%% of trough)   <- uses ln_IB\n','SUM B (ex inventories)',sumB,100*sumB/vQ(qq));
  p('    %-30s %8.4f\n','inventories (iv_gap+iv_ag+iv_m)', 100*(Y(gi('iv_gap'),qq)+Y(gi('iv_ag'),qq)+Y(gi('iv_m'),qq)));

  Q=[1 2 4 8 12 20 40];
  p('  paths:\n');
  for v = {'ln_IB','ln_IB_star','ln_ib_level','rKB_hat','ln_Q'}
      s = sprintf('    %-14s', v{1}); vv = g(v{1});
      for q=Q, s=[s sprintf('%9.4f',vv(q))]; end
      [~,ip]=max(abs(vv(1:120)));
      p('%s   peak %8.4f @Q%d\n', s, vv(ip), ip);
  end
  r = g('rKB_hat'); vv = g('ln_IB'); vl = g('ln_ib_level');
  [~,ip]=max(abs(vv(1:120)));
  p('  loading at ln_IB peak Q%d:  ln_IB/rKB = %.4f   ln_ib_level/rKB = %.4f   star = -%.4f\n', ...
    ip, vv(ip)/r(ip), vl(ip)/r(ip), gp('sigma_nm'));
  p('  register A3 arithmetic: uc base rise per shock = %.4f%%  x sigma_nm %.4f = %.4f%%\n\n', ...
    r(ip), gp('sigma_nm'), -r(ip)*gp('sigma_nm'));
end
fclose(fid); disp(fileread(fp));
end
