% v_final_verify_k6.m -- FINAL-VERIFIER independent test of the criterion that A's ruling says
% kills COMFX: at the honestly-estimated beta_s_news (0.18-0.22 rather than the committed 0.0395),
% does the committed commodity->CPI impact pin (10% eps_pcom: pi_au peak +0.112 %/q @Q1) FLIP SIGN?
%
% Method: build ONCE with -DCOMFX=1 -DREGIME=0 (the branch the pin convention is anchored on and
% the regime whose commodity pins are committed), then sweep beta_s_news by overwriting M_.params
% and REBUILDING the exact backward state space (T,R) from au_pac.dynamic_g1 each time -- the same
% device repin_irf.m uses for its rho_hstar permanent-step override. Machine-precision, no Dynare
% IRF object, no re-preprocessing, so the only thing that changes across rows is the coefficient.
% eps_pcom is fired at an ABSOLUTE 10 (per cent), so nothing here depends on M_.Sigma_e.
% SIGN: s_gap UP = DEPRECIATION; pi_au is percent class (%/q, no x100).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/archive');
setenv('DYN_FLAGS','');
dynare au_pac.mod -DREGIME=0 -DCOMFX=1 nograph nolog noclearall fast

fid = fopen('diagnostics/v_final_verify_k6.txt','w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
ic = find(strcmp(M_.exo_names,'eps_pcom'),1);
ib = find(strcmp(M_.param_names,'beta_s_news'),1);
ir = find(strcmp(M_.param_names,'rho_rp_com'),1);
assert(~isempty(ib) && ~isempty(ic), 'COMFX block not compiled in -- check the -DCOMFX=1 flag took effect');
isg = find(strcmp(M_.endo_names,'s_gap'),1);
ipi = find(strcmp(M_.endo_names,'pi_au'),1);
ipQ = find(strcmp(M_.endo_names,'piQ'),1);

pp('FINAL-VERIFIER independent K6 test (REGIME=0, COMFX=1, exact backward T,R)  %s', datestr(now,31));
pp('committed base pins (COMFX=0): s_gap Q1 elast -0.018837 pp/pp ; pi_au Q1 +0.112 %%/q ; piQ Q1 +1.409 %%/q');
pp('rho_rp_com held at %.4f (COMFX default) throughout; only beta_s_news varies.', M_.params(ir));
pp('');
pp('%-14s | %-12s | %-12s | %-12s | %-10s', 'beta_s_news', 's_gap Q1 el', 'pi_au Q1', 'piQ Q1', 'K6 verdict');
for b = [0.0000 0.0395 0.1829 0.2163 0.2206]
    M_.params(ib) = b;
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T = -(g1(:,n+1:2*n)\g1(:,1:n)); R = -(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
    x = R(:,ic)*10.0;
    el  = 100*x(isg)/10.0;
    pi1 = x(ipi); pQ1 = x(ipQ);
    if pi1 < 0, vd = 'FIRES (flip)'; else, vd = 'silent'; end
    pp('%-14.4f | %+12.6f | %+12.4f | %+12.4f | %-10s', b, el, pi1, pQ1, vd);
end
pp('');
pp('READ: K6 = "does activation flip the committed positive commodity->CPI impact pin".');
pp('The s_gap column is model sign (negative = AUD appreciates); appreciation-positive = -1x.');
fclose(fid);
