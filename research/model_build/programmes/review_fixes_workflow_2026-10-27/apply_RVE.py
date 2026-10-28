#!/usr/bin/env python3
"""apply_RVE.py -- PROGRAMME RV, batch E (PREREG_RVE.md; principal's rulings R364-R367, R370, register §1.-1059).
  R364  RV2.3 re-land: AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB (E8; apply_RV2A.py's RV2.3 text verbatim) + WALL 7 restated;
        lr_pin.txt gains LR3 eps_pibar_au R0 AU_W_G_GAP as OPEN under R350/R364 (the row RV2AL1 killed on, measured -0.050239).
  R365  RV1.3: the forward UIP PV's own fixed-point terminal (apply_RV2A.py's RV1.3 text verbatim) + opt.uip_pin0 (the record's 0 pin, for
        the control only); W3E-R's negative control restated as a PLANTED terminal wedge (the 0 pin in the T* permanent solve only).
  R366  Form A (MCE, HY) gains the neutral-rate leg (1/H)*sum_h (AU_IBAR(+h) - au_iss_dom).
  R367  delete AU_UC_H_GAP, AU_DLN_IH_L1 and the state only AU_UC_H_GAP read (AU_TAU_PROP_GAP, its shock and au_rho_tau_prop), au_c_eg_h and
        the four block-only loadings (au_ih_uc, au_ih_ph, au_ih_pnew, a_ih_hd_w), with every control and port that measured the retired
        law; phase_attribution's IH node on the live target; pf_ih_regressor_drift_probe retired (self-asserting); REPORTING-ONLY notes on
        the financial-account layer (Check T adjudicates); wages.mod states the joint's AU_PV_U form (the block's estimation regressor kept).
  R370  full MCE only: the dwelling real rates (AU_UC_TREND, AU_DLN_PH) deflate by AU_PI_GAP (E_{t-1} pi_t under perfect foresight).
Usage: apply_RVE.py --root <clone>/auspac [--dry]. Every anchor asserted exactly once; a sentinel refuses a second application."""
import sys, pathlib, re
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RVE: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}
NO366 = '--no-r366' in sys.argv   # R366 KILLED RVEL1 at D5 (HY compile invariant AUX_ENDO_LEAD 76 vs H-2=38: a second lead chain), reverted; to the principal
NO365 = '--no-r365' in sys.argv   # R365's planted control did not fire (v2 1.56e-2 < 2e-2): batch E without RV1.3 + the control, to the principal
REG = 'register §1.-1059'; UIP0 = "isfield(opt, 'uip_pin0') && ~isempty(opt.uip_pin0) && opt.uip_pin0"
def txt(rel): return E.get(rel) or (root / rel).read_text(encoding='utf-8')
def ph(x): return x.replace('@REG@', REG).replace('@UIP0@', UIP0)
def rep(rel, old, new, n=1):
    s = txt(rel); c = s.count(old)
    assert c == n, 'apply_RVE: %s anchor found %dx (want %d): %r' % (rel, c, n, old[:100]); E[rel] = s.replace(old, ph(new))
def cut(rel, first, last, new):
    """replace the block of whole lines from the unique line starting with `first` through the next line starting with `last`"""
    s = txt(rel); L = s.split('\n')
    i = [k for k, l in enumerate(L) if l.startswith(first)]; assert len(i) == 1, 'apply_RVE cut: %s first %dx: %r' % (rel, len(i), first[:80])
    j = [k for k in range(i[0], len(L)) if L[k].startswith(last)]; assert j, 'apply_RVE cut: %s last not found: %r' % (rel, last[:80])
    L[i[0]:j[0] + 1] = ph(new).split('\n') if new is not None else []; E[rel] = '\n'.join(L)
def dropline(rel, line):
    s = txt(rel); L = s.split('\n'); k = [i for i, l in enumerate(L) if l == line]
    assert len(k) == 1, 'apply_RVE dropline: %s %dx: %r' % (rel, len(k), line); del L[k[0]]; E[rel] = '\n'.join(L)
assert 'R367' not in (root / 'blocks/dwelling.mod').read_text(encoding='utf-8'), 'apply_RVE: already applied'

# =================================== R364: RV2.3 (apply_RV2A.py's text) ===================================
rep('blocks/supply.mod', "  AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB;",
    "  // ⭐ ROW RV2.3 (E8; R364, %s): the SUM of the two stocks the model carries -- mining investment depreciates at au_delta_k_m inside\n"
    "  // AU_KM_L's own PIM (mining.mod), not at au_delta_k. On history it is the SP.KS identity (build_dbase.m:689, AU_KM_L = log of the ABS stock).\n"
    "  // [superseded] AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB;\n"
    "  AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB;" % REG)
