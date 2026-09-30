% diag_esat_irf.m -- standalone IRFs of the E-SAT belief companion (paper 3.1 exhibit)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption.mod nograph nolog
[A0,~,AR,~] = get_companion_matrix('esat_consumption','var');
names = M_.var.esat_consumption.list_of_variables_in_companion_var;
names = cellfun(@(x) strtrim(char(x)), names, 'UniformOutput', false);
k = numel(names);
if ndims(AR)==3, AR1=AR(:,:,1); else, AR1=AR; end
Phi = (isempty(A0)*eye(k) + ~isempty(A0)*1) ; %#ok<NASGU>
if isempty(A0), A0 = eye(k); end
Phi = A0(1:k,1:k) \ AR1(1:k,1:k);
H = 40;
imp = {'i_gap', 0.25, '100bp belief cash-rate'; 'yhat_nm', 1.00, '1% belief non-mining gap'};
sel = {'yhat_nm','i_gap','pi_au_gap','u_gap','c_hat','yh_ratio_hat'};
for s = 1:size(imp,1)
    x = zeros(k,1); x(strcmp(names, imp{s,1})) = imp{s,2};
    P = zeros(k,H); P(:,1) = x;
    for t = 2:H, P(:,t) = Phi*P(:,t-1); end
    fprintf('\nIMPULSE %s (%s):\n%-14s %9s %5s %9s %9s\n', imp{s,1}, imp{s,3}, 'state','peak','@Q','Q8','Q20');
    for v = 1:numel(sel)
        r = P(strcmp(names, sel{v}), :);
        [~,ip] = max(abs(r));
        fprintf('%-14s %+9.4f %5d %+9.4f %+9.4f\n', sel{v}, r(ip), ip, r(8), r(20));
    end
end
fprintf('\nmax|eig(Phi)| = %.4f\n', max(abs(eig(Phi))));
