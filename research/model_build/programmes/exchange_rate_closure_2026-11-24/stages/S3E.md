<!-- model-sha1: d6723eef6c6a9686033baa162f24b3ec1385ffdc | repo-head: 33b76c4 | flags:  | written: 2026-11-24 -->

# S3E — the EMMA / AUS-M closure (PRE-REGISTERED before any run; replaces the planned B1 + A1c test)

The principal (2026-11-24 evening): "we want the most coherent type model for a small open economy that is a commodity exporter, following
the approaches of EMMA/AUS-M seems sensible". The B1 + A1c test proposed just before is NOT run: neither reference closes that way.

## What the two references do (read 2026-11-24) [stated, from the files cited]

| | EMMA (Treasury; `references/emma/`) | AUS-M (Murphy; `references/ausm/`) |
|---|---|---|
| Exchange rate | UIP, model-consistent (`emma.pdf` eq 18) plus a risk premium; the backward test form `dlog(rtwi) = 0.25*rnsp1y/100 + 0.75*d(rnsp1y)/100 + 0.5*dlog(ptt)` (`15.finblock.prg`) | 40-quarter UIP on long rates net of a risk premium, ag and mineral terms of trade, PPP, to `retwix(+40)` (Equation Listing F1) |
| Risk premium | `risk_ε`, exogenous | `RISKP`, "Equation estimation", exogenous (Database Listing) |
| Neutral rate | `rstar`, constant; "the neutral real rate ... should ultimately be driven by the foreign real interest rate" (`emma.pdf`, fn 11) | rule F2 error-corrects to a constant plus the world real long rate |
| Internal balance | "the unemployment rate is driven to the NAIRU by the wage equation" (`emma.pdf`, long-run section) | the rule and wages [not read] |
| External balance | household consumption on wealth with the household budget constraint, "which reflects a requirement for external balance"; then "the exchange rate adjusts until the level of exports relative to the level of imports is consistent with external balance" | private wealth `VMZ` nets foreign-owned equity and debt (`-vepoz -vdpoaz -vdpofz +veopz`), and consumption reads wealth |

**Neither carries** an NFA premium in the exchange rate (S1's A1), a premium on the policy rate (A′), a solved neutral rate (B3), or
calibrated demand legs in the equilibrium exchange rate (rows GA, AB). **Both** pin the real rate to the world rate through UIP and close
external balance through WEALTH IN CONSUMPTION.

## Why AUSPAC differs [stated equations; inferred mechanism]

- UIP is weak here: `au_s_uip` 0.0185 on the rate PV in the gap law (`consumption_joint.mod:2675`). A rate differential barely moves the
  exchange rate, so the domestic real rate is NOT pinned to the world rate. A permanent demand shock is absorbed by the policy rate, which
  holds it only with a standing gap (S2N), and the legs were added to make the exchange rate do what UIP does in EMMA.
- Consumption's wealth gap (`:3317`) reads house prices, dwellings, debt and a financial-wealth stock, not the net foreign position. That
  is `kappa_nfa = 0`, a CLOSED ruling (register §5: "the CONSUMPTION/WEALTH leg ... `nfa_gdp` does not reach consumption"). The register's
  own N-phase plan noted it "cannot survive LR3 as it stands" (line 3783). Reopening it is the principal's (rulings are soft barriers,
  R-feedback 11-12); stage EM2 below carries its test.

## Stage EM1 — the exchange rate as an integral of the spread (EMMA's backward form), R0, on B0 (legs off)

Patch `tools/sw_E_patch.py`. `AU_S_BAR += AU_SEI_L`, `AU_SEI_L = AU_SEI_L(-1) - a*AU_SPR - b*ΔAU_SPR`, `AU_SPR` = the policy-rate gap
over the world rate's, net of its no-shock path. EMMA's calibration is a = 1.0, b = 3.0 in these units.

| id | a | b | base |
|---|---|---|---|
| CTL | 0 | 0 | B0 |
| E1 | 1.0 | 3.0 | B0 (EMMA) |
| E2 | 0.5 | 1.5 | B0 |
| E3 | 0.25 | 0.75 | B0 |
| E4 | 1.0 | 0 | B0 (no change term) |
| E1L | 1.0 | 3.0 | ABL1 (legs on) |

