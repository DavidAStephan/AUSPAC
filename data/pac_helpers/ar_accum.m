function a = ar_accum(x, rho)
%AR_ACCUM  First-order accumulator a(t) = rho*a(t-1) + x(t), zero initial value.
%   a = ar_accum(x, rho) == filter(1, [1 -rho], x). Used to build the model's
%   commodity gap pcom_gap (rho=0.92) as an AR accumulator of 100*dln(commodity),
%   exactly the object au_pac.mod feeds. Reproduces the numpy accumulation loop.
a = filter(1, [1 -rho], x(:));
end
