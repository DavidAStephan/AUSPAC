function sp_p4_knockout(out, R, Hfile)
% sp_p4_knockout -- ROW SP.P4 (PREREG_SP_P3.md Addendum D): the price host's speed variants in R0 on the SP.P3 clone, h from the clone's P0 grid (Hfile).
% Measured per arm: the core price level AU_PQ_NM (peak % and at Q40) and GDP (peak). Token 'SP_P4 KNOCKOUT: DONE'.
only = 0; extra = cell(0, 2);
% SP.K6: extra = {name, value; ...} applied to EVERY variant (e.g. au_binv_qtar 0 on the SP.K6 clone must reproduce the record).
% SP.K4: R names a clone's auspac/ (default the live tree); only = 1 runs the control row alone (the clone has no au_binv_ygap).
% sp_k_knockout -- ROW SP.K Tier 0 (PREREG_SP_K0.md Addendum B; DIAGNOSTIC, R0, the live record; post-compile switches only): the business-
% investment candidate set's simulation consequences. EC / L1 variants set the h vector and growth-neutrality term FROM the K0b grid
% (evidence/sp_k/sp_k_pacnls_H.mat). Measured: AU_IB (class leg) peak per arm, GDP on eps_i / eps_g. Token 'SP_K KNOCKOUT: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
if nargin < 2 || isempty(R), R = '/Users/davidstephan/Documents/AUSPAC/auspac'; end
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; T = 200; [~, sha] = system('git hash-object consumption_joint.mod');
HS = load(Hfile);
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
gp = @(n) P0(strcmp(M_.param_names, n)); ec0 = gp('au_ecm_pac_pq'); l10 = gp('au_pq_pac_L1');
hof = @(ec, l1) HS.H(:, find(abs(HS.EC - ec) < 1e-9, 1), find(abs(HS.L1 - l1) < 1e-9, 1), 1);
dh = max(abs(P0(ix) - hof(ec0, l10))); assert(dh < 1e-9, 'sp_p4_knockout: the grid does not belong to the live record (%.2e)', dh);
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
arm = @(a) deal(str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors')), ...
                strtrim(strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ',')));
% variant = {label, EC, L1, ay, ak}  (NaN = the record's)
V = {'control (the clone: ported 0.2577 / 0.3037)', NaN, NaN, NaN, NaN; 'AU estimate on the VA price: EC 0.08, L1 0.00', 0.08, 0.00, NaN, NaN; 'FR-BDF 2026: EC 0.05, L1 0.20 (L1 outside the AU set)', 0.05, 0.20, NaN, NaN};
A = {'eps_i', 'eps_g', 'eps_pQ_nm', 'eps_s', 'eps_pibar_au'};
if nargin > 2 && only, V = V(1, :); end
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_P4 KNOCKOUT (R0) | consumption_joint.mod %s | grid check %.1e | %s\n', strtrim(sha), dh, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('per arm: core price AU_PQ_NM peak %% (Q) / at Q40 | GDP peak %%\n%-56s', 'variant'); p('%34s', A{:}); p('\n');
for k = 1:size(V,1)
    M_.params = P0; ec = V{k,2}; l1 = V{k,3}; if isnan(ec), ec = ec0; end, if isnan(l1), l1 = l10; end
    M_.params(strcmp(M_.param_names, 'au_ecm_pac_pq')) = ec; M_.params(strcmp(M_.param_names, 'au_pq_pac_L1')) = l1; M_.params(ix) = hof(ec, l1);
        for xx = 1:size(extra,1), ip = find(strcmp(M_.param_names, extra{xx,1}), 1); assert(~isempty(ip), extra{xx,1}); M_.params(ip) = extra{xx,2}; end
    p('%-56s', V{k,1});
    try
        evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T); gy = nan(1,2);
        if k == 1, df = log(s0.AU_HH_COR(r).data + s0.AU_IH(r).data + s0.AU_G(r).data + s0.AU_IG(r).data + s0.AU_X(r).data); bg = diff(df) - gp('au_g_ib')/100;
            bgline = sprintf('BGP CHECK (no-shock R0 path): mean(dlog DF - au_g_ib/100) over Q100-Q200 %+.3e, Q1-Q40 %+.3e', mean(bg(100:end)), mean(bg(1:40))); yg = s0.AU_Y_GAP(r).data; bgline = sprintf('%s | mean AU_Y_GAP Q100-Q200 %+.3e', bgline, mean(yg(100:end))); end
        for a = 1:numel(A)
            X = innov0.data; [sz, ex] = arm(A{a});
            if strcmp(A{a}, 'eps_wdr'), ie = find(strcmp(exon, 'AU_WDR_L'), 1); X(:, ie) = X(:, ie) + sz;
            else, for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end, end
            s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
            dm = 100*(log(s1.AU_PQ_NM(r).data) - log(s0.AU_PQ_NM(r).data)); [~, iq] = max(abs(dm(1:40)));
            dy = 100*(log(s1.AU_YER(r).data) - log(s0.AU_YER(r).data)); [~, iy] = max(abs(dy(1:40)));
            p('  %+7.3f(Q%2d) %+7.3f | %+6.3f', dm(iq), iq, dm(40), dy(iy));
        end
        p('\n');
    catch err, p('  R0 FAILED: %s\n', err.message); end
end
p('%s\n', bgline);
p('SP_P4 KNOCKOUT: DONE\n'); fclose(fid); type(out);
end
