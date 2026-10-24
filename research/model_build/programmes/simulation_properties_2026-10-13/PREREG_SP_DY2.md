<!-- model-sha1: dd9b5b935bc1ad8afe50a12f6d9d61b78edf1680 | repo-head: a039611a | written: 2026-10-25 -->
# PREREG SP.DY2 — Tier 0: where the long-rate (term-premium) transmission goes (RULING R333, register §1.-1000)

Written 2026-10-25 before any run. DIAGNOSTIC: no model change. The class: FR-BDF 2026 Fig 4.2.1 GDP −0.19 @Q6 (consumption −0.22 @Q3); ECB-MC Fig 10
−0.39..−0.54. The record (comparator CSV, arm tp_100bp_rho091_ruleoff, rule and exchange-rate law off): **R0 = HY** GDP −0.029 @Q25, business investment
−0.263 @Q21, consumption ≈ 0 (min −0.018 @Q40); **MCE** GDP −0.100 @Q20, business investment −0.733 @Q17, consumption −0.075 @Q26.
**Read from the compiled model before any run** (consumption_joint.mod): AU_I10Y_GAP = AU_PV_I + AU_TP_GAP; its readers are the business user cost
AU_RKB_GAP (au_rkb_i10y 0.0677, AR 0.891; calibrated at SP.H2aR4), the deposit rate AU_I_DEP_GAP (weight 1 − au_omega_dep = 0.3) → household deposit
income → consumption, the four sector asset-rate gaps AU_I_{F,G,H,N}_GAP (ρ 0.983) → debt service (the government's reaches the fiscal rule via
AU_TAU_G_GAP), and AU_I_COE_GAP (read by no equation). The household lending rate AU_I_LH reads the cash rate only; AU_YF_* are read by nothing.

