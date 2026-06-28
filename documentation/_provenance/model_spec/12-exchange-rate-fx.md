# Exchange rate and commodity currency

## Purpose and role in the model

This block determines the **real Australian dollar** in the model. It splits the real
exchange rate into two pieces:

- **`s_gap`** — a *stationary* cyclical real-AUD gap (model sign convention: **`s_gap` up =
  AUD DEPRECIATION**, down = appreciation). It is a modified UIP process: the AUD appreciates
  when AU rates exceed US rates, with a relative-inflation (PPP) leg, a **commodity-currency**
  leg on the transitory commodity gap, a real-long-rate UIP leg, and an NFA competitiveness
  stabiliser. It is the FX object the monetary, commodity and trade IRFs ride on.
- **`s_bar`** — a *permanent* I(1) RER **trend** (new, commits `2dc3078` / `efb17bf`,
  2026-06-25): the equilibrium real AUD appreciates with the permanent commodity-price trend
  `pcom_bar` (Dutch disease). It feeds **only** the I(1) export/import level targets and the
  nominal FX level `e_level` — never the stationary `s_gap` or any growth equation.

The observed real RER read by the I(1) trade-level targets is the sum `s_bar + s_gap`
(trend + gap). The forward-UIP present value `pv_i_uip` is the financial-market jumper that
carries the discounted-average policy-rate differential into `s_gap`.

Downstream: `s_gap`/`s_bar` drive non-resource exports (`ln_x_eq`, `dln_x`), energy and
non-energy imports (`ln_m_e_eq`, `ln_m_ne_eq`), the nominal FX `e_level` (and through it all
the FX-bearing price levels and the traded-CPI component), NFA revaluation, and the
traded-inflation split `pi_au_trad`.

## Variables (name | meaning | units class)

