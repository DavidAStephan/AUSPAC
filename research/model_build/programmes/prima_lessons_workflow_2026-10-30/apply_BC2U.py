#!/usr/bin/env python3
"""apply_BC2U.py -- row BC2.U (R393, register §1.-1097; PREREG_BC2U_ROW.md): the house-price anchor becomes rent / user cost.
Edits auspac/blocks/dwelling.mod, dwelling.m, gates/pilot_gate.m, model/apply_dwelling_expected_inflation.m, model/build_joint_mce.m.
Usage: python3 apply_BC2U.py --root <auspac dir>"""
import argparse, pathlib
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args(); R = pathlib.Path(a.root)
def rep(t, old, new, n=1):
    assert t.count(old) == n, 'apply_BC2U: anchor found %d times (want %d): %r' % (t.count(old), n, old[:90])
    return t.replace(old, new)
def cut(t, s, e, new):
    assert t.count(s) == 1, 'apply_BC2U: cut start %r x%d' % (s[:70], t.count(s)); i = t.index(s); j = t.index(e, i) + len(e); return t[:i] + new + t[j:]
REG = 'register §1.-1097'
# ---- dwelling.mod
f = R/'blocks'/'dwelling.mod'; t = f.read_text()
t = rep(t, "\nAU_UC_TREND\nAU_PH_EQ\n", "\nAU_UC_H       // ROW BC2.U (R393): the housing user cost, annual FRACTION\nAU_RENT_L     // ROW BC2.U: the anchor's real rent state, log, FRACTION, reverting at the data's own speed\nAU_PH_EQ\n")
t = rep(t, "\nres_AU_UC_TREND\n", "\n")
t = rep(t, "\nau_rho_uc_tr\nau_theta_uc\nau_theta_stamp\nau_rho_ph\n", "\nau_theta_stamp\nau_rho_ph\nau_rho_ph2   // ROW BC2.U\nau_rho_ph3   // ROW BC2.U\nau_uc_wedge  // ROW BC2.U: 4*delta_h - g - 4*pi_ss/100, annual fraction\nau_uc_ss     // ROW BC2.U: the steady-state user cost\nau_uc_fl     // ROW BC2.U: the width of the user cost's smooth floor, a numerical guard\nau_rent_rho  // ROW BC2.U: the real rent level's reversion root, estimated in dwelling.m\n")
t = rep(t, "\nvarexo\n// R367 (register §1.-1059): AU_PITAR_EFF and AU_I_LH are no longer declared here", "\nvarexo\n// ROW BC2.U (%s): AU_I_LH, AU_PITAR_EFF, AU_PI_AU_RENT and AU_PQ are read by the house-price anchor; their histories exist (policy, prices 7c, financial 7c-ii run first).\nAU_I_LH\nAU_PITAR_EFF\nAU_PI_AU_RENT\nAU_PQ\n// [superseded by ROW BC2.U for AU_I_LH and AU_PITAR_EFF] R367 (register §1.-1059): AU_PITAR_EFF and AU_I_LH are no longer declared here" % REG)
t = cut(t, "  // au_pac.mod:3441 — trend real user cost: a slowly-reverting accumulator", "              + res_AU_UC_TREND;\n",
"""  // ⭐ ROW BC2.U (R393, %s; PREREG_BC2U_ROW.md): THE LONG-RUN ASSET PRICE IS RENT / USER COST. AU_UC_TREND (au_pac.mod:3441) and its theta_uc are DELETED.
  // ⛔ IDENTITIES, NO RESIDUAL. AU_I_LH and AU_PITAR_EFF are %%/q (the /100 and the 4 are the visible bridges); AU_UC_H is an annual FRACTION. Expected inflation is the TARGET (pi_ss + AU_PITAR_EFF, pi_ss inside the wedge): the mortgage gap AU_BLR_HAT and AU_DSR_GAP already read, so a target change is neutral and a perceived-trend shock does not jump the cost.
  [name='AU_UC_H']
  // the raw cost passes through a smooth floor (softplus): invisible at the data's 4.6 pct minimum, it keeps log(uc) defined when trend inflation runs away from the mortgage rate (the reason it exists: the first build read PIBAR and eps_pibar_au took uc through zero by Q8; kept as a guard for extreme rate paths)
  AU_UC_H = au_uc_fl*log(1 + exp((4*(AU_I_LH - AU_PITAR_EFF)/100 + au_uc_wedge)/au_uc_fl));
  // the anchor's real rent state: ABS CPI rents less CPI, reverting at au_rent_rho, the data's own root for the real rent level. The rent LAW is R392's and is untouched: its
  // incomplete wage pass-through leaves a permanent real-rent level after a trend-inflation shock, which an integrator here would carry into house prices and wealth for ever.
  [name='AU_RENT_L']
  AU_RENT_L = au_rent_rho*AU_RENT_L(-1) + AU_PI_AU_RENT/100 - (log(AU_PQ) - log(AU_PQ(-1)));
""" % REG)
t = rep(t, "  AU_PH_EQ = - au_theta_uc*AU_UC_TREND(-1) - au_theta_stamp*AU_TAU_STAMP_GAP(-1);\n",
"""  // ⭐ ROW BC2.U (R393): the anchor in GAP form against the STEADY-STATE user cost, zero on the steady state: a launch normalisation would be the DP2c class
  // (T0: log uc falls 21 %% by the terminal). The loadings on rent and on log uc ARE 1 (the principal's relationship). Dated t and read at (-1) by AU_DLN_PH.
  // [superseded 2026-10-31, row BC2.U] AU_PH_EQ = - au_theta_uc*AU_UC_TREND(-1) - au_theta_stamp*AU_TAU_STAMP_GAP(-1);
  AU_PH_EQ = AU_RENT_L - log(AU_UC_H/au_uc_ss) - au_theta_stamp*AU_TAU_STAMP_GAP;
""".replace('%%', '%'))
t = rep(t, "  AU_DLN_PH = au_rho_ph*AU_DLN_PH(-1)\n", "  AU_DLN_PH = au_rho_ph*AU_DLN_PH(-1) + au_rho_ph2*AU_DLN_PH(-2) + au_rho_ph3*AU_DLN_PH(-3)   // ROW BC2.U: three lags, estimated in dwelling.m\n")
f.write_text(t)
# ---- dwelling.m
f = R/'blocks'/'dwelling.m'; t = f.read_text()
t = rep(t, "                 'au_rho_uc_tr',     pprod('rho_uc_tr'), ...       % au_pac.mod:3441\n                 'au_theta_uc',      pprod('theta_uc'), ...        % au_pac.mod:3436\n", "")
t = rep(t, "                 'au_rho_ph',        pprod('rho_ph'), ...          % au_pac.mod:3205\n                 'au_alpha_ph_y',    pprod('alpha_ph_y'), ...\n                 'au_alpha_ph_r',    pprod('alpha_ph_r'), ...\n                 'au_lambda_ph',     pprod('lambda_ph'), ...\n                 'au_alpha_ph_hd',   pprod('alpha_ph_hd'), ...\n",
           "                 'au_alpha_ph_y',    pprod('alpha_ph_y'), ...      % ROW BC2.U: rho_ph, alpha_ph_r, lambda_ph, alpha_ph_hd are ESTIMATED below\n")
