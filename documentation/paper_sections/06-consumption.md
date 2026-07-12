## 6. Household consumption, income, and wealth

Real private consumption is the dominant private-demand channel feeding the AU-PAC output
gap, and the block that this draft has restructured most heavily. The pre-2026 specification
anchored consumption to a single permanent-income state and routed any wealth effect through
a short-run term; the rebuild instead places **wealth and the three household income sources
in the I(1) cointegrating *target***, the ECB-MC `DE_HH_OCOR` form, so that wealth now
carries a genuine long-run marginal propensity to consume (MPC) for the first time, while the
short-run polynomial-adjustment-cost (PAC) equation carries three hand-to-mouth income legs.
Consumption is one of the two surviving "discounting" PAC blocks (the other is housing
investment, §8): the level $\ln C$ error-corrects toward an I(1) OCOR target, with a forward
PAC expectation term and a growth-neutrality correction.

This chapter follows the block's own logic. §6.1 gives the wealth-anchored OCOR target
$\hat c$; §6.2 the short-run PAC level equation and its three hand-to-mouth legs (and the two
demoted/retired short-run terms); §6.3 the permanent-income block; §6.4 the three estimated
income-source gap processes; §6.5 the composite net-equity wealth gap and the
stock-flow-consistent (SFC) saving$\to$wealth loop; §6.6 the terms-of-trade income channel;
§6.7 the signature wealth$\to$consumption impulse responses. Throughout, the model objects
are named, not numbered to source lines, and every coefficient is flagged
**E**stimated / **I**mposed-theory / **C**alibrated.

### 6.1 The wealth-anchored OCOR cointegrating target

Desired consumption $\hat c_t$ is the I(1) cointegrating object the level $\ln C$
error-corrects toward. It is an AR(1) in permanent income (the aggregate potential-output
cycle gap, net of the own-production-G slice), the user-cost real-rate pair, the
disposable-income ratio and the PAYG tax wedge, **plus the new wealth and income-source
legs**:

$$\hat c_t = \rho^{c}_{aux}\hat c_{t-1} + a_{c,y}\big(\ln Q^{N}_{cyc,t-1}-\ln Q^{N}_{g,t-1}-\phi_{fo}w^{QN}_{m}\ln Q^{N}_{m,cyc,t-1}\big) + a_{c,i}\tfrac{\tilde\imath_{t-1}}{100} + a_{c,\pi}\tfrac{\tilde\pi^{au}_{t-1}}{100} + a_{c,u}\tilde u_{t-1} + a_{c,yh}\widehat{yh}_{t-1} + a_{c,PAYG}\tau^{PAYG}_{gap,t-1} \tag{6.1}$$
$$\qquad + \underbrace{a_{c,w}\,wealth^{gap}_{t-1} + \beta_{cl}\widehat{wt}^{H}_{t-1} + \beta_{ct}\widehat{tr}^{H}_{t-1} + \beta_{cp}\widehat{prop}^{H}_{t-1}}_{\text{ECB-MC OCOR wealth + income legs}} + \varepsilon^{var\_c}_t.$$

Here $\tilde\imath$ and $\tilde\pi^{au}$ are the policy-rate and inflation gaps (in percent,
deflated to fractions by $/100$); they enter as the user-cost real-rate pair
$a_{c,i}=-a_{c,\pi}=-0.48$. The income base is the aggregate potential-output cycle gap of the
five-way GVA partition, net of two slices: the own-production government slice
$\ln Q^{N}_{g}$ (a balanced-budget stand-in) and the **foreign-owned mining slice**
$\phi_{fo}w^{QN}_{m}\ln Q^{N}_{m,cyc}$, with $\phi_{fo}=0.70$ the foreign-ownership share of
mining equity and $w^{QN}_{m}=0.118$ mining's GVA weight. The mining netting is a GDP$\ne$GNI
correction: a mining cycle that accrues to foreign owners is not domestic permanent income, so
it is stripped from the consumption anchor (the same foreign-ownership mute that makes the
terms-of-trade channel of §6.6 tiny). $\widehat{yh}$ is the disposable-income ratio gap of
§6.3; $wealth^{gap}$ the composite net-worth gap of §6.5; and
$\widehat{wt}^{H},\widehat{tr}^{H},\widehat{prop}^{H}$ the labour/transfer/property income
gaps of §6.4.

