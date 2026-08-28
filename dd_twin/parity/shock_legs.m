function LEGS = shock_legs(rs)
% shock_legs — C1: THE LEG MAP, certified CSV column -> twin object, in ONE place.
% Factored out of shock_battery.m at rule DECISION_RULE_P51.md §4 (a NO-OP for every number
% in shock_battery_report.txt, asserted by token identity — P51-A) so that
% equivalence_battery.m cannot drift from it. TWO columns have NO twin counterpart and are
% NAMED as NULL rather than silently dropped (rule P40 C1):
%   govt_investment_pct            the twin's fiscal block carries AU_G only; no public investment
%   gdp_deflator_inflation_qtr_pp  the twin's price host is the CPI (no VA deflator in the panel)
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
