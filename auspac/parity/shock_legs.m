function [LEGS, SHADOW] = shock_legs(rs)
% shock_legs — C1: THE LEG MAP, certified CSV column -> AUSPAC object, in ONE place.
% Factored out of shock_battery.m at rule DECISION_RULE_P51.md §4 (a NO-OP for every number
% in shock_battery_report.txt, asserted by token identity — P51-A) so that
% equivalence_battery.m cannot drift from it.
%
% ⭐ LADDER ROW 0.1 (2026-09-02; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_0_1_SHOCK_LEGS.md;
% SYNTHESIS T17). Until this row TWO columns were NULL and one object was unscored:
%   govt_investment_pct   [superseded] was NULL on the ground "AUSPAC's fiscal block carries AU_G
%     only; no public investment". FALSE since M5 STEP B+C: blocks/fiscal.mod:346 carries
%     production's dln_ig law (au_pac.mod:3102) on AU_IG, read by eight equations, inventory row
%     `dln_ig | AU_IG | PARTIAL` (its target AU_QN_G_TARGET is SUBST). The certified column is
%     100*ln_IG (make_shock_csvs.m:17) and ln_IG is the running sum of dln_ig (:3104), so the
%     AUSPAC's 100*dlog(AU_IG) is the SAME construction as the AU_G leg. NOW SCORED.
%   cpi_inflation_yy_pp   NEW, DERIVED on both sides by the same transform: the 4-quarter sum of
%     the quarterly deviation (shock_cert_derived.m on the certificate; yy4 below on AUSPAC).
%     Exists so the RBA year-ended band and MARTIN can be read off AUSPAC. Owner block pQ.
%   gdp_deflator_inflation_qtr_pp  STAYS NULL. ⛔⛔ THE GROUND THAT STOOD HERE WAS FALSE AND IS
%     CORRECTED (register §1.-270, 2026-09-02). It read "AUSPAC's price host is the CPI (no VA
%     deflator in the panel)", and BOTH CLAUSES were falsified by the AU_PQ SPLIT (§1.-256):
%     prices.mod's AU_PRICE_PAC IS diff(log(AU_PQ_NM)) -- the host is the VA deflator, not the
%     CPI -- and AU_PQ_NM IS in the panel. ⚠ A stale justification living in an INSTRUMENT decays
%     exactly like prose and NOTHING SWEEPS IT; that is why this correction is recorded rather
%     than quietly edited.
%     THE TRUE GROUND, and the leg stays NULL on it: the certified column is production's piQ
%     (make_shock_csvs.m:23), built on pQ_level -- the CES VA-price composite that includes the
%     MINING, govt and dwelling slices (au_pac.mod:2115/:2340). AUSPAC's VA deflator AU_PQ_NM
%     is NON-MINING, and its GDP-deflator aggregate piQ is UNADJUDICATED (pQ_level is pinned
%     SUBST -> AU_PQ in coverage_map_pin). STAGE 1 (§1.-271) landed the mining VA deflator
%     AU_PI_Q_M / AU_P_QM_L INERT; the aggregate needs the four endogenous VA shares (:2554-2557).
%     ⭐⭐ AND THIS IS NOT A COSMETIC GAP. On eps_tot_perm the certified piQ spikes +1.1888 @Q1 --
%     SIX TIMES the CPI leg -- against AUSPAC's ruled substitute at -0.0223, because
%     pi_Q_m (:2453) reads eps_tot_perm DIRECTLY and contemporaneously ("a permanent ToT shift
%     durably lifts the mining VA deflator", production's own comment). It is the single
%     largest unscored impulse in that shock. See probes/tot_impulse_probe_report.txt.
%     ⚠ SCORING IT against 100*diff(log(AU_PQ_NM)) would compare a KNOWINGLY NARROWER object,
%     add legs and move every ratchet and pin -- a PRINCIPAL'S DECISION (ruling R2 in
%     research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md), and deliberately NOT taken here.
%     ⭐ WHAT ROW 0.1 ADDS INSTEAD IS A SHADOW READ: the second output SHADOW maps the NULL leg to
%     that substitute so both batteries PRINT it beside the NULL row on every shock, marked
%     REPORTED-NOT-SCORED. It enters NO verdict, NO token and NO ratchet; it exists so R2 can be
%     ruled on a number that is live at every battery instead of on one probe.
dl  = @(s1, s0, v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
dlv = @(s1, s0, v) s1{v}(rs).data - s0{v}(rs).data;
% ROW M2(a) (ruling R418, register §1.-1146; review M2): total business investment is AU_IB (mining + non-mining ex-farm + farm). [superseded 2026-11-07] AU_IB_M + AU_IB_NM, which is now ex-farm.
dib = @(s1, s0) 100*(log(s1.AU_IB(rs).data) - log(s0.AU_IB(rs).data));
% quarterly CPI-inflation DEVIATION, parity 1's own construction (diff([0; d]) == [d(1); diff(d)])
dpi = @(s1, s0) diff([0; dl(s1, s0, 'AU_PQ')]);
% year-ended CPI-inflation DEVIATION: the 4-quarter trailing sum of dpi with a zero pre-shock
% history -- IDENTICAL to shock_cert_derived.m's yy4 on the certified side. Because dpi is the
% first difference of the price-level deviation d, this is exactly d(t) - d(t-4).
yy4 = @(q) arrayfun(@(t) sum(q(max(1,t-3):t)), (1:numel(q))');
dpiyy = @(s1, s0) yy4(dpi(s1, s0));
% ⭑⭑⭑ M6 STEP `s_bar` — THE AUSPAC WAS SCORING A DIFFERENT OBJECT THAN THE CERTIFICATE ON
% real_exchange_rate_pct, and had been for the whole equivalence programme. The certified
% column is `100*s_gap + s_bar` — READ AT THE GENERATOR,
% research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:128, not carried from a comment —
% while this map was `AU_S_GAP` ALONE. production's RER error-corrects to s_bar (e_level's
% PPP anchor at PPPANCHOR=1, lambda_ppp=0.0937) whereas AU_S_GAP is STATIONARY, so AUSPAC's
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
 'business_investment_pct',        'AU_IB',             @(a,b) dib(a,b)
 'dwelling_investment_pct',        'AU_IH',             @(a,b) dl(a,b,'AU_IH')
 'govt_consumption_pct',           'AU_G',              @(a,b) dl(a,b,'AU_G')
 'govt_investment_pct',            'AU_IG',             @(a,b) dl(a,b,'AU_IG')
 'exports_pct',                    'AU_X',              @(a,b) dl(a,b,'AU_X')
 'imports_pct',                    'AU_M',              @(a,b) dl(a,b,'AU_M')
 'unemployment_rate_pp',           'AU_U',              @(a,b) dlv(a,b,'AU_U')
 'unemployment_gap_pp',            'AU_U_GAP',          @(a,b) dlv(a,b,'AU_U_GAP')
 'cpi_inflation_qtr_pp',           'AU_PQ (CPI)',       @(a,b) dpi(a,b)
 'cpi_inflation_yy_pp',            'AU_PQ (CPI, y/y)',  @(a,b) dpiyy(a,b)
 'gdp_deflator_inflation_qtr_pp',  '<NULL>',            []
 'policy_rate_ann_pp',             '4*AU_I_GAP',        @(a,b) 4*dlv(a,b,'AU_I_GAP')
 'policy_rate_qtr_pp',             'AU_I_GAP',          @(a,b) dlv(a,b,'AU_I_GAP')
 'real_exchange_rate_pct',         'AU_S_GAP+AU_S_BAR', @(a,b) dlv(a,b,'AU_S_GAP') + dlv(a,b,'AU_S_BAR')
};
% SHADOW: {certified column, label, fn} for a NULL leg -- PRINTED beside the NULL row, never scored.
% ⭑ LADDER ROW 2.1 (2026-09-03, PREREG_2_1_PI_M_THETA_RER_JOINT.md §1.3): the CORE read. The
% certified cpi_inflation_* columns are production's HEADLINE pi_au (make_shock_csvs.m:22); the
% AUSPAC's AU_PQ law WAS pi_c-SHAPED (CORE) until row 2.2 / STAGE 3b (2026-09-03) repointed it to
% AU_PI_AU -- from then on the scored leg is the HEADLINE and this shadow is the CORE beside it,
% which is what makes the two readable apart. §1.-272 measured
% on a production run that on eps_tot_perm the headline's +0.1965 @Q1 is food + energy while
% production's CORE pi_c is -0.0610 @Q1 and negative thereafter. So both batteries PRINT AU_PI_C
% (PERCENT, production's own class; no bridge) beside the two scored CPI legs, REPORTED NOT
% SCORED: it is the object row 2.1's re-pointed kill clause is judged on. It enters no verdict,
% no token and no ratchet, and the scored leg is computed from AU_PQ exactly as before.
SHADOW = {
 'gdp_deflator_inflation_qtr_pp',  '100*dlog(AU_PQ_NM) [NON-MINING VA, R2 open]', @(a,b) diff([0; dl(a,b,'AU_PQ_NM')])
 'cpi_inflation_qtr_pp',           'AU_PI_C [CORE; prod pi_c on eps_tot_perm -0.0610 @Q1]', @(a,b) dlv(a,b,'AU_PI_C')
 'cpi_inflation_yy_pp',            'yy4(AU_PI_C) [CORE; prod pi_c y/y Q1-4 sum -0.2026]', @(a,b) yy4(dlv(a,b,'AU_PI_C'))
};
end
