% verify_irf_final.m -- FINAL VERIFIER: read the impact legs of s_gap under eps_pcom
% direct from a live DEFAULT-build solve. Run: matlab -sd archive -batch "verify_irf_final"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_ options_;
dynare au_pac.mod nograph
outdir = fullfile('..','research','paper_rdp/rdp_fix_2026-07-31','_verifier');
if ~exist(outdir,'dir'); mkdir(outdir); end
fid = fopen(fullfile(outdir,'irf_impact_checks.txt'),'w');

sig = sqrt(M_.Sigma_e(strcmp(cellstr(M_.exo_names),'eps_pcom'), strcmp(cellstr(M_.exo_names),'eps_pcom')));
scale = 10/ (sig*100);   % pin convention: eps_pcom target = 10 (percent)
fprintf(fid,'sigma_eps_pcom = %.6f (native)\n', sig);
fprintf(fid,'pin scale used in repin_irf = 10/6.4933 = %.4f ; here 10/(100*sigma) = %.4f\n', 10/6.4933, scale);

get = @(v) oo_.irfs.([v '_eps_pcom']);
vars = {'s_gap','pi_au','pcom_gap','piQ','yhat_au','ln_Q','pi_us_gap'};
for k = 1:numel(vars)
    if isfield(oo_.irfs, [vars{k} '_eps_pcom'])
        x = get(vars{k});
        fprintf(fid,'%-10s raw Q1..Q4 = %+.8f %+.8f %+.8f %+.8f\n', vars{k}, x(1),x(2),x(3),x(4));
    else
        fprintf(fid,'%-10s NOT IN IRF SET\n', vars{k});
    end
end

% scaled to the pin convention (10% eps_pcom), fraction-class x100
sc = 10/6.4933;
s  = get('s_gap')*sc*100;
pa = get('pi_au')*sc;          % percent-class, printed as-is
pq = get('piQ')*sc;
ya = get('yhat_au')*sc*100;
lq = get('ln_Q')*sc*100;
pg = get('pcom_gap')*sc;
fprintf(fid,'\n--- scaled to pin convention (x%.6f) ---\n', sc);
fprintf(fid,'s_gap   Q1 %+.4f  Q2 %+.4f  Q4 %+.4f   (pins: -0.1884 / -0.5810 / -1.6935)\n', s(1),s(2),s(4));
[mv,mi]=min(s); fprintf(fid,'s_gap   peak %+.4f @Q%d   (pin: -4.211 @Q13)\n', mv, mi);
fprintf(fid,'pi_au   Q1 %+.6f   (pin peak +0.112 %%/q @Q1)\n', pa(1));
fprintf(fid,'piQ     Q1 %+.6f   (pin peak +1.409 %%/q @Q1)\n', pq(1));
fprintf(fid,'pcom_gap Q1 %+.6f  (raw x scale, NOT x100)\n', pg(1));
fprintf(fid,'pcom_gap Q1 x100 %+.6f\n', pg(1)*100);
[mv,mi]=max(ya); fprintf(fid,'yhat_au peak %+.4f @Q%d (pin +0.246 @Q39)\n', mv, mi);
[mv,mi]=max(lq); fprintf(fid,'ln_Q    peak %+.4f @Q%d (pin +0.599 @Q43)\n', mv, mi);

% --- impact arithmetic check as published in S09 ---
b = M_.params(strcmp(cellstr(M_.param_names),'beta_s_tot'));
api = M_.params(strcmp(cellstr(M_.param_names),'alpha_s_pi'));
fprintf(fid,'\n--- S09 impact-arithmetic check ---\n');
fprintf(fid,'beta_s_tot=%.6g  alpha_s_pi=%.6g\n', b, api);
fprintf(fid,'beta_s_tot * pcom_gap(Q1) * 100 = %+.6f pp\n', b*pg(1)*100);
fprintf(fid,'alpha_s_pi * (pi_au(Q1)-pi_us_gap(Q1)) * 100 = ');
if isfield(oo_.irfs,'pi_us_gap_eps_pcom'); pu = get('pi_us_gap')*sc; else; pu = 0*pa; end
fprintf(fid,'%+.6f pp\n', api*(pa(1)-pu(1))*100);
fprintf(fid,'sum of the two legs = %+.6f pp   vs pinned s_gap Q1 %+.6f pp\n', ...
        -(b*pg(1)*100) - api*(pa(1)-pu(1))*100, s(1));
fprintf(fid,'pi_au(Q1) scaled = %.6f (paper writes 0.1116)\n', pa(1));
fclose(fid);
type(fullfile(outdir,'irf_impact_checks.txt'))
