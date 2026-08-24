# RE-ORDER RULE R4 — the COMPLETION design: the ladder R3 §5 does not finish, the licences that decayed under it, and a falsifiable DONE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (baseline): 0300e7bc978c01d13b14fa610c7af2036f382544 | repo-head: d22e2bd9 | written: 2026-08-24, after P64 landed and on the principal's instruction "design a workflow to finish the rest of the investigations to align twin-AUSPAC IRFs with production AUSPAC's IRFs" -->

**A re-order is a RULE** (driver §1). R4 keeps every one of R3 §2's protocol clauses unchanged —
cumulative steps, pre-registration, K1/K2/K4/K6, Check Z as a diagnostic at each step and the
final acceptance, the pin and the sealed record frozen until then, no wall widened, no band moved.
What it changes is **the step list, the order, the termination criterion, and one guard**, each
derived from a measurement on the P64 tree rather than from the plan R3 wrote before eight steps
of evidence existed. It is written before the step it governs and enacts nothing on its own.

## §1 THE FOUR MEASUREMENTS IT RESTS ON — all read off the P64 tree

1. **HALF THE REMAINING DEFECTS ARE ONE SHOCK.** `eps_pibar_au` carries **9 of the 18**;
   `eps_tot_perm` 3, `eps_wdr` 2, `eps_s` 2, `eps_g` 2. §1.-149 named that shock's residual when
   policy landed — the belief companions' ANTICIPATION of the target (`b_pibar_au` through every
   `pv_*`/`h_pac_*`) — and `DECISION_RULE_P67.md` §2 (P67-C) predicts exactly this cluster moving.
   **P67 is scheduled LAST and is the largest single lever left.**
2. ⛔ **R3 §5 DOES NOT FINISH THE JOB, AND ITS OWN LEDGER SAYS SO.** Three steps remain in R3 §5
   (financial, fiscal, belief) against **85 UNPORTED legs over 11 blocks**, and the ruled ledger
   carries **PORT rows for objects no remaining step touches**: `UP-supply` and `UP-supply-wdr`
   (the NAIRU as an exogenous LEVEL vs production's AR(0.97) `u_star_gap` — C-4; the population
   double-carry — C-5; world demand into MARKET POTENTIAL through `kappa_xq`),
   `UP-consumption-remainder` (the NW-L wealth / hand-to-mouth / DSR / deposit legs), and
   `UP-housing`'s house-price half. **There is no supply step, no consumption-remainder step and
   no house-price step in R3 §5.** Finishing on R3's list would end with those rows open and
   `DEFECT > 0` by construction.
3. ⛔⛔ **THE LEDGER'S LICENCES HAVE DECAYED UNDER THE VERY LADDER THEY GATE — and they decay in
   the UNSAFE direction.** The ledger is RULED and Check Z reads it for what each row licenses.
   Four rows now license on grounds the ladder has PAID:

   | row | stated grounds | status on the P64 tree |
   |---|---|---|
   | `UP-exports` | "speeds (0.0476 vs 0.3749, **7.88×**) + resource/agri weights `w_x_res`/`w_x_ag`" | **both PAID at P64** — `au_ecm_pac_x` *is* 0.3749 and `au_w_x_res` is live on the capacity leg |
   | `UP-imports` | "speeds + the expenditure-weighted basis (`AU_M_O` reads absorption alone)" | speeds PAID at P64; the basis now carries the S-gap and output-gap legs too |
   | `UP-housing` | "companion + speeds (0.0790 vs **0.5397**)" + house-price legs | speeds PAID at P61; the house-price half genuinely open |
   | `UP-policy` | "speeds; endogenous `AU_PIBAR` … (C-3)" | speeds PAID at P59; C-3's premise already shown FALSE at §1.-142(4) |

   A row whose grounds are paid but which still licenses its tiers **excuses a miss it can no
   longer explain**, so Check Z is currently *weaker* than the evidence warrants. This is the same
   class as P64's three K6-frozen `shock_battery` entries and as C-3 — **a pattern, not three
   incidents**: the attribution texts decay as the ports land, and *nothing reads them back against
   the compiled twin*. That is this project's named dominant failure mode, sitting in the one
   artefact that adjudicates the goal.
