# FINDINGS — rule P51: the equivalence harness, Check Z, and the diagnostic run

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293 | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate — nothing committed) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

## §1 THE HEADLINE

**The test now exists and it fails in the way it was built to fail.** Token
(`dd_twin/parity/equivalence_report.txt`):

`EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-LEDGER 0; ATTRIBUTED-UNPORTED 93 [mining 1, ib_nm 9, employment 15, housing 5, pQ 4, wages 5, exports 11, imports 10, fiscal 10, policy 13, financial 8, consumption-remainder 2]; NULL 18; DEFECT 14`

135 legs over nine shocks (+ the `eps_ibar_us` null port). Every leg carries a verdict; nothing is
"unattributed" any more — the class that was 23 UNATTRIBUTED in the stage-1 battery is now either an
`ATTRIBUTED(unported:blk)` with a DERIVED block, or a `DEFECT` with a named candidate. **Check Z: FAIL
(14 OPEN)** — by design; the DEFECT ratchet is at zero and there is no "expected DEFECT" class.

## §2 PREDICTIONS, SCORED VERBATIM

- **P51-A ✅** `shock_battery_report.txt` byte-identical bar the run stamp after `shock_legs.m` was factored out; token unchanged (`… 23 UNATTRIBUTED`). `phase_attribution.m` untouched.
- **P51-B ✅** the harness reproduces the battery's sign verdicts on the seven shared shocks (71/84 primary decidable in the inventory; the harness's INSIDE/DEFECT/attributed classes partition the same legs).
- **P51-C ⭑ answered: 14 DEFECTs, ALL sign misses**, the residue I named (`eps_s`/dwelling, `eps_pibar_au`/dwelling + policy rate, `eps_ustar`/imports, `eps_wdr`/RER) **plus the three added shocks' own**: `eps_g` × 4 (the crowding-out legs) and `eps_tot_perm` × 4 (dwelling, exports and the two labour legs that inherit it). See §3 for the chase.
- **P51-D ⛔ FALSIFIED on one shock, then paid.** `eps_g` normalised **4.54 %** off at pass 2 (a 3.3 %-of-G impulse is where the twin's nonlinearity shows). Recorded, not hidden: the harness now iterates to a fourth pass (pass 3 landed 0.005 %) and prints every pass; the seven battery shocks all met the wall at pass 2 as before.
- **P51-E ✅** all three Check Z controls fire (planted unpinned DEFECT → FAIL; ratified citation → clean; PROPOSED citation → FAIL).

## §3 THE CHASE — driver §1 criterion 3, each DEFECT against the four mapping-defect kinds

Kinds: unit bridge · base normalisation · object mismatch · timing. Two defects of the HARNESS were
found and fixed before adjudication (both are the harness's, not the twin's): (i) my port of the battery
dropped P40's **C4 object exception** (`eps_ustar`/`unemployment_rate_pp` — production's `u_meas_rep`
excludes the NAIRU shift), which had produced a 15th DEFECT; restored, the leg reads
`OBJECT-MISMATCH/UNAVAILABLE` exactly as the battery does; (ii) the `eps_g` normalisation above.

Of the fourteen that remain, **none is a mapping defect**. Each was checked:

1. ⭑⭑ **`eps_g` / `consumption_pct` — the one finding that changes the port plan's priority.** Production's
   consumption FALLS (−0.60 @Q13) on a spending boom; the twin's RISES (+1.42). It is not the rate
   channel (the twin's rule reacts *more*: +1.28 pp ann vs +0.25) — it is the **income OBJECT**:
   production's live `c_hat` income leg reads de-drifted POTENTIAL **net of government output**
   (`ln_QN_cyc − ln_QN_g`, plan §3), so G does not lift the consumption target; the twin's target reads
   REAL LABOUR INCOME `AU_HH_DIR = COE/PQ`, which the G boom raises. §1.-137 F2 recorded this object
   difference and P49 preserved the live/belief split — but the live income OBJECT is still the twin's.
   This is the plan's "live potential-level income leg (NW-m)", and this pass shows it is **sign-relevant
   on the government shock**, so it is not a magnitude remainder: **it should move to the front of the
   consumption remainders.** An object mismatch of MODEL CONTENT, not of the comparison — the leg is
   compared correctly; the twin computes a different economy.
2. **`eps_g` / IB, IH, M** — the parity-3 crowding-out finding restated with a sharper diagnosis: the
   twin's accelerators (business `au_binv_ygap` on the gap CHANGE; dwelling's GDP-growth leg, T5a) and
   the absorption import basis (which includes `AU_G`) all rise with the boom; production's rate and
   house-price legs, and an import basis excluding government consumption, make them fall. Port items
   `ib_nm`, `housing`, `imports`.
