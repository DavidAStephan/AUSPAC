import re, sys
S = '/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/g3/'
R = '/Users/davidstephan/Documents/AUSPAC/documentation/rdp/'
W = open(S + 'HEAD_W04_supply.tex').read().split('\n')
D = open(S + 'HEAD_D04_supply.tex').read()

def L(a, b):
    return '\n'.join(W[a - 1:b])

def sub(txt, old, new, count=1):
    assert old in txt, old[:60]
    return txt.replace(old, new, count)

# ---------------------------------------------------------------- D04 additions
# (a) the industries
ind = L(69, 71) + '\n'
mining41 = L(80, 84).replace('\\paragraph{Mining.} ', '')
nm41 = L(86, 90).replace('\\paragraph{The non-mining market sector.} ', '')
oth41 = L(92, 96).replace('\\paragraph{The other industries.} ', '')
d_ind = ('\\paragraph{The industries.}\n' + ind + '\n' + mining41 + '\n\n' + nm41 + '\n\n' + oth41 + '\n\n')
D = sub(D, '\\subsection{Normalisation of the Production Function}', d_ind + '\\subsection{Normalisation of the Production Function}')

# (i) gaps since 1997 (sentences moved from the body, with the comment)
gaps = ('\\paragraph{The gaps since 1997.} Potential output grows by between $2\\tfrac12$ and $3\\tfrac14$ per cent a year from 2003 to 2014. '
        'Outside 2020--22 the output gap stays within 2 per cent of zero. It reaches about 1.9 per cent in the September quarter 2007 and closes by the\n'
        'end of 2008, while the unemployment gap rises from $-1.4$ percentage points in early 2008 to 0.3 percentage points in mid\n'
        '2009. The largest gap is in the June quarter 2020, at about $-3.7$ per cent, with unemployment about 2 percentage points\n'
        'above the NAIRU, and the gap peaks again at about 2.3 per cent in mid 2022.\n' + L(368, 374) + '\n\n')
D = sub(D, '\\subsection{Normalisation of the Production Function}', gaps + '\\subsection{Normalisation of the Production Function}')

# (b) mining and (c) dwellings/agriculture, at the start of 'Capital Stocks and Mining Capacity'
mining = L(201, 223)
mining = sub(mining, '\\paragraph{Mining output.} Mining value added', '\\paragraph{Mining output.} Mining value added')
mining = re.sub(r' All the coefficients of equations~\\eqref\{eq:dd_supply_mining\} and~\\eqref\{eq:dd_supply_qmgap\} are\ncarried over from the earlier version of the model \(Appendix~\\ref\{app:reference\}, Appendix~\\ref\{app:detail_supply_mining\}\)\.', '', mining)
assert 'carried over from the earlier' not in mining
dwag = L(225, 241)
dwag = sub(dwag, ' These\nthree coefficients are carried over from the earlier version of the model.', '')
D = sub(D, '\\label{app:detail_supply_mining}\n', '\\label{app:detail_supply_mining}\n\n' + mining + '\n\n' + dwag + '\n')

# (d) the non-mining market sector's potential
mkt = (L(255, 257) + '\n' + L(258, 268) +
       '\nThe market sector\'s effective labour $\\ell^{mkt}_t$ and the world-demand term are described below. The level demand gap\n'
       '$\\gap{y}^{\\secnm,dem}_t$ is scaled by the sector\'s fixed share of gross value added, $w^{QN}_\\secnm = 0.583$.\n' + L(280, 280) + '\n')
D = sub(D, '\\label{app:detail_supply_market}\n', '\\label{app:detail_supply_market}\n\n' + mkt + '\n')

# (h) the demand-growth filter, after 'The share weight'
filt = ('\\paragraph{The demand-growth filter.} The filter $\\gap{y}^{\\secnm}_t$ of Section~\\ref{sec:rw_supply_potential} follows\n' +
        L(385, 406) + '\n' + L(407, 413).replace('$\\varepsilon^{q}_t$ is a demand shock. Because the filter cumulates growth and decays, it returns to zero once demand grows at', '$\\varepsilon^{q}_t$ is a demand shock.\nXXCUT') .split('XXCUT')[0].rstrip() + '\n' + L(417, 419) + '\n\n')
assert 'Because the filter' not in filt
D = sub(D, '\\subsection{The NAIRU and the Labour Trends}', filt + '\\subsection{The NAIRU and the Labour Trends}')

