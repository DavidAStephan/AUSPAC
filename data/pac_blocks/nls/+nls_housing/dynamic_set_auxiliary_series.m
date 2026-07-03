function ds = dynamic_set_auxiliary_series(ds, params)
%
% Computes auxiliary variables of the dynamic model
%
ds.AUX_DIFF_9=ds.xih-ds.xih(-1);
ds.AUX_DIFF_LAG_13=ds.AUX_DIFF_9(-1);
ds.AUX_DIFF_20=ds.zih-ds.zih(-1);
ds.AUX_DIFF_LAG_23=ds.AUX_DIFF_20(-1);
ds.pac_expectation_pac_ih=ds.AUX_DIFF_9*params(14)+params(15)+ds.AUX_DIFF_9(-1)*params(16);
end