**Additive gap form (not the ECB normalisation).** The wealth and income legs are entered in
*additive gap-space form*, not the ECB-MC degree-1 $(\text{income}-\text{wealth})$
normalisation. In AU-PAC every term is already a detrended, steady-state-zero deviation, so
the ECB subtraction is unnecessary and would entangle the wealth sign: a net loading
$a_{c,w}-\sum\beta<0$ would flip the wealth$\to$target response negative. The additive form
gives wealth a clean positive loading with an **effective long-run cointegrating MPC of
$a_{c,w}/(1-\rho^{c}_{aux})=0.05/0.419\approx 0.12$** — the first time wealth carries a
genuine LR cointegrating MPC in AU-PAC.

The permanent-income elasticity $a_{c,y}$ and the disposable-income leg $a_{c,yh}$ are both
set to the **unit value $1-\rho^{c}_{aux}=0.419$**, imposing the FR-BDF/ECB unit
permanent-income elasticity. The disposable-income leg is the one substantive correction in
this revision relative to the old paper: it was previously calibrated to $0.10$ on the belief
that the unit value broke Blanchard–Kahn; the unit value is now deployed (the BK objection
was an artefact of a prior break, since resolved). The wealth anchor $a_{c,w}=0.05$ is
calibrated to the RBA's housing-wealth MPC and is weakly identified; the labour and transfer
permanent-income legs $\beta_{cl}=0.03,\;\beta_{ct}=0.02$ are small and calibrated (large
betas sign-flip the monetary IRF), and the property leg $\beta_{cp}$ is dropped to zero
(wrong-signed and insignificant on AU data). Table 6.1 collects the target coefficients.

**Table 6.1: OCOR target $\hat c$ coefficients (eq. 6.1)**

| Symbol | Value | Role | Status |
|---|---|---|---|
| $\rho^{c}_{aux}$ | 0.581 | target AR(1) persistence | C (E-SAT-anchored) |
| $a_{c,y}$ | 0.419 | permanent-income elasticity ($=1-\rho^{c}_{aux}$) | I (theory unit) |
| $a_{c,i}$ | $-0.48$ | user-cost rate leg ($=-a_{c,\pi}$) | I (FR-BDF/wp1044 $\alpha_1=-1.15$) |
| $a_{c,\pi}$ | $+0.48$ | user-cost inflation leg | I |
| $a_{c,u}$ | 0.0 | $u$-gap leg (off, tautological) | C |
| $a_{c,yh}$ | **0.419** | disposable-income leg (unit $=1-\rho^{c}_{aux}$) | I (theory unit) |
| $a_{c,PAYG}$ | $-0.1$ | PAYG tax wedge | C |
| $a_{c,w}$ | **0.05** | wealth anchor (eff. LR MPC $\approx 0.12$) | C (RBA MPC; weakly id.) |
| $\beta_{cl}$ | 0.03 | labour permanent-income leg | C (small; large $\beta$ flips IRF) |
| $\beta_{ct}$ | 0.02 | transfer leg | C (small) |
| $\beta_{cp}$ | 0.0 | property leg DROPPED | data-rejected (wrong-signed/insig) |

A belief-seam caveat is worth stating once. The *realised* target law (6.1) loads the new
wealth/income gaps, but the belief companion `var_c` that supplies the forward PAC expectation
does **not** — only the labour-income gap is promoted to a belief-companion state (see §3),
while the wealth composite and the transfer/property gaps enter the realised laws only. This
is the documented realised-vs-belief seam: it mirrors the pre-existing asymmetry whereby
$\hat c$ already loads the I(1) potential-output cycle that the belief omits, and it means the
frozen PAC $h$-vectors required no regeneration when the arc was added.