| name | meaning | units class |
|---|---|---|
| `s_gap` | cyclical real-AUD gap; **up = depreciation** | fraction-x100 (display ×100 = percent dev) |
| `s_bar` | permanent RER trend (Dutch-disease appreciation); up = depreciation | fraction-x100 |
| `pv_i_uip` | forward present value of the AU−US policy-rate differential (discounted average) | percent-x1 (rate gap) |
| `pcom_gap` | transitory real-commodity-price deviation from trend | percent-x1 (pp) |
| `pcom_bar` | long-run real commodity-price trend level (driftless RW) | percent-x1 (pp) |
| `pcom_level` | observed real commodity price level (EC's to `pcom_bar`) | percent-x1 (pp) |
| `pi_au_gap`, `pi_us_gap` | AU / US inflation gaps (PPP leg) | percent-x1 |
| `nfa_gdp` | net-foreign-assets / GDP gap (report-only stock) | fraction-x100 (pp of GDP) |
| `i_10y`, `ibar_us`, `i_au`, `ibar`, `i_us`, `ibar_us` | long rate / anchors entering the UIP legs | percent-x1 |
| `e_level` | nominal FX level (AUD price of USD), carries `s_bar + s_gap` change | fraction-x100 |

## Equations (live transcription → LaTeX → plain-English; au_pac.mod line cited)

### 1. Forward-UIP present value `pv_i_uip` (au_pac.mod:2620–2625)

**Live (HYBRID / full-MCE jumper, `PVMODE_iuip != 0`, au_pac.mod:2624):**
```
pv_i_uip = (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1);
```
**Live (VAR production regime, `PVMODE_iuip == 0`, au_pac.mod:2622):** a frozen
belief-companion VAR-PV literal in deviation form (constant-free), e.g.
`-0.08*(i_us-ibar_us) + 0.34146*b_yhat_nm(-1) + ... -1.66671*b_u_gap(-1) + ... +0.005864*dln_pcom(-1)`.

$$pv^{uip}_t = (1-\beta_{uip})\bigl[(i^{au}_t-\bar\imath_t)-(i^{us}_t-\bar\imath^{us}_t)\bigr] + \beta_{uip}\,\mathrm{E}_t\,pv^{uip}_{t+1}$$

Forward present value of the AU−US policy-rate *differential*. The `(1-beta_uip)` prefactor
**normalises** it to a discounted-*average* rate gap (the Fix-C / ECB-(RE)BASE re-discipline
that removed the old un-normalised ≈8.4× cumulant). In production (VAR) it is instead the
frozen companion expansion in lagged belief states `b_*`.

### 2. Real-AUD gap `s_gap` (au_pac.mod:2627–2632)

**Live (VAR production, `PVMODE_iuip == 0`, au_pac.mod:2629):**
```
s_gap = rho_s * s_gap(-1) - alpha_s_uip * pv_i_uip + alpha_s_pi * (pi_au_gap - pi_us_gap)
        - beta_s_tot * pcom_gap
        - alpha_s_rlong * ( ((i_10y(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au))
                          - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) )
        - alpha_s_nfa * nfa_gdp(-1) + eps_s;
```
**Live (forward regimes, au_pac.mod:2631):** the same minus the `rho_s*s_gap(-1)` AR term
and the `beta_s_tot*pcom_gap` leg (clean one-period UIP jumper + real-long leg + NFA leg).

$$s^{gap}_t = \rho_s\,s^{gap}_{t-1} - \alpha^{uip}_s\,pv^{uip}_t + \alpha^{\pi}_s(\tilde\pi^{au}_t-\tilde\pi^{us}_t) - \beta_{s,tot}\,\widetilde{pcom}_t - \alpha^{rl}_s\,\Delta r^{long}_t - \alpha^{nfa}_s\,nfa\_gdp_{t-1} + \varepsilon^s_t$$

The stationary real-AUD gap. Higher AU rates (positive `pv_i_uip`) **appreciate** the AUD
(coefficient is `-alpha_s_uip`); a positive AU−US inflation gap depreciates it; a positive
commodity gap appreciates it (the `-beta_s_tot` minus); a positive real-long differential and
a positive NFA position both appreciate it. All terms are gaps (=0 at SS) so `s_gap` is
SS-preserving. **Reads the TRANSITORY `pcom_gap` only** — see the revert note below.

### 3. Permanent RER trend `s_bar` (au_pac.mod:2064–2065)

**Live (au_pac.mod:2065):**
```
s_bar = - theta_rer_com * pcom_bar;
```

$$\bar s_t = -\,\theta_{rer,com}\,\overline{pcom}_t$$

The equilibrium RER trend appreciates one-for-(scaled) with the permanent commodity-price
trend (Dutch disease). Model sign: a permanent ToT rise (`pcom_bar` up) gives `s_bar < 0` =
permanent **appreciation**. I(1), cointegrated with `pcom_bar`, SS = 0 (au_pac.mod:3256).

### 4. Commodity-trend + cycle decomposition (au_pac.mod:2051–2056)

```
pcom_bar   = pcom_bar(-1) + eps_tot_perm;                                            (:2052)
pcom_level = pcom_level(-1) + dln_pcom - lambda_pcom*(pcom_level(-1) - pcom_bar(-1)); (:2054)
pcom_gap   = pcom_level - pcom_bar;                                                  (:2056)
```

$$\overline{pcom}_t = \overline{pcom}_{t-1} + \varepsilon^{tot,perm}_t,\quad
pcom\_level_t = pcom\_level_{t-1} + \Delta\ln pcom_t - \lambda_{pcom}(pcom\_level_{t-1}-\overline{pcom}_{t-1}),\quad
\widetilde{pcom}_t = pcom\_level_t - \overline{pcom}_t$$

The observed real commodity price error-corrects to a driftless permanent trend; the gap is
the transitory deviation. For transitory shocks (`pcom_bar`==0) the gap follows EXACTLY the
old dampened-accumulator law → those IRFs are bit-identical. The permanent ToT shock
`eps_tot_perm` shifts the trend → real channels (mining/fiscal/income/FX-trend).

### 5. Nominal FX level inheriting the full RER change (au_pac.mod:2385)

```
e_level = e_level(-1) + eps_e_perm + ((s_bar + s_gap) - (s_bar(-1) + s_gap(-1)));
```

$$e_t = e_{t-1} + \varepsilon^{e,perm}_t + \Delta(\bar s_t + s^{gap}_t)$$

Nominal FX carries the **full** real RER change = trend + gap. A permanent ToT appreciation
(`s_bar` down) durably lowers `e_level` (AUD price of USD-priced imports/commodities) and
flows on to the FX-bearing price levels (`pcm_aud_level`, `p_oil_aud_level`, `pi_Q_m`,
`pQ_level_nm`, `pi_au_trad`) for nominal consistency. (`de_level`, au_pac.mod:2390, mirrors
this for reporting.)

### 6. RER entering the I(1) trade level targets (au_pac.mod:2692, 2733, 2753)

```
ln_x_eq    = (1 - w_x_res)*beta_x*ln_wdr + w_x_res*ln_QN_m + gamma_x   *(s_bar + s_gap);  (:2692)
ln_m_ne_eq = beta_m_ne *ln_d_iad_ne                       + gamma_m_ne*(s_bar + s_gap);  (:2733)
ln_m_e_eq  = beta_m_e  *ln_d_iad_e                        + gamma_m_e *(s_bar + s_gap);  (:2753)
```

The export/import equilibrium *levels* read the **full real RER `s_bar + s_gap`**. The
permanent Dutch-disease appreciation (`s_bar < 0`) permanently lowers non-resource export
competitiveness and raises import demand — but only through these I(1) level targets, so the
stationary `x_gap`/`m_gap`/growths stay stationary (this is precisely why the trend was routed
here and not into `s_gap`). Resource exports (`w_x_res*ln_QN_m`) rise via mining capacity and
are NOT hit by `s_bar`.

## Parameters (name | value | role | status | source)

| name | value | role | status | source |
|---|---|---|---|---|
| `rho_s` | 0.775 | `s_gap` AR(1) persistence (VAR regime) | CALIBRATED | au_pac.mod:1203 |
| `alpha_s_uip` | **0.0185** | UIP / rate-differential FX strength | CALIBRATED (re-tuned with Fix-C; was 0.15) | au_pac.mod:1205 |
| `alpha_s_pi` | 0.05 | relative-inflation (PPP) loading | CALIBRATED | au_pac.mod:1206 |
| `beta_uip` | 0.92 | UIP forward-PV discount | CALIBRATED | au_pac.mod:1207 |
| `beta_s_tot` | **0.0003** | TRANSITORY commodity→FX on `pcom_gap` | CALIBRATED to hold ratified appreciation (estimate +0.0624, t=3.10) | au_pac.mod:1210; data/pac_blocks/results_rer_commodity.txt |
| `theta_rer_com` | **0.107** | permanent Dutch-disease RER-trend elasticity (`s_bar = -θ·pcom_bar`) | ESTIMATED (cointegrating `ln_TWI~ln_pcom` LEVELS elast, t≈6.7, N=175) | au_pac.mod:1212; estimate_rer_commodity.m |
| `beta_s_perm` | 0.024 | permanent commodity→FX via `s_gap` | **RETIRED / UNUSED** (parked; blew up moments) | au_pac.mod:1211 |
| `alpha_s_rlong` | 0.02 | real LONG-rate UIP leg on `s_gap` | CALIBRATED (small, SS-neutral) | au_pac.mod:1156 |
| `alpha_s_nfa` | 0.002 | NFA competitiveness stabiliser (FEER) | CALIBRATED-unidentified (short AU NFA sample) | au_pac.mod:1220 |
| `lambda_pcom` | 0.10 | EC speed of `pcom_level`→`pcom_bar` (half-life ~1.6yr) | CALIBRATED in empirical range + moment-consistent | au_pac.mod:1324; estimate_pcom_meanrev.m |
| `nfa_reval` | 0.45 | FX valuation loading on NFA stock (report-only) | CALIBRATED (measured ~45% GDP exposure) | au_pac.mod:1215 |
| `theta_nfa` | 0.05 | NIIP/GDP stock-EC (report-only) | CALIBRATED | au_pac.mod:1216 |

**Estimation evidence (commodity-currency).** `data/pac_blocks/results_rer_commodity.txt`:
`s_gap_proxy ~ pcom_gap` (real TWI HP-gap, world US$ commodity price): **beta=+0.0624,
t=+3.10, R²=0.053, N=175**; one-quarter lag +0.0500 (t=2.45). The **cointegrating LEVELS**
elasticity `ln_TWI ~ ln_pcom` = **+0.107** (t≈6.7) is the source of `theta_rer_com=0.107`.
The model loads `beta_s_tot` with a *minus* (model sign s up = depreciation), and is
*calibrated down to 0.0003* (from the 0.0624 estimate) so the UIP/monetary-reaction channel
carries most of the transitory commodity appreciation (`sweep_beta_sgap.m`).

## Shocks (name | what it perturbs | std)

| name | perturbs | std | source |
|---|---|---|---|
| `eps_s` | FX/RER shock on `s_gap` (fraction class; ~AUD-TWI 3% std) | 0.03 | au_pac.mod:3826 |
| `eps_tot_perm` | permanent commodity-price TREND `pcom_bar` (drives `s_bar`, mining, fiscal, deflators) | 0.05 (was 0.50 placeholder) | au_pac.mod:3884 |
| `eps_e_perm` | permanent nominal FX level `e_level` (orthogonal to `eps_i` → money-neutral FX) | 0.01 | au_pac.mod:3883 |
| `eps_pcm_f` | foreign commodity price level (percent; inert) | 1.0 | au_pac.mod:3882 |

## Reference-model counterpart

- **FR-BDF (wp736)** — AU-PAC's UIP `s_gap` is the analogue of FR-BDF eq 105 (the old paper
  cites this for §4.10.4); the forward-UIP present-value device follows the FR-BDF/FRB-US PAC
  expectation pattern. AU adds the **commodity-currency** leg and the **NFA competitiveness**
  leg, neither of which FR-BDF (a closed-ish euro-area design) carries. *ref TBD on exact
  FR-BDF eq number.*
