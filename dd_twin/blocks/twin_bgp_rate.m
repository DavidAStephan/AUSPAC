function [g_bgp, det] = twin_bgp_rate(dbase_in, eff_regime)
% twin_bgp_rate — THE SINGLE SOURCE OF TRUTH for the twin's own balanced-growth rate, %/q.
%
% ⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464). The twin's BGP is its OWN, not
% production's: trend efficiency plus trend labour supply, where efficiency under the DEFAULT
% 'rba' regime is IMPOSED at the RBA's long-run productivity assumption (0.175 %/q = 0.7 %/yr)
% rather than derived. Production's g_y = g_prod + g_pop = 0.40 + 0.35 = 0.75 is a DIFFERENT
% economy's number and the twin had been carrying it in au_g_c/g/ib/ih/m/x/y.
%
% ⚠ WHY THIS FUNCTION EXISTS AT ALL, and why it must be the only place the rate is computed:
% `twin_baseline`'s `gder` derives the trend drifts for the PROJECTION, while the block builders
% set the compiled `au_g_*` from `pprod('g_*')` — production's — and SEAM-ASSERT equality with it.
% Those two never met, so the constant and the projection disagreed by 0.19 %/q. `AU_K_DW_G`'s
% fixed point is `growth(AU_IH) − au_g_ih/100`, so the disagreement parked it at −0.0019114 and
% that CONSTANT entered the accumulating `AU_Q_NM_DEM_L` every quarter — a linear drift by
% construction, which is ROW N1.6's baseline non-closure. R69: DERIVE, NEVER TYPE.
%
% It REPRODUCES `twin_baseline`'s recipe exactly (twin_baseline.m:563-572, :100):
%   h = series.data; h = h(isfinite(h)); g = mean(diff(h));   on the 1994Q1-onward slice
%   AU_EFF_L under eff_regime 'rba' -> G_PROD_RBA = 0.175/100, IMPOSED
%
%   dbase_in    a dseries to use, or [] to load dd_twin/data/dbase_updated.mat itself
%   eff_regime  the efficiency convention. DEFAULT 'rba' (the RBA assumption, IMPOSED).
%               Pass the alternative explicitly to read AU_EFF_L's own history instead.
%   g_bgp       %/q, = 100*(g_EFF + g_LSUP)
%   det         the pieces, so a report can state them rather than retype them

if nargin < 2 || isempty(eff_regime), eff_regime = 'rba'; end
G_PROD_RBA = 0.175 / 100;                       % the SAME literal twin_baseline.m:412 carries
if nargin < 1 || isempty(dbase_in)
    here = fileparts(mfilename('fullpath'));
    dbase_in = dseries(fullfile(here, '..', 'data', 'dbase_updated.mat'));
end
% twin_baseline.m:100 truncates before deriving; match it or the rates differ by sample.
d = dbase_in(dates('1994Q1'):dbase_in.dates(end));

    function g = drift(nm)
        h = d{nm}.data; h = h(isfinite(h));
        assert(numel(h) > 8, 'twin_bgp_rate: %s has too little history to derive a drift', nm);
        g = mean(diff(h));
    end

det = struct();
det.g_LSUP = drift('AU_LSUP_L');
switch eff_regime
  case 'rba'
    det.g_EFF = G_PROD_RBA;
    det.eff_source = 'IMPOSED (RBA 0.7 %/yr)';
  case 'derived'
    det.g_EFF = drift('AU_EFF_L');
    det.eff_source = 'derived from AU_EFF_L history';
  otherwise
    error('twin_bgp_rate: unknown eff_regime ''%s''', eff_regime);
end
det.eff_regime = eff_regime;
g_bgp = 100 * (det.g_EFF + det.g_LSUP);
det.g_bgp = g_bgp;
assert(isfinite(g_bgp) && g_bgp > 0 && g_bgp < 2, ...
       'twin_bgp_rate: derived BGP rate %.6g %%/q is outside any plausible range', g_bgp);
end
