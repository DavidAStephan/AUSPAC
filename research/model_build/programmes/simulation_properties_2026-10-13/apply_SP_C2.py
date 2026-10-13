#!/usr/bin/env python3
"""apply_SP_C2.py -- ROW SP.C2 (R212, PREREG_SP_C1.md; stage C2 = the forward regimes) on a tree where apply_SP_C1.py has run.
(1) model/build_joint_mce.m : the live-target forward rewrite reads the HOURS host's hat AU_L_HAT and the full cyclical requirement
                              (au_l_hat_y, no (1 - au_theta_h)); the host itself is found generically (PE_MCE_AU_L_MKT).
(2) gates/pf_gates_auspac.m : W3d5 / W3d6 (reported, not walled) read the hours host's names.
(3) probes/mce_wedge_probe.m: the employment row of the host table is the hours host.
(4) scenario/scenario_run_fwd.m, scenario/scenario_bands.m : total hours and GDP per hour in the forward outputs; the drawn residual
                              is the hours host's.
Usage: python3 apply_SP_C2.py [--root <auspac dir>] [--dry]. Anchors asserted once; refuses a second run (sentinel ROW SP.C2)."""
import sys, re, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; EDITS = {}
def load(rel):
    if rel not in EDITS: EDITS[rel] = (root / rel).read_text(encoding='utf-8')
    return EDITS[rel]
def rep(rel, old, new, count=1):
    s = load(rel); n = s.count(old); assert n == count, 'apply_SP_C2: %s: anchor %dx (want %d): %r' % (rel, n, count, old[:90]); EDITS[rel] = s.replace(old, new)
def sub(rel, pat, new, exact):
    s = load(rel); s2, n = re.subn(pat, new, s); assert n == exact, 'apply_SP_C2: %s: %r matched %d (want %d)' % (rel, pat, n, exact); EDITS[rel] = s2

assert 'ROW SP.C1' in load('blocks/employment.mod'), 'apply_SP_C2: apply_SP_C1.py has not run on this tree'
assert 'ROW SP.C2' not in load('model/build_joint_mce.m'), 'apply_SP_C2: sentinel present -- refusing a second run'

# (1) the forward live-target rewrite
M = 'model/build_joint_mce.m'
rep(M, "    hnh = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_N_HAT\\s*=.*;\\s*$', 'once')));\n    assert(numel(hnh) == 1, '11.1m: AU_N_HAT eq count %d', numel(hnh));",
       "    % ⭐ ROW SP.C2 (R212, register §1.-809): the live target is the HOURS host's (AU_L_HAT); the full cyclical requirement, no theta_h.\n"
       "    hnh = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_L_HAT\\s*=.*;\\s*$', 'once')));\n    assert(numel(hnh) == 1, '11.1m: AU_L_HAT eq count %d', numel(hnh));")
rep(M, "    ancOld = 'AU_YHAT_NM(-1)*au_n_hat_y'; ancNew = 'au_nlive*au_n_mkt_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_n_hat_y';",
       "    ancOld = 'AU_YHAT_NM(-1)*au_l_hat_y'; ancNew = 'au_nlive*au_n_mkt_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_l_hat_y';")
rep(M, "    mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_n_hat_y*(1-au_theta_h)+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';",
       "    mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_l_hat_y+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';   % ROW SP.C2: no theta_h (the hours target)\n"
       "    mceform_th = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_l_hat_y*(1-au_theta_h)+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';   % the non-default ygap base keeps theta_h")
rep(M, "    ancY = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)';",
       "    ancY = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';")
rep(M, "    ancYR = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)+au_n_rw*AU_RW_L(-1))';",
       "    ancYR = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_l_hat_y+au_n_rw*AU_RW_L(-1))';   % ROW SP.C2: the default ygap_rw base (apply_live_n_target)")
