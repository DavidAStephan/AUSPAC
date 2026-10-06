# SCOPING — THE `DATA:` BLOCKERS BEHIND THE FOUR FROZEN STATES: THE SEARCH, WRITTEN DOWN

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 7b42b4589b87 | repo-head: d7b82d99 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Required by `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **§7**: *"A `DATA:` blocker is the ONLY thing
that may become a RATIFIED ledger row, and only after the series has been looked for and not
found. **Write the search down.**"* Follows `FINDINGS_M4_STEP_C.md` §4. Production READ-ONLY.

---

## §0 WHY THIS EXISTS, AND WHAT IT FOUND

`FINDINGS_M4_STEP_C.md` measured **four core states the live twin cannot move**, carrying
**9.83 %** of `pQ_nm`'s belief vector and **10.61 %** of `ih`'s. Two of them —
`AU_YHAT_NMK_GAP` and `AU_YHAT_DW_GAP` — are M3's quasi-industries, and they are **also**
`FINDINGS_M4_STEP_A.md`'s named repair for the `eps_s/consumption_pct` sign inversion. Their live
laws `[stated: au_pac.mod:2285, :2288]`:

```
yhat_nmk_gap = rho_nmk*yhat_nmk_gap(-1) + beta_nmk_xed*yhat_us + beta_nmk_c*yhat_nm_dem(-1) + eps_nmk;
yhat_dw_gap  = rho_dw *yhat_dw_gap(-1)  + psi_dw*ph_gap(-1)    + beta_dw_c *yhat_nm_dem(-1) + eps_q_dw;
```

⇒ **two objects gate both: `yhat_nm_dem` and `ph_gap`.** Several documents call these `DATA:`
blockers. **Nobody had written the search down. This is it.**

⛔⛔ **AND THE FIRST THING IT FOUND IS MY OWN ERROR, MADE THE SAME DAY.**
`frozen_states_pin.txt` — a guard *I shipped hours earlier* — said `AU_YHAT_DW_GAP` was blocked
because *"the twin has no house-price index (S-3)"*. **That is false, and it was already refuted
by P69.** Corrected in the pin and in `dwelling.mod:317`, both marked. ⭑ *CLAUDE.md's evidence
rule names this exact failure: "If you cannot find something, say so rather than assuming what
'should' be there." **I asserted an absence without searching, inside a guard whose whole purpose
is to stop unexamined claims.***

---

## §1 `ph_gap` — **NOT BLOCKED. CLEARED AT P69, AND THE CLAIM OTHERWISE IS STALE PROSE.**

| | |
|---|---|
| **series** | `data/house_price_spliced_ext.csv` |
| **coverage** | **1959Q3 → 2026Q1**, 267 obs, **zero blanks** — the twin's panel ends 2026Q1 |
| **construction** | ABS **6416** RPPI (hedonic, 8 capital cities, A83728455L) verbatim from 2003Q3; chain-linked past its 2021Q4 discontinuation onto ABS **6432** mean dwelling price growth (`build_house_price_extended.m`); backward-chained pre-2003Q3 on `house_price_history_long.csv` |
| **verdict** | ✅ **AVAILABLE.** Already cleared in `SCOPING_P69_DATA.md`; `research/.../SCOPING_P69_OBJECTS.md:30` states it verbatim |

⚠ **TWO REAL CAVEATS, neither of which is "the series does not exist":**
1. ⛔ **`house_price_history_long.csv`'s pre-2003Q3 source is UNDOCUMENTED** — `PROVENANCE_GAPS.md`
   §2 (**HD-2**) records it as *"UNVERIFIED from the repo … likely Stapledon (2012) or an RBA
   long-run series"*, with an open TODO. **The twin's panel starts 1993Q2, so ~40 % of it would
   rest on an unattributed backcast.** That is a provenance debt, not an absence.
2. ⚠ **`ph_gap` is a GAP and the file is a LEVEL index.** Production builds it as
   `ph_gap = ph_gap(-1) + dln_ph` (`:3209`) — a cumulated growth deviation, needing a normalisation
   the twin must choose. **A modelling step, not a data step.**

⇒ **The correct blocker class is `UPSTREAM:`/modelling, not `DATA:`.** ⭑ And P69's own open
question was never the price index — it was the **dwelling-investment deflator**
(`p_IH_level − p_C_level`), which `SCOPING_P69_OBJECTS.md:20` records as *"ABSENT — and so is any
data path"*, and which it referred to the principal.

---

## §2 `yhat_nm_dem` — **THE ACTUAL EXISTS AND HAS NEVER BEEN CHECKED AGAINST IT. THE POTENTIAL DOES NOT.**

Production `[stated: au_pac.mod:3156]`:
```
yhat_nm_dem = ln_Q_nm_dem - w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs + w_qn_nm*eps_q;
```
⇒ it needs a **non-mining market ACTUAL**, a **non-mining market POTENTIAL**, and a mining-capacity
term.

### 2.1 ⭑⭑⭑ THE ACTUAL: `data/division_gva_splits.csv`, AND **NO DOCUMENT HAS EVER CHECKED IT AGAINST `yhat_nm`**

| | |
|---|---|
| **series** | `data/division_gva_splits.csv`, column **`q_market_exag`** |
| **coverage** | **1974Q3 → 2025Q4**, 206 obs |
| **construction** | ABS **5206 Table 6**, quarterly **seasonally adjusted chain-volume GVA by division**, selected **by series ID with a hard assert** on descriptor + "Seasonally Adjusted" + "$ Millions" (`build_division_gva_splits.m`) |
| **partition** | Construction (E) + goods (C, D) + market services (F,G,H,I,J,K,L,M,N,R,S). **EXCLUDED: A agriculture, B mining, O pubadmin, P education, Q health, Ownership of dwellings** |

⭑⭑⭑ **THAT EXCLUSION LIST IS PRODUCTION'S OWN NON-MINING-MARKET PARTITION.** Production splits GVA
five ways — mining `m`, non-mining market `nm`, non-market `nmk`, dwellings `dw`, agriculture `ag`
— and `q_market_exag` is exactly *market, ex-mining, ex-agriculture, ex-non-market, ex-dwellings*.
**It is `yhat_nm`'s actual.**

⛔⛔ **AND IT HAS BEEN IN THE REPO, UNUSED BY THE TWIN, SINCE 2026-07-23.** The twin reads it
**nowhere** `[stated: grep over dd_twin/ returns nothing]`. It was looked at **once**, on
2026-08-22, by `research/model_build/dd_twin_port/dd_twin_trade_2026-08-22/FINDINGS.md:44` — **for a different purpose**:
exports needs *mining* and *agriculture* columns, which this file correctly does not have. **The
column it does have is the one nobody was looking for.**
⭑ *An absence verified for one object was carried as an absence for another.*

⚠ **CAVEAT: it stops at 2025Q4**, one quarter short of the twin's 2026Q1 panel. The 5206 release
that carries 2026Q1 exists (the twin's own manual panel reaches it), so this is a **re-run of an
existing builder**, not a new source.

### 2.2 ⛔ THE POTENTIAL: GENUINELY ABSENT, AND IT IS THE REAL BLOCKER
`ln_QN_nm` is a **non-mining market POTENTIAL**. The twin carries `AU_YSTAR_L`, an **aggregate**
potential built on a CES over PIM capital (§1.-76). **A sectoral potential is not in the repo and
is not a data question** — it is a supply-block construction, and production's own is
capital-inclusive per sector.
⇒ **`yhat_nm_dem` is `UPSTREAM:`-blocked on a non-mining potential, NOT `DATA:`-blocked on an
actual.** ⭑ That is a materially different — and more tractable — statement than the one in
circulation, because the supply block is already M3's own §6 item 1.

---

## §3 ⚖ THE VERDICT, AND WHAT IT CHANGES

| object | claimed | **measured** |
|---|---|---|
| `ph_gap` | `DATA:` — "no house-price series (S-3)" | ✅ **AVAILABLE to 2026Q1** (P69). Blocker is modelling + the HD-2 provenance debt |
| `yhat_nm_dem` **actual** | `DATA:` — "needs a genuine non-mining market VA series" | ✅ **IN THE REPO since 2026-07-23, unused, to 2025Q4** |
| `yhat_nm_dem` **potential** | (not separately named) | ⛔ **ABSENT — and this is the real blocker** |
| dwelling deflator `p_IH − p_C` | P69: "ABSENT — and so is any data path" | ⛔ **stands** — a principal's question, unchanged |

⭑⭑⭑ **NOT ONE OF THE FOUR FROZEN STATES IS BLOCKED BY A MISSING SERIES.** Three are blocked by
**unbuilt model objects** (a non-mining potential; a `ph_gap` normalisation; production's live
import-price composite for `AU_PI_M`) and one — `AU_G_GAP` — by **an unresolved unit question**
(`FINDINGS_M4_STEP_C.md` §4.2).
⇒ ⛔ **NO ROW HERE QUALIFIES FOR A RATIFIED LEDGER ENTRY**, because §7 admits only a series that
*"does not exist and cannot be built"*. **Every one of these is a to-do.** That is §0's doctrine
doing exactly what it was written for.

## §4 WHAT THIS DOCUMENT DOES **NOT** CLAIM
1. ⛔ **It does not claim the quasi-industries are cheap.** `q_market_exag` is one actual; the
   port needs a sectoral potential, a `ph_gap` normalisation, and `kappa_mqc*qn_m_abs`.
   **No estimate of effort is offered, because none was measured.**
2. ⛔ **It does not claim `q_market_exag` equals production's `Q_nm`.** The partitions match on
   their exclusion lists `[stated]`; **whether the levels reconcile is UNTESTED**, and testing it
   is the first act of any port that uses it — not something to assume from a division list.
3. ⛔ **It does not re-open P69's dwelling-deflator refusal**, which stands.
4. ⛔ **It resolves nothing about `AU_G_GAP`**, whose blocker is a unit question, not data.
