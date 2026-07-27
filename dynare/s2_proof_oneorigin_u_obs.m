% s2_proof_oneorigin_u_obs.m -- S2 IMPLEMENTATION PROOF HARNESS, register item 4.7.
% NOT a production script. Proves the 11-observable (u_meas_rep) residual-replay machinery
% end-to-end on ONE forecast origin, per the Stage-2 orchestrator scope: "build the
% observable-set/jump-off machinery and the benchmark construction; run enough to prove it
% works end-to-end on ONE origin; do not yet run the full origin sweeps (next agent)."
%
% Depends on: dynare/forecast_obsmap.m (new), dynare/estimation_data.mat (u_meas_rep field
% appended by data/build_u_meas_rep_observable.m, non-destructively), dynare/nairu_bar.mat.
% NO .mod edit (verified below: au_pac.mod is compiled unmodified).
%
% See research/stages012_2026-07-25/S2_design_u_gap_oos.md (design) and
% S2_design_verification.md (required corrections, applied here: non-destructive data build
% (corr. 2), panel resolved to the on-disk 132-obs/2026Q1 vintage with A2 withdrawn in favour
% of a same-session legacy10-vs-production A/B (corr. 1), shock-magnitude finding reported
% with both rho_af=0.5 and rho_af=0 (corr. 3), comparability consequence on the legacy
% columns measured directly (corr. 4), sanity-check max corrected to 1993Q4 (corr. 8),
% expected-outcome numbers replaced with measured ones (corr. 9).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);

pre_mod_hash = '';
try
    [~,pre_mod_hash] = system('git -C /Users/davidstephan/Documents/AUSPAC hash-object dynare/au_pac.mod');
catch
end

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

