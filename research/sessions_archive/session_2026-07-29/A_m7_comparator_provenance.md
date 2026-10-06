# A — M7 COMPARATOR PROVENANCE VERIFICATION

**Role:** gate on whether M7 FIX-A lands. The principal's authorisation is explicitly conditional on
this finding.
**Date:** 2026-07-29 (session dir), run against tree HEAD `66d4aed` (main).
**Verdict up front: the comparator DOES NOT HOLD as stated. The "+9.2 HAC standard errors" figure
must be withdrawn.** It is arithmetically reproducible but object-mismatched, and the mismatch is
worth a factor of 4.5 in the comparator. FIX-A survives on *other, comparator-free* grounds — but
that is a different authorisation than the one granted, and the principal must re-take it.

---

## 0. Summary of findings

| # | Finding | Class |
|---|---|---|
| **F1** | The 9.2σ number **is fully reproducible**. I rebuilt it from source data and got `0.0673` / `t = +9.17` (full) and `0.0514` / `+8.94` (1993Q2+) — to the printed digit. This is **not** a §4.3-class arithmetic or transcription error. | [stated] |
| **F2** | **The comparator is not the object the headline claim is about.** The 9.2σ tests a *commodity→RER* medium-horizon elasticity. The claim it is said to reject — `0.889 pp of RER per pp-of-GDP of NIIP` — is a *NIIP→RER level* elasticity. They are connected only through a 5-stage chain of **six further calibrated, unestimated parameters**. The 9.2σ is a joint test of ≥7 objects reported as a test of one. | [stated] |
| **F3** | **The comparator is internally asymmetric.** Numerator = two-sided **HP1600 gap** of `ln TWI`. Denominator = **AR(0.92) accumulator** of `dln pcom`. The prior pass *discarded* HP1600 for the denominator on the explicit ground that it "forces reversion far faster than the model's `lambda_pcom = 0.10` EC" — then kept HP1600 for the numerator, where the identical distortion runs in the direction that shrinks the measured elasticity. | [stated] |
| **F4** | Making the construction **symmetric** raises the numerator **4.5×** (mean `b_s` over h=7..15: `0.0477 → 0.2142`) and the comparator from **0.0673 → 0.3018**. The rejection statistic falls from **+9.17 → +2.58**. | [stated, measured] |
| **F5** | Across five constructions × two sub-samples the data elasticity ranges **0.051 → 0.302** (5.9× spread). The prior pass selected **the smallest positive value of the five**, after seeing the results. | [stated] |
| **F6** | **The DIRECTION survives.** Every non-degenerate construction, both sub-samples, puts the committed `0.7677` above the data with `t` between **+2.58 and +9.17**, all positive. "REGIME=0's medium-horizon commodity→RER response is too large" is robust. "By 11.4–15.0×, at 9.2σ" is not; the honest range is **2.5×–15×**. | [stated] |
| **F7** | **`0.200` is NOT accepted by the comparator that produced the 9.2σ** (`t = +3.41 / +3.45`). It IS accepted by every object-consistent construction (`t = +0.14 / +0.63` symmetric; `+1.01 / +1.92` linear-detrend) and by the direct-object comparator (`t = +0.63`). **The two statements cannot both be used.** Under the register's own comparator, FIX-A swaps a rejected value for another rejected value — the 0.3432 pattern, though the prior pass did disclose it. | [stated] |
| **F8** | I built the **direct object** (`d RER pp / d NFA pp-of-GDP`) from ABS 5302 + ABS 5206 + RBA F11: it is **statistically zero or wrong-signed** in AU data. Gap-on-gap `+0.0675 (HACse 0.2107, t = +0.32)`; levels+trend `−0.4022 (t = −2.56)`; differences `−0.0080`; ADL long-run `−0.2154`. Against the one right-signed construction, `0.889` is `+3.90σ` and `0.200` is `+0.63σ`. | [stated] |
| **F9** | **`nfa_gdp` has no data counterpart anywhere in the repo.** Nothing reads `data/abs_rba/abs_5302_iip_niip.xlsx`; no estimator, no builder, no series. `alpha_s_nfa` is declared unidentified in the `.mod` itself (`:1453` "Calibrated small (unidentified on AU, like gamma_x)"). `theta_nfa = 0.05` — which supplies the single largest gain in the chain (`1/theta_nfa = 20`) — is equally unestimated. | [stated] |
| **F10** | Provenance chain weakness: the LP output `data/pac_blocks/m7_rer_horizon_lp_out.txt` is **gitignored** (`.gitignore:19 *.txt`), and `dynare/m7_model_vs_data.m` **hardcodes 102 numbers hand-transcribed from it**. I verified all 34 full-sample and all 34 1993Q2+ transcribed values against the on-disk output: **transcription is faithful**. But the generator→consumer link is a manual copy through a non-committed file. | [stated] |
| **F11** | The register's own **"OBJECT-IDENTITY WARNING"** (`research/open project issues.md:1829–1838`) asserts that `0.0673 / 0.0513` is "*RER gap per contemporaneous commodity gap*" and that "**Only** 0.0673 / 0.0513 is commensurate with the model's `apprec_h / pcom_gap_h`". Both halves are wrong: it is an *HP1600 gap* per an *AR(0.92) accumulator* — two different gap definitions. **The warning against object mismatch contains the object mismatch.** | [stated] |

