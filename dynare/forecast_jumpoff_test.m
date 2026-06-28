% forecast_jumpoff_test.m -- FORECASTING P1: which jump-off construction projects stably?
% The full smoothed state is corrupted by inflated unobserved accumulators (forecast_p0_report.txt).
% Compare four jump-off constructions, each projected through the verified decision-rule engine (simult_):
%   A  full smoothed state                     (the corrupted baseline; expected to explode)
%   B  DATA for the 10 observed, 0 elsewhere    (seed only what we observe; assume rest at baseline)
%   C  SMOOTHED for the 10 observed, 0 elsewhere (smoother's sane observed estimates; rest baseline)
%   D  smoothed, but any |value|>CLIP set to 0  (keep well-behaved states, drop the inflated ones)
% Reports, per variant: yhat_au path, max|yhat_au| over H (bounded?), GDP growth -> trend? Writes report.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);

% --- scaled data (10 observables; NO anchors) ---
D = load(fullfile(HERE,'estimation_data.mat'));
fracv = {'yhat_au','yhat_us','dln_c','dln_ib','dy_bar_gap'};   % fraction-class -> /100 to model units
for k=1:numel(fracv), D.(fracv{k})=D.(fracv{k})/100; end
save(fullfile(HERE,'estimation_data_scaled.mat'),'-struct','D');

try, eval('dynare au_pac.mod -DOPS=1 -DREGIME=0 nograph nolog'); catch ME, err=ME.message; end

fid=fopen(fullfile(HERE,'forecast_jumpoff_test.txt'),'w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('============ FORECASTING P1: JUMP-OFF CONSTRUCTION COMPARISON ============');
if ~exist('oo_','var')||~isfield(oo_,'SmoothedVariables'), p('FAIL: smoother did not run.'); fclose(fid); return; end

n=M_.endo_nbr; ne=M_.exo_nbr; SV=oo_.SmoothedVariables;
row=@(v) find(strcmp(M_.endo_names,v),1);
obsnames = {'yhat_au','pi_au','i_au','yhat_us','pi_us','pi_w','dln_c','dln_ib','i_10y','dy_bar_gap'};
g_y = M_.params(strcmp(M_.param_names,'g_y'));

% smoothed full state at T
ysm = zeros(n,1);
for i=1:n, nm=M_.endo_names{i}; if isfield(SV,nm), v=SV.(nm); ysm(i)=v(end); end; end

% A: full smoothed
yA = ysm;
% B: DATA for the 10 observed (model units = the scaled series' last value), 0 elsewhere
yB = zeros(n,1);
for k=1:numel(obsnames), nm=obsnames{k}; r=row(nm); if ~isempty(r) && isfield(D,nm), yB(r)=D.(nm)(end); end; end
% C: SMOOTHED for the 10 observed, 0 elsewhere
yC = zeros(n,1);
for k=1:numel(obsnames), r=row(obsnames{k}); if ~isempty(r), yC(r)=ysm(r); end; end
% D: smoothed clipped at CLIP
CLIP = 5; yD = ysm; yD(abs(yD)>CLIP)=0;

variants = {'A full-smoothed', yA; 'B data-seeded', yB; 'C smoothed-obs-only', yC; sprintf('D clipped(|.|>%g)',CLIP), yD};
ex0 = zeros(16, ne); H=16;
p('engine: native simult_ (decision-rule state-space); H=%d; trend GDP growth = %.2f%% ann.', H, g_y*4);
p('');
p('%-22s %8s | %8s %8s %8s %8s | %10s %9s  verdict', 'jump-off','yhat@T','T+1','T+4','T+8','T+16','max|yhat|','gdp@T8');
for v=1:size(variants,1)
    y0=variants{v,2};
    try
        Y=simult_(M_,options_,y0,oo_.dr,ex0,1);
        yq=Y(row('yhat_au'),:)*100; lq=Y(row('ln_Q'),:); gq=(g_y+[0 diff(lq)]*100)*4;
        mx=max(abs(yq)); bounded = mx<10; revert = abs(yq(end))<0.5*max(abs(yq))+1e-9;
        vd='EXPLODE'; if bounded&&revert, vd='OK'; elseif bounded, vd='bounded'; end
        p('%-22s %8.3f | %8.3f %8.3f %8.3f %8.3f | %10.3f %9.2f  %s', variants{v,1}, yq(1),yq(2),yq(5),yq(9),yq(17), mx, gq(9), vd);
    catch ME2
        p('%-22s  simult_ failed: %s', variants{v,1}, ME2.message);
    end
end
p('');
p('READ: the winner is BOUNDED (max|yhat|<10) AND reverting AND GDP growth -> ~%.1f%% trend. That jump-off', g_y*4);
p('construction is the P1 foundation (no full-state smoother dependence; uses only the sane observed states).');
p('=========================================================================');
fclose(fid);
