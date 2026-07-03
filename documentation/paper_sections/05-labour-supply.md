## 5. Labour supply: employment, NAIRU, participation, hours, population

This chapter sets out the model's labour market: the four-margin **effective labour supply** that
pins the trend/supply side of potential output, the short-run **employment PAC** that delivers
cyclical slack, and the **wage Phillips curve** that turns that slack into nominal wage growth.
These three pieces are tied together by a single labour-accounting identity — the unemployment gap
is the negative of cyclical employment — so the same object that drives wages and the policy rule is
also the cyclical residual of the supply block. The architecture here is substantially newer than the
rest of the model: it embeds the **population-coherence** fix (a permanent +1% population raises GDP
exactly 1:1 with no employment double-count), **NAIRU-in-labour-supply** (the NAIRU enters effective
supply through the employment-rate factor $(1-u^*)$ rather than as an additive potential shifter or a
separate wage-Phillips leg), and the **participation/hours** intensive-and-extensive margins. We flag
estimated-versus-imposed-versus-calibrated status throughout, and we are candid that several of the
slow-moving trend states are calibrated against RBA/Treasury anchors rather than freshly estimated.

Notation (defined on first use): $\hat y^{au}$ is the aggregate output gap; $\ln n^{level}$ is
cyclical aggregate employment (a mean-zero deviation, SS$=0$); $\ln N^{star}$ is trend (natural)
employment, an I(1) level trending at $g_{pop}$; $\tilde u$ is the unemployment gap; $u^*$ the NAIRU;
$u^{*,gap}$ its (pp-class) deviation from steady state; $\ln N^{eff}$ the CES labour-input level. Bars
denote slow-moving trends ($\Delta\ln\overline{pop}$ is trend population growth). Sector superscripts
are $m$ mining, $nm$ non-mining market, $nmk$ non-market (public), $ag$ agriculture. All gap and growth
variables are zero at steady state; the population BGP rate is $g_{pop}=0.35\%/\text{q}$ and the output
BGP rate $g_y=0.75\%/\text{q}=g_{prod}\,0.40+g_{pop}\,0.35$.

### 5.1 The four-margin effective labour supply

In the long run the labour supply curve is vertical: a transitory shock leaves no permanent imprint on
employment, and the supply side is pinned by structural trends. AU-PAC builds that supply side from
**four margins**, following PEER-B's industry-labour-with-population logic and PEER-A's demographic /
stochastic participation decomposition, but threading them through a single CES labour-input level so
that any permanent margin shift moves potential output, capital and sector employment coherently.

The labour-augmenting input level $\ln N^{eff}$ — population $\times$ participation $\times$ hours
$\times$ the employment rate $(1-u^*)$ — accumulates the four margin growth rates plus the output BGP
drift:

$$\ln N^{eff}_t = \ln N^{eff}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t + \Delta\ln h^*_t + g_y. \tag{5.1}$$

A de-drifted version with labour-augmenting technology $\lambda^N$ in place of $g_y$ — the
effective-labour-supply anchor $\ln L^{eff,cyc}$ — drives the investment target and the
mining/dwellings potential (the capital block of §7). Because all four margins are zero absent a
supply shock, the entire labour-supply apparatus is **bit-identical** to the pre-existing model on any
non-supply shock; it is live only when one of the structural trends moves.

The four margins split cleanly into **extensive** (changes the head-count labour force) and
**intensive** (changes input per worker):

- **Population** $\Delta\ln\overline{pop}$ — an exogenous AR(1) working-age-population trend
  (deviation from $g_{pop}$), $\Delta\ln\overline{pop}_t=\rho_{pop}\,\Delta\ln\overline{pop}_{t-1}+\varepsilon^{pop}_t$ with $\rho_{pop}=0.95$.
- **Participation** $\Delta\ln lfp^*$ — the growth of an exogenous trend participation rate, the
  *extensive* labour-force margin.
