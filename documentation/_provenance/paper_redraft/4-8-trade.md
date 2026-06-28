### 4.8 External trade (FR-BDF Section 4.7)

External trade is specified as a proper error-correction model: a long-run cointegration relationship between log volumes, log demand, and the real exchange rate, together with short-run dynamics that adjust toward that equilibrium. The earlier version of AU-PAC used a degenerate accumulator `m_gap = m_gap(-1) − Δln M` (and symmetrically for exports) without an economic long-run target, which meant the trade block could not capture the secular rise in AU import/export openness. The specification below restores the FR-BDF Section 4.7 structure with explicit long-run income elasticities ($\beta_m$, $\beta_x$) and real-exchange-rate elasticities ($\gamma_m$, $\gamma_x$).

Relative to the single-sector trade block of the earlier paper, the industry split introduces two structural refinements that are the subject of this section. First, **total export growth is decomposed into a resource (mining) stream and a non-resource stream** (`dln_x_res` / `dln_x_nonres`), reflecting that the bulk of AU exports is mining value added shipped abroad and should reach GDP through the mining *supply* side rather than as an independent demand impulse. Second, the import block carries the **C2 mining-capex import nexus** (`omega_m_imp`): mining investment is import-intensive (LNG modules and heavy equipment), so a mining-investment boom leaks into imports rather than registering as a pure domestic GDP gain. Both refinements are de-double-counting devices required once business investment became a mining/non-mining composite (§4.6).

#### 4.8.1 Exports — aggregate ECM and the resource/non-resource split (FR-BDF eqs 70–73)

Total export growth retains the FR-BDF error-correction structure. Long-run equilibrium (eq. 71):

$$\ln X^{eq}_t = \beta_x \cdot \hat{y}^{US}_t + \gamma_x \cdot s\_gap_t$$

Error-correction gap (target minus actual), with the level accumulated off the gap manifold:

$$x\_gap_t = \ln X^{eq}_t - \ln X^{level}_t, \qquad \ln X^{level}_t = \ln X^{level}_{t-1} + \Delta \ln X_t$$

Short-run dynamics (eq. 73). The AU-specific commodity term $b^x_4 \Delta \ln P^{com}_t$ that appeared in the earlier paper is **retired**: it was a reduced-form stand-in for the commodity→export channel, which now lives structurally in the resource stream below (via mining value added). The short-run equation is therefore the standard foreign-demand/RER ECM:

$$\Delta \ln X_t = b^x_0 \cdot x\_gap_{t-1} + b^x_1 \Delta \ln X_{t-1} + b^x_2 \hat{y}^{US}_t + b^x_3 \cdot s\_gap_t + \varepsilon^x_t$$

Total export growth is then **decomposed** into a resource and a non-resource stream that sum to it by construction (with $w^{res}_x$ the mining share of gross exports):

$$\Delta \ln X^{res}_t = \eta_{xm} \cdot \Delta \ln Q^m_t + b_{xres} \cdot s\_gap_t, \qquad \Delta \ln X^{nonres}_t = \frac{\Delta \ln X_t - w^{res}_x \cdot \Delta \ln X^{res}_t}{1 - w^{res}_x}$$

where $\Delta \ln Q^m_t$ is mining value-added growth from the supply block (§4.2). The resource stream is supply-driven: with near-full export of mining output the volume elasticity to mining VA is unity ($\eta_{xm}=1.0$), and the RER elasticity is calibrated to zero (the aggregate RER elasticity is already insignificant; the resource RER channel runs through the commodity-currency block, §4.11).

Two points are essential to the model's coherence. (i) `dln_x_res` / `dln_x_nonres` are **reporting-only decomposition variables** — they feed no other equation and have no IRF or real-economy impact. (ii) The commodity→export effect is *not* added back into the non-mining demand gap; mining value added reaches GDP only through the mining supply side ($w^m_{qn}\,\ln Q\!N^m + w^m_{qn}\,q^m\_gap$, the capacity ratchet plus utilisation gap of §4.2). The earlier industry-split draft subtracted $w_x\,w^{res}_x\,\Delta\ln X^{res}_t$ from the non-mining gap; that was a one-sided phantom drag (it removed demand that was never added) and produced the sign pathology of a commodity boom *contracting* GDP. That subtraction has been removed; resource exports now have no demand-side footprint and the commodity boom is mildly expansionary ($\ln Q$ to $+0.14\%$ at Q40; §7.3).

##### Table 4.8.1: Export equation coefficients

