function d = pf_x_drop()
% pf_x_drop -- the backward model's exogenous names a FORWARD target may legitimately not declare (R370, register §1.-1059). Full MCE reads no DW1
% wedge: its dwelling real rates deflate by model-consistent expected inflation, so X_AU_PIWEDGE_L has no reader there and Dynare
% refuses a declared, unused varexo. pf_map_auspac.m still ASSERTS on every OTHER unmatched name (ROW 8.1's doctrine).
d = {'X_AU_PIWEDGE_L', 'X_AU_PIWEDGE', 'X_AU_BSYUSREF', 'X_AU_DELSREF'};   % ROW RV5 (RDP review D5, register 1.-1236): full MCE's consumption labour leg reads the growth of effective labour with no reference   % ROW UIP (programme A3): the reference of the R0 exchange-rate literal's US leg; MCE and HY replace that equation (build_joint_mce.m)
% [before ROW UIP] the first two:   % REVIEW ROW 4.1 (register §1.-1173): the consumption target's contemporaneous wedge, the same reason
end
