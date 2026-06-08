% classify_scale.m -- definitively classify each charted/tabled variable as PERCENT/q (rate/inflation/price;
% display x1) or FRACTION (quantity log-dev/diff; display x100). Prints RAW peaks under eps_i (100bp) and
% eps_pcom (10%); anchors: i_au raw=0.25 => percent/q; yhat_au raw~0.0036 => fraction.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
ri=@(v) find(strcmp(M_.endo_names,v),1);
function p=pk(T,R,n,j,tgt,r)
  H=200; Y=zeros(n,H); Y(:,1)=R(:,j)*tgt; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  s=Y(r,:); [~,q]=max(abs(s)); p=s(q);
end
ji=find(strcmp(M_.exo_names,'eps_i'),1); jp=find(strcmp(M_.exo_names,'eps_pcom'),1);
% union of panel_vars (gen_var_irf_charts) + Table 7.2 (extract_var_table72), with my structural class
V={ 'ln_Q','F'; 'yhat_au','F'; 'dln_c','F'; 'dln_ib','F'; 'dln_ih','F'; 'dln_n','F'; 's_gap','F';
    'ln_N','F'; 'ln_ib_level','F'; 'ln_ih_level','F';
    'pi_au','P'; 'piQ','P'; 'pi_w','P'; 'pi_c','P'; 'i_10y','P'; 'i_au','P' };
fprintf('\n%-14s %3s %12s %12s | %-44s\n','var','cls','raw|eps_i|','raw|eps_pcom|','displayed under class (x1 if P, x100 if F)');
for k=1:size(V,1)
  v=V{k,1}; cls=V{k,2}; r=ri(v); if isempty(r), fprintf('%-14s (absent)\n',v); continue; end
  pi_=pk(T,R,n,ji,0.25,r); pp=pk(T,R,n,jp,10.0,r);
  sc = 100; if cls=='P', sc=1; end
  fprintf('%-14s %3s %12.5f %12.5f | eps_i %+9.4f  eps_pcom %+9.4f  (%s)\n', v, cls, pi_, pp, pi_*sc, pp*sc, ternary(cls=='P','PERCENT x1','FRACTION x100'));
end
function s=ternary(c,a,b); if c, s=a; else, s=b; end; end
fprintf('\nSanity: percent vars should have raw O(0.1-1) on their natural shock (i_au=0.25 anchor);\n');
fprintf('fraction vars raw O(0.001-0.05). pi_au eps_pcom raw should ~= +0.81 (paper text +0.80%%).\n');
