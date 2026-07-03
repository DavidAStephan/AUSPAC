function [y, T] = dynamic_1(y, x, params, steady_state, sparse_rowval, sparse_colval, sparse_colptr, T)
  y(13)=y(3);
  y(15)=y(5);
  y(16)=y(6);
  y(17)=y(7);
  y(18)=y(13)*params(13)+params(14)+y(3)*params(15);
  y(14)=x(1)+params(8)*x(7)+params(7)*x(6)+params(6)*x(5)+params(5)*x(4)+params(9)*x(3)+params(1)*(y(2)-y(1))+params(2)*y(15)+params(3)*y(16)+params(4)*y(17)+y(18);
  y(12)=x(2)+params(11)+params(10)*y(13);
  y(10)=y(1)+y(14);
  y(11)=y(2)+y(12);
end
