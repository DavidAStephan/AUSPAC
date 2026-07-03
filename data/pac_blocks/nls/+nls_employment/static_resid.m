function [residual, T_order, T] = static_resid(y, x, params, T_order, T)
if nargin < 5
    T_order = -1;
    T = NaN(0, 1);
end
[T_order, T] = nls_employment.static_resid_tt(y, x, params, T_order, T);
residual = NaN(9, 1);
    residual(1) = (y(3)) - (x(2)+params(11)+params(10)*y(4));
    residual(2) = (y(5)) - (x(1)+params(8)*x(7)+params(7)*x(6)+params(6)*x(5)+params(5)*x(4)+params(9)*x(3)+params(1)*(y(2)-y(1))+params(2)*y(6)+params(3)*y(7)+params(4)*y(8)+y(9));
residual(3) = y(3);
    residual(4) = (y(4)) - (y(3));
residual(5) = y(5);
    residual(6) = (y(6)) - (y(5));
    residual(7) = (y(7)) - (y(6));
    residual(8) = (y(8)) - (y(7));
    residual(9) = (y(9)) - (y(4)*params(13)+params(14)+y(3)*params(15));
end
