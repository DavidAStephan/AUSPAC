# PRE-REGISTRATION — M6 STAGE 7 STEP J: `cn_gap`, and the DATA blocker that is not one

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 281 (aux 64) / orig_endo 217 / exo 103 / param 644 | mod_sha1 c0b16dc359ac | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Written BEFORE any edit.** Successor to STEP I. Driver step 1, the first of the ten USEFUL rows.
Production `dynare/` READ-ONLY.

---

## §1 ⛔⛔⛔ THE FINDING: A `PARTIAL` ROW IS BLOCKED ON A DATA CLAIM ITS OWN EQUATION REFUTES

`coverage_map_pin.txt:63` reads:

> `dln_pcom | AU_DPCOM | PARTIAL | production's b_cn_pcom China-IP leg is absent (no cn_gap series) — a DATA blocker`

**Measured, that reason is wrong.** Production's `cn_gap` is not a data series:

```
au_pac.mod:3088   cn_gap = rho_cn * cn_gap(-1) + eps_cn;      // China IP-yoy gap leaf (pp)
au_pac.mod:3598   cn_gap = 0;                                  // steady state
```

It is a **pure AR(1) leaf on its own shock with SS = 0**, and it has **exactly two drivers — its own
lag and `eps_cn`** (verified: `cn_gap` appears on only four lines of `au_pac.mod`, all accounted
for). It needs **no data at all**. That is precisely the `AU_H_STAR_GAP` / `AU_USTP_GAP` /
`AU_LFP_STAR_GAP` idiom the twin already carries four times over: *a channel only a shock can open,
which must still be visible.*

⭐ **This is the same misclassification class as `b_yhat_nmk_gap`'s withdrawn `BLOCKED('M3')` row** —
a verdict reasoned from what the object's NAME suggests it would need, rather than from the equation
the model actually writes. The register's standing rule covers it: *classify from the equation the
instrument reads.*

⚠ **NOT CLAIMED:** that production's `cn_gap` is a good model of Chinese industrial production. It is
an unestimated AR(1) leaf, and porting it reproduces production faithfully — nothing more.

## §1.1 ⭐ AND A 100× I ALMOST RAISED AND DID NOT — because I read the construction

Production writes `b_us_pcom*(100*yhat_us)`; the twin writes `AU_YHAT_US*au_b_us_pcom/100` at the
**same** `au_b_us_pcom = 0.2895 = b_us_pcom`. A ×100 against a ÷100 at an identical coefficient looks
exactly like a 100× seam. **It is not, and the check is two lines:**
`build_dbase.m:869` sets `AU_DPCOM = [NaN; diff(AU_PCOM_L)]` — a **plain log difference, FRACTION** —
while production's `dln_pcom` is **%/q**, and `belief_core_eqns.inc:77` independently confirms it by
writing `100*AU_DPCOM(-1)` to reach production's class. Composing the two bridges:
`b_us*(100*yhat_us)/100 = b_us*yhat_us = b_us*(AU_YHAT_US/100)` — **the twin's line exactly.**
⇒ ⛔ **NO defect. Trap 32 avoided by reading the declaration instead of inferring from the shape**, and
recorded here because the *next* reader will see the same ×100/÷100 and reach for the same conclusion.

⇒ **The new leg therefore carries the SAME `/100`**, for the LHS class alone: `cn_gap` is PERCENT
(pp) on both sides, so it needs no bridge of its own.

---

## §2 THE EDIT — `mining.mod` (which owns the LIVE `AU_DPCOM` law)

```
varexo   += res_AU_CN
var      += AU_CN_GAP
params   += au_rho_cn au_b_cn_pcom          (READ: rho_cn = 0.365, b_cn_pcom = 1.0014)

[name='AU_CN_GAP']
AU_CN_GAP = au_rho_cn*AU_CN_GAP(-1) + res_AU_CN;

AU_DPCOM  += au_b_cn_pcom*AU_CN_GAP(-1)/100
```
⭑ All four names verified collision-free against all 1015 compiled twin names, both directions.
⛔ **THE BELIEF CORE IS NOT TOUCHED.** `belief_core_eqns.inc` carries its own `AU_DPCOM` — production's
companion `var_dln_pcom`, a pure AR(1) — and that is the Zimic split. Editing the LIVE law must leave
the BELIEF law alone, or Check B says so after the fact.

---

## §3 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **P1** | `au_rho_cn` and `au_b_cn_pcom` land at production's values to 1e-12. | **KP1**: assertion fires. |
| **P2** | ⭐ **ZERO of 136 legs change verdict and `TOTALGAP` stays 99.** `cn_gap`'s only drivers are its own lag and `eps_cn`; **`eps_cn` is not one of the ten certified shocks**, and the state is identically zero on history, so WALL 1 cannot move either. | **KP2**: any leg moves ⇒ something drives `AU_CN_GAP` that the driver scan missed. **Investigate before landing.** |
| **P3** | Check C **COVERAGE 99 → 101**: `cn_gap` becomes `PORT`, **and `dln_pcom` goes `PARTIAL` → `PORT`** because its one named missing leg is now present. **UNADJUDICATED 178 → 177** (only `cn_gap` leaves that class; `dln_pcom` was already adjudicated). | **KP3**: any other class moves. |
| **P4** | Check B **unchanged**. The belief `AU_DPCOM` law is untouched; only the LIVE one changes. | **KP4**: any movement ⇒ I edited the wrong `AU_DPCOM`. |
| **P5** | Dimensions **+1 endo, +1 exo, +2 param**. | — |

