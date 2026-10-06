<!-- model-sha1: 7a9fe75f791d78a043a87489b265b4e1441cd802 | repo-head: ab0fa1dd | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->

# Business investment — AUSPAC against FR-BDF, ECB-BASE, ECB-MC, peer AU models

Third pass in the block-by-block family re-read (after consumption, 2026-08-09, and dwelling
investment, 2026-08-09). Same method: the primary sources are the **operational code** where
it exists — ECB-MC's appendix (`references/ecb-mc.pdf`, BUSINESS block pp.68–69; theory §A.1.2
pp.35–36), PEER-B's `references/peerb/7.investblock.prg`, PEER-A's equation listing A3b/A3c — and
the papers only where no code is published (FR-BDF wp736 §4.6.4 eq.63/65 + the 2026 update).

`[stated]` = read from a reference. `[measured]` = derived here from the compiled AUSPAC object.

Scope: **non-mining business investment, its target, and the user cost of capital**. Mining
capex is covered only where the references bear on it (§5). Housing was the previous pass.

---

## 1. The references, side by side

### 1.1 ECB-MC — the deployed code `[stated]`

Theory (§A.1.2, eq. 9–12): Cobb–Douglas, two firm types (optimising + cash-flow constrained).

```
(1-α)·Y_{t+1}/K_{t+1} = RP_t·[ R^ib_{t+1} + δ − (1−δ)·(RP_{t+1}−RP_t)/RP_t ]  ≡  UC_{t+1}   (9)
K*_t = S^K_t · Y_t / UC_t                                                                  (10)
IB*_t = (G^K_{t+1} + δ)·K*_t                                                               (11)
Δib_t = (1−θ^ib)[ a0(ib*−ib)_{t-1} + Σ a_k Δib_{t-k} + PAC ] + θ^ib·Δy_{t-1} + ε           (12)
```

The deployed code (p.69) is eq. 9–11 verbatim:

```
DE_BU_OITR  = DE_BU_Y_ITR*DE_YER*(DE_H_Q_YER/100 + DE_BU_D_ITR/100)      % IB* = (g+δ)K*
DE_BU_Y_ITR = DE_BU_Y_MIBR/(DE_BU_U_ITR/400)                             % K*/Y = S^K/UC
DE_BU_U_ITR = 400*DE_Y_ITD(-1)*( DE_BU_D_ITR/100 + DE_BU_L_ITR/400
                                 − (1−DE_BU_D_ITR/100)*DE_HGPDR/400 ) / (1−DE_BU_S_DTN)
DE_Y_ITD    = DE_ITD/DE_YED                                              % RELATIVE PRICE, level
DE_HGPDR    = 0.975*DE_HGPDR(-1) + 2.5*Δlog(DE_Y_ITD)                    % smoothed capital gain
DE_BU_L_ITR = DE_BU_L_ITN − DE_EHIC                                      % real NFC lending rate
diff(log(DE_BU_ITR)) = gamma_business*( ecm + 2 own lags + PAC + GN-correction )
                     + (1−gamma_business)*de_business_aux*DE_BUSINESS_AUX
DE_BUSINESS_AUX      = DE_T_BU_Y_Q_ITR_100 + diff(log(DE_YER))
```

Five things to note.
- The **relative price of investment goods `DE_Y_ITD` multiplies the whole user cost**, as a
  LEVEL — it is not only a capital-gains growth term.
- The **capital gain carries a (1−δ) weight** and is a slow smoother (0.975/2.5 per quarter).
- The **tax gross-up is multiplicative**, `/(1−S_DTN)`.
- The real rate uses **expected** consumer inflation `DE_EHIC`, not a trend anchor.
- The cash-flow-constrained share θ^ib is a **convex weight**, not a free additive accelerator.

### 1.2 FR-BDF (wp736 §4.6.4) `[stated]`

```
log IB*_t = α0 + q_t − σ·log rKB_{t-1} + log(I*/K*)                      (63)   σ = 0.53
rKB_t     = [ wacc_t + δ_t − PV(π_Q)_{t|t-1} ] · P_IB,t / P_Q,t          (65)
```