---

## 1. TASK 1 — Where the comparator comes from

**Generator (tracked):** `data/pac_blocks/m7_rer_horizon_lp.m`, committed at `21cbf1b`.
**Consumer (tracked):** `dynare/m7_model_vs_data.m`, same commit.
**Generator output (GITIGNORED):** `data/pac_blocks/m7_rer_horizon_lp_out.txt` — matched by
`.gitignore:19 (*.txt)`; confirmed via `git check-ignore -v`.
**Consumer output (tracked):** `dynare/m7_model_vs_data_out.txt`.
**Narrative:** `research/sessions_archive/session_2026-07-27/B_m7_feer.md` §2.1–2.4, §5.1.

Specification, as written:

```
s_proxy_{t+h}  = a + b_h^s    · u_t + c1·u_{t-1} + c2·u_{t-2} + d·s_proxy_{t-1}   + e
pcom_gap_{t+h} = a + b_h^pcom · u_t + c1·u_{t-1} + c2·u_{t-2} + d·pcom_gap_{t-1}  + e
elast_h(data)  = b_h^s / b_h^pcom ,      HAC Newey–West L = h+4
u_t            = dln_pcom_t − rho_hat·dln_pcom_{t-1} ,   rho_hat = 0.5151
s_proxy        = 100·(ln TWI − HP1600_trend(ln TWI))            <-- HP1600 GAP
pcom_gap       = AR(0.92) accumulator of 100·dln pcom            <-- NOT a gap of the same kind
```

Data: `GRCPAIUSD` (RBA i02, US$ world commodity index) via `get_series`; RBA F11 TWI, `pre2009`
col 15 spliced with `exchange` col 3, quarterly averages. `n = 176`, 1982Q3–2026Q2.

**`m7_model_vs_data.m` does not re-run the LP.** It carries the LP results as six hardcoded
17-element literal vectors (`bs_f`, `ses_f`, `bp_f`, `bs_i`, `ses_i`, `bp_i`, lines 19–25),
transcribed by hand from the gitignored output file. I checked every one against
`m7_rer_horizon_lp_out.txt`: **all 102 values match exactly.** Transcription is clean. The
weakness is structural (a gitignored intermediate + a manual copy), not actual, on this pass. [stated]

**What is NOT anywhere:** any estimate of the object the headline number actually names. There is no
NIIP series, no NFA/GDP series and no NIIP→RER regression anywhere in the repo. See F9.

---

## 2. TASK 2 — Independent re-estimation

Built from source (`GRCPAIUSD`, `rba_f11_pre2009.xls` col 15, `rba_f11_exchange.xls` col 3), my own
LP/HAC code, not by re-running the prior script. `n = 176`, 1982Q3–2026Q2, `rho_hat = +0.5151` —
all three match the prior pass. Horizon convention `model quarter Q(k) == LP horizon h = k−1`;
window `h = 7..15` == `Q8..Q16`; window statistic = **ratio of means**.

Test statistic, held identical to the prior pass so the numbers are comparable:
`t = (E_model · mean b_pcom − mean b_s) / mean HACse`.

### 2.1 Reproduction of the prior number — CONFIRMED