G = 'gates/pilot_gate.m'
rep(G, "    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post) - (ks7_dk - ks7_dm)*ks7_KM(ks7_ix(ks7_post) - 1)))];\n    ks7_oka = all(ks7_a < 1e-9);",
       "    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post)))];   % ROW RV2.3: res_AU_KB is the two-stock identity's residual\n    ks7_oka = all(ks7_a(1:2) < 1e-9) && ks7_a(3) < 1e-6;")
rep(G, "max|res_AU_KB - (delta_k - delta_k_m)*KM(-1)| %.2e (wall 1e-9) : %s\\n'",
       "max|res_AU_KB| (RV2.3 identity, wall 1e-6) %.2e (walls 1e-9 / 1e-6) : %s\\n'")
rep(G, "ks7_wM = (ks7_rB(ks7_s) - ks7_rN(ks7_s)) ./ ks7_KM(ks7_lg);",
       "ks7_wM = ks7_rB(ks7_s) ./ ks7_KB(ks7_lg);   % ROW RV2.3: the identity residual per KB(-1) -- ~0, so its spread is ~0")
rep(G, "KB-after-removing-KB_NM per KM(-1) %.2e (wall 1e-9) : %s\\n'",
       "res_AU_KB per KB(-1) (RV2.3 identity) %.2e (wall 1e-9) : %s\\n'")
rep('aux/lr_pin.txt', "LR_OPEN | LR4 | eps_pibar_perm | MCE | AU_KB_NM |",
    "LR_OPEN | LR3 | eps_pibar_au | R0 | AU_W_G_GAP | R350 extended to RV2.3 by R364 (register §1.-1039, §1.-1059)\nLR_OPEN | LR4 | eps_pibar_perm | MCE | AU_KB_NM |")
rep('aux/lr_pin.txt', "LR_VAL | LR3 | eps_g | MCE | AU_G | -0.013304",
    "LR_VAL | LR3 | eps_g | MCE | AU_G | -0.013304\nLR_VAL | LR3 | eps_pibar_au | R0 | AU_W_G_GAP | -0.050239")

