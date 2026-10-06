# PRE-REGISTRATION — S9 STAGE R1: THE SPEED GAP, ADJUDICATED BLOCK BY BLOCK

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->
<!-- ⚠ the stamp above is PRODUCTION's (dynare/au_pac.mod, via model_facts.py --stamp), which is
     what Check G reads. The TWIN this document is about carries mod_sha1 4b72c8e435eb — both are
     recorded because a dd-twin document cites production values and twin values side by side. -->

<!-- Written BEFORE the instrument was built and BEFORE any measurement was taken.
     repo-head at writing: 5039ad8d (tree CLEAN, pushed) | twin: endo 317 (aux 65) |
     exo 112 | param 680 | mod_sha1 4b72c8e435eb | REGIME=0 | 2026-08-31, overnight. -->

## §0 AUTHORITY AND SCOPE

**S9 IS OPEN.** The principal, 2026-08-31, in the message that launched this session:
*"Also: S9 is OPEN — run R1 (the re-estimation decision table) first, before T9."*
That outranks the driver (`research/sessions_archive/NEW_SESSION_PROMPT.md` §A: *"If the principal has
replied by the time you read this, their message OUTRANKS this driver"*), and it consumes
morning-packet item 3, which is therefore struck from §D rather than appended to.

The standing delegation still governs HOW the stage runs (§A, quoted verbatim as the
driver carries it): *"commit and push then write a next session prompt, can you make it a
very long one, i want to go to bed so i wnt to setup a very long series of stages that you
can run (including implementing your recommendations as we go without my review)"*.

**R1's charter, from `S9_REESTIMATION_SCOPE.md` §4** — *"The speed gap, adjudicated
block-by-block: for each Class-A host, decide KEEP-PORTED vs RE-ESTIMATE on the native
comparator already on record + an out-of-band IRF read | no estimation yet — a decision
table with the native/ported IRF pair per host (the per-leg pilot switch machinery from
§1.-232's G24 entry is the instrument) | the table; the principal picks the set to
re-estimate."*

**R1 IS MEASUREMENT. NO SPEED CHANGES ITS LANDED VALUE IN THIS STAGE.** The default path
must end the stage bit-identical to `5039ad8d`. The output is a table the principal reads.

## §1 THE MECHANISM [stated]

Every Class-A host runs its own native fit FIRST and is then overwritten by production's
literal, in one uniform code shape (verified by reading all seven blocks):

```matlab
nat_* = pval('<param>');                       % the block's OWN estimate, this run
set_param_value('<param>', pprod('<prod>'));   % production's literal overwrites it
pac.update.expectation('<pac>');               % h and the GN term RE-MINT at the ported speeds
port_ok = |live - production| < 1e-12;
```

So the native answer already exists inside every pilot run and is thrown away one line
later. The instrument does not estimate anything new: it **declines the overwrite** for one
named host and lets the rest of the pilot run on top of the native fit. Because the
existing `pac.update.expectation` call sits *after* the overwrite, the h-vector and the
growth-neutrality correction re-mint at whatever is live — so a probe is internally
coherent by construction, not by an extra step (§1.-143(5)).

**The named switch:** environment variable `AUSPAC_R1_NATIVE`, a comma-separated list of
host names (or `all`), read by a new shared helper `dd_twin/r1_native.m` that sits beside
`pval.m`/`psat.m`. Unset ⇒ the helper does nothing and returns false. This is the
`AUSPAC_S7G_OFF` machinery (§1.-201/G24) generalised from one block's four tilts to seven
blocks' speed vectors, and it inherits that switch's two rules: the probe prints a banner
into the block report, and a probe run can never be mistaken for a landed one.

## §2 THE SEVEN HOSTS AND THE EXACT NATIVE SET

The rule for membership is mechanical, and it is stated so it can be checked: a parameter
enters the R1-native set **iff the block estimated it natively in the same run AND the
block's port section overwrites it**. Nothing else moves — ported constants that were never
natively fitted (`au_s_tot`, `au_n_ygap_sr`, `au_binv_kacc`, `au_g_g`, `au_lambda_pibar`,
the four-sector VA weights …) keep production's value in every probe.

| host | R1-native set | native | ported | on record |
|---|---|---|---|---|
| `dwelling` | `au_ecm_pac_ih` / `au_ih_pac_L1` / `au_ih_dy` | +0.0693 / +0.2455 / +0.4220 | +0.5397 / +0.2910 / 0 | dwelling report:36-39 |
| `mining` | `au_ecm_pac_mining` / `au_ib_m_pac_L1` / `au_ib_m_pcom_sr` | +0.0135 / +0.2826 / +0.0323 | +0.1269 / +0.0742 / +0.0986 | mining report:19-22 |
| `employment` | `au_ecm_pac_n` / `au_n_pac_L1` / `au_n_dy` | +0.0467 / +0.1589 / +0.3769 | +0.5034 / +0.2391 / 0 | employment report:45-48 |
| `business_inv` | `au_ecm_pac_binv` / `au_ib_nm_pac_L1` / `au_binv_ygap` | +0.0248 / −0.1740 / +0.0458 | +0.0960 / +0.3300 / +1.1835 | business_inv report:28-31 |
| `fiscal` | `au_ecm_pac_g` / `au_g_pac_L1` | −0.0042 / −0.1312 | +0.0500 / +0.8500 | fiscal report:18-19 |
| `financial` | `au_s_rho` | +0.9420 | +0.7750 | financial report:63-64 |
| `policy` | `au_taylor_rho` / `au_taylor_pi_r` / `au_taylor_u_r` | +0.9641 / +0.0436 / −0.0114 | +0.9576 / +0.012724 / −0.027306 | policy report:78-85 |

**Two disclosures about the set, made before the runs, not after.**

1. **The `_dy` legs are IN, and they are a specification difference, not a speed.**
   `au_ih_dy` and `au_n_dy` are RETIRED at zero because production has no GDP-growth host
   leg; the native NLS fits them jointly with `b0`/`b1`. Keeping them at zero while taking
   native `b0`/`b1` would ship *"a hybrid that is neither production's law nor a clean
   native fit"* — `business_inv.m:239`'s own warning. The probe therefore reads **the
   estimator's whole answer**, which is what "RE-ESTIMATE this host" would actually mean,
   and the table will name the two hosts where a leg re-activates.
2. **`financial` moves ONE coefficient.** `au_s_uip` is Class C — calibrated from the
   preserved P64 twin object (`financial.m:539`) unconditionally, before and after the
   probe. So financial's probe answers "what if the FX persistence were AU-fitted",
   nothing more. Stated, not discovered later.

## §3 WHAT R1 CANNOT DO, STATED UP FRONT

**The four PAC hosts have NO standard error on their native speeds.** `pac.estimate.nls`
(Dynare 7.0, `+pac/+estimate/nls.m`) returns point estimates only — no Hessian, no
covariance, no `oo_` entry. Checked, not assumed. Consequence: for `dwelling`, `mining`,
`employment` and `business_inv` the project's own standing doctrine — *"never impose a
stylised fact against a **significant** estimate"* (2026-06-14) — **cannot be evaluated
today**, in either direction. R1 will report that as a precondition on the whole S9
programme rather than quietly ranking hosts as if the ratios were t-statistics.
The three OLS hosts (`policy`, `financial`, `fiscal`) do have standard errors available;
R1 computes and reports them (`fiscal`'s from a stand-alone re-fit in `research/`, so no
block report changes shape).

**A ratio is not a contribution** (trap 22). `au_ecm_pac_n` at 10.78× is not thereby the
most consequential row; the IRF read is what weights it, which is why the table has both.

## §4 PREDICTIONS (desk-written before any probe ran)

- **P1 — DEFAULT INVARIANCE.** With `AUSPAC_R1_NATIVE` unset, the full battery reproduces
  `5039ad8d`: `diff_legs` against the pre-edit snapshot shows **0 value moves, 0 sign
  flips, 0 verdict transitions**; the triple stays 0.0005/0.0072/0.0066 at the digits; the
  sweep reads 13 PASS + A GREEN + W PASS, X = 1 (`beta_ct`), Z = 33; TOTALGAP 99 /
  INSIDE 12. *Band: exact — this is a walled prediction, not a comparison.*
- **P2 — THE SWITCH BITES.** Under `AUSPAC_R1_NATIVE=dwelling`, `dwelling_block_report`
  reads `au_ecm_pac_ih = +0.0693…` (not +0.5397) and `PORT LANDED : false`, and the probe
  banner is present. *This is control C-R1b (§5) and it MUST fire.*
- **P3 — DIRECTION OF THE FIDELITY COST.** The certified side of PARITY 1 *is* production,
  and the ported speeds *are* production's, so a native host should move its own legs
  **away** from the certificate. Prediction: **≥5 of the 7 hosts widen** the relative
  monetary-IRF miss on their own leg. *Band: ≥5/7. A host that lands CLOSER on native is a
  genuine finding and gets its own row of prose, not a footnote.*
- **P4 — FISCAL'S NATIVE FIT IS NOT VIABLE.** `au_ecm_pac_g` native is **−0.0042**: the
  wrong sign for an error-correction term (production's +0.05 pulls `G` toward its target;
  a negative coefficient pushes it away). Prediction: the fiscal probe either aborts, or
  fails a `tot_parking`/`cutover_package` long-run wall, or shows `AU_G` drifting without
  reversion. *Band: at least one of those three. If none occurs, the anti-correcting sign
  is being absorbed elsewhere and THAT is the finding — the twin's government block would
  then be shown not to depend on the sign of its own EC term, which is a defect worth
  more than the estimate.*
- **P5 — SPEEDS DO NOT FLIP TRANSMISSION.** For at least 5 of 7 probes, TIER 1 STRUCTURAL
  (the sign legs + `fx_ok`) still passes: changing an adjustment speed changes size and
  timing, not the direction of a channel. *Band: ≥5/7. Trap 52 applies to the reading —
  a max-|·| peak convention can move a sign leg with no channel flipping, so any TIER 1
  sign move is read off the PATH before it is called a reversal.*
- **P6 — THE SLOW HOSTS COST PHASE, NOT SIGN.** `dwelling`, `mining`, `employment` and
  `business_inv` all fit 4–11× SLOWER natively than production. Prediction: their probe
  peaks move LATER (higher peak quarter) on their own leg in ≥3 of the 4 cases.
  *Band: ≥3/4.*

## §5 CONTROLS

- **C-R1a (must PASS).** Default-path battery ≡ `5039ad8d` on `diff_legs` and the sweep.
  A failure here means the switch is not inert and every probe number is void.
- **C-R1b (must FIRE — the control that must fail under probe).** Under a probe the named
  host's `PORT LANDED` line must read **false** and the live speed must equal the native
  number printed in the same report's NATIVE FIT block to 1e-12. If `PORT LANDED` still
  reads `true` under a probe, the switch did not compile into the run and **every probe in
  this stage is discarded** — the T4 constant-form-control pattern (§1.-235), where the
  control's *failure* is what proves the edit reached the executed code.
- **C-R1c (must PASS).** The probe is confined to its host: in each probe run, the OTHER
  six hosts' `PORT LANDED` lines still read `true`. A leak means the helper's host matching
  is wrong and the cross-host attribution is void.

## §6 KILL CLAUSES

- **K1 — the instrument is not inert.** If C-R1a fails (any value move in `diff_legs` on
  the default path), the switch is reverted **in full**, R1 is recorded BLOCKED-on-
  instrument, and no probe number is published. No repair attempt inside this stage.
- **K2 — the design is producing incoherent parameter sets.** If **3 or more** probes abort
  at COMPILE time (as opposed to failing to solve/simulate), the membership rule in §2 is
  wrong — probing stops, what was learned is recorded, and the table ships with the
  completed rows marked and the rest marked NOT MEASURED. Nothing is re-scoped to force a
  green.
- **K3 — an explicit NON-kill, so the stopping rule is not misapplied.** A *probe* that
  aborts, breaks a wall, or fails to solve is a **RESULT**, not a §B stop. §B's stop
  conditions ("a wall FAIL", "a NEW PF abort") are scoped to the LANDED default state; the
  `beta_ct` probe (§1.-201) is the precedent — it exploded, and the explosion was the
  measurement. The ladder stops only if the DEFAULT path breaks.
- **K4 — no tuning, no re-scoping.** If a native fit looks unusable, R1 records it
  unusable. R1 may not adjust a native estimate, restrict its sample, or substitute a
  different estimator to make a row decidable. That is R2's work and it needs the
  principal's pick first.

## §7 ACCEPTANCE

1. `dd_twin/r1_native.m` exists, is documented, and is inert by default.
2. C-R1a PASS, C-R1b FIRED, C-R1c PASS.
3. A decision table with one row per Class-A host carrying: the native/ported pair and
   ratio; the significance where it exists and an explicit **NO S.E.** where it does not;
   the probe's monetary-IRF read against the ported baseline and against the certificate;
   any wall/abort event; and a **KEEP-PORTED / RE-ESTIMATE / NOT-DECIDABLE-TODAY** verdict
   with its one-line reason.
4. The tree ends the stage on the DEFAULT path, green, with the battery re-run after the
   last probe so nothing probe-shaped is committed.
5. Register entry in the same commit; the morning packet's item 3 struck and replaced by
   the table's pointer.

## §8 WHAT R1 DOES NOT DECIDE

R1 does not pick the re-estimation set — *"the principal picks the set to re-estimate"*
(§4 of the scope memo). Every verdict in the table is a **recommendation with its
evidence**, and the KEEP-PORTED ones are recommendations too: the §1.-136 FULL FIDELITY
FIRST ruling is still the standing stance and R1 has no authority to relax it.

---

## §9 ADDENDUM — THE ADJUDICATION RULE, WRITTEN BEFORE THE PROBES RAN

<!-- Added 2026-08-31 22:15, after the DEFAULT battery R1A's pilot leg returned (its log
     byte-identical to T4A's modulo timestamps) and BEFORE the first probe was launched.
     The rule is fixed here so no verdict can be reverse-engineered from a number. -->

The R1 verdict column needs a rule stated in advance, and the rule has to survive one
structural fact about this exercise: **the certified side of PARITY 1 *is* production**, and
the ported speeds *are* production's. A "closer to certified" criterion therefore returns
KEEP-PORTED for all seven hosts by construction, and a table that says that has measured
nothing. §1.-136 FULL FIDELITY FIRST is also still the standing ruling, and R1 has no
authority to relax it.

So R1 does **not** ask "which hosts should we re-estimate" — the principal picks that. It
asks the question that actually needs measuring: **for which hosts is a re-estimation
decision even AVAILABLE, and what would taking it cost?** Three verdicts, applied
uniformly:

- **KEEP-PORTED (ruled).** The decision is not open: §1.-136 answers it and nothing in
  the native fit is admissible enough to reopen it. The row records the cost of the ruling,
  not an argument against it.
- **RE-ESTIMATE CANDIDATE.** All four of: (a) the native estimate is **admissible on its
  own terms** — right sign for its structural role, |persistence| < 1, no explosive
  implication; (b) the probe **runs** — pilot completes, TIER 1 STRUCTURAL still passes,
  no NEW wall failure; (c) the native configuration **materially moves the twin**, so the
  choice is worth putting to the principal rather than being a rounding difference; and
  (d) the evidence needed to weigh it **exists** — a standard error, or a structural
  argument that does not need one.
- **BLOCKED.** The native fit is inadmissible (wrong sign for its role, explosive), the
  probe breaks, **or** the evidence needed to judge it does not exist today. A BLOCKED row
  names what would unblock it.

⚠ **BLOCKED is expected to be the modal verdict for the four PAC hosts**, on the missing
standard errors alone (§3), and that is a finding about the S9 programme's readiness rather
than about any host. Predicting it here means it cannot later be presented as a discovery.
