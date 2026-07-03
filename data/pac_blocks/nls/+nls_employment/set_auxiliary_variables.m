function y = set_auxiliary_variables(y, x, params)
%
% Computes auxiliary variables of the static model
%
y(3)=0;
y(4)=y(3);
y(5)=0;
y(6)=y(5);
y(7)=y(6);
y(8)=y(7);
y(9)=y(4)*params(13)+params(14)+y(3)*params(15);
end
