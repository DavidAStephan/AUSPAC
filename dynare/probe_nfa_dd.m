% probe_nfa_dd.m -- the dd-gateway external-balance probe (REGIME=0).
% Question (handoff NEXT_STEP_dd_gateway): under a non-uniform export trend (g_x>g_m),
% does the external accumulator nfa_gdp / tb_gap REVERT (bounded I(1)) or DRIFT/EXPLODE (I(2))?
% The check_bk_var gate does NOT report these, so this probe builds the backward transition
% T,R and inspects the long-horizon (600q) tail of tb_gap and nfa_gdp under the shocks that
% stress the trade balance: eps_i (monetary), eps_wdr (PERMANENT world-demand, random-walk
% level shift -> permanently higher exports), eps_s (FX), eps_q (domestic demand).
% Also reports the DETERMINISTIC steady-state increment of nfa_gdp (the pure-drift test).
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "probe_nfa_dd"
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
T = -(J0 \ Jm1);  R = -(J0 \ Jexo);
stdv = sqrt(diag(M_.Sigma_e));
gr  = @(v) find(strcmp(M_.endo_names,v),1);
ge  = @(v) find(strcmp(M_.exo_names,v),1);

% ---- (1) DETERMINISTIC SS increment of nfa_gdp: tb_gap_ss, inc_out_gap_ss, nfa increment ----
% At dr.ys the static residual holds; read the SS values of the external block.
ssval = @(v) ys(gr(v));
L = {};
L{end+1} = '================ dd-GATEWAY nfa_gdp / tb_gap PROBE (REGIME=0) ================';
L{end+1} = sprintf('drift params: g_world=%.4f  g_x=%.4f  g_m=%.4f  g_y=%.4f', ...
    M_.params(strcmp(M_.param_names,'g_world')), M_.params(strcmp(M_.param_names,'g_x')), ...
    M_.params(strcmp(M_.param_names,'g_m')),     M_.params(strcmp(M_.param_names,'g_y')));
L{end+1} = sprintf('DETERMINISTIC SS: tb_gap=%.3e  inc_out_gap=%.3e  x_gap=%.3e  nfa_gdp=%.3e', ...
    ssval('tb_gap'), ssval('inc_out_gap'), ssval('x_gap'), ssval('nfa_gdp'));
L{end+1} = '  (tb_gap_ss=0 => nfa_gdp deterministic increment = 0 => NO linear drift / NOT I(2), regardless of g_x vs g_m)';

% ---- (2) long-horizon IRF tail for tb_gap, nfa_gdp under the stressing shocks ----
H = 600;
probes = {'eps_i',0.25; 'eps_wdr',1.0; 'eps_s',1.0; 'eps_q',1.0};   % size in std units below
watch  = {'yhat_au','tb_gap','nfa_gdp','x_gap','s_gap'};
L{end+1} = sprintf('\nLong-horizon (H=%d) IRF tail -- impulse = 1 std (eps_i scaled to 100bp):', H);
L{end+1} = sprintf('  %-9s %-9s %12s %6s %12s %12s %10s', 'shock','var','peak','@Q','end','end-50','|d_tail|');
for k = 1:size(probes,1)
    jk = ge(probes{k,1}); if isempty(jk), continue; end
    sc = 1; if strcmp(probes{k,1},'eps_i'), sc = 0.25/stdv(jk); end   % 100bp normalization for monetary
    Y = zeros(n,H); Y(:,1) = R(:,jk)*stdv(jk)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
    for w = 1:numel(watch)
        r0 = gr(watch{w}); if isempty(r0), continue; end
        s = Y(r0,:)*100;  [pk,pq] = max(abs(s));
        endv = s(end); end50 = s(end-50); dtail = abs(endv-end50);
        L{end+1} = sprintf('  %-9s %-9s %+12.4f %6d %+12.4f %+12.4f %10.2e', ...
            probes{k,1}, watch{w}, s(pq), pq, endv, end50, dtail);
    end
    L{end+1} = '  ----';
end
L{end+1} = 'READ: tb_gap & x_gap should REVERT to ~0 (stationary). nfa_gdp may settle at a CONSTANT';
L{end+1} = '(bounded I(1): |d_tail|->0 means it stopped moving = converged, NOT drifting). A non-zero |d_tail|';
L{end+1} = 'that stays large => still drifting => I(2)/explosive. eps_wdr is the PERMANENT world-demand test.';
L{end+1} = '==============================================================================';
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('probe_nfa_dd_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
