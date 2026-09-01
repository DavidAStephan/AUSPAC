# FINDINGS — PHASE 3 IS A **SPLIT OF `AU_PQ`'s DOUBLE DUTY**, NOT A DATA WIRING JOB

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 1e2c7da8 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->

> ## THE ONE-LINE RESULT
> The driver prices PHASE 3 as *"build a series used where production uses `pQ_level_nm`"*.
> **Measured, it is a re-hosting of the twin's PRICE PAC BLOCK.** The twin's `AU_PQ` is
> simultaneously the CPI **and** the stand-in for production's non-mining VA deflator, and those
> two duties are read by **different equations**. The deflator cannot be introduced without
> **splitting them**, and the split moves a live keystone.

⛔ **This does not overturn the ruling** (§1.-245(7)): the substitution is permanent, the
substitute is `dfd_ipd`, and the wedge is disclosed. **It corrects the SIZE and SHAPE of the
remaining work**, which the ruling deliberately left to execution.

---

## §1 THE MEASUREMENT

**Production has six PAC hosts** (`grep -o 'pac_expectation_pac_[a-z_0-9]*' dynare/au_pac.mod`):

```
pac_c · pac_ib_m · pac_ib_nm · pac_ih · pac_n_nm · pac_p
```

`pac_p` is used in exactly one equation — **`au_pac.mod:2211`, `pQ_level_nm`**, the non-mining
market VA price. **The twin's counterpart PAC block is `au_ecm_pac_pq`**, and its host equation is
**`consumption_joint.mod:2096`**, whose host is **`AU_PQ`** — which `build_dbase.m:186` sets to
**`T.au_cpi`**. `[stated]`

⇒ **The twin's price PAC equation already IS production's `pQ_level_nm` equation, ported term for
term, but hosted on the CPI.** It even carries production's cost-push legs:

| production (`au_pac.mod:2211`) | twin (`consumption_joint.mod:2096`) |
|---|---|
| `gamma_ulc_nm*(dln_ulc − pibar_au)` | `au_pq_ulc_sr*diff(log(AU_COE/AU_YER)) − AU_PIBAR*au_pq_ulc_sr/100` |
| `gamma_uck_nm*dln_uc_k` | `au_pq_uck_sr*diff(AU_RKB_GAP)` |
| `b2_pQ*(yhat_nm_dem/w_qn_nm)` | `au_pq_ygap_sr*AU_YHAT_NM_DEM` |

⭐⭐⭐ **AND THAT IS THE SHARPEST FORM OF THE DEFECT.** `gamma_ulc_nm` / `gamma_uck_nm` are the
coefficients the 2026-06-02 retest rescued **by switching the deflator to `dfd_ipd`**
(σ 0.1175 → 0.5451). **The twin carries coefficients identified against `dfd_ipd` and applies
them to `au_cpi`.** Swapping the host is not merely permitted by §1.-136 FULL FIDELITY FIRST — it
is putting production's own coefficients back onto the series they were estimated against.

---

## §2 `AU_PQ` HAS SIX READERS AND THEY ARE NOT ONE OBJECT

| # | reader | line | which object production means | verdict |
|---|---|---|---|---|
| 1 | `AU_PIBAR` — `100*diff(log(AU_PQ(-1)))` | 1817 | `pibar_au` reads `pi_au`, the **CPI** composite | ✅ **CPI — correct** |
| 2 | `AU_PI_GAP` — `100*diff(log(AU_PQ)) − AU_PIBAR` | 1820 | the **CPI** inflation gap | ✅ **CPI — correct** |
| 3 | the **price PAC equation** | 2096 | `pQ_level_nm`, the **non-mining VA deflator** | ⛔ **WRONG OBJECT** |
| 4 | `AU_RW_L = log(AU_W) − log(AU_PQ) − …` | 2153 | see §2.1 — production deflates by **`piQ_dom`** | ⛔ **WRONG OBJECT** |
| 5 | `AU_W_O` — `au_w_hom*log(AU_PQ(-1))` | 2156 | the wage target's homogeneity term, follows the wage block's deflator | ⚠ **follows 4** |
| 6 | `AU_HH_DIR = AU_COE / AU_PQ` | 2561 | a real-income proxy; already disclosed PILOT-ONLY | ⚠ **adjudicate** |