| | prior pass | my re-estimate |
|---|---|---|
| data elasticity, full | +0.0673 | **+0.0673** |
| data elasticity, 1993Q2+ | +0.0513 | **+0.0514** |
| mean `b_s` (h=7..15) | +0.0477 | **+0.0477** |
| mean `b_pcom` (h=7..15) | +0.7096 | **+0.7096** |
| mean HACse | 0.0542 | **0.0542** |
| `t` vs committed 0.7677 | +9.17 / +8.94 | **+9.17 / +8.94** |

**I reproduce the prior number exactly.** [stated]

### 2.2 The same object, built five ways

Only the detrending/gap construction changes. Everything else — sample, surprise, controls, HAC
lag, window, statistic — is held fixed.

| # | numerator | denominator | elast (full) | elast (1993Q2+) |
|---|---|---|---|---|
| **C1** | HP1600 gap, `ln TWI` | AR(0.92) acc, `dln pcom` | **+0.0673** | **+0.0514** |
| **C2** | `ln TWI` raw (unfiltered) | `ln pcom` raw (unfiltered) | +0.1529 | +0.0936 |
| **C3** | AR(0.92) acc, `dln TWI` | AR(0.92) acc, `dln pcom` | **+0.3018** | **+0.2144** |
| **C4** | HP1600 gap, `ln TWI` | HP1600 gap, `ln pcom` | −0.3188 | −0.2702 (degenerate) |
| **C5** | linear-detrended `ln TWI` | linear-detrended `ln pcom` | +0.2040 | +0.1205 |

C1 is the prior pass. **C1 is the smallest positive value of the five.** C4 is genuinely degenerate
(the HP1600 `b_pcom` sign-flips at h≈7 — the prior pass was right to reject it as a *denominator*).

### 2.3 Where the 9.2σ actually comes from

The numerator mean over h = 7..15 by construction:

| numerator of `ln TWI` | mean `b_s`, h=7..15 |
|---|---|
| HP1600 gap (C1, C4) | **+0.0477** |
| AR(0.92) accumulator (C3) | **+0.2142** (4.5×) |
| raw level (C2) | +0.2591 (5.4×) |
| linear-detrended (C5) | +0.2430 (5.1×) |

The denominator is *identical* in C1 and C3 (`+0.7096`). **The entire 9.2σ is the choice to
HP1600-filter the numerator while not HP1600-filtering the denominator.** [stated]

---

## 3. TASK 3 — Object identity. This is where it fails.

### 3.1 Failure #1 — the comparator is not about NIIP at all

The claim under audit is a **level elasticity of a stock-to-price relation**:
`alpha_s_nfa/(1−rho_s) = 0.002/0.225 = 0.008889 fraction/pp = 0.889 pp of RER per pp-of-GDP of NIIP`.

The 9.2σ is computed against a **commodity→RER** elasticity. The two are linked only by the closed
form on record:

```
G_FEER = (w_x_res·w_x − phi_fo·w_qn_m) · (1/theta_nfa) · (alpha_s_nfa/(1−rho_s)) · 100
       = (0.513·0.25 − 0.70·0.118) · 20 · 0.008889 · 100
       = 0.04565 · 20 · 0.008889 · 100  =  0.8116  pp per pp     ✔ arithmetic verified
```

so the rejected quantity is a **product of six calibrated parameters**, of which `alpha_s_nfa` is
one, plus `lambda_pcom = 0.10` shaping the horizon profile, plus the direct `beta_s_tot` leg. To
attribute the whole medium-horizon overshoot to `alpha_s_nfa` requires `w_x_res = 0.513`,
`w_x = 0.25`, `phi_fo = 0.70`, `w_qn_m = 0.118`, `theta_nfa = 0.05`, `rho_s = 0.775` and
`lambda_pcom = 0.10` all to be right. **`theta_nfa = 0.05` alone contributes a ×20 gain**, is
unestimated, and moves `G_FEER` exactly proportionally — it is at least as plausible a locus for the
error as `alpha_s_nfa`, and halving the NIIP half-life would deliver the same fit correction with a
different economic meaning. The 9.2σ is a **joint test presented as a single-parameter test.**
[stated / inferred — the arithmetic is stated; the attribution critique is inferred]

