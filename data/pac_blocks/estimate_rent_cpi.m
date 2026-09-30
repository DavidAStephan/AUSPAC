function res = estimate_rent_cpi(outfile)
%ESTIMATE_RENT_CPI  T1.4 (roadmap 2026-06-11, G4): structuralize the rent
%   deflator and wire rents into CPI. The live block is a dead-end AR(1)
%   satellite (pi_Q_dw = 0.758*lag + eps) feeding nothing — rents (~6.5% of
%   the CPI basket; the first-order 2022-25 RBA story) are invisible to
%   pi_au -> the policy rule. Two writebacks:
%     (1) pi_Q_dw = rho_pdw*lag + phi_w_pdw*pi_w_gap + eps_pdw
%         (wage cost-pass-through; CONTEMPORANEOUS — strongly preferred by the
%         data (t=3.3 vs t=1.4 lagged) and safe: pi_Q_dw is strictly
%         downstream of pi_w even within-period (pi_w reads pi_c, not pi_au).
%         The hd_gap demand term arrives with T1.3 leg 1.) Estimated on the
%         HFCE rent deflator (dwelling_data_quarterly.csv) x estimation_data
%         pi_w (demeaned %/q), 1994Q3-2024Q4.
%     (2) pi_au gains a convex rent leg w_cpi_rent*(pibar_au + pi_Q_dw)
%         (deviation + anchor => SS-exact); w_cpi_rent = 0.065 CALIBRATED
%         (ABS 6401 rents weight ~6-7%) like w_cpi_food/w_cpi_energy.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_rent_cpi.matport.txt');
end
root = auspac_root();

T0 = readtable(fullfile(root, 'data', 'dwelling_data_quarterly.csv'), 'VariableNamingRule', 'preserve');
yr = double(T0.('year')); qt = double(T0.('quarter'));
Pr = double(T0.('rent_defl'));
yq = yr*4 + qt;

piR = [NaN; 100*diff(log(Pr))];              % quarterly rent inflation, %
E = load(fullfile(root, 'archive', 'estimation_data.mat'));
pw = E.pi_w(:);                              % demeaned %/q, 1994Q3..2024Q4
yq_e = (1994*4+3:1994*4+2+numel(pw))';

[tf, loc] = ismember(yq_e, yq);
assert(all(tf), 'rent deflator does not cover the estimation_data window');
r = piR(loc);
rd = r - mean(r, 'omitnan');                 % demeaned, matching the rho_pdw convention

% pi_Q_dw(dev) = rho*lag + phi_w*pi_w_gap(-1)  [+ contemporaneous variant reported]
y  = rd(2:end);
X1 = [rd(1:end-1), pw(1:end-1)];
R1 = ols_full(X1, y);
X2 = [rd(1:end-1), pw(2:end)];
R2 = ols_full(X2, y);

res = struct('rho_pdw', R2.b(1), 'phi_w_pdw', R2.b(2), 'eps_sd', R2.sd, ...
             'rho_lag', R1.b(1), 'phi_lag', R1.b(2), 'N', R2.n);

L = {};
L{end+1} = 'Rent deflator structuralization + CPI rent leg (T1.4 / G4, roadmap 2026-06-11)';
L{end+1} = 'pi_Q_dw = rho_pdw*lag + phi_w_pdw*pi_w_gap + eps_pdw   [both percent %/q, demeaned]';
L{end+1} = 'data: dwelling_data_quarterly.csv rent_defl x estimation_data pi_w, 1994Q3-2024Q4';
L{end+1} = '';
L{end+1} = sprintf('[contemp wage, ADOPTED] rho_pdw=%.4f (t=%+.2f)  phi_w_pdw=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d', ...
                   R2.b(1), R2.tstat(1), R2.b(2), R2.tstat(2), R2.R2, R2.dw, R2.n);
L{end+1} = sprintf('   std(eps_pdw)=%.4f  (was 0.365 from the wage-less AR)', R2.sd);
L{end+1} = sprintf('[lagged wage, diagnostic] rho=%.4f (t=%+.2f)  phi=%.4f (t=%+.2f)  R2=%.3f', ...
                   R1.b(1), R1.tstat(1), R1.b(2), R1.tstat(2), R1.R2);
L{end+1} = '';
L{end+1} = 'WRITEBACK: rho_pdw, phi_w_pdw (contemporaneous — t=3.3 vs 1.4 lagged; pi_Q_dw is';
L{end+1} = 'strictly downstream of pi_w within-period, no simultaneity loop), eps_pdw std.';
L{end+1} = 'w_cpi_rent=0.065';
L{end+1} = 'CALIBRATED (ABS 6401 basket weight, like w_cpi_food=0.17/w_cpi_energy=0.07).';
L{end+1} = 'pi_au composition change narrows a belief/realized inconsistency: the b_pi_au_gap';
L{end+1} = 'belief VAR was estimated on ACTUAL CPI (rents included) — no regen needed.';

write_results(outfile, L);
end
