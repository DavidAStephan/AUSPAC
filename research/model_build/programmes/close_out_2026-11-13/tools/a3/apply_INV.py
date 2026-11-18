#!/usr/bin/env python3
"""apply_INV.py --root <tree> -- programme A3, audit 3 findings 1-3 (spec specs/a3/INV.md; ruling R448). Three gap-form rows on business
investment (and, for row IY, the dwelling companion). A3_INV_ROWS selects them (a comma list of IKN, IQ, IY; default IKN,IQ: the pair the
design says must land together, row IY separately).

ROW IKN (finding 3). The business-investment target scaled on trend efficiency labour AU_ELS_L, which carries no capital; FR-BDF (wp736 eq.
  63) and ECB-BASE / ECB-MC (K* = s_K*Y/UC) scale on output, which does. The CAPITAL part of non-mining market potential (the CES term of
  AU_QN_NM_L on the non-mining stock, a quarter earlier) joins the scale AU_IB_NM_O at the weight au_inv_kn, IMPOSED 1 (the references' unit
  scale on output; the data's free loading 1.7, s.e. 3.3, does not reject it). Gap form: X_AU_KNMREF, switch au_inv_kn_on.
ROW IQ (finding 2). Non-mining business capital had no stock term: the target is a flow target and the host's q pull is wired at zero
  (R242/R248). The existing gap AU_Q_GAP (the stock against the desired stock, user cost inside at au_theta_kq) enters the TARGET at au_binv_k,
  CALIBRATED (A3_INV_PSI; landed 0.75: the data's point 0.36, s.e. 0.46, right sign, not identified, FAILS forward walls W2 and W3e; 0.75 is inside the
  window the walls admit, register 1.-1187; row IHK's precedent). The q form, not the pure stock form:
  the pure form scales the long-run user-cost response down by 1/(1+psi) (spec F2.3). Gap form: X_AU_QREF, switch au_inv_k_on.
ROW IY (finding 1). The two investment companions read AU_YHAT_NM, a filter of demand growth that forgets a level gap; they now read the LEVEL
  market gap AU_YHAT_NM_DEM/au_w_qn_nm in its place (the hours companion's object since review row 3.1). Gap form on the DIFFERENCE of the two
  objects: X_AU_GNMREF, switch au_inv_y_on. The R0/HY expectation vectors keep forecasting the old law (disclosed).

Each reference is the realised object on history (so each term is zero there and no estimate moves) and the all-terms-off no-shock path on the
projection (so the no-shock path does not move). All objects are FRACTION class (log levels and log gaps); AU_Q_GAP carries its own bridge
(/au_uc_k_ss on the percent user-cost gap)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_INV.py')
rows = [r.strip().upper() for r in (os.environ.get('A3_INV_ROWS') or 'IKN,IQ').split(',') if r.strip()]
assert rows and all(r in ('IKN', 'IQ', 'IY') for r in rows) and len(set(rows)) == len(rows), 'apply_INV: A3_INV_ROWS must list IKN, IQ, IY (each once)'
PSI = os.environ.get('A3_INV_PSI', '0.35'); float(PSI)
IYL = (os.environ.get('A3_INV_IY_LAWS') or 'ib').strip(); assert IYL in ('ib', 'both'), 'apply_INV: A3_INV_IY_LAWS must be ib (the business companion only) or both'

CESK = ("au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*"
        "(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)))")
PV = "@(n) str2double(regexp(txt, ['(?m)^' n '\\s*=\\s*([-+0-9.eE]+)\\s*;'], 'tokens', 'once'))"

if 'IKN' in rows:
    row = (r"""% ---- ROW IKN (programme A3, audit 3 finding 3; ruling R448). The business-investment target scaled on trend efficiency labour, which carries no
