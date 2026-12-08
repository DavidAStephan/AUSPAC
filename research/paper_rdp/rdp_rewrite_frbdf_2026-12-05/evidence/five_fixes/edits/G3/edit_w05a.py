import re
S = '/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/g3/'
R = '/Users/davidstephan/Documents/AUSPAC/documentation/rdp/'
W = open(S + 'HEAD_W05a_pac.tex').read()
D = open(S + 'HEAD_D05a_pac.tex').read()

def between(txt, a, b=None, incl_b=False):
    i = 0 if a is None else txt.index(a)
    # start at beginning of the line containing a
    i = txt.rfind('\n', 0, i) + 1 if a is not None else 0
    if b is None:
        return txt[i:]
    j = txt.index(b, i + 1)
    if not incl_b:
        j = txt.rfind('\n', 0, j) + 1
    return txt[i:j]

def sub(txt, old, new):
    assert old in txt, old[:70]
    return txt.replace(old, new, 1)

def resub(txt, pat, new):
    m = re.search(pat, txt, re.S)
    assert m, pat[:70]
    return txt[:m.start()] + new + txt[m.end():], m.group(0)

# ===================================================================== blocks of the HEAD body
opening = between(W, None, '%=======')
opening = sub(opening, 'or $1/100$, except where noted.',
              'or $1/100$, except where noted. In the coefficient tables the Basis column says whether a value is estimated, calibrated,\n'
              'imposed or carried over from the earlier version of the model; values carried over were not re-estimated and should be read as\n'
              'calibrated (Section~\\ref{sec:dd_overview_reference}).')

# ---------- 5.1
pq_all = between(W, '%=======\n\\subsection{The Non-mining Value-added Price}', '%=======\n\\subsection{Market Hours', None) if False else None
i0 = W.index('\\subsection{The Non-mining Value-added Price}'); i0 = W.rfind('%====', 0, i0)
i1 = W.index('\\subsection{Market Hours'); i1 = W.rfind('%====', 0, i1)
i2 = W.index('\\subsection{Household Consumption}'); i2 = W.rfind('%====', 0, i2)
PQ, HR, HH = W[i0:i1], W[i1:i2], W[i2:]

# economics
pq_head = between(PQ, None, 'The price level is not tied to a path')
pq_p2 = between(PQ, 'The price level is not tied to a path', 'Two features are specific to Australia')
pq_p2 = sub(pq_p2, 'The price level is not tied to a path. After a cost shock that reaches wages it drifts, as it does in FR-BDF. Inflation returns', 'Inflation returns')
two = between(PQ, 'Two features are specific to Australia', '\\paragraph{Target.}')
two, removed = resub(two, r'Two features are specific to Australia\..*?\nAnd the Australian evidence', 'The Australian evidence')
m = re.search(r'(% source: data/build_industry_deflators_q\.py[^\n]*)', removed)
src_comment = m.group(1)
pq_target = between(PQ, '\\paragraph{Target.}', 'The coefficients of equation~\\eqref{eq:dd_prices_hat} are carried over')
pq_gst = between(PQ, 'The coefficients of equation~\\eqref{eq:dd_prices_hat} are carried over', '\\paragraph{Short-run equation.}')
pq_gst, _ = resub(pq_gst, r'The coefficients of equation~\\eqref\{eq:dd_prices_hat\} are carried over.*?\(Appendix~\\ref\{app:detail_pq\}\)\.\n',
                  'We set the GST coefficient $a_{\\tau}$ to zero, because a value-added price at basic prices carries no GST.\n')
pq_sr = between(PQ, '\\paragraph{Short-run equation.}', '\\paragraph{Estimates.}')
pq_est_head = between(PQ, '\\paragraph{Estimates.}', 'We calibrate the error-correction speed $b_0$')
pq_prot = between(PQ, 'We calibrate the error-correction speed $b_0$', 'The momentum lag $b_1$ is estimated')
mom_comment = between(PQ, 'The momentum lag $b_1$ is estimated', 'The demand coefficient $\\beta_y$')
mom_comment = mom_comment.split('\n', 1)[1]            # the % line after the sentence
dem_block = between(PQ, 'The demand coefficient $\\beta_y$', '\\paragraph{Contributions over history.}')
# comments of the demand sentence (2 + referee fix lines) kept; the sentences after them go
dem_comments = '\n'.join(l for l in dem_block.split('\n') if l.startswith('%') and 'prices_block_report.txt:90-91' not in l)
rer_comment = [l for l in dem_block.split('\n') if 'prices_block_report.txt:90-91' in l][0]
pq_contrib = between(PQ, '\\paragraph{Contributions over history.}', '\\begin{figure}')
pq_fig = between(PQ, '\\begin{figure}', '\\paragraph{Caveats.}')

