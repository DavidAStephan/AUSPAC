% pigap_node_diag — RULE P42 K2 DIAGNOSTIC, run BEFORE deciding whether the AU_PI_GAP node is
% mis-transcribed or the RESIDUAL SCALE is. K2 forbids loosening the tolerance; it does not
% forbid finding out which of the two the 1.911e-08 actually is.
%
% THE QUESTION. The node asserts
%     d(AU_PI_GAP) = d(100*diff(log(AU_PQ))) - d(AU_PIBAR)
% If the two right-hand terms are of the SAME order as their difference, an error of 1.9e-08
% means the transcription is WRONG. If they are ORDERS LARGER and nearly cancel, then the
% residual is being normalised by a near-zero and the SCALE is wrong, not the node.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
out  = fullfile(repo, 'research', 'paper_rdp/dd_twin_rdp_2026-08-23', 'pigap_node_diag.txt');
fid = fopen(out, 'w'); fr = @(varargin) fprintf(fid, varargin{:});
fr('AU_PI_GAP NODE DIAGNOSTIC (rule P42 K2)\nrun stamp: %s\n\n', ...
   char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200;
[init, innov0, exon, last] = auspac_baseline(T);
s0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
S  = shock_defs();
IX = readtable(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv','shock_index.csv'), ...
               'TextType','string');

fr('%-14s %12s %12s %12s %12s %12s %12s\n', 'shock', 'max|dPIGAP|', 'max|term A|', ...
   'max|term B|', 'max|abs err|', 'rel to LHS', 'rel to TERMS');
for k = 1:numel(S)
    sh = S(k);
    ixr = IX(strcmp(IX.shock, sh.cert), :);
    [s1, ~] = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
    b1 = shock_base_of(sh.base_kind, s1, s0, rs, last);
    if abs(b1) < 1e-12, fr('%-14s  (base 0 — arm skipped)\n', sh.cert); continue, end
    [s1, ~] = shock_run_arm(sh, ixr.target_size/b1, innov0, exon, init, T, last);

    dg = s1.AU_PI_GAP(rs).data - s0.AU_PI_GAP(rs).data;
    lp = 100*(log(s1.AU_PQ(rs).data) - log(s0.AU_PQ(rs).data));
    a  = diff([0; lp]);
    b  = -(s1.AU_PIBAR(rs).data - s0.AU_PIBAR(rs).data);
    e  = max(abs(a + b - dg));
    sc = max(max(abs(a)), max(abs(b)));
    fr('%-14s %12.4e %12.4e %12.4e %12.4e %12.4e %12.4e\n', ...
       [sh.cert sh.arm], max(abs(dg)), max(abs(a)), max(abs(b)), e, ...
       e/max(max(abs(dg)),realmin), e/max(sc,realmin));
end
fr('\nREAD IT AS: if "rel to TERMS" is at float precision (~1e-14) while "rel to LHS" is not,\n');
fr('the node is CORRECT and the RESIDUAL SCALE was wrong — a difference of two large terms\n');
fr('normalised by their small difference. If BOTH are large, the node is MIS-TRANSCRIBED.\n');
fr('\nPIGAP NODE DIAG: DONE\n');
fclose(fid); fprintf('written %s\n', out); type(out);