% capital; the references scale on output (FR-BDF wp736 eq. 63; ECB-BASE K* = s_K*Y/UC). The capital part of non-mining market potential (the CES
% term of AU_QN_NM_L on the non-mining stock, a quarter earlier) joins the scale at au_inv_kn (IMPOSED 1). Gap form (X_AU_KNMREF; gate au_inv_kn_on).
ikn = regexp(txt, '\n\tAU_IB_NM_O =  [^\n]*;', 'match'); assert(numel(ikn) == 1, 'apply_review_rows ROW IKN: the AU_IB_NM_O line occurs %d times', numel(ikn)); ikn = ikn{1};
assert(contains(ikn, 'au_binv_scale*AU_ELS_L(-1)'), 'apply_review_rows ROW IKN: the scale line is not the form the row was written for');
assert(contains(txt, 'au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-') && contains(txt, '-au_ces_kl0_nm)))'), 'apply_review_rows ROW IKN: AU_QN_NM_L no longer carries the CES term this row copies');
txt = strrep(txt, ikn, [ikn(1:end-1) '+au_inv_kn_on*au_inv_kn*(""" + CESK + r"""-X_AU_KNMREF);']);
""" + g.declare('parameters', ['au_inv_kn_on', 'au_inv_kn']) + g.declare('varexo', ['X_AU_KNMREF'])
        + g.assign([('au_inv_kn_on = 1;', 'ROW IKN: the business-investment scale carries the capital part of market potential, gap form (0: trend efficiency labour alone, the form before the row)'),
                    ('au_inv_kn = 1;', "ROW IKN: IMPOSED, the references' unit scale on output (the data's free loading does not reject it)")]))
    hist = ("    assert(all(ismember({'AU_KB_NM', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW IKN: dbase_updated lacks the non-mining capital stock or the efficiency-labour trend');\n"
            "    ikv = " + PV + "; iks = ikv('au_ces_sigma'); ika = ikv('au_ces_alpha'); ik0 = ikv('au_ces_kl0_nm'); assert(numel([iks ika ik0]) == 3 && all(isfinite([iks ika ik0])), 'apply_review_rows ROW IKN: a CES parameter is not a literal in the joint');\n"
            "    ikz = log(db.AU_KB_NM.data) - db.AU_ELS_L.data - ik0; ikx = iks/(iks-1)*log(1 - ika + ika*exp((iks-1)/iks*ikz)); ikx = [NaN; ikx(1:end-1)];\n"
            "    ikf = find(isfinite(ikx), 1); assert(~isempty(ikf), 'apply_review_rows ROW IKN: no finite capital term on history'); ikx(~isfinite(ikx)) = ikx(ikf);\n"
            "    db.X_AU_KNMREF = dseries(ikx, db.dates(1), 'X_AU_KNMREF');   % ROW IKN: the realised capital term a quarter earlier, so the row's term is zero on history\n"
            "    fprintf('apply_review_rows ROW IKN: reference history written (the CES capital term of market potential a quarter earlier, last %.6f)\\n', ikx(end));\n")
    gate = "    jkn = find(strcmp(exon, 'X_AU_KNMREF'), 1); if ~isempty(jkn), gnm{end+1} = 'au_inv_kn_on'; end   % ROW IKN (programme A3): the scale is trend efficiency labour alone on the reference pass\n"
    fill = ("        if ~isempty(jkn)   % ROW IKN (programme A3): the CES capital term of market potential a quarter earlier\n"
            "            ikp = @(n) M_.params(strcmp(M_.param_names, n)); iks = ikp('au_ces_sigma'); ika = ikp('au_ces_alpha'); ik0 = ikp('au_ces_kl0_nm'); assert(numel([iks ika ik0]) == 3, 'auspac_baseline ROW IKN: a CES parameter not found');\n"
            "            kq = iks/(iks-1)*log(1 - ika + ika*exp((iks-1)/iks*(log(sref.AU_KB_NM.data) - sref.AU_ELS_L.data - ik0))); X0(:, jkn) = kq(ilast + (0:T-1));\n"
            "            fprintf('auspac_baseline ROW IKN: X_AU_KNMREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jkn), T, X0(T, jkn));\n"
            "        end\n")
    g.apply(root, 'IKN', 'X_AU_KNMREF', row, hist, gate, fill)

if 'IQ' in rows:
    row = (r"""% ---- ROW IQ (programme A3, audit 3 finding 2; ruling R448). Non-mining business capital had no stock term: the target was a flow target and the
