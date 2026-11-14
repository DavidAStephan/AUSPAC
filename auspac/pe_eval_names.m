function names = pe_eval_names()
% pe_eval_names — the ONE list of derived/auxiliary series every inversion needs on
% the database: the composite-target `pe_*` component auxiliaries, the composite
% TARGET variables themselves, and the lag/expectation helpers. All are endogenous
% in the joint model, so `checkdatabaseforinversion`/`calibrateresiduals` need them
% observed, and `equation.evaluate` builds each from the pieces already on the
% database.
%
% Factored at §1.-91. `pilot_gate.m` and `auspac_baseline.m` carried this SAME list
% hardcoded, and the §1.-90 state-port attempt died at `calibrateresiduals` because
% the copies did not track the model's component set (`dseries::extract: Variable
% pe_pi_gap is not a member of o!`). When a block gains or loses a `pac_target_info`
% component, extend THIS list — both callers read it. The list is deliberately
% explicit rather than parsed from the model: an evaluate order is load-bearing
% (targets after their components), which a mechanical scrape would not preserve.
% ⚠ M2/c (2026-08-26): pe_c_ygap and pe_c_ugap are GONE -- their pac_target_info components
% were retired with the belief target's y/u legs (companion a_c_y = a_c_u = 0). A name left
% here after its component is removed makes equation.evaluate fail on a missing equation.
% ⚠ M2/ib_m: AU_PCOM_GAP is DEFINITIONAL in the joint model (AU_PCOM_L - AU_PCOM_BAR,
% au_pac.mod:2378) even though it is an AR in mining's COMPANION, so it belongs here -- and it
% must come BEFORE pac_expectation_pac_mining, which reads it.
% ⛔⛔ DO NOT PUT A COMMENT-ONLY LINE INSIDE THIS BRACE. A `...` continues the row, but a
% comment-only line after it does NOT: MATLAB ends the row and the next entry starts a SECOND
% ROW, giving "Dimensions of arrays being concatenated are not consistent" pointing at the
% `names = {` line rather than at the comment. It aborted the whole pilot on 2026-08-26, AFTER
% every per-block check had passed -- pe_eval_names is called by pilot_gate and auspac_baseline,
% never by a block, so no block check can catch it. Comments go ABOVE the assignment.
% ROW TX1 2026-11-14: 'pe_c_tau' (belief component 5) removed from the list below.
names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'AU_I_GAP_LAG', ...
         'AU_PCOM_GAP', ...
         'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_ibhat', ...
         'AU_IB_NM_TARGET', ...
         'pe_ih_o', 'pe_ih_hat', 'AU_IH_TARGET', ...   % M2/ih: pe_ih_igap + pe_ih_hd RETIRED -- production's var_ih is ONE ll component
         'pe_pq_o', 'pe_pq_hat', 'AU_PQ_TARGET', ...
         'pe_l_o', 'pe_l_hat', 'AU_L_TARGET', ...   % M2/pQ: pe_pq_ygap RETIRED with its component; M3/n_nm: pe_n_ygap -> pe_n_hat (AU_Y_GAP stops decomposing the target)
         'AU_U'};   % P66: pac_expectation_pac_g GONE — govt is production's ECM, not a PAC host
end