- Same **multiplicative relative-price level** `P_IB/P_Q` as ECB-MC. FR-BDF is explicit about
  why: without adjustment costs, "the price of investment is not equal to the price of the
  capital stock, i.e. Tobin's Q is not equal to unity" (p.62).
- The nominal rate is deflated with **PV(π_Q)** — an E-SAT expected present value of value-added
  inflation, not a trend anchor.
- **No** capital-income-tax term ("left for further research", fn.48) — AUSPAC is ahead here
  (its `alpha_CIT` was re-derived structurally at P6, 2026-08-08).
- The short run is a second-order PAC with "an ad hoc term representing a business cycle-based
  demand for firms that do not fully optimize" — the same two-agent story as ECB-MC eq.12.

### 1.3 PEER-A A3b/A3c `[stated]`

```
qman = [ CES marginal product of capital, incl. taxes rtgman ]
       / [ ((rigl−fie)/(1+fie/100) + riskman − riskman2 + a2qinv*fie)/400 + rkdman*piman/pkman ]
iman = kman(-1)*{ ... + a2iman*(Δlog gman − Δlog gmant)
                      + a3iman*(log gman(-1) − log gmanst(-1))
                      + a4iman*(qman(-3) − 1) + ... }
```

**`q` is a RATIO: marginal product of capital ÷ user cost.** The user cost sits in the
denominator — a rate cut raises `q` and speeds investment. This is the *definition* of the
channel AUSPAC imported in 2026-06-25 as `lambda_kacc`.

### 1.4 PEER-B `7.investblock.prg` `[stated]`

```
ar_cf_nc = (1−rtt_ggbu_nc)*(pgva*gva − pnn*nwht*sf_nns − tpmoz)/(pibpt*kt(-1))
           + rtt_ggbu_nc*rdkt_nc_ann/400
cc_nc    = (1+rie_rba/400)*rdkt_nc_ann/400 + (ri10 − rie_rba)/400 + qrisk_nc
q_nc     = ar_cf_nc / cc_nc
eq: ibpt_nc/kt(-1) − bgp = c + 0.09*( ar_cf_nc(-1) − cc_nc(-1) ) + 0.85*lag
```

Same shape: the driver is **cash-flow rate MINUS cost of capital**. Again the user cost is
inside the q object, and again the relative price `pibpt` (investment deflator) sits in the
denominator of the cash-flow rate — a level, not a growth rate.

### 1.5 ECB-BASE (WP2315) `[stated]`

eq. (10) of the business block carries `−(1−δ)·Δrp` — the same (1−δ)-weighted relative-price
growth as ECB-MC — inside a user cost that is likewise scaled by the relative price level.

---

## 2. AUSPAC as it stands `[measured]`

Compiled object `7a9fe75f`, 433 endo / 93 exo / 734 param, REGIME=0.

```
ib_hat          = ρ_ib·ib_hat(-1) + (1−ρ_ib)(ln_QN_nm_cyc(-1) − σ_nm·rKB_hat(-1)) + ε   :2236
rKB_hat         = ρ_rKB·rKB_hat(-1) + a_rKB_uc·(uc_k_gap(-1)/100) + ε                    :2242
pac_ib_nm       = κ_pac_ib·(ln_QN_nm_cyc(-1) − σ_nm·rKB_hat(-1) − ib_hat(-1))            :2296
Δln_ib_level_nm = b0_ib(ib_hat(-1) − ln_ib_level_nm(-1)) + b1_ib Δ(-1) + b2_ib Δ(-2)
                  + pac_ib_nm + b3_ib·Δyhat_nm_dem(-1)/w_qn_nm
                  + λ_kacc·[ (ln_N_eff(-1)+ln_lambdaN(-1)) − ln_K_nm(-1) ] + ε           :2301
uc_k            = (wacc − pibar_au) + 100·δ_k − cg_k + α_CIT·τ_CIT_gap                   :2879
cg_k            = ρ_cg·cg_k(-1) + (1−ρ_cg)(π_ib − π_Q,dom)                               :2887
```

