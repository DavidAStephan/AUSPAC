<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 9e5ba48a39e6 | written 2026-09-02 -->

# D — Cross-model IRF comparison: the dd-twin, AUSPAC production, and the class

**Purpose.** Anchor a workflow for getting `dd_twin/` to produce economically sensible IRFs
"broadly in line with its class". This document assembles, shock by shock, what the twin does,
what production does in all three expectation regimes, and what the reference models publish —
then says where each of the three AUSPAC objects sits against the class, and where production
itself is the outlier.

> ⚠ **CLAUDE.md's standing ruling applies to everything in §2.** *Comparator bands are WARNINGS,
> not blockers.* A number outside a class band is **not a defect by that fact alone**. The
> obligation is to re-verify, state plainly that it is outside and by how much, and record why the
> model produces it. There is **no obligation to tune back into a band** — doing so against a
> significant estimate would violate the standing "never impose a stylised fact" rule. Nothing in
> this document is a gate wall. The gate walls (`check_bk*` SANE magnitude, nominal bounds,
> reversion, FX sign/phase, BK determinacy, identity residuals, every ratchet pin) are a different
> object and are untouched here.

---

## 0. Provenance, units, and what is actually comparable

### 0.1 Sources, by class of claim

| row | source | status |
|---|---|---|
| **TWIN R0** | `dd_twin/parity/equivalence_legs.csv` + `equivalence_report.txt` (run stamp 2026-09-02 16:57:23), `monetary_irf_report.txt` (16:37:24), `shock_battery_report.txt`, `biphasic_legs.csv` | `[stated]` — artefact numbers |
| **TWIN PF** | `dd_twin/parity/pf_monetary_irf_report.txt` (16:48:10), `pf_e2_e3_report.txt` (16:48:57) | `[stated]` — **monetary shock only**; the PF harness runs no other shock |
| **PROD R0/R1/R2** | `research/comparators/standard_shocks_2026-08-19/csv/*.csv` (written 2026-08-20 09:17) and `dynare/pins/CURRENT_IRF_PINS.txt` (mtime 2026-08-20 11:41:26) | `[stated]` — the two agree; cross-checked at 3.5e-05 by the twin's own instrument |
| PROD, term-premium & cost-push only | `research/comparators/standard_shocks_2026-08-19/auspac_shock_matrix.txt` (2026-08-19 07:33) + pins | `[stated]`, **but see §5.1 — the matrix and the pins disagree on `ln_IB` and on nothing else** |
| **FR-BDF 2019 (wp736)** | `references/wp736.pdf` Figs 5.2.1–5.2.7 (pp.106–115), 6.2.2 (p.119), 6.2.5 (p.123), A.2 (p.139) | **`[vec]`** — numeric extraction from the PDFs' vector path data, axis-calibrated; validated against seven text-printed values (e.g. §5.2.1's printed "−0.15 % GDP, +0.1 pp unemployment, −0.10 pp VA inflation, long rate +0.16 pp, NEER +0.40 %" returns −0.147/+0.110/−0.103/+0.156/+0.399). Treat as ±0.002 abs |
| **FR-BDF 2026 (WP1044)** | `references/FR-BDF-update.pdf` Figs 4.1.1–4.7.1 (pp.94–105), 5.1.1 (p.104), 6.4.5 (p.115), Table 6.4.1 (p.118) | **`[vec]`** / `[stated]`. ⚠ **This is a different, newer paper — "Re-estimated FR-BDF", not an addendum.** It drops wp736's cost-push and labour-efficiency shocks and adds an exchange-rate and a public-wage shock |
| **ECB-BASE (WP2315)** | `references/ecb-base.pdf` Figs D.3/D.7/D.8/D.9, pp.111/115/116/117 | `[read]`, ±0.01, re-verified this session at 400 dpi |
| **ECB-(RE)BASE (WP2965)** | `references/ecb-re-base.pdf` Figs 2/3 pp.34–35, Fig 10 p.42, Fig 12 p.44 | `[read]`, ±0.02; **the 2026-08-18 document's Fig 2/3 reads are corrected in §5.4** |
| **ECB-MC (WP3119)** | `references/ecb-mc.pdf` Figs 9–13, pp.64–68 | `[read]`; ⚠ **BMEs, not IRFs** — §0.4 |
| **MARTIN / DINGO** | `references/RBA_mon_transmission.pdf` = **RBA Bulletin, April 2025**, Mulqueeney/Ballantyne/Hambur, Graphs 1–7 pp.11–14 | `[read]`, ±0.01 |
| **RBA-DSGE (RSH)** | `references/rba-dsge.pdf` = **RDP 2015-07** Rees/Smith/Hall, Figs 2/4/6 pp.25/28/30 | `[read]`/`[stated]` |
| **DINGO ("Reno")** | `references/dsge-aus.pdf` = **RDP 2018-04** Gibbs/Hambur/Nodari, Figs 9–13 + App B/C | `[read]`/`[stated]` |
| **PEER-B** | `references/peerb/peerb.pdf` + the `.prg` blocks | **publishes NO IRFs at all** — §0.5 |
| **PEER-A** | `references/peera/*` | **publishes NO IRFs and NO coefficients at all** — §0.5 |

⚠ **The three RBA-lineage PDFs are not what their filenames suggest, and MARTIN is not in the
repo.** `RBA_mon_transmission.pdf` is the 2025 Bulletin (which *reports* MARTIN and DINGO IRFs);
`rba-dsge.pdf` is RDP 2015-07 (RSH); `dsge-aus.pdf` is RDP 2018-04 (DINGO). The MARTIN technical
paper is **cited only** — no PDF exists here, so every "MARTIN RDP" number in the repo (GDP
−0.80 %, unemployment +0.30 pp, 100 bp held four quarters) is `[unverified]` and marked so below.
`research/comparators/MONETARY_PRICE_IRF_COMPARISON_2026-06-21.md:305` maps two of the three files **backwards**
and swaps MARTIN's and DINGO's inflation troughs (§5.2).

### 0.2 Units

Level legs are % deviation from baseline (fraction-class ×100). Rates are marked: `pp ann.` =
annualised percentage points (`%/q` ×4); `%/q` = quarterly. CPI is stated per row as **q/q** or
**y/y** — they are not interchangeable and the class publishes y/y almost exclusively.
`RER`/`s_gap`/NEER: **AUSPAC's convention is negative = appreciation; FR-BDF's is positive =
appreciation.** Cells read `value (quarter)`; `n/a` = not published.

### 0.3 Shock normalisations — these differ, and the differences are large

| shock | TWIN + PROD (the battery normalisation) | class |
|---|---|---|
| **(1) policy** | `eps_i` → `i_au` **+0.25 %/q at Q1 = +100 bp ann.**, one quarter, then the estimated rule (`lambda_i = 0.9576`) | FR-BDF: one-period +100 bp, E-SAT persistence λi **0.92** (2019) / **0.89** (2026). ⚠ **wp736 §6.2's regime comparison is a −100 bp EASING** — sign-mirrored, and the repo has never recorded this. ECB: 100 bp, own rule after. RBA Bulletin: 100 bp **one quarter**, own rule after — the same convention as AUSPAC. RSH: median cash-rate response = 100 bp on impact. **ECB-MC: +100 bp SUSTAINED FOUR YEARS with the rule OFF** — not comparable |
| **(2) government** | `eps_g` scaled so `ln_G` peaks at **+1 % of GDP** (`w_gc = 0.20`; `ln_G` peak +5.00 % @Q6). **Transitory — G reverses and is negative by Q20** | **FR-BDF: +1 % of GDP ex post, ρ = 0.9 — also transitory, and therefore the ONLY like-for-like fiscal comparator.** ECB-(RE)BASE Fig 12: +1 % of GDP **SUSTAINED 200 periods**. ECB-MC Fig 13: +1 % of GDP, rule off. **ECB-BASE: no fiscal shock at all** |
| **(3) exchange rate** | `eps_s` → RER **−10 % at Q1**, then `rho_s` decay | **FR-BDF WP1044 §4.3: 10 % euro appreciation held 8 q then ρ = 0.9** (NEER +5.67 at impact). ECB-MC Fig 11: +10 % NEER **sustained 4 y, policy frozen**. RSH: risk-premium shock = initial 10 % nominal appreciation. DINGO App C: +10 % unanticipated nominal appreciation. **ECB-BASE / ECB-(RE)BASE: none** |
| **(4) commodity / ToT** | `eps_tot_perm` → `pcom_bar` **+10 % PERMANENT** | RSH §4.3: **temporary** +10 % resource prices. DINGO App B: +10 % commodity prices. FR-BDF and ECB-(RE)BASE publish an **OIL** shock (+10 % Brent, 8 q) — a terms-of-trade **LOSS**, the mirror image. PEER-B (code): +1 % ToT → +0.5 % TWI appreciation |
| **(5) world demand** | `eps_wdr` → `ln_wdr` **+1 % PERMANENT** (I(1), so a one-off `eps_wdr = 0.01` is a permanent level) | **ECB-BASE Fig D.8 is the ONLY like-for-like** (permanent +1 %). ⚠ **FR-BDF's foreign-demand shock is a one-off +1 % with ρ = 0.9 — transitory, half-life ≈ 6.6 q — and is NOT a comparator for this leg.** ECB-MC Fig 12: +1 % sustained 4 y, rule off |
| **(6) cost-push** | `eps_pQ_nm` = 1 pp, landing **+2.66 pp ann. on `piQ` at impact** — **PRODUCTION ONLY, no twin counterpart** | ECB-BASE Fig D.9: +1 pp on annual GDP-deflator inflation. **FR-BDF wp736 §5.2.6: a markup shock sized so the VA price rises 1 % on impact.** ⚠ **Dropped from WP1044** |
| **(7) inflation target** | `eps_pibar_au` → `pibar_au` **+0.25 %/q at Q1 = +1 pp ann.** | **NO reference model publishes one.** Verified absent from wp736, WP1044, WP2315, WP2965, WP3119 and all three RBA PDFs |
| **(8) term premium** | `eps_tp` = **+100 bp on `i_10y`** — **PRODUCTION ONLY, no twin counterpart** | FR-BDF §5.2.2 / §4.2: +100 bp on the annualised long rate, short rate held. ECB-BASE Fig D.7: 100 bp. ECB-MC Fig 10: sustained 4 y, rule off |

