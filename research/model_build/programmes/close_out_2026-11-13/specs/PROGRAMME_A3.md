# Programme A3: the thirteen findings of audit 3, tested and fixed

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Ruling R448 (the principal, 2026-11-17 evening, register §1.-1184): "implement decision for 1 through 4 as you recommend. then commit
and push. then start implementing the entire list of 13 things in your audit items, dont stop till you have fixed them all. dont pause
for review unless it seems critically necessary".

The findings: `evidence/audit3/SYNTHESIS.md` (ranked table) and the five part reports. The record at the start: joint 124cabfbb2df,
full battery DWF2 (row DW). Sizes in the audit are reviewers' arithmetic; nothing there was run.

## Method (the standing rules, applied to this programme)

1. Each finding: history read (rulings are soft barriers: cite, re-test, record), the reference models' form, a data test where a
   coefficient is in question (decision rule written before the run), then the dev tier (`auspac/run_dev.sh`, R0 and MCE).
2. A candidate the dev tier supports goes to the workspace test (`tools/oi_ws_test.sh`: pilot, no-shock on/off, panel, sector checks,
   the forward walls read HOST BY HOST) and, before a light landing, the R0 long-run mini on ALL the level arms (the lesson of DWF2).
3. One light battery per batch; a full battery at the end of the programme. Every landed row has a switch or a stated way back.
4. A finding the data or a wall rejects is CLOSED BY MEASUREMENT and disclosed with the numbers; nothing is imposed against a
   significant estimate; no tolerance or bar moves.
5. After the consumption and stabiliser batches: row GA's loading re-calibrated by its rule (R435), and the house-price law's rate
   loading searched once for the largest value that passes every wall host (R448 items 3 and 2).

## Batches

| Batch | Findings | Design | Status |
|---|---|---|---|
| F (fiscal) | 5 stabiliser's debt-level term; 8 public-investment law's complex roots; 10 public capital raises only the G target | main session, below | in design |
| INV | 1 output-gap state forgets a level gap; 2 business capital does not rebuild; 3 investment target scales on trend labour | `specs/a3/INV.md` (design agent) | in design |
| CL | 7 consumption's short-run legs read stepping trends; 9 no real-wage term in labour demand; 12 (debt-service and deposit loadings); hours short-run leg | `specs/a3/CL.md` | in design |
| PR | 6 price target's capital term; 12 (GST pass-through); the price state's weight; import-deflator pass-through | `specs/a3/PR.md` | in design |
| TRADE | 4 exports and the exchange rate; 11 stale unit bridge in R0's UIP present value; 12 (US-gap term in exports) | `specs/a3/TRADE.md` | in design |
| (done) | 13 row DW's first form | fixed before landing, §1.-1184 | closed |

## Batch F: the fiscal findings (main session)

**Finding 5, the stabiliser.** `AU_TAU_G_GAP = (1-au_rho_stab_1)*AU_TAU_G_GAP(-1) - au_tauG_ygap*AU_Y_GAP + au_rho_stab_2*AU_B_G +
au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1) + res` (joint, name tag `AU_TAU_G_GAP`); values by `model_facts.py` (all ported).
FR-BDF eq (125) has the first three terms and no debt-level term; the register (the fiscal workflow's branch 2, the entry that
retired "ECB-MC's tax-rule form" as already present) records that the debt-level term IS ECB-MC's form, with a measured debt
half-life of 18.9 q in R0 and 42.2 q in HY against the 50 q that form asks for. So the references disagree on the term's presence;
the audit's point is its SIZE: with transfers `tau`, the balance `b = -tau + ...` and debt dilution of about 0.995 a quarter the
two-state system has trace `1.813 - 0.0909*kappa` and determinant 0.814, so its roots are complex for `kappa` above about 0.095
(0.898 +- 0.115i at the landed 0.25) and real below it (0.965 and 0.844 at 0.05; 0.9945 and 0.8185 at zero, FR-BDF's) [inferred,
the reviewer's two-state replica re-derived]. Candidates for the dev tier: 0.05 and 0.09 (ECB-MC's form without the overshoot) and 0
(FR-BDF's form). Decision rule, written before the run: take the LARGEST loading for which transfers after the government-spending
shock return without overshooting their path (no sign change of the transfer gap inside 100 quarters in R0) and the long-run rows on
public debt and net foreign assets do not get worse; zero only if no positive loading meets it. Calibrated (not identified), disclosed.

**Finding 8, public investment.** `diff(log(AU_IG)) = g + au_rho_ig*(...) + au_b_ig*(target - log(AU_IG(-1)))`: roots 0.9 +- 0.2i
[stated: the algebra of the law]. Row F1 (register §1.-587, landed §1.-592) removed the same pair from government consumption on the
data. Data test `tools/a3/fiscal_ig_t0.m` (rule in its header), then `au_rho_ig` at zero in the dev tier.

**Finding 10, public capital.** `AU_QN_GC_TARGET` cumulates `AU_YSTAR_NMK_G`, of which `au_kappa_qk_g` is public-capital growth, so
public investment raises the government-consumption target and nothing else (aggregate potential excludes public capital). The
references tie government consumption to long-run output and carry no public-capital channel. Candidate: `au_chi_gnmk` at zero for
deviations (the target follows aggregate potential), in gap form at landing because the two growth rates differ on the no-shock path.