# (f) NAIRU equation moved here; revision of the industry gaps
nairu = ('The NAIRU is the sum of a trend and a stationary gap:\n' + L(302, 307) +
         '\nwhere $\\trend{u}_t$ is the two-sided Hodrick--Prescott trend of the unemployment rate and $\\tilde u^*_t$ is an autoregressive process with\n'
         '$\\rho_{u^*} = 0.97$ that is zero over history. The NAIRU in AUSPAC is therefore a statistical trend of the unemployment rate.\n\n')
D = sub(D, '\\label{app:detail_supply_nairu}\n\n', '\\label{app:detail_supply_nairu}\n\n' + nairu)
D = sub(D, 'if unemployment stayed at its latest rate', 'if unemployment stayed at its latest rate') if 'if unemployment stayed' in D else D
D = sub(D, 'would rise by\n0.08 points.\n', 'would rise by\n0.08 points. We have not measured how much the industry gaps are revised with the NAIRU.\n')

# (g) employment by industry
emp = ('\\paragraph{Employment by industry.} Employment in mining, the non-market sector and agriculture is a fixed share of trend\n'
       'employment, averaged over four quarters and adjusted for the industry\'s output per unit of effective labour:\n' + L(323, 330) +
       '\nTotal employment $N_t$ is the exact sum of the four industries. In equation~\\eqref{eq:dd_supply_emp} the intensity term for mining is')
D = sub(D, '\\paragraph{Employment by industry.} In equation~\\eqref{eq:dd_supply_emp} the intensity term for mining is', emp)

# (e) belief VAR response of the non-market gap
D = sub(D, 'of the model ($\\beta_{nmk,us} = 0.08$).\n',
        'of the model ($\\beta_{nmk,us} = 0.08$). The belief VAR\'s perceived equation for the non-market gap keeps the earlier version\'s positive\n'
        'response of $0.12$ (Table~\\ref{tab:rw_core_est}), a value that the estimate for the model\'s own equation rejects.\n' + L(249, 253) + '\n')

# (j) the wedge, and a sentence on nominal paths; new coefficient subsection with the table
wedge = ('\\paragraph{The wedge.} The partition closes through the wedge between expenditure GDP and the sum of the industries\' value added,\n' +
         L(446, 453) + '\n\n')
D = sub(D, '\\subsection{Nominal Value Added and the Income Account}', wedge + '\\subsection{Nominal Value Added and the Income Account}')
D = sub(D, 'and we have not measured the historical difference between the two.\n',
        'and we have not measured the historical difference between the two. Nominal paths beyond about ten years are outside the model\'s intended use.\n')

params = ('\\subsection{The Supply Coefficients}\n\\label{app:detail_supply_params}\n\n'
          'The Basis column of Table~\\ref{tab:rw_supply_params} says whether a coefficient is estimated, calibrated, imposed, carried over from the\n'
          'earlier version of the model or a normalisation; a coefficient carried over was not re-estimated on the present data and should be read as\n'
          'calibrated (Section~\\ref{sec:dd_overview_reference}).\n\n' + L(523, 526) + '\n\n\\FloatBarrier\n\n')
D = sub(D, '\\subsection{Relation to the Earlier Version of the Model}', params + '\\subsection{Relation to the Earlier Version of the Model}')

# ---------------------------------------------------------------- W04 body
new = []
def add(s): new.append(s)

add(L(1, 29))
# roadmap
add('''The supply side also provides the anchors that the behavioural equations of Sections~\\ref{sec:rw_pac} and~\\ref{sec:rw_other}
use. Potential output defines the output gap and the long-run levels of the demand components, and trend employment and the
NAIRU anchor the labour market. As in FR-BDF, potential output is a constant-elasticity-of-substitution (CES) production
function, here in the total capital stock and trend effective labour. Capital accumulates the model's own investment, so
potential output is endogenous. The labour trends are exogenous inputs built from the data and projected in the baseline. The
supply side has no expectation term, so its equations are the same in the three expectation regimes.
''' + L(38, 38) + '''

Section~\\ref{sec:rw_supply_partition} describes the five industries. The sections that follow set out the technology and capital
(Section~\\ref{sec:rw_supply_tech}), trend labour input (Section~\\ref{sec:rw_supply_labour}), potential output and the gaps
(Section~\\ref{sec:rw_supply_potential}), the balanced-growth path (Section~\\ref{sec:rw_supply_bgp}) and the coefficients
(Section~\\ref{sec:rw_supply_prov}). Most supply coefficients keep the values they had in the earlier version of the model
(Section~\\ref{sec:dd_overview_reference}). They were not re-estimated on the present data, so they should be read as calibrated;
Table~\\ref{tab:rw_supply_params} marks them in its Basis column. Appendix~\\ref{app:detail_supply_notation} lists the notation.
''')

