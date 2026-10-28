#!/usr/bin/env python3
"""apply_RVE2.py -- PROGRAMME RV, batch E2 (PREREG_RVE2.md; principal 2026-10-28 on the two RVEL1 questions: "implement what u recommend").
  R365 + R371  RV1.3 (the forward UIP PV's own fixed-point terminal) with its PLANTED W3E-R control, firing at the wall's own bar 1e-2 (R371).
  R366 + R372  Form A's neutral-rate leg, with the HY exhibit's compile invariant counting the lead chains READ from the generated file (R372).
Text of R365/R366 = apply_RVE.py's, verbatim but for R371's bar. Usage: apply_RVE2.py --root <...>/auspac [--dry]."""
import sys, pathlib, re
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RVE2: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}
REG = 'register §1.-1059, R371/R372 §1.-1061'; UIP0 = "isfield(opt, 'uip_pin0') && ~isempty(opt.uip_pin0) && opt.uip_pin0"
def txt(rel): return E.get(rel) or (root / rel).read_text(encoding='utf-8')
def ph(x): return x.replace('@REG@', REG).replace('@UIP0@', UIP0)
def rep(rel, old, new, n=1):
    s = txt(rel); c = s.count(old)
    assert c == n, 'apply_RVE2: %s anchor found %dx (want %d): %r' % (rel, c, n, old[:100]); E[rel] = s.replace(old, ph(new))
def cut(rel, first, last, new):
    """replace the block of whole lines from the unique line starting with `first` through the next line starting with `last`"""
    s = txt(rel); L = s.split('\n')
    i = [k for k, l in enumerate(L) if l.startswith(first)]; assert len(i) == 1, 'apply_RVE2 cut: %s first %dx: %r' % (rel, len(i), first[:80])
    j = [k for k in range(i[0], len(L)) if L[k].startswith(last)]; assert j, 'apply_RVE2 cut: %s last not found: %r' % (rel, last[:80])
    L[i[0]:j[0] + 1] = ph(new).split('\n') if new is not None else []; E[rel] = '\n'.join(L)
def dropline(rel, line):
    s = txt(rel); L = s.split('\n'); k = [i for i, l in enumerate(L) if l == line]
    assert len(k) == 1, 'apply_RVE2 dropline: %s %dx: %r' % (rel, len(k), line); del L[k[0]]; E[rel] = '\n'.join(L)
assert 'R372' not in (root / 'parity/hyb_monetary_irf.m').read_text(encoding='utf-8'), 'apply_RVE2: already applied'
S = 'model/pf_solve_auspac.m'
if True:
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
            "% the same v2 statistic against the T* solve must FIRE at the WALL's OWN bar (>= 1e-2, R371: a negative control shows the wall\n"
            "% fires on a known defect, so its floor IS the wall's tolerance, not a second number -- C-H12's doctrine). The truncation control stays, REPORTED.\n"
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
            "w3pcok = w3pc >= 1e-2;   % R371: the wall's own bar (W3E-R witness v2 < 1e-2)\n"
            "frep('  W3E-R WITNESS-NEG (R365) PLANTED terminal wedge (UIP-PV 0 pin in the T* permanent) vs T*: v2 %.2e >= 1e-2 (the wall's bar, R371) -- %s\\n', w3pc, strrep(strrep(char(string(w3pcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));\n")
    rep(PG, "frep('  W3E-R WITNESS-NEG (R287) truncation control T* - 60 vs T*: v2 %.2e >= 2e-2 -- %s\\n',",
            "frep('  W3E-R truncation control (R287; REPORTED since R365) T* - 60 vs T*: v2 %.2e >= 2e-2 -- %s\\n',")
    rep(PG, "if ~(w3ok && w3invok && w3tcok && ", "if ~(w3ok && w3invok && w3pcok && ")