pq_new = (pq_head + pq_p2 + two + pq_target + pq_gst + pq_sr + pq_est_head + pq_prot +
          'The momentum lag $b_1$ is estimated, conditional on the calibrated speed.\n' + mom_comment +
          'The demand coefficient $\\beta_y$ is calibrated at FR-BDF\'s output-gap coefficient of $0.09$ \\citep[Table 4.4.3]{lemoine2019frbdf}, and we apply\n'
          'it to the share-weighted level demand gap (Section~\\ref{sec:conclusion_dd_fitness}).\n' + dem_comments + '\n' +
          'The quarterly price series is interpolated from annual current-price data, so the momentum lag is fitted in part to the persistence of\n'
          'the indicator that spreads the annual data over the quarters (Appendix~\\ref{app:detail_pq}).\n' + src_comment + '\n\n' +
          '\\paragraph{Contributions over history.}\n'
          'Figure~\\ref{fig:rw_contrib_pq} shows what the equation attributes each year\'s change in the VA price to. Momentum accounts for most of the\n'
          'year-to-year variation, and the expectation of target growth contributes a steady $0.8$ to $1.1$ percentage points a year. The\n'
          'residual has long swings, positive from 1999 to 2011, negative from 2012 to 2021 and positive again from 2022, which the equation does not\n'
          'explain (Appendix~\\ref{app:detail_pq}).\n' +
          [l for l in pq_contrib.split('\n') if l.startswith('%')][0] + '\n\n')

# ---------- 5.2
hr_head = between(HR, None, '\\paragraph{Target.}')
hr_target = between(HR, '\\paragraph{Target.}', 'The persistence $\\rho_n$ applies')
hr_pers = between(HR, 'The persistence $\\rho_n$ applies', 'The target thus responds to the output')
hr_resp = between(HR, 'The target thus responds to the output', 'We set the real-wage coefficient')
hr_rw = between(HR, 'We set the real-wage coefficient', 'The last term is perceived population growth')
hr_pop = between(HR, 'The last term is perceived population growth', '\\paragraph{Short-run equation.}')
hr_pop_new = ('The last term is perceived population growth $d^{pop}_t$, an AR(1) with persistence $0.56$ and a coefficient $a_{pop}$ of one\n'
              '(Appendix~\\ref{app:detail_l}).\n% model_facts au_l_dpop_rho = 0.5579\n\n')
hr_sr = between(HR, '\\paragraph{Short-run equation.}', 'The change in the level demand gap replaces')
hr_sr = sub(hr_sr, ',\nwhich the model-consistent form omits (Appendix~\\ref{app:detail_l}).', ' (Appendix~\\ref{app:detail_l}).')
hr_by = between(HR, 'The change in the level demand gap replaces', 'Hours per worker follow the current aggregate output gap')
by_first, by_rest = hr_by.split('The coefficient $b_y$ on the gap itself', 1)
by_rest = 'The coefficient $b_y$ on the gap itself' + by_rest
hr_hpw = between(HR, 'Hours per worker follow the current aggregate output gap', '\\paragraph{Estimates.}')
hr_est_head = between(HR, '\\paragraph{Estimates.}', 'No error-correction speed is identified')
hr_est_old = between(HR, 'No error-correction speed is identified', '\\paragraph{Contributions over history.}')
hr_contrib = between(HR, '\\paragraph{Contributions over history.}', '\\begin{figure}')
hr_fig = between(HR, '\\begin{figure}', '\\paragraph{Caveats.}')
hr_swing = between(HR, '\\paragraph{Caveats.}', None).split('\n', 1)[1]