Predictions:
1. **Internal balance without legs.** The integral stops only when the rate is back at its neutral, and by S2N §3 the rule's long run
   then forces the unemployment and inflation gaps to zero. E1-E4: |u gap| < 0.01 pp on TOT, WDR, GOV AND HH (HH: nothing else did it
   without an integral on the policy side).
2. **No memory:** the integral's fixed point needs a zero spread AND internal balance, which pins one real rate. A temporary arm's real rate
   at Q400 below 0.1 %.
3. **External balance is NOT closed by EM1** (no wealth channel yet): NFA as in CTL or worse.
4. **Risk: it rings.** Integral control through the trade balance and a near-unit-root gap law. Settling: |u move Q380-Q400| < 0.005 pp.
   Predicted to settle for E1-E3; the smaller a the slower; E4 (no change term) rings most.
5. E1L: the legs and the integral together. The legs take the first-order move, the integral the rest; u gap closed as E1, real rate at
   T within 0.5 % of E1's.
6. The commodity arm's real appreciation is SMALLER than ABL1's (EMMA's 0.5 terms-of-trade elasticity is not added; B0 keeps the 0.214
   commodity leg), unless the integral supplies it.

Kill clauses: R0 fails; unsettled (u move > 0.005 pp, or the real rate still moving > 0.05 % over Q380-Q400); a temporary arm's u gap at
Q400 > 0.01 pp or its real rate > 0.1 %.

## Stage EM2 (after EM1, and only with the principal's word on `kappa_nfa`) — external balance through wealth in consumption

The net foreign position enters the consumption wealth gap with a positive loading, as AUS-M's VMZ. Its test, carried as R-feedback
requires: does it hold NFA within 2 % of quarterly GDP on every permanent arm, without the repayment cycle of S1 (Tier D, R70 rows), and
without breaking consumption's own estimated dynamics?

## Then

Tier D (R0 + MCE) on EM1's survivors. MCE needs the forward form: EMMA's eq 18 (UIP with model-consistent expectations) is the forward
twin of the integral; the m=1 PE_MCE recursion and the closed `alpha_c_r = 0` are not touched.

## Results, EM1 R0 panel (20:30-21:05; `evidence/S3E_panel.txt`, `S3E_chain.out`) [stated]

Q361-400 means unless marked. u = unemployment gap (pp); π = inflation gap to target (%/q); NFA = % of quarterly GDP, deviation from
the no-shock path; r = real rate at Q400 (%, + = depreciation); mv = move Q380-Q400.

| variant | TOT u / π / NFA (mv) / r | GOV u / NFA (mv) / r | HH u / NFA (mv) / r | WDR u | u on TOT at Q20 / Q40 / Q80 / Q200 |
|---|---|---|---|---|---|
| CTL | -0.0671 / +0.0157 / +2.8 (0.01) / -2.28 | -0.0790 / +2.7 / -0.16 | -0.0500 / -9.1 / -0.10 | +0.0042 | -0.035 / -0.051 / -0.066 / -0.067 |
| **E1 (EMMA)** | **-0.0008** / 0.0000 / **-12.1 (0.13)** / -4.23 | **-0.0008** / **-17.9 (0.12)** / -2.72 | **-0.0002** / **-21.4 (0.04)** / -1.64 | 0.0000 | -0.045 / -0.043 / -0.030 / -0.006 |
| E2 | -0.0043 / +0.0004 / -10.7 (0.28) / -4.14 | -0.0044 / -16.3 (0.28) / -2.61 | -0.0021 / -20.5 (0.14) / -1.59 | +0.0002 | -0.040 / -0.048 / -0.043 / -0.016 |
| E3 | **-0.0149** / +0.0024 / -7.7 (0.40) / -3.84 | **-0.0161** / -12.5 (0.44) / -2.24 | -0.0090 / -18.3 (0.25) / -1.38 | +0.0009 | -0.037 / -0.050 / -0.053 / -0.032 |
| E4 (no Δ term) | -0.0007 / 0.0000 / -12.1 (0.13) / -4.23 | -0.0008 / -17.9 (0.12) / -2.72 | -0.0002 / -21.4 (0.04) / -1.64 | 0.0000 | -0.043 / -0.046 / -0.030 / -0.006 |
| E1L (legs on) | -0.0003 / 0.0000 / -12.5 (0.05) / -4.24 | -0.0001 / -17.4 (0.01) / -2.52 | -0.0002 / -21.4 (0.04) / -1.64 | 0.0000 | -0.005 / -0.012 / -0.012 / -0.002 |

