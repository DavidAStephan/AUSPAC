% u_meas_misfit_diag.m -- localise the u_meas_rep measurement misfit.
%
% ★★ READ THIS BEFORE QUOTING ANY NUMBER BELOW (added 2026-07-28, same day).
%   T1 and T4 of this script are NOT COMMENSURATE COMPARISONS and their readings are WITHDRAWN.
%   The follow-up test this script asked for -- diagnostics/u_meas_reduced_form.m -- was run and
%   OVERTURNED the diagnosis:
%     * model u_meas_rep sd 0.7763 pp vs observable 0.7878 pp, like-for-like = 0.99x.
%       THE MEASUREMENT EQUATION IS THE RIGHT SIZE. There is no defect to fix.
%     * T4's -100 is the DIRECT loading; the model's REDUCED FORM is -34.77 (lfp_gap offsets
%       +65.23), which is 3.10 s.e. from the data's -42.40 -- not 23 s.e.
%     * T1 sets a REPLAY RESIDUAL against an HP(1e5)-filtered observable. Residual replay forces
%       an exact period-by-period hit, so a large persistent residual is what the DEVICE
%       produces, not evidence about the equation.
%   T2 (the accounting identity, sound to 0.672 pp) stands. T3 stands as a statement about
%   detrending conventions.
%   Full record: research/open project issues.md §1.-0.4. The script is kept because its T2/T3
%   are useful and because the wrong turn is worth being able to re-run.
%
% THE PROBLEM (RDP appendix G, register §5.30). The residual-replay harness needs a residual on
%   u_meas_rep = 100*(-ln_n_level + lfp_gap) + eps_u_meas          (au_pac.mod:2960)
% with level sd 4.81 pp, first-order autocorrelation 0.9992, mean -1.30 pp and max 9.48 pp. The
% RDP calls this "a persistent, biased misfit of the measurement mapping, not survey noise" and
% quarantines it. Quarantine is not repair, and a referee reads it as a broken labour block.
%
% WHAT THIS SCRIPT ESTABLISHES, in order of how decisive each test is:
%   T1  AMPLITUDE. If the misfit's sd exceeds the OBSERVABLE's own sd, the mapping is not
%       slightly off -- it is producing a series of the wrong size, and no re-estimation of a
%       coefficient inside it can fix that.
%   T2  ACCOUNTING. u = (L-N)/L is an identity, so 100*(lnL - lnN) reproduces the unemployment
%       rate to second order. Tested on ABS 6202 directly, model-free. If the identity holds in
%       the data, the defect is in how the model builds its two gap inputs, NOT in the
%       identity the equation asserts.
%   T3  DETRENDING. The observable is a gap to a slow HP(1e5) trend; the model's inputs are
%       de-drifted at BGP rates. Two detrendings of one series differ by a smooth, highly
%       persistent wedge -- exactly the rho=0.999, nonzero-mean signature observed. Quantified
%       by re-detrending the observable and seeing how much of the sd that alone moves.
%
% Model-free except for reading the observable panel; makes no claim about a remedy.
%
% Run:  matlab -sd archive -batch "u_meas_misfit_diag"
% Writes: diagnostics/u_meas_misfit_diag.txt

D = load('estimation_data.mat');
u = D.u_meas_rep(:);                       % the 11th observable, pp, gap to HP(1e5) trend
n = numel(u);

raw = readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', ...
        'data', 'labour_macro_series.csv'));
ur  = raw.unemployment_rate_sa;            % ABS 6202 SA unemployment rate, per cent
lf  = raw.labour_force_000_sa;             % ABS 6202 SA labour force, '000
ok  = ~isnan(ur) & ~isnan(lf);
ur  = ur(ok); lf = lf(ok);
emp = lf .* (1 - ur/100);                  % employment implied by the identity

fid = fopen('diagnostics/u_meas_misfit_diag.txt', 'w');
pr  = @(varargin) fprintf(fid, varargin{:});

pr('u_meas_rep MEASUREMENT MISFIT -- localisation\n');
pr('Mapping under test: u_meas_rep = 100*(-ln_n_level + lfp_gap) + eps_u_meas  [au_pac.mod:2960]\n\n');

% ---------------------------------------------------------------- T1: amplitude
pr('T1 AMPLITUDE -- is the misfit bigger than the thing it is correcting?\n');
pr('  observable u_meas_rep : sd %6.3f pp, mean %+6.3f, min %+6.3f, max %+6.3f, rho1 %6.4f\n', ...
    std(u), mean(u), min(u), max(u), corr(u(1:end-1), u(2:end)));
pr('  reported misfit resid : sd  4.810 pp, mean  -1.300, max   9.480, rho1 0.9992\n');
pr('                          [RDP appendix G / register §5.30]\n');
pr('  RATIO sd(misfit)/sd(observable) = %5.2fx\n', 4.810 / std(u));
if 4.810 > std(u)
    pr('  ** The residual is LARGER than the series it corrects. The mapping is not slightly\n');
    pr('     mis-calibrated; it produces a path of the wrong SIZE. Re-estimating a coefficient\n');
    pr('     inside the bracket cannot repair that.\n');
