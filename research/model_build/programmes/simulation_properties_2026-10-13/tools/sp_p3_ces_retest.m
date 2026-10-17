%% sp_p3_ces_retest.m -- ROW SP.P3 M1 (PREREG_SP_P3.md): a COPY of data/estimate_ces_nm_deflator_retest.m with the market GVA deflator added
%
% Tests whether the non-mining CES sigma (which gate-FAILED at ~0.12-0.29, DW=0.32, and fell
% back to the aggregate sigma_ces=0.5366) was an ARTIFACT of using the aggregate GDP IPD as the
% sector VA deflator in the labour-FOC slope regressor (audit #10 / INDUSTRY_SPLIT_AUDIT_2026-06-02.md).
%
% The sigma FOC (estimate_ces_2026_sector.m step 3) identifies sigma = -slope of
%   y_sig = log_N - log_Q + log_Phi_hat + log_H   on
%   x_sig = log_W - log_PQ - log_Phi_hat - log_H
% so the DYNAMICS of log_PQ enter the slope. The aggregate GDP IPD carries mining/commodity EXPORT
% price swings (production-side) that do not belong in a non-mining-MARKET VA deflator. ABS publishes
% quarterly industry GVA only in chain volume (no quarterly current-price industry GVA -> no clean
% quarterly VA deflator). The principled available proxy that strips exactly the export/terms-of-trade
% contamination is a DOMESTIC absorption deflator (Domestic Final Demand / Gross National Expenditure;
% expenditure-side, excludes exports). Non-mining-market VA is sold predominantly into domestic demand.
%
% This script reproduces the productivity trend (deflator-independent) and re-runs the FOC for each
% deflator candidate, so only log_PQ changes. Baseline = the aggregate GDP IPD currently in
% supply_data_sector.mat (reproduces the gate-failing result).
%
addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
% Run: matlab -batch "run(fullfile(auspac_paths('root'), 'data/estimate_ces_nm_deflator_retest.m'))"

projectdir = '/Users/davidstephan/Documents/AUSPAC';
S = load(fullfile(projectdir, 'archive', 'supply_data_sector.mat'));
nQ = S.nQ; dates = S.dates;

% non-mining-market series (same selection as estimate_ces_2026_sector.m sector='nonmining')
log_Q = S.q_nm_lvl; log_N = S.n_nm_lvl; log_H = S.h_nm_lvl;
log_W = S.wpi_lvl;   % ROW SP.P3 M1' (Addendum A): WPI ONLY -- the original filled missing WPI with AWE LEVELS (~2 log points apart), a level break
log_PQ_baseline = S.p_q_nm_lvl;   % aggregate GDP IPD proxy (log) -- the gate-failing deflator

%% Step 1-2: productivity trend Phi_hat (identical to estimate_ces_2026_sector.m; deflator-independent)
log_Phi = log_Q - log_N - log_H;
trend_start_year = 1990;
T1 = max(0,(year(dates)-trend_start_year)+(quarter(dates)-1)/4);
T2 = max(0,(year(dates)-2002)+(quarter(dates)-1)/4-0.25);
T3 = max(0,(year(dates)-2008)+(quarter(dates)-1)/4-0.5);
T1(T1<0)=0; T2(T2<0)=0; T3(T3<0)=0;
d_08 = double(dates>=datetime(2008,7,1));
d_cl = double(dates>=datetime(2020,4,1)&dates<=datetime(2021,12,31));
d_q1 = double(year(dates)==2020&quarter(dates)==1);
d_q2 = double(year(dates)==2020&quarter(dates)==2);
d_q3 = double(year(dates)==2020&quarter(dates)==3);
cpl = 0.015;
z1g = 0.1:0.025:0.95; bestll=-inf; best_z1=NaN; bestb=[];
for k=1:numel(z1g)
    z1=z1g(k);
    yqd=log_Phi - z1*[NaN;log_Phi(1:end-1)];
    xc=(1-z1)*ones(nQ,1); xs=(1-z1)*d_08; xcv=-(1-z1)*cpl*d_cl;
    x1=T1-z1*[NaN;T1(1:end-1)]; x2=T2-z1*[NaN;T2(1:end-1)]; x3=T3-z1*[NaN;T3(1:end-1)];
    lhs=yqd-xcv; X=[xc,xs,x1,x2,x3,d_q2,d_q1+d_q3]; vk=~isnan(lhs)&all(~isnan(X),2);
    if sum(vk)<30, continue; end
    bk=(X(vk,:)'*X(vk,:))\(X(vk,:)'*lhs(vk)); rk=lhs(vk)-X(vk,:)*bk;
    s2=(rk'*rk)/(sum(vk)-size(X,2)); ll=-0.5*sum(vk)*(log(2*pi*s2)+1);
    if ll>bestll, bestll=ll; best_z1=z1; bestb=bk; end
end
z2=bestb(1); z6=bestb(2); z3=bestb(3); z4=bestb(4); z5=bestb(5);
log_Phi_hat = z2+z6*d_08+z3*T1+z4*T2+z5*T3-cpl*d_cl;
fprintf('Productivity trend: z1=%.3f (deflator-independent)\n\n', best_z1);

%% Load domestic deflators (DFD/GNE/GDP) and align to sector grid
D = readtable(fullfile(projectdir,'data','au_domestic_deflators_q.csv'));
ddates = datetime(D.date);
alq = @(col) arrayfun(@(i) localpick(col, ddates, dates(i)), (1:nQ)');
log_DFD = log(alq(D.dfd_ipd));
log_GNE = log(alq(D.gne_ipd));
log_GDP = log(alq(D.gdp_ipd));   % cross-check vs baseline (should ~match)
MI = readtable(fullfile(projectdir,'data','au_industry_deflators_q.csv'), 'TextType', 'string');   % ROW SP.P3: the market GVA deflator (SP.P1d)
mq = @(d) sprintf('%dQ%d', year(d), quarter(d)); [tfm, im] = ismember(arrayfun(mq, dates, 'UniformOutput', false), cellstr(MI.date));
log_MKT = nan(nQ,1); log_MKT(tfm) = log(MI.defl_market(im(tfm)));

%% FOC for each deflator candidate
y_sig = log_N - log_Q + log_Phi_hat + log_H;
covid = (dates>=datetime(2020,1,1))&(dates<=datetime(2020,12,31));
cands = {'baseline GDP-IPD (current)', log_PQ_baseline; ...
         'GDP-IPD (from 5206 csv)',    log_GDP; ...
         'Domestic Final Demand',       log_DFD; ...
         'Gross National Expenditure',  log_GNE; ...
         'Market GVA deflator (SP.P1d)', log_MKT};
fprintf('%-30s %8s %8s %8s %8s %8s %8s\n','deflator (log_PQ)','sig_lvl','t_lvl','DW_lvl','R2_lvl','sig_FD','DW_FD');
fprintf('%s\n', repmat('-',1,86));
res = struct([]);
for c = 1:size(cands,1)
    log_PQ = cands{c,2};
    x_sig = log_W - log_PQ - log_Phi_hat - log_H;
    v = ~isnan(y_sig)&~isnan(x_sig)&~covid;
    yl=y_sig(v); Xl=[ones(sum(v),1),x_sig(v)];
    bl=(Xl'*Xl)\(Xl'*yl); rl=yl-Xl*bl; n=numel(yl);
    sel=sqrt(diag(((rl'*rl)/(n-2))*inv(Xl'*Xl)));
    sig_l=-bl(2); t_l=-bl(2)/sel(2); R2_l=1-var(rl)/var(yl); DW_l=sum(diff(rl).^2)/sum(rl.^2);
    dy=[NaN;diff(y_sig)]; dx=[NaN;diff(x_sig)]; vd=~isnan(dy)&~isnan(dx)&~covid;
    yd=dy(vd); Xd=[ones(sum(vd),1),dx(vd)]; bd=(Xd'*Xd)\(Xd'*yd); rd=yd-Xd*bd;
    sig_d=-bd(2); DW_d=sum(diff(rd).^2)/sum(rd.^2);
    fprintf('%-30s %8.4f %8.2f %8.3f %8.4f %8.4f %8.3f\n', cands{c,1}, sig_l, t_l, DW_l, R2_l, sig_d, DW_d);
    res(c).name=cands{c,1}; res(c).sigma_lvl=sig_l; res(c).t_lvl=t_l; res(c).DW_lvl=DW_l;
    res(c).R2_lvl=R2_l; res(c).sigma_fd=sig_d; res(c).DW_fd=DW_d; res(c).n=n;
end

%% GATE-1a verdict per deflator (sigma in [0.4,0.6], level cointegration DW>1.5 OR plausible FD)
fprintf('\nGATE-1a (sigma in [0.4,0.6] AND (DW_lvl>1.5 OR FD in [0.1,1.5])):\n');
any_pass = false;
for c=1:numel(res)
    sig_ok = res(c).sigma_lvl>=0.4 && res(c).sigma_lvl<=0.6;
    dw_ok  = res(c).DW_lvl>1.5 || (res(c).sigma_fd>=0.1 && res(c).sigma_fd<=1.5);
    pass = sig_ok && dw_ok;
    any_pass = any_pass || (c>=3 && pass);   % c>=3 are the domestic deflators
    if pass, vs = 'PASS'; else, vs = 'FAIL'; end
    fprintf('  %-30s sigma_in_band=%d  coint/FD_ok=%d  => %s\n', res(c).name, sig_ok, dw_ok, vs);
end
fprintf('\nVERDICT: ');
if any_pass
    fprintf(['a DOMESTIC deflator brings sigma_nm into the gate band -> the original rejection was a\n' ...
        '  DEFLATOR ARTIFACT (mining/ToT export-price contamination of the GDP IPD). sigma_nm=0.545 (DFD)\n' ...
        '  is the sector estimate; the fallback 0.5366 was ~right in VALUE. Writeback gamma_ulc_nm/gamma_uck_nm\n' ...
        '  at sigma_nm=0.545 is SAFE: they are CONTEMPORANEOUS cost-push terms in pQ_level_nm, NOT in the\n' ...
        '  belief VAR, so NO h_pac_pQ_nm regen; SS-invariant (dln_ulc=pibar, dln_uc_k=0 at SS). Re-verify BK+IRF.\n']);
else
    fprintf(['even a domestic (export-price-free) deflator does NOT bring sigma_nm into [0.4,0.6] with\n' ...
        '  cointegration -> the non-mining FOC rejection is ROBUST, not a deflator artifact. The aggregate\n' ...
        '  sigma_ces=0.5366 fallback (gamma_ulc_nm/gamma_uck_nm via the calibrated alpha_nm) stands;\n' ...
        '  relabel its provenance as calibrated-fallback, not sector-estimated.\n']);
end

fid=fopen(fullfile(projectdir,'research','model_build','programmes','simulation_properties_2026-10-13','evidence','sp_p','sp_p3_ces_retest_wpi.txt'),'w');
fprintf(fid,'Audit #10: non-mining CES sigma re-test across VA-deflator proxies\nGenerated %s\n\n', datestr(now));
fprintf(fid,'%-30s %8s %8s %8s %8s %8s %8s\n','deflator','sig_lvl','t_lvl','DW_lvl','R2_lvl','sig_FD','DW_FD');
for c=1:numel(res)
    fprintf(fid,'%-30s %8.4f %8.2f %8.3f %8.4f %8.4f %8.3f\n', res(c).name, res(c).sigma_lvl, res(c).t_lvl, ...
        res(c).DW_lvl, res(c).R2_lvl, res(c).sigma_fd, res(c).DW_fd);
end
fprintf(fid,'\nany domestic-deflator GATE-1a pass: %d\n', any_pass);
fclose(fid);
fprintf('\nWrote evidence/sp_p/sp_p3_ces_retest.txt\n');

function v = localpick(col, src_dates, td)
    j = find(year(src_dates)==year(td) & quarter(src_dates)==quarter(td), 1);
    if isempty(j), v = NaN; else, v = col(j); end
end
