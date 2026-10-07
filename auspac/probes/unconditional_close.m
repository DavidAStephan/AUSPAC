% unconditional_close -- ROW N1.6b: CALIBRATE the two steady-state-consistency scalars of the launch-rebased baseline so that the UNCONDITIONAL
% (no-shock) solve CLOSES: AU_Y_GAP(T) = 0 and AU_U_GAP(T) = 0. R0 (backward) -- seconds a pass. ⛔ Touches no model file; it sets ENV for
% auspac_baseline's opt-in 'rebase' mode and iterates. Prints the scalars to carry into the forward regimes (AUSPAC_REBASE_YUP / AUSPAC_REBASE_NADD).
% ENV: UC_T (default 400), UC_ITERS (default 8), AUSPAC_REBASE_WINDOW (default 12). CWD = auspac/model, CALLED BY NAME.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'unconditional_close: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('UC_T')), T = str2double(getenv('UC_T')); end
NIT = 14; if ~isempty(getenv('UC_ITERS')), NIT = str2double(getenv('UC_ITERS')); end
ucset = getenv('UC_SET'); ucdry = strcmp(getenv('UC_DRY'),'1') || ~isempty(ucset);   % see the UC_SET note below
repname = 'unconditional_close_report.txt'; if ucdry, repname = 'unconditional_close_report_DRY.txt'; end
rep = fullfile(root,'probes',repname); fid = fopen(rep,'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if ~isempty(getenv('AUSPAC_SOLVE_ALGO')), options_.solve_algo = str2double(getenv('AUSPAC_SOLVE_ALGO')); fprintf('unconditional_close: AUSPAC_SOLVE_ALGO -- backward solver solve_algo %d (forecast evaluation T2-F, register 1.-715 A1)\n', options_.solve_algo); end
% UC_SET='name=value,...' : POST-COMPILE parameter switches (DIAGNOSTIC). UC_DRY=1 (forced when UC_SET is given): the calibration file is NOT
% written and the report goes to unconditional_close_report_DRY.txt -- a diagnostic pass must never replace the calibration of record.
if ~isempty(ucset)
    kv = regexp(strsplit(ucset, ','), '^\s*(\w+)\s*=\s*([-+0-9.eE]+)\s*$', 'tokens', 'once');
    for q = 1:numel(kv), assert(~isempty(kv{q}), 'UC_SET: bad token'); ipq = find(strcmp(M_.param_names, kv{q}{1}), 1); assert(~isempty(ipq), 'UC_SET: %s is not a parameter', kv{q}{1}); M_.params(ipq) = str2double(kv{q}{2}); end
end
if ucdry, fprintf(fid,'DRY PASS -- calibration file NOT written. UC_SET=[%s]\n', ucset); end
P0 = M_.params;   % AUSPAC_REBASE_NMDEM shifts a parameter of the in-memory model: restore it before every pass, or the shifts COMPOUND
setenv('AUSPAC_RES_CARRY','rebase'); setenv('AUSPAC_REBASE_YGAP','1');
% UC_NMDEM=1 re-centres the demand-gap accumulator at LAUNCH (R0 only -- it breaks the MCE terminal seed, §1.-489). Leave it unset on a
% model built with AUSPAC_NMDEM_NORM=launch (ROW N1.6c), where the accumulator is already centred at the DATA stage.
if strcmp(getenv('UC_NMDEM'),'1'), setenv('AUSPAC_REBASE_NMDEM','1'); else, setenv('AUSPAC_REBASE_NMDEM',''); end
% ⭐ ROW N1.6h (2026-09-21, register §1.-501): TWO PAIRS. The MCE variant reads BOTH legs of its employment target against a reference solved with
% au_nlive = 0 (pf_uref_auspac), so along ITS no-shock path the legs are identically zero and its baseline IS the legs-OFF model. R0 and HY read
% the legs RAW. While the legs' inputs closed on the baseline (AU_Y_GAP does) one pair served all three; the real-wage leg does NOT -- AU_RW_L
% rests at about +2 % on the no-shock path -- and MEASURED with one pair the MCE no-shock u-gap went to -0.81 pp at Q200 (mini N114b).
% Pass 1 = legs ON (R0/HY): YUP, NADD. Pass 2 = legs OFF (the MCE baseline): YUP_REF, NADD_REF.
inl_uc = find(strcmp(M_.param_names, 'au_nlive'), 1); PAIR = nan(2,6);
% ⭐ ROW IG2 (register 1.-539): a THIRD scalar, MUP, on market potential (AU_QADJ_NM's projection), iterated only on a model whose market GVA is the
% demand residual (AU_SD exogenous). YHAT = w*(log Q_NM - QN - QADJ), so raising QADJ by x lowers the market gap by w*x: mup += YHAT(T)/w.
mupOn = ismember('AU_SD', M_.exo_names); wqn_uc = M_.params(strcmp(M_.param_names, 'au_w_qn_nm'));
for pass_uc = 1:2
if pass_uc == 2
    if isempty(inl_uc), break, end
    P0(inl_uc) = 0; fprintf(fid,'\n--- PASS 2: legs OFF (au_nlive = 0) -- the MCE variant''s baseline ---\n');
end
yup = 0; nadd = 0; mup = 0;
fprintf(fid,'unconditional_close | %s | T=%d | window=[%s]\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, getenv('AUSPAC_REBASE_WINDOW'));
fprintf(fid,'%4s %12s %12s | %12s %12s %12s %12s %12s %12s\n','it','YUP','NADD','Y_GAP(T)%','U_GAP(T)pp','I_GAP(T)','PI_GAP(T)','S_GAP(T)','H_GAP(T)%');
G = {'AU_Y_GAP','AU_U_GAP','AU_I_GAP','AU_PI_GAP','AU_S_GAP','AU_H_GAP','AU_YHAT_NM_DEM','AU_TB_GAP','AU_W_G_GAP','AU_YHAT_DW_GAP','AU_RKB_GAP'};
for it = 0:NIT
    M_.params = P0; setenv('AUSPAC_REBASE_YUP', sprintf('%.10g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.10g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.10g', mup));
    [initB, innov0B, ~, lastB] = auspac_baseline(T);
    sim0 = auspac_simul_bw(initB, T, innov0B); rs = (lastB+1):(lastB+T);
    g = @(v) sim0{v}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP'); mg = g('AU_YHAT_NM_DEM');
    v = cellfun(@(n) sim0{n}(rs(end)).data, G);
    fprintf(fid,'%4d %+12.6f %+12.6f | %+12.5f %+12.5f %+12.5f %+12.5f %+12.5f %+12.5f\n', it, yup, nadd, 100*v(1), v(2), v(3), v(4), v(5), 100*v(6));
    fprintf(fid,'     MUP %+12.8f | AU_YHAT_NM_DEM(T) x100 %+10.5f%s\n', mup, 100*mg(end), repmat(' (MUP not iterated: pre-IG2 model)', 1, ~mupOn));
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && (~mupOn || abs(100*mg(end)) < 0.005), break, end
    yup  = yup  - yg(end);            % a negative terminal gap raises every real demand target
    nadd = nadd + 1.5*ug(end)/100;    % u = -100*N_LEVEL/(1-G), G = -0.5 (§1.-486): a negative u-gap lowers the employment target
    if mupOn, mup = mup + mg(end)/wqn_uc; end   % ROW IG2
end
PAIR(pass_uc,:) = [yup, nadd, 100*yg(end), ug(end), mup, 100*mg(end)];
if pass_uc == 1, sim0_on = sim0; it_on = it; end
end
if ~isempty(inl_uc), P0(inl_uc) = 1; M_.params = P0; end
sim0 = sim0_on; it = it_on; yup = PAIR(1,1); nadd = PAIR(1,2); yg = PAIR(1,3)/100; ug = PAIR(1,4); mup = PAIR(1,5); mg = PAIR(1,6)/100;   % the record below describes PASS 1
% ROW N1.6d: WRITE the calibration auspac_baseline READS, stamped with the hash of the model it was made on (never typed anywhere).
if ~ucdry
mdc = java.security.MessageDigest.getInstance('MD5'); fidm = fopen(fullfile(pwd,'consumption_joint.mod'),'r'); mdc.update(fread(fidm, Inf, '*uint8')); fclose(fidm);
fcal = fopen(fullfile(root,'parity','rebase_calibration.txt'),'w');
fprintf(fcal,'# auspac/parity/rebase_calibration.txt -- WRITTEN by auspac/probes/unconditional_close.m, READ by auspac_baseline (res_carry=rebase). NEVER hand-edit.\n');
fprintf(fcal,'# The steady-state-consistency scalars that make the NO-SHOCK solve END at AU_Y_GAP = 0, AU_U_GAP = 0 and, since ROW IG2 (register 1.-539), AU_YHAT_NM_DEM = 0 via MUP (register 1.-489 / 1.-492).\n');
if all(isfinite(PAIR(2,:))), fprintf(fcal,'YUP_REF=%.12g\nNADD_REF=%.12g\nterminal_REF_Y_GAP_pct=%+.6f\nterminal_REF_U_GAP_pp=%+.6f\n', PAIR(2,1), PAIR(2,2), PAIR(2,3), PAIR(2,4)); end
if mupOn && all(isfinite(PAIR(2,:))), fprintf(fcal,'MUP_REF=%.12g\nterminal_REF_YHAT_NM_DEM_x100=%+.6f\n', PAIR(2,5), PAIR(2,6)); end   % ROW IG2 (register 1.-539)
if mupOn, fprintf(fcal,'MUP=%.12g\nterminal_YHAT_NM_DEM_x100=%+.6f\n', PAIR(1,5), PAIR(1,6)); end
fprintf(fcal,'YUP=%.12g\nNADD=%.12g\nmodel_md5=%s\nT=%d\npasses=%d\nterminal_Y_GAP_pct=%+.6f\nterminal_U_GAP_pp=%+.6f\nstamp=%s\n', ...
        yup, nadd, sprintf('%02x', typecast(mdc.digest(), 'uint8')), T, it, 100*yg(end), ug(end), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fclose(fcal);
end
fprintf(fid,'\nROW IG2 (register 1.-539): MUP=%.10g, terminal market gap x100 %+.6f%s\n', mup, 100*mg(end), repmat(' (not iterated: pre-IG2 model)', 1, ~mupOn));
fprintf(fid,'\nCALIBRATED: AUSPAC_REBASE_YUP=%.10g AUSPAC_REBASE_NADD=%.10g  (with AUSPAC_RES_CARRY=rebase AUSPAC_REBASE_YGAP=1 AUSPAC_REBASE_NMDEM=1)\n', yup, nadd);
fprintf(fid,'\n=== the closed no-shock path: every gap-like object at Q1 / Q20 / Q100 / Q200 / Q%d ===\n', T);
en = M_.endo_names; en = en(ismember(en, sim0.name));
for i = 1:numel(en)
    if ~isempty(regexp(en{i}, '_GAP$|^AU_YHAT_NM_DEM$|^AU_YHAT_NMK_DEM$|^AU_RW_L$|^AU_N_HAT$|^AU_N_LEVEL$', 'once'))
        x = sim0{en{i}}(rs).data; fprintf(fid,'%-24s %+11.5f %+11.5f %+11.5f %+11.5f %+11.5f\n', en{i}, x(1), x(20), x(100), x(min(200,T)), x(T));
    end
end
fprintf(fid,'\nUNCONDITIONAL CLOSE: DONE\n'); fprintf('unconditional_close -> %s\n', rep);