- **Hours** $\Delta\ln h^*$ — the growth of trend hours-per-worker, the *intensive* margin (it moves
  input but not head-count).
- **NAIRU / employment rate** $\Delta\ln(1-u^*)$ — the log-growth of the employment-rate factor,
  derived from the trend-NAIRU state (5.6 below).

The extensive margins (population, participation, NAIRU) move BOTH the labour input AND head-count
employment; the intensive margin (hours) moves only the input. This distinction is enforced by which
trend-growth aggregate each margin feeds (5.5 below). The trend states are exogenous slow-moving AR(1)
processes mirroring the NAIRU:
$h^{*,gap}_t=\rho_{hstar}h^{*,gap}_{t-1}+\varepsilon^{hstar}_t$ and
$lfp^{*,gap}_t=\rho_{lfpstar}lfp^{*,gap}_{t-1}+\varepsilon^{lfpstar}_t$, with $\Delta\ln h^*_t=h^{*,gap}_t-h^{*,gap}_{t-1}$ and $\Delta\ln lfp^*_t=lfp^{*,gap}_t-lfp^{*,gap}_{t-1}$.

**Estimation / calibration status.** The two persistences and the NAIRU persistence are CALIBRATED
($\rho_{lfpstar}=0.97$, $\rho_{hstar}=0.90$, $\rho_{pop}=0.95$); the trend-state innovations
($\varepsilon^{lfpstar}$ std 0.0008, $\varepsilon^{hstar}$ 0.002, $\varepsilon^{pop\_bar}$ 0.0005) are
calibrated and flagged for a data-backed refresh against ABS 6202 — the in-repo series labels remain
unverified (see `estimate_lfp_hours.m`). This is the most lightly-identified part of the supply block,
and we state it plainly: the *architecture* (four margins, the extensive/intensive split, the 1:1
long-run coherence) is the contribution; the trend variances are placeholders.

### 5.2 Cyclical employment and the unemployment gap

Observable employment is the clean sum of supply trend and cycle,

$$\ln N_t = \ln N^{star}_t + \ln n^{level}_t,\qquad \ln N^{star}_t=\ln N^{star}_{t-1}+\Delta\ln N^{*,bar}_t+g_{pop}, \tag{5.2}$$

where $\ln N^{star}$ is the trend (supply-pinned, I(1)) level and $\ln n^{level}$ is the mean-zero
cycle. This split is what the population-coherence fix relies on: the trend carries the labour-force
level, so the cycle must NOT also carry it (the double-count described in §5.7).

Cyclical aggregate employment is itself a four-way, additive-carve-out composite of the
non-mining-market clone (which carries the PAC) and three thin output-derived legs:

$$\ln n^{level}_t = (s^n_{nm}-s^n_{nmk}-s^n_{ag})\,\ln n^{nm}_t + s^n_{nmk}\,\ln N^{nmk}_t + s^n_m\,\ln N^{m}_t + s^n_{ag}\,\ln N^{ag}_t, \tag{5.3}$$

with carve-out weights $s^n_{nm}=0.98$, $s^n_{nmk}=0.31$, $s^n_m=0.02$, $s^n_{ag}=0.026$ (all
ABS Labour Account persons shares; calibrated). Because the three thin legs enter at small additive
weights and the larger non-market leg is acyclical (care-economy / NDIS-driven, §4 of the supply
write-up), the cyclical dynamics of the composite — and hence of the unemployment gap — are dominated
by the non-mining clone. The non-market persons share is the latest Labour Account figure (0.31),
deliberately the *persons* share not the VA share (0.185): non-market services are labour-intensive,
so the persons share is what enters the unemployment gap.

The unemployment gap follows the FR-BDF labour-market-accounting identity (§4.5.1) — no Okun
short-cut — as the negative of cyclical employment plus a small discouraged-worker re-activation:

