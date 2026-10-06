# DESIGN — THE `AU_PQ` SPLIT, BUILD-READY. **AND MY OWN THREE-STEP SEQUENCE WAS WRONG.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e15418bb | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->

Authorized by **§1.-254(2)** (*"the `AU_PQ` split IS bought — for the FIDELITY reason"*). This is
the output of **step (a)**, the reader adjudication, and it **redefines the remaining steps**.

---

## §1 THE ADJUDICATION OF READERS 5 AND 6 — MEASURED, AND ONE IS A SURPRISE

### §1.1 READER 5 `AU_W_O` (`:2156`) — **VA-DEFLATOR DUTY, AND REPORTING-ONLY**

```
au_w_hom = 1        au_w_prod_tr = 1          (consumption_joint.mod:1422, :1427)
AU_W_O  = res + au_wage_tar_const + 1*log(AU_PQ(-1)) + 1*AU_PROD_TR(-1)
AU_RW_L =                log(AU_W) - log(AU_PQ) - AU_PROD_TR - au_wage_tar_const
```

With both coefficients **exactly 1**, `AU_W_O` **is** the wage-target level whose deviation
`AU_RW_L` measures, lagged. ⇒ **it carries the same deflator role as reader 4 and must move with
it.** `[stated]`

⭐ **AND IT IS READ BY NO EQUATION.** Its only occurrences are the `var` declaration (`:223`), its
residual (`:1739`), its name tag (`:2155`) and its own equation (`:2156`). **Reporting-only** —
so moving it cannot change a solve; it makes a *reported* wage target coherent.

### §1.2 READER 6 `AU_HH_DIR` (`:2561`) — ⭐⭐ **CPI DUTY, AND CORRECT AS IT STANDS. DO NOT MOVE IT.**

`AU_HH_DIR = AU_COE/AU_PQ` is **live**: it feeds `AU_WB_L = log(AU_HH_DIR) − AU_YSTAR_L − const`
(`:1793`), which enters the **consumption PAC host** as `alpha_c_wb*diff(AU_WB_L(-1))` (`:1784`).

Production's counterpart, `au_pac.mod:2134`:

```
alpha_c_wb * ( (pi_w(-1) - pi_c(-1))/100 + diff(ln_n_level(-1)) + (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1)) )
```

`(pi_w − pi_c)` is wage inflation less **CONSUMPTION-deflator** inflation, and `+ diff(ln_n_level)`
adds employment growth — together **real wage-bill growth deflated by `pi_c`**. The twin's
`diff(log(AU_COE/AU_PQ))` is the same object **provided `AU_PQ` is the consumption/CPI deflator**,
which it is. ⇒ **CPI duty. Correct. Leave it.** `[stated]`

### §1.3 THE SPLIT, FINAL

| reader | line | ruling |
|---|---|---|
| `AU_PIBAR` | 1817 | ✅ stays on **`AU_PQ`** (CPI) |
| `AU_PI_GAP` | 1820 | ✅ stays on **`AU_PQ`** (CPI) |
| `AU_HH_DIR` | 2561 | ✅ **stays on `AU_PQ`** — adjudicated §1.2, live, and correct |
| the price PAC equation | 2096 | ⛔ moves to **`AU_PQ_NM`** |
| `AU_RW_L` | 2153 | ⛔ moves to **`AU_PQ_NM`** |
| `AU_W_O` | 2156 | ⛔ moves to **`AU_PQ_NM`** (reporting-only) |

---

## §2 ⛔⛔ AND HERE IS WHERE MY OWN SEQUENCE BREAKS — CORRECTED IN PLACE

**The previous driver (and §1.-254(2)) sequenced this as:** (a) adjudicate 5-6 → (b) **move
`AU_RW_L` alone**, *"not a PAC re-hosting, so the smallest real move"* → (c) the PAC re-hosting.

