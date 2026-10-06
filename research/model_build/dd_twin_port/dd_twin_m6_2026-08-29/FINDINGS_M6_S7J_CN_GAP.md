# FINDINGS — M6 STAGE 7 STEP J: `cn_gap`, and the DATA blocker that was not one

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 282 (aux 64) / orig_endo 218 / exo 104 / param 646 | mod_sha1 43dc36895717 | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Successor to STEP I. Driver step 1, the first of the ten USEFUL rows. Pre-registration
`PREREG_M6_S7J_CN_GAP.md` + **amendment A**, both written before the result. `dynare/` READ-ONLY.

---

## §1 ⛔⛔⛔ THE FINDING: A `PARTIAL` ROW WAS BLOCKED ON A DATA CLAIM ITS OWN EQUATION REFUTES

`coverage_map_pin.txt` held `dln_pcom` at `PARTIAL` with this reason:

> *"production's `b_cn_pcom` China-IP leg is absent (**no cn_gap series**) — **a DATA blocker**"*

**Production's own equation refutes it in one line:**

```
au_pac.mod:3088   cn_gap = rho_cn * cn_gap(-1) + eps_cn;   // China IP-yoy gap leaf (pp)
au_pac.mod:3598   cn_gap = 0;                               // steady state
```

`cn_gap` is a **pure AR(1) leaf on its own shock with SS = 0** and **exactly two drivers — its own
lag and `eps_cn`** (verified: it appears on four lines of `au_pac.mod`, all accounted for). **It
needs no data at all.** That is the `AU_H_STAR_GAP` / `AU_USTP_GAP` / `AU_LFP_STAR_GAP` idiom the
twin already carries four times over — *a channel only a shock can open, which must still be
visible*.

⭐ **Same misclassification class as `b_yhat_nmk_gap`'s withdrawn `BLOCKED('M3')` row**: a verdict
reasoned from what the object's **name** suggests it would need ("China industrial production ⇒ we
need a China IP series"), rather than from the equation the model actually writes. The register's
standing rule covers it exactly — *classify from the equation the instrument reads*.

⇒ **`dln_pcom` PARTIAL → PORT and `cn_gap` → PORT: two coverage rows for one small edit,
with zero new data.**

⚠ **NOT CLAIMED:** that production's `cn_gap` is a good model of Chinese industrial production. It
is an unestimated AR(1) leaf; porting it reproduces production faithfully and nothing more.

---

## §2 ⭐ A 100× I ALMOST RAISED AND DID NOT — because I read the construction

Production writes `b_us_pcom*(100*yhat_us)`; the twin writes `AU_YHAT_US*au_b_us_pcom/100` at the
**identical** coefficient `0.2895`. **A ×100 against a ÷100 at the same coefficient is exactly what a
100× seam looks like** — and this programme has had eight of them.

**It is not one, and the check is two lines:** `build_dbase.m:869` sets
`AU_DPCOM = [NaN; diff(AU_PCOM_L)]` — a **plain log difference, FRACTION** — where production's
`dln_pcom` is **%/q**; and `belief_core_eqns.inc:77` confirms it *independently* by writing
`100*AU_DPCOM(-1)` to reach production's class. Composing the two bridges:

```
b_us*(100*yhat_us)/100  =  b_us*yhat_us  =  b_us*(AU_YHAT_US/100)      ← the twin's line exactly
```

⛔ **Trap 32 avoided by reading the declaration instead of inferring from the shape.** G21 stood two
weeks on exactly this kind of inference and was wrong. The check is now recorded in `mining.mod` and
in the pin, **because the next reader will see the same ×100/÷100 and reach for the same
conclusion.** The China leg therefore takes the *same* `/100`, for the LHS class alone — `cn_gap` is
PERCENT on both sides and needs no bridge of its own.

---

## §3 ⛔⛔ AMENDMENT A — **P4's PREDICTION SURVIVED; ITS REASON WAS WRONG**

The pre-registration said *"the belief core is not touched — `belief_core_eqns.inc` carries its own
`AU_DPCOM`, and that is the Zimic split."* **`mining.mod` does not work that way:**

- it **does not include the belief core at all**; it carries its **own, single** `AU_DPCOM`;
- and that one equation is an **`eqtags` MEMBER** of the mining companion
  (`var_model(model_name = esat_mining, structural, eqtags = ['AU_IB_M_O','AU_PCOM_GAP','AU_PCOM_BAR','AU_DPCOM'])`).

⇒ **In this block the live law and the companion member are the same equation**, so "the belief law
is untouched" was not available as a reason. The amendment was written **before the result**.

### ⭐ The real reason — and it explains a standing puzzle

