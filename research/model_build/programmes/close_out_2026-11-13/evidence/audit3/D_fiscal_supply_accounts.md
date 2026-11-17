# Audit 3, part D: fiscal, supply and income accounts (agent read, 2026-11-17)

<!-- model-sha1: 76ed80cb5fc7d0199f22db172600a4cbe6a87a76 | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

A read-only subagent's report, kept as received. The joint was rebuilt at 13:54 while it read (the imputed-rent row's battery, since
stopped), so `.mod` line numbers are from that build, which carried row DW. All sizes are the agent's partial-equilibrium arithmetic,
not model runs. Not re-verified line by line by the main session except finding 5, which was checked against the equations and is
right (the main session's row DW; fixed before the row was landed).

Eight findings, none already disclosed in the form given. The largest is the debt stabiliser: it cuts transfers about 2.6 times as
hard as FR-BDF's rule after a spending shock.

## Ranked findings

| id | Equation, file:line | What AUSPAC does | References | Why it matters, size | Disclosed? | Test |
|---|---|---|---|---|---|---|
| 1 | `AU_TAU_G_GAP`; `fiscal.mod:554-557` | Transfers rule = FR-BDF's with rho1 = rho2 = 0.1, plus a debt-level term `au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1)` (0.25) and -0.05 x output gap; all ported [stated]. Households receive it dollar for dollar (FC1). | FR-BDF eq (125), wp736 p.95, and eq (88), 2026 p.74: no actual-debt term; "non-aggressive" (p.110). ECB-BASE: no debt term (fn 3, p.9). ECB-MC G shock: no rule active (p.32). | G shock and tax shock. Two-state replica (transfers, debt), +1 % of GDP: FR-BDF form with rho 0.9 gives trough -0.271 pp at Q7 (FR-BDF 2026 App. D, p.127, prints 0.268, so the replica is sound). AUSPAC's rule gives -0.54 pp; with its own G persistence 0.95, -0.72 pp at Q13. Clawback within 10 years is 99 % against 57 %. Roots 0.898 +- 0.115i (period 49 q) against FR-BDF's real 0.995 [inferred]. Likely behind consumption falling after G (line 74). | Line 74 says only "closes about half of a deficit within two years"; the comparison with (125) and the complex pair are new. | Tier D with `au_kappa_wG_stab` at a fifth of its value (0.05): G and commodity arms, plus the long-run debt row. |
| 2 | `AU_YSTAR_NMK_G`, `fiscal.mod:427-428`; `AU_Q_NMK_L`; `AU_ABS_L` | Public capital's only live effect is to raise the government-consumption target at 0.1079. Non-market potential cancels out of `AU_Q_NMK_L`; `AU_K` excludes public capital; `AU_ABS_L` reads G less target only, not IG [stated]. | FR-BDF: G and IG volumes are exogenous ratios to long-run output; non-market potential is a statistical trend (pp.13, 40, 99). ECB-BASE eq (22)-(24), pp.22-23. Neither links G to public capital. | Sustained public investment +1 % of GDP: G target +2.4 %, about +0.54 % of GDP of induced G, no supply gain, and no exchange-rate offset because induced G is on target. | No. | Sustained IG scenario, R0; variant with `au_chi_gnmk` at zero. |
| 3 | `diff(log(AU_IG))`, `fiscal.mod:401-402` | `au_rho_ig` 0.85 with `au_b_ig` 0.05 (ported): roots 0.9 +- 0.2i. An impulse peaks at 2.97x at Q6 and undershoots -0.93 at Q20 (31 %). | Same pair removed from G at row F1 (§1.-587). FR-BDF: exogenous ratio. | Any IG shock, and IG's response to potential. Probably the "government investment" sign cells in lines 75-76 [inferred]. | No. | Tier D with `au_rho_ig` at zero, `res_AU_IG` impulse. |
| 4 | `diff(log(AU_G))`, `fiscal.mod:356-357`; `fiscal_block_report.txt:24` | `au_ecm_pac_g` 0.05 ported; anchor test native -0.0013 (s.e. 0.0135), t -3.81, "DIFFERS at 5 %". | FR-BDF G shock rho 0.9 (p.108); ECB-BASE trend correction 0.1 (eq 23). | The class G shock is twice FR-BDF's cumulative size (20 against 10 quarter-%), which feeds finding 1. A calibration needed for closure but not disclosed. | No. | Disclose; Tier D at 0.10. |
| 5 | `AU_YH_INC_AGG`; `AU_YH_DIS_REP` | Row DW (first form) scaled the three old legs by 1 - s = 0.899, but the stabiliser add-back and `au_dis_tax` sat outside, unscaled. | n/a (internal) | TX1's -0.70 becomes -0.669; a stabiliser dollar weighs 11 % more than a wage dollar; FC1's "tax dollar = transfer dollar" is 4.5 % apart. | No | **FIXED 2026-11-17 before landing: the battery was stopped and row DW rewritten to apply the leg to disposable income as a whole.** |
| 6 | `AU_B_G`; `AU_TAU_STAMP_GAP`; `AU_TLS_N` | Revenue = rate gap x fixed share (0.55, 0.47, 0.2); only the resource base is endogenous. Stamp duty moves house prices and turnover but books no revenue. GST is booked at 0.55 of GDP in the budget and at actual nominal consumption in product taxes. | ECB-BASE eq (19), p.21: revenue = rate x macro base. FR-BDF p.13: same. | Budget is blind to composition; a stamp-duty or land-tax swap has no fiscal side. | The relative-price omission is R104; these are not. | GST impulse: compare `0.55*gap` with the change in product taxes over GDP. |
| 7 | `AU_PI_C` | `au_pc_gst` 0.05 ported; error-correction speed re-estimated at 0.0579 (reference 0.03). Long-run GST pass-through = 0.05/0.0579 = 0.86; 5 % in the first quarter. The loading-against-speed class. | n/a | GST shock: margins carry the tax for years, and 14 % permanently. | FINDINGS F2 notes "slowly"; the long-run ratio is new. | Sustained GST path, R0. |
| 8 | the sector financial accounts | `AU_B_F/H/N`, `AU_W_F/H/N_GAP`, `AU_YF_*`, `AU_TAU_F/N_GAP`, `AU_CP_GAP` and `AU_B_ROW` have no live reader. `AU_B_ROW` is a second external balance unrelated to Check CA's. | FR-BDF eq (116)-(124), pp.94-95, are live there. | Reporting hazard only. | `AU_CP_GAP` filed; rest no. | Mark as reporting, or delete. |

## Fiscal block against the references (the agent's)

- **Form.** The FR-BDF simulation-mode budget (share form, transfers as instrument, eq 125) with ECB-BASE-type tax-rate gaps (eq 20).
- **Provenance.** Every fiscal coefficient is ported or imposed; the only native fits contradict the port (finding 4).
- **G shock.** The rule is faster and oscillatory (1); G is more persistent (4); 57.7 % of G is own value added, so it hires at once.
- **Tax shock.** Rate gaps decay, so a "permanent" change needs a path; the rule returns about half through transfers within two
  years; bases do not respond (6).
- **PAYG.** The gap's long-run cyclical loading fell from 0.625 to 0.223 when its speed was re-estimated; near bracket-creep arithmetic.

## Supply block against the references (the agent's)

- Aggregate potential is a CES on actual total capital and efficiency labour; FR-BDF eq (43) uses actual market capital with a trended
  non-market sector; ECB-BASE eq (41) actual aggregate capital. A temporary investment fall lowers potential persistently in all three.
- Sector potentials do not add to the aggregate after capital-composition shocks (disclosure 7 / R108); public capital is in neither.
- The equations that read the output gap inherit the permanent gap after a commodity rise.

## Checked and found clean (the agent's)

Gross mixed income rides the labour leg (weight 0.896 = compensation + mixed income; ECB-BASE's own convention). Resource revenue
units; debt-law scale and dilution; FC1 and TX1 on the three-leg base; every `/100` bridge in these blocks. Not verified: the EMMA and
AUS-M papers.
