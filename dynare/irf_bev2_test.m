% irf_bev2_test.m -- validate the PEER-A buffer variant (BEVERIDGE=2) on a +100bp eps_i shock.
% Checks: (a) vacancy SIGN (v_gap should FALL after a contraction, unlike variant 1),
%         (b) BUFFERING (employment/unemployment response damped when the filling friction is live).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
vars = {'i_au','yhat_au','pi_w','u_meas_rep','ln_n_level','v_gap','theta_gap','q_gap'};
shk='eps_i'; H=40;

dynare au_pac.mod -DREGIME=2 -DBEVERIDGE=0 nograph nolog fast
OFF = grab(oo_,M_,vars,shk,H);
dynare au_pac.mod -DREGIME=2 -DBEVERIDGE=2 nograph nolog fast
V2R = grab(oo_,M_,vars,shk,H);            % recursive (b_fill_n=0)
dynare au_pac_bev2.mod -DREGIME=2 -DBEVERIDGE=2 nograph nolog fast
V2L = grab(oo_,M_,vars,shk,H);            % buffer live (b_fill_n=0.10)

pk=@(x) x(find(abs(x)==max(abs(x)),1));
fprintf('\n=========== +100bp eps_i : PEER-A buffer variant (BEVERIDGE=2) ===========\n');
fprintf('%-12s %12s %12s %12s\n','var','OFF','v2 knobs=0','v2 buffer-live');
for i=1:numel(vars), v=vars{i};
    fprintf('%-12s %12.4f %12.4f %12.4f\n', v, pk(OFF.(v)), pk(V2R.(v)), pk(V2L.(v)));
end
fprintf('\nSIGN CHECK  v_gap(Q1..Q6): '); fprintf('%.4f ', V2R.v_gap(1:6)); fprintf('\n');
fprintf('  (expect NEGATIVE -> vacancies FALL after a contraction = right cyclical sign)\n');
d=0; for i=1:numel(vars), d=max(d,max(abs(OFF.(vars{i})(~isnan(OFF.(vars{i})))-V2R.(vars{i})(~isnan(OFF.(vars{i})))))); end
fprintf('max|OFF - v2(knobs=0)| across shared vars = %.3e (expect ~0 -> recursive)\n', d);
fprintf('BUFFER CHECK: |u_meas_rep| peak  OFF=%.4f  v2-live=%.4f  (live smaller => damped)\n', pk(OFF.u_meas_rep), pk(V2L.u_meas_rep));

% figure
figure('Position',[100 100 1150 640],'Color','w');
pv={'yhat_au','pi_w','u_meas_rep','ln_n_level','v_gap','theta_gap'};
tt={'yhat\_au (output gap)','pi\_w (wage %/q)','u\_meas\_rep (unemp gap, pp)','ln\_n\_level (employ gap)','v\_gap (vacancies)','theta\_gap (tightness)'};
for i=1:6, subplot(2,3,i); hold on; grid on;
    plot(0:H-1,OFF.(pv{i}),'k-','LineWidth',1.5);
    plot(0:H-1,V2R.(pv{i}),'b-.','LineWidth',1.3);
    plot(0:H-1,V2L.(pv{i}),'r--','LineWidth',1.6);
    title(tt{i}); xlabel('quarters');
    if i==1, legend({'OFF','v2 knobs=0','v2 buffer-live'},'Location','best'); end
end
sgtitle('PEER-A buffer variant (BEVERIDGE=2) under +100bp eps\_i');
print(gcf,'irf_bev2_test.png','-dpng','-r130');
fprintf('saved irf_bev2_test.png\n');

function S = grab(oo_, M_, vars, shk, H)
    ei = find(strcmp(shk, cellstr(M_.exo_names)));
    sc = 1/sqrt(M_.Sigma_e(ei,ei));
    S = struct();
    for i=1:numel(vars)
        f=[vars{i} '_' shk];
        if isfield(oo_.irfs,f), S.(vars{i})=sc*oo_.irfs.(f)(1:H); else S.(vars{i})=nan(1,H); end
    end
end
