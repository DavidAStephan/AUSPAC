function bv3_pac_profile(out, root, host)
% bv3_pac_profile -- PROBE BV3-P2 (programme OB, row BV3, specs/BV3_SPEC.md section 4). The FORM K profile of a PAC host's error-correction speed:
% the PAC-consistent concentrated SSR over a speed grid with the host's OWN LAG and SHORT-RUN LEGS HELD at their shipped values and the h vector
% and growth-neutrality correction RE-MINTED at every grid point (pac.update.expectation after the block driver has run in the base workspace of a
% SCRATCH copy `root` = <scratch>/auspac). Generalises close_out_2026-11-13/tools/a3/tr_pac_t0.m from two hosts to six (one host per call; one
% MATLAB per call, run by build/BV3/tools/bv3_p2.sh). A READ: no wall, no edit of the live tree. The block driver rewrites tracked artefacts in
% `root`; dbase_updated.mat is backed up and restored, the scratch copy is re-synced per host by the runner.
%   host: 'consumption' | 'binv' | 'hours' | 'price' | 'dwelling' | 'mining'
%   out : the text output (machine lines start BV3K / BV3S / BV3TR / BV3CHK); a .mat of the h grid is written beside it (<out without .txt>_H.mat)
% STOPS (record-exact; the token is 'BV3 PROFILE (<host>): STOP <checks>' instead of DONE when one fails):
%   C-H  the block's h at the record point equals the joint's (max |diff| < 1e-9)
%   C-R  the hand-built residual at the record point equals the baseline's inverted res_AU_* (< 1e-8)
%   C-V  h moves with the speed (max |h - h_record| > 1e-3 at the grid ends)
%   C-N  the block's own native line is reproduced (speed and lag to 1e-4, t to 1e-3: the report prints native and s.e. to 6 decimals, so a t
%        recomputed from them carries up to ~2e-4 of rounding) against the block report READ BEFORE the driver rewrites it (not consumption)
%   C-P  price only: the re-derived au_pq_rer and au_pq_pitar at the record point equal the joint's compiled values to 1e-9
%   C-MC consumption, binv, dwelling, mining: the own lag the MC14/MC15 derivation reads is the block's held lag (1e-9). The expectation constant
%        is RE-DERIVED at every grid point as apply_review_rows.m:987-1008 does (rows MC14/MC15), before C-H and C-R (fix round 2026-12-03)
% PRINTED, NOT A STOP: C-L (the expectation is affine in h: E(h_record) vs A0 + B*h_record), C-D (dwelling/mining against TR2's published sets).
% Token on success: 'BV3 PROFILE (<host>): DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
c = host_cfg(host);
fid = fopen(out, 'w'); assert(fid > 0, 'bv3_pac_profile: cannot open %s', out);
p = @(varargin) fprintf(fid, varargin{:});
stops = {};
p('BV3 PROFILE (%s) | root %s | stamp %s\n', host, root, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
p('form K: speed grid, own lag(s) and short-run legs HELD at the shipped values, h and the growth-neutrality correction re-minted per grid point\n');
% ---------------- C-N input: the block report as it stands BEFORE the driver rewrites it
repf = fullfile(root, 'blocks', [c.blk '_block_report.txt']); rep0 = fileread(repf);
% ---------------- stage 1: the block driver, then the mint on the grid
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.bv3bak']);
if strcmp(host, 'price')
    % RUN-1 fix (2026-12-04): prices.m's control C2-C8 asserts on the data base AS THE PILOT HANDS IT OVER at step 7c; the post-pilot
    % dbase_updated.mat (record and workspace alike) carries AU_PIBAR from 1993Q1, which trips it. Replay the pilot's own steps 1 to 7b,
    % verbatim from <root>/run_pilot.m, in the base workspace before the driver (deterministic: the same code on the same inputs).
    rp_txt = splitlines(fileread(fullfile(root, 'run_pilot.m')));
    it = find(strcmp(strtrim(rp_txt), 'try'), 1); ip = find(strcmp(strtrim(rp_txt), 'prices;'), 1);
    assert(~isempty(it) && ~isempty(ip) && ip > it + 10, 'bv3_pac_profile: cannot locate the pilot prefix (try .. prices;) in run_pilot.m');
    pre = strjoin(rp_txt(it+1:ip-1), newline);
    assert(contains(pre, 'build_dbase.m') && contains(pre, 'employment;') && ~contains(pre, 'prices;'), 'bv3_pac_profile: the pilot prefix is not steps 1 to 7b');
    % the replay rewrites the earlier blocks' reports (bv3_p2.sh checks each later host's report against its start state): snapshot them all
    rpf = dir(fullfile(root, 'blocks', '*_block_report.txt')); snap = tempname; mkdir(snap);
    for k = 1:numel(rpf), copyfile(fullfile(rpf(k).folder, rpf(k).name), fullfile(snap, rpf(k).name)); end   % byte copies (shasum-checked)
    assignin('base', 'root', root); tic; evalc('evalin(''base'', pre)');
    p('pilot prefix replayed (run_pilot.m lines %d to %d: steps 1 to 7b) in %.0f s\n', it+1, ip-1, toc);
    for k = 1:numel(rpf)   % put back every report but the host's own (C-N read it above; the runner restores it at the end)
        if strcmp(rpf(k).name, [c.blk '_block_report.txt']), continue, end
        copyfile(fullfile(snap, rpf(k).name), fullfile(rpf(k).folder, rpf(k).name));
    end
    rmdir(snap, 's');
    p('the %d block reports the replay rewrote are put back\n', numel(rpf) - 1);
    cd(fullfile(root, 'blocks'));
end
tic; evalc(sprintf('evalin(''base'', ''%s'')', c.blk)); p('block driver %s ran in %.0f s\n', c.blk, toc);
if evalin('base', 'exist(''rangePAC'', ''var'')')
    rp = evalin('base', 'rangePAC'); rsrc = 'the block''s rangePAC';
else
    ro = evalin('base', 'rangeOLS'); rp = (ro(1)+5):ro(end); rsrc = 'rangeOLS(1)+5..rangeOLS(end) [inferred: the other hosts'' rule; this block defines no rangePAC]';
end
r1 = char(rp(1)); r2 = char(rp(end));
% C-N: the block's native fit, from the base workspace the driver left, against the report read above
if ~isempty(c.nat)
    nT = evalin('base', c.nat.T); nN = evalin('base', c.nat.N); cn_ok = true;
    for k = 1:size(c.nat.par, 1)
        pn_ = c.nat.par{k, 1}; vdrv = evalin('base', c.nat.par{k, 2}); tdrv = nT(strcmp(nN, pn_));
        tk = regexp(rep0, ['ANCHOR TEST ' pn_ '\s+native\s+([-+0-9.]+)\s+s\.e\.\s+([0-9.]+)'], 'tokens', 'once');
        if isempty(tk) || ~isscalar(tdrv)
            p('BV3CHK | %s | C-N | %s: no ANCHOR TEST line or no t in the driver | STOP\n', host, pn_); cn_ok = false; continue
        end
        vrep = str2double(tk{1}); serep = str2double(tk{2}); trep = vrep/serep;
        okk = abs(vdrv - vrep) < 1e-4 && abs(tdrv - trep) < 1e-3;
        p('BV3CHK | %s | C-N | %s driver %+.6f (t %+.4f) vs report %+.6f (t %+.4f) | %s\n', host, pn_, vdrv, tdrv, vrep, trep, tern(okk, 'PASS', 'STOP'));
        cn_ok = cn_ok && okk;
        p('BV3S | %s | FULL | %s | %+.6f | t %+.4f\n', host, pn_, vdrv, tdrv);
    end
    if ~cn_ok   % finding BV3.7a: the driver seeds rng(20260820, twister) at its top, so the annealing draws do not depend on what ran before it
        stops{end+1} = 'C-N';
        p('C-N STOP: before calling the tool broken, compare the driver numbers above with the pilot log lines of block %s. The RNG is seeded by the driver itself, so a difference means its INPUTS differ (dbase_updated.mat as the whole pilot left it, against what the block saw mid-pilot)\n', c.blk);
    end
else
    p('BV3CHK | %s | C-N | not applicable (no NLS call in this block; C-H and C-R carry the frame) | PASS\n', host);
end
if strcmp(host, 'hours')   % FORM S on the ex-2020-21 sample: the block's own employment_xcovid_nls device, run by the driver (xn)
    if evalin('base', 'exist(''xn'', ''var'')')
        xn = evalin('base', 'xn');
        p('BV3S | hours | XCOVID | au_ecm_pac_l | %+.6f | t %+.4f\n', xn.cEC, xn.tEC);
        p('BV3S | hours | XCOVID | au_l_pac_L1 | %+.6f | t %+.4f\n', xn.cL1, xn.tL1);
        p('BV3S | hours | XCOVID | au_l_dy | %+.6f | t %+.4f\n', xn.cdy, xn.tdy);
    else
        p('BV3S | hours | XCOVID | MISSING (xn not in the base workspace)\n'); stops{end+1} = 'XCOVID';
    end
end
pb = @(n) gparam(n);   % reads the LIVE global M_ (an anonymous function over M_ would capture a snapshot: sp_d_pacnls's first-run bug)
hn = M_.param_names(startsWith(M_.param_names, c.hp) | strcmp(M_.param_names, c.gn));
assert(nnz(strcmp(hn, c.gn)) == 1, 'bv3_pac_profile: the growth-neutrality parameter %s is not in the block', c.gn);
ec0 = pb(c.ec); l10 = pb(c.l1);
G = round([0.002 0.005 0.01:0.01:0.30, 0.35:0.05:0.60]*1000)/1000; G = G(abs(G - ec0) > 1e-9); EC = sort([G ec0]); i0 = find(EC == ec0, 1);
H = nan(numel(hn), numel(EC)); RER = zeros(1, numel(EC)); PIT = zeros(1, numel(EC)); nfail = 0; tic;
if c.price
    PJ = jsondecode(fileread(fullfile(root, 'ported', 'model_object.json')));
    pj = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
    th_rer = pj('theta_rer'); b0pq = pj('b0_pQ'); pn = cellstr(M_.param_names);
    rxs = {'^h_pac_pq_component1_var_AUX_DIFF_\d+_lag_1$', '^h_pac_pq_component2_var_AUX_DIFF_\d+_lag_1$', ...
           '^h_pac_pq_component1_var_AU_PIBAR_lag_1$', '^h_pac_pq_component2_var_AU_PIBAR_lag_1$'};
    for k = 1:numel(rxs), assert(nnz(~cellfun(@isempty, regexp(pn, rxs{k}, 'once'))) == 1, 'bv3_pac_profile: not exactly one parameter matches %s', rxs{k}); end
    hpat = @(rx) gparam(pn{~cellfun(@isempty, regexp(pn, rx, 'once'))});
    p('price: au_pq_rer(s) = theta_rer %.6g x s / b0_pQ %.6g (ported object); au_pq_pitar(s) = 1 - L1 - GN(s) - h_growth(s) - 100 h_PIBAR(s) (prices.m WP3 form)\n', th_rer, b0pq);
end
for i = 1:numel(EC)
    set_param_value(c.ec, EC(i));
    try
        evalc(sprintf('pac.update.expectation(''%s'')', c.pac)); H(:, i) = cellfun(pb, hn);
        if c.price
            tw = pb('au_pq_hat_tw');
            hg = hpat(rxs{1}) + tw*hpat(rxs{2}); hp = hpat(rxs{3}) + tw*hpat(rxs{4});
            PIT(i) = 1 - pb('au_pq_pac_L1') - pb(c.gn) - hg - 100*hp; RER(i) = th_rer*EC(i)/b0pq;
        end
    catch
        nfail = nfail + 1;
    end
end
set_param_value(c.ec, ec0);
p('stage 1: %d h parameters re-minted on %d speed points in %.0f s (%d failed); record speed %.6g, own lag %.6g held\n', numel(hn), numel(EC), toc, nfail, ec0, l10);
copyfile([dbu '.bv3bak'], dbu); delete([dbu '.bv3bak']);   % fix round 2 (2026-12-04): a .bv3bak left behind now means this host did not finish (bv3_p2.sh reads it so)
% ---------------- stage 2: the joint model's history
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf), 'bv3_pac_profile: an h parameter of the block is not in the joint: %s', strjoin(hn(~tf), ','));
% ROWS MC14 and MC15 (fix round 2026-12-03, build finding BV3.1). After the mint, build_joint.m:38 calls apply_review_rows.m, whose lines 987-1008
% REPLACE the minted expectation constant of consumption, dwellings and business investment (MC14) and of mining (MC15) by a DERIVED value: from
% that point's own minted own-growth loading (AUX_DIFF_10) and growth-neutrality correction, the held own lag(s) and au_g_y. The pilot ships the
% derived constant at EVERY speed, so the profile re-derives it at every grid point exactly as apply_review_rows does; C-H and C-R then compare like
% with like, and the no-constant specs profile the model the pilot builds. Printed per grid point (BV3MC): minted, derived, and the apply_review_rows
% assert (MC14 :993, 0.4*c0 < c1 < c0; MC15 :1005, the share in (0.001, 0.005)). A failing assert would abort that speed's pilot inside build_joint;
% bv3_natives.py sends such a candidate to the principal instead of spending a pilot on it (finding BV3.3).
Hm = H; mcf = mc_cfg(host);
if ~isempty(mcf)
    kc = find(strcmp(hn, mcf.c)); kg = find(strcmp(hn, c.gn)); kd = []; if ~isempty(mcf.d), kd = find(strcmp(hn, mcf.d)); end
    assert(numel(kc) == 1 && numel(kg) == 1 && (isempty(mcf.d) || numel(kd) == 1), 'bv3_pac_profile ROW MC14: %s, %s or %s is not exactly once in the block h vector', mcf.c, mcf.d, c.gn);
    gy = pv('au_g_y')/100;
    assert(isscalar(gy) && isfinite(gy) && gy > 0.003 && gy < 0.01, 'bv3_pac_profile ROW MC14: au_g_y is not a parameter of the joint in (0.3, 1)');
    lg = zeros(1, numel(mcf.lags));
    for k = 1:numel(mcf.lags)
        v = pv(mcf.lags{k}); assert(isscalar(v) && isfinite(v), 'bv3_pac_profile ROW MC14: %s is not a parameter of the joint', mcf.lags{k}); lg(k) = v;
    end
    dlag = abs(lg(1) - l10);
    p('BV3CHK | %s | C-MC | the own lag %s held in the block %.12g vs the joint %.12g (the lag the derivation reads): |d| %.1e | %s\n', host, mcf.lags{1}, l10, lg(1), dlag, tern(dlag < 1e-9, 'PASS', 'STOP'));
    if ~(dlag < 1e-9), stops{end+1} = 'C-MC'; end
    p('ROWS MC14/MC15: %s re-derived at every grid point (au_g_y %.10g, own lag(s) %s); BV3MC | host | speed | minted | derived | assert\n', mcf.c, 100*gy, strtrim(sprintf('%.10g ', lg)));
    for i = 1:numel(EC)
        if ~all(isfinite(H(:, i))), continue, end
        c0 = H(kc, i);
        if mcf.mining
            ad = (1 - sum(lg) - H(kg, i))*gy; c1 = c0 + ad; okm = ad > 0.001 && ad < 0.005; rtxt = sprintf('MC15 share %.6f in (0.001, 0.005)', ad);
        else
            c1 = (1 - sum(lg) - H(kd, i) - H(kg, i))*gy; okm = c1 > 0.4*c0 && c1 < c0; rtxt = sprintf('MC14 ratio %.4f in (0.4, 1)', c1/c0);
        end
        H(kc, i) = c1;
        p('BV3MC | %s | %.3f | minted %+.12g | derived %+.12g | %s | %s\n', host, EC(i), c0, c1, rtxt, tern(okm, 'OK', 'FAIL'));
    end
