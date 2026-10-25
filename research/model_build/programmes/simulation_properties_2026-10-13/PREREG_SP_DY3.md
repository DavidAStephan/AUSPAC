<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: a98f8459 | written: 2026-10-25 -->
# PREREG SP.DY3 — Tier 0: the government-spending multiplier's shape (RULING R333, register §1.-1000)

Written 2026-10-25 before any run. DIAGNOSTIC: no model change. **The class splits** (comparator SUMMARY_peaks.md, the record dd9b5b93):
ECB-MC Fig 13 (G +1 % of GDP held 16 q, rule off, FX exogenous) GDP builds from ≈ +1.0 on impact to +1.4..+2.2 at Q15 with consumption +0.9..+1.5;
FR-BDF 2019/2026 (decaying 0.9) GDP +1.15 / +0.85 on impact, fading; ECB-REBASE Fig 12 (sustained) +1.22 → +0.4..0.6 by Q39. AUSPAC R0 / HY / MCE:
16 q hold GDP +1.26 @Q2 → +0.78 @Q16 (MCE +0.91), consumption +0.12 @Q2 → ≈ 0 (MCE +0.34), business investment +0.77 @Q2–Q4 → ≈ 0 @Q16, imports
+0.9, the real exchange rate +0.38 @Q4; unemployment −0.30, −0.33, **−0.05 @Q4**, −0.24 @Q8 (a non-monotone wobble). The shape matches FR-BDF and
ECB-REBASE, not ECB-MC. Standing rulings carried: the rule-of-thumb share on current income is ≈ 0 on AU data (SP.H, disclosure 38); an output-scaled
investment target was tested and dropped because it breaks W3e (SP.K6, R250; disclosure 42) — any proposal touching either must carry its test.

## Method (`tools/sp_dy3_g.m`, R0)
The comparator's arm: variant rulefix_fiscfix_fxfix (Taylor, exchange-rate law and fiscal feedback parameters zeroed), AU_G held +1 % of launch
GDP for 16 q by the open-loop residual of the G host (comparator_arms_probe.m's ol_g), T = 200. (1) GDP split exactly into expenditure
contributions 100·ΔX/Y0 at Q1, Q2, Q4, Q8, Q12, Q16. (2) Attribution switch: the investment accelerator off (au_binv_df set to zero for the run; the record value is unchanged). (3) The unemployment
path's split Q1..Q8 (market hours, hours per worker, other heads, participation; sp_dy1_u.m's exact accounting) to locate the Q4 wobble.
## Bars
C0: the control reproduces the CSV's R0 GDP at Q2 (+1.255) and Q16 (+0.783) to 5e-3 (the CSV arm is the NEER-pinned clone; the fxfix arm is the same
up to the pin). C1: contributions sum to the GDP deviation to 1e-6 relative; the u split closes to 5 %. No outcome predicted.

## Run 1 (evidence/sp_dy3/sp_dy3_g.txt) and Addendum A (written after run 1, before run 2)
C1 PASS (2e-14). **C0 as written FAILED, against the wrong cell:** the prereg named the NEER-pinned clone (+1.255 / +0.783); this tool runs the unpinned
fxfix arm, whose own CSV cell (fisc_1pct_16q_ruleoff, R0) is +1.001 / +1.236 / +1.112 / +0.837 at Q1/Q2/Q4/Q16 against run 1's +1.005 / +1.241 / +1.113 /
+0.834 — within 5e-3 with SP.DY1a in the tree. **Run 2 adds** (i) a first variant with the record's hat literals (dd9b5b93, as in SP.DY2 Addendum A),
on which C0 is judged against the unpinned cell at 1e-3, and (ii) the market-hours host's terms per quarter Q1..Q8 on the control (sp_dy1_u.m's split:
EC, momentum, L2/L3, the demand-gap leg, the change-of-gap leg, the two PAC expectations, GN), to attribute the unemployment wobble.
**Run 2:** C0 missed 5.7e-3 on the record literals, proportionally at every horizon (×1.004): the tool scaled the impulse by G's share in the first
simulated quarter (0.2271), the comparator by the launch quarter's (0.2280, comparator_arms_probe.m:97). Run 3 uses the comparator's convention.

## Result (run 3, evidence/sp_dy3/sp_dy3_g.txt) — C1 PASS (2e-14); **C0 NOT MET at 1e-3** (record literals vs the unpinned CSV cell: max miss 2.35e-3,
≈ 0.2 % of the response; run 2's ×1.004 scale gap removed by the launch-quarter share, the residual untested — the share 0.2283 vs 0.2280, the solver
route auspac_simul_bw vs simul_backward_model, or the baseline horizon). The conclusions below are shares, signs and timing, which a 0.2 % scale cannot move.
**(1) The multiplier's shape** (control, R0, G +1 % of GDP held 16 q, rule/FX/fiscal feedback off): GDP +1.00 @Q1, +1.23 @Q2, +1.11 @Q4, +0.88 @Q8,
+0.83 @Q16. The peak-and-fade is two TRANSIENTS: inventories +0.20 pp @Q2 → 0 by Q8, and business investment +0.11 @Q2 → 0 by Q16 (the SP.K4 accelerator
reads final-demand GROWTH; switched off, GDP is 0.06–0.09 lower to Q4 and investment ≈ 0 throughout). The sustained multiplier ≈ 0.84 = G (+0.96..1.02)
less import leakage (−0.11..−0.16) less exports (−0.01..−0.03), consumption +0.05 @Q2 → ≈ 0. Matches FR-BDF 2019/2026 and ECB-REBASE (fade); not ECB-MC
(build-up to +1.4..+2.2 through rule-of-thumb consumption and a level accelerator: the first is ≈ 0 on AU data, SP.H; the second was dropped for W3e, SP.K6).
**(2) Consumption on G:** +0.11..+0.12 % at Q2 (R0/HY; MCE +0.37 @Q9) — inside the class's range (FR-BDF 2026 −0.08, ECB-REBASE +0.10, FR-BDF 2019 +0.34).
**(3) The unemployment wobble** (−0.30, −0.30, −0.17, −0.02, +0.05, −0.01, −0.15, −0.31 over Q1–Q8) is MARKET HOURS oscillating (public heads −0.22 and
hours per worker +0.06 → +0.17 are smooth). The host split: the change-of-gap leg (au_l_dy 0.231) lifts hours +0.23 on impact before the target moves;
the EC (0.503) pulls them back (−0.11, −0.22 @Q2–Q3); momentum (L1 0.798) overshoots; EC turns positive @Q5–Q8 as the hat target rises; the hat
expectation turns negative from Q4. The host's own algebra: l_t = (1 + L1 − EC)·l_{t−1} − L1·l_{t−2} + EC·target has the characteristic polynomial
z² − 1.295 z + 0.798, COMPLEX roots, modulus 0.893, period ≈ 8.3 q — the observed cycle. The hours host is UNDERDAMPED by construction (EC the
reference's 0.503, L1 the ex-COVID estimate 0.798, LB1/R153); the same cycle is DY1's early hours rise. Any change to these speeds touches R211.