# 4.1
add(L(44, 48))
add('''Australia is a net commodity exporter, and its mining industry is largely foreign-owned, capital-intensive, insensitive to
domestic interest rates and a price-taker on world markets. Mining output depends on capacity that was put in place by
investment decisions taken years earlier, and those decisions follow commodity prices. A single production function would
average this behaviour into an aggregate that responds to domestic demand and domestic interest rates. The industry's weight
also depends on how it is measured (Figure~\\ref{fig:rw_industry}). Mining produces around 11 per cent of value added but more
than half of export volumes, its share of business investment has ranged from about a fifth to nearly half, and it employs
about 1.5 per cent of the workforce.''')
add(L(57, 60))
add('''The model therefore partitions real gross value added into the five industries of Table~\\ref{tab:rw_partition}. The non-mining
market sector is the largest, with 58 per cent of gross value added, followed by the non-market sector (18 per cent), mining
(12 per cent), ownership of dwellings (9 per cent) and agriculture (2 per cent). These shares are the model's fixed weights, and
they differ slightly from the latest data shares in Figure~\\ref{fig:rw_industry}: mining is 11.3 per cent of the five
industries' value added in the June quarter 2026, and 10.6 per cent of GDP at the start of the baseline projection
(Section~\\ref{sec:rw_supply_bgp}).''')
add(L(67, 68))
add(L(73, 73))
add('')
add(L(75, 78))
add('''
Mining output is determined by supply, through capacity built up by investment with time-to-build lags
(Section~\\ref{sec:rw_pac_m}). Non-mining market value added is the residual, and its distance from its own potential is the
level demand gap that drives market hours and enters the value-added price, imports and business investment
(Section~\\ref{sec:rw_pac}). Dwelling services follow the dwelling stock, farm output follows the weather and non-market output
follows government spending (Appendix~\\ref{app:detail_supply_notation}).

These five outputs are tied to expenditure GDP by an identity. Let $Q^j_t$ be the value added of industry $j$ in billions of
chain-volume dollars, with $j$ one of mining ($\\secm$), non-mining market ($\\secnm$), non-market ($\\secnmk$), dwellings
($\\secdw$) and agriculture ($\\secag$). Then''')
add(L(101, 107))
add('''where $Y_t$ is expenditure GDP, $TLS_t$ is taxes less subsidies on products (Appendix~\\ref{app:detail_supply_inv}) and
$SD_t$ is the statistical discrepancy, which is data over history and zero in every projection. Production and expenditure GDP
therefore agree exactly in real terms in any simulation. Over history the market series also absorbs the non-additivity of
chain-volume aggregates, whose size we have not measured (Section~\\ref{sec:conclusion_dd_fitness}). The identity does not by
itself carry supply-determined output into GDP: with expenditure unchanged, more mining output would lower market value added one
for one. Mining output reaches expenditure GDP through resource exports and through a mining inventory buffer, mining output
less its domestic and export uses (Appendix~\\ref{app:detail_supply_inv}). Figure~\\ref{fig:rw_schematic} shows where these links
sit in the model as a whole. Employment and nominal value added follow the same partition, with the market sector again the
residual (Sections~\\ref{sec:rw_supply_labour} and~\\ref{sec:rw_supply_potential}).
''')

