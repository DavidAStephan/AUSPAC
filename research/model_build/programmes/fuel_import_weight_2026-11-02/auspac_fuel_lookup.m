function h = auspac_fuel_lookup(pp)
% auspac_fuel_lookup -- ROW FW (register §1.-1117): wraps a reference-parameter lookup so w_m_e and w_m_ne read the measured fuel share of imports
% (auspac_fuel_weight), not the reference's unsourced 0.05 / 0.95; every other name passes through.
w = auspac_fuel_weight();
h = @(nm) lookup(nm, pp, w);
end
function v = lookup(nm, pp, w)
switch nm
    case 'w_m_e',  v = w;
    case 'w_m_ne', v = 1 - w;
    otherwise,     v = pp(nm);
end
end
