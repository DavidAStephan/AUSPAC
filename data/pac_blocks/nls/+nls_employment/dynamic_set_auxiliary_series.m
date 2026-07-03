function ds = dynamic_set_auxiliary_series(ds, params)
%
% Computes auxiliary variables of the dynamic model
%
ds.AUX_DIFF_11=ds.xn-ds.xn(-1);
ds.AUX_DIFF_LAG_9=ds.AUX_DIFF_11(-1);
ds.AUX_DIFF_20=ds.zn-ds.zn(-1);
ds.AUX_DIFF_LAG_23=ds.AUX_DIFF_20(-1);
ds.AUX_DIFF_LAG_32=ds.AUX_DIFF_LAG_23(-1);
ds.AUX_DIFF_LAG_38=ds.AUX_DIFF_LAG_32(-1);
ds.pac_expectation_pac_n=ds.AUX_DIFF_LAG_9*params(13)+params(14)+ds.AUX_DIFF_11(-1)*params(15);
end
