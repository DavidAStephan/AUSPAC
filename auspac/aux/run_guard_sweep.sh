#!/bin/zsh
# run_guard_sweep.sh — THE CANONICAL AUSPAC GUARD SWEEP.
#
# ⭐⭐⭐ WHY THIS FILE EXISTS, and it is the fix for a root cause rather than for one guard.
# Until 2026-09-01 the sweep list lived ONLY in the §E command block of
# research/sessions_archive/NEW_SESSION_PROMPT.md — a PROSE driver that is rewritten from scratch every
# session. `check_identity_histories.py` (CHECK H) was never in that list, was in no other
# automated path either (not run_step.sh, not run_block_check.sh, not .githooks/pre-commit),
# and was therefore NEVER RUN. It had been FAILING since 2026-08-31: BGP2 moved the AU_KM_L
# re-trend rate in mining.mod to au_g_km and left mining.m's history on au_g_y, so the
# history disagreed with its own compiled equation by exactly (au_g_km - au_g_y)/100 =
# -0.0020026 per quarter — the identical 0.0020026 that sat in every PF Newton-failure
# diagnostic for a day while every other guard stayed green.
#
# ⛔ THE LESSON IS NOT "ADD CHECK H". It is that a list of guards kept in prose is a list
# that silently shrinks. The list belongs in code, where a guard can only leave it by an
# edit that shows up in a diff.
#
#   zsh auspac/aux/run_guard_sweep.sh
#
# Judge by the printed verdicts, never by the exit code (§1.-66). Guards that are FAILING
# BY DESIGN at any moment (e.g. U and W between a landing and its re-pin) are still run and
# still printed — this script states the state, it does not decide whether the state is ok.
set -u
cd "$(dirname "$0")/../.."

