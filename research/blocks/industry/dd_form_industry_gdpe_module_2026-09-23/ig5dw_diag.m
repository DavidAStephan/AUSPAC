% ig5dw_diag -- DWELLING-SUPPLY-SHOCK REVIEW and IG5's u-gap question (register §1.-550), DIAGNOSIS ONLY, never scoreable. R0, T = 200.
% Call by name with CWD = auspac/model after make_ig5dw_scratch.py. Evidence: evidence/ig5dw_diag.txt.
% PART A (dwellings). One scratch model, three options as switches (see make_ig5dw_scratch.py): (c) record, (b) the gap shock re-cast as rent,
%   (a) the rent device in reference form. Two arms: the dwelling SUPPLY gap (res_AU_YHAT_DW_GAP +0.01, one quarter) and dwelling INVESTMENT
%   (res_AU_IH +0.01, one quarter), whose OD output arrives later through the stock. Per $ of OD GVA change: GDP, market GVA, TLS, consumption.
%   CONTROLS: (1) every option's no-shock path equals the record's (AU_C_RDEV = 0, AU_YER identical); (2) option (c)'s gap arm at Q1
%   reproduces the sector probe's independent leak line (GDP +0.0000, other -1.0000, dQ +0.60338 $bn).
% PART B (IG5). The record's composite u-gap (au_nsec = 1) against the exact sum (au_nsec = 0) on four arms: monetary, non-market, farm,
%   dwellings. The Okun sign on each: the u-gap's extremum over Q1-Q20 against GDP in the same quarter.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')) && isfile(fullfile(pwd, 'ig5dw.mod')), 'ig5dw_diag: CWD must be auspac/model with ig5dw.mod present');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig5dw_diag.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
setenv('AUSPAC_SCRATCH_ZERO_FILL', '1');
dynare('ig5dw', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
fprintf(fid, 'ig5dw_diag | %s | scratch ig5dw of consumption_joint.mod | T=%d | R0 | calibration from the record: YUP %+.8g NADD %+.8g MUP %+.8g\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, rd('YUP'), rd('NADD'), rd('MUP'));
P0 = M_.params; ip = @(n) find(strcmp(M_.param_names, n), 1);
fprintf(fid, 'au_od_rent = %.6f (OD VA per $ of rent, dw_c/s_crent_val); au_kappa_qh = %g; au_rho_dw = %g; au_nsec = %g\n', P0(ip('au_od_rent')), P0(ip('au_kappa_qh')), P0(ip('au_rho_dw')), P0(ip('au_nsec')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T);   % element q = quarter Qq of the projection
s0 = simul_backward_model(initB, T, innov0B);
g0 = @(v) s0{v}(rs).data;
% the no-shock OD path becomes AU_QDW_REF's path (a random walk carried by its residual; history zero-filled, so Q1's step is the level)
qref = g0('AU_Q_DW'); XR = innov0B.data; jr = find(strcmp(exonB, 'res_AU_QDW_REF'), 1); assert(~isempty(jr), 'res_AU_QDW_REF not exogenous');
XR(:, jr) = [qref(1); diff(qref)];
innovR = dseries(XR, lastB+1, exonB);
OPT = {'(c) disclose and keep = the record', 0, 0; '(b) the gap shock re-cast as rent', 0, 1; '(a) the rent device, reference form', 1, 0};
ARM = {'dwelling SUPPLY gap: res_AU_YHAT_DW_GAP +0.01 at Q1', 'res_AU_YHAT_DW_GAP', 0.01; 'dwelling INVESTMENT: res_AU_IH +0.01 at Q1', 'res_AU_IH', 0.01};
QA = [1 2 4 8 20 40 100];
fprintf(fid, '\n================ PART A: the dwelling-supply-shock options ================\n');
for o = 1:size(OPT, 1)
    M_.params = P0; M_.params(ip('au_rent_a')) = OPT{o, 2}; M_.params(ip('au_rent_b')) = OPT{o, 3};
    sN = simul_backward_model(initB, T, innovR); gN = @(v) sN{v}(rs).data;
    y = gN('AU_YER'); sh = 100*gN('AU_Q_DW')./y;
    fprintf(fid, '\n--- OPTION %s ---\n', OPT{o, 1});
    fprintf(fid, 'CONTROL no-shock: max|AU_C_RDEV| = %.3e $bn; max|AU_YER - record|/AU_YER = %.3e; dwellings share of GDP %% Q1/Q20/Q100/Q200 = %.3f / %.3f / %.3f / %.3f\n', ...
            max(abs(gN('AU_C_RDEV'))), max(abs(y - g0('AU_YER'))./y), sh([1 20 100 200]));
    for k = 1:size(ARM, 1)
        j = find(strcmp(exonB, ARM{k, 2}), 1); assert(~isempty(j), '%s not exogenous', ARM{k, 2});
        X1 = XR; X1(1, j) = X1(1, j) + ARM{k, 3};
        s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB)); d = @(v) s1{v}(rs).data - sN{v}(rs).data;
        dq = d('AU_Q_DW'); dy = d('AU_YER'); dn = d('AU_Q_NM'); dt = d('AU_TLS'); dcr = d('AU_C_RDEV'); dc = d('AU_HH_COR') + dcr; dih = d('AU_IH'); du = d('AU_U_GAP');
        fprintf(fid, '  ARM %s\n  %-6s %10s | per $ of dQ_DW: %8s %8s %8s %8s %8s | %10s\n', ARM{k, 1}, 'q', 'dQ_DW $bn', 'GDP', 'market', 'TLS', 'cons', 'IH', 'u-gap pp');
        for q = QA
            r = [dy(q) dn(q) dt(q) dc(q) dih(q)] / dq(q); if abs(dq(q)) < 0.01*max(abs(dq)), r = NaN(1, 5); end
            fprintf(fid, '  Q%-5d %+10.5f |                 %+8.4f %+8.4f %+8.4f %+8.4f %+8.4f | %+10.5f\n', q, dq(q), r, du(q));
        end
        W = {1:40, 41:200};
        for w = 1:2
            ww = W{w};
            fprintf(fid, '  CUMULATIVE Q%d-Q%d, $bn: OD GVA %+9.4f | market GVA %+9.4f | GDP %+9.4f | consumption %+9.4f (of which rent deviation %+9.4f) | dwelling inv %+9.4f\n', ...
                    ww(1), ww(end), sum(dq(ww)), sum(dn(ww)), sum(dy(ww)), sum(dc(ww)), sum(dcr(ww)), sum(dih(ww)));
        end
    end
