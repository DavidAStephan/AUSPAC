function h = auspac_income_rho_lookup(pp)
% auspac_income_rho_lookup -- TEST ROW CT (register §1.-1118, not landed): rho_yh_aux is the persistence of ACTUAL real after-tax household income relative to potential,
% AU_YH_DIS_REP ex 2020-21 (0.9636, t 39); the reference's 0.7837 described its own proxy. a_yh_y, a_yh_u are zero: neither is significant on actual income (t 0.08, -1.78), so PV reads income alone, the FR-BDF form.
h = @(nm) lookup(nm, pp);
end
function v = lookup(nm, pp)
switch nm
    case 'rho_yh_aux', v = 0.9636;
    case {'a_yh_y','a_yh_u'}, v = 0;
    otherwise, v = pp(nm);
end
end
