function [y, T] = dynamic_1(y, x, params, steady_state, sparse_rowval, sparse_colval, sparse_colptr, T)
  y(11)=y(3);
  y(13)=y(5);
  y(10)=x(2)+params(12)+params(11)*y(11);
  y(14)=y(10)*params(14)+params(15)+y(3)*params(16);
  y(12)=x(1)+params(9)*x(10)+params(8)*x(9)+params(7)*x(8)+params(6)*x(7)+params(5)*x(6)+params(4)*x(5)+params(3)*x(4)+params(10)*x(3)+params(1)*(y(2)-y(1))+params(2)*y(13)+y(14);
  y(9)=y(2)+y(10);
  y(8)=y(1)+y(12);
end