Numerator, denominator, units, horizon and conditioning of the model's `0.889` and of the
comparator are **all different**:

| | model `0.889` | comparator `0.0673` |
|---|---|---|
| numerator | RER, pp | HP1600 gap of nominal TWI, pp |
| denominator | NIIP, pp of GDP | AR(0.92) accumulator of US$ commodity growth, pp |
| horizon | long-run / level (`1/(1−rho_s)` accumulated) | h = 7..15 mean of an impulse ratio |
| conditioning | structural coefficient, all shocks | conditional on one commodity surprise only |

**They are not the same object. The 9.2σ does not test `0.889`.** [stated]

### 3.2 Failure #2 — the comparator is not internally consistent either

Even taken on its own terms as a *commodity→RER* statistic, `elast_h = b_h^s / b_h^pcom` requires
numerator and denominator to be the same kind of deviation. They are not: one is a two-sided
HP1600 cyclical component, the other a one-sided geometric accumulator of growth.

The prior pass **identified this exact pathology and applied the remedy to only one side**
(B_m7_feer.md §2.1): *"The HP1600 gap is unusable as a denominator — `b_h^pcom` crosses zero at
h ≈ 7 and goes negative … this is itself informative: the two-sided HP filter forces reversion far
faster than the model's `lambda_pcom = 0.10` EC."* That reasoning applies verbatim to the RER
numerator, whose model counterpart `s_gap` has an inertia root `rho_s = 0.775` and — through the
NIIP stock — a `0.95` root. HP1600 imposes reversion far faster than either. Retaining it in the
numerator mechanically drives `b_h^s` toward zero over precisely the h = 7..15 window under test.

**Measured consequence (F4):** symmetrising to AR(0.92) on both sides gives `0.3018` (full) /
`0.2144` (1993Q2+) and `t = +2.58 / +3.05`.

### 3.3 Three in-repo anchors already contradicted the comparator

Printed at the foot of `m7_rer_horizon_lp_out.txt` by the prior pass's own script:

| in-repo anchor | value |
|---|---|
| `ln TWI ~ ln pcom` cointegrating LEVELS elasticity (`= theta_rer_com`) | **+0.1072** (t = 6.74) |
| `dln_twi ~ dln_pcom` growth-on-growth | **+0.1656** (t = 3.19) |
| HP-gap(`ln twi`) ~ HP-gap(`ln pcom`) — **symmetric** construction | **+0.2212** (t = 5.88) |
| register's filter-free impact anchor (12 lags, 1993Q2+) | **+0.2206** (HACse 0.0739) |
| C1 comparator | +0.0673 |

Four independent in-repo estimates lie in **0.107–0.221**. C1 at `0.0673` is a 1.6–3.3× outlier
below all of them, and it is the only one whose numerator and denominator are detrended
differently. My C2/C3/C5 (`0.094–0.302`) sit inside or just above that band. **The weight of
in-repo evidence puts the true medium-horizon commodity→RER elasticity near 0.15–0.25, not 0.067.**
[stated]

### 3.4 The direct object, estimated for the first time

Built here, from committed raw data, because the repo contains no such estimate:

- NIIP: ABS 5302, `abs_5302_iip_niip.xlsx` `Data1` col 7 = `A3484240C` (position at end of period,
  $m, Original). ABS sign convention `+ = net LIABILITY` ⇒ `NFA = −NIIP`.
- Nominal GDP: `abs_5206_124` (`A2304402X`, CVM SA) × `A2303730T` (GDP IPD) / 100; 4-quarter rolling.
- RER proxy: `100·ln TWI` (RBA F11, same splice).
- `n = 148`, 1989Q2–2026Q1. NFA/GDP spans −63.1 to −22.6 pp (mean −50.0). HAC NW L = 8.

| specification | b (pp RER per pp-of-GDP NFA) | HACse | t | R² |
|---|---|---|---|---|
| (a) levels | **−0.1891** | 0.1615 | −1.17 | 0.023 |
| (b) levels + linear trend | **−0.4022** | 0.1568 | **−2.56** | 0.329 |
| (c) HP1600 gaps, **both sides** | **+0.0675** | 0.2107 | +0.32 | 0.001 |
| (d) first differences | −0.0080 | 0.1469 | −0.05 | 0.000 |
| (e) ADL(1) implied long run | −0.2154 | — | — | — |