# 4.2
add(L(117, 120))
add(L(121, 125))
add(L(126, 132))
add(L(133, 137))
add('''The function is normalised so that capital equals effective labour in a base quarter, where $\\alpha$ is the output elasticity of
capital. The constant $\\gamma_\\ell$ sets the level, and the historical output gap is equation~\\eqref{eq:dd_supply_ces} evaluated on
the historical capital stock and trend effective labour, with no filtering (Appendix~\\ref{app:detail_supply_ces}).''')
add(L(142, 143))
add('''
The model applies the non-mining market sector's parameters to total capital, which includes mining and dwelling capital, so that
a dollar of capital of any kind has the same marginal effect on aggregate potential. We have not established how sensitive the
aggregate output gap and the responses to commodity and housing shocks are to this restriction
(Section~\\ref{sec:conclusion_dd_fitness}).
''')
add(L(150, 158))
add('')
add(L(160, 173))
add(L(174, 175))
add('$e^{g^{sc}_t}$ of equation~\\eqref{eq:dd_supply_gsc}. Depreciation is 1.3 per cent a quarter for business capital and 0.7 per\ncent for dwellings.')
add(L(178, 180))
add(L(181, 197))
add('''The linearisation fixes the coefficient on investment growth at its balanced-growth value, and we have not measured the resulting
error in the response of mining capacity in a projection (Appendix~\\ref{app:detail_supply_mining}).

\\paragraph{Mining output.} Mining value added is capacity plus a utilisation gap (equations~\\eqref{eq:dd_supply_mining} and
\\eqref{eq:dd_supply_qmgap} in Appendix~\\ref{app:detail_supply_mining}). Capacity cumulates lagged mining capital growth through a
time-to-build distribution with a mean lag of about two years. Utilisation responds to world activity, measured by the lagged US
output gap, but not to the commodity price, so a China-specific slowdown does not move it directly. This limits what the model can
say about the near-term response of mining volumes to such a shock.

\\paragraph{Ownership of dwellings and agriculture.} Dwelling services are produced by the dwelling stock alone, which we impose
($\\kappa_{qh} = 1$), and farm output by effective labour, each with a persistent stationary gap (equation~\\eqref{eq:dd_supply_dwag} in
Appendix~\\ref{app:detail_supply_mining}).

\\paragraph{The non-market sector.} Non-market output is its potential plus a demand gap, and both belong to the fiscal block
(Section~\\ref{sec:rw_other_fiscal}). We estimate the response of its stationary gap to the level demand gap on Australian data and
find it negative, whereas the belief VAR keeps the earlier version's positive $0.12$ (Table~\\ref{tab:rw_core_est} in
Appendix~\\ref{app:detail}).

\\paragraph{The non-mining market sector.} Non-mining market value added is the residual of equation~\\eqref{eq:dd_overview_qnm}. Its
potential is the CES function evaluated on the non-mining business stock and the market sector's share of effective labour, plus a
term in world demand (equation~\\eqref{eq:dd_supply_qnnm} in Appendix~\\ref{app:detail_supply_market}). Labour drawn into the other
industries by a shock lowers market potential, even when the new workers come from cyclical unemployment.
''')

# 4.3
add(L(282, 299))
add('''
\\paragraph{The NAIRU.} The NAIRU is a two-sided Hodrick--Prescott trend of the unemployment rate plus a stationary gap that is zero
over history (equation~\\eqref{eq:dd_supply_nairu} in Appendix~\\ref{app:detail_supply_nairu}). It is therefore a statistical
estimate and is revised as new data arrive, so the latest NAIRU, 4.2 per cent, should be read as uncertain by several tenths of a
point (Section~\\ref{sec:conclusion_dd_fitness}).

\\paragraph{Employment by industry.} Employment in mining, the non-market sector and agriculture is a fixed share of trend employment,
adjusted for the industry's output per unit of effective labour, and market employment is total market hours, a PAC equation
(Section~\\ref{sec:rw_pac_l}), divided by hours per worker (equation~\\eqref{eq:dd_supply_emp} in
Appendix~\\ref{app:detail_supply_nairu}).
''')