# ⚖ ROW P0.1 (= N0.3, register §1.-580, 2026-09-25): CHECK Z (check_equivalence, the production-parity DEFECT
#   ratchet) and CHECK Q (check_pin_freshness, the notes of equivalence_pin.txt) are RETIRED from the sweep with
#   the parity battery they read. A guard that fails in every battery is not a guard. Both stay runnable by hand;
#   their last runs on L135A are sealed in auspac/parity/retired_parity_L135A/check_{Z,Q}_last_run.txt.
GUARDS=(
  check_belief_fidelity      # B  belief-vector fidelity vs production's frozen h
  check_frozen_states        # F  a belief state the LIVE model cannot move
  check_coverage             # C  the full-fidelity COVERAGE ratchet
  check_provenance           # V
  check_claim_names          # R
  check_auspac_claims          # T  absence-claims contradicted by the compiled model
  check_cherrypick           # S
  check_ledger_freshness     # L
  check_auspac_structure       # X  zero-loaded / structural ratchet
  check_auspac_alignment       # Y
  check_param_shadowing      # D
  check_auspac_irf             # U  AUSPAC-IRF pin
  check_frozen_parity        # W  the SEALED parity record
  check_zero_lock            # A
  check_identity_histories   # H  ⭐ ADDED 2026-09-01 (U1). See the header. It was in NO path.
  check_workflow_status      # O  ⭐ ADDED 2026-09-02: the ECB-audit workflow ledger
                             #    (research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md) must
                             #    cite a real battery token and register entry for every LANDED /
                             #    REVERTED / RULED row. A plan kept in prose has no status.
  check_unit_bridges         # BR ⭐ ADDED 2026-09-02 (ladder row 0.4): LHS/RHS unit-class bridge
                             #    products on ported scale coefficients. [superseded 2026-10-27, RV0.4: it failed by design on T1
                             #    (au_s_pi) until ladder row 1.3 landed the x100 bridge; it PASSES on the record.]
  check_provenance_table     # PV-TAB ⭐ ADDED 2026-10-07 (row DB2.1): the parameter provenance table regenerates and its
                             #    UNCLASSIFIED count is a shrink-only ratchet (auspac/aux/provenance_pin.txt).
  check_host_roots           # ROOTS ⭐ ADDED 2026-10-07 (row DB2.3): every PAC host's own roots at the shipped (ec, ar)
                             #    against auspac/aux/host_roots_pin.txt (real->complex crossing or modulus +0.05 = a finding).
  check_paths_live           # PATHS-LIVE ⭐ ADDED 2026-10-07 (row DB7.1): no author-machine path literal in live code
                             #    under auspac/ and data/ (the env file and auspac_paths.m are the two documented defaults).
  check_unread_params        # UP ⭐ ADDED 2026-10-27 (row RV0.5, register §1.-1049): non-zero parameters no equation of the three generated
                             #    models reads, ratcheted against auspac/aux/unread_params_pin.txt (the 'built, then unread' class).
  check_disclosure_numbers   # DN ⭐ ADDED 2026-10-27 (row RV0.5): every {shock/leg/REG} pointer in DISCLOSURES.txt quotes the live class table.
  check_register_header      # RH ⭐ ADDED 2026-10-27 (row RV0.5): the register's CURRENT STATE block names the live blob or the newest landing.
  check_rulings_index        # RIDX ⭐ ADDED 2026-10-07 (row DB6.6): the rulings index regenerates; its origin count may not fall.
  check_known_limitations    # KL ⭐ ADDED 2026-10-07 (row DB6.3): KNOWN_LIMITATIONS.md regenerates byte-identically.
  check_dd_appendices        # DD-APP ⭐ ADDED 2026-10-09 (row DB6.2, register §1.-777): the RDP's Appendices B-D for the model of record regenerate byte-identically.
  check_data_dictionary      # DICT ⭐ ADDED 2026-10-09 (row DB7.5, register §1.-769): data/DATA_DICTIONARY.md regenerates byte-identically from the manifest and the readers.
  check_readme_names         # README-NAMES ⭐ ADDED 2026-10-07 (row DB6.4): every backticked name in the manual exists.
  check_dd_description       # DD-DESC ⭐ ADDED 2026-10-07 (row DB6.1): the generated model description regenerates byte-identically.
  check_paths                # PATHS ⭐ ADDED 2026-10-07 (row DB6.2): every path quoted in the paper and the live markdown exists.
  check_minted_loadings      # MJ ⭐ ADDED 2026-09-04 (ladder row 4a-B4): Check J's pattern one level down --
                             #    weightless states inside the AUSPAC's MINTED h-vectors, same-unit-class,
                             #    across all eleven vectors.
  check_mce_form             # MF ⭐ ADDED 2026-09-04 (ladder row 4a-B7): derives consumption_joint_mce.mod's
                             #    on-disk AU_I10Y_GAP FORM and compares it to build_joint_mce.m's declared
                             #    FIN_DEFAULT; the sidecar stamp is read for the message only (S2), never
                             #    trusted for the verdict (S1). Not in the sealed manifest -- no other guard
                             #    reads this file.
  check_pin_provenance       # PP ⭐ ADDED 2026-09-08 (register §1.-376, the principal's ruling).
                             #    The POST-COMMIT half of pin provenance: a MEASURED pin row may
                             #    change only in a commit that ALSO carries the battery token whose
                             #    run produced it. check_stage S4 asks the same question BEFORE the
                             #    commit exists, so it can only ever answer it from in-file evidence
                             #    a hand can also write -- nine designs, eight accepting paths
                             #    (§1.-375). The two are COMPLEMENTARY, not redundant: S4 blocks a
                             #    stage, PP audits the record, retroactively and forever.
  check_auspac_regime_table    # TT ⭐ ADDED 2026-09-14 (row 12.1): the RDP's three-regime auspac table
  check_paper_response_tables # S10T ⭐ ADDED 2026-10-22 (row SP.M5, register §1.-951): the RDP's S10 response table and S11 monetary table, TYPED
                             #    until now and found a vintage stale, regenerate from the live class table through check_three_regime's parser.
  check_paper_scoreboard     # SB ⭐ ADDED 2026-10-22 (row SP.M5, register §1.-951): the RDP S11 scoreboard regenerates from the NEWEST landing record
                             #    (it was typed from DB5L2.done and twelve landings stale).
  check_rdp_estimates_table  # RDP-H ⭐ ADDED 2026-09-26 (row RDP1, §1.-618): the RDP Appendix H table of the dd-form model's R89 estimates
                             #    (tables/tab_s11_auspac_three_regime.tex) must regenerate byte-identically
                             #    from the live class table -- a generated .tex that can go stale silently
                             #    is Check U's defect in a new place.
  check_scenario_tool        # SCN ⭐ ADDED 2026-09-28 (row DH6.1, register §1.-675): one conditioning loop (auspac/scenario/condition_path.m),
                             #    disclosures owned by register entries, example scenario reports fresh on the live model and walled.
  check_rebase_calibration   # RC ⭐ ADDED 2026-09-21 (ROW N1.6d, register §1.-492): auspac_baseline's DEFAULT convention READS two
                             #    steady-state scalars from parity/rebase_calibration.txt, stamped with the MD5 of the model they
                             #    were calibrated on. A calibration made on a DIFFERENT model still runs -- a differenced experiment
                             #    does not care -- but the unconditional solve then closes only approximately and nothing else says so.
  check_io_account           # IOA ⭐ ADDED 2026-11-01 (ROW IOC1, R397, register §1.-1101): the exact market account; AU_Q_NM is proved, not a plug
                             #    ⭐ 2026-11-13 (programme CO, ROW CO7): + the in-transit farm stock term IVS and S6 (au_ags_cx = the account's own farm export content).
  check_ca_account           # CA ⭐ ADDED 2026-11-13 (programme CO, ROW CO8.E1 / spec E5): the external-account identity -- net foreign assets = trade balance + owners' income
                             #    + interest + valuation, levels on every path and deviations from the nominal layer, from auspac/probes/ca_account_dump.csv (run_sector_probe.sh).
  check_relative_prices      # RP ⭐ ADDED 2026-11-06 (ROW M3b, R416, register §1.-1142/-1143): the sector relative prices' LR rows (dwellings,
                             #    non-market, mining against the market price, full levels) as a DISCLOSURE RATCHET on relprice_pin.txt: a row that
                             #    grows past its pin by more than max(0.05 pp, 10 %), or goes missing, fails. Not a neutrality wall: relative
                             #    prices may move on real shocks (LR5 terms of trade), and R110 (Baumol) is closed.
  check_sector_layer         # SEC ⭐ ADDED 2026-09-21 (multi-industry layer, registers §1.-510..-512): the five sector levels + the wedge
                             #    ADD UP to GDP, the nominal shares SUM TO ONE on three paths, every sector SCALES on a permanent
                             #    productivity shock, and the mining share RISES on a permanent terms-of-trade rise. Reads
                             #    probes/sector_layer_report.txt (zsh auspac/run_sector_probe.sh); a report made on another model,
                             #    or a truncated one, is NOT MEASURED -- never a pass.
  check_spiral_drift         # SD ⭐ ADDED 2026-09-16 (R65, register §1.-449): R51 pins the spiral
                             #    state as `STATE | host | p | margin` and its comparator tests the
                             #    STATE WORD ONLY -- so the most-parked HOST can change identity
                             #    under an unchanged word and pass in silence. SD compares the host,
                             #    prints the pinned p trajectory so a creep along the band edge reads
                             #    as a TREND rather than as a run of binary flips, and DISCLOSES the
                             #    knife-edge without failing on it. ⛔ It is the hardening that PAID
                             #    for refusing §1.-446's proposed dead band, not a softening of R51.
)