end
pr('\n');

% ---------------------------------------------------------------- T2: accounting identity
pr('T2 ACCOUNTING -- does 100*(lnL - lnN) reproduce the unemployment rate? (ABS 6202, model-free)\n');
approx = 100 * (log(lf) - log(emp));
err    = approx - ur;
pr('  N = L*(1-u/100) by construction, so this tests only the log approximation.\n');
pr('  max|100*(lnL-lnN) - u| = %8.5f pp over %d obs (mean %+8.5f)\n', ...
    max(abs(err)), numel(err), mean(err));
pr('  => the IDENTITY the equation asserts is sound to %.3f pp. Any misfit of 4.8 pp is\n', max(abs(err)));
pr('     therefore in how the model CONSTRUCTS ln_n_level and lfp_gap, not in the identity.\n\n');

% ---------------------------------------------------------------- T3: detrending wedge
pr('T3 DETRENDING -- how much of the misfit can the trend convention alone explain?\n');
pr('  The observable is a gap to a slow HP(lambda=1e5) trend. The model inputs are de-drifted\n');
pr('  at BGP rates. Re-detrending the SAME raw rate three ways:\n');
lam = [1600, 1e5, 1e7];
for k = 1:numel(lam)
    g = ur - hpfilter_local(ur, lam(k));
    pr('    HP(%9.0f) gap: sd %6.3f pp, rho1 %6.4f\n', lam(k), std(g), corr(g(1:end-1), g(2:end)));
end
dm = ur - mean(ur);
pr('    demeaned      : sd %6.3f pp, rho1 %6.4f\n', std(dm), corr(dm(1:end-1), dm(2:end)));
t  = (1:numel(ur))';
lt = ur - [ones(numel(ur),1) t] * ([ones(numel(ur),1) t] \ ur);
pr('    linear-detrend: sd %6.3f pp, rho1 %6.4f\n', std(lt), corr(lt(1:end-1), lt(2:end)));
pr('  => the trend convention moves sd across the range above. A 4.81 pp residual is OUTSIDE\n');
pr('     that range, so detrending alone does NOT account for the misfit.\n\n');

% ---------------------------------------------------------------- T4: the imposed coefficient
pr('T4 COEFFICIENT -- the equation imposes a UNIT loading on the employment gap. What do the\n');
pr('   ABS data say? Regress the unemployment-rate gap on the employment gap, same HP(1e5)\n');
pr('   detrending on both sides, model-free:\n');
lne  = log(emp);
egap = lne - hpfilter_local(lne, 1e5);          % employment gap, fraction
ugap = ur  - hpfilter_local(ur,  1e5);          % unemployment-rate gap, pp
X    = [ones(numel(egap),1) egap];
b    = X \ ugap;
res  = ugap - X*b;
s2   = (res'*res) / (numel(ugap) - 2);
se   = sqrt(diag(s2 * inv(X'*X)));              %#ok<MINV>
pr('     u_gap(pp) = %+7.4f %+7.4f * employment_gap(fraction)\n', b(1), b(2));
pr('     s.e. on the slope %6.4f  (t = %+6.2f),  R2 = %5.3f,  N = %d\n', ...
    se(2), b(2)/se(2), 1 - (res'*res)/sum((ugap-mean(ugap)).^2), numel(ugap));
pr('     the equation imposes -100.0 (i.e. -1 pp of u per 1%% of employment gap)\n');
pr('     measured                     %+7.2f\n', b(2));
pr('     RATIO imposed/measured = %5.2fx\n', abs(-100 / b(2)));
pr('   The labour force is not fixed: in a downturn participation falls, so employment and\n');
pr('   unemployment do NOT move one-for-one. lfp_gap is the term meant to carry that, and\n');
pr('   alpha_lfp_u is CALIBRATED, not estimated.\n\n');

pr('READING. T2 clears the identity. T1 says the constructed series is the wrong size and T3\n');
pr('says the trend convention cannot explain it. That points the investigation at the two GAP\n');
pr('INPUTS -- ln_n_level (a share-weighted composite of four branch employment gaps) and\n');
pr('lfp_gap -- and specifically at whether their scale is commensurate with a pp unemployment\n');
pr('gap. This script does NOT propose a remedy; the next step is to measure each input against\n');
pr('its ABS counterpart separately.\n');
fclose(fid);
type('diagnostics/u_meas_misfit_diag.txt');


function tr = hpfilter_local(y, lambda)
    y = y(:); T = numel(y);
    I = speye(T);
    D = spdiags(ones(T-2,1)*[1 -2 1], 0:2, T-2, T);
    tr = full((I + lambda*(D'*D)) \ y);
end