### 6.2 The short-run PAC level equation with three hand-to-mouth legs

The cyclical consumption level $\ln C^{lev}$ (the PAC level object;
$\ln C=\ln C^{*}+\ln C^{lev}$) error-corrects toward the OCOR target and carries three
hand-to-mouth (liquidity-constrained) income legs — one for each ECB-MC household income
source — plus a growth-neutrality correction:

$$\Delta\ln C^{lev}_t = b^c_0\big(\hat c_{t-1}-\ln C^{lev}_{t-1}\big) + b^c_1\Delta\ln C^{lev}_{t-1} + pac\_exp_c + b^c_2\tfrac{\tilde\imath_{t-1}}{100} + b^c_3\hat y^{au}_t + \alpha_{c,r}\,pv^{rlh}_t \tag{6.2}$$
$$\quad + \underbrace{b_{HtM}\big(\widehat{wt}^{H}_t-\hat y^{au}_t\big) + b_{HtM,tr}\big(\widehat{tr}^{H}_t-\hat y^{au}_t\big) + b_{HtM,pr}\big(\widehat{prop}^{H}_t-\hat y^{au}_t\big)}_{\text{three HtM income-source legs}} + \alpha_{c,w}\,wealth^{gap}_t + \kappa_{c,gn}\big(\Delta\ln y^{*}_{t-1}-g_y\big) + \varepsilon^c_t.$$

Consumption growth error-corrects at speed $b^c_0$, plus a $\Delta c$ lag, the PAC forward
term $pac\_exp_c$, a short-run rate term, an output-gap accelerator $b^c_3\hat y^{au}$, and
three hand-to-mouth income legs each entered *net of the output gap* so they vanish when the
income source merely tracks output. The closing term $\kappa_{c,gn}(\Delta\ln y^{*}-g_y)$ is
a growth-neutrality correction on deviations of potential-output growth from the balanced
path $g_y$; it replaces the retired $b_{PAC,c}\Delta\bar y_{gap}$ term of the old paper.

**Two short-run terms are economically dead.** The forward-summed real-lending-rate channel
$\alpha_{c,r}\,pv^{rlh}$ is **demoted to $\alpha_{c,r}=0$** (it was the dominant amplifier
that made full-MCE consumption explode; ECB-(RE)BASE diagnose that their consumption block
carries *no* direct real-rate term, which is precisely why their full/hybrid MCE dampens
rather than amplifies). With $\alpha_{c,r}=0$ the real rate reaches consumption only through
the user-cost legs of the OCOR target and through the wealth/income arc — the ECB-MC routing.
The short-run wealth term $\alpha_{c,w}\,wealth^{gap}$ is **retired to zero**: wealth was
moved entirely into the OCOR target (§6.1), and keeping a short-run leg *and* the target leg
would double-count the channel. Both symbols survive in the code for staging continuity but
multiply their arguments by zero. The $pv^{rlh}$ object — the discounted PV of the
real-lending-rate gap, defined with the consumption discount factor $\beta_c=0.95$ — remains
one of the financial forward jumpers that *are* active under the HYBRID and full-MCE regimes
(§3, §7), where it is kept on the VAR belief in HYBRID.

The forward PAC expectation $pac\_exp_c$ is the frozen belief-VAR literal under the production
and HYBRID regimes; under full-MCE it is the hand-rolled $m=1$ MCE-PAC recursion
$pac\_exp_{c,t}=-(b^c_0-1)\beta_{pac}\,pac\_exp_{c,t+1}+b^c_0(\hat c_t-\hat c_{t-1})$ (a native
trend-component PAC on the I(1) target is architecturally blocked; see §3).

**Table 6.2: Short-run PAC coefficients (eq. 6.2), AU deployed vs FR-BDF wp1044**

