function d4_leg_irf_implication()
% d4_leg_irf_implication -- what would adopting the estimated D4-mortgage-rate leg do to the
% dwelling-investment monetary IRF? PARTIAL arithmetic: it evaluates the new leg along the
% BASELINE i_lh path and cumulates it into ln_ih_level. It does NOT re-solve the model, so it
% ignores (i) the EC feedback that pulls ln_ih back toward ih_hat once it moves, and (ii) any
% general-equilibrium response. The EC feedback is the big one and it is OFFSETTING, so this
% is an UPPER BOUND on the leg's contribution.
%
%   matlab -sd dynare -batch "addpath('../research/blocks/households/dwelling_spec_2026-08-18'); d4_leg_irf_implication"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base','dynare au_pac.mod -DREGIME=0 nograph nolog noclearall');
M_=evalin('base','M_'); oo_=evalin('base','oo_');

H=80; TI=0.25;
dr=oo_.dr; iv=dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx=iv(ns+(1:(np+nb)));
u=zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_i'))=TI;
Y=zeros(M_.endo_nbr,H); Y(iv,1)=dr.ghu*u;
for t=2:H, Y(iv,t)=dr.ghx*Y(sidx,t-1); end
g=@(v) Y(find(strcmp(cellstr(M_.endo_names),v),1),:).';
p=@(nm) M_.params(strcmp(cellstr(M_.param_names,nm)));

ilh=g('i_lh'); ih=g('ln_ih_level'); lnQ=g('ln_Q');
d4=[zeros(4,1); ilh(5:end)-ilh(1:end-4)];        % %/q change over 4 quarters
d4l=[0; d4(1:end-1)];                            % the leg enters lagged, as estimated

OUTD=fillp(); fid=fopen(fullfile(OUTD,'results_d4_leg_irf_implication.txt'),'w');
pr=@(varargin) fprintf(fid,varargin{:});
pr('d4_leg_irf_implication -- PARTIAL (upper-bound) IRF arithmetic for the estimated D4 leg\n');
pr('REGIME=0, 100bp eps_i. Regressor as estimated in x11: 100*D4(i_lh)(-1), coefficient in pp/q.\n');
pr('NOT a re-solution: no EC feedback (offsetting), no GE. Read as an upper bound.\n\n');
pr('  i_lh path (%%/q dev): @Q1 %+.4f  peak %+.4f @Q%d  @Q20 %+.4f\n', ilh(1), ilh(pk(ilh)), pk(ilh), ilh(20));
pr('  100*D4(i_lh) peak %+.4f @Q%d\n\n', 100*d4(pk(d4)), pk(d4));

cands=[-0.0343 -0.0465 -0.0558 -0.0630];
lbl={'S5  fully-data, c_eg controlled (HAC t -1.86)  [most conservative]', ...
     'S2  data-built D4 (HAC t -2.32)', ...
     'S1  model-consistent replayed i_lh (HAC t -3.03)  [central]', ...
     'S3  model-consistent + uc control (HAC t -3.52)  [largest]'};
pr('  %-52s %10s %10s %10s\n','spec','dIH @Q8','dIH @Q12','dIH @Q20');
for k=1:numel(cands)
    contrib=cands(k)*100*d4l;                    % pp/q added to dln_ih
    c=cumsum(contrib);                           % pp added to ln_ih_level
    pr('  %-52s %+10.4f %+10.4f %+10.4f\n', lbl{k}, c(8), c(12), c(20));
end
pr('\n  BASELINE ln_ih_level: @Q8 %+.4f%%  @Q12 %+.4f%%  @Q20 %+.4f%%  (trough %+.4f%% @Q%d)\n', ...
   100*ih(8), 100*ih(12), 100*ih(20), 100*ih(pk(ih)), pk(ih));
pr('  BASELINE ln_Q trough %+.4f%% @Q%d ; IH/GDP ratio %.2f\n', 100*lnQ(pk(lnQ)), pk(lnQ), abs(ih(pk(ih))/lnQ(pk(lnQ))));
cc=cands(3)*100*cumsum(d4l);
pr('\n  At the CENTRAL estimate (S1), IH trough would deepen from %+.3f%% to about %+.3f%%\n', ...
   100*ih(pk(ih)), 100*ih(pk(ih))+cc(pk(ih)));
pr('  => IH/GDP ratio moves from %.2f to at most %.2f, against a family ~3.5.\n', ...
   abs(ih(pk(ih))/lnQ(pk(lnQ))), abs((ih(pk(ih))+cc(pk(ih))/100)/lnQ(pk(lnQ))));
pr('\n  READ THIS CAREFULLY. The upper bound BRACKETS the family value, so on this arithmetic the\n');
pr('  leg IS potentially gap-sized -- it is the only estimate-backed lever found in this pass that\n');
pr('  could close the IH/GDP gap without touching a closed ruling. Two caveats bound the claim:\n');
pr('    (i) the omitted EC feedback is OFFSETTING and large -- b0_ih is 0.5397, the fastest in the\n');
pr('        comparator set, so ln_ih is pulled back toward ih_hat quickly once it moves. The true\n');
pr('        re-solved effect will be materially smaller than this bound.\n');
pr('    (ii) the leg MEAN-REVERTS: D4(i_lh) turns negative as the rule unwinds the tightening, so\n');
pr('        the contribution flips sign by ~Q20 (see the +0.03/+0.05 column). It deepens the\n');
pr('        TROUGH without changing the long run -- exactly the "front-loaded, partly mean-\n');
pr('        reverting" shape the 2026-08-18 family check predicted for this object.\n');
pr('  Only a re-solution with the leg wired can settle the size. That is a .mod change and is\n');
pr('  therefore left to the principal.\n');
fclose(fid);
type(fullfile(OUTD,'results_d4_leg_irf_implication.txt'));

function q=pk(x), [~,q]=max(abs(x)); end
function d=fillp(), d=fileparts(mfilename('fullpath')); end
end
