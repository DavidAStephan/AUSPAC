function w = tls_weights()
% tls_weights — AUSPAC's NET-PRODUCT-TAX content per $ of PURCHASERS'-price final demand, one field per
% expenditure leg of AU_YER. ROW IG0 (register §1.-529; research/blocks/industry/dd_form_industry_gdpe_module_2026-09-23/ROW_IG0_SPEC.md).
% ONE definition (the iad_weights pattern), called by data/build_sector_layer.m, which both generates the identities
% block's parameter files from it and builds the AU_TLS history with it; pilot_gate WALL 13 asserts the compiled
% parameters equal it, so the two consumers cannot drift apart.
%
% READ, never typed: the tlsp_* rows of data/io_bridge_coefficients.csv (built by data/build_io_bridge.m from ABS 5209
% 2021-22, Tables 4 and 5). ⚠ NOT the tax_* rows: those are the BASIC-price chain part only (taxes on intermediate
% inputs, 0.8 % of GDP) and omit the taxes on the final product itself (GST, excise, stamp duty on new dwellings), so
% GDP(E) - GVA - sum(tax_j * D_j) leaves ~5.9 % of GDP unexplained. tlsp_* carry both parts; the builder asserts the
% seven legs add to GDP - GVA exactly.
%
% Field -> leg -> the AU_YER component it multiplies:
%   cnr non-rent household consumption        AU_HH_COR - AU_C_RENT_K   (ROW IS7 (programme IS batch C, ruling R416, register §1.-1142; review M4))
%   crent rent (actual + imputed)             AU_C_RENT_K               [superseded 2026-11-06, ROW IS7] c on AU_HH_COR, one blended rate
%   ibx business GFCF (ex residential, ex GG) AU_IB (= AU_IB_M + AU_IB_NM)
%   ih  residential building, private + PC    AU_IH
%   gc  government final consumption          AU_G     (csv tlsp_g; renamed so au_tlsp_c is not a substring hazard)
%   gi  general-government GFCF               AU_IG
%   x   exports                               AU_X
%   inv changes in inventories                AU_IV_L
% AU_REST_DEM (the unidentified remainder) carries NO tax content: it is not a final-demand category of the I-O
% table. Disclosed in the spec; its share of GDP is what bounds the error.
f = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'io_bridge_coefficients.csv');
L = splitlines(string(fileread(f)));   % parsed by line: the description field carries commas, so no table reader
map = {'cnr', 'tlsp_cnr'; 'crent', 'tlsp_crent'; 'ibx', 'tlsp_ibx'; 'ih', 'tlsp_ih'; 'gc', 'tlsp_g'; 'gi', 'tlsp_gi'; 'x', 'tlsp_x'; 'inv', 'tlsp_inv'};
w = struct();
for k = 1:size(map, 1)
    j = find(startsWith(L, map{k, 2} + ","));
    assert(numel(j) == 1, 'tls_weights: io_bridge row %s found %d times (expected once) -- rebuild data/build_io_bridge.m', map{k, 2}, numel(j));
    fl = split(L(j), ",");
    assert(fl(3) == "nominal_purchasers_price", 'tls_weights: %s is on basis %s, not purchasers'' prices', map{k, 2}, fl(3));
    v = str2double(fl(2));
    assert(isfinite(v) && v > -0.05 && v < 0.5, 'tls_weights: %s = %g is outside any plausible net-tax content', map{k, 2}, v);
    w.(map{k, 1}) = v;
end
end
