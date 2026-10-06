# FINDINGS — stage 3, session 6: **trade is a NULL PORT, and the block rollout is COMPLETE** — plus Check T CLASS C, which found five more stale claims

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-100. Principal ruling on §1.-99's ⛔ options: **option A** — leave `a_n_pop` as a
measured debt and proceed to trade. Production untouched; R6 holds; nothing committed.

---

## §1 — STEP 0 for trade, and the precondition does not apply in its usual form

⚠⚠⚠ **PRODUCTION'S TRADE BLOCKS ARE NOT PAC BLOCKS.** `dln_x` (`au_pac.mod:2966`) is a plain
error-correction equation on `x_gap`, and `dln_m` (`:2986`) is a weighted composite of two
sub-components. **Neither carries a `pac_expectation` term and neither has a belief-VAR target**,
so there are no "gap loadings on a belief target" to read and **no belief-layer state to port**.
That is the same situation `financial.mod` records for the term structure — *"THERE IS NO PAC
TARGET HERE, and there should not be … the precondition does not apply"* — and saying so
explicitly matters, because the reflex of reaching for a composite here would invent a block
production does not have.

The twin, by contrast, DOES make exports and imports PAC blocks (`pac_x`, `pac_m`). That is a
twin-side elaboration **beyond** production, not a port of it, and it is why the useful reading
is against production's EC *equilibrium levels* rather than against a target.

## §2 — Read against the EC equilibrium levels, which is the honest analogue

**Imports** — `ln_m_ne_eq` (`:3007`) has three drivers, and **all three have twin counterparts**:

| driver | loading | twin |
|---|---|---|
| `ln_d_iad_ne` | `beta_m_ne` = 1 | `AU_M_O` on `AU_IAD_L`, elasticity IMPOSED at 1 (§1.-78 ruling) |
| relative import price | `gamma_m_pne` = −0.8615 | `AU_S_GAP` at `gamma_m_w` — a disclosed object substitution (nominal TWI for a relative import price) |
| output gap | `chi_m_cyc` = 0.5 | `AU_Y_GAP` at `chi_m_cyc_w` = `chi_m_cyc`/`w_qn_nm` = 0.857633 ✓ |

**⇒ NULL PORT.**

**Exports** — `ln_x_eq` (`:2960`) has four drivers, two of them **not constructible**:

| driver | loading | twin |
|---|---|---|
| `ln_wdr` (world demand) | `(1−w_x_res−w_x_ag)·beta_x` | `AU_X_O` on `AU_WDR_L` |
| price competitiveness | `gamma_x` = 0.3928 | `AU_S_GAP` at `gamma_x_w` — disclosed substitution |
| **`ln_QN_m`** (mining capacity) | **`w_x_res` = 0.5158** | ❌ no mining output or mining potential anywhere in the twin |
| **`ln_Q_ag`** (agriculture) | `w_x_ag` = 0.1 | ❌ no agriculture series (`data/division_gva_splits.csv` splits construction / goods / market services / market-ex-agriculture — no mining or agriculture column) |

⚠ **Together 61.6 % of the weight, and `exports.mod` ALREADY DISCLOSES EXACTLY THIS** — *"the
twin has one aggregate export series and no sectoral capacity, so ALL of it scales on world
demand at production's beta_x = 1. That overstates the world-demand elasticity of Australian
exports and understates their supply-side determination; it closes when the mining and
agriculture output blocks migrate."* **The disclosure is accurate, the absences are named, and
nothing here is newly constructible.** This is a verification, not a discovery — which is the
outcome a well-kept block should produce.

**⇒ NULL PORT, with the two absences standing as the `a_ih_ph`/`a_ih_pnew` class.**

## §3 — So the stage-3 BLOCK rollout is complete

Every one of production's six PAC blocks has had its precondition read from the compiled model
and its constructible content ported or adjudicated:

