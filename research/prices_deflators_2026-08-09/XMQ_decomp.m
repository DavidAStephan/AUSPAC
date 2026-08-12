% XM-Q decomposition: which of the three changes flips the sign of the CPI response to a
% monetary tightening? Compile once at REGIME=0, toggle parameters, rebuild (T,R) exactly.
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys; H=60;
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

function [T,R]=buildTR(M_, ss, n, ne)
    g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
end
function y=irfpath(T,R,rv,cs,H)
    y=zeros(H,1); x=R(:,cs); y(1)=x(rv);
    for h=2:H, x=T*x; y(h)=x(rv); end
end
function r=probe(M_,ss,n,ne,row,col,H)
    [T,R]=buildTR(M_,ss,n,ne);
    pa = 0.25*irfpath(T,R,row('pi_au'),col('eps_i'),H);       % 100bp
    sg = 100*0.25*irfpath(T,R,row('s_gap'),col('eps_i'),H);
    pc_ = 0.25*irfpath(T,R,row('pi_c'),col('eps_i'),H);
    % commodity: 10% eps_pcom
    pac = 10*irfpath(T,R,row('pi_au'),col('eps_pcom'),H);
    r = struct('pa',pa,'sg',sg,'pc',pc_,'pac',pac);
end
function show(tag,r)
    [~,q]=max(abs(r.pa));
    fprintf('%-30s pi_au: Q1 %+.4f  Q4 %+.4f  peak %+.4f @Q%d | pi_c Q4 %+.4f | s_gap peak %+.3f | 10%%pcom pi_au Q1 %+.4f peak %+.4f\n', ...
        tag, r.pa(1), r.pa(4), r.pa(q), q, r.pc(4), r.sg(find(abs(r.sg)==max(abs(r.sg)),1)), r.pac(1), max(r.pac));
end

% live XM-Q values, and the pre-XM-Q equivalents
LIVE = {'rho_pc',0.6609; 'omega_en',0.3656; 'rho_en',0.1518; 'b_ECM_en',0.0317; ...
        'omega_food',0.1171; 'rho_food',0.3667; 'b_ECM_food',0.0695};
% "off" = neutralise that change. rho_pc->0 restores no-persistence. Killing an ECM = b_ECM->0
% and the component reverting to a pure anchor+cost form is not reachable by parameters alone,
% so for energy/food we neutralise the EC speed and the level channel it drives.
fprintf('\n=== XM-Q decomposition: 100bp eps_i (monetary tightening), REGIME=0 ===\n');
fprintf('    OLD committed pin: pi_au peak -0.0632 %%/q @Q4 (disinflation).\n\n');

r=probe(M_,ss,n,ne,row,col,H); show('XM-Q live (all)',r);

set_param_value('rho_pc',0.0);
r=probe(M_,ss,n,ne,row,col,H); show('  rho_pc -> 0',r);
set_param_value('rho_pc',0.6609);

set_param_value('b_ECM_en',0.0); set_param_value('b_ECM_food',0.0);
r=probe(M_,ss,n,ne,row,col,H); show('  both CPI EC speeds -> 0',r);
set_param_value('b_ECM_en',0.0317); set_param_value('b_ECM_food',0.0695);

set_param_value('rho_pc',0.0); set_param_value('b_ECM_en',0.0); set_param_value('b_ECM_food',0.0);
r=probe(M_,ss,n,ne,row,col,H); show('  rho_pc=0 AND EC speeds=0',r);
set_param_value('rho_pc',0.6609); set_param_value('b_ECM_en',0.0317); set_param_value('b_ECM_food',0.0695);

fprintf('\n-- rho_pc sweep (everything else at XM-Q live) --\n');
for v = [0.0 0.2 0.3 0.4 0.5 0.6609]
    set_param_value('rho_pc',v);
    r=probe(M_,ss,n,ne,row,col,H);
    [~,q]=max(abs(r.pa));
    fprintf('   rho_pc=%.4f  pi_au Q1 %+.4f  Q4 %+.4f  peak %+.4f @Q%d   s_gap peak %+.3f   10%%pcom pi_au Q1 %+.4f\n', ...
        v, r.pa(1), r.pa(4), r.pa(q), q, r.sg(find(abs(r.sg)==max(abs(r.sg)),1)), r.pac(1));
end
set_param_value('rho_pc',0.6609);

