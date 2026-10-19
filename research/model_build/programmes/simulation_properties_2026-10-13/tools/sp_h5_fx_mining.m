function sp_h5_fx_mining(root, out)
% sp_h5_fx_mining.m -- ROW SP.H5 (register §1.-925): disclosure 4 said "an appreciation leaves mining cash flow and mining investment unmoved
% (0.0000 on the record)", true while the mining cash flow read the foreign-currency price (CN1 parked, R207). Since SP.H5 (R279) the cash flow reads
% AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W. This measures, in R0 on the given tree, the class eps_s arm (the DB5.6 scale, as cn1_t0b.m):
% mining investment 100*dlog AU_IB_M mean h1..h12 and trough h1..h40, AU_CF_IBM_GAP at h1 against 0.5*dRER(h1)/100 (the CN1 construction), and GDP.
% Token 'SP.H5 FX MINING: DONE'. Report only (no bar): it replaces a disclosure sentence the landing made false.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200; evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
X = innov0.data; ex = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')];
for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) - 9.5313587; end
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
ibm = 100*(log(s1.AU_IB_M(rs).data) - log(s0.AU_IB_M(rs).data)); y = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
rer = s1.AU_S_GAP(rs).data - s0.AU_S_GAP(rs).data; cf = s1.AU_CF_IBM_GAP(rs).data - s0.AU_CF_IBM_GAP(rs).data;
[ibt, kt] = min(ibm(2:41));
fid = fopen(out, 'w');
fprintf(fid, 'SP.H5 FX MINING (R0, eps_s class arm) | model %s | %s\n', sha(1:12), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
fprintf(fid, 'real exchange-rate gap h1 %+.4f %% (- = appreciation); AU_CF_IBM_GAP h1 %+.6e\n', rer(2), cf(2));
fprintf(fid, 'mining investment (100*dlog AU_IB_M): mean h1..h12 %+.4f %%, trough h1..h40 %+.4f %% @Q%d (record before SP.H5: 0.0000, register §1.-785)\n', mean(ibm(2:13)), ibt, kt);
fprintf(fid, 'mining investment h1..h12: %s\n', mat2str(ibm(2:13)', 3));
fprintf(fid, 'GDP trough h1..h20 %+.4f %%\n', min(y(2:21)));
fprintf(fid, 'SP.H5 FX MINING: DONE\n'); fclose(fid);
end
