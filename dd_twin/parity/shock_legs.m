function LEGS = shock_legs(rs)
% shock_legs — C1: THE LEG MAP, certified CSV column -> twin object, in ONE place.
% Factored out of shock_battery.m at rule DECISION_RULE_P51.md §4 (a NO-OP for every number
% in shock_battery_report.txt, asserted by token identity — P51-A) so that
% equivalence_battery.m cannot drift from it. TWO columns have NO twin counterpart and are
% NAMED as NULL rather than silently dropped (rule P40 C1):
%   govt_investment_pct            the twin's fiscal block carries AU_G only; no public investment
%   gdp_deflator_inflation_qtr_pp  ⛔⛔ THE GROUND THAT STOOD HERE WAS FALSE AND IS CORRECTED
%     (register §1.-270, 2026-09-02). It read "the twin's price host is the CPI (no VA deflator
%     in the panel)", and BOTH CLAUSES were falsified by the AU_PQ SPLIT (§1.-256): prices.mod's
%     AU_PRICE_PAC IS diff(log(AU_PQ_NM)) -- the host is the VA deflator, not the CPI -- and
%     AU_PQ_NM IS in the panel. ⚠ A stale justification living in an INSTRUMENT decays exactly
%     like prose and NOTHING SWEEPS IT; that is why this correction is recorded rather than
%     quietly edited.
%     THE TRUE GROUND, and the leg stays NULL on it: the certified column is production's piQ
%     (make_shock_csvs.m:23), built on pQ_level -- the CES VA-price composite that includes the
%     MINING, govt and dwelling slices (au_pac.mod:2115/:2340). The twin has a NON-MINING VA
%     deflator (AU_PQ_NM) and NO GDP deflator: pQ_level is pinned SUBST -> AU_PQ in
%     coverage_map_pin, and piQ / p_Qm_level / pi_Q_m are all UNADJUDICATED.
%     ⭐⭐ AND THIS IS NOT A COSMETIC GAP. On eps_tot_perm the certified piQ spikes +1.1888 @Q1 --
%     SIX TIMES the CPI leg -- against the twin's ruled substitute at -0.0223, because
%     pi_Q_m (:2453) reads eps_tot_perm DIRECTLY and contemporaneously ("a permanent ToT shift
%     durably lifts the mining VA deflator", production's own comment). It is the single
%     largest unscored impulse in that shock. See probes/tot_impulse_probe_report.txt.
%     ⚠ SCORING IT against 100*diff(log(AU_PQ_NM)) would compare a KNOWINGLY NARROWER object,
%     add a 137th leg and move every ratchet and pin -- a PRINCIPAL'S DECISION, not a repair,
%     and deliberately NOT taken here.
dl  = @(s1, s0, v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
dlv = @(s1, s0, v) s1{v}(rs).data - s0{v}(rs).data;
dib = @(s1, s0) 100*(log(s1.AU_IB_M(rs).data + s1.AU_IB_NM(rs).data) ...
                   - log(s0.AU_IB_M(rs).data + s0.AU_IB_NM(rs).data));
% quarterly CPI-inflation DEVIATION, parity 1's own construction (diff([0; d]) == [d(1); diff(d)])
dpi = @(s1, s0) diff([0; dl(s1, s0, 'AU_PQ')]);
% ⭑⭑⭑ M6 STEP `s_bar` — THE TWIN WAS SCORING A DIFFERENT OBJECT THAN THE CERTIFICATE ON
% real_exchange_rate_pct, and had been for the whole equivalence programme. The certified
% column is `100*s_gap + s_bar` — READ AT THE GENERATOR,
% research/standard_shocks_2026-08-19/make_shock_csvs.m:128, not carried from a comment —
% while this map was `AU_S_GAP` ALONE. production's RER error-corrects to s_bar (e_level's
% PPP anchor at PPPANCHOR=1, lambda_ppp=0.0937) whereas AU_S_GAP is STATIONARY, so the twin's
% reported RER had NO permanent component at all and every permanent-shock RER leg was scored
% against a certificate that did.
% ⛔ BOTH TERMS ARE PERCENT and there is NO bridge on this line: AU_S_GAP by financial.mod's
% stated convention, AU_S_BAR because its own equation carries the 100* off the
% FRACTION-class AU_PCOM_BAR. Putting a /100 or a *100 here would be the error.
% ⚠ THIS IS A REPORTING FIX AND CHANGES NO EQUATION. Measured: with AU_S_BAR landed and this
% line still AU_S_GAP alone, all 136 legs came back IDENTICAL in verdict, peak quarter AND
% value — which is what makes the movement attributable to this line and to nothing else.
% ⛔ The comment sits OUTSIDE the cell literal deliberately: `...` continuations inside a
% cell array are a parser edge this project has paid for twice, and the note is not worth it.
LEGS = {
 'gdp_pct',                        'AU_YER',            @(a,b) dl(a,b,'AU_YER')
 'consumption_pct',                'AU_HH_COR',         @(a,b) dl(a,b,'AU_HH_COR')
 'business_investment_pct',        'AU_IB_M+AU_IB_NM',  @(a,b) dib(a,b)
 'dwelling_investment_pct',        'AU_IH',             @(a,b) dl(a,b,'AU_IH')
 'govt_consumption_pct',           'AU_G',              @(a,b) dl(a,b,'AU_G')
 'govt_investment_pct',            '<NULL>',            []
 'exports_pct',                    'AU_X',              @(a,b) dl(a,b,'AU_X')
 'imports_pct',                    'AU_M',              @(a,b) dl(a,b,'AU_M')
 'unemployment_rate_pp',           'AU_U',              @(a,b) dlv(a,b,'AU_U')
 'unemployment_gap_pp',            'AU_U_GAP',          @(a,b) dlv(a,b,'AU_U_GAP')
 'cpi_inflation_qtr_pp',           'AU_PQ (CPI)',       @(a,b) dpi(a,b)
 'gdp_deflator_inflation_qtr_pp',  '<NULL>',            []
 'policy_rate_ann_pp',             '4*AU_I_GAP',        @(a,b) 4*dlv(a,b,'AU_I_GAP')
 'policy_rate_qtr_pp',             'AU_I_GAP',          @(a,b) dlv(a,b,'AU_I_GAP')
 'real_exchange_rate_pct',         'AU_S_GAP+AU_S_BAR', @(a,b) dlv(a,b,'AU_S_GAP') + dlv(a,b,'AU_S_BAR')
};
end