hr_est_new = ('No error-correction speed is identified for this equation on Australian data: the unrestricted estimate on market hours is\n'
              '$0.16$ with a standard error of $0.10$, and we calibrate the speed at $0.30$, inside its 95 per cent interval\n'
              '(Appendix~\\ref{app:detail_l}).\n'
              '% employment_block_report.txt:51 (native 0.162838, s.e. 0.103316, t vs 0.5034 -3.30, T 121)\n'
              '% model_facts au_ecm_pac_l = 0.3\n\n')
hr_contrib_new = ('\\paragraph{Contributions over history.}\n'
                  'Figure~\\ref{fig:rw_contrib_l} shows the decomposition for market hours. The expectation term contributes between $\\tfrac{1}{2}$ and\n'
                  '$1\\tfrac{1}{4}$ percentage points in most years, and the error correction and the residual are large and tend to offset each other: in\n'
                  'the years when hours did not move towards the target at the calibrated speed, the equation does not explain the difference\n'
                  '(Appendix~\\ref{app:detail_l}).\n' +
                  [l for l in hr_contrib.split('\n') if l.startswith('%')][0] + '\n\n')
# rebuild target part with the 'persistence' sentences removed
pers_n, pers_sent = resub(hr_pers, r'The persistence \$\\rho_n\$ applies.*?plus those terms\.\n', '')
hr_new = (hr_head + hr_target + pers_n + hr_resp + hr_rw + hr_pop_new + hr_sr + by_first + hr_hpw + hr_est_head + hr_est_new + hr_contrib_new + hr_swing)

# ---------- 5.3
hh_head = between(HH, None, 'Several terms below are deviations')
hh_ref = ('Several terms below are deviations from a reference path, marked by the superscript $ref$, which equals the actual series over\n'
          'history and the baseline over the projection. Rent enters the equation at its trend (equation~\\eqref{eq:dd_households_c_total} in\n'
          'Appendix~\\ref{app:detail_c}).\n\n')
hh_target = between(HH, '\\paragraph{Target.}', 'The income anchor is the target\'s trend component')
hh_target = sub(hh_target, ' We take the five parts in turn.', '')
anchor_blk = between(HH, 'The income anchor is the target\'s trend component', 'Expected income $\\mathit{pv}^{yh}_t$')
anchor_blk, imp = resub(anchor_blk, r'The model\'s equation also has an import\ncounterpart of the trading gain\..*?\(Appendix~\\ref\{app:detail_c\}\)\.\n', 'XXIMP\n')
anchor_blk = sub(anchor_blk, 'XXIMP\n', '')
anchor_blk = anchor_blk.replace('(equation~\\eqref{eq:dd_households_c_ypot} in Appendix~\\ref{app:detail_c})', '(equation~\\eqref{eq:dd_households_c_ypot} below)')
anchor_blk = anchor_blk.replace('so equation~\\eqref{eq:dd_households_c_anchor} omits it (Appendix~\\ref{app:detail_c})', 'XX')
hh_pv_all = between(HH, 'Expected income $\\mathit{pv}^{yh}_t$', 'The real-rate term is the cash-rate gap')
hh_pv, without = resub(hh_pv_all, r'Without \$P_t\$ the backward-looking present value.*?\n(?=% -0\.358667)', 'XXW\n')
hh_pv = sub(hh_pv, 'XXW\n', '')
# remaining comments after 'Without' (two lines) go with the moved sentence
tail_comments = between(hh_pv, '% -0.358667', None)
hh_pv = hh_pv[:hh_pv.index('% -0.358667')]
hh_rate = between(HH, 'The real-rate term is the cash-rate gap', 'Wealth enters through the three stocks')
hh_rate = sub(hh_rate, 'The rate weight is calibrated to FR-BDF\'s. Expected inflation', 'Expected inflation')
hh_wealth = between(HH, 'Wealth enters through the three stocks', '\\paragraph{Short-run equation.}')
hh_sr1 = between(HH, '\\paragraph{Short-run equation.}', 'The income term also carries weights')
hh_sr2 = between(HH, 'Two short-run terms are active', '\\paragraph{Estimates.}')
hh_sr2_first = hh_sr2.split('Three\ncash-flow terms')[0].rstrip() + '\n\n'
hh_est_head = between(HH, '\\paragraph{Estimates.}', 'Most of the equation is calibrated')
hh_contrib = between(HH, '\\paragraph{Contributions over history.}', '\\begin{figure}')
hh_fig = between(HH, '\\begin{figure}', '\\paragraph{Caveats.}')
hh_cav = between(HH, '\\paragraph{Caveats.}', None).split('\n', 1)[1]

