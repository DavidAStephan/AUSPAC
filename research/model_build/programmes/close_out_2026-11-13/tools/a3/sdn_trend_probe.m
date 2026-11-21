% sdn_trend_probe -- after full battery HHF2 (2026-11-21, register 1.-1195): row IOC2's no-shock discrepancy share AU_SDN_S still rises 0.00019 a
% quarter at Q400. Which leg of the nominal account is leaving nominal GDP? In R0, on the no-shock path at T = SD_T (default 400):
%   (1) the share of nominal GDP of each leg of the production side (the five sector value addeds, taxes less subsidies) and of the
%       expenditure side, at a grid of quarters, with the change a quarter over the last 100;
%   (2) the growth, in per cent a year over the last 100 quarters, of every nominal leg, its volume and its implied price, and of the
%       price levels the sector laws carry (the sum of the terms inside each exp()).
% A read: no wall, no verdict. CWD = auspac/model. ENV: SD_OUT, SD_T.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'sdn_trend_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('SD_T')), T = str2double(getenv('SD_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim = auspac_simul_bw(initB, T, innov0B);
fid = fopen(getenv('SD_OUT'), 'w'); c = onCleanup(@() fclose(fid));
G = @(v) sdn_get(sim, innov0B, exonB, rs, v, T);
P = @(v) M_.params(strcmp(M_.param_names, v));
fprintf(fid, 'SDN TREND PROBE | R0 no-shock path | T=%d | launch %s | stamp %s\n', T, char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
yen = G('AU_YEN'); yer = G('AU_YER'); grid = unique([1 40 100 200 300 T-100 T]); w = (T-100):T;
% (1) shares of nominal GDP
prod = {'AU_VN_M','AU_VN_NM_H','AU_VN_NMK','AU_VN_DW','AU_VN_AG','AU_TLS_N'};
expd = {'AU_EN_C','AU_EN_IB','AU_EN_IH','AU_EN_G','AU_EN_IG','AU_EN_X','AU_EN_M'};
fprintf(fid, '\n(1) SHARES OF NOMINAL GDP (AU_YEN)\n%-22s', 'leg'); gl = compose('Q%d', grid); fprintf(fid, ' %9s', gl{:}); fprintf(fid, ' %12s\n', 'd/q last100');
tot = zeros(T,1);
for k = 1:numel(prod)
    s = G(prod{k})./yen; tot = tot + s; fprintf(fid, '%-22s', prod{k}); fprintf(fid, ' %9.5f', s(grid)); fprintf(fid, ' %+12.6f\n', (s(T) - s(T-100))/100);
end
fprintf(fid, '%-22s', 'production sum'); fprintf(fid, ' %9.5f', tot(grid)); fprintf(fid, ' %+12.6f\n', (tot(T) - tot(T-100))/100);
s = 1 - tot; fprintf(fid, '%-22s', '1 - sum (the share)'); fprintf(fid, ' %9.5f', s(grid)); fprintf(fid, ' %+12.6f\n', (s(T) - s(T-100))/100);
s = G('AU_SDN_S'); fprintf(fid, '%-22s', 'AU_SDN_S (as read)'); fprintf(fid, ' %9.5f', s(grid)); fprintf(fid, ' %+12.6f\n', (s(T) - s(T-100))/100);
s = G('AU_VN_NM')./yen; fprintf(fid, '%-22s', 'AU_VN_NM (closure)'); fprintf(fid, ' %9.5f', s(grid)); fprintf(fid, ' %+12.6f\n', (s(T) - s(T-100))/100);
fprintf(fid, '\n'); tot = zeros(T,1);
for k = 1:numel(expd)
    s = G(expd{k})./yen; if k == numel(expd), s = -s; end
    tot = tot + s; fprintf(fid, '%-22s', expd{k}); fprintf(fid, ' %9.5f', s(grid)); fprintf(fid, ' %+12.6f\n', (s(T) - s(T-100))/100);
end
fprintf(fid, '%-22s', 'expenditure sum'); fprintf(fid, ' %9.5f', tot(grid)); fprintf(fid, ' %+12.6f\n', (tot(T) - tot(T-100))/100);
% (2) growth, per cent a year, last 100 quarters
gr = @(x) 4*(log(x(T)) - log(x(T-100)));   % per cent a year from 100 quarters of log change
fprintf(fid, '\n(2) GROWTH, PER CENT A YEAR, Q%d TO Q%d (and Q100 to Q200 beside it)\n%-22s %10s %10s %10s | %10s %10s %10s\n', T-100, T, 'leg', 'nominal', 'volume', 'price', 'nominal', 'volume', 'price');
g2 = @(x) 4*(log(x(200)) - log(x(100)));
pairs = {'GDP','AU_YEN','AU_YER'; 'mining VA','AU_VN_M','AU_Q_M'; 'non-mining VA (law)','AU_VN_NM_H','AU_Q_NM'; 'non-mining VA (closure)','AU_VN_NM','AU_Q_NM'; ...
    'non-market VA','AU_VN_NMK','AU_Q_NMK'; 'dwelling VA','AU_VN_DW','AU_Q_DW'; 'farm VA','AU_VN_AG','AU_Q_AG'; 'taxes less subsidies','AU_TLS_N','AU_TLS'; ...
    'consumption','AU_EN_C','AU_HH_COR'; 'business investment','AU_EN_IB','AU_IB'; 'dwelling investment','AU_EN_IH','AU_IH'; 'public consumption','AU_EN_G','AU_G'; ...
    'public investment','AU_EN_IG','AU_IG'; 'exports','AU_EN_X','AU_X'; 'imports','AU_EN_M','AU_M'};
for k = 1:size(pairs,1)
    n = G(pairs{k,2}); v = G(pairs{k,3});
    fprintf(fid, '%-22s %+10.4f %+10.4f %+10.4f | %+10.4f %+10.4f %+10.4f\n', pairs{k,1}, gr(n), gr(v), gr(n) - gr(v), g2(n), g2(v), g2(n) - g2(v));
end
x = G('AU_SD'); fprintf(fid, '%-22s share of real GDP: Q1 %+.5f, Q%d %+.5f, Q%d %+.5f\n', 'AU_SD (real)', x(1)/yer(1), T-100, x(T-100)/yer(T-100), T, x(T)/yer(T));
x = G('AU_Q_WEDGE'); fprintf(fid, '%-22s share of real GDP: Q1 %+.5f, Q%d %+.5f, Q%d %+.5f\n', 'AU_Q_WEDGE (real)', x(1)/yer(1), T-100, x(T-100)/yer(T-100), T, x(T)/yer(T));
% (3) the price levels inside the sector laws: per cent a year over the last 100 quarters (levels are in per cent, so change/25)
fprintf(fid, '\n(3) PRICE LEVELS INSIDE THE SECTOR LAWS, PER CENT A YEAR, Q%d TO Q%d (Q100 to Q200 beside it)\n', T-100, T);
lv = {'AU_PTREND_L','AU_P_STAR_L','AU_P_QM_L','AU_PADJ_M','AU_P_QNM_L','AU_PADJ_NM','AU_P_QG_L','AU_PADJ_NMK','AU_P_QDW_LEVEL','AU_PADJ_DW','AU_P_XAG_L','AU_PADJ_AG'};
for k = 1:numel(lv), x = G(lv{k}); fprintf(fid, '%-22s %+10.4f | %+10.4f   (level at Q%d %+.3f)\n', lv{k}, (x(T) - x(T-100))/25, (x(200) - x(100))/25, T, x(T)); end
fprintf(fid, '%-22s %+10.4f\n', 'au_piss_au x 4', 4*P('au_piss_au'));
fprintf(fid, 'SDN TREND PROBE: DONE\n'); fprintf('SDN TREND PROBE: DONE\n');

function x = sdn_get(sim, innov, exon, rs, v, T)
% a no-shock path by name: an endogenous object from the simulation, an exogenous one from the launch innovations
if any(strcmp(sim.name, v)), x = sim{v}(rs).data; else, assert(any(strcmp(exon, v)), 'sdn_trend_probe: %s is neither endogenous nor exogenous', v); x = innov{v}.data(1:T); end
end