Temporary arms, E1: u at Q400 at most 0.0006 pp, real rate at most 0.016 %. Monetary shock (eps_i), E1 against CTL: real rate -2.30 % at
Q8 (CTL -0.50), -1.14 at Q40, -0.82 at Q80, -0.17 at Q200; unemployment +0.165 pp at Q8 (CTL +0.076), +0.049 at Q20 (+0.008).
Supply arms: u within 0.002 pp of 0.

Against the predictions:
1. **MET for E1, E2 and E4:** internal balance closes on TOT, WDR, GOV AND HH with no calibrated legs, and the inflation gap goes to 0.0000
   with it (the inflation-targeting property of S2N §7). E3 MISSES the 0.01 bar on TOT and GOV (too slow).
2. MET: no memory at Q400 (u ≤ 0.0006 pp, real rate ≤ 0.016 % on E1).
3. MET: external balance is NOT closed. **E1's NFA (-12.1 / -17.9 / -21.4) equals S0.4's "internal closed" column (-12.7 / -18.6 /
   -21.5) to within 0.7.** The integral finds, endogenously, the real rate S0.4 solved for; it is still moving 0.04-0.13 over Q380-Q400.
4. Settles: u and real rate MET for E1, E2, E4 (moves ≤ 0.0006 pp, ≤ 0.02 %). **But slowly in R0**: on TOT the gap halves only by about
   Q100, because the rule's spread after a permanent shock is small (0.04 %/q) and the backward integral accumulates it. E4 = E1 (the
   change term barely matters); E1 does not ring.