t = cut(t, "% AU_UC_TREND is DRIVEN, so its history is generated by its own ported law (§6 trap 2).", "dbase.AU_UC_TREND = dseries(uc_tr, dbase.dates(1), 'AU_UC_TREND');\n",
        "% ⭐ ROW BC2.U (" + REG + "): AU_UC_TREND is DELETED; the user cost and the real rent level are built after AU_PH_GAP, below.\n")
t = cut(t, "% AU_PH_EQ and AU_UC_H_GAP are IDENTITIES -- their histories are exactly their definitions.", "dbase.AU_PH_EQ = dseries(ph_eqh, dbase.dates(1), 'AU_PH_EQ');\n",
"""% ⭐ ROW BC2.U (R393, %s; PREREG_BC2U_ROW.md): HOUSE PRICE = RENT / USER COST. The three new histories are IDENTITIES (WALL 1 is their test).
u2_rent = dbase.AU_PI_AU_RENT.data; u2_f = find(isfinite(u2_rent), 1); u2_cl = nan(nT_hp,1); u2_cl(u2_f) = 0;   % ABS CPI rents (%%/q, ROW SP.DN6) cumulated
for t = u2_f+1:nT_hp, u2_cl(t) = u2_cl(t-1) + u2_rent(t)/100; end
u2_rr = u2_cl - ph_cpi;                                       % log REAL rent, the /100 above is the visible bridge
u2_ix = (1:nT_hp)'; u2_ok = isfinite(u2_rr); u2_bt = [ones(sum(u2_ok),1) u2_ix(u2_ok)] \\ u2_rr(u2_ok);
u2_g = 4*u2_bt(2);                                            % real-rent drift, annual fraction: Gordon's g, prices grow with rents (BC2U U1)
u2_wedge = 4*pprod('delta_h') - u2_g - 4*pprod('pi_ss_au')/100;   % delta_h per quarter x 4; expected inflation is the target, pi_ss + AU_PITAR_EFF
u2_fl = 0.005; u2_sp = @(x) u2_fl*log(1 + exp(x/u2_fl));          % the smooth floor, a NUMERICAL GUARD (PREREG_BC2U_ROW.md Amendment 1); the equation carries the same formula
u2_uc = u2_sp(4*(dbase.AU_I_LH.data - dbase.AU_PITAR_EFF.data)/100 + u2_wedge);
u2_ucss = u2_sp(4*port_hp.au_lh_anchor/100 + u2_wedge);
u2_last = find(isfinite(u2_rr) & isfinite(u2_uc) & isfinite(ph_gp), 1, 'last');
assert(u2_ucss > 0.02 && all(u2_uc(isfinite(u2_uc)) > 0.002), 'dwelling BC2.U: the user cost is not positive (steady state %%.4f, minimum %%.4f)', u2_ucss, min(u2_uc));
dbase.AU_UC_H = dseries(u2_uc, dbase.dates(1), 'AU_UC_H');
u2_rg = u2_rr - [ones(nT_hp,1) u2_ix]*u2_bt;                 % the de-trended real rent level; its AR(2) dominant root is au_rent_rho (BC2U Tier 0 evidence/bc2u_row/rho.txt)
u2_k0 = (1995*4 + 0) - t0q + 1; u2_Kr = (u2_k0:u2_last)'; u2_XR = [ones(numel(u2_Kr),1) u2_rg(u2_Kr-1) u2_rg(u2_Kr-2)]; u2_bR = u2_XR \ u2_rg(u2_Kr);
u2_rtR = roots([1 -u2_bR(2) -u2_bR(3)]); u2_rrho = max(abs(u2_rtR));
assert(u2_rrho > 0.85 && u2_rrho < 1, 'dwelling BC2.U: the real rent root %%.4f is outside (0.85, 1)', u2_rrho);
u2_rl = nan(nT_hp,1); u2_rl(u2_f) = 0;                       % the identity's history: L(t) = rho*L(t-1) + dlog real rent, from the first rent quarter
for t = u2_f+1:nT_hp, u2_rl(t) = u2_rrho*u2_rl(t-1) + (u2_rr(t) - u2_rr(t-1)); end
dbase.AU_RENT_L = dseries(u2_rl, dbase.dates(1), 'AU_RENT_L');
ph_eqh = u2_rl - log(u2_uc/u2_ucss) - port_hp.au_theta_stamp*m2_sp;   % ROW SP.M2: the stamp gap is data
dbase.AU_PH_EQ = dseries(ph_eqh, dbase.dates(1), 'AU_PH_EQ');
% the law, estimated on the RAW anchor (the trend in real prices is what falling uc explains; the constant is NOT carried, the simulated anchor is centred on the steady state)
u2_z = ph_re - u2_rl + log(u2_uc) + port_hp.au_theta_stamp*m2_sp;
u2_k1 = (1995*4 + 0) - t0q + 1; u2_K = (u2_k1:u2_last)';
u2_rrate = (dbase.AU_I_GAP.data - dbase.AU_PI_GAP.data)/100; u2_hd = dbase.AU_HD_GAP.data;
u2_X = [ones(numel(u2_K),1) ph_dl(u2_K-1) ph_dl(u2_K-2) ph_dl(u2_K-3) u2_rrate(u2_K-1) u2_hd(u2_K-1) u2_z(u2_K-1)]; u2_Y = ph_dl(u2_K);
assert(all(isfinite([u2_X(:); u2_Y])), 'dwelling BC2.U: the estimation window is not finite');
u2_b = u2_X \\ u2_Y; u2_e = u2_Y - u2_X*u2_b; u2_n = numel(u2_Y); u2_kp = size(u2_X,2); u2_Q = inv(u2_X'*u2_X); u2_S = (u2_X.*u2_e)'*(u2_X.*u2_e);
for u2_l = 1:4, u2_G = (u2_X(u2_l+1:end,:).*u2_e(u2_l+1:end))'*(u2_X(1:end-u2_l,:).*u2_e(1:end-u2_l)); u2_S = u2_S + (1 - u2_l/5)*(u2_G + u2_G'); end   % Newey-West(4)
u2_t = u2_b./sqrt(diag(u2_Q*u2_S*u2_Q*u2_n/(u2_n-u2_kp)));
u2_lam = -u2_b(7); u2_a = [1+u2_b(2)-u2_lam, u2_b(3)-u2_b(2), u2_b(4)-u2_b(3), -u2_b(4)]; u2_dom = max(abs(roots([1 -u2_a])));
% ⛔ THE R393 GATE, SELF-ASSERTING AT EVERY VINTAGE: the anchor must be a correctly-signed, significant error correction and the level law stable.
assert(u2_lam > 0 && u2_t(7) <= -1.96, 'dwelling BC2.U: the R393 gate failed: lambda %%.4f, t_NW %%.2f', u2_lam, u2_t(7));
assert(u2_dom < 1, 'dwelling BC2.U: the house-price law is unstable, dominant root %%.4f', u2_dom);
for u2_p = {'au_rho_ph', u2_b(2); 'au_rho_ph2', u2_b(3); 'au_rho_ph3', u2_b(4); 'au_alpha_ph_r', u2_b(5); 'au_alpha_ph_hd', u2_b(6); 'au_lambda_ph', u2_lam; 'au_uc_wedge', u2_wedge; 'au_uc_ss', u2_ucss; 'au_uc_fl', u2_fl; 'au_rent_rho', u2_rrho}'
    set_param_value(u2_p{1}, u2_p{2}); assert(abs(pval(u2_p{1}) - u2_p{2}) < 1e-12, 'dwelling BC2.U: %%s failed to set', u2_p{1});
end
u2_txt = sprintf(['  ROW BC2.U (R393): NW(4), n %%d: rho %%+.4f (t %%.2f) %%+.4f (t %%.2f) %%+.4f (t %%.2f) | alpha_r %%+.4f (t %%.2f) | alpha_hd %%+.4f (t %%.2f) | lambda %%.4f (t %%.2f)\\n' ...
                  '  log-P dominant root %%.4f, half-life %%.1f q | law centre z* %%+.3f, raw z at launch %%+.3f (the constant %%+.5f is not carried) | uc_ss %%.5f, uc at launch %%.5f, wedge %%.5f, g %%.5f, rent root %%.4f, rent state at launch %%+.4f\\n'], ...
    u2_n, u2_b(2), u2_t(2), u2_b(3), u2_t(3), u2_b(4), u2_t(4), u2_b(5), u2_t(5), u2_b(6), u2_t(6), u2_lam, u2_t(7), u2_dom, log(0.5)/log(u2_dom), u2_b(1)/u2_lam, u2_z(u2_last), u2_b(1), u2_ucss, u2_uc(u2_last), u2_wedge, u2_g, u2_rrho, u2_rl(u2_last));
fprintf('dwelling %%s', u2_txt);
""".replace('%s; PREREG', REG + '; PREREG').replace('%%', '%'))
t = rep(t, "for nmk = {'AU_UC_TREND','AU_PH_GAP','AU_DLN_PH','AU_PH_EQ'}", "for nmk = {'AU_UC_H','AU_RENT_L','AU_PH_GAP','AU_DLN_PH','AU_PH_EQ'}")
t = rep(t, "        1-port_hp.au_lambda_ph, log(0.5)/log(1-port_hp.au_lambda_ph));", "        1-u2_lam, log(0.5)/log(1-u2_lam));   % ROW BC2.U: lambda is estimated above")
t = rep(t, "fprintf(fid_fd, '\\nDWELLING BLOCK: PORTED\\n');   % re-emitted last", "fprintf(fid_fd, '%s', u2_txt);   % ROW BC2.U\nfprintf(fid_fd, '\\nDWELLING BLOCK: PORTED\\n');   % re-emitted last")
t = rep(t, "     'AU_TAU_STAMP_GAP', 'AU_UC_TREND', 'AU_PH_EQ', ...", "     'AU_TAU_STAMP_GAP', 'AU_UC_H', 'AU_RENT_L', 'AU_PH_EQ', ...")
f.write_text(t)
# ---- pilot gate
f = R/'gates'/'pilot_gate.m'; t = f.read_text()
t = rep(t, "'AU_TAU_STAMP_GAP', false; 'AU_UC_TREND', false; ...", "'AU_TAU_STAMP_GAP', false; 'AU_UC_H', false; 'AU_RENT_L', false; ...")
f.write_text(t)
# ---- DW1's deflator: one reader left
f = R/'model'/'apply_dwelling_expected_inflation.m'; t = f.read_text()
t = rep(t, "R = {'(1-au_rho_uc_tr)*(AU_I_GAP(-1)-AU_PI_GAP(-1))/100', ['(1-au_rho_uc_tr)*(AU_I_GAP(-1)-' lagD ')/100']; ...\n     '+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r',   ['+(AU_I_GAP(-1)-' lagD ')/100*au_alpha_ph_r']};",
           "R = {'+au_alpha_ph_r*(AU_I_GAP(-1)-AU_PI_GAP(-1))/100',   ['+au_alpha_ph_r*(AU_I_GAP(-1)-' lagD ')/100']};   % ROW BC2.U: the preprocessor's term order moved with the two new lags; AU_UC_TREND's row deleted\n%")
t = rep(t, "% (AU_UC_TREND, AU_DLN_PH, AU_UC_H_GAP; ported from", "% (AU_UC_TREND [deleted, row BC2.U], AU_DLN_PH, AU_UC_H_GAP [deleted, R367]; ported from")
f.write_text(t)
f = R/'model'/'build_joint_mce.m'; t = f.read_text()
t = rep(t, "assert(ndw == 2, 'build_joint_mce R370: expected DW1''s lagged deflator in exactly 2 equations (AU_UC_TREND, AU_DLN_PH), found %d', ndw);", "assert(ndw == 1, 'build_joint_mce R370: expected DW1''s lagged deflator in exactly 1 equation (AU_DLN_PH; AU_UC_TREND deleted, row BC2.U), found %d', ndw);")
t = rep(t, "% R370: its two readers are gone in MCE", "% R370: its reader is gone in MCE")
f.write_text(t)
print('apply_BC2U: applied (dwelling.mod, dwelling.m, pilot_gate.m, apply_dwelling_expected_inflation.m, build_joint_mce.m)')
