# lr_joint_arm.py <lr_probe.m> -- adds arm eps_eff_wdr (labour efficiency +1 % AND world demand +1 %, both permanent) to a WORKSPACE copy of
# the LR probe, walled exactly as eps_eff_bar (every volume +1, employment 0, gaps 0, real wage +1). Never applied to the live probe.
import sys
p = sys.argv[1]; t = open(p).read()
E = [("A = addA(A, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                          'level', 0.01, NaN, 'labour-augmenting efficiency +1 %');",
      "A = addA(A, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                          'level', 0.01, NaN, 'labour-augmenting efficiency +1 %');\n"
      "A = addA(A, 'eps_eff_wdr',   'LR2', {'AU_EFF_L','AU_WDR_L'},               'level', 0.01, NaN, 'efficiency +1 % AND world demand +1 % (global productivity)');"),
     ("case {'eps_pop_bar_B','eps_part_bar','eps_hours_bar','eps_eff_bar','eps_ustar_A'}",
      "case {'eps_pop_bar_B','eps_part_bar','eps_hours_bar','eps_eff_bar','eps_eff_wdr','eps_ustar_A'}"),
     ("if any(strcmp(a.id, {'eps_hours_bar','eps_eff_bar'}))", "if any(strcmp(a.id, {'eps_hours_bar','eps_eff_bar','eps_eff_wdr'}))"),
     ("      case 'eps_eff_bar',   W = add(W, {'real_wage'}", "      case {'eps_eff_bar','eps_eff_wdr'}, W = add(W, {'real_wage'}")]
for o, n in E:
    assert t.count(o) == 1, 'lr_joint_arm: anchor found %d times: %r' % (t.count(o), o[:60]); t = t.replace(o, n)
open(p, 'w').write(t); print('lr_joint_arm: eps_eff_wdr added')