% host's q pull is wired at zero (R242/R248). The gap AU_Q_GAP (the stock against the desired stock, the user cost inside it) enters the TARGET at
% au_binv_k (CALIBRATED: the data's point is 0.36, s.e. 0.46, not identified; at that point forward wall W2 and the consumption host of W3e fail, so the
% value is taken inside the window the walls admit, 0.75, by the rule of register 1.-1187). Gap form (X_AU_QREF: the realised gap a quarter earlier; gate au_inv_k_on).
iql = regexp(txt, '\n\tAU_IB_NM_TARGET =  [^\n]*;', 'match'); assert(numel(iql) == 1, 'apply_review_rows ROW IQ: the AU_IB_NM_TARGET line occurs %d times', numel(iql)); iql = iql{1};
iqk = regexp(txt, '(?m)^au_binv_kacc\s*=\s*([-+0-9.eE]+)\s*;', 'tokens', 'once'); assert(~isempty(iqk) && str2double(iqk{1}) == 0, 'apply_review_rows ROW IQ: au_binv_kacc is not zero -- the host q pull would double the stock term');
assert(numel(regexp(txt, '\n\tAU_Q_GAP =  AU_ELS_L-AU_RKB_GAP\*au_theta_kq/au_uc_k_ss-log\(AU_KB_NM\)-au_q_gap_launch;', 'match')) == 1, 'apply_review_rows ROW IQ: the AU_Q_GAP law is not the form the row was written for');
txt = strrep(txt, iql, [iql(1:end-1) '+au_inv_k_on*au_binv_k*(AU_Q_GAP(-1)-X_AU_QREF);']);
""" + g.declare('parameters', ['au_inv_k_on', 'au_binv_k']) + g.declare('varexo', ['X_AU_QREF'])
        + g.assign([('au_inv_k_on = 1;', 'ROW IQ: the business-investment target carries the q gap (the stock against the desired stock), gap form (0: a flow target, the form before the row)'),
                    ('au_binv_k = %s;' % PSI, "ROW IQ: CALIBRATED, the target's loading on the q gap (the data's point 0.36, s.e. 0.46: not identified; forward walls W2 and W3e fail at that point, the value is the walls' window, register 1.-1187)")]))
    hist = ("    assert(any(strcmp(db.name, 'AU_Q_GAP')), 'apply_review_rows ROW IQ: dbase_updated lacks the q gap');\n"
            "    iqx = [NaN; db.AU_Q_GAP.data(1:end-1)]; iqf = find(isfinite(iqx), 1); assert(~isempty(iqf), 'apply_review_rows ROW IQ: no finite q gap on history'); iqx(~isfinite(iqx)) = iqx(iqf);\n"
            "    db.X_AU_QREF = dseries(iqx, db.dates(1), 'X_AU_QREF');   % ROW IQ: the realised q gap a quarter earlier, so the row's term is zero on history\n"
            "    fprintf('apply_review_rows ROW IQ: reference history written (the q gap a quarter earlier, last %.6f)\\n', iqx(end));\n")
    gate = "    jiq = find(strcmp(exon, 'X_AU_QREF'), 1); if ~isempty(jiq), gnm{end+1} = 'au_inv_k_on'; end   % ROW IQ (programme A3): a flow target on the reference pass\n"
    fill = ("        if ~isempty(jiq)   % ROW IQ (programme A3): the q gap a quarter earlier\n"
            "            qq = sref.AU_Q_GAP.data; X0(:, jiq) = qq(ilast + (0:T-1));\n"
            "            fprintf('auspac_baseline ROW IQ: X_AU_QREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jiq), T, X0(T, jiq));\n"
            "        end\n")
    g.apply(root, 'IQ', 'X_AU_QREF', row, hist, gate, fill)

if 'IY' in rows:
    GD = '(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF)'
    row = (r"""% ---- ROW IY (programme A3, audit 3 finding 1; ruling R448). The two investment companions read AU_YHAT_NM, a filter of demand GROWTH that forgets
