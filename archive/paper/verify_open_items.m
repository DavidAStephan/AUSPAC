% verify_open_items.m -- FINAL VERIFIER: measure the three audit items (18, 27, 28)
% that were left OPEN for want of a pin. DEFAULT build, monetary shock, pin scaling.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_ options_;
dynare au_pac.mod nograph
outdir = fullfile('..','research','paper_rdp/rdp_fix_2026-07-31','_verifier');
fid = fopen(fullfile(outdir,'open_items_18_27_28.txt'),'w');
sc = 0.25/0.1105;   % pin convention: 100bp eps_i
fprintf(fid,'scale = 0.25/0.1105 = %.6f\n', sc);
g = @(v) oo_.irfs.([v '_eps_i']);

% --- item 18: ln_Q at H=200 under the monetary shock (S11 says -0.005, App F says -0.011)
x = g('ln_Q')*sc*100;
fprintf(fid,'ln_Q  trough %+.4f @Q%d\n', min(x), find(x==min(x),1));
fprintf(fid,'ln_Q  @H200 = %+.6f  @H199 = %+.6f  @H150 = %+.6f\n', x(200), x(199), x(150));

% --- item 27: dln_ib at Q4 (A_pac says -0.260, S06/S11 say -0.261)
y = g('dln_ib')*sc*100;
fprintf(fid,'dln_ib Q4 = %+.6f  (published -0.260 vs -0.261)\n', y(4));
fprintf(fid,'dln_ib Q1..Q6 = %+.6f %+.6f %+.6f %+.6f %+.6f %+.6f\n', y(1:6));

% --- item 28: nominal GDP trough decomposition
for v = {'ln_QN','ln_Q','pQ_level'}
    if isfield(oo_.irfs, [v{1} '_eps_i'])
        z = g(v{1})*sc*100;
        fprintf(fid,'%-9s trough %+.6f @Q%d\n', v{1}, min(z), find(z==min(z),1));
    else
        fprintf(fid,'%-9s NOT IN IRF SET\n', v{1});
    end
end
if isfield(oo_.irfs,'ln_QN_eps_i') && isfield(oo_.irfs,'ln_Q_eps_i') && isfield(oo_.irfs,'pQ_level_eps_i')
    n = g('ln_QN')*sc*100; r = g('ln_Q')*sc*100; d = g('pQ_level')*sc*100;
    [mn,in] = min(n);
    fprintf(fid,'at ln_QN trough Q%d: nominal %+.6f = real %+.6f + deflator %+.6f (sum %+.6f)\n', ...
            in, mn, r(in), d(in), r(in)+d(in));
end
fclose(fid);
type(fullfile(outdir,'open_items_18_27_28.txt'))
