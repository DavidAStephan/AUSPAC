function p = belief_partner(live)
% belief_partner — ROW B1b (register §1.-391): the belief-state residual production's SHARED shock fires
% BESIDE a live residual. Production writes one innovation into two laws -- eps_i into the live rule i_gap
% (au_pac.mod:2291) AND the belief b_i_gap (:2097); eps_s into s_gap (:2882) AND b_s_gap (:2081) -- so its
% certified shocks update beliefs. The auspac cannot share one varexo between two laws (calibrateresiduals
% needs one residual per equation, auspac_baseline.m), so each AU_BS_* law owns a res_bs_* and every
% instrument that fires the live residual fires the partner by the SAME amount. THIS TABLE IS THE ONE COPY.
%
% WHY 1:1 IS FAITHFUL, AS A TABLE (each row verified in both .mod files, ROW_B1b.md):
%   live residual   partner        production (class, loading)             auspac (class, loading)
%   res_AU_I_GAP    res_bs_i_gap   i_gap PERCENT 1 ; b_i_gap PERCENT 1      AU_I_GAP PERCENT 1 ; AU_BS_I_GAP PERCENT 1
%   res_AU_S_GAP    res_bs_s_gap   s_gap FRACTION 1 ; b_s_gap FRACTION 1    AU_S_GAP PERCENT 1 ; AU_BS_S_GAP PERCENT 1
% Both sides of each pair share ONE class, so the partner receives exactly the live innovation.
% ⛔ NOT PARTNERED, DISCLOSED: res_AU_G (eps_g -> b_g_gap, :2078) -- AU_G_GAP is FROZEN (frozen_states_pin.txt,
%   M5/CLOSED) and re-opening it is a ruling about PRODUCTION; res_bs_g_gap is never fired.
% ⚠ eps_q / eps_q_us / eps_pi / eps_q_dw / eps_q_m also enter production's belief VAR, but none has an arm in
%   shock_defs.m, so nothing here fires them.
T = {'res_AU_I_GAP', 'res_bs_i_gap';
     'res_AU_S_GAP', 'res_bs_s_gap'};
live = cellstr(live);
p = {};
for k = 1:numel(live)
    j = find(strcmp(T(:, 1), live{k}), 1);
    if ~isempty(j), p{end+1} = T{j, 2}; end %#ok<AGROW>
end
end