5. MET: E1L closes faster (TOT u -0.005 at Q20 against E1's -0.045) and lands on the same long run (real rate -4.24 against -4.23). **The
   legs are redundant in the long run under the integral; they only speed the R0 transition.**
6. MISSED, on the "unless" branch: the integral supplies the commodity appreciation (-4.23 % against B0's -2.28), the same as with legs.

**Kill clauses:** none fires on E1, E2, E4, E1L. E3 fails the scorecard's internal bar.

**Costs, read for Tier D.** (a) The monetary transmission changes: the backward integral cumulates the spread over the tightening, so a
+100 bp shock appreciates 2.3 % (4.6 times CTL) and lifts unemployment twice as much, unwinding over decades. This is EMMA's backward
form; its forward form (eq 18) is the MCE twin. Scorecard S4 (within 20 % of ABL1) is a comparator and will warn. (b) External balance
is left to EM2.

**EM2 base: E1 (EMMA's calibration) on B0, and E1L.**

## EM2 pre-registration (before any run)

Patches E, A (inert: provides AU_NFD_L), W. `sw_c_nfa` grid on B0 + E1: W1 0.017 (the model's own wealth loading), W2 0.05, W3 0.10 (an MPC
0.05 out of wealth), W4 0.20; W3L = E1L + 0.10; CTL = E1.

Predictions:
7. NFA's window deviation falls with sw_c_nfa: W3 holds every permanent arm within 2 % of quarterly GDP and converged (move < 0.05).
   W1 does not (about -8 to -15).
8. Internal balance stays closed (the integral moves the real rate to offset the lower consumption): |u| < 0.01 pp on every arm.
9. The real rate after the commodity rise depreciates relative to E1 (less appreciation is needed when consumption, not the exchange rate,
   carries the external adjustment).
10. Temporary arms: no memory at Q400 (u < 0.01 pp, real rate < 0.1 %). Risk: the stock-anchor cycle of S1 in a new channel, slower as
    consumption's PAC adjusts gradually; read in Tier D at T = 200.
11. HH: a permanent rise in the consumption target is partly undone by the NFA it runs down (AUS-M's wealth effect), so consumption's
    own long-run rise is below 1 %.

Kill clauses as EM1, plus: NFA unsettled (|move Q380-Q400| > 0.05).

## Results, EM2 R0 panel (21:10-21:45; `evidence/S3W_panel.txt`) [stated]

| variant (sw_c_nfa) | TOT u / NFA (mv) / r | GOV u / NFA (mv) / r | HH u / NFA (mv) / r / consumption at Q400 | eps_i NFA at Q80 |
|---|---|---|---|---|
| CTL = E1 (0) | -0.0008 / -12.1 (0.13) / -4.23 | -0.0008 / -17.9 (0.12) / -2.72 | -0.0002 / -21.4 (0.04) / -1.64 / +0.94 % | -5.5 |
| W1 (0.017) | -0.0006 / -11.2 (0.10) / -4.16 | -0.0007 / -16.5 (0.10) / -2.60 | -0.0001 / -19.6 (0.03) / -1.51 / +0.86 % | -5.4 |
| W2 (0.05) | -0.0004 / -9.8 (0.07) / -4.04 | -0.0005 / -14.3 (0.07) / -2.43 | -0.0000 / -16.9 (0.01) / -1.29 / +0.74 % | -5.2 |
| W3 (0.10) | -0.0002 / -8.2 (0.04) / -3.91 | -0.0004 / -11.9 (0.05) / -2.24 | -0.0000 / -14.0 (0.00) / -1.07 / +0.61 % | -4.9 |
| W4 (0.20) | -0.0001 / -6.2 (0.02) / -3.75 | -0.0003 / -8.9 (0.03) / -2.00 | -0.0000 / -10.4 (0.00) / -0.79 / +0.45 % | -4.3 |
| W3L (E1L + 0.10) | -0.0001 / -8.3 (0.01) / -3.92 | -0.0001 / -11.3 (0.00) / -2.05 | -0.0000 / -14.0 (0.00) / -1.07 / +0.61 % | -4.9 |

WDR, EFF, NAIRU: NFA within 1.4, u within 0.0002 pp, every variant. Temporary arms: u at Q400 ≤ 0.0002 pp, real rate ≤ 0.004 %.

Against the predictions:
7. **MISSED.** NFA falls with the loading but slowly: W3 leaves -8 / -12 / -14 % of quarterly GDP, W4 -6 / -9 / -10. None meets 2 %.
8. MET: internal balance closed on every arm, every variant (≤ 0.0004 pp).
9. MET: less appreciation (TOT -4.23 -> -3.91 at W3).
10. MET in R0: no memory at Q400; the monetary shock's NFA swing is smaller (-5.5 -> -4.9 at Q80). Tier D still owed for T = 200.
11. MET: the consumption shock's own long-run rise is partly undone by the NFA it runs down (+0.94 -> +0.61 % at W3), AUS-M's wealth effect.

**Read: the 2 % bar is not the peer criterion, and the NFA dilution is not the accounting one.**
- In AUS-M and EMMA a permanent shock moves the long-run net foreign position to a NEW finite level fixed by wealth and consumption
  (stock-flow consistency). "Back to the no-shock path" was my scorecard's bar (S2), not theirs [inferred from their long-run structure].
- `AU_NFA_GDP`'s own-stock coefficient is `1 - au_theta_nfa` with `au_theta_nfa` = 0.025 (`:2750`), plus the interest flow
  `au_chi_nfa_i*(au_i_ss+au_tp_ss)/100` = 0.5 × 1.349 % = 0.0067 (`:2741`). The accounting dilution of a ratio to nominal GDP is nominal
  growth, `au_g_y + au_pi_ss` = 0.554 + 0.625 = 1.18 %/q, so 0.0118. At 0.025 the net stabiliser is 0.018/q (half-life about 38 q); at the
  accounting value it is 0.0051/q (about 135 q). N2.1 (§1.-472) built 0.025 as a "STOCK ERROR-CORRECTION": **a stand-in for the wealth
  channel this stage adds.** Under the EMMA/AUS-M closure the wealth channel should carry that work and the dilution should be accounting.
  `theta_nfa` is not on the closed list (register §5: "NOT on the do-not-re-litigate list").

## EM2b pre-registration (before any run): the accounting dilution

Same patches and base (B0 + E1); `au_theta_nfa` = 0.0118. Variants: V0 (sw_c_nfa 0), V3 (0.10), V4 (0.20), V5 (0.50), V3L (E1L + 0.10).

Predictions:
12. V0: NFA deviations about 2-3 times E1's and NOT settled at Q400 (move > 0.05): without the wealth channel nothing real holds the
    stock; the 0.025 was doing it.
13. V3-V5: the wealth channel settles NFA (move < 0.05) at a level between E1's and V0's, nearer E1's as the loading rises.
14. Internal balance stays closed (|u| < 0.01 pp); no memory at Q400.
15. The launch path changes (the no-shock NFA gap of -20 at launch decays at the new rate); every read is against each variant's own
    no-shock path, as always.

## Results, EM2b R0 panel (21:50-22:25; `evidence/S3V_panel.txt`) [stated]

`au_theta_nfa` = 0.0118 (accounting), E1 on B0. Implied MPC out of net foreign wealth ≈ sw_c_nfa × 0.5 (consumption share).

| variant (sw_c_nfa, MPC) | TOT NFA (mv) / r | GOV NFA (mv) / r | HH NFA (mv) / r / C at Q400 | max |u| permanent arms | eps_i NFA Q80 / Q200 |
|---|---|---|---|---|---|
| V0 (0) | **-31.4 (1.33)** / -4.23 | **-52.7 (1.30)** / -2.72 | **-63.8 (1.33)** / -1.64 / +0.94 % | 0.0008 | -7.5 / -11.0 |
| V3 (0.10, 0.05) | -15.6 (**0.13**) / -3.63 | -22.5 (**0.10**) / -1.81 | -26.6 (0.02) / -0.56 / +0.32 % | 0.0007 | -6.6 / -5.0 |
| V4 (0.20, 0.10) | -9.6 (0.02) / -3.48 | -13.7 (0.04) / -1.61 | -15.9 (0.01) / -0.33 / +0.19 % | 0.0002 | -5.8 / -2.3 |
| V5 (0.50, 0.25) | -4.4 (0.01) / -3.37 | -6.3 (0.01) / -1.45 | -7.3 (0.00) / -0.15 / +0.09 % | 0.0001 | -3.9 / -0.4 |
| V3L (legs on, 0.10) | -16.0 (0.03) / -3.62 | -21.7 (0.05) / -1.63 | -26.6 (0.02) / -0.56 / +0.32 % | 0.0003 | -6.6 / -5.0 |

Temporary arms: u at Q400 ≤ 0.0005 pp, real rate ≤ 0.02 %, every variant.

Against the predictions:
12. MET: without the wealth channel, NFA goes 2.6-3 times as far as E1 and is still moving 1.3 per 20 quarters at Q400. **The 0.025
    dilution was doing the external closure.**
13. MET for V4 and V5 (settled; moves ≤ 0.04). V3 MISSED on TOT and GOV (0.13, 0.10): converging, not settled by Q400.
14. MET: internal balance closed (≤ 0.0008 pp), no memory.
15. Recorded: every read is against each variant's own no-shock path.

**Read.**
- **A stock-flow external closure exists in the AUS-M form:** accounting dilution plus wealth in consumption, with EMMA's integral holding
  internal balance throughout. At an MPC out of wealth of 0.05 (V3, the textbook value) it is slow (NFA still moving at Q400); at 0.10
  (V4) it settles inside 400 quarters.
- **A permanent consumption-preference shock is mostly undone in the long run** (+0.32 % at V3, +0.19 % at V4, of the 1 %): the household
  budget constraint, as in AUS-M. Under the record it is a free 1 %, financed by foreign borrowing for ever.
- **The interest flow is half-loaded** (`au_chi_nfa_i` 0.5). At full loading the yield on the stock (1.35 %/q) would exceed nominal
  growth (1.18 %/q): r > g, and NFA would be unstable without the wealth channel. Recorded, not tested here.
- The legs (V3L) add nothing in the long run, again.

**Tier D next:** V3 and V4 (E1, accounting dilution, legs off), and E1 alone (θ 0.025, no wealth channel) for attribution.

## Results, Tier D on E1, V3, V4 (`evidence/S3VB_chain.out`, `td_3E1_*`, `td_3V3_*`, `td_3V4_*`) [stated]

**Wall S10: MCE converges for all three** (403 cells each, R0 + MCE).

**Monetary shock, +100 bp, trough or peak (R0 / MCE):**

| | GDP | CPI y/y | unemployment gap | real exchange rate | business investment |
|---|---|---|---|---|---|
| 1CTL (B0) | -0.27 / -0.27 | -0.15 / -0.20 | +0.09 / +0.16 | -0.55 / -0.54 | -1.24 / -1.15 |
| E1 | -0.51 / -0.42 | **-0.35 / -0.40** | +0.18 / +0.28 | -2.32 / -1.92 | -1.44 / -0.98 |
| V3 | -0.52 / -0.42 | -0.35 / -0.40 | +0.18 / +0.28 | -2.32 / -1.92 | -1.44 / -0.96 |
| V4 | -0.52 / -0.42 | -0.35 / -0.40 | +0.18 / +0.28 | -2.32 / -1.92 | -1.44 / -0.95 |

The integral roughly doubles transmission, and it now runs through the exchange rate. **CPI y/y sits outside the RBA comparator band
(-0.10..-0.25) by 0.10-0.15 pp in both regimes**: a WARNING (CLAUDE.md), re-verified here, to be disclosed. The wealth channel changes
nothing on this shock's peaks.

**Sign changes against 1CTL** (E1 18, V3 27, V4 33 of 403; every one read):
- Lobe changes, not lost signs: R0 eps_tot_perm unemployment (the standing -0.068 gap is GONE, so the early +0.07 lobe is now the peak);
  eps_g business investment (+0.74 @Q3 now leads in MCE); eps_i imports (a late recovery lobe).
- **Real, from the integral:** in MCE a cost-push shock (eps_pQ_nm) now APPRECIATES the real rate (-0.55 @Q6 against +0.14 @Q18: the
  rule tightens, the spread integrates); the population and ustar-A supply arms RAISE year-ended CPI in MCE (+0.17 / +0.19 against -0.17 /
  -0.22): the rule eases, the spread turns negative and the depreciation passes through. The term-premium arm (eps_tp) flips its CPI and
  rate signs in V4 R0 (a slow NFA-wealth lobe).

**18-arm LR rows, R0, not passing at T = 200 (1CTL 38):** E1 85 (33 CONVERGING, 25 FAIL, 3 MOVING), V3 99, V4 109 (52 FAIL, 21 MOVING,
20 CONVERGING). Arms: the temporary ones (eps_i, eps_pibar_au, eps_ustar_B, eps_g, eps_tp, eps_s, eps_pQ_nm). The output gap tails are
small (at most 0.04 pp at Q160); **the NFA tails are not** (E1 eps_i: -5.0 % of quarterly GDP at Q100, -3.7 at Q160; V4 -4.0 / -2.3),
and the wealth channel carries them into consumption and real wages. The integral makes the exchange rate do more after a temporary
rate shock, so more debt is run up and repaid. **It is S1's R70 question again, in the peers' own form: any stock-flow-consistent
external closure repays over decades.**

## Verdict for the programme so far (a read for the principal; nothing decided here)

The EMMA / AUS-M closure is coherent and works in both regimes:
- internal balance and the inflation target on every permanent demand arm, with no per-shock legs (two calibrated-by-rule parameters
  fewer: scorecard S11);
- external balance through accounting dilution and wealth in consumption (MPC 0.05-0.10);
- no memory at Q400; MCE converges.

Its costs, for the principal's rulings:
1. **R70 at T = 200** fails 50-70 more rows than the control, nearly all NFA repayment tails after temporary shocks (the open question
   from S1).
2. **Monetary transmission doubles**, and CPI y/y is 0.10-0.15 pp outside the RBA band (a comparator, so a warning). R0 uses EMMA's
   backward integral; EMMA's forward form is UIP with model-consistent expectations (eq 18), not yet built for MCE here.
3. **Three MCE class signs change for economic reasons** (cost-push appreciates; two supply arms raise CPI through depreciation).
4. The forward walls (W1, W2, W3e) are not yet run on a candidate.

## Live landing, EML1 and EML2 (2026-11-24/25) [stated; detail in LOG.md]

- EML1: MCE terminal refused before any arm. The integral read the R0 reference on the forward path. Fixed in the harness
  (`auspac/model/pf_emref_attach.m`: the forward model's own EM-off no-shock path as the reference; exact by algebra).
- EML2: converges in all three regimes. **Not landed: two forward walls fail and D3 kills.**
  - W2: after a transitory +100 bp, the MCE mining and price jumpers are at 1.6 % / 2.2 % of peak in the late window (wall 1 %);
  - W3e: after a permanent commodity level, the mining and non-mining investment targets settle with rho 0.9991 / 0.9998 (FAIL at 0.999),
    on residuals of about 2e-5;
  - D3: cost-push now appreciates the real exchange rate in MCE and HY.
  All three are the closure's slow external adjustment, the same object as R70's NFA tails (which in R0 have converged by Q400: 5 rows
  left, all the accepted R430 family). Each is a wall or a kill: a ruling for the principal, not for this programme.
