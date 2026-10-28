function d = pf_x_drop()
% pf_x_drop -- the backward model's exogenous names a FORWARD target may legitimately not declare (R370, register §1.-1059). Full MCE reads no DW1
% wedge: its dwelling real rates deflate by model-consistent expected inflation, so X_AU_PIWEDGE_L has no reader there and Dynare
% refuses a declared, unused varexo. pf_map_auspac.m still ASSERTS on every OTHER unmatched name (ROW 8.1's doctrine).
d = {'X_AU_PIWEDGE_L'};
end
