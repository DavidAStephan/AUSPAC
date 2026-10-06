% b1b_partner_probe — ROW B1b (register §1.-391) control C2: every certified arm of shock_defs('equivalence')
% fires EXACTLY the belief partner production's shared shock implies, and nothing else moves because of it.
% CWD CONTRACT: CWD = dd_twin/model, called BY NAME (run_b1b_partner_probe.m), after the pilot.
% OUTPUT: $C3DRY_OUT/b1b_partner_probe_report.txt inside the dry run, else probes/b1b_partner_probe_report_LIVE.txt.
%
% FOR EACH ARM, at a small scale (1e-3, so no arm meets the backward solver's nonlinear edge -- w32g's lesson):
%   F1  dAU_BS_X(Q1) equals the scale for each partner the arm names, and is EXACTLY 0 for every other AU_BS_*
%       state. At Q1 every AU_BS_* lagged input is at baseline and the only contemporaneous chain
%       (AU_BS_QM_GAP/YHAT_NM/YHAT_NMK_GAP -> AU_BS_U_GAP -> AU_BS_I_GAP) starts from laws fed by lags and
%       residuals, so a nonzero there can only be a residual the arm fired;
%   F2  the arm re-run WITHOUT its partner gives the same path (rel 1e-12) for EVERY non-AU_BS_* endogenous and the
%       same shock_base_of base -- the partner changes nothing that is read (B1b is a null) and the certified
%       normalisation is untouched;
%   N   NEGATIVE: F1's test applied to the stripped arm must FAIL for a partnered shock (a check that cannot see
%       a missing partner is not a check).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'b1b_partner_probe: CWD must be dd_twin/model');
root = fileparts(pwd);
od = getenv('C3DRY_OUT');
if isempty(od), report = fullfile(root, 'probes', 'b1b_partner_probe_report_LIVE.txt');
else, report = fullfile(od, 'b1b_partner_probe_report.txt'); end
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('ROW B1b -- the certified arms fire their belief partners (research/model_build/dd_twin_port/lean/ROW_B1b.md) -- %s\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
bsn = M_.endo_names(startsWith(M_.endo_names, 'AU_BS_'));
assert(numel(bsn) == 12, 'b1b_partner_probe: expected 12 AU_BS_* states, found %d', numel(bsn));
oth = setdiff(M_.endo_names(~startsWith(M_.endo_names, 'AU_BS_') & ~startsWith(M_.endo_names, 'AUX_')), {}, 'stable');
T = 40; SC = 1e-3;
[init, innov0, exon, last] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
SE = shock_defs('equivalence');
okall = true; nneg = 0; nfire = 0;
for k = 1:numel(SE)
    sh = SE(k);
    part = sh.exo(startsWith(sh.exo, 'res_bs_'));
    s1 = shock_run_arm(sh, SC, innov0, exon, init, T, last);
    % F1
    f1 = true; txt = '';
    for j = 1:numel(bsn)
        d = s1.(bsn{j})(rs).data(1) - sim0.(bsn{j})(rs).data(1);
        want = 0;
        pn = strrep(lower(bsn{j}), 'au_bs_', 'res_bs_');
        if any(strcmp(part, pn)), want = SC; end
        if abs(d - want) > 1e-12 * max(1, abs(want))
            f1 = false; txt = [txt sprintf(' %s d=%+.3e want %+.3e;', bsn{j}, d, want)]; %#ok<AGROW>
        end
    end
    % F2 (+ N) -- only meaningful for an arm that names a partner
    f2 = true; nn = true;
    if ~isempty(part)
        sh0 = sh; sh0.exo = setdiff(sh.exo, part, 'stable');
        s0p = shock_run_arm(sh0, SC, innov0, exon, init, T, last);
        w2 = 0; w2n = '';
        for j = 1:numel(oth)
            a = s1.(oth{j})(rs).data; b = s0p.(oth{j})(rs).data;
            dj = max(abs(a - b) ./ max(1, abs(a)));
            if ~(dj <= w2), w2 = dj; w2n = oth{j}; end
        end
        if ~(w2 <= 1e-12), f2 = false; end
        txt = [txt sprintf(' F2 worst rel %.1e (%s);', w2, w2n)]; %#ok<AGROW>
        b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last); b0 = shock_base_of(sh.base_kind, s0p, sim0, rs, last);
        if abs(b1 - b0) > 1e-12 * max(1, abs(b1)), f2 = false; end
        txt = [txt sprintf(' base %+.10e vs %+.10e;', b1, b0)]; %#ok<AGROW>
        % N: F1's partner test on the STRIPPED arm must fail
        pj = find(strcmp(strrep(lower(bsn), 'au_bs_', 'res_bs_'), part{1}), 1);
        dneg = s0p.(bsn{pj})(rs).data(1) - sim0.(bsn{pj})(rs).data(1);
        nn = abs(dneg - SC) > 1e-12;     % true = the check WOULD fire on a missing partner
        nneg = nneg + nn; nfire = nfire + 1;
    end
    P('  %-13s %-2s exo {%s}  F1 %d  F2 %d  N %d%s\n', sh.cert, sh.arm, strjoin(sh.exo, ','), f1, f2, nn, txt);
    okall = okall && f1 && f2 && nn;
end
P('  partnered arms: %d ; negative control fired on %d of them\n', nfire, nneg);
assert(nfire == 2, 'b1b_partner_probe: expected exactly 2 partnered arms (eps_s, eps_i), found %d', nfire);
P('B1b PARTNER PROBE: %s\n', ternary(okall, 'ALL PASS', 'FAIL'));
fclose(fid);
type(report);
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
