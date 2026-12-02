<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# D20: the provenance-table classifier, fixed (comment 10)

File: `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_provenance_table.py`. Line numbers below
are the edited file's. Nothing tracked was regenerated: `evidence/db2/provenance.tsv` and `auspac/aux/provenance_table_pin.txt` have
the same md5 before and after (150a344b..., 9226c74a...) [stated]. Claim marks: [stated] = seen in code or a run; [inferred] = my reading.

## What changed

1. **The vintage diff is a flag, not a class (defect 1).** The old line 71 rule (`dd == 'yes'` -> ESTIMATED-AU) is deleted. The
   `data_dependent` column is kept under its old name, because `make_dd_model_description.py:109` reads it. It is now documented as
   "changed since L166A" (docstring :48, TSV header :242, summary line "changed since L166A 271 (a vintage flag, not a class)") [stated].
2. **Tag reading (defect 2).** `TAG` (:69) captures any text after the value. The first upper-case provenance word anywhere in it
   decides (`WORD` :71; `word_class` :96): RE-DERIVED, ESTIMATED, CALIBRATED, HELD, BGP*, LADDER ROW, IMPOSED, DERIVED. A lower-case
   `derived` counts only when it opens the text. A text that opens with its t (`(t 16.57)`) counts as an adopted estimate. Every value
   line is read (:157-164). Lines whose printed value equals the live value are preferred, and among them the strongest class wins
   (`BPRI` :94; :188-198). The old rule let ANY ESTIMATED line win; the new one keeps that and stops a later
   `<- production x` reprint from hiding it [stated].
3. **New sources (defect 3).** `read_joint` (:112) reads the joint's inline comment on each parameter assignment, using only the text
   before `[superseded]`. An expression assignment is derived: an alias (`au_fr_rho = au_s_rho`) takes its target's class, and an
   expression that reads an estimate is DERIVED-FROM-ESTIMATE (pass 2, :223). `read_vpin` (:120) reads Check V's
   `auspac/aux/provenance_pin.txt`. It comes after the name sets, the joint and the block reports, and before every PORTED or value
   fallback (:199). A PORTED verdict whose value no longer equals the reference is skipped as stale (:204) [stated].
4. **New classes (defect 4).** RESTRICTION is a theory restriction at exactly 0 or +/-1. It is assigned when the parameter is tagged
   IMPOSED there, or when it is 0/+-1 with a ruling or row cited and nothing marks it as a switch (:214-217). A `*_on` name always
   stays a switch (:221). DERIVED-FROM-ESTIMATE covers RE-DERIVED tags, DERIVED tags whose text says "from an estimate", and
   expressions that read an estimate. **MINTED is kept as its own class**, not folded into DERIVED-FROM-ESTIMATE: the paper,
   `make_dd_model_description.py:86-90` and `make_model_glance.py:74` count it separately. Merging it is a one-line change if
   wanted [stated].
5. **PORTED is honest (verifier point 5).** A `production <name>` tag alone no longer makes a row PORTED. A report that names a
   reference parameter (`<- b1_ib`, `<- production kappa_lev_BBB`) makes it PORTED only when the value equals that reference value
   (:209-213). The six false "reference value match" rows now fall through to their real class [stated].
6. **Hand adjudications for header-only provenance.** Some reports state provenance only in a section header or a note.
   Headers are not read mechanically, because their scope is ambiguous: financial report :257 prints `au_rkb_ar_L1` under
   "estimated (dyn_ols):" and :260 under "IMPOSED (calibrated ...)". So these parameters are added to the name sets, each with its
   source line cited at :82-85 [stated]:
   - EST: `au_ecm_pac_ih`, `au_lambda_ph`, `au_rho_ph`, `au_ecm_pac_x`, `au_x_pac_L1`, `rho_tau_PAYG`.
   - CALIB: `au_ecm_pac_binv`, `au_alpha_ph_r`, `au_alpha_ph_hd`, `au_rkb_ar_L1`, `au_kappa_ph`, `au_kappa_debt`, `au_kappa_fw`,
     `au_c_w`.
   - DERIVED: `au_rkb_fisher`, `au_pq_rer`, `au_ces_gamma_l`, `au_theta_nfa`, `au_mnio_xnr`.
   - RESTRICT (new set): `au_s_pi`, `au_x_fx`, `au_rho_wlth`, `au_kappa_ihq`, `au_alpha_fw_i`.
7. **Safe arguments (the PV-TAB hazard).** `parse_args` (:129) recognises these forms:
   - `--out DIR`: writes the TSV into DIR only.
   - `--check [--out DIR]`: never writes the pin. Without `--out` it still writes the tracked TSV, which is the guard's historical
     side effect.
   - `--regenerate [--write-pin]`: writes the tracked TSV. The pin is written only with `--write-pin`, and only if UNCLASSIFIED does
     not grow (:255). Tested on a scratch copy: pin 30 was refused (exit 1) and pin 42 was rewritten to 35.
   - `--help`: prints the docstring.

   No argument, an unknown argument or a bad combination exits 2 and writes nothing [stated].