| Parameter | Value | t-stat | Description | Source |
|-----------|-------|--------|-------------|--------|
| $b^x_0$ (ECM speed) | 0.3632 | −4.4 | Adjustment toward equilibrium (SA data) | `results_exports.txt` |
| $b^x_1$ (persistence) | 0.0923 | 0.97 | AR(1); was 0.8673 on Trend data — see §6.6 | `results_exports.txt` |
| $b^x_2$ (SR world demand) | 0.0220 | (insig) | Contemporaneous US output gap; wp1044 0.25 | `au_pac.mod` |
| $b^x_3$ (SR exchange rate) | −0.3610 | (insig) | Contemporaneous competitiveness; wp1044 0.10 | `au_pac.mod` |
| $\beta_x$ (LR foreign-income elasticity) | 1.20 | — | AU OLS ≈ 0 (insig) → reverted to wp1044 | `au_pac.mod` |
| $\gamma_x$ (LR RER elasticity) | 0.40 | — | AU OLS −9.5 (excessive) → reverted to wp1044 | `au_pac.mod` |
| $\eta_{xm}$ (resource-export elasticity) | 1.0 | — | Resource volume / mining-VA volume growth; reporting-only | `au_pac.mod` |
| $w^{res}_x$ (mining share of gross exports) | 0.513 | — | `mining_export_share_gross` | `au_pac.mod` |
| $b_{xres}$ (resource RER elasticity) | 0.0 | — | Calibrated 0 (aggregate RER channel insig) | `au_pac.mod` |

The retired commodity term ($b^x_4$) is inert under a domestic monetary shock in any case ($\Delta\ln P^{com}\approx 0$), so removing it leaves the headline monetary IRF unchanged while routing the commodity→export effect structurally through mining VA.

#### 4.8.2 Imports — ECM and the C2 mining-capex import nexus (FR-BDF eqs 74–77)

Composite import growth is the volume-share weighted sum of an energy and a non-energy sub-component, $\Delta\ln M_t = w^{ne}_m\,\Delta\ln M^{ne}_t + w^{e}_m\,\Delta\ln M^{e}_t$ ($w^{ne}_m = 0.95$, $w^{e}_m = 0.05$). The non-energy block carries the FR-BDF income/RER ECM. With $\beta_m > 1$ the income elasticity exceeds unity, which is the mechanism by which the model captures the structural rise in AU import openness without an ad-hoc deterministic trend (cf. the MARTIN approach of adding $+\alpha\cdot t$ to the short-run equation, which is BGP-violating).

Long-run equilibrium (eq. 108) and the error-correction gap, with the non-energy import level accumulated off the gap manifold:

$$\ln M^{ne,eq}_t = \beta_m \cdot \ln D^{iad,ne}_t + \gamma_m \cdot s\_gap_t, \qquad m^{ne}\_gap_t = \ln M^{ne,eq}_t - \ln M^{ne,level}_t$$

Short-run dynamics (eq. 109):

$$\Delta \ln M^{ne}_t = b^{ne}_0 \cdot m^{ne}\_gap_{t-1} + b^{ne}_1 \Delta \ln M^{ne}_{t-1} + iad_t + \varepsilon^{ne}_t$$

**The C2 mining-capex import nexus enters the import-weighted demand index** $iad_t$. Once business investment became a mining/non-mining composite (§4.6), the generic investment term $w^{iad}_{ib}\,\Delta\ln I^B$ already carried mining capex. The nexus therefore (i) strips mining capex out of the generic investment flow and (ii) re-injects it at its own, higher, import content $\omega^{imp}_m$:

$$iad_t = w^{iad}_{c}\,\Delta\ln C_t + w^{iad}_{ib}\,(\Delta\ln I^B_t - w^m_{ib}\,\Delta\ln I^B_{m,t}) + w^{iad}_{ih}\,\Delta\ln I^H_t + w^{iad}_{g}\,\Delta\ln G_t + w^{iad}_{x}\,\Delta\ln X_t + \omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t}$$

The final term $\omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t} = 0.174 \times 0.21 \times \Delta\ln I^B_{m,t} \approx 0.037\,\Delta\ln I^B_{m,t}$ is the **sole** mining-capex import channel. Mining capex is capital equipment with no energy-good import content, so the energy IAD index $iad^e_t$ likewise uses the mining-stripped investment flow $(\Delta\ln I^B - w^m_{ib}\,\Delta\ln I^B_m)$ and carries no $\omega^{imp}_m$ term. Without this correction mining capex would have leaked into imports at $w^{iad}_{ib} + \omega^{imp}_m = 0.276 + 0.174 = 0.450$, i.e. $2.59\times$ its intended import content; the additive subtraction restores the leakage to exactly $\omega^{imp}_m = 0.174$.

