function [s, fake1, fake2, fake3, fake4] = ssr_eq_pac_ih(params, data, M_, oo_)

% Evaluates the sum of square residuals for equation eq_pac_ih.
% File created by Dynare (03-Jul-2026 18:29:07).

fake1 = 0;
fake2 = [];
fake3 = [];
fake4 = [];

M_.params(1) = params(1);
M_.params(2) = params(2);
M_.params(3) = params(3);
M_.params(4) = params(4);
M_.params(5) = params(5);
M_.params(6) = params(6);
M_.params(7) = params(7);
M_.params(8) = params(8);
M_.params(9) = params(9);

M_ = pac.update.parameters('pac_ih', M_, oo_, false);

r = data(2:end,1)-(+M_.params(9).*data(2:end,5)+M_.params(8).*data(2:end,9)+M_.params(7).*data(2:end,8)+M_.params(6).*data(2:end,7)+M_.params(5).*data(2:end,6)+M_.params(4).*data(2:end,14)+M_.params(3).*data(2:end,10)+M_.params(10).*data(2:end,13)+M_.params(1).*(data(1:end-1,15)-data(1:end-1,16))+M_.params(2).*data(2:end,4)+data(2:end,2).*M_.params(14)+M_.params(15)+data(1:end-1,2).*M_.params(16));
s = r'*r;