## Before / after (scratch runs, `--check --out <scratchpad>`, model 547db798bba7, 880 parameters) [stated]

| class | before | after |
|---|---|---|
| ESTIMATED-AU | 95 | 70 |
| DERIVED-FROM-ESTIMATE | - | 2 |
| PORTED | 217 | 232 |
| PORTED-BY-VALUE (unverified) | 62 | 36 |
| CALIBRATED | 72 | 72 |
| RESTRICTION | - | 30 |
| LAUNCH/NORMALISATION | 81 | 98 |
| MINTED | 242 | 242 |
| TYPED/SWITCH | 69 | 63 |
| UNCLASSIFIED | 42 | 35 |

`CHECK PV-TAB: PASS` (35 <= pin 42). Before = the unmodified script run on a path-patched scratch copy, which reproduces the
verifier's counts exactly.

The 33 former vintage-diff ESTIMATED-AU now split as follows:
- 9 ESTIMATED-AU: `au_ecm_pac_ih`, `au_ecm_pac_x`, `au_ecm_xres`, `au_ih_pac_L1`, `au_lambda_ph`, `au_rho_ph`, `au_x_pac_L1`,
  `au_xres_a`, `rho_tau_PAYG`. These are the verifier's nine.
- 9 LAUNCH/NORMALISATION.
- 4 CALIBRATED.
- 4 RESTRICTION.
- 2 TYPED/SWITCH.
- 5 UNCLASSIFIED.

The two test parameters [stated]:
- `au_ecm_pac_binv`: ESTIMATED-AU -> **CALIBRATED** (name set; business_inv report:24, ROW SP.K6b / R250).
- `au_pq_ygap_sr`: UNCLASSIFIED -> **CALIBRATED** (block report, prices report:89, `... CALIBRATED ...` inside the parenthesis). The
  class comes from the tag, not the value. The value-match preference only orders lines; when no line matches the live value,
  every line is still read.

Other checks [stated]:
- `au_binv_k`, `au_ih_k`, `au_pcib_rho`, `au_em_lk`, `au_rkb_wcash` and `au_w_sav_d` are CALIBRATED from the joint comments.
- `au_feer_qm` is still UNCLASSIFIED: its joint comment carries no provenance word.
- `au_taylor_pi_r` and `au_uip_us_x` are DERIVED-FROM-ESTIMATE. `au_uip_us_x` reads `au_beta_i_us`, which row USR estimated.
- `au_w_kappa` is LAUNCH/NORMALISATION: its tag says "DERIVED from the reference's slope, the estimate NOT adopted".

## Not fixed / open

- **New UNCLASSIFIED (5), no setter found** [stated: grep of `auspac/blocks/*.m` and `apply_review_rows.m`]:
  - `au_w_m_e`, `au_w_m_ne`, `au_wm_e`, `au_wm_ne` (0.0789 / 0.9211). The reference has 0.05 / 0.95, and the Check V pin row
    `PORTED au_w_m_e` is stale.
  - `rho_yh_aux` (0.9636). The report lists it under "PORTED", but the reference has 0.7837.
- **Unclassified before and still unclassified: 30.** Examples: `au_s_tot` (= `beta_s_tot` x 10^4), `au_xdd_*`, `au_tlsp_*`, `au_feer_qm`.
- **No class for "derived from a ported or calibrated value"** [inferred]. Such rows land in LAUNCH/NORMALISATION, whose name now
  undersells them: `au_w_kappa`, `au_rkb_fisher`, `au_pq_rer`. Aliases inherit their target's class, so `au_fr_rho` is PORTED
  through `au_s_rho`.
- **Mining legs.** The mining host's "ESTIMATED conditional on the held speed" legs stay ESTIMATED-AU. Register §1.-1169 calls
  them a calibration; that is a ruling for the principal.
- **Downstream readers not edited (out of scope)** [stated]:
  - `make_dd_model_description.py:86-90` (class prose) does not name the two new classes.
  - `make_model_glance.py:74` (`CLS` chips) shows them as `uncl` chips.
  - `auspac/aux/check_provenance_table.py:6` says the guard "writes nothing", but `--check` without `--out` writes the tracked TSV.
- **Check V pin rows the verifier found stale** (`au_b_ig`, `au_rho_ig`, `au_w_m_e`) are not edited. The table now outranks them
  with the block tags, or skips a stale PORTED row.

## Regenerate (after the landing)

1. Re-export the model object.
2. Run `python3 .../make_provenance_table.py --out <scratch>` and review the result.
3. Run `python3 .../make_provenance_table.py --regenerate --write-pin`. This writes the tracked TSV and shrinks the pin to the new
   UNCLASSIFIED count.
4. Regenerate the model description and glance.
