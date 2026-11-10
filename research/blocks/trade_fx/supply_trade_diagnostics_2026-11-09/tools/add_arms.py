# add_arms.py <copy of comparator_arms_probe.m> -- adds two HOME-ONLY permanent productivity arms (AU_EFF_L +1 % from Q1, rule on, the
# exchange rate endogenous) to a WORKSPACE copy of the comparator probe, so their LEVELS can be dumped (COMPARM_DUMP). Never applied live.
import sys
p = sys.argv[1]; t = open(p).read()
a = " mk('prod_1pct_phased_ruleoff',"
assert t.count(a) == 1, 'anchor'
new = (" mk('prod_perm_endo',   'productivity', 'DIAG: labour efficiency +1% permanent from Q1; everything endogenous', 'endo', R3, {'AU_EFF_L'}, 0.01*sust, 'eff')\n"
       " mk('prod_perm_fiscfix','productivity', 'DIAG: labour efficiency +1% permanent from Q1; fiscal block exogenous, rule on, FX endogenous', 'fiscfix', R3, {'AU_EFF_L'}, 0.01*sust, 'eff')\n")
t = t.replace(a, new + a); open(p, 'w').write(t); print('add_arms: prod_perm_endo, prod_perm_fiscfix added')