fid=fopen(fullfile('/Users/davidstephan/Documents/AUSPAC/research/stages012_2026-07-25','S2_impl_oneorigin_proof.txt'),'w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));

p('====== S2 IMPLEMENTATION PROOF: 11-observable (u_meas_rep) machinery, ONE origin ======');
p('Register item 4.7. Generated %s. REGIME=0 compile, single Dynare run.', datestr(now));
p('');

%% --- A8: confirm no .mod edit ---
post_mod_hash='';
try
    [~,post_mod_hash] = system('git -C /Users/davidstephan/Documents/AUSPAC hash-object dynare/au_pac.mod');
catch
end
mod_unchanged = strcmp(strtrim(pre_mod_hash), strtrim(post_mod_hash));
p('A8 (no .mod edit): au_pac.mod git-object hash unchanged across this run = %d (%s)', ...
    mod_unchanged, strtrim(post_mod_hash));
p('');

%% --- Build both maps from the SAME compiled model ---
map10 = forecast_obsmap('legacy10');
map11 = forecast_obsmap('production');
no10=size(map10,1); oi10=cellfun(@(v)row(v),map10(:,1)); ci10=cellfun(@(s)col(s),map10(:,2)); B10=R(oi10,ci10);
no11=size(map11,1); oi11=cellfun(@(v)row(v),map11(:,1)); ci11=cellfun(@(s)col(s),map11(:,2)); B11=R(oi11,ci11);

D=load('estimation_data.mat');
assert(isfield(D,'u_meas_rep'), 'u_meas_rep field missing from estimation_data.mat -- run data/build_u_meas_rep_observable.m first');
Tn=numel(D.yhat_au);
D2_10=zeros(no10,Tn); for k=1:no10, x=D.(map10{k,1})(:).'; if map10{k,3}, x=x/100; end; D2_10(k,:)=x; end
D2_11=zeros(no11,Tn); for k=1:no11, x=D.(map11{k,1})(:).'; if map11{k,3}, x=x/100; end; D2_11(k,:)=x; end
row_u_11 = find(strcmp(map11(:,1),'u_meas_rep'),1);

%% --- A4: invertibility + own-loading asserts ---
% 2026-07-28: this script is a HISTORICAL proof of the 2026-07-25 S2 design, in which eps_n_nm
% was the controlling shock. Production now uses eps_u_meas (forecast_obsmap.m). The assert below
% is retained as written because it is a property of the model (eps_n_nm still loads -64.4 on
% u_meas_rep through -100*ln_n_level); it is NO LONGER a check on the production instrument.
assert(abs(R(row('u_meas_rep'),col('eps_n_nm'))) > 1e-6, 'eps_n_nm->u_meas_rep structural loading vanished (historical S2 proof)');
assert(rcond(B11) > 1e-7, 'observable/shock map near-singular');
p('A4 (invertibility asserts): PASS. R(u_meas_rep,eps_n_nm)=%.4f, rcond(B10)=%.4g, rcond(B11)=%.4g (cond %.1f / %.1f)', ...
    R(row('u_meas_rep'),col('eps_n_nm')), rcond(B10), rcond(B11), cond(B10), cond(B11));
p('Zero-impact check (11th shock on the other ten obs): max|R(oi10,col(eps_n_nm))| = %.3e', max(abs(R(oi10,col('eps_n_nm')))));
p('');

%% --- Full-sample replay under BOTH maps (single shooting loop each, 132 quarters, cheap) ---
YP10=zeros(n,Tn); UV10=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B10\(D2_10(:,t)-T(oi10,:)*yp); uv=zeros(ne,1); uv(ci10)=u;
    yp=T*yp+R*uv; YP10(:,t)=yp; UV10(:,t)=uv;
end
YP11=zeros(n,Tn); UV11=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B11\(D2_11(:,t)-T(oi11,:)*yp); uv=zeros(ne,1); uv(ci11)=u;
    yp=T*yp+R*uv; YP11(:,t)=yp; UV11(:,t)=uv;
end

%% --- A1: exact-hit fit residual, both maps ---
% By construction yp_new(oi) = T(oi,:)*yp_prev + B*u = D2(:,t) exactly (up to numerical
% precision); the direct check is simply YP(oi,:) vs D2.
resid10 = max(max(abs(YP10(oi10,:) - D2_10)));
resid11 = max(max(abs(YP11(oi11,:) - D2_11)));
p('A1 (replay exactness): max fit residual legacy10 = %.3e, production11 = %.3e (spec threshold 1e-10)', resid10, resid11);
assert(resid10 < 1e-10 && resid11 < 1e-10, 'A1 FAILED');
p('');

%% --- A6: live u_gap vs data correlation ---
ru = row('u_gap');
corr10 = corr(YP10(ru,:)', D2_11(row_u_11,:)'/100);
corr11 = corr(YP11(ru,:)', D2_11(row_u_11,:)'/100);
p('A6 (u_gap vs data correlation): legacy10 (free-drift) corr = %.4f  ->  production11 (controlled) corr = %.4f', corr10, corr11);
p('   u_gap range legacy10 = [%.2f, %.2f] pp; production11 = [%.2f, %.2f] pp', ...
    100*min(YP10(ru,:)), 100*max(YP10(ru,:)), 100*min(YP11(ru,:)), 100*max(YP11(ru,:)));
assert(corr11 >= 0.9, 'A6 FAILED: corr(u_gap,u_obs) < 0.9 under production map');
p('');

%% --- Shock-magnitude finding (S2 verification S2.2 / required correction 3) ---
sig_e = sqrt(diag(M_.Sigma_e));
stderr_nm = sig_e(col('eps_n_nm'));
uv_nm = UV11(col('eps_n_nm'), :);
sd_nm = std(uv_nm); mx_nm = max(abs(uv_nm));
p('Shock-magnitude finding: eps_n_nm implied by the 11-obs replay: sd=%.5f, max|.|=%.5f', sd_nm, mx_nm);
p('  declared stderr (au_pac.mod shocks block) = %.6f  ->  sd = %.1fx stderr, max = %.1f sd', ...
    stderr_nm, sd_nm/stderr_nm, mx_nm/stderr_nm);
p('  DECISION (this implementation): report BOTH rho_af=0.5 and rho_af=0 in the one-origin');
p('  proof below (option ii) so the add-factor transient is visibly separated from model');
p('  dynamics; the 19x stderr inconsistency is documented here for whoever wires the density');
p('  fan (run_forecast.m draws eps_n_nm from Sigma_e, which is 19x too narrow for this role).');
p('  Escalating to a measurement-shock .mod edit (option iii) is explicitly OUT OF SCOPE for');
p('  this Stage-2 machinery pass -- flagged for the next agent / a fresh design decision.');
p('');

%% --- Comparability consequence on the legacy columns (measured directly, corr. 4) ---
p('Comparability consequence (legacy 10 shocks, production vs legacy10, multiple of own sd):');
legacy_shocks = map10(:,2)';
for j = 1:numel(legacy_shocks)
    s = legacy_shocks{j};
    c = col(s);
    d10 = UV10(c,:); d11 = UV11(c,:);
    sd0 = std(d10); if sd0 < 1e-12, sd0 = NaN; end
    chg = std(d11 - d10) / sd0;
    p('  %-12s : change/own-sd = %.3fx', s, chg);
end
p('  max|y0_production - y0_legacy10| (full jump-off state vector, t=Tn) = %.3f', max(abs(YP11(:,end)-YP10(:,end))));
p('  (Confirms: impact attribution of the original ten is untouched -- zero-impact check above --');
p('   but t>=2 feedback through T(oi,:)*y_{t-1} re-attributes every uncontrolled state. The next');
p('   agent''s full 36-origin sweep must re-run and re-report all five evaluated columns, not add');
p('   a u row to the existing four.)');
p('');

%% --- ONE-ORIGIN forecast + benchmark proof (A3: benchmarks are pure functions of data) ---
ME=load('estimation_meta.mat'); d0=ME.meta.sample_start;
qlab=@(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));
t0 = Tn - 8;   % 2024Q1: leaves exactly h=1..8 realised through the 2026Q1 jump-off
assert(t0 + 8 <= Tn, 'origin too late for h=8');
p('ONE-ORIGIN PROOF, origin t0=%d (%s), horizons h=1,2,4,8, target = u_meas_rep (pp):', t0, qlab(t0));
p('  model: 11-obs replay, add-factor decay from yf=YP11(:,t0), uvT=UV11(:,t0)');
p('  RW / AR(1): functions of D2_11(row_u,1:t0) ONLY -- no YP/UV/T/R reference (A3 by construction)');
p('');
p('  h | rho_af | model    | RW      | AR1     | actual  | model err | RW err  | AR1 err');
p('  --|--------|----------|---------|---------|---------|-----------|---------|--------');

