# Prompt for the next session

Paste everything below the line.

---

Continue the exchange-rate / external-balance work. Two commits landed on 2026-08-11:
`7fa8b532` (BoP & net lending) and `8bbce690` (M7 FIX-A, which **closed M7** after 16 days).
Read `research/blocks/trade_fx/bop_netlending_2026-08-11/SESSION_REPORT.md` and `M7_DEEP_DIVE.md` first, then
the register (`research/open project issues.md`) for rulings only, never for values.

**The live item is §1.-35 in the register: the unmasked permanent-ToT `s_gap` wedge.** Under a
10% permanent terms-of-trade shock the production regime leaves a permanent real exchange-rate
gap of +0.0868%. `s_gap` is the *gap*; a permanent ToT appreciation is supposed to live in the
trend `s_bar` (that is what `theta_rer_com` is for), so a permanent residual in the gap is a
genuine seam. It is currently ratcheted, not fixed: `NM_REV_EXEMPT_S` in
`dynare/gates/check_bk_var.m` pins the absolute tail at `NM_SGAP_END_PIN = 0.0868`.

What is already established, so you don't redo it:

- The wedge is **not** caused by FIX-A. Measured: +0.0538% at the old FEER gain, +0.0868% under
  FIX-A, **+0.1134% with `alpha_s_nfa = 0`** — monotone, largest with the leg gone. The
  over-strong FEER stabiliser was suppressing ~60% of a wedge the *other* `s_gap` legs produce.
- By elimination it belongs to `alpha_s_pi`, `alpha_s_rlong` and/or `alpha_s_uip`, each of which
  still carries the `PVMODE_iuip==0` branch's `1/(1-rho_s) = 4.44x` on a driver with a permanent
  component under `eps_tot_perm`. **This has not been attributed leg by leg — that is the job.**
  `dynare/diagnostics/m7_feer_ecform.m` (new, read-only, all three regimes) is the harness; a
  leg-by-leg version is a small extension of it.
- **The whole-branch correction is REFUTED — do not re-propose it.** Wrapping the branch in
  `(1-rho_s)` collapses the monetary impact appreciation to -0.1083% against -0.3183% (HYBRID)
  and -0.6859% (full-MCE), i.e. it breaks monetary transmission. The 4.44x only bites on legs
  whose *driver* is regime-invariant; `pv_i_uip` is not, so its leg is already compensated. Any
  remedy must be **leg-selective**. `beta_s_tot` is closed by M6 on a TOTAL-response sweep — do
  not touch its total.

Three things that are settled and should not be re-chased:

1. **There is no empirical comparator for the FX phase balance, on either object.** The
   commodity→RER comparators were withdrawn or reject the incumbent *and* FIX-A's own target
   (§5.33, §5.36). The monetary→RER comparator was built on 2026-08-11
   (`D2_monetary_rer_lp.py`) and is **mute**: the smallest phase-ratio difference the AU sample
   resolves is ~1.6 against a total three-regime model spread of 0.86. Decisions here rest on
   internal consistency. Do not commission another comparator.
2. **M7b — giving the NIIP block the commodity block's trend/gap structure — does not close.**
   A clean FEER gap needs the anchor to satisfy `a = 1 + c`, i.e. an *explosive* `nfa_bar`. The
   commodity template works only because `pcom_bar` is a driftless random walk, and an
   equilibrium NIIP anchor cannot be, because it has real debt dynamics.
3. **`nfa_reval = 0.45` is corroborated** (0.384, se 0.062, t 6.20 in quarterly-GDP class);
   §5.39 is closed and its proposed 4x rescale refuted.

Still unmeasured, and now isolated as the remaining pair: **`alpha_s_nfa = 0.002` and
`theta_nfa = 0.05`**. `theta_nfa` has no data support at all (AU NIIP/GDP AR(1) rho = 1.0078,
ADF-style t = +0.52) and no peer counterpart, but it cannot simply be removed — it is what keeps
`nfa_gdp` BK-safe under the forward jumpers. Note §5.36's ruling that every empirical route pulls
`theta_nfa` *down*, which makes the symptom worse, so it is not the lever.

Two smaller things left open by the BoP work: the external block has **no secondary-income leg**
(-0.04% of GDP) and **no compensation-of-employees leg** — both genuinely small, sized in
`SESSION_REPORT.md` §5. And the `nfa_gdp` / `nfa_bar` decay-matching is a **tuned cancellation,
not a structural one**; the invariant is written at the site in capitals, but the next edit to
either leg can still break it (it produced a 21x response change on 2026-08-11).

Traps that cost real time on 2026-08-11 — please avoid them:

- **`research/` is gitignored in its entirety.** `git diff` against anything under it — the
  register, any session report, any gate-evidence artefact — returns empty *regardless of
  content* and reads exactly like "no changes". To compare a gate artefact against a baseline,
  copy the current output aside, restore `HEAD`'s `.mod` by hand, re-run, save, restore, and diff
  the saved files on their **verdict columns**.
- **Read every IRF number from `dynare/pins/CURRENT_IRF_PINS.txt`, every time.** Two numbers
  written from memory made it into the paper draft before being caught; one had flipped sign.
  Check F does not catch these — they land in its unresolved bucket.
- **The appendix checks read `dynare/au_pac/`, which reflects the *last* compile.** If the last
  MATLAB run was `-DREGIME=1`, `check_appendix_tables` fails on an endo name/order mismatch that
  has nothing to do with your change. Recompile REGIME=0 before running them.
- **Gate runs must be serialised** — they all compile into the same directory.
- **`check_tier3_sync.sh` aborts on a dirty `au_pac.mod`**, so it can only run after the commit.
  It is load-bearing whenever a live equation changes.

Standing constraints: never commit, push, branch or stash unless asked; leave the tree dirty and
report. Run the full §3 battery after any parameter or data change. Precondition (2) of the old
M7 ticket ("the four NOT-MEASURED blocks") is **unverifiable — those blocks are named nowhere in
the register**; either name them retrospectively or strike it.

Start by proposing a plan for §1.-35 before changing anything.
