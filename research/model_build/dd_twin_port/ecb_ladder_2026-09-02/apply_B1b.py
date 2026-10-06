#!/usr/bin/env python3
"""apply_B1b.py -- ROW B1b (register §1.-391): every battery instrument that fires the live eps_i / eps_s
residual fires its belief partner (dd_twin/belief_partner.m) by the SAME amount -- production's SHARED shock.

Each edit is an exact string whose occurrence count is ASSERTED before anything is written (anchors asserted
once), and the script refuses to run twice. `--check` asserts the anchors only and writes nothing.
The anchor-path residuals of pf_e2_e3.m's TR/E2 legs (production's eps_ibar path, which does NOT enter the
belief VAR) are deliberately NOT partnered: they stay on S.ishk, which stays the live column alone.
"""
import os, shutil, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
SRC_HELPER = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ROW_B1b_evidence', 'belief_partner.m')
IPART = "[{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]"

EDITS = [
 ('dd_twin/parity/shock_defs.m', 1,
  "    {'res_AU_S_GAP'}, 'q1_AU_S_GAP', NaN, ...",
  "    [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')], 'q1_AU_S_GAP', NaN, ...   % ROW B1b: + res_bs_s_gap"),
 ('dd_twin/parity/shock_defs.m', 1,
  "        {'res_AU_I_GAP'}, 'q1_AU_I_GAP', NaN, ...",
  "        [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')], 'q1_AU_I_GAP', NaN, ...   % ROW B1b: + res_bs_i_gap"),
 ('dd_twin/parity/monetary_irf.m', 1,
  "ishk = find(strcmp(exon, 'res_AU_I_GAP'));",
  "ishk = find(ismember(exon, " + IPART + "));   % ROW B1b: + the belief partner (production's shared eps_i)\n"
  "assert(numel(ishk) == 2, 'monetary_irf ROW B1b: expected res_AU_I_GAP AND res_bs_i_gap among the exogenous');"),
 ('dd_twin/parity/monetary_irf.m', 1,
  "rng_sim = (last+1):(last+T);",
  "rng_sim = (last+1):(last+T);\n"
  "% ROW B1b: the belief partner FIRED -- read BACK off the simulated path, never trusted from the innovation matrix.\n"
  "% At Q1 AU_BS_I_GAP's law reads only lags and its own residual, so its response IS the partner's innovation.\n"
  "b1b_d = sim1.AU_BS_I_GAP(rng_sim).data(1) - sim0.AU_BS_I_GAP(rng_sim).data(1);\n"
  "assert(abs(b1b_d - shock_size) < 1e-12, 'monetary_irf ROW B1b: dAU_BS_I_GAP(Q1) = %.3e, not the shock %.3e', b1b_d, shock_size);\n"
  "frep('C-B1b R0: the belief partner fired -- dAU_BS_I_GAP(Q1) = %+.6e = the +%.4f shock on res_AU_I_GAP + res_bs_i_gap\\n', b1b_d, shock_size);"),
 ('dd_twin/parity/hyb_monetary_irf.m', 1,
  "ishk   = find(strcmp(exon, 'res_AU_I_GAP'));",
  "ishk   = find(ismember(exon, " + IPART + "));   % ROW B1b: + the belief partner\n"
  "assert(numel(ishk) == 2, 'hyb_monetary_irf ROW B1b: expected res_AU_I_GAP AND res_bs_i_gap among the exogenous');"),
 ('dd_twin/parity/cutover_package.m', 1,
  "    ix = find(strcmp(exon, R{k,3}));",
  "    ix = find(ismember(exon, [R(k,3), belief_partner(R(k,3))]));   % ROW B1b: + the belief partner, if any"),
 ('dd_twin/parity/cutover_package.m', 1,
  "ixi = find(strcmp(exon, 'res_AU_I_GAP'));",
  "ixi = find(ismember(exon, " + IPART + "));   % ROW B1b: + the belief partner"),
 ('dd_twin/model/pf_exhibit_setup.m', 1,
  "    assert(~isempty(S.ishk), 'pf_exhibit_setup: res_AU_I_GAP not an exogenous of the joint model');",
  "    assert(~isempty(S.ishk), 'pf_exhibit_setup: res_AU_I_GAP not an exogenous of the joint model');\n"
  "    % ROW B1b: the belief partner of the IMPULSE (production's shared eps_i). S.ishk stays the LIVE column alone\n"
  "    % because pf_e2_e3's TR/E2 anchor-path residuals ride on it, and production's eps_ibar path does not enter\n"
  "    % the belief VAR; every IMPULSE site fires [S.ishk(:); S.ibs(:)]'.\n"
  "    S.ibs = find(ismember(S.xnames, belief_partner('res_AU_I_GAP')));\n"
  "    assert(numel(S.ibs) == 1, 'pf_exhibit_setup ROW B1b: res_bs_i_gap not an exogenous of the joint model');"),
 ('dd_twin/model/pf_exhibit_setup.m', 1,
  "    S.shock = shk.size;\nend",
  "    S.shock = shk.size;\n"
  "    S.ibs = setdiff(find(ismember(S.xnames, belief_partner(nm))), S.ishk);   % ROW B1b: partners not already named\nend"),
 ('dd_twin/model/pf_exhibit_setup.m', 1,
  "S.a   = pf_map_twin(S.enames, S.xnames, S.init, S.last, Binit, Xall, S.ishk, S.shock);",
  "S.a   = pf_map_twin(S.enames, S.xnames, S.init, S.last, Binit, Xall, [S.ishk(:); S.ibs(:)]', S.shock);   % ROW B1b"),
 ('dd_twin/parity/pf_monetary_irf.m', 1,
  "X1(1, S.ishk) = X1(1, S.ishk) + S.shock;",
  "X1(1, [S.ishk(:); S.ibs(:)]') = X1(1, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: + the belief partner"),
 ('dd_twin/parity/pf_e2_e3.m', 1,
  "    a3.Xall(k, S.ishk) = S.a.Xall(k, S.ishk) + S.shock;",
  "    a3.Xall(k, [S.ishk(:); S.ibs(:)]') = S.a.Xall(k, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: the dated IMPULSE is shared"),
 ('dd_twin/parity/pf_e2_e3.m', 2,
  "X1(1, S.ishk) = X1(1, S.ishk) + S.shock;",
  "X1(1, [S.ishk(:); S.ibs(:)]') = X1(1, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: the IMPULSE is shared (never the anchor path)"),
 ('dd_twin/parity/pf_e2_e3.m', 1,
  "X1 = X0; X1(8, S.ishk) = X1(8, S.ishk) + S.shock;",
  "X1 = X0; X1(8, [S.ishk(:); S.ibs(:)]') = X1(8, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b"),
 ('dd_twin/probes/pf_phase2_probe.m', 1,
  "ishk   = find(strcmp(exon, 'res_AU_I_GAP'));",
  "ishk   = find(ismember(exon, " + IPART + "));   % ROW B1b: + the belief partner"),
 ('dd_twin/probes/rb3a_probe.m', 1,
  "ishk   = find(strcmp(exon, 'res_AU_I_GAP'));",
  "ishk   = find(ismember(exon, " + IPART + "));   % ROW B1b: + the belief partner"),
]


def main():
    check = '--check' in sys.argv
    helper = os.path.join(ROOT, 'dd_twin', 'belief_partner.m')
    if not check and os.path.exists(helper):
        print('apply_B1b: dd_twin/belief_partner.m already exists -- refusing to apply twice'); return 1
    txt = {}
    for f, n, old, new in EDITS:
        t = txt.setdefault(f, open(os.path.join(ROOT, f)).read())
        c = t.count(old)
        assert c == n, f'{f}: anchor occurs {c} time(s), expected {n}: {old!r}'
        assert new not in t, f'{f}: replacement already present'
    print(f'apply_B1b: {len(EDITS)} anchors asserted in {len(txt)} files')
    if check:
        return 0
    for f, n, old, new in EDITS:
        txt[f] = txt[f].replace(old, new)
    for f, t in txt.items():
        open(os.path.join(ROOT, f), 'w').write(t)
    shutil.copyfile(SRC_HELPER, helper)
    print('apply_B1b: applied; dd_twin/belief_partner.m written')
    return 0


if __name__ == '__main__':
    sys.exit(main())
