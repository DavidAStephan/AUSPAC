<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-584 -->
# ROW P0.4 (= E.2) — class bands v3 under R93

**Object** (workflow §3 P0; R93). v3 adds, with `[vec]/[read]/[stated]` provenance and NA where unpublished: (a) the LR arms'
transitions (`eps_pop_bar`, `eps_eff_bar`, permanent `eps_pibar_au`); (b) eps_c and eps_tp rows; (c) the eps_i 10-y leg scored.
Each new row is disclosure-first for one landing battery.

**What the sources publish** — text search of all ten reference PDFs (`pdftotext`), then the figures READ in session:

| arm | source | disposition |
|---|---|---|
| eps_eff_bar (+1 % labour efficiency, permanent) | FR-BDF wp736 §5.2.7, Fig 5.2.7 p.115 (the SAME object: a permanent +1 % level of trend labour efficiency, phased in with estimated persistence); ECB-(RE)BASE WP2965 Fig 8 p.39 (productivity, scaled so potential GDP +1 % on impact, FX fixed) | **11 SIGN rows** — the normalisations differ, so by the file's own #SIGN doctrine a sign and never a level |
| eps_c (household consumption) | ECB-(RE)BASE WP2965 Fig 14 p.45 (1 % of GDP ex-ante residual shock, three regimes) — n = 1 family | **2 SIGN rows** (GDP AGREE+, policy rate AGREE+); the twin normalises on the consumption peak, not the ex-ante impulse |
| eps_pop_bar | none — D §0.3, re-checked 2026-09-25 | `#NOBAND` stands |
| eps_pibar_au (permanent) | none — "verified absent from wp736, WP1044, WP2315, WP2965, WP3119 and all three RBA PDFs" (D §0.3) | `#NOBAND` stands |
| eps_tp | already carried: three `#SIGN` rows (gdp AGREE−, business investment AGREE−, RER NA) and a live arm | nothing to add (see below) |
| eps_i 10-y | already a SCORED banded cell (one of the 40; row 11.12) | nothing to add |

The eps_eff_bar rows: GDP, consumption, business investment AGREE+ (both sources); dwelling investment, exports, imports,
real exchange rate (depreciation, certified sign +) AGREE+ n=1 (FR-BDF); CPI y/y AGREE− (both); policy rate AGREE− and 10-y AGREE−
n=1 (ECB; FR-BDF's rate is zero by construction); unemployment **SPLIT** (FR-BDF's unemployment rises first; ECB's employment argmax
rises). Every row's source text carries its figure value and page.

**A stale workflow claim found and recorded** `[stated]`: workflow §2.1 A6 and §2.3 call the term-premium shock "inert (res_AU_TP moves
one variable, itself)". It is not. Row 7.6 ported the term (`consumption_joint.mod:2352` `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP +
res_AU_I10Y`), and on L135A the eps_tp arm moves R0 GDP −0.52 @Q9 and business investment −4.47 @Q9. X4 (= 5.5) is taken up in
Phase P2, where it is closed by measurement.

**Changes (instrument only; no model change):**
- `dd_twin/parity/class_bands.txt`: v3 header block + 13 `#SIGN` rows tagged `R93-v3`. Every v2 row is byte-identical.
- `dd_twin/parity/shock_defs.m`: an `eps_eff_bar` arm in `'class'` mode only (so `shock_defs()` and `('equivalence')` are
  byte-identical). Kind `level`, `AU_EFF_L`, the twin's own LR2 size.
- `dd_twin/probes/class_table_probe.m`: an `eps_eff_bar` branch. IMP = 0.01, run once, and the realised `AU_EFF_L` shift at T is
  ASSERTED to be 0.01, read back off the path. No certified CSV, so no production column.
- `dd_twin/aux/check_three_regime.py`: **R93 disclosure-first**. A D3 violation on an `R93-v3` row with NO pinned history (in neither
  `D3_OPEN` nor `D3_VAL`) prints `R93 DISCLOSURE-FIRST` and is not a kill. The first `--repin` records the row, and the exemption
  expires by itself. Self-tests C19 (the exemption fires), C20 (the same row with pinned history KILLS on a lost sign) and C21 (a v2
  row without history still kills) all PASS; **self-test 27/27**.
- Verified: `lr_probe.m` builds its arm list explicitly (`tmp = {...}`), so the new class arm adds **no D0 row**. The simulated dseries
  carries exogenous variables (570 names, tested), so the assertion reads a real path. Both `.m` files: 0 syntax errors.

**State until the next battery:** the class table (09-25 09:29) is older than `class_bands.txt`, so the scoreboard reports D2/D3
**NOT MEASURED (stale)**. That is the freshness guard working. The next landing battery (L136A) runs the class table with the new arm.
Then, hand act: `--repin` (records the v3 rows), and the row is LANDED on that token.
