% probe_nmk.m -- verify the demand-determined non-market rebuild behaves as intended.
%  (a) eps_g (govt consumption) now moves non-market OUTPUT + EMPLOYMENT via demand (PEER-A HUC).
%  (b) eps_lambdaN_LR (permanent TFP) keeps non-market ~1:1 with the economy (Q3 neutrality).
% Production regime = VAR (REGIME=0). oo_.irfs.<var>_<shock> are 1-std deviations, irf=200.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall;

g  = @(v,s) oo_.irfs.([v '_' s]);
pk = @(x) x(find(abs(x)==max(abs(x)),1));         % peak (signed)
en = @(x) x(end);                                 % end-of-horizon (~LR for irf=200)

fprintf('\n================ NON-MARKET DEMAND-DETERMINED PROBE (REGIME=0/VAR) ================\n');

fprintf('\n[a] GOVT-CONSUMPTION shock eps_g  (expect non-market output+employment to MOVE):\n');
for v = {'ln_Q_nmk','ln_N_nmk','ln_Q','ln_N'}
    x = g(v{1},'eps_g')*100;
    fprintf('   %-16s peak %+8.4f%%   end %+8.4f%%\n', v{1}, pk(x), en(x));
end

fprintf('\n[b] PERMANENT-TFP shock eps_lambdaN_LR  (expect non-market ~1:1 with GDP at end):\n');
qnmk = g('ln_Q_nmk','eps_lambdaN_LR')*100;  q = g('ln_Q','eps_lambdaN_LR')*100;
qnnmk= g('ln_QN_nmk','eps_lambdaN_LR')*100; qn= g('ln_QN','eps_lambdaN_LR')*100;
fprintf('   ln_Q (GDP)      end %+8.4f%%\n', en(q));
fprintf('   ln_Q_nmk        end %+8.4f%%   ratio ln_Q_nmk/ln_Q = %.4f  (target ~1.0)\n', en(qnmk), en(qnmk)/en(q));
fprintf('   ln_QN (pot)     end %+8.4f%%\n', en(qn));
fprintf('   ln_QN_nmk (sup) end %+8.4f%%   ratio ln_QN_nmk/ln_QN = %.4f\n', en(qnnmk), en(qnnmk)/en(qn));

fprintf('\n[c] MONETARY shock eps_i (sanity; non-market now demand-responsive):\n');
for v = {'yhat_au','ln_Q_nmk','ln_N_nmk'}
    x = g(v{1},'eps_i')*100;
    fprintf('   %-16s peak %+8.4f%%   end %+8.4f%%\n', v{1}, pk(x), en(x));
end
fprintf('==================================================================================\n');
