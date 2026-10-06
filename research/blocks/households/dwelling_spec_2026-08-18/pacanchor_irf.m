function pacanchor_irf()
% pacanchor_irf -- the RE-SOLVED 100bp monetary IRF with the Delta-4 mortgage-rate leg wired
% into the IH PAC equation (register 1.-53 probe). This is what the partial arithmetic in
% results_d4_leg_irf_implication.txt could NOT settle: it omitted the EC feedback, which is
% large and offsetting (b0_ih 0.5397 is the fastest EC speed in the comparator set).
%
% METHOD. REGIME=0 is purely backward-looking, so the solution is exact from the Jacobian:
% T = -(J0\Jm1), R = -(J0\Jexo), IRF_k = T^(k-1) R e. That is the same machinery the repo's
% replay estimators (x6/x9/x11) already use. Two assertions guard it:
%   (i) the LEAD block of the Jacobian is zero (no forward terms in REGIME=0), and
%   (ii) at a_ih_d4r = 0 the Jacobian IRF reproduces Dynare's own dr.ghx/ghu IRF to ~1e-12.
% Only then are the perturbed-parameter solves trusted. Changing a parameter changes only the
% Jacobian, so no re-solve of a forward system is needed and resol() is not involved.
%
% Candidates:
%   0.00  baseline (leg off -- must reproduce the production IRF exactly)
%  -3.43  conservative (x11 S5: fully-data spec, c_eg on the data object, HAC t -1.86)
%  -5.58  central      (x11 S1: model-consistent replayed i_lh, HAC t -3.03)
%
%   matlab -sd dynare -batch "addpath('../research/blocks/households/dwelling_spec_2026-08-18'); d4_resolved_irf"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base','dynare au_pac.mod -DREGIME=0 nograph nolog noclearall');
M_=evalin('base','M_'); oo_=evalin('base','oo_');

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys; H=80; TI=0.25;
enames=cellstr(M_.endo_names); pnames=cellstr(M_.param_names);
row=@(v) find(strcmp(enames,v),1);
ipar=strcmp(pnames,'chi_ih_pacfull');
jshock=strcmp(cellstr(M_.exo_names),'eps_i');

    function Y=irf_from_params(pv)
        P=M_.params; P(ipar)=pv;
        g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), P, ss, ...
                M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
        Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jp1=g1(:,2*n+1:3*n); Jexo=g1(:,3*n+1:3*n+ne);
        assert(max(abs(Jp1(:)))<1e-12, 'LEAD block non-zero -- REGIME=0 is not purely backward; this method is invalid');
        T=-(J0\Jm1); R=-(J0\Jexo);
        % Stability for a purely backward model. NB the BASELINE spectral radius is exactly 1:
        % the model carries unit roots BY DESIGN (ph_gap = ph_gap(-1) + dln_ph is an integrator,
        % plus the trend/permanent states). So "max|eig| < 1" is the WRONG test -- it fails on the
        % production model. The meaningful test is whether the leg adds EXPLOSIVE roots.
        ev=abs(eig(T));
        SPEC(end+1)=max(ev); NEXP(end+1)=nnz(ev>1+1e-8); %#ok<AGROW>
        u=zeros(ne,1); u(jshock)=TI;
        Y=zeros(n,H); Y(:,1)=R*u;
        for t=2:H, Y(:,t)=T*Y(:,t-1); end
    end
SPEC=[]; NEXP=[];

% ---- validation: Jacobian IRF at the live parameter vs Dynare's own dr solution ----
dr=oo_.dr; iv=dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx=iv(ns+(1:(np+nb)));
u=zeros(ne,1); u(jshock)=TI;
Yd=zeros(n,H); Yd(iv,1)=dr.ghu*u;
for t=2:H, Yd(iv,t)=dr.ghx*Yd(sidx,t-1); end
Yj=irf_from_params(M_.params(ipar));
err=max(abs(Yj(:)-Yd(:)));
assert(err<1e-8, 'Jacobian IRF does not reproduce Dynare dr solution (max err %.3e)', err);

cands=[0 1];
lab={'production anchor','BI-consistent anchor'};
S=cell(1,2); for k=1:2, S{k}=irf_from_params(cands(k)); end
gp=@(k,v) S{k}(row(v),:).';