with `σ_nm=0.5366`, `α_nm=0.35`, `b0_ib=0.096`, `b1_ib=0.33`, `b2_ib=0.11`, `b3_ib=0.69`,
`λ_kacc=0.05`, `ρ_ib=0.694`, `ρ_rKB=0.162`, **`a_rKB_uc=60` (free calibration)**,  <!-- [superseded] pre-XM-B2 value, quoted deliberately as the finding -->
`uc_k_ss=2.4739 %/q`, `ρ_cg=0.85`, `α_CIT=uc_k_ss/(1−τ_CIT_ss)=3.534` (structural, P6),
`ω_pib=0.678` (⇒ **import content of business investment = 32.2 %**).

The supply side that closes the loop: `dln_y_star_nm = g_qnm + α_nm·dln_k_nm + (1−α_nm)·(labour
trend) + …` (`:2491`), so `ln_QN_nm_cyc = α_nm·k + (1−α_nm)·ℓ` in de-drifted logs.

---

## 3. Findings

### B1 ⭐⭐ The "Tobin's-Q capital accelerator" contains no user cost — so it is a pure damper on the rate channel

*AUSPAC now*: `λ_kacc·[(ln_N_eff+ln_lambdaN) − ln_K_nm]` `[measured, :2301]`. Under the model's
own CD/CES supply function this expression is proportional to the log **marginal product of
capital** — `y − k = (1−α)(ℓ − k)` — and nothing else. The denominator of `q` is absent.

*References*: PEER-A `qman = MPK / user cost` (A3b) `[stated]`; PEER-B `q_nc = ar_cf_nc / cc_nc`,
with the estimating equation on `(ar_cf − cc)` `[stated]`. **Both AU comparators — the two
models AUSPAC took this channel from — put the user cost in the q object.** The 2026-06-25
adoption note in this repo describes the source channel correctly ("q = MRP-of-capital ÷
user-cost") and then implements the numerator only.

*Consequence, measured.* Solve the block's long run (Δ=0, `ln_ib_level_nm = ln_K_nm` by the PIM,
PAC→0, `ℓ=0`, `ln_QN_nm_cyc = α·k`):

```
0 = b0(αk − σ·rKB − k) + λ(0 − k)
⇒  k = −rKB · b0σ / [ b0(1−α) + λ ] = −0.4583·rKB
```

against the structural CES answer `k = −σ/(1−α)·rKB = −0.8255·rKB`. **λ_kacc cuts the long-run
user-cost elasticity of capital to 0.555× its structural value**, and it does so *because* the
gap it error-corrects is blind to the user cost: when a rate cut lowers desired capital's
denominator, this leg sees only "capital is now scarce relative to labour" and pushes back.

*The fix is exact, not a calibration.* Put the user cost in the gap with loading
`θ_kq ≡ σ_nm/(1−α_nm) = 0.8255`:

```
λ_kacc·[ (ln_N_eff+ln_lambdaN) − θ_kq·rKB_hat − ln_K_nm ]
```

Then `0 = b0(αk − σ·rKB − k) + λ(−θ_kq·rKB − k)` gives `k = −σ/(1−α)·rKB` **exactly, for any
λ_kacc**. λ_kacc returns to being what an accelerator should be — a speed, not a level lever.
The TFP/labour 1:1 property is preserved (set `rKB=0`, `ℓ=1` ⇒ `k=1`, unchanged), and the
"keyed off exogenous desired capital, no self-reinforcement" design intent is *strengthened*:
`ℓ` and `rKB` are both outside the capital loop.

Also note the design note at `:1299` is stale in one respect: it justifies the exogenous keying
by the pre-A2 architecture in which `ib_hat` read `ln_Leff_cyc`. Since A2 (2026-08-01) the EC leg
already reads the capital-inclusive `ln_QN_nm_cyc`, so the self-reinforcement argument no longer
distinguishes the two legs.

### B2 ⭐⭐ `a_rKB_uc = 60` is a free constant standing where a log-linearisation constant belongs — and it is the twin of B1  <!-- [superseded] pre-XM-B2 value, quoted deliberately as the finding -->