- **ECB-(RE)BASE (wp2965)** — the `(1-beta_uip)` **normalisation** of `pv_i_uip` (discounted
  *average* rate gap) and the demotion of the over-powerful UIP cumulant are the ECB-(RE)BASE
  re-discipline; the `DE_NFAN` net-foreign-asset→FX→exports loop is the source of
  `alpha_s_nfa`. AU keeps the production model on the backward **VAR** companion (ECB-BASE
  documented default), with HYBRID = financial-jumpers-only the forward option.
- **PEER-A** — the **Dutch-disease permanent RER trend `s_bar`** and the commodity-currency
  channel are the AU-specific resource-exporter content closest in spirit to PEER-A / RBA
  ToT-RER work (Chen-Rogoff, RBA). PEER-A's I-O export/import competitiveness reads a RER
  level; AU routes the *permanent* trend into the I(1) level targets only (the key BK-safety
  choice). *ref TBD on PEER-A exact form.*
- **PEER-B / ECB-MC** — *ref TBD.*

## Staleness vs old paper (§4.10.4, §4.11.5, §2.2 Table 2.1)

1. **`alpha_s_uip` is WRONG in the old paper.** §4.10.4 and the Table at line 155 state
   `α_s_uip = 0.15`. The LIVE value is **0.0185** (au_pac.mod:1205), re-tuned in the Fix-C
   commit `7bd99ab` (belief-rate detune retired → ρ=0.85 backward belief + normalised
   `pv_i_uip` weight; `alpha_s_uip 0.075→0.0185`). Any quoted FX magnitudes built on 0.15 are
   stale.