# 4.4
add(L(339, 356))
add('''
Figure~\\ref{fig:rw_supply_gap} shows potential output growth and the two gaps since 1997. Potential output grows by about
4 per cent a year until 2002 and by a little over 2 per cent in the five years before the pandemic. Its growth falls to about
$-2$ per cent in mid 2020 and jumps to about 6 per cent in mid 2021, because the trends in labour input and efficiency carry
level shifts for the pandemic quarters. These shifts are imposed, so potential output and the gaps in 2020--22 carry no
information. At the end of the sample, in the June quarter 2026, output is about 1.3 per cent below potential and unemployment is
about 0.3 percentage points above the NAIRU. Appendix~\\ref{app:detail_supply_notation} describes the gaps in earlier episodes.''')
add(L(368, 374))
add('')
add(L(376, 376))
add('''
\\paragraph{Two measures of demand pressure.}
Two measures of demand pressure in the non-mining market sector enter the behavioural equations, and we give them distinct names.
The \\emph{level demand gap} $\\gap{y}^{\\secnm,dem}_t$ of equation~\\eqref{eq:dd_supply_ynmdem} is the distance of market value added
from its own potential, scaled by the sector's value-added weight. The value-added price and market-hours equations, the import
target, the stationary component of the business-investment target and the dwelling and non-market gaps use it. The
\\emph{demand-growth filter} $\\gap{y}^{\\secnm}_t$ of equation~\\eqref{eq:rw_supply_filter} cumulates the growth of demand in excess
of trend and keeps 0.3 of its own value from one quarter to the next. Because the filter decays, it returns to zero once demand
grows at trend again, even while output is still away from potential. The level demand gap does not. The expectation terms of the
PAC equations and the stationary components of the value-added price and dwelling-investment targets use the filter
(Section~\\ref{sec:rw_pac}), which also has a perceived counterpart in the belief VAR. Both equations are in
Appendix~\\ref{app:detail_supply_market}.
''')
add(L(421, 426))
add(L(427, 427))
add('''in percentage points. Employment below trend raises unemployment, less the part of the shortfall that leaves the labour force.
Participation responds to lagged slack as a discouraged-worker effect (equation~\\eqref{eq:dd_supply_lfp} in
Appendix~\\ref{app:detail_supply_nairu}), with calibrated coefficients because the Australian participation cycle is weak in the
sample.''')
add(L(432, 432))
add('''The unemployment gap enters the wage equation, the policy rule, the value-added price, household transfers, participation and the
belief VAR, so a NAIRU shock is transmitted both through potential output and through the gap.''')
add(L(435, 435))
add('''
\\paragraph{Aggregation.} Expenditure GDP $Y_t$ is the sum of the expenditure components, and the five industries' value added plus
net taxes on products and the statistical discrepancy equal it exactly (equations~\\eqref{eq:rw_supply_yer} and
\\eqref{eq:dd_supply_wedge} in Appendix~\\ref{app:detail_supply_inv}). Nominal value added is built in the same way, each industry at
its own price index, with nominal market value added the residual of nominal GDP, so the income account holds by construction
(Appendix~\\ref{app:detail_supply_nominal}). Nominal GDP is not benchmarked to the ABS current-price aggregate, and we have not
measured the historical difference between the two.
''')
add(L(442, 443))
add(L(459, 460))
add('')

# 4.5
add(L(462, 481))
add('''Because the production function~\\eqref{eq:dd_supply_ces} has constant returns, potential output grows at $g$ once the capital
stocks do. In a 200-quarter baseline projection the industries stay close to this path: over the last 40 quarters GDP grows at 0.55
per cent a quarter and the industries at between 0.54 and 0.56 per cent. The shares are not constant, however. Over the 200
quarters the dwelling share of real GDP falls from 8.6 to 7.8 per cent and the mining share from 10.6 to 9.3 per cent, while the
non-mining market share rises from 54.4 to 56.4 per cent (Appendix~\\ref{app:detail_supply_bgp}).''')
add(L(489, 491))
add('''Both falls come from the capital stocks. Mining capacity falls relative to trend over the first 100 quarters, which we attribute
to the shortfall of mining investment discussed in Section~\\ref{sec:rw_pac_m} but have not decomposed
(Section~\\ref{sec:conclusion_dd_fitness}). Dwelling investment stays below the rate that trend growth plus depreciation requires,
so the dwelling stock grows a little more slowly than GDP.''')
add(L(495, 498))
add('''Section~\\ref{sec:rw_prop_lr} reports the convergence of the baseline to this path (Figure~\\ref{fig:rw_baseline}) and the
model's long-run neutrality.
''')

# 4.6
add(L(505, 507))
add('''
Table~\\ref{tab:rw_supply_params} in Appendix~\\ref{app:detail_supply_params} lists the coefficients of the supply side and where each
comes from. None of the coefficients of potential output itself is estimated on Australian data. Three coefficients are estimated:
the persistence of the non-market gap and its response to the level demand gap, by ordinary least squares on 126 quarters from the
March quarter 1995 to the June quarter 2026, and the smoothing of non-market employment $\\rho_{gn}$, chosen by least squares on a
grid. The balanced-growth rate is derived from an imposed efficiency assumption and labour-supply growth in the data. One
coefficient is calibrated, the run-down rate of the in-transit farm stock, which the data do not identify. The values also embody
three theory restrictions: constant returns in mining capacity ($\\chi_\\secm = 1-\\kappa^{qk}_\\secm$), labour-augmenting technology,
and dwelling services produced by capital alone ($\\kappa_{qh} = 1$). The normalisation constants $\\gamma_\\ell$ and $k_0$ and the
industry employment shares are recomputed from the data at each data vintage. Appendix~\\ref{app:detail_supply_coef} reports the
estimation.
''')
add(L(520, 521))
add('')
add('\\FloatBarrier')
add('')

open(R + 'sections_rw/W04_supply.tex', 'w').write('\n'.join(new))
open(R + 'appendix/detail/D04_supply.tex', 'w').write(D)
print('done')