*AUSPAC now*: `a_rKB_uc = 60.0; // (calibrated)` `[measured, :1017]`.  <!-- [superseded] pre-XM-B2 value, quoted deliberately as the finding -->

Every reader of `rKB_hat` treats it as the **log** user cost: `ib_hat` carries `−σ_nm·rKB_hat`
(the CES FOC, wp736 eq.63 `−σ·log rKB`), the PAC carries the same, and the reporting
`dln_ib_star_bar` carries `−σ_nm·Δ rKB_hat`. For that reading to hold, the long-run gain of
`rKB_hat` on `uc_k_gap` must be `1/uc_k_ss`:

```
a_rKB_uc/(1−ρ_rKB)/100 = 1/uc_k_ss   ⇒   a_rKB_uc = 100(1−0.162)/2.4739 = 33.875  <!-- [superseded] pre-XM-B2 value, quoted deliberately as the finding -->
```

At 60 the target sees **1.771× the true log-user-cost movement** `[measured]`. This is the same
class of defect P6 fixed for the CIT leg (`alpha_CIT` free 0.02 → structural `uc_k_ss/(1−τ)`);
the main leg was left free.

*Why B1 and B2 must land in one commit.* They currently offset almost exactly:

| | LR `d log K / d log UC` | ratio to structural |
|---|---|---|
| structural (`−σ/(1−α)`) | −0.8255 | 1.000 |
| **AUSPAC today** | −0.8118 | 0.983 |
| B1 alone (q-gap fixed, `a_rKB_uc=60`) | −1.4620 | 1.771 | <!-- [superseded] -->
| B2 alone (`a_rKB_uc=33.875`, q-gap blind) | −0.4584 | 0.555 | <!-- [superseded] -->
| **B1 + B2** | −0.8255 | 1.000 |

`[measured]` Either change on its own moves the long-run rate channel by ±77 % / −45 %. Together
they are long-run neutral to +1.7 % and impact-neutral to +1.7 % (the impact loading on
`rKB_hat(-1)` in `Δln_ib_level_nm` goes `−b0σ = −0.0515` → `−(b0σ+λθ_kq) = −0.0928`, against an
`rKB_hat` that is 0.5645× smaller). **This is a coherence repair, not a re-tuning** — which is
precisely why it is safe to make: the decomposition becomes structural without moving the
model's measured behaviour. Two cancelling errors, one commit or neither (the `w_iad_*` lesson).

### B3 ⭐⭐ The relative price of capital goods has no LEVEL effect on the user cost — only a growth effect

*AUSPAC now*: `uc_k = (wacc − pibar_au) + 100δ_k − cg_k + α_CIT·τ_CIT_gap` `[measured, :2879]`,
where `cg_k` smooths `π_ib − π_Q,dom` — the *growth* of the relative price. There is **no
`P_IB/P_Q` level term anywhere in the user cost** `[measured]`.

*References*: FR-BDF eq.65 multiplies the entire bracket by `P_IB,t/P_Q,t` `[stated]`; ECB-MC's
code multiplies by `DE_Y_ITD(-1) = ITD/YED` `[stated]`; PEER-B divides cash flow by `pibpt·kt(-1)`
`[stated]`; PEER-A carries `rkdman·piman/pkman` in the q denominator `[stated]`. **All four.**

*Gap & why it matters for Australia specifically.* AUSPAC prices business investment goods at
`p_IB_star = ω_pib·pQ_level_nm + (1−ω_pib)·p_M_level` with `ω_pib = 0.678` — i.e. **32.2 % of
Australian business capital goods are imported** `[measured, :1415]`. A permanent real
depreciation therefore raises the real cost of capital goods permanently, and today that
permanent shift reaches desired capital only as a *transitory* `cg_k` blip that decays to zero.
The exchange-rate → imported-capital-goods → investment channel is missing outright. For an
economy whose investment cycle is routinely narrated through the AUD, that is the wrong shape.

*Adoption*: one new stationary definition and one structurally-derived loading, no free
parameter:

