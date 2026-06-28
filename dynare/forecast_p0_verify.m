% forecast_p0_verify.m -- FORECASTING P0 foundations verification (2026-06-28).
% Proves the jump-off + unconditional forward-projection + level-reconstruction harness on the
% CURRENT production model (REGIME=0). Pipeline:
%   1. build estimation_data_scaled.mat (mirror run_ops_layer.m units fix)
%   2. run the Kalman calib_smoother (OPS=1, REGIME=0) -> smoothed states/shocks
%   3. extract the JUMP-OFF state = smoothed value of every endogenous var at the last obs
%   4. build the backward transition T,R (the check_bk_var g1 method) and project H q forward (shocks=0)
%   5. sanity-check (max|eig(T)|<=1, gaps revert) + demonstrate ln_Q growth/level reconstruction
% Writes forecast_p0_report.txt. PRODUCTION (OPS=0) untouched.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE = '/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);

% --- 1. scaled data (5 fraction-class observables /100; mirrors run_ops_layer.m) ---
D = load(fullfile(HERE,'estimation_data.mat'));
fracvars = {'yhat_au','yhat_us','dln_c','dln_ib','dy_bar_gap'};
for k=1:numel(fracvars), if isfield(D,fracvars{k}), D.(fracvars{k})=D.(fracvars{k})/100; end; end
% P0.5 anchored observations: data = 0 (SS), length-matched. Real gap series swap in later.
Tn = numel(D.yhat_au);
for v = {'s_gap','u_gap','pcom_gap','ph_gap','wealth_gap','nfa_gdp'}, D.(v{1}) = zeros(Tn,1); end
save(fullfile(HERE,'estimation_data_scaled.mat'),'-struct','D');

% --- 2. run the smoother (OPS=1) ---
try, eval('dynare au_pac.mod -DOPS=1 -DREGIME=0 nograph nolog'); catch ME, smoErr=ME.message; end

% logging to file + console (defined AFTER dynare so it survives any workspace clear)
fid = fopen('/Users/davidstephan/Documents/AUSPAC/dynare/forecast_p0_report.txt','w');
p = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
p('================ FORECASTING P0 VERIFICATION (REGIME=0) ================');

if ~exist('oo_','var') || ~isfield(oo_,'SmoothedVariables')
    p('FAIL: calib_smoother did not complete.');
    if exist('smoErr','var'), p('  error: %s', smoErr); end
    fclose(fid); return;
end

n = M_.endo_nbr; ne = M_.exo_nbr;
SV = oo_.SmoothedVariables; svf = fieldnames(SV); Tsmpl = numel(SV.(svf{1}));
p('1. SMOOTHER: completed. %d endo, %d shocks, %d smoothed-var fields, sample T=%d.', n, ne, numel(svf), Tsmpl);

% --- 3. jump-off state: smoothed value of every endo var at the last obs (default 0 if absent) ---
y0 = zeros(n,1); nmiss = 0; miss = {};
for i=1:n
    nm = M_.endo_names{i};
    if isfield(SV,nm), v=SV.(nm); y0(i)=v(end);
    else, nmiss=nmiss+1; if numel(miss)<12, miss{end+1}=nm; end; end
end
p('2. JUMP-OFF: state at period T extracted. %d/%d endo in SmoothedVariables (%d defaulted to 0).', n-nmiss, n, nmiss);
if nmiss>0, p('   (defaulted sample: %s ...)', strjoin(miss,', ')); end

% --- 4. backward transition T,R + forward projection ---
ss = oo_.dr.ys;
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jp1=g1(:,2*n+1:3*n); Jexo=g1(:,3*n+1:3*n+ne);
backward = max(abs(Jp1(:)))<1e-10;
T = -(J0\Jm1); R = -(J0\Jexo); maxeig = max(abs(eig(T)));
p('3. TRANSITION: backward=%d, max|eig(T)|=%.6f  [forecast-stable iff <=1].', backward, maxeig);

H = 16; Yf = zeros(n,H+1); Yf(:,1)=y0;       % col 1 = period T (jump-off); cols 2..H+1 = T+1..T+H
for h=2:H+1, Yf(:,h)=T*Yf(:,h-1); end
row = @(v) find(strcmp(M_.endo_names,v),1);
isPct = @(v) startsWith(v,'pi')||startsWith(v,'i_');
dsc = @(v) Yf(row(v),:) * (1 + 99*~isPct(v));   % fraction(x100) vs percent(x1)

