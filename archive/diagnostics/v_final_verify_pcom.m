% v_final_verify_pcom.m -- FINAL-VERIFIER independent re-measurement of the commodity->FX
% impact elasticity in all three regimes. Deliberately NOT a call to repin_irf.m: this script
% re-derives the number from scratch so that a bug in repin_irf's own scaling arithmetic would
% show up as a disagreement rather than be reproduced.
%
% Two independent routes per regime where available:
%   (A) oo_.irfs (stoch_simul solution), scaled by 10/sigma(eps_pcom);
%   (B) REGIME=0 only: exact backward state-space (T,R) from dynamic_g1 at a unit shock scaled
%       to 10, which is INDEPENDENT of M_.Sigma_e entirely.
% Elasticity reported as pp of s_gap per pp of pcom = 100*irf_Q1(per 10% shock)/10.
% SIGN: s_gap UP = DEPRECIATION. A commodity boom must give s_gap < 0 (AUD appreciates).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/archive');
fid = fopen('diagnostics/v_final_verify_pcom.txt','w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pp('FINAL-VERIFIER independent commodity->FX impact re-measurement  %s', datestr(now,31));
pp('convention: 10%% eps_pcom ; elasticity = pp s_gap per pp pcom ; s_gap<0 = AUD APPRECIATES');
pp('');

res = nan(3,3);   % rows = regime 0,1,2 ; cols = [Q1 elast(A) Q2 pp Q4 pp]
q13 = nan(3,1);
elB = nan(3,1);

for reg = [0 2 1]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', reg));
    ic = find(strcmp(M_.exo_names,'eps_pcom'),1);
    sg = sqrt(M_.Sigma_e(ic,ic));
    % ---- route (A): stoch_simul irfs ----
    if isfield(oo_,'irfs') && isfield(oo_.irfs,'s_gap_eps_pcom')
        v = 100*(10.0/sg)*oo_.irfs.s_gap_eps_pcom(:);
        res(reg+1,:) = [v(1)/10.0, v(2), v(4)];
        if numel(v) >= 13, q13(reg+1) = v(13); end
    end
    % ---- route (B): exact backward T,R (REGIME=0 only; no Sigma_e dependence) ----
    if reg == 0
        n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
        g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
                M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
        Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
        T = -(J0\Jm1); R = -(J0\Jexo);
        ir = find(strcmp(M_.endo_names,'s_gap'),1);
        x = R(:,ic)*10.0; y = zeros(200,1); y(1) = x(ir);
        for h = 2:200, x = T*x; y(h) = x(ir); end
        elB(reg+1) = 100*y(1)/10.0;
        pp('R%d route(B) exact T,R  : Q1 elast %+.6f pp/pp ; Q13 %+.4f pp ; peak %+.4f pp @Q%d', ...
            reg, elB(reg+1), 100*y(13), 100*y(find(abs(y)==max(abs(y)),1)), find(abs(y)==max(abs(y)),1));
    end
    pp('R%d route(A) oo_.irfs   : Q1 elast %+.6f pp/pp ; Q2 %+.4f pp ; Q4 %+.4f pp ; Q13 %+.4f pp   [sigma(eps_pcom)=%.6f]', ...
        reg, res(reg+1,1), res(reg+1,2), res(reg+1,3), q13(reg+1), sg);
    if res(reg+1,1) < 0
        pp('   SIGN OK: s_gap<0 = AUD appreciates on impact');
    else
        pp('   *** WRONG SIGN ***');
    end
end

pp('');
pp('SUMMARY (model sign, pp/pp): R0 %+.6f | full-MCE(R1) %+.6f | HYBRID(R2) %+.6f', ...
    res(1,1), res(2,1), res(3,1));
pp('SUMMARY (appreciation-positive, pp/pp): R0 %+.6f | full-MCE %+.6f | HYBRID %+.6f', ...
    -res(1,1), -res(2,1), -res(3,1));
pp('R0 cross-route agreement |A-B| = %.3e', abs(res(1,1)-elB(1)));
pp('committed pins: R0 -0.018837 | R1 -0.018437 | R2 -0.019518');
pp('deltas vs committed: R0 %+.3e | R1 %+.3e | R2 %+.3e', ...
    res(1,1)-(-0.018837), res(2,1)-(-0.018437), res(3,1)-(-0.019518));
fclose(fid);
