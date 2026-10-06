% r1_fiscal_native_se — S9 STAGE R1: the standard error of fiscal's NATIVE government-
% consumption ECM, which the block computes but does not report.
%
% WHY. fiscal is the one Class-A row whose native fit is SIGN-DIFFERENT from production's
% (au_ecm_pac_g native -0.0042 against a ported +0.0500; au_g_pac_L1 native -0.1312 against
% +0.8500). The project's standing doctrine — "never impose a stylised fact against a
% SIGNIFICANT estimate" (2026-06-14) — can only be applied to that row if the estimate's
% significance is known, and `fiscal.m` prints the point estimates alone.
%
% ⛔ IT DOES NOT TOUCH THE BLOCK. It re-runs the SAME direct OLS that fiscal.m:673-683 runs
% (the same deviation form, the same range construction, the same data file), and adds the
% covariance the block never computes. Read-only on dd_twin/; writes one report into
% research/model_build/dd_twin_port/s9_2026-08-31/.
%
% CWD contract: run from the REPO ROOT.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/dd_twin_port/s9_2026-08-31/r1_fiscal_native_se.m')"

% `run()` sets CWD to this file's directory, so locate the repo root from the file itself
% rather than asserting a CWD the caller cannot control (the self-locating pattern).
cd(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))));
assert(isfolder('dd_twin'), 'r1_fiscal_native_se: repo root not found from the script location');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;

dbase = dseries(fullfile('dd_twin', 'data', 'dbase_updated.mat'));

% --- fiscal.m:8-9 verbatim, so the sample is the block's own, not a re-chosen one -------
ok       = find(isfinite(dbase.AU_G.data) & isfinite(dbase.AU_YER.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

% --- fiscal.m:673-683 verbatim ---------------------------------------------------------
gG   = 0.75/100;
lg   = log(dbase.AU_G(rangeOLS).data);
lgm1 = log(dbase.AU_G(rangeOLS-1).data);
lgm2 = log(dbase.AU_G(rangeOLS-2).data);
gom1 = dbase.AU_G_O(rangeOLS-1).data;
yv   = (lg - lgm1) - gG;
Xv   = [((lgm1 - lgm2) - gG), (gom1 - lgm1)];
kp   = isfinite(yv) & all(isfinite(Xv), 2);
bnat = Xv(kp,:) \ yv(kp);

% --- the part the block does not compute ----------------------------------------------
X = Xv(kp,:); y = yv(kp);
n = size(X,1); k = size(X,2);
e = y - X*bnat;
s2 = (e'*e) / (n - k);
V  = s2 * inv(X'*X);                                       %#ok<MINV> — 2x2, exactness over speed
se = sqrt(diag(V));
tv = bnat ./ se;
R2 = 1 - (e'*e) / sum((y - mean(y)).^2);

PJ    = jsondecode(fileread(fullfile('dynare','aux','model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

fid = fopen(fullfile('research','model_build/dd_twin_port/s9_2026-08-31','r1_fiscal_native_se_report.txt'), 'w');
fprintf(fid, 'S9 R1 — fiscal NATIVE government-consumption ECM: the significance the block never printed\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'sample: %s..%s, %d usable observations (fiscal.m''s OWN range construction)\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), n);
fprintf(fid, 'form  : (dlogG - g) = rho*(dlogG(-1) - g) + b0*(AU_G_O(-1) - logG(-1)) + e,  g = %.4f\n\n', gG);
fprintf(fid, '  au_g_pac_L1   rho  native %+10.6f   se %8.6f   t %+7.2f   ported %+8.6f\n', ...
        bnat(1), se(1), tv(1), pprod('rho_g'));
fprintf(fid, '  au_ecm_pac_g  b0   native %+10.6f   se %8.6f   t %+7.2f   ported %+8.6f\n', ...
        bnat(2), se(2), tv(2), pprod('b0_g'));
fprintf(fid, '  R2 %.6f     residual s.d. %.6f\n\n', R2, sqrt(s2));
sig_b0  = abs(tv(2)) >= 1.96;
sig_rho = abs(tv(1)) >= 1.96;
fprintf(fid, '  b0  SIGNIFICANT at 5%%%% : %s\n', string(sig_b0));
fprintf(fid, '  rho SIGNIFICANT at 5%%%% : %s\n', string(sig_rho));
fprintf(fid, '  b0 WRONG-SIGNED for an error correction (b0 < 0 pushes G AWAY from target) : %s\n', ...
        string(bnat(2) < 0));
fprintf(fid, '\nWhat this decides, and only this: whether the 2026-06-14 doctrine ("never impose a\n');
fprintf(fid, 'stylised fact against a SIGNIFICANT estimate") BINDS on the fiscal row. It does not\n');
fprintf(fid, 'decide the row — that is the decision table''s job, with the IRF read beside it.\n');
fprintf(fid, '\nS9 R1 FISCAL NATIVE SIGNIFICANCE: MEASURED\n');
fclose(fid);
fprintf('rho %+.6f (se %.6f, t %+.2f) | b0 %+.6f (se %.6f, t %+.2f) | R2 %.4f | n %d\n', ...
        bnat(1), se(1), tv(1), bnat(2), se(2), tv(2), R2, n);