**The direct object is statistically zero, and wrong-signed in the two level specifications.**
Only (c) — gap-on-gap, the construction that matches the model's `s_gap`/`nfa_gdp` gap pair —
carries the model's sign, at `+0.0675` with a 95% interval of roughly `[−0.35, +0.48]`.

Against (c): `t(0.889) = +3.90`; `t(0.200) = +0.63`.

**Honest caveats, stated:** this regression is contaminated by valuation endogeneity in exactly the
direction that matters — a depreciation mechanically raises the AUD value of foreign-currency assets
(the model itself carries `nfa_reval = 0.45` for this) — and both series are highly persistent. It
**cannot ratify** any value. It can only say that `0.889` sits outside the interval the data
supports and `0.200` sits inside it. That is weak evidence, and it is the *only* evidence in
existence about the actual object. [stated + inferred]

---

## 4. TASK 4 — Direction, and whether the alternative is accepted

### 4.1 Model side reproduced exactly

Independent Dynare run, `au_pac.mod -DREGIME=0`, `eps_pcom` scaled to 10pp, `irf = 200`:

```
elast Q1=0.0188  Q4=0.1378  Q8=0.4153  Q13=0.8551  Q16=1.1353
WINDOW Q8..Q16 mean elast = 0.7677
s_gap peak = -4.2112% @Q13     max|eig| = 1.000000   (check_bk_var gate value)
```

Re-run of the tracked `dynare/m7_fixA_pins.m` (which implements FIX-A the correct way — as
`alpha_s_nfa = 0.002×(1−0.775) = 0.00045` in REGIME=0, algebraically identical to the one-line edit):

| config | Q1 | Q4 | Q8 | Q13 | `s_gap` pk@q | window elast | max\|eig\| |
|---|---|---|---|---|---|---|---|
| BASE 0.002 (committed) | 0.0188 | 0.1378 | 0.4153 | 0.8551 | 4.211@13 | **0.7677** | 1.000000000 |
| **FIX-A** (0.00045) | 0.0188 | 0.1029 | 0.2321 | 0.3542 | 1.947@9 | **0.3279** | 1.000000000 |
| a = 0.001 | 0.0188 | 0.1155 | 0.2992 | 0.5344 | 2.682@11 | 0.4859 | 1.000000000 |
| a = 0 (leg off) | 0.0188 | 0.0924 | 0.1753 | 0.2047 | 1.488@7 | **0.1971** | 1.000000000 |

Every model-side number in B_m7_feer.md §5.1 reproduces to the printed digit. **The model side is
sound. The defect is entirely on the comparator side.** [stated]

*(Note: `dynare/au_pac_m7fixa.mod` — untracked, present in the working tree from a concurrent agent —
does not compile standalone: Dynare aborts with `Unrecognized function or variable
'au_pac_m7fixa.steadystate'`. The parameter-sweep route above is the one that works and is the one
the tracked script uses.)*

### 4.2 The full grid: model value × comparator construction

`t = (E · mean b_pcom − mean b_s) / mean HACse`, h = 7..15. **Bold = rejected at 5%.**

