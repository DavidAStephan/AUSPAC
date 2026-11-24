#!/usr/bin/env python3
"""sw_B_patch.py <workspace joint.mod> -- PROGRAMME SW, OPTION B (internal balance on the policy side). A TEST PATCH FOR THE DEV WORKSPACE ONLY (asserted).
It edits the workspace joint AND the workspace copy of parity/auspac_baseline.m. Three forms, each gated by its own parameter (all zero = inert; sw_b_on
is the all-terms-off gate the baseline's reference pass switches off). The rule (consumption_joint.mod:2522) gains
    + sw_b_on*( sw_kpl*AU_PLS(-1) + (1-au_taylor_rho)*(AU_RSW + AU_RS3) )
    B1  AU_PLS = AU_PLS(-1) + AU_PI_GAP_TAR - X_SW_PIREF                      the price-level gap (an inflation integral), net of its no-shock path
    B2  AU_RSW = sw_rho_r*AU_RSW(-1) - sw_k_r*(AU_U_GAP(-1) - X_SW_UREF)      a moving neutral rate (R321's form), net of the no-shock path
    B3  AU_RS3 = sw_g_r*100*AU_ABS_L + sw_c_r*100*AU_PCIB_L                  a neutral rate on the fundamentals: the states rows GA and AB built
The (1-au_taylor_rho) factor makes AU_RSW and AU_RS3 the LONG-RUN shift of the rate gap (%/q). AU_ABS_L and AU_PCIB_L are zero on the no-shock path
already (row GA's reference; row AB's random walk), so B3 needs no reference. A tighter labour market (AU_U_GAP < 0) RAISES the neutral rate.
X_SW_PIREF(t) = AU_PI_GAP_TAR(t) and X_SW_UREF(t) = AU_U_GAP(t-1) on the baseline's all-terms-off pass (as rows GA, TB), saved for a forward model.
Anchors used by sw_A_patch.py and sw_slv_patch.py (either SLV_WHERE) are kept intact, so the three compose. Every new name is asserted absent."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('sw_b_on', 'sw_kpl', 'sw_rho_r', 'sw_k_r', 'sw_g_r', 'sw_c_r', 'AU_PLS', 'AU_RSW', 'AU_RS3', 'X_SW_PIREF', 'X_SW_UREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
t = sub(t, '+res_AU_I_GAP;', '+sw_b_on*(sw_kpl*AU_PLS(-1)+(1-au_taylor_rho)*(AU_RSW+AU_RS3))+res_AU_I_GAP;', 'the policy rule')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_PLS']\n"
        '\tAU_PLS =  AU_PLS(-1)+AU_PI_GAP_TAR-X_SW_PIREF;\n\n'
        "\t[blockname='',name='AU_RSW']\n"
        '\tAU_RSW =  sw_rho_r*AU_RSW(-1)-sw_k_r*(AU_U_GAP(-1)-X_SW_UREF);\n\n'
        "\t[blockname='',name='AU_RS3']\n"
        '\tAU_RS3 =  sw_g_r*100*AU_ABS_L+sw_c_r*100*AU_PCIB_L;\n\nend;', 'the new laws, the last equations')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tAU_PLS\n\tAU_RSW\n\tAU_RS3\n\tpe_yh\n;\n', 'the variable declarations')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tX_SW_PIREF\n\tX_SW_UREF\n\tres_AU_PCOM_BAR\n', 'the exogenous declarations')
t = sub(t, '\n\tau_ga_sh\n', '\n\tsw_b_on\n\tsw_kpl\n\tsw_rho_r\n\tsw_k_r\n\tsw_g_r\n\tsw_c_r\n\tau_ga_sh\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nsw_b_on = 1;\nsw_kpl = 0;\nsw_rho_r = 1;\nsw_k_r = 0;\nsw_g_r = 0;\nsw_c_r = 0;\nau_ga_sh = 0.2233;', 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)

b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
if 'PROGRAMME SW B' not in s:
    s = sub(s, "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')",
            "if any(strcmp(M_.endo_names, 'AU_PLS')) && ~any(strcmp(dbase.name, 'AU_PLS'))   % PROGRAMME SW B: the three new states start at zero\n"
            "    for swn = {'AU_PLS', 'AU_RSW', 'AU_RS3'}, dbase.(swn{1}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), swn{1}); end\n"
            "end\nif strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')", 'the zero history')
    s = sub(s, "jga = find(strcmp(exon, 'X_AU_GAREF'), 1);", "jga = find(strcmp(exon, 'X_AU_GAREF'), 1); jsp = find(strcmp(exon, 'X_SW_PIREF'), 1); jsu = find(strcmp(exon, 'X_SW_UREF'), 1);", 'jsp/jsu')
    s = sub(s, "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end", "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end; if ~isempty(jsp), gnm{end+1} = 'sw_b_on'; end", 'the gate')
    s = sub(s, "        if ~isempty(jtb)   % REVIEW ROW TB",
            "        if ~isempty(jsp)   % PROGRAMME SW B: X_SW_PIREF(t) = AU_PI_GAP_TAR(t), X_SW_UREF(t) = AU_U_GAP(t-1), on the all-terms-off no-shock path\n"
            "            swp = sref.AU_PI_GAP_TAR.data; swu = sref.AU_U_GAP.data; X0(:, jsp) = swp(ilast + (1:T)); X0(:, jsu) = swu(ilast + (0:T-1)); save(fullfile(tempdir, 'sw_bref.mat'), 'swp', 'swu', 'ilast');\n"
            "            fprintf('PROGRAMME SW B: X_SW_PIREF and X_SW_UREF filled from the all-terms-off no-shock path\\n');\n"
            "        end\n"
            "        if ~isempty(jtb)   % REVIEW ROW TB", 'the fill')
    s = sub(s, "        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded",
            "        if ~isempty(jsp) && isfile(fullfile(tempdir, 'sw_bref.mat'))   % PROGRAMME SW B: a forward model reads the R0 references of the same session\n"
            "            swS = load(fullfile(tempdir, 'sw_bref.mat')); swn = min(T, numel(swS.swp) - swS.ilast - 1);\n"
            "            X0(1:swn, jsp) = swS.swp(swS.ilast + (1:swn)); X0(swn+1:end, jsp) = X0(swn, jsp); X0(1:swn, jsu) = swS.swu(swS.ilast + (0:swn-1)); X0(swn+1:end, jsu) = X0(swn, jsu);\n"
            "            innov0 = dseries(X0, last+1, exon); fprintf('PROGRAMME SW B: references from the R0 pass (forward model, %d quarters)\\n', swn);\n"
            "        end\n"
            "        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded", 'the forward branch')
    open(b, 'w', encoding='utf-8').write(s)
print('sw_B_patch: options B1/B2/B3 installed, all gated off (sw_kpl = sw_k_r = sw_g_r = sw_c_r = 0)')
