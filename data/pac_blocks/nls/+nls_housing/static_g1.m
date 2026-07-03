function [g1, T_order, T] = static_g1(y, x, params, sparse_rowval, sparse_colval, sparse_colptr, T_order, T)
if nargin < 8
    T_order = -1;
    T = NaN(0, 1);
end
[T_order, T] = nls_housing.static_g1_tt(y, x, params, T_order, T);
g1_v = NaN(15, 1);
g1_v(1)=params(1);
g1_v(2)=(-params(1));
g1_v(3)=1;
g1_v(4)=1;
g1_v(5)=(-1);
g1_v(6)=(-(params(14)+params(16)));
g1_v(7)=(-params(11));
g1_v(8)=1;
g1_v(9)=1;
g1_v(10)=1;
g1_v(11)=(-1);
g1_v(12)=(-params(2));
g1_v(13)=1;
g1_v(14)=(-1);
g1_v(15)=1;
g1 = sparse(sparse_rowval, sparse_colval, g1_v, 7, 7);
end
