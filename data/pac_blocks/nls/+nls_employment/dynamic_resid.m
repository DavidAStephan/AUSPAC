function [residual, T_order, T] = dynamic_resid(y, x, params, steady_state, T_order, T)
if nargin < 6
    T_order = -1;
    T = NaN(0, 1);
end
[T_order, T] = nls_employment.dynamic_resid_tt(y, x, params, steady_state, T_order, T);
residual = NaN(9, 1);
    residual(1) = (y(12)) - (x(2)+params(11)+params(10)*y(13));
    residual(2) = (y(14)) - (x(1)+params(8)*x(7)+params(7)*x(6)+params(6)*x(5)+params(5)*x(4)+params(9)*x(3)+params(1)*(y(2)-y(1))+params(2)*y(15)+params(3)*y(16)+params(4)*y(17)+y(18));
    residual(3) = (y(12)) - (y(11)-y(2));
    residual(4) = (y(13)) - (y(3));
    residual(5) = (y(14)) - (y(10)-y(1));
    residual(6) = (y(15)) - (y(5));
    residual(7) = (y(16)) - (y(6));
    residual(8) = (y(17)) - (y(7));
    residual(9) = (y(18)) - (y(13)*params(13)+params(14)+y(3)*params(15));
end
