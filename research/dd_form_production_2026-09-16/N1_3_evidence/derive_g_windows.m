addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
root='/Users/davidstephan/Documents/AUSPAC/dd_twin'; addpath(fullfile(root,'data')); cd(fullfile(root,'data'));
D = dseries('dbase.mat');
E = D.AU_EFF_L.data; L = D.AU_LSUP_L.data;
E = E(isfinite(E)); L = L(isfinite(L));
fprintf('W  %-6s %10s %10s %10s\n','window','g(EFF)','g(LSUP)','SUM %/q');
for w = [numel(E) 120 80 60 40 20 12 8 4]
    if w > numel(E) || w > numel(L), continue, end
    dE = diff(E); dL = diff(L);
    a = 100*mean(dE(end-w+2:end)); b = 100*mean(dL(end-w+2:end));
    lab = sprintf('%d', w); if w==numel(E), lab='FULL'; end
    fprintf('W  %-6s %10.5f %10.5f %10.5f\n', lab, a, b, a+b);
end
fprintf('W  typed au_g_* = 0.75000   |  SIMULATED AU_ELS_L growth = 0.55602\n');
fprintf('W  DONE\n');
