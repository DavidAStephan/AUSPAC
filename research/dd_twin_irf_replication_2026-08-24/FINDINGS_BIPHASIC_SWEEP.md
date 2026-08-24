# FINDINGS — the biphasic lobe sweep (driver `NEXT_SESSION_dd_twin_RATE_LEG.md` §3.1, STEP 1)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: 976c1ede | flags: REGIME=0 | written: 2026-08-25 -->

**Instrument:** `dd_twin/parity/equivalence_battery.m` §3.1 (new, report-only) →
`dd_twin/parity/equivalence_report.txt` §3.1 and `dd_twin/parity/biphasic_legs.csv`.
**Nothing in the model changed.** Nothing in the scoring path changed.

## §0 THE EVIDENCE THAT IT SCORES NOTHING

The equivalence token is **byte-identical** to P67D's:

```
EQUIVALENCE (DIAGNOSTIC): INSIDE 12; NEAR 29; ATTRIBUTED-LEDGER 0; ATTRIBUTED-UNPORTED 75
[ib_nm 7, employment 15, housing 7, pQ 8, wages 2, exports 4, imports 5, fiscal 10, policy 2,
 financial 7, supply 7, consumption-remainder 1]; NULL 18; DEFECT 24
```

That is the whole reason the section is printed *after* the token and writes a *separate* CSV:
`equivalence_legs.csv` is untouched, so Check Z's S1 recomputation is unaffected. **A metric
change is the principal's (driver §0/§7.1); this measures and recommends.**

## §1 WHAT WAS MEASURED

For every one of the **117** non-NULL certified legs, on the same paths the verdicts were read from:

| quantity | definition |
|---|---|
| twin hump / tail | `max(x)@q` and `min(x)@q` of the twin's deviation path |
| ratio | `min(|hump|,|tail|) / max(|hump|,|tail|)` — 1.0 means the two lobes are equal |
| FRAGILE | biphasic **and** ratio ≥ 0.80 (lobes within 20 %) — the argmax is near-degenerate |
| alt lobe | the twin lobe whose sign **matches** the certified reference |
| gain | which **currently-missed** tiers that alternate lobe would satisfy |
| ⭑ CROSS-CANDIDATE | FRAGILE **and** the alternate lobe recovers tier 1 or tier 2 |

Biphasic requires the *smaller* lobe to clear the harness's own negligibility floor (`NEGL = 1e-2`),
so a 1e-9 excursion of the other sign is not counted as a lobe.

## §2 THE RESULT — §1.-165(4) IS CONFIRMED, NOT REFUTED

```
SWEPT 117 legs
  twin path BIPHASIC                                    : 72
  twin path FRAGILE (lobes within 20 %)                 : 8
  ⭑ CROSS-CANDIDATE (fragile AND recovers T1/T2)        : 6   (3 of them scored DEFECTs)
  ⚠ AT RISK (tier 1 passes today, lobes within 20 %)    : 2
  ⭑ TIER-1 MISSES CARRYING AN UNREPORTED CERT-SIGNED LOBE : 12  (8 of them scored DEFECTs)
  certified path biphasic / fragile                     : 73 / 11
```

**`eps_c` was not the only affected leg.** §1.-165(4) recorded that as `[assumed-absent]` and said
so; it is now `[stated]`. **Nearly two thirds of all certified legs are biphasic in the twin** — and
so are 73 of them in *production*, which is the more important half of that number: the shape is not
a twin artefact, it is what these paths look like.

## §3 ⭑ P67C's FOUR "WRONG-SIGNED LEGS", RE-READ — ⚠ AND §3a CORRECTS THIS SECTION

§1.-163(6) reported, as the price of P67C's sign fixes, **four legs flipped to the wrong sign**.
As first published this section claimed **two** of the four were lobe crossings. **§3a corrects that
to ONE**, on the T1b measurement that came after it. The table is left as written and the correction
is below it, per the project's own convention:

| leg | certified | reported (max\|·\|) | the twin's CERT-SIGNED lobe | verdict on §1.-163(6)'s reading |
|---|---|---|---|---|
| `eps_s` / business investment | **−2.1201 @Q6** | +1.9574 @Q20 | **−1.3203 @Q5** — right sign, **phase within 1 quarter**, 62 % of magnitude | ⛔ **CORRECTED.** Not an inversion. A magnitude miss with a larger late lobe. |
| `eps_wdr` / business investment | **+0.1454 @Q41** | −0.2901 @Q33 | **+0.1174 @Q7** — right sign, **81 % of magnitude**, 34 quarters early | ⚠ **THIS ROW IS ITSELF CORRECTED BELOW — see §3a. T1b says INVERTED.** |
| `eps_pibar_au` / exports | +0.5423 @Q17 | −0.0355 @Q6 | +0.0114 @Q70 — **2.1 %** of certified | ✅ **STANDS.** The response is effectively zero, as recorded. |
| `eps_pibar_au` / RER | +0.9186 @Q16 | −0.0379 @Q28 | +0.0163 @Q67 — **1.8 %** of certified | ✅ **STANDS.** Effectively zero, as recorded. |

### §3a ⚠ CORRECTION TO THIS SECTION, MADE BY THE T1b MEASUREMENT THAT FOLLOWED IT (§1.-167)

