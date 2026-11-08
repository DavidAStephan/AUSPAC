function mk = pdw_market(dbase, pprod)
% pdw_market -- ROW R426 (ruling R426, register §1.-1157): the market VA price's detrended inflation on history, m = 100*dlog AU_PQ_NM - pi_ss_au - AU_PITAR_DEV, which is
% diff(AU_PQ_NM_CYC) exactly as prices.m builds that level (pqcyc: the same 100*dlog, the same pprod('pi_ss_au'); AU_PITAR_DEV is zero on history).
% pprod is the pilot's parameter handle (the belief_core_dbase idiom). The dwelling VA price law reads it (dwelling.mod, the relative form); h2b_dwelling_overlay.m and the two pdw_ols call sites use it on history.
mk = [NaN; 100*diff(log(dbase.AU_PQ_NM.data))] - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data;
end
