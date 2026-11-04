<!-- model-sha1: 668810a0e826f43a5692582a437a73ab352459af | written: 2026-11-04 -->
# Programme IRD: the marked IRF divergences against the comparator models (ruling R408, register §1.-1130)

The principal, 2026-11-04: "design and implement a comprehensive workflow to address any lingering model issues. read over the IRF comparisons in
the artifact. note where they differ markedly from the comparator models and 1) diagnose issues 2) design edits/investigations 3) implement, 4) land".

**R408, read as:** an overnight delegation to open a programme from the Glance page's comparator panels, and to diagnose, design, implement and land the rows that pass their pre-set bars.

**Standing rules that apply:**
- Comparator bands are warnings: a magnitude is never a landing criterion, and nothing is tuned into a band.
- No change against a significant estimate.
- No closed item is re-opened.
- No bar is moved after its result: such a change is the principal's act.
- One landing battery per batch, every D-row read, walls block.
- Commits are allowed (delegated); nothing is pushed.

## Step 1: the divergence read (done)
The Glance page's 17 figures (215 panels, R0) are generated from `glance_irfs.json`, the FWVC1 full comparator re-run on 668810a0e826. Each panel's peak was set against the paper's lead variant (`evidence/divergence.txt`; family aggregation in the register entry). Flagged at more than 2×, under 0.5× or wrong-signed:

| family | what differs | status |
|---|---|---|
| **Exchange rate (FR-BDF 2026 4.3.1)** | 2–4× on GDP, CPI, consumption, investment, wages; persistent to Q40 and beyond | **NEW, diagnosed below: row IRD1** |
| Productivity (FR-BDF 2019 5.2.7) | exports 2.7×, output gap 2.2× (one comparator) | open: re-read after IRD1 |
| Term premium | GDP, investment, housing 0.03–0.4× | ruled: R382 (no long-rate leg), disclosure 43 |
| Oil | GDP 0.04×, consumption 0.25× | ruled: R361, §1.-1115 (a net energy exporter) |
| World demand | about half | ruled: R358, disclosure 12 |
| Cost push | unemployment wrong-signed, GDP 0.4–0.8× | disclosed: line 45 (R340) |
| Monetary | inside the family (GDP 0.52× ECB-BASE, 1.9× FR-BDF) | not marked |

## Step 2: diagnosis of the exchange-rate divergence (IRD0, done, `[stated]` from `auspac_ddform.csv`, R0)
**1. Most of the 2.5× is the instrument's sizing.** France's NEER moves 5.67 % on a 10 % euro appreciation, AUSPAC's 10 %. Per 1 % of NEER, the impact responses are close: exports 1.1×, GDP 1.4×.

**2. What differs is persistence.** At Q40 the nominal rate is back to +0.34 %, while AUSPAC's exports are still −3.9 % and GDP −1.4 %. The paper's are back: exports +0.6 %, GDP +0.1 %.

**3. The cause is two real exchange rates that are not tied together.**
- `AU_E_L = AU_E_L(-1) + d(AU_S_GAP) + d(AU_S_BAR) − λ_ppp·(PPP real − AU_S_BAR)(-1) + res`.
- The trade equations read the latent `AU_S_GAP`: non-resource and resource exports, tradables inflation, NFA revaluation, the belief VAR, and the A$ commodity price (R368, at the total real rate `S_GAP + S_BAR`).
- The PPP real rate (`AU_RER_PQ_GAP`) and the latent part by the cumulated PPP correction.
- **Under the comparator's NOMINAL pin**, the latent absorbs all of the correction: −(S_GAP + S_BAR) is +12.5 % at Q40 while the PPP real rate is −0.2 %. On the full-horizon pin it is still +9.7 % at Q100, with exports −3.6 % and NFA −39 pp.
- **Under the model's own unpinned shock**, the two still part: at Q12 the latent is +6.3 % and the PPP real rate +0.05 %.
- M18 (§1.-719) ruled the after-window non-reversion an instrument artefact. The in-window parting was not named there.

## IRD1: the real-exchange-rate identity (design, pre-registered)
**Edit.** `AU_E_L = AU_S_GAP + AU_S_BAR + AU_PQ_NM_CYC − AU_PCM_F_L + res_AU_E_L`. The nominal rate is the real rate plus relative prices, so the latent gap IS the PPP real rate. Every reader of `AU_S_GAP` is unchanged (R368 kept). λ_ppp leaves the law.

**Disclosed.** λ_ppp 0.0937 is PORTED (the reference's BIS estimate), not a dd-model estimate. Under the identity, the PPP gap's reversion is the gap's own law (au_s_rho 0.775, PORTED-BY-VALUE, unverified).

**Tier 0 bars, fixed before the run (`tools/fx_t0.m`):**
- **(a) History:** the identity's residual on the record's history is stationary (Dickey–Fuller t < −2.9).
- **(b) Model, R0:**
  - the latent and the PPP real rate coincide on the exchange-rate arms;
  - on an 8-quarter hold, |GDP| at Q40 ≤ 0.25× its peak;
  - the no-shock path is unchanged to 1e-6 on GDP, CPI, the nominal and real rate and exports (a STOP otherwise).
- **(c) Long run:** on LR4's permanent +1 pp target arm, GDP, exports, the NFA ratio and the real rate return to within 0.05 at T = 200.

**If the Tier 0 passes:**
- the block edit in `auspac/blocks/prices.mod` and `prices.m` (history residual in identity form) in a clone;
- pilot, screen (`run_screen.sh`), then the landing battery IRDL1 (an unused tag);
- the landing examples and the comparator sentinel;
- every D-row read.

**Kills:** any wall; a D0 row not in the slow-mode family; the D2′ ToT row past R383's 0.72.

**Not a criterion:** where the exchange-rate comparator lands against FR-BDF (a warning). A batch that fails is reverted, and the measurement is filed.

## Later rows
Read after IRD1 lands or fails: the productivity exports panel (2.7×). The other flags are ruled or disclosed (table above) and are not re-opened by this programme.
