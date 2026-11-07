function w = io_content_weights()
% io_content_weights — the MINING and AGRICULTURE value-added content per $ of basic-price final demand, one field per expenditure leg.
% ROW IG3 (register §1.-545; research/blocks/industry/dd_form_industry_gdpe_module_2026-09-23/ROW_IG3_SPEC.md). ONE definition (the tls_weights /
% iad_weights pattern), called by data/build_dbase.m (the histories of AU_MN_DOM, AU_XR_M, AU_XR_AG and the two buffers) and by
% blocks/exports.m (the compiled au_mnio_* / au_agio_* parameters); pilot_gate WALL 14 asserts the compiled values equal it.
%
% READ, never typed: the mn_* / ag_* identity-closure rows of data/io_bridge_coefficients.csv (built by data/build_io_bridge.m from
% ABS 5209 2021-22). Field -> the AU_YER component it multiplies:
%   c   household consumption                 AU_HH_COR
%   ibx business GFCF                         AU_IB
%   ih  dwelling investment                   AU_IH
%   gc  government final consumption          AU_G     (csv *_g; gc so au_mnio_g is not a substring of au_mnio_gi -- Check D)
%   gi  general-government GFCF               AU_IG
%   xnr NON-RESOURCE exports                  AU_X_NR
%   xres RESOURCE exports                     AU_X_RES
% w.mn.* mining, w.ag.* agriculture. The contents are per $ of BASIC-price demand while AUSPAC's components are purchasers'-price chain
% volumes; the level difference is absorbed by the ratios AU_XR_M / AU_XR_AG, exactly as AU_XR_TLS absorbs it for taxes.
f = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'io_bridge_coefficients.csv');
L = splitlines(string(fileread(f)));   % parsed by line: the description field carries commas, so no table reader
map = {'c', '_c'; 'ibx', '_ibx'; 'ih', '_ih_io'; 'gc', '_g'; 'gi', '_gi_io'; 'xnr', '_xnr'; 'xres', '_xres'; 'xoth', '_xoth'; 'xag', '_xag'};   % ROW FS3 (R414, register §1.-1136): xoth = AU_X_NR since the farm split, xag = AU_X_AG; xnr kept for its readers
w = struct('mn', struct(), 'ag', struct());
for s = {'mn', 'ag'}
    for k = 1:size(map, 1)
        nm = [s{1} map{k, 2}];
        j = find(startsWith(L, string(nm) + ","));
        assert(numel(j) == 1, 'io_content_weights: io_bridge row %s found %d times (expected once) -- rebuild data/build_io_bridge.m', nm, numel(j));
        fl = split(L(j), ",");
        assert(fl(3) == "nominal_basic_price", 'io_content_weights: %s is on basis %s, not basic prices', nm, fl(3));
        v = str2double(fl(2));
        assert(isfinite(v) && v >= 0 && v < 1, 'io_content_weights: %s = %g is not a VA content in [0, 1)', nm, v);
        w.(s{1}).(map{k, 1}) = v;
    end
end
end
