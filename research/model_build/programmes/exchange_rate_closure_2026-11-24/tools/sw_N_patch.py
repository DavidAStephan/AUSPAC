#!/usr/bin/env python3
"""sw_N_patch.py <workspace joint.mod> -- PROGRAMME SW, the deep read of 2026-11-25 (stages/S4.md). A TEST PATCH FOR THE DEV WORKSPACE ONLY (asserted).
It edits the workspace joint AND the workspace copy of parity/auspac_baseline.m. Two EMMA-fidelity switches on row EM's exchange-rate integral, both
OFF at their defaults (the patched model then equals the live one: the null control):
 (1) THE NOMINAL FORM, au_em_c. EMMA's equation (references/emma/15.finblock.prg:89) is for the NOMINAL TWI; its real TWI follows from relative
     prices (:92). Row EM put the integral in the equilibrium REAL rate. With au_em_c = 1 the integral is the nominal rate's and the real rate nets
     the domestic price level over the foreign one, both as deviations from the no-shock path:
         AU_SEX_L = AU_SEI_L - au_em_c*(AU_PQ_NM_CYC - AU_PCM_F_L - X_AU_EMPREF)      (% ; + = depreciation; a higher home price level appreciates)
     AU_S_BAR and the mining slot read AU_SEX_L where they read AU_SEI_L.
 (2) THE ONE-YEAR RATE, au_em_w / au_em_u / au_em_p. EMMA's spread is on the one-year bond rate (:32),
         ri1y = 0.65*rcash + 0.35*(neutral) - 0.65*(u - nairu) + 0.3*(year-ended inflation - target)        (annual %),
     an expected average of the cash rate over the year under its own rule. In %/q units:
         AU_SPR = au_em_w*(AU_I_GAP - (AU_I_US - AU_IBAR_US)) + au_em_u*AU_U_GAP + au_em_p*(four-quarter mean of AU_PI_GAP_TAR) - X_AU_SPREF
     EMMA's values: w 0.65, u -0.65/4 = -0.1625, p 0.3. Defaults w 1, u 0, p 0 (row EM as landed).
X_AU_SPREF and X_AU_EMPREF are filled on the baseline's all-terms-off pass by the same formulas."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('au_em_c', 'au_em_w', 'au_em_u', 'au_em_p', 'AU_SEX_L', 'X_AU_EMPREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
t = sub(t, 'au_em_on*AU_SEI_L;', 'au_em_on*AU_SEX_L;', 'the equilibrium rate')
t = sub(t, 'au_em_on*AU_SEI_L(-1)/100', 'au_em_on*AU_SEX_L(-1)/100', 'the mining slot')
t = sub(t, '\tAU_SPR =  AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;',
        '\tAU_SPR =  au_em_w*(AU_I_GAP-(AU_I_US-AU_IBAR_US))+au_em_u*AU_U_GAP+au_em_p*(AU_PI_GAP_TAR+AU_PI_GAP_TAR(-1)+AU_PI_GAP_TAR(-2)+AU_PI_GAP_TAR(-3))/4-X_AU_SPREF;', 'the spread')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_SEX_L']\n\tAU_SEX_L =  AU_SEI_L-au_em_c*(AU_PQ_NM_CYC-AU_PCM_F_L-X_AU_EMPREF);\n\nend;", 'the new law, the last equation')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tAU_SEX_L\n\tpe_yh\n;\n', 'the variable declaration')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tX_AU_EMPREF\n\tres_AU_PCOM_BAR\n', 'the exogenous declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_em_c\n\tau_em_w\n\tau_em_u\n\tau_em_p\n\tau_ga_sh\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_em_c = 0;\nau_em_w = 1;\nau_em_u = 0;\nau_em_p = 0;\nau_ga_sh = 0.2233;', 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)

b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
if 'PROGRAMME SW S4' not in s:
    s = sub(s, "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')",
            "if any(strcmp(M_.endo_names, 'AU_SEX_L')) && ~any(strcmp(dbase.name, 'AU_SEX_L'))   % PROGRAMME SW S4: the new state starts at zero\n"
            "    dbase.AU_SEX_L = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_SEX_L');\n"
            "end\nif strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')", 'the zero history')
    s = sub(s, "spq = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data); X0(:, jse) = spq(ilast + (1:T));",
            "s4p = @(nm) M_.params(strcmp(M_.param_names, nm));   % PROGRAMME SW S4: the references by the patched formulas\n"
            "            spq = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data);\n"
            "            if any(strcmp(M_.param_names, 'au_em_w'))\n"
            "                s4g = sref.AU_PI_GAP_TAR.data; s4g(~isfinite(s4g)) = 0; s4m = filter(ones(1, 4)/4, 1, s4g);\n"
            "                spq = s4p('au_em_w')*spq + s4p('au_em_u')*sref.AU_U_GAP.data + s4p('au_em_p')*s4m;\n"
            "                jep = find(strcmp(exon, 'X_AU_EMPREF'), 1); s4e = sref.AU_PQ_NM_CYC.data - sref.AU_PCM_F_L.data; X0(:, jep) = s4e(ilast + (1:T));\n"
            "                fprintf('PROGRAMME SW S4: X_AU_EMPREF filled (Q1 %.4f, Q%d %.4f); spread weights w %.4g u %.4g p %.4g; nominal weight c %.4g\\n', X0(1, jep), T, X0(T, jep), s4p('au_em_w'), s4p('au_em_u'), s4p('au_em_p'), s4p('au_em_c'));\n"
            "            end\n"
            "            X0(:, jse) = spq(ilast + (1:T));", 'the reference fill')
    open(b, 'w', encoding='utf-8').write(s)
print('sw_N_patch: the nominal form and the one-year-rate spread installed, both off at their defaults')
