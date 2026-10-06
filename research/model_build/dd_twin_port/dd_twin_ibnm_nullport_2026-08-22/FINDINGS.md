# FINDINGS — stage 3, session 3a: `ib_nm` is a **NULL PORT**, verified not assumed

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-97. Rule pre-registered in `DECISION_RULE.md` (this folder) before any evidence
was gathered and not edited after. Production untouched; R6 holds; nothing committed by the
delegate. New: `dd_twin/probes/rkb_channel_probe.m` (+ runner, tracked report).

**Verdict: the `[inferred]` scoping handed forward at §1.-96 SURVIVES verification, and one of
its three refutation clauses turned up a live defect elsewhere — a tracked parity artefact that
asserted the opposite of the compiled model for five sessions.**

---

## §1 — The precondition, and it is two lines long

`au_pac.mod:2147`:

```
ib_hat = rho_ib_aux*ib_hat(-1)
       + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib
```

`rho_ib_aux` = 0.694, `sigma_nm` = 0.5366 (`model_facts.py`, compiled). **Exactly two drivers,
no third term of any kind** — against `c_hat`'s eleven (`:2140`) and `ih_hat`'s eight (`:2192`).

| live driver | twin counterpart | verdict |
|---|---|---|
| `ln_QN_nm_cyc(-1)` | `AU_IB_NM_O` on `AU_ELS_L(-1)`, **kind dd** | present (driver substituted, §1.-77, disclosed in-block) |
| `sigma_nm*rKB_hat(-1)` | `AU_RKB_GAP`, **kind ll** at `sigma_nm_w` = −0.005366 | present (driver substituted, disclosed) |

**There is no missing belief-layer state.** `R1` does not fire.

## §2 — `R2` was the clause that mattered, and settling it required a measurement

The rule's second refutation clause asked whether the declared user-cost component is actually
*reachable* by a policy innovation — because **the tracked `parity/monetary_irf_report.txt`
asserted in prose that it is not**:

> "NONE of that response comes from a rate channel, because the twin has none for investment …
> `AU_RKB_GAP`, whose law in the twin is driven by its own residual alone. **THERE IS STILL NO
> TERM STRUCTURE IN THE TWIN**."

That was true when written (§1.-72/-73) and false from §1.-74, when `blocks/financial.mod` gave
`AU_RKB_GAP` a realized law on the 10y. **The same report's WALL P13/P14 were reading the twin's
own 10y response three screens above the sentence denying it existed.** An artefact that
contradicts itself cannot adjudicate its own claim, so it was measured.

`probes/rkb_channel_probe.m` — the `hd_channel_probe` template, on the 100bp policy innovation.
⚠ The instrument choice is the OPPOSITE call to §1.-96's and the difference is stated rather
than inherited: scarcity needed a population shock because it is a slow negative feedback a
monetary shock moves only second-hand; **a user-cost channel is precisely what a monetary shock
is for.** `RKB CHANNEL PROBE: PASS`.

| | Q4 | Q8 | Q14 | Q20 |
|---|---|---|---|---|
| `AU_RKB_GAP` %/q | +0.10464 | +0.08794 | +0.06201 | +0.03655 |
| `dlog AU_IB_NM` % — shipped | −0.07393 | −0.15393 | −0.19079 | −0.18438 |
| — with `sigma_nm_w` = 0 | −0.06477 | −0.13549 | −0.16552 | −0.15840 |
| — with `au_binv_ygap` = 0 | −0.00851 | −0.01712 | −0.02400 | −0.02534 |

Every link is nonzero in the live compiled model: `au_i10y_i0` = +0.5149 → `au_rkb_i10y` =
+0.6811 → `sigma_nm_w` = −0.005366. **At the peak (Q16, −0.19193 %) the rate channel carries
−0.02608 pp = 13.59 % and the §1.-78 accelerator −0.16695 pp = 86.98 %.** WALL R1/R2/R3 all
hold; the negative control is LEG 2 itself (if the prose were right the two legs would be
identical — they differ by 2.63e-02), with LEG 3 as the mirror control showing a *different*
nonzero channel, so LEG 2's difference is not an artefact of re-solving.