| block | outcome |
|---|---|
| consumption | ported (§1.-95) — parity 71.55 → 84.79 % |
| `ih` | ported (§1.-96) — one component; two disclosed absences |
| `ib_nm` | **NULL PORT** (§1.-97) — both drivers already present; the miss is D2 |
| `pQ_nm` | ported (§1.-97 + §1.-98) — three components → **six**; every live loading declared |
| `n_nm` | ported and **KILLED at K7** (§1.-99) — a measured debt |
| trade | **NULL PORT** (§1.-100) — not a PAC block in production; absences already disclosed |

**What remains in stage 3 is the ruled R-B3(a) financial/FX probe**, which is where D2 and D4
were ruled to be paid (§1.-91) and where `ib_nm`'s 0.9355 miss and `n_nm`'s blocked port both
point.

## §4 — Check T CLASS C: the blind spot §1.-99 named is closed, and it found five more

§1.-99 recorded that Check T reads VARIABLE NAMES, so a claim like *"the twin has no supply
block"* is invisible — **and that blind spot was met one session after the guard was written**.
CLASS C closes the mechanical half of it: a small explicit table pairing a capability phrase
with the **artefact whose existence refutes it** (a block file, a driven variable, a compiled
parameter, a bridge series). Over-inclusive by the same doctrine, same pin, its own negative
control (a synthetic *"the twin has no supply block"* line, refuted by `blocks/supply.mod`).

**It immediately found five more live stale claims, in four blocks that had not been touched:**

| where | the claim | why it is false |
|---|---|---|
| `imports.mod` | the output gap *"is NOT constructible … no supply block … a NAMED DEBT, not a component"* | the block's own target equation has **declared that component** since §1.-75 — WALL 6 reads it at ratio **9.221**, the strongest ll row in the twin |
| `business_inv.mod` | *"The twin has no supply block, so the O-target here is an accelerator on OBSERVED GDP"* | **doubly stale** — the supply block exists, and §1.-77 moved this very O-target onto `AU_ELS_L`, argued at length further down the same file |
| `wages.mod` | the nominal unit root exists *"because the policy block is a reduced-form AR rather than a Taylor rule and there is no inflation target"* | both false since §1.-79. ⚠ **The conclusion survives and the reason does not** — debt D3 is still unpaid, because an anchor law that is itself a random walk in levels does not pin the level |
| `cutover_package.m` | the twin *"has no Taylor rule"* | false since §1.-79 |
| `tot_parking.m` | *"no inflation target and no Taylor rule"* as the reason for nominal divergence | same; the conclusion again survives the reason |

⚠⚠ **THE PATTERN IS SHARPER THAN "STALE COMMENTS".** Three of these five sit in a file whose own
code contradicts them, and two state a CORRECT conclusion for a REASON that has since died. The
second kind is the more dangerous: the conclusion keeps the paragraph looking right, so nobody
re-reads the reason, and the next person to reason FROM it reasons from something false.

⚠ **A harness defect found and recorded**: CLASS C labels initially contained spaces, and the pin
file is whitespace-delimited, so 21 entries silently collided on the key `…|no`. Labels are now
space-free slugs and the reason is written beside the table. **A pin that truncates its own keys
is a ratchet that ratchets nothing** — it passed while adjudicating almost nothing.

⚠ **One more thing the revert cost, and it is recorded rather than glossed**: §1.-99's
`git checkout` revert of the killed `n_nm` port also reverted that session's `employment.mod`
header corrections, which were never about the port. §1.-99's FINDINGS claimed they were "kept
corrected after the revert" — that was **false when written** and is now true: they are
re-applied here, minus the population component, which is a measured debt.

## §5 — NAMED, not taken

* CLASS C covers only the phrases in its table. *"the O-target is built on observed GDP"* and
  *"a reduced-form AR"* name neither a variable nor a listed capability and stay invisible.
  **Extend the table when a new fossil turns up; do not pretend the class is closed.**
* Whether Check T should join the twin battery as a standing item (it is MATLAB-free and takes
  under a second) — a battery-composition decision.
