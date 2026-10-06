# DECISION RULE P53 — P52's K3 fired: the HOST's wage-bill leg (production's `alpha_c_wb`) completes the income port

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P52 compile): cd70193543b3 | repo-head: 0f27270f | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE THE CORRECTING EDIT.** Successor to `DECISION_RULE_P52.md` (not edited);
findings `FINDINGS_P52.md` §2 derive the correction from the compiled model. This is the stage's
SECOND approach; a second K3 → **S-4**, a ruling.

## §0 THE OBJECT

Production's host (`au_pac.mod:2134`): `… + alpha_c_wb*((pi_w(-1)-pi_c(-1))/100 + diff(ln_n_level(-1))
+ (w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))) + …`, `alpha_c_wb = 0.18` (READ). Real wage growth plus
employment growth (plus transfers, which the twin does not carry — dropped, disclosed) = real
wage-bill growth, LAGGED. In the twin `AU_HH_DIR = AU_W·AU_N/AU_PQ` (identities), so the wage-bill
object is `diff(log(AU_HH_DIR(-1)))`. Production's terms are GAP-class (SS 0: `ln_n_level` is a
composite gap; `pi_w − pi_c` sits at trend productivity, absorbed by the gap model's constants); the
twin-consistent MEAN-ZERO construction (the P50 doctrine for `AU_PIW_GAP`) nets trend labour-income
growth, which under the twin's own definitions is `diff(AU_YSTAR_L)` (= trend productivity `PROD_TR`
+ trend employment `NSTAR_L`):

```
AU_CONSUMPTION_PAC: … + alpha_c_wb*(diff(log(AU_HH_DIR(-1))) - diff(AU_YSTAR_L(-1))) + …
```
`consumption.m` prints the dbase mean of the netted object (must be ≈ 0; the raw object's mean is
printed beside it) and asserts `b_HtM = b_HtM_tr = b_HtM_pr = 0` in production (the HtM level legs
are compiled zeros — nothing else in the host is owed).

## §1 PREDICTIONS

- **P53-A.** The mint (`h_pac_consumption_*`, growth-neutrality terms, `au_c_tw_*`) is BYTE-IDENTICAL
  to P52's: a host regressor is invisible to the companion and the target.
- **P53-B (acceptance).** `eps_s`/C and `eps_wdr`/C signs RESTORE (labour income falls on an
  appreciation, rises on a world-demand boom) and those two DEFECT lines do not reappear; `eps_g`/C
  stays retired. `eps_pibar_au`/C and the two knock-ons (`eps_pibar_au`/M, `eps_wdr`/IH) are NOT
  predicted. **K3 as in P52**: any unported count above its P51 pin, or any DEFECT not on the P51
  pin, kills.
- **P53-C.** Every wall holds; T4 (restated) holds — the leg is mean-zero and the EC removes its
  transitional level wedge; T5b unaffected (the leg is lagged).
- **P53-D ⭑ (unknown).** Monetary consumption magnitude rises from 82 % (the leg is negative on a
  tightening); the phase (Q10 = Q10 at P52) is not predicted to survive.
- **P53-E.** Tokens as P52-E; twin dims 133/83/50/48/**267** (`alpha_c_wb`; `AU_HH_DIR` returns to the
  unit's varexo, endo in the joint via identities — no exo change).

## §2 KILL CLAUSES — as P52 §2, plus

- **K6.** The netted object's dbase mean exceeds 1e-3 in absolute value → the mean-zero construction
  is wrong; stop.

## §3 SEAL — the P52 protocol again (second cycle this session).
