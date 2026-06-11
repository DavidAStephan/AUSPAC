% extract_regime_table73.m -- paper-refresh artifact: 100bp monetary (eps_i) peak
% responses for the Section 7.3 regime tables (Tables 7.3.1 / 7.3.2).
% Extracts yhat_au, dln_c, dln_ib, dln_ih, dln_n, s_gap (all FRACTION class -> x100)
% and pi_au (percent class -> x1), scaled to a 100bp tightening (0.25/std_eps_i).
% Run per regime via DYN_FLAGS (extract_regime_irfs convention); writes OUTFILE.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags   = getenv('DYN_FLAGS'); if isempty(flags),   flags='-DREGIME=0'; end
outfile = getenv('OUTFILE');   if isempty(outfile), outfile='regime_table73.txt'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

stdv = sqrt(diag(M_.Sigma_e));
j  = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25/stdv(j);
VARS  = {'yhat_au','dln_c','dln_ib','dln_ih','dln_n','s_gap','pi_au'};
SCALE = [100,100,100,100,100,100,1];

fid = fopen(outfile,'w');
fprintf(fid,'config: %s   100bp eps_i (sc=%.4f)\n', flags, sc);
fprintf(fid,'%-10s %12s %5s %12s %5s\n','var','min','@Q','max','@Q');
for k=1:numel(VARS)
    fn=[VARS{k} '_eps_i'];
    if ~isfield(oo_.irfs,fn), fprintf(fid,'%-10s  (missing)\n',VARS{k}); continue; end
    x = oo_.irfs.(fn)(:)' * sc * SCALE(k);
    [mn,qn]=min(x); [mx,qx]=max(x);
    fprintf(fid,'%-10s %+12.4f %5d %+12.4f %5d\n', VARS{k}, mn, qn, mx, qx);
end
fclose(fid);
fprintf('WROTE %s (%s)\n', outfile, flags);