⚠ The shares do not sum to 100 %: each counterfactual is a full re-solve and the channels
interact through the demand identity. Stated in the probe, not glossed.

`R3` does not fire either: WALL 6 reads the component at ratio **3.262e-01**, two and a half
orders above the 1e-3 wall.

## §3 — So the verdict, and what it means

**All three refutation clauses fail to fire ⇒ `ib_nm` is a NULL PORT.** Its 0.9355 relative
miss on parity 1 — the worst of the eight legs — is a channel-**STRENGTH** result, not a
target-**CONTENT** gap: the chain is complete and correctly signed and simply delivers
0.35 %/q of user-cost gap per 1 %/q of policy gap before a −0.005366 weight. That is the
**§1.-79 D2 weak-rate-channels debt**, which §1.-91 ruled is paid by the R-B3(a) probe, and it
is not something a stage-3 state port can close.

**Fork (a) taken**, per the prompt's recommendation: written up, and the session moved to
`pQ_nm`. ⛔ Fork (b) — pulling R-B3(a) forward — re-orders the ruled sequence and was not taken
silently; it is presented to the principal in §5.

## §4 — The stale-prose defect, corrected in the generator

Three claims in `parity/monetary_irf.m` were refuted by the compiled model and are corrected
**with the superseded reading kept and dated**, never deleted (the `[superseded]` convention):

1. "THERE IS STILL NO TERM STRUCTURE IN THE TWIN" — false since §1.-74;
2. "non-mining investment's O-target is built on observed GDP" — false since §1.-77, and
   `AU_YER` is not even a declared exogenous of the block any more;
3. "the twin's policy process is a reduced-form AR" — false since §1.-79 migrated the rule.

The replacement text reads its numbers from the live `M_` via `pval` rather than restating
them, so it cannot go stale the same way. ⚠ **Nothing numerical moved**: every wall, number and
token in the report is unchanged, verified by diff, and the parity-1 arithmetic is untouched.

⚠⚠ **The class, because it is more useful than the instance.** Three guards read this file's
NUMBERS every run and not one reads its PROSE, so an attribution paragraph is the least-guarded
text in the twin — precisely the `au_pac.mod:2489`-vs-`:2147` failure mode (§1.-77) reproduced
on the twin side. Production answered that class with `check_structural_claims.py` (Check E),
which mechanically tests "X feeds nothing live" claims against the reference graph. **The twin
has no analogue and this is the second measured instance.** Named, not built — a guard is a
session of its own.

## §5 — ⛔ FOR THE PRINCIPAL, presented and NOT taken

* **The ruled sequence stands.** Fork (b) was available and is not exercised. But the evidence
  sharpens the case for it: `ib_nm` is now the only remaining stage-3 block whose miss is
  **fully** attributed to D2, so its parity leg cannot improve until R-B3(a) runs. Bringing
  R-B3(a) forward would buy nothing for `pQ_nm`/`n_nm`/trade and is only worth doing if the
  principal wants the investment leg moving sooner.
* **A second-order reading, `[stated]` and unresolved.** Production's frozen `h_pac_ib_nm`
  vector loads **`u_gap` at +0.0735** — three times `ib_hat`'s own +0.0237 and the largest
  entry in the vector — because production's belief companion is a genuine multivariate VAR in
  which slack forecasts investment demand. The twin's `esat_binv` is a **diagonal** two-state
  AR(1) system, so no such cross-state prediction exists. ⚠ **Declaring `u_gap` as a target
  component here would be the Check-J invented-weight error** — `ib_hat` carries no `u_gap`
  loading at all — so this is NOT a target-content port and was correctly excluded from the
  null-port verdict. It is the scoping §5 **STATE question** ("grow the states or justify the
  reduced companion per block, measured"), and the §1.-97 `pQ_nm` session measured the same
  structure independently: **every cross-state h in the twin's minted vectors is EXACTLY zero.**
  Whether the twin should carry multivariate companions is a design decision, not a port.