3. **dwelling on `eps_s`, `eps_pibar_au`, `eps_tot_perm`** — the same accelerator-vs-house-price story:
   every certified dwelling sign the twin misses is one where GDP and house prices/rates move against
   each other. Port item `housing` (the `a_ih_ph`/`a_ih_pnew` legs, ex PD-3 — now a port item by the ruling).
4. **`eps_pibar_au` / policy rate** — the certified path crosses zero three times (−0.04, +0.15, −0.05,
   −0.09); the peak-sign statistic is fragile on it. Recorded; the wall is NOT softened. The object
   difference is C-3 (endogenous `AU_PIBAR` with indexation). Port item `policy`.
5. **`eps_ustar` / imports** — import basis (absorption alone) plus the twin's early negative gap on a
   NAIRU cut. Port item `imports`.
6. **`eps_wdr` / RER** — the one-driver FX object (C-1). Certified +0.019 is above the 1e-2 floor, so the
   sign counts. Port item `financial`.
7. **`eps_tot_perm` / exports (+ the two labour legs that inherit it)** — production's resource exports
   rise permanently with the commodity price (`w_x_res`); the twin has no such leg (−0.036 ≈ 0). Port
   item `exports` (ex PD-2 — a port item by the ruling).

**So criterion 3 reads: every leg adjudicated ✅; zero DEFECTs ✗ — the fourteen are pinned OPEN with
their candidate blocks and handed to the port sessions.** They cannot be closed by a mapping fix, and
closing them by licensing sign would be exactly the laundering the ledger's §0 refuses.

## §4 WHAT THE FOUR INSIDE LEGS ARE — and why that is the right number

`eps_c`/consumption (the ported block on its own shock, 7 %/exact), `eps_s`/RER (the instrument, exact
by construction), `eps_i`/policy rate ann + qtr (the instrument). **Every INSIDE leg is either the ported
block or an instrument.** That is the cleanest statement yet of where the twin stands: the container
reproduces what has been put into it, and nothing that has not. The nine NEAR(chain) legs are the
one-chain-away class (`eps_i`/consumption 36 %/+8q; `eps_pop_bar` long-run GDP, consumption,
government; `eps_s`/IB; `eps_g`/G …).

## §5 THE RATCHET HANDED TO THE PORT SESSIONS (the driver's §3 stage 5 output)

| block | unported legs | expected first port |
|---|---:|---|
| employment | 15 | third in the plan's order — **largest ratchet** |
| policy | 13 | speeds-only S-port, plus C-3's exogenous target |
| exports | 11 | speeds (7.9×) + `w_x_res`/`w_x_ag` (ex PD-2) — and 3 OPEN DEFECTs ride on it |
| imports | 10 | basis respec + speeds — 2 OPEN DEFECTs |
| fiscal | 10 | C-2 target respec + speeds |
| ib_nm | 9 | second in order — 1 OPEN DEFECT |
| financial | 8 | **absent from the plan's §1 table** (ledger §C-1) — 2 OPEN DEFECTs incl. the null port |
| housing | 5 | fourth — **4 OPEN DEFECTs**, the most of any block |
| wages | 5 | speeds |
| pQ | 4 | fifth |
| consumption-remainder | 2 | **the income-object port (§3.1) — 1 OPEN DEFECT** |
| mining | 1 | first |

## §6 DEVIATIONS FROM P51 AS PRE-REGISTERED (recorded, rule not edited)

`shock_defs` MODE argument instead of a flag column; identity-decomposition instead of the closure walk
(both in P51 §4, written before the run); the normalisation now iterates to four passes (after P51-D
failed on `eps_g` — the rule said two); C4 restored after the first run exposed its absence. The first
two runs' reports were overwritten by the third; the logs `dd_twin/p51_equiv{,2,3}.log` keep them.