hh_est_new = (
    'We calibrate the error-correction speed at $0.12$, the FR-BDF value; Australian estimates lie between $0.04$ and $0.14$ in every\n'
    'specification we tried (Appendix~\\ref{app:detail_c}).\n'
    '% model_facts au_ecm_pac_consumption = 0.12; --prod b0_c = 0.2006\n'
    '% DISCLOSURES.txt:40 (item 37); the block report prints no NLS for this equation (consumption_block_report.txt:22-23)\n'
    'The momentum lag is $0.01$, so the dynamics of consumption are set almost entirely by the speed and the expectation terms.\n'
    '% model_facts au_hh_cor_pac_L1 = 0.01\n'
    'We calibrate the real-rate weight to FR-BDF\'s, the wealth and external propensities as described above and the output-gap coefficient,\n'
    'and we set the coefficients on debt service, deposit income and transfers to zero, because none is significant with the expected sign\n'
    '(Section~\\ref{sec:conclusion_dd_fitness}). Appendix~\\ref{app:detail_prop_sens} reports the model\'s responses with the real-rate\n'
    'weight halved and doubled.\n'
    '% model_facts au_c_dsr = au_c_dep = au_c_trwb = 0\n'
    '% DISCLOSURES.txt:88 (item 82(d): +0.0040 t 1.04, -0.0018 t -0.23); close_out_2026-11-13/evidence/a3/hh/stage2/HH_SR_T0.txt:29 (dTR(-1) -0.02229, t -2.88; t against +0.03094 -6.88)\n'
    '% the half/double variants: DISCLOSURES.txt:35 (item 32), on an earlier record; their placement in Section 7 is for the Section 7 drafter.\n'
    'The stock, permanent-income and external terms of the target move little in history and cannot be tested on it, because they are deviations\n'
    'from reference paths and their propensities are calibrated. The historical fit includes the trading-gain term at a weight of one, but it\n'
    'does not test the budget channel through which a simulated commodity windfall reaches households.\n\n')
hh_contrib_new = ('\\paragraph{Contributions over history.}\n'
                  'Figure~\\ref{fig:rw_contrib_c} shows the decomposition for consumption. The expectation terms contribute between $1.7$ and $2.1$\n'
                  'percentage points in all but four years, and the error correction has a long swing. From 2012 to 2018 the residual is positive by\n'
                  '$1\\tfrac{1}{2}$ to $3\\tfrac{1}{2}$ percentage points a year, so the equation does not explain why consumption stayed above the target\n'
                  'for most of that decade (Appendix~\\ref{app:detail_c}).\n' +
                  [l for l in hh_contrib.split('\n') if l.startswith('%')][0] + '\n')

hh_new = (hh_head + hh_ref + hh_target +
          'The income anchor is the target\'s trend component: household potential income raised to an elasticity of one, plus the public share of the\n'
          'real trading gain from commodity prices, through which a commodity windfall reaches households once, through the budget\n'
          '(equation~\\eqref{eq:dd_households_c_anchor} in Appendix~\\ref{app:detail_c}).\n\n' +
          hh_pv + hh_rate + hh_wealth + hh_sr1 + hh_sr2_first + hh_est_head + hh_est_new + hh_contrib_new)

W_new = opening + pq_new + hr_new + hh_new

# ===================================================================== D05a
def insert_before(txt, marker, block):
    i = txt.index(marker)
    return txt[:i] + block + txt[i:]

# --- price: dynamic contributions (the full original text) + figure
pq_dyn_text = pq_contrib.split('\n', 1)[1]
D = insert_before(D, '\\subsection{Market Hours: Labour Demand}',
                  '\\paragraph{Dynamic Contributions.}\n' + pq_dyn_text.rstrip('\n') + '\n\n' + pq_fig.rstrip('\n') + '\n\n\\FloatBarrier\n\n')
