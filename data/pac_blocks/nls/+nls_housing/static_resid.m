function [residual, T_order, T] = static_resid(y, x, params, T_order, T)
if nargin < 5
    T_order = -1;
    T = NaN(0, 1);
end
[T_order, T] = nls_housing.static_resid_tt(y, x, params, T_order, T);
residual = NaN(7, 1);
    residual(1) = (y(3)) - (x(2)+params(12)+params(11)*y(4));
    residual(2) = (y(5)) - (x(1)+params(9)*x(10)+params(8)*x(9)+params(7)*x(8)+params(6)*x(7)+params(5)*x(6)+params(4)*x(5)+params(3)*x(4)+params(10)*x(3)+params(1)*(y(2)-y(1))+params(2)*y(6)+y(7));
residual(3) = y(3);
    residual(4) = (y(4)) - (y(3));
residual(5) = y(5);
    residual(6) = (y(6)) - (y(5));
    residual(7) = (y(7)) - (y(3)*params(14)+params(15)+y(3)*params(16));
end