Production's **companion** `var_dln_pcom` (`aux_consumption.mod:218`) is `dln_pcom =
rho_pcom*dln_pcom(-1) + eps_pcom` — **a pure AR(1), no US leg, no China leg.** The twin's single
`AU_DPCOM` has carried the **US** leg all along, and **Check B still reads mining `ib_m` 100.00 %**.

The resolution is a property of `var_model`: **the companion matrix spans only the MEMBER states, so
a non-member regressor contributes nothing to the mint.** `AU_YHAT_US` is not a member, so its leg is
invisible to the minted h-vector — which is why Check B reads 100 % rather than flagging a
divergence, and why adding a second non-member leg is safe.

⇒ **Control J3 was restated to assert the load-bearing clause the original lacked:** that
`AU_CN_GAP` is **not** in the eqtags list. Measured after the port: it is not, and Check B is
unchanged at `ib_m` 100.0 / 100.0.

⚠ **A PRE-EXISTING LATENT DIVERGENCE IS RECORDED, NOT FIXED.** The twin's mining companion member
carries a US leg production's `var_dln_pcom` does not. It is harmless *today* for the reason above,
but **the day `AU_YHAT_US` becomes a member of this companion, the twin's mint silently gains a leg
production's lacks.** Fixing it would be a live change to the mint and is not this step's object;
it is in the driver.

---

## §4 RESULTS — all five predictions held

| | before | after | |
|---|---|---|---|
| Check C **COVERAGE** | 99/377 | **101/377 = 26.8 %** | **P3 ✓** (`cn_gap` PORT **and** `dln_pcom` PARTIAL→PORT) |
| UNADJUDICATED | 178 | **177** | **P3 ✓** |
| legs with a changed verdict | — | **0 of 136** | **P2 ✓** |
| legs that moved **at all** | — | **0 of 136** | **P2 ✓** |
| `TOTALGAP` / `INSIDE` | 99 / 12 | **99 / 12** | **P2 ✓** |
| Check B `ib_m` | 100.0 / 100.0 | **100.0 / 100.0** | **P4 ✓** |
| dimensions | 281 / 103 / 644 | **282 / 104 / 646** | **P5 ✓ exactly** |

⭐ **The whole token block is identical to the previous sealed run except the dimensions line and a
solver-noise PF fixed point** (4.293e-10 → 4.366e-10, both `ok = true`; the 1e-10 wall is on the
CORRECTNESS relres, 8.0e-15). `mod_sha1` changed `c0b16dc359ac → 43dc36895717`, so the battery
demonstrably ran on the changed model.

⭐⭐ **THE COMBINATION IS THE POINT, AND IT IS UNUSUAL:** this is a **genuine live channel** — China
IP → commodity prices → mining, terms of trade, exports, at `b_cn_pcom = 1.0014`, a large
coefficient — **and it still moves no certified leg**, because `AU_CN_GAP` is identically zero on
history and `eps_cn` is not one of the ten certified shocks. A fidelity gain with nil IRF risk. If
that combination had been wrong, P2 is where it would have shown.

---

## §5 GUARDS

Sweep after the step: `B / C / D / F / L / R / S / T / V / Y` **PASS**; `X` 2 OPEN (unchanged);
`Z` FAIL (**36**, unchanged, both headline ratchets at pin); `U` / `W` FAIL, untouched (STAGE 8d).
Production `E / I / J / M / N / P`, appendix B and 4.8 **PASS** — `dynare/` never touched.

⭐ **`S02_overview.tex` corrected in the same change for the THIRD consecutive step.** STEP J added
one equation, one shock and two parameters and **again no auxiliary** — `AU_CN_GAP(-1)` is a
one-period lag on a state whose own law already carries one.

## §6 WHAT IS **NOT** DONE

- ⛔ **9 of the 10 useful one-hop rows remain**, plus 24 inert ones. `u_star_gap` (the D1 circular
  NAIRU) is still the highest-value single row and still needs its own step.
- ⛔ **The latent mining-companion divergence in §3 is recorded, not fixed.**
- ⛔ **STAGE 8b/8c/8d/8e and STAGE 6 untouched.** Checks U and W still FAIL, unadjudicated.
- ⚠ **Nothing committed.** The tree is dirty and the human commits.

---

## §7 ⭐ THE SEAL

```
diff S7K2.done S7K3.done   (tag normalised)  ->  NO DIFFERENCE
```
All 7 legs of `S7K3` ran; the `.done` token (1787990298) beats `S7K3_pilot.log` (1787989155), which
is rule 3; the single `ABORTED` is the standing `PF BATTERY: ABORTED`, present in both runs and added
by neither. ⚠ Checked rather than accepted (trap 33) — and for a step whose claim is *nothing moved*,
the seal is what separates *"the model is inert here"* from *"the run did not happen"*.

**Third sealed pair of the session** (`S7I4`/`S7I5`, `S7J6`/`S7J7`, `S7K2`/`S7K3`) — six batteries.