| construction | data elast (full / IT) | `t` @ **0.7677** committed | `t` @ **0.3279** FIX-A | `t` @ **0.1971** a=0 |
|---|---|---|---|---|
| **C1 mixed (the register's)** | 0.0673 / 0.0514 | **+9.17 / +8.94** | **+3.41 / +3.45** | +1.70 / +1.82 |
| C2 raw levels | 0.1529 / 0.0936 | **+6.89 / +8.01** | +1.96 / **+2.78** | +0.50 / +1.23 |
| **C3 symmetric AR(0.92)** | 0.3018 / 0.2144 | **+2.58 / +3.05** | +0.14 / +0.63 | −0.58 / −0.10 |
| C5 symmetric linear detrend | 0.2040 / 0.1205 | **+4.59 / +6.01** | +1.01 / +1.92 | −0.06 / +0.71 |
| direct NIIP object (gap-on-gap) | 0.0675 | **+3.90** | +0.63 | +0.59 |

**Direction (F6): robust.** The committed `0.7677` is rejected by every non-degenerate construction
in both sub-samples — eight of eight — with `t ∈ [+2.58, +9.17]` and the ratio-to-data in
`[2.5×, 15.0×]`. *The committed REGIME=0 value is too large. That conclusion does not depend on the
construction choice and survives this audit intact.*

**Magnitude: not robust.** "+9.2 HAC standard errors" and "11.4–15.0×" are properties of C1 alone.

**The alternative (the 0.3432 test): the answer is construction-dependent, and that is the problem.**

- Under **C1 — the comparator that produced the 9.2σ — FIX-A's `0.200` is REJECTED** at
  `t = +3.41 / +3.45`. The prior pass states this itself ("FIX-A cuts the rejection statistic by 63%
  but does **NOT** clear it"). On its own evidence, only `alpha_s_nfa = 0` clears.
  **This is the 0.3432 pattern: a rejected value swapped for another rejected value** — mitigated
  only by the fact that it was disclosed rather than hidden.
- Under **C3 — the symmetric analogue of the prior pass's own denominator choice — FIX-A is
  essentially exact** (`t = +0.14 / +0.63`, ratio 1.1× / 1.5×), and `alpha_s_nfa = 0` now
  *under*shoots (`t = −0.58`, ratio 0.7×).
- Under the **direct object**, `0.200` is at `+0.63σ` and `0.889` at `+3.90σ`.

**You cannot use both.** If C1 is the comparator, the 9.2σ stands *and FIX-A fails*. If an
object-consistent comparator is used, FIX-A passes *and the 9.2σ evaporates*. The register
currently asserts the first half of one and the second half of the other.

---

## 5. TASK 5 — VERDICT

### 5.1 Does the comparator hold?

# **NOT HOLD.**

Not because it is unreproducible — it reproduces exactly — but because it is **object-mismatched on
two independent counts (F2, F3)**, and the mismatch is worth **4.5× in the point estimate and 3.6×
in the rejection statistic**. The specific failure mode is the one the 2026-07-27 §4.3 incident was
supposed to have taught: *a ratio whose numerator and denominator are not the same kind of object,
carried forward as a headline number without anyone re-deriving what it measures.* This time the
error is smaller (4.5× rather than 4×… of the same order) and, unlike §4.3, the arithmetic is clean —
but the register has additionally promoted the bad number into an explicit **"OBJECT-IDENTITY
WARNING"** telling future readers that it *is* the commensurate object (F11).

**Consequences that are mandatory regardless of what happens to FIX-A:**

1. **Withdraw "+9.2 HAC standard errors" and "11.4–15.0×"** from `research/open project issues.md`
   (lines 409–410, 584–593, 1448–1449, 1833–1837) and from any RDP surface. Replace with the range:
   *"above every object-consistent empirical comparator, by 2.5×–15× depending on construction,
   `t ∈ [+2.6, +9.2]`; the point estimate of the data comparator is construction-sensitive over
   0.05–0.30 and the register's 0.0673 is its lower bound, not its centre."*
2. **Correct the OBJECT-IDENTITY WARNING at `:1829–1838`.** `0.0673 / 0.0513` is *not* "RER gap per
   contemporaneous commodity gap" and is *not* the uniquely commensurate object. Its numerator is an
   HP1600 gap and its denominator is an AR(0.92) accumulator.
3. **Do not present `0.889` as having been rejected at 9.2σ.** It has never been confronted with
   NIIP data by anything in this repo until this document.

### 5.2 What the correct comparator would be

**For the headline object (`0.889 pp of RER per pp-of-GDP of NIIP`):** a gap-on-gap regression of an
RER measure on NFA/GDP, i.e. §3.4(c). Best available estimate **`+0.0675`, HACse `0.2107`,
n = 148, 1989Q2–2026Q1** — right-signed, indistinguishable from zero, valuation-endogenous. It
rejects `0.889` at `+3.90σ` and does not reject `0.200` (`+0.63σ`). It should be reported *with* its
weakness, and it should be built into a tracked estimator rather than left in a scratch script.

**For the composite commodity→RER medium-horizon elasticity:** the same LP, **symmetrically
constructed** (C3 or C5). Best estimate **0.20–0.30 (full sample) / 0.12–0.21 (1993Q2+)** — which
agrees with all four pre-existing in-repo anchors (0.107, 0.166, 0.221, 0.221) and disagrees with
0.0673.

### 5.3 Is FIX-A still justified?

**Yes — on grounds that do not depend on any comparator, and no longer on the ground the
authorisation was given for.**

Surviving arguments (all comparator-free):

- **(i) Internal branch consistency.** The same parameter, same regressor `nfa_gdp(−1)−nfa_bar(−1)`,
  same date, same sign, appears in two branches of one equation and delivers **0.889 pp/pp** in
  `PVMODE_iuip==0` and **0.200 pp/pp** in `PVMODE_iuip==1`, purely because `rho_s` is absent from the
  second. This is an undisputed structural asymmetry, not a measurement claim. It is the strongest
  argument for FIX-A and it is untouched by this audit.
- **(ii) Model against itself.** REGIME=0's *transitory* Q13 elasticity `0.8551` is **8.0×** the
  model's own **estimated permanent** elasticity `theta_rer_com = 0.1072` (t = 6.74). A temporary
  ToT high must move the RER *less* than a permanent one. FIX-A reduces this to `0.3542 = 3.3×`.
  Note honestly: **FIX-A does not eliminate the inversion**, it reduces it; `alpha_s_nfa = 0` gives
  `1.9×` and still does not eliminate it.
- **(iii) Anchor bracketing.** `0.200` lies inside the range of every in-repo empirical anchor
  (0.107–0.221) and inside my symmetric LP estimates. `0.889` lies outside all of them by 4–8×.

Arguments against, which must be recorded alongside:

- **(iv)** `alpha_s_nfa` is declared *unidentified* in the `.mod` itself. `theta_nfa = 0.05`
  supplies a ×20 gain to the same chain, is equally unestimated, and has no data counterpart. FIX-A
  may be correcting the right symptom at the wrong parameter (F2, F9).
- **(v)** Under the register's own comparator FIX-A does not clear (F7).

### 5.4 The gate decision, stated plainly

The principal's authorisation was: *FIX-A may land only if the comparator underpinning its 9.2-sigma
rejection survives a provenance check.* **It does not survive.**

**Therefore, on the authorisation as written: FIX-A does NOT land this session, and the session
reports this instead.**

That is the mechanical answer, and I give it without hedging because the condition was explicit.
But the substantive position is narrower than "FIX-A is wrong", and the principal should have it
stated precisely:

> The evidential basis *cited* for FIX-A is unsound. FIX-A's *direction* is nevertheless supported by
> three comparator-free arguments and by every object-consistent comparator I can construct,
> including the only direct estimate of the actual object that exists. What has failed is the
> statistic, not the fix.

A re-authorisation on the corrected basis — **internal branch consistency (i) + the
transitory-vs-permanent inversion (ii)**, with the 9.2σ **withdrawn** and the register's
object-identity warning corrected — would be defensible. That is a decision for the principal, not
for this agent, and it is a *different* decision from the one already taken.

---

## 6. Reproduction

Scratch scripts (session scratchpad, not written into the repo):

- `verifyA_lp.m` — independent LP, five constructions × two sub-samples, h = 0..16, HAC NW L = h+4.
- `verifyA_niip.m` — direct NFA/GDP → RER comparator from ABS 5302 + ABS 5206 + RBA F11.
- `verifyA_model.m` — independent REGIME=0 IRF elasticity profile.

Re-run of tracked artefacts: `dynare/m7_fixA_pins.m` (rewrites gitignored
`dynare/m7_fixA_pins_out.txt`), `au_pac.mod -DREGIME=0`. Dynare build dirs `dynare/au_pac`,
`dynare/+au_pac` were removed and regenerated between runs (serialised, one process at a time; VAR
gate re-read `max|eig| = 1.000000` on every configuration).

**No tracked file was modified. No git operation was performed.** Working-tree untracked files at
exit (`estimate_phi_pc_narrowing*.m`, `export_phi_pc_profiles.m`, `au_pac_m7fixa.mod`,
`b4_phi_pc_mindist.m`, `check_bk*_m7fixa.m`, `irf_uncertainty_bands_m7fixa.m`,
`repin_irf_m7fixa.m`) originate from concurrent agents, not from this one.