```
rp_k = p_IB_level − pQ_level_nm                          % SS = 0 (both SS-0 log-deflators)
uc_k = … + (uc_k_ss/100)·rp_k                            % d UC = UC_ss·d log RP, RP_ss = 1
cg_k = ρ_cg·cg_k(-1) + (1−ρ_cg)·(rp_k − rp_k(-1))        % level and growth share one index
```

`rp_k` is stationary by the model's own construction — `pi_ib` error-corrects to
`p_IB_star_level` at `b_ECM_pib = 0.07`, so `rp_k → (1−ω_pib)(p_M_level − pQ_level_nm)`, the real
import price `[measured, :3148]`. Re-pointing `cg_k` from `π_Q,dom` to `Δ pQ_level_nm` is
deliberate: the level and the growth of *one* relative price should not be measured against two
different deflators, and the non-mining **market** VA price is the correct denominator for the
non-mining business CES FOC (it also preserves P6's stated motive — mining is still excluded, so
a ToT windfall still cannot spike the user cost).

Magnitude `[measured]`: loading `uc_k_ss/100 = 0.0247`. A 10 % rise in `rp_k` ⇒ `uc_k` +0.247 %/q
⇒ `log UC` +0.0999 ⇒ desired capital −8.25 % — i.e. a unit-ish elasticity of capital to the
relative price of capital goods, which is what eq.63/65 imply. A 10 % real depreciation moves
`rp_k` by ≈3.2 and capital by ≈−2.6 %.

### B4 ⭐ The capital-gains term is missing its `(1−δ)` weight

*AUSPAC now*: `− cg_k` `[measured, :2879]`. *ECB-MC*: `− (1−DE_BU_D_ITR/100)·DE_HGPDR/400`
`[stated]`; *ECB-BASE* eq.10: `−(1−δ)·Δrp` `[stated]`. Free to fix, worth −1.34 % on the term.
Bundled with B3 because it touches the same line.

### B5 — The two-agent convex weight: divergence, not defect `[stated]`

ECB-MC eq.12 and its code split `Δib` as `γ·[PAC block] + (1−γ)·[Δy accelerator]`; FR-BDF
describes the same "firms that do not fully optimize" term. AUSPAC has the accelerator as a free
**additive** term, `b3_ib·Δyhat_nm_dem(-1)/w_qn_nm` `[measured, :2301]`. Since `b0_ib`, `b1_ib`,
`b2_ib` are estimated/calibrated freely rather than as `γ·a_k`, the two parameterisations are
observationally equivalent; imposing the convexity would only re-label. The **regressor** already
matches the family exactly — a *lagged de-trended output growth rate*, which is ECB-MC's
`θ^ib·Δy_{t-1}` (eq.12) `[stated]`. Note-and-park.

### B6 — The Fisher deflator is a trend anchor where the family uses an expectation `[stated]`

`uc_k` deflates the nominal WACC with `pibar_au`, the slow inflation anchor
(`λ_pibar` reversion, `ω_pibar = 0.30` on realised inflation) `[measured, :2396]`. ECB-MC uses
`DE_EHIC`, expected consumer inflation; FR-BDF uses `PV(π_Q)_{t|t-1}` from E-SAT. Under a
persistent inflation shock AUSPAC's real user cost therefore rises more than the family's would.
A `pv_piQ` object would need a new belief-companion PV literal (regen), which is the expensive
end of the scale. **Note-and-park**; flagged as the first suspect if the real-rate leg of the
monetary IRF ever looks too strong.

### B7 — Target on potential vs actual output: settled by A2, recorded here for completeness

ECB-MC's `DE_BU_OITR` reads **actual** `DE_YER` `[stated]`; FR-BDF eq.63 reads `q_t`, market
value added `[stated]`. AUSPAC reads `ln_QN_nm_cyc`, capital-inclusive potential — the A2 ruling
(register §1.-3), with the demand impulse carried by `b3_ib` instead. Not re-opened.

### B8 — Mining: closed, and correctly