| Symbol | AU value | wp1044 FR | t / N | Status |
|---|---|---|---|---|
| $b^c_0$ (ECM speed on $\hat c-\ln C$) | **0.2006** | 0.29 | t = 2.92, N = 108 (re-transcribed 2026-07-03, current data chain) | E (SE 0.069) |
| $b^c_1$ ($\Delta c$ lag) | 0.0100 | 0.17 | raw $-0.120$, t $=-1.40$ | E$\to$clamped (floor) |
| $b^c_2$ (SR rate semi-elast.) | $-0.71$ | — | — | C |
| $b^c_3$ (output-gap accelerator) | 0.0265 | $-1.07$ | raw 0.0098, t = 0.13 | E (AU not identified) |
| $\alpha_{c,r}$ (real-rate Euler, fwd PV) | **0** | $-1.15$ | (was $-0.95$ calibrated) | demoted — MCE amplifier |
| $\alpha_{c,w}$ (SR wealth) | **0** | — | — | retired (moved to $\hat c$) |
| $b_{HtM}$ (labour HtM MPC) | 0.32 | 0.32 | AU $b_3$ t = 0.35 (insig) | I (wp1044 anchor) |
| $b_{HtM,tr}$ (transfer HtM MPC) | 0.05 | — | — | C |
| $b_{HtM,pr}$ (property HtM MPC) | 0.05 | — | — | C (single-eq insig) |
| $\kappa_{c,gn}$ (growth-neutrality) | 0.0608 | — | — | C/minted |
| $R^2$ (AU L2 iterative OLS, N=103) | 0.819 | 0.95 | — | — |