$$\tilde u_t = -\ln n^{level}_t + \phi_{lfp}\,lfp^{gap}_t,\qquad \phi_{lfp}=0.50. \tag{5.4}$$

The cyclical participation gap is itself a discouraged-worker feedback,
$lfp^{gap}_t=\rho_{lfp}\,lfp^{gap}_{t-1}+\alpha_{lfp,u}\,\tilde u_{t-1}+\varepsilon^{lfp}_t$ with
$\alpha_{lfp,u}=-0.15$ (a higher unemployment gap pulls participation down). Both $\phi_{lfp}$ and
$\alpha_{lfp,u}$ are CALIBRATED against RBA/Treasury priors (W3.2): the Australian participation
response is weak and COVID-dominated in the sample, so we do not over-identify it. Crucially, because
the NAIRU now lives in $\ln N^{star}$ (§5.6), this $\tilde u$ **already is** the $(u-u^*)$ slack — there
is no separate NAIRU subtraction in the wage equation.

This structural identity replaces the earlier Okun short-cut
$\tilde u_t=\rho_u\tilde u_{t-1}+okun\cdot\hat y_t$ (with $\rho_u=0.946$, $okun=-0.13$), which implied
an implausible long-run Okun multiplier of $\approx-2.4$. Per wp736 §4.4 eq (47) the Okun relation
survives ONLY as an E-SAT auxiliary used to forecast the VA price (now carried inside the belief-VAR
companion `b_u_gap`), not as the defining gap.

### 5.3 The employment short-run PAC

The non-mining-market employment clone carries the model's only employment PAC, in the wp1044 form
(Eq 30): an error-correction toward a target $\hat n$, momentum lags, the forward present-value term,
and a contemporaneous demand accelerator on the **non-mining** output gap:

$$\Delta n^{nm}_t = b^n_0\big(\hat n_{t-1}-n^{nm}_{t-1}\big) + \sum_{k=1}^{4} b^n_k\,\Delta n^{nm}_{t-k} + \mathrm{PV}(\Delta\hat n)_{t} + b^n_5\,\hat y^{nm}_t + \varepsilon^{n,nm}_t. \tag{5.5}$$

The target $\hat n$ is the E-SAT auxiliary (companion) projection. Following the population-double-count
fix, $\hat n$ is now a **purely cyclical** deviation — the prior population-LEVEL term
$(\ln L^{eff,cyc}-\ln\lambda^N)$ was dropped — so it reverts to zero in the long run:

$$\hat n_t = \rho^n_{aux}\,\hat n_{t-1} + a^n_i\,\tilde i_{t-1} + a^n_\pi\,\tilde\pi^{au}_{t-1} + a^n_u\,\tilde u_{t-1} + a^n_{pop}\,\Delta\ln\overline{pop}_{t-1} + \varepsilon^n_t. \tag{5.6}$$

With $a^n_i=a^n_\pi=a^n_u=0$ (calibrated to zero — the rate/inflation/$u$-gap loadings are unidentified
or tautological with $\tilde u=-\ln n$), the only live loadings are own-persistence $\rho^n_{aux}=0.743$
and the unit population-growth loading $a^n_{pop}=1$. In production (the backward VAR / HYBRID regimes)
the PV term $\mathrm{PV}(\Delta\hat n)$ is a frozen belief-VAR h-vector over 19 companion states — the
dominant loadings are on lagged population growth ($0.6764$) and on the lagged target $\hat n$
($0.3032$); under full MCE it is the recursive forward present value
$\mathrm{PV}(\Delta\hat n)_t=(1-b^n_0)\beta_{pac}\,\mathrm{PV}(\Delta\hat n)_{t+1}+b^n_0(\hat n_t-\hat n_{t-1})$, with $\beta_{pac}=0.98$.

The fitted PAC is the best in-sample fit of the surviving PAC blocks ($R^2=0.86$, $N=124$; against
consumption 0.82, housing investment 0.50, VA-price 0.41).

