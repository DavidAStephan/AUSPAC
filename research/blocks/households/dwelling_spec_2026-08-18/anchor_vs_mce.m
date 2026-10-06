function anchor_vs_mce(regime, pacfull)
% anchor_vs_mce(regime, pacfull) -- 100bp monetary IH response by regime and anchor form.
%
% THE POINT. The kappa form used in REGIME=0/2,
%     pac_expectation_pac_ih = kappa_pac_ih*(ANCHOR - ih_hat(-1)),
% is an APPROXIMATION to the true discounted sum of expected future target changes. REGIME=1
% computes that sum EXACTLY by solving forward:
%     pac_expectation_pac_ih = (1-b0_ih)*beta_pac*pac_expectation_pac_ih(+1) + b0_ih*(ih_hat - ih_hat(-1))
% and the chi_ih_pacfull switch lives in the @#else branch, so REGIME=1 is INVARIANT to it
% (verified: pop_lr identical to 6 dp across PACFULL=0/1).
%
% REGIME=1 is therefore an INDEPENDENT yardstick for which anchor is right -- one that owes
% nothing to the family comparison. If the BI-consistent anchor is the better approximation,
% REGIME=0/2 with PACFULL=1 should land closer to REGIME=1 than PACFULL=0 does.
%
%   matlab -sd dynare -batch "addpath('../research/blocks/households/dwelling_spec_2026-08-18'); anchor_vs_mce(0,1)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d -DPACFULL=%d nograph nolog noclearall', regime, pacfull));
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
pk=@(x) find(abs(x)==max(abs(x)),1);

ih=100*g('ln_ih_level'); q=100*g('ln_Q'); pe=100*g('pac_expectation_pac_ih'); iht=100*g('ih_hat');
OUTD=fileparts(mfilename('fullpath'));
fid=fopen(fullfile(OUTD,sprintf('anchor_vs_mce_R%d_P%d.txt',regime,pacfull)),'w');
fprintf(fid,'R%d PACFULL=%d | IH %+.4f @Q%d | GDP %+.4f @Q%d | IH/GDP %.3f | pac_exp %+.4f @Q%d | ih_hat %+.4f @Q%d | IH@Q8 %+.4f IH@Q20 %+.4f\n', ...
    regime, pacfull, ih(pk(ih)), pk(ih), q(pk(q)), pk(q), abs(ih(pk(ih))/q(pk(q))), pe(pk(pe)), pk(pe), iht(pk(iht)), pk(iht), ih(8), ih(20));
fclose(fid);
type(fullfile(OUTD,sprintf('anchor_vs_mce_R%d_P%d.txt',regime,pacfull)));
end