end
[dh, jh] = max(abs(P0(ix) - H(:, i0))); p('BV3CHK | %s | C-H | block h at the record point vs the joint: max|diff| %.2e (largest at %s) | %s\n', host, dh, hn{jh}, tern(dh < 1e-9, 'PASS', 'STOP'));
if ~(dh < 1e-9), stops{end+1} = 'C-H'; end
if c.price
    dr = abs(RER(i0) - pv('au_pq_rer')); dp = abs(PIT(i0) - pv('au_pq_pitar'));
    p('BV3CHK | price | C-P | au_pq_rer %.12f vs joint %.12f (|d| %.1e); au_pq_pitar %.12f vs joint %.12f (|d| %.1e) | %s\n', RER(i0), pv('au_pq_rer'), dr, PIT(i0), pv('au_pq_pitar'), dp, tern(dr < 1e-9 && dp < 1e-9, 'PASS', 'STOP'));
    if ~(dr < 1e-9 && dp < 1e-9), stops{end+1} = 'C-P'; end
end
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
[init, desc] = get_base(); M_.params = P0;
q = db.dates.strings; q = q(:); n = numel(q); qi = init.dates.strings; qi = qi(:); [tq, lq] = ismember(q, qi);
need = setdiff(intersect(init.name, [M_.endo_names; M_.exo_names]), db.name); nf = 0;
for k = 1:numel(need)   % a model name the data base lacks (an exogenous reference, a declared lag state): from the baseline's init, aligned by date
    x = nan(n, 1); v = init{need{k}}.data; x(tq) = v(lq(tq)); db.(need{k}) = dseries(x, db.dates(1), need{k}); nf = nf + 1;