rep(M, "    base_rw = contains(lines{hnh}, ancYR); if base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, ancY); end   % normalise, then the ygap path below applies\n"
       "    base_y = contains(lines{hnh}, ancY); base_live = base_y || contains(lines{hnh}, ancNew);\n"
       "    assert(base_live || contains(lines{hnh}, ancOld), '11.1m: anchor');\n"
       "    if base_y, lines{hnh} = strrep(lines{hnh}, ancY, mceform); elseif base_live, lines{hnh} = strrep(lines{hnh}, ancNew, mceform); else, lines{hnh} = strrep(lines{hnh}, ancOld, mceform); end",
       "    base_rw = contains(lines{hnh}, ancYR); base_y = ~base_rw && contains(lines{hnh}, ancY); base_live = base_rw || base_y || contains(lines{hnh}, ancNew);\n"
       "    assert(base_live || contains(lines{hnh}, ancOld), '11.1m: anchor');\n"
       "    if base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, mceform); elseif base_y, lines{hnh} = strrep(lines{hnh}, ancY, mceform_th); elseif base_live, lines{hnh} = strrep(lines{hnh}, ancNew, mceform); else, lines{hnh} = strrep(lines{hnh}, ancOld, mceform); end   % ROW SP.C2")

# (2) the PF walls' reported employment legs
G = 'gates/pf_gates_auspac.m'
sub(G, r"\bPE_MCE_AU_N_MKT\b", 'PE_MCE_AU_L_MKT', 2); sub(G, r"\bAU_N_MKT\b", 'AU_L_MKT', 1); sub(G, r"\bAU_N_TARGET\b", 'AU_L_TARGET', 2)
sub(G, r"\bau_ecm_pac_n\b", 'au_ecm_pac_l', 3); sub(G, r"\bau_n_ygap_sr\b", 'au_l_ygap_sr', 3)
rep(G, "w5(end+1,:) = {'  log(AU_N)',", "w5(end+1,:) = {'  log(AU_L_MKT)',")
rep(G, "% ⭐⭐⭐ W3d6 — THE EMPLOYMENT HOST, TERM BY TERM.", "% ⭐⭐⭐ W3d6 — THE EMPLOYMENT HOST, TERM BY TERM (ROW SP.C2: the host is MARKET TOTAL HOURS, AU_L_MKT; heads are its residual).")

# (3) the wedge probe's host table
rep('probes/mce_wedge_probe.m',
    "H(end+1) = struct('name','employment','ec','au_ecm_pac_n','lags',{{'au_n_pac_L1','au_n_pac_L2','au_n_pac_L3'}},'target','AU_N_TARGET', ...\n"
    "    'comps',{{'AU_N_O','AU_N_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_n_hat_w'}},'gn','pac_n_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_N_MKT');",
    "H(end+1) = struct('name','employment','ec','au_ecm_pac_l','lags',{{'au_l_pac_L1','au_l_pac_L2','au_l_pac_L3'}},'target','AU_L_TARGET', ...   % ROW SP.C2: the hours host\n"
    "    'comps',{{'AU_L_O','AU_L_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_l_hat_w'}},'gn','pac_l_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_L_MKT');")

# (4) the forward scenario outputs and the drawn residuals
rep('scenario/scenario_run_fwd.m', "      'employment_pct', @(a, b) 100*(log(a.AU_N(rsF).data) - log(b.AU_N(rsF).data)); ...\n",
    "      'employment_pct', @(a, b) 100*(log(a.AU_N(rsF).data) - log(b.AU_N(rsF).data)); ...\n"
    "      'total_hours_pct', @(a, b) 100*(log(a.AU_L_TOT(rsF).data) - log(b.AU_L_TOT(rsF).data)); ...   % ROW SP.C2 (R212)\n"
    "      'gdp_per_hour_pct', @(a, b) 100*(a.AU_YPH_L(rsF).data - b.AU_YPH_L(rsF).data); ...           % ROW SP.C2 (R212)\n")
sub('scenario/scenario_bands.m', r"'res_AU_N_MKT'", "'res_AU_L_MKT'", 1)

if DRY: print('apply_SP_C2: DRY -- all anchors found once; %d files: %s' % (len(EDITS), ', '.join(sorted(EDITS)))); sys.exit(0)
for rel, s in EDITS.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_C2: edited', root / rel)