B = 'model/build_joint_mce.m'
if True:
    rep(B, "    fin.eq = sprintf('\\tAU_I10Y_GAP =  (1/%d)*(%s)%s+res_AU_I10Y;', fin.H, strjoin(terms, '+'), tptail);",
         "    % ⭐ R366 (@REG@, RVQ5): the NEUTRAL-RATE leg, as Form A's own construction -- the H-quarter expected average of\n"
         "    % (AU_IBAR(+h) - au_iss_dom), the model-consistent counterpart of R0's unit-loading belief leg 1.0*(AU_IBAR(-1)-au_iss_dom) in AU_PV_I\n"
         "    % (the +1 PV restriction, closed, untouched). Without it a neutral-rate move reached the 10-year in R0 only (RV3 Tier 0 (A): +1.00 vs -0.003).\n"
         "    ibt = cell(1, fin.H); ibt{1} = '(AU_IBAR-au_iss_dom)';\n"
         "    for h = 1:fin.H-1, ibt{h+1} = sprintf('(AU_IBAR(+%d)-au_iss_dom)', h); end\n"
         "    fin.eq = sprintf('\\tAU_I10Y_GAP =  (1/%d)*(%s)+(1/%d)*(%s)%s+res_AU_I10Y;', fin.H, strjoin(terms, '+'), fin.H, strjoin(ibt, '+'), tptail);")

# =================================== R372: the HY exhibit's compile invariant counts the lead chains it is given ===================================
H = 'parity/hyb_monetary_irf.m'
rep(H, "c4 = (M_.maximum_lead == 1) && (M_.orig_maximum_endo_lead == bHyb.fin.H - 1) ...\n     && (nLeadAux == bHyb.fin.H - 2) && noPeMce;\n",
       "% ⚖ R372 (@REG@): the expected AUX_ENDO_LEAD count is READ from the generated file, never typed -- Dynare makes (L-1) lead auxiliaries for\n"
       "% each endogenous series whose longest lead is L >= 2. Form A had one such chain (AU_I_GAP, H-2 = 38); R366's neutral-rate leg adds AU_IBAR's.\n"
       "r72on = M_.endo_names(1:M_.orig_endo_nbr); ldt = regexp(txtHyb, '([A-Za-z_]\\w*)\\(\\+(\\d+)\\)', 'tokens'); ldm = containers.Map();\n"
       "for r72q = 1:numel(ldt), if any(strcmp(r72on, ldt{r72q}{1})), r72k = str2double(ldt{r72q}{2}); if ~isKey(ldm, ldt{r72q}{1}) || ldm(ldt{r72q}{1}) < r72k, ldm(ldt{r72q}{1}) = r72k; end, end, end\n"
       "ldn = keys(ldm); ldL = cell2mat(values(ldm)); lch = ldn(ldL >= 2); expLead = sum(max(ldL - 1, 0));\n"
       "ncFires = (nLeadAux ~= expLead - (bHyb.fin.H - 2));   % NEGATIVE CONTROL: dropping one H-1 chain from the expectation must break the equality\n"
       "c4 = (M_.maximum_lead == 1) && (M_.orig_maximum_endo_lead == bHyb.fin.H - 1) ...\n     && (nLeadAux == expLead) && ncFires && noPeMce;\n")
rep(H, "frep('   AUX_ENDO_LEAD count = %d (want H-2=%d) | maximum_lag = %d | PE_MCE_* count = 0 : %s\\n', ...\n     nLeadAux, bHyb.fin.H-2, mlP, string(noPeMce));\n",
       "frep('   AUX_ENDO_LEAD count = %d (want %d, READ: the lead chains %s, (L-1) each; R372) | maximum_lag = %d | PE_MCE_* count = 0 : %s\\n', ...\n     nLeadAux, expLead, strjoin(lch, ', '), mlP, string(noPeMce));\n"
       "frep('   R372 negative control: one H-1 chain dropped from the expectation (%d) is REJECTED : %s\\n', expLead - (bHyb.fin.H - 2), string(ncFires));\n")

for rel, t in E.items():
    if DRY: print('apply_RVE2 (dry): would write', rel)
    else: (root / rel).write_text(t, encoding='utf-8'); print('apply_RVE2: wrote', rel)
