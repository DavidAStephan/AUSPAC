function res = estimate_public_wage(outfile)
%ESTIMATE_PUBLIC_WAGE  T1.9 (roadmap 2026-06-11, G6): public-sector wage
%   follower satellite (caps-then-catch-up):
%       pi_w_nmk = rho_wnmk*pi_w_nmk(-1) + (1-rho_wnmk)*pi_w(-h) + eps_wnmk
%   ADDITIVE satellite (never recomposes aggregate pi_w — the double-count
%   rule); feeds the T0.6 nmk deflator eventually (T2.6). No reference model
%   carries a public wage Phillips: PEER-A scales public wages off the market
%   wage — the follower form is exactly that, with the caps-then-catch-up
%   lag h estimated on a 0..8q grid.
%   Data: ABS 6345 WPI by SECTOR (data/abs_6345_wpi_sector_public_private_sa.csv,
%   ABS Data API WPI/1.THRPEB.2+7.TOT.20.AUS.Q, downloaded 2026-06-11;
%   SECTOR 2 = public, 7 = private). The PRIVATE index is the market-wage
%   driver (the model's pi_w analogue). Demeaned %/q; percent class, no seam.
%   [DATA-AUDIT 2026-06-22 LAB-3 caveat: the regressand here is the PUBLIC WPI and the driver is the
%   PRIVATE WPI; since the published all-sectors TOTAL WPI is (employment-weighted) endogenous to both,
%   the public-on-private follower relation is a partial-equilibrium proxy, not a clean exogenous-driver
%   regression. The estimated lag/pass-through is read as descriptive of public-wage catch-up, not causal.]
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_public_wage.matport.txt');
end
root = auspac_root(); %#ok<NASGU>
addpath(fullfile(here, '..'));            % get_series.m (single source of truth)

% ABS 6345 WPI by SECTOR (SECTOR 2 = public, 7 = private) via get_series --
% the consolidated CSVs carry these as abs_6345_wpi_public_sector2 (INDEX
% THRPEB;SECTOR=2) and abs_6345_wpi_allsectors_sector7 (THRPEB;SECTOR=7).
% Rebuild the year*4+quarter key from the datetime and drop the union-grid
% NaN padding to recover the raw quarters, matching the old SDMX read byte-
% for-byte before the sort/intersect/diff-log below.
[dP, vpn] = get_series('abs_6345_wpi_public_sector2');
okP = ~isnan(vpn); yqP = year(dP)*4 + quarter(dP);
yq_p_raw = yqP(okP); vp_raw = vpn(okP);
[dM, vmn] = get_series('abs_6345_wpi_allsectors_sector7');
okM = ~isnan(vmn); yqM = year(dM)*4 + quarter(dM);
yq_m_raw = yqM(okM); vm_raw = vmn(okM);
[yq_p, sp] = sort(yq_p_raw); vp = vp_raw; vp = vp(sp);
[yq_m, sm] = sort(yq_m_raw); vm = vm_raw; vm = vm(sm);
[~, ip, im] = intersect(yq_p, yq_m);
vp = vp(ip); vm = vm(im);

wpub = 100 * diff(log(vp));               % public wage inflation, %/q
wpri = 100 * diff(log(vm));               % private (market) wage inflation
wpub = wpub - mean(wpub); wpri = wpri - mean(wpri);

% grid over the catch-up lag h: pi_pub = rho*lag + b*pi_pri(-h)
best = struct('R2', -Inf);
for h = 0:8
    t0 = max(2, h + 1);                   % y_t on [y_{t-1}, x_{t-h}]
    y = wpub(t0:end);
    X = [wpub(t0-1:end-1), wpri(t0-h:end-h)];
    R = ols_full(X, y);
    if R.R2 > best.R2
        best = struct('R2', R.R2, 'h', h, 'rho', R.b(1), 'b', R.b(2), ...
                      't_rho', R.tstat(1), 't_b', R.tstat(2), 'sd', R.sd, ...
                      'n', R.n, 'dw', R.dw, 'sum', R.b(1) + R.b(2));
    end
end

res = struct('h', best.h, 'rho_wnmk', best.rho, 'b', best.b, 'sum', best.sum, ...
             'sd', best.sd, 'N', best.n);

L = {};
L{end+1} = 'Public-sector wage follower (T1.9 / G6, roadmap 2026-06-11)';
L{end+1} = 'pi_w_nmk = rho*lag + (1-rho)*pi_w(-h); ABS 6345 WPI public(2) on private(7), demeaned %/q';
L{end+1} = '';
L{end+1} = sprintf('   best catch-up lag h = %dq (grid 0..8 by R2)', best.h);
L{end+1} = sprintf('   rho_wnmk = %.4f (t=%+.2f)   b(pi_pri(-h)) = %.4f (t=%+.2f)', ...
                   best.rho, best.t_rho, best.b, best.t_b);
L{end+1} = sprintf('   rho+b = %.3f (model imposes =1: convex follower; verbatim check)', best.sum);
L{end+1} = sprintf('   R2=%.3f DW=%.2f N=%d   std(eps_wnmk)=%.4f %%/q', best.R2, best.dw, best.n, best.sd);
L{end+1} = '';
L{end+1} = 'WRITEBACK: rho_wnmk + lag h in the satellite (convex (1-rho) loading imposed, the';
L{end+1} = 'pi_w_m/T0.4 follower convention); eps_wnmk std. ADDITIVE satellite: aggregate pi_w';
L{end+1} = 'is NOT recomposed (double-count rule). Percent class throughout — no /100 seam.';

write_results(outfile, L);
end
