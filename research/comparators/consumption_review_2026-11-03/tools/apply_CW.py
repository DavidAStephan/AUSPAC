#!/usr/bin/env python3
"""apply_CW.py --root <clone>/auspac -- row CW trial: wealth leg unsmoothed, housing composite, weight 0.102 (w_est.txt, housing, rho 0, step and trend, t 1.88)."""
import sys
r=sys.argv[sys.argv.index('--root')+1]
p=r+'/blocks/fiscal.m'; s=open(p,encoding='utf-8').read()
a="assert(f7worst < 1e-12, 'fiscal STEP F: port failed, worst |diff| %.3e on %s', f7worst, f7worstname);\n"
assert s.count(a)==1
s=s.replace(a,a+"set_param_value('au_rho_wlth', 0); set_param_value('au_kappa_fw', 0);   % row CW trial: unsmoothed, housing composite\n"); open(p,'w',encoding='utf-8').write(s)
p=r+'/blocks/consumption.m'; s=open(p,encoding='utf-8').read()
a="""for k = 1:size(g7map,1)
    port.(g7map{k,2}) = pprod(g7map{k,1});
end
"""
assert s.count(a)==1
s=s.replace(a,a+"port.au_c_w = 0.102;   % row CW trial: estimate on AU history, housing composite, rho 0, step and trend (t 1.88)\nport.beta_cp = port.beta_cp + pprod('a_c_w') - port.au_c_w;   % keeps the G7 reference sum; beta_cp is not in the live target (SP.E)\n"); open(p,'w',encoding='utf-8').write(s)
print('apply_CW: ok')