The `eps_wdr` row above reasoned from the *existence* of a right-signed lobe at Q7 and called the
leg "a phase defect, not an inversion". **T1b — the twin's value AT PRODUCTION'S OWN PEAK QUARTER —
refutes that**: at Q41 the twin is **−0.27211** against a certified **+0.14544**. It is
**INVERTED where production peaks**. The correct reading is narrower than the one first published
here: the twin has an early right-signed hump at Q7 and has already crossed to the wrong sign by
the quarter production peaks, so it is a **shape** defect that *is* a sign defect at the quarter
that matters. ⭑ **So ONE of the four is corrected, not two: `eps_s`/IB is a genuine LOBE-ORDER (twin −1.28363 at
production's Q6 against a certified −2.12014). The other three — `eps_wdr`/IB, `eps_pibar_au`/exports
and /RER — leave §1.-163(6)'s reading standing.**

⭑ **This is the exact failure the T1b label exists to prevent, committed inside the memo that
introduced the sweep** — reasoning from "a cert-signed lobe exists somewhere" instead of asking the
continuous question. Recorded rather than quietly edited.

The split matters: STEP 3 was scoped as *"the four wrong-signed legs
P67C exposed … the candidate common object is `rb3a_probe`'s standing 'the 10y RISES on a
tightening : false'"*. On this measurement **there is no common object, because there is no common
defect** — ONE is a magnitude miss on a correctly-signed response (`eps_s`/IB, 62 % of certified at
production's own quarter), one is inverted by the quarter production peaks (`eps_wdr`/IB), and two are
near-zero responses. STEP 3 is re-scoped in §6.

## §4 THE THREE SCORED DEFECTs WHOSE TIER-1 MISS IS A LOBE CROSSING

| leg | certified | reported | alt lobe | lobes within | recovers |
|---|---|---|---|---|---|
| `eps_c` / business investment | +0.6150 @Q3 | −0.8139 @Q15 | **+0.7920 @Q3** (1.29× hot) | 2.7 % | tiers 1 **and** 2 |
| `eps_s` / consumption | −0.2954 @Q6 | +0.5548 @Q30 | **−0.4638 @Q7** (1.57× hot) | 16.4 % | tiers 1 **and** 2 |
| `eps_s` / dwelling investment | −1.1684 @Q4 | +0.1687 @Q18 | **−0.1649 @Q3** (0.14× — 7× short) | 2.2 % | tiers 1 **and** 2 |

⚠ **THIS DOES NOT MAKE THEM PASS, AND THE THIRD ROW IS WHY.** `eps_s`/dwelling recovers sign and
phase and is still **seven times too small**. What the sweep buys is that the defect is correctly
*named*: it is a magnitude defect, not an inversion, and a port aimed at "why does the twin's
dwelling investment RISE on an appreciation" would be aimed at nothing.

⭑ **A PINNED ADJUDICATION IS MEASURABLY WRONG IN ITS STATED REASON.** `equivalence_pin.txt` carries
`eps_s | dwelling_investment_pct | OPEN | housing: production's ih falls on an appreciation through
house-price/uc legs (a_ih_ph, a_ih_pnew); the twin's IH rises on its GDP-growth accelerator`. **The
twin's IH does not rise on an appreciation — it falls, at Q3, one quarter before production's
trough.** The verdict (OPEN) is unchanged and correct; the *reason* is corrected in place.

The other three cross-candidates are all `cpi_inflation_qtr_pp` on legs where the **certified peak
is 0.001–0.007**, i.e. below the 1e-2 negligibility floor. They are already `CERT-NEGLIGIBLE ⛔
ESCALATED`, they change no scored tier, and the escalation flag they carry is the honest reading.
Reported for completeness, claimed as nothing.

## §5 ⚠ THE FORWARD-LOOKING HALF — TWO LEGS ARE ONE STEP AWAY FROM A SPURIOUS FLIP

| leg | hump | tail | within | current verdict |
|---|---|---|---|---|
| `eps_s` / CPI inflation | +0.16695 @Q2 | −0.17132 @Q13 | **2.6 %** | ATTRIBUTED(unported:pQ) |
| `eps_g` / imports | +0.75979 @Q6 | −0.78818 @Q19 | **3.6 %** | DEFECT |

Tier 1 passes on both **today**. A step that deepens either lobe by a few per cent will make the
table report a **sign flip that did not happen** — which is exactly what P67D did to `eps_c`, and
what cost §1.-164(3) a published misdiagnosis. **Check these two first when a future step appears to
break a sign.**

## §6 RECOMMENDATION AND RE-SCOPING

**(1) The metric change is NOT taken** (driver §0/§7.1 — it is the principal's). What is taken is
the *reporting*: the §3.1 table is now part of `equivalence_report.txt` and regenerates at every
step, so a lobe crossing is visible as one without anyone re-deriving it. **The stronger form** —
score the cert-signed lobe on tiers 1–2 whenever the path is FRAGILE — would change what the harness
scores on and is **recommended to the principal, not taken**. On today's numbers it would move 3
DEFECTs to tier-3-only misses.

**(2) STEP 3 is re-scoped by measurement.** It was *"the four wrong-signed legs, common object =
the 10y's sign on a tightening"*. That framing is dead:
- `eps_s`/IB is **not a sign defect**: at production's own peak quarter the twin is −1.28363
  against −2.12014, a 39 %-short magnitude. ⚠ `eps_wdr`/IB **is** one — T1b −0.27211 at Q41 against
  a certified +0.14544 (§3a).
- `eps_pibar_au`/exports and /RER **are** near-zero responses — but the twin's `AU_X_O` carries
  world demand alone and `AU_S_GAP` carries one driver, both already `UP-` rows. They are *absent
  channels*, not *wrong-signed* ones.
- ⭑ **The `rb3a_probe` "the 10y RISES on a tightening : false" line is not evidenced by any of the
  four.** It may still be true; it is no longer supported by this cluster and must be re-derived
  from its own measurement before any step rests on it.

**(3) Stated limit.** This reads the **sign structure** of a path, not its shape. Two paths with the
same two lobes can differ everywhere between them, and a leg that is not fragile can still be wrong.
It removes one specific false reading; it certifies nothing.
