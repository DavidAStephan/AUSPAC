addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_ options_; dynare au_pac.mod nograph
sc = 0.25/0.1105; g=@(v) oo_.irfs.([v '_eps_i']);
fid=fopen(fullfile('..','research','paper_rdp/rdp_fix_2026-07-31','_verifier','tab_monetary_peaks.txt'),'w');
v={'ln_Q','yhat_au','dln_c','dln_ib','dln_ih','dln_n','dln_x','dln_m','s_gap'};
for k=1:numel(v)
  if ~isfield(oo_.irfs,[v{k} '_eps_i']); fprintf(fid,'%-10s ABSENT\n',v{k}); continue; end
  x=g(v{k})*sc*100; [m,i]=min(x); fprintf(fid,'%-10s trough %+.4f @Q%d\n',v{k},m,i);
end
x=g('ln_Q')*sc*100; fprintf(fid,'ln_Q H200 %+.6f\n',x(200));
fclose(fid); type(fullfile('..','research','paper_rdp/rdp_fix_2026-07-31','_verifier','tab_monetary_peaks.txt'))