##### Table 4.8.2: Non-energy import equation coefficients

| Parameter | Value | t-stat | Description | Source |
|-----------|-------|--------|-------------|--------|
| $b^{ne}_0$ (ECM speed) | 0.3090 | −4.6 | Adjustment toward equilibrium (SA data); was 0.1580 on Trend data | `results_imports.txt` |
| $b^{ne}_1$ (persistence) | 0.1845 | 1.87 | AR(1); was 0.7427 on Trend data — §6.6 bug fix | `results_imports.txt` |
| $\beta_m$ (LR income elasticity) | 1.50 | — | >1 captures rising AU import openness; AU OLS 0.073 (dead) → wp1044 | `au_pac.mod` |
| $\gamma_m$ (LR RER elasticity) | −0.40 | — | Depreciation lowers import target; AU OLS +23.4 (wrong sign) → wp1044 | `au_pac.mod` |

##### Table 4.8.3: IAD weights (import content of demand) and the mining-capex nexus

| Component | Non-energy weight | Description / Source |
|-----------|-------------------|----------------------|
| Consumption ($w^{iad}_c$) | 0.193 | wp1044 values scaled to AU |
| Business investment, non-mining ($w^{iad}_{ib}$) | 0.276 | applied to $(\Delta\ln I^B - w^m_{ib}\Delta\ln I^B_m)$ |
| Housing investment ($w^{iad}_{ih}$) | 0.161 | wp1044 / AU |
| Government ($w^{iad}_g$) | 0.106 | wp1044 / AU |
| Exports / re-export ($w^{iad}_x$) | 0.337 | wp1044 / AU |
| **Mining capex import content ($\omega^{imp}_m$)** | **0.174** | I-O mining-investment import content ≈ 0.16–0.18 (LNG modules/equipment); multiplied by $w^m_{ib}=0.21$ |

#### 4.8.3 Estimation and identification

Trade volumes use the ABS 5206 Seasonally-Adjusted chain volume measures. The earlier paper estimated the short-run dynamics on ABS *Trend* (Henderson-smoothed) series; this induced spurious persistence — the AR(1) coefficients estimated at $b^x_1 \approx 0.87$ and $b^{ne}_1 \approx 0.74$ on Trend data, which drove an 11-quarter oscillation in the trade IRFs. Re-estimating on the Seasonally-Adjusted series collapses the AR terms to $b^x_1 = 0.092$ ($t=0.97$) and $b^{ne}_1 = 0.185$ ($t=1.87$); $\sqrt{b^{ne}_1}=0.43$ implies a well-damped root, so no stability constraint is required (§6.6).

The error-correction *speeds* are strongly significant and AU-estimated on the SA sample: $b^x_0 = 0.3632$ ($t=-4.4$, $R^2=0.20$, $N=121$) and $b^{ne}_0 = 0.3090$ ($t=-4.6$, $R^2=0.25$, $N=103$). The long-run elasticities ($\beta_m$, $\beta_x$, $\gamma_m$, $\gamma_x$) and the short-run foreign-demand/RER coefficients ($b^x_2$, $b^x_3$) are *not* well identified on the AU sample: free OLS returns an insignificant or wrong-signed foreign-income elasticity for both volumes and excessive RER magnitudes (e.g. $\gamma_x \approx -9.5$), so these long-run weights are anchored at their FR-BDF wp1044 values. This is the same identification asymmetry that runs throughout the trade and pricing blocks: AU data pin the adjustment speeds and short-run persistence, but cannot separate the long-run cointegrating weights against the ~55-year secular openness trend.

The resource/non-resource decomposition ($\eta_{xm}$, $w^{res}_x$) and the mining-capex import content ($\omega^{imp}_m$) are calibrated from ABS input–output and gross-trade shares (`data/closure_shares.csv`; I-O mining-investment import content ≈ 0.16–0.18), not estimated, since they are accounting de-double-counting devices rather than behavioural elasticities. In the aggregate, the export ECM still sees the *same* total $\Delta\ln X$ as before the split (the decomposition sums to it by construction), so the foreign-demand response of exports is unchanged: a 1pp foreign-demand shock raises GDP by $+0.136\%$ at Q4, with the trade and demand channels operating exactly as in the single-sector block.
