% kpn_measure.m -- A5 kappa_pac_n scratch test (register 1.-60, authorized).
% Runs (1) au_pac_KPN_SCRATCH.mod REGIME=0 (kappa-form employment expectation),
%      (2) live au_pac.mod REGIME=1 (exact benchmark),
% then recompiles live REGIME=0. Reports the employment expectation path, target, level,
% and Okun trough ratios, mirroring pac_expectation_audit.m's construction.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_residuals_2026-08-18';
fid = fopen(fullfile(outdir,'kpn_results.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
H=80; TI=0.25;

CFG = {'au_pac_KPN_SCRATCH', 0, 'KAPPA-FORM R0 (scratch)'; ...
       'au_pac',             1, 'EXACT R1 (live benchmark)'};
for k=1:2
    mod=CFG{k,1}; reg=CFG{k,2}; lab=CFG{k,3};
    eval(sprintf('dynare %s.mod -DREGIME=%d nograph nolog noclearall fast', mod, reg));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('kpn(%s)',lab));
    dr=oo_.dr; iv=dr.order_var;
    if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
    else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
    sidx=iv(ns+(1:(np+nb)));
    u=zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_i'))=TI;
    Y=zeros(M_.endo_nbr,H); Y(iv,1)=dr.ghu*u;
    for t=2:H, Y(iv,t)=dr.ghx*Y(sidx,t-1); end
    en=cellstr(M_.endo_names);
    g=@(v) Y(find(strcmp(en,v),1),:).';
    pe=g('pac_expectation_pac_n_nm'); nh=g('n_hat'); lv=g('ln_n_level_nm');
    lnN=g('ln_N'); lnQ=g('ln_Q');
    [pv,pq]=max(abs(pe)); [tv,tq]=max(abs(nh)); [lvv,lvq]=max(abs(lv));
    [nv,nq]=max(abs(lnN)); [qv,qq]=max(abs(lnQ));
    pp('== %s ==', lab);
    pp('  pac_exp   peak %+8.4f @Q%-3d (x100)', 100*pe(pq)*sign(1), pq);
    pp('  n_hat     peak %+8.4f @Q%-3d', 100*nh(tq), tq);
    pp('  ln_n_nm   peak %+8.4f @Q%-3d', 100*lv(lvq), lvq);
    pp('  ln_N      peak %+8.4f @Q%-3d ; ln_Q peak %+8.4f @Q%-3d ; N/Q ratio %.3f', ...
       100*lnN(nq), nq, 100*lnQ(qq), qq, abs(lnN(nq)/lnQ(qq)));
    pp('  exp-per-unit-target %.3f', abs(pe(pq)/nh(tq)));
    pp('');
end
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
pp('build restored to live REGIME=0.');
fclose(fid);
fprintf('\nwrote kpn_results.txt\n');