% a level gap; they read the LEVEL market gap AU_YHAT_NM_DEM/au_w_qn_nm in its place (the hours companion's object since review row 3.1). Gap form on
% the difference of the two objects (X_AU_GNMREF: the realised difference a quarter earlier; gate au_inv_y_on). The expectation vectors are not re-minted.
iyb = regexp(txt, '\n\tAU_IB_NM_HAT =  [^\n]*;', 'match'); assert(numel(iyb) == 1, 'apply_review_rows ROW IY: the AU_IB_NM_HAT line occurs %d times', numel(iyb)); iyb = iyb{1};
assert(contains(iyb, '(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)'), 'apply_review_rows ROW IY: the business companion is not the form the row was written for');
txt = strrep(txt, iyb, [iyb(1:end-1) '+au_inv_y_on*(1-rho_ib_aux_w)*""" + GD + r""";']);
""" + (r"""iyh = regexp(txt, '\n\tAU_IH_HAT =  [^\n]*;', 'match'); assert(numel(iyh) == 1, 'apply_review_rows ROW IY: the AU_IH_HAT line occurs %d times', numel(iyh)); iyh = iyh{1};
assert(numel(strfind(iyh, 'AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag)')) == 1 && contains(iyh, ')*au_ih_hat_y+'), 'apply_review_rows ROW IY: the dwelling companion is not the form the row was written for');
txt = strrep(txt, iyh, [iyh(1:end-1) '+au_inv_y_on*au_ih_hat_y*(bc_w_qn_nm+bc_w_qn_ag)*""" + GD + r""";']);
""" if IYL == 'both' else "% (the dwelling companion keeps the demand-growth state: with the level gap in it, dwelling investment after a permanent commodity rise loses its class sign in MCE; dev tier INVF1b, 2026-11-18)\n") + g.declare('parameters', ['au_inv_y_on']) + g.declare('varexo', ['X_AU_GNMREF'])
        + g.assign([('au_inv_y_on = 1;', 'ROW IY: the investment companions read the LEVEL market gap, gap form (0: the demand-growth filter AU_YHAT_NM, the form before the row)')]))
    hist = ("    assert(all(ismember({'AU_YHAT_NM_DEM', 'AU_YHAT_NM'}, db.name)), 'apply_review_rows ROW IY: dbase_updated lacks the market gap or the demand-growth state');\n"
            "    iyv = " + PV + "; iyw = iyv('au_w_qn_nm'); assert(isscalar(iyw) && isfinite(iyw) && iyw > 0, 'apply_review_rows ROW IY: au_w_qn_nm is not a literal in the joint');\n"
            "    iyx = db.AU_YHAT_NM_DEM.data/iyw - db.AU_YHAT_NM.data; iyx = [NaN; iyx(1:end-1)]; iyx(~isfinite(iyx)) = 0;\n"
            "    db.X_AU_GNMREF = dseries(iyx, db.dates(1), 'X_AU_GNMREF');   % ROW IY: the realised difference of the two gap objects a quarter earlier, so the row's terms are zero on history\n"
            "    fprintf('apply_review_rows ROW IY: reference history written (the level market gap less the demand-growth state a quarter earlier, last %.6f)\\n', iyx(end));\n")
    gate = "    jiy = find(strcmp(exon, 'X_AU_GNMREF'), 1); if ~isempty(jiy), gnm{end+1} = 'au_inv_y_on'; end   % ROW IY (programme A3): the companions read the demand-growth state alone on the reference pass\n"
    fill = ("        if ~isempty(jiy)   % ROW IY (programme A3): the level market gap less the demand-growth state, a quarter earlier\n"
            "            iyw = M_.params(strcmp(M_.param_names, 'au_w_qn_nm')); assert(numel(iyw) == 1, 'auspac_baseline ROW IY: au_w_qn_nm not found');\n"
            "            gq = sref.AU_YHAT_NM_DEM.data/iyw - sref.AU_YHAT_NM.data; X0(:, jiy) = gq(ilast + (0:T-1));\n"
            "            fprintf('auspac_baseline ROW IY: X_AU_GNMREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jiy), T, X0(T, jiy));\n"
            "        end\n")
    g.apply(root, 'IY', 'X_AU_GNMREF', row, hist, gate, fill)
print('apply_INV: rows %s applied' % ', '.join(rows))
