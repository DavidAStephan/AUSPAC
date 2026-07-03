function ds = dynamic_set_auxiliary_series(ds, params)
%
% Computes auxiliary variables of the dynamic model
%
ds.AUX_DIFF_11=ds.xc-ds.xc(-1);
ds.AUX_DIFF_LAG_9=ds.AUX_DIFF_11(-1);
ds.AUX_DIFF_20=ds.zc-ds.zc(-1);
ds.AUX_DIFF_LAG_23=ds.AUX_DIFF_20(-1);
ds.pac_expectation_pac_c=ds.AUX_DIFF_LAG_9*params(16)+params(17)+ds.AUX_DIFF_11(-1)*params(18);
end
