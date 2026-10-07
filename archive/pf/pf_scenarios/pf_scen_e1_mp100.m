function scen = pf_scen_e1_mp100()
% E1 -- unanticipated 100bp policy shock (both family papers' baseline exercise).
% The G1 validation auspac: must reproduce the R1 stoch_simul eps_i IRF.
% eps_i is PERCENT class: 1.00 = 100bp.
scen = struct('name','e1_mp100', 'regime',1, 'periods',400, ...
              'path', struct('exo','eps_i', 'quarters',1, 'values',1.00));
end