S = 'model/pf_solve_auspac.m'
if not NO365:
    # =================================== R365: RV1.3 + the planted control ===================================
    rep(S, "    ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & ~strcmp(M_.endo_names(:), 'AU_PV_U') & M_.lead_lag_incidence(end, :)' > 0);   % last ROW = the lead",
           "    uip0 = @UIP0@;   % R365: the PLANTED control keeps the record's 0 pin\n"
           "    ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & ~strcmp(M_.endo_names(:), 'AU_PV_U') & ~(strcmp(M_.endo_names(:), 'AU_PV_I_UIP') & ~uip0) & M_.lead_lag_incidence(end, :)' > 0);   % last ROW = the lead; ROW RV1.3: the UIP PV has its own fixed point below")
    rep(S, "ipuT = []; ipuU = []; ipuA = []; ipuX = []; ipuL = 1;\n",
           "ipuT = []; ipuU = []; ipuA = []; ipuX = []; ipuL = 1;\n"
           "% ⭐ ROW RV1.3 (R365, @REG@): the UNANCHORED forward UIP PV (RI.B removed its slow anchor) has the fixed point\n"
           "% AU_PV_I_UIP = D for a settled differential D = AU_I_GAP - (AU_I_US - AU_IBAR_US), so AU_PV_I_UIP(T+1) = D(T) of the SOLVED path, iterated with\n"
           "% the other terminals (the 10.0b device). The 0 pin it replaces left +0.24 %/q of differential unpriced at T on the MCE no-shock path.\n"
           "% opt.uip_pin0 = true restores the 0 pin: ONLY W3E-R's planted negative control (pf_gates_auspac.m, R365) sets it.\n"
           "iuT = []; iuD = [];\n"
           "if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence) && ~(@UIP0@)\n"
           "    iuT = find(strcmp(M_.endo_names(:), 'AU_PV_I_UIP') & M_.lead_lag_incidence(end, :)' > 0);\n"
           "    if ~isempty(iuT), iuD = [find(strcmp(M_.endo_names, 'AU_I_GAP'), 1), find(strcmp(M_.endo_names, 'AU_I_US'), 1), find(strcmp(M_.endo_names, 'AU_IBAR_US'), 1)];\n"
           "        assert(numel(iuD) == 3, 'pf_solve_auspac ROW RV1.3: AU_I_GAP / AU_I_US / AU_IBAR_US not all endogenous'); end\n"
           "end\n")
    rep(S, "ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT);",
           "% ROW RV1.3 (R365): the UIP PV joins the fixed point (iuT). [apply_RV2A.py's form put this comment on the line below, commenting out pu_tau0/pu_g0]\n"
           "ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT) || ~isempty(iuT);")
    rep(S, "if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end\n",
           "if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end\n"
           "if ~isempty(iuT), oo.endo_simul(iuT, end) = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); end   % ROW RV1.3\n")
    rep(S, "if fpmv <= 1e-14, break; end\n",
           "if ~isempty(iuT), pu3 = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); fpmv = max(fpmv, abs(pu3 - oo.endo_simul(iuT, end))/max(1, abs(pu3))); end   % ROW RV1.3\n"
           "if fpmv <= 1e-14, break; end\n")
    PG = 'gates/pf_gates_auspac.m'
    rep(PG, "assert(~isempty(w3s26), 'pf_gates_auspac R287: the T* - 60 truncation control was not solved');\n",
            "assert(~isempty(w3s26), 'pf_gates_auspac R287: the T* - 60 truncation control was not solved');\n"
            "% ⚖ R365 (@REG@): THE PLANTED TERMINAL-WEDGE CONTROL. With RV1.3's fixed-point UIP-PV terminal the solves are ~140x less\n"
            "% horizon-dependent, so the T* - 60 truncation control (R287) can no longer show the witness failing (3.45e-4 against its 2e-2 bar,\n"
            "% register §1.-1052). The control is restated on the defect itself: the T* PERMANENT re-solved with the record's 0 pin on the UIP PV\n"
            "% (opt.uip_pin0, the contaminated terminal), the control path left on the fixed point, so permanent-minus-control carries the wedge;\n"
            "% the same v2 statistic against the T* solve must FIRE (>= 2e-2). The truncation control stays, REPORTED.\n"
            "w3b = S.fullb; w3b.guess = w3sol{1, 3}; w3b.uip_pin0 = true;\n"
            "[w3opz, w3d] = pf_solve_auspac(W3R_T, aP, w3b); w3ok = w3ok && w3d.relres < 1e-10;\n"
            "w3pz = {W3R_T, w3sol{1, 2}, w3opz.endo_simul};\n")
    rep(PG, "w3tcok = w3tc >= 2e-2;\n",
            "w3tcok = w3tc >= 2e-2;   % R365: REPORTED (the wall's control is the planted wedge below)\n"
            "w3pc = 0;\n"
            "for w3k = 1:w3n\n"
            "    if w3dust(1,w3k), continue, end\n"
            "    w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);\n"
            "    w3dv = w3pz{3}(w3it, S.mlP+(1:w3pz{1})) - w3pz{2}(w3it, S.mlP+(1:w3pz{1})); w3g = [w3dv(1), diff(w3dv)];\n"
            "    w3Epz = arrayfun(@(w) max(abs(w3g(W3R_W(w,1):W3R_W(3,2)))), 1:3);\n"
            "    w3pc = max(w3pc, max(abs(squeeze(w3E(1,w3k,:))' - w3Epz)) / w3E(1,w3k,1));\n"
            "end\n"
            "w3pcok = w3pc >= 2e-2;\n"
            "frep('  W3E-R WITNESS-NEG (R365) PLANTED terminal wedge (UIP-PV 0 pin in the T* permanent) vs T*: v2 %.2e >= 2e-2 -- %s\\n', w3pc, strrep(strrep(char(string(w3pcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));\n")
    rep(PG, "frep('  W3E-R WITNESS-NEG (R287) truncation control T* - 60 vs T*: v2 %.2e >= 2e-2 -- %s\\n',",
            "frep('  W3E-R truncation control (R287; REPORTED since R365) T* - 60 vs T*: v2 %.2e >= 2e-2 -- %s\\n',")
    rep(PG, "if ~(w3ok && w3invok && w3tcok && ", "if ~(w3ok && w3invok && w3pcok && ")


# R370's consequence for the backward -> forward exogenous map: full MCE legitimately DROPS X_AU_PIWEDGE_L (no reader left there); the map's
# own doctrine (pf_map_auspac.m, ROW 8.1) is that such a drop must be NAMED by the caller, never filtered silently -- one list, one file.
E['model/pf_x_drop.m'] = ("function d = pf_x_drop()\n"
    "% pf_x_drop -- the backward model's exogenous names a FORWARD target may legitimately not declare (R370, @REG@). Full MCE reads no DW1\n"
    "% wedge: its dwelling real rates deflate by model-consistent expected inflation, so X_AU_PIWEDGE_L has no reader there and Dynare\n"
    "% refuses a declared, unused varexo. pf_map_auspac.m still ASSERTS on every OTHER unmatched name (ROW 8.1's doctrine).\n"
    "d = {'X_AU_PIWEDGE_L'};\nend\n").replace('@REG@', REG)
rep('model/pf_map_auspac.m', "x2p_missing = xnames(x2p == 0);\nassert(all(x2p > 0), ",
    "x2p_missing = xnames(x2p == 0 & ~ismember(xnames, pf_x_drop()));   % R370 (@REG@): a NAMED legitimate drop (pf_x_drop.m)\nassert(isempty(x2p_missing), ")
