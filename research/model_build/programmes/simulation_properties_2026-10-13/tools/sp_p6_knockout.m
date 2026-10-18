function sp_p6_knockout(out, R)
% sp_p6_knockout -- ROW SP.P6 (PREREG_SP_P3.md Addendum K): AU_S_GAP law variants in R0 on the model at R (post-compile parameter switches; the
% belief companions are NOT re-minted -- a diagnostic). Arms: the class probe's eps_eff_bar (shock_run_arm), and the ARM-line arms eps_i, eps_s,
% eps_tot_perm, eps_pibar_au. Measured: the class RER leg AU_S_GAP + AU_S_BAR (peak, lead lobe Q1-4, Q12), GDP peak, CPI y/y-ish (AU_PI_GAP peak).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; T = 200; [~, sha] = system('git hash-object consumption_joint.mod'); ip = @(n) find(strcmp(M_.param_names, n));
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt')); SD = shock_defs('class');
armsz = @(a) str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
A = {'eps_eff_bar', 'eps_i', 'eps_s', 'eps_tot_perm', 'eps_pibar_au'};
V = {'control (ported: rho 0.775, a_pi 1)', NaN, NaN; 'a_pi 0 (real-rate law, F15: -0.94 t -1.57)', NaN, 0; 'a_pi 0 + rho 0.98 (F15 estimate)', 0.98, 0};
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_P6 KNOCKOUT (R0) | consumption_joint.mod %s | %s\nper arm: RER peak (Q) / lead Q1-4 / Q12 | GDP peak | PI_GAP peak\n', strtrim(sha), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
for k = 1:size(V,1)
    M_.params = P0; if ~isnan(V{k,2}), M_.params(ip('au_s_rho')) = V{k,2}; end, if ~isnan(V{k,3}), M_.params(ip('au_s_pi')) = V{k,3}; end
    p('\n%s\n', V{k,1});
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T);
    for a = 1:numel(A)
        sh = SD(strcmp({SD.cert}, A{a})); if strcmp(A{a}, 'eps_eff_bar'), sz = 0.01; else, sz = armsz(A{a}); end
        try
            [s1, ~] = shock_run_arm(sh, sz, innov0, exon, init, T, last);
            rer = (s1.AU_S_GAP(r).data + s1.AU_S_BAR(r).data) - (s0.AU_S_GAP(r).data + s0.AU_S_BAR(r).data);
            dy = 100*(log(s1.AU_YER(r).data) - log(s0.AU_YER(r).data)); pg = s1.AU_PI_GAP(r).data - s0.AU_PI_GAP(r).data;
            [~, iq] = max(abs(rer(1:40))); [~, il] = max(abs(rer(1:4))); [~, iy] = max(abs(dy(1:40))); [~, ipg] = max(abs(pg(1:40)));
            p('   %-14s RER %+8.4f (Q%2d) lead %+8.4f Q12 %+8.4f | GDP %+7.4f | PI_GAP %+7.4f\n', A{a}, rer(iq), iq, rer(il), rer(12), dy(iy), pg(ipg));
        catch err, p('   %-14s FAILED: %s\n', A{a}, err.message); end
    end
end
p('SP_P6 KNOCKOUT: DONE\n'); fclose(fid); type(out);
end