The 2026-08-08 cross-model pass proposed a slow hurdle-rate smoother for `ib_m_hat` (PEER-A's
`RRMINT`, PEER-B's real-10y `cc_min`). It was **tested and failed** in the P0–P7 run — "the
comparators' claim is now properly nested and fails, `sigma_ibm`=0 stands" (register §1.-22)
`[stated]`. Do not re-chase. Nothing in this pass's reading of `7.investblock.prg` or A2b–A2e
changes that verdict.

---

## 4. Defect found outside the model: Appendix B's business-investment entries are placeholder-grade

`documentation/rdp/appendix/B_parts/B05_business_investment.tex` `[measured]` — **four of the
block's core entries do not describe the live equations.** This is the third instance of the
same class (`c_hat`, then both housing entries); `check_appendix_b.py` is coverage/naming only
and cannot see it.

| tag | claims | live equation |
|---|---|---|
| B.BI.1 `ln_ib_level_nm` | `ln IB = ln IB(-1) + Δln ib` — a vacuous accumulator | the full PAC/ECM at `:2301` |
| B.BI.2 `ib_hat` | `b0_ib(ln_QN_nm_cyc − ib_hat(-1)) + b1_ib Δln ib(-1)` — a mangled short-run equation under the target's name | `ρ_ib·ib_hat(-1) + (1−ρ_ib)(ln_QN_nm_cyc(-1) − σ_nm·rKB_hat(-1)) + ε` at `:2236` |
| B.BI.4 `dln_ib_m` | `ρ_ibm Δ(-1) + α_ibm,pcom·pcom_gap(-1) + …` — no EC leg; invents a parameter that does not exist | `b0_ibm(ib_m_hat(-1) − ln_ib_m_cyc(-1)) + b1_ibm Δ(-1) + PAC + b3_ibm·dln_pcom/100 + ε` at `:2465` |
| B.BI.5 `ib_m_hat` | `b0_ibm(⋯) + ⋯ + ε_ib,m` — ellipsis placeholder, wrong shock, wrong parameter | `θ_ibm_cf·cf_ibm_gap/100 − σ_ibm·i_gap/100 + ln_Leff_cyc` at `:2452` |

So the published paper contains **no correct statement of the business-investment equation**:
the error-correction, the PAC term, the accelerator and the `λ_kacc` leg are all absent. Fixed
in this pass.

---

## 5. Cleanup found in passing

`a_ib_CIT = −0.011` (`:1015`) is declared, assigned, and **referenced by no equation** — the
comment says so itself. A dead parameter surviving a "21 dead params removed" sweep. Deleted.

---

## 6. What was adopted, and what the battery said

| id | change | kind | status |
|---|---|---|---|
| **XM-B1** | user cost enters the `λ_kacc` q-gap at `θ_kq = σ_nm/(1−α_nm) = 0.8255` | structural, derived | **ADOPTED** |
| **XM-B2** | `a_rKB_uc` derived `= 100(1−ρ_rKB)/uc_k_ss = 33.875` (twin of B1) | structural, derived | **ADOPTED** |
| **XM-B3a** | `rp_k = p_IB_level − pQ_level_nm`; `cg_k` re-pointed to `Δrp_k` so the level and the growth of one relative price share one deflator | structural | **ADOPTED** |
| **XM-B3b** | that relative price entering `uc_k` as a LEVEL at `uc_k_ss/100` | structural, derived | **BUILT, MEASURED, SWITCH-GATED OFF** (`chi_rpk = 0`) — ruling owed |
| **XM-B4** | `(1−δ_k)` weight on `cg_k` | structural, derived | **ADOPTED** |
| **XM-B5** | Appendix B B.BI.1/2/4/5 rewritten; `rp_k` added; RDP §6 refreshed through A2/P6/XM-B | paper | **LANDED** |
| **XM-B6** | `a_ib_CIT` deleted | cleanup | **LANDED** |

No free parameter is added by any adopted change: `θ_kq`, `a_rKB_uc` and the `rp_k` loading are
all functions of parameters the model already carries. Dimensions 433/93/734 → **434/93/735**.

### 6.1 Why XM-B3b ships off

It is the best-supported change in the pass — all four references carry it — and it works
exactly as derived. The probe (`dynare/diagnostics/xmB_totperm_probe.m`, `eps_tot_perm` ×10)
traces the chain and every link matches the algebra `[measured]`:

```
rp_k -0.254 %  ->  uc_k -0.0079 %/q  ->  rKB_hat -0.003148   (= -0.0079/2.4739, the log-UC move EXACTLY)
                                     ->  ln_K_nm +0.2599 %   (= -theta_kq * rKB_hat, EXACTLY)
                                     ->  ln_QN_nm_cyc +0.0910 % (= alpha_nm * ln_K_nm, EXACTLY)
```

The cost is elsewhere. Giving a **permanent** ToT shock a **permanent** hold on the relative
price of capital goods gives it a permanent hold on the capital stock, hence on potential —
and imported machines raise capacity without raising GDP in the quarter they are bought, so
with `theta_dem = 0` nothing forces demand-side output to follow potential up. `check_bk_var`'s
`eps_tot_perm` reversion leg therefore moves from **0.025/0.277 = 9.1 %** of peak to
**0.029/0.273 = 10.5 %**, over the gate's 10 % threshold `[measured]`.

Three things make this a ruling rather than a defect:
1. The residual **settles** — flat from Q400 to Q6000, `max|eig(T)| = 1.000000`. It is a level
   wedge, not divergence, and the gate leg is a divergence detector.
2. It is **pre-existing**. The incumbent model already sat at 9.1 %, one tenth of a percentage
   point from failing this leg. XM-B3b enlarges it by 14 %; it does not create it.
3. The wedge it enlarges is the demand-vs-value-added wedge of register §1.-20, which is
   **closed** ("the program is at its designed stop line", "do not re-chase").

At `chi_rpk = 0` the model is bit-identical to the B1+B2+B4 vintage, which the full battery
passes. Flipping to 1 is a one-line change and a re-run.

### 6.2 Battery result at the shipped calibration `[measured]`

| gate | result |
|---|---|
| `check_bk_var` (REGIME=0) | **PASS** — backward=1 ss=1 eig=1 irf=1 nom=1 revert=1 nonmon=1 |
| `check_bk` (HYBRID, REGIME=2) | **PASS** — bk 3==3; eigen re-pinned 1.090871168 → 1.090849322 (−2.00e-05 rel) |
| `check_bk` (full-MCE, REGIME=1) | **PASS** — bk 11==11; R1 2.221156931 → 2.221157629 (+3.14e-07 rel, inside tol) |
| `check_gn_residuals` | **PASS** — identity max deviation 1.11e-16; the ib GN residual is untouched (b0/b1/b2 and the h-vector are not in this pass) |
| C21 fragility register | baselines healthy both regimes (R0 reversion 0.0001/0.10, overshoot 0.0142/0.25) |
| `repin_irf` + `derive_nominal_pins` + `derive_supply_pins` | **PASS 4/4 and 3/3**; pop→GDP 1.007, hours→GDP 1.008 unchanged |
| `irf_uncertainty_bands` | pin inside the 16–84 band (p58) |
| Checks E / F / G / I, Appendix B, Appendix C/D | **PASS** (9/9, 6/6, 39 dimension claims) |
| `find_dead_names` | 0 dead params/endo/exo — confirms the `a_ib_CIT` deletion |
| Tier-3 sync | **OWED at commit** (needs a clean tree) |

The headline is how little moved. The 100bp monetary trough goes −0.5354 % → −0.5336 % (VAR)
and −0.4885 % → −0.4949 % (full MCE); the regime ordering is unchanged. That is the point: B1
and B2 were built to be long-run and impact neutral, and they measure as such. What changed is
that the rate channel's decomposition is now derived from the CES first-order condition instead
of resting on a free 60 that happened to cancel a damper.

The one visibly moved pin is `dln_ib` under a 1pp cost-push shock, −0.197 % → −0.330 % at Q3
`[measured]` — the investment response to a supply shock, which is exactly the margin the
user-cost repair governs.
