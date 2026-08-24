function names = pe_eval_names()
% pe_eval_names — the ONE list of derived/auxiliary series every inversion needs on
% the database: the composite-target `pe_*` component auxiliaries, the composite
% TARGET variables themselves, and the lag/expectation helpers. All are endogenous
% in the joint model, so `checkdatabaseforinversion`/`calibrateresiduals` need them
% observed, and `equation.evaluate` builds each from the pieces already on the
% database.
%
% Factored at §1.-91. `pilot_gate.m` and `twin_baseline.m` carried this SAME list
% hardcoded, and the §1.-90 state-port attempt died at `calibrateresiduals` because
% the copies did not track the model's component set (`dseries::extract: Variable
% pe_pi_gap is not a member of o!`). When a block gains or loses a `pac_target_info`
% component, extend THIS list — both callers read it. The list is deliberately
% explicit rather than parsed from the model: an evaluate order is load-bearing
% (targets after their components), which a mechanical scrape would not preserve.
names = {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh', 'pe_c_ygap', 'pe_c_ugap', 'pe_c_tau', 'AU_I_GAP_LAG', ...
         'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
         'AU_IB_NM_TARGET', ...
         'pe_ih_o', 'pe_ih_igap', 'pe_ih_hd', 'AU_IH_TARGET', ...
         'pe_pq_o', 'pe_pq_piw', 'pe_pq_igap', 'pe_pq_pigap', 'pe_pq_ugap', 'AU_PQ_TARGET', ...
         'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', 'pe_pq_ygap', ...
         'AU_U'};   % P66: pac_expectation_pac_g GONE — govt is production's ECM, not a PAC host
end
