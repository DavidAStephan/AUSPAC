function [B, txt] = scenario_bands(S, L, init, innov0, exon, last, desc, s0, s1, rs, names, D)
% scenario_bands -- DIAGNOSTIC fans for the scenario tool (row DH6.2, R136). ⛔ NOT GATE EVIDENCE: no wall, pin or ratchet reads them.
% (1) RESIDUAL BOOTSTRAP (forecast uncertainty): each draw adds 4-quarter blocks of the model's OWN historical residuals (desc.residuals,
%     inverted by auspac_baseline on 1996Q4..launch; 2020Q1-2021Q4 EXCLUDED, disclosed; each column DEMEANED) to the BEHAVIOURAL equations' residuals
%     (the PAC hosts, the trade, labour, price and policy laws, commodity prices -- the POOL list; identity residuals are data gaps, not shocks) over the horizon, re-solves the
%     baseline, and re-imposes the scenario legs on it as DELTAS. Bands: 16/50/84 of the BASELINE path (GDP growth, u-gap, CPI, rate) and
%     of the scenario DEVIATION (each draw's scenario minus that draw's baseline -- narrow by construction in a near-linear model).
% (2) PARAMETER FAN (transmission uncertainty; the C18 design): the R89-ESTIMATED speeds are drawn as independent normals with s.e. =
%     |value|/t (READ from auspac/blocks/*_block_report.txt "<- ESTIMATED (ROW ..., t x)"), truncated to (0, 0.995); auspac_baseline is
%     re-run per draw so history is matched at the drawn values; minted h_pac literals are NOT re-minted (the C18 shortcut, disclosed).
%     Unidentified parameters (prices, imports, business investment, the Taylor u-weight, theta_h) are NOT drawn: the fan is a LOWER BOUND.
% Draws that do not solve are refused and COUNTED (a fragility diagnostic, register §1.-665).
global M_ %#ok<GVMIS>
H = S.H; rng(S.seed); nd = S.draws; P0 = M_.params; root = fileparts(fileparts(mfilename('fullpath')));
yg = @(s) 400*diff(log([s.AU_YER(last).data; s.AU_YER(rs).data])); bv = {'gdp_growth_ann', 'u_gap_pp', 'cpi_ann', 'policy_rate_ann'};
bl = @(s) [yg(s), s.AU_U_GAP(rs).data, 4*s.AU_PI_AU(rs).data, 4*s.AU_I_AU(rs).data];
[LEGS, ~] = shock_legs(rs); fns = LEGS(~cellfun(@isempty, LEGS(:, 3)), 3); nl = numel(fns);
devf = @(a, b) cell2mat(cellfun(@(f) f(a, b), fns', 'UniformOutput', false));
mods = {}; if any(strcmp(S.bands, {'residual','both'})), mods{end+1} = 'residual'; end; if any(strcmp(S.bands, {'parameter','both'})), mods{end+1} = 'parameter'; end
B = table(); txt = sprintf('BANDS: DIAGNOSTIC -- NOT GATE EVIDENCE (R136). %d draws per method, seed %d.\n', nd, S.seed);
for m = mods
    BL = nan(H, 4, nd); DV = nan(H, nl, nd); fail = 0;
    if strcmp(m{1}, 'residual')
        R = desc.residuals; rd = R.dates; keep = ~(rd >= dates('2020Q1') & rd <= dates('2021Q4'));
        POOL = {'res_AU_HH_COR','res_AU_IB_NM','res_AU_IB_M','res_AU_IH','res_AU_X_NR','res_AU_X_RES','res_AU_M','res_AU_G','res_AU_IG', ...
                'res_AU_L_MKT','res_AU_LFP_GAP','res_AU_W','res_AU_PQ_NM','res_AU_PI_C','res_AU_PI_XRES','res_AU_PI_XAG','res_AU_PI_XNR','res_AU_I_GAP','res_AU_S_GAP','res_AU_I10Y','res_AU_PCOM'};
        cols = intersect(intersect(R.name, exon), POOL); E = R{cols{:}}.data(keep, :); E(~isfinite(E)) = 0;   % BEHAVIOURAL residuals only: identity/definition residuals are data gaps, not shocks
        E = E - mean(E, 1);   % DEMEANED: the carried add-factors already set each residual's level (the rebase); the bootstrap adds only its variation
        jc = cellfun(@(c) find(strcmp(exon, c)), cols); nb = size(E, 1) - 3;
        [sd, o] = sort(std(E, 0, 1), 'descend'); txt = [txt sprintf('  residual pool: %d columns, %d quarters (1996Q4..launch, 2020-21 excluded), demeaned; largest s.d.: %s\n', numel(cols), size(E, 1), strjoin(arrayfun(@(i) sprintf('%s %.4g', cols{o(i)}, sd(i)), 1:5, 'UniformOutput', false), ', '))];
    else
        est = parse_estimates(root); txt = [txt sprintf('  parameter fan draws: %s\n', strjoin(cellfun(@(e) sprintf('%s %.4f (s.e. %.4f)', e{1}, e{2}, e{3}), est, 'UniformOutput', false), '; '))]; %#ok<AGROW>
    end
    for b = 1:nd
        try
            if strcmp(m{1}, 'residual')
                Xb = innov0.data; st = randi(nb, ceil(H/4), 1); idx = reshape((st + (0:3))', [], 1); idx = idx(1:H);
                Xb(:, jc) = Xb(:, jc) + E(idx, :); ib = dseries(Xb, last+1, exon); ini = init;
            else
                Pv = P0; for e = 1:numel(est), j = strcmp(M_.param_names, est{e}{1}); Pv(j) = min(0.995, max(1e-4, est{e}{2} + est{e}{3}*randn)); end
                M_.params = Pv; [ini, ib] = auspac_baseline(H, struct('res_carry', S.res_carry, 'trend', logical(S.trend)));
            end
            sb0 = auspac_simul_bw(ini, H, ib); sb1 = condition_path(ini, H, ib, exon, last, sb0, L, struct('beliefs', S.beliefs));
            BL(:, :, b) = bl(sb0); DV(:, :, b) = devf(sb1, sb0);
        catch
            fail = fail + 1;
        end
        M_.params = P0;
    end
    txt = [txt sprintf('  %s: %d of %d draws solved (%d refused)\n', m{1}, nd - fail, nd, fail)]; %#ok<AGROW>
    if strcmp(m{1}, 'residual')   % CALIBRATION READ: is the fan's one-quarter spread in line with history's? (printed, never a wall)
        try
            hy = init.AU_YER.data; hy = hy(isfinite(hy)); hg = 400*diff(log(hy)); hs = std(hg(max(1, end-107):end));
            b1 = squeeze(BL(1, 1, :)); b1 = b1(isfinite(b1));
            txt = [txt sprintf('  calibration: 1-q-ahead GDP growth 16-84 half-width %.2f pp ann vs history''s s.d. of q/q growth %.2f pp ann (last 108 q of the initial conditions)\n', (prctile(b1, 84) - prctile(b1, 16))/2, hs)]; %#ok<AGROW>
        catch
            txt = [txt sprintf('  calibration: history of AU_YER not available in the initial conditions -- not computed\n')]; %#ok<AGROW>
        end
    end
    pc = @(A) prctile(A, [16 50 84], 3);
    PB = pc(BL); PD = pc(DV); lab = names(1:nl);
    for v = 1:4, B = [B; table(repmat(string(m{1}), H, 1), repmat("baseline", H, 1), repmat(string(bv{v}), H, 1), (1:H)', PB(:, v, 1), PB(:, v, 2), PB(:, v, 3), ...
            'VariableNames', {'method','object','variable','quarter','p16','p50','p84'})]; end %#ok<AGROW>
    for v = 1:nl, B = [B; table(repmat(string(m{1}), H, 1), repmat("deviation", H, 1), repmat(string(lab{v}), H, 1), (1:H)', PD(:, v, 1), PD(:, v, 2), PD(:, v, 3), ...
            'VariableNames', {'method','object','variable','quarter','p16','p50','p84'})]; end %#ok<AGROW>
    q = min(8, H); g = find(strcmp(lab, 'gdp_pct')); u = find(strcmp(lab, 'unemployment_gap_pp'));
    txt = [txt sprintf('  %s @Q%d: baseline GDP growth %.2f [%.2f, %.2f] %%ann, u-gap %.2f [%.2f, %.2f] pp; deviation GDP %.3f [%.3f, %.3f], u-gap %.3f [%.3f, %.3f]\n', ...
        m{1}, q, PB(q,1,2), PB(q,1,1), PB(q,1,3), PB(q,2,2), PB(q,2,1), PB(q,2,3), PD(q,g,2), PD(q,g,1), PD(q,g,3), PD(q,u,2), PD(q,u,1), PD(q,u,3))]; %#ok<AGROW>
end
end
function est = parse_estimates(root)
est = {}; F = dir(fullfile(root, 'blocks', '*_block_report.txt'));
for f = F'
    for ln = splitlines(string(fileread(fullfile(f.folder, f.name))))'
        t = regexp(ln, '^\s*(\w+)\s*=\s*([-+]?[\d.]+)\s*<- ESTIMATED \(ROW [^,]+, R89:[^)]*?t ([-+]?[\d.]+)', 'tokens', 'once');
        if ~isempty(t), v = str2double(t{2}); est{end+1} = {char(t{1}), v, abs(v)/abs(str2double(t{3}))}; end %#ok<AGROW>
    end
end
end
