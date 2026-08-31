# FINDINGS — S3.1 / PHASE 3: DOES AN AU NON-MINING VA DEFLATOR EXIST?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 29292b3e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

**The question, from the driver:** build-order steps 2, 5 and 8 are ONE data decision — *"does
the project acquire an AU non-mining VA deflator series, or rule that the twin will not carry
one?"* (`FINDINGS_T14` §2.3/§2.5). Today `AU_PQ` — a **CPI** — stands in, and that substitution
caps the port near 40 %.

## §1 THE ANSWER IS NEITHER OF THE TWO THE DRIVER OFFERED

| | |
|---|---|
| **(a) build it from ABS 5206 current-price ÷ chain-volume industry GVA** | ⛔ **IMPOSSIBLE. The series does not exist at quarterly frequency.** |
| **(b) rule the substitution and keep `AU_PQ`, a CPI** | ⚠ **half right — the substitution must be ruled, but `AU_PQ` is the WRONG substitute and a better one is already in the repo, already gate-passed.** |

---

## §2 (a) IS REFUTED — `[stated]`, FROM THE WORKBOOK ITSELF

The driver's premise was: *"ABS 5206.0 carries current-price **and** chain-volume gross value
added by industry; an implicit deflator is their ratio."* **The first half is false.**

`data/abs_rba/abs_5206_industry_gva.xlsx`, Index sheet cell **B6**, the workbook's own title:

> **`Table 6. Gross Value Added by Industry, Chain volume measures`**

Its four sheets are `Index / Data1 / Data2 / Enquiries` — `Data1` and `Data2` are the two halves
of that one chain-volume table (ABS splits long tables), not a volume/current-price pair. Every
series in it is `$ Millions`, `DERIVED`, `Quarter`, in chain volume.
`data/build_division_gva_splits.m` reads only `Data1` and documents its content as chain volume
throughout.

**Independently corroborated** by an earlier pass that hit the same wall from the other side —
`data/estimate_ces_nm_deflator_retest.m`, header:

> *"ABS publishes quarterly industry GVA **only in chain volume** (no quarterly current-price
> industry GVA → no clean quarterly VA deflator)."*

⇒ **There is no quarterly AU non-mining value-added deflator to acquire.** Current-price industry
GVA is annual (ABS 5204.0); forming a quarterly deflator from it would require an
annual→quarterly interpolation, which manufactures a construct and calls it a measurement.
**Not taken.**

⭐ **The driver's premise was wrong and checking it was the whole job.** Had I built option (a)
without opening the workbook, the result would have been a deflator with an invented quarterly
profile.

---

## §3 (b) IS HALF RIGHT — AND THE MISSING HALF IS ALREADY MEASURED, IN THIS REPO

The substitution must be ruled. But the driver's framing assumes the substitute is stuck at
`AU_PQ`, a CPI. **It is not.** `data/au_domestic_deflators_q.csv` already carries two domestic
absorption deflators, built by `data/build_domestic_deflators.m` from **ABS 5206 Table 5 implicit
price deflators** selected by Series ID:

| column | ABS Series ID | object |
|---|---|---|
| `dfd_ipd` | `A2303726A` | Domestic Final Demand IPD |
| `gne_ipd` | `A2303727C` | Gross National Expenditure IPD |
| `gdp_ipd` | `A2303730T` | GDP IPD (the contaminated one) |

**267 rows, 1959Q3 → 2025Q4**, seasonally adjusted, index base ~2022-23 = 100.

### §3.1 AND IT HAS ALREADY PASSED A GATE ON PRODUCTION'S OWN DATA, FOR THIS EXACT PURPOSE

`data/pac_blocks/results_ces_nm_deflator_retest.txt`, generated **2026-06-02**, is a controlled
test in which **only the deflator changes** (the productivity trend is deflator-independent and
is held fixed), scoring the non-mining CES σ from the labour FOC:

| deflator | σ (level) | t | DW | R² | GATE-1a |
|---|---|---|---|---|---|
| baseline GDP-IPD (current) | 0.1175 | 4.51 | 0.321 | 0.1633 | **FAIL** |
| GDP-IPD (from the 5206 csv) | 0.1287 | 5.02 | 0.297 | 0.1949 | **FAIL** |
| **Domestic Final Demand** | **0.5451** | **12.88** | 0.386 | **0.6145** | ✅ **PASS** |
| **Gross National Expenditure** | **0.5580** | **12.91** | 0.400 | **0.6159** | ✅ **PASS** |

**And the reason is exactly the one that makes a CPI wrong here**, in that script's own words:
the GDP IPD *"carries mining/commodity EXPORT price swings (production-side) that do not belong
in a non-mining-MARKET VA deflator"*, while a domestic absorption deflator is *"expenditure-side,
excludes exports"* — and non-mining market VA is sold predominantly into domestic demand.

