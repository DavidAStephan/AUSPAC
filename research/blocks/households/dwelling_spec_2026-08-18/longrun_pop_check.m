function longrun_pop_check(regime, pacfull)
% longrun_pop_check(regime, pacfull) -- permanent-supply-shock long-run properties under the
% BI-consistent IH PAC anchor (register 1.-53). Answers: does +1% permanent population still
% deliver +1% long-run GDP once the dwelling PAC expectation anchors on the target's full AR
% forcing term?
%
% The pop leg is copied VERBATIM from dynare/gates/check_bk.m (the pop_ok/tot_ok legs added at
% register 1.-47) so the number is the gate's number, not a re-derivation:
%   pop_lr = ln_Q(Q1199) / ln_Leff_cyc(Q1199)   on a unit eps_pop_bar   [1 = homogeneity]
%   tot_lr = 100*ln_Q(Q1199)*(10/pcom_bar(Q1199)) on a unit eps_tot_perm [%-dev at pcom_bar=+10]
% check_bk applies POP_LR_TOL = 0.05 and pins tot_lr per regime (R2 0.7512, R1 0.7645).
% NB check_bk_var (REGIME=0) carries NO permanent-shock leg, so REGIME=0 is only ever checked
% by this kind of script; check_bk.m's own comment records REGIME=0 delivering 1.0008.
%
% Also reports the LEVEL long run of the expenditure components, which is where a growth-
% neutrality break in the dwelling block would show up first (IH must rise 1:1 with population,
% i.e. dwelling capital per head constant).
%
%   DYN_FLAGS unused; regime and pacfull are passed explicitly and compiled here.
%   matlab -sd dynare -batch "addpath('../research/blocks/households/dwelling_spec_2026-08-18'); longrun_pop_check(0,1)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
if nargin<1, regime=0; end
if nargin<2, pacfull=0; end
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d -DPACFULL=%d nograph nolog noclearall', regime, pacfull));
M_=evalin('base','M_'); oo_=evalin('base','oo_');

Tlr=1200;
drx=oo_.dr; ivx=drx.order_var;
if isfield(drx,'nstatic'), ns_=drx.nstatic; np_=drx.npred; nb_=drx.nboth;
else, ns_=M_.nstatic; np_=M_.npred; nb_=M_.nboth; end
stx=ivx(ns_+(1:(np_+nb_)));
en_=cellstr(M_.endo_names); ex_=cellstr(M_.exo_names);
R=@(v) find(strcmp(en_,v),1);

    function Y=run_perm(shock)
        j_=find(strcmp(ex_,shock));
        assert(~isempty(j_),'shock %s not found',shock);
        Y=zeros(M_.endo_nbr,Tlr); u0=zeros(M_.exo_nbr,1); u0(j_)=1;
        Y(ivx,1)=drx.ghu*u0;
        for t=2:Tlr, Y(ivx,t)=drx.ghx*Y(stx,t-1); end
    end

Yp=run_perm('eps_pop_bar');
Yt=run_perm('eps_tot_perm');
q=Tlr-1;                                   % the gate reads Q1199

pop_lr = Yp(R('ln_Q'),q) / Yp(R('ln_Leff_cyc'),q);
tot_lr = 100*Yt(R('ln_Q'),q) * (10/Yt(R('pcom_bar'),q));
POP_LR_TOL=0.05;
pin = struct('R2',0.7512,'R1',0.7645,'R0',0.7512);
switch regime, case 1, tot_pin=pin.R1; case 2, tot_pin=pin.R2; otherwise, tot_pin=pin.R0; end
pop_ok = abs(pop_lr-1)<=POP_LR_TOL;
tot_ok = abs(tot_lr-tot_pin)<=0.02;

OUTD=fileparts(mfilename('fullpath'));
fn=fullfile(OUTD,sprintf('results_longrun_pop_R%d_PACFULL%d.txt',regime,pacfull));
fid=fopen(fn,'w'); pr=@(varargin) fprintf(fid,varargin{:});
rn={'REGIME=0 backward VAR (production)','REGIME=1 full MCE','REGIME=2 HYBRID'};
pr('longrun_pop_check -- REGIME=%d, PACFULL=%d  [%s]\n', regime, pacfull, rn{regime+1});
pr('PACFULL=0 = production IH PAC anchor (income only); 1 = BI-consistent full AR forcing term.\n');
pr('pop leg copied verbatim from dynare/gates/check_bk.m (register 1.-47).\n\n');

pr('=== LEG 1: PERMANENT +1%% POPULATION (eps_pop_bar), long-run homogeneity ===\n');
pr('  pop_lr = ln_Q/ln_Leff_cyc @Q%d = %.6f   [|.-1| <= %.2f  =>  pop_ok = %d]\n', q, pop_lr, POP_LR_TOL, pop_ok);
pr('  (1.0 = a 1%% bigger population gives a 1%% bigger economy: constant per-head levels)\n\n');

% component long runs, normalised so trend labour = 1.00
nrm = Yp(R('ln_Leff_cyc'),q);
comp={'ln_Q','GDP'; 'ln_Leff_cyc','trend labour (normaliser)'; 'ln_C','consumption C'; ...
      'ln_IH','dwelling investment IH'; 'ln_IB','business investment BI'; ...
      'ln_K_dw','dwelling capital K_dw'; 'ln_pop_bar','population'};
pr('  component long run @Q%d, normalised by trend labour (1.000 = rises 1:1 with population):\n', q);
for i=1:size(comp,1)
    r=R(comp{i,1});
    if isempty(r), pr('    %-30s [not in this build]\n', comp{i,2}); continue; end
    pr('    %-30s %8.4f\n', comp{i,2}, Yp(r,q)/nrm);
end
pr('\n  composition drift, as %%-of-shock (0 = the ratio is unchanged in the long run;\n');
pr('  i.e. for a +1%% population shock these are pp of the 1%%):\n');
rq=R('ln_Q'); rih=R('ln_IH'); rkd=R('ln_K_dw'); rc=R('ln_C'); rpb=R('ln_pop_bar');
d=@(a,b) (Yp(a,q)-Yp(b,q))/nrm;
if ~isempty(rih), pr('    IH / GDP                       %+8.5f  (dwelling investment share)\n', d(rih,rq)); end
if ~isempty(rkd)&&~isempty(rpb), pr('    K_dw / population              %+8.5f  (dwellings per head)\n', d(rkd,rpb)); end
if ~isempty(rc),  pr('    C / GDP                        %+8.5f\n', d(rc,rq)); end

pr('\n=== LEG 2: PERMANENT TERMS-OF-TRADE (eps_tot_perm) destination ===\n');
pr('  tot_lr = %+.4f%%  [pin %+.4f, tol 0.02  =>  tot_ok = %d]\n', tot_lr, tot_pin, tot_ok);

pr('\n=== CONVERGENCE (has it actually settled by Q%d?) ===\n', q);
for v={'ln_Q','ln_IH','ln_K_dw'}
    r=R(v{1}); if isempty(r), continue; end
    pr('  %-12s Q200 %+9.5f  Q600 %+9.5f  Q1199 %+9.5f   |Q1199-Q600| = %.2e\n', v{1}, ...
       Yp(r,200)/nrm, Yp(r,600)/nrm, Yp(r,q)/nrm, abs(Yp(r,q)-Yp(r,600))/abs(nrm));
end
pr('\nVERDICT: pop_ok=%d tot_ok=%d\n', pop_ok, tot_ok);
fclose(fid);
type(fn);
end