## Method (`tools/sp_dy2_tp.m`, R0 — the fast regime first)
The comparator's arm exactly: variant rulefix_fxfix (au_taylor_rho/_pi_r/_u_r = 0, au_s_rho/_uip/_tot/_pi/_nfa = 0), res_AU_TP open-loop on
0.25·0.91^(t−1) through the inverse AR filter (p − ρ_tp·p(−1)), T = 200, deviations from the no-shock path under the same variant.
(1) GDP split exactly into expenditure contributions 100·ΔX/Y0 (the AU_YER identity's eleven terms; residual printed) at Q6 and at the GDP trough.
(2) Switches, each alone then all: user cost off (au_rkb_i10y = 0); deposit channel off (au_omega_dep = 1); sector asset-rate gaps frozen
(au_rho_i_asset = 1); fiscal feedback off (the comparator's FISC set). (3) Paths Q1..Q24: the 10-year gap, AU_RKB_GAP, business investment, GDP.
## Bars
C0: the control reproduces the CSV's R0 GDP trough (−0.029 @Q25) and business-investment trough (−0.263 @Q21) to 2e-3. C1: the contributions sum
to the GDP deviation to 1e-6 relative. C2: "all off" leaves |GDP| < 5 % of the control's trough (no unlisted channel). No outcome predicted.

## Addendum A (before the run): the tree is now SP.DY1a's provisional record (0b94a2132b13), C0's reference is dd9b5b93's CSV
The tool adds a first variant "record hat literals": the 19 h_pac_l_component2_* set post-compile from dd9b5b93's .mod (`evidence/sp_dy1a/clone/base_joint.mod`),
which is the record model exactly (DY1a moved only those literals). **C0 is judged on that variant**; every other variant runs on the provisional record.

## Result (evidence/sp_dy2/sp_dy2_tp.txt) — C0 PASS (record literals: GDP −0.0295 @Q25, IB −0.2633 @Q21), C1 1e-12, C2 0.0 %
SP.DY1a leaves the arm unchanged (control −0.0295 @Q24). **One channel carries the transmission:** the business user cost — switched off, the GDP trough
−0.0295 → −0.0013 (96 %); the deposit channel, the sector asset-rate gaps and the fiscal feedback each move it < 0.001. GDP contributions at the trough:
business investment −0.034 pp, consumption −0.006, imports +0.010; dwellings ≈ 0. **The timing:** the 10-year gap +1.00 @Q1 (half by Q6), the user
cost AU_RKB_GAP builds to its peak only at Q8 (impact loading 0.068, AR 0.891, long-run 0.62; SP.H2aR4's calibration), business investment
−0.05 @Q6, −0.18 @Q12, trough −0.263 @Q21; GDP −0.005 @Q6 against FR-BDF 2026's −0.19 @Q6. **What does not see the long rate (read from the model):**
the household lending rate AU_I_LH is the F5 standard VARIABLE rate on history (SP.M3) with ω_lh = 1 (cash rate only), so debt service (consumption)
and the dwelling user cost do not move; household wealth in the consumption host is the real wage bill; the sector wealth gaps AU_W_{H,N,F}_GAP and the
cost of equity AU_I_COE_GAP are computed and read by NO equation (a reporting-only financial-account layer). FR-BDF's consumption −0.22 @Q3 has no
counterpart channel here.

## RULING R336 (principal, 2026-10-25; options: Tier 0 fixed-rate share / Tier 0 user-cost speed / disclose and go to DY3 / both): TIER 0 FIXED-RATE SHARE
## Addendum B — ⚠ WRITTEN AFTER the estimation ran (a process slip: the data-only estimation `tools/sp_dy2_lh_est.py` was run before this addendum;
it pre-registered no outcome and changed nothing; the planned R0 knob was NOT run, for the reason below)
Method: the effective (outstanding) housing lending rate = RBA F6 all-loans outstanding rate, owner-occupier and investor weighted by D2 credit, quarterly
means, 2019Q3..2026Q1 (the only years it is published); the model law's partial-adjustment form by OLS, LH_t = c + a·LH_{t−1} + b1·cash_t + b2·10y_t,
ω = b1/(b1+b2) (delta-method s.e.). Controls: the F5 standard variable rate (the model's history since SP.M3) and the F6 variable-rate outstanding rate.
**Result (`evidence/sp_dy2/sp_dy2_lh_est.txt`):** effective rate cash +0.421 (t 9.6), 10-year −0.030 (t −0.9), **ω 1.08 (s.e. 0.09)** — the record's ω_lh = 1
is not rejected; F6 variable ω 1.22; F5 standard variable on the same quarters ω 0.86 (10-year t 4.3: the cash and 10-year paths are collinear over
2019–2026, so the control is not clean); the F5 3-year fixed rate on NEW loans, 1993–2026, loads the 10-year (+0.34, t 8.8) and not the cash rate. The
implied fixed share of outstanding loans: 0.32 (2021Q3), 0.35 (2022Q3), 0.23 (2023Q3), 0.09 (2024Q3), ≈ 0 (2025Q3). **Verdict:** on the only sample
where the rate households pay is observed, it does not load the long rate — the fixed-rate stock is a minority that reprices at roll-off (the 2022
yield rise was locked out). No admissible long-rate leg for AU_I_LH; the knob would reproduce the record (ω ≈ 1), so it was not run.
Long-rate transmission to households in AU is weak in the data, unlike France's fixed-rate mortgage market (FR-BDF consumption −0.22 @Q3).

## Addendum C (2026-10-25, BEFORE the run; the principal's question on R337's options: "Wouldn't term premiums also [move] the mortgage rate spread to the cash rate?")
The mechanism: AU banks fund mortgages partly with term wholesale debt and term deposits, so a higher term premium raises their marginal funding cost
and widens the variable-rate spread over the cash rate (the sign is a WIDENING). In the model the spread is a constant (au_spread_lh); the reference's
form ω·cash + (1−ω)·10y = cash + (1−ω)·(10y − cash) makes 1−ω exactly this term-spread pass-through. R336's long-sample hint: F5 standard variable,
1993–2026, ω 0.46 (s.e. 0.31). **Test (`tools/sp_dy2_spread.py`, data only):** spread_t = SVR_t − cash_t on c + a·spread_{t−1} + b·(10y_t − cash_t), OLS,
quarterly means; samples 1993Q2–2026Q1, ex the GFC (2007Q3–2009Q4 dropped), 1993–2007, 2010–2026; the long-run pass-through b/(1−a) with a delta-method
s.e.; robustness: the 3-year yield (F2.1, 2013–) in place of the 10-year; the F6 variable-rate outstanding spread (2019Q3–). Bar for a candidate: b > 0
with t > 2 in the full sample AND the same sign in both sub-samples. No outcome predicted.
**Result C (`evidence/sp_dy2/sp_dy2_spread.txt`) — BAR NOT MET.** The F5 standard variable spread over cash on (10y − cash): full 1993–2026 b −0.042 (t −4.4),
ex-GFC −0.044 (t −4.4), 1993–2007 −0.032 (t −1.5), 2010–2026 −0.004 (t −0.4); the 3-year yield (2013–) +0.005 (t +0.4); the F6 variable-rate outstanding
spread (2019–) +0.002 (t +0.1). The spread is near a unit root (a 0.97–1.01) and its one large move is a LEVEL SHIFT, ~2.2 pp before 2007 to ~3.8 pp
after 2010 — the GFC repricing of bank funding — not a quarter-to-quarter co-movement with the term spread. Caveats: (10y − cash) mixes the expected rate
path with the term premium (no clean term-premium series in the repo); the negative full-sample b is plausibly mechanical (sluggish pass-through of cash
moves into the variable rate). No candidate for a term-premium leg in the mortgage spread on this evidence.
