function y = set_auxiliary_variables(y, x, params)
%
% Computes auxiliary variables of the static model
%
y(3)=0;
y(4)=y(3);
y(5)=0;
y(6)=y(5);
y(7)=y(4)*params(16)+params(17)+y(3)*params(18);
end
