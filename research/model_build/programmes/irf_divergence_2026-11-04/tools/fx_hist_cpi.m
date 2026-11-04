function fx_hist_cpi(out)
% fx_hist_cpi -- programme IRD, row IRD1b data Tier 0 (register §1.-1130), on the record's own history (auspac_baseline's init). The identity
% residual with the CONSUMER price as the domestic deflator, the one the RBA real TWI (F15) and AU_PCM_F_L's history (pf_tp, mining.m:305) are built on:
%     r_cpi = AU_E_L - AU_S_GAP - AU_S_BAR + AU_PCM_F_L - [AU_PQ_NM_CYC + (AU_P_C_L + AU_P_STAR_L + AU_PADJ_C - AU_P_QNM_L)]
% beside IRD1's VA-price form r_va (the same without the bracketed relative price). BAR (fixed before the run): r_cpi Dickey-Fuller t < -2.9 OR sd < 1 pp.
% Token 'FX HIST CPI: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC'; cd(fullfile(R,'auspac','model')); addpath(fullfile(R,'auspac')); addpath(fullfile(R,'auspac','parity')); addpath(fullfile(R,'auspac','probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
evalc('[init, innov0, exon, last] = auspac_baseline(40);');
f = fopen(out,'w'); p = @(varargin) fprintf(f, varargin{:}); q = init.dates.strings; q = q(:);
g = @(nm) local_g(init, innov0, nm);
rva = g('AU_E_L') - g('AU_S_GAP') - g('AU_S_BAR') - g('AU_PQ_NM_CYC') + g('AU_PCM_F_L');
rel = g('AU_P_C_L') + g('AU_P_STAR_L') + g('AU_PADJ_C') - g('AU_P_QNM_L'); rcpi = rva - rel;
p('FX HIST CPI | %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')));
sb = g('AU_S_BAR');   % IRD1c (§1.-1130): AU_S_GAP's history is the WHOLE real TWI (build_dbase.m:1044), so on data the identity should hold WITHOUT AU_S_BAR
for c = {{'r_va  (IRD1, VA price)', rva}, {'rel   (consumer-to-VA price)', rel}, {'r_cpi (IRD1b, CPI)', rcpi}, {'AU_S_BAR history', sb}, {'r_va  + AU_S_BAR (IRD1c, VA)', rva + sb}, {'r_cpi + AU_S_BAR (IRD1c, CPI)', rcpi + sb}}
    r = c{1}{2}; k = find(isfinite(r)); r = r(k); dr = diff(r); X = [ones(numel(dr),1) r(1:end-1)]; b = X\dr; e = dr - X*b; se = sqrt(diag((e'*e/(numel(dr)-2))*inv(X'*X)));
    p('%-30s %s..%s N %d: mean %+.3f sd %.3f min %+.3f max %+.3f | AR(1) %.4f DF t %+.2f | first/last 8q means %+.3f / %+.3f\n', c{1}{1}, q{k(1)}, q{k(end)}, numel(r), mean(r), std(r), min(r), max(r), 1+b(2), b(2)/se(2), mean(r(1:8)), mean(r(end-7:end)));
end
r = rcpi(isfinite(rcpi)); dr = diff(r); X = [ones(numel(dr),1) r(1:end-1)]; b = X\dr; e = dr - X*b; se = sqrt(diag((e'*e/(numel(dr)-2))*inv(X'*X)));
p('BAR r_cpi DF t < -2.9 OR sd < 1 pp: %s\n', char(string(b(2)/se(2) < -2.9 || std(r) < 1)));
r = rcpi + sb; r = r(isfinite(r)); dr = diff(r); X = [ones(numel(dr),1) r(1:end-1)]; b = X\dr; e = dr - X*b; se = sqrt(diag((e'*e/(numel(dr)-2))*inv(X'*X)));
p('BAR IRD1c (fixed before this run) r_cpi + AU_S_BAR DF t < -2.9 OR sd < 1 pp: %s\n', char(string(b(2)/se(2) < -2.9 || std(r) < 1)));
p('FX HIST CPI: DONE\n'); fclose(f);
end
function x = local_g(init, innov0, nm)
if any(strcmp(init.name, nm)), x = init.(nm).data; else, x = nan(init.nobs, 1); warning('fx_hist_cpi: %s not in init (exogenous?)', nm); end
end