⭐ The σ moved **4.6×** and R² **3.8×** on nothing but the deflator swap. That is not a marginal
preference between two proxies; it is one proxy failing an identification gate and another
passing it.

### §3.2 ⚠ WHAT THAT DOES *NOT* ESTABLISH — AND THE LIMIT IS REAL

**The retest scored `dfd_ipd` as a deflator in a labour-FOC SLOPE regression.** That tests whether
its *dynamics* are right enough to identify a substitution elasticity. **It does not establish
that its LEVEL is a value-added price**, and DFD is an *expenditure* deflator (it prices what is
absorbed, including imports at import prices) where `pQ_level_nm` is a *value-added* price (it
prices domestic production net of intermediate inputs). Those differ by exactly the import-price
wedge.

⇒ `dfd_ipd` is **a better-grounded proxy, not the object**. The cap does not disappear; it moves
from *"a CPI stands in, with no evidence for it"* to *"a domestic absorption deflator stands in,
with a passed identification gate and a named residual wedge"*. **That is a materially better
ruled cap, and it is still a cap.**

---

## §4 A CORRECTION TO THE DECISION'S FRAMING

The packet's line — *"steps 2/5/8 need a **series**, not an equation"* — is right about the
twin's need and worth stating precisely, because production's object is **not** a series:

`pQ_level_nm` in production is an **ENDOGENOUS PAC EQUATION** (`dynare/au_pac.mod:2210-2211`),
with its own PAC target, a `pac_expectation_pac_pQ_nm` term, and `gamma_ulc_nm` / `gamma_uck_nm`
cost-push legs. Porting it is porting an equation. The **series** is needed one level down — for
the twin's residual inversion and history, and to estimate/validate the level the equation
produces. **Both statements are true and they are about different layers**; a reader who takes
"needs a series" to mean production holds one will look for something that is not there.

⭐ And note the loop this closes: `gamma_ulc_nm` / `gamma_uck_nm` are exactly the coefficients the
2026-06-02 retest was run to rescue, and they were rescued **by `dfd_ipd`**. Production's own
non-mining VA price equation already carries coefficients identified off the Domestic Final
Demand deflator. **Using `dfd_ipd` in the twin is therefore not a twin-local invention — it is
the deflator production's own coefficients were estimated against**, which is the §1.-136 FULL
FIDELITY FIRST direction rather than against it.

---

## §5 THE RULING

> **The twin will not carry a MEASURED non-mining value-added deflator, because ABS does not
> publish quarterly current-price industry gross value added and the implicit-deflator ratio
> cannot be formed. The substitution is PERMANENT and the port is capped in consequence.**
>
> **The substitute is the ABS 5206 Table 5 Domestic Final Demand implicit price deflator
> (`A2303726A`, `data/au_domestic_deflators_q.csv:dfd_ipd`), NOT a CPI.** Its grounds are
> `data/pac_blocks/results_ces_nm_deflator_retest.txt` (GATE-1a PASS, σ 0.5451, t 12.88, R² 0.61,
> against the GDP-IPD's failing 0.1175 / DW 0.32) and the fact that production's own
> `gamma_ulc_nm` / `gamma_uck_nm` were identified against it.
>
> **The residual wedge is DISCLOSED and not closed:** DFD is an expenditure deflator and
> `pQ_level_nm` is a value-added price; they differ by the import-price wedge, and no quarterly
> AU series closes that gap.

⭐ **A ruled cap is a production-ready property; an unruled one is a hole.** This converts the
deflator blocker from *"unresolved, and the port is stuck near 40 %"* into *"resolved against the
best available AU data, with the residual approximation named."*

---

## §6 WHAT IS SCOPED BUT **NOT** BUILT HERE, AND WHY

Executing the swap is **PHASE 4 work, not PHASE 3**, and it is deliberately not started:

1. It is **not** a replacement of `AU_PQ`. `AU_PQ` is the twin's CPI and is *correct* where
   production uses a CPI. What steps 2/5/8 need is a **new observable** carrying `dfd_ipd`, used
   where production uses `pQ_level_nm` — leaving `AU_PQ` in place. Replacing `AU_PQ` wholesale
   would be a category error, and it is the error the two-way framing invites.
2. It is a `data/` change ⇒ full battery + coherence probe + `diff_legs` + the guard sweep, and it
   moves a **live** channel that most blocks read, so essentially every leg moves. It needs its
   own prereg with a prediction on the *direction* of the price-block legs and a control that can
   fail.
3. `e_level` (S4.3) depends on this decision through the PPP anchor, so the two want to be
   sequenced, not raced.

**Estimated unlock if executed: build-order steps 2, 5 and 8 — the packet's ~+24 rows**, the
largest single move on the board. **Not claimed as achieved.**
