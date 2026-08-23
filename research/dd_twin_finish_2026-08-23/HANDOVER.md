# HANDOVER — the dd/PF twin becomes authoritative; the ll model becomes the certified reference vintage

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Driver §4 STAGE 6.** Rule `DECISION_RULE_P38.md` (pre-registered, not edited). Gate verified
item by item before anything was sealed: Stage 1 **DONE** (§1.-125) · Stage 2 **PARTIAL/DISCLOSED**
(§1.-126) · Stage 3 **DONE** (§1.-127) · Stage 4 **DONE-DISCLOSED** (§1.-128) · Stage 5 **DONE**
(§1.-129).

⛔ **WHAT THIS IS NOT.** Production is **not deleted, disabled or edited**. Not one line of
`au_pac.mod`, one production script or one production gate was touched. **"Handing over the role"
is a recorded change of authority, not a removal**, and the ll model must remain runnable —
that is what the parity record is anchored to.

⛔ **NOTHING IS COMMITTED.** The tree is left dirty and reported. The freeze tool's docstring asks
for the seal and the handover entry to land *in the same commit*; **that commit is the
principal's to make.**

---

## §1 ITEM 1 — THE FROZEN PARITY RECORD IS **SEALED**

`python3 dd_twin/aux/freeze_parity_record.py --seal` → `SEALED 11 report(s)`.

* **`SEALED: no` → `SEALED: yes`.** After this, drift against the live reports is a **FAILURE**.
* ⭑ **ALL ELEVEN SHA-256s ARE UNCHANGED** from the pre-seal manifest (`MANIFEST_preseal.txt`,
  preserved as evidence). **Nothing moved.** This session touched no battery report and no model
  source — the eleven reports are timestamped **09:22–09:56**, before the session began, and every
  token was re-read verbatim at each of the five stages. So `--seal` sealed; it did not silently
  refresh.
* **Sealed manifest sha256:** `25b9311096b3a2080909ed378300283aa9b5496203feaa15cbae1a92462ea6ab`
* **Twin model hashed into the manifest:**
  `adb63fb59b9acbe613036be0a99e5e4f2fc06abcda858cde5f8632c912b9a097`

⭑⭑ **THE SEAL IS LIVE, NOT INERT — AND THAT WAS MEASURED, NOT READ.** Rule P38's **P-3** was
pre-registered as *genuinely open*: the tool writes the flag, but whether **Check W** reads it and
changes its verdict was unverified. Demonstrated: with the record sealed and **one line** appended
to a live report, Check W prints `⛔ DRIFT (the record is SEALED — this is a FAILURE)` and
**exits 1**. The report was then restored **byte-for-byte** (sha256 identical before and after) and
Check W returned to **PASS**. *A control that does not visibly fail proves nothing* (§1.-56).

## §2 ITEM 2 — THE POST-CUTOVER GATE LIST

Adopted verbatim from the scoping doc's §6 tail, *"written now so the certificate loss is a
documented trade, not an erosion"*:

1. **the frozen parity record** — evidence, **never re-run**;
2. **backward-R0 stability** — `max|eig| ≤ 1` + reversion (replaces BK for R0, which needs none);
3. **PF gates** — zero-path exact, horizon walls, jumper reversion, permanent-shock parking;
4. **`fx_ok`** sign leg in all regime-analogues;
5. **SANE magnitude + nominal walls**;
6. **the GN identity** — carried as **companion-independence**, LEG 5 of each Step-5 mint, six
   blocks each with a control (§1.-127 §1);
7. **unit-class bridge visibility**;
8. **the twin's own structural guards** — **T** (claims), **U** (IRF numbers), **V** (provenance),
   **W** (the sealed record), **X** (autonomous components, dead names, perceived-state completion,
   zero-loaded parameters, the EC-target suffix bijection).

**RETIRED WITH THE MIGRATION**, each a written claim about what stops existing:

* **Tier-3 LEG A** — the h-vector **splice**. `pac.update.expectation` runs at **build time** inside
  each block, so the splice it guards **no longer exists**.