2. **The permanent RER trend `s_bar` did not exist when the old paper was written.** §4.11.5
   describes only the transitory `-beta_s_tot*pcom_gap` commodity leg and explicitly says the
   permanent appreciation "belongs in a RER trend that exports/imports read (deferred)". That
   trend is now LIVE (`s_bar = -theta_rer_com*pcom_bar`, θ=0.107, commits `2dc3078`/`efb17bf`),
   feeding `ln_x_eq`/`ln_m_*_eq`/`e_level`. The whole `pcom_bar`/`pcom_level`/`pcom_gap`
   trend+cycle decomposition (P1–P3) and the permanent ToT real channels (mining/fiscal/income)
   are missing from the old §4.11.5 / §4.2.3.

3. **The moment-validation revert (`f2949b8`) is not reflected.** The old paper's narrative
   does not record that the *first* attempt routed the permanent commodity appreciation into
   the stationary `s_gap` (`-beta_s_perm*pcom_bar`, β=0.024) and **blew up the simulated
   `s_gap` variance ~49×** (check_moments), forcing a revert: `s_gap` reads only the
   transitory `pcom_gap`, `beta_s_perm=0.024` is parked/unused, and `lambda_pcom` was moderated
   0.05→0.10 with `eps_tot_perm` std cut 0.50→0.05. This is the central design lesson of the
   most recent feature and must be in the new paper.

Minor: the old paper's headline FX troughs (e.g. `s_gap -0.3832%` @Q2 VAR / `-2.6134%`
HYBRID for 100bp; `-5.4663%` @Q4 for 10% commodity boom) predate the Fix-C `alpha_s_uip`
re-tune, the Taylor-on-u-gap swap (B1) and the commodity P1–P3 refactor, so the numbers need
re-running. `beta_uip=0.92`, `rho_s=0.775`, `alpha_s_pi=0.05`, `beta_s_tot=0.0003`,
`alpha_s_nfa=0.002` are still current.

## Reusable framing (old-paper prose worth keeping)

- §4.10.4 / §4.11.5: the **sign-convention** statement ("`s_gap > 0` is AUD depreciation;
  higher AU rates appreciate the AUD; the commodity leg enters with a minus so a boom
  appreciates, cheapens imports, lifts real income and disinflates"). Clean and correct.
- §4.11.5: the **commodity-currency identification narrative** — use the *world* US$ price
  (GRCPAIUSD), not the A$ index (which embeds the FX and yields a spurious negative); the
  robustness ladder (+0.0624 contemporaneous / +0.050 lagged / +0.22 consistent-HP-gap /
  +0.107 cointegrating-levels). This is the provenance for both `beta_s_tot` and the new
  `theta_rer_com`.
- §4.10.4: the explanation of the `(1-beta_uip)` normalisation and why the un-normalised
  ≈8.4× cumulant drove the old full-MCE blow-up (the ECB-(RE)BASE re-discipline story).
- §4.10.4: the **NFA competitiveness stabiliser** rationale (low NFA → weaker AUD → stronger
  net exports → NFA recovers; lagged so SS=0) and the retirement of the NFA→consumption leg
  (`kappa_nfa=0`, AU-data-rejected). Still accurate.
- §4.12 "Conditional projection framework": `dln_pcom` is an exogenisable conditioning path —
  relevant context for how the commodity→FX channel is used in scenarios.
