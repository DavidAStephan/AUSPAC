# RE-ORDER RULE R3 — the remaining workflow: STEPS gated by the chain + PF walls, Check Z as the FINAL acceptance, the pin frozen until then

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (baseline): fd1ba3158293ea70de260c09a5f3b1e51848f4df | repo-head: d1e7a1f3 | written: 2026-08-24, after P56 and on the principal's instruction "design the remaining workflow and keep working until you can replicate production's IRFs with the dd-form/PF solver" -->

**A re-order is a RULE** (driver §1). This one is more than a re-order and says so: it changes
**what a step is killed on**. The principal's instruction is taken as the ruling on FINDINGS_P56 §3
and on `RULING_NEEDED_S4.md`; this rule records what that ruling implies and is the standing
protocol for every remaining step. It is written before the step it governs.

## §1 THE MEASUREMENTS IT RESTS ON

1. **Check Z's K3 fires on INTERACTIONS between blocks, not on a block.** The same four legs
   (`eps_s`/C, `eps_wdr`/C, `eps_wdr`/IH, `eps_pibar_au`/…) went DEFECT under P52 (consumption income
   object, prices native) AND under P56 (price host, consumption native) — and P56-N3 shows the price
   speed alone owns them in P56. Each of those ports is right by the compiled model; each exposes what
   the other was cancelling (P52 §2: *two wrong things cancelling into the right sign*). A per-row
   kill on "any new DEFECT" therefore kills every correct partial port, in any order — four rows,
   four kills, all four diagnosed as *some other row's object* (P53 aside, a cold-init constant).
2. **The chain + PF walls DO discriminate defects from order effects.** P53's K1 was a real defect
   (cold init) and its fix is a constant; P54's and P55's PF kills were half-ports across a block
   boundary and the fix is to land the pair. P56 passed every one of them.
3. **The price port is right** (P56: every wall, inflation 57 % → 96 % of certified) and **the income
   object is right** (P52: phase Q10 = Q10, `eps_g`/C sign) — neither can land ALONE under K3.

## §2 THE PROTOCOL FROM HERE — one step per landing, CUMULATIVE on the tree

- **Steps are cumulative.** The tree is NOT restored between steps; each step adds its port on top
  of the previous, in a working state that is NOT sealed and NOT committed. Every step's evidence is
  preserved under `p5n_step/`, and the code at every step is recoverable as a patch.
- **A step's kill clauses are K1, K2, K6 (a real defect) and K4 (an unregistered token move).** A
  step that passes the chain and the PF battery LANDS.
- **K3 is NOT a per-step kill.** Check Z's token is measured and recorded at every step as a
  DIAGNOSTIC — the per-block counts, the DEFECT list and its diff to the previous step — and the
  DEFECT set must be **explainable**: every DEFECT present at a step must be attributable to a block
  NOT YET landed (named), or it is a defect of the step and is chased before the next step. A DEFECT
  attributable only to landed blocks is the step's own K3.
- **The equivalence pin and `equivalence_pin.txt` do NOT move until the final acceptance.** Nothing
  is written into the pin off an intermediate step; it still reads 14 today.
- **The seal cycle runs ONCE, at the end**: when Check Z on the cumulative tree reads `DEFECT 0` (or
  the principal stops the loop), the frozen record is unsealed with the reason, the battery re-run,
  the twin object re-exported, re-frozen, re-sealed, Check W PASS, S02 dims, and the register entry
  names every token. Intermediate steps do not touch the sealed record (they cannot: the battery
  writes live reports, Check W reads FAIL-on-drift while sealed, and that is expected and reported).
- **Pre-registration stays.** Each step has a `DECISION_RULE_P5n.md` with its object derived from
  the compiled model, its predictions (tokens, dims, Check Z direction), and its K1/K2/K6 walls.
  Numbering continues: P57, P58, …
- **Refusals stay.** No half-port passes because two errors cancel (R1 §3); no wall widened, no band
  moved, no sign licensed; the C-3 ledger ask stays the principal's.

## §3 THE ORDER — derived from the measurements

| step | port | why here |
|---|---|---|
| **P57** | consumption INCOME OBJECT + host wage-bill leg (`p52_p53_code.patch`) with `AU_WB_L` **re-centred** to its launch value | P52 measured it closes the phase; P53's kill was a constant; P56-N3 says the price speed needs it |
| **P58** | **pQ host + wages + the anchor, ONE row** (`p56_code.patch` + P55's wage half + the anchor term, measured against the GN correction) | P56-N1: the netting needs the anchor; §1.-143: `lambda_w` needs the anchor |
| **P59** | policy speeds (`p54_code.patch`) | R1: needs the price block; P58 supplies it |
| P60 | employment (companion + speeds; participation leg) — ⚠ predict WALL 6 from ρ (§1.-99) | largest ratchet; the policy rate is 3.8× on `eps_s` because of it (P54-B) |
| P61 | housing (companion + speeds + `a_ih_ph`/`a_ih_pnew`) | 4 dwelling sign DEFECTs |
| P62 | ib_nm (companion + speeds + `tau_CIT`) | `eps_g`/IB |
| P63 | exports + imports (speeds; `w_x_res`/`w_x_ag`; import basis ex G) | 5 DEFECTs on trade |
| P64 | mining (companion + speeds + bar/gap split + capacity state; pays P52's φ_fo slice) | `eps_tot_perm` |
| P65 | financial/FX (real `s_gap` with ToT/world/NFA legs; `ibar_us`; 10y form) | `eps_wdr`/RER |
| P66 | fiscal (`phi_g = 0` respec; speeds) | G share rule |
| P67 | belief architecture | last |

The order between P60–P67 may be re-derived from a measurement at any step; P57 → P58 → P59 is
the measured part.

## §4 WHAT THIS RULE DOES NOT DO

It touches no gate wall, band, licence, pin or ledger row; every gate script's flags stay walls. It
does not commit. It does not edit production. It changes the *driver's* acceptance protocol — K3 from
per-row to final — and says so here, in the register (§1.-146) and in the driver's head. **The
principal can revert it** by ruling K3 back to per-row, in which case every step's recorded Check Z
diagnostic is already on file to be re-adjudicated.

## §5 AMENDMENT (2026-08-24, after P60 and BEFORE P63) — mining BEFORE trade, and trade RE-SPECIFIED

Two measurements, both from the compiled model: (i) production's export equilibrium
(`au_pac.mod:2961`) reads `w_x_res·ln_QN_m` — the MINING CAPACITY level — so the resource-export leg
that owns the `eps_tot_perm` DEFECTs cannot be ported before the mining block carries a capacity
state; (ii) production's export and import equations (`:2967`, `:3016`, `:3036`) are growth-form
ECMs with NO forward expectation and NO growth-neutrality term — the same class as the wage equation
(P58) — so under the brief they are ported as production's own ECMs, not as PAC hosts with speeds.
Order from here: **P63 mining → P64 trade (re-specified) → P65 financial → P66 fiscal → P67 belief.**