# comment moved with the sentence about the exchange-rate and user-cost coefficients
D = sub(D, 'The user-cost coefficient $\\gamma_{uck}$ is the earlier long-run user-cost pass-through, $0.1878$, divided by 100, which converts a\nrate in per cent to a log-fraction price change. % prices_block_report.txt:90; reference gamma_uck_nm = 0.1878 (au_pac.mod:1114)',
        'The user-cost coefficient $\\gamma_{uck}$ is the earlier long-run user-cost pass-through, $0.1878$, divided by 100, which converts a\nrate in per cent to a log-fraction price change. % prices_block_report.txt:90; reference gamma_uck_nm = 0.1878 (au_pac.mod:1114)\n' + rer_comment)

# --- hours
D = sub(D, '\\paragraph{Hours per worker.}',
        '\\paragraph{The stationary component.}\n' + pers_sent.replace('\n', '\n') + '\n\\paragraph{Hours per worker.}')
roots_old = between(hr_est_old, 'With a lag near', 'We hold $b_q$')
by_txt = by_rest
D = sub(D, 'The model also converges at the earlier speed.',
        'The earlier version\'s $0.50$ was estimated for non-mining employment.\nThe model also converges at the earlier speed.')
D = sub(D, '\\paragraph{Hours per worker.}',
        '\\paragraph{The level demand gap in the short-run equation.}\n' + by_txt.rstrip('\n') + '\n\n' + '\\paragraph{Roots.}\n' + roots_old.rstrip('\n') + '\n\n\\paragraph{Hours per worker.}')
D = insert_before(D, '\\subsection{Household Consumption}',
                  '\\paragraph{Dynamic Contributions.}\n' + hr_contrib.split('\n', 1)[1].rstrip('\n') + '\n\n' + hr_fig.rstrip('\n') + '\n\n\\FloatBarrier\n\n')

# --- consumption: anchor block, the sentence on P_t, speed, external overlap, contributions
D = sub(D, '\\paragraph{Household potential income and the trading gain.}\n',
        '\\paragraph{Household potential income and the trading gain.}\n' + anchor_blk.rstrip('\n') + '\n\n')
wsent = without.replace('XXW\n','').rstrip('\n').replace(' (Appendix~\\ref{app:detail_c})','')
D = sub(D, 'of an income ratio known\nwith a lag of one quarter.\n', 'of an income ratio known\nwith a lag of one quarter.\n' + wsent + '\n' + tail_comments.rstrip('\n') + '\n')
D = sub(D, '\\paragraph{The external position.}\n',
        '\\paragraph{The external position.}\n')
D = sub(D, 'We move the error-correction speed alone to $0.12$, and the momentum lag stays at the value of the earlier version of the model.',
        'We move the error-correction speed alone to $0.12$, in place of the $0.20$ of the earlier version of the model, and the momentum lag stays at the\nvalue of the earlier version. Australian estimates reject $0.20$ in all but one specification.')
ext_overlap = hh_cav.split('The external term applies', 1)[1]
ext_overlap = 'The external term applies' + ext_overlap
D = sub(D, 'The net foreign asset stock is Australia\'s published net foreign asset position in per cent of quarterly GDP, measured from its\nsample mean.',
        ext_overlap.rstrip('\n') + '\nThe net foreign asset stock is Australia\'s published net foreign asset position in per cent of quarterly GDP, measured from its\nsample mean.')
D = D.rstrip('\n') + '\n\n\\paragraph{Dynamic Contributions.}\n' + hh_contrib.split('\n', 1)[1].rstrip('\n') + '\n\n' + hh_fig.rstrip('\n') + '\n\n\\FloatBarrier\n'

# store the pieces needed for the P_t sentence
open(S + 'without.txt', 'w').write(without + '\n====\n' + tail_comments)
open(R + 'sections_rw/W05a_pac.tex', 'w').write(W_new)
open(R + 'appendix/detail/D05a_pac.tex', 'w').write(D)
print('ok')