### §2.1 ⭐⭐ ROLE 4 IS THE ONE THE DRIVER DOES NOT MENTION, AND IT IS MEASURED

`au_pac.mod:3192`:

```
rw_gap = pi_w − piQ_dom − dln_prod;   // real product-wage gap = wage inflation
                                      // less VA-PRICE inflation less productivity
```

**Production's real wage is a PRODUCT wage, deflated by VA-price inflation** — not by the CPI.
The twin's `AU_RW_L` deflates by `AU_PQ` = `au_cpi`. ⇒ **the VA-deflator side of the split is
larger than the PAC equation alone**, and `AU_RW_L` is a live state (`pf_termpe`'s own BGP notes
track it). `[stated]`

---

## §3 WHAT THIS MEANS FOR THE COST

The driver's framing — *"a NEW observable, not a replacement of `AU_PQ`"* — is **right about the
category and incomplete about the mechanism.** Both halves are true at once:

- ✅ `AU_PQ` must **not** be wholesale replaced: roles 1–2 are genuinely CPI and production agrees.
- ⛔ But the deflator's consumers are **not** a fresh set of equations waiting for an input. They
  are roles 3–5, **currently reading `AU_PQ`**. Introducing `AU_PQ_NM` does nothing until those
  readers are moved onto it — and moving reader 3 **re-hosts a PAC block**.

**What a PAC re-hosting drags with it**, from this repo's own standing obligations:

| obligation | where it is written |
|---|---|
| a belief satellite and a **frozen h-vector** for the re-hosted block | CLAUDE.md, Tier-3 Leg A |
| a `kappa_*_gn` growth-neutrality term | CLAUDE.md, gate battery item 4 |
| **Check M Section 1**: `_hat` must stay **bijective with the six PAC blocks in both directions** | `check_target_convention.py:30` |
| Check B / Check F belief-vector fidelity against the new host | guard sweep |
| `AU_PQ_TARGET`, `pe_pq_o`, `pe_pq_hat` re-derived against the new host | `consumption_joint.mod:2096` |

⇒ **PHASE 3 is a Tier-2/Tier-3 belief-layer stage, not an afternoon's wiring**, and it should be
planned as one. Its `+24` rows are still the largest move on the board; the price is simply not
the one the driver quoted.

---

## §4 WHAT WAS DONE NOW, AND WHY ONLY THIS

**`AU_PQ_NM` is built and landed INERT** (`build_dbase.m`, §1.-251): the ruled `dfd_ipd` series is
aligned onto the panel's quarter keys and carried in the dbase, and **nothing reads it**.

⭐ **The reason to land the series by itself is attributability, and it is the same discipline that
made §1.-249's P4 clean.** The swap will move a live keystone and, with it, essentially every leg.
If the series and the swap arrive together, nobody can tell which moved what. Landing the series
alone makes a falsifiable claim — **`diff_legs` must report 136 legs IDENTICAL on this commit** —
so when the swap later moves legs, the data introduction is already excluded.

⚠ **One defect was caught before the first run and is worth recording**: the first draft bound the
new table to `P`, which `build_dbase.m` **already uses** for the ABS panel and reads again *below*
that line for `AU_X`, `AU_M`, `AU_G` and the TWI. It would have handed four live reads a table
with no such columns. Renamed `PDEF`, with the reason written at the site.

---

## §5 WHAT IS **NOT** CLAIMED

- ⛔ **Coverage does not move.** `pQ_level_nm`, `pQ_level` and `pQ_level_nm_cyc` stay **SUBST**;
  the rows move only when the readers move. **133/377 = 35.3 %, unchanged.**
- ⛔ **The wedge is not closed.** DFD is an **expenditure** deflator and `pQ_level_nm` is a
  **value-added** price; they differ by the import-price wedge and no quarterly AU series closes
  it. A ruled cap, and still a cap.
- ⚠ Roles 5 and 6 (`AU_W_O`'s homogeneity term, `AU_HH_DIR`) are **flagged, not adjudicated**.
  Each needs its production counterpart read before it moves.