end
% ---- PART B: IG5, the composite u-gap against the exact sum --------------------------------------------------------------------------------
fprintf(fid, '\n================ PART B: IG5 -- the u-gap, composite (au_nsec = 1, the record) vs exact sum (au_nsec = 0), rent switches OFF ================\n');
fprintf(fid, '⚠ au_nsec = 0 is NOT re-calibrated and its u-gap HISTORY was built with the composite: the no-shock path carries a launch seam. Every arm\n');
fprintf(fid, '  number below is a DIFFERENCE of two solves at the SAME au_nsec, so the seam cancels to first order; the no-shock rows do not.\n');
ARMB = {'monetary 100 bp (res_AU_I_GAP + res_bs_i_gap +0.25 at Q1)', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25; ...
        'non-market supply gap (res_AU_YHAT_NMK_GAP +0.01)', {'res_AU_YHAT_NMK_GAP'}, 0.01; ...
        'farm supply gap (res_AU_YHAT_AG_GAP +0.01)', {'res_AU_YHAT_AG_GAP'}, 0.01; ...
        'dwelling supply gap (res_AU_YHAT_DW_GAP +0.01)', {'res_AU_YHAT_DW_GAP'}, 0.01};
QB = [1 2 4 8 12 16 20];
for ns = [1 0]
    M_.params = P0; M_.params(ip('au_nsec')) = ns;
    sN = simul_backward_model(initB, T, innovR); gN = @(v) sN{v}(rs).data; ug = gN('AU_U_GAP');
    fprintf(fid, '\n--- au_nsec = %d --- no-shock AU_U_GAP pp Q1/Q4/Q20/Q100/Q160/Q200 = %+.4f / %+.4f / %+.4f / %+.4f / %+.4f / %+.4f\n', ns, ug([1 4 20 100 160 200]));
    for k = 1:size(ARMB, 1)
        X1 = XR;
        for e = 1:numel(ARMB{k, 2}), j = find(strcmp(exonB, ARMB{k, 2}{e}), 1); assert(~isempty(j), '%s not exogenous', ARMB{k, 2}{e}); X1(1, j) = X1(1, j) + ARMB{k, 3}; end
        s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
        dl = @(v) 100*(log(s1{v}(rs).data) - log(sN{v}(rs).data)); du = s1{'AU_U_GAP'}(rs).data - ug;
        dy = dl('AU_YER'); dnn = dl('AU_N'); dnm = dl('AU_N_MKT');
        [~, iq] = max(abs(du(1:20))); if abs(dy(iq)) < 1e-3, verd = 'UNDEFINED (GDP flat, |dGDP| < 0.001 %)'; elseif sign(du(iq)) ~= sign(dy(iq)), verd = 'RIGHT-SIGNED'; else, verd = 'WRONG-SIGNED'; end
        fprintf(fid, '  ARM %s\n  %-10s', ARMB{k, 1}, 'q'); fprintf(fid, ' %8s', "Q" + string(QB)); fprintf(fid, '\n');
        fprintf(fid, '  %-10s', 'GDP %'); fprintf(fid, ' %+8.4f', dy(QB)); fprintf(fid, '\n');
        fprintf(fid, '  %-10s', 'u-gap pp'); fprintf(fid, ' %+8.4f', du(QB)); fprintf(fid, '\n');
        fprintf(fid, '  %-10s', 'N %'); fprintf(fid, ' %+8.4f', dnn(QB)); fprintf(fid, '\n');
        fprintf(fid, '  %-10s', 'N_MKT %'); fprintf(fid, ' %+8.4f', dnm(QB)); fprintf(fid, '\n');
        fprintf(fid, '  u-gap extremum over Q1-Q20: %+.4f pp @Q%d with GDP %+.4f %% there -> OKUN %s\n', du(iq), iq, dy(iq), verd);
    end
end
fprintf(fid, '\nIG5DW DIAG: DONE\n'); fprintf('ig5dw_diag -> %s\n', out);

