function res = estimate_tot_fiscal_channels(outfile)
%ESTIMATE_TOT_FISCAL_CHANNELS  MATLAB port of estimate_tot_fiscal_channels.py
%   (ToT-income channel re-spec — REJECTED/diagnostic, lambda_toti=0 in the
%   model). Reproduces results_tot_fiscal_channels.txt:
%   (1) lambda_toti hygiene = -0.0053; (3) accum(-1) t=-1.14, comgap t=-1.31.
%
%   The (1) line literally prints '(t=)' — the Python writes
%   `{res['t'][1] if False else ''}` — preserve the empty t verbatim.
%   (2)/(3) read the abs_5206 taxes/vol .xlsx fixed col 6 (Python r[5]); the
%   taxes col is 'Resident corporations' and the vol col 6 is the General-govt
%   FCE — these are the deliberate TREND-side reads documented in the plan.
%   Per-subsample commodity dln/AR(0.92)-accumulator/HP-gap recomputation
%   (build_commod) — never share one vector across key sets.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_tot_fiscal_channels.matport.txt');
end
RHO = 0.92;
root = auspac_root();

[yq_com, comv] = load_commodity_quarterly(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'));
lncom_all = log(comv);

    function [dln, accum, gap] = build_commod(keys)
    [tf_, loc_] = ismember(keys, yq_com); assert(all(tf_));
    lc = lncom_all(loc_);
    dln = 100 * diff(lc);
    accum = ar_accum(dln, RHO);
    [~, g_] = hp_filter(lc, 1600);
    gap = 100 * g_;
    end

% ---------------- (1) lambda_toti hygiene ----------------
TE = readtable(fullfile(root, 'data', 'extended_dataset.csv'), 'VariableNamingRule', 'preserve');
yq_ext = year(TE.('date'))*4 + quarter(TE.('date'));
cv = double(TE.('au_consumption'));
kc = isfinite(cv) & cv > 0;
ckeys = intersect(yq_ext(kc), yq_com);
[~, locc] = ismember(ckeys, yq_ext);
lnC = log(cv(locc));
dlnC = 100 * diff(lnC);
[~, accumC, ~] = build_commod(ckeys);
T = numel(dlnC);
R1 = ols_full([ones(T-1,1), accumC(1:end-1)], dlnC(2:end));   % dlnC ~ accum(-1)
lambda_toti_new = R1.b(2);
R1b = ols_full([ones(T,1), accumC], dlnC);                    % dlnC ~ accum(0) (stdout-only)

% ---------------- (2) CIT windfall ----------------
[yq_cit, citv] = load_abs_xlsx_col(fullfile(root, 'data', 'abs_rba', 'abs_5206_taxes.xlsx'), ...
                                   'Data1', 6, 'Resident corporations');   % Python r[5]
kp = citv > 0;
ckeys2 = intersect(yq_cit(kp), yq_com);
[~, loct] = ismember(ckeys2, yq_cit);
lncit = log(citv(loct));
[~, gcit] = hp_filter(lncit, 1600);
cit_gap = 100 * gcit;
[~, ~, comgap2] = build_commod(ckeys2);
R2c = ols_full([ones(numel(ckeys2)-1,1), comgap2(2:end)], cit_gap(2:end)); % CIT_gap ~ comgap

% ---------------- (3) fiscal recycling: govt spending ----------------
[yq_g, gv] = load_abs_xlsx_col(fullfile(root, 'data', 'abs_rba', 'abs_5206_vol.xlsx'), ...
                               'Data1', 6, 'General government');          % Python r[5]
kg = gv > 0;
gkeys = intersect(yq_g(kg), yq_com);
[~, locg] = ismember(gkeys, yq_g);
lnG = log(gv(locg));
dlnG = 100 * diff(lnG);
[~, accumG, gapG] = build_commod(gkeys);
Tg = numel(dlnG);
r1  = ols_full([ones(Tg-1,1), dlnG(1:end-1), accumG(1:end-1)], dlnG(2:end));
r2g = ols_full([ones(Tg-1,1), dlnG(1:end-1), gapG(2:Tg)],      dlnG(2:end));

res = struct('lambda_toti', lambda_toti_new, 't_accum', r1.tstat(3), 't_comgap', r2g.tstat(3), ...
             'chi_CIT', R2c.b(2), 'lambda_contemp', R1b.b(2));

L = {};
L{end+1} = 'ToT-income channel re-specification (no-calibration)';
L{end+1} = '';
L{end+1} = sprintf('(1) lambda_toti hygiene (dlnC ~ AR0.92 accum(-1), no ygap): %+.4f (t=)', lambda_toti_new);
L{end+1} = '    -> matched-form lambda_toti for au_pac.mod:1099 (was 0.00957, a gap-coef on a growth eq)';
L{end+1} = '(2) CIT windfall: chi_CIT (CIT_gap~comgap) significant fiscal fact';
L{end+1} = sprintf('(3) govt-spending recycling: accum(-1) t=%+.2f, comgap t=%+.2f', r1.tstat(3), r2g.tstat(3));

write_results(outfile, L);
end