OUTD=fileparts(mfilename('fullpath'));
fid=fopen(fullfile(OUTD,'results_pacanchor_irf.txt'),'w');
pr=@(varargin) fprintf(fid,varargin{:});
pr('pacanchor_irf -- RE-SOLVED 100bp monetary IRF (REGIME=0). Tests whether the IH PAC\n');
pr('EXPECTATION ANCHOR should be the target''s FULL AR forcing term, as business investment\n');
pr('already does (pac_expectation_pac_ib_nm anchors on ln_QN_nm_cyc - sigma_nm*rKB_hat = ib_hat''s\n');
pr('full forcing term), instead of the income part alone. chi_ih_pacfull = 0 vs 1.\n');
pr('Register 1.-53 probe. NOT a promotion: au_pac.mod is reverted after this run.\n');
pr('method validated: Jacobian IRF reproduces Dynare dr.ghx/ghu to max err %.2e; lead block zero.\n', err);
sp=SPEC(end-1:end); nx=NEXP(end-1:end);   % SPEC(1) = validation call at the live param; last 3 = candidates
pr('STABILITY. The BASELINE spectral radius is exactly 1 -- the model carries unit roots by design\n');
pr('(ph_gap is an integrator; trend/permanent states). The meaningful test is EXPLOSIVE roots:\n');
pr('   max|eig|       production %.6f  BI-consistent %.6f\n', sp(1), sp(2));
pr('   # roots >1     production %-9d BI-consistent %-9d\n', nx(1), nx(2));
assert(all(nx<=nx(1)), 'a candidate ADDS explosive roots vs baseline (%d -> %d)', nx(1), max(nx));
pr('   => the re-specified anchor adds no explosive root; stability unchanged from production.\n');
pr('fraction-class printed x100 (%%); percent-class as-is. Trough = largest |dev| over %dq.\n\n', H);

% Objects matched to the 2026-08-18 family-check table (GDP -0.346, C -0.583, BI -1.31,
% IH -0.46): C is the TOTAL ln_C (PAC level + star + rent leg), BI is the TOTAL ln_ib_level
% (non-mining + mining weighted), not the non-mining component alone.
VARS={'ln_Q','GDP'; 'ln_C','consumption C (total)'; 'ln_c_level','  of which: PAC c_level'; ...
      'ln_ih_level','DWELLING inv IH'; 'ln_ib_level','business inv BI (total)'; ...
      'ln_ib_level_nm','  of which: BI non-mining'; 'ph_gap','house prices ph_gap'; ...
      'ih_hat','IH target ih_hat'; 'pac_expectation_pac_ih','PAC expectation (cushion)'; 'u_gap','u_gap'; 's_gap','s_gap (AUD)'};
RATE={'pi_au','CPI pi_au (%/q)'; 'pi_w','wages pi_w (%/q)'; 'i_10y','i_10y (pp ann)'};
pr('=== TROUGHS (peak absolute deviation) ===\n');
pr('  %-22s %20s %20s\n','variable',lab{1},lab{2});
for j=1:size(VARS,1)
    c=cell(1,2);
    for k=1:2, x=100*gp(k,VARS{j,1}); [~,q]=max(abs(x)); c{k}=sprintf('%+8.3f @Q%-3d',x(q),q); end
    pr('  %-22s %20s %20s\n', VARS{j,2}, c{:});
end
for j=1:size(RATE,1)
    c=cell(1,2);
    for k=1:2, x=gp(k,RATE{j,1}); [~,q]=max(abs(x)); c{k}=sprintf('%+8.4f @Q%-3d',x(q),q); end
    pr('  %-22s %20s %20s\n', RATE{j,2}, c{:});
end

pr('\n=== THE HEADLINE RATIO ===\n');
for k=1:2
    q=100*gp(k,'ln_Q'); ih=100*gp(k,'ln_ih_level'); c=100*gp(k,'ln_C');
    [~,qi]=max(abs(q)); [~,ii]=max(abs(ih)); [~,ci]=max(abs(c));
    pr('  %-22s IH/GDP = %5.2f   C/GDP = %5.2f   (IH %+.3f%%, C %+.3f%%, GDP %+.3f%%)\n', ...
       lab{k}, abs(ih(ii)/q(qi)), abs(c(ci)/q(qi)), ih(ii), c(ci), q(qi));
end
pr('  family: IH/GDP -- FR-BDF WP1044 3.6, MARTIN ~3.8 (Exp A, NOT the 1q-shock experiment).\n');
pr('          C/GDP  -- family < 1 (their GDP falls are investment-led).\n');

QS=[1 2 4 6 8 10 12 16 20 30 40 60 80];
ih=cell(1,2); qq=cell(1,2);
for k=1:2, ih{k}=100*gp(k,'ln_ih_level'); qq{k}=100*gp(k,'ln_Q'); end
pr('\n=== IH PATH (%%) ===\n  %-6s %13s %13s\n','qtr',lab{1},lab{2});
for q=QS, pr('  Q%-5d %13.4f %13.4f\n', q, ih{1}(q), ih{2}(q)); end
pr('\n=== GDP PATH (%%) ===\n  %-6s %13s %13s\n','qtr',lab{1},lab{2});
for q=QS, pr('  Q%-5d %13.4f %13.4f\n', q, qq{1}(q), qq{2}(q)); end

pr('\n=== LONG-RUN CHECK (a DIFFERENCE term must not move the destination) ===\n');
for k=1:2
    a=100*gp(k,'ln_ih_level'); b=100*gp(k,'ln_Q'); c=100*gp(k,'ph_gap');
    pr('  %-22s IH @Q80 %+.4f%%  GDP @Q80 %+.4f%%  ph_gap @Q80 %+.4f%%\n', lab{k}, a(80), b(80), c(80));
end
fclose(fid);
type(fullfile(OUTD,'results_pacanchor_irf.txt'));
end