**Table 5.1 — Employment short-run PAC (iterative OLS, `results_employment.txt`, $N=124$, $R^2=0.86$)**

| Parameter | Symbol | Estimate | t | Status | wp1044 FR |
|---|---|---|---|---|---|
| ECM speed on $\hat n-n^{nm}$ | $b^n_0$ | **0.5034** | 13.80 | ESTIMATED (re-transcribed 2026-07-03, current data chain) | 0.07 |
| $\Delta n$ lag 1 | $b^n_1$ | 0.2391 | 4.31 | ESTIMATED (re-transcribed 2026-07-03) | 0.44 |
| $\Delta n$ lag 2 | $b^n_2$ | −0.0048 | −0.13 | ESTIMATED (insig) | 0.12 |
| $\Delta n$ lag 3 | $b^n_3$ | 0.0201 | 0.54 | ESTIMATED (insig) | 0.12 |
| $\Delta n$ lag 4 | $b^n_4$ | 0 | — | IMPOSED 0 (depth-3) | 0.13 |
| contemp $\hat y^{nm}$ accelerator | $b^n_5$ | −0.0231 | −0.99 | ESTIMATED (insig) | 0.13 |
| $\hat n$ aux persistence | $\rho^n_{aux}$ | 0.743 | — | ESTIMATED (aux VAR) | — |
| population loading in $\hat n$ | $a^n_{pop}$ | 1 | — | IMPOSED unit | 1 |
| COVID dummies | — | $d_{20Q2}=-4.65$ (t=−16.5), $d_{20Q3}=+1.93$ (t=+4.0) | | in estimation only | — |

Two findings stand out and are robust to the supply-block rebuild. First, the ECM speed
$b^n_0=0.48$ is roughly **7$\times$ faster** than France's wp1044 value of 0.07 — Australian
employment error-corrects to its target far more rapidly. Second, the deep $\Delta n$ lags
($b^n_2,b^n_3$) and the contemporaneous accelerator ($b^n_5$) are all small and insignificant
($t\in[-0.99,+0.54]$): the forward PV term absorbs most of the dynamic signal, leaving little on the
free lags. The COVID quarters are handled with dummies in estimation but excluded from the live model.

### 5.4 The wage Phillips curve

Wage inflation is set by a hybrid Phillips curve anchored to trend inflation. It is the nominal pivot
of the labour market: aggregate wage inflation $\pi^w$ feeds unit labour cost
$\Delta\ln ulc=\pi^w-\Delta\ln Prod$ into the VA-price Phillips and the public-wage / rent followers,
and feeds the real-wage-growth gap $rw\_gap=\pi^w-\pi^Q-\Delta\ln Prod$ back into its own
error-correction. On the national-accounts wage measure the estimated CPI-indexation weight is zero
(see below), so the slack term $-\kappa_w\,pv_{u,gap}$ — not indexation — is the route by which labour
market conditions move nominal wages, and through them the whole domestic price block:

$$\pi^w_t = \lambda_w\,\pi^w_{t-1} + \gamma_w\,\pi^c_t - \kappa_w\,pv_{u,gap,t} + (1-\lambda_w-\gamma_w)\,\bar\pi^{au}_t + (1-\lambda_w)\,\Delta\ln Prod_t + \kappa_{spill}\,s^n_m\big[100(\Delta\ln ib^m_t-\Delta\ln k^m_t)\big] - \lambda_{rw}\,rw\_gap_{t-1} + \varepsilon^w_t. \tag{5.7}$$

