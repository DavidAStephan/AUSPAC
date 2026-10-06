# Why a dwelling supply shock displaces market GVA one-for-one, and what to do about it — FOR THE PRINCIPAL'S REVIEW (register §1.-550)
<!-- written 2026-09-23; model of record consumption_joint.mod 0524dac58514 (IG4 built, κ_qh = 1, not landed). Tier 0, R0, T = 200, one
     scratch copy (make_ig5dw_scratch.py, driver ig5dw_diag.m, evidence/ig5dw_diag.txt; scratch deleted). Nothing built. -->

**Written for:** the principal, deciding whether ruling (A), the rent device withdrawn at §1.-534, comes back.

**The fact** `[stated]`. A one-quarter +1 % dwelling supply gap (`res_AU_YHAT_DW_GAP` +0.01) raises OD output $0.60 bn at Q1. Per $ of that
rise, GDP moves **0.00** and market GVA **−1.00**. The sector probe's leak line and this driver agree, and that agreement is the control.
The displacement persists: at Q4 GDP is +0.03 and market −0.99; at Q20 GDP +0.43 and market −0.63. Cumulated to Q40, OD output is
+10.2 $bn, market GVA −8.0 $bn and GDP +2.5 $bn. The late GDP comes from two second-order channels, not from rent: the dwelling gap in the
housing-investment target (`consumption_joint.mod:2463`) and `AU_DLN_C` → `AU_B_H` (:2172, :2832).

**Why, and why it reopens a ruling** `[stated]`. §1.-534 withdrew (A) on the ground that the demand accumulator routed rent through dwelling
capital, via `AU_K_DW_USE·au_s_crent·(au_m_crent − au_m_cnr)` in `AU_Q_NM_DEM_L`. Since IG2 that accumulator is read only by the three
`AU_YHAT_*_REP` tilt reports (:3117–3132). Market GVA is the level residual of GDP(E), and no consumption object sees OD output. **The
ground for the withdrawal no longer holds for the level.** In the national accounts OD output *is* rent consumption, actual plus imputed.
The module's own design principle 2 names rent as dwellings' expenditure home. So OD output with no consumption counterpart is an
accounting gap, not a behaviour.

**The data.** Rent is `s_crent_val` **0.2176** of household consumption (gross value, IO bridge). A $ of rent carries **0.81** OD VA
(`dw_c`/s = 0.1766/0.2176; `dw_cnr` = 0), **0.14** market VA (`m_crent`) and about 0.04 of imports and taxes.

**The options, measured on one scratch copy whose no-shock path equals the record's exactly** (control: `AU_C_RDEV` ≡ 0 and GDP identical
to 0.0e+00; the dwellings share of GDP is 8.54 / 8.34 / 8.13 / 8.04 % at Q1/Q20/Q100/Q200 under every option):

| per $ of OD output | (c) keep and disclose | (b) re-cast the gap shock as rent | (a) rent device, reference form |
|---|---|---|---|
| gap arm, Q1: GDP / market / consumption | +0.00 / −1.00 / 0.00 | **+1.26 / +0.25 / +1.25** | +1.26 / +0.25 / +1.25 |
| gap arm, cumulative Q1–Q40, $bn: OD / market / GDP | +10.2 / **−8.0** / +2.5 | +10.8 / +0.5 / +11.3 | +10.8 / +0.9 / +11.7 |
| gap arm, cumulative Q41–Q200, $bn: market / GDP | −1.7 / +0.2 | −4.2 / −4.0 (a demand payback) | −4.0 / −3.8 |
| gap arm, u-gap (largest on the grid Q1/2/4/8/20) | −0.017 pp @Q2 (GDP −0.004 %: a noise-scale Okun sign) | −0.052 pp @Q8, right-signed | −0.052 pp @Q8, right-signed |
| investment arm (`res_AU_IH` +0.01), Q41–Q200, $bn: OD / market / GDP / consumption | +0.99 / **+0.13** / +1.42 / +1.17 | identical to (c) by construction | +1.05 / +0.58 / +1.73 / +1.93 (of which rent +1.29) |

**What the table says.**
1. The one-for-one displacement belongs to the **supply gap shock**, not to dwelling capital. When the stock rises through investment, the
   record already delivers the extra OD output to GDP: about $1.2 of consumption per $ of late OD output. This run does not decompose
   that response; housing wealth and income are the likely channels `[inferred]`. (b) and (a) deliver the gap shock identically on impact, with the right sign on market GVA and on Okun.
2. **(a) in reference form double-counts on the investment arm.** It adds rent on top of a consumption host that already responds to
   housing, taking market GVA from +0.13 to +0.58 $bn. The true (a) makes consumption a non-rent host plus rent (`ROW_IG1A_SPEC.md`). That
   needs the ABS 5206 rent series and a re-estimated consumption host with ten readers. Its no-shock composition (rent following the stock,
   not income) is **not measured here**. Stated limit of this form: the rent term carries no TLS or import content, so the market residual
   receives the whole non-OD share (0.23 per $, against the bridge's 0.18).
3. **(c) contradicts design principle 2 and P-7's intent** ("every dollar of VA change has a named expenditure home").

**Recommendation: (b), as a small row after IG4 lands.**
- The build: total consumption = the host + a rent term driven by the dwelling gap's residual component, read by GDP(E), TLS and the tilts.
- No data row, no re-estimation. It is the IG6 pattern: a shock's carrier is re-cast to match what the accounts say it is.
- Keep **(a)** as the principled end state for IG7 (the income account), where consumption is re-specified anyway. Re-taking ruling (A)
  now would re-estimate consumption twice.
- ⚖ **The principal's call:** re-take (A) now, take (b), or keep (c) and disclose it.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-23 -->
