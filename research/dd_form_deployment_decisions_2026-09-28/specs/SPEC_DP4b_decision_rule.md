<!-- model: record L165A 44b24ff0677f | written 2026-09-28 BEFORE any DP4b candidate is measured | R145 (the principal: "implement what you recommend") -->
# DP4b — the R141 design, chosen by a rule fixed before the measurement

§1.-684 left three options for the launch u-gap hump: (a) keep it as a disclosed property; (b) a target carry at or above the host's own
closing persistence; (c) carry the distance on the host's residual. The principal asked for the recommendation to be implemented. The
recommendation, fixed here before either candidate is measured:

**Candidates (R0, the tree after DP1b and DP2b, emulated on the baseline innovations exactly as `tools/dp4_tier0.m` does; D = the 12-q
launch-window mean of log AU_N_MKT − AU_N_TARGET, READ from the dbase):**
- **(c) host-residual carry:** res_AU_N_MKT += au_ecm_pac_n · D · ρ_N^t, ρ_N = 0.806394 (the pre-named full-sample AR(1), `evidence/dp4/rho_n.txt`)
  — it offsets the host's EC pull on the launch distance without moving the target (so no target-expectation term reads it).
- **(b) target carry at the other measured persistence:** res_AU_N_O += D · ρ^t with ρ = 0.913 (S2, ex-2020/21 — the only other
  measured persistence of this distance; no new estimate is made).

**The purpose test (the workflow's own DP4.2 bars; every leg must hold):**
1. no-shock u-gap: max |u-gap| over Q1–Q40 ≤ 0.30 pp;
2. no-shock Y-gap: max |Y-gap| over Q1–Q40 ≤ the record's + 0.05 pp;
3. terminal (Q200) u-gap and Y-gap within 0.001 of the record's;
4. eps_i and eps_g u-gap peaks (differenced) within 0.01 of the record's.

**The rule:** measure (c) then (b). Build the candidate that passes all four legs; if both pass, the one with the smaller max |u-gap|; the
build then runs its own prereg and row chain (twin_baseline gains the chosen mode, ρ READ from `parity/rebase_calibration.txt`, Check RC S6).
**If neither passes, (a) is the outcome:** nothing is built, the hump stays a disclosed property (DISCLOSURES line 6), and DP4b closes
RULED with the measurement. No third candidate, other ρ, or other window is tried after the numbers are known.
