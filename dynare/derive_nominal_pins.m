% derive_nominal_pins.m -- re-derive the A8 nominal Q4 pins (pi_au, pi_w, piQ, pi_c)
% under the current parameter vector, using EXACTLY the check_bk_var linearised T/R
% IRF machinery and the 0.25/sigma monetary-shock convention. Post-promotion re-pin
% support (fix-fleet 2026-07-24); prints values for manual transcription into
% CURRENT_IRF_PINS.txt.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);

H = 200; stdv = sqrt(diag(M_.Sigma_e));
ji = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25 / stdv(ji);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);

names = {'pi_au','pi_w','piQ','pi_c'};
fprintf('\n== 100bp eps_i nominal pins (percent-class, %%/q; no x100) ==\n');
for k = 1:numel(names)
    v = gv(names{k});
    [~,pq] = max(abs(v));
    fprintf('%-6s peak %+.4f %%/q @Q%-3d ; @Q4 %+.4f %%/q\n', names{k}, v(pq), pq, v(4));
end
