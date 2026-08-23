# THE PERMANENT-DIFFERENCE LEDGER — driver §1 criterion 2

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293 | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 | STATUS: ✅ RULED 2026-08-24 by delegation (§0) — the machine-readable form is dd_twin/aux/equivalence_ledger.txt -->

**What this is.** One entry per named difference between the twin and certified production, each
carrying: *what differs · why it is permanent · which legs/tiers it LICENSES · the register cite ·
ratification status*. Derived from `COVERAGE_PORT_PLAN.md` §2–§4's ⚖ items, the block reports'
`dropped companion legs (disclosed)` lines, `shock_battery.m`'s frozen registry (rule P40 C6),
the `eps_ibar_us` null-port verdict, and the belief-architecture difference. **An unratified entry
attributes nothing** (driver §4.4): until the principal's ruling is recorded in column R, every leg
that would cite an entry here is a `DEFECT` in the harness, not an `ATTRIBUTED`.

**Licensing grammar** (the harness reads this mechanically — see `DECISION_RULE_P51.md` §2):
`tiers` ∈ {`1` sign, `2` phase, `3` magnitude}; `legs` are certified CSV column names or `*`;
`shocks` are certified shock names or `*`. An entry licenses a miss only if it licenses EVERY tier
that missed (P40 C6's own rule — a magnitude absence does not excuse a sign miss).

## §0 ⚖ THE RULING (2026-08-24) — delegated by the principal, recorded verbatim

The principal's instruction: *"make a decision for me, the goal is to have a twin model version
that replicates the production AUSPAC IRFs (at least for VAR-regime shocks)."*

**The decision, derived from that goal:** a difference is PERMANENT only if it *cannot* be
ported into the twin; every difference that *can* be ported is a PORT ITEM on the ratchet, whatever
the plan previously recommended. Consequences, entry by entry:

| entry | ruling | R |
|---|---|---|
| PD-1 industry disaggregation | **PERMANENT** (the twin's charter; the SUB is exact in the aggregate) — licence stays **magnitude-only, capped at ln-ratio 0.06** | RATIFIED |
| PD-2 resource/agri export weights | **PORT ITEM → §B `exports`** (the resource component rides the twin's mining block; the agri component is an exogenous data path, as production's own data is) | → §B |
| PD-3 house-price / credit legs | **PORT ITEM → §B `housing`** (production's house-price index and IH deflator are data series; "no index in the twin" is a data-object gap, not an impossibility) | → §B |
| PD-4 resource-fiscal satellite, PD-5 forecast modes | PERMANENT, licensing nothing | RATIFIED |
| PD-6 insulated belief-VAR architecture | **PORT ITEM → §B `belief-architecture`** — under the replication goal the `b_*` copies and the §1.-79 wedge are *production's IRF-relevant design* and must be reproduced, not licensed away | → §B |
| PD-7 term structure | **PORT ITEM → §B `financial`** — production's VAR-regime 10y is not model-consistent EH either (R-B3(a) was about EH, not about production's form); port production's 10y equation | → §B |
| PD-8 foreign rate (`eps_ibar_us` null port) | **PORT ITEM → §B `financial`** (port production's UIP with `ibar_us`; distinct from §1.-86's closed-loop *forcing*, which stays killed) | → §B |
| C-1 FX object | → §B `financial` (sign NOT licensed) | → §B |
| C-2 government share rule | → §B `fiscal` (sign licensed by derivation from the wiring only) | → §B |
| C-3 endogenous `AU_PIBAR` | → §B `policy` | → §B |
| C-4 `AU_UBAR` convention + D1 | convention → §B `supply`; **D1 licenses NOTHING** (a defect both models share creates no difference between them) | → §B |
| C-5 population double-carry | → §B `supply` | → §B |
| C-6 participation leg | → §B `employment` | → §B |
| C-7 D3 | → §B `pQ`+`wages` | → §B |

**Net:** three permanent entries (PD-1 bounded, PD-4, PD-5); everything else is a port item.
Sign misses are licensed in exactly two places: `employment` on `eps_pop_bar` (the killed
population leg, F3) and `fiscal` on `govt_consumption_pct` (opposite sign by construction, read
off the equation). **Every other sign miss is a DEFECT.** The machine-readable ledger the harness
and Check Z read is `dd_twin/aux/equivalence_ledger.txt`; this file is its prose record.

## §A — ⚖ PERMANENT (as first proposed; superseded entry-by-entry by §0): recommended never-ports (need ratification, column R)

| id | what differs | why permanent | licenses (tiers · legs · shocks) | cite | R |
|---|---|---|---|---|---|
| **PD-1** | five-way industry disaggregation absent; industry VA gaps (`yhat_nmk/dw/q_m`) are SUB'd by the aggregate | the twin's charter (S02); combo-equals-aggregate (`def_yhat_au`) makes the SUB exact in the aggregate; individual h-weights ≤ 5.8 %; porting = the full industry block for ≤ 6 pp of any companion weight | `3` · `consumption_pct, business_investment_pct, dwelling_investment_pct, cpi_inflation_qtr_pp, unemployment_gap_pp` · `*` — **magnitude only, and bounded: an entry citing PD-1 alone may not license a relative miss above 0.06** (the largest h-weight it accounts for) | plan §2.3, §4 row 1 | ⬜ |
| **PD-2** | exports' resource/agricultural weights `w_x_res`/`w_x_ag` (61.6 % of production's export block) are absent; `AU_X_O` carries world demand alone | they ARE the industry disaggregation on the trade side (§1.-100: production's trade blocks are not PAC blocks; the missing weights are the resource/agri industry exports) — falls with PD-1 | `3` · `exports_pct` · `*`; **not** phase, **not** sign | §1.-100; registry `exports_pct` | ⬜ |
| **PD-3** | housing-credit + leverage satellites, and the house-price index / IH deflator (`a_ih_ph`, `a_ih_pnew`) | reporting-layer in production's own taxonomy for credit/leverage; §1.-96 measured the house-price legs ABSENT AND PERMANENT (no house-price index, no IH deflator in the twin's data objects) | `2,3` · `dwelling_investment_pct` · `*` — phase and magnitude of the dwelling leg only; ⚠ a dwelling SIGN miss (eps_s, eps_pibar_au today) is NOT licensed | plan §4 row 2; §1.-96; registry `dwelling_investment_pct` | ⬜ |
| **PD-4** | resource-fiscal satellite | reporting-layer; no h-vector loads it | *nothing on the 15 certified legs* — entry exists so the absence is on the record | plan §4 row 3 | ⬜ |
| **PD-5** | forecast / optimal-control operational modes | operational tooling, not model content | *nothing on IRFs* | plan §4 row 4 | ⬜ |
| **PD-6** | the insulated belief-VAR **architecture** (`b_*` state copies; beliefs-about-states) — the twin reads live states in `pe_*` | WALL 5/5b proves the h-weights identical bit-for-bit given the companion; the difference is ratified through the whole parity chain; the BELIEF/REALIZED persistence wedge (perceived `a1_i` 0.93 vs the realized Taylor rule) is production's own design (§1.-79) | `3` · `policy_rate_ann_pp, policy_rate_qtr_pp` · `*` (the wedge); `3` · every PAC-host leg · `*` **only for the residual after the block's companion has ported** — i.e. PD-6 may be cited for a PAC leg only when that block is NOT in §B's unported inventory | plan §4 row 5; §1.-79; registry `policy_rate_*` | ⬜ |
| **PD-7** | term structure: no model-consistent EH 10y (R-B3(a) option (b) permanent) — the EH mapping excludes the rule's own reaction legs (`blocks/financial.m` named debt) | §1.-101/§1.-108: option (a) FEASIBLE but LEG C 1.510e-03 → 1.240e-02, killed on a measurement, ruled permanent | `2,3` · `long_rate_10y_qtr_pp` · `eps_i`; `3` · `business_investment_pct` (via `AU_RKB_GAP`) and `real_exchange_rate_pct` (via UIP) · `*` | §1.-101, §1.-108; plan §4 row 6 | ⬜ (already closed — ratify the LICENSING only) |
| **PD-8** | `eps_ibar_us` NULL PORT: no foreign/world interest rate anywhere in the twin (0 exo / 0 endo match; retrospective control on `au_pac.mod` fires 2) | measured absence with a stated falsifier; synthesising a leg = §1.-86's closed-loop-forcing shape + the Check J fabricated-weight class | the whole shock reports `NULL PORT`, no leg verdicts — **⚠ see §C-1: under §1.-136 FULL FIDELITY this is arguably an UNPORTED financial-block item, not a permanent difference** | §1.-127, `shock_battery_report.txt` null-port section | ⬜ **principal to choose §A or §B** |

## §B — UNPORTED INVENTORY: the closed vocabulary for `ATTRIBUTED(unported:<blk>)` (the ratchet)

Not permanent. Each row is a `COVERAGE_PORT_PLAN.md` item; a leg attributed here counts toward the
per-block ratchet the port sessions must drive down. A leg may cite a row only if the harness can
DERIVE that the leg's twin variable is that block's host, or that its reference closure reaches
that block's host (the `phase_attribution.m` closure machinery) — never by assertion.

| blk | what is unported (today-share, plan sizing) | licenses (tiers · legs) | cite |
|---|---|---|---|
| `mining` | belief companion + speeds (`au_ecm_pac_mining` 0.0347 vs 0.1269) + pcom bar/gap split (98.4 %, S) | `2,3` · `business_investment_pct` (mining share), `gdp_pct` | plan §1 |
| `ib_nm` | companion + speeds (0.0586 vs 0.0960-class) + `tau_CIT` (~87 %, M); the §1.-79 D2 weak-rate-channel debt (user-cost ~14 % of the peak) | `2,3` · `business_investment_pct` | plan §1; registry `business_investment_pct` (A) |
| `employment` | companion + speeds (0.0717 vs 0.5034, 7.02×); `n_nm` population leg KILLED at K7 (§1.-99 ceiling) | `1,2,3` · `unemployment_rate_pp, unemployment_gap_pp, employment_pct` — **sign licensed ONLY on `eps_pop_bar`** (the killed population leg, F3 of `FINDINGS_P40_P44`) | plan §1; §1.-99 |
| `housing` | companion + speeds (0.0790 vs 0.5397, 6.83×) (~60 %, M) | `2,3` · `dwelling_investment_pct` | plan §1; registry (A) |
| `pQ` | companion + speeds (0.0491 vs 0.2577) + `tau_GST`; sits inside the D3 wage–price loop (M–L) | `2,3` · `cpi_inflation_qtr_pp`; `3` · every nominal leg (D3's 2–7× nominal-vs-real split, §1.-134(7)) | plan §1; §1.-134 |
| `wages` · `exports` · `imports` · `fiscal` · `policy` | speeds-only ports (S each) | `2,3` · the block's own leg (`exports_pct`, `imports_pct`, `govt_consumption_pct`, `policy_rate_*`); imports' expenditure-weighted basis (registry `imports_pct`) | plan §1 |
| `consumption-remainder` | live potential-level income leg (NW-m); wealth / HtM / DSR / deposit / wage-bill legs (`a_c_w` 0.119, `beta_cl` 0.513, `beta_ct` 0.273, `beta_cp` 0.094, …; NW-L) | `3` · `consumption_pct`; `2` only where the closure shows the late component is one of these | plan §3; §1.-137 |
| `yhat_nm` | non-mining output gap object (NW-m; five companions read it at 9–26 %) | `3` · every companion-driven leg (bounded by the mining share of the gap) | plan §2.1 |
| `supply/kappa_xq` | world demand into MARKET POTENTIAL (`kappa_xq`), absent — the theta-zero closure | `2,3` · `gdp_pct, unemployment_*` · `eps_wdr` | registry `eps_wdr` |
| `null-legs` | `govt_investment_pct` (public investment) and `gdp_deflator_inflation_qtr_pp` (VA deflator — the twin's price host is a CPI object) | the leg reports `NULL LEG, NAMED`; neither INSIDE nor DEFECT; **⚖ §C-4 asks whether either is permanent** | §1.-134(5); plan §4 row 7 |

## §C — ⚖ OBJECT DIFFERENCES THE PLAN DOES NOT PLACE: rulings owed

These carry frozen-registry attributions today but sit in NEITHER §A nor §B of the plan. Each
needs a ruling — *permanent* (→ §A) or *port item* (→ §B, with a block) — because under
§1.-136 FULL FIDELITY FIRST a "measured object difference" is a port candidate unless ruled otherwise.

| id | difference | today's registry text (tiers it excuses) | my recommendation |
|---|---|---|---|
| **C-1** | FX object: `AU_S_GAP` is a NOMINAL TWI gap with EXACTLY ONE driver (`AU_I10Y_GAP`); production's `s_gap` is REAL with ToT, world-rate and NFA legs | registry `real_exchange_rate_pct` (1,2,3) — ⚠ excuses SIGN | **§B, new block `financial/FX`** (S–M): the plan's §1 table omits the financial block entirely; PD-8's foreign rate is the same item. Until ported, the FX leg may be `ATTRIBUTED(unported:financial)` on tiers 2,3 only — **sign is NOT licensed** (a wrong FX sign passed every magnitude gate once before; CLAUDE.md) |
| **C-2** | `AU_G_O` is a SHARE RULE on lagged GDP; production's `ln_G` has no output feedback (`phi_g = 0`, RETIRED §1.-60) — opposite sign by construction | registry `govt_consumption_pct` (1,2,3) | **§B `fiscal`**: a speeds-only port cannot fix a different target spec, so the fiscal S-port must carry the target respec. Sign licensed until then ONLY because the sign is derived from the wiring (registry text reads it off the equation), not asserted |
| **C-3** | `AU_PIBAR` is an endogenous AR with indexation; production's `pibar_au` is exogenous | registry `eps_pibar_au` (2,3) | **§B `policy`** — the S-port of the policy block should carry production's exogenous target; licensing 2,3 on `eps_pibar_au` legs until then |
| **C-4** | `AU_UBAR` exogenous LEVEL vs production's AR(0.97) `u_star_gap`; plus D1 (circular NAIRU — production's defect as much as the twin's) | registry `eps_ustar` (2,3) | **split**: the convention mismatch → §B `supply` (ARM B already measures it); D1 → **§A PD-9 permanent-by-symmetry** (both models carry it; nothing in the port order removes it) — licensing `2` on `eps_ustar` legs only |
| **C-5** | population carried twice (`AU_POP_L` vs `AU_NSUP_L/AU_LSUP_L`, §1.-96) | registry `eps_pop_bar` (2,3) | **§B `supply`/`housing`** — a normalisation-object defect, not a difference to keep |
| **C-6** | `u_meas_rep` participation leg (production's unemployment object is a cyclical deviation with an LFP leg; the twin's `AU_U` is a level) | registry `unemployment_rate_pp` (3) | **§B `employment`** |
| **C-7** | D3 — nominal-level near-unit-root (wage–price homogeneity, half-lives 66–74q, `W3e` red) | (implicit in the nominal 2–7× split) | **§B `pQ`+`wages`** — do NOT ratify as permanent: production has the same homogeneity and a pinned nominal level; whether the pQ/wages ports close D3 is exactly what the ratchet will measure |

## §D — WHAT THE LEDGER DOES NOT DO

It licenses nothing until column R is filled. It does not restate any number (every value above
is read from `model_object.json` / the block reports / the plan and cited). It does not soften a
wall: sign misses are licensed in exactly two places (PD-3 explicitly NOT; §B `employment` on
`eps_pop_bar` only; C-2 by derivation), and every other sign miss stays a DEFECT.
