% unconditional_close -- ROW N1.6b: CALIBRATE the two steady-state-consistency scalars of the launch-rebased baseline so that the UNCONDITIONAL
% (no-shock) solve CLOSES: AU_Y_GAP(T) = 0 and AU_U_GAP(T) = 0. R0 (backward) -- seconds a pass. ⛔ Touches no model file; it sets ENV for
% auspac_baseline's opt-in 'rebase' mode and iterates. Prints the scalars to carry into the forward regimes (AUSPAC_REBASE_YUP / AUSPAC_REBASE_NADD).
% ENV: UC_T (default 400), UC_ITERS (default 8), AUSPAC_REBASE_WINDOW (default 12). CWD = auspac/model, CALLED BY NAME.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'unconditional_close: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('UC_T')), T = str2double(getenv('UC_T')); end
NIT = 8; if ~isempty(getenv('UC_ITERS')), NIT = str2double(getenv('UC_ITERS')); end
rep = fullfile(root,'probes','unconditional_close_report.txt'); fid = fopen(rep,'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params;   % AUSPAC_REBASE_NMDEM shifts a parameter of the in-memory model: restore it before every pass, or the shifts COMPOUND
setenv('AUSPAC_RES_CARRY','rebase'); setenv('AUSPAC_REBASE_YGAP','1');
% UC_NMDEM=1 re-centres the demand-gap accumulator at LAUNCH (R0 only -- it breaks the MCE terminal seed, §1.-489). Leave it unset on a
% model built with AUSPAC_NMDEM_NORM=launch (ROW N1.6c), where the accumulator is already centred at the DATA stage.
if strcmp(getenv('UC_NMDEM'),'1'), setenv('AUSPAC_REBASE_NMDEM','1'); else, setenv('AUSPAC_REBASE_NMDEM',''); end
yup = 0; nadd = 0;
fprintf(fid,'unconditional_close | %s | T=%d | window=[%s]\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, getenv('AUSPAC_REBASE_WINDOW'));
fprintf(fid,'%4s %12s %12s | %12s %12s %12s %12s %12s %12s\n','it','YUP','NADD','Y_GAP(T)%','U_GAP(T)pp','I_GAP(T)','PI_GAP(T)','S_GAP(T)','H_GAP(T)%');
G = {'AU_Y_GAP','AU_U_GAP','AU_I_GAP','AU_PI_GAP','AU_S_GAP','AU_H_GAP','AU_YHAT_NM_DEM','AU_TB_GAP','AU_W_G_GAP','AU_YHAT_DW_GAP','AU_RKB_GAP'};
for it = 0:NIT
    M_.params = P0; setenv('AUSPAC_REBASE_YUP', sprintf('%.10g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.10g', nadd));
    [initB, innov0B, ~, lastB] = auspac_baseline(T);
    sim0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
    g = @(v) sim0{v}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP');
    v = cellfun(@(n) sim0{n}(rs(end)).data, G);
    fprintf(fid,'%4d %+12.6f %+12.6f | %+12.5f %+12.5f %+12.5f %+12.5f %+12.5f %+12.5f\n', it, yup, nadd, 100*v(1), v(2), v(3), v(4), v(5), 100*v(6));
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005, break, end
    yup  = yup  - yg(end);            % a negative terminal gap raises every real demand target
    nadd = nadd + 1.5*ug(end)/100;    % u = -100*N_LEVEL/(1-G), G = -0.5 (§1.-486): a negative u-gap lowers the employment target
end
fprintf(fid,'\nCALIBRATED: AUSPAC_REBASE_YUP=%.10g AUSPAC_REBASE_NADD=%.10g  (with AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YGAP=1 AUSPAC_REBASE_NMDEM=1)\n', yup, nadd);
fprintf(fid,'\n=== the closed no-shock path: every gap-like object at Q1 / Q20 / Q100 / Q200 / Q%d ===\n', T);
en = M_.endo_names; en = en(ismember(en, sim0.name));
for i = 1:numel(en)
    if ~isempty(regexp(en{i}, '_GAP$|^AU_YHAT_NM_DEM$|^AU_YHAT_NMK_DEM$', 'once'))
        x = sim0{en{i}}(rs).data; fprintf(fid,'%-24s %+11.5f %+11.5f %+11.5f %+11.5f %+11.5f\n', en{i}, x(1), x(20), x(100), x(min(200,T)), x(T));
    end
end
fprintf(fid,'\nUNCONDITIONAL CLOSE: DONE\n'); fprintf('unconditional_close -> %s\n', rep);