⛔ **STEP (b) IS NOT VIABLE, AND THE REASON IS STRUCTURAL.** `AU_RW_L` cannot deflate by
`AU_PQ_NM` until `AU_PQ_NM` **has a law**. It is currently a dbase series only, not a model
variable. Making it exogenous would be worse than leaving it: under any shock the real product
wage would move only through `AU_W`, with the deflator pinned — **a wage block whose deflator
cannot respond.** So (b) requires (c), and (b) and (c) are **one stage**.

### §2.1 ⭐⭐⭐ AND THE MEASUREMENT THAT SETTLES THE SHAPE: PRODUCTION'S CPI *RIDES* THE VA DEFLATOR

`au_pac.mod:3063`:

```
pi_c = rho_pc*pi_c(-1)
     + (1-rho_pc)*( (1-omega_pc)*( w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g )
                    + omega_pc*pi_m_ne )
     + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc
```

**In production the causal order is `pQ_level_nm` → `pi_c`: the VA deflator is UPSTREAM and the
CPI is DOWNSTREAM of it.** In the twin the order is *inverted* — the CPI **is** the PAC host, and
there is no VA deflator at all.

⇒ **The split is not a re-pointing of readers. It is the INSERTION OF THE MISSING UPSTREAM OBJECT,
plus a new downstream law for the CPI**, which the twin does not currently have (today `AU_PQ` has
no equation of its own *besides* the PAC equation being moved off it).

---

## §3 THE STAGE, FULLY SPECIFIED

| # | change | note |
|---|---|---|
| 1 | `AU_PQ_NM` becomes **endogenous**, hosted by the **existing** price PAC equation (`:2096` re-pointed), target `AU_PQ_TARGET` → its own | this is production's `pQ_level_nm` |
| 2 | **NEW** law for `AU_PQ`: production's `pi_c` form, riding `AU_PQ_NM` + `AU_PI_M` | ⚠ `AU_PI_M` is **frozen varexo** (Check F's remaining two) — disclose |
| 3 | `AU_RW_L`, `AU_W_O` re-pointed to `AU_PQ_NM` | reader 5 is reporting-only |
| 4 | belief layer for the re-hosted block: h-vector, `kappa_*_gn`, **Tier-3 Leg A** | the expensive part |
| 5 | histories: `AU_PQ_NM` ← `dfd_ipd` ✅ **already landed inert** (§1.-251); `AU_PQ` ← `au_cpi` ✅ unchanged | no data work left |

**Known debts to disclose rather than close:**
- `b_ECM_pc*(p_C_star_level(-1) − p_C_level(-1))` — production's anchor is
  `p_C_star_level = (1−omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level`, and the twin has **no
  `p_M_ne_level`**. ⇒ the ECM leg is **DROPPED**, making the row **PARTIAL**, not PORT (trap 11:
  drop only when an object *cannot* exist, and say so).
- `w_c_nmk_core*pi_g` — the twin's non-market price object must be checked before it is written.
- The **expenditure-vs-value-added wedge** on `dfd_ipd` stays disclosed and unclosed (§1.-245(7)).

---

## §4 ⛔ WHY IT IS NOT BUILT IN THIS SESSION, STATED PLAINLY

**This is one stage, and it is a two-equation structural insertion plus a belief-layer
regeneration.** It cannot be landed green in a single pass with its legs adjudicated, and a
half-built version — `AU_PQ_NM` endogenous with no CPI law, or a CPI law with no belief regen —
leaves the tree **worse than not starting**, which §A.1's revert rule exists to prevent.

⭐ **What step (a) actually bought, and it is not nothing:** the split is **smaller in one place**
(reader 6 stays put — measured, not assumed), **larger in another** (a CPI equation the twin does
not have), and **not decomposable** the way it was sequenced. **The next session builds from a
specification instead of re-deriving one**, and it now knows which of the six readers move.

⚠ **HONEST STATUS: SPECIFIED, NOT BUILT.** The `~+24 rows` remain unbought.