rep('model/pf_map_auspac.m', "a.x2p     = x2p;\n", "a.x2p     = x2p;\na.xkeep   = x2p(:)' > 0;   % R370: the columns the target declares (the rest are pf_x_drop's named drops)\n")
rep(S, "oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p) = a.Xall(1:Tn, :);\nfor kk = 1:a.mlP, oo.exo_simul(kk, a.x2p) = a.Xall(1, :); end\n",
    "xk = a.x2p(:)' > 0; if isfield(a, 'xkeep'), xk = a.xkeep; end   % R370 (@REG@): skip pf_x_drop's named drops (pf_map_auspac asserted every other name)\n"
    "oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p(xk)) = a.Xall(1:Tn, xk);\nfor kk = 1:a.mlP, oo.exo_simul(kk, a.x2p(xk)) = a.Xall(1, xk); end\n")

# =================================== R366 + R370: build_joint_mce.m ===================================
B = 'model/build_joint_mce.m'
if not NO366:
    rep(B, "    fin.eq = sprintf('\\tAU_I10Y_GAP =  (1/%d)*(%s)%s+res_AU_I10Y;', fin.H, strjoin(terms, '+'), tptail);",
         "    % ⭐ R366 (@REG@, RVQ5): the NEUTRAL-RATE leg, as Form A's own construction -- the H-quarter expected average of\n"
         "    % (AU_IBAR(+h) - au_iss_dom), the model-consistent counterpart of R0's unit-loading belief leg 1.0*(AU_IBAR(-1)-au_iss_dom) in AU_PV_I\n"
         "    % (the +1 PV restriction, closed, untouched). Without it a neutral-rate move reached the 10-year in R0 only (RV3 Tier 0 (A): +1.00 vs -0.003).\n"
         "    ibt = cell(1, fin.H); ibt{1} = '(AU_IBAR-au_iss_dom)';\n"
         "    for h = 1:fin.H-1, ibt{h+1} = sprintf('(AU_IBAR(+%d)-au_iss_dom)', h); end\n"
         "    fin.eq = sprintf('\\tAU_I10Y_GAP =  (1/%d)*(%s)+(1/%d)*(%s)%s+res_AU_I10Y;', fin.H, strjoin(terms, '+'), fin.H, strjoin(ibt, '+'), tptail);")
rep(B, "    lines{hyh} = sprintf('\\tAU_PV_YH =  (1-%.16g)*AU_YH_RATIO+%.16g*AU_PV_YH(+1);', beta_c, beta_c);\nend\n",
       "    lines{hyh} = sprintf('\\tAU_PV_YH =  (1-%.16g)*AU_YH_RATIO+%.16g*AU_PV_YH(+1);', beta_c, beta_c);\n"
       "    % ⭐ R370 (@REG@, RVQ6): FULL MCE's dwelling real rates deflate by MODEL-CONSISTENT expected inflation. DW1 (§1.-784) reads the\n"
       "    % belief layer's AU_BS_PI_GAP(-1) (+ the no-shock wedge) as the expected inflation of each lagged real rate; under perfect foresight\n"
       "    % the expectation formed at t-1 of quarter t's inflation is AU_PI_GAP itself. HY keeps the belief form (it keeps belief expectations).\n"
       "    dwl = '(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_dwei_on)*AU_PI_GAP(-1))';\n"
       "    dwn = '(au_dwei_on*AU_PI_GAP+(1-au_dwei_on)*AU_PI_GAP(-1))';\n"
       "    ndw = sum(cellfun(@(l) numel(strfind(l, dwl)), lines));\n"
       "    assert(ndw == 2, 'build_joint_mce R370: expected DW1''s lagged deflator in exactly 2 equations (AU_UC_TREND, AU_DLN_PH), found %d', ndw);\n"
       "    lines = strrep(lines, dwl, dwn);\n"
       "    kxw = find(strcmp(strtrim(lines), 'X_AU_PIWEDGE_L'));   % R370: its two readers are gone in MCE, and a declared, unused varexo is a Dynare error\n"
       "    assert(numel(kxw) == 1, 'build_joint_mce R370: expected ONE X_AU_PIWEDGE_L declaration, found %d', numel(kxw)); lines(kxw) = [];\n"
       "end\n")

# =================================== R367: the dwelling dead-end chain ===================================
D = 'blocks/dwelling.mod'
for v in ['AU_TAU_PROP_GAP', 'AU_UC_H_GAP', 'AU_DLN_IH_L1', 'res_AU_TAU_PROP_GAP', 'au_ih_uc', 'au_ih_ph', 'au_ih_pnew', 'a_ih_hd_w', 'au_rho_tau_prop', 'au_c_eg_h']:
    dropline(D, v)
