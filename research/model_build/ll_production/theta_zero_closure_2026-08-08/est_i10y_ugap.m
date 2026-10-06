% est_i10y_ugap.m -- DISCLOSURE EVIDENCE for chi_i10y_pv (2026-08-08 cleanup pass).
% Model form: i_10y = i_10y_eh - chi_i10y_pv*(100*pv_u_gap) -- the market 10y sits BELOW
% the expected-cash path when the EXPECTED labour gap is positive. EH path unobservable;
% the observable counterpart is the term-premium-literature SLOPE regression:
%   (i_10y - i_au)_t = a + b*(100*u_gap_t) + c*(pi_au_t) + rho*slope_(t-1) + e_t
% DISCLOSURE ONLY (sign + order of magnitude): realized u_gap proxies the annuitized
% EXPECTED gap with error, so |b| is attenuated toward zero relative to chi_i10y_pv; and
% the Taylor-rule endogeneity of i_au biases the static slope. We report the static and
% the dynamic (LR = b/(1-rho)) forms.
% Run: matlab -sd dynare -batch "addpath('../research/model_build/ll_production/theta_zero_closure_2026-08-08'); est_i10y_ugap"
load('estimation_data.mat'); load('nairu_bar.mat');
outdir = fileparts(mfilename('fullpath'));
ug = 100*(u_meas_rep(:));                  % u_meas_rep is the fraction-class measured u-gap observable
slope = i_10y(:) - i_au(:);                % percent class
pi_ = pi_au(:);
T = numel(slope);
L = {};
L{end+1} = sprintf('===== chi_i10y_pv DISCLOSURE REGRESSION (N=%d, 1993Q2-2026Q1 panel) =====', T);
L{end+1} = 'slope_t = i_10y - i_au (pp). ug = 100*u_meas_rep (pp of unemployment gap).';
% static
X = [ones(T,1) ug pi_];
y = slope;
b = X\y; e = y - X*b; s2 = (e'*e)/(T-size(X,2)); se = sqrt(diag(s2*inv(X'*X)));
L{end+1} = sprintf('STATIC : slope = %.3f %+.3f*ug (t=%.2f) %+.3f*pi_au (t=%.2f)   R2=%.3f', ...
    b(1), b(2), b(2)/se(2), b(3), b(3)/se(3), 1 - (e'*e)/sum((y-mean(y)).^2));
% dynamic
X = [ones(T-1,1) ug(2:end) pi_(2:end) slope(1:end-1)];
y = slope(2:end);
b = X\y; e = y - X*b; s2 = (e'*e)/(T-1-size(X,2)); se = sqrt(diag(s2*inv(X'*X)));
LR = b(2)/(1-b(4));
L{end+1} = sprintf('DYNAMIC: slope = %.3f %+.3f*ug (t=%.2f) %+.3f*pi_au %+.3f*slope(-1) (t=%.2f)   LR ug coeff = %+.3f', ...
    b(1), b(2), b(2)/se(2), b(3), b(4), b(4)/se(4), LR);
L{end+1} = '';
L{end+1} = 'MEASURED READING (2026-08-08): the realized-gap slope coefficient is ~ZERO (+0.002pp/pp';
L{end+1} = 'static, +0.003 LR) -- the crude regression does NOT identify the premium: (i) the policy';
L{end+1} = 'endogeneity of i_au dominates (easing cycles steepen the curve AFTER unemployment rises);';
L{end+1} = '(ii) expectations LEAD realizations (the curve inverts BEFORE u rises), attenuating and';
L{end+1} = 'sign-rotating the realized-gap loading. This is the SAME lesson the structural attribution';
L{end+1} = 'taught (DIAG_ATTRIB: the REALIZED-gap term chi_i10y_u breaks the determinacy ray and was';
L{end+1} = 'ruled out; the EXPECTED-gap term is the family device). Consequence for coefficient policy:';
L{end+1} = 'chi_i10y_pv=4.0 stays CALIBRATED-DISCLOSED -- no significant estimate is being overridden';
L{end+1} = 'because this design cannot identify the structural object. Proper identification needs an';
L{end+1} = 'expected-gap instrument (survey forecasts / consensus unemployment expectations): the';
L{end+1} = 'next-estimation-pass item recorded at register 1.-21.';
outfile = fullfile(outdir,'EST_I10Y_UGAP.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid=fopen(outfile,'w'); fprintf(fid,'%s\n',strjoin(L,'\n')); fclose(fid);
