<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | written: 2026-10-15 -->
# PREREG SP.H Tier 0 — a rule-of-thumb channel in the consumption host (no model change)

Written 2026-10-15 before the run, under the plan (`WORKFLOW_SP_G_J_consumption_gaps.md`, §1.-838) the principal approved ("ok develop a plan to
scope and implement in your preffered order"). Record 88479fdc3db3 (SPGL1). Tool `tools/sp_h_t0.m`, output `evidence/sp_h/sp_h_t0.txt`, token
`SP_H T0: DONE`.

**The ECB-BASE form (WP 2315 eq. 7):** Δc_t = (1−θ)·P_t + θ·x_t + legs, where P_t is the PAC part (EC·gap + L1·lag + the expectation sum) and
x_t the CURRENT growth of disposable labour + transfer income. In AUSPAC x_t = w_l·ΔWT_t + w_t·ΔTR_t (after-tax labour income gap and
transfers gap, weights the household-income shares au_w_sav_l, au_w_sav_t renormalised). For a given (EC, L1), Δc − P = θ(x − P) + legs is
linear in θ, so θ is estimated inside the PAC-consistent grid (`evidence/sp_g/sp_d_pacnls_H.mat`, asserted against the live h; COVID dummies).

**Specifications.** H0 the record's legs (output-gap level, ΔWT(−1), ΔDSR, ΔDEP, ΔTR(−1)); H1 θ with the (1−θ) scaling, the wage-bill and
transfer legs RETIRED into it, the others kept; H2 θ as an additive leg (no scaling); H3 = H1 with the output-gap leg as Δŷ (FR-BDF). θ by OLS
and by 2SLS (instruments x_{t−1}, x_{t−2}); first-stage F printed.

**Reading rules.** θ adopted iff |t| ≥ 1.96 against 0 in 2SLS (OLS is biased by the contemporaneous income term); reported against ECB-BASE's
0.361. The spec is chosen on BIC among H1–H3 (OLS fits) and must not be worse than H0 by more than 2. A significant θ goes to the principal with
the spec, the R0 knock-out to follow in the clone (no parameter switch expresses the change).
