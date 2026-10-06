% wagepv_armV_probe -- LADDER ROW 4b-M6, ARM V = R21s ADOPTED DECIDER (§1.-338): ARM Y run at
% adjudication's recommended cheap measurement, ADJUDICATION_4B_M6_RUN1_ARMZ.md "R21").
% Report-only: the FIRST-iteration PF path of the ON model (the pf_solve_ramp seed that converged
% in every run, before pf_solve_fp's pf_termpe REFUSAL) is printed WITHOUT pinning PE*:
% C-INIT (anchor at launch), C-TERM (the priced deviation and AU_PVU_MCE at T and T-1), C-NZ
% (sd of AU_PVU_MCE), the AU_PVU_MCE / AU_U_GAP / AU_PVU_ANCH paths at Q1,Q50,Q100,Q200,Q400,
% the four-window drift of AU_PQ_O and log AU_W for ON and OFF on the SAME seed construction,
% and pf_termpe('--last') (the table it computed before refusing). No .done, no pin, no csv.
% ORDER as wagepv_probe.m (backward compile -> twin_baseline -> Binit over backward names ->
% MCE compile -> pf_map_twin). Restores flag-OFF on exit and prints the hash.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'wagepv_armV_probe: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'wagepv_probe_report_armV.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin WAGEPV ARM V -- row 4b-M6 report-only first-iteration path (no PE* pinned)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
global M_ options_
mceFile = fullfile(root, 'model', 'consumption_joint_mce.mod');
[~, h0] = system(sprintf('cd %s && git hash-object dd_twin/model/consumption_joint_mce.mod', repo));
frep('ENTRY consumption_joint_mce.mod hash-object: %s\n', strtrim(h0));

unsetenv('DD_TWIN_WAGEPV'); build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
Tmax = 400;
[init, innov0, exon, last, bdesc] = twin_baseline(Tmax);
enames = M_.endo_names; xnames = M_.exo_names;
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once'); shock = str2double(tk{1});
frep('BASELINE, READ from twin_baseline: res_carry=''%s'', res_window=%d, res_decay=%.3g, trend %s\n\n', ...
     bdesc.res_carry, bdesc.res_window, bdesc.res_decay, string(bdesc.trend));
mlB = M_.maximum_lag;
Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall = zeros(Tmax, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

qs = [1 50 100 200 400];
win = @(T) {round(0.13*T):round(0.25*T), round(0.38*T):round(0.50*T), round(0.63*T):round(0.75*T), round(0.87*T):round(0.99*T)};
% ⚖ R21's ADOPTED DECIDER (§1.-338): the OFF control, then the ON path at production's own
% rho = 0.995 (which must reproduce ARM Y) and at two FASTER anchors. ONE number decides:
% AU_PQ_O's four-window spread against pf_termpe's 0.30 wall. A rho other than 0.995 is a
% CALIBRATION, disclosed as such; nothing here is tuned toward the wall, and the sweep is
% pre-stated as {0.995, 0.95, 0.90} -- half-lives 138.3, 13.5 and 6.6 quarters against a
% 400-quarter window -- not chosen after seeing a result.
armlabel = {'OFF', 'ON rho=0.995 (production, must reproduce ARM Y)', 'ON rho=0.95', 'ON rho=0.90'};
armrho   = {'',    '',                                                '0.95',        '0.90'};
for arm = 1:4
    if arm == 1, unsetenv('DD_TWIN_WAGEPV'); else, setenv('DD_TWIN_WAGEPV', '1'); end
    if isempty(armrho{arm}), unsetenv('DD_TWIN_WAGEPV_RHO'); else, setenv('DD_TWIN_WAGEPV_RHO', armrho{arm}); end
    infoA = build_joint_mce();
    if arm > 1
        frep('  anchor rho IN FORCE: %.6f (production''s own value is 0.995; half-life %.1f q)\n', ...
             infoA.wagepv.rho, log(0.5)/log(infoA.wagepv.rho));
    end
    dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    a = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
    mlP = a.mlP;
    [ooS, dS] = pf_solve_ramp(Tmax, a, struct('tolmode','relative','auxinit',true));
    frep('=== ARM %s: ramp seed (no shock, PE terminal 0, the first-iteration path) ok=%s relres=%.3e ===\n', ...
         armlabel{arm}, string(dS.ok), dS.relres);
    gv = @(nm) ooS.endo_simul(find(strcmp(M_.endo_names, nm), 1), :);
    iU = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);
    u = gv('AU_U_GAP'); pqo = gv('AU_PQ_O'); lw = log(gv('AU_W'));
    frep('  AU_U_GAP at launch (1:mlP) = %s ; at Q%d: %s\n', mat2str(u(1:mlP), 6), qs(1), ...
         strjoin(arrayfun(@(q) sprintf('Q%d %+.6e', q, u(mlP+q)), qs, 'UniformOutput', false), ' | '));
    W = win(Tmax);
    dpq = cellfun(@(w) mean(diff(pqo(mlP+w))), W); dlw = cellfun(@(w) mean(diff(lw(mlP+w))), W);
    frep('  four-window mean drift AU_PQ_O  : %s\n', mat2str(dpq, 5));
    frep('  four-window mean drift log AU_W : %s\n', mat2str(dlw, 5));
    frep('  spread/|mean| over windows 1-3, AU_PQ_O: %.4f (pf_termpe wall 0.30)\n', (max(dpq(1:3))-min(dpq(1:3)))/abs(mean(dpq(1:3))));
    if arm >= 2
        iA = find(strcmp(M_.endo_names, 'AU_PVU_ANCH'), 1); iM = find(strcmp(M_.endo_names, 'AU_PVU_MCE'), 1);
        anch = ooS.endo_simul(iA, :); pvm = ooS.endo_simul(iM, :); dev = u/100 - anch;
        frep('  C-INIT: AU_PVU_ANCH(1:mlP) - AU_U_GAP(1:mlP)/100 = %s (must be 0)\n', mat2str(anch(1:mlP) - u(1:mlP)/100, 3));
        frep('  paths: %s\n', strjoin(arrayfun(@(q) sprintf('Q%d anch %+.4e dev %+.4e pvMCE %+.4e', q, anch(mlP+q), dev(mlP+q), pvm(mlP+q)), qs, 'UniformOutput', false), ' | '));
        frep('  C-TERM: AU_PVU_MCE(end) = %+.6e (set 0) ; AU_PVU_MCE(end-1) = %+.6e ; dev(end) = %+.6e ; dev(end-1) = %+.6e\n', pvm(end), pvm(end-1), dev(end), dev(end-1));
        frep('  C-NZ: sd(AU_PVU_MCE) over the path = %.3e ; max|AU_PVU_MCE| = %.3e ; wage term -au_w_kappa*pvMCE/100 at Q1/Q100/Q400 = %+.3e / %+.3e / %+.3e\n', ...
             std(pvm(mlP+1:end)), max(abs(pvm)), -pval('au_w_kappa')*pvm(mlP+1)/100, -pval('au_w_kappa')*pvm(mlP+100)/100, -pval('au_w_kappa')*pvm(mlP+400)/100);
        frep('  implied first-iteration PV gain at Q1: pvMCE/dev = %+.4f (closed form (1-bw)/(1-bw*rho) = %.4f at THIS arm''s rho %.6f)\n', ...
             pvm(mlP+1)/max(abs(dev(mlP+1)),eps)*sign(dev(mlP+1)+ (dev(mlP+1)==0)), ...
             (1-0.98)/(1-0.98*infoA.wagepv.rho), infoA.wagepv.rho);
    end
    try
        pf_termpe(infoA, ooS.endo_simul, mlP, Tmax);
        frep('  pf_termpe: CLASSIFIED all hosts (no refusal) on this seed\n');
    catch ME
        frep('  pf_termpe: %s\n', strtok(ME.message, newline));
    end
    lt = pf_termpe('--last');
    if isstruct(lt)
        for k = 1:numel(lt)
            fn = fieldnames(lt(k)); s = '';
            for f = 1:numel(fn), v = lt(k).(fn{f}); if isnumeric(v) && isscalar(v), s = [s sprintf(' %s=%.4g', fn{f}, v)]; elseif ischar(v), s = [s sprintf(' %s=%s', fn{f}, v)]; end; end %#ok<AGROW>
            frep('    --last row %d:%s\n', k, s);
        end
    end
    frep('\n');
end
unsetenv('DD_TWIN_WAGEPV'); unsetenv('DD_TWIN_WAGEPV_RHO'); build_joint_mce();
[~, h1] = system(sprintf('cd %s && git hash-object dd_twin/model/consumption_joint_mce.mod', repo));
frep('EXIT consumption_joint_mce.mod hash-object: %s (entry %s) restored-OFF byte-identical: %d\n', strtrim(h1), strtrim(h0), strcmp(strtrim(h0), strtrim(h1)));
frep('WAGEPV ARM V: MEASURED (report-only; no verdict)\n');
fclose(fid); fprintf('wagepv_armV_probe: report written to %s\n', report);