cut(D, "AU_PITAR_EFF   // ROW N3.4", "AU_PITAR_EFF   // ROW N3.4", "// R367 (@REG@): AU_PITAR_EFF and AU_I_LH are no longer declared here -- AU_UC_H_GAP was their only reader in this block (a declared, unused\n// variable is a Dynare error).")
dropline(D, 'AU_I_LH')
rep(D, "au_ih_uc     = -0.4966;   // = production a_ih_uc, RAW (no /100): AU_UC_H_GAP is FRACTION.\n"
       "au_ih_ph     =  0.0434;   // = production a_ih_ph, RAW: AU_PH_GAP is FRACTION too.\n"
       "au_ih_pnew   =  0.1736;   // = production a_ih_pnew, RAW: its regressor (AU_P_IH_L - AU_P_C_L)/100 is\n"
       "                          // FRACTION (both levels PERCENT, the /100 VISIBLE in the target). Placeholder;\n"
       "                          // dwelling.m READS and asserts it (row 2.3b).\n",
       "// ⭐ R367 (%s): au_ih_uc, au_ih_ph, au_ih_pnew and a_ih_hd_w are DELETED -- the live target (AU_IH_O + au_ih_hat_w*AU_IH_HAT,\n"
       "// R263-R266) reads none of them, and no equation compiled them. [superseded] au_ih_uc = -0.4966; au_ih_ph = 0.0434; au_ih_pnew = 0.1736.\n" % REG)
rep(D, "a_ih_hd_w    = 0.301;\n", "// [superseded, R367] a_ih_hd_w    = 0.301;\n")
cut(D, "  // au_pac.mod:3432 — property/land-tax RATE gap.", "  AU_TAU_PROP_GAP = au_rho_tau_prop*AU_TAU_PROP_GAP(-1) + res_AU_TAU_PROP_GAP;",
    "  // ⭐ R367 (%s): AU_TAU_PROP_GAP (au_pac.mod:3432, the property/land-tax rate gap) is DELETED with AU_UC_H_GAP, its only reader." % REG)
cut(D, "  // au_pac.mod:3428 — the composite housing user-cost gap:", "              - au_c_eg_h*AU_DLN_PH(-1);",
    "  // ⭐ R367 (%s): AU_UC_H_GAP (au_pac.mod:3428, the composite housing user-cost gap) is DELETED: no equation of the joint model read it\n"
    "  // since R263-R266 repointed the live target to AU_IH_O + au_ih_hat_w*AU_IH_HAT. [superseded] AU_UC_H_GAP = (AU_I_LH - au_lh_anchor - AU_PITAR_EFF)/100\n"
    "  // - AU_PI_GAP/100 + AU_TAU_PROP_GAP - au_c_eg_h*AU_DLN_PH(-1)." % REG)
cut(D, "  // ⭑ M6 STAGE 7 STEP F (au_pac.mod:2816): dln_ih_1 = dln_ih(-1).", "  AU_DLN_IH_L1 = 100*diff(log(AU_IH(-1)));",
    "  // ⭐ R367 (%s): AU_DLN_IH_L1 (au_pac.mod:2816, dln_ih_1) is DELETED: no equation read it. [superseded] AU_DLN_IH_L1 = 100*diff(log(AU_IH(-1)));" % REG)

M = 'blocks/dwelling.m'
rep(M, "assert(abs(pval('au_ih_uc')/100 - pval('au_ih_hat_i')) < 1e-9, ...\n    'var_ih: au_ih_uc/100 (%.9f) and the satellite a_ih_i (%.9f) should be the same object', ...\n    pval('au_ih_uc')/100, pval('au_ih_hat_i'));",
       "assert(abs(pprod('a_ih_uc')/100 - pval('au_ih_hat_i')) < 1e-9, ...   % R367: au_ih_uc deleted; the cross-check reads the reference's a_ih_uc\n    'var_ih: a_ih_uc/100 (%.9f) and the satellite a_ih_i (%.9f) should be the same object', ...\n    pprod('a_ih_uc')/100, pval('au_ih_hat_i'));")
cut(M, "set_param_value('au_ih_uc', pprod('a_ih_uc'));", "assert(pval('au_ih_pnew') > 0, 'dwelling ROW 2.3b: a_ih_pnew is not positive",
    "% ⭐ R367 (@REG@): au_ih_uc, au_ih_ph and au_ih_pnew are DELETED (no equation read them); nothing to set.")
cut(M, "assert(abs(pval('au_ih_uc') - pprod('a_ih_uc')) < 1e-12 && ...", "    'dwelling: STAGE 7B loadings failed to set');", None)
rep(M, "port_hp = struct('au_rho_tau_prop',  pprod('rho_tau_prop'), ...    % au_pac.mod:3432\n                 'au_rho_tau_stamp',",
       "port_hp = struct('au_rho_tau_stamp',   ... % R367: au_rho_tau_prop deleted with AU_TAU_PROP_GAP\n                 ")
