# SCOPING P69 — the housing house-price data precondition **CLEARS**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 03ec7b67 | written: 2026-08-25 -->

Driver §3 STEP 4: *"⚠ The only step with a DATA precondition — an ABS house-price series must clear
`get_series` first. **Scope that BEFORE writing the rule**; if the series does not clear, say so and
move on rather than substituting."* Scoped here, MATLAB-free, **before** any P69 rule is written.

## THE FINDING — the series exists and covers the range `[stated]`

`data/house_price_spliced_ext.csv` — **267 observations, 1959Q3 → 2026Q1, zero blank cells.**
Built by `data/build_house_price_extended.m` / `build_house_price_spliced.m`; column `ph_spliced`.
It reaches **2026Q1**, the same terminal quarter as `data/manual_data_quarterly.csv`, so it spans the
twin's estimation range (`business_inv.m` and its siblings start at 1995Q1) with ~35 years to spare.

## THE `get_series` QUESTION, ANSWERED PRECISELY `[stated]`

**`ph_spliced` is NOT exposed through `data/get_series.m`** (grep = 0). **That is not a blocker, and
the driver's phrasing slightly mis-states the contract:** CLAUDE.md's rule is *"Builders read raw
files; estimators read through `get_series`."* `dd_twin/data/build_dbase.m` is a **builder** — it
already `readtable`s five raw CSVs directly (`manual_data_quarterly.csv`,
`mining_investment_quarterly_cvm.csv`, `model_data_quarterly.csv`, `dwelling_data_quarterly.csv`,
and the trade files). Adding a sixth is the **established, correct** path for this file.

## VERDICT

**P69's data precondition CLEARS.** The rule may be written. `[stated]`

⚠ **What is NOT scoped here, and must be, before the rule is written:** whether the twin can build
the three *objects* production's legs multiply — `ph_gap` for `a_ih_ph`, the new-dwelling relative
price `(p_IH_level − p_C_level)/100` for `a_ih_pnew`, and `c_eg` — from `ph_spliced` plus what the
dbase already carries. A price *level* series clearing is not the same as its *gap* and its
*deflator ratio* clearing, and §1.-151 measured that these legs are why an appreciation LOWERS
production's IH and RAISES the twin's. **Read the equations on both sides first** (driver §2).
