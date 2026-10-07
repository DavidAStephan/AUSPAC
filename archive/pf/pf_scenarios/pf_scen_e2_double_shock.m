function scen = pf_scen_e2_double_shock()
% E2 -- "double shock": current policy rate + expected terminal-rate revision.
% Family precedent: FR-BDF-update section 6 (their headline 2021-25 exercise): a short-rate
% path PLUS a simultaneous upward shift of the perceived terminal rate (SMA-implied,
% ~+1.25pp at peak in long-horizon forecasts), both reverting gradually; the terminal leg
% contributes ~half of peak GDP/inflation responses (COMPARATOR, warning only).
%
% ADJUDICATED SIZING (register 1.-67, 2026-08-20): stylised auspac --
%   SR leg: eps_i = +1.00 (100bp) at Q1 (identical to E1 for comparability)
%   TR leg: ibar held at +1.00 for Q1-16 via eps_ibar_1 = 1, eps_ibar_{2..16} = 1-lambda_ibar
%           (= 0.015 at lambda_ibar 0.985), then natural decay (half-life ~46q).
% The per-regime decomposition run (SR alone / TR alone / both, R0/R2/R1) is
% pf_e2_double_shock_run.m; this scenario struct is the E2 (both-legs) member for pf_run.
lam = 0.985;   % lambda_ibar; asserted against the compiled value by pf_run consumers reading M_
scen = struct('name','e2_double_shock', 'regime',1, 'periods',400, ...
              'path', struct('exo',      {'eps_i','eps_ibar'}, ...
                             'quarters', {1, 1:16}, ...
                             'values',   {1.00, [1.00, repmat(1-lam,1,15)]}));
end
