function res = estimate_fin_wealth_layerB()
%ESTIMATE_FIN_WEALTH_LAYERB  Layer B (2026-06-19). Financial-wealth -> consumption + the fw_gap process,
%   on ABS 5232 household financial assets (series A2 ID A83722657A 'Financial assets', $bn, loaded by ID).
%   fin_gap = 100*HP-gap( log( real financial assets ) ),  real = nominal / (p_C/100), p_C = A2303940R.
%   Reg 1 (MPC):  dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + alpha_c_w*hwg(-1) + alpha_c_fw*fwg(-1)   (joint w/ housing)
%   Reg 2 (proc): fin_gap = c + rho_fw*fin_gap(-1) + a_y*gdp_gap(-1) + a_i*rate_gap(-1)
%   Run:  matlab -batch "cd data/pac_blocks; estimate_fin_wealth_layerB"
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'matlab_io')); addpath(fullfile(here,'..','pac_helpers'));
root = auspac_root(); dr = fullfile(root,'data');
rho_w = 0.90;

[yq_fw, FW] = get_series_yq('A83722657A');   % 5232 household total financial assets (single-source model-data CSV)
[yq_pc, pC] = get_series_yq('A2303940R');    % 5206 household consumption IPD
kFW=~isnan(FW); yq_fw=yq_fw(kFW); FW=FW(kFW);
kPC=~isnan(pC); yq_pc=yq_pc(kPC); pC=pC(kPC);
[yqC, Cv] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 87);
[yqG, Gv] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 124);
kC=~isnan(Cv); kG=~isnan(Gv);
[yq_ph, phv] = load_macro_csv(fullfile(dr,'house_price_spliced.csv'),'ph_spliced');
[yq_r,  rv ] = read_q_csv(fullfile(dr,'au_mortgage_rate_q.csv'));

[keys, FWc, pcC, Cc, Gc, phc, rc] = align_quarters(yq_fw,FW, yq_pc,pC, yqC(kC),Cv(kC), yqG(kG),Gv(kG), yq_ph,phv, yq_r,rv);

[~, gfw] = hp_filter(log(FWc ./ (pcC/100)), 1600);  fin_gap = 100*gfw;
[~, gph] = hp_filter(log(phc ./ (pcC/100)), 1600);  ph_gap  = 100*gph;
[~, gg ] = hp_filter(log(Gc), 1600);                gdp_gap = 100*gg;
[~, gr ] = hp_filter(rc, 1600);                     rate_gap = gr;

% smoothed wealth-gap LEVELs (the au_pac.mod wealth_gap form)
hwg = zeros(size(ph_gap)); fwg = zeros(size(fin_gap));
for t=2:numel(ph_gap), hwg(t)=rho_w*hwg(t-1)+(1-rho_w)*ph_gap(t); fwg(t)=rho_w*fwg(t-1)+(1-rho_w)*fin_gap(t); end

dlnC = 100*diff(log(Cc)); dlnG = 100*diff(log(Gc)); T=numel(dlnC);
y  = dlnC(2:end);
X1 = [ones(T-1,1), dlnC(1:end-1), dlnG(2:end), hwg(2:T), fwg(2:T)];
R1 = ols_full(X1, y);

n  = numel(fin_gap); yg = fin_gap(2:end);
X2 = [ones(n-1,1), fin_gap(1:end-1), gdp_gap(1:end-1), rate_gap(1:end-1)];
R2 = ols_full(X2, yg);

res = struct('alpha_c_fw',R1.b(5),'t_fw',R1.tstat(5),'alpha_c_w',R1.b(4),'t_w',R1.tstat(4), ...
             'rho_fw',R2.b(2),'alpha_fw_y',R2.b(3),'alpha_fw_i',R2.b(4),'N',R1.n, ...
             'fw2gdp', 100*FWc(end)/(4*Gc(end)/1000));   % FW $bn, GDP $m -> /1000 to $bn

fprintf('\n=== Layer B: financial wealth -> consumption (ABS 5232 A83722657A, n=%d, %s..%s) ===\n', numel(keys), key2str(keys(1)), key2str(keys(end)));
fprintf('FW level end = %.0f $bn ; FW/GDP(annual) = %.0f%%\n', FWc(end), res.fw2gdp);
fprintf('Reg 1 (MPC, joint w/ housing): dln_c = c+rho*dln_c(-1)+b_y*dln_gdp+alpha_c_w*hwg(-1)+alpha_c_fw*fwg(-1)\n');
nm1={'const','rho(dln_c-1)','b_y(dln_gdp)','alpha_c_w(hous)','alpha_c_fw(fin)'};
for j=1:5, fprintf('   %-20s = %+.4f (t=%+.2f)\n', nm1{j}, R1.b(j), R1.tstat(j)); end
fprintf('   R2=%.3f N=%d\n', R1.R2, R1.n);
fprintf('\nReg 2 (fw_gap process): fin_gap = c + rho_fw*lag + a_y*gdp_gap + a_i*rate_gap (all -1)\n');
nm2={'const','rho_fw','alpha_fw_y','alpha_fw_i(rate)'};
for j=1:4, fprintf('   %-20s = %+.4f (t=%+.2f)\n', nm2{j}, R2.b(j), R2.tstat(j)); end
fprintf('   R2=%.3f DW=%.2f N=%d\n', R2.R2, R2.dw, R2.n);
fprintf('\n>>> MAP: rho_fw=%.3f alpha_fw_y=%.3f alpha_fw_i=%.3f | alpha_c_fw=%.4f(t%.1f) alpha_c_w=%.4f(t%.1f)\n', ...
        R2.b(2),R2.b(3),R2.b(4), R1.b(5),R1.tstat(5), R1.b(4),R1.tstat(4));
end

function [yq, v] = xlsx_series(file, sid)
    [~,~,raw] = xlsread(file,'Data1'); ids = string(raw(10,2:end)); col = find(ids==sid,1);
    assert(~isempty(col),'series %s not in %s',sid,file);
    dat = raw(11:end,1); rc = raw(11:end,1+col); m=numel(dat); yq=nan(m,1); v=nan(m,1);
    for i=1:m
        x=rc{i}; if isnumeric(x)&&isscalar(x), v(i)=x; elseif ischar(x)||isstring(x), v(i)=str2double(x); end
        yq(i)=date2yq(dat{i});
    end
    keep=~isnan(yq)&~isnan(v); yq=yq(keep); v=v(keep);
end
function q = date2yq(d)
    if isnumeric(d)&&isscalar(d)&&~isnan(d), dv=datevec(d+datenum('1900-01-01')-2); yy=dv(1); mo=dv(2);
    else, s=char(string(d)); tok=regexp(s,'^(\d{1,2})/(\d{1,2})/(\d{4})$','tokens','once');
        if ~isempty(tok), mo=str2double(tok{2}); yy=str2double(tok{3}); else, q=NaN; return; end
    end
    q = yy*4 + floor((mo-1)/3) + 1;
end
function [yq,v]=read_q_csv(file)
    L=readlines(file); yq=[]; v=[];
    for i=2:numel(L), p=split(L(i),','); if numel(p)<2, continue; end
        tok=regexp(strtrim(p(1)),'^(\d{4})Q([1-4])$','tokens','once'); if isempty(tok), continue; end
        yq(end+1,1)=str2double(tok{1})*4+str2double(tok{2}); v(end+1,1)=str2double(p(2)); %#ok<AGROW>
    end
end
function s=key2str(yq); s=sprintf('%dQ%d',floor((yq-1)/4),mod(yq-1,4)+1); end