**Three normalisation facts do most of the damage to naive comparisons.** (a) Production's fiscal
shock is **transitory**; ECB's is **sustained**; **FR-BDF's is transitory and is the right
comparator** — a fact the repo's fiscal comparisons have never used. (b) Every ECB-MC panel freezes
the policy rule and the exchange rate ("partialization", WP3119 p.29 fn.12, which states outright
that *"Standard IRFs for this model will be included in a forthcoming companion paper … Only in
that extended setting IRFs can be meaningfully interpreted"*). ECB-MC is a **bracket**, never a band
edge on its own. (c) FR-BDF's world-demand shock is transitory and must not be used against
`eps_wdr`.

### 0.4 Peak statistics cannot distinguish a sign error from a phase difference

Every table below reports **peak by max |·|**. Memory records this trap (§1.-269: a peak-and-quarter
statistic cannot tell "wrong sign" from "missing transient") and it fires again here, hard. On the
fiscal shock, production's imports peak **−0.533 @Q15** but reach **+0.470 @Q4**; the twin's peak
**+0.366 @Q4** with a tail **−0.288 @Q23**. Both models have both lobes; the verdict "WRONG SIGN"
is an artefact of which lobe is larger. `dd_twin/parity/biphasic_legs.csv` carries the alternate
lobe for every leg, and **13 of the twin's 21 apparent sign flips carry `alt_gain = 1`** — the
correctly-signed lobe is present, it is simply not the peak. §3.1 separates the two cases.

### 0.5 peer AU models publish nothing quantitative — this is a definitive finding

- **PEER-B** (`references/peerb/peerb.pdf`, 71 pp): the entire paper contains **one Chart, one Figure,
  one Table, two Boxes**, and the Chart is a *forecast*, not a shock. The abstract says so:
  *"Further details on the model's equations, empirical properties and dynamics will be published
  over time"* (PDF p.5). The only quantitative simulation claim in the paper is that the fiscal
  rule closes a debt gap in **about 10 years** (PDF p.37). `[read, definitive]`
- **PEER-A**: the Short Overview is 8 pages with **zero numbers**; the Equation Listing (3,165
  lines) returns **0 hits** for `simulat|shock|multiplier|impulse|response`. Outlook Economics'
  own substitute is the assertion that *"a fiscal or monetary policy change in PEER-A … gives
  similar results to the original TRYM model"* (Overview p.1) — and the TRYM archive is **not
  vendored**. `[read, definitive]`

⚠ **Correction owed to `research/comparators/cross_model_comparison_2026-08-08/SYNTHESIS.md:92`** — *"no
coefficient values exist for … PEER-B (estimates live outside the vendored `.prg`)"* is true of the
freely-estimated `c(i)` but **false as a blanket claim**: ~40 imposed/calibrated values are in the
shipped `.prg` files. They are the only PEER-B rows this document can carry.

**Consequence for the workflow this document anchors: the class provides a full band for the
monetary, exchange-rate, fiscal, oil/commodity, cost-push and term-premium shocks; a
single-source band (ECB-BASE) for permanent world demand; and NO band at all for the
inflation-target shock or for employment/unemployment on any Australian model.**

---

## 1. The tables

Rows: `TWIN R0` · `TWIN PF` · `PROD R0` · `PROD R2` · `PROD R1` · then the class.
`—` = the row's model does not run this shock. All AUSPAC cells `[stated]`; FR-BDF cells `[vec]`;
other class cells `[read]` unless marked.

### 1.1 Shock (1) — +100 bp policy rate, one quarter

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Exports | Imports | Unempl. (pp) | CPI infl. | GDP defl. / VA price | Policy rate | 10 y (pp ann.) | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN R0** | **−0.777 (14)** | −1.326 (19) | −3.792 (10) | −0.813 (6) | **−0.070 (16)** | −1.488 (14) | +0.167 (7) | −0.031 %/q (15) | n/a (NULL leg) | +1.00 ann. (1) | **+0.485 (1)** | **−0.127 (7)** |
| **TWIN PF** | −0.363 (11) | −0.468 (13) | −2.108 (9) | −0.460 (5) | n/a | n/a | +0.042 (5) | −0.010 %/q (9) | n/a | +1.00 ann. (1) | +0.485 (1) | −0.129 (8) |
| **PROD R0** | −0.636 (9) | −0.728 (10) | −2.157 (11) | −0.905 (7) | −0.565 (9) | −0.948 (10) | +0.261 (10) | −0.075 %/q (5) · **−0.273 y/y (7)** | −0.103 %/q (4) = −0.412 ann. | +1.00 ann. (1) | +0.206 (2) | −1.320 (8) |
| **PROD R2** | −0.701 (9) | −0.745 (10) | −2.447 (10) | −0.929 (7) | −0.681 (9) | −1.001 (10) | +0.293 (10) | −0.075 %/q (5) · −0.278 y/y (7) | −0.098 %/q (4) | +1.00 ann. (1) | +0.261 (1) | −1.567 (7) |
| **PROD R1** | −0.599 (8) | −0.527 (8) | −2.321 (10) | −0.970 (6) | −0.780 (8) | −0.789 (9) | +0.224 (9) | −0.095 %/q (4) · −0.306 y/y (4) | −0.135 %/q (3) | +1.00 ann. (1) | +0.275 (1) | −1.750 (7) |
| **FR-BDF 2019 VAR** | **−0.147 (11)** | −0.152 (14) | −0.667 (12) | −0.641 (13) | −0.163 (7) *(then +0.340 @Q35)* | −0.278 (10) | **+0.110 (12)** | **−0.082 y/y (13)** | VA −0.103 y/y (13) | +1.00 (1) | **+0.156 (2)** | +0.399 (2) *appreciation* |
| **FR-BDF 2026 VBE** | −0.211 (t8) | −0.171 (t13) | −0.712 (t9) | −0.813 (t10) | −0.273 (t6) | −0.247 (t10) | +0.129 (t10) | −0.054 y/y (t10) | wage −0.075 y/y | +1.00 (t0) | **+0.108 (t0)** | +0.722 (t0) |
| **FR-BDF 2026 MCE** | −0.276 (t5) | −0.137 (t3) | −0.731 (t6) | −0.600 (t7) | −0.553 (t6) | −0.326 (t6) | +0.216 (t8) | −0.115 y/y (t3) | — | +1.00 | **+0.251 (t0)** | **+1.477 (t0)** |
| **FR-BDF 2026 Hybrid** | **−0.341 (t8)** *(deepest)* | −0.245 (t14) | −1.010 (t8) | −1.160 (t10) | −0.560 (t6) | −0.410 (t10) | +0.174 (t11) | −0.101 y/y (t3) | — | +1.00 | +0.251 (t0) | +1.477 (t0) |
| ECB-BASE (bwd) | −0.535 (7) | −0.275 (4) | −2.13 (9) *(TOTAL inv.)* | n/a | −0.39 (9) | −0.74 (6) | empl. −0.255 (8) | −0.15 y/y | −0.325 ann. (5) | 100 bp | +0.245 (4) | **−1.73 (8–9)** |
| ECB-(RE)BASE bwd | **−0.68 (9)** | ~−0.30 | −3.3 (10) | n/a | n/a | n/a | empl. −0.15 | −0.15 y/y | −0.115 ann. | 100 bp | +0.27 hump (7) | −0.85 (3) |
| ECB-(RE)BASE bwd+fin+UIP | −0.56 (8) | −0.23 (2) | −3.2 | n/a | n/a | n/a | empl. −0.12 | −0.13 y/y | −0.11 ann. | 100 bp | +0.22 (1) | **−2.4 (impact)** |
| ECB-(RE)BASE full MCE | −0.38 (8) | −0.12 (2) | −2.6 | n/a | n/a | n/a | empl. −0.08 | ~−0.10 y/y | −0.07 ann. | 100 bp | +0.22 (1) | −2.4 (impact) |
| ECB-MC ⚠ *sustained 4 y, rule off* | −0.50…−0.95 (16) | −0.56…−0.82 | −2.75…−5.2 | n/a | **+0.08…+0.21** | −0.47…−1.52 | empl. −0.27…−0.88 | HICP **level** −0.19…−0.37 | defl. level −0.31…−0.66 | frozen | n/a | frozen |
| **MARTIN** | **−0.45 (3)** | contrib. −0.145 | contrib. −0.09 | contrib. −0.06/−0.08 (4–6) | n/a | contrib. **−0.19 (imports RISE)** | n/a | **−0.105 pp y/y trimmed (6–7)** | n/a | +100 bp → **crosses 0 @Q4, −30 bp @Q6** | n/a | channel only: ≈60 % of GDP resp. |
| **DINGO** (Bulletin) | −0.50 (6–7) | contrib. −0.11 | contrib. **−0.33** | contrib. −0.13 | contrib. −0.04 | contrib. **+0.09 (imports FALL)** | n/a | −0.157 pp y/y trimmed (4) | n/a | 100 bp, monotone decay | n/a | channel ≈20–25 % |
| **RBA-DSGE (RSH)** | **−0.6 (3–4)** `[stated]` | −0.29 (3–4) | −2.9 (4) | n/a | **+0.4 impact**, −0.3 (20) | −0.75 (3–4) | **none published** | −0.24 pp ann. (0–1) | n/a | +1.00 impact | n/a | **+1.05 % appreciation, impact** |
| **DINGO (RDP 2018-04)** | −0.4 (5) `[stated]` | n/a | n/a | **−2.5 %** `[stated]` | n/a | n/a | **none published** | −0.31 pp ann. (2) | n/a | 100 bp | n/a | n/a |
| MARTIN RDP `[unverified]` | −0.80 (6) | n/a | n/a | n/a | n/a | n/a | **+0.30** | <−0.20 | n/a | 100 bp held 4 q | n/a | n/a |
| PEER-B | **no IRF published** — rule `Δi = 0.3(i*−i₋₁) − Δ²(u−u*)`, `i* = r*+π+(π−π*) −2(u−u*)`; **10 y loads only 0.1 on the cash rate** (`15.finblock.prg:134`); mortgage rate = cash rate **1:1, instant** (`:108`) `[read]` | | | | | | | | | | | |
| PEER-A | **no IRF and no coefficient published** | | | | | | | | | | | |

**Notes.** MARTIN/DINGO expenditure cells are **contributions to the GDP deviation**, not component
responses — a −0.19 imports *contribution* means imports **rose**. That sign is the two models'
headline disagreement and is `[stated]` in the Bulletin text (p.12). The Bulletin's own stylised
range, `[stated]` p.11: *"most models estimate the peak impact of policy occurs after around one to
two years … estimates of the peak effect range from **¼ to 1 per cent for GDP**, and **⅛ to ½
percentage points for inflation**."* ⚠ **This refutes the band the task prompt supplied**
("MARTIN GDP trough ≈ −0.5..−0.7 % and CPI ≈ −0.2..−0.3 pp"): the verified MARTIN reads are
**−0.45 %** and **−0.105 pp**. The −0.5..−0.7/−0.2..−0.3 figures belong to RSH and to the
`[unverified]` MARTIN RDP.

**Regime ordering across the three model families** (GDP trough, shallowest → deepest):

| family | ordering | VAR→financial-fwd step | net VAR→full-MCE |
|---|---|---|---|
| **ECB-(RE)BASE** (corrected reads, §5.4) | full MCE −0.38 < bwd+fin+UIP −0.56 < Hybrid −0.59 < backward −0.68 | **−18 % (dampens)** | **−44 %** |
| **FR-BDF 2019** (Fig 6.2.2, an easing) | VAR-based 0.148 < MCE 0.190 < Hybrid 0.281 | **+90 % (amplifies)** | **+28 %** |
| **FR-BDF 2026** (Fig 5.1.1, a tightening) | VBE −0.211 < MCE −0.276 < Hybrid −0.341 | **+61 % (amplifies)** | **+31 %** |
| **AUSPAC, this vintage** | R1 −0.599 < R0 −0.636 < R2 −0.701 | **+10.2 % (amplifies)** | **−5.8 %** |

**The two references genuinely disagree, across two FR-BDF vintages seven years apart, so the
disagreement is not an artefact of one figure.** AUSPAC currently takes FR-BDF's *sign* on the
financial step (HYBRID deepest) and ECB's *sign* on the net step (MCE shallowest) — an ordering
that matches neither exactly — and its fan is **⅐ of ECB's and ⅙ of FR-BDF's**.

### 1.2 Shock (2) — government consumption +1 % of GDP

⚠ **FR-BDF is the like-for-like row** (+1 % of GDP ex post, ρ = 0.9 — transitory, like AUSPAC's).
ECB-(RE)BASE's is **sustained 200 periods** and ECB-MC's freezes the policy rule. Early-lobe values
are given for AUSPAC where the peak sits in the reversal phase.

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Exports | Imports | Unempl. (pp) | CPI infl. | Policy rate (pp ann.) | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN R0** | +0.891 (5) | −0.358 (24) | **+0.348 (30)** [tail −0.334 (16)] | **+0.110 (2)** [tail −0.065 (17)] | −0.017 (3) | **+0.366 (4)** [tail −0.288 (23)] | −0.120 (5) | −0.039 %/q (2) | **−0.056 (23)** [hump +0.042 (9)] | **+0.008 (27)** |
| **TWIN PF** | — | — | — | — | — | — | — | — | — | — |
| **PROD R0** | +0.986 (5) | −0.604 (13) [early +0.130 (29)] | −0.704 (14) [early **+0.695 (26)**] | −0.211 (13) [early +0.120 (2)] | −0.058 (19) | −0.533 (15) [early **+0.470 (4)**] | −0.315 (5) | −0.007 %/q (14) · Q1 −0.00005 | +0.249 (11) | −0.128 (17) |
| **PROD R2** | +0.956 (5) | −0.616 (13) | −0.896 (13) | −0.199 (12) | −0.121 (8) | −0.551 (15) | −0.309 (5) | −0.003 %/q (31) | +0.237 (11) | −0.273 (9) |
| **PROD R1** | +0.846 (5) | −0.504 (11) | −0.472 (12) | −0.334 (13) | +0.246 (26) | −0.318 (14) | −0.250 (5) | +0.051 %/q (22) | +0.192 (11) | −0.641 (13) |
| **FR-BDF 2019** *(transitory, ρ=0.9)* | **+1.151 (Q1)**, turns **negative ~Q19**, min −0.205 (28) | **+0.342 (2)**, min −0.235 (40) | **+1.319 (5)** | +0.813 (4), min −0.603 (31) | **−0.826 (19)** | **+1.126 (Q1)** | **−0.443 (6)**, then +0.154 (24) | **+0.445 y/y (5)** · VA +0.552 (5) | **0 (no ECB response to French inflation)** | REER +0.967 (12) |
| **FR-BDF 2026** *(transitory, ρ=0.9)* | **+0.855 (t0)**, negative after 18 q | −0.146 (t40) | +0.576 (t2) | +0.457 (t2) | −0.281 (t19) | +0.407 (t0) | −0.190 (t5) | **+0.190 y/y (t4)** | 0 | TB/GDP −0.158 (t0) |
| ECB-BASE | **NO FISCAL SHOCK** `[stated]` WP2315 §4.2 p.47: *"All impulse response functions are computed under exogenous fiscal and external blocks."* | | | | | | | | | |
| ECB-(RE)BASE bwd+fin+UIP *(sustained)* | **+1.20 (3)** → +0.36 (40) | +0.08 (5) → **−0.72 (40)** | +0.85 (2) → −0.78 (19) | n/a | n/a | n/a | empl. +0.21 (5) → **−0.51 (20)** | **+0.19 y/y (10)** | +0.28 (12) | **flat 0 (exogenous)** |
| ECB-(RE)BASE Hybrid | +1.24 (3) → +0.58 | +0.10 (4) → −0.75 | +0.85 (2) → +0.80 (40) | n/a | n/a | n/a | ≈ backward | +0.147 y/y (8) | +0.22 (6) | flat 0 |
| ECB-(RE)BASE full MCE | +1.15 (3) → +0.58 | +0.09 (5) → −0.26 | +0.55 (3) → −0.53 (22) | n/a | n/a | n/a | empl. +0.23 (6) → −0.03 | +0.185 y/y (12) | +0.28 (14) | flat 0 |
| ECB-MC ⚠ *rule off* | +0.85…+1.22 (1) → **+1.42…+2.15 (16)** | +0.93…+1.52 | +3.4…+5.5 | n/a | **−0.60…−0.83** | **+0.30…+1.90** | empl. +0.75…+1.32 | HICP level +1.00…+1.53 | **frozen** | frozen |
| MARTIN / DINGO / RSH | **none** — the Bulletin *holds public demand at baseline* (endnote 8); RSH has ε_g in the variance decomposition only; DINGO's fiscal block is passive `[stated]` | | | | | | | | | |
| peer AU models | no IRF. PEER-B's rule `Δτ^HH = −0.007(B/Y−B*) − 0.12·Δ(B/Y−B*)` is **commented out in the shipped code** (`16b…prg:118`) `[read]` | | | | | | | | | |

**Implied peak multipliers per +1 % of GDP:** PROD R0 **0.986**, R2 0.956, R1 0.846; TWIN R0
**0.891** (per unit of its *own* delivered impulse — the twin's `ln_G` peaks at +4.32 % against
production's +5.00 % — **1.03**). **FR-BDF 1.151 (2019) / 0.855 (2026)**; ECB-(RE)BASE 1.15–1.24
peak (sustained), ≈1.00 impact; ECB-MC 1.4–2.2 at four years, *rising*, because the rate is frozen
`[stated]` WP3119 p.33. **Do not put ECB-MC and ECB-(RE)BASE fiscal numbers in one column.**

### 1.3 Shock (3) — 10 % exchange-rate appreciation

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Exports | Imports | Unempl. (pp) | CPI infl. | Policy rate (pp ann.) | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN R0** | −1.161 (4) | **−1.615 (12)** | −1.072 (5) | **−0.237 (3)** | −3.648 (4) | +1.042 (25) | +0.439 (6) | −0.058 %/q (7) = −0.23 ann. | −0.175 (9) | −10.00 (1) |
| **TWIN PF** | — | — | — | — | — | — | — | — | — | — |
| **PROD R0** | −1.298 (4) | −0.295 (6) | −2.120 (6) | −1.168 (4) | −3.833 (4) | +0.704 (14) | +0.570 (6) | **−0.582 %/q (1) = −2.33 ann.** | −0.361 (12) | −10.00 (1) |
| **PROD R2** | −1.278 (4) | **+0.294 (16)** | **+2.295 (16)** | −1.158 (4) | −3.773 (4) | +0.765 (14) | +0.559 (6) | −0.582 %/q (1) | −0.341 (11) | −10.00 (1) |
| **PROD R1** | −1.134 (4) | **+0.321 (14)** | **+1.755 (15)** | −1.073 (4) | −3.805 (4) | +0.761 (13) | +0.417 (6) | −0.590 %/q (1) | −0.263 (11) | −10.00 (1) |
| **FR-BDF 2026** §4.3 *(10 % €, 8 q then ρ=0.9)* | **−0.977 (t10)** | −0.680 (t21) | −0.717 (t9) | −0.654 (t18) | **−3.081 (t9)** | **−1.445 (t13)** | **+0.353 (t13)** | **−0.386 y/y (t3)** | 0 | NEER +5.67 (t0); TB/GDP −0.792 (t10) |
| ECB-BASE / ECB-(RE)BASE | **NO EXCHANGE-RATE SHOCK.** WP2965's FX content is the opposite — Figs 8–14 all hold the FX *exogenous* `[stated]` | | | | | | | | | |
| ECB-MC ⚠ *sustained 4 y, rule frozen* | **−0.72…−1.42 (16)** | −0.13…−0.90 | −0.62…−2.60 | n/a | **−2.25…−3.55** | −1.02…−2.05 | empl. −0.50…−0.82 | HICP level **−0.95…−1.73** | **frozen** | −10 (sustained) |
| **RBA-DSGE (RSH)** Fig 4 | **−0.3** `[stated]`, Q1–2 | **+0.30 (6–8) — RISES** | **+1.7 (6–7) — RISES** | n/a | −2.5 (2–3) | **+1.2 (5–6) — RISES** | none published | **−0.4 pp ann. impact** `[stated]` | −0.28 (3–4) | +7 % RER impact |
| **DINGO** App C | −0.5 (3–5) | n/a | "broadly unchanged" `[stated]` | **+3 % — RISES** `[stated]` | n/a | n/a | none published | **−0.8 pp ann. (1–2)** | cut (unquantified) | −10 nominal |
| MARTIN | none published | | | | | | | | | |
| peer AU models | no IRF. PEER-B code: `Δlog(rtwi) = 0.25·rnsp1y/100 + 0.75·Δ(rnsp1y/100) + 0.5·Δlog(ptt)` — UIP off the **1-year** spread `[read]` | | | | | | | | | |

### 1.4 Shock (4) — commodity prices +10 % permanent (a terms-of-trade GAIN)

⚠ **The European analogue is an OIL shock — a terms-of-trade LOSS.** It is a **mirror image**, not
a comparator, and is printed with its own sign so the mirroring can be checked. The AU peers'
resource-price shocks are the right comparators but are **temporary** where AUSPAC's is permanent.

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Exports | Imports | Unempl. (pp) | CPI infl. | Policy rate (pp ann.) | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN R0** | +1.012 (LR) | +0.287 (54) | +2.735 (LR) | **+0.068 (LR)** | +2.559 (LR) | +1.260 (LR) | **−0.034 (8)** | **+0.008 %/q (15)** | **−0.048 (LR)** | −2.131 (65) |
| **PROD R0** | +0.753 (LR) | +0.274 (91) | +2.670 (55) | −0.477 (8) | +1.732 (LR) | +1.642 (114) | +0.069 (11) | **+0.197 %/q @Q1** (a one-quarter spike; ≈0 from Q3) | +0.144 (LR) | −2.133 (LR) |
| **PROD R2** | +0.627 (LR) | +0.268 (82) | +2.631 (46) | −0.465 (8) | +1.649 (LR) | +1.588 (78) | +0.053 (11) | +0.197 %/q @Q1 | +0.127 (LR) | −2.448 (LR) |
| **PROD R1** | +0.727 (LR) | +0.304 (101) | +2.721 (47) | −0.507 (8) | +1.673 (LR) | +1.646 (91) | +0.050 (10) | +0.191 %/q @Q1 | +0.079 (LR) | −2.357 (LR) |
| **RBA-DSGE (RSH)** resource +10 % *(temporary)* | **+0.33 (2)** | +0.24, still rising @Q20 `[stated]` | +0.37 (4–6) | n/a | +1.75 (2) | +0.9 (13+) | none published | **≈ +0.01 pp — "almost no effect on CPI inflation"** `[stated]` | +0.12 (4) | **+1.5 % appreciation; +1 % still at 5 y** `[stated]` |
| **DINGO** App B commodity +10 % | **+0.35** `[stated]` | n/a | resource inv. **+3 % @Q12** `[stated]` | **falls** (rate rises) `[stated]` | n/a | n/a | none published | **+0.1 pp ann., "quickly decays"** | rises | appreciates |
| **FR-BDF 2019 OIL +10 %** *(a LOSS)* | −0.195 (12) | −0.228 (19) | −0.342 (14) | −0.132 (25) | −0.258 (10) | −0.122 (19) | **+0.105 (14)** | **+0.248 y/y (3)**, then −0.143 (12) | 0 | REER −0.316 (35) |
| **FR-BDF 2026 OIL +10 %** *(a LOSS)* | −0.181 (t12) | −0.203 (t21) | −0.147 (t12) | −0.216 (t30) | −0.220 (t10) | −0.059 (t18) | +0.077 (t15) | +0.199 y/y (t3) | 0 | REER −0.200 (t35) |
| ECB-(RE)BASE oil +10 % bwd *(a LOSS)* | **−0.138 (22)** | −0.188 (22) | −0.32 (13) | n/a | n/a | n/a | empl. −0.015 (5) → **+0.085 (40)** | **+0.224 y/y (4)** | +0.065 (10) | flat 0 (exog.) |
| ECB-(RE)BASE oil, full MCE | −0.183 (16) | −0.257 | −0.43 (11) | n/a | n/a | n/a | empl. −0.028 (10) | +0.277 y/y (5) | +0.107 (10) | flat 0 |
| ECB-BASE / ECB-MC / MARTIN | no commodity/oil IRF | | | | | | | | | |
| peer AU models | no IRF. PEER-B code: **+1 % ToT → +0.5 % TWI appreciation** (`15.finblock.prg:89`) `[read]` | | | | | | | | | |

### 1.5 Shock (5) — world demand +1 % permanent

⚠ **ECB-BASE Fig D.8 is the only like-for-like source.** FR-BDF's foreign-demand shock is a one-off
+1 % with ρ = 0.9 (transitory) and is printed here **for contrast only, not as a band edge**.

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Exports | Imports | Unempl. (pp) | CPI infl. | GDP defl. | Policy rate (pp ann.) | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN R0** | +0.145 (13) | +0.067 (19) | **−0.134 (25)** | −0.019 (27) | +0.484 (191) | +0.072 (13) | −0.039 (6) | +0.006 %/q (14) | n/a | +0.027 (17) | **−0.004 (20)** |
| **PROD R0** | +0.209 (LR) | +0.202 (LR) | +0.145 (41) | −0.017 (53) | +0.391 (14) | +0.252 (LR) | −0.011 (10) | +0.0004 %/q (5) · **+0.0014 y/y** | +0.0005 %/q | +0.025 (47) | +0.019 (11) |
| **PROD R2** | +0.198 (LR) | +0.189 (LR) | +0.098 (LR) | −0.013 (LR) | +0.379 (LR) | +0.235 (44) | −0.008 (8) | ≈0 | ≈0 | +0.019 (59) | −0.042 (43) |
| **PROD R1** | +0.206 (LR) | +0.206 (LR) | +0.113 (LR) | −0.032 (16) | +0.386 (9) | +0.249 (LR) | −0.017 (8) | +0.010 %/q (4) | +0.013 %/q (3) | +0.018 (16) | −0.099 (18) |
| **ECB-BASE** Fig D.8 *(permanent — the comparator)* | **+0.178 (6), permanent** | n/a | n/a | n/a | **+0.95** | +0.565 → +0.43 | empl. **+0.076 (7)** | n/a | **+0.035…+0.038 ann., PERMANENT** | **+0.06** | n/a |
| ECB-MC ⚠ *4 y, rule off* | +0.105…+0.21 (16) | +0.062…+0.125 | +0.165…+0.55 | n/a | **+0.34…+0.52** | +0.27…+0.44 | empl. +0.070…+0.113 | HICP level +0.057…+0.15 | defl. level +0.104…+0.215 | frozen | frozen |
| FR-BDF 2019 ⚠ *transitory, NOT a comparator* | +0.144 (5), negative after ~Q24 | +0.086 (15) | +0.198 (7) | +0.122 (7) | **+0.834 (Q1)** | +0.577 (Q1) | −0.073 (8) | +0.061 y/y (6) | VA +0.076 (6) | 0 | REER +0.212 (23) |
| FR-BDF 2026 ⚠ *transitory* | +0.262 (t0) | +0.132 (t11) | +0.253 (t2) | +0.153 (t2) | +0.969 (t0) | +0.418 (t0) | −0.075 (t6) | +0.066 y/y (t4) | — | 0 | REER +0.157 (t15) |
| ECB-(RE)BASE / MARTIN / RSH / DINGO / peer AU models | no comparable world-demand IRF | | | | | | | | | | |

### 1.6 Shock (6) — cost-push / VA-price — **PRODUCTION ONLY**

The twin has **no cost-push shock**. Normalisations differ (AUSPAC 1 pp on `eps_pQ_nm` lands
**+2.66 pp ann.** on `piQ` at impact; ECB +1 pp on annual GDP-deflator inflation; FR-BDF a markup
shock sized so the VA price rises **1 % on impact**), so **only signs and profiles are comparable**.

| model | Output | Employment / unempl. | Bus. inv. | Dwell. inv. | Exports | CPI infl. | Policy rate | Exch. rate |
|---|---|---|---|---|---|---|---|---|
| **TWIN** | **— no counterpart —** | | | | | | | |
| **PROD R0** | gap **+0.088 (5)**; **level −0.090 (13)** | **empl. −0.060 (17)** | **−0.727 (5)** *(pins)* | **+0.660 (4)** *(matrix, §5.1)* | −0.395 (13) | +0.246 %/q @Q1 · **+0.654 y/y (4)** | **+0.033 ann. (4)** | **+1.282 (3)** *(depreciation)* |
| **PROD R2** | gap +0.085 (5); level −0.086 (13) | empl. −0.056 (17) | n/a | +0.659 (4) | −0.387 (13) | +0.652 y/y (4) | +0.033 ann. | +1.270 (3) |
| **PROD R1** | gap −0.073 (13); level −0.068 (12) | empl. −0.044 (16) | n/a | +0.595 (4) | −0.391 (13) | +0.646 y/y (4) | +0.033 ann. | +1.270 (3) |
| **FR-BDF 2019** Fig 5.2.6 | **−0.472 (8)** | **unempl. +0.180 (13)** *(employment FALLS)* | −0.286 (11) | **−0.764 (12)** | −0.923 (8), then +0.334 (34) | **+1.264 y/y (3)** · VA +1.589 (3) | **0 (monetary union)** | REER +1.557 (3) |
| **ECB-BASE** Fig D.9 | **−0.172 (8), negative throughout** | **empl. +0.188 (18)** *(employment RISES)* | −0.535 (11) *(TOTAL inv.)* | n/a | n/a | n/a | **+0.365 (1)** | +0.59 (3) *(depreciation)* |
| ECB-(RE)BASE oil (a related markup shock) | −0.138…−0.183 | empl. −0.015 → **+0.085 (40)** *(RISES late)* | −0.32…−0.61 | n/a | n/a | +0.224…+0.277 y/y | +0.065…+0.107 | flat 0 |
| all others | none published | | | | | | | |
| FR-BDF 2026 | **shock DROPPED from WP1044** | | | | | | | |

⚠ **The class is SPLIT on the employment leg.** ECB-BASE (and ECB-(RE)BASE's oil shock) have
employment **rising**; FR-BDF has it **falling**. AUSPAC's employment falls — i.e. **AUSPAC sides
with FR-BDF**, which materially weakens the old "three sign divergences" finding (§3.2 P-8).

### 1.7 Shock (7) — inflation target +1 pp

⚠ **No reference model publishes this shock.** Verified absent from wp736, WP1044, WP2315, WP2965,
WP3119 (complete figure-caption enumeration plus full-text keyword grep) and from all three RBA
PDFs. The table is an internal twin-vs-production comparison only, with **no class band**.

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Exports | Imports | Unempl. (pp) | CPI infl. | Policy rate (pp ann.) | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN R0** | +0.643 (15) | +0.724 (20) | +5.664 (10) | −0.573 (5) | **−0.038 (6)** | +1.347 (14) | −0.119 (9) | +0.105 %/q (10) | **−0.055 (38)** | **+0.008 (42)** |
| **PROD R0** | +0.573 (15) | +0.391 (53) | +5.122 (13) | −0.780 (5) | +0.542 (17) | +1.070 (14) | −0.158 (14) | +0.127 %/q (9) | +0.150 (25) | +0.919 (16) |
| **PROD R2** | +0.541 (14) | +0.406 (55) | +5.024 (13) | −0.781 (5) | +0.460 (16) | +1.044 (14) | −0.148 (14) | +0.126 %/q (9) | +0.130 (24) | +0.752 (34) |
| **PROD R1** | +0.505 (13) | +0.241 (57) | +4.560 (12) | −0.708 (5) | +0.405 (15) | +1.023 (12) | −0.124 (12) | +0.127 %/q (8) | +0.107 (22) | +0.861 (35) |
| class | **NONE PUBLISHED** | | | | | | | | | |

### 1.8 Shock (8) — term premium +100 bp — **PRODUCTION ONLY**

| model | GDP | Consumption | Bus. inv. | Dwell. inv. | Employment / unempl. | Exports | Imports | CPI infl. | 10 y | Exch. rate |
|---|---|---|---|---|---|---|---|---|---|---|
| **TWIN** | **— no counterpart —** | | | | | | | | | |
| **PROD R0** | −0.533 (9) | −0.146 (11) | **−3.365 (10)** *(pins)* | n/a | empl. −0.344 (12) | −0.712 (8) | −0.706 (10) | −0.040 %/q (4) · −0.143 y/y (6) | +1.000 (1) | −1.463 (7) |
| **PROD R2** | −0.478 (9) | −0.137 (38) | −4.910 (8) *(matrix, §5.1)* | n/a | empl. −0.303 (12) | −0.602 (8) | −0.654 (9) | −0.126 y/y (6) | +0.963 (1) | −1.251 (6) |
| **PROD R1** | −0.438 (8) | −0.121 (7) | −4.495 (7) *(matrix, §5.1)* | n/a | empl. −0.251 (11) | −0.674 (8) | −0.553 (9) | +0.269 y/y (16) | +0.964 (1) | −1.434 (6) |
| **FR-BDF 2019** Fig 5.2.2 | **−0.052 (7)** | −0.102 (3) | **−0.466 (9)** | −0.296 (12) | unempl. +0.023 (9) | +0.044 (19) | −0.103 (5) | −0.020 y/y (7) | +1.000 (1) | **exactly 0** (short rate and NEER held) |
| **FR-BDF 2026** §4.2 | −0.186 (t6) | −0.218 | **−0.862 (t6)** | **−2.049 (t10)** | unempl. +0.061 (t10) | +0.088 (t22) | −0.178 (t6) | −0.044 y/y (t7) | +1.000 (t0) | 0 |
| **ECB-BASE** Fig D.7 | **−0.27 impact → −0.10 plateau** | n/a | **−0.60 (5)** *(TOTAL inv.)* | n/a | empl. −0.093 (4) | −0.80 impact | n/a | n/a | +1.00 | **−4.0 impact** |
| ECB-MC ⚠ *4 y, rule off* | −0.38…−0.55 (16) | −0.09…−0.55 | −1.95…−3.85 | n/a | empl. −0.16…−0.34 | +0.055…+0.16 | −0.24…−0.98 | HICP level −0.12…−0.22 | +1.00 sustained | frozen |
| all others | none published | | | | | | | | | |

---

## 2. Class bands and verdicts

**A "class band" is the range spanned by the reference models on that leg**, excluding ECB-MC where
its frozen rule makes it non-comparable (quoted as a *bracket*). Per the standing ruling, **every
verdict below is a warning, not a blocker**.

### 2.1 Monetary shock (1)

| leg | class band | TWIN R0 | TWIN PF | PROD R0 |
|---|---|---|---|---|
| **GDP** | **−0.147 … −0.68** (FR-BDF 2019 −0.147 / 2026 −0.211 … ECB-(RE)BASE bwd −0.68; MARTIN −0.45, DINGO −0.40/−0.50, RSH −0.60, ECB-BASE −0.535) | **−0.777 → OUTSIDE, 14 % beyond the deep edge** | −0.363 → **INSIDE** | −0.636 → **INSIDE** (near the deep edge) |
| **Consumption** | −0.12 … −0.30 (ECB, FR-BDF −0.152/−0.171, RSH −0.29, MARTIN contrib. −0.145) | **−1.326 → OUTSIDE, 4.4×** | −0.468 → OUTSIDE, 1.6× | −0.728 → OUTSIDE, 2.4× |
| **Business investment** | **−0.67 … −3.3** (FR-BDF −0.667/−0.712 … ECB-(RE)BASE −3.3; ECB-BASE −2.13, RSH −2.9) | −3.792 → OUTSIDE, 15 % beyond | −2.108 → **INSIDE** | −2.157 → **INSIDE** |
| **Dwelling investment** | **−0.64 … −2.5** (FR-BDF −0.641/−0.813; MARTIN ≈−2, DINGO −2.5 `[stated]`) — ECB does not split it | −0.813 → **INSIDE** (near the shallow edge) | −0.460 → OUTSIDE, 28 % below | −0.905 → **INSIDE** (near the shallow edge) |
| **Exports** | **−0.16 … −0.95** in magnitude (FR-BDF −0.163/−0.273; ECB-BASE −0.39; ECB-MC +0.08…+0.21 is opposite-signed, rule frozen; RSH +0.4 on impact) | **−0.070 → OUTSIDE, 2.4× below the floor** | n/a | −0.565 → **INSIDE** |
| **Imports** | −0.25 … −1.52 (FR-BDF −0.247/−0.278; ECB −0.74…−1.52) | −1.488 → **INSIDE** | n/a | −0.948 → **INSIDE** |
| **Unemployment** | **+0.11 … +0.22 pp** (FR-BDF only — the AU peers publish **no unemployment or employment IRF at all**; RSH lists it as future work, p.45) | +0.167 → **INSIDE** | +0.042 → OUTSIDE, 2.6× below | +0.261 → OUTSIDE by 19 % |
| **CPI inflation (y/y)** | **−0.054 … −0.157** (FR-BDF −0.054/−0.082, MARTIN −0.105, ECB −0.10…−0.15, DINGO −0.157). **RBA comparator band −0.10 … −0.25** | **NOT AVAILABLE** — the twin reports q/q only; its q/q peak is −0.031 vs production's −0.075 (**42 %**) and it peaks at **Q15 vs Q5** | NOT AVAILABLE (q/q −0.010) | **−0.273 y/y → OUTSIDE**: 9 % past the RBA band's deep edge, **1.7× the class deep edge, 2.6× MARTIN, 5.1× FR-BDF 2026**. First-year −0.129 is **INSIDE** |
| **GDP deflator / VA price infl.** | −0.07 … −0.325 ann. (ECB); FR-BDF VA −0.103 y/y; RSH −0.24; DINGO −0.31 | n/a (NULL leg) | n/a | −0.412 ann. → OUTSIDE, 27 % beyond ECB-BASE's deep edge |
| **10-y rate** | **+0.108 … +0.275 pp** (FR-BDF backward +0.108/+0.156, forward +0.251; ECB +0.22…+0.27). **AU event-study band +0.20 … +0.40 pp** (register §1.-48). PEER-B's code loads the 10 y **0.1** on the cash rate | **+0.485 → OUTSIDE, 1.77× the class top and 21 % beyond the AU band's top** | +0.485 → same | **+0.206 → INSIDE** both bands |
| **Exchange rate** | **0.40 … 2.4 % appreciation** (FR-BDF backward +0.399/+0.722, forward +1.477; ECB-BASE −1.73; ECB-(RE)BASE −0.85…−2.4; RSH +1.05) | **−0.127 → OUTSIDE, 3.1× below the floor** | −0.129 → same | −1.320 → **INSIDE** |
| **Composition (ratios to the GDP trough)** | C/GDP **0.81…1.04** (FR-BDF) vs **0.44…0.53** (ECB); IB/GDP **3.37…4.56** (FR-BDF), 4.1…5.0 (ECB); IH/GDP **3.85…4.41** (FR-BDF); X/GDP **1.14…1.29** (FR-BDF) | C/GDP **1.71 → OUTSIDE**, 1.6× FR-BDF's top; IB/GDP 4.88 → OUTSIDE by 7 %; IH/GDP **1.05 → OUTSIDE, 3.7× too small**; X/GDP **0.09 → OUTSIDE, 13× too small** | C/GDP 1.29 → OUTSIDE by 24 %; IB/GDP 5.81 → OUTSIDE by 27 %; IH/GDP 1.27 → OUTSIDE, 3.0× too small | C/GDP **1.14 → essentially FR-BDF-2019's 1.04**, 2.2× ECB; IB/GDP **3.39 ≈ FR-BDF-2026's 3.37, INSIDE**; IH/GDP **1.42 → OUTSIDE, 2.7× too small**; X/GDP 0.89 → OUTSIDE by 22 % |

### 2.2 Government shock (2)

| leg | class band | TWIN R0 | PROD R0 |
|---|---|---|---|
| GDP peak multiplier | **0.855 … 1.24** (FR-BDF 1.151/0.855 transitory; ECB-(RE)BASE 1.15–1.24 sustained); ECB-MC 1.4–2.2 is a bracket | 0.891 → **INSIDE**; 1.03 per unit of its own delivered G → **INSIDE** | 0.986 → **INSIDE** |
| Consumption | +0.34 early → −0.24…−0.75 late (FR-BDF, ECB) | −0.358 late, **no positive early lobe** → late sign INSIDE, early lobe MISSING | −0.604 late, early +0.130 → **INSIDE both phases** |
| Business investment | **+0.58…+1.32 early** (FR-BDF, ECB) → −0.53…−0.78 late (ECB) | +0.348 early / −0.334 late → **INSIDE both phases**, ~½ the class early magnitude | −0.704 late / +0.695 early → **INSIDE both phases** |
| Imports | **+0.41…+1.13 on impact (FR-BDF)**; +0.30…+1.90 (ECB-MC) | +0.366 early → **INSIDE** (near the floor) | +0.470 early → **INSIDE**; the −0.533 *peak* is the reversal phase, which no class model has |
| Exports | **−0.28…−0.83** (FR-BDF, ECB-MC) | −0.017 → OUTSIDE, 16× too small | −0.058 → OUTSIDE, 4.8× too small |
| CPI infl. (y/y) | **+0.147 … +0.445 pp** (ECB +0.147…+0.19, FR-BDF **+0.190/+0.445**) | −0.039 %/q → **WRONG SIGN** | −0.007 %/q, Q1 −0.00005 → **WRONG SIGN and essentially zero** |
| Policy rate | **NOT COMPARABLE on FR-BDF** (0, monetary union). ECB +0.22 … +0.28 pp | **−0.056 → WRONG SIGN vs ECB** | +0.249 → **INSIDE ECB's range** |
| Unemployment | **−0.19 … −0.44 pp** (FR-BDF) | −0.120 → OUTSIDE, 1.6× below the shallow edge | −0.315 → **INSIDE** |

⚠ **The largest fiscal finding is production's, not the twin's: an AUSPAC fiscal expansion worth
1 % of GDP moves CPI inflation by −0.007 %/q (essentially zero, and the wrong way), where FR-BDF —
on the SAME transitory normalisation — gets +0.19 to +0.445 pp of y/y CPI and every ECB setting
gets +0.147…+0.19.** The twin inherits this and makes it larger (−0.039 %/q).

### 2.3 Exchange-rate shock (3)

| leg | class band (per 10 % appreciation) | TWIN R0 | PROD R0 |
|---|---|---|---|
| GDP | **−0.3 … −1.42** (RSH −0.3, DINGO −0.5, **FR-BDF −0.977**, ECB-MC −0.72…−1.42) | −1.161 → **INSIDE** | −1.298 → **INSIDE** (deep edge) |
| Consumption | **+0.30 (RSH, RISES)** … −0.68 (FR-BDF) … −0.13…−0.90 (ECB-MC) | **−1.615 → OUTSIDE, 1.8× beyond the deep edge, and opposite in sign to RSH** | −0.295 → **INSIDE** |
| Bus. investment | **+1.7 (RSH, RISES)** … −0.72 (FR-BDF) … −0.62…−2.60 (ECB-MC) | −1.072 → **INSIDE** | −2.120 → **INSIDE** (deep edge) |
| Dwelling inv. | **+3.0 (DINGO, RISES)** `[stated]` … −0.65 (FR-BDF) | −0.237 → INSIDE the FR-BDF side, 2.8× too small; **opposite to DINGO** | −1.168 → OUTSIDE the FR-BDF value by 79 %; **opposite to DINGO** |
| Exports | **−2.25 … −3.55** (ECB-MC), FR-BDF −3.081, RSH −2.5 | −3.648 → OUTSIDE by 3 % | −3.833 → OUTSIDE by 8 % |
| Imports | **+1.2 (RSH, RISES)** … −1.02…−2.05 (ECB-MC), FR-BDF −1.445 | +1.042 → **INSIDE (RSH side)** | +0.704 → **INSIDE (RSH side)**, 42 % below RSH |
| CPI infl. | **−0.386 … −0.8 pp ann.** (FR-BDF −0.386 y/y, RSH −0.4 ann., DINGO −0.8 ann.) | −0.23 ann. → OUTSIDE, 1.7× too small | **−2.33 pp ann. at impact → OUTSIDE, 2.9× beyond the deep edge** |
| Policy rate | −0.28 (RSH); FR-BDF 0 (monetary union) | −0.175 → **INSIDE** | −0.361 → OUTSIDE by 29 % |
| Unemployment | **+0.353 pp** (FR-BDF, the only source) | +0.439 → OUTSIDE by 24 % | +0.570 → OUTSIDE by 61 % |

⚠ **The regime split matters here and it favours the class.** Production's **R1 and R2** put
consumption **+0.29/+0.32** and business investment **+2.30/+1.76** — *rising*, exactly RSH's
result and for RSH's reason (the policy easing lowers real rates). **Only R0 has them falling**,
and the twin (a backward object) inherits R0's sign and then amplifies it 5.5×.

### 2.4 Commodity / terms-of-trade shock (4)

| leg | class band (per +10 % commodity price, AU peers; temporary shocks) | TWIN R0 | PROD R0 |
|---|---|---|---|
| GDP | **+0.33 … +0.35** (RSH, DINGO). Mirror check: FR-BDF/ECB oil-loss GDP −0.138…−0.195 | +1.012 LR → OUTSIDE, **2.9×** | +0.753 LR → OUTSIDE, **2.2×** — ⚠ the AU shocks are **temporary** and AUSPAC's is **permanent**, so this comparison is weak in AUSPAC's favour |
| Consumption | +0.24, still rising at 5 y (RSH) | +0.287 → **INSIDE** | +0.274 → **INSIDE** |
| Bus. investment | resource inv. **+3.0 @Q12** (DINGO); +0.37 total (RSH) | +2.735 → **INSIDE** the DINGO resource figure | +2.670 → **INSIDE** |
| Dwelling inv. | **falls** (DINGO, `[stated]`, "cash rate rises") | **+0.068 → WRONG SIGN** | −0.477 → **INSIDE (sign)** |
| Exchange rate | **+1.5 % appreciation, +1 % still at 5 y** (RSH); PEER-B +0.5 %/1 % ToT | −2.131 → OUTSIDE, 1.4× RSH | −2.133 → OUTSIDE, 1.4× RSH |
| CPI infl. | **+0.01 pp (RSH, "almost no effect")** … **+0.1 pp ann., quickly decaying (DINGO)**. Mirror: FR-BDF/ECB oil +0.199…+0.277 y/y | +0.008 %/q @Q15 → **INSIDE, for the wrong reason** — §3.1 A3 | +0.197 %/q @Q1 = **+0.79 pp ann. for one quarter**, then ≈0 → OUTSIDE the impact edge by 8×, INSIDE from Q3 |
| Policy rate | rises (RSH +0.12, DINGO) | **−0.048 → WRONG SIGN** | +0.144 LR → **INSIDE** |
| Unemployment | none published | −0.034 → NOT AVAILABLE | +0.069 → NOT AVAILABLE |

### 2.5 World demand (5)

| leg | class band (ECB-BASE only, permanent) | TWIN R0 | PROD R0 |
|---|---|---|---|
| GDP | **+0.178** (ECB-BASE); ECB-MC bracket +0.105…+0.21 | +0.145 → **INSIDE** the bracket, 19 % below ECB-BASE | +0.209 → **INSIDE** |
| Exports | **+0.95** (ECB-BASE); ECB-MC +0.34…+0.52 | +0.484 → INSIDE the bracket, **1.96× below ECB-BASE** | +0.391 → INSIDE the bracket, **2.4× below ECB-BASE** (deliberate: resource exports are capacity-tied to `ln_QN_m`, not world demand) |
| Imports | +0.43 … +0.565 (ECB-BASE) | +0.072 → OUTSIDE, 6.0× too small | +0.252 → OUTSIDE, 1.7× too small |
| Bus. investment | +0.165 … +0.55 (ECB-MC bracket) | **−0.134 → WRONG SIGN** | +0.145 → INSIDE the bracket (bottom edge) |
| Employment / unempl. | empl. **+0.076** (ECB-BASE) | u −0.039 → sign OK | u −0.011 → sign OK |
| GDP deflator | **+0.035…+0.038 ann., PERMANENT** (ECB-BASE) | +0.006 %/q = +0.024 ann. → OUTSIDE, but transiently | **+0.0005 %/q = +0.002 ann. → OUTSIDE, ~18× too small and not permanent** |
| Policy rate | **+0.06** (ECB-BASE) | +0.027 → OUTSIDE, 2.2× too small | +0.025 → OUTSIDE, 2.4× too small |

⚠ **Production's world-demand boom is essentially inflation-neutral by construction** (`kappa_xq`
routes it into market potential ~1:1; potential +0.196 vs output +0.198), so no output gap opens.
This is the 2026-08-18 A6 finding and it is **unchanged at this vintage**.

### 2.6 Cost-push (6), inflation target (7), term premium (8)

- **(6) Cost-push — TWIN NOT AVAILABLE.** PROD R0 vs the class:
  - **Output**: AUSPAC's *level* falls **−0.090 @Q13** — the **same sign** as ECB-BASE (−0.172) and
    FR-BDF (−0.472), just 1.9–5.2× smaller. AUSPAC's *gap* rises **+0.088 @Q5**, which is where the
    old "wrong sign" claim came from. **It was partly an object mismatch: level vs gap.**
  - **Employment**: **the class is SPLIT.** ECB-BASE has employment **rising** (+0.188 @Q18);
    FR-BDF has unemployment **rising**, i.e. employment falling (+0.180 @Q13). AUSPAC's employment
    falls (−0.060 @Q17) → **AUSPAC sides with FR-BDF. This is no longer an outlier.**
  - **Dwelling investment**: AUSPAC **+0.660 @Q4** against FR-BDF's **−0.764 @Q12** → **WRONG SIGN**
    against the only source that splits it. **New, and it replaces the old business-investment
    sign-flip claim, which is `[unverified]` at this vintage (§5.1).**
  - **Policy rate**: +0.033 against ECB's +0.365 per comparable inflation impulse → **OUTSIDE,
    ~14–28× weaker**. FR-BDF's is 0 by construction (a monetary union), so ECB is the only
    comparator. Mechanically `alpha_i = 0.3001` (an estimate, below the Taylor principle) plus
    `lambda_i = 0.9576`; `STRONG_TAYLOR = 1` at 1.04 exists and is off in production.
  - **FX**: +1.282 depreciation, sign agrees with ECB-BASE's +0.59.
- **(7) Inflation target — NO CLASS BAND EXISTS.** Twin vs production only: **exports (−0.038 vs
  +0.542), policy rate (−0.055 vs +0.150) and RER (+0.008 vs +0.919, 113×)** are the three misses.
- **(8) Term premium — TWIN NOT AVAILABLE.** PROD R0 GDP −0.533 against FR-BDF's −0.052/−0.186 and
  ECB-BASE's −0.27-impact → −0.10-plateau: **AUSPAC's is 2.9–10× the class**, and the *profile*
  differs (AUSPAC has no impact-quarter transmission, +0.001 @Q1, where ECB's is impact-dominated
  via an instantaneous −4.0 % FX jump; FR-BDF's FX is held at exactly 0 by construction).
  **Investment per +1 pp of 10 y: AUSPAC −3.365 vs FR-BDF 2019 −0.466 (7.2×), FR-BDF 2026 −0.862
  (3.9×), ECB-BASE −0.60 (5.6×).** ⚠ **Not 8.8× — that figure used the superseded `ln_IB`
  (§5.1).** The finding **survives contact with a third reference model and widens against
  FR-BDF-2019**; ECB-MC's own TP investment/output ratio of 6–7× is the only thing bracketing it.

---

## 3. Ranked outlier lists

### 3.1 THE TWIN's economically implausible responses

Ranked by severity. `[block]` names the owner from `equivalence_report.txt`'s attribution text.

**Tier A — genuinely absent or wrong-signed against BOTH production and the class.**

| # | leg | twin | prod R0 | class | block |
|---|---|---|---|---|---|
| **A1** | **`eps_i` / exchange rate** | −0.127 (7) | −1.320 (8) | 0.40…2.4 (FR-BDF, ECB, RSH) | **`financial`** — the absent legs are named: `alpha_s_rlong = 0.02` (the long real-rate differential) and `alpha_s_nfa = 0.000844`, plus `pv_i_uip` **substituted** by `AU_I10Y_GAP`, plus `s_bar = −theta_rer_com·pcom_bar` absent entirely. **10.4× below production and 3.1× below the class floor.** The twin's worst economic defect: the FX channel is the RBA's *largest* monetary channel (Bulletin: **≈60 % of MARTIN's GDP response, ≈62 % of its inflation response**) and the twin has ~10 % of it |
| **A2** | **`eps_i` / exports** | −0.070 (16) | −0.565 (9) | −0.16…−0.95 | **`exports`** — 8.1× below production and 2.4× below the class floor. **X/GDP = 0.09 against a class 1.14…1.29 — 13× too small.** The mechanical consequence of A1 |
| **A3** | **`eps_tot_perm` / CPI inflation** | +0.008 %/q (15) | **+0.197 %/q @Q1** | +0.01…+0.1 pp (RSH/DINGO) | **`pQ`** — the twin lacks production's **one-quarter impact spike**, not its persistent level. §1.-269/-274 traced this to the mining VA deflator (`pi_Q_m` reads `eps_tot_perm` directly, `au_pac.mod:2453`) and STAGE 3a has landed the `pi_au` aggregate; **the live flip (the `AU_PQ` repoint) is not in this run.** ⚠ The twin's +0.008 is nominally "INSIDE" the RSH/DINGO band **for the wrong reason** — RSH's ≈0 is a *net offset* in a model that has the impulse; the twin's is the *absence* of the impulse |
| **A4** | **`eps_pibar_au` / exchange rate** | +0.008 (42) | +0.919 (16) | none published | **`financial`** — **113× too small.** Same root as A1 |
| **A5** | **`eps_wdr` / business investment** | **−0.134 (25)** | +0.145 (41) | **+0.165…+0.55 (ECB-MC)** | **`ib_nm`** — a permanent world-demand boom **lowers** the twin's business investment. Wrong against production *and* the class, and the cert-signed lobe is only **+0.020** (lobe ratio 0.15) — genuinely near-absent, not mis-peaked |
| **A6** | **`eps_tot_perm` / dwelling investment** | **+0.068 (LR)** | −0.477 (8) | **falls (DINGO)** | **`housing`** — wrong against production *and* DINGO, with **no cert-signed lobe at all**. `a_ih_ph`/`a_ih_pnew`/`c_eg` are absent, and §1.-151 measured that they are exactly why an appreciation *lowers* production's IH and *raises* the twin's |
| **A7** | **`eps_tot_perm`, `eps_g`, `eps_pibar_au` / policy rate** | −0.048 / −0.056 / −0.055 | +0.144 / +0.249 / +0.150 | rises (RSH, DINGO, ECB) | **`policy` + `employment`** — on **three separate expansionary shocks the twin's central bank EASES**. Cert-signed lobes exist but are small (+0.022 / +0.042 / +0.045). The report attributes it to *"inherits the worse Taylor input `unemployment_gap_pp` → employment"* |
| **A8** | **`eps_s` / consumption** | **−1.615 (12)** | −0.295 (6) | **+0.30 (RSH, RISES)** … −0.68 (FR-BDF) … −0.90 (ECB-MC) | **`wages`** — 5.5× production and **1.8× beyond the deep edge of the class**, in a shock where the closest AU peer has consumption *rising*. Attributed to the speeds-only wage port + D3 (C-7) |
| **A9** | **`eps_i` / 10-y rate** | +0.485 ann. | +0.206 ann. | **+0.108…+0.275 (FR-BDF, ECB); AU event-study +0.20…+0.40** | **`financial`** — **2.35× production, 1.77× the class top, 21 % beyond the AU band's top.** The instrument states the cause exactly: the EH mapping is identical, so the whole gap is **perceived persistence** — production's `pv_i` runs the belief VAR at `a1_i = 0.93`, the twin's runs the *realized* Taylor rule's own-lag 0.9576. Measured ratio 2.33 ≈ 0.485/0.206 |
| **A10** | **`eps_i` / CPI phase** | −0.031 %/q **@Q15** | −0.075 %/q **@Q5** | class troughs Q3–Q13 (FR-BDF Q10–13, ECB/MARTIN Q4–7) | **`pQ`** — 42 % of production's magnitude and **ten quarters late**. Only FR-BDF troughs as late as Q13; the twin is later than every model in the class |
| **A11** | **`eps_i` / composition** | C/GDP **1.71**, IH/GDP **1.05**, X/GDP **0.09** | 1.14 / 1.42 / 0.89 | C/GDP 0.44…1.04; IH/GDP 3.85…4.41; X/GDP 1.14…1.29 | **`wages` + `housing` + `exports`** — the twin's demand mix is more consumption-heavy and far less trade- and housing-responsive than any model in the class, production included |

**Tier B — apparent sign flips that are PHASE, not sign (the `alt_gain = 1` set).**
`eps_g`/business investment, `eps_g`/dwelling investment, `eps_g`/imports, `eps_c`/RER,
`eps_pibar_au`/exports, and the three policy-rate rows above all carry a **correctly-signed
alternate lobe** in `biphasic_legs.csv`. On `eps_g`/imports the twin peaks **+0.366 @Q4** and
production peaks **−0.533 @Q15** — but production *also* reaches **+0.470 @Q4** and the twin *also*
reaches **−0.288 @Q23**, and **FR-BDF's imports peak POSITIVE on impact (+0.41/+1.13)**, so on this
leg the twin's peak is the class-conformant one. **13 of the 21 apparent flips are in this class.**
Treating them as sign defects would send the workflow after the wrong object.

**Tier C — the twin oscillates slightly more than production, but not dramatically.**
Median two-lobe ratio: **twin 0.504, production 0.353**; legs with ratio ≥ 0.80 (a near-coin-flip
peak): **twin 21, production 11**. Real, modest, worth watching rather than chasing.

**Aggregate.** Of 136 evaluated legs: **11 INSIDE the certificate band, 23 NEAR, 72 attributed to
an unported block, 28 DEFECT, 18 NULL**. By block, attributed misses concentrate in `employment`
(14), `fiscal` (9), `ib_nm` (7), `housing` (7), `pQ` (6), `wages` (6), `supply` (6), `exports` (5),
`imports` (5), `financial` (5).

**Ordering for the workflow this document anchors: `financial` FIRST — A1, A2, A4, A9 and half of
A11 are one block and five of the eleven worst legs, and the FX channel is the single largest
monetary channel in the Australian evidence. Then `pQ` (A3, A10), then `policy` + `employment`
(A7), then `wages` (A8, A11), then `housing` (A6, A11), then `ib_nm` (A5).**

### 3.2 PRODUCTION's own outliers against the class, at the 08-19/-20 vintage

Re-derived from scratch. The 2026-08-18 document's §6/§7 verdicts were recorded at the **§1.-57
vintage** and five promotions have landed since; this is which ones still stand.

| # | finding | status at this vintage |
|---|---|---|
| **P-1** | **The regime fan is compressed, and the two references disagree about which sign it should have.** R0 −0.636 → R2 −0.701 (**+10.2 %, deeper**) → R1 −0.599 (**−5.8 % net**). ECB-(RE)BASE (corrected reads): −18 % then −44 % net. FR-BDF **2019 +90 %, 2026 +61 %** on the financial step, +28 %/+31 % net — **amplification, in both vintages, stated in words** | ⚠ **RE-OPENED as a magnitude finding, RESOLVED as a sign finding.** The 08-18 §6 recorded D1/D2 "RESOLVED" (fan −22 %/−34 %, "ordering AND spread match the family"). **That does not hold now.** But the newly verified FR-BDF evidence shows the *class itself is split on the financial step*, so AUSPAC's sign is defensible either way. **The real finding is the WIDTH: AUSPAC's fan is ⅐ of ECB's and ⅙ of FR-BDF's.** No reference model has a fan this narrow |
| **P-2** | **Consumption falls ~2.2× the ECB band relative to output, and is FR-BDF-shaped.** C/GDP **1.14** (R0) against **FR-BDF 2019 1.04, FR-BDF 2026 0.81**, ECB-BASE 0.51, ECB-(RE)BASE 0.44, RSH 0.48, MARTIN ≈0.32 | **STANDS, much improved, and now precisely characterised** — 1.63 at 08-18, 1.14 now, against FR-BDF-2019's 1.043. The honest disclosure is **"FR-BDF-shaped, 2.2× ECB"**. ⚠ Note the re-estimated FR-BDF moved *away* (to 0.81), so the peer AUSPAC matches is the 2019 vintage |
| **P-3** | **Dwelling investment is 2.7–3.1× too small against FR-BDF and 2.2× against the AU peers.** IH/GDP **1.42** against FR-BDF **4.41 (2019) / 3.85 (2026)**; level −0.905 against DINGO's `[stated]` −2.5 and MARTIN's ≈−2 | ⚠ **NEW, and it is now the largest composition outlier — it displaces P-4.** Neither the 08-18 nor the 08-14 comparison ran this leg against FR-BDF or the AU models. **Australia is the housing-transmission economy in this class and AUSPAC's dwelling channel is the weakest of every model here** |
| **P-4** | **Employment/GDP Okun ratio 0.66** (R0) against ECB 0.23–0.48; unemployment +0.261 pp against FR-BDF's +0.110/+0.129 | **STANDS but is no longer the headline** — 1.08 at 08-18, 0.66 now. **No AU peer publishes an employment or unemployment IRF at all**, so FR-BDF is the only unemployment comparator and AUSPAC is 2.0–2.4× it |
| **P-5** | **The backward 10 y sits at the bottom of the AU event-study band** (+0.206 against +0.20…+0.40) but is **above** FR-BDF's backward (+0.108/+0.156) and below ECB's (+0.245…+0.27) | **P1 stays RESOLVED and is now better supported.** ⭑ **FR-BDF's backward long rate also responds LESS than its forward one** (0.108 vs 0.251), exactly like AUSPAC's R0 +0.206 < R2 +0.261 < R1 +0.275 — **so AUSPAC's long-rate ordering is FR-BDF-conformant, not anomalous.** Only the fan width differs (AUSPAC 1.33×, FR-BDF 1.9–2.3×) |
| **P-6** | **Investment's long-rate elasticity is 3.9–7.2× the class.** −3.365 %/pp of 10 y against FR-BDF 2026 −0.862, ECB-BASE −0.60, FR-BDF 2019 −0.466 | **STANDS and WIDENS** — the 08-18 "8.8×" is superseded (§5.1), but the third reference model is the *smallest* of the three, so the gap against the class floor is 7.2×. ⭑ **The policy-rate elasticity is now −2.157 against ECB's −2.15, i.e. 1.00×** — the anomaly is specifically the 10 y → WACC → `uc_k` chain, not investment's overall rate sensitivity. Look at `omega_coe`/`omega_lb`/`omega_bbb` |
| **P-7** | **A permanent world-demand boom opens no output gap and moves the deflator +0.0005 %/q** where ECB-BASE gets a **permanent +0.035 ann.** and a +0.06 policy response | **STANDS, unchanged.** `kappa_xq` absorbs it into market potential ~1:1. ⚠ FR-BDF is **not** a comparator here (its foreign-demand shock is transitory) |
| **P-8** | **Cost-push signs.** Old claim: three divergences (output gap up, employment down, investment flipping) | ⚠ **SUBSTANTIALLY REVISED.** (a) **Output**: AUSPAC's *level* falls, same sign as both references — the divergence was **gap vs level, an object mismatch**. (b) **Employment**: the **class is split** (ECB-BASE up, FR-BDF down) and **AUSPAC sides with FR-BDF** → **no longer an outlier**. (c) **Investment flip**: `[unverified]` (§5.1). ⭑ **A NEW one replaces them: dwelling investment +0.660 against FR-BDF's −0.764 — a genuine sign disagreement against the only source that splits the leg** |
| **P-9** | **The cost-push policy response is 14–28× weaker than ECB's** (+0.033 vs +0.365) | **STANDS.** Mechanical: `alpha_i = 0.3001` + `lambda_i = 0.9576`. A *disclosed philosophy difference* — MARTIN **impose** an inflation response ≥1 "given the difficulty of estimating reaction functions" (PEER-B `i* = … + (π−π*) − 2(u−u*)`, i.e. a total inflation response of 2.0); AUSPAC estimates it. FR-BDF cannot be a comparator (monetary union) |
| **P-10** | **A fiscal expansion of 1 % of GDP is inflation-neutral** (CPI −0.007 %/q, Q1 −0.00005) where **FR-BDF, on the SAME transitory normalisation, gets +0.190/+0.445 pp of y/y CPI** and every ECB setting gets +0.147…+0.19 | ⚠ **NEW, and stronger than first stated.** The 08-18 comparison checked only the GDP multiplier ("no flag"). The *nominal* side of the fiscal shock had never been compared, and the like-for-like comparator (FR-BDF, transitory) had never been used |
| **P-11** | **The monetary y/y CPI trough −0.273 pp is 9 % past the deep edge of the RBA comparator band** (−0.10…−0.25), **2.6× MARTIN's −0.105 and 5.1× FR-BDF 2026's −0.054** | **STANDS.** The pins print the band beside the number, which per CLAUDE.md's test makes it a **comparator, not a wall**. First-year −0.129 is inside |
| **P-12** | **Two 08-18 findings are RESOLVED or REVERSED and should stop being cited.** (a) **A2** — "our backward FX moves 3.4× the forward FX; AUSPAC is the only one of the three whose backward regime has the strongest FX channel". **At this vintage R0 −1.320 < R2 −1.567 < R1 −1.750 — the forward regimes now move the currency MORE, matching BOTH ECB-(RE)BASE (2.8×) and FR-BDF (2.0×).** Exports follow (−0.565/−0.681/−0.780). (b) **A4** — "our monetary IRF contains an endogenous fiscal expansion, `ln_G` +0.927 % @Q14". **At this vintage `ln_G` is −0.184 @Q30** — sign flipped and 5× smaller, consistent with the `phi_g` retirement | ✅ **CLOSED** |
| **P-13** | **The impact-quarter transmission is ~zero in R0** (GDP −0.007 on the monetary shock) where ECB-BASE's is −0.10 | **CLOSED as a defect.** FR-BDF's VAR-based output also starts at ≈+0.01 @Q1. A property of the backward-PAC family |
| **P-14** | **The exchange-rate shock's CPI impact is 2.9× the class deep edge** (−2.33 pp ann. at impact vs FR-BDF −0.386 y/y, RSH −0.4, DINGO −0.8), and the **unemployment response is 1.6× FR-BDF's** | ⚠ **NEW.** The FX shock had never been compared to any reference model — FR-BDF only acquired one in WP1044 (2026) and it is not in any repo document |

---

## 4. What a twin that matched production EXACTLY would still get wrong

The point of the exercise: **which of the twin's class-misses are inherited and which are its own.**
A perfect-parity twin would carry every P-row of §3.2 unchanged.

### 4.1 Inherited — a perfect twin would still be outside the class here

1. **Dwelling investment 2.7–3.1× too small against FR-BDF and 2.2× against MARTIN/DINGO** (P-3).
   The largest composition outlier in the whole comparison, and it is production's. The twin is
   weaker still (IH/GDP 1.05, and 4.3× too small on the PF arm), but the direction is inherited.
2. **Consumption 2.2× the ECB band relative to GDP** (P-2). Production is FR-BDF-2019-shaped; the
   ECB pair and the re-estimated FR-BDF are not. Closing this in the twin without closing it in
   production would *break* parity.
3. **The fiscal shock's inflation-neutrality** (P-10). The twin makes it worse (−0.039 vs
   −0.007 %/q) but the ≈0-and-slightly-negative sign is production's, and FR-BDF's like-for-like
   +0.19…+0.445 pp shows the class does not do this.
4. **The world-demand deflator ≈ 0** (P-7). `kappa_xq` is production's design; the twin reproduces
   the neutrality (+0.006 %/q) and would keep it at perfect parity.
5. **The weak policy reaction function** (P-9) and, generally, **`alpha_i = 0.3001`**. The twin's
   `policy` block ships production's own form with `rho = lambda_i = 0.9576` ported bit-equal, so
   this is inherited by construction.
6. **Investment's 10 y elasticity 3.9–7.2× the class** (P-6). The twin's `ib_nm` reads the same
   chain, and its `eps_i` business-investment response (−3.792, 15 % beyond the class deep edge)
   is the visible consequence.
7. **The cost-push dwelling-investment sign against FR-BDF** (P-8c). The twin cannot inherit it yet
   — it has no cost-push shock — but any port of one will.
8. **The narrow regime fan** (P-1). At perfect parity the twin would inherit a fan ⅐ of ECB's and
   ⅙ of FR-BDF's. ⚠ The twin does not currently inherit it — its forward/backward consumption ratio
   is **0.353** against production's R1/R0 **0.724**, so it *over*-fans by 2×.

### 4.2 The twin's OWN — a perfect twin would fix all of these

Every Tier-A item in §3.1 except A3's *direction*:

1. **The `financial` block's FX magnitude (A1, A2, A4, and half of A11)** — production is INSIDE the
   class on `eps_i`/RER (−1.320 against 0.40…2.4); the twin is 3.1× below the floor. **The largest
   pure twin defect**, because the FX channel carries ~60 % of Australian monetary transmission in
   the RBA's own decomposition, and it drags exports to X/GDP = 0.09 against a class 1.14…1.29.
2. **The 10-y over-response (A9)** — production is INSIDE both the class band and the AU
   event-study band; the twin is 1.77× the class top. A belief-law difference (`a1_i = 0.93` vs the
   realized 0.9576), stated in the instrument, measured at ratio 2.33.
3. **The policy rule easing on expansionary shocks (A7)** — production tightens on all three; the
   class tightens on all three; only the twin eases.
4. **`eps_wdr`/business investment falling (A5)** and **`eps_tot_perm`/dwelling investment rising
   (A6)** — both wrong against production *and* the class, and neither has a meaningful
   cert-signed lobe.
5. **`eps_s`/consumption at 5.5× production (A8)** — production is INSIDE the class; the twin is
   1.8× beyond its deep edge.
6. **The CPI's ten-quarter phase lag (A10)** — production troughs inflation at Q5, inside the
   class's Q3–Q13 window; the twin at Q15, later than every model here.
7. **The consumption-heavy demand mix (A11)** — C/GDP 1.71 against production's 1.14 and a class
   ceiling of 1.04.
8. **The `eps_tot_perm` CPI impact spike (A3)** — production has it (+0.197 %/q @Q1, *outside* the
   RSH/DINGO band on the impact quarter); the twin does not have it at all. ⚠ **Closing A3 to
   parity moves the twin from a coincidentally-in-band number to production's out-of-band one.**
   That is still the right move — parity first — but it should be recorded that this particular
   repair takes the twin *out* of a class band. §1.-274's STAGE 3b is the line that does it.

### 4.3 The one place the twin is closer to the class than production

On the **fiscal shock's early lobes** — imports **+0.366 @Q4**, business investment +0.348,
dwelling +0.110 — the twin's *peaks* sit where **FR-BDF's** do (imports **+0.41/+1.13 on impact**,
business investment **+0.58/+1.32 early**) and where ECB's do, while production's peaks sit in its
reversal phase. ⚠ **This is not evidence the twin is better.** Production carries both lobes
(+0.470 @Q4 on imports, +0.695 @Q26 on investment) and its late reversal is a property of its
*transitory* shock, which FR-BDF also has (FR-BDF's GDP turns negative after ~18–19 quarters and
its consumption reaches −0.235). The correct reading: **the peak statistic is the wrong instrument
for this shock in every model.** The cheap fix is a **sustained-G variant of `eps_g`**, which would
make the AUSPAC fiscal row comparable to ECB-(RE)BASE Fig 12 for the first time while keeping the
transitory one for the FR-BDF comparison.

---

## 5. Artefact conflicts found while assembling this

### 5.1 ⚠ `auspac_shock_matrix.txt` and `CURRENT_IRF_PINS.txt` disagree on `ln_IB`, and on nothing else

| shock | matrix `ln_IB` | pins/CSV `ln_IB` | every other leg |
|---|---|---|---|
| `eps_i` R0 | −3.533 (10) | **−2.157 (11)** | `ln_Q`, `ln_C`, `ln_IH`, `ln_N`, `s_gap`, all rates **match to 4 dp** |
| `eps_i` R1 / R2 | −4.220 / −3.919 | **−2.321 / −2.447** | match |
| `eps_tp` R0 | −5.314 (8) | **−3.365 (10)** | `ln_C` −0.1459 vs −0.146 ✓, `ln_N` −0.3435 vs −0.344 ✓ |
| `eps_pQ_nm` R0 | −2.296 (3) | **−0.727 (5)** | `ln_C` +0.0897 vs +0.090 ✓, `ln_N` −0.0597 vs −0.060 ✓ |
| `eps_g` R0 | **+0.541 (25)** | **−0.418 (14)** | `ln_C` −0.3586 vs −0.359 ✓, `ln_N` +0.2738 vs +0.274 ✓ |

The matrix ran **2026-08-19 07:33**; the CSVs **2026-08-20 09:17** and the pins **11:41**. The pins
and the CSVs agree with each other (cross-checked at 3.5e-05 by the twin's own instrument), so the
matrix is the singleton. `ln_IB = ln_IB_star + ln_ib_level` (`au_pac.mod:2596`) and `ln_IB_star` is
a pure trending accumulator (`:2593`) — the only component that could move without moving
`ln_Q`/`ln_C` — so a promotion touching `dln_ib_star_bar`/`g_ib` between the two runs is the
coherent reading `[inferred]`. **Not diagnosed here.** Consequences:

- **CLAUDE.md makes the pin file authoritative**, so this document uses the pins/CSV `ln_IB`
  throughout and marks the two matrix-only cells (`eps_tp` R1/R2 investment, `eps_pQ_nm` dwelling
  investment) as such.
- **The 2026-08-18 §A3 finding "investment's long-rate elasticity is 8.8× ECB's" is superseded** —
  it recomputes to **5.6× ECB / 3.9× FR-BDF-2026 / 7.2× FR-BDF-2019** (P-6).
- **The A7 "business investment flips −2.30 → +1.13 inside 8 quarters" leg is `[unverified]`.**
- **Recommended:** re-run `research/comparators/standard_shocks_2026-08-19/ecb_shock_matrix.m` at the current
  vintage before any RDP panel quotes an `ln_IB` number from it.

### 5.2 ⚠ `research/comparators/MONETARY_PRICE_IRF_COMPARISON_2026-06-21.md` misidentifies two PDFs and swaps two numbers

`:305` maps `dsge-aus.pdf` → RDP 2015-07 and `rba-dsge.pdf` → RDP 2018-04. **Both are backwards**
(verified against title pages and metadata). `:78–80` swaps MARTIN's and DINGO's inflation troughs
and has both magnitudes wrong: verified **MARTIN −0.105 pp, DINGO −0.157 pp**; GDP **MARTIN −0.45 %
@Q3, DINGO −0.50 % @Q6–7**. `:82` cites RSH inflation as "−0.5 to −0.6 pp", which appears to be a
×4 re-annualisation of an **already-annualised** figure — RSH's monetary inflation trough is
**−0.24 pp ann.** (resolvable from p.27, where the risk-premium shock's "−0.4 per cent annualised"
is printed against an identically-styled panel). `research/audits_reviews/AUSPAC_MODEL_EVALUATION_2026-07-12.md:4`
has the file mapping **right** and flags the filenames as counter-intuitive. Not corrected here —
no file outside this folder was touched.

### 5.3 ✅ The repo's FR-BDF §A1 numbers are CONFIRMED — and the second read was wrong

`research/comparators/ecb_shock_comparison_2026-08-18/…md` §A1 reads wp736's monetary GDP peaks as
**VAR-based 0.148 < MCE 0.19 < Hybrid 0.28** (Fig 6.2.2 / Fig A.2). **Vector extraction returns
0.1481 / 0.1902 / 0.2808 — correct to three significant figures**, and the derived step sizes
(+90 %/−32 %/+28 %) match the doc's (+89 %/−32 %/+28 %). The §A1 retraction of the earlier
*"FR-BDF gets MCE-shallowest"* claim was **correct** — VAR-based is shallowest, and the paper says
so in words. Both cited ratios also check out: **C/GDP 1.043** (doc: ~1.05) and **IB/GDP 4.56**
(doc: ~4.5), and both are **VAR-based** values — worth stating, since under Hybrid they are
0.75/3.21. Conversely **`research/comparators/MONETARY_IRF_2DAY_AUDIT_AND_BENCHMARK_2026-06-25.md` §5's
"FR-BDF VAR −0.21, MCE ≈−0.21, Hybrid ~−0.25/−0.30" is a MISREAD of wp736** — those values are
close to the **2026 re-estimation** (WP1044: −0.211/−0.276/−0.341), not to wp736.

⚠ **Two normalisation facts the repo has never recorded**, both from this extraction:
(a) **wp736 §6.2's regime comparison is a −100 bp EASING, not a tightening** — all its responses
are positive-signed for output. (b) **`references/FR-BDF-update.pdf` is WP #1044 (May 2026),
"Re-estimated FR-BDF" — a different paper, not an addendum.** It drops the cost-push and
labour-efficiency shocks and adds an exchange-rate and a public-wage shock.

⚠ **An internal inconsistency in wp736 that the extractor flagged and did not adjudicate:** the
VAR-based FX response is **+0.399 %** in Fig 5.2.1 (a +100 bp tightening) but **−0.720 %** in
Fig 6.2.5 (a −100 bp easing) — a factor of 1.8 on nominally the same experiment. The two figures use
different simulation setups (§5 around the BGP over 40 q; §6 around the steady state over 124 q).
Recorded, not resolved. ⚠ **A second one in WP1044:** Table 6.4.1 gives the MCE trough as GDP
−3.5 % / VA inflation −1.7 pp, but Figures 6.4.2 and 6.4.5 both plot **−3.82 % / −1.93 pp** (VBE
and Hybrid match the table fine). If a number from the §6 tightening episode is ever quoted, say
which of the two it came from.

### 5.4 ⚠ The 2026-08-18 document's ECB-(RE)BASE Fig 2/3 reads are corrected here

Re-read at 400 dpi, pixel-referenced to axis ticks:

| setting | 08-18 doc | corrected | Δ |
|---|---|---|---|
| Backward | −0.66 | **−0.68** @Q9 | −0.02 |
| Bwd + UIP MCE | −0.62 | −0.63 @Q9 | −0.01 |
| Bwd + fin & UIP MCE | −0.50 | **−0.56** @Q8 | **−0.06** |
| Hybrid MCE | −0.54 | −0.59 @Q8 | −0.05 |
| Full MCE | −0.44 | **−0.38** @Q8 | **+0.06** |

The ordering is unchanged; the **step sizes** move (VAR→fin+UIP −18 % not −24 %; VAR→full MCE
−44 % not −33 %). Household consumption also reads **−0.12** for full MCE, not −0.22, and Fig 3's
long rate is ≈**+0.22 @Q1 for all three settings**, not "+0.15 for fin+UIP". WP2315's
D.3/D.7/D.8/D.9 reads all reproduced within ±0.01 — **no correction needed there**. Two label
imprecisions worth carrying forward: ECB-BASE plots only **aggregate "Real Investment"** (so its
−2.15/−0.60 are *total*, not business, investment), and the 08-18 document omitted D.3's own NEER,
which is **−1.73 @Q8–9** — roughly 2× WP2965's backward −0.85.

### 5.5 ⚠ `SYNTHESIS.md:92` overstates PEER-B's coefficient opacity

*"no coefficient values exist for … PEER-B (estimates live outside the vendored `.prg`)"* — true of
the freely-estimated `c(i)`, false as a blanket claim. ~40 imposed/calibrated values are in the
shipped `.prg` files, including the whole financial block (§1.1's PEER-B row). The claim **is**
correct for **PEER-A**, which publishes no coefficient anywhere.

---

## 6. What this document does NOT claim

- **Nothing here is conformance evidence for production, in either direction** (R6). The twin's
  equivalence battery runs in DIAGNOSTIC mode; an `ATTRIBUTED(unported)` leg is a recorded claim
  against a PORT row, not a certificate.
- **No band above is a wall.** Per the 2026-08-18 principal ruling, the obligation created by an
  OUTSIDE verdict is disclosure, not repair, and never tuning against an estimate.
- **The twin has no cost-push and no term-premium shock**, so §1.6 and §1.8 carry no twin row and
  §2.6 records the twin as NOT AVAILABLE rather than passing.
- **No AU peer publishes an unemployment or employment IRF at all** (RSH lists it as future work,
  p.45), so every Okun-type verdict here rests on FR-BDF and ECB, and the `[unverified]`
  MARTIN-RDP +0.30 pp must not be cited until the primary paper is in the repo.
- **ECB-MC is a bracket, not a band edge** — its own paper says its BMEs cannot be read as IRFs
  (WP3119 p.29 fn.12).
- **No `dd_twin/` or `dynare/` file was run, read-modified, or committed**, and no file outside
  `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/` was written. The corrections in §5.2 and §5.5 are
  recorded, not applied.
