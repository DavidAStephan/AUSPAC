% d_rho_af_oos_sweep.m -- D fix (2026-07-27) requirement C evidence: OOS skill across the
% pre-registered rho_af grid (forecast_cfg().rho_grid = c_shock_diag4.m:73's sweep). UNTRACKED
% evidence script; writes archive/results_forecast_rho_sweep.txt only. Structurally copies
% forecast_backtest_mh.m:1-74 (Dynare solve, T,R, both obs maps, D2, t0set, covid,
% forecast_replay_loop for the 11-obs production panel) so the sweep provably runs the SAME
% harness the tracked CSV is built from -- Acceptance 4(i) checks this directly.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

map11=forecast_obsmap('production');  % 11 rows: legacy 10 + u_meas_rep<-eps_u_meas (2026-07-28)
no11=size(map11,1); oi11=cellfun(@(v)row(v),map11(:,1)); ci11=cellfun(@(s)col(s),map11(:,2)); B11=R(oi11,ci11);
assert(abs(R(row('u_meas_rep'),col('eps_u_meas'))-1)<1e-12, 'R(u_meas_rep,eps_u_meas) must be exactly 1 (2026-07-28 measurement-shock fix)');
assert(rcond(B11)>1e-7, 'production observable/shock map near-singular');

D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no11,Tn);
for k=1:no11, x=D.(map11{k,1})(:).'; if map11{k,3}, x=x/100; end; D2(k,:)=x; end

ME=load('estimation_meta.mat'); d0=ME.meta.sample_start;
qidx=@(y,q) (y-year(d0))*4 + (q-quarter(d0)) + 1;
t0set = qidx(2015,1):qidx(2023,4);
covid = qidx(2020,1):qidx(2021,4);
assert(t0set(end)+4<=Tn, 'sample too short for h=4 from the last origin');

[YP11,UV11]=forecast_replay_loop(T,R,B11,oi11,ci11,D2,ne,Tn);