p('');
p('4. UNCONDITIONAL FORECAST from jump-off (gap/deviation units; H=%d q):', H);
p('   %-10s %9s | %8s %8s %8s %8s %8s  revert?', 'var','jump@T','T+1','T+2','T+4','T+8','T+16');
hv = {'yhat_au','pi_au','i_au','pi_w','dln_c','dln_ib','s_gap','u_gap'};
for k=1:numel(hv)
    if isempty(row(hv{k})), continue; end
    x=dsc(hv{k}); rv = abs(x(end)) < 0.25*max(abs(x))+1e-9;
    rc='N'; if rv, rc='Y'; end
    p('   %-10s %9.4f | %8.4f %8.4f %8.4f %8.4f %8.4f  %s', hv{k}, x(1),x(2),x(3),x(5),x(9),x(17), rc);
end

% --- 4b. Dynare-native decision-rule projection (proper state-space) -- the right engine test ---
g_y = M_.params(strcmp(M_.param_names,'g_y'));
p('');
try
    ex0 = zeros(H, ne);
    Ysim = simult_(M_, options_, y0, oo_.dr, ex0, 1);   % n x (H+1), declaration order
    ysq = Ysim(row('yhat_au'),:)*100; lqs = Ysim(row('ln_Q'),:); gqs = g_y + [0 diff(lqs)]*100;
    p('4b. NATIVE simult_ (decision-rule state-space) from the SAME jump-off:');
    p('   yhat_au:  jump %8.3f | T+1 %8.3f  T+2 %8.3f  T+4 %8.3f  T+8 %8.3f  T+16 %8.3f', ysq(1),ysq(2),ysq(3),ysq(5),ysq(9),ysq(17));
    p('   GDP grw ann: T+1 %7.2f  T+4 %7.2f  T+8 %7.2f  T+16 %7.2f  [trend %.2f]', gqs(2)*4,gqs(5)*4,gqs(9)*4,gqs(17)*4, g_y*4);
    p('   [if simult_ is bounded/reverting while the T/R section above explodes -> the full-vector T/R is the');
    p('    wrong forecast engine; use the decision-rule state-space / native forecast.]');
catch ME2
    p('4b. native simult_ failed: %s', ME2.message);
end

% --- 5. LEVEL/GROWTH reconstruction demo: real-GDP growth = g_y + d(ln_Q deviation) ---
lnQ = Yf(row('ln_Q'),:); dlnQ=[0 diff(lnQ)]; gq = g_y + dlnQ*100;
p('');
p('5. LEVEL/GROWTH RECONSTRUCTION (real GDP q/q growth = g_y(%.2f) + d(ln_Q dev)):', g_y);
for h=[2 3 5 9 17], p('      T+%-2d : %6.3f %%/q  (%.2f%% ann)', h-1, gq(h), gq(h)*4); end
p('   [SANE iff growth converges to trend g_y*4 = %.2f%% ann as the gap closes].', g_y*4);

% --- 6. smoothed-state magnitude diagnostic: do OBSERVED states track while UNOBSERVED inflate? ---
p('');
p('6. SMOOTHED-STATE MAGNITUDE (std over sample & jump-off value; fraction-class x100):');
diagv = {'yhat_au','pi_au','i_au','pi_w','dln_c','dln_ib', 's_gap','u_gap','pcom_gap','ph_gap','wealth_gap','prop_H_real_gap','nfa_gdp'};
obsmk = [1 1 1 1 1 1, 0 0 0 0 0 0 0];
for k=1:numel(diagv)
  if ~isfield(SV,diagv{k}), continue; end
  s = SV.(diagv{k}); sc = 1+99*~(startsWith(diagv{k},'pi')||startsWith(diagv{k},'i_'));
  tag='unobserved'; if obsmk(k), tag='OBSERVED  '; end
  p('   %-16s std=%11.3f  jump@T=%11.3f   [%s]', diagv{k}, std(s)*sc, s(end)*sc, tag);
end
p('   [DIAGNOSIS: if OBSERVED are O(1-5) but unobserved are O(100-1000), the smoother is inflating the');
p('    unidentified unobserved states (the calibrated-not-jointly-estimated fit problem) -> a full-state');
p('    jump-off is corrupted and the naive projection explodes. Fix = model-consistent jump-off + route B.]');

okv = backward && maxeig<=1+1e-6 && (n-nmiss)>0; vs='FAIL'; if okv, vs='PASS'; end
p('');
p('VERDICT: smoother=1 jumpoff=%d backward=%d stable=%d => P0 core %s', (n-nmiss)>0, backward, maxeig<=1+1e-6, vs);
p('========================================================================');
fclose(fid);