dropline(M, "                 'au_c_eg_h',        pprod('c_eg_h'), ...          % au_pac.mod:3428")
dropline(M, "dbase.AU_TAU_PROP_GAP  = dseries(m2_pp, dbase.dates(1), 'AU_TAU_PROP_GAP');")
dropline(M, "dbase.res_AU_TAU_PROP_GAP  = dseries([0; m2_pp(2:end) - port_hp.au_rho_tau_prop*m2_pp(1:end-1)], dbase.dates(1), 'res_AU_TAU_PROP_GAP');")
cut(M, "uch = nan(nT_hp,1);", "dbase.AU_UC_H_GAP = dseries(uch, dbase.dates(1), 'AU_UC_H_GAP');",
    "% ⭐ R367 (@REG@): AU_UC_H_GAP (and AU_TAU_PROP_GAP, its only feeder) are DELETED; their histories are no longer built.")
rep(M, "for nmk = {'AU_UC_TREND','AU_PH_GAP','AU_DLN_PH','AU_PH_EQ','AU_UC_H_GAP'}", "for nmk = {'AU_UC_TREND','AU_PH_GAP','AU_DLN_PH','AU_PH_EQ'}   % R367: AU_UC_H_GAP deleted")
cut(M, "% ⛔⛔ M6 STAGE 7 STEP B — THE 100x GUARD, ASSERTED ON THE SERIES BEFORE THE MODEL RUNS", "     'is percent-class this repoint is a 100x error.'], std(uc_chk), std(ig_chk));",
    "% ⭐ R367: the STEP B 100x guard on AU_UC_H_GAP is RETIRED with the variable (no equation read it).")
dropline(M, "dbase.AU_DLN_IH_L1 = dseries([NaN; d_ih(1:end-1)], dbase.dates(1), 'AU_DLN_IH_L1');")
rep(M, "for nm_c2 = {'AU_DLN_IH_L1', 'AU_PI_Q_DW', 'AU_P_QDW_LEVEL'}", "for nm_c2 = {'AU_PI_Q_DW', 'AU_P_QDW_LEVEL'}   % R367: AU_DLN_IH_L1 deleted")
rep(M, "c2_pairs = {dbase.AU_DLN_IH_L1.data, [NaN; d_ih(1:end-1)]; dbase.AU_PI_Q_DW.data, pq; dbase.AU_P_QDW_LEVEL.data, pl};",
       "c2_pairs = {dbase.AU_PI_Q_DW.data, pq; dbase.AU_P_QDW_LEVEL.data, pl};   % R367: AU_DLN_IH_L1 deleted")
rep(M, "ihc = dbase.AU_DLN_IH_L1.data; ihc = ihc(isfinite(ihc));\nassert(std(ihc) > 1e-8, 'dwelling STEP F: CONTROL — AU_DLN_IH_L1 has no variation');\nfd_dlnih_std = std(ihc);",
       "% R367: AU_DLN_IH_L1 deleted (no equation read it); its control goes with it.")
cut(M, "r19_l1 = @(v) [NaN; v(1:end-1)];", "c3_wedge_max = max(zw); c3_leg_max = max(abs(leg_f)); c3_leg_std = std(leg_f);",
    "% ⭐ R367 (@REG@): control 2.3b-C3 (the RETIRED live law with the a_ih_pnew leg) is retired with the loadings it read.")
rep(M, "fprintf('dwelling ROW 2.3b/SP.H2a: C3 retired-law wedge max %.4e (the leg max |.| %.4e, sd %.4e); C4 RETIRED (leg not in the live target; sd(gap) %.5f)\\n', ...\n        c3_wedge_max, c3_leg_max, c3_leg_std, std(pg_chk));",
       "fprintf('dwelling ROW 2.3b/SP.H2a: C3 and C4 RETIRED (R367; the leg is not in the live target; sd(gap) %.5f)\\n', std(pg_chk));")
rep(M, "fprintf(fid, '  %-24s = %+.16g   <- production a_ih_pnew (ported (READ), LADDER ROW 2.3b 2026-09-03: the new-dwelling\\n', 'au_ih_pnew', pval('au_ih_pnew'));\n"
       "fprintf(fid, '                              relative-price leg -au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100) on the LIVE target,\\n');\n"
       "fprintf(fid, '                              regressor FRACTION (PERCENT - PERCENT, /100 visible); C3 live-law wedge max %.4e, leg max %.4e sd %.4e)\\n', c3_wedge_max, c3_leg_max, c3_leg_std);",
       "fprintf(fid, '  R367 (%s): au_ih_uc, au_ih_ph, au_ih_pnew, a_ih_hd_w, au_c_eg_h DELETED with AU_UC_H_GAP, AU_TAU_PROP_GAP and AU_DLN_IH_L1;\\n');\n"
       "fprintf(fid, '  the values printed below are the FROZEN REFERENCE''s (pprod), for the record -- none is compiled.\\n');" % REG)