* **The frozen-literal drift class** (Check D / hook Check K, Tier-3 LEG B/C) — **the paste stops
  existing**. The twin has no `pv_*` literal block and no duplicated PV discount factors.
* **Check N (satellite fidelity)** — **the satellite file stops existing**. `find dd_twin -name
  "aux_*.mod"` returns **0**; each block declares its companion inside its own `.mod` as a
  `var_model`, minted in the same session that estimates it, so there is no second artefact to
  drift and no interval in which one could. ⭑ **Falsifier named**: if `dd_twin/**/aux_*.mod` is ever
  non-empty, or any block moves `pac.update.expectation` out of its build script, this retirement is
  **void** and Check N must be ported.
* **`assert_ss_resid` / `levels_ss`** — **the steady-state object stops existing**; §1.-80 measured
  that PF solves the twin *without* one.
* **`check_moments` / `check_nl` / `check_nl_fwd`** — **the stochastic-solution object stops
  existing**; moment-matching was separately ruled out for this project.

Full adjudication of ~30 production guards: `GUARD_PARITY_LEDGER.md`.

## §3 ITEM 3 — THE ACCEPTED LOSSES, in the words the register already carries

**LOSS 1 — the R1/R2 BK uniqueness certificate (§1.-68).**
> *"PF certifies **existence only**, anchored by the parity record to the last certified ll vintage.
> A per-regime record in production's sense (R0/R1/R2) does not exist here and is not owed —
> §1.-68 accepted that trade."*

**LOSS 2 — no blocking magnitude test (§1.-120).**
> *"By the 2026-08-18 ruling's own test — 'does a gate script compute a pass/fail flag from it?' —
> magnitude stops being a wall. **THE TWIN SHIPS WITH NO BLOCKING TEST THAT ITS RESPONSES ARE THE
> RIGHT SIZE.** That is a real weakening and the register carries it in those words."*

⛔⛔ **LOSS 3 — SUPERSEDED AT §1.-131, ONE PASS AFTER IT WAS WRITTEN. IT IS LEFT IN PLACE, STRUCK,
RATHER THAN DELETED**, because a handover that quietly loses a loss it once declared is worse than
one that shows the correction. **All four gaps were closed**: CHECK Y built, the C21 fragility
register and its C18 fan built from one sweep, and Tier-3 LEG D **retired on measurement**
(`kappa_w` has **0** occurrences in the twin). Guard tally **12a/7b/9c/4d → 15a/7b/10c/0d**.
**There are TWO accepted losses, not three.** The struck text, as written at §1.-130:

> ~~LOSS 3 — AND IT IS NEW AT §1.-126, SO IT IS NAMED HERE RATHER THAN INHERITED.~~
> *"**The twin's guard set is thinner than production's by four sized items.** ~30 production guards
> were adjudicated — 12 with a running analogue, 7 re-pointed, 9 retired with a written 'what stops
> existing' — and four carry **no analogue**: a twin `check_length_alignment` (~0.5d), a twin
> Tier-3 LEG D (~0.5d), a twin C21 fragility register (~1–2d), and a twin `irf_uncertainty_bands`
> (~1d). **This is not guard parity and must not be described as such.**"*

## §4 ITEM 4 — THE ARCHIVED CERTIFIED REFERENCE VINTAGE

The **ll model** is archived **in place and runnable** — archiving here means *named and hashed*,
not copied or frozen, because the reference vintage must stay executable.

| artefact | identity |
|---|---|
| `dynare/au_pac.mod` | **`git hash-object` = `81152876c356c591092d579de017fe671ace2b20`** |
| " | `sha256 = 0b50462e8e8a57cec9b8a136499dfa7de1522a06c9e3f97bec15bd3af8c43858` |
| `dynare/aux/model_object.json` | `sha256 = 50faae15d518ea26cf910f796cf05cacef59070d8813db831f5c3d048daa6fd4` |
| `dynare/pins/CURRENT_IRF_PINS.txt` | `sha256 = fd4e17334236b6237a1901e1e32bf64e9e2022951f3f58d9574435c2e1d51f1f` |
| build flags | `REGIME=0 COMFX=0 OPS=0` · 430 endo / 92 exo / 735 param |

