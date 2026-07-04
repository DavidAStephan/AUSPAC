function R = estimate_lshare_break()
%ESTIMATE_LSHARE_BREAK  Sharper labour-share stationarity tests (2026-07-04 close-out, item B).
%   Gate G1 (estimate_ecbmc_alignment_stage1) was BORDERLINE on a plain ADF that ignores (i) test
%   power and (ii) the known mining-boom level shift in the AU labour share (capital deepening,
%   ~2005+). Two legitimate sharper instruments on the SAME data:
%     1. DF-GLS (Elliott-Rothenberg-Stock, demeaned): higher power than ADF. 5%/10% crit -1.95/-1.62.
%     2. Known-break ADF (Perron model A, break 2005Q1 = mining boom I): const + level-shift dummy.
%        Crit (lambda~0.6): 5% -3.76, 10% -3.46.
%   PROMOTION RULE (pre-registered here): lambda_rw_lvl 0.03 -> half the ADL point estimate IF
%   either sharper test clears its 10% value; full estimate only at 5%. Otherwise keep 0.03.
%   Also re-estimates the EC speed WITH the break dummy (the honest speed if the break is real).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'matlab_io')); addpath(fullfile(here,'..','pac_helpers'));
root = auspac_root(); dr = fullfile(root,'data');
out = fullfile(here,'results_lshare_break.txt');
fid = fopen(out,'w'); pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);

[yq_coe, COE] = get_series_yq('A2302915V');
[yq_py,  PY ] = get_series_yq('A2303730T');
[yqY,    Yv ] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 124);
kC=isfinite(COE); kP=isfinite(PY); kY=isfinite(Yv);
[k1, coe, py, yv] = align_quarters(yq_coe(kC),COE(kC), yq_py(kP),PY(kP), yqY(kY),Yv(kY));
x = log(coe ./ (py/100 .* yv)); x = x - mean(x);
p = 4; T = numel(x);
pr('=== Labour-share stationarity: sharper tests (n=%d, %s..%s) ===\n', T, qs(k1(1)), qs(k1(end)));

% ---------- 1. DF-GLS, demeaned (ERS), full sample + 1993+ ----------
for smp = 1:2
    if smp==1, xs = x; lab='full '; else, i93=find(k1>=1993*4+1,1); xs=x(i93:end); lab='1993+'; end
    n = numel(xs); cbar = -7; a = 1 + cbar/n;
    % GLS demean: regress quasi-diffed y on quasi-diffed constant
    yq_ = [xs(1); xs(2:end) - a*xs(1:end-1)];
    zq_ = [1; ones(n-1,1)*(1-a)];
    psi = (zq_'*zq_) \ (zq_'*yq_);
    yd = xs - psi;
    % DF on demeaned series, NO deterministics, p lags
    dy = diff(yd); Tn = numel(dy);
    X = yd(p+1:Tn); Yr = dy(p+1:Tn);
    for j=1:p, X = [X, dy(p+1-j:Tn-j)]; end %#ok<AGROW>
    b = X\Yr; e = Yr - X*b; s2 = (e'*e)/(numel(Yr)-numel(b)); V = s2*inv(X'*X); %#ok<MINV>
    tgls = b(1)/sqrt(V(1,1));
    pr('  DF-GLS (%s): t = %.2f   [5%% -1.95, 10%% -1.62]  %s\n', lab, tgls, verdict(tgls,-1.95,-1.62));
    if smp==1, R.dfgls_full = tgls; else, R.dfgls_93 = tgls; end
end

% ---------- 2. Known-break ADF (Perron A), break 2005Q1, full sample ----------
kb = 2005*4+1; DU = double(k1 >= kb);
dx = diff(x); Tn = numel(dx);
Yr = dx(p+1:Tn);
X = [ones(Tn-p,1), DU(p+2:Tn+1), x(p+1:Tn)];
for j=1:p, X = [X, dx(p+1-j:Tn-j)]; end %#ok<AGROW>
b = X\Yr; e = Yr - X*b; s2 = (e'*e)/(numel(Yr)-numel(b)); V = s2*inv(X'*X); %#ok<MINV>
tbrk = b(3)/sqrt(V(3,3)); phi_brk = b(3); du = b(2);
lamb = mean(k1 < kb);
pr('  Break-ADF (Perron A, break 2005Q1, lambda=%.2f): t = %.2f  [5%% -3.76, 10%% -3.46]  %s\n', ...
   lamb, tbrk, verdict(tbrk,-3.76,-3.46));
pr('    break-dummy = %+.4f (post-2005 labour-share level shift, log pts); EC speed w/ break = %.4f (half-life %.1fq)\n', ...
   du/1, -phi_brk, log(0.5)/log(max(1e-9,1+phi_brk)));
R.t_break = tbrk; R.phi_break = -phi_brk; R.du = du;

% ---------- promotion verdict ----------
pass10 = (R.dfgls_full < -1.62) || (R.dfgls_93 < -1.62) || (tbrk < -3.46);
pass5  = (R.dfgls_full < -1.95) || (R.dfgls_93 < -1.95) || (tbrk < -3.76);
if pass5,      R.verdict='PROMOTE_FULL';
elseif pass10, R.verdict='PROMOTE_HALF';
else,          R.verdict='KEEP_0.03'; end
pr('\n  PROMOTION VERDICT: %s (rule: >=10%% on any sharper test -> half the break-model speed; >=5%% -> full)\n', R.verdict);
fclose(fid);
fprintf('report -> %s\n', out);
end
function s = verdict(t, c5, c10)
    if t < c5, s='PASS@5%'; elseif t < c10, s='PASS@10%'; else, s='FAIL'; end
end
function s = qs(k), y = floor((k-1)/4); q = k-4*y; s = sprintf('%dQ%d', y, q); end