s = txt(M)
for a, b in [("pval('au_ih_uc')", "pprod('a_ih_uc')"), ("pval('au_ih_ph')", "pprod('a_ih_ph')"), ("pval('au_ih_pnew')", "pprod('a_ih_pnew')"), ("pval('a_ih_hd_w')", "pprod('a_ih_hd')")]:
    s = s.replace(a, b)
E[M] = s
rep(M, "fprintf(fid_fd, '  CONTROLS: std(AU_PI_Q_DW) = %.6e, std(AU_DLN_IH_L1) = %.6e. Both > 0.\\n', fd_piqdw_std, fd_dlnih_std);",
       "fprintf(fid_fd, '  CONTROLS: std(AU_PI_Q_DW) = %.6e > 0 (AU_DLN_IH_L1 deleted, R367).\\n', fd_piqdw_std);")
rep(M, "     'AU_TAU_PROP_GAP', 'AU_TAU_STAMP_GAP', 'AU_UC_TREND', 'AU_PH_EQ', ...\n     'AU_DLN_PH', 'AU_PH_GAP', 'AU_UC_H_GAP', ...\n     ... % ---- M6 STAGE 7 STEP F ----\n     'AU_DLN_IH_L1', 'AU_PI_Q_DW', 'AU_P_QDW_LEVEL'}, false);",
       "     'AU_TAU_STAMP_GAP', 'AU_UC_TREND', 'AU_PH_EQ', ...   % R367: AU_TAU_PROP_GAP, AU_UC_H_GAP, AU_DLN_IH_L1 deleted\n     'AU_DLN_PH', 'AU_PH_GAP', ...\n     ... % ---- M6 STAGE 7 STEP F ----\n     'AU_PI_Q_DW', 'AU_P_QDW_LEVEL'}, false);")
DF = 'blocks/dwelling_deflator.m'
dropline(DF, "dbase.AU_DLN_IH_L1 = dseries([NaN; d_ih(1:end-1)], dbase.dates(1), 'AU_DLN_IH_L1');")
rep(DF, "fprintf('dwelling_deflator (row 2.3b): AU_DLN_IH_L1 / AU_PI_Q_DW / AU_P_QDW_LEVEL built ahead of prices",
        "fprintf('dwelling_deflator (row 2.3b; R367: AU_DLN_IH_L1 deleted): AU_PI_Q_DW / AU_P_QDW_LEVEL built ahead of prices")
rep(G, "           'AU_TAU_PROP_GAP', false; 'AU_TAU_STAMP_GAP', false; 'AU_UC_TREND', false; ...",
       "           'AU_TAU_STAMP_GAP', false; 'AU_UC_TREND', false; ...   % R367: AU_TAU_PROP_GAP, AU_UC_H_GAP deleted")
rep(G, "           'AU_PH_EQ', false; 'AU_DLN_PH', false; 'AU_PH_GAP', false; 'AU_UC_H_GAP', false; ...",
       "           'AU_PH_EQ', false; 'AU_DLN_PH', false; 'AU_PH_GAP', false; ...")
A = 'model/apply_dwelling_expected_inflation.m'
rep(A, "     '+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r',   ['+(AU_I_GAP(-1)-' lagD ')/100*au_alpha_ph_r']; ...\n"
       "     '(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-AU_PI_GAP/100-AU_DLN_PH(-1)*au_c_eg_h', ['(AU_I_LH-au_lh_anchor-AU_PITAR_EFF)/100-' nowD '/100-AU_DLN_PH(-1)*au_c_eg_h']};",
       "     '+(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r',   ['+(AU_I_GAP(-1)-' lagD ')/100*au_alpha_ph_r']};   % R367 (@REG@): AU_UC_H_GAP, the third, deleted")
rep(A, "n0 = numel(txt); txt = regexprep(txt, '^varexo\\n', ['varexo' newline sprintf('\\tX_AU_PIWEDGE\\n\\tX_AU_PIWEDGE_L\\n')], 'once', 'lineanchors');",
       "n0 = numel(txt); txt = regexprep(txt, '^varexo\\n', ['varexo' newline sprintf('\\tX_AU_PIWEDGE_L\\n')], 'once', 'lineanchors');   % R367: X_AU_PIWEDGE (the contemporaneous wedge) was read only by AU_UC_H_GAP")