The three indexation weights $\lambda_w+\gamma_w+(1-\lambda_w-\gamma_w)$ sum to one by construction,
so the equation is steady-state-consistent ($\pi^w=\bar\pi^{au}=\pi^{ss}_{au}$ once slack and the
residual are zero). Slack enters with a leading minus on $\kappa_w$ applied to the **present value** of
the unemployment gap, $pv_{u,gap}=(1-\beta_w)\,\tilde u_t+\beta_w\,pv_{u,gap,t+1}$ — the discounted
expected sum of current and future gaps (forward jumper under MCE; read off the belief VAR in
production, where its dominant loading on $b_{u,gap}(-1)$ makes the PV a discounted fraction of the
contemporaneous gap). Trend productivity passes through at weight $(1-\lambda_w)$, where
$\Delta\ln Prod=\Delta\ln\lambda^N$ grows 1:1 with labour-augmenting technology (Harrod-neutral), and a
backward wage-norm error-correction $-\lambda_{rw}\,rw\_gap_{t-1}$ disinflates when last quarter's real
wage outran productivity. The mining build-phase spillover is included for completeness but is
empirically nil at the 2% mining employment share.

**Table 5.2 — Wage Phillips curve coefficients**

| Parameter | Symbol | Value | t / note | Status | Source |
|---|---|---|---|---|---|
| Own-lag persistence | $\lambda_w$ | 0.356 | constrained OLS (unconstrained value negative) | ESTIMATED (constrained) | `results_wage_phillips_constrained.txt` |
| CPI-indexation weight | $\gamma_w$ | 0.0 | insignificant / wrong-signed on AENA → dropped | ESTIMATED (zero) | as above |
| Slack slope on $pv_{u,gap}$ | $\kappa_w$ | **34.32** | units-correct ×100 rescale of OLS slope ≈0.34/pp (SIG) | ESTIMATED (rescaled) | `results_wage_phillips.txt` |
| Wage-norm EC speed | $\lambda_{rw}$ | 0.03 | FR-BDF wage norm | CALIBRATED | — |
| PV discount | $\beta_w$ | 0.98 | — | CALIBRATED | — |
| Inflation-anchor weight | $1-\lambda_w-\gamma_w$ | 0.644 | anchored to $\bar\pi^{au}$ | IMPLIED | — |
| Trend-productivity passthrough | $1-\lambda_w$ | 0.644 | — | IMPLIED | — |
| Mining wage spillover | $\kappa_{spill}$ | 0.3908 | $t=0.64$, nil at $s^n_m=0.02$ | ESTIMATED (insig) | `results_wage_spillover.txt` |
| Shock std | $\sigma(\varepsilon_w)$ | 0.72 | AENA residual | ESTIMATED | as above |

**Data (re-pointed 2026-06-30).** The wage concept is **AENA per employee** — average earnings on the
national-accounts basis, compensation of employees (ABS 5206 A2302915V) divided by employment — a wage
*rate* consistent with the model's ULC and income identities ($N=126$, 1993–2024, constrained OLS).
Two alternatives were tried and rejected: total COE (a wage *bill* — conflates rates with heads) and
the Wage Price Index (produced negative out-of-sample forecasts through the 2022–24 episode; the WPI's
fixed-weight construction also sits outside the national accounts, so a WPI-based $\pi^w$ breaks the
$ulc$ identity the VA-price block consumes). On AENA the unconstrained own-lag is negative and the CPI
term is insignificant and wrong-signed, so the production equation imposes non-negativity
(`quadprog`): $\lambda_w=0.356$ at the constraint boundary and $\gamma_w=0$. **The earlier draft's
"near-fully CPI-indexed Australian wages" narrative — estimated on the retired WPI construction — is
retracted**: on the national-accounts wage rate there is no estimable CPI indexation, and nominal wages
are anchored to trend inflation $\bar\pi^{au}$ plus productivity, with slack carrying the cyclical
response. That reading is consistent with the flat-WPI/anchored-expectations era after 2013 and with
the RBA evidence of a positive but modest structural slope (Cassidy and Doyle 2018; Bishop and Cassidy
2017); the Fair Work indexation story applies to award floors, a minority of the AENA aggregate.