⛔ **KP0 (stop-list 1):** any gate WALL break.

⭐ **THIS IS THE FIRST ROW OF THE STEP-I CLASS THAT IS *ALSO* A LIVE CHANNEL.** It opens a genuine
transmission path (China IP → commodity prices → mining, terms of trade, exports) at
`b_cn_pcom = 1.0014`, a large coefficient — **and still predicts zero leg movement**, because the
channel is one no certified shock currently fires. Both halves matter: the fidelity gain is real and
the IRF risk is nil, and if that combination is wrong, P2 is where it shows.

## §4 CONTROLS — each must FAIL structurally

**J1 — THE COEFFICIENTS ARE PRODUCTION'S**, asserted to 1e-12 against the compiled model.
**J2 — THE HISTORY IS ZERO, AND ITS PREMISE IS ASSERTED SEPARATELY.** `AU_CN_GAP` must be exactly
zero on history (SS = 0, shock unfired), and `au_rho_cn` must be non-zero — a zero persistence would
mean the state cannot carry a shock at all, which is a different failure from a zero history.
⭐ Trap 21's distinction, applied in advance: the zero is EXPECTED and DERIVED, so this is the `== 0`
form, not the `> 0` form that would abort a correct port.
**J3 — THE LIVE LAW GAINED THE LEG AND THE BELIEF LAW DID NOT.** Assert, on **code lines only**
(trap 22, twice-paid), that `mining.mod` contains `au_b_cn_pcom` exactly once and that
`belief_core_eqns.inc` contains **no** occurrence of `AU_CN_GAP`. *Negative control, to verify
pre-edit: `AU_CN_GAP` returns 0 occurrences in both files today.*

## §5 RUN PLAN
Snapshot legs. `run_block_check.sh mining S7K1` → full battery `S7K2` → `diff_legs.py`. Report
section **above** the final token (rule 16).

---

# ⛔⛔ AMENDMENT A — **P4's PREDICTION SURVIVES; ITS REASON WAS WRONG.** (2026-08-29, before any edit or result)

§2 said *"THE BELIEF CORE IS NOT TOUCHED — `belief_core_eqns.inc` carries its own `AU_DPCOM` … and
that is the Zimic split."* **Measured, `mining.mod` does not work that way.**

- `mining.mod` **does not include the belief core at all** (verified: no `belief_core` include). It
  carries its **own** `AU_DPCOM`, and there is **exactly one** of them.
- That single equation is **an `eqtags` MEMBER of the mining companion**:
  `var_model(model_name = esat_mining, structural, eqtags = ['AU_IB_M_O','AU_PCOM_GAP','AU_PCOM_BAR','AU_DPCOM'])`
  (`mining.mod:167`).

⇒ **In this block the live law and the companion member are the SAME equation.** So "the belief law
is untouched" is not available as a reason, and an edit to `AU_DPCOM` reaches the mint.

## ⭐ THE REAL REASON P4 STILL HOLDS — AND IT ALSO EXPLAINS A STANDING PUZZLE

Production's **companion** `var_dln_pcom` (`aux_consumption.mod:218`) is
`dln_pcom = rho_pcom*dln_pcom(-1) + eps_pcom` — **a pure AR(1), no US leg and no China leg.** The
twin's single `AU_DPCOM` already carries the **US** leg that production's companion does not, and
**Check B still scores mining `ib_m` at 100.00 %.**

The resolution is a property of `var_model`: **the companion matrix spans only the member states, so
a regressor that is not a member contributes nothing to the mint.** `AU_YHAT_US` is not in the
eqtags list, so its leg is invisible to the minted h-vector, and the twin's companion is
*effectively* production's pure AR(1) — which is why Check B reads 100 % rather than flagging a
divergence.

⇒ **P4 holds for the same reason, provided `AU_CN_GAP` is NOT added to the eqtags list.** It will not
be. **Control J3 is restated accordingly**, because the version in §4 tests the wrong file:

**J3 (RESTATED) — THE LEG REACHES THE LIVE EQUATION AND NOT THE MINT.** Assert, on **code lines
only** (trap 22, twice-paid this session): `mining.mod` contains `au_b_cn_pcom` exactly once; the
`var_model(... esat_mining ...)` eqtags list contains **no** `AU_CN_GAP`; and `AU_CN_GAP` is absent
from `belief_core_eqns.inc`. ⛔ The middle clause is the load-bearing one and the original J3 did not
have it. *Negative control, verified pre-edit: `AU_CN_GAP` returns 0 occurrences in both files.*

⚠ **AND A SEPARATE, PRE-EXISTING OBSERVATION IS RECORDED RATHER THAN ACTED ON:** the twin's mining
companion member carries a US leg production's `var_dln_pcom` does not. It is currently harmless for
the reason above, but it is a **latent divergence** — the day `AU_YHAT_US` becomes a member of this
companion, the twin's mint silently gains a leg production's does not have. **Not fixed here** (it is
not this step's object and fixing it would be a live change to the mint), but it belongs in the
record and in the next driver.