BL = 'parity/auspac_baseline.m'
rep(BL, "if ~isempty(jrp) || ~isempty(jpw)\n", "if ~isempty(jrp) || ~isempty(jpl)   % R367 (@REG@): keyed on the LAGGED wedge, the one the joint still reads\n")
rep(BL, "if ~isempty(jpw), gnm{end+1} = 'au_dwei_on'; assert(~isempty(jpl), 'auspac_baseline ROW DW1: X_AU_PIWEDGE without X_AU_PIWEDGE_L'); end",
        "if ~isempty(jpl), gnm{end+1} = 'au_dwei_on'; end")
rep(BL, "        if ~isempty(jpw)\n            wd = sref.AU_PI_GAP.data - sref.AU_BS_PI_GAP.data;\n            X0(:, jpw) = wd(ilast + (1:T)); X0(:, jpl) = wd(ilast + (0:T-1));\n            fprintf('auspac_baseline ROW DW1: X_AU_PIWEDGE(_L) filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jpw), T, X0(T, jpw));",
        "        if ~isempty(jpl)\n            wd = sref.AU_PI_GAP.data - sref.AU_BS_PI_GAP.data;\n            if ~isempty(jpw), X0(:, jpw) = wd(ilast + (1:T)); end; X0(:, jpl) = wd(ilast + (0:T-1));   % R367: X_AU_PIWEDGE no longer declared\n            fprintf('auspac_baseline ROW DW1: X_AU_PIWEDGE_L filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jpl), T, X0(T, jpl));")
rep(BL, "        if ~isempty(jpw), fprintf('auspac_baseline ROW DW1: a forward model is loaded", "        if ~isempty(jpl), fprintf('auspac_baseline ROW DW1: a forward model is loaded")
PA = 'parity/phase_attribution.m'
rep(PA, "    P = {'AU_IH_O', ''; 'AU_UC_H_GAP', 'au_ih_uc'; 'AU_HD_GAP', 'a_ih_hd_w'; ...\n         'AU_PH_GAP', 'au_ih_ph'};",
        "    P = {'AU_IH_O', ''; 'AU_IH_HAT', 'au_ih_hat_w'};   % R367 (@REG@): the LIVE target AU_IH_O + au_ih_hat_w*AU_IH_HAT (R263-R266); [superseded] the STEP B four-leg law")
PR = 'probes/pf_ih_regressor_drift_probe.m'
s = txt(PR); k = s.index('\n', s.index('function')) + 1 if s.lstrip().startswith('function') else 0
E[PR] = s[:k] + "error('pf_ih_regressor_drift_probe: RETIRED by R367 (%s) -- AU_UC_H_GAP and the loadings it decomposes were deleted; the live IH target is AU_IH_O + au_ih_hat_w*AU_IH_HAT');\n" % REG + s[k:]
# wages.mod (S4): the block's AU_PV_U is its ESTIMATION regressor; the joint's form is apply_wage_slack.m's (R74). Stated, not moved.
rep('blocks/wages.mod', "  [name='AU_PV_U']\n  AU_PV_U = -0.002509161331*AU_G_GAP(-1)",
    "  // ⭐ R367 (%s, review S4): THIS IS THE BLOCK'S ESTIMATION FORM ONLY. The joint model's AU_PV_U is R74's ECB-MC wage slack,\n"
    "  // AU_PV_U = (1-beta_w)*AU_U_GAP(-1)/100, written by auspac/model/apply_wage_slack.m (which asserts it rewrites THIS literal); wages.m\n"
    "  // estimates the wage Phillips curve on this h-vector's history (wages.m:182, :328), so the literal stays as the block's regressor.\n"
    "  [name='AU_PV_U']\n  AU_PV_U = -0.002509161331*AU_G_GAP(-1)" % REG)
# the financial-account layer: REPORTING-ONLY notes (Check T adjudicates each claim against the joint model's reader graph)
for f, names in [('blocks/fiscal.mod', ['AU_B_H', 'AU_W_F_GAP', 'AU_W_H_GAP', 'AU_W_N_GAP', 'AU_GOV_DEBT_RES', 'AU_B_ROW', 'AU_CP_GAP', 'AU_BLR_HAT',
                                        'AU_MAPI_HAT', 'AU_MAPU_HAT', 'AU_DY_BAR_GAP', 'AU_YH_DIS_REP', 'AU_YF_F', 'AU_YF_G', 'AU_YF_H', 'AU_YF_N']),
                 ('blocks/financial.mod', ['AU_I_COE_GAP'])]:
    for v in names:
        rep(f, "  [name='%s']\n" % v, "  // ⚠ R367 (%s): REPORTING-ONLY -- %s is read by no dynamic equation of the joint model (the financial-account layer, kept for a later programme).\n  [name='%s']\n" % (REG, v, v))
if DRY:
    for k in E: print('would write', k)
else:
    for k, v in E.items(): (root / k).write_text(v, encoding='utf-8'); print('apply_RVE: wrote', k)