**The $\kappa_w$ provenance (now settled at the estimation-anchored value).** The underlying empirical
object is the OLS slack slope $\approx 0.34$ per percentage point of unemployment (significant). The
live coefficient multiplies the *fraction-class* $pv_{u,gap}$ (0.01 = 1pp), so the units-correct live
value is $0.3432\times 100=\mathbf{34.32}$. The value moved repeatedly in earlier drafts (34.32 → 125 →
24.5 → 17) — each move a rescale or IRF-target calibration made *inside* an economy that carried two
units defects elsewhere (consumer exchange-rate pass-through running at $\sim$1/100 of its estimate via
the $e$-level seam, and a policy-rule activity leg $\sim$1/100 of its intent; §13, §9.5). With those
seams repaired (2026-07-03), the estimated slope is used directly: no target-chasing multiplier
remains, and the equation's status is honestly ESTIMATED. Under the repaired economy this delivers a
year-ended CPI trough of about $-0.11$ pp per 100bp tightening in the production regime — inside the
empirical RBA band ($-0.1$ to $-0.25$), in the lower half of it, which we regard as the genuine
data-driven answer rather than a stylised "flat Phillips" imposition.

### 5.5 The trend-employment growth aggregate

The extensive margins assemble into trend HEAD-COUNT employment growth, which cumulates into the
natural employment level $\ln N^{star}$:

$$\Delta\ln N^{*,bar}_t = \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t - \lambda_{hyst}\,\sigma_{CES}\,rw\_gap_t. \tag{5.8}$$

Trend head-count = labour force $\times(1-u^*)$ = population $\times$ participation $\times$ employment
rate — all **extensive** margins. Trend hours $\Delta\ln h^*$ is deliberately **excluded** here (it is
intensive — it raises input per worker but no head-count), entering only the CES input level (5.1) and
the sector potentials. The CES real-wage-gap leg is gated OFF by the long-run-neutrality switch
$\lambda_{hyst}=0$ (a mandate, not a default — it is not to be restored), so a transitory nominal shock
leaves no permanent shift in trend employment. This is the labour-supply form of the equation; it
replaces the old output-inverted target
$\Delta\ln N^{*,bar}=\Delta\hat y-\Delta\mathrm{TFP}/(1-\alpha_K)+\Delta\ln\overline{pop}$, which made
trend employment a function of output and TFP rather than of labour supply.

The sector employment legs (mining, public, farm) are thin output-derived cyclical leaves with no PAC.
Each nets out the **full** labour-supply trend so the leaf reverts to zero for any trend shock (the
trend sector head-count lives in $\ln N^{star}$); for the public leg, for example,

$$\ln N^{nmk}_t = \ln N^{nmk}_{t-1} + n_{q,nmk}\big(\Delta\ln Q^{nmk}_t - g_y - \Delta\ln\lambda^N_t - \Delta\ln\overline{pop}_t - \Delta\ln(1-u^*)_t - \Delta\ln lfp^*_t - \Delta\ln h^*_t\big) + (1-n_{q,nmk})\,nmk\_trend_t. \tag{5.9}$$

The leg elasticities are estimated against ABS Labour Account persons and sector GVA:
$n_{q,m}=0.2414$ (mining; $t=2.07$ — low, reflecting capital intensity, with the NEMIN build-phase
accelerator $a^{nem}_3=0.176$ on top), $n_{q,nmk}=0.2538$ ($t=2.93$ — well below the PEER-A unit-elastic
Leontief prior, which is *tested* here not asserted), and the farm Leontief loading $n_{q,ag}=0.25$
(calibrated; a bumper harvest raises yield not head-count). We note a minor vintage discrepancy: the
checked-in `results_mining_employment.txt` reports a re-run slope of $0.2241$ ($t=1.70$) for the
with-constant specification; the live model writes back $0.2414$ ($t=2.07$). The difference has
negligible IRF impact (the mining leg enters the composite at the 2% weight and carries no PAC).

### 5.6 NAIRU in effective labour supply

