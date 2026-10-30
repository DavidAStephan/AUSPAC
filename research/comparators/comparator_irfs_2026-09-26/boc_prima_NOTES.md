<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 316f287 | flags:  | written: 2026-10-30 -->
# BOC-PRIMA — Bank of Canada, "Prima: The Bank of Canada's New Projection and Policy-Analysis Model — An Overview"

Coletti, Kuncl, Harding, Matveev, Özden and Zhang, Staff Analytical Paper 2026-47 (DOI 10.34989/sap-2026-47). The PDF is in
`references/boc_sap2026-47.pdf`, which is gitignored like every reference. Digitised 2026-10-30 for Programme BC
(`research/model_build/programmes/prima_lessons_workflow_2026-10-30/`, row BC0.1; register §1.-1087).

**Method.** The charts are raster images in the PDF. They were rendered at 110–130 dpi (`pdftoppm`) and read BY EYE against the
printed gridlines. This is not a tool trace. Each row's `precision` is about half a gridline. The equations, and the persistence of
the demand shocks, are in a technical report that has not been published yet (Alves et al., forthcoming). Prima is model-consistent
by default. Its rule is r = max{ELB, ρ r(−1) + (1−ρ)[r* + φπ(E π^yy_{t+4} − π*) + φy gap]} (eq. 3); its coefficients are not
printed.

| chart (PDF page) | what | extracted |
|---|---|---|
| Chart 1 (p.9) | CPI y/y after consumption, housing and export demand shocks, each sized to +1 % of GDP on impact | all three lines, Q1–Q20 |
| Chart 2 (p.10) | world energy price +10 % held 2 vs 8 quarters (expected duration), then back | panels a–d, both lines |
| Chart 3 (p.12) | intermediate- vs final-services shock | NOT extracted: no AUSPAC counterpart (no production network) |
| Chart 4 (p.13) | +100 bp: CPI components (bars) and total (line); shelter components | panel a total line only; bars and panel b (mortgage interest costs, which Australia's CPI excludes since 1998) skipped |
| Chart 5 (p.14) | +100 bp: component responses by cost channel | NOT extracted (production-network decomposition) |
| Chart 6 (p.16) | +100 bp: per-person consumption excluding shelter, total and three household types | total line only |
| Chart 7 (p.18) | permanent +1 % population | every line of panels a–f |
| Chart 8 (p.25) | post-pandemic CPI history exercise | NOT extracted (a forecasting exercise; out of Programme BC's scope) |

**Axis scales used.** Chart 1: −0.1..0.5 (0.1 grid). Chart 2: a 0..16, b and d −0.3..0.4, c −3..3. Chart 4a: −0.30..0.05 (0.05 grid).
Chart 6: −0.6..0.1 (0.1 grid). Chart 7: b −1..−0.3, c −0.4..1.2, d 0.26..0.44, e −2..10, f −0.1..0.4.
**Mapping caveats** (AUSPAC's arms are `prima_*` in `comparator_arms_probe.m`):
- AUSPAC consumption includes rent and is not per person.
- AUSPAC has no rental/owner split of the stock or of investment.
- Prima's demand-shock persistence is unknown, while AUSPAC's arms are one-quarter equation residuals.
