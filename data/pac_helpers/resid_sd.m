function sd = resid_sd(e, k)
%RESID_SD  Residual standard deviation matching numpy np.std(e, ddof=k).
%   sd = resid_sd(e, k) = sqrt( sum((e - mean(e)).^2) / (numel(e) - k) ).
%   Use k = #regressors for the OLS-residual case; k = 0 reproduces numpy's
%   default np.std(e) (population, ddof=0) used by some scripts for eps stds.
%   This is the single most error-prone line in the port (numpy ddof=0 default
%   vs MATLAB std() ddof=1), so it is centralised here.
e = e(:);
n = numel(e);
sd = sqrt(sum((e - mean(e)).^2) / (n - k));
end
