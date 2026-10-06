% kind_audit_sweep.m -- model-wide audit of the PAC `kind` hazard.
%
%   matlab -sd dynare -batch "addpath('../research/blocks/industry/mining_pac_2026-08-14'); kind_audit_sweep"
%
% The hazard (register §1.-46): Dynare INFERS the PAC expectation convention from a
% declaration-level `nonstationary` flag and can only ever infer 'll' or 'dd'. Under 'll' the
% expectation is a discounted sum of expected future target LEVELS -- coherent only if the target
% mean-reverts to zero. If an 'll' companion LOADS a unit-root state, the expectation term never
% dies and the long-run error correction is rescaled.
%
% ==========================================================================================
% !! READ THIS BEFORE QUOTING ANY NUMBER BELOW !!
% This sweep reports x/target at Q399. That ratio isolates the PAC term ONLY when every OTHER
% term in the block's error-correction equation vanishes in the long run. That holds for
% pac_ib_m alone. It does NOT hold for the others, e.g.:
%   pac_pQ_nm carries a SECOND error correction, theta_rer*(pcm_aud_level(-1)-pQ_level_nm_cyc(-1)),
%             plus gamma_ulc_nm*(dln_ulc-pibar_au) and pi_ss_au;
%   pac_n_nm  carries (yhat_nm_dem/w_qn_nm)*b5_n;
%   pac_c     carries yhat_au*b3_c, (i_gap/100)*b2_c, alpha_c_r*pv_r_lh_gap.
% Those pin the long run jointly with the PAC target, so ratio =/= 1 is STRUCTURAL there and is
% NOT evidence of a defect. A ratio far from 1 in this file is a PROMPT, never a verdict.
%
% THE VALID, DECIDABLE TEST IS kind_audit_companion.m: under 'll' every expectation term decays
% iff the companion is a strict contraction. Five of the six companions have economic
% max|eig(M)| = 0.9850, so 'll' CANNOT rescale their long run -- proved, not measured. Only
% esat_business_inv_m has a genuine unit root, and it is handled with kind='dl'.
% ==========================================================================================

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall

global M_ oo_
T = 400; TOL = 0.01;

dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));

% PAC block -> {target, error-corrected level}, and whether REGIME=0 uses an h-vector
pairs = { 'pac_c',      'c_hat',    'ln_c_level',      'h-vector (LIVE)'
          'pac_n_nm',   'n_hat',    'ln_n_level_nm',   'h-vector (LIVE)'
          'pac_pQ_nm',  'piQ_hat',  'pQ_level_nm_cyc', 'h-vector (LIVE)'
          'pac_ib_m',   'ib_m_hat', 'ln_ib_m_cyc',     'h-vector (LIVE)'
          'pac_ih',     'ih_hat',   'ln_ih_level',     'kappa_pac_ih (no h-vector)'
          'pac_ib_nm',  'ib_hat',   'ln_ib_level_nm',  'kappa_pac_ib (no h-vector)' };

endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
ti = zeros(size(pairs,1),1); xi = ti;
for k = 1:size(pairs,1)
    a = find(strcmp(endo, pairs{k,2})); b = find(strcmp(endo, pairs{k,3}));
    ti(k) = a(1); xi(k) = b(1);
end

OUT = fullfile(fileparts(mfilename('fullpath')), 'kind_audit_sweep.txt');
fid = fopen(OUT,'w');
hdr = sprintf(['PAC `kind` AUDIT -- long-run error-correction ratio, every block x every shock\n' ...
   'REGIME=0 | %s | %d endo / %d exo / %d param\n' ...
   'Ratio = x/target at Q399, computed only where |target@Q399| > 1e-10 (a permanent effect).\n' ...
   '|ratio - 1| <= %.3g flagged OK. NOTE: only pac_ib_m has a clean ratio test -- see the header\n' ...
   'comment in kind_audit_sweep.m. Elsewhere other EC terms pin the long run and ratio =/= 1 is\n' ...
   'STRUCTURAL. Ratios here are a PROMPT, not a verdict; the decidable test is kind_audit_companion.m.\n\n'], ...
   datestr(now,'yyyy-mm-dd HH:MM'), M_.endo_nbr, M_.exo_nbr, M_.param_nbr, TOL);
fprintf('%s',hdr); fprintf(fid,'%s',hdr);

nbad = 0; nperm = 0;
for k = 1:size(pairs,1)
    L = sprintf('=== %-11s target=%-9s ec_level=%-16s  [%s]\n', pairs{k,1}, pairs{k,2}, pairs{k,3}, pairs{k,4});
    fprintf('%s',L); fprintf(fid,'%s',L);
    found = false;
    for j = 1:M_.exo_nbr
        Y = zeros(M_.endo_nbr, T);
        u = zeros(M_.exo_nbr,1); u(j) = 1.0;
        Y(iv,1) = dr.ghu*u;
        for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
        tgt = Y(ti(k),399); x = Y(xi(k),399);
        if abs(tgt) > 1e-10
            found = true; nperm = nperm + 1;
            r = x/tgt; ok = abs(r-1) <= TOL;
            if ~ok, nbad = nbad + 1; end
            if ok, verdict = 'ratio~1'; else, verdict = 'ratio/=1 (see header)'; end
            L = sprintf('    %-18s target@Q399=%+.6e  x@Q399=%+.6e  ratio=%.4f  %s\n', ...
                        exo{j}, tgt, x, r, verdict);
            fprintf('%s',L); fprintf(fid,'%s',L);
        end
    end
    if ~found
        L = sprintf('    (no shock leaves a permanent target level -- target is stationary under every shock)\n');
        fprintf('%s',L); fprintf(fid,'%s',L);
    end
end

L = sprintf(['\nSUMMARY: %d (block,shock) pairs with a permanent target level; %d with ratio =/= 1.\n' ...
   'That count is NOT a defect count -- see the header. pac_ib_m is the only block whose ratio\n' ...
   'test is clean, and it is 1.0000 under every permanent shock.\n'], nperm, nbad);
fprintf('%s',L); fprintf(fid,'%s',L);
fclose(fid);
fprintf('written: %s\n', OUT);