CFGF=forecast_cfg();
Hset=CFGF.Hset_oos; Hmax=max(Hset);
grid=CFGF.rho_grid;
vars={'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; nv=numel(vars);
kv=cellfun(@(v)find(strcmp(map11(:,1),v),1),vars);

ng=numel(grid);
Lfull=zeros(ng,1); LexC=zeros(ng,1); nbF=zeros(ng,1); nbE=zeros(ng,1);
RM_all=cell(ng,1); RR_all=cell(ng,1); RA_all=cell(ng,1);
RR_ref=[]; RR_ref_exC=[];
for gi=1:ng
    ra=grid(gi);
    [RM,RR,RA,CNT]=forecast_eval_loop(YP11,UV11,T,R,D2,oi11,kv,t0set,covid,ra,Hset,Hmax,nv);
    RM_all{gi}=RM; RR_all{gi}=RR; RA_all{gi}=RA;
    % split 1 = full, split 2 = ex-COVID (forecast_eval_loop convention: spl=[1, 2*(~ismember)])
    cellsF = arrayfun(@(j,h) log(RM(j,h,1)/max(RR(j,h,1),1e-12)), repmat((1:nv)',1,numel(Hset)), repmat(Hset,nv,1));
    cellsE = arrayfun(@(j,h) log(RM(j,h,2)/max(RR(j,h,2),1e-12)), repmat((1:nv)',1,numel(Hset)), repmat(Hset,nv,1));
    Lfull(gi)=mean(cellsF(:)); LexC(gi)=mean(cellsE(:));
    ratF = arrayfun(@(j,h) RM(j,h,1)/max(RR(j,h,1),1e-12), repmat((1:nv)',1,numel(Hset)), repmat(Hset,nv,1));
    ratE = arrayfun(@(j,h) RM(j,h,2)/max(RR(j,h,2),1e-12), repmat((1:nv)',1,numel(Hset)), repmat(Hset,nv,1));
    nbF(gi)=sum(ratF(:)<1); nbE(gi)=sum(ratE(:)<1);
    % RW/AR1 invariance check vs ra=0.5 (rho-invariant by construction: RR,RA depend on data only)
    if abs(ra-0.5)<1e-12
        RR_ref=RR; RR_ref_exC=RR;
    end
end
% RW-invariance assertion: max over all grid points of |RR(:,:,:;ra) - RR(:,:,:;0.5)|
maxdiff=0;
for gi=1:ng
    d = max(abs(RR_all{gi}(:) - RR_ref(:)));
    maxdiff = max(maxdiff, d);
end
rw_invariant = (maxdiff < 1e-12);

fid=fopen('forecast/results_forecast_rho_sweep.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('====== D FIX: rho_af OOS-SKILL SWEEP (requirement C evidence) ======');
p('Grid = %s (forecast_cfg().rho_grid, == c_shock_diag4.m:73).', mat2str(grid));
p('Criterion: L(rho;split) = mean over 20 (var,h) cells of log(RMSE_model/RMSE_RW).');
p('RW-invariance check: max|RR(:,:,:;rho) - RR(:,:,:;0.5)| = %.3e  [%s]', maxdiff, ...
  ternary(rw_invariant,'PASS','FAIL'));
p('');
p('rho    | L_full   dL_full  | L_exCOVID  dL_exC  | nbeat_full  nbeat_exC');
p('-------|-------------------|---------------------|-------------------');
for gi=1:ng
    p('%5.2f  | %7.4f  %7.4f | %8.4f   %7.4f | %5d/20      %5d/20', grid(gi), Lfull(gi), Lfull(gi)-Lfull(grid==0.5), ...
      LexC(gi), LexC(gi)-LexC(grid==0.5), nbF(gi), nbE(gi));
end
p('');

i05 = find(abs(grid-0.5)<1e-12);
i09 = find(abs(grid-0.9)<1e-12);
[~,ibest]=min(Lfull); rho_star_full=grid(ibest);
[~,ibestE]=min(LexC); rho_star_exC=grid(ibestE);
p('rho_star_full = %.2f (L=%.4f)   rho_star_exC = %.2f (L=%.4f)', rho_star_full, Lfull(ibest), rho_star_exC, LexC(ibestE));
p('');

% 5x4 m/RW matrix printer (local function -- defined at end of file, see below)
printmat(p, RM_all{i05}, RR_all{i05}, vars, Hset, 'full', '0.50');
printmat(p, RM_all{ibest}, RR_all{ibest}, vars, Hset, 'full', sprintf('%.2f(argmin)',rho_star_full));
p('');

% --- D1-D8 branch tests ---
p('===== DECISION RULE D1-D8 (first match wins) =====');
verdict = '';
if rho_star_full <= 0.50
    p('D1 FIRES: rho_star_full=%.2f <= 0.50.', rho_star_full);
    verdict = 'ESCALATE (branch D1)';
elseif ~isempty(i09) && Lfull(i09) > Lfull(i05)
    p('D2 FIRES: L(0.90)=%.4f > L(0.50)=%.4f.', Lfull(i09), Lfull(i05));
    verdict = 'ESCALATE (branch D2)';
elseif abs(find(grid==rho_star_full,1) - find(grid==rho_star_exC,1)) > 1
    p('D3 FIRES: argmin_full=%.2f vs argmin_exCOVID=%.2f, >1 grid step apart.', rho_star_full, rho_star_exC);
    verdict = 'ESCALATE (branch D3)';
elseif nbF(ibest) < 7
    p('D4 FIRES: nbeat_full(rho*)=%d < 7.', nbF(ibest));
    verdict = 'ESCALATE (branch D4)';
elseif ismember(rho_star_full,[0.75 0.90 0.95]) && (~isempty(i09) && Lfull(i09) <= Lfull(ibest)+0.010)
    p('D5 FIRES: rho*=%.2f in {0.75,0.90,0.95} and L(0.90)=%.4f <= L(rho*)+0.010=%.4f.', rho_star_full, Lfull(i09), Lfull(ibest)+0.010);
    verdict = 'ADOPT rho_af=0.90';
elseif ismember(rho_star_full,[0.75 0.95]) && (~isempty(i09) && Lfull(i09) > Lfull(ibest)+0.010)
    p('D6 FIRES: rho*=%.2f in {0.75,0.95} and L(0.90) > L(rho*)+0.010.', rho_star_full);
    verdict = sprintf('ADOPT rho_af=%.2f', rho_star_full);
    if abs(rho_star_full-0.75)<1e-9
        p('  NOTE: rho*=0.75 -- flag min URATE margin per c_shock_diag4.txt Sec.2 pre-registered table.');
    end
elseif abs(rho_star_full-1.00)<1e-9 && (~isempty(i09) && Lfull(ibest) < Lfull(i09)-0.010)
    p('D7 FIRES: rho*=1.00 and L(1.00)=%.4f < L(0.90)-0.010=%.4f.', Lfull(ibest), Lfull(i09)-0.010);
    verdict = 'ESCALATE (branch D7)';
elseif abs(rho_star_full-1.00)<1e-9
    p('D8 FIRES: rho*=1.00 and L(1.00) >= L(0.90)-0.010 (flat top).');
    verdict = 'ADOPT rho_af=0.90';
else
    p('NO BRANCH MATCHED EXPLICITLY -- defaulting to nearest rule. rho*=%.2f.', rho_star_full);
    if ismember(rho_star_full,[0.75 0.90 0.95])
        verdict = sprintf('ADOPT rho_af=%.2f', rho_star_full);
    else
        verdict = 'ESCALATE (branch D1, fallback)';
    end
end
p('');
p('VERDICT: %s', verdict);
fclose(fid);

% ---- local functions (must follow all script statements) ----
function printmat(p, RM, RR, vars, Hset, split, label)
    p('m/RW matrix, split=%s, rho=%s:', split, label);
    p('var         | %s', sprintf('h=%-4d ', Hset));
    for j=1:numel(vars)
        row_=arrayfun(@(h) RM(j,h,1+strcmp(split,'exCOVID'))/max(RR(j,h,1+strcmp(split,'exCOVID')),1e-12), Hset);
        p('%-11s | %s', vars{j}, sprintf('%6.3f ', row_));
    end
end

function s=ternary(c,a,b)
    if c, s=a; else, s=b; end
end
