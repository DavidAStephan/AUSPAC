# STAGE SPEC LD1: the u-gap drift after a permanent terms-of-trade shock (ladder-analyst, 2026-09-26)

Record: L155A, model 4a329d5e18f9. No build. Returned to the principal before any build.

## Findings
1. **§1.-442 is NOT a standing question.** R63 (§1.-443) answered it; row 11.26 put the wage block on the labour-augmenting basis, landed on
   L95C (§1.-445) and live today (`AU_PROD_LAB`, joint:2985). §1.-635(2)'s routing is stale.
2. **The precedent is §1.-516 (N4.1) and §1.-518 (N4.2).** A permanent demand-composition shock leaves a permanent y-gap, u-gap and rate gap
   because:
   - the Taylor rule has no r*;
   - the long-run Phillips relation pins u = −RW_L/0.0105;
   - the price level is anchored.

   N4.1 took (c), disclose, provisionally; the FEER (N4.2) was built for world demand. **LD1 is the same class on the commodity-trend
   shock.**
3. **Not a PF artefact, and inherited:**
   - R0 `eps_tot_perm` policy rate +0.1708 pp ann @Q200, still rising (three_regime_pin:223);
   - R0 u-gap tail −0.072 pp @Q200 (biphasic_legs.csv:131, ≤ L135A);
   - production's policy rate +0.1436 @Q200 and u-gap lobe ≈ −0.058 pp.
4. **No LR wall covers a permanent ToT shock.** The 15 LR arms never shock AU_PCOM_BAR; unemployment is #NOBAND for eps_tot_perm in the
   class table.
5. **The D0 slow-mode rows do not show this drift.** Every LR3 AU_U_GAP row passes (≤ 0.002 pp); the 32 standing rows are the N2.2k
   capital-return mode on transitory arms.

## §0 The object
- **Measured (MCE, T = 200):** dU −1.02e-2 @Q50 and −6.30e-2 @Q190, growing faster than linearly (u50/u190 = 0.162 < 0.263).
- **Long-run relations:**
  - Taylor at rest: I_GAP = 0.787·PI_GAP − 0.583·U_GAP; no r*; production has the same form (au_pac.mod:2291).
  - Wage curve: u = −RW_L/0.0105.
  - Employment target: N_HAT = Y_GAP − σ·RW_L. The host AU_N_MKT carries level terms in a growth equation (au_n_ygap_sr·YHAT_NM_DEM, and in
    R0 the h-terms on level states), which leave tracking offsets.
  - u identity: U_GAP = 100(1−ū/100)(1−exp(N_LEVEL − 0.5·LFP)).
  - Y_GAP = log YER − YSTAR_L, where YSTAR_L's CES uses AU_K = KB + KH and KB includes mining capital.
  - ⚠ Target-only algebra misses the measured employment response on wdr by about ×4, so the carrier must be MEASURED.
- **ToT entry points:**
  - the trend; PCOM_L;
  - S_BAR (RER −2.14 % permanent);
  - NFA_BAR and INC_OUT;
  - resource revenue → B_G → W_G → TAU_G → household transfers;
  - the mining investment target → IB_M → KB → YSTAR and QNM_CYC → exports (+2.41 % @Q200, still rising).
- **Roots and verdict:** no unit root was found, so [I] the drift converges to a nonzero level. It is a long-run non-neutrality of N4.1's
  class, inherited and unscored.

## §1 Candidates (ranked)
| # | Candidate | Ruling needed? |
|---|---|---|
| **C0** | Tier 0 (§3) | no |
| **C1** | LR5 `eps_tot_perm` REPORT arm (N4.1 idiom; lr_probe.m:135 add after the eps_wdr_perm addA; :591 case list; check_lr_neutrality.py:254 an ld1 disclosure) | none for REPORT; a WALL is the principal's |
| **C2** | Neutral rate responds to a permanent real-income index in AU_IBAR's attractor (u → 0 long run; the rate stays up, so the D3 sign is kept); no production counterpart | yes (R89/E1-pol; F3 u-weight §1.-594; LR4 via N3.4) |
| **C3** | FEER on resource capacity (N4.2 analogue); the RER goes further outside its band | yes |
| **C4** | Employment target back on non-mining demand (undoes N1.13) | yes |
| **C5** | Mining capital out of aggregate YSTAR (MI7, open) | yes |
| **C6** | Accept and disclose (§1.-516(c)) | the principal's (already provisional for N4.1) |

The host's `au_n_ygap_sr` leg is not a candidate (ported and estimated).

## §2 Predictions (Tier 0 classes)
- **P1:** R0 dU(Q200) < 0 with |·| in [0.04, 0.10] pp. Else: PI_GAP carries the rate (the exact Taylor inversion separates them).
- **P2:** CONV-L by Q520. Else: RETURN, or NONSTAT (a defect).
- **P3:** MCE and R0 agree in sign at Q190 within ×2. Else: MCE terminal excess.
- **P4:** carrier not predicted.
- **P5:** production's late u-gap has the same sign within ×2 (INHERITED). Else: TWIN-OWN.

