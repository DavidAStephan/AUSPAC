#!/usr/bin/env python3
"""apply_SP_M7.py -- ROW SP.M7 (PREREG_SP_M7.md; RULING R302, register §1.-946): the US block's histories on data in financial.m --
  AU_I_US = the effective federal funds rate / 4 (Fed H.15); AU_PI_US = the panel's us_pi (US CPI inflation, %/q), AU_PI_US_GAP = us_pi - au_piss_us;
  AU_USTP_GAP = the ACM 10-year term premium / 4, demeaned (NY Fed) -- data/us_rates_q.csv (data/build_us_rates_q.py);
  the anchors AU_PIBAR_US / AU_IBAR_US stay at their steady-state constants (R302); res_AU_I_US, res_AU_PI_US_GAP, res_AU_USTP_GAP (declared, never set
  on history before) = data minus each law on data lags. R303 (register §1.-949): AU_TP_GAP (no Australian term-premium data) is HELD at its steady state on history, its residual res_AU_TP
  carrying beta2_tp x the data US premium -- STEP H's asserted zero stands, on R303's ground.
Usage: apply_SP_M7.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M7: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FN = 'blocks/financial.m'
assert 'ROW SP.M7' not in (root / FN).read_text(encoding='utf-8'), 'apply_SP_M7: sentinel present'
rep(FN, "dbase.AU_USTP_GAP = anch(0);                    dbase.AU_USTP_GAP.rename_('AU_USTP_GAP');\n",
        "% ⭐ ROW SP.M7 (register §1.-946/-949, R302): the US term premium is the NY Fed ACM 10-year term premium / 4 (%/q), demeaned over the window,\n"
        "% carried flat beyond the data; res_AU_USTP_GAP = data minus its AR law. [superseded 2026-10-22, row SP.M7] anch(0), the steady state throughout.\n"
        "m7_U = auspac_cut(readtable(fullfile('..', '..', 'data', 'us_rates_q.csv'), 'TextType', 'string'), 'us_rates_q.csv');\n"
        "m7_k = str2double(extractBefore(m7_U.date, 'Q'))*4 + str2double(extractAfter(m7_U.date, 'Q')) - 1;\n"
        "m7_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m7_kr = m7_q1(1)*4 + m7_q1(2) - 1 + (0:nT-1)';\n"
        "m7_c = @(col) arrayfun(@(k) h2a_pick(m7_U.(col), m7_k, k), m7_kr);\n"
        "m7_tp = m7_c('acm_tp10')/4; m7_tp = m7_tp - mean(m7_tp(isfinite(m7_tp)));   % % p.a. -> %/q (the visible bridge), demeaned\n"
        "f2 = find(isfinite(m7_tp), 1, 'last'); m7_tp(f2+1:end) = m7_tp(f2);\n"
        "assert(all(isfinite(m7_tp)), 'financial ROW SP.M7: the ACM term premium does not cover the dbase window');\n"
        "dbase.AU_USTP_GAP = dseries(m7_tp, dbase.dates(1), 'AU_USTP_GAP');\n"
        "m7_rtp = [0; m7_tp(2:end) - port_f.au_rho_ustp*m7_tp(1:end-1)];\n")
rep(FN, "dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n",
        "dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n"
        "% ⭐ ROW SP.M7 (register §1.-946/-949, R302): DATA OVERLAY on the two law histories above -- AU_PI_US = the panel's us_pi (US CPI inflation, %/q), its gap\n"
        "% against the constant anchor; AU_I_US = the effective federal funds rate / 4 (Fed H.15); the residuals = data minus each law on data lags; carried flat\n"
        "% beyond the data. [superseded 2026-10-22, row SP.M7] the laws' histories (I_US 0.61-0.64 %/q, the inflation gap ~0).\n"
        "m7_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'manual_data_quarterly.csv')), 'manual_data_quarterly.csv');\n"
        "m7_tk = year(m7_T.date)*4 + quarter(m7_T.date) - 1;\n"
        "m7_pi = arrayfun(@(k) h2a_pick(m7_T.us_pi, m7_tk, k), m7_kr); m7_ff = m7_c('ff')/4;   % %/q both (us_pi is %/q; ff % p.a. / 4)\n"
        "f2 = find(isfinite(m7_pi), 1, 'last'); m7_pi(f2+1:end) = m7_pi(f2); f2 = find(isfinite(m7_ff), 1, 'last'); m7_ff(f2+1:end) = m7_ff(f2);\n"
        "assert(all(isfinite(m7_pi(i0:end))) && all(isfinite(m7_ff(i0:end))), 'financial ROW SP.M7: US inflation / the federal funds rate do not cover the window');\n"
        "pg(i0:end) = m7_pi(i0:end) - port_f.au_piss_us; iu(i0:end) = m7_ff(i0:end);\n"
        "m7_rpi = zeros(nT,1); m7_riu = zeros(nT,1); m7_ib = dbase.AU_IBAR_US.data;\n"
        "for t = i0+1:nT\n"
        "    if fin(t-1)\n"
        "        m7_rpi(t) = pg(t) - (port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*(yv(t-1)/100));\n"
        "        m7_riu(t) = iu(t) - (m7_ib(t) + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*(yv(t-1)/100));\n"
        "    end\n"
        "end\n"
        "dbase.AU_PI_US_GAP = dseries(pg, dbase.dates(1), 'AU_PI_US_GAP'); dbase.AU_PI_US = dseries(pg + port_f.au_piss_us, dbase.dates(1), 'AU_PI_US');\n"
        "dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n"
        "dbase.res_AU_PI_US_GAP = dseries(m7_rpi, dbase.dates(1), 'res_AU_PI_US_GAP'); dbase.res_AU_I_US = dseries(m7_riu, dbase.dates(1), 'res_AU_I_US');\n"
        "dbase.res_AU_USTP_GAP = dseries(m7_rtp, dbase.dates(1), 'res_AU_USTP_GAP');\n"
        "fprintf('financial ROW SP.M7: the US block on DATA -- residual mean/sd pi_us_gap %+.4f/%.4f i_us %+.4f/%.4f ustp %+.4f/%.4f\\n', ...\n"
        "        mean(m7_rpi(i0+1:end)), std(m7_rpi(i0+1:end)), mean(m7_riu(i0+1:end)), std(m7_riu(i0+1:end)), mean(m7_rtp), std(m7_rtp));\n")
rep(FN, "tpg = nan(nTh,1); lev = nan(nTh,1); coe = nan(nTh,1); nfa = nan(nTh,1);\n",
        "tpg = nan(nTh,1); lev = nan(nTh,1); coe = nan(nTh,1); nfa = nan(nTh,1);\n"
        "m7_rtpau = zeros(nTh,1);   % ROW SP.M7 (R303): AU_TP_GAP's residual on history\n")
rep(FN, "    tpg(t) = pval('au_rho_tp')*tpg(t-1) + pval('au_beta1_tp')*H.AU_Y_GAP(t-1) ...\n"
        "           + pval('au_beta2_tp')*H.AU_USTP_GAP(t);\n",
        "    % ⭐ ROW SP.M7 (register §1.-949, R303): no Australian term-premium data, so AU_TP_GAP is HELD at its steady state on history and its residual\n"
        "    % carries the law's drive (beta2_tp x the DATA US premium) -- the launch term premium stays 0. [superseded 2026-10-22, row SP.M7] the law's history.\n"
        "    m7_rtpau(t) = -(pval('au_rho_tp')*tpg(t-1) + pval('au_beta1_tp')*H.AU_Y_GAP(t-1) + pval('au_beta2_tp')*H.AU_USTP_GAP(t));\n"
        "    tpg(t) = 0;\n")
rep(FN, "dbase.res_AU_TP  = dseries(zeros(nTh,1), dbase.dates(1), 'res_AU_TP');\n",
        "dbase.res_AU_TP  = dseries(m7_rtpau, dbase.dates(1), 'res_AU_TP');   % ROW SP.M7 (R303): beta2_tp x the data US premium, with the sign that holds TP at 0\n")
rep(FN, "assert(h7_tp_std < 1e-12, ...\n",
        "% ROW SP.M7 (R303): the zero below now rests on R303 (TP held at its steady state, the drive in res_AU_TP), no longer on an all-zero AU_USTP_GAP.\n"
        "assert(h7_tp_std < 1e-12, ...\n")
if DRY: print('apply_SP_M7: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M7: edited', root / rel)
