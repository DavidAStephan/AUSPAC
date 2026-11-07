function n = nmk_io_contents()
% nmk_io_contents -- ROW IS2 (programme IS, register §1.-1139): the NON-MARKET value-added content of each final-demand leg, per PURCHASERS'-price
% $ of the leg, read from data/io_bridge_coefficients.csv (ABS IO 2021-22, Leontief totals per BASIC-price $) and converted leg by leg with the basis
% factor (1 - tlsp_k)/(1 - tax_k): a purchasers' $ is basic value b plus direct product tax d, tlsp = d + tax*b, so b = (1 - tlsp)/(1 - tax) -- the
% factor Check IOA already applies (auspac/aux/check_io_account.py). Called by blocks/supply.m (au_n_*, au_phi_mcapex_nmk) and blocks/fiscal.m
% (au_n_gi), so the two blocks set the same values.
% [superseded 2026-11-06, ROW IS2] the frozen reference's values: each the bridge content x a closure scalar s_n = 1.270867 (derive_stage_jk_pins.m),
% which forced the reference's typed expenditure weights onto the chain-volume non-market share; government's own content was left raw, so every
% non-government leg was +27 % against government. In the level form the declared constant au_yhat_nmkdem_const absorbs the level, so no scalar is
% needed. Government consumption (au_w_nm_g = n_g) is unchanged: its basis factor is exactly 1 (tlsp_g = tax_g, asserted).
% The rent and non-rent legs use their own tlsp since ROW IS7 (review M4). [superseded 2026-11-06, ROW IS7] both used the blended tlsp_c.
C = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'io_bridge_coefficients.csv'), 'TextType', 'string');
v = @(k) C.value(find(C.coefficient == k, 1));
names = {'n_cnr','n_c','n_ibx','n_ih_io','n_gi_io','n_xoth','n_xres','n_xag','n_g','s_crent_val', ...
         'tlsp_cnr','tlsp_crent','tlsp_ibx','tlsp_ih','tlsp_gi','tlsp_x','tlsp_g','tax_cnr','tax_c','tax_ibx','tax_ih','tax_gi','tax_xoth','tax_xres','tax_xag','tax_g'};
for i = 1:numel(names)
    assert(nnz(C.coefficient == names{i}) == 1 && isfinite(v(names{i})), 'nmk_io_contents: %s is not exactly once in io_bridge_coefficients.csv', names{i});
end
s = v('s_crent_val'); rent = @(k) (v([k '_c']) - (1 - s)*v([k '_cnr']))/s;   % the rent leg, the bridge's own split (Check IOA's rent())
B = @(tl, tx) (1 - tl)/(1 - tx);
assert(abs(B(v('tlsp_g'), v('tax_g')) - 1) < 1e-12, 'nmk_io_contents: government''s basis factor is not 1 -- au_w_nm_g would need it too');
n = struct();
n.cnr   = v('n_cnr')   * B(v('tlsp_cnr'),   v('tax_cnr'));     % ROW IS7: each leg's own purchasers'-price tax content
n.crent = rent('n')    * B(v('tlsp_crent'), rent('tax'));
n.ib    = v('n_ibx')   * B(v('tlsp_ibx'), v('tax_ibx'));
n.ibm   = n.ib;                                                    % mining capex at the business-investment content (Stage J, ruled)
n.ih    = v('n_ih_io') * B(v('tlsp_ih'),  v('tax_ih'));
n.gi    = v('n_gi_io') * B(v('tlsp_gi'),  v('tax_gi'));
n.xoth  = v('n_xoth')  * B(v('tlsp_x'),   v('tax_xoth'));
n.xres  = v('n_xres')  * B(v('tlsp_x'),   v('tax_xres'));
n.xag   = v('n_xag')   * B(v('tlsp_x'),   v('tax_xag'));
n.g     = v('n_g');
fn = fieldnames(n);
for i = 1:numel(fn), assert(n.(fn{i}) > 0 && n.(fn{i}) < 1, 'nmk_io_contents: %s = %.6f is not in (0,1)', fn{i}, n.(fn{i})); end
end