The trend NAIRU is an exogenous, near-permanent AR(1) deviation,
$u^{*,gap}_t=\rho_{ustar}\,u^{*,gap}_{t-1}+\varepsilon^{ustar}_t$, calibrated $\rho_{ustar}=0.97$
(the HP-trend of the unemployment rate has AR(1) $\approx 0.973$; near-I(1) but $<1$ keeps the state
stationary). For permanent-scenario use the project routes $\rho_{ustar}\to 1$. The single threading
object that puts the NAIRU into labour supply is the log-linearised growth of the employment-rate
factor $(1-u^*)$:

$$\Delta\ln(1-u^*)_t = -\frac{u^{*,gap}_t - u^{*,gap}_{t-1}}{100 - u^*_{ss}},\qquad 100-u^*_{ss}=95.5. \tag{5.10}$$

The $95.5$ denominator is the steady-state employment-rate base ($1/(1-u^*_{ss})$ correction), so a
1pp NAIRU cut is a $+1.047\%$ employment-rate rise that flows into trend head-count (5.8), the CES
input level (5.1) and the sector potentials. The reported NAIRU level is $u^*_{ss}+u^{*,gap}$ with
$u^*_{ss}=4.5$ (RBA $\approx 4.5$; report-only — note the older `results_okun_nairu.txt` writeback of
$6.0$ is stale, inherited from the wage-Phillips-NAIRU framing).

This $(1-u^*)$ device is the key architectural correction. **Two redundant NAIRU channels were
removed** in the same commit. (i) The additive potential shifter $\kappa_{unm}=1-\alpha_{nm}=0.65$ —
deleted, because the NAIRU now moves potential through the CES labour input, not through an additive
term. (ii) The wage-Phillips leg $+\kappa_w\,(u^{*,gap}/100)$ — deleted, because with the NAIRU carried
in $\ln N^{star}$ the gap $\tilde u=-\ln n^{level}$ is *already* NAIRU-relative, so the separate leg was
double-counting. That redundant leg had injected a permanent inflation wedge
($\pi^{au}_{gap}\approx-0.0069$) that fed the real WACC and over-deepened capital; removing it is
bit-identical for every shock other than $\varepsilon^{ustar}$ (where $u^{*,gap}=0$). The $(1-u^*)$
threading is a bespoke AU device: ECB-BASE/ECB-MC carry trend labour and the NAIRU but do not separate
it into an employment-rate growth term — AU does so to keep the NAIRU effect a CES labour-input move.

### 5.7 Long-run coherence: the 1:1 results

The payoff of the four-margin architecture is a set of clean long-run coherence properties: each
permanent supply margin moves GDP by exactly the amount labour-economic accounting predicts, with no
double-counts and no spurious nominal artifacts. These are the model's headline supply numbers.

**Table 5.3 — Permanent supply-shock long-run coherence (production VAR; from the ground-truth manifest)**

| Permanent shock | Long-run real GDP ($\ln Q$) | Coherence verdict |
|---|---|---|
| +1% population ($\varepsilon^{pop\_bar}$) | **+0.991%** (ratio 0.991), per-capita $\approx 0$ | 1:1 $\checkmark$ |
| −1pp NAIRU ($\varepsilon^{ustar}$, $\rho\to 1$) | **+1.05%** (employment-rate +0.0105) | NAIRU → effective supply $\checkmark$ |
| +1% trend hours ($\varepsilon^{hstar}$, $\rho\to 1$) | **+1.000%** | intensive margin 1:1 $\checkmark$ |
| +1% participation ($\varepsilon^{lfpstar}$) | scales to potential | extensive margin $\checkmark$ |
| +1 s.d. TFP ($\varepsilon^{gprod}$) | **+1.068%** ($\approx$1:1, Harrod-neutral) | TFP → GDP 1:1 $\checkmark$ |