# ⭐ ROW DB7.2 (2026-10-08, register §1.-758): ONE VERDICT FOR THE SWEEP. Every guard's one-line verdict is classified PASS / non-PASS /
#    EMPTY; the sweep ends with `GUARD SWEEP: N PASS / M non-PASS / K empty / A allowed -- VERDICT PASS|FAIL` and EXITS NON-ZERO on any
#    non-PASS or empty verdict. Guards that fail BY DESIGN between a landing and its re-pin (U, W, TT, RDP-H, SEC ...) are declared in
#    auspac/aux/guard_sweep_allow.txt with the row that owns the exemption and an EXPIRY date (an expired row counts as non-PASS again), so a
#    silent failure cannot hide behind a standing one. The per-guard lines are unchanged (the battery tokens grep them). `--selftest` runs
#    the classifier on canned verdict lines and must print SELFTEST PASS.
ALLOW=auspac/aux/guard_sweep_allow.txt
classify() {   # $1 = verdict line -> prints PASS | NONPASS | EMPTY
  local v="$1"
  if [[ -z "${v// /}" ]]; then echo EMPTY; return; fi
  if [[ "$v" == *"FAIL"* || "$v" == *"STALE"* || "$v" == *"NOT MEASURED"* || "$v" == *"MISSING"* || "$v" == *"RED"* || "$v" == *"Error"* ]]; then echo NONPASS; return; fi
  if [[ "$v" == *"PASS"* || "$v" == *"GREEN"* ]]; then echo PASS; return; fi
  echo NONPASS
}
allowed_row() {   # $1 = guard name -> prints the allow row if a live (unexpired) exemption exists; ALLOW rows: guard | row | until YYYY-MM-DD | reason
  [[ -f "$ALLOW" ]] || return 1
  local today=$(date '+%Y-%m-%d')
  grep -v '^\s*#' "$ALLOW" | grep -v '^\s*$' | while IFS='|' read -r ag arow auntil areason; do
    ag="${ag// /}"; auntil="$(echo "$auntil" | sed 's/^ *until *//; s/ *$//')"
    if [[ "$ag" == "$1" ]]; then
      if [[ "$auntil" > "$today" || "$auntil" == "$today" ]]; then echo "ALLOWED (row${arow}, until $auntil;${areason})"; else echo "EXPIRED (row${arow}, until $auntil)"; fi
    fi
  done | head -1
}
if [[ "${1:-}" == "--selftest" ]]; then
  ok=1
  [[ $(classify "CHECK X: PASS -- 3 things") == PASS ]] || ok=0
  [[ $(classify "CHECK A: $(printf '\033[32m')GREEN$(printf '\033[0m')") == PASS ]] || ok=0
  [[ $(classify "CHECK TT (auspac regime table): FAIL -- STALE") == NONPASS ]] || ok=0
  [[ $(classify "[auspac-irf] Check U FAIL.") == NONPASS ]] || ok=0
  [[ $(classify "CHECK SEC: NOT MEASURED -- re-run") == NONPASS ]] || ok=0
  [[ $(classify "CHECK O: PASS -- 0 FAIL rows") == NONPASS ]] || ok=0   # a PASS line that also says FAIL reads non-PASS: the guard must say one thing
  [[ $(classify "") == EMPTY ]] || ok=0
  [[ $(classify "something odd") == NONPASS ]] || ok=0
  if [[ $ok == 1 ]]; then echo "SELFTEST PASS (8 classifier cases)"; exit 0; else echo "SELFTEST FAIL"; exit 1; fi