⚠⚠ **THE ALGORITHM IS NAMED ON PURPOSE, AND RULE P38's P-4 IS THE REASON.** P-4 predicted the
archived vintage's hash would equal the `model-sha1` this whole chain has stamped. It **does** — but
`model-sha1` is **`git hash-object`** (which prefixes `blob <len>\0` before hashing), **not** plain
`sha1`: `shasum -a 1 dynare/au_pac.mod` returns `f423ec4d9d493a9cf2ab89472f5a9e8247c0d5b4`, a
different string. **A hash written into a permanent archive record without its algorithm named is a
hash a future reader will recompute, mismatch, and read as corruption.** P-4 was right about the
file and wrong about the function, and the correction is recorded here rather than glossed.

**The twin, for symmetry:** `dd_twin/model/consumption_joint.mod` — `git hash-object =
e74c964f62c3629075c33495c22dc31ad03df6b0`, `sha256 =
adb63fb59b9acbe613036be0a99e5e4f2fc06abcda858cde5f8632c912b9a097`; 129 endo / 49 aux / 47 exo /
240 param.

## §5 ITEM 5 — WHAT THE TWIN IS NOW AUTHORITATIVE FOR

**Authoritative:** the dd-form structure and its six PAC blocks; the perfect-foresight solution and
every PF exhibit; the parity record as **evidence**; the twin's own estimates, provenance-tagged
(49 ESTIMATED / 29 IMPOSED / 20 PORTED / 142 MINTED, 0 UNTAGGED).

**NOT authoritative, and this list matters more in six months than the one above:**

* **Response magnitudes.** No blocking test. 15 of 15 legs outside their bands, attributed to
  measured-permanent absent belief content.
* **Response phase.** **RED on all four legs**, measured and attributed (§1.-125); two legs are
  reachable by a re-estimation nobody has done (**S-3**), two are not reachable at any speed.
* **Regime uniqueness.** Existence only. No R1/R2 certificate.
* **Anything the four OPEN guard gaps would have caught** — fragility to parameter perturbation
  above all.

**EVERY DISCLOSED DEBT**, with its shipping words, is in `DEBT_LEDGER.md`: 26 entries — **PAID 1 ·
DISCLOSED 15 · S-3 3 · RULED 3 · OPEN 4**. ⚠ **Nothing was paid by the sessions that wrote that
ledger**; stages 1–5 measured and disclosed, and the single PAID entry closed at §1.-117, before
this driver began.

⭑⭑⭑ **D1 SHIPS DISCLOSED AND DOES NOT BLOCK CUTOVER**, in the words driver §1(7) requires:
> *"The twin's NAIRU is gap-identified and therefore circular: potential output is defined off a gap
> that is itself measured against potential (§1.-76). **This is production's defect, not the
> port's** — the twin reproduces it faithfully. It is a dated, disclosed limitation of **both**
> models. **A reader must not conclude from the port being finished that the NAIRU question is
> settled; it is not, in either model.**"*

## §6 ⚠ WHAT A READER MUST NOT CONCLUDE FROM THE PORT BEING FINISHED

1. **Not that the NAIRU is settled** (D1) — it is circular in both models.
2. **Not that the twin's responses are the right size** — nothing tests that.
3. **Not that phase matches** — it is red on all four legs and two of them are unreachable.
4. **Not that the nominal level is anchored** — D3 is a **near**-unit-root, half-life ~66–74
   quarters, and `W3e` is red because of it.
5. **Not that the guard set matches production's** — it is thinner by four sized items.
6. **Not that `AU_PIW_GAP` works** — it is a live-weighted, permanently-inert target component and
   **Check X reports it OPEN on every run**.
7. **Not that the RDP describes the twin** — it still describes production. **STAGE 7.**