4. **The chain + PF walls keep discriminating.** Across eight steps they caught one real defect
   (P53's cold init), four wall-spec restatements of the T4/T6 class, two seed-quality failures of
   the §1.-95 class, and never once blocked a correct port. R3 §2's kill set needs no change.

## §2 THE ONE NEW GUARD — CHECK L, the ledger-freshness ratchet

**Measurement 3 is mechanically checkable and must not be left to prose.** Each ledger row's
grounds cite named twin parameters and production values; `dd_twin/aux/check_ledger_freshness.py`
(**Check L**, to be built as this rule's first deliverable) parses each row's grounds, resolves
every `name vs value` pair it cites against `twin_model_object.json` and `model_object.json`, and
reports any row whose cited gap **is now closed to 1e-12**. Ratchet, not threshold, on
`ledger_freshness_pin.txt`: a row adjudicated STALE stays adjudicated; a row that goes stale next
fires. ⚠ **Check L never edits the ledger** — the ledger is RULED and only the principal withdraws a
licence. Check L makes the decay *visible at read time*, which is the doctrine ("when you supersede
something, either delete it or make it self-asserting"). Its stated limit: it reads the grounds a
row *states*; a row whose prose is vague cites nothing checkable and will pass silently.

## §3 THE ORDER, RE-DERIVED

| step | port | why here |
|---|---|---|
| **L** | **Check L built and run** (§2) | it changes what Check Z's remaining DEFECT count *means*, so it comes before the steps that are scored on it |
| **P65** | financial / FX as production's backward `s_gap` (`DECISION_RULE_P65_P66.md`, staged) | ready; owns `eps_wdr`/RER and `financial` 8; the belief row reads `rho_s_belief` and is cleaner behind it |
| **P66** | fiscal: government consumption as production's ECM, `phi_g = 0` (staged) | ready; owns `fiscal` 11 and the C-2 opposite-sign-by-construction row; **retires the last non-PAC "host"**, so P67 re-bases five companions instead of six |
| **PROBE P67A** | **the belief anticipation, isolated on ONE companion before the full re-base** | measurement 1 is an *attribution*, not yet a measurement. Inject production's `b_pi_au_gap → b_i_gap` anticipation into the PRICE companion alone and read the `eps_pibar_au` cluster. **If the nine move, P67 is the lever measurement 1 claims and proceeds; if they do not, the attribution is wrong and the order is re-derived from what the probe shows.** Cheap, pre-registered, and it is the PROBE_P54A/P55A/P56A pattern |
| **P67** | the belief architecture — every remaining PAC companion on production's belief-VAR laws (staged) | measurement 1: the largest lever. Behind P66 so it re-bases the final set of companions once |
| **P68** | **SUPPLY (new): the NAIRU's law (C-4), the population double-carry (C-5), world demand into MARKET POTENTIAL (`kappa_xq`)** | measurement 2. Owns `UP-supply`, `UP-supply-wdr`, and — per §1.-150 — the **13 `employment` attributions**, which are the Okun/participation object and are reachable only once supply's unemployment law is ported. ⚠ **This step must confront §1.-76's circularity result** (potential is defined off a gap measured against potential); it is the hardest remaining object and is deliberately last among the structural ports |
| **P69** | **HOUSING house-price legs (new): `a_ih_ph`, `a_ih_pnew`, `c_eg`** | measurement 2; §1.-151 measured that with production's speeds an appreciation now RAISES twin dwelling investment *because* production's fall runs through house prices. ⚠ **Requires a new ABS series on the bridge** — the only remaining step with a DATA precondition, so it is scoped first and built only if the series clears `get_series` |
| **P70** | **CONSUMPTION-REMAINDER (new): the NW-L wealth / HtM / DSR / deposit legs** | measurement 2; the `consumption-remainder` row and the ToT real-income object P63 §5(2) named (production closes a permanent ToT boom with consumption RISING +0.34 % where the twin falls) |

Steps P68–P70 have **no `DECISION_RULE` yet** and each is written before its own run, R3 §2
unchanged. The order among them may be re-derived from any step's measurement, exactly as R3 §5
re-derived mining before trade.

## §4 TERMINATION — what DONE means, and why it is not "DEFECT 0"

R3 said the seal cycle runs at `DEFECT 0` "or when the principal stops the loop". **`DEFECT 0` is
the wrong criterion and should not be the target**, for a reason the ledger already states: three
entries are **RATIFIED permanent differences** (`PD-1`, `PD-4`, `PD-5`), and a leg that is
genuinely a permanent difference can never leave the DEFECT set by being ported — only by being
*adjudicated*. Chasing DEFECT 0 therefore either never terminates or terminates by laundering a
permanent difference into a licence, which is precisely what §1.-125 refused.

**The falsifiable DONE, proposed:**

1. **Every DEFECT is either RETIRED or ATTRIBUTED-LEDGER** against a RATIFIED entry — i.e.
   `DEFECT = 0` *and* `ATTRIBUTED-UNPORTED = 0*, with the residue sitting in `ATTRIBUTED-LEDGER`.
2. **Every RATIFIED entry carrying residue has had its premise verified against the compiled
   model** — the §1.-142(4) lesson (C-3 was ruled on a premise that was false), generalised: a
   ruling that embeds a model-state claim carries the `file:line` that supports it.
3. **Check L reports zero STALE rows**, so no leg is excused on grounds that have been paid.
4. Every chain and PF wall green, and the guards V/T/W/X/Y/Z consistent on one tree.

That is checkable, reachable, and cannot be met by widening anything. ⚖ **It is a PROPOSAL — it
redefines the driver's goal, which is the principal's to set**, and R3's `DEFECT 0` stands until
ruled otherwise.

## §5 THE RULINGS OWED — none enacted, all one line each

1. **The four decayed ledger rows** (§1.3) — withdraw the paid grounds, or restate them. Makes
   Check Z **stricter** (the safe direction). Blocked on the principal because the ledger is RULED.
2. **The three K6-frozen `shock_battery` entries** (§1.-154) — same class, same direction.
3. **Ledger C-3** (§1.-142(4)) — premise false against the compiled model; open since.
4. **The staged LEG C stopping-rule gate** (§1.-154) — `hz` is `NaN` unless Dynare's `dynatol.f`
   flag holds, where §1.-95 rules `relres` is the correctness test. Re-pointing it would change a
   PINNED record's printed values, so it is not a unilateral fix.
5. **The termination criterion** (§4).

Items 1–4 all move Check Z in the strict direction and **none of them is a wall, a band or a
tolerance.** Nothing in this rule touches production, and `dynare/` stays untouched and un-re-run.