fi
npass=0; nnon=0; nempty=0; nallow=0; nonlist=()
run_guard() {   # $1 = name, $2 = command producing the verdict line
  local v; v=$(eval "$2" 2>&1 | tail -1)
  printf "%-28s %s\n" "$1" "$v"
  local c; c=$(classify "$v")
  case $c in
    PASS) npass=$((npass+1));;
    EMPTY) nempty=$((nempty+1)); nonlist+=("$1: EMPTY VERDICT (the guard printed no CHECK line -- a crash reads as silence)");;
    NONPASS) local a; a=$(allowed_row "$1")
      if [[ "$a" == ALLOWED* ]]; then nallow=$((nallow+1)); nonlist+=("$1: $v   <- $a"); else nnon=$((nnon+1)); nonlist+=("$1: $v${a:+   <- $a}"); fi;;
  esac
}
for g in "${GUARDS[@]}"; do
  run_guard "$g" "python3 auspac/aux/$g.py 2>&1 | grep -E '^(CHECK|\[)'"
done

# ⭐ ADDED 2026-09-29 (register §1.-695): CHECK FZ -- the feature reference archive/au_pac.mod is FROZEN. The guard lives in auspac/aux
#    (check_frozen_reference.py; it moved from archive/aux at §1.-714) and is run here by path rather than through the GUARDS list.
run_guard "check_frozen_reference" "python3 auspac/aux/check_frozen_reference.py 2>&1 | grep -E '^CHECK FZ'"
# ⭐ ADDED 2026-12-05 (row RDP-IRF, register §1.-1243): CHECK DD-IRF -- the RDP S11 impulse-response figures (figures/dd_irf_*.pdf) are drawn
#    from auspac/probes/class_table_paths.csv, which every battery's class table rewrites; FAIL when the paths are another model's or the
#    figures were not regenerated from them (fix: python3 documentation/rdp/tools/make_dd_irf_figs.py, then rebuild the paper).
run_guard "check_dd_irf_figs" "python3 documentation/rdp/tools/make_dd_irf_figs.py --check 2>&1 | grep -E '^CHECK DD-IRF'"
# ⭐ ADDED 2026-12-05 (programme RW Stage 2, register §1.-1244): the RDP rewrite's generated tables and figures. Each FAILs when its source
#    (the compiled model, belief_core_vals.inc / bv_est_A.json, the provenance table, the baseline dump) has moved and the fragment was not
#    regenerated; fix: run the generator without --check (documentation/rdp/tools/), then rebuild the paper.
run_guard "check_belief_core" "python3 documentation/rdp/tools/make_belief_core_tables.py --check 2>&1 | grep -E '^CHECK BELIEF-CORE'"
run_guard "check_pac_policy" "python3 documentation/rdp/tools/make_pac_policy_tables.py --check 2>&1 | grep -E '^CHECK PAC-POLICY'"
run_guard "check_eq_est" "python3 documentation/rdp/tools/make_equation_estimate_tables.py --check 2>&1 | grep -E '^CHECK EQ-EST'"
run_guard "check_eq_vars" "python3 documentation/rdp/tools/make_equation_variable_tables.py --check 2>&1 | grep -E '^CHECK EQ-VARS'"
run_guard "check_supply_tab" "python3 documentation/rdp/tools/make_supply_tables.py --check 2>&1 | grep -E '^CHECK SUPPLY-TAB'"
run_guard "check_baseline_fig" "python3 documentation/rdp/tools/make_baseline_figure.py --check 2>&1 | grep -E '^CHECK BASELINE-FIG'"
run_guard "check_contrib_figs" "python3 documentation/rdp/tools/make_contrib_figs.py --check 2>&1 | grep -E '^CHECK CONTRIB-FIGS'"   # programme RW G7 (register 1.-1244): the nine dynamic-contribution charts
run_guard "check_martin_overlay" "python3 documentation/rdp/tools/make_martin_overlay.py --check 2>&1 | grep -E '^CHECK MARTIN-OVERLAY'"   # programme RW (register 1.-1244): AUSPAC on MARTIN RDP 2019-07
run_guard "check_structure_figs" "python3 documentation/rdp/tools/make_structure_figs.py --check 2>&1 | grep -E '^CHECK STRUCTURE-FIGS'"
run_guard "check_data_tab" "python3 documentation/rdp/tools/make_data_table.py --check 2>&1 | grep -E '^CHECK DATA-TAB'"   # programme RW (register 1.-1244): Appendix E's series table, from tools/data_sources.tsv
run_guard "check_comparators" "python3 documentation/rdp/tools/make_comparator_table.py --check 2>&1 | grep -E '^CHECK COMPARATORS'"   # referee pass 2026-12-08: the comparator-range sources appendix, from auspac/parity/class_bands.txt
run_guard "check_regime_rw" "python3 documentation/rdp/tools/make_regime_table_rw.py --check 2>&1 | tail -1"   # 2026-12-08: the rewrite's regime table (two count rows, domestic and open-economy), from the class table report

echo "----------------------------------------------------------------------------------------------------"
for l in "${nonlist[@]}"; do echo "  ! $l"; done
total=$((npass+nnon+nempty+nallow))
if [[ $nnon -eq 0 && $nempty -eq 0 ]]; then verdict=PASS; else verdict=FAIL; fi
echo "GUARD SWEEP: $npass PASS / $nnon non-PASS / $nempty empty / $nallow allowed (of $total) -- VERDICT $verdict   [$(date '+%Y-%m-%d %H:%M')]"
[[ $verdict == PASS ]]