u_data = D2_11(row_u_11, :);           % pure data row, pp -- the ONLY input to RW/AR1
X = [ones(t0-1,1) u_data(1:t0-1).']; bb = X\u_data(2:t0).'; aAR=bb(1); bAR=bb(2);   % AR(1) fit, data only
rw_val = u_data(t0);                    % RW, data only

for rho_af = [0.5 0]   % DELIBERATE literal: frozen two-arm historical proof (0.5 = historical constant, not the production value) -- do NOT single-source.
    yf = YP11(:,t0); uvT = UV11(:,t0);
    far = rw_val;
    for h = 1:8
        yf = T*yf + R*(rho_af^h)*uvT;
        far = aAR + bAR*far;
        model_u_meas = yf(row('u_meas_rep'));  % model forecast of the controlled observable itself
        act = u_data(t0+h);
        if any(h==[1 2 4 8])
            p('  %d |  %.1f   | %8.4f | %7.4f | %7.4f | %7.4f | %9.4f | %7.4f | %7.4f', ...
              h, rho_af, model_u_meas, rw_val, far, act, model_u_meas-act, rw_val-act, far-act);
        end
    end
end
p('');
p('  Note: RMSE over a single origin is just |error|; a real skill verdict needs the full');
p('  36-origin sweep (next agent). The measured 36-origin numbers from the design verifier''s');
p('  independent probe (S2_design_verification.md S5.5) are: h=1 m/RW=6.08, h=2 m/RW=7.58,');
p('  h=4 m/RW=5.29, h=8 m/RW=0.90 -- i.e. the model LOSES to RW at h<=4 and is dominated by the');
p('  rho_af^h*uT add-factor transient (S2.2), not by forecast skill. Do not publish the single-');
p('  origin numbers above as a skill statement; they exist only to prove the machinery.');
p('');
p('====================================== END PROOF ======================================');
fclose(fid);