end
p('data: dbase_updated.mat (restored), %d model name(s) filled from the baseline''s init\n', nf);
% RUN-1 fix (2026-12-04): before it inverts the residuals, the baseline RE-EVALUATES the joint's equations for pe_eval_names() on the data
% base (auspac_baseline.m:114), AU_HH_TARGET first among them: the joint's target differs from dbase_updated.mat's by up to 3.4 %% at 2022Q2
% (record tree and BV workspace alike). C-R compares with that inversion, so the profile's history takes the same step. (Not init: init
% also carries the launch re-base's target shifts, applied after the inversion.)
en = pe_eval_names(); pre_ = cell(numel(en), 1);
for k = 1:numel(en), if any(strcmp(db.name, en{k})), pre_{k} = db{en{k}}.data; end, end
db = equation.evaluate(db, en);
for k = 1:numel(en)
    if ~isempty(pre_{k}), a = pre_{k}; x = db{en{k}}.data; okd = isfinite(a) & isfinite(x);
        if any(okd) && max(abs(a(okd) - x(okd))) > 1e-12, [mx, jx] = max(abs(a(okd) - x(okd))); qo = q(okd); p('data: %s re-evaluated as the baseline does (max change %.3e at %s)\n', en{k}, mx, qo{jx}); end
    end
