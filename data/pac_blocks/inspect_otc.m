% inspect_otc.m -- OTC size vs dwelling investment (PEER-A xriotc ratio calibration).
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
cd(auspac_paths('root'));
A = readmatrix('data/abs_rba/abs_5206_vol.xlsx','Sheet','Data1');   % numeric; text->NaN
otc = A(:,92); dw = A(:,91);                  % A2304099V OTC SA ; A2304098T Dwellings SA
m = ~isnan(otc) & ~isnan(dw); otc=otc(m); dw=dw(m);
fprintf('N=%d quarters\n', numel(otc));
fprintf('last 6 OTC  : %s\n', mat2str(round(otc(end-5:end))));
fprintf('last 6 Dwell: %s\n', mat2str(round(dw(end-5:end))));
fprintf('OTC/Dwellings: mean=%.3f  latest=%.3f  (= the PEER-A xriotc ratio)\n', mean(otc./dw), otc(end)/dw(end));
g_otc=diff(log(otc))*100; g_dw=diff(log(dw))*100;
fprintf('std(q growth): OTC=%.2f  Dwell=%.2f  -> OTC %.2fx as volatile ; corr=%.2f\n', ...
        std(g_otc),std(g_dw),std(g_otc)/std(g_dw),corr(g_otc,g_dw));