Three findings stand out. First, **$b^c_0$ is the closest-to-France ECM speed of any AU
block** (0.20 deployed; 0.23 in the standalone L2 OLS layer, against FR-BDF's 0.29) — the one
block where AU's adjustment speed is *not* several times faster than France's, which validates
the wp1044 PAC framework for consumption specifically. Second, the hand-to-mouth impact terms
are **not identified** on AU data ($b^c_3$: raw 0.0098, t = 0.13; the standalone $b_2$ HtM
level-differential coefficient came back 0.026, t = 0.35), because the AU sample lacks the
wages-plus-transfers level-differential variation that pins down hand-to-mouth dynamics; the
labour MPC is therefore *imposed* at the wp1044 anchor $b_{HtM}=0.32$, with the transfer and
property legs small calibrated refinements on top. Third, the forward real-rate sensitivity
was historically identified in the right neighbourhood — the free standalone estimate gives a
reduced-form $\alpha_1\cdot\chi=-1.27$ against France's $-1.15$ — but the deployed model
nonetheless *demotes* this short-run channel to zero to match ECB-MC and de-amplify the
forward regimes.

### 6.3 The permanent-income block

The disposable-income-to-output ratio gap $\widehat{yh}$ is a belief-companion AR(1) driven
by the output and unemployment gaps,

$$\widehat{yh}_t = \rho^{yh}_{aux}\widehat{yh}_{t-1} + a_{yh,y}\hat y^{au}_{t-1} + a_{yh,u}\tilde u_{t-1} + \varepsilon^{var\_yh}_t, \tag{6.3}$$

with $\rho^{yh}_{aux}=0.93$, $a_{yh,y}=0.12$, $a_{yh,u}=-0.07$ (all calibrated, E-SAT). It
feeds the OCOR target directly (via $a_{c,yh}$) and a forward present value

$$pv^{yh}_t = (1-\beta_c)\widehat{yh}_t + \beta_c\,\mathrm{E}_t\big[pv^{yh}_{t+1}\big], \tag{6.4}$$

the discounted PV of the disposable-income ratio gap (the permanent-income object, discount
$\beta_c=0.95$). The PV in turn drives the *reporting-only* consumption trend
$\Delta\bar c^{*}=\kappa_{inc}\Delta pv^{yh}+\ldots$ with a **unit MPC on permanent income**,
$\kappa_{inc}=1.0$ (the FR-BDF unit-MPC theory target), plus a PAYG drag. This trend accumulates into
$\ln C^{*}$ and so reaches the *reported* level $\ln C=\ln C^{*}+\ln C^{lev}$; it does not enter the
gap dynamics, which run entirely through $\ln C^{lev}$. **The debt-service ($\alpha_{DSR}$) and
deposit-income ($\alpha_{dep}$) cash-flow legs were moved out of this reporting trend and into the
live short-run PAC $\Delta\ln C^{lev}$ on 2026-07-03** (deep-review M1), so the mortgage cash-flow
channel now genuinely reaches GDP. The debt-service drag is right-signed but insignificant
($\alpha_{DSR}=-0.1006$, t $=-0.38$) and is written back verbatim; the $\alpha_{dep}=0.05$
deposit-interest-income leg (savers' MPC below borrowers') caps the borrower drain.

### 6.4 The three household income sources

The OCOR target and the hand-to-mouth legs both read three real income-source gaps — the
AU-PAC counterparts of the ECB-MC household-income decomposition (labour `DINL`, transfer
`DINT`, property `DINP`). Each is a stationary, steady-state-zero AR(1) with cyclical and
policy forcing:

$$\widehat{wt}^{H}_t = \rho_{wtH}\widehat{wt}^{H}_{t-1} + \alpha_{wtH,y}\hat y^{au}_{t-1} + \alpha_{wtH,u}\tilde u_{t-1} + \alpha_{wtH,\tau}\tau^{PAYG}_{t-1} + \varepsilon^{wtH}_t \quad\text{(labour)}, \tag{6.5}$$
$$\widehat{tr}^{H}_t = \rho_{tr}\widehat{tr}^{H}_{t-1} + \alpha_{tr,u}\tilde u_{t-1} + \alpha_{tr,\tau}\tau^{PAYG}_{t-1} + \varepsilon^{tr}_t \quad\text{(transfers)}, \tag{6.6}$$
$$\widehat{prop}^{H}_t = \rho_{prop}\widehat{prop}^{H}_{t-1} + \alpha_{prop,y}\hat y^{au}_{t-1} + \alpha_{prop,ph}ph^{gap}_{t-1} + \alpha_{prop,i}\tfrac{\tilde\imath_{t-1}}{100} + \alpha_{prop,com}\tfrac{pcom^{lev}_{t-1}}{100} + \varepsilon^{prop}_t \quad\text{(property)}. \tag{6.7}$$

Labour income is procyclical and reduced by the PAYG wedge; transfers are *counter*cyclical
(unemployment up $\to$ benefits up); property income (dividends + imputed rent + net interest)
rises with output, the house-price gap, the rate (net interest), and now the observed
commodity price level (the ToT channel of §6.6). The **property-income process is
estimated** on the ABS 5206 Household Income Account: persistence $\rho_{prop}=0.644$
(t = 7.2) and the housing/rent-valuation loading $\alpha_{prop,ph}=0.256$ (t = 3.0,
significant) are AU-estimated; the cyclical loading $\alpha_{prop,y}=0.377$ is weak (t = 1.1)
and the interest-income loading $\alpha_{prop,i}=0.50$ is held conservative. The labour and
transfer processes are calibrated.

**Table 6.3: Household income-source gap processes (eqs. 6.5–6.7)**

| Source | Persistence | Forcing coefficients | Status |
|---|---|---|---|
| Labour ($\widehat{wt}^{H}$) | $\rho_{wtH}=0.50$ | $\alpha_{wtH,y}=0.50$, $\alpha_{wtH,u}=0.30$, $\alpha_{wtH,\tau}=-0.40$ | C (W8a) |
| Transfers ($\widehat{tr}^{H}$) | $\rho_{tr}=0.50$ | $\alpha_{tr,u}=0.30$, $\alpha_{tr,\tau}=-0.40$ | C |
| Property ($\widehat{prop}^{H}$) | $\rho_{prop}=0.644$ (t = 7.2) | $\alpha_{prop,y}=0.377$ (t = 1.1); $\alpha_{prop,ph}=0.256$ (t = 3.0, **sig**); $\alpha_{prop,i}=0.50$; $\alpha_{prop,com}=0.01$ | E (property) + C |

### 6.5 The composite net-equity wealth gap and the SFC loop

The OCOR wealth leg reads a stationary, $\rho_w$-smoothed composite of the in-model wealth
gaps (the ECB-MC total net worth $\text{TWR}=\text{FWN}+\text{HWN}$), now **net of mortgage
debt**:

$$wealth^{gap}_t = \rho_w\,wealth^{gap}_{t-1} + (1-\rho_w)\big(\kappa_{ph}ph^{gap}_{t-1} - \kappa_{debt}\,d2y^{gap}_{t-1} + \kappa_{fw}fwstock^{gap}_{t-1} + \kappa_{nfa}nfa^{gdp}_{t-1}\big). \tag{6.8}$$

The net worth is housing ($\kappa_{ph}=1.00$) **minus mortgage debt**
($-\kappa_{debt}\,d2y^{gap}$, $\kappa_{debt}=0.3\approx$ 30% of housing value) plus financial
wealth ($\kappa_{fw}=0.50$) plus external NFA ($\kappa_{nfa}=0$, off). The
$-\kappa_{debt}\,d2y^{gap}$ term is **new to this revision** (the 2026 mortgage-debt/leverage
block, §8): a debt-financed housing boom now raises *net* wealth less than it raises gross
house values, so consumption responds to the equity, not the asset. The external NFA leg is
permanently off — a direct NFA$\to$consumption leg is reversion-unsafe (the NFA accumulator
shifts permanently under shocks, breaking the gap-reversion gate) and AU-data-rejected; the
faithful ECB external channel is *indirect*, via net-interest income through $\alpha_{prop,i}$
in the property-income process (6.7).

The arc is closed by a stock-flow-consistent saving$\to$wealth loop. The household saving-rate
gap is disposable-income gaps minus the consumption gap (ECB-MC $\text{GSN}=\text{DIN}-\text{CON}$),

$$s^{H}_{gap,t} = w^{sav}_{L}\widehat{wt}^{H}_t + w^{sav}_{T}\widehat{tr}^{H}_t + w^{sav}_{P}\widehat{prop}^{H}_t - c^{share}_{sav}\ln C^{lev}_t, \tag{6.9}$$

and the financial-wealth *stock* gap is its revalued lag plus the saving inflow,

$$fwstock^{gap}_t = \rho_{fw}fwstock^{gap}_{t-1} + \alpha_{fw,y}\hat y^{au}_{t-1} + \alpha_{fw,i}\tfrac{\tilde\imath_{t-1}}{100} + \omega_{sav}\,s^{H}_{gap,t-1} + \varepsilon^{fw}_t. \tag{6.10}$$

The financial-wealth stock dynamics are **estimated** on the ABS 5232 household financial-asset
stock (series A83722657A, HP(1600) real gap; `estimate_fin_wealth_layerB`, Reg 2): persistence
$\rho_{fw}=0.802$ (t = 13.7) and the rate loading $\alpha_{fw,i}=-0.675$ (t $=-2.56$,
significant) — financial wealth *falls* with the policy rate via equity/bond revaluation,
which is the **wealth channel of monetary policy**. The saving inflow $\omega_{sav}=0.10$ is
deliberately small: per-quarter valuation moves dwarf saving flows, so saving is the slow
secular accumulation and the stock reverts at the valuation root $\rho_{fw}=0.802$
(reversion-safe in both regimes). A root-0.95 saving-dominated accumulator was tested and
*rejected* (saving rises in downturns, so a saving-dominated stock would rise under
tightening — wrong sign, plus a slow tail that broke HYBRID reversion).

**Table 6.4: Composite wealth gap and SFC stock (eqs. 6.8–6.10)**

| Symbol | Value | Role | Status |
|---|---|---|---|
| $\rho_w$ | 0.90 | wealth-stock smoothing | C |
| $\kappa_{ph}$ | 1.00 | housing weight (HWN) | C |
| $\kappa_{debt}$ | **0.3** | mortgage-debt subtraction (NET equity) | C ($\approx$30% of housing) |
| $\kappa_{fw}$ | 0.50 | financial weight (FWN) | C |
| $\kappa_{nfa}$ | 0.00 | external NFA weight (OFF) | data-rejected, reversion-unsafe |
| $\rho_{fw}$ | 0.802 (t = 13.7) | fin-wealth persistence | E (ABS 5232 A83722657A; `estimate_fin_wealth_layerB` Reg 2) |
| $\alpha_{fw,i}$ | $-0.675$ (t $=-2.56$) | wealth falls with rates | E (sig; same Reg 2) |
| $\alpha_{fw,y}$ | 0.10 | procyclical fin-wealth | C |
| $\omega_{sav}$ | 0.10 | saving inflow into stock | C (small) |
| $w^{sav}_{L}/w^{sav}_{T}/w^{sav}_{P}$ | 0.899 / 0.152 / 0.129 | GDI income shares | C (ABS 5206) |
| $c^{share}_{sav}$ | 0.88 | consumption share of GDI | C ($=1-$ saving ratio) |

A name-collision caveat is documented in the methodology-evolution appendix: the symbol
`kappa_debt` was historically assigned both the housing net-equity weight (0.3, eq. 6.8) and
the fiscal debt-stabilising transfer-rule speed (0.05), with Dynare's last-wins rule silently
forcing both to 0.3. The fix renames the fiscal speed `kappa_debt_fiscal=0.05`, restoring the
distinct debt-stabilising leg; because the fiscal block is report-only, all headline IRFs are
bit-identical across the fix. (The current model carries 405 endogenous variables, 92
structural shocks and 668 parameters.)

### 6.6 The terms-of-trade income channel: live, but tiny

The old paper concluded that the household terms-of-trade income channel was *dead*
($\lambda_{toti}=0$): a re-estimation in matched form found a coefficient statistically
indistinguishable from zero and, if anything, wrong-signed. That finding stands, but the
channel was *rebuilt* in a more faithful place. Rather than a direct
$\lambda_{toti}\,tot_{gap}$ term in the consumption-growth equation (an output-gap-conditioned
phantom), the windfall now routes through the **property-income gap** (6.7) via the observed
commodity price level: $\alpha_{prop,com}\,pcom^{lev}/100$, with $\alpha_{prop,com}=0.01$
(estimated small/weak). A commodity windfall lifts domestic dividends $\to$ property income
$\to$ consumption. The channel is therefore **present and economically tiny**, not dead — a
structural fact, not a nuisance: Australia's mining sector is roughly 70–80% foreign-owned and
import-heavy, so the export windfall largely leaks abroad rather than recycling to households
(consistent with PEER-A's foreign-ownership mute). This is why the property OCOR leg is dropped
($\beta_{cp}=0$) and the property hand-to-mouth MPC held to $b_{HtM,pr}=0.05$: the property
*income process* is live, but its consumption pass-through is minimal. Representative-agent
Australian DSGEs that assume a domestic resource owner over-state this channel; the honest AU
estimate is a small positive $\alpha_{prop,com}$, not a calibrated-up $\lambda_{toti}$.

### 6.7 Signature dynamics: the wealth$\to$consumption arc

The block's signature is the **house-price$\to$wealth$\to$consumption$\to$output** arc, the
load-bearing reason consumption now carries a long-run wealth channel. Figure 6.1 traces a
one-standard-deviation house-price shock ($\varepsilon^{ph}$, 1 s.d. $=0.0162$; VAR, REGIME=0,
production): the house-price gap jumps to $+2.16\%$ @Q2, lifting the composite wealth gap to
$+0.659\%$ @Q6 and property income to $+1.12\%$ @Q5; consumption rises $\ln C\;+0.208\%$
@Q9 and the output level $\ln Q\;+0.0713\%$ @Q4, all reverting (housing investment also lifts).
This is the documented $+0.659\%\to+0.208\%\to+0.071\%$ signature (house-price gap $\to$ wealth
gap $\to$ output) through to GDP. A pure financial-wealth shock ($\varepsilon^{fw}$, 1 s.d.
$=0.02$) is smaller: $wealth^{gap}\;+0.271\%$ @Q7, $\ln C\;+0.0355\%$ @Q19, $\ln Q\;+0.00739\%$
@Q12. By contrast, the new net-equity construction means a leverage shock *subtracts* from
wealth: a 1 s.d. debt shock ($\varepsilon^{d2y}$, 1 s.d. $=0.5$) pulls the wealth gap to
$-3.03\%$ @Q6 and consumption to $\ln C\;-0.351\%$ @Q17, and a $+1$pp stamp duty (capitalising
into house prices) gives house $-1.72\%$ @Q8, wealth $-0.736\%$ @Q15 and $\ln C\;-0.372\%$ @Q24
(the housing-transaction block, §8).

*Figure 6.1. The house-price $\to$ wealth $\to$ consumption $\to$ output arc. A one-standard-deviation house-price shock lifts the composite (net-equity) wealth gap by $+0.659\%$ and property income, raising consumption ($\ln C\ +0.208\%$) and output ($\ln Q\ +0.0713\%$), all reverting to the gap manifold (impulse responses in §17).*

*Figure 6.1: The wealth$\to$consumption arc under a house-price shock (VAR, REGIME=0,
production). Peaks: $wealth^{gap}\,+0.659\%$ @Q6, $\ln C\,+0.208\%$ @Q9, $\ln Q\,+0.0713\%$ @Q4;
the finer $ph^{gap}\,+2.16\%$ @Q2 and $prop^{H}\,+1.12\%$ @Q5 sub-peaks are the current
production-VAR values from the supplementary re-pin gate.*

The arc also runs in reverse under monetary policy and supplies part of the block's
contribution to transmission. A 100bp tightening (VAR, REGIME=0, production; shock $=0.25$ %/q
$\times 4$) moves house prices $ph^{gap}\;-1.25\%$ @Q7, the wealth gap $-0.809\%$ @Q15 and
property income $-0.864\%$ @Q10, with consumption growth troughing at
$\Delta\ln c\;-0.188\%$/q @Q2 — the wealth channel of monetary policy operating through both the
equity revaluation ($\alpha_{fw,i}<0$) and the house-price$\to$net-equity$\to$OCOR route,
contributing to the headline output-gap trough of $\hat y^{au}\;-0.339\%$ @Q7
($\ln Q\;-0.367\%$ @Q8). The commodity-boom signature is, by design, muted on the household
side: a 10% commodity boom (shock $=10$) lifts property income only $+0.359\%$ @Q36 and the
wealth gap $+0.197\%$ @Q36 (the tiny $\alpha_{prop,com}$ ToT$\to$property$\to$consumption route
of §6.6) and turns consumption growth slightly negative ($\Delta\ln c\;-0.024\%$/q at its most
negative, the real-rate/exchange-rate drag dominating the small windfall), even as it drives a large
$\ln Q\;+0.552\%$ @Q42 through the supply/investment side. The contrast — a strong house-price
channel and a weak commodity channel — is the empirical fingerprint of the AU household balance
sheet: housing-wealth-rich and resource-windfall-poor. (All IRF peaks in this paragraph are
current production-VAR values from the supplementary re-pin gate; the shock sizes are the
0.25 %/q ($\times 4$ = 100bp annualised) policy impulse and the 10% commodity impulse.)