end
p('data: the %d equations of pe_eval_names() re-evaluated on the data base (auspac_baseline.m:114)\n', numel(en));
g = @(nm) db{nm}.data; L = @(x, k) [nan(k, size(x, 2)); x(1:end-k, :)]; D = @(x) [nan; diff(x)];
% the expectation is AFFINE in h (the consumption pe_yh carries a non-h term): A0 at h = 0, then one basis column per h parameter
isgn = strcmp(hn, c.gn); kh = find(~isgn); Bs = zeros(n, numel(hn));
M_.params = P0; M_.params(ix) = 0; A0 = efun(equation.evaluate(db, c.pe(:, 1)'), c.pe, pv);
for k = kh(:)'
    M_.params = P0; M_.params(ix) = 0; M_.params(ix(k)) = 1; Bs(:, k) = efun(equation.evaluate(db, c.pe(:, 1)'), c.pe, pv) - A0;
end
M_.params = P0; Erec = efun(equation.evaluate(db, c.pe(:, 1)'), c.pe, pv);
hs = H(:, i0); hs(isgn) = 0; dl_ = Erec - (A0 + Bs*hs); okl = isfinite(dl_);
p('C-L (printed) the expectation at the record h vs A0 + B*h: max|diff| %.2e over %d quarters\n', max(abs(dl_(okl))), sum(okl));
% ---------------- the host: LHS, gap, own lag, the growth-neutrality regressor, the held short-run legs, the speed-dependent legs (price)
T0 = @(cf, x) addt(cf, x, n);
switch host
    case 'consumption'
        y = log(g('AU_HH_COR')); dref = L(D(g('AU_HH_OCOR_L')), 1); gap = L(g('AU_HH_TARGET'), 1) - L(y, 1);
        SRh = T0(pv('b3_c'), g('AU_Y_GAP')) + T0(pv('alpha_c_wb'), L(D(g('AU_WT_H_REAL_GAP')), 1) + T0(pv('au_cwg_on'), L(D(g('AU_ELS_L')), 1) - g('X_AU_DELSREF'))) ...
            + T0(pv('au_c_dsr'), D(g('AU_DSR_GAP'))) + T0(pv('au_c_dep'), D(g('AU_DEP_INC_GAP'))) + T0(pv('au_c_trwb'), L(D(g('AU_TR_H_REAL_GAP')), 1));
    case 'binv'
        y = log(g('AU_IB_NM')); dref = L(D(g('AU_IB_NM_O')), 1); gap = L(g('AU_IB_NM_TARGET'), 1) - L(y, 1);
        SRh = T0(pv('au_ib_nm_pac_L2'), L(g('AU_DLN_IB1'), 1)) + T0(pv('au_binv_df'), g('AU_DF_G')) + T0(pv('au_binv_kacc'), L(g('AU_Q_GAP'), 1));
    case 'hours'
        y = log(g('AU_L_MKT')); dref = L(D(g('AU_L_O')), 1); gap = L(g('AU_L_TARGET'), 1) - L(y, 1);
        SRh = T0(pv('au_l_pac_L2'), g('AU_DLN_L2')) + T0(pv('au_l_pac_L3'), L(g('AU_DLN_L2'), 1)) + T0(pv('au_l_ygap_sr'), g('AU_YHAT_NM_DEM')) + T0(pv('au_l_dy'), D(g('AU_YHAT_NM_DEM')));
    case 'price'
        y = log(g('AU_PQ_NM')); dref = L(D(g('AU_PQ_O')), 1); gap = L(g('AU_PQ_TARGET'), 1) - L(y, 1);
        SRh = T0(pv('au_pq_ulc_sr'), g('AU_PIW_GAP')/100) + T0(pv('au_pq_ygap_sr'), g('AU_YHAT_NM_DEM')) + T0(pv('au_pq_uck_sr'), D(g('AU_RKB_GAP')));
        pdv = g('AU_PITAR_DEV'); rq = L(g('AU_RER_PQ_EQ'), 1);
    case 'dwelling'
        y = log(g('AU_IH')); dref = L(D(g('AU_IH_O')), 1); gap = L(g('AU_IH_TARGET'), 1) - L(y, 1);
        SRh = T0(pv('au_ih_ygap_sr'), D(g('AU_Y_GAP'))) + T0(pv('au_ih_pop'), D(g('AU_POP_L')) - pv('au_g_pop')/100) + T0(pv('au_ih_dy'), D(log(g('AU_YER')))) + T0(pv('au_ih_ceg'), L(g('AU_DLN_PH'), 1));
    case 'mining'
        y = log(g('AU_IB_M')); dref = L(D(g('AU_ELS_L')), 1); gap = L(g('AU_IB_M_O'), 1) - L(y, 1);
        SRh = T0(pv('au_ib_m_pcom_sr'), D(g('AU_PCOM_AUD_L'))) + T0(pv('au_ib_m_kgap'), L(g('AU_KM_TGAP'), 1));
end
dl = D(y); lag1 = L(dl, 1);
SRs = zeros(n, numel(EC));
if c.price, for i = 1:numel(EC), SRs(:, i) = T0(PIT(i), pdv/100) + T0(RER(i), rq); end, end
Eg = nan(n, numel(EC)); for i = 1:numel(EC), if all(isfinite(H(:, i))), hv = H(:, i); hv(isgn) = 0; Eg(:, i) = A0 + Bs*hv + H(isgn, i)*dref; end, end
i1 = find(strcmp(q, r1), 1); i2 = find(strcmp(q, r2), 1); inr = false(n, 1); inr(i1:i2) = true;
ok0 = inr & all(isfinite([dl gap lag1 SRh Eg(:, i0) SRs(:, i0)]), 2); T = sum(ok0);
Y = nan(n, numel(EC)); for i = 1:numel(EC), Y(:, i) = dl - Eg(:, i) - EC(i)*gap - l10*lag1 - SRh - SRs(:, i); end
e0 = Y(:, i0);
rr = desc.residuals; rq_ = rr.dates.strings; [tq2, iq2] = ismember(rq_(:), q); rs = nan(n, 1); rd = rr{c.res}.data; rs(iq2(tq2)) = rd(tq2); ck = ok0 & isfinite(rs);
dR = max(abs(e0(ck) - rs(ck)));
p('host sample %s..%s (T %d; %s %s..%s) | record residual sd %.6f\n', q{find(ok0, 1)}, q{find(ok0, 1, 'last')}, T, rsrc, r1, r2, std(e0(ok0)));
p('BV3CHK | %s | C-R | hand-built residual at the record point vs the baseline''s inverted %s: max|diff| %.2e over %d quarters | %s\n', host, c.res, dR, sum(ck), tern(sum(ck) > 20 && dR < 1e-8, 'PASS', 'STOP'));
if ~(sum(ck) > 20 && dR < 1e-8)
    stops{end+1} = 'C-R';
    % RUN-1 diagnostic (2026-12-04): where the hand-built residual departs from the baseline's, and which leg the departure loads on
    dd = e0 - rs; [~, ord] = sort(abs(dd), 'descend'); ord = ord(ck(ord)); ord = ord(1:min(8, numel(ord)));
    for k = ord(:)', p('C-R DIAG | %s | hand %+.6e | baseline %+.6e | diff %+.6e\n', q{k}, e0(k), rs(k), dd(k)); end
    p('C-R DIAG | diff: mean %+.3e sd %.3e over %d quarters\n', mean(dd(ck)), std(dd(ck)), sum(ck));
    legs = {'gap', gap; 'lag1', lag1; 'SRh', SRh; 'E(h)', Eg(:, i0); 'dref', dref; 'dl', dl};
    for k = 1:size(legs, 1)
        x = legs{k, 2}; okk = ck & isfinite(x);
        if sum(okk) > 20, b_ = x(okk) \ dd(okk); r2_ = 1 - sum((dd(okk) - b_*x(okk)).^2)/sum(dd(okk).^2); p('C-R DIAG | diff on %-5s: coef %+.4e R2 %.3f\n', legs{k, 1}, b_, r2_); end
    end
end
cv1 = max(abs(H(:, 1) - H(:, i0))); cv2 = max(abs(H(:, end) - H(:, i0)));
p('BV3CHK | %s | C-V | max|h - h_record| at speed %.3f %.2e, at %.3f %.2e | %s\n', host, EC(1), cv1, EC(end), cv2, tern(cv1 > 1e-3 && cv2 > 1e-3, 'PASS', 'STOP'));
if ~(cv1 > 1e-3 && cv2 > 1e-3), stops{end+1} = 'C-V'; end
if c.price, p('C-P (printed) max |AU_PITAR_DEV| on the sample %.3e (expected 0, prices.m:2324)\n', max(abs(pdv(ok0)))); end
% ---------------- the profiles
tr = (1:n)'; one = ones(n, 1); t1 = L(tr, 1);
i08 = find(strcmp(q, '2008Q4'), 1); stepL = L(double(tr >= i08), 1);   % the target step of sp_d_detrm.m (section 1.-820): 1 from 2008Q4 on the lagged target
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
specs = c.specs;
for xcv = [false true]
    Dm = zeros(n, 0); slab = 'FULL';
    if xcv, ixc = find(cov & ok0); Dm = zeros(n, numel(ixc)); for k = 1:numel(ixc), Dm(ixc(k), k) = 1; end, slab = 'DUMMIES'; end
    p('\n=== %s (T %d)%s\n', slab, T, tern(xcv, ': one dummy on each quarter 2020Q1-2021Q4 in the sample', ': no dummies'));
    for s = 1:numel(specs)
        switch specs{s}
            case 'none',        Zx = zeros(n, 0);
            case 'const+trend', Zx = [one t1];
            case 'step2008Q4',  Zx = stepL;
        end
        Z = [Zx Dm]; S = prof(Y, Z, ok0); [smin, im] = min(S); lr = T*log(S/smin); ci = EC(lr <= 3.84);
        lr0 = lr(1); lrc = lr(i0); teq = sign(EC(im) - ec0)*sqrt(max(lrc, 0)); edge = double(any(ci == EC(1)) || any(ci == EC(end)));
        p('BV3K | %s | %s | %s | opt %.3f | set %.3f %.3f | LR0 %.2f | LRc %.2f | carried %.6g | teq %+.2f | edge %d | T %d | SSR %.8g\n', ...
            host, slab, specs{s}, EC(im), min(ci), max(ci), lr0, lrc, ec0, teq, edge, T, smin);
        if strcmp(specs{s}, 'const+trend')
            [b, se] = ols(Y(ok0, im), Z(ok0, :)); p('BV3TR | %s | %s | %s | trend t %+.2f | target trend %+.3f %% a year\n', host, slab, specs{s}, b(2)/se(2), 400*b(2)/EC(im));
        end
        if strcmp(specs{s}, 'step2008Q4')
            [b, se] = ols(Y(ok0, im), Z(ok0, :)); p('      2008Q4 target step: coefficient %+.5f (t %+.2f), delta = coef/speed %+.4f\n', b(1), b(1)/se(1), b(1)/EC(im));
        end
        sel = find(ismember(round(EC, 3), [0.002 0.005 0.01 0.02 0.03 0.04 0.05 0.07 0.10 0.12 0.15 0.20 0.25 0.30 0.40 0.50 0.60]) | (1:numel(EC)) == i0);
        p('      profile LR: %s\n', strjoin(arrayfun(@(i) sprintf('%.4g:%.2f', EC(i), lr(i)), sel, 'UniformOutput', false), '  '));
    end
end
if any(strcmp(host, {'dwelling', 'mining'}))
    p('\nC-D (printed, NOT a stop): TR2 published (2026-11-22, a record whose dwelling speed was 0.05) dwelling with-trend 0.090..0.220 (full) / 0.080..0.220 (dummies); expected here: dwelling with-trend optimum within 0.01 of 0.15 and 0.15 inside the set; mining 0.03 inside the set. Read the BV3K lines above.\n');
end
save([regexprep(out, '\.txt$', '') '_H.mat'], 'H', 'Hm', 'EC', 'hn', 'RER', 'PIT');   % named after OUT (fix round 2: P2b's _bv2 grids no longer overwrite P2's); H: as the joint carries it (MC14/MC15 derived); Hm: as minted
if isempty(stops)
    p('\nBV3 PROFILE (%s): DONE\n', host); fprintf('BV3 PROFILE (%s): DONE\n', host);
else
    p('\nBV3 PROFILE (%s): STOP %s\n', host, strjoin(stops, ',')); fprintf('BV3 PROFILE (%s): STOP %s\n', host, strjoin(stops, ','));
end
fclose(fid);
end

function c = host_cfg(host)
c = struct('price', false, 'nat', [], 'specs', {{'none'}});
switch host
    case 'consumption'
        c.blk = 'consumption'; c.pac = 'pac_consumption'; c.hp = 'h_pac_consumption_'; c.gn = 'pac_consumption_component1_pac_growth_neutrality_correction';
        c.ec = 'au_ecm_pac_consumption'; c.l1 = 'au_hh_cor_pac_L1'; c.res = 'res_AU_HH_COR';
        c.pe = {'pe_ocor', ''; 'pe_i_gap', 'au_c_tw_i'; 'pe_pi_gap', 'au_c_tw_pi'; 'pe_yh', 'au_c_tw_yh'};
        c.specs = {'none', 'step2008Q4'};
    case 'binv'
        c.blk = 'business_inv'; c.pac = 'pac_binv'; c.hp = 'h_pac_binv_'; c.gn = 'pac_binv_component1_pac_growth_neutrality_correction';
        c.ec = 'au_ecm_pac_binv'; c.l1 = 'au_ib_nm_pac_L1'; c.res = 'res_AU_IB_NM';
        c.pe = {'pe_ibnm_o', ''; 'pe_ibhat', 'au_binv_hat_w'};
        c.nat = struct('T', 'nat_T_b', 'N', 'nat_N_b', 'par', {{'au_ecm_pac_binv', 'nat_ec_b'; 'au_ib_nm_pac_L1', 'nat_L1_b'; 'au_binv_df', 'nat_df_b'}});
    case 'hours'
        c.blk = 'employment'; c.pac = 'pac_l'; c.hp = 'h_pac_l_'; c.gn = 'pac_l_component1_pac_growth_neutrality_correction';
        c.ec = 'au_ecm_pac_l'; c.l1 = 'au_l_pac_L1'; c.res = 'res_AU_L_MKT';
        c.pe = {'pe_l_o', ''; 'pe_l_hat', 'au_l_hat_w'};
        c.nat = struct('T', 'nat_T_n', 'N', 'nat_N_n', 'par', {{'au_ecm_pac_l', 'nat_ec_n'; 'au_l_pac_L1', 'nat_L1_n'; 'au_l_dy', 'nat_dy_n'}});
    case 'price'
        c.blk = 'prices'; c.pac = 'pac_pq'; c.hp = 'h_pac_pq_'; c.gn = 'pac_pq_component1_pac_growth_neutrality_correction';
        c.ec = 'au_ecm_pac_pq'; c.l1 = 'au_pq_pac_L1'; c.res = 'res_AU_PQ_NM'; c.price = true;
        c.pe = {'pe_pq_o', ''; 'pe_pq_hat', 'au_pq_hat_tw'};
        c.nat = struct('T', 'nat_T_p', 'N', 'nat_N_p', 'par', {{'au_ecm_pac_pq', 'nat_ec_pq'; 'au_pq_pac_L1', 'nat_L1_pq'; 'au_pq_ulc_sr', 'nat_ulc_sr'}});
    case 'dwelling'
        c.blk = 'dwelling'; c.pac = 'pac_ih'; c.hp = 'h_pac_ih_'; c.gn = 'pac_ih_component1_pac_growth_neutrality_correction';
        c.ec = 'au_ecm_pac_ih'; c.l1 = 'au_ih_pac_L1'; c.res = 'res_AU_IH';
        c.pe = {'pe_ih_o', ''; 'pe_ih_hat', 'au_ih_hat_w'};
        c.nat = struct('T', 'nat_T_h', 'N', 'nat_N_h', 'par', {{'au_ecm_pac_ih', 'nat_ec_ih'; 'au_ih_pac_L1', 'nat_L1_ih'}});
        c.specs = {'const+trend', 'none'};
    case 'mining'
        c.blk = 'mining'; c.pac = 'pac_mining'; c.hp = 'h_pac_mining_'; c.gn = 'pac_mining_pac_growth_neutrality_correction';
        c.ec = 'au_ecm_pac_mining'; c.l1 = 'au_ib_m_pac_L1'; c.res = 'res_AU_IB_M';
        c.pe = {'pac_expectation_pac_mining', ''};
        c.nat = struct('T', 'nat_T_m', 'N', 'nat_N_m', 'par', {{'au_ecm_pac_mining', 'nat_ec_m'; 'au_ib_m_pac_L1', 'nat_L1_m'}});
    otherwise
        error('bv3_pac_profile: host must be consumption, binv, hours, price, dwelling or mining');
end
end

function m = mc_cfg(host)
% ROWS MC14 / MC15 (apply_review_rows.m:987-1008): the derived constant, the own-growth loading it reads, the own lags it reads; empty = no derivation
switch host
    case 'consumption', m = struct('c', 'h_pac_consumption_component1_constant', 'd', 'h_pac_consumption_component1_var_AUX_DIFF_10_lag_1', 'lags', {{'au_hh_cor_pac_L1'}}, 'mining', false);
    case 'dwelling',    m = struct('c', 'h_pac_ih_component1_constant', 'd', 'h_pac_ih_component1_var_AUX_DIFF_10_lag_1', 'lags', {{'au_ih_pac_L1'}}, 'mining', false);
    case 'binv',        m = struct('c', 'h_pac_binv_component1_constant', 'd', 'h_pac_binv_component1_var_AUX_DIFF_10_lag_1', 'lags', {{'au_ib_nm_pac_L1', 'au_ib_nm_pac_L2'}}, 'mining', false);
    case 'mining',      m = struct('c', 'h_pac_mining_constant', 'd', '', 'lags', {{'au_ib_m_pac_L1'}}, 'mining', true);
    otherwise,          m = [];
end
end

function E = efun(d, pe, pv)
% the host's expectation sum: sum_j w_j * pe_j, w_j = 1 or the named weight parameter (read from the joint)
E = 0;
for j = 1:size(pe, 1)
    w = 1; if ~isempty(pe{j, 2}), w = pv(pe{j, 2}); end
    E = E + w*d.(pe{j, 1}).data;
end
end

function x = addt(cf, v, n)
% a held leg: cf * v, and exactly zero when cf is zero (0 * NaN would drop quarters the model never reads)
if cf == 0, x = zeros(n, 1); else, x = cf*v; end
end

function S = prof(Y, Z, ok0)
% the concentrated SSR on the speed grid: the regressors in Z are fitted by OLS at each point (nothing fitted when Z is empty)
S = nan(1, size(Y, 2)); Zk = Z(ok0, :);
if isempty(Zk), Q = eye(sum(ok0)); else, Q = eye(sum(ok0)) - Zk*pinv(Zk); end
for i = 1:size(Y, 2)
    y = Y(ok0, i); if any(~isfinite(y)), continue, end
    e = Q*y; S(i) = e'*e;
end
end

function [init, desc] = get_base()
evalc('[init, ~, ~, ~, desc] = auspac_baseline(40);');
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X, 2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function v = gparam(n)
global M_ %#ok<GVMIS>
v = M_.params(strcmp(M_.param_names, n));
end

function r = tern(cnd, a, b)
if cnd, r = a; else, r = b; end
end
