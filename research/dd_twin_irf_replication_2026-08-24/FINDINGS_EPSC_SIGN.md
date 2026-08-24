# FINDINGS — the `eps_c` "SIGN FLIP" is a **PEAK-SELECTION ARTEFACT**, and §1.-164 is corrected

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e (P67D) | repo-head: 03ec7b67 (tree DIRTY) | written: 2026-08-25 -->

Probe `dd_twin/probes/epsc_sign_probe.m` (predictions pre-registered **in the script header**),
report `p67d_step/epsc_sign_probe_report.txt`. Nothing in the model changed; every override restored
(`max |d| = 0.000e+00`). **This was "probe before rule", and the probe refuted my own framing.**

## §1 THE MEASUREMENT

```
leg                                    hump(max+) tail(min-)   reported pk WHICH LOBE
L1 SHIPPED (P67D, fisher = 1-ar)         +0.12774   -0.13365  -0.13365 @Q15  TAIL (-)
L2 fisher = 1.0  (the P67C value)        +0.12704   -0.12375  +0.12704 @Q3   HUMP (+)
L3 fisher = 0    (no anchor leg)         +0.13003   -0.16968  -0.16968 @Q17  TAIL (-)
L4 au_rkb_i10y = 0 (no rate leg)         +0.12759   -0.04428  +0.12759 @Q3   HUMP (+)
L5 sigma_nm_w = 0 (off the TARGET only)  +0.12898   -0.09268  +0.12898 @Q3   HUMP (+)
L6 au_binv_ygap = 0 (accelerator off)    +0.00951   -0.07334  -0.07334 @Q19  TAIL (-)
```

## §2 ⭑⭑⭑ THE HEADLINE — NOTHING INVERTED

The twin's `eps_c` business-investment path is **BIPHASIC**: an early **positive hump** and a late
**negative tail**. The certificate metric reports the **max-|·| quarter**. P67D deepened the tail by
**8%** (−0.1238 → −0.1337) while leaving the hump unchanged (+0.1270 → +0.1277) — and since hump and
tail sit within **4.4%** of each other, that was enough for the **argmax to cross lobes**.

⛔ **So `eps_c / business_investment_pct  +0.7880 → −0.8139` in the equivalence table is NOT a sign
inversion.** Both lobes survive in both models with the same shape; only the ORDERING of their
magnitudes changed. **`FINDINGS_P67D.md` §2 and register §1.-164(3) call this a structural
regression and a new "TIER-1 structural miss". That characterisation is WRONG and is corrected
here** — P67D's TIER-1 count of 12 vs P67C's 11 does not represent a structural difference on this leg.

⚠ **Stated honestly:** `max|L1−L2|` over 60 quarters is **0.0150 = 11.8% of the L2 peak**. The claim
is **not** "the models are identical" — it is the narrower one the columns show above.

## §3 THE CLEAN DECOMPOSITION — hump = accelerator, tail = user cost (mostly its RATE leg)

- **L6** kills the accelerator → the hump collapses **+0.128 → +0.0095**. The hump is the accelerator.
- **L4** kills the rate leg's entry into `AU_RKB_GAP` → the tail collapses **−0.134 → −0.044**
  (**67% of it**). The tail is the user cost, and the rate leg carries two thirds of it.
- ⚠ **L5 is NOT "user cost off"** — zeroing `sigma_nm_w` disconnects the target only; `AU_RKB_GAP`
  still reaches the host through `AU_Q_GAP`'s `au_theta_kq` leg. That is why L5 (−0.093) sits
  between L4 (−0.044) and L1 (−0.134). **The probe's leg label was corrected mid-pass** rather than
  left to be misread later.

## §4 THE REAL, PRE-EXISTING DEFECT THIS EXPOSES

Production's certificate for this leg is **+0.6150 @Q3 — a POSITIVE peak**, so **production's own
tail is shallower than its hump**. The twin's tail is deeper than its hump. **That difference is
real, it is pre-existing, and P67D did not create it — it only tipped the argmax across it.**
Since L4 shows the rate leg carries two thirds of the tail, this is **direct measured support for
P67E**: `au_rkb_i10y`'s long-run gain is `0.7209/(1−0.2328) = 0.940` against production's WACC
long-rate weight `w_COE(1−ω_coe)+w_LB(1−ω_lb)+w_BBB(1−ω_bbb) = 0.74936` — **1.25× hot**.

## §5 ⚠ A HARNESS LIMITATION WORTH NAMING — this cannot be the only leg

**The equivalence/shock harness reports the max-|·| quarter, so on ANY biphasic leg it can report a
"sign flip" or a large phase jump when the path barely moved.** Nothing in the harness distinguishes
*the response inverted* from *the reported extremum switched lobes* — and those are completely
different findings. This is the same family as Check J's named blind spot: **a metric that is
correct on its own terms but does not measure the thing its label implies.**

⭑ **RECOMMENDED (not taken here — it is a wall/metric change, and metric changes are the
principal's):** the harness should report, beside each leg, whether the path is biphasic and how
close the two lobes are, so a lobe crossing is **visible as a lobe crossing**. Cheap, no wall moves,
and it would retro-explain phase misses too. **`eps_c` is unlikely to be the only affected leg and
no sweep has been run** `[assumed-absent]`.

## §6 WHAT I GOT WRONG, AND WHERE

1. **`FINDINGS_P67D.md` §2 / register §1.-164(3)** — called this a structural regression. **Wrong**;
   corrected by §2 above. The hypothesis recorded there (opposite-signed terms) is *true* (P1 holds)
   but it was the wrong explanation of the *reported* flip.
2. **The probe's own P3 was FALSE as I stated it.** I predicted `max|net|/max|anchor| < 1` and
   `max|net|/max|rate| < 1` — "the two terms largely cancel". Measured **1.6026** and **0.6384**.
   The rate term **dominates** and the anchor term **trims** it; it is not balanced cancellation.
   The probe now prints that correction rather than a gloss its own numbers contradict.
3. **Pass 1 of the probe declared `PASS` on P1∧P2 without gating on P3**, and printed a parenthetical
   ("both well below 1") the numbers refuted. ⭑ **A probe that can print a claim its own table
   contradicts is the "green token set is not evidence" failure inside the instrument itself.**
   Fixed: P3 is now computed, tested, and its failure printed in full.
