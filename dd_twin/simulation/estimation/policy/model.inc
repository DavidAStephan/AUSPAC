[name='AU_I_GAP_RULE']
AU_I_GAP = au_i_gap_rule_L1*AU_I_GAP(-1)+au_i_gap_rule_L2*AU_I_GAP_LAG(-1)+res_AU_I_GAP;

[name='AU_I_GAP_LAG']
AU_I_GAP_LAG = AU_I_GAP(-1);

