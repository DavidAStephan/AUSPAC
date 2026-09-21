# PHASE F — the feature ledger: what is absent, and a proposed final ground for each row
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-21 -->
<!-- ⚠ PRODUCTION's stamp. The twin side is dd_twin/aux/coverage_inventory.csv regenerated 2026-09-21 against twin model a2729186c39b. -->

**Status: a PROPOSAL for the principal, not an adjudication.** Nothing in `coverage_map_pin.txt` was changed on the strength of this
document except the four rows of §1 (features that were *built* since the pin was last touched and were still marked ABSENT).

## 1. Done now — four rows were a vintage behind (Check C PASS after the change; coverage 157 → 159 of 377)

| production | twin | relation | built by |
|---|---|---|---|
| `tb_gap` | `AU_TB_GAP` | PARTIAL (composite import gap, no energy split) | N2.1, §1.-472 |
| `inc_out_gap` | `AU_INC_OUT_GAP` | PORT | N2.1 |
| `nfa_gdp` | `AU_NFA_GDP` | PORT (`nfa_gdp_ss` = 0 in production, so the stock-EC is the same term) | N2.1 |
| `def_p_C_star_level` | folded into `AU_PI_C` | DDFORM (composite import object; launch-normalised) | N3.3, §1.-494 |

## 2. Where the ledger stands

57 production equations have no twin equation. **Every one already carries a written ground** (Check C asserts it): RULED 2, DESIGN 20,
**DEFERRED 35** (22 of them LIVE in production, 13 reporting-only). The workflow's finished state accepts only *present*, *DATA-BLOCKED*
or *OUT-OF-CHARTER*; **DEFERRED is not a final ground**, so Phase F is these 35 rows. ⚠ Their notes were written under the production-
parity charter and mostly say "constructible in one line; buys no coverage and closes no defect" — true then, and not the question now.

## 3. Proposed final ground, by family (LIVE rows; the 13 reporting-only rows inherit their family's fate)

| family | rows | proposal | cost |
|---|---|---|---|
| **The real-rate Euler channel** | `pv_r_lh_gap`, `dln_c_star_bar`, `dln_ih_star_bar`, `ln_C_star`, `ln_IH_star` | **OUT-OF-CHARTER** — every one exists to carry `alpha_c_r`, which is 0 and load-bearing (CLAUDE.md closed item; workflow row F.7) | none |
| **Energy import volumes** | `ln_m_e_level`, `ln_m_e_eq`, `m_e_gap`, `dln_m_e` | **DATA-BLOCKED** — `data/abs_6457_mpi_fuels.csv` is a *price* index (§1.-186(2)); no volume series is in the repo. `[stated]` by the pin; I have not searched ABS again | none, or a data task |
| **World demand as a law** | `dln_wdr`, `ln_wdr` | **DESIGN → final** — the twin holds `AU_WDR_L` as an exogenous level and the shock battery perturbs it directly; making it endogenous is a design change to the export block's forcing, not a feature | none |
| **Sector output levels** (the per-industry template, F.4) | `ln_Q_m`, `dln_Q_m`, `ln_Q_ag`, `dln_Q_ag`, `ln_QN_dw`, `ln_Q_dw`, `ln_Q_nonfarm`, `dln_y_star_dw` | **BUILD** as residual-free reporting identities on objects the twin already carries (`AU_QNM_CYC + AU_QM_TREND + AU_QM_GAP`, etc.). ⚠ This is the multi-industry content the principal singled out; it is the one family where "absent" is visible to a reader of the model | ~1 row each; no behavioural effect, so an R0 replication check suffices |
| **Reporting prices** | `pi_au_trim`, `pcost_nm_rel` | **BUILD** (one line each; read by nothing in production either) or **OUT-OF-CHARTER** — principal's taste | trivial |
| **GDP(E) supply reconciliation** | `sup_rec_E` | **BUILD with the probe's scale floor** — it was built, passed every wall and was reverted because `pf_resid_twin.m` scales a residual by variables that all sit at the solver's noise floor (fiscal.mod [D5]). The defect is in the probe | one instrument row + the port |

Not in this table because their ground is already final: `i_LB_firms`, `i_BBB` (RULED — they read production's `i_10y` LEVEL, a closed
substitution) and the 20 DESIGN rows (sector employment leaves, the nominal P×Q share overlay — workflow row F.5 flags the overlay as a
candidate OUT-OF-CHARTER **if the principal rules**; it is 15 reporting rows and the RDP's nominal-share tables are its only consumer).

## 4. What I need from the principal
1. Accept §3's grounds as the ledger's final ones (or mark the rows to build instead).
2. **The sector-level family:** build now (before re-estimation, so stage G sees the final variable set) or after.
3. The nominal P×Q overlay: in or out of charter.