**W3e is NOT predicted.** I10Y is in both the peak (1.768) and the late numerator (0.942).

**D3 hazard:** the eps_tot_perm policy-rate class sign is carried by the drift itself. The R0 lead lobe is −0.0508 @Q13 (R77 rescues MCE and
HY, not R0), so C3, C4 and C5 risk an R0 D3 kill; C2 keeps the rate.

## §3 Tier 0 `ld1_t0_probe.m` (research folder; clean tree; CWD dd_twin/model; one MATLAB)
- **Arms:** R0-520, R0-400, MCE-200, MCE-260, HY-200 (report). res_AU_PCOM_BAR = log 1.10 at Q1; differences only.
- **Outputs:**
  - U, Y_GAP, RW_L, N_HAT, I_GAP, PI_GAP, I_AU at Q13/50/100/190/200/260/400/520;
  - fitted roots;
  - exact decompositions:
    - (a) U from N_LEVEL and LFP;
    - (b) N_LEVEL into the market leg and the sector leaves;
    - (c) the host tracking error, inverted into per-term contributions;
    - (d) N_HAT's legs;
    - (e) dev(log YER) into its components, and dev(YSTAR_L) into ELS and K legs (KB_NM / mining KB / KH);
    - (f) the Taylor legs.
- **Switch table** (R0, in-session M_.params only):
  - S1 au_nlive = 0;
  - S2 the chi_cit/roy resource terms = 0;
  - S3 au_theta_rer_com = 0;
  - S4 au_n_ygap_sr = 0;
  - S5 au_taylor_u_r = 0;
  - S6 au_ibm_cf_load = 0;
  - S7 (scratch clone) IB_M out of AU_KB, only if (e) puts ≥ 50 % of Y_GAP on the K leg.
- **Production comparator:** read the certificate's eps_tot_perm u_gap and i_gap at Q200/Q399, else REGIME=0 on a scratch copy of dynare/.
- **Readings:**
  - CONV-L: |u520 − u400| < 5 % and |u520| ≥ 0.02.
  - RETURN: |u520| < 0.25·max.
  - NONSTAT: root ≥ 1 and |u| growing.
  - CARRIER: ≥ 50 % at Q200 and Q520, or a switch that cuts |dU| by ≥ 70 %; otherwise UNATTRIBUTED(multi).
  - INHERITED: same sign within ×2.
- **Controls:**
  - K0: R0 reproduces the pin (0.1708 / 0.5511 @Q200, impulse 0.1) to 5e-4.
  - K1: MCE reproduces −1.0208e-2 / −6.2966e-2 and IB_NM 4.9477e-2 to 1e-6.
  - K2: R0 wdr reproduces −0.007193 / +0.016676 / +0.007573.
  - K3: decompositions (a)–(f) close to 1e-10, each with a negative control that must break by more than 1e-6.
  - K4: R0-520 equals R0-400 over Q1..400 to 1e-12.
  - K5: a null switch leaves dU unchanged.
- **STOP** on any control failing, on any change to the real dd_twin tree, or on a pilot ABORT.

## §4 Kill clauses (any later build)
- A PF refusal or a D5 wall.
- Check Z growth beyond its standing count.
- A LOST D3 class sign (R77 applied).
- Any control failing.
- Check H breaking an identity the stage does not own.
- Plus BRIEF_COMMON: LR1/LR2 EXACT; never widen a bar.
- The R8 block is in force but inert (its instrument is sealed at §1.-580).

## §5 Decisions for the principal
1. **Framing:** should a permanent ToT shock leave u = 0 in the long run (a new restriction, eventually a wall), or is the inherited closure
   disclosed as for world demand (N4.1)? A ruling. No build before it.
2. **Now, no ruling:** Tier 0 + C1 (a REPORT arm).
3. **After T0:**
   - CONV-L + INHERITED + a demand carrier → C6 (the class-consistent default) or C2 (the only closing option that keeps the rate sign;
     departs from production and from the ruled rule).
   - A YSTAR mining-capital carrier → C5 under MI7.
   - NONSTAT or TWIN-OWN → a defect row first.
4. **W3e:** LD1 cannot promise margin. D1, C1b and C1c stay blocked pending §1.-635(b).
5. **Housekeeping:**
   - employment_block_report.txt:28's stale "on AU_Y_GAP" label (the equation reads YHAT_NM_DEM);
   - §1.-635's §1.-442 pointer marked [superseded] → §1.-443.

**Recommendation:** T0 + C1 now; no fix before T0. [I] prior: CONV-L + INHERITED → C6, with C2 as the only closing option.
