% ig1_ih_diag -- DIAGNOSIS ONLY: why does AU_IH grow ~0.29 %/q over the first 40 quarters of the no-shock path?
% Decomposes diff(log(AU_IH)) term by term (consumption_joint.mod AU_IH equation) and the target AU_IH_TARGET into its legs.
% Call by name with CWD = auspac/model (see ig1_drift_diag.m for the invocation).
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(fileparts(fileparts(pwd)), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig1_ih_diag.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s = simul_backward_model(initB, T, innov0B);
rs = (lastB-11):(lastB+T);                     % 12 quarters of history, then the projection
G = @(v) s{v}(rs).data; X = @(v) [NaN(12,1); innov0B.(v).data];
p = @(n) M_.params(strcmp(M_.param_names, n));
isx = @(v) any(strcmp(M_.exo_names, v));
V = @(v) ifelse(isx(v), X, G, v);
lih = log(G('AU_IH')); L = @(x) [NaN; x(1:end-1)]; D = @(x) [NaN; diff(x)];
tgt = G('AU_IH_TARGET');
term = struct();
term.ecm   = p('au_ecm_pac_ih')*(L(tgt) - L(lih));
term.lag   = p('au_ih_pac_L1')*L(D(lih));
term.pe_o  = V('pe_ih_o');
term.gnc   = p('pac_ih_component1_pac_growth_neutrality_correction')*L(D(G('AU_IH_O')));
term.pehat = p('au_ih_hat_w')*V('pe_ih_hat');
term.ygap  = p('au_ih_ygap_sr')*D(G('AU_Y_GAP'));
term.pop   = p('au_ih_pop')*D(G('AU_POP_L'));
term.dy    = p('au_ih_dy')*D(log(G('AU_YER')));
term.ceg   = p('au_ih_ceg')*L(G('AU_DLN_PH'));
term.res   = V('res_AU_IH');
fn = fieldnames(term); tot = zeros(size(lih));
for k = 1:numel(fn), tot = tot + term.(fn{k}); end
Q = [1 4 8 12 13 14 16 20 30 40 60 100 200] ;         % index 12 = the last history quarter (Q0), 13 = projection Q1
fprintf(fid, 'ig1_ih_diag | diff(log(AU_IH)) x100 by term. Columns: history Q-11..Q0 then projection Q1.. ; index 12 = launch quarter\n');
fprintf(fid, '%-8s', 'idx'); fprintf(fid, '%9d', Q - 12); fprintf(fid, '\n');
for k = 1:numel(fn), fprintf(fid, '%-8s', fn{k}); fprintf(fid, '%+9.4f', 100*term.(fn{k})(Q)); fprintf(fid, '\n'); end
fprintf(fid, '%-8s', 'SUM'); fprintf(fid, '%+9.4f', 100*tot(Q)); fprintf(fid, '\n');
dl = D(lih); fprintf(fid, '%-8s', 'ACTUAL'); fprintf(fid, '%+9.4f', 100*dl(Q)); fprintf(fid, '\n\n');
% the target's legs, and the gap
leg = struct('IH_O', G('AU_IH_O'), 'uc', p('au_ih_uc')*L(G('AU_UC_H_GAP')), 'hd', p('a_ih_hd_w')*L(G('AU_HD_GAP')), ...
             'ph', p('au_ih_ph')*L(G('AU_PH_GAP')), 'pnew', -p('au_ih_pnew')*L(G('AU_P_IH_L') - G('AU_P_C_L'))/100);
fprintf(fid, 'TARGET legs (log points x100) and the ECM gap AU_IH_TARGET(-1) - log AU_IH(-1):\n');
fl = fieldnames(leg);
for k = 1:numel(fl), fprintf(fid, '%-8s', fl{k}); fprintf(fid, '%+9.3f', 100*(leg.(fl{k})(Q) - leg.(fl{k})(12))); fprintf(fid, '   (change since Q0)\n'); end
gp = L(tgt) - L(lih); fprintf(fid, '%-8s', 'GAP'); fprintf(fid, '%+9.3f', 100*gp(Q)); fprintf(fid, '\n');
de = D(G('AU_ELS_L')); fprintf(fid, '%-8s', 'ELS d/q'); fprintf(fid, '%+9.4f', 100*de(Q)); fprintf(fid, '\n');
fprintf(fid, '%-8s', 'PH_GAP');  z = G('AU_PH_GAP'); fprintf(fid, '%+9.3f', 100*z(Q)); fprintf(fid, '\n');
fprintf(fid, '%-8s', 'UC_GAP');  z = G('AU_UC_H_GAP'); fprintf(fid, '%+9.4f', 100*z(Q)); fprintf(fid, '\n');
fprintf(fid, '%-8s', 'HD_GAP');  z = G('AU_HD_GAP'); fprintf(fid, '%+9.4f', 100*z(Q)); fprintf(fid, '\n');
fprintf(fid, '%-8s', 'DLN_PH');  z = G('AU_DLN_PH'); fprintf(fid, '%+9.4f', 100*z(Q)); fprintf(fid, '\n');
fprintf(fid, 'params: ecm %.4f L1 %.4f uc %.4f hd_w %.4f ph %.4f pnew %.4f dwl_scale %.4f ceg %.4f dy %.4f ygap_sr %.4f pop %.4f hat_w %.4f\n', ...
        p('au_ecm_pac_ih'), p('au_ih_pac_L1'), p('au_ih_uc'), p('a_ih_hd_w'), p('au_ih_ph'), p('au_ih_pnew'), p('au_dwl_scale'), p('au_ih_ceg'), p('au_ih_dy'), p('au_ih_ygap_sr'), p('au_ih_pop'), p('au_ih_hat_w'));
fprintf(fid, 'DONE\n'); fprintf('ig1_ih_diag -> %s\n', out);
function y = ifelse(c, a, b, v)
if c, y = a(v); else, y = b(v); end
end