fprintf('\n-- CUMULATIVE monetary disinflation (is it destroyed, or only delayed?) --\n');
fprintf('   4q-sum and 12q-sum of pi_au after 100bp, and the year-ended trough.\n');
for cfg = { {0.0,0.0888,'rho_pc=0    b_ECM_pc=0.0888  (PRE-XM-Q dynamics)'}, ...
            {0.6609,0.0888,'rho_pc=0.66 b_ECM_pc=0.0888  (XM-Q as drafted)'}, ...
            {0.6609,0.0055,'rho_pc=0.66 b_ECM_pc=0.0055  (JOINT estimate)'}, ...
            {0.6609,0.0300,'rho_pc=0.66 b_ECM_pc=0.0300'} }
    c=cfg{1}; set_param_value('rho_pc',c{1}); set_param_value('b_ECM_pc',c{2});
    r=probe(M_,ss,n,ne,row,col,H);
    ye = filter(ones(4,1),1,r.pa);          % year-ended CPI (4q rolling sum)
    [~,q]=max(abs(r.pa));
    fprintf('   %-46s peak %+.4f @Q%d | 4q-sum %+.4f | 12q-sum %+.4f | ye trough %+.4f @Q%d | s_gap pk %+.3f\n', ...
        c{3}, r.pa(q), q, sum(r.pa(1:4)), sum(r.pa(1:12)), min(ye), find(ye==min(ye),1), ...
        r.sg(find(abs(r.sg)==max(abs(r.sg)),1)));
end
set_param_value('rho_pc',0.6609); set_param_value('b_ECM_pc',0.0888);

fprintf('\n-- COMMODITY -> CPI IMPACT vs the §5.31 local-projection benchmark --\n');
fprintf('   benchmark: +0.0290 %%/q per pp (t=+3.70, 1993Q2+)  =>  +0.290 %%/q for a 10%% shock\n');
for cfg = { {0.0,'rho_pc=0 (XM-Q ECMs only)'}, {0.6609,'rho_pc=0.6609 (XM-Q full)'} }
    c=cfg{1}; set_param_value('rho_pc',c{1});
    r=probe(M_,ss,n,ne,row,col,H);
    fprintf('   %-32s 10%%pcom pi_au Q1 = %+.4f  (benchmark +0.2900)\n', c{2}, r.pac(1));
end
set_param_value('rho_pc',0.6609);

fprintf('\n-- §4.8 THE DEFECT STATISTIC: impact consumer ERPT, d pi_au(Q1) / d e_level(Q1) --\n');
fprintf('   distributed-lag benchmarks (results_cpi_erpt_timing.txt, HFCE deflator):\n');
fprintf('     impact  0.0284 (se 0.0120, full)   0.0011 (se 0.0066, 1993Q2+)\n');
fprintf('   §5.31 measured the PRE-XM-Q model at +0.095601 = 5.6 sigma above the full-sample DL.\n');
for cfg = { {0.0,0.0888,'PRE-XM-Q dynamics (rho_pc=0, b_EC=0.0888)'}, ...
            {0.6609,0.0888,'XM-Q as drafted (rho_pc=0.66, b_EC=0.0888)'}, ...
            {0.6609,0.0055,'XM-Q joint    (rho_pc=0.66, b_EC=0.0055)'} }
    c=cfg{1}; set_param_value('rho_pc',c{1}); set_param_value('b_ECM_pc',c{2});
    [T,R]=buildTR(M_,ss,n,ne);
    pa1 = irfpath(T,R,row('pi_au'),col('eps_e_perm'),3);
    el1 = irfpath(T,R,row('e_level'),col('eps_e_perm'),3);
    er  = pa1(1)/el1(1);
    fprintf('   %-46s ERPT_impact = %+.5f   (%+.2f sigma vs full-sample DL)\n', ...
        c{3}, er, (er-0.0284)/0.0120);
end
set_param_value('rho_pc',0.6609); set_param_value('b_ECM_pc',0.0888);

fprintf('\n-- b_ECM_pc sweep at rho_pc=0.6609: where does the late reflation hump take over? --\n');
set_param_value('rho_pc',0.6609);
for v = [0.0055 0.02 0.03 0.04 0.05 0.06 0.07 0.0888]
    set_param_value('b_ECM_pc',v);
    r=probe(M_,ss,n,ne,row,col,H);
    [~,q]=max(abs(r.pa));
    ye = filter(ones(4,1),1,r.pa);
    hl = log(0.5)/log(1-v);
    fprintf('   b_ECM_pc=%.4f (half-life %5.1fq)  peak %+.4f @Q%2d  Q4 %+.4f  12q-sum %+.4f  ye trough %+.4f  s_gap pk %+.3f\n', ...
        v, hl, r.pa(q), q, r.pa(4), sum(r.pa(1:12)), min(ye), r.sg(find(abs(r.sg)==max(abs(r.sg)),1)));
end
set_param_value('b_ECM_pc',0.0888);
