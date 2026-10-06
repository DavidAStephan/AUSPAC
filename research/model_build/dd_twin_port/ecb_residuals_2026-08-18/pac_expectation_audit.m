function pac_expectation_audit(regime)
% pac_expectation_audit(regime) -- the IH diagnostic, generalised to ALL SIX PAC blocks.
%
% THE TEST. Every pac_expectation_pac_X is supposed to be E_t[ sum_j delta^j * Delta X_hat_{t+j} ].
% REGIME=1 computes that EXACTLY, by solving the recursion forward. REGIME=0/2 replace it with an
% approximation: the analytical kappa form (ih, ib) or a frozen belief-VAR h-vector (c, n_nm,
% pQ_nm, ib_m). So comparing the SAME variable across regimes is a direct read on whether each
% approximation is faithful -- and it is exactly how the IH defect was caught (production kappa
% form gave +0.142 where full MCE gave -0.134: the WRONG SIGN).
%
% ⚠ Read with care. R1 differs from R0 in more than the PAC expectations (all PV objects go
% forward), so the TARGET paths differ too and this is not a pure controlled comparison. A
% magnitude gap is suggestive; a SIGN disagreement on the expectation term is the strong signal,
% because it says the approximation pushes the block the opposite way to the exact expectation.
%
%   matlab -sd dynare -batch "addpath('../research/model_build/expectations_pac/pac_audit_2026-08-18'); pac_expectation_audit(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall', regime));
M_=evalin('base','M_'); oo_=evalin('base','oo_');

H=80; TI=0.25;
dr=oo_.dr; iv=dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx=iv(ns+(1:(np+nb)));
u=zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_i'))=TI;
Y=zeros(M_.endo_nbr,H); Y(iv,1)=dr.ghu*u;
for t=2:H, Y(iv,t)=dr.ghx*Y(sidx,t-1); end
en=cellstr(M_.endo_names);
g=@(v) Y(find(strcmp(en,v),1),:).';
has=@(v) ~isempty(find(strcmp(en,v),1));

BLK={'pac_expectation_pac_c','c_hat','ln_c_level','CONSUMPTION      (h-vector)'; ...
     'pac_expectation_pac_ih','ih_hat','ln_ih_level','HOUSING INV      (kappa)'; ...
     'pac_expectation_pac_ib_nm','ib_hat','ln_ib_level_nm','BUSINESS INV nm  (kappa)'; ...
     'pac_expectation_pac_n_nm','n_hat','ln_n_level_nm','EMPLOYMENT nm    (h-vector)'; ...
     'pac_expectation_pac_pQ_nm','piQ_hat','pQ_level_nm','VA PRICE nm      (h-vector)'; ...
     'pac_expectation_pac_ib_m','ib_m_hat','ln_ib_m_cyc','MINING INV       (h-vector)'};

OUTD=fileparts(mfilename('fullpath'));
fid=fopen(fullfile(OUTD,sprintf('results_pac_audit_R%d.txt',regime)),'w');
pr=@(varargin) fprintf(fid,varargin{:});
pr('pac_expectation_audit -- REGIME=%d, 100bp eps_i. All six PAC blocks.\n',regime);
pr('pac_expectation is the approximation in R0/R2 and the EXACT forward solution in R1.\n');
pr('units: x100 (fraction class) except piQ_hat/pQ_level_nm which are percent class.\n\n');
pr('  %-32s %14s %10s %14s %14s\n','block','pac_exp peak','@Q','target peak','level peak');
for k=1:size(BLK,1)
    pe=BLK{k,1}; th=BLK{k,2}; lv=BLK{k,3};
    if ~has(pe), pr('  %-32s [expectation not in this build]\n',BLK{k,4}); continue; end
    sc = 1; if contains(pe,'pQ'), sc = 1; else, sc = 100; end
    x=sc*g(pe); [~,q]=max(abs(x));
    tstr='--'; lstr='--';
    if has(th), t2=sc*g(th); [~,qt]=max(abs(t2)); tstr=sprintf('%+8.4f @Q%d',t2(qt),qt); end
    if has(lv), l2=sc*g(lv); [~,ql]=max(abs(l2)); lstr=sprintf('%+8.4f @Q%d',l2(ql),ql); end
    pr('  %-32s %+14.4f %10d %14s %14s\n', BLK{k,4}, x(q), q, tstr, lstr);
end
pr('\n  SIGN of each pac_expectation at its own peak (the IH tell was a sign flip vs R1):\n');
for k=1:size(BLK,1)
    pe=BLK{k,1}; if ~has(pe), continue; end
    sc=100; if contains(pe,'pQ'), sc=1; end
    x=sc*g(pe); [~,q]=max(abs(x));
    pr('    %-32s %s   (peak %+.4f @Q%d ; @Q4 %+.4f ; @Q12 %+.4f)\n', BLK{k,4}, ...
       ternary(x(q)<0,'AMPLIFIES','CUSHIONS '), x(q), q, x(4), x(12));
end
fclose(fid);
type(fullfile(OUTD,sprintf('results_pac_audit_R%d.txt',regime)));

function s=ternary(c,a,b), if c, s=a; else, s=b; end, end
end
