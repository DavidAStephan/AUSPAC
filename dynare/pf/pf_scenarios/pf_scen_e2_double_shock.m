function scen = pf_scen_e2_double_shock()
% E2 -- "double shock": current policy rate + expected terminal-rate revision.
% Family precedent: FR-BDF 2025 update section 6.4 (their headline 2022-25 exercise).
% AUSPAC handles: eps_i (current rate) + eps_ibar (perceived policy anchor, the native
% terminal-rate handle -- ibar = lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss + eps_ibar).
%
% PHASE-2 STUB (register 1.-65 scope, Phase 2): magnitudes below are placeholders sized on the
% FR-BDF exercise's shape (100bp current + persistent anchor revision); adjudicate before use
% as an exhibit. Both eps are PERCENT class.
scen = struct('name','e2_double_shock', 'regime',1, 'periods',400, ...
              'path', struct('exo',{'eps_i','eps_ibar'}, 'quarters',{1,1}, 'values',{1.00,0.50}));
end
