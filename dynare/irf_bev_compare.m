% irf_bev_compare.m -- monetary-policy (eps_i) IRF comparison: Beveridge block OFF vs ON.
% Three configs, all REGIME=2 (HYBRID, the forward monetary-transmission presentation):
%   OFF   : BEVERIDGE=0 (production)
%   ON0   : BEVERIDGE=1, activation knobs kappa_theta=b_f_n=0 (recursive/diagnostic)
%   ON1   : BEVERIDGE=1, feedback LIVE (kappa_theta=2, b_f_n=0.05)  [reads au_pac_bevon.mod]
% IRFs are linearly rescaled to a +100bp policy shock (matches check_bk convention).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

vars = {'i_au','yhat_au','pi_au','pi_w','u_gap','u_meas_rep','ln_n_level','s_gap'};
bevvars = {'v_gap','theta_gap','f_gap','u_meas_bev'};
shk = 'eps_i';  H = 40;

% --- OFF ---
dynare au_pac.mod -DREGIME=2 -DBEVERIDGE=0 nograph nolog fast
OFF = grab(oo_, M_, vars, shk, H);

% --- ON, recursive (knobs 0) ---
dynare au_pac.mod -DREGIME=2 -DBEVERIDGE=1 nograph nolog fast
ON0 = grab(oo_, M_, [vars bevvars], shk, H);

% --- ON, feedback live ---
dynare au_pac_bevon.mod -DREGIME=2 -DBEVERIDGE=1 nograph nolog fast
ON1 = grab(oo_, M_, [vars bevvars], shk, H);

% ---- peak table ----
pk = @(x) x(find(abs(x)==max(abs(x)),1));
fprintf('\n================ +100bp eps_i IRF: peak response (REGIME=2) ================\n');
fprintf('%-12s %12s %12s %12s %14s\n','var','OFF','ON knobs=0','ON live','ON live-OFF');
for i=1:numel(vars)
    v=vars{i};
    fprintf('%-12s %12.4f %12.4f %12.4f %14.4f\n', v, pk(OFF.(v)), pk(ON0.(v)), pk(ON1.(v)), pk(ON1.(v))-pk(OFF.(v)));
end
fprintf('\n-- Beveridge objects (only exist when ON) --\n');
for i=1:numel(bevvars)
    v=bevvars{i};
    fprintf('%-12s %12s %12.4f %12.4f\n', v, '--', pk(ON0.(v)), pk(ON1.(v)));
end

% max abs diff OFF vs ON0 across core vars (should be ~0 = recursive)
d=0; for i=1:numel(vars), d=max(d, max(abs(OFF.(vars{i})-ON0.(vars{i})))); end
fprintf('\nmax|OFF - ON(knobs=0)| across core vars & horizon = %.3e  (expect ~0 -> recursive)\n', d);

% ---- figure ----
fprintf('\n-- diagnostics: impact (Q1) values under the 100bp normalization --\n');
fprintf('i_au(Q1) OFF=%.4f  yhat_au(Q1) OFF=%.4f  pi_au(Q1) OFF=%.4f\n', OFF.i_au(1), OFF.yhat_au(1), OFF.pi_au(1));

pv = {'i_au','yhat_au','pi_au','pi_w','u_meas_rep','ln_n_level'};
ttl= {'i\_au (policy rate, pp)','yhat\_au (output gap)','pi\_au (CPI infl, %/q)', ...
      'pi\_w (wage infl, %/q)','u\_meas\_rep (unemp gap, pp)','ln\_n\_level (employ gap)'};
figure('Position',[100 100 1100 620],'Color','w');
for i=1:numel(pv)
    subplot(2,3,i); hold on; grid on;
    plot(0:H-1, OFF.(pv{i}), 'k-','LineWidth',1.6);
    plot(0:H-1, ON1.(pv{i}), 'r--','LineWidth',1.6);
    title(ttl{i}); xlabel('quarters');
    if i==1, legend({'Beveridge OFF','Beveridge ON (live)'},'Location','best'); end
end
sgtitle('Monetary shock (+100bp eps\_i), REGIME=2: Beveridge OFF vs ON (kappa\_theta=2, b\_f\_n=0.05)');
print(gcf,'irf_bev_compare.png','-dpng','-r130');
fprintf('\nsaved irf_bev_compare.png\n');

% vacancy-side panel
figure('Position',[100 100 1100 300],'Color','w');
bp={'v_gap','theta_gap','f_gap'}; bt={'v\_gap (vacancies)','theta\_gap (tightness)','f\_gap (job-finding)'};
for i=1:3
    subplot(1,3,i); hold on; grid on;
    plot(0:H-1, ON1.(bp{i}),'r-','LineWidth',1.6);
    title(bt{i}); xlabel('quarters');
end
sgtitle('Beveridge objects under +100bp eps\_i (ON, live)');
print(gcf,'irf_bev_vacancy.png','-dpng','-r130');
fprintf('saved irf_bev_vacancy.png\n');

function S = grab(oo_, M_, vars, shk, H)
    ei  = find(strcmp(shk, cellstr(M_.exo_names)));
    sig = sqrt(M_.Sigma_e(ei,ei));      % one-std shock size
    sc  = 1/sig;                        % rescale to 1 unit eps_i (~100bp add to the rule)
    S = struct();
    for i=1:numel(vars)
        f = [vars{i} '_' shk];
        if isfield(oo_.irfs,f), S.(vars{i}) = sc*oo_.irfs.(f)(1:H); else S.(vars{i}) = nan(1,H); end
    end
end