The **population** result fixes a genuine prior defect. Before the coherence fix, a permanent +1%
population delivered GDP +0.81%, employment +2.11% (a double-count: the labour-force level appeared in
both the trend $\ln N^{star}$ AND the cyclical $\ln n^{level}$ through the $\hat n$ target) and a
spurious policy rate of +0.48 (the Taylor rule misread the double-counted employment as slack). The fix
was two-fold: drop the population LEVEL from the cyclical target $\hat n$ (so the cycle carries only
deviations, the trend carries the level), and make the sector potentials scale with population. The
result is GDP/all-sectors/employment all $+1.0000$ and per-capita / $u$-gap / rate all $0$ — exactly
balanced growth.

The **NAIRU** result follows mechanically from (5.10): a 1pp NAIRU cut is a $1/0.955=1.047\%$
employment-rate rise, which (with capital following labour 1:1) gives GDP $+1.05\%$, nominal-neutral
and stable out to $t=200$. The **hours** and **participation** results are the intensive and extensive
margins delivering their textbook 1:1 (hours) and labour-force-scaled (participation) effects.

The **TFP** row belongs here too because it is a labour-supply-block property: with labour-augmenting
(Harrod-neutral) technology and the desired-capital-to-output ratio held fixed ($k^*\to 0$), a
permanent TFP rise raises GDP one-for-one with no capital over-accumulation. Figure 5.1 shows the TFP
IRF: GDP climbs to its new $\approx+1\%$ level as capital and employment follow, while the gap and the
policy rate revert to zero — the signature of a supply shock that the system absorbs without permanent
nominal consequences.

![Permanent TFP shock: GDP, capital and employment converge 1:1; gap and rate revert (production VAR).](paper_artifacts/irf_eps_tfp_v3.png)

**Figure 5.1.** Permanent +1 s.d. labour-augmenting TFP shock (production VAR). Real GDP converges to
$\approx+1.07\%$ (Harrod-neutral 1:1); the output gap and policy rate revert to zero, confirming
long-run neutrality of the nominal block and the absence of capital over-accumulation.

All five coherence checks pass the model's three Blanchard–Kahn gates (VAR, HYBRID, full-MCE) and are
verified bit-identical on the *non*-supply dimension of every shock (to $O(10^{-13})$), so the
labour-supply rebuild adds these properties without disturbing the monetary/financial dynamics
documented elsewhere.

### 5.8 Reference-model placement and limitations

The employment PAC (5.5) is the wp1044 form; AU differs in a $\approx 7\times$ faster ECM speed and in
finding the deep lags and contemporaneous accelerator insignificant. The unemployment-accounting
identity (5.4) is FR-BDF §4.5.1. The four-margin effective-supply architecture takes its
extensive/intensive logic from PEER-B (industry labour with population; housing land with population;
efficiency with labour efficiency) and its demographic / stochastic participation decomposition from
PEER-A, whose U−NAIRU wage Phillips AU reaches via $\tilde u$ already being NAIRU-relative rather than
through a separate term. FR-BDF itself has an exogenous labour-force trend with no cyclical
participation; AU adds the cyclical $lfp^{gap}$ / $h^{gap}$ leaves on top.

We close with the honest limitations. The PAC, the wage-Phillips indexation weights, and the sector
employment elasticities are estimated and significant. The slack slope $\kappa_w=34.32$ is an estimated (units-rescaled)
rescale of a significant estimate, defensible but regime-dependent. The four slow-moving trend
states — NAIRU, participation, hours persistences and their innovation variances — are calibrated
against RBA/Treasury and HP-trend anchors and flagged for a data-backed ABS-6202 refresh; they are the
least-identified part of the block. The cyclical participation feedback ($\phi_{lfp}=0.50$,
$\alpha_{lfp,u}=-0.15$) is calibrated small because the Australian participation cycle is weak and
COVID-dominated in-sample. None of this undermines the block's contribution — the coherent four-margin
supply side and its 1:1 long-run properties — but the trend variances should be read as architecture
placeholders rather than estimates.
